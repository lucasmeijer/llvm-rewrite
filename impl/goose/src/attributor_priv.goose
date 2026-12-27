// AAPrivatizablePtr (Argument, Floating, CallSiteArgument, CallSiteReturned, Returned) of
// llvm/lib/Transforms/IPO/AttributorAttributes.cpp: initialize, identifyPrivatizableType, updateImpl with the
// callback / direct call site compatibility checks, and manifest (which registers a signature rewrite).
// State: aas[i].s the BooleanState, u0 PrivatizableType + 2 (0: std::nullopt, 1: nullptr, else the type id + 2).
import std;
import ir;
import irutil;
import calls;
import instinfo;
import gen_attrs;
import vt;
import datalayout;
import tti;
import inline_cost;
import attributor;
import attributor_query;
import attributor_aas;
import attributor_fn;
import attributor_cleanup;

let PT_NOVAL: i64 = -2;
fn priv_ty(i: i32) -> i64 { (aas[i].u0 as i64) - 2 }
fn priv_set_ty(i: i32, t: i64) { aas[i].u0 = (t + 2) as u64; }
fn priv_construct(i: i32) { priv_set_ty(i, PT_NOVAL); }
// combineTypes
fn priv_combine_types(t0: i64, t1: i64) -> i64 {
    if t0 == PT_NOVAL { return t1; }
    if t1 == PT_NOVAL { return t0; }
    if t0 == t1 { return t0; }
    return -1;
}

recursive fn priv_initialize(i: i32) {
    let pk = aas[i].pk;
    if pk == IPK_ARGUMENT { return; }
    if pk == IPK_CS_ARGUMENT {
        if atr_has_attr1(aas[i].pos, AK_ByVal) { aa_optimistic(i); }
        return;
    }
    aa_pessimistic(i);
}

// isDenselyPacked
recursive fn priv_is_densely_packed(t: i32) -> bool {
    if !ty_is_sized(t) { return false; }
    if dl_size_bits(t) != dl_alloc_size(t) * 8 { return false; }
    let k = ty_kind(t);
    if ty_is_vector(t) || k == TK_ARRAY { return priv_is_densely_packed(ty_elem(t)); }
    if k != TK_STRUCT { return true; }
    var start: i64 = 0;
    for e in ty_count(t) {
        let et = ty_field(t, e);
        if !priv_is_densely_packed(et) { return false; }
        if start != dl_struct_offset(t, e) * 8 { return false; }
        start += dl_alloc_size(et) * 8;
    }
    return true;
}
// identifyReplacementTypes: pushed on at_stk
fn priv_replacement_types(t: i32) {
    let k = ty_kind(t);
    if k == TK_STRUCT { for e in ty_count(t) { at_stk.push(ty_field(t, e) as i64); } return; }
    if k == TK_ARRAY { for e in ty_count(t) { at_stk.push(ty_elem(t) as i64); } return; }
    at_stk.push(t as i64);
}

// AAPrivatizablePtrArgument::identifyPrivatizableType
recursive fn priv_arg_identify_type(i: i32) -> i64 {
    var uai = false;
    let p = aas[i].pos;
    let m = at_mark();
    let ks: i64[1] = [AK_ByVal];
    atr_get_attrs(p, ks, true);
    if at_stk.len > m {
        let a = at_stk[m] as i32;
        at_release(m);
        let known = atr_check_call_sites(i, true, uai) { acs => true };
        if known { return attrs[a].ty as i64; }
    } else { at_release(m); }
    var ty = PT_NOVAL;
    let argno = irp_cs_arg_no(p);
    let ok = atr_check_call_sites(i, true, uai) { acs =>
        let cp = irp_acs_argument(acs, argno);
        var good = irp_kind(cp) != IPK_INVALID;
        if good {
            let o = atr_get_aa(AAK_PRIVATIZABLE_PTR, cp, i, DEP_REQUIRED);
            if o < 0 { good = false; }
            else {
                ty = priv_combine_types(ty, priv_ty(o));
                good = ty == PT_NOVAL || ty >= 0;
            }
        }
        good
    };
    if !ok { return -1; }
    return ty;
}
// AAPrivatizablePtrFloating::identifyPrivatizableType
recursive fn priv_floating_identify_type(i: i32) -> i64 {
    let obj = get_underlying_object(irp_assoc_value(aas[i].pos), 10);
    if obj < 0 { return -1; }
    if is_inst(obj) && iop(obj) == OP_ALLOCA {
        let n = op(obj, 0);
        if vals[n].kind == VK_CINT && cint_lo(n) == 1 && ty_bits(vals[n].ty) >= 1 { return insts[inst_of(obj)].ty2 as i64; }
    }
    if vals[obj].kind == VK_ARG {
        let o = atr_get_aa(AAK_PRIVATIZABLE_PTR, irp_argument(obj), i, DEP_REQUIRED);
        if o >= 0 && aa_is_assumed(o, 1) { return priv_ty(o); }
    }
    return -1;
}

// TTI->areTypesABICompatible(Caller, Callee, Types)
fn priv_types_abi_compatible(caller: i32, callee: i32, tys: const i32[:]) -> bool {
    let m = globs[glob_of(caller)].module;
    tti_init_function(caller, m);
    if callee < 0 { atr_not_ported("areTypesABICompatible without a called function"); }
    if tti_kind != TTI_X86 {
        return ic_fn_str_eq(caller, callee, "target-cpu") && ic_fn_str_eq(caller, callee, "target-features");
    }
    return x86_are_types_abi_compatible(caller, callee, tys, m);
}

