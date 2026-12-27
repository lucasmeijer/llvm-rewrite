// The abstract attributes of llvm/lib/Transforms/IPO/AttributorAttributes.cpp: the AA dispatch (LLVM's virtual
// initialize / updateImpl / manifest / getState) as switches on (kind, position kind), and isImpliedByIR from
// llvm/include/llvm/Transforms/IPO/Attributor.h. The framework is attributor.goose.
//
// The class of an AA (e.g. AANoFreeFloating vs. AANoFreeCallSiteArgument) is its (kind, position kind) pair.
// Kinds that are not ported fail loudly when they are created.
import std;
import ir;
import irutil;
import calls;
import instinfo;
import gen_attrs;
import gen_iids;
import vt;
import attributor;
import attributor_query;
import knownbits;
import poison;
import domtree;
import memloc;
import build_libcalls;
import tli;
import attributor_fn;
import attributor_memory;
import attributor_dead;
import attributor_ub;
import attributor_cleanup;
import attributor_h2s;
import attributor_pv;
import attributor_nn;
import attributor_reach;
import attributor_misc;
import attributor_pcv;
import attributor_vcr;
import attributor_pi;
import attributor_ptr;
import attributor_priv;
import attributor_ici;
import attributor_rewrite;
import openmp_icv;
import openmp_ed;
import openmp_aas;
import openmp_ki;
import openmp_ki_manifest;

// ---------------------------------------------------------------------------------------------
// The dispatch

fn aa_ported(k: u8) -> bool {
    return k == AAK_NO_UNWIND || k == AAK_NO_SYNC || k == AAK_NO_FREE || k == AAK_MUST_PROGRESS || k == AAK_NO_RECURSE ||
        k == AAK_WILL_RETURN || k == AAK_NO_RETURN || k == AAK_MEM_BEHAVIOR || k == AAK_IS_DEAD || k == AAK_UNDEFINED_BEHAVIOR || k == AAK_HEAP_TO_STACK || k == AAK_POTENTIAL_VALUES || k == AAK_NON_NULL || k == AAK_NO_UNDEF || k == AAK_NO_CAPTURE || k == AAK_CALL_EDGES || k == AAK_INTRA_REACH || k == AAK_INTER_REACH || k == AAK_MEM_LOCATION || k == AAK_UNDERLYING_OBJECTS || k == AAK_ASSUMPTION_INFO || k == AAK_DENORMAL_FP || k == AAK_NO_FPCLASS || k == AAK_INSTANCE_INFO || k == AAK_POTENTIAL_CONSTANT_VALUES || k == AAK_VALUE_CONSTANT_RANGE || k == AAK_POINTER_INFO || k == AAK_DEREFERENCEABLE || k == AAK_ALIGN || k == AAK_NO_ALIAS || k == AAK_PRIVATIZABLE_PTR || k == AAK_INVARIANT_LOAD_POINTER || k == AAK_ADDRESS_SPACE || k == AAK_NO_ALIAS_ADDR_SPACE || k == AAK_ALLOCATION_INFO || k == AAK_NON_CONVERGENT ||
        k == AAK_INDIRECT_CALL_INFO || k == AAK_GLOBAL_VALUE_INFO || k == AAK_ICV_TRACKER || k == AAK_EXECUTION_DOMAIN || k == AAK_HEAP_TO_SHARED ||
        k == AAK_KERNEL_INFO || k == AAK_FOLD_RUNTIME_CALL;
}

