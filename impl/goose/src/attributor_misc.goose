// The smaller value / function AAs of llvm/lib/Transforms/IPO/AttributorAttributes.cpp: AAAssumptionInfo
// (SetState<StringRef> from llvm/include/llvm/Transforms/IPO/Attributor.h, getAssumptions from
// llvm/lib/IR/Assumptions.cpp). The dispatch is attributor_aas.goose.
import std;
import ir;
import irutil;
import calls;
import instinfo;
import gen_attrs;
import attributor;
import attributor_query;
import attributor_aas;
import attributor_fn;
import attributor_nn;
import attributor_pv;
import fpclass;
import knownbits;
import vt;
import domtree;
import tli;
import memloc;
import build_libcalls;
import intrinsics;
import datalayout;
import capture;
import attributor_pi;
import attributor_reach;
import attributor_cleanup;

// ---------------------------------------------------------------------------------------------
// AAAssumptionInfo: h0 the known set (string ids), b0 known universal, h1 the assumed set, b1 assumed
// universal, u0 IsAtFixedpoint. Set order does not matter: the manifest sorts.

// getAssumptions of an attribute set: pushes the string ids of the comma separated "llvm.assume" value
fn asi_push_assumptions(s: i32, h: i32) {
    let a = aset_find_str(s, "llvm.assume");
    if a < 0 { return; }
    let v = if attrs[a].sval >= 0 { sbytes(attrs[a].sval) } else { "" };
    var start: i64 = 0;
    for k in v.len + 1 {
        if k == v.len || v[k] == ',' {
            av_insert(h, intern(v[start..k]) as i64);
            start = k + 1;
        }
    }
}
// CallBase::getFnAttr("llvm.assume"): the call site's, else the called function's
fn asi_cb_fn_attrs(cb: i32) -> i32 {
    let s = alist_fn(insts[inst_of(cb)].attrs);
    if aset_find_str(s, "llvm.assume") >= 0 { return s; }
    let c = cb_callee(cb);
    if vals[c].kind == VK_FUNC { return alist_fn(globs[glob_of(c)].attrs); }
    return 0;
}
fn asi_construct(i: i32) {
    let k = av_new();
    let a = av_new();
    aas[i].h0 = k; aas[i].h1 = a;
    aas[i].b0 = false; aas[i].b1 = true; aas[i].u0 = 0;
    let p = aas[i].pos;
    if aas[i].pk == IPK_FUNCTION {
        asi_push_assumptions(alist_fn(globs[glob_of(irp_assoc_fn(p))].attrs), k);
    } else {
        // getInitialAssumptions
        let cb = irp_assoc_value(p);
        asi_push_assumptions(asi_cb_fn_attrs(cb), k);
        let caller = inst_func(cb);
        asi_push_assumptions(alist_fn(globs[glob_of(caller)].attrs), k);
        let f = irp_assoc_fn(p);
        if f >= 0 { asi_push_assumptions(alist_fn(globs[glob_of(f)].attrs), k); }
    }
}
fn asi_is_valid(i: i32) -> bool { !(av_len(aas[i].h1) == 0 && !aas[i].b1) }
fn asi_is_fix(i: i32) -> bool { aas[i].u0 != 0 }
fn asi_optimistic(i: i32) { aas[i].u0 = 1; aas[i].h0 = av_dup(aas[i].h1); aas[i].b0 = aas[i].b1; }
fn asi_pessimistic(i: i32) { aas[i].u0 = 1; aas[i].h1 = av_dup(aas[i].h0); aas[i].b1 = aas[i].b0; }
// SetState::getIntersection(RHS assumed of o)
fn asi_get_intersection(i: i32, o: i32) -> bool {
    let was_universal = aas[i].b1;
    let size_before = av_len(aas[i].h1);
    // Assumed.getIntersection(RHS)
    if !aas[o].b1 {
        if aas[i].b1 { aas[i].h1 = av_dup(aas[o].h1); }
        else {
            let n = av_new();
            let h = aas[i].h1;
            for k in av_len(h) { let x = av_get(h, k); if av_has(aas[o].h1, x) { av_push(n, x); } }
            aas[i].h1 = n;
        }
        aas[i].b1 = false;
    }
    // Assumed.getUnion(Known)
    if !aas[i].b0 && !aas[i].b1 {
        let kh = aas[i].h0;
        for k in av_len(kh) { av_insert(aas[i].h1, av_get(kh, k)); }
    }
    if aas[i].b0 { aas[i].b1 = true; }
    return size_before != av_len(aas[i].h1) || was_universal != aas[i].b1;
}
recursive fn asi_initialize(i: i32) {
    if aas[i].pk == IPK_CALL_SITE { atr_get_aa(AAK_ASSUMPTION_INFO, irp_function(irp_anchor_scope(aas[i].pos)), i, DEP_REQUIRED); }
}
recursive fn asi_update(i: i32) -> bool {
    if aas[i].pk == IPK_CALL_SITE {
        let fa = atr_get_aa(AAK_ASSUMPTION_INFO, irp_function(irp_anchor_scope(aas[i].pos)), i, DEP_REQUIRED);
        if fa < 0 { return aa_pessimistic(i); }
        return asi_get_intersection(i, fa);
    }
    var changed = false;
    var uai = false;
    let ok = atr_check_call_sites(i, true, uai) { acs => asi_cs_pred(i, acs.cb, changed) };
    if !ok { return aa_pessimistic(i); }
    return changed;
}
recursive fn asi_cs_pred(i: i32, cb: i32, changed: bool&) -> bool {
    let o = atr_get_aa(AAK_ASSUMPTION_INFO, irp_cs_function(cb), i, DEP_REQUIRED);
    if o < 0 { return false; }
    if asi_get_intersection(i, o) { changed = true; }
    let assumed_empty = av_len(aas[i].h1) == 0 && !aas[i].b1;
    let known_empty = av_len(aas[i].h0) == 0 && !aas[i].b0;
    return !assumed_empty || !known_empty;
}
fn asi_has_assumption(i: i32, s: const u8[:]) -> bool {
    if !asi_is_valid(i) { return false; }
    let id = intern(s) as i64;
    return av_has(aas[i].h1, id) || av_has(aas[i].h0, id);
}
// AAAssumptionInfoImpl::manifest: the sorted assumed set, joined with ","
fn asi_manifest(i: i32) -> bool {
    if aas[i].b0 { return false; }
    let h = av_dup(aas[i].h1);
    let n = av_len(h);
    for a in 1..n {
        let x = av_get(h, a);
        var b = a - 1;
        while b >= 0 && bytes_cmp(sbytes(av_geti(h, b)), sbytes(x as i32)) > 0 { av_set(h, b + 1, av_get(h, b)); b -= 1; }
        av_set(h, b + 1, x);
    }
    var out: u8[>..] = [];
    for k in n { if k > 0 { out.push(','); } out.append(sbytes(av_geti(h, k))); }
    return atr_manifest_attr1(aas[i].pos, attr_str("llvm.assume", out, true), true);
}