recursive fn priv_update(i: i32) -> bool {
    let pk = aas[i].pk;
    let p = aas[i].pos;
    if pk == IPK_CS_ARGUMENT {
        let t = priv_floating_identify_type(i);
        priv_set_ty(i, t);
        if t == PT_NOVAL { return false; }
        if t < 0 { return aa_pessimistic(i); }
        if !atr_has_assumed(AK_Captures, i, p, DEP_REQUIRED) { return aa_pessimistic(i); }
        if !atr_has_assumed(AK_NoAlias, i, p, DEP_REQUIRED) { return aa_pessimistic(i); }
        let ro, kn = atr_is_assumed_read_only(p, i);
        if !ro { return aa_pessimistic(i); }
        return false;
    }
    if pk != IPK_ARGUMENT { atr_fatal("internal: AAPrivatizablePtr(Floating|Returned|CallSiteReturned)::updateImpl"); }
    let t = priv_arg_identify_type(i);
    priv_set_ty(i, t);
    if t == PT_NOVAL { return false; }
    if t < 0 { return aa_pessimistic(i); }
    atr_get_aa(AAK_ALIGN, irp_value(irp_assoc_value(p)), i, DEP_OPTIONAL);
    let pt = t as i32;
    if !atr_has_attr1(p, AK_ByVal) && !priv_is_densely_packed(pt) { return aa_pessimistic(i); }
    let m = at_mark();
    priv_replacement_types(pt);
    let rh = av_new();
    for j in m..at_stk.len { av_push(rh, at_stk[j]); }
    at_release(m);
    return priv_update_arg_checks(i, pt, rh);
}
recursive fn priv_update_arg_checks(i: i32, pt: i32, rh: i32) -> bool {
    var uai = false;
    let ok = atr_check_call_sites(i, true, uai) { acs =>
        let cb = acs.cb;
        let callee = cb_callee(cb);
        priv_abi_ok(inst_func(cb), if vals[callee].kind == VK_FUNC { callee } else { -1 }, rh)
    };
    if !ok { return aa_pessimistic(i); }
    let arg = irp_assoc_arg(aas[i].pos);
    if !atr_is_valid_function_signature_rewrite(arg, rh) { return aa_pessimistic(i); }
    let argno = arg_no(arg);
    // IsCompatiblePrivArgOfOtherCallSite
    let ok2 = atr_check_call_sites(i, true, uai) { acs =>
        var good = false;
        if !acs_is_callback(acs) && !atr_call_is_indirect(acs.cb) { good = priv_compatible_of_callback(i, acs.cb, argno); }
        else if acs_is_callback(acs) { good = priv_compatible_of_direct_cs(i, acs, argno); }
        good
    };
    if !ok2 { return aa_pessimistic(i); }
    return false;
}
fn priv_abi_ok(caller: i32, callee: i32, rh: i32) -> bool {
    var tys: i32[>..<] = [];
    for k in av_len(rh) { tys.push(av_geti(rh, k)); }
    return priv_types_abi_compatible(caller, callee, tys);
}
// IsCompatiblePrivArgOfCallback
recursive fn priv_compatible_of_callback(i: i32, cb: i32, argno: i64) -> bool {
    let m = at_mark();
    acs_callback_uses(cb);
    let cbu = av_new();
    for j in m..at_stk.len { av_push(cbu, at_stk[j]); }
    at_release(m);
    for j in av_len(cbu) {
        let a = acs_from_use(av_geti(cbu, j));
        let cf = acs_called_function(a);
        for k in func_nargs(cf) {
            if acs_arg_no(a, k) != argno { continue; }
            let o = atr_get_aa(AAK_PRIVATIZABLE_PTR, irp_value(func_arg(cf, k)), i, DEP_REQUIRED);
            if o >= 0 && aa_is_valid(o) {
                let t = priv_ty(o);
                if t == PT_NOVAL { continue; }
                if t == priv_ty(i) { continue; }
            }
            return false;
        }
    }
    return true;
}
// IsCompatiblePrivArgOfDirectCS
recursive fn priv_compatible_of_direct_cs(i: i32, a: Acs, argno: i64) -> bool {
    let dc_argno = acs_arg_no(a, argno);
    let callee = cb_callee(a.cb);
    if vals[callee].kind == VK_FUNC && dc_argno < func_nargs(callee) {
        let o = atr_get_aa(AAK_PRIVATIZABLE_PTR, irp_value(func_arg(callee, dc_argno)), i, DEP_REQUIRED);
        if o >= 0 && aa_is_valid(o) {
            let t = priv_ty(o);
            if t == PT_NOVAL { return true; }
            if t == priv_ty(i) { return true; }
        }
    }
    return false;
}

recursive fn priv_manifest(i: i32) -> bool {
    if aas[i].pk != IPK_ARGUMENT { return false; }
    let t = priv_ty(i);
    if t < 0 { return false; }
    // the tail calls of the function (new allocas must not escape into tail recursion)
    let tails = av_new();
    var uai = false;
    let ok = atr_check_insts(i, [OP_CALL], uai, false, false) { ci => priv_push_tail(tails, ci) };
    if !ok { return false; }
    let arg = irp_assoc_arg(aas[i].pos);
    let al = atr_get_aa(AAK_ALIGN, irp_value(arg), i, DEP_NONE);
    let m = at_mark();
    priv_replacement_types(t as i32);
    let rh = av_new();
    for j in m..at_stk.len { av_push(rh, at_stk[j]); }
    at_release(m);
    if atr_register_function_signature_rewrite(arg, rh, ARI_PRIV, i, al, tails) { return true; }
    return false;
}
fn priv_push_tail(tails: i32, ci: i32) -> bool {
    let tk = insts[inst_of(ci)].pred;
    if tk == 1 || tk == 2 { av_push(tails, ci as i64); }
    return true;
}
