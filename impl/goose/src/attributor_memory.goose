// AAMemoryBehavior and AAMemoryLocation of llvm/lib/Transforms/IPO/AttributorAttributes.cpp (initialize with
// getKnownStateFromValue, the function / floating / argument / call-site updates, categorizeAccessedLocations and
// the manifests). The dispatch is attributor_aas.goose.
import std;
import ir;
import irutil;
import calls;
import instinfo;
import gen_attrs;
import vt;
import memloc;
import ipoutil;
import attributor;
import attributor_query;
import attributor_aas;
import attributor_fn;

// ---------------------------------------------------------------------------------------------
// AAMemoryBehavior

// AAMemoryBehaviorImpl::getKnownStateFromValue
fn mb_known_state_from_value(p: Irp, i: i32, ign: bool) {
    let m = at_mark();
    let ks: i64[3] = [AK_ReadNone, AK_ReadOnly, AK_WriteOnly];
    atr_get_attrs(p, ks, ign);
    for j in m..at_stk.len {
        let k = attrs[at_stk[j] as i32].kind as i64;
        if k == AK_ReadNone { aa_add_known(i, MB_NO_ACCESSES); }
        else if k == AK_ReadOnly { aa_add_known(i, MB_NO_WRITES); }
        else { aa_add_known(i, MB_NO_READS); }
    }
    at_release(m);
    let anchor = irp_anchor(p);
    if is_inst(anchor) {
        if !inst_may_read_memory(anchor) { aa_add_known(i, MB_NO_READS); }
        if !inst_may_write_memory(anchor) { aa_add_known(i, MB_NO_WRITES); }
    }
}
// AAMemoryBehaviorArgument::initialize
fn mb_argument_initialize(i: i32) {
    aa_intersect_assumed(i, MB_NO_ACCESSES);
    let p = aas[i].pos;
    let ks: i64[1] = [AK_ByVal];
    let has_byval = atr_has_attr(p, ks, true, 0);
    mb_known_state_from_value(p, i, has_byval);
}
recursive fn mb_initialize(i: i32) {
    let p = aas[i].pos;
    let pk = aas[i].pk;
    if pk == IPK_ARGUMENT { mb_argument_initialize(i); return; }
    if pk == IPK_CS_ARGUMENT {
        let arg = irp_assoc_arg(p);
        if arg < 0 { aa_pessimistic(i); return; }
        if arg_has_attr(arg, AK_ByVal) {
            aa_add_known(i, MB_NO_WRITES);
            aa_remove_known(i, MB_NO_READS);
            aa_remove_assumed(i, MB_NO_READS);
        }
        mb_argument_initialize(i);
        if func_is_decl(irp_assoc_fn(p)) { aa_pessimistic(i); }
        return;
    }
    aa_intersect_assumed(i, MB_NO_ACCESSES);
    mb_known_state_from_value(p, i, false);
}

recursive fn mb_update(i: i32) -> bool {
    let pk = aas[i].pk;
    if pk == IPK_FUNCTION { return mb_function_update(i); }
    if pk == IPK_CALL_SITE { return aa_callee_to_call_site(i, 0); }
    if pk == IPK_CS_ARGUMENT {
        let arg = irp_assoc_arg(aas[i].pos);
        let o = atr_get_aa(AAK_MEM_BEHAVIOR, irp_argument(arg), i, DEP_REQUIRED);
        if o < 0 { return aa_pessimistic(i); }
        return aa_clamp(i, aas[o].s);
    }
    return mb_floating_update(i);
}

// AAMemoryBehaviorFunction::updateImpl
recursive fn mb_function_update(i: i32) -> bool {
    let old = aas[i].s.assumed;
    var uai = false;
    let ok = atr_check_rw_insts(i, uai) { x =>
        var r = true;
        var done = false;
        if is_callbase(x) {
            let o = atr_get_aa(AAK_MEM_BEHAVIOR, irp_cs_function(x), i, DEP_REQUIRED);
            if o >= 0 {
                aa_intersect_assumed(i, aas[o].s.assumed);
                r = !bs_is_fix(aas[i].s);
                done = true;
            }
        }
        if !done {
            if inst_may_read_memory(x) { aa_remove_assumed(i, MB_NO_READS); }
            if inst_may_write_memory(x) { aa_remove_assumed(i, MB_NO_WRITES); }
            r = !bs_is_fix(aas[i].s);
        }
        r
    };
    if !ok { return aa_pessimistic(i); }
    return old != aas[i].s.assumed;
}