recursive fn aa_construct(i: i32) {
    let k = aas[i].kind;
    if !aa_ported(k) { fatal(str("attributor: ", aa_kind_name(k), " is not ported yet")); }
    if k == AAK_UNDEFINED_BEHAVIOR { ub_construct(i); }
    if k == AAK_POTENTIAL_VALUES { pv_construct(i); }
    if k == AAK_CALL_EDGES { ce_construct(i); }
    if k == AAK_MEM_LOCATION { ml_construct(i); }
    if k == AAK_UNDERLYING_OBJECTS { uo_construct(i); }
    if k == AAK_ASSUMPTION_INFO { asi_construct(i); }
    if k == AAK_POTENTIAL_CONSTANT_VALUES { pcv_construct(i); }
    if k == AAK_VALUE_CONSTANT_RANGE { vcr_construct(i); }
    if k == AAK_POINTER_INFO { pi_construct(i); }
    if k == AAK_DEREFERENCEABLE { deref_construct(i); }
    if k == AAK_PRIVATIZABLE_PTR { priv_construct(i); }
    if k == AAK_INTRA_REACH || k == AAK_INTER_REACH { rq_construct(i); }
    if k == AAK_INDIRECT_CALL_INFO { ici_construct(i); }
    if k == AAK_GLOBAL_VALUE_INFO { gvi_construct(i); }
    if k == AAK_ICV_TRACKER { icv_construct(i); }
    if k == AAK_EXECUTION_DOMAIN { ed_construct(i); }
    if k == AAK_HEAP_TO_SHARED { hsh_construct(i); }
    if k == AAK_KERNEL_INFO { ki_construct(i); }
    if k == AAK_FOLD_RUNTIME_CALL { frc_construct(i); }
}

fn atr_set_tli_fn(i: i32) { let f = irp_anchor_scope(aas[i].pos); if f >= 0 { tli_cur_fn = f; } }
recursive fn aa_initialize(i: i32) {
    atr_set_tli_fn(i);
    let k = aas[i].kind;
    let p = aas[i].pos;
    let pk = aas[i].pk;
    if k == AAK_WILL_RETURN {
        if pk == IPK_FUNCTION {
            let f = irp_anchor_scope(p);
            if func_is_decl(f) || wr_may_contain_unbounded_cycle(f) { aa_pessimistic(i); }
        }
    } else if k == AAK_NO_FREE {
        if pk == IPK_RETURNED { atr_fatal("internal: NoFree is not applicable to function returns"); }
    } else if k == AAK_MEM_BEHAVIOR {
        mb_initialize(i);
    } else if k == AAK_IS_DEAD {
        dead_initialize(i);
    } else if k == AAK_HEAP_TO_STACK {
        h2s_initialize(i);
    } else if k == AAK_POTENTIAL_VALUES {
        pv_initialize(i);
    } else if k == AAK_NON_NULL {
        nn_initialize(i);
    } else if k == AAK_NO_UNDEF {
        nu_undef_initialize(i);
    } else if k == AAK_NO_CAPTURE {
        nc_initialize(i);
    } else if k == AAK_MEM_LOCATION {
        ml_initialize(i);
    } else if k == AAK_ASSUMPTION_INFO {
        asi_initialize(i);
    } else if k == AAK_DENORMAL_FP {
        dn_initialize(i);
    } else if k == AAK_NO_FPCLASS {
        fpc_initialize(i);
    } else if k == AAK_INSTANCE_INFO {
        ii_initialize(i);
    } else if k == AAK_POTENTIAL_CONSTANT_VALUES {
        pcv_initialize(i);
    } else if k == AAK_VALUE_CONSTANT_RANGE {
        vcr_initialize(i);
    } else if k == AAK_DEREFERENCEABLE {
        deref_initialize(i);
    } else if k == AAK_ALIGN {
        align_initialize(i);
    } else if k == AAK_PRIVATIZABLE_PTR {
        priv_initialize(i);
    } else if k == AAK_INVARIANT_LOAD_POINTER {
        ilp_initialize(i);
    } else if k == AAK_ADDRESS_SPACE || k == AAK_NO_ALIAS_ADDR_SPACE {
        as_initialize(i);
    } else if k == AAK_ALLOCATION_INFO {
        alloc_info_initialize(i);
    } else if k == AAK_INDIRECT_CALL_INFO {
        ici_initialize(i);
    } else if k == AAK_ICV_TRACKER {
        icv_initialize(i);
    } else if k == AAK_EXECUTION_DOMAIN {
        ed_initialize(i);
    } else if k == AAK_HEAP_TO_SHARED {
        hsh_initialize(i);
    } else if k == AAK_KERNEL_INFO {
        if pk == IPK_FUNCTION { ki_fn_initialize(i); } else { ki_cs_initialize(i); }
    } else if k == AAK_FOLD_RUNTIME_CALL {
        frc_initialize(i);
    }
}

