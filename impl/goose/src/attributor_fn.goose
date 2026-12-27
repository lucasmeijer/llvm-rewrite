// The function-level abstract attributes of llvm/lib/Transforms/IPO/AttributorAttributes.cpp: AANoUnwind,
// AANoSync, AANoFree, AAMustProgress, AANoRecurse, AAWillReturn, AANoReturn, the generic AACalleeToCallSite /
// AAArgumentFromCallSiteArguments / AAReturnedFromReturnedValues clamps (BitIntegerState kinds), and
// IRAttribute::manifest with getDeducedAttributes. The dispatch is attributor_aas.goose.
import std;
import ir;
import irutil;
import calls;
import instinfo;
import gen_attrs;
import gen_iids;
import vt;
import memloc;
import capture;
import scev;
import scev_btc;
import loopinfo;
import attributor;
import attributor_query;
import attributor_aas;

// ---------------------------------------------------------------------------------------------
// Generic clamps for the BitIntegerState / IncIntegerState kinds (s, plus g for AADereferenceable)

struct GS { s: BS, g: BS }
fn gs_of(i: i32) -> GS { GS { s: aas[i].s, g: aas[i].g } }
fn gs_best(t: GS) -> GS { GS { s: BS { known: t.s.worst, assumed: t.s.best, best: t.s.best, worst: t.s.worst, mode: t.s.mode },
                               g: BS { known: t.g.worst, assumed: t.g.best, best: t.g.best, worst: t.g.worst, mode: t.g.mode } } }
fn gs_is_valid(t: GS) -> bool { bs_is_valid(t.s) }
fn gs_pessimistic(t: GS, k: u8) -> GS { var r = t; r.s = bs_pessimistic(t.s); if k == AAK_DEREFERENCEABLE { r.g = bs_pessimistic(t.g); } return r; }
fn gs_and(t: GS, r: GS, k: u8) -> GS { var x = t; x.s = bs_join_and(t.s, r.s); if k == AAK_DEREFERENCEABLE { x.g = bs_join_and(t.g, r.g); } return x; }
fn gs_clamp(t: GS, r: GS, k: u8) -> GS { var x = t; x.s = bs_clamp(t.s, r.s); if k == AAK_DEREFERENCEABLE { x.g = bs_clamp(t.g, r.g); } return x; }
fn aa_gs_kind_ok(k: u8) {
    if k == AAK_VALUE_CONSTANT_RANGE || k == AAK_POTENTIAL_CONSTANT_VALUES { atr_not_ported("state clamps of AAValueConstantRange / AAPotentialConstantValues"); }
}
// clampStateAndIndicateChange(getState(), R)
fn aa_clamp_state_and_indicate(i: i32, r: GS) -> bool {
    let k = aas[i].kind;
    let olds = aas[i].s.assumed;
    let oldg = aas[i].g.assumed;
    aas[i].s = bs_clamp(aas[i].s, r.s);
    var c = olds != aas[i].s.assumed;
    if k == AAK_DEREFERENCEABLE { aas[i].g = bs_clamp(aas[i].g, r.g); c = c || oldg != aas[i].g.assumed; }
    return c;
}

// AAReturnedFromReturnedValues with clampReturnedValueStates; ak is the IR attribute kind (0: clamp states)
recursive fn aa_returned_from_returned_values(i: i32, ak: i64, recurse: bool) -> bool {
    let k = aas[i].kind;
    aa_gs_kind_ok(k);
    var s = gs_best(gs_of(i));
    var t = s;
    var have_t = false;
    var failed = false;
    let f = irp_assoc_fn(aas[i].pos);
    var uai = false;
    let m = at_mark();
    if f < 0 || !atr_get_assumed_simplified_values(irp_returned(f), i, AA_INTRA, uai, recurse) {
        failed = true;
    } else {
        let e = at_stk.len;
        var j = m;
        while j < e {
            let v = at_stk[j] as i32;
            j += 2;
            let rp = irp_value(v);
            if ak != 0 {
                if !atr_has_assumed(ak, i, rp, DEP_REQUIRED) { failed = true; break; }
                continue;
            }
            let o = atr_get_aa(k, rp, i, DEP_REQUIRED);
            if o < 0 { failed = true; break; }
            if !have_t { t = gs_best(gs_of(o)); have_t = true; }
            t = gs_and(t, gs_of(o), k);
            if !gs_is_valid(t) { failed = true; break; }
        }
    }
    at_release(m);
    if failed { s = gs_pessimistic(s, k); } else if have_t { s = gs_clamp(s, t, k); }
    return aa_clamp_state_and_indicate(i, s);
}

