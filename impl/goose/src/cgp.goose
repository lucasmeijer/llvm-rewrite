// CodeGenPrepare: port of llvm/lib/CodeGen/CodeGenPrepare.cpp (CodeGenPrepare::_run as the legacy pass llc runs it,
// and CodeGenPreparePass::run for opt), with the X86TargetLowering hooks it calls (cgp_tl.goose).
// This file: the driver (_run), eliminateAssumptions, eliminateFallThrough, eliminateMostlyEmptyBlocks and its
// helpers, the final ConstantFoldTerminator / dead block sweep, optimizeBlock and the optimizeInst dispatcher.
// cgp_inst.goose: the per-instruction optimizations; cgp_addr.goose: the addressing mode matcher, the type
// promotion transaction and optimizeMemoryInst; cgp_ext.goose: extension promotion, mergeSExts, optimizePhiTypes.
//
// State that LLVM keeps in the CodeGenPrepare object lives in globals here (one function at a time):
// InsertedInsts, PromotedInsts, RemovedInsts, SunkAddrs, SeenChainsForSExt, ValToSExtendedUses, the large offset
// GEP maps, FreshBBs (huge functions only) and CurInstIterator.
import std;
import ir;
import irutil;
import instinfo;
import calls;
import flags;
import analyses;
import domtree;
import dtu;
import loopinfo;
import bfi;
import psi;
import tli;
import tti;
import tti_x86;
import x86_lower;
import cfgutil;
import wvh;
import scev;
import dbgutil;
import dinfo;
import ic_andorxor;
import instsimplify;
import gen_iids;
import gen_attrs;
import loopsimplify;
import knownbits;
import vt;
import simplifycfg;
import inline_function;
import cgp_tl;
import cgp_inst;
import cgp_addr;
import cgp_ext;
import printer;
import constfold;

// ModifyDT
let CGP_NOT_MODIFY_DT: i64 = 0;
let CGP_MODIFY_BB_DT: i64 = 1;
let CGP_MODIFY_INST_DT: i64 = 2;

var cgp_fn: i32 = -1;
var cgp_opt_size: bool = false;
// CurInstIterator: the next instruction optimizeBlock looks at (-1 = end of the block)
var cgp_cur: i32 = -1;
var cgp_cur_bb: i32 = -1;
// InsertedInsts (instruction id -> 1)
var cgp_inserted = hm_new();
// RemovedInsts: instructions the type promotion removed (kept detached until the end of an iteration)
var cgp_removed = hm_new();
var cgp_removed_list: i32[>..<];

fn cgp_np(what: const u8[:]) { fatal(str("codegenprepare: ", what, " is not ported yet")); }

fn cgp_is_inserted(i: i32) -> bool { hm_has(cgp_inserted, i as u64) }
fn cgp_mark_inserted(i: i32) { hm_put(cgp_inserted, i as u64, 1); }

// IsHugeFunc (F.size() > -cgpp-huge-func) and FreshBBs: in a huge function, only the blocks something changed
// in are visited again
var cgp_huge = false;
var cgp_fresh = hm_new();
fn cgp_fresh_insert(bb: i32) { if cgp_huge { hm_put(cgp_fresh, bb as u64, 1); } }

// the static replaceAllUsesWith(Old, New, FreshBBs, IsHuge) helper
fn cgp_rauw(old: i32, nv: i32) {
    if cgp_huge && is_inst(old) {
        var u = vals[old].first_use;
        while u >= 0 { cgp_fresh_insert(inst_parent(uses[u].user)); u = uses[u].next; }
    }
    rauw(old, nv);
}

// resetIteratorIfInvalidatedWhileCalling: callers take a handle before and call this after
fn cgp_iter_handle() -> i32 { if cgp_cur >= 0 { wvh_new(cgp_cur, WVH_WEAK_TRACKING) } else { -1 } }
fn cgp_iter_check(h: i32, bb: i32) {
    if h < 0 { return; }
    if wvh_get(h) != cgp_cur {
        cgp_cur = block_first(bb);
        cgp_sunk_addrs_clear();
    }
}

fn cgp_entry(fv: i32) -> u32 {
    // the pass's own skipFunction (optnone) is the caller's
    tli_cur_fn = fv;
    cgp_fn = fv;
    dt_get(fv, DT_DOM);
    li_get(fv);
    bfi_get(fv);
    psi_get(cur_module);
    dtu_begin(fv, true, false, true);
    cu_dtu = true;
    hm_clear(cgp_inserted);
    cgp_promoted_clear();
    hm_clear(cgp_removed);
    cgp_removed_list.clear();
    let wmark = wvh_mark();
    let changed = cgp_run_impl(fv);
    cgp_sunk_addrs_clear();
    wvh_release(wmark);
    cu_dtu = false;
    dtu_end();
    hm_clear(cgp_inserted);
    cgp_promoted_clear();
    if !changed { return PA_ALL; }
    // The legacy pass preserves nothing; CodeGenPreparePass::run keeps TargetLibraryAnalysis / TargetIRAnalysis
    return PA_NONE;
}