recursive fn aa_update_impl(i: i32) -> bool {
    atr_set_tli_fn(i);
    let k = aas[i].kind;
    let pk = aas[i].pk;
    let p = aas[i].pos;
    if k == AAK_NO_UNWIND {
        if pk == IPK_CALL_SITE { return aa_callee_to_call_site(i, AK_NoUnwind); }
        return nu_update(i);
    }
    if k == AAK_NO_SYNC {
        if pk == IPK_CALL_SITE { return aa_callee_to_call_site(i, AK_NoSync); }
        return ns_update(i);
    }
    if k == AAK_NO_FREE {
        if pk == IPK_FUNCTION { return nf_function_update(i); }
        if pk == IPK_CALL_SITE { return aa_callee_to_call_site(i, AK_NoFree); }
        if pk == IPK_CS_ARGUMENT {
            let arg = irp_assoc_arg(p);
            if arg < 0 { return aa_pessimistic(i); }
            if atr_has_assumed(AK_NoFree, i, irp_argument(arg), DEP_REQUIRED) { return false; }
            return aa_pessimistic(i);
        }
        return nf_floating_update(i);
    }
    if k == AAK_MUST_PROGRESS {
        if pk == IPK_FUNCTION { return mp_function_update(i); }
        if !atr_has_assumed(AK_MustProgress, i, irp_function(irp_anchor_scope(p)), DEP_REQUIRED) { return aa_pessimistic(i); }
        return false;
    }
    if k == AAK_NO_RECURSE {
        if pk == IPK_CALL_SITE { return aa_callee_to_call_site(i, AK_NoRecurse); }
        return nr_function_update(i);
    }
    if k == AAK_WILL_RETURN {
        if pk == IPK_CALL_SITE {
            if wr_implied_by_mustprogress_and_readonly(i, false) { return false; }
            return aa_callee_to_call_site(i, AK_WillReturn);
        }
        return wr_update(i);
    }
    if k == AAK_NO_RETURN {
        if pk == IPK_CALL_SITE { return aa_callee_to_call_site(i, AK_NoReturn); }
        return nr_noreturn_update(i);
    }
    if k == AAK_MEM_BEHAVIOR { return mb_update(i); }
    if k == AAK_IS_DEAD { return dead_update(i); }
    if k == AAK_UNDEFINED_BEHAVIOR { return ub_update(i); }
    if k == AAK_HEAP_TO_STACK { return h2s_update(i); }
    if k == AAK_POTENTIAL_VALUES { return pv_update(i); }
    if k == AAK_NON_NULL { return nn_update(i); }
    if k == AAK_NO_UNDEF { return nu_undef_update(i); }
    if k == AAK_NO_CAPTURE { return nc_update_dispatch(i); }
    if k == AAK_CALL_EDGES { if aas[i].pk == IPK_CALL_SITE { return ce_call_site_update(i); } return ce_function_update(i); }
    if k == AAK_INTRA_REACH { return intra_update(i); }
    if k == AAK_INTER_REACH { return rq_update(i); }
    if k == AAK_MEM_LOCATION { if aas[i].pk == IPK_FUNCTION { return ml_function_update(i); } return ml_call_site_update(i); }
    if k == AAK_UNDERLYING_OBJECTS { return uo_update(i); }
    if k == AAK_ASSUMPTION_INFO { return asi_update(i); }
    if k == AAK_DENORMAL_FP { return dn_update(i); }
    if k == AAK_NO_FPCLASS { return fpc_update(i); }
    if k == AAK_INSTANCE_INFO { return ii_update(i); }
    if k == AAK_POTENTIAL_CONSTANT_VALUES { return pcv_update(i); }
    if k == AAK_VALUE_CONSTANT_RANGE { return vcr_update(i); }
    if k == AAK_POINTER_INFO { return pi_update(i); }
    if k == AAK_DEREFERENCEABLE { return deref_update(i); }
    if k == AAK_ALIGN { return align_update(i); }
    if k == AAK_NO_ALIAS { return na_update(i); }
    if k == AAK_PRIVATIZABLE_PTR { return priv_update(i); }
    if k == AAK_INVARIANT_LOAD_POINTER { return ilp_update(i); }
    if k == AAK_ADDRESS_SPACE || k == AAK_NO_ALIAS_ADDR_SPACE { return aa_pessimistic(i); }
    if k == AAK_ALLOCATION_INFO { return alloc_info_update(i); }
    if k == AAK_NON_CONVERGENT { return nconv_update(i); }
    if k == AAK_INDIRECT_CALL_INFO { return ici_update(i); }
    if k == AAK_GLOBAL_VALUE_INFO { return gvi_update(i); }
    if k == AAK_ICV_TRACKER { return icv_update(i); }
    if k == AAK_EXECUTION_DOMAIN { return ed_update(i); }
    if k == AAK_HEAP_TO_SHARED { return hsh_update(i); }
    if k == AAK_KERNEL_INFO { if pk == IPK_FUNCTION { return ki_fn_update(i); } return ki_cs_update(i); }
    if k == AAK_FOLD_RUNTIME_CALL { return frc_update(i); }
    atr_not_ported(str("updateImpl of ", aa_kind_name(k)));
    return false;
}