// AAMemoryBehaviorFloating::updateImpl
recursive fn mb_floating_update(i: i32) -> bool {
    let p = aas[i].pos;
    let fpos = irp_function_scope(p);
    let arg = irp_assoc_arg(p);
    var fn_assumed: u64 = 0;
    if arg < 0 || !arg_has_attr(arg, AK_ByVal) {
        let fm = atr_get_aa(AAK_MEM_BEHAVIOR, fpos, i, DEP_OPTIONAL);
        if fm >= 0 {
            fn_assumed = aas[fm].s.assumed;
            aa_add_known(i, aas[fm].s.known);
            if (aas[i].s.assumed & aas[fm].s.assumed) == aas[i].s.assumed { return false; }
        }
    }
    let old = aas[i].s.assumed;
    let has, kn, nc = atr_has_assumed_ir_attr(AK_Captures, i, p, DEP_OPTIONAL, false);
    if !has && (nc < 0 || !nc_maybe_returned(nc)) {
        aa_intersect_assumed(i, fn_assumed);
        return old != aas[i].s.assumed;
    }
    let ok = atr_check_uses(i, irp_assoc_value(p), false, DEP_OPTIONAL, true, EQU_NONE) { u =>
        let user = uses[u].user;
        var r: i64 = 1;
        if !atr_is_droppable(user) {
            let follow = mb_follow_users_of_use_in(i, u, user);
            if inst_may_read_or_write_memory(user) { mb_analyze_use_in(i, u, user); }
            if bs_is_fix(aas[i].s) { r = 0; } else if follow { r = 2; }
        }
        r
    };
    if !ok { return aa_pessimistic(i); }
    return old != aas[i].s.assumed;
}
recursive fn mb_follow_users_of_use_in(i: i32, u: i32, user: i32) -> bool {
    let o = iop(user);
    if o == OP_LOAD || o == OP_RET { return false; }
    if !is_callbase(user) || use_op_no(u) >= cb_nargs(user) { return true; }
    if ty_is_ptr(vals[uses[u].val].ty as i32) {
        return !atr_has_assumed(AK_Captures, i, irp_cs_argument(user, use_op_no(u)), DEP_OPTIONAL);
    }
    return true;
}
recursive fn mb_analyze_use_in(i: i32, u: i32, user: i32) {
    let o = iop(user);
    if o == OP_LOAD { aa_remove_assumed(i, MB_NO_READS); return; }
    if o == OP_STORE {
        if op(user, 1) == uses[u].val { aa_remove_assumed(i, MB_NO_WRITES); }
        else { aa_pessimistic(i); }
        return;
    }
    if o == OP_CALL || o == OP_CALLBR || o == OP_INVOKE {
        if atr_is_bundle_operand(user, u) { aa_pessimistic(i); return; }
        if use_op_no(u) == nops(user) - 1 {
            aa_remove_assumed(i, MB_NO_READS);
        } else {
            let pos = if ty_is_ptr(vals[uses[u].val].ty as i32) { irp_cs_argument(user, use_op_no(u)) } else { irp_cs_function(user) };
            let mb = atr_get_aa(AAK_MEM_BEHAVIOR, pos, i, DEP_OPTIONAL);
            if mb >= 0 { aa_intersect_assumed(i, aas[mb].s.assumed); return; }
        }
    }
    if inst_may_read_memory(user) { aa_remove_assumed(i, MB_NO_READS); }
    if inst_may_write_memory(user) { aa_remove_assumed(i, MB_NO_WRITES); }
}