// ---------------------------------------------------------------------------------------------
// AADenormalFPMath (DenormalFPMathState): aas[i].u0 holds Known as four 4-bit slots (default output, default
// input, f32 output, f32 input; 0 ieee, 1 preservesign, 2 positivezero, 3 dynamic, 15 invalid), b0 IsAtFixedpoint.
// The attribute encodes each mode as input << 2 | output, the f32 mode in bits 4..7.

let DN_DYNAMIC: u64 = 3;
let DN_INVALID: u64 = 15;
fn dn_slot(m: u64, k: i64) -> u64 { (m >> (4 * k)) & 15 }
fn dn_from_attr(a: u64) -> u64 {
    var r: u64 = 0;
    for k in 4 { r |= ((a >> (2 * k)) & 3) << (4 * k); }
    return r;
}
fn dn_to_attr(m: u64) -> u64 {
    var r: u64 = 0;
    for k in 4 { r |= (dn_slot(m, k) & 3) << (2 * k); }
    return r;
}
fn dn_fn_env(f: i32) -> u64 {
    let a = aset_find(alist_fn(globs[glob_of(f)].attrs), AK_DenormalFPEnv);
    if a < 0 { return 0; }
    return attrs[a].i1;
}
// F.getDenormalMode(IEEEsingle()) has a dynamic input or output
fn dn_f32_mode_is_dynamic(f: i32) -> bool {
    let m = dn_from_attr(dn_fn_env(f));
    return dn_slot(m, 2) == DN_DYNAMIC || dn_slot(m, 3) == DN_DYNAMIC;
}
fn dn_is_valid(i: i32) -> bool { for k in 4 { if dn_slot(aas[i].u0, k) == DN_INVALID { return false; } } return true; }
fn dn_is_mode_fixed(m: u64) -> bool { for k in 4 { if dn_slot(m, k) == DN_DYNAMIC { return false; } } return true; }
fn dn_initialize(i: i32) {
    let m = dn_from_attr(dn_fn_env(irp_anchor_scope(aas[i].pos)));
    aas[i].u0 = m;
    if dn_is_mode_fixed(m) { aas[i].b0 = true; }
}
// DenormalState::unionWith (per slot unionDenormalKind)
fn dn_union(callee: u64, caller: u64) -> u64 {
    var r: u64 = 0;
    for k in 4 {
        let a = dn_slot(callee, k);
        let b = dn_slot(caller, k);
        var x = DN_INVALID;
        if b == a { x = b; } else if a == DN_DYNAMIC { x = b; } else if b == DN_DYNAMIC { x = a; }
        r |= x << (4 * k);
    }
    return r;
}
recursive fn dn_update(i: i32) -> bool {
    var change = false;
    var uai = false;
    let ok = atr_check_call_sites(i, true, uai) { acs => dn_cs_pred(i, acs.cb, change) };
    if !ok { let c = !aas[i].b0; aas[i].b0 = true; return c; }
    if change && dn_is_mode_fixed(aas[i].u0) { aas[i].b0 = true; }
    return change;
}
recursive fn dn_cs_pred(i: i32, cb: i32, change: bool&) -> bool {
    let ci = atr_get_aa(AAK_DENORMAL_FP, irp_function(inst_func(cb)), i, DEP_REQUIRED);
    if ci < 0 { return false; }
    let old = aas[i].u0;
    aas[i].u0 = dn_union(aas[i].u0, aas[ci].u0);
    if old != aas[i].u0 { change = true; }
    return true;
}
fn dn_manifest(i: i32) -> bool {
    let p = aas[i].pos;
    let a = dn_to_attr(aas[i].u0);
    if a == 0 { return atr_remove_attr1(p, AK_DenormalFPEnv); }
    return atr_manifest_attr1(p, attr_int(AK_DenormalFPEnv, a), true);
}

