// verify<safepoint-ir>: port of llvm/lib/IR/SafepointIRVerifier.cpp (CFGDeadness, GCPtrTracker with
// removeValidUnrelocatedDefs / gatherDominatingDefs / transferBlock / transferInstruction / recalculateBBsStates,
// InstructionVerifier, getBaseType). The dataflow is monotone, so the visiting order of LLVM's pointer-keyed
// BlockMap does not change the fixpoint; the reports come in RPO and instruction order.
import std;
import ir;
import irutil;
import instinfo;
import calls;
import flags;
import domtree;
import cfgutil;
import misc_util;

// ---------------------------------------------------------------------------------------------
// Value sets (DenseSet<const Value *>): lists in a pool, immutable

var spv_off: i64[>..<];
var spv_n: i64[>..<];
var spv_items: i32[>..<];
fn spv_reset() { spv_off.clear(); spv_n.clear(); spv_items.clear(); spv_off.push(0); spv_n.push(0); }
fn spv_make(xs: const i32[:]) -> i32 { spv_off.push(spv_items.len); spv_n.push(xs.len); for x in xs { spv_items.push(x); } return (spv_off.len - 1) as i32; }
fn spv_load(s: i32, out_xs: i32[>..<]&) { out_xs.clear(); for k in spv_n[s] { out_xs.push(spv_items[spv_off[s] + k]); } }
fn spv_has(s: i32, v: i32) -> bool { for k in spv_n[s] { if spv_items[spv_off[s] + k] == v { return true; } } return false; }
fn spv_size(s: i32) -> i64 { spv_n[s] }
fn spl_has(xs: const i32[:], v: i32) -> bool { for x in xs { if x == v { return true; } } return false; }
fn spl_insert(xs: i32[>..<]&, v: i32) { if !spl_has(xs, v) { xs.push(v); } }
fn spl_erase(xs: i32[>..<]&, v: i32) {
    var k: i64 = 0;
    while k < xs.len { if xs[k] == v { xs[k] = xs[xs.len - 1]; xs.pop(); return; } k++; }
}

// ---------------------------------------------------------------------------------------------
// CFGDeadness

var scd_dead_blocks: i32[>..<];
var scd_dead_edge_user: i32[>..<];   // edges: (terminator, operand index)
var scd_dead_edge_op: i64[>..<];