recursive fn aa_manifest(i: i32) -> bool {
    atr_set_tli_fn(i);
    let k = aas[i].kind;
    let pk = aas[i].pk;
    if k == AAK_CALL_EDGES || k == AAK_INTRA_REACH || k == AAK_INTER_REACH || k == AAK_UNDERLYING_OBJECTS ||
       k == AAK_POINTER_INFO || k == AAK_GLOBAL_VALUE_INFO || k == AAK_ADDRESS_SPACE || k == AAK_NO_ALIAS_ADDR_SPACE ||
       k == AAK_INSTANCE_INFO || k == AAK_POTENTIAL_CONSTANT_VALUES {
        return false;
    }
    if k == AAK_NO_FREE && pk == IPK_CS_RETURNED { return false; }
    if k == AAK_MEM_BEHAVIOR { return mb_manifest(i); }
    if k == AAK_IS_DEAD { return dead_manifest(i); }
    if k == AAK_UNDEFINED_BEHAVIOR { return ub_manifest(i); }
    if k == AAK_HEAP_TO_STACK { return h2s_manifest(i); }
    if k == AAK_POTENTIAL_VALUES { return pv_manifest(i); }
    if k == AAK_ASSUMPTION_INFO { return asi_manifest(i); }
    if k == AAK_DENORMAL_FP { return dn_manifest(i); }
    if k == AAK_VALUE_CONSTANT_RANGE { return vcr_manifest(i); }
    if k == AAK_DEREFERENCEABLE { return deref_manifest(i); }
    if k == AAK_ALIGN { return align_manifest(i); }
    if k == AAK_PRIVATIZABLE_PTR { return priv_manifest(i); }
    if k == AAK_INVARIANT_LOAD_POINTER { return ilp_manifest(i); }
    if k == AAK_ALLOCATION_INFO { return alloc_info_manifest(i); }
    if k == AAK_NON_CONVERGENT { return nconv_manifest(i); }
    if k == AAK_INDIRECT_CALL_INFO { return ici_manifest(i); }
    if k == AAK_ICV_TRACKER { return icv_manifest(i); }
    if k == AAK_EXECUTION_DOMAIN { return ed_manifest(i); }
    if k == AAK_HEAP_TO_SHARED { return hsh_manifest(i); }
    if k == AAK_KERNEL_INFO { return ki_manifest(i); }
    if k == AAK_FOLD_RUNTIME_CALL { return frc_manifest(i); }
    if k == AAK_NO_UNDEF { return nu_undef_manifest(i); }
    if !aa_ported(k) { atr_not_ported(str("manifest of ", aa_kind_name(k))); }
    return aa_ir_attribute_manifest(i);
}