// IRPosition::callsite_argument(ACS, ArgNo)
fn irp_acs_argument(a: Acs, k: i64) -> Irp {
    let n = acs_arg_no(a, k);
    if n < 0 || cb_nargs(a.cb) <= n { return irp_invalid(); }
    return irp_cs_argument(a.cb, n);
}

// AAArgumentFromCallSiteArguments with clampCallSiteArgumentStates
recursive fn aa_argument_from_call_site_arguments(i: i32, ak: i64) -> bool {
    let p = aas[i].pos;
    let k = aas[i].kind;
    aa_gs_kind_ok(k);
    if p.ctx >= 0 { atr_not_ported("call-site-specific deduction for arguments"); }
    var s = gs_best(gs_of(i));
    var t = s;
    var have_t = false;
    let argno = irp_cs_arg_no(p);
    var uai = false;
    let ok = atr_check_call_sites(i, true, uai) { acs =>
        let cpos = irp_acs_argument(acs, argno);
        var good = irp_kind(cpos) != IPK_INVALID;
        if good && ak != 0 {
            good = atr_has_assumed(ak, i, cpos, DEP_REQUIRED);
        } else if good {
            let o = atr_get_aa(k, cpos, i, DEP_REQUIRED);
            if o < 0 { good = false; }
            else {
                if !have_t { t = gs_best(gs_of(o)); have_t = true; }
                t = gs_and(t, gs_of(o), k);
                good = gs_is_valid(t);
            }
        }
        good
    };
    if !ok { s = gs_pessimistic(s, k); } else if have_t { s = gs_clamp(s, t, k); }
    return aa_clamp_state_and_indicate(i, s);
}

// AACalleeToCallSite::updateImpl; ak is the IR attribute kind (0: clamp states)
recursive fn aa_callee_to_call_site(i: i32, ak: i64) -> bool {
    let p = aas[i].pos;
    let pk = aas[i].pk;
    let k = aas[i].kind;
    aa_gs_kind_ok(k);
    let cb = irp_anchor(p);
    let m = at_mark();
    if !atr_callees(i, cb) { at_release(m); return aa_pessimistic(i); }
    var changed = false;
    let e = at_stk.len;
    var j = m;
    while j < e {
        let callee = at_stk[j] as i32;
        j += 1;
        let fpos = if pk == IPK_CS_RETURNED { irp_returned(callee) } else { irp_function(callee) };
        if ak != 0 {
            if !atr_has_assumed(ak, i, fpos, DEP_REQUIRED) { at_release(m); return aa_pessimistic(i); }
            continue;
        }
        let o = atr_get_aa(k, fpos, i, DEP_REQUIRED);
        if o < 0 { at_release(m); return aa_pessimistic(i); }
        if aa_clamp_state_and_indicate(i, gs_of(o)) { changed = true; }
        if aa_is_fix(i) {
            at_release(m);
            if aa_is_valid(i) { return changed; }
            return aa_pessimistic(i);
        }
    }
    at_release(m);
    return changed;
}

// ---------------------------------------------------------------------------------------------
// AANoUnwind, AANoSync, AANoFree, AAMustProgress, AANoRecurse, AAWillReturn, AANoReturn

// AANoUnwindImpl::updateImpl
recursive fn nu_update(i: i32) -> bool {
    var uai = false;
    let ops: i64[6] = [OP_INVOKE, OP_CALLBR, OP_CALL, OP_CLEANUPRET, OP_CATCHSWITCH, OP_RESUME];
    let ok = atr_check_insts(i, ops, uai, false, false) { x =>
        var r = true;
        if inst_may_throw_phase1(x) {
            r = false;
            if is_callbase(x) { r = atr_has_assumed(AK_NoUnwind, i, irp_cs_function(x), DEP_REQUIRED); }
        }
        r
    };
    if !ok { return aa_pessimistic(i); }
    return false;
}
// Instruction::mayThrow(/*IncludePhaseOneUnwind=*/true)
fn inst_may_throw_phase1(x: i32) -> bool { fa_inst_may_throw(x, true) }