fn scd_is_dead_block(bb: i32) -> bool { spl_has(scd_dead_blocks, bb) }
fn scd_is_dead_edge(user: i32, opn: i64) -> bool {
    for k in scd_dead_edge_user.len { if scd_dead_edge_user[k] == user && scd_dead_edge_op[k] == opn { return true; } }
    return false;
}
// hasLiveIncomingEdges(BB)
fn scd_has_live_incoming_edges(bb: i32) -> bool {
    var u = vals[bb].first_use;
    while u >= 0 {
        let user = uses[u].user;
        let opn = (u - vals[user].ops) as i64;
        u = uses[u].next;
        if !is_inst(user) || !is_terminator(user) { continue; }
        if !scd_is_dead_block(inst_parent(user)) && !scd_is_dead_edge(user, opn) { return true; }
    }
    return false;
}
// hasLiveIncomingEdge(PN, InBB)
fn scd_has_live_incoming_edge(pn: i32, in_bb: i32) -> bool {
    let bb = inst_parent(pn);
    var u = vals[bb].first_use;
    while u >= 0 {
        let user = uses[u].user;
        let opn = (u - vals[user].ops) as i64;
        u = uses[u].next;
        if !is_inst(user) || !is_terminator(user) { continue; }
        if inst_parent(user) == in_bb && !scd_is_dead_edge(user, opn) { return true; }
    }
    return false;
}
// addDeadBlock(BB)
fn scd_add_dead_block(bb: i32, fv: i32) {
    var newdead: i32[>..<] = [];
    newdead.push(bb);
    while newdead.len > 0 {
        let d = newdead.pop();
        if scd_is_dead_block(d) { continue; }
        // DT->getDescendants(D)
        var dom: i32[>..<] = [];
        if dt_has_node(DT_DOM, d) {
            var b = func_first_block(fv);
            while b >= 0 { if dt_has_node(DT_DOM, b) && dt_dominates_block(DT_DOM, d, b) { dom.push(b); } b = block_next(b); }
        }
        for x in dom { spl_insert(scd_dead_blocks, x); }
        for x in dom {
            let t = block_terminator(x);
            if t < 0 { continue; }
            for k in term_nsucc(t) {
                let s = term_succ(t, k);
                if !scd_is_dead_block(s) && !scd_has_live_incoming_edges(s) { newdead.push(s); }
            }
        }
    }
}
// addDeadEdge
fn scd_add_dead_edge(user: i32, opn: i64, fv: i32) {
    if scd_is_dead_edge(user, opn) { return; }
    scd_dead_edge_user.push(user);
    scd_dead_edge_op.push(opn);
    let bb = op(user, opn);
    if scd_has_live_incoming_edges(bb) { return; }
    scd_add_dead_block(bb, fv);
}
// processFunction(F, DT)
fn scd_process_function(fv: i32, rpo: const i32[:]) {
    scd_dead_blocks.clear(); scd_dead_edge_user.clear(); scd_dead_edge_op.clear();
    var b = func_first_block(fv);
    while b >= 0 { if !dt_has_node(DT_DOM, b) { spl_insert(scd_dead_blocks, b); } b = block_next(b); }
    for bb in rpo {
        let t = block_terminator(bb);
        if t < 0 || iop(t) != OP_CONDBR { continue; }
        let c = op(t, 0);
        if !is_constant(c) { continue; }
        if term_succ(t, 0) == term_succ(t, 1) { continue; }
        if !is_cint(c) { continue; }
        // getOperandUse(Cond->getZExtValue() ? 1 : 2): with CondBrInst's [cond, succ0, succ1] operands this is the
        // taken successor's edge (knowledge/llvm/gc-statepoints.md)
        scd_add_dead_edge(t, if cint_zext(c) != 0 { 1 } else { 2 }, fv);
    }
}

// ---------------------------------------------------------------------------------------------
// GC pointers

fn spv_is_gc_ptr(t: i32) -> bool { types[t].kind == TK_PTR && types[t].n == 1 }
recursive fn spv_contains_gc_ptr(t: i32) -> bool {
    if spv_is_gc_ptr(t) { return true; }
    if ty_is_vector(t) { return spv_is_gc_ptr(ty_elem(t)); }
    if ty_is_array(t) { return spv_contains_gc_ptr(ty_elem(t)); }
    if ty_is_struct(t) { for k in ty_count(t) { if spv_contains_gc_ptr(ty_field(t, k)) { return true; } } }
    return false;
}

let SPV_NON_CONSTANT = 1;
let SPV_EXCLUSIVELY_NULL = 2;
let SPV_EXCLUSIVELY_SOME_CONSTANT = 3;
fn spv_is_cast(o: i64) -> bool {
    o == OP_TRUNC || o == OP_ZEXT || o == OP_SEXT || o == OP_FPTRUNC || o == OP_FPEXT || o == OP_FPTOUI || o == OP_FPTOSI ||
    o == OP_UITOFP || o == OP_SITOFP || o == OP_PTRTOINT || o == OP_INTTOPTR || o == OP_BITCAST || o == OP_ADDRSPACECAST ||
    o == OP_PTRTOADDR
}
// getBaseType
fn spv_base_type(v0: i32) -> i64 {
    var wl: i32[>..<] = [];
    var visited: i32[>..<] = [];
    var null_only = true;
    wl.push(v0);
    while wl.len > 0 {
        let v = wl.pop();
        if spl_has(visited, v) { continue; }
        visited.push(v);
        if is_inst(v) {
            let o = iop(v);
            if spv_is_cast(o) { wl.push(strip_ptr_casts(v)); continue; }
            if o == OP_GEP { wl.push(op(v, 0)); continue; }
            if o == OP_PHI { for k in nops(v) { wl.push(op(v, k)); } continue; }
            if o == OP_SELECT { wl.push(op(v, 1)); wl.push(op(v, 2)); continue; }
            if inst_iid(v) == IID_experimental_gc_relocate { wl.push(spv_relocate_derived(v)); continue; }
            if o == OP_FREEZE { wl.push(op(v, 0)); continue; }
        }
        if is_constant(v) {
            if v != c_null(vals[v].ty) { null_only = false; }
            continue;
        }
        return SPV_NON_CONSTANT;
    }
    return if null_only { SPV_EXCLUSIVELY_NULL } else { SPV_EXCLUSIVELY_SOME_CONSTANT };
}
fn spv_not_exclusively_constant(v: i32) -> bool { spv_base_type(v) == SPV_NON_CONSTANT }
// GCRelocateInst::getDerivedPtr
fn spv_relocate_derived(rl: i32) -> i32 {
    var tok = cb_arg(rl, 0);
    if is_inst(tok) && iop(tok) == OP_LANDINGPAD {
        let p = single_pred(inst_parent(tok));
        if p < 0 { fatal("internal: safepoint-ir-verifier: landing pad without a unique predecessor"); }
        tok = block_terminator(p);
    }
    let idx = cint_zext(cb_arg(rl, 2)) as i64;
    for k in cb_nbundles(tok) {
        if sbytes(cb_bundle_tag(tok, k)) == "gc-live" { return op(tok, cb_bundle_begin(tok, k) + idx); }
    }
    return op(tok, idx);
}