// CodeGenPrepare::_run
fn cgp_run_impl(fv: i32) -> bool {
    var ever = false;
    cgp_opt_size = func_has_fn_attr(fv, AK_OptimizeForSize) || func_has_fn_attr(fv, AK_MinSize);
    // -profile-guided-section-prefix (default true): section prefixes from the profile
    if psi_has_summary || func_has_fn_attr(fv, AK_Hot) || func_has_fn_attr(fv, AK_Cold) {
        cgp_section_prefix(fv);
    }
    // bypassSlowDivision
    if !cgp_opt_size && !psi_large && cgp_tl_is_slow_div_bypassed() {
        var bb = func_first_block(fv);
        while bb >= 0 {
            let nx = block_next(bb);
            if !should_optimize_for_size_bb(bb, true, true) {
                if cgp_bypass_slow_division(bb) { ever = true; }
            }
            bb = nx;
        }
    }
    if cgp_eliminate_assumptions(fv) { ever = true; }
    var reset_li = false;
    let e1, rl = cgp_eliminate_mostly_empty_blocks(fv);
    if e1 { ever = true; }
    if rl { cgp_reset_loop_info(fv); }
    if !flag_bool("disable-cgp-branch-opts", false) {
        if cgp_split_branch_condition(fv) { ever = true; }
    }
    // SplitIndirectBrCriticalEdges(F, IgnoreBlocksWithoutPHI = true, BPI, BFI, DTU)
    if cgp_split_indirectbr_critical_edges(fv) { ever = true; cgp_reset_loop_info(fv); }
    cgp_huge = cgp_func_nblocks(fv) > flag_int("cgpp-huge-func", 10000);
    hm_clear(cgp_fresh);

    var made = true;
    var iterated = false;
    while made {
        made = false;
        dtu_flush();
        var bb = func_first_block(fv);
        while bb >= 0 {
            let nx = block_next(bb);
            if iterated && !hm_has(cgp_fresh, bb as u64) { bb = nx; continue; }
            let ch, mdt = cgp_optimize_block(bb);
            if ch { made = true; }
            if cgp_huge {
                if ch { hm_put(cgp_fresh, bb as u64, 1); } else if iterated { hm_del(cgp_fresh, bb as u64); }
            } else if mdt != CGP_NOT_MODIFY_DT { break; }
            bb = nx;
        }
        iterated = cgp_huge;
        if flag_bool("cgp-type-promotion-merge", true) && cgp_val_to_sext_nonempty() {
            if cgp_merge_sexts(fv) { made = true; }
        }
        if cgp_large_offset_gep_nonempty() {
            if cgp_split_large_gep_offsets() { made = true; }
        }
        if cgp_optimize_phi_types(fv) { made = true; }
        if made { cgp_eliminate_fall_through(fv); }
        // Really free removed instructions during promotion.
        for r in cgp_removed_list { if hm_has(cgp_removed, r as u64) { cgp_delete_value(r); } }
        if made { ever = true; }
        cgp_seen_chains_clear();
        cgp_val_to_sext_clear();
        hm_clear(cgp_removed);
        cgp_removed_list.clear();
        cgp_large_offset_gep_clear();
    }
    cgp_new_gep_bases_clear();
    cgp_sunk_addrs_clear();

    if !flag_bool("disable-cgp-branch-opts", false) {
        var made2 = false;
        var wl: i32[>..<] = [];
        var in_wl = hm_new();
        var bb = func_first_block(fv);
        while bb >= 0 {
            let nx = block_next(bb);
            var succs: i32[>..<] = [];
            cu_succs(bb, succs);
            if cu_constant_fold_terminator(bb, true) { made2 = true; }
            if made2 {
                for s in succs {
                    if pred_count(s) == 0 && !hm_has(in_wl, s as u64) { hm_put(in_wl, s as u64, 1); wl.push(s); }
                }
            }
            bb = nx;
        }
        if wl.len > 0 { made2 = true; }
        while wl.len > 0 {
            let b = wl.pop();
            hm_del(in_wl, b as u64);
            var succs: i32[>..<] = [];
            cu_succs(b, succs);
            cu_delete_dead_block(b);
            for s in succs {
                if pred_count(s) == 0 && !hm_has(in_wl, s as u64) { hm_put(in_wl, s as u64, 1); wl.push(s); }
            }
        }
        dtu_flush();
        if ever || made2 {
            if cgp_eliminate_fall_through(fv) { made2 = true; }
        }
        if made2 { ever = true; }
    }
    // simplifyOffsetableRelocate (DisableGCOpts is false): statepoints
    var sps: i32[>..<] = [];
    // GCStatepointInst: a call or an invoke of gc.statepoint
    each_inst(fv) { i => if is_callbase(i) && call_iid(i) == IID_experimental_gc_statepoint { sps.push(i); } };
    for sp in sps { if cgp_simplify_offsetable_relocate(sp) { ever = true; } }
    if cgp_place_dbg_values(fv) { ever = true; }
    if cgp_place_pseudo_probes(fv) { ever = true; }
    return ever;
}

