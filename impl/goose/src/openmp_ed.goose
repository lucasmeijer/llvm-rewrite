// AAExecutionDomain: a port of AAExecutionDomainFunction of llvm/lib/Transforms/IPO/OpenMPOpt.cpp (initialize,
// updateImpl, handleCallees, mergeInPredecessor, isInitialThreadOnlyEdge, manifest, the query interface), with
// AA::isPotentiallyAffectedByBarrier of llvm/lib/Transforms/IPO/Attributor.cpp and AANoSync::isAlignedBarrier of
// llvm/lib/Transforms/IPO/AttributorAttributes.cpp.
//
// An ExecutionDomainTy is a row of `edvs` (flags + two pool vectors: AlignedBarriers, EncounteredAssumes; both are
// SmallPtrSets in LLVM, only membership-tested and merged). -1 stands for a default-constructed one (a lookup of a
// missing key). One `EDE` per AA (aas[i].x): BEDMap (block + 1 -> edv; key 0 is nullptr, the function), CEDMap
// ((call << 1 | direction) -> edv), InterProceduralED, AlignedBarriers (SetVector), NonNoOpFences, the RPOT.
import std;
import ir;
import irutil;
import calls;
import instinfo;
import gen_iids;
import gen_omp_kinds;
import memloc;
import memintr;
import coro_sci;
import attributor;
import attributor_query;
import attributor_aas;
import attributor_dead;
import attributor_memory;
import attributor_pi;
import attributor_pv;
import attributor_reach;
import attributor_cleanup;
import openmp_opt;

let EDF_INIT_THREAD: u8 = 1;       // IsExecutedByInitialThreadOnly
let EDF_REACHED_FROM: u8 = 2;      // IsReachedFromAlignedBarrierOnly
let EDF_REACHING: u8 = 4;          // IsReachingAlignedBarrierOnly
let EDF_NONLOCAL: u8 = 8;          // EncounteredNonLocalSideEffect
struct EDV { f: u8, ab: i32, asm_: i32 }
var edvs: EDV[>..];
struct EDE { bed: u32, ced: u32, ipd: i32, barriers: i32, fences: u32, rpo: i32 }
var edes: EDE[>..];
fn ed_reset() { edvs.clear(); edes.clear(); }

fn edv_new() -> i32 { let a = av_new(); let b = av_new(); let k = edvs.len as i32; edvs.push(EDV { f: 7, ab: a, asm_: b }); return k; }
fn edv_copy(e: i32) -> i32 {
    let n = edv_new();
    if e >= 0 { edvs[n].f = edvs[e].f; av_copy(edvs[n].ab, edvs[e].ab); av_copy(edvs[n].asm_, edvs[e].asm_); }
    return n;
}
fn edv_has(e: i32, b: u8) -> bool { if e < 0 { return b != EDF_NONLOCAL; } return (edvs[e].f & b) != 0; }
fn edv_set(e: i32, b: u8, v: bool) { if v { edvs[e].f = edvs[e].f | b; } else { edvs[e].f = edvs[e].f & ~b; } }
// setAndRecord
fn edv_set_and_record(e: i32, b: u8, v: bool) -> bool { let eq = edv_has(e, b) == v; edv_set(e, b, v); return !eq; }
fn edv_clear_sets(e: i32) { av_clear(edvs[e].ab); av_clear(edvs[e].asm_); }

fn ed_bed(i: i32, bb: i32) -> i32 {
    let m = edes[aas[i].x].bed;
    let k = ah_get(m, (bb + 1) as u64, -1) as i32;
    if k >= 0 { return k; }
    let n = edv_new();
    ah_set(m, (bb + 1) as u64, n as i64);
    return n;
}
fn ed_bed_lookup(i: i32, bb: i32) -> i32 { ah_get(edes[aas[i].x].bed, (bb + 1) as u64, -1) as i32 }
fn ed_ced_key(cb: i32, post: bool) -> u64 { ((cb as u64) << 1) | (if post { 1 } else { 0 }) }
fn ed_ced(i: i32, cb: i32, post: bool) -> i32 {
    let m = edes[aas[i].x].ced;
    let k = ah_get(m, ed_ced_key(cb, post), -1) as i32;
    if k >= 0 { return k; }
    let n = edv_new();
    ah_set(m, ed_ced_key(cb, post), n as i64);
    return n;
}
fn ed_ced_lookup(i: i32, cb: i32, post: bool) -> i32 { ah_get(edes[aas[i].x].ced, ed_ced_key(cb, post), -1) as i32 }