// ---------------------------------------------------------------------------------------------
// GCPtrTracker

var sbs_block = hm_new();       // block -> state index (BlockMap)
var sbs_in: i32[>..<];          // AvailableIn / AvailableOut / Contribution (set ids)
var sbs_out: i32[>..<];
var sbs_contrib: i32[>..<];
var sbs_cleared: bool[>..<];
var sbs_bb: i32[>..<];
var valid_unrelocated: i32[>..<];
var poisoned: i32[>..<];

fn sbs_get(bb: i32) -> i64 { hm_get(sbs_block, bb as u64, -1) }
fn spv_is_poisoned(v: i32) -> bool { spl_has(poisoned, v) }

// transferInstruction(I, Cleared, Available)
fn spv_transfer_inst(i: i32, cleared: bool, avail: i32[>..<]&) -> bool {
    if call_iid(i) == IID_experimental_gc_statepoint { avail.clear(); return true; }
    if spv_contains_gc_ptr(vals[i].ty) { spl_insert(avail, i); }
    return cleared;
}
// transferBlock(BB, BBS, ContributionChanged)
fn spv_transfer_block(s: i64, contribution_changed: bool) {
    if sbs_cleared[s] {
        if contribution_changed { sbs_out[s] = sbs_contrib[s]; }
    } else {
        var t: i32[>..<] = [];
        spv_load(sbs_contrib[s], t);
        var a: i32[>..<] = [];
        spv_load(sbs_in[s], a);
        for x in a { spl_insert(t, x); }
        sbs_out[s] = spv_make(t);
    }
}
// gatherDominatingDefs(BB, Result, DT)
fn spv_gather_dominating_defs(bb: i32, fv: i32, out_r: i32[>..<]&) {
    var d = bb;
    loop {
        let id = dt_idom(DT_DOM, d);
        if id < 0 { break; }
        d = id;
        let s = sbs_get(d);
        if s < 0 { fatal("internal: safepoint-ir-verifier: immediate dominator cannot be dead for a live block"); }
        var defs: i32[>..<] = [];
        spv_load(sbs_contrib[s], defs);
        for x in defs { spl_insert(out_r, x); }
        if sbs_cleared[s] { return; }
    }
    for k in func_nargs(fv) {
        let a = func_arg(fv, k);
        if spv_contains_gc_ptr(vals[a].ty) { spl_insert(out_r, a); }
    }
}
// removeValidUnrelocatedDefs(BB, BBS, Contribution)
fn spv_remove_valid_unrelocated_defs(bb: i32, s: i64) -> bool {
    var avail: i32[>..<] = [];
    spv_load(sbs_in[s], avail);
    var contrib: i32[>..<] = [];
    spv_load(sbs_contrib[s], contrib);
    var changed = false;
    var i = block_first(bb);
    while i >= 0 {
        var valid_unrel = false;
        var pois = false;
        if iop(i) == OP_PHI {
            if spv_contains_gc_ptr(vals[i].ty) {
                var has_rel = false;
                var has_unrel = false;
                for k in nops(i) {
                    let inbb = phi_block(i, k);
                    if sbs_get(inbb) < 0 || !scd_has_live_incoming_edge(i, inbb) { continue; }
                    let inv = op(i, k);
                    if spv_not_exclusively_constant(inv) {
                        if spv_is_poisoned(inv) { has_rel = true; has_unrel = true; break; }
                        if spv_has(sbs_out[sbs_get(inbb)], inv) { has_rel = true; } else { has_unrel = true; }
                    }
                }
                if has_unrel { if has_rel { pois = true; } else { valid_unrel = true; } }
            }
        } else if (iop(i) == OP_GEP || iop(i) == OP_BITCAST) && spv_contains_gc_ptr(vals[i].ty) {
            for k in nops(i) {
                let v = op(i, k);
                if spv_contains_gc_ptr(vals[v].ty) && spv_not_exclusively_constant(v) && !spl_has(avail, v) {
                    if spv_is_poisoned(v) { pois = true; } else { valid_unrel = true; }
                    break;
                }
            }
        }
        if valid_unrel {
            spl_erase(contrib, i);
            spl_erase(poisoned, i);
            spl_insert(valid_unrelocated, i);
            changed = true;
        } else if pois {
            spl_erase(contrib, i);
            spl_insert(poisoned, i);
            changed = true;
        } else {
            spv_transfer_inst(i, false, avail);
        }
        i = inst_next(i);
    }
    sbs_contrib[s] = spv_make(contrib);
    return changed;
}
// recalculateBBsStates
fn spv_recalculate(fv: i32) {
    var wl: i32[>..<] = [];
    for k in sbs_bb.len { wl.push(sbs_bb[k]); }
    while wl.len > 0 {
        let bb = wl.pop();
        let s = sbs_get(bb);
        if s < 0 { continue; }
        let old_in = spv_size(sbs_in[s]);
        var u = vals[bb].first_use;
        var in_l: i32[>..<] = [];
        spv_load(sbs_in[s], in_l);
        while u >= 0 {
            let user = uses[u].user;
            let opn = (u - vals[user].ops) as i64;
            u = uses[u].next;
            if !is_inst(user) || !is_terminator(user) { continue; }
            let ps = sbs_get(inst_parent(user));
            if ps >= 0 && !scd_is_dead_edge(user, opn) {
                // set_intersect(AvailableIn, PBBS->AvailableOut)
                var keep: i32[>..<] = [];
                for x in in_l { if spv_has(sbs_out[ps], x) { keep.push(x); } }
                in_l.clear();
                for x in keep { in_l.push(x); }
            }
        }
        sbs_in[s] = spv_make(in_l);
        let inputs_changed = old_in != in_l.len;
        let contribution_changed = spv_remove_valid_unrelocated_defs(bb, s);
        if !inputs_changed && !contribution_changed { continue; }
        let old_out = spv_size(sbs_out[s]);
        spv_transfer_block(s, contribution_changed);
        if old_out != spv_size(sbs_out[s]) {
            let t = block_terminator(bb);
            if t >= 0 { for k in term_nsucc(t) { let x = term_succ(t, k); if !spl_has(wl, x) { wl.push(x); } } }
        }
    }
}