// IRAttribute::manifest with getDeducedAttributes
recursive fn aa_ir_attribute_manifest(i: i32) -> bool {
    let p = aas[i].pos;
    let v = irp_assoc_value(p);
    if is_undef_or_poison(v) { return false; }
    let a = aa_deduced_attribute(i);
    if a < 0 { return false; }
    return atr_manifest_attr1(p, a, false);
}
// getDeducedAttributes (every kind deduces at most one attribute)
recursive fn aa_deduced_attribute(i: i32) -> i32 {
    let k = aas[i].kind;
    if k == AAK_NO_UNWIND { return attr_enum(AK_NoUnwind); }
    if k == AAK_NO_SYNC { return attr_enum(AK_NoSync); }
    if k == AAK_NO_FREE { return attr_enum(AK_NoFree); }
    if k == AAK_NON_NULL { return attr_enum(AK_NonNull); }
    if k == AAK_MUST_PROGRESS { return attr_enum(AK_MustProgress); }
    if k == AAK_NO_RECURSE { return attr_enum(AK_NoRecurse); }
    if k == AAK_WILL_RETURN { return attr_enum(AK_WillReturn); }
    if k == AAK_NO_RETURN { return attr_enum(AK_NoReturn); }
    if k == AAK_NO_ALIAS { return attr_enum(AK_NoAlias); }
    if k == AAK_NO_UNDEF { return attr_enum(AK_NoUndef); }
    if k == AAK_NO_CAPTURE { return nc_deduced_attribute(i); }
    if k == AAK_MEM_LOCATION { return ml_deduced_attribute(i); }
    if k == AAK_NO_FPCLASS { return attr_int(AK_NoFPClass, aas[i].s.assumed); }
    if k == AAK_DEREFERENCEABLE { return deref_deduced_attribute(i); }
    if k == AAK_ALIGN { return align_deduced_attribute(i); }
    if k == AAK_MEM_BEHAVIOR {
        let dk = mb_deduced_kind(aas[i].s);
        if dk == 0 { return -1; }
        return attr_enum(dk);
    }
    atr_not_ported(str("getDeducedAttributes of ", aa_kind_name(k)));
    return -1;
}

// the AbstractState virtuals
fn aa_is_valid(i: i32) -> bool {
    if aas[i].kind == AAK_KERNEL_INFO { return true; }
    if aas[i].kind == AAK_ASSUMPTION_INFO { return asi_is_valid(i); }
    if aas[i].kind == AAK_DENORMAL_FP { return dn_is_valid(i); }
    if aas[i].kind == AAK_VALUE_CONSTANT_RANGE { return vcr_is_valid(i); }
    return bs_is_valid(aas[i].s);
}
fn aa_is_fix(i: i32) -> bool {
    if aas[i].kind == AAK_KERNEL_INFO { return ki_is_fix(i); }
    if aas[i].kind == AAK_ASSUMPTION_INFO { return asi_is_fix(i); }
    if aas[i].kind == AAK_DENORMAL_FP { return aas[i].b0; }
    if aas[i].kind == AAK_VALUE_CONSTANT_RANGE { return vcr_is_fix(i); }
    if aas[i].kind == AAK_DEREFERENCEABLE { return deref_is_fix(i); }
    return bs_is_fix(aas[i].s);
}
fn aa_optimistic(i: i32) -> bool {
    if aas[i].kind == AAK_KERNEL_INFO { kis_optimistic(aas[i].x); return false; }
    if aas[i].kind == AAK_ASSUMPTION_INFO { asi_optimistic(i); return false; }
    if aas[i].kind == AAK_DENORMAL_FP { let c = !aas[i].b0; aas[i].b0 = true; return c; }
    if aas[i].kind == AAK_VALUE_CONSTANT_RANGE { vcr_optimistic(i); return true; }
    if aas[i].kind == AAK_DEREFERENCEABLE { aas[i].s = bs_optimistic(aas[i].s); aas[i].g = bs_optimistic(aas[i].g); return false; }
    aas[i].s = bs_optimistic(aas[i].s);
    return false;
}
fn aa_pessimistic(i: i32) -> bool {
    let k = aas[i].kind;
    if k == AAK_KERNEL_INFO { kis_pessimistic(aas[i].x); return true; }
    if k == AAK_FOLD_RUNTIME_CALL { return frc_pessimistic(i); }
    if k == AAK_ASSUMPTION_INFO { asi_pessimistic(i); return true; }
    if k == AAK_DENORMAL_FP { let c = !aas[i].b0; aas[i].b0 = true; return c; }
    if k == AAK_VALUE_CONSTANT_RANGE { vcr_pessimistic(i); return true; }
    if k == AAK_DEREFERENCEABLE { aas[i].s = bs_pessimistic(aas[i].s); aas[i].g = bs_pessimistic(aas[i].g); return true; }
    if k == AAK_PRIVATIZABLE_PTR { aas[i].s = bs_pessimistic(aas[i].s); priv_set_ty(i, -1); return true; }
    if k == AAK_MEM_LOCATION { ml_pessimistic_accesses(i); }
    if k == AAK_POTENTIAL_VALUES && aas[i].pk != IPK_RETURNED && aas[i].pk != IPK_CS_RETURNED { pv_impl_pessimistic(i); return true; }
    aas[i].s = bs_pessimistic(aas[i].s);
    return true;
}