// computeBaseDerivedRelocateMap + simplifyOffsetableRelocate(I): relocates of a GEP with small constant indices
// off a relocated base become a GEP off the relocated base.
fn cgp_simplify_offsetable_relocate(sp: i32) -> bool {
    var all: i32[>..<] = [];
    var u = vals[sp].first_use;
    while u >= 0 {
        let us = uses[u].user;
        if is_inst(us) && iop(us) == OP_CALL && inst_iid(us) == IID_experimental_gc_relocate { all.push(us); }
        u = uses[u].next;
    }
    if all.len < 2 { return false; }
    // RelocateIdxMap: MapVector<(base idx, derived idx), first relocate>
    var keys: i64[>..<] = [];
    var firsts: i32[>..<] = [];
    for r in all {
        let k = (cgp_gc_base_idx(r) << 32) | cgp_gc_derived_idx(r);
        if position(keys, k) < 0 { keys.push(k); firsts.push(r); }
    }
    // RelocateInstMap: MapVector<base relocate, targets>
    var bases: i32[>..<] = [];
    var tstart: i64[>..<] = [];
    var tlist: i32[>..<] = [];
    var towner: i32[>..<] = [];
    for n in keys.len {
        let b = keys[n] >> 32;
        let d = keys[n] & 0xffffffff;
        if b == d { continue; }
        let bi = position(keys, (b << 32) | b);
        if bi < 0 { continue; }
        if position(bases, firsts[bi]) < 0 { bases.push(firsts[bi]); }
        tlist.push(firsts[n]);
        towner.push(firsts[bi]);
    }
    if bases.len == 0 { return false; }
    var made = false;
    for rb in bases {
        var targets: i32[>..<] = [];
        for n in tlist.len { if towner[n] == rb { targets.push(tlist[n]); } }
        made = cgp_simplify_relocates_off_a_base(rb, targets);
    }
    return made;
}
fn cgp_gc_base_idx(r: i32) -> i64 { cint_lo(op(r, 1)) as! i64 }
fn cgp_gc_derived_idx(r: i32) -> i64 { cint_lo(op(r, 2)) as! i64 }

// getGEPSmallConstantIntOffsetV
fn cgp_gep_small_const_offsets(g: i32) -> bool {
    for k in 1..nops(g) {
        let o = op(g, k);
        if !is_cint(o) || ty_bits(vals[o].ty as i32) > 64 || cint_lo(o) > 20 { return false; }
    }
    return true;
}

// simplifyRelocatesOffABase
fn cgp_simplify_relocates_off_a_base(rb: i32, targets: const i32[:]) -> bool {
    var made = false;
    var r = first_insertion_pt(inst_parent(rb));
    while r != rb {
        if iop(r) == OP_CALL && inst_iid(r) == IID_experimental_gc_relocate && gc_statepoint_of(r) == gc_statepoint_of(rb)
            && cgp_gc_base_idx(r) == cgp_gc_base_idx(rb) {
            inst_move_before(rb, r);
            made = true;
            break;
        }
        r = inst_next(r);
    }
    for tr in targets {
        if cgp_gc_base_idx(tr) == cgp_gc_derived_idx(tr) { continue; }
        if inst_parent(rb) != inst_parent(tr) { continue; }
        let base = gc_ptr_operand(tr, 1);
        let derived = gc_ptr_operand(tr, 2);
        if !(derived >= 0 && is_inst(derived) && iop(derived) == OP_GEP) || op(derived, 0) != base { continue; }
        if !cgp_gep_small_const_offsets(derived) { continue; }
        let at = inst_next(rb);
        let dl = inst_get_md(tr, MDK_DBG);
        var arb = rb;
        if vals[rb].ty != vals[base].ty {
            arb = create_inst(OP_BITCAST, vals[base].ty as i32, [rb]);
            inst_insert_before(arb, at);
            if dl >= 0 { inst_set_md(arb, MDK_DBG, dl); }
        }
        var idxs: i32[>..<] = [];
        for k in 1..nops(derived) { idxs.push(op(derived, k)); }
        var opsv: i32[>..<] = [];
        opsv.push(arb);
        for x in idxs { opsv.push(x); }
        let g = create_inst(OP_GEP, gep_ret_type(arb, idxs), opsv);
        insts[inst_of(g)].ty2 = insts[inst_of(derived)].ty2;
        inst_insert_before(g, at);
        if dl >= 0 { inst_set_md(g, MDK_DBG, dl); }
        cu_take_name(g, tr);
        var rep = g;
        if vals[g].ty != vals[tr].ty {
            rep = create_inst(OP_BITCAST, vals[tr].ty as i32, [g]);
            inst_insert_before(rep, at);
            if dl >= 0 { inst_set_md(rep, MDK_DBG, dl); }
        }
        rauw(tr, rep);
        inst_erase_from_parent(tr);
        made = true;
    }
    return made;
}

fn cgp_reset_loop_info(fv: i32) {
    dtu_get_dt();
    li_invalidate(fv);
    li_get(fv);
}