// the MemoryEffects of the assumed memory behavior (unknown / none / readOnly / writeOnly)
fn mb_memory_effects(s: BS) -> u64 {
    if bs_is_assumed(s, MB_NO_ACCESSES) { return 0; }
    if bs_is_assumed(s, MB_NO_WRITES) { return me_all(MR_REF); }
    if bs_is_assumed(s, MB_NO_READS) { return me_all(MR_MOD); }
    return me_all(MR_MODREF);
}
fn mb_deduced_kind(s: BS) -> i64 {
    if bs_is_assumed(s, MB_NO_ACCESSES) { return AK_ReadNone; }
    if bs_is_assumed(s, MB_NO_WRITES) { return AK_ReadOnly; }
    if bs_is_assumed(s, MB_NO_READS) { return AK_WriteOnly; }
    return 0;
}
recursive fn mb_manifest(i: i32) -> bool {
    let p = aas[i].pos;
    let pk = aas[i].pk;
    let mbk: i64[3] = [AK_ReadNone, AK_ReadOnly, AK_WriteOnly];
    if pk == IPK_CS_RETURNED { return false; }
    if pk == IPK_FUNCTION || pk == IPK_CALL_SITE {
        let me = mb_memory_effects(aas[i].s);
        atr_remove_attrs(p, mbk);
        if me_only_reads(me) {
            if pk == IPK_FUNCTION {
                let f = irp_anchor(p);
                for k in func_nargs(f) { atr_remove_attr1(irp_argument(func_arg(f, k)), AK_Writable); }
            } else {
                let cb = irp_anchor(p);
                for k in cb_nargs(cb) { atr_remove_attr1(irp_cs_argument(cb, k), AK_Writable); }
            }
        }
        return atr_manifest_attr1(p, attr_int(AK_Memory, me), false);
    }
    if pk == IPK_ARGUMENT || pk == IPK_CS_ARGUMENT {
        // AAMemoryBehaviorArgument::manifest
        if !ty_is_ptr(vals[irp_assoc_value(p)].ty as i32) { return false; }
        let ks: i64[2] = [AK_InAlloca, AK_Preallocated];
        if atr_has_attr(p, ks, false, 0) {
            aa_remove_known(i, MB_NO_WRITES);
            aa_remove_assumed(i, MB_NO_WRITES);
        }
        atr_remove_attrs(p, mbk);
    }
    // AAMemoryBehaviorImpl::manifest
    let rn: i64[1] = [AK_ReadNone];
    if atr_has_attr(p, rn, true, 0) { return false; }
    let dk = mb_deduced_kind(aas[i].s);
    if dk == 0 { return false; }
    let dks: i64[1] = [dk];
    if atr_has_attr(p, dks, true, 0) { return false; }
    atr_remove_attrs(p, mbk);
    if bs_is_assumed(aas[i].s, MB_NO_WRITES) { atr_remove_attr1(p, AK_Writable); }
    return aa_ir_attribute_manifest(i);
}

// ---------------------------------------------------------------------------------------------
// AAMemoryLocation. AccessKind2Accesses: 8 vectors (one per location bit) of (instruction, pointer, kind)
// triples, the first vector's handle in aas[i].x (the 8 handles are consecutive).

let MLA_NONE: u8 = 0;
let MLA_READ: u8 = 1;
let MLA_WRITE: u8 = 2;
let MLA_READ_WRITE: u8 = 3;

fn ml_construct(i: i32) { let h = av_new(); for k in 7 { av_new(); } aas[i].x = h; }
fn ml_log2(m: u64) -> i32 { var k: i32 = 0; var x = m; while x > 1 { x >>= 1; k += 1; } return k; }
fn ml_access_kind_from_inst(x: i32) -> u8 {
    if x < 0 || !is_inst(x) { return MLA_READ_WRITE; }
    var k = MLA_NONE;
    if inst_may_read_memory(x) { k |= MLA_READ; }
    if inst_may_write_memory(x) { k |= MLA_WRITE; }
    return k;
}
fn ml_is_assumed_inaccessible_only(s: BS) -> bool { bs_is_assumed(s, ml_inverse_location(ML_NO_INACCESSIBLE_MEM, true, true)) }
fn ml_is_assumed_arg_only(s: BS) -> bool { bs_is_assumed(s, ml_inverse_location(ML_NO_ARGUMENT_MEM, true, true)) }
fn ml_is_assumed_inaccessible_or_arg_only(s: BS) -> bool { bs_is_assumed(s, ml_inverse_location(ML_NO_INACCESSIBLE_MEM | ML_NO_ARGUMENT_MEM, true, true)) }