fn ed_construct(i: i32) {
    aas[i].x = edes.len as i32;
    let ipd = edv_new();
    let b = av_new();
    let r = av_new();
    edes.push(EDE { bed: ah_new_map(), ced: ah_new_map(), ipd: ipd, barriers: b, fences: ah_new_map(), rpo: r });
}
// initialize: the RPOT of the function
fn ed_initialize(i: i32) {
    let f = irp_anchor_scope(aas[i].pos);
    var order: i32[>..<] = [];
    cor_rpo(f, order);
    let h = edes[aas[i].x].rpo;
    for b in order { av_push(h, b as i64); }
}

// the query interface
fn ed_is_executed_by_initial_thread_only(i: i32, bb: i32) -> bool {
    if !aa_is_valid(i) { return false; }
    return edv_has(ed_bed_lookup(i, bb), EDF_INIT_THREAD);
}
fn ed_is_no_op_fence(i: i32, fi: i32) -> bool { aa_is_valid(i) && !ah_has(edes[aas[i].x].fences, fi as u64) }
fn ed_is_aligned_barrier_member(i: i32, cb: i32) -> bool { av_has(edes[aas[i].x].barriers, cb as i64) }
// isExecutedInAlignedRegion
fn ed_is_executed_in_aligned_region(i: i32, x: i32) -> bool {
    if !aa_is_valid(i) { return false; }
    var forward_ok = true;
    var cur = x;
    while cur >= 0 {
        if is_callbase(cur) {
            if cur != x && ed_is_aligned_barrier_member(i, cur) { return true; }
            let e = ed_ced_lookup(i, cur, false);
            if e >= 0 {
                if !edv_has(e, EDF_REACHING) { forward_ok = false; }
                break;
            }
        }
        cur = inst_next(cur);
    }
    if cur < 0 && !edv_has(ed_bed_lookup(i, inst_parent(x)), EDF_REACHING) { forward_ok = false; }
    cur = x;
    while cur >= 0 {
        if is_callbase(cur) {
            if cur != x && ed_is_aligned_barrier_member(i, cur) { return true; }
            let e = ed_ced_lookup(i, cur, true);
            if e >= 0 {
                if edv_has(e, EDF_REACHED_FROM) { break; }
                return false;
            }
        }
        cur = inst_prev(cur);
    }
    if !forward_ok { return false; }
    if cur < 0 {
        let bb = inst_parent(x);
        if bb == func_entry(block_func(bb)) { return edv_has(ed_bed_lookup(i, -1), EDF_REACHED_FROM); }
        var all = true;
        each_pred(bb) { p => if !edv_has(ed_bed_lookup(i, p), EDF_REACHED_FROM) { all = false; } };
        if !all { return false; }
    }
    return true;
}

// mergeInPredecessorBarriersAndAssumptions
fn ed_merge_barriers_and_assumptions(ed: i32, pred: i32) {
    if pred < 0 { return; }
    for k in av_len(edvs[pred].asm_) { av_insert(edvs[ed].asm_, av_get(edvs[pred].asm_, k)); }
    for k in av_len(edvs[pred].ab) { av_insert(edvs[ed].ab, av_get(edvs[pred].ab, k)); }
}
// mergeInPredecessor
fn ed_merge_in_predecessor(ed: i32, pred: i32, initial_edge_only: bool) -> bool {
    var changed = false;
    if edv_set_and_record(ed, EDF_INIT_THREAD, initial_edge_only || (edv_has(pred, EDF_INIT_THREAD) && edv_has(ed, EDF_INIT_THREAD))) { changed = true; }
    if edv_set_and_record(ed, EDF_REACHED_FROM, edv_has(ed, EDF_REACHED_FROM) && edv_has(pred, EDF_REACHED_FROM)) { changed = true; }
    if edv_set_and_record(ed, EDF_NONLOCAL, edv_has(ed, EDF_NONLOCAL) || edv_has(pred, EDF_NONLOCAL)) { changed = true; }
    if edv_has(ed, EDF_REACHED_FROM) { ed_merge_barriers_and_assumptions(ed, pred); } else { edv_clear_sets(ed); }
    return changed;
}