// -profile-guided-section-prefix (default on)
fn cgp_section_prefix(fv: i32) {
    if !flag_bool("profile-guided-section-prefix", true) { return; }
    if func_has_fn_attr(fv, AK_Hot) || cgp_psi_function_hot_in_call_graph(fv) { cgp_set_section_prefix(fv, "hot"); }
    else if cgp_psi_function_cold_in_call_graph(fv) || func_has_fn_attr(fv, AK_Cold) { cgp_set_section_prefix(fv, "unlikely"); }
    else if flag_bool("profile-unknown-in-special-section", false) && psi_has_partial_sample_profile() {
        // isFunctionHotnessUnknown: no entry count
        let ok, c = fn_entry_count(fv);
        if !ok { cgp_set_section_prefix(fv, "unknown"); }
    }
}
// ProfileSummaryInfo::getTotalCallCount<Function>: only with a sample profile
fn cgp_psi_total_call_count(fv: i32) -> bool, u64 {
    if !psi_has_sample_profile() { return false, 0; }
    var total: u64 = 0;
    each_inst(fv) { i =>
        if iop(i) == OP_CALL || iop(i) == OP_INVOKE {
            let ok, c = psi_profile_count(i, false);
            if ok { total += c; }
        }
    };
    return true, total;
}
// ProfileSummaryInfo::isFunctionHotInCallGraph(F, BFI)
fn cgp_psi_function_hot_in_call_graph(fv: i32) -> bool {
    if !psi_has_summary { return false; }
    let eok, ec = fn_entry_count(fv);
    if eok && psi_is_hot_count(ec) { return true; }
    let tok, tc = cgp_psi_total_call_count(fv);
    if tok && psi_is_hot_count(tc) { return true; }
    var b = func_first_block(fv);
    while b >= 0 {
        let ok, c = bfi_block_profile_count(b);
        if ok && psi_is_hot_count(c) { return true; }
        b = block_next(b);
    }
    return false;
}
// ProfileSummaryInfo::isFunctionColdInCallGraph(F, BFI)
fn cgp_psi_function_cold_in_call_graph(fv: i32) -> bool {
    if !psi_has_summary { return false; }
    let eok, ec = fn_entry_count(fv);
    if eok && !psi_is_cold_count(ec) { return false; }
    let tok, tc = cgp_psi_total_call_count(fv);
    if tok && !psi_is_cold_count(tc) { return false; }
    var b = func_first_block(fv);
    while b >= 0 {
        let ok, c = bfi_block_profile_count(b);
        if !(ok && psi_is_cold_count(c)) { return false; }
        b = block_next(b);
    }
    return true;
}
// GlobalObject::setSectionPrefix: !section_prefix !{!"section_prefix", !"<prefix>"}
fn cgp_set_section_prefix(fv: i32, prefix: const u8[:]) {
    let k = md_kind_id("section_prefix");
    let old = func_get_md(fv, k);
    if old >= 0 && mds[old].nops == 2 {
        let p = md_op(old, 1);
        if p >= 0 && mds[p].kind == MK_STRING && sbytes(mds[p].extra) == prefix { return; }
    }
    let node = md_get(MK_TUPLE, -1, [md_string("section_prefix"), md_string(prefix)], false);
    glob_set_md(fv, k, node);
}

fn cgp_func_nblocks(fv: i32) -> i64 {
    var n: i64 = 0;
    var b = func_first_block(fv);
    while b >= 0 { n++; b = block_next(b); }
    return n;
}

// Instruction::deleteValue of a detached (removed) instruction
fn cgp_delete_value(i: i32) {
    // ~Value: ValueAsMetadata::handleDeletion (a debug record still using it gets poison)
    if i < val_vam.len && val_vam[i] >= 0 { vam_handle_deletion(i); }
    drop_all_refs(i);
    val_set_dead(i);
}

// eliminateAssumptions
fn cgp_eliminate_assumptions(fv: i32) -> bool {
    var made = false;
    var bb = func_first_block(fv);
    while bb >= 0 {
        cgp_cur = block_first(bb);
        while cgp_cur >= 0 {
            let i = cgp_cur;
            cgp_cur = inst_next(cgp_cur);
            if inst_iid(i) == IID_assume {
                made = true;
                let operand = op(i, 0);
                inst_erase_from_parent(i);
                let mark = wvh_mark();
                let h = cgp_iter_handle();
                cu_recursively_delete_dead(operand);
                cgp_iter_check(h, bb);
                wvh_release(mark);
            }
        }
        bb = block_next(bb);
    }
    return made;
}

// eliminateFallThrough
fn cgp_eliminate_fall_through(fv: i32) -> bool {
    var changed = false;
    var preds: i32[>..<] = [];
    let entry = func_first_block(fv);
    var bb = block_next(entry);
    while bb >= 0 {
        let nx = block_next(bb);
        if dtu_is_bb_pending_deletion(bb) { bb = nx; continue; }
        let sp = single_pred(bb);
        if sp < 0 || sp == bb || cu_has_address_taken(bb) { bb = nx; continue; }
        if iop(block_terminator(sp)) == OP_BR {
            changed = true;
            cgp_merge_block_into_predecessor(bb);
            if cgp_pos(preds, sp) < 0 { preds.push(sp); }
            if cgp_huge { cgp_fresh_insert(sp); hm_del(cgp_fresh, bb as u64); }
        }
        bb = nx;
    }
    for p in preds {
        if !dtu_is_bb_pending_deletion(p) { remove_redundant_dbg_instrs(p); }
    }
    return changed;
}

// MergeBlockIntoPredecessor(BB, DTU, LI)
fn cgp_merge_block_into_predecessor(bb: i32) -> bool {
    let in_loop = li_loop_for(bb) >= 0;
    let ok = cu_merge_block_into_predecessor(bb);
    if ok && in_loop { li_remove_block(bb); }
    return ok;
}

// findDestBlockOfMergeableEmptyBlock
fn cgp_find_dest_of_mergeable_empty_block(bb: i32) -> i32 {
    let bi = block_terminator(bb);
    if iop(bi) != OP_BR { return -1; }
    let pv = inst_prev(bi);
    if pv >= 0 && iop(pv) != OP_PHI { return -1; }
    let dest = term_succ(bi, 0);
    if dest == bb { return -1; }
    if !cgp_can_merge_blocks(bb, dest) { return -1; }
    return dest;
}