// AANoSyncImpl::updateImpl
recursive fn ns_update(i: i32) -> bool {
    var uai = false;
    let ok = atr_check_rw_insts(i, uai) { x => atr_is_no_sync_inst(x, i) };
    if !ok { return aa_pessimistic(i); }
    let ok2 = atr_check_call_like(i, uai, false, false) { cb =>
        var r = true;
        if !inst_may_read_or_write_memory(cb) {
            if !atr_has_assumed(AK_NoSync, i, irp_cs_function(cb), DEP_OPTIONAL) { r = !call_has_fn_attr(cb, AK_Convergent); }
        }
        r
    };
    if !ok2 { return aa_pessimistic(i); }
    return false;
}

// AANoFreeImpl::updateImpl (CheckForNoFree)
recursive fn nf_check(i: i32, x: i32) -> bool {
    if is_callbase(x) { return atr_has_assumed(AK_NoFree, i, irp_cs_function(x), DEP_REQUIRED); }
    return atr_is_no_sync_inst(x, i);
}
recursive fn nf_function_update(i: i32) -> bool {
    var uai = false;
    let ok = atr_check_rw_insts(i, uai) { x => nf_check(i, x) };
    if !ok { return aa_pessimistic(i); }
    let ok2 = atr_check_call_like(i, uai, false, false) { x => nf_check(i, x) };
    if !ok2 { return aa_pessimistic(i); }
    return false;
}

// AANoFreeFloating::updateImpl
recursive fn nf_floating_update(i: i32) -> bool {
    let p = aas[i].pos;
    if atr_has_assumed(AK_NoFree, i, irp_function_scope(p), DEP_OPTIONAL) { return false; }
    let ok = atr_check_uses(i, irp_assoc_value(p), false, DEP_OPTIONAL, true, EQU_NONE) { u =>
        let user = uses[u].user;
        var r: i64 = 0;
        if is_inst(user) && is_callbase(user) {
            if atr_is_bundle_operand(user, u) { r = 0; }
            else if use_op_no(u) >= cb_nargs(user) { r = 1; }
            else {
                let cpos = irp_cs_argument(user, use_op_no(u));
                if !atr_has_assumed(AK_NoFree, i, cpos, DEP_REQUIRED) { r = 0; }
                else {
                    let h2, kn2, nc = atr_has_assumed_ir_attr(AK_Captures, i, cpos, DEP_REQUIRED, false);
                    if h2 { r = 1; }
                    else if nc >= 0 && nc_maybe_returned(nc) { r = 2; }
                }
            }
        } else {
            let c = ct_use_capture_kind(u, -1);
            if ((c.use_cc | c.result_cc) & CC_PROVENANCE) == 0 { r = 1; }
            else if (c.result_cc & CC_PROVENANCE) != 0 { r = 2; }
            else if is_inst(user) && iop(user) == OP_RET && irp_is_argument_position(p) { r = 1; }
        }
        r
    };
    if !ok { return aa_pessimistic(i); }
    return false;
}
fn atr_is_bundle_operand(cb: i32, u: i32) -> bool {
    let nb = cb_nbundles(cb);
    if nb == 0 { return false; }
    let opno = use_op_no(u);
    let b0 = cb_bundle_begin(cb, 0);
    let e1 = cb_bundle_begin(cb, nb - 1) + cb_bundle_count(cb, nb - 1);
    return opno >= b0 && opno < e1;
}

// AAMustProgressFunction::updateImpl
recursive fn mp_function_update(i: i32) -> bool {
    let p = aas[i].pos;
    let has, known, x = atr_has_assumed_ir_attr(AK_WillReturn, i, p, DEP_OPTIONAL, false);
    if has {
        if known { return aa_optimistic(i); }
        return false;
    }
    var uai = false;
    let ok = atr_check_call_sites(i, true, uai) { acs =>
        let h, kn, y = atr_has_assumed_ir_attr(AK_MustProgress, i, irp_cs_function(acs.cb), DEP_REQUIRED, true);
        h
    };
    if !ok { return aa_pessimistic(i); }
    return false;
}

// AANoRecurseFunction::updateImpl
recursive fn nr_function_update(i: i32) -> bool {
    let p = aas[i].pos;
    var uai = false;
    let ok = atr_check_call_sites(i, true, uai) { acs =>
        let has, known, x = atr_has_assumed_ir_attr(AK_NoRecurse, i, irp_function(inst_func(acs.cb)), DEP_NONE, false);
        has && known
    };
    if ok {
        if !uai { aa_optimistic(i); }
        return false;
    }
    let er = atr_get_aa(AAK_INTER_REACH, p, i, DEP_REQUIRED);
    if er >= 0 && inter_can_reach(er, irp_anchor_scope(p)) { return aa_pessimistic(i); }
    return false;
}