// updateStateAndAccessesMap (the accesses map is always i's; the state may be a local)
fn ml_update_state_and_accesses(i: i32, st: BS&, mlk0: u64, x: i32, ptr: i32, changed: bool&, kind: u8) {
    var mlk = mlk0;
    let h = aas[i].x + ml_log2(mlk);
    var found = false;
    for k in av_len(h) / 3 { if av_geti(h, 3 * k) == x && av_geti(h, 3 * k + 1) == ptr && av_get(h, 3 * k + 2) == (kind as i64) { found = true; break; } }
    if !found { av_push(h, x as i64); av_push(h, ptr as i64); av_push(h, kind as i64); changed = true; }
    if mlk == ML_NO_UNKOWN_MEM { mlk = ML_NO_LOCATIONS; }
    st = bs_remove_assumed(st, mlk);
}
// AAMemoryLocationImpl::indicatePessimisticFixpoint (the access part)
fn ml_pessimistic_accesses(i: i32) {
    var changed = false;
    let known = aas[i].s.known;
    let v = irp_assoc_value(aas[i].pos);
    let x = if is_inst(v) { v } else { -1 };
    var mlk: u64 = 1;
    var st = aas[i].s;
    while mlk < ML_NO_LOCATIONS {
        if (mlk & known) == 0 { ml_update_state_and_accesses(i, st, mlk, x, -1, changed, ml_access_kind_from_inst(x)); }
        mlk *= 2;
    }
    aas[i].s = st;
}
// checkForAllAccessesToMemoryKind: pushes (instruction, pointer, kind, location) quads not in `requested` on at_stk
fn ml_accesses(i: i32, requested: u64) -> bool {
    if !aa_is_valid(i) { return false; }
    if aas[i].s.assumed == ML_NO_LOCATIONS { return true; }
    var idx: i32 = 0;
    var mlk: u64 = 1;
    while mlk < ML_NO_LOCATIONS {
        if (mlk & requested) == 0 {
            let h = aas[i].x + idx;
            for k in av_len(h) / 3 { at_stk.push(av_get(h, 3 * k)); at_stk.push(av_get(h, 3 * k + 1)); at_stk.push(av_get(h, 3 * k + 2)); at_stk.push(mlk as i64); }
        }
        mlk *= 2;
        idx += 1;
    }
    return true;
}

// AAMemoryLocationImpl::getKnownStateFromValue
fn ml_known_state_from_value(p: Irp, i: i32) {
    var use_arg_mem_only = true;
    let anchor_fn = irp_anchor_scope(p);
    if anchor_fn >= 0 && atr_is_run_on(anchor_fn) { use_arg_mem_only = !gv_has_local_linkage(anchor_fn); }
    let m = at_mark();
    let ks: i64[1] = [AK_Memory];
    atr_get_attrs(p, ks, false);
    let ats = av_new();
    for j in m..at_stk.len { av_push(ats, at_stk[j]); }
    at_release(m);
    for k in av_len(ats) {
        let me = attrs[av_geti(ats, k)].i1;
        if me == 0 { aa_add_known(i, ML_NO_LOCAL_MEM | ML_NO_CONST_MEM); continue; }
        if me_without(me, LOC_INACCESSIBLE) == 0 { aa_add_known(i, ml_inverse_location(ML_NO_INACCESSIBLE_MEM, true, true)); continue; }
        if me_without(me, LOC_ARG) == 0 {
            if use_arg_mem_only { aa_add_known(i, ml_inverse_location(ML_NO_ARGUMENT_MEM, true, true)); }
            else { atr_manifest_attr1(p, attr_int(AK_Memory, me_all(me_modref(me))), true); }
            continue;
        }
        if me_without(me_without(me, LOC_INACCESSIBLE), LOC_ARG) == 0 {
            if use_arg_mem_only { aa_add_known(i, ml_inverse_location(ML_NO_INACCESSIBLE_MEM | ML_NO_ARGUMENT_MEM, true, true)); }
            else { atr_manifest_attr1(p, attr_int(AK_Memory, me_all(me_modref(me))), true); }
            continue;
        }
    }
}
fn ml_initialize(i: i32) {
    aa_intersect_assumed(i, ML_BEST_STATE);
    ml_known_state_from_value(aas[i].pos, i);
}