// DeleteDeadPHIs(BB, TLI, nullptr, KnownNonDeadPHIs) with RecursivelyDeleteDeadPHINode (Local.cpp)
fn cgp_delete_dead_phis(bb: i32, known: HMap&) -> bool {
    let mark = wvh_mark();
    var hs: i32[>..<] = [];
    var p = block_first(bb);
    while p >= 0 && iop(p) == OP_PHI { hs.push(wvh_new(p, WVH_WEAK_TRACKING)); p = inst_next(p); }
    var changed = false;
    for h in hs {
        let v = wvh_get(h);
        if v >= 0 && is_phi(v) {
            let c = cgp_recursively_delete_dead_phi(v, known);
            if c { changed = true; hm_clear(known); }
        }
    }
    wvh_release(mark);
    return changed;
}

// areAllUsesEqual(I)
fn cgp_all_uses_equal(i: i32) -> bool {
    let u = vals[i].first_use;
    if u < 0 { return true; }
    let first = uses[u].user;
    var w = uses[u].next;
    while w >= 0 { if uses[w].user != first { return false; } w = uses[w].next; }
    return true;
}

fn cgp_recursively_delete_dead_phi(pn: i32, known: HMap&) -> bool {
    var visited = hm_new();
    var vphis: i32[>..<] = [];
    var i = pn;
    while cgp_all_uses_equal(i) && !inst_may_have_side_effects(i) {
        if vals[i].first_use < 0 { return cu_recursively_delete_dead(i); }
        if hm_has(visited, i as u64) {
            rauw(i, c_poison(vals[i].ty));
            cu_recursively_delete_dead(i);
            return true;
        }
        hm_put(visited, i as u64, 1);
        if iop(i) == OP_PHI {
            if hm_has(known, i as u64) { break; }
            vphis.push(i);
        }
        i = uses[vals[i].first_use].user;
    }
    for v in vphis { hm_put(known, v as u64, 1); }
    return false;
}

// eliminateMostlyEmptyBlocks: returns (changed, ResetLI)
fn cgp_eliminate_mostly_empty_blocks(fv: i32) -> bool, bool {
    var preheaders = hm_new();
    var ll: i32[>..<] = [];
    for k in li_ntop(fv) { ll.push(li_top(fv, k)); }
    while ll.len > 0 {
        let l = ll.pop();
        for k in loop_nsubs(l) { ll.push(loop_sub(l, k)); }
        let ph = loop_preheader(l);
        if ph >= 0 { hm_put(preheaders, ph as u64, 1); }
    }
    var reset_li = false;
    var made = false;
    var known = hm_new();
    let entry = func_first_block(fv);
    if !flag_bool("disable-cgp-delete-phis", false) {
        var bb = block_next(entry);
        while bb >= 0 {
            let nx = block_next(bb);
            if cgp_delete_dead_phis(bb, known) { made = true; }
            bb = nx;
        }
    }
    var bb = block_next(entry);
    while bb >= 0 {
        let nx = block_next(bb);
        if dtu_is_bb_pending_deletion(bb) { bb = nx; continue; }
        let dest = cgp_find_dest_of_mergeable_empty_block(bb);
        if dest < 0 || !cgp_is_merging_empty_block_profitable(bb, dest, hm_has(preheaders, bb as u64)) { bb = nx; continue; }
        if cgp_eliminate_mostly_empty_block(bb) { reset_li = true; }
        made = true;
        bb = nx;
    }
    return made, reset_li;
}

fn cgp_succ_contains(b: i32, x: i32) -> bool {
    let t = block_terminator(b);
    for k in term_nsucc(t) { if term_succ(t, k) == x { return true; } }
    return false;
}

// BasicBlock::getFirstNonPHIOrDbg(SkipPseudoOp = true)
fn cgp_first_non_phi_or_dbg(bb: i32) -> i32 {
    var i = block_first(bb);
    while i >= 0 {
        if iop(i) != OP_PHI && !(iop(i) == OP_CALL && inst_iid(i) == IID_pseudoprobe) { return i; }
        i = inst_next(i);
    }
    return -1;
}