// handleCallees
recursive fn ed_handle_callees(i: i32, entry_ed: i32) -> bool {
    let pairs = av_new();   // CallSiteEDs: (in, out) copies
    var uai = false;
    let f = irp_anchor_scope(aas[i].pos);
    let ok = atr_check_call_sites_of(f, true, i, uai, false) { acs =>
        var good = false;
        let eda = atr_get_aa(AAK_EXECUTION_DOMAIN, irp_function(inst_func(acs.cb)), i, DEP_OPTIONAL);
        if eda >= 0 && aa_is_valid(eda) {
            av_push(pairs, edv_copy(ed_ced_lookup(eda, acs.cb, false)) as i64);
            av_push(pairs, edv_copy(ed_ced_lookup(eda, acs.cb, true)) as i64);
            good = true;
        }
        good
    };
    var exit_reaching = true;
    if ok {
        for k in av_len(pairs) / 2 {
            ed_merge_in_predecessor(entry_ed, av_geti(pairs, 2 * k), false);
            exit_reaching = exit_reaching && edv_has(av_geti(pairs, 2 * k + 1), EDF_REACHING);
        }
    } else if omp_is_kernel(f) {
        edv_set(entry_ed, EDF_INIT_THREAD, false);
        edv_set(entry_ed, EDF_REACHED_FROM, true);
        edv_set(entry_ed, EDF_NONLOCAL, false);
        exit_reaching = false;
    } else {
        edv_set(entry_ed, EDF_INIT_THREAD, false);
        edv_set(entry_ed, EDF_REACHED_FROM, false);
        edv_set(entry_ed, EDF_NONLOCAL, true);
        exit_reaching = false;
    }
    var changed = false;
    let fn_ed = ed_bed(i, -1);
    if edv_set_and_record(fn_ed, EDF_REACHED_FROM, edv_has(fn_ed, EDF_REACHED_FROM) && edv_has(entry_ed, EDF_REACHED_FROM)) { changed = true; }
    if edv_set_and_record(fn_ed, EDF_REACHING, edv_has(fn_ed, EDF_REACHING) && exit_reaching) { changed = true; }
    if edv_set_and_record(fn_ed, EDF_INIT_THREAD, edv_has(entry_ed, EDF_INIT_THREAD)) { changed = true; }
    return changed;
}

// The kernel environment of a __kmpc_target_init call
fn omp_kernel_env_gv(init_cb: i32) -> i32 { atr_strip_pointer_casts(cb_arg(init_cb, 0)) }
fn omp_kernel_env(init_cb: i32) -> i32 { op(omp_kernel_env_gv(init_cb), 0) }
fn omp_kernel_env_config(env: i32) -> i32 { c_aggregate_element(env, 0) }
fn omp_kernel_env_config_field(env: i32, k: i64) -> i32 { c_aggregate_element(omp_kernel_env_config(env), k) }
let OMP_TGT_EXEC_MODE_GENERIC: i64 = 1;
let OMP_TGT_EXEC_MODE_SPMD: i64 = 2;
let OMP_TGT_EXEC_MODE_GENERIC_SPMD: i64 = 3;
let KE_USE_GENERIC_SM: i64 = 0;
let KE_MAY_USE_NESTED: i64 = 1;
let KE_EXEC_MODE: i64 = 2;
let KE_MIN_THREADS: i64 = 3;
let KE_MAX_THREADS: i64 = 4;
let KE_MIN_TEAMS: i64 = 5;
let KE_MAX_TEAMS: i64 = 6;

