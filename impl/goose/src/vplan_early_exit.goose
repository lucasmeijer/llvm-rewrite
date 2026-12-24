// Uncountable early exits in the plain-CFG VPlan. Ports of llvm/lib/Transforms/Vectorize/VPlanConstruction.cpp
// (areAllLoadsDereferenceable, handleEarlyExits) and llvm/lib/Transforms/Vectorize/VPlanTransforms.cpp
// (handleUncountableEarlyExits; the MaskedHandleExitInScalarLoop style, handleUncountableExitsWithSideEffects,
// fails loudly).
import std;
import stdsort;
import ir;
import irutil;
import datalayout;
import apint;
import scev;
import lv_legality;
import vplan;
import vplan_utils;
import vplan_props;

// vp_rpo_plain_cfg_loop_body(Header): the loop blocks of the plain CFG in RPO (exit blocks skipped)
fn vp_rpo_plain_cfg_loop_body(header: i32, out: i32[>..<]&) {
    let middle = vp_succ(vp_pred(header, 1), 0);
    var rpo: i32[>..<] = [];
    vp_rpo(header, false, rpo);
    for b in rpo {
        if b == middle { break; }
        if vpb[b].irbb >= 0 { continue; }
        out.push(b);
    }
}

// areAllLoadsDereferenceable(HeaderVPBB, TheLoop, PSE, DT, AC)
fn vp_are_all_loads_dereferenceable(header: i32, pse: i32, l: i32) -> bool {
    var bs: i32[>..<] = [];
    vp_rpo_plain_cfg_loop_body(header, bs);
    for b in bs {
        var r = vpb[b].first;
        while r >= 0 {
            let nx = vpr[r].next;
            if !(vpr[r].kind == VPR_INSTRUCTION && vpr[r].with_type && vpr[r].opcode == OP_LOAD as i32) {
                if vp_may_read_from_memory(r) { fatal("internal: loop-vectorize: unexpected recipe reading memory"); }
                r = nx;
                continue;
            }
            let ptr = vp_op(r, 0);
            let ps = vp_scev_for_value(ptr, pse, l);
            if sc_is_cnc(ps) { return false; }
            let li = vp_underlying_instr(r);
            let lty = vp_scalar_type(vpr[r].def);
            let iw = dl_ptr(ty_bits(sc_ty(ps))).idx;
            let esz = ap_u64(dl_store_size(lty) as u64, iw);
            if !lv_deref_aligned_in_loop_scev(ps, lv_ld_align(li), esz, l, true) { return false; }
            r = nx;
        }
    }
    return true;
}