// isMergingEmptyBlockProfitable
fn cgp_is_merging_empty_block_profitable(bb: i32, dest: i32, is_preheader: bool) -> bool {
    if !flag_bool("disable-preheader-protect", false) && is_preheader {
        let sp = single_pred(bb);
        if !(sp >= 0 && cgp_single_succ(sp) >= 0) { return false; }
    }
    var bad = false;
    each_pred(bb) { p =>
        if !bad && iop(block_terminator(p)) == OP_CALLBR && cgp_succ_contains(p, dest) { bad = true; }
    };
    if bad { return false; }
    let pred = cgp_unique_pred(bb);
    if pred < 0 { return true; }
    let pt = iop(block_terminator(pred));
    if pt != OP_SWITCH && pt != OP_INDIRECTBR { return true; }
    if block_terminator(bb) != cgp_first_non_phi_or_dbg(bb) { return true; }
    if iop(block_first(dest)) != OP_PHI { return true; }
    // SameIncomingValueBBs (a SmallPtrSet: only membership and the sum over it matter)
    var same: i32[>..<] = [];
    each_pred(dest) { dp =>
        if dp != bb {
            var all = true;
            var p = block_first(dest);
            while p >= 0 && iop(p) == OP_PHI {
                if phi_value_for_block(p, bb) != phi_value_for_block(p, dp) { all = false; break; }
                p = inst_next(p);
            }
            if all && cgp_pos(same, dp) < 0 { same.push(dp); }
        }
    };
    if cgp_pos(same, pred) >= 0 { return true; }
    let pred_freq = bfi_freq(pred);
    var bb_freq = bfi_freq(bb);
    for sv in same {
        if cgp_unique_pred(sv) == pred && dest == cgp_find_dest_of_mergeable_empty_block(sv) {
            let s = bb_freq + bfi_freq(sv);
            bb_freq = if s < bb_freq { 0xFFFFFFFFFFFFFFFF } else { s };
        }
    }
    // BlockFrequency::mul(FreqRatioToSkipMerge = 2): nullopt on overflow
    let ratio = flag_int("cgp-freq-ratio-to-skip-merge", 2) as u64;
    if ratio != 0 && bb_freq > 0xFFFFFFFFFFFFFFFF / ratio { return true; }
    return pred_freq <= bb_freq * ratio;
}

// canMergeBlocks
fn cgp_can_merge_blocks(bb: i32, dest: i32) -> bool {
    var pn = block_first(bb);
    while pn >= 0 && iop(pn) == OP_PHI {
        var u = vals[pn].first_use;
        while u >= 0 {
            let ui = uses[u].user;
            if inst_parent(ui) != dest || iop(ui) != OP_PHI { return false; }
            for k in nops(ui) {
                let iv = op(ui, k);
                if is_inst(iv) && inst_parent(iv) == bb && inst_parent(iv) != phi_block(ui, k) { return false; }
            }
            u = uses[u].next;
        }
        pn = inst_next(pn);
    }
    let dpn = block_first(dest);
    if dpn < 0 || iop(dpn) != OP_PHI { return true; }
    var bb_preds: i32[>..<] = [];
    let bpn = block_first(bb);
    if bpn >= 0 && iop(bpn) == OP_PHI {
        for k in nops(bpn) { bb_preds.push(phi_block(bpn, k)); }
    } else {
        each_pred(bb) { p => bb_preds.push(p); };
    }
    for i in nops(dpn) {
        let pred = phi_block(dpn, i);
        if cgp_pos(bb_preds, pred) >= 0 {
            var p = block_first(dest);
            while p >= 0 && iop(p) == OP_PHI {
                let v1 = phi_value_for_block(p, pred);
                var v2 = phi_value_for_block(p, bb);
                if is_phi(v2) && inst_parent(v2) == bb { v2 = phi_value_for_block(v2, pred); }
                if v1 != v2 { return false; }
                p = inst_next(p);
            }
        }
    }
    return true;
}

// eliminateMostlyEmptyBlock: returns true if LoopInfo must be recomputed
fn cgp_eliminate_mostly_empty_block(bb: i32) -> bool {
    let bi = block_terminator(bb);
    let dest = term_succ(bi, 0);
    let sp = single_pred(dest);
    if sp >= 0 && sp != dest {
        cgp_merge_block_into_predecessor(dest);
        return false;
    }
    var p = block_first(dest);
    while p >= 0 && iop(p) == OP_PHI {
        let in_val = phi_remove_incoming_block(p, bb, false);
        if is_phi(in_val) && inst_parent(in_val) == bb {
            for k in nops(in_val) { phi_add_incoming(p, phi_value(in_val, k), phi_block(in_val, k)); }
        } else {
            let bpn = block_first(bb);
            if bpn >= 0 && iop(bpn) == OP_PHI {
                for k in nops(bpn) { phi_add_incoming(p, in_val, phi_block(bpn, k)); }
            } else {
                var ps: i32[>..<] = [];
                cu_preds(bb, ps);
                for pr in ps { phi_add_incoming(p, in_val, pr); }
            }
        }
        p = inst_next(p);
    }
    let mdk_loop = md_kind_id("llvm.loop");
    if inst_get_md(bi, mdk_loop) >= 0 {
        var ps: i32[>..<] = [];
        cu_preds(bb, ps);
        for pr in ps { inst_set_md(block_terminator(pr), mdk_loop, inst_get_md(bi, mdk_loop)); }
    }
    var ups: DTUpdate[>..<] = [];
    var seen: i32[>..<] = [];
    var pod: i32[>..<] = [];
    cu_preds(dest, pod);
    var ps: i32[>..<] = [];
    cu_preds(bb, ps);
    for pr in ps {
        if cgp_pos(pod, pr) < 0 && cgp_pos(seen, pr) < 0 {
            seen.push(pr);
            ups.push(DTUpdate { kind: DT_INSERT, from: pr, to: dest });
        }
    }
    seen.clear();
    for pr in ps {
        if cgp_pos(seen, pr) < 0 { seen.push(pr); ups.push(DTUpdate { kind: DT_DELETE, from: pr, to: bb }); }
    }
    ups.push(DTUpdate { kind: DT_DELETE, from: bb, to: dest });
    cu_block_rauw(bb, dest);
    dtu_apply_updates(ups);
    dtu_delete_bb(bb);
    return true;
}