// ---------------------------------------------------------------------------------------------
// AANoFPClass (state: the BitIntegerState of FPClassTest, best fcAllFlags)

recursive fn fpc_initialize(i: i32) {
    let p = aas[i].pos;
    let v = irp_assoc_value(p);
    if is_undef_or_poison(v) { aa_optimistic(i); return; }
    let m = at_mark();
    let ks: i64[1] = [AK_NoFPClass];
    atr_get_attrs(p, ks, false);
    for j in m..at_stk.len { aa_add_known(i, attrs[at_stk[j] as i32].i1); }
    at_release(m);
    let ctx = irp_ctx_i(p);
    if aas[i].pk != IPK_RETURNED {
        if ty_kind(vals[v].ty) == TK_STRUCT || ty_kind(vals[v].ty) == TK_ARRAY { atr_not_ported("computeKnownFPClass of an aggregate value (AANoFPClass)"); }
        if ty_kind(vals[v].ty) == TK_SVEC { atr_not_ported("computeKnownFPClass of a scalable vector (AANoFPClass)"); }
        let f = irp_anchor_scope(p);
        let have_dt = f >= 0 && !func_is_decl(f) && atr_have_analyses();
        if have_dt { dt_get(f, DT_DOM); }
        if f >= 0 { tli_cur_fn = f; }
        let sdt = sq_no_dt; let sac = sq_no_ac; let stli = sq_no_tli; let scx = kb_cxt;
        sq_no_dt = !have_dt; sq_no_ac = !have_dt; sq_no_tli = f < 0; kb_cxt = ctx;
        let k = kfc_compute_all(v, FCL_ALL, 0);
        sq_no_dt = sdt; sq_no_ac = sac; sq_no_tli = stli; kb_cxt = scx;
        aa_add_known(i, (~k.known) & FCL_ALL);   // FPClassTest operator~ masks to fcAllFlags
    }
    if ctx >= 0 { aa_follow_uses_in_mbec(i, ctx); }
}
recursive fn fpc_update(i: i32) -> bool {
    let pk = aas[i].pk;
    if pk == IPK_RETURNED { return aa_returned_from_returned_values(i, 0, false); }
    if pk == IPK_ARGUMENT { return aa_argument_from_call_site_arguments(i, 0); }
    if pk == IPK_CS_RETURNED { return aa_callee_to_call_site(i, 0); }
    return fpc_floating_update(i);
}
// AANoFPClassFloating::updateImpl
recursive fn fpc_floating_update(i: i32) -> bool {
    let p = aas[i].pos;
    var uai = false;
    let m = at_mark();
    if !atr_get_assumed_simplified_values(p, i, AA_ANY, uai, true) { at_stk.push(irp_assoc_value(p) as i64); at_stk.push(irp_ctx_i(p) as i64); }
    let vs = av_new();
    var j = m;
    while j < at_stk.len { av_push(vs, at_stk[j]); j += 2; }
    at_release(m);
    var t = bs_new(FCL_ALL);
    for k in av_len(vs) {
        let o = atr_get_aa(AAK_NO_FPCLASS, irp_value(av_geti(vs, k)), i, DEP_REQUIRED);
        if o < 0 || o == i { t = bs_pessimistic(t); } else { t = bs_clamp(t, aas[o].s); }
        if !bs_is_valid(t) { return aa_pessimistic(i); }
    }
    return aa_clamp(i, t);
}