// CmpInst::isEquality: cmp_is_equality (simplifycfg.goose)
// isInitialThreadOnlyEdge
fn ed_is_initial_thread_only_edge(edge: i32, succ: i32) -> bool {
    if edge < 0 || iop(edge) != OP_CONDBR { return false; }
    if term_succ(edge, 0) != succ { return false; }
    let cmp = op(edge, 0);
    if !is_inst(cmp) || (iop(cmp) != OP_ICMP && iop(cmp) != OP_FCMP) { return false; }
    if !cmp_is_true_when_equal(insts[inst_of(cmp)].pred as i64) || !cmp_is_equality(cmp) { return false; }
    let c = op(cmp, 1);
    if vals[c].kind != VK_CINT { return false; }
    if cint_is_all_ones(c) {
        let cb = op(cmp, 0);
        if !is_inst(cb) || !is_callbase(cb) { return false; }
        if omp_call_if_regular_call(cb, OMPRTL___kmpc_target_init) < 0 { return false; }
        let mode = omp_kernel_env_config_field(omp_kernel_env(cb), KE_EXEC_MODE);
        return (cint_sext(mode) & OMP_TGT_EXEC_MODE_GENERIC) != 0;
    }
    if cint_is_zero(c) {
        let x = op(cmp, 0);
        let id = inst_iid(x);
        if id != 0 && (id == IID_nvvm_read_ptx_sreg_tid_x || id == IID_amdgcn_workitem_id_x) { return true; }
    }
    return false;
}
fn cint_is_all_ones(c: i32) -> bool { cint_sext(c) == -1 }

// hasFunctionEndAsUniqueSuccessor
fn ed_has_function_end_as_unique_successor(bb0: i32) -> bool {
    var bb = bb0;
    loop {
        if block_nsucc(bb) == 0 { return true; }
        let s = block_unique_successor(bb);
        if s < 0 { return false; }
        bb = s;
    }
    return false;
}
// AANoSync::isAlignedBarrier
fn omp_is_aligned_barrier(cb: i32, executed_aligned: bool) -> bool {
    let id = call_iid(cb);
    if id != 0 {
        if id == IID_nvvm_barrier_cta_sync_aligned_all || id == IID_nvvm_barrier_cta_sync_aligned_count ||
           id == IID_nvvm_barrier_cta_red_and_aligned_all || id == IID_nvvm_barrier_cta_red_and_aligned_count ||
           id == IID_nvvm_barrier_cta_red_or_aligned_all || id == IID_nvvm_barrier_cta_red_or_aligned_count ||
           id == IID_nvvm_barrier_cta_red_popc_aligned_all || id == IID_nvvm_barrier_cta_red_popc_aligned_count { return true; }
        if id == IID_amdgcn_s_barrier && executed_aligned { return true; }
    }
    return omp_call_has_assumption(cb, "ompx_aligned_barrier");
}
// hasAssumption(CallBase): the call site's or the called function's "llvm.assume" strings
fn omp_call_has_assumption(cb: i32, name: const u8[:]) -> bool {
    if atr_has_assumption(alist_fn(insts[inst_of(cb)].attrs), name) { return true; }
    let f = called_function(cb);
    if f >= 0 && atr_has_assumption(alist_fn(globs[glob_of(f)].attrs), name) { return true; }
    return false;
}

// AA::isPotentiallyAffectedByBarrier(A, Ptrs, QueryingAA, CtxI) for one pointer (-1: nullptr)
recursive fn omp_ptr_affected_by_barrier(p: i32, q: i32) -> bool {
    if p < 0 { return true; }
    let uo = atr_get_aa(AAK_UNDERLYING_OBJECTS, irp_value(p), q, DEP_OPTIONAL);
    if uo < 0 { return true; }
    let objs = av_new();
    uo_objects(uo, false, objs);
    for k in av_len(objs) { if !atr_is_assumed_thread_local_object(av_geti(objs, k), q) { return true; } }
    return false;
}
// AA::isPotentiallyAffectedByBarrier(A, I, QueryingAA)
recursive fn omp_inst_affected_by_barrier(x: i32, q: i32) -> bool {
    if !inst_may_have_side_effects(x) && !inst_may_read_memory(x) { return false; }
    var p1: i32 = -1;
    var p2: i32 = -2;   // none
    if mi_is_mem_intrinsic(x) {
        let d = ml_for_dest(x);
        if d.ptr < 0 { return true; }
        p1 = d.ptr;
        if mi_is_mem_transfer(x) {
            let s = ml_for_source(x);
            if s.ptr < 0 { return true; }
            if s.ptr != p1 { p2 = s.ptr; }
        }
    } else {
        let l = ml_get_or_none(x);
        if l.ptr < 0 { return true; }
        p1 = l.ptr;
    }
    if omp_ptr_affected_by_barrier(p1, q) { return true; }
    if p2 != -2 && omp_ptr_affected_by_barrier(p2, q) { return true; }
    return false;
}