// optimizeBlock: returns (changed, ModifiedDT)
fn cgp_optimize_block(bb: i32) -> bool, i64 {
    cgp_sunk_addrs_clear();
    var made = false;
    var mdt = CGP_NOT_MODIFY_DT;
    var again = true;
    while again {
        cgp_cur = block_first(bb);
        cgp_cur_bb = bb;
        mdt = CGP_NOT_MODIFY_DT;
        while cgp_cur >= 0 {
            let i = cgp_cur;
            cgp_cur = inst_next(cgp_cur);
            let c, m = cgp_optimize_inst(i);
            if c { made = true; }
            if m != CGP_NOT_MODIFY_DT {
                // a huge function goes back to the block's head instead of the function's
                mdt = m;
                if cgp_huge { break; }
                return true, m;
            }
        }
        again = mdt == CGP_MODIFY_INST_DT;
    }
    var mbr = true;
    while mbr {
        mbr = false;
        var i = block_last(bb);
        while i >= 0 {
            let pv = inst_prev(i);
            if cgp_make_bit_reverse(i) { mbr = true; made = true; break; }
            i = pv;
        }
    }
    let c2, m2 = cgp_dup_ret_to_enable_tail_call_opts(bb);
    if c2 { made = true; }
    return made, m2;
}

// optimizeInst: returns (changed, ModifiedDT)
recursive fn cgp_optimize_inst(i: i32) -> bool, i64 {
    var any = cgp_fixup_dbg_records_on_inst(i);
    if cgp_is_inserted(i) { return any, CGP_NOT_MODIFY_DT; }
    let o = iop(i);
    if o == OP_PHI {
        let v = cgp_simplify_phi(i);
        if v >= 0 {
            cgp_large_offset_gep_erase(i);
            cgp_rauw(i, v);
            inst_erase_from_parent(i);
            return true, CGP_NOT_MODIFY_DT;
        }
        return any, CGP_NOT_MODIFY_DT;
    }
    if is_cast_op(o) {
        if is_constant(op(i, 0)) { return any, CGP_NOT_MODIFY_DT; }
        if cgp_optimize_noop_copy_expression(i) { return true, CGP_NOT_MODIFY_DT; }
        if (o == OP_UITOFP || o == OP_SITOFP || o == OP_FPTOUI || o == OP_TRUNC) && cgp_tl_optimize_extend_or_truncate_conversion(i) {
            return true, CGP_NOT_MODIFY_DT;
        }
        if o == OP_ZEXT || o == OP_SEXT {
            if tl_type_action(x86_value_type(vals[i].ty, false)) == TA_EXPAND {
                return cgp_sink_cast(i), CGP_NOT_MODIFY_DT;
            }
            if cgp_tl_optimize_extend_or_truncate_conversion(i) { return true, CGP_NOT_MODIFY_DT; }
            let ni, made = cgp_optimize_ext(i);
            let eu = cgp_optimize_ext_uses(ni);
            return made || eu, CGP_NOT_MODIFY_DT;
        }
        return any, CGP_NOT_MODIFY_DT;
    }
    if o == OP_ICMP || o == OP_FCMP {
        let c, m = cgp_optimize_cmp(i);
        if c { return true, m; }
    }
    if o == OP_UREM {
        if cgp_optimize_urem(i) { return true, CGP_NOT_MODIFY_DT; }
    }
    if o == OP_LOAD {
        inst_erase_md(i, md_kind_id("invariant.group"));
        var modified = cgp_optimize_load_ext(i);
        if cgp_optimize_memory_inst(i, op(i, 0), vals[i].ty, ptr_as(vals[op(i, 0)].ty)) { modified = true; }
        return modified, CGP_NOT_MODIFY_DT;
    }
    if o == OP_STORE {
        if cgp_split_merged_val_store(i) { return true, CGP_NOT_MODIFY_DT; }
        inst_erase_md(i, md_kind_id("invariant.group"));
        return cgp_optimize_memory_inst(i, op(i, 1), vals[op(i, 0)].ty, ptr_as(vals[op(i, 1)].ty)), CGP_NOT_MODIFY_DT;
    }
    if o == OP_ATOMICRMW {
        return cgp_optimize_memory_inst(i, op(i, 0), vals[i].ty, ptr_as(vals[op(i, 0)].ty)), CGP_NOT_MODIFY_DT;
    }
    if o == OP_CMPXCHG {
        return cgp_optimize_memory_inst(i, op(i, 0), vals[op(i, 1)].ty, ptr_as(vals[op(i, 0)].ty)), CGP_NOT_MODIFY_DT;
    }
    if o == OP_AND && flag_bool("enable-andcmp-sinking", true) && cgp_sink_and_cmp0_expression(i) {
        return true, CGP_NOT_MODIFY_DT;
    }
    // OptimizeExtractBits needs TLI->hasExtractBitsInsn(): false on X86
    if o == OP_GEP {
        if cgp_gep_has_all_zero_indices(i) {
            let nc = create_inst(OP_BITCAST, vals[i].ty, [op(i, 0)]);
            inst_insert_before(nc, i);
            set_name_from(nc, i);
            let dl = inst_get_md(i, 0);
            if dl >= 0 { inst_set_md(nc, 0, dl); } else { inst_erase_md(nc, 0); }
            cgp_rauw(i, nc);
            cgp_recursively_delete_dead_gep(i);
            let c, m = cgp_optimize_inst(nc);
            return true, m;
        }
        if cgp_try_unmerging_geps_across_indirectbr(i) { return true, CGP_NOT_MODIFY_DT; }
    }
    if o == OP_FREEZE {
        let c0 = op(i, 0);
        var cmpi: i32 = -1;
        if is_inst(c0) && iop(c0) == OP_ICMP { cmpi = c0; }
        else if is_inst(c0) && iop(c0) == OP_FCMP && insts[inst_of(c0)].fmf == 0 { cmpi = c0; }
        if cmpi >= 0 && cgp_one_use(cmpi) {
            let a = op(cmpi, 0);
            let b = op(cmpi, 1);
            let k0 = cgp_is_simple_const(a);
            let k1 = cgp_is_simple_const(b);
            if k0 || k1 {
                if !k0 || !k1 {
                    let f = create_inst(OP_FREEZE, vals[if k0 { b } else { a }].ty, [if k0 { b } else { a }]);
                    inst_insert_before(f, cmpi);
                    cu_take_name(f, i);
                    set_op(cmpi, if k0 { 1 } else { 0 }, f);
                }
                cgp_rauw(i, cmpi);
                inst_erase_from_parent(i);
                return true, CGP_NOT_MODIFY_DT;
            }
        }
        return any, CGP_NOT_MODIFY_DT;
    }
    if cgp_try_to_sink_free_operands(i) { return true, CGP_NOT_MODIFY_DT; }
    if o == OP_SHL || o == OP_LSHR || o == OP_ASHR { return cgp_optimize_shift_inst(i), CGP_NOT_MODIFY_DT; }
    if o == OP_CALL { return cgp_optimize_call_inst(i); }
    if o == OP_SELECT { return cgp_optimize_select_inst(i); }
    if o == OP_SHUFFLEVECTOR { return cgp_optimize_shuffle_vector_inst(i), CGP_NOT_MODIFY_DT; }
    if o == OP_SWITCH { return cgp_optimize_switch_inst(i), CGP_NOT_MODIFY_DT; }
    if o == OP_EXTRACTELEMENT { return cgp_optimize_extract_element_inst(i), CGP_NOT_MODIFY_DT; }
    if o == OP_CONDBR { return cgp_optimize_branch(i), CGP_NOT_MODIFY_DT; }
    return any, CGP_NOT_MODIFY_DT;
}