// ---------------------------------------------------------------------------------------------
// AAInstanceInfo (BooleanState: assumed unique for analysis)

recursive fn ii_initialize(i: i32) {
    let p = aas[i].pos;
    if aas[i].pk == IPK_RETURNED { atr_fatal("internal: InstanceInfo is not applicable to function returns"); }
    let v = irp_assoc_value(p);
    if is_constant(v) {
        if atr_constant_is_thread_dependent(v) { aa_pessimistic(i); } else { aa_optimistic(i); }
        return;
    }
    if irp_is_call(v) && cb_nargs(v) == 0 && !inst_may_have_side_effects(v) && !inst_may_read_memory(v) {
        aa_optimistic(i);
        return;
    }
    if is_inst(v) {
        var c: i32 = -1;
        if atr_may_be_in_cycle(atr_ci(inst_func(v)), v, false, c) { aa_pessimistic(i); return; }
    }
}
// Constant::isThreadDependent: a thread_local global reachable through the constant's operands
fn atr_constant_is_thread_dependent(c: i32) -> bool {
    let work = av_new();
    let visited = ah_new_map();
    av_push(work, c as i64);
    while av_len(work) > 0 {
        let v = av_pop(work) as i32;
        if vals[v].kind == VK_GVAR && globs[glob_of(v)].tls != 0 { return true; }
        let k = vals[v].kind;
        if k == VK_CEXPR || k == VK_CARRAY || k == VK_CSTRUCT || k == VK_CVECTOR || k == VK_PTRAUTH || k == VK_DSOLOCAL || k == VK_NOCFI {
            for x in nops(v) {
                let o = op(v, x);
                if is_constant(o) && ah_add(visited, o as u64) { av_push(work, o as i64); }
            }
        }
    }
    return false;
}
recursive fn ii_update(i: i32) -> bool {
    let p = aas[i].pos;
    if aas[i].pk == IPK_CS_ARGUMENT {
        let arg = irp_assoc_arg(p);
        if arg < 0 { return aa_pessimistic(i); }
        let o = atr_get_aa(AAK_INSTANCE_INFO, irp_argument(arg), i, DEP_REQUIRED);
        if o < 0 { return aa_pessimistic(i); }
        return aa_clamp(i, aas[o].s);
    }
    let v = irp_assoc_value(p);
    var scope: i32 = -1;
    if is_inst(v) { scope = inst_func(v); }
    if vals[v].kind == VK_ARG {
        scope = arg_parent(v);
        if !gv_has_local_linkage(scope) { return false; }
    }
    if scope < 0 { return aa_optimistic(i); }
    if atr_has_assumed(AK_NoRecurse, i, irp_function(scope), DEP_OPTIONAL) { return false; }
    let ok = atr_check_uses(i, v, true, DEP_OPTIONAL, true, EQU_INSTANCE_INFO) { u => ii_use_pred(i, u, scope) };
    if !ok { return aa_pessimistic(i); }
    return false;
}
recursive fn ii_use_pred(i: i32, u: i32, scope: i32) -> i64 {
    let user = uses[u].user;
    if !is_inst(user) { return 2; }
    let o = iop(user);
    if o == OP_GEP || is_cast_op(o) || o == OP_PHI || o == OP_SELECT { return 2; }
    if o == OP_LOAD || o == OP_ICMP || o == OP_FCMP || (o == OP_STORE && op(user, 0) != uses[u].val) { return 1; }
    if is_callbase(user) {
        let callee = cb_callee(user);
        if vals[callee].kind != VK_FUNC || !gv_has_local_linkage(callee) { return 1; }
        if use_op_no(u) >= cb_nargs(user) { return 0; }
        let a = atr_get_aa(AAK_INSTANCE_INFO, irp_cs_argument(user, use_op_no(u)), i, DEP_OPTIONAL);
        if a < 0 || !aa_is_assumed(a, 1) { return 0; }
        if atr_is_potentially_reachable_impl(user, -1, scope, i, -1, false, scope) { return 0; }
        return 1;
    }
    return 0;
}
// AA::isDynamicallyUnique (ForAnalysisOnly)
recursive fn atr_is_dynamically_unique(q: i32, v: i32) -> bool {
    let ii = atr_get_aa(AAK_INSTANCE_INFO, irp_value(v), q, DEP_OPTIONAL);
    return ii >= 0 && aa_is_assumed(ii, 1);
}