// InstructionVerifier::reportInvalidUse
var spv_any_invalid = false;
fn spv_report(v: i32, i: i32, fv: i32) {
    errs("Illegal use of unrelocated value found!\n");
    errs("Def: ");
    if is_inst(v) { errs_inst(v, fv); } else { errs_operand(v, fv, true); }
    errs("\n");
    errs("Use: ");
    errs_inst(i, fv);
    errs("\n");
    if !flag_bool("safepoint-ir-verifier-print-only", false) { fatal("safepoint-ir-verifier: abort()"); }
    spv_any_invalid = true;
}
// verifyInstruction
fn spv_verify_inst(i: i32, avail: const i32[:], fv: i32) {
    if iop(i) == OP_PHI {
        if !spv_contains_gc_ptr(vals[i].ty) { return; }
        for k in nops(i) {
            let inbb = phi_block(i, k);
            let s = sbs_get(inbb);
            if s < 0 || !scd_has_live_incoming_edge(i, inbb) { continue; }
            let inv = op(i, k);
            if spv_not_exclusively_constant(inv) && !spv_has(sbs_out[s], inv) { spv_report(inv, i, fv); }
        }
        return;
    }
    if (iop(i) == OP_ICMP || iop(i) == OP_FCMP) && spv_contains_gc_ptr(vals[op(i, 0)].ty) {
        let lhs = op(i, 0);
        let rhs = op(i, 1);
        let bl = spv_base_type(lhs);
        let br = spv_base_type(rhs);
        var valid = true;
        if spl_has(avail, lhs) || spl_has(avail, rhs) { valid = false; }
        else if (bl == SPV_EXCLUSIVELY_SOME_CONSTANT && br == SPV_NON_CONSTANT) || (bl == SPV_NON_CONSTANT && br == SPV_EXCLUSIVELY_SOME_CONSTANT) { valid = false; }
        else if (spv_is_poisoned(lhs) && br != SPV_EXCLUSIVELY_NULL) || (spv_is_poisoned(rhs) && bl != SPV_EXCLUSIVELY_NULL) { valid = false; }
        if !valid {
            if bl == SPV_NON_CONSTANT && !spl_has(avail, lhs) { spv_report(lhs, i, fv); }
            if br == SPV_NON_CONSTANT && !spl_has(avail, rhs) { spv_report(rhs, i, fv); }
        }
        return;
    }
    for k in nops(i) {
        let v = op(i, k);
        if v < 0 { continue; }
        if spv_contains_gc_ptr(vals[v].ty) && spv_not_exclusively_constant(v) && !spl_has(avail, v) { spv_report(v, i, fv); }
    }
}