fn cgp_pos(xs: i32[>..<]&, v: i32) -> i64 { for x, i in xs { if x == v { return i; } } return -1; }
// BasicBlock::getUniquePredecessor
fn cgp_unique_pred(bb: i32) -> i32 {
    var r: i32 = -1;
    var ok = true;
    each_pred(bb) { p => if ok { if r < 0 { r = p; } else if r != p { ok = false; } } };
    return if ok { r } else { -1 };
}
// BasicBlock::getSingleSuccessor
fn cgp_single_succ(bb: i32) -> i32 {
    let t = block_terminator(bb);
    if t < 0 { return -1; }
    return if term_nsucc(t) == 1 { term_succ(t, 0) } else { -1 };
}
fn cgp_one_use(v: i32) -> bool { let u = vals[v].first_use; u >= 0 && uses[u].next < 0 }
fn cgp_is_simple_const(v: i32) -> bool {
    let k = vals[v].kind;
    return (k == VK_CINT || k == VK_CFP || k == VK_CNULL) && !ty_is_vector(vals[v].ty);
}

// GetElementPtrInst::hasAllZeroIndices: every index a zero ConstantInt (a vector zeroinitializer is not one)
fn cgp_gep_has_all_zero_indices(g: i32) -> bool {
    for k in 1..nops(g) {
        let x = op(g, k);
        if !(vals[x].kind == VK_CINT && !ty_is_vector(vals[x].ty) && ap_is_zero(ci_ap(x))) { return false; }
    }
    return true;
}

// simplifyInstruction(P, {DL, TLInfo}) for a PHI
fn cgp_simplify_phi(p: i32) -> i32 {
    let sdt = sq_no_dt; let sac = sq_no_ac; let sc = kb_cxt;
    sq_no_dt = true; sq_no_ac = true; kb_cxt = -1;
    let v = simplify_instruction(p);
    sq_no_dt = sdt; sq_no_ac = sac; kb_cxt = sc;
    return v;
}

// RecursivelyDeleteTriviallyDeadInstructions(GEPI, TLInfo, nullptr, removeAllAssertingVHReferences)
fn cgp_recursively_delete_dead_gep(g: i32) {
    cgp_large_offset_gep_erase(g);
    cu_recursively_delete_dead(g);
}

// makeBitReverse
fn cgp_make_bit_reverse(i: i32) -> bool {
    if !ty_is_int(vals[i].ty) { return false; }
    if !tl_legal_or_custom(XISD_BITREVERSE, x86_value_type(vals[i].ty, true)) { return false; }
    if !ic::recognize_bswap_or_bitreverse_idiom(i, false, true) { return false; }
    let last = ic::bp_inserted[ic::bp_inserted.len - 1];
    cgp_rauw(i, last);
    cgp_large_offset_gep_erase(i);
    cu_recursively_delete_dead(i);
    return true;
}