// AAMemoryLocation state queries
let ML_NO_LOCAL_MEM: u64 = 1;
let ML_NO_CONST_MEM: u64 = 2;
let ML_NO_GLOBAL_INTERNAL_MEM: u64 = 4;
let ML_NO_GLOBAL_EXTERNAL_MEM: u64 = 8;
let ML_NO_GLOBAL_MEM: u64 = 12;
let ML_NO_ARGUMENT_MEM: u64 = 16;
let ML_NO_INACCESSIBLE_MEM: u64 = 32;
let ML_NO_MALLOCED_MEM: u64 = 64;
let ML_NO_UNKOWN_MEM: u64 = 128;
let ML_NO_LOCATIONS: u64 = 255;
let ML_VALID_STATE: u64 = 256;
let ML_BEST_STATE: u64 = 511;
fn ml_inverse_location(loc: u64, and_local: bool, and_const: bool) -> u64 {
    var m = loc;
    if and_local { m |= ML_NO_LOCAL_MEM; }
    if and_const { m |= ML_NO_CONST_MEM; }
    return ML_NO_LOCATIONS & ~m;
}
fn ml_is_assumed_stack_only(s: BS) -> bool { bs_is_assumed(s, ml_inverse_location(ML_NO_LOCAL_MEM, true, true)) }
fn ml_is_assumed_read_none(s: BS) -> bool { bs_is_assumed(s, ML_NO_LOCATIONS) || ml_is_assumed_stack_only(s) }
fn ml_is_known_read_none(s: BS) -> bool { bs_is_known(s, ML_NO_LOCATIONS) }

fn atr_reset_ext_tables() { pias.clear(); pies.clear(); cpxs.clear(); pi_big = ah_new_map(); at_pom = 0; vces.clear(); pcv_aps.clear(); dfes.clear(); ubes.clear(); rqs.clear(); at_exclusion_sets = av_new(); ici_reset(); rw_reset(); ed_reset(); ki_reset(); ki_callbacks_reset(); }

// ---------------------------------------------------------------------------------------------
// isImpliedByIR of the kinds with their own