// SafepointIRVerifierPass::run
fn safepoint_verifier_run(fv: i32) {
    if func_is_decl(fv) { return; }
    dt_get(fv, DT_DOM);
    spv_reset();
    var rpo: i32[>..<] = [];
    mu_rpo(fv, rpo);
    scd_process_function(fv, rpo);
    if flag_bool("safepoint-ir-verifier-print-only", false) { errs(str("Verifying gc pointers in function: ", val_name(fv), "\n")); }
    // GCPtrTracker(F, DT, CD)
    hm_clear(sbs_block);
    sbs_in.clear(); sbs_out.clear(); sbs_contrib.clear(); sbs_cleared.clear(); sbs_bb.clear();
    valid_unrelocated.clear(); poisoned.clear();
    var b = func_first_block(fv);
    while b >= 0 {
        if !scd_is_dead_block(b) {
            var contrib: i32[>..<] = [];
            var cleared = false;
            var i = block_first(b);
            while i >= 0 { cleared = spv_transfer_inst(i, cleared, contrib); i = inst_next(i); }
            hm_put(sbs_block, b as u64, sbs_bb.len);
            sbs_bb.push(b);
            sbs_in.push(0); sbs_out.push(0);
            sbs_contrib.push(spv_make(contrib));
            sbs_cleared.push(cleared);
        }
        b = block_next(b);
    }
    for k in sbs_bb.len {
        var r: i32[>..<] = [];
        spv_gather_dominating_defs(sbs_bb[k], fv, r);
        sbs_in[k] = spv_make(r);
        spv_transfer_block(k, true);
    }
    spv_recalculate(fv);
    // verifyFunction
    spv_any_invalid = false;
    for bb in rpo {
        let s = sbs_get(bb);
        if s < 0 { continue; }
        var avail: i32[>..<] = [];
        spv_load(sbs_in[s], avail);
        var i = block_first(bb);
        while i >= 0 {
            if spl_has(valid_unrelocated, i) || spl_has(poisoned, i) { i = inst_next(i); continue; }
            spv_verify_inst(i, avail, fv);
            spv_transfer_inst(i, false, avail);
            i = inst_next(i);
        }
    }
    if flag_bool("safepoint-ir-verifier-print-only", false) && !spv_any_invalid {
        errs(str("No illegal uses found by SafepointIRVerifier in: ", val_name(fv), "\n"));
    }
}