// isPotentiallyReachable (FromI, ToI or -1, ToFn); es: the exclusion set id or -1; go_back_not: GoBackwardsCB
// "Fn != go_back_not" (-2: no callback)
// has_es: an ExclusionSet was passed (it may be empty: es -1)
recursive fn atr_is_potentially_reachable_impl(from_i: i32, to_i: i32, to_fn: i32, q: i32, es: i32, has_es: bool, go_back_not: i32) -> bool {
    if go_back_not != -2 && to_fn != inst_func(from_i) && !(inst_func(from_i) != go_back_not) && atr_is_kernel(to_fn) && atr_is_kernel(inst_func(from_i)) {
        return false;
    }
    if go_back_not == -2 && !has_es { return true; }
    let visited = ah_new_map();
    let work = av_new();
    av_push(work, from_i as i64);
    while av_len(work) > 0 {
        let cur = av_pop(work) as i32;
        if !ah_add(visited, cur as u64) { continue; }
        let from_fn = inst_func(cur);
        if from_fn == to_fn {
            if to_i < 0 { return true; }
            let ra = atr_get_aa(AAK_INTRA_REACH, irp_function(to_fn), q, DEP_OPTIONAL);
            if ra < 0 || intra_is_assumed_reachable(ra, cur, to_i, es) { return true; }
        }
        var result = true;
        if !func_is_decl(to_fn) && to_i >= 0 {
            let tra = atr_get_aa(AAK_INTRA_REACH, irp_function(to_fn), q, DEP_OPTIONAL);
            let entry = block_first(func_entry(to_fn));
            result = tra < 0 || intra_is_assumed_reachable(tra, entry, to_i, es);
        }
        if result {
            let fra = atr_get_aa(AAK_INTER_REACH, irp_function(from_fn), q, DEP_OPTIONAL);
            if fra < 0 || inter_instruction_can_reach(fra, cur, to_fn, es) { return true; }
        }
        let ra = atr_get_aa(AAK_INTRA_REACH, irp_function(from_fn), q, DEP_OPTIONAL);
        var uai = false;
        let rops: i64[1] = [OP_RET];
        let ok = atr_check_fn_insts(from_fn, q, rops, uai, false, false) { ret => !(ra < 0 || intra_is_assumed_reachable(ra, cur, ret, es)) };
        if ok { continue; }
        if go_back_not == -2 { return true; }
        if !(from_fn != go_back_not) { continue; }
        let ok2 = atr_check_call_sites_of(from_fn, true, q, uai, false) { acs => atr_reach_push_after(acs.cb, work) };
        if !ok2 { return true; }
    }
    return false;
}
fn atr_reach_push_after(cb: i32, work: i32) -> bool {
    if iop(cb) == OP_INVOKE { return false; }
    av_push(work, inst_next(cb) as i64);
    return true;
}

// ---------------------------------------------------------------------------------------------
// AAInvariantLoadPointer (BitIntegerState<uint8_t, 15>)