// AAWillReturn::isImpliedByIR
recursive fn aa_will_return_implied_by_ir(p: Irp, ign: bool) -> bool {
    if atr_default_implied_by_ir(p, AK_WillReturn, ign) { return true; }
    if !aa_implied_by_mustprogress_and_readonly(p) { return false; }
    atr_manifest_attr1(p, attr_enum(AK_WillReturn), false);
    return true;
}
// AANoCapture::isImpliedByIR
recursive fn aa_no_capture_implied_by_ir(p: Irp, ign: bool) -> bool {
    let v = irp_assoc_value(p);
    if !is_constant(v) && !irp_is_argument_position(p) { return !has_uses(v); }
    if is_undef_or_poison(v) || (vals[v].kind == VK_CNULL && ptr_as(vals[v].ty as i32) == 0) { return true; }
    let m = at_mark();
    let ks: i64[1] = [AK_Captures];
    atr_get_attrs(p, ks, true);
    for j in m..at_stk.len { if attrs[at_stk[j] as i32].i1 == 0 { at_release(m); return true; } }
    at_release(m);
    if irp_kind(p) == IPK_CS_ARGUMENT {
        let a = irp_assoc_arg(p);
        if a >= 0 {
            let m2 = at_mark();
            let ks2: i64[2] = [AK_Captures, AK_ByVal];
            atr_get_attrs(irp_argument(a), ks2, true);
            var nc = false;
            for j in m2..at_stk.len { let x = at_stk[j] as i32; if attrs[x].kind as i64 == AK_ByVal || attrs[x].i1 == 0 { nc = true; } }
            at_release(m2);
            if nc { atr_manifest_attr1(p, attr_int(AK_Captures, 0), false); return true; }
        }
    }
    let f = irp_assoc_fn(p);
    if f >= 0 {
        let st = nc_determine_function_capture_capabilities(p, f, bs_new(NC_NO_CAPTURE));
        if bs_is_known(st, NC_NO_CAPTURE) { atr_manifest_attr1(p, attr_int(AK_Captures, 0), false); return true; }
    }
    return false;
}
// AANoCapture::determineFunctionCaptureCapabilities
fn nc_determine_function_capture_capabilities(p: Irp, f: i32, st0: BS) -> BS {
    var st = st0;
    let read_only = me_only_reads(fn_memory_effects(f));
    let no_throw = func_has_fn_attr(f, AK_NoUnwind);
    let is_void = ty_kind(ty_fn_ret(globs[glob_of(f)].vty)) == TK_VOID;
    if read_only && no_throw && is_void { return bs_add_known(st, NC_NO_CAPTURE); }
    if read_only { st = bs_add_known(st, NC_NOT_CAPTURED_IN_MEM); }
    if no_throw && is_void { st = bs_add_known(st, NC_NOT_CAPTURED_IN_RET); }
    let argno = irp_callee_arg_no(p);
    if !no_throw || argno < 0 || !alist_has_somewhere(globs[glob_of(f)].attrs, AK_Returned) { return st; }
    for u in func_nargs(f) {
        if !arg_has_attr(func_arg(f, u), AK_Returned) { continue; }
        if u == argno { st = bs_remove_assumed(st, NC_NOT_CAPTURED_IN_RET); }
        else if read_only { st = bs_add_known(st, NC_NO_CAPTURE); }
        else { st = bs_add_known(st, NC_NOT_CAPTURED_IN_RET); }
        break;
    }
    return st;
}
// AANoSync::isImpliedByIR
recursive fn aa_no_sync_implied_by_ir(p: Irp, ign: bool) -> bool {
    let ks: i64[1] = [AK_NoSync];
    if atr_has_attr(p, ks, ign, AK_NoSync) { return true; }
    let f = irp_assoc_fn(p);
    if f < 0 || func_has_fn_attr(f, AK_Convergent) { return false; }
    let m = at_mark();
    let km: i64[1] = [AK_Memory];
    atr_get_attrs(p, km, ign);
    var me = me_all(MR_MODREF);
    for j in m..at_stk.len { me &= attrs[at_stk[j] as i32].i1; }
    at_release(m);
    if !me_only_reads(me) { return false; }
    atr_manifest_attr1(p, attr_enum(AK_NoSync), false);
    return true;
}
// AANoAlias::isImpliedByIR
recursive fn aa_no_alias_implied_by_ir(p: Irp, ign0: bool) -> bool {
    var ign = ign0;
    let v = irp_assoc_value(p);
    if irp_kind(p) != IPK_CS_ARGUMENT {
        if is_inst(v) && iop(v) == OP_ALLOCA { return true; }
    } else {
        ign = true;
    }
    if is_undef_or_poison(v) { return true; }
    if vals[v].kind == VK_CNULL && !null_pointer_is_defined(irp_anchor_scope(p), ptr_as(vals[v].ty as i32)) { return true; }
    let ks: i64[2] = [AK_ByVal, AK_NoAlias];
    return atr_has_attr(p, ks, ign, AK_NoAlias);
}
// AANonNull::isImpliedByIR
recursive fn aa_non_null_implied_by_ir(p: Irp, ign: bool) -> bool {
    let f = irp_anchor_scope(p);
    var r = false;
    if !null_pointer_is_defined(f, ptr_as(irp_assoc_type(p))) {
        let ks: i64[2] = [AK_NonNull, AK_Dereferenceable];
        r = atr_has_attr(p, ks, ign, AK_NonNull);
    } else {
        let ks: i64[1] = [AK_NonNull];
        r = atr_has_attr(p, ks, ign, AK_NonNull);
    }
    if r { return true; }
    let have_dt = f >= 0 && !func_is_decl(f) && atr_have_analyses();
    let w = av_new();
    if irp_kind(p) != IPK_RETURNED {
        av_push(w, irp_assoc_value(p) as i64);
        av_push(w, irp_ctx_i(p) as i64);
    } else {
        var uai = false;
        let rops: i64[1] = [OP_RET];
        let ok = atr_check_fn_insts(irp_assoc_fn(p), -1, rops, uai, false, true) { ri => av_push(w, op(ri, 0) as i64); av_push(w, ri as i64); true };
        if !ok { return false; }
    }
    for k in av_len(w) / 2 {
        if !atr_is_known_non_zero(av_geti(w, 2 * k), av_geti(w, 2 * k + 1), have_dt, f) { return false; }
    }
    atr_manifest_attr1(p, attr_enum(AK_NonNull), false);
    return true;
}
// isKnownNonZero(V, SimplifyQuery(DL, DT, AC, CtxI)): no TLI
fn atr_is_known_non_zero(v: i32, ctx: i32, have_dt: bool, f: i32) -> bool {
    let sdt = sq_no_dt;
    let sac = sq_no_ac;
    let stli = sq_no_tli;
    let scx = kb_cxt;
    if have_dt { dt_get(f, DT_DOM); }
    sq_no_dt = !have_dt;
    sq_no_ac = !have_dt;
    sq_no_tli = true;
    kb_cxt = ctx;
    let r = is_known_non_zero(v, 0);
    sq_no_dt = sdt; sq_no_ac = sac; sq_no_tli = stli; kb_cxt = scx;
    return r;
}
// AANoUndef::isImpliedByIR
recursive fn aa_no_undef_implied_by_ir(p: Irp, ign: bool) -> bool {
    let ks: i64[1] = [AK_NoUndef];
    if atr_has_attr(p, ks, ign, AK_NoUndef) { return true; }
    let v = irp_assoc_value(p);
    if irp_kind(p) != IPK_RETURNED && atr_is_guaranteed_not_undef_or_poison(v) {
        atr_manifest_attr1(p, attr_enum(AK_NoUndef), false);
        return true;
    }
    return false;
}
// isGuaranteedNotToBeUndefOrPoison(V) (no AC, context or DT)
fn atr_is_guaranteed_not_undef_or_poison(v: i32) -> bool {
    let sdt = sq_no_dt;
    let sac = sq_no_ac;
    sq_no_dt = true; sq_no_ac = true;
    let r = is_guaranteed_not_to_be_undef_or_poison(v, -1, 0);
    sq_no_dt = sdt; sq_no_ac = sac;
    return r;
}


// ---------------------------------------------------------------------------------------------
// AAIsDead queries (attributor_dead)


// ---------------------------------------------------------------------------------------------
// Not ported yet (loud)


// ---------------------------------------------------------------------------------------------
// Cleanup (attributor_cleanup)