// updateImpl: HandleAlignedBarrier
fn ed_handle_aligned_barrier(i: i32, cb: i32, ed: i32, changed: bool&) {
    if av_insert(edes[aas[i].x].barriers, cb as i64) { changed = true; }
    let cin = ed_ced(i, cb, false);
    if ed_merge_in_predecessor(cin, ed, false) { changed = true; }
    edv_set(cin, EDF_REACHING, true);
    edv_set(ed, EDF_NONLOCAL, false);
    edv_set(ed, EDF_REACHED_FROM, true);
    edv_clear_sets(ed);
    av_insert(edvs[ed].ab, cb as i64);
    let cout = ed_ced(i, cb, true);
    if ed_merge_in_predecessor(cout, ed, false) { changed = true; }
}

recursive fn ed_update(i: i32) -> bool {
    var changed = false;
    let lv = atr_get_aa(AAK_IS_DEAD, aas[i].pos, i, DEP_OPTIONAL);
    let f = irp_anchor_scope(aas[i].pos);
    let entry_bb = func_entry(f);
    let is_kernel = omp_is_kernel(f);
    let sync_wl = av_new();
    let rpo = edes[aas[i].x].rpo;
    for ri in av_len(rpo) {
        let bb = av_geti(rpo, ri);
        let is_entry = bb == entry_bb;
        var ab_last = is_entry && is_kernel;
        var explicitly_aligned = is_entry && is_kernel;
        let ed = edv_new();
        if is_entry {
            if ed_handle_callees(i, ed) { changed = true; }
        } else {
            if lv >= 0 && dead_is_assumed_dead_bb(lv, bb) { continue; }
            let preds = av_new();
            each_pred(bb) { p => av_push(preds, p as i64); };
            for pk in av_len(preds) {
                let pb = av_geti(preds, pk);
                if lv >= 0 && dead_is_edge_dead(lv, pb, bb) { continue; }
                let ieo = ed_is_initial_thread_only_edge(block_terminator(pb), bb);
                ed_merge_in_predecessor(ed, ed_bed(i, pb), ieo);
            }
        }
        var x = block_first(bb);
        while x >= 0 {
            let cx = x;
            x = inst_next(x);
            var uai = false;
            if atr_is_assumed_dead_inst(cx, i, lv, uai, false, DEP_OPTIONAL, true) { continue; }
            let iid = inst_iid(cx);
            if iid != 0 {
                if iid == IID_assume { av_insert(edvs[ed].asm_, cx as i64); continue; }
                if atr_is_assume_like(cx) { continue; }
            }
            if iop(cx) == OP_FENCE {
                if !edv_has(ed, EDF_NONLOCAL) {
                    if edv_has(ed, EDF_REACHED_FROM) { continue; }
                    let ord = insts[inst_of(cx)].ord;
                    if ord == 0 || ord == 1 || ord == 2 || ord == 5 { continue; }
                }
                ah_set(edes[aas[i].x].fences, cx as u64, 1);
            }
            let cb = if is_callbase(cx) { cx } else { -1 };
            let no_sync = atr_is_no_sync_inst(cx, i);
            let is_ab = !no_sync && cb >= 0 && omp_is_aligned_barrier(cb, ab_last);
            ab_last = ab_last && no_sync;
            explicitly_aligned = explicitly_aligned && no_sync;
            if cb >= 0 {
                if is_ab {
                    ed_handle_aligned_barrier(i, cb, ed, changed);
                    ab_last = true;
                    explicitly_aligned = true;
                    continue;
                }
                if mi_is_mem_intrinsic(cx) {
                    if !edv_has(ed, EDF_NONLOCAL) && omp_inst_affected_by_barrier(cx, i) { edv_set(ed, EDF_NONLOCAL, true); }
                    if !no_sync { edv_set(ed, EDF_REACHED_FROM, false); av_push(sync_wl, cx as i64); }
                    continue;
                }
                let cin = ed_ced(i, cb, false);
                if ed_merge_in_predecessor(cin, ed, false) { changed = true; }
                let callee = called_function(cb);
                var handled = false;
                if !no_sync && callee >= 0 && !func_is_decl(callee) {
                    let eda = atr_get_aa(AAK_EXECUTION_DOMAIN, irp_function(callee), i, DEP_OPTIONAL);
                    if eda >= 0 && aa_is_valid(eda) {
                        let ced = edes[aas[eda].x].ipd;
                        let rf = edv_has(ced, EDF_REACHED_FROM);
                        edv_set(ed, EDF_REACHED_FROM, rf);
                        ab_last = rf;
                        if no_sync || !rf { if edv_has(ced, EDF_NONLOCAL) { edv_set(ed, EDF_NONLOCAL, true); } }
                        else { edv_set(ed, EDF_NONLOCAL, edv_has(ced, EDF_NONLOCAL)); }
                        if !edv_has(ced, EDF_REACHING) {
                            if edv_set_and_record(ed_ced(i, cb, false), EDF_REACHING, false) { changed = true; }
                            av_push(sync_wl, cx as i64);
                        }
                        if rf { ed_merge_barriers_and_assumptions(ed, ced); }
                        let cout = ed_ced(i, cb, true);
                        if ed_merge_in_predecessor(cout, ed, false) { changed = true; }
                        handled = true;
                    }
                }
                if handled { continue; }
                if !no_sync {
                    edv_set(ed, EDF_REACHED_FROM, false);
                    if edv_set_and_record(ed_ced(i, cb, false), EDF_REACHING, false) { changed = true; }
                    av_push(sync_wl, cx as i64);
                }
                ab_last = ab_last && edv_has(ed, EDF_REACHED_FROM);
                if !call_does_not_access_memory(cb) { edv_set(ed, EDF_NONLOCAL, true); }
                let cout = ed_ced(i, cb, true);
                if ed_merge_in_predecessor(cout, ed, false) { changed = true; }
            }
            if !inst_may_have_side_effects(cx) && !inst_may_read_memory(cx) { continue; }
            if cb >= 0 {
                let ml = atr_get_aa(AAK_MEM_LOCATION, irp_cs_function(cb), i, DEP_OPTIONAL);
                if ml >= 0 && aa_is_valid(ml) {
                    let mk = at_mark();
                    if ml_accesses(ml, 0) {
                        let accs = av_new();
                        for j in mk..at_stk.len { av_push(accs, at_stk[j]); }
                        at_release(mk);
                        var all = true;
                        for k in av_len(accs) / 4 { if omp_ptr_affected_by_barrier(av_geti(accs, 4 * k + 1), i) { all = false; break; } }
                        if all { continue; }
                    } else { at_release(mk); }
                }
            }
            if !inst_may_have_side_effects(cx) && atr_is_only_used_by_assume(cx) { continue; }
            if iop(cx) == OP_LOAD && inst_get_md(cx, MDK_INVARIANT_LOAD) >= 0 { continue; }
            if !edv_has(ed, EDF_NONLOCAL) && omp_inst_affected_by_barrier(cx, i) { edv_set(ed, EDF_NONLOCAL, true); }
        }
        var end_not_reaching = false;
        let term = block_terminator(bb);
        if iop(term) != OP_UNREACHABLE && block_nsucc(bb) == 0 {
            if ed_merge_in_predecessor(edes[aas[i].x].ipd, ed, false) { changed = true; }
            let fn_ed = ed_bed(i, -1);
            if is_kernel && !explicitly_aligned { edv_set(fn_ed, EDF_REACHING, false); }
            if ed_merge_in_predecessor(fn_ed, ed, false) { changed = true; }
            if !edv_has(fn_ed, EDF_REACHING) {
                end_not_reaching = true;
                av_push(sync_wl, term as i64);
                if edv_set_and_record(ed_bed(i, bb), EDF_REACHING, false) { changed = true; }
            }
        }
        let stored = ed_bed(i, bb);
        edv_set(ed, EDF_REACHING, edv_has(stored, EDF_REACHING) && !end_not_reaching);
        if edv_has(ed, EDF_INIT_THREAD) != edv_has(stored, EDF_INIT_THREAD) || edv_has(ed, EDF_REACHED_FROM) != edv_has(stored, EDF_REACHED_FROM) ||
           edv_has(ed, EDF_NONLOCAL) != edv_has(stored, EDF_NONLOCAL) { changed = true; }
        ah_set(edes[aas[i].x].bed, (bb + 1) as u64, ed as i64);
    }
    // propagate (non-aligned) sync instruction effects backwards
    let visited = av_new();
    while av_len(sync_wl) > 0 {
        let sync = av_pop(sync_wl) as i32;
        var cur = sync;
        var hit = false;
        loop {
            cur = inst_prev(cur);
            if cur < 0 { break; }
            if !is_callbase(cur) { continue; }
            if edv_set_and_record(ed_ced(i, cur, true), EDF_REACHING, false) { changed = true; }
            let cin = ed_ced(i, cur, false);
            hit = ed_is_aligned_barrier_member(i, cur) || !edv_has(cin, EDF_REACHING);
            if hit { break; }
            if edv_set_and_record(cin, EDF_REACHING, false) { changed = true; }
        }
        if hit { continue; }
        let sbb = inst_parent(sync);
        let preds = av_new();
        each_pred(sbb) { p => av_push(preds, p as i64); };
        for pk in av_len(preds) {
            let pb = av_geti(preds, pk);
            if lv >= 0 && dead_is_edge_dead(lv, pb, sbb) { continue; }
            if !av_insert(visited, pb as i64) { continue; }
            if edv_set_and_record(ed_bed(i, pb), EDF_REACHING, false) { changed = true; av_push(sync_wl, block_terminator(pb) as i64); }
        }
        if sbb != entry_bb { continue; }
        if edv_set_and_record(edes[aas[i].x].ipd, EDF_REACHING, false) { changed = true; }
    }
    return changed;
}