let ILP_IS_NOALIAS: u64 = 1;
let ILP_IS_NOEFFECT: u64 = 2;
let ILP_IS_LOCALLY_INVARIANT: u64 = 4;
let ILP_IS_LOCALLY_CONSTRAINED: u64 = 8;
fn ilp_is_known_locally_invariant(i: i32) -> bool { aa_is_known(i, ILP_IS_LOCALLY_INVARIANT) || aa_is_known(i, ILP_IS_NOALIAS | ILP_IS_NOEFFECT) }
fn ilp_is_known_invariant(i: i32) -> bool { ilp_is_known_locally_invariant(i) && aa_is_known(i, ILP_IS_LOCALLY_CONSTRAINED) }
fn ilp_is_assumed_locally_invariant(i: i32) -> bool { aa_is_assumed(i, ILP_IS_LOCALLY_INVARIANT) || aa_is_assumed(i, ILP_IS_NOALIAS | ILP_IS_NOEFFECT) }
// isCallableCC: not a GPU kernel / entry calling convention
fn atr_is_callable_cc(cc: i64) -> bool {
    return !(cc == 71 || cc == 76 || cc == 91 || (cc >= 87 && cc <= 90) || cc == 93 || cc == 95 || cc == 96 || cc == 104 || cc == 105);
}
// isIntrinsicReturningPointerAliasingArgumentWithoutCapturing(Call, MustPreserveOffset = false)
fn atr_intrinsic_returns_aliasing_arg(cb: i32) -> bool {
    let id = call_iid(cb);
    if id == IID_launder_invariant_group || id == IID_strip_invariant_group || id == IID_ptrmask { return true; }
    if id == IID_threadlocal_address { return !func_has_fn_attr(inst_func(cb), AK_PresplitCoroutine); }
    let nm = if id != 0 { intr_name(id as i64) } else { "" };
    return nm == "llvm.aarch64.irg" || nm == "llvm.aarch64.tagp" || nm == "llvm.amdgcn.make.buffer.rsrc";
}
fn ilp_initialize(i: i32) {
    let p = aas[i].pos;
    let pk = aas[i].pk;
    if pk == IPK_RETURNED { aa_remove_assumed(i, ILP_IS_LOCALLY_CONSTRAINED); return; }
    if pk == IPK_CS_RETURNED {
        let f = irp_assoc_fn(p);
        if !func_is_decl(f) && !starts_with(val_name(f), "llvm.") { return; }
        let cb = irp_anchor(p);
        if atr_intrinsic_returns_aliasing_arg(cb) { return; }
        if me_only_reads(fn_memory_effects(f)) && func_has_fn_attr(f, AK_NoSync) { return; }
        aa_pessimistic(i);
        return;
    }
    if pk == IPK_ARGUMENT {
        let f = irp_assoc_fn(p);
        if !atr_is_callable_cc(globs[glob_of(f)].cc as i64) { aa_add_known(i, ILP_IS_LOCALLY_CONSTRAINED); return; }
        if !gv_has_local_linkage(f) { aa_remove_assumed(i, ILP_IS_LOCALLY_CONSTRAINED); }
    }
}
fn ilp_requires_no_alias(i: i32) -> bool {
    let pk = aas[i].pk;
    let p = aas[i].pos;
    if pk == IPK_FLOAT || pk == IPK_RETURNED || pk == IPK_CALL_SITE { return false; }
    if pk == IPK_CS_RETURNED { return !atr_intrinsic_returns_aliasing_arg(irp_anchor(p)); }
    if pk == IPK_ARGUMENT { return !atr_is_callable_cc(globs[glob_of(irp_assoc_fn(p))].cc as i64); }
    return true;
}
recursive fn ilp_update(i: i32) -> bool {
    var changed = ilp_update_no_alias(i);
    if ilp_requires_no_alias(i) && !aa_is_assumed(i, ILP_IS_NOALIAS) { return aa_pessimistic(i); }
    if ilp_update_no_effect(i) { changed = true; }
    if ilp_update_local_invariance(i) { changed = true; }
    return changed;
}
recursive fn ilp_update_no_alias(i: i32) -> bool {
    if aa_is_known(i, ILP_IS_NOALIAS) || !aa_is_assumed(i, ILP_IS_NOALIAS) { return false; }
    let p = aas[i].pos;
    let na = atr_get_aa(AAK_NO_ALIAS, p, i, DEP_REQUIRED);
    if na >= 0 {
        if aa_is_known(na, 1) { aa_add_known(i, ILP_IS_NOALIAS); return true; }
        if !aa_is_assumed(na, 1) { aa_remove_assumed(i, ILP_IS_NOALIAS); return true; }
        return false;
    }
    let arg = irp_assoc_arg(p);
    if arg >= 0 {
        if arg_has_attr(arg, AK_NoAlias) { aa_add_known(i, ILP_IS_NOALIAS); return false; }
        aa_remove_assumed(i, ILP_IS_NOALIAS);
        return true;
    }
    return false;
}
recursive fn ilp_update_no_effect(i: i32) -> bool {
    if aa_is_known(i, ILP_IS_NOEFFECT) || !aa_is_assumed(i, ILP_IS_NOEFFECT) { return false; }
    let p = aas[i].pos;
    if irp_assoc_fn(p) < 0 { return aa_pessimistic(i); }
    let av = irp_assoc_value(p);
    if is_inst(av) && iop(av) == OP_ALLOCA { return aa_pessimistic(i); }
    let ok = atr_check_uses(i, av, false, DEP_OPTIONAL, true, EQU_NONE) { u =>
        let user = uses[u].user;
        if is_inst(user) && iop(user) == OP_LOAD && inst_may_have_side_effects(user) { 0 } else { 1 }
    };
    if !ok { return aa_pessimistic(i); }
    let mb = atr_get_aa(AAK_MEM_BEHAVIOR, p, i, DEP_REQUIRED);
    if mb >= 0 {
        if !aa_is_assumed(mb, MB_NO_WRITES) { return aa_pessimistic(i); }
        if aa_is_known(mb, MB_NO_WRITES) { aa_add_known(i, ILP_IS_NOEFFECT); return false; }
        return false;
    }
    let arg = irp_assoc_arg(p);
    if arg >= 0 {
        if arg_has_attr(arg, AK_ReadOnly) || arg_has_attr(arg, AK_ReadNone) { aa_add_known(i, ILP_IS_NOEFFECT); return false; }
        return aa_pessimistic(i);
    }
    return false;
}
recursive fn ilp_check_pointer(i: i32, v: i32, uai: bool&) -> bool {
    if !ty_is_ptr(vals[v].ty as i32) { return true; }
    let o = atr_get_aa(AAK_INVARIANT_LOAD_POINTER, irp_value(v), i, DEP_REQUIRED);
    if o < 0 { return false; }
    if ilp_is_known_locally_invariant(o) { return true; }
    if !ilp_is_assumed_locally_invariant(o) { return false; }
    uai = true;
    return true;
}
recursive fn ilp_update_local_invariance(i: i32) -> bool {
    if aa_is_known(i, ILP_IS_LOCALLY_INVARIANT) || !aa_is_assumed(i, ILP_IS_LOCALLY_INVARIANT) { return false; }
    let p = aas[i].pos;
    let uo = atr_get_aa(AAK_UNDERLYING_OBJECTS, p, i, DEP_REQUIRED);
    if uo < 0 { return false; }
    var uai = false;
    let objs = av_new();
    uo_objects(uo, false, objs);
    for k in av_len(objs) { if !ilp_check_pointer(i, av_geti(objs, k), uai) { return aa_pessimistic(i); } }
    let anchor = irp_anchor(p);
    if irp_is_call(anchor) && atr_intrinsic_returns_aliasing_arg(anchor) {
        for k in cb_nargs(anchor) { if !ilp_check_pointer(i, cb_arg(anchor, k), uai) { return aa_pessimistic(i); } }
    }
    if !uai { aa_add_known(i, ILP_IS_LOCALLY_INVARIANT); return true; }
    return false;
}
recursive fn ilp_manifest(i: i32) -> bool {
    if !ilp_is_known_invariant(i) { return false; }
    var changed = false;
    let ptr = irp_assoc_value(aas[i].pos);
    atr_check_uses(i, ptr, false, DEP_OPTIONAL, true, EQU_NONE) { u =>
        let user = uses[u].user;
        if uses[u].val == ptr && is_inst(user) && atr_is_run_on(inst_func(user)) && inst_get_md(user, MDK_INVARIANT_LOAD) < 0 && iop(user) == OP_LOAD {
            let none: i32[0] = [];
            inst_set_md(user, MDK_INVARIANT_LOAD, md_get(MK_TUPLE, -1, none, false));
            changed = true;
        }
        1
    };
    return changed;
}