// categorizePtrValue
recursive fn ml_categorize_ptr_value(i: i32, x: i32, ptr: i32, st: BS&, changed: bool&, access_as: i64) {
    let uo = atr_get_aa(AAK_UNDERLYING_OBJECTS, irp_value(ptr), i, DEP_OPTIONAL);
    if uo < 0 {
        ml_update_state_and_accesses(i, st, ML_NO_UNKOWN_MEM, x, -1, changed, ml_access_kind_from_inst(x));
        return;
    }
    let objs = av_new();
    uo_objects(uo, true, objs);
    let afn = irp_assoc_fn(aas[i].pos);
    for k in av_len(objs) {
        let obj = av_geti(objs, k);
        let obj_as = ptr_as(vals[obj].ty as i32);
        var mlk = ML_NO_LOCATIONS;
        let vk = vals[obj].kind;
        if is_undef_or_poison(obj) { continue; }
        if vk == VK_ARG { mlk = ML_NO_ARGUMENT_MEM; }
        else if is_global(obj) {
            if vk == VK_GVAR && globs[glob_of(obj)].is_const != 0 { continue; }
            mlk = if gv_has_local_linkage(obj) { ML_NO_GLOBAL_INTERNAL_MEM } else { ML_NO_GLOBAL_EXTERNAL_MEM };
        } else if vk == VK_CNULL && (!null_pointer_is_defined(afn, access_as) || !null_pointer_is_defined(afn, obj_as)) {
            continue;
        } else if is_inst(obj) && iop(obj) == OP_ALLOCA {
            mlk = ML_NO_LOCAL_MEM;
        } else if irp_is_call(obj) {
            let has = atr_has_assumed(AK_NoAlias, i, irp_cs_returned(obj), DEP_OPTIONAL);
            mlk = if has { ML_NO_MALLOCED_MEM } else { ML_NO_UNKOWN_MEM };
        } else {
            mlk = ML_NO_UNKOWN_MEM;
        }
        ml_update_state_and_accesses(i, st, mlk, x, obj, changed, ml_access_kind_from_inst(x));
    }
}
// categorizeArgumentPointerLocations
recursive fn ml_categorize_argument_pointer_locations(i: i32, cb: i32, st: BS&, changed: bool&) {
    for k in cb_nargs(cb) {
        let arg = cb_arg(cb, k);
        if !ty_is_ptr_or_ptr_vector(vals[arg].ty as i32) { continue; }
        let mb = atr_get_aa(AAK_MEM_BEHAVIOR, irp_cs_argument(cb, k), i, DEP_OPTIONAL);
        if mb >= 0 && aa_is_assumed(mb, MB_NO_ACCESSES) { continue; }
        ml_categorize_ptr_value(i, cb, arg, st, changed, 0);
    }
}
// categorizeAccessedLocations
recursive fn ml_categorize_accessed_locations(i: i32, x: i32, changed: bool&) -> u64 {
    var accessed = bs_intersect_assumed(bs_new(ML_BEST_STATE), ML_NO_LOCATIONS);
    if is_callbase(x) {
        let cbml = atr_get_aa(AAK_MEM_LOCATION, irp_cs_function(x), i, DEP_OPTIONAL);
        if cbml < 0 {
            ml_update_state_and_accesses(i, accessed, ML_NO_UNKOWN_MEM, x, -1, changed, ml_access_kind_from_inst(x));
            return ML_NO_UNKOWN_MEM;
        }
        let cs = aas[cbml].s;
        if ml_is_assumed_read_none(cs) { return ML_NO_LOCATIONS; }
        if ml_is_assumed_inaccessible_only(cs) {
            ml_update_state_and_accesses(i, accessed, ML_NO_INACCESSIBLE_MEM, x, -1, changed, ml_access_kind_from_inst(x));
            return accessed.assumed;
        }
        let cb_not = cs.assumed;
        let cb_not_no_arg = cb_not | ML_NO_ARGUMENT_MEM | ML_NO_GLOBAL_MEM;
        var mlk: u64 = 1;
        while mlk < ML_NO_LOCATIONS {
            if (cb_not_no_arg & mlk) == 0 { ml_update_state_and_accesses(i, accessed, mlk, x, -1, changed, ml_access_kind_from_inst(x)); }
            mlk *= 2;
        }
        if ((~cb_not) & ML_NO_GLOBAL_MEM) != 0 {
            let m = at_mark();
            if !ml_accesses(cbml, ml_inverse_location(ML_NO_GLOBAL_MEM, false, false)) { at_release(m); return 0; }
            let accs = av_new();
            for j in m..at_stk.len { av_push(accs, at_stk[j]); }
            at_release(m);
            for k in av_len(accs) / 4 {
                ml_update_state_and_accesses(i, accessed, av_get(accs, 4 * k + 3) as u64, x, av_geti(accs, 4 * k + 1), changed, ml_access_kind_from_inst(x));
            }
        }
        if ((~cb_not) & ML_NO_ARGUMENT_MEM) != 0 { ml_categorize_argument_pointer_locations(i, x, accessed, changed); }
        return accessed.assumed;
    }
    let o = iop(x);
    if o == OP_LOAD || o == OP_CMPXCHG || o == OP_ATOMICRMW || o == OP_STORE {
        let ptr = if o == OP_STORE { op(x, 1) } else { op(x, 0) };
        ml_categorize_ptr_value(i, x, ptr, accessed, changed, ptr_as(vals[ptr].ty as i32));
        return accessed.assumed;
    }
    ml_update_state_and_accesses(i, accessed, ML_NO_UNKOWN_MEM, x, -1, changed, ml_access_kind_from_inst(x));
    return accessed.assumed;
}
// AAMemoryLocationFunction::updateImpl
recursive fn ml_function_update(i: i32) -> bool {
    let p = aas[i].pos;
    let mb = atr_get_aa(AAK_MEM_BEHAVIOR, p, i, DEP_NONE);
    if mb >= 0 && aa_is_assumed(mb, MB_NO_ACCESSES) {
        if aa_is_known(mb, MB_NO_ACCESSES) { return aa_optimistic(i); }
        atr_record_dependence(mb, i, DEP_OPTIONAL);
        return false;
    }
    let old = aas[i].s.assumed;
    var changed = false;
    var uai = false;
    let ok = atr_check_rw_insts(i, uai) { x =>
        let mlk = ml_categorize_accessed_locations(i, x, changed);
        aa_remove_assumed(i, ml_inverse_location(mlk, false, false));
        aas[i].s.assumed != ML_VALID_STATE
    };
    if !ok { return aa_pessimistic(i); }
    return changed || old != aas[i].s.assumed;
}
// AAMemoryLocationCallSite::updateImpl
recursive fn ml_call_site_update(i: i32) -> bool {
    let f = irp_assoc_fn(aas[i].pos);
    let fa = atr_get_aa(AAK_MEM_LOCATION, irp_function(f), i, DEP_REQUIRED);
    if fa < 0 { return aa_pessimistic(i); }
    var changed = false;
    let m = at_mark();
    if !ml_accesses(fa, 0) { at_release(m); return aa_pessimistic(i); }
    let accs = av_new();
    for j in m..at_stk.len { av_push(accs, at_stk[j]); }
    at_release(m);
    var st = aas[i].s;
    for k in av_len(accs) / 4 {
        let x = av_geti(accs, 4 * k);
        ml_update_state_and_accesses(i, st, av_get(accs, 4 * k + 3) as u64, x, av_geti(accs, 4 * k + 1), changed, ml_access_kind_from_inst(x));
    }
    aas[i].s = st;
    return changed;
}
// AAMemoryLocationImpl::manifest (getDeducedAttributes: only the function position deduces one)
fn ml_deduced_attribute(i: i32) -> i32 {
    if aas[i].pk != IPK_FUNCTION { return -1; }
    let s = aas[i].s;
    if ml_is_assumed_read_none(s) { return attr_int(AK_Memory, 0); }
    if ml_is_assumed_inaccessible_only(s) { return attr_int(AK_Memory, me_loc_only(LOC_INACCESSIBLE, MR_MODREF)); }
    if ml_is_assumed_arg_only(s) { return attr_int(AK_Memory, me_loc_only(LOC_ARG, MR_MODREF)); }
    if ml_is_assumed_inaccessible_or_arg_only(s) { return attr_int(AK_Memory, me_loc_only(LOC_ARG, MR_MODREF) | me_loc_only(LOC_INACCESSIBLE, MR_MODREF)); }
    return -1;
}