// manifest: HandleAlignedBarrier (cb -1: the kernel end)
fn ed_manifest_barrier(i: i32, cb: i32, deleted: i32, changed: bool&) {
    let ed = if cb >= 0 { ed_ced(i, cb, false) } else { ed_bed(i, -1) };
    if !edv_has(ed, EDF_REACHED_FROM) || edv_has(ed, EDF_NONLOCAL) { return; }
    if av_len(edvs[ed].asm_) > 0 && !at_is_module_pass { return; }
    let f = irp_anchor_scope(aas[i].pos);
    if cb >= 0 {
        av_insert(deleted, cb as i64);
        atr_delete_inst_after_manifest(cb);
        changed = true;
    } else if av_len(edvs[ed].ab) > 0 {
        changed = true;
        let wl = av_new();
        for k in av_len(edvs[ed].ab) { av_push(wl, av_get(edvs[ed].ab, k)); }
        let visited = av_new();
        while av_len(wl) > 0 {
            let last = av_pop(wl) as i32;
            if !av_insert(visited, last as i64) { continue; }
            if inst_func(last) != f { continue; }
            if !ed_has_function_end_as_unique_successor(inst_parent(last)) { continue; }
            if !av_has(deleted, last as i64) { atr_delete_inst_after_manifest(last); continue; }
            let led = ed_ced(i, last, false);
            for k in av_len(edvs[led].ab) { av_push(wl, av_get(edvs[led].ab, k)); }
        }
    }
    if av_len(edvs[ed].asm_) > 0 && (cb >= 0 || av_len(edvs[ed].ab) > 0) {
        for k in av_len(edvs[ed].asm_) { atr_delete_inst_after_manifest(av_geti(edvs[ed].asm_, k)); }
    }
}
fn ed_manifest(i: i32) -> bool {
    var changed = false;
    if omp_disable_barrier_elimination { return changed; }
    let deleted = av_new();
    let bs = edes[aas[i].x].barriers;
    for k in av_len(bs) { ed_manifest_barrier(i, av_geti(bs, k), deleted, changed); }
    if omp_is_kernel(irp_anchor_scope(aas[i].pos)) { ed_manifest_barrier(i, -1, deleted, changed); }
    return changed;
}