// ---------------------------------------------------------------------------------------------
// AAAddressSpace, AANoAliasAddrSpace: getFlatAddressSpace is nullopt outside GPU targets, both give up

fn as_initialize(i: i32) {
    if atr_is_target_gpu() { atr_not_ported("AAAddressSpace on a GPU target"); }
    aa_pessimistic(i);
}

// ---------------------------------------------------------------------------------------------
// AAAllocationInfo: aas[i].u1 AssumedAllocatedSize in bits + 2 (0: HasNoAllocationSize)

fn alloc_info_initialize(i: i32) {
    let pk = aas[i].pk;
    if pk == IPK_RETURNED || pk == IPK_CS_ARGUMENT { aa_pessimistic(i); }
}
fn alloc_info_change(i: i32, size: i64) -> bool {
    let cur = (aas[i].u1 as i64) - 2;
    if cur == -2 || cur != size { aas[i].u1 = (size + 2) as u64; return true; }
    return false;
}
recursive fn alloc_info_update(i: i32) -> bool {
    let p = aas[i].pos;
    let x = irp_ctx_i(p);
    if x < 0 || !is_inst(x) || iop(x) != OP_ALLOCA { return aa_pessimistic(i); }
    if !atr_has_assumed(AK_Captures, i, p, DEP_OPTIONAL) { return aa_pessimistic(i); }
    let pi = atr_get_aa(AAK_POINTER_INFO, p, i, DEP_REQUIRED);
    if pi < 0 { return aa_pessimistic(i); }
    if !aa_is_valid(pi) || pi_reaches_return(pi) { return aa_pessimistic(i); }
    let at = insts[inst_of(x)].ty2;
    let n = op(x, 0);
    if vals[n].kind != VK_CINT || vt_is_scalable_ty(at) { return aa_pessimistic(i); }
    let asize = (dl_alloc_size(at) as u64) * cint_lo(n);
    if asize == 0 { return aa_pessimistic(i); }
    let bins = bins_n(pi);
    if bins > 1 { return aa_pessimistic(i); }
    if bins == 0 { return alloc_info_change(i, 0); }
    let order = bins_order(pi);
    let r = bins_key(pi, av_get(order, 0));
    if r.offset != 0 { return aa_pessimistic(i); }
    let size_of_bin = (r.offset + r.size) as u64;
    if size_of_bin >= asize { return aa_pessimistic(i); }
    return alloc_info_change(i, (size_of_bin * 8) as i64);
}
fn alloc_info_manifest(i: i32) -> bool {
    let x = irp_ctx_i(aas[i].pos);
    if iop(x) != OP_ALLOCA { return false; }
    let bits = ((aas[i].u1 as i64) - 2) as u64;
    let nbytes = (bits + 7) / 8;
    let sz = c_int(T_I32, nbytes as i64);
    let ops: i32[1] = [sz];
    let a = create_inst(OP_ALLOCA, vals[x].ty as i32, ops);
    insts[inst_of(a)].ty2 = T_I8;
    insts[inst_of(a)].align = insts[inst_of(x)].align;
    insts[inst_of(a)].as_ = insts[inst_of(x)].as_;
    let nx = inst_next(x);
    inst_insert_before(a, nx);
    if vals[x].name >= 0 { set_name(a, val_name(x)); }
    return atr_change_after_manifest(irp_inst(x), a, true);
}

// ---------------------------------------------------------------------------------------------
// AANonConvergent

recursive fn nconv_update(i: i32) -> bool {
    var uai = false;
    let ok = atr_check_call_like(i, uai, false, false) { cb => nconv_cs_ok(i, cb) };
    if !ok { return aa_pessimistic(i); }
    return false;
}
recursive fn nconv_cs_ok(i: i32, cb: i32) -> bool {
    let callee = cb_callee(cb);
    if vals[callee].kind != VK_FUNC || starts_with(val_name(callee), "llvm.") { return false; }
    if func_is_decl(callee) { return !func_has_fn_attr(callee, AK_Convergent); }
    let o = atr_get_aa(AAK_NON_CONVERGENT, irp_function(callee), i, DEP_REQUIRED);
    return o >= 0 && aa_is_assumed(o, 1);
}
fn nconv_manifest(i: i32) -> bool {
    let p = aas[i].pos;
    if aa_is_known(i, 1) && atr_has_attr1(p, AK_Convergent) { atr_remove_attr1(p, AK_Convergent); return true; }
    return false;
}