// ---------------------------------------------------------------------------------------------
// AAUnderlyingObjects: h0 the intraprocedural objects, h1 the interprocedural ones (SetVectors)

fn uo_construct(i: i32) { let a = av_new(); let b = av_new(); aas[i].h0 = a; aas[i].h1 = b; }
// forallUnderlyingObjects: the objects of the given scope (the associated value if the state is invalid)
fn uo_objects(i: i32, intra: bool, out: i32) {
    if !aa_is_valid(i) { av_push(out, irp_assoc_value(aas[i].pos) as i64); return; }
    let h = if intra { aas[i].h0 } else { aas[i].h1 };
    for k in av_len(h) { av_push(out, av_get(h, k)); }
}
fn uo_insert(i: i32, intra: bool, v: i32) -> bool { let h = if intra { aas[i].h0 } else { aas[i].h1 }; return av_insert(h, v as i64); }
recursive fn uo_update(i: i32) -> bool {
    var used_assumed = false;
    var changed = uo_do_update(i, true, used_assumed);
    if uo_do_update(i, false, used_assumed) { changed = true; }
    if !used_assumed { aa_optimistic(i); }
    return changed;
}
recursive fn uo_do_update(i: i32, intra: bool, used_assumed: bool&) -> bool {
    let ptr = irp_assoc_value(aas[i].pos);
    let scope = if intra { AA_INTRA } else { AA_INTER };
    let seen = ah_new_map();
    let values = av_new();
    let m = at_mark();
    if !atr_get_assumed_simplified_values(irp_value(ptr), i, scope, used_assumed, true) { at_release(m); return uo_insert(i, intra, ptr); }
    var j = m;
    while j < at_stk.len { av_push(values, at_stk[j]); j += 2; }
    at_release(m);
    var changed = false;
    var k: i64 = 0;
    while k < av_len(values) {
        let obj = av_geti(values, k);
        k += 1;
        let uo = get_underlying_object(obj, 10);
        let key = if uo >= 0 { uo } else { obj };
        if !ah_add(seen, key as u64) { continue; }
        if uo >= 0 && uo != obj {
            if (is_inst(uo) && iop(uo) == OP_ALLOCA) || is_global(uo) {
                if uo_insert(i, intra, uo) { changed = true; }
                continue;
            }
            let other = atr_get_aa(AAK_UNDERLYING_OBJECTS, irp_value(uo), i, DEP_OPTIONAL);
            if other < 0 { atr_fatal("internal: no AAUnderlyingObjects for an underlying object"); }
            let objs = av_new();
            uo_objects(other, intra, objs);
            for x in av_len(objs) {
                let v = av_geti(objs, x);
                if v == uo { if uo_insert(i, intra, uo) { changed = true; } }
                else { av_push(values, v as i64); }
            }
            if !aa_is_fix(other) { used_assumed = true; }
            continue;
        }
        if is_inst(obj) && iop(obj) == OP_SELECT {
            if uo_handle_indirect(i, obj, intra, used_assumed) { changed = true; }
            continue;
        }
        if is_phi(obj) {
            for x in nops(obj) { if uo_handle_indirect(i, op(obj, x), intra, used_assumed) { changed = true; } }
            continue;
        }
        if uo_insert(i, intra, obj) { changed = true; }
    }
    return changed;
}
recursive fn uo_handle_indirect(i: i32, v: i32, intra: bool, used_assumed: bool&) -> bool {
    var changed = false;
    let o = atr_get_aa(AAK_UNDERLYING_OBJECTS, irp_value(v), i, DEP_OPTIONAL);
    if o < 0 { atr_fatal("internal: no AAUnderlyingObjects for an indirect value"); }
    let objs = av_new();
    uo_objects(o, intra, objs);
    for k in av_len(objs) { if uo_insert(i, intra, av_geti(objs, k)) { changed = true; } }
    if !aa_is_fix(o) { used_assumed = true; }
    return changed;
}