// handleUncountableEarlyExits(Plan, HeaderVPBB, LatchVPBB, MiddleVPBB, TheLoop, PSE, DT, AC, Style)
fn vp_handle_uncountable_early_exits(header: i32, latch: i32, middle: i32, style: i64) -> bool {
    var ex_exiting: i32[>..<] = [];
    var ex_exit: i32[>..<] = [];
    var ex_cond: i32[>..<] = [];
    for j in xv_len(vph.exit_blocks) {
        let eb = xv_get(vph.exit_blocks, j);
        var ps: i32[>..<] = [];
        xv_to(vpb[eb].preds, ps);
        for p in ps {
            if p == middle { continue; }
            let true_succ = vp_succ(p, 0);
            let term = vp_terminator(p);
            if !vpm_vpi_r(term, VPI_BRANCH_ON_COND, 1) { fatal("internal: loop-vectorize: Terminator must be BranchOnCond"); }
            let c = vp_op(term, 0);
            vpb_set_before(term);
            var cv = c;
            if true_succ != eb { cv = vp_val(vpb_not(c, -1, "")); }
            let mc = vpb_nary(VPI_MASKED_COND, [cv], vpf_none(), -1, "", -1);
            ex_exiting.push(p);
            ex_exit.push(eb);
            ex_cond.push(vp_val(mc));
        }
    }
    if ex_exiting.len == 0 { fatal("internal: loop-vectorize: must have at least one early exit"); }
    // sort the exits by RPO (llvm::sort; RPO indices are distinct)
    var rpo: i32[>..<] = [];
    vp_rpo(header, false, rpo);
    var idx: i32[>..<] = [];
    for k in ex_exiting.len { idx.push(k as i32); }
    fn rpo_of(b: i32) -> i64 { for k in rpo.len { if rpo[k] == b { return k; } } return rpo.len; }
    std_sort(idx, 0, idx.len) { a, b => rpo_of(ex_exiting[a]) < rpo_of(ex_exiting[b]) };
    var e_exiting: i32[>..<] = [];
    var e_exit: i32[>..<] = [];
    var e_cond: i32[>..<] = [];
    for k in idx { e_exiting.push(ex_exiting[k]); e_exit.push(ex_exit[k]); e_cond.push(ex_cond[k]); }
    let lterm = vp_terminator(latch);
    vpb_set_before(lterm);
    var combined = e_cond[0];
    for k in 1..e_cond.len { combined = vp_val(vpb_nary(VPI_LOGICAL_OR, [combined, e_cond[k]], vpf_none(), -1, "", -1)); }
    let any_taken = vp_val(vpb_nary(VPI_ANY_OF, [combined], vpf_none(), -1, "", -1));
    if !vpm_vpi_r(lterm, VPI_BRANCH_ON_COND, 1) { fatal("internal: loop-vectorize: Unexpected terminator"); }
    let latch_taken = vp_op(lterm, 0);
    let ldl = vpr[lterm].dl;
    vp_erase_recipe(lterm);
    vpb_set_at_end(latch);
    vpb_nary(VPI_BRANCH_ON_TWO_CONDS, [any_taken, latch_taken], vpf_none(), ldl, "", -1);
    // LatchVPBB->clearSuccessors() (the successors' predecessor lists are rewritten below)
    xv_clear(vpb[latch].succs);
    if style == 2 { vp_unported("uncountable early exits with side effects (handleUncountableExitsWithSideEffects)"); }
    let n = e_exiting.len;
    var veebs: i32[>..<] = [];
    for k in n {
        var nm: u8[>..<] = [];
        nm.append("vector.early.exit");
        if n != 1 { nm.append("."); nm.append(str(k)); }
        veebs.push(vp_create_basic_block(nm));
    }
    let dispatch = if n == 1 { veebs[0] } else { vp_create_basic_block("vector.early.exit.check") };
    // DispatchVPBB->setPredecessors({LatchVPBB}); LatchVPBB->setSuccessors({Dispatch, Middle, Header})
    xv_clear(vpb[dispatch].preds);
    xv_push(vpb[dispatch].preds, latch);
    xv_push(vpb[latch].succs, dispatch);
    xv_push(vpb[latch].succs, middle);
    xv_push(vpb[latch].succs, header);
    vpb_set_at(dispatch, vpb[dispatch].first);
    let idx_ty = ty_int(dl_ptr(0).idx);
    let fal = vp_val(vpb_nary(VPI_FIRST_ACTIVE_LANE, [combined], vpf_none(), -1, "first.active.lane", idx_ty));
    for k in n {
        let exiting = e_exiting[k];
        let eb = e_exit[k];
        let veeb = veebs[k];
        var phis: i32[>..<] = [];
        vp_block_phis(eb, phis);
        for r in phis {
            let pi = xv_find(vpb[eb].preds, exiting);
            let inc = vp_op(r, pi);
            var ninc = inc;
            if !vp_is_ir_value(inc) {
                vpb_set_at_end(veeb);
                ninc = vp_val(vpb_nary(VPI_EXTRACT_LANE, [fal, inc], vpf_none(), -1, "early.exit.value", -1));
            }
            vp_phi_remove_incoming_value_for(r, exiting);
            vp_add_operand(r, ninc);
        }
        vp_erase_recipe(vp_terminator(exiting));
        vpbu_disconnect(exiting, eb);
        vpbu_connect(veeb, eb);
    }
    // the dispatch chain
    var cur = dispatch;
    vpb_set_at_end(cur);
    for k in n - 1 {
        let lane_val = vp_val(vpb_nary(VPI_EXTRACT_LANE, [fal, e_cond[k]], vpf_none(), -1, "exit.cond.at.lane", -1));
        let is_last = k + 2 == n;
        var fbb: i32 = -1;
        if is_last { fbb = veebs[n - 1]; }
        else {
            var nm: u8[>..<] = [];
            nm.append("vector.early.exit.check.");
            nm.append(str(k));
            fbb = vp_create_basic_block(nm);
        }
        vpb_nary(VPI_BRANCH_ON_COND, [lane_val], vpf_none(), -1, "", -1);
        xv_clear(vpb[cur].succs);
        xv_push(vpb[cur].succs, veebs[k]);
        xv_push(vpb[cur].succs, fbb);
        xv_clear(vpb[veebs[k]].preds);
        xv_push(vpb[veebs[k]].preds, cur);
        xv_clear(vpb[fbb].preds);
        xv_push(vpb[fbb].preds, cur);
        cur = fbb;
        vpb_set_at_end(cur);
    }
    return true;
}