// AAWillReturn::isImpliedByMustprogressAndReadonly (the static one)
fn aa_implied_by_mustprogress_and_readonly(p: Irp) -> bool {
    if !atr_has_attr1(p, AK_MustProgress) { return false; }
    let m = at_mark();
    let ks: i64[1] = [AK_Memory];
    atr_get_attrs(p, ks, false);
    var me = me_all(MR_MODREF);
    for j in m..at_stk.len { me &= attrs[at_stk[j] as i32].i1; }
    at_release(m);
    return me_only_reads(me);
}
// AAWillReturnImpl::isImpliedByMustprogressAndReadonly
recursive fn wr_implied_by_mustprogress_and_readonly(i: i32, known_only: bool) -> bool {
    let p = aas[i].pos;
    if !atr_has_attr1(p, AK_MustProgress) { return false; }
    let ok, known = atr_is_assumed_read_only(p, i);
    if ok { return known || !known_only; }
    return false;
}
// AAWillReturnImpl::updateImpl
recursive fn wr_update(i: i32) -> bool {
    if wr_implied_by_mustprogress_and_readonly(i, false) { return false; }
    var uai = false;
    let ok = atr_check_call_like(i, uai, false, false) { cb =>
        let ipos = irp_cs_function(cb);
        let has, known, x = atr_has_assumed_ir_attr(AK_WillReturn, i, ipos, DEP_REQUIRED, false);
        var r = has;
        if has && !known { r = atr_has_assumed(AK_NoRecurse, i, ipos, DEP_REQUIRED); }
        r
    };
    if !ok { return aa_pessimistic(i); }
    let ops: i64[4] = [OP_LOAD, OP_STORE, OP_CMPXCHG, OP_ATOMICRMW];
    let ok2 = atr_check_insts(i, ops, uai, false, false) { x => !inst_is_volatile(x) };
    if !ok2 { return aa_pessimistic(i); }
    return false;
}

// mayContainUnboundedCycle
fn wr_may_contain_unbounded_cycle(f: i32) -> bool {
    if at_cached_only { return atr_cfg_has_cycle(f); }
    li_get(f);
    if mbe_may_contain_irreducible_control(f) { return true; }
    scev_get(f);
    var found = false;
    let n = li_ntop(f);
    for k in n { if wr_loop_tree_unbounded(li_top(f, k)) { found = true; break; } }
    return found;
}
recursive fn wr_loop_tree_unbounded(l: i32) -> bool {
    if sc_get_small_constant_max_trip_count(l) == 0 { return true; }
    for k in loop_nsubs(l) { if wr_loop_tree_unbounded(loop_sub(l, k)) { return true; } }
    return false;
}
// scc_iterator over the CFG: some SCC has a cycle (a back edge in a DFS from the entry)
fn atr_cfg_has_cycle(f: i32) -> bool {
    let color = ah_new_map();
    var st_b: i32[>..<] = [];
    var st_k: i64[>..<] = [];
    let entry = func_entry(f);
    st_b.push(entry);
    st_k.push(0);
    ah_set(color, entry as u64, 1);
    while st_b.len > 0 {
        let b = st_b[st_b.len - 1];
        let k = st_k[st_k.len - 1];
        if k >= block_nsucc(b) { ah_set(color, b as u64, 2); st_b.pop(); st_k.pop(); continue; }
        st_k[st_k.len - 1] = k + 1;
        let s = block_succ(b, k);
        let c = ah_get(color, s as u64, 0);
        if c == 1 { return true; }
        if c == 0 { ah_set(color, s as u64, 1); st_b.push(s); st_k.push(0); }
    }
    return false;
}

// AANoReturnImpl::updateImpl
recursive fn nr_noreturn_update(i: i32) -> bool {
    var uai = false;
    let ops: i64[1] = [OP_RET];
    let ok = atr_check_insts(i, ops, uai, false, false) { x => false };
    if !ok { return aa_pessimistic(i); }
    return false;
}

// AANoCapture's state bits (used by the function-level AAs)
let NC_NOT_CAPTURED_IN_MEM: u64 = 1;
let NC_NOT_CAPTURED_IN_INT: u64 = 2;
let NC_NOT_CAPTURED_IN_RET: u64 = 4;
let NC_NO_CAPTURE_MAYBE_RETURNED: u64 = 3;
let NC_NO_CAPTURE: u64 = 7;
fn nc_maybe_returned(i: i32) -> bool { bs_is_assumed(aas[i].s, NC_NO_CAPTURE_MAYBE_RETURNED) }
