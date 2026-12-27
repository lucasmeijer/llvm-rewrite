// AAAlign, AADereferenceable (DerefState with its AccessedBytesMap) and AANoAlias of
// llvm/lib/Transforms/IPO/AttributorAttributes.cpp. The dispatch is attributor_aas.goose.
// AADereferenceable: aas[i].s is DerefBytesState, aas[i].g GlobalState, h0 the AccessedBytesMap.
import std;
import ir;
import irutil;
import calls;
import instinfo;
import gen_attrs;
import gen_iids;
import apint;
import pm;
import vt;
import memloc;
import knownbits;
import aa;
import datalayout;
import capture;
import attributor;
import attributor_query;
import attributor_aas;
import attributor_fn;
import attributor_pv;
import attributor_pcv;
import attributor_nn;
import attributor_misc;

// ---------------------------------------------------------------------------------------------
// AADereferenceable

fn deref_construct(i: i32) { let h = av_new(); aas[i].h0 = h; }
fn deref_is_fix(i: i32) -> bool { !bs_is_valid(aas[i].s) || (bs_is_fix(aas[i].s) && bs_is_fix(aas[i].g)) }

recursive fn deref_initialize(i: i32) {
    let p = aas[i].pos;
    let v = atr_strip_pointer_casts(irp_assoc_value(p));
    let m = at_mark();
    let ks: i64[2] = [AK_Dereferenceable, AK_DereferenceableOrNull];
    atr_get_attrs(p, ks, false);
    let acc = aas[i].h0;
    for j in m..at_stk.len { aas[i].s = deref_take_known_max(aas[i].s, acc, attrs[at_stk[j] as i32].i1); }
    at_release(m);
    atr_has_assumed(AK_NonNull, i, p, DEP_OPTIONAL);
    let db, cbn = atr_deref_bytes(v);
    aas[i].s = deref_take_known_max(aas[i].s, acc, db);
    let ctx = irp_ctx_i(p);
    if ctx >= 0 { aa_follow_uses_in_mbec(i, ctx); }
}
// addAccessedBytesForUse
recursive fn deref_add_accessed_bytes_for_use(i: i32, u: i32, x: i32, s: BS, acc: i32) -> BS {
    let use_v = uses[u].val;
    if !ty_is_ptr(vals[use_v].ty as i32) { return s; }
    let loc = ml_get_or_none(x);
    if loc.ptr == ML_NONE || loc.ptr != use_v || !ls_has_value(loc.size) || !ls_is_precise(loc.size) || inst_is_volatile(x) { return s; }
    let base = strip_and_accumulate_offsets(loc.ptr, true, false, false);
    let off = vt_off;
    if base >= 0 && base == irp_assoc_value(aas[i].pos) { return deref_add_accessed_bytes(s, acc, off, ls_value(loc.size)); }
    return s;
}
recursive fn deref_update(i: i32) -> bool {
    let pk = aas[i].pk;
    if pk == IPK_RETURNED { return aa_returned_from_returned_values(i, 0, true); }
    if pk == IPK_ARGUMENT { return aa_argument_from_call_site_arguments(i, 0); }
    if pk == IPK_CS_RETURNED { return aa_callee_to_call_site(i, 0); }
    return deref_floating_update(i);
}
// AADereferenceableFloating::updateImpl
recursive fn deref_floating_update(i: i32) -> bool {
    let p = aas[i].pos;
    let av = irp_assoc_value(p);
    var uai = false;
    let m = at_mark();
    var stripped = false;
    if !atr_get_assumed_simplified_values(p, i, AA_ANY, uai, true) {
        at_stk.push(av as i64);
        at_stk.push(irp_ctx_i(p) as i64);
    } else {
        stripped = (at_stk.len - m) != 2 || (at_stk[m] as i32) != av;
    }
    let vs = av_new();
    var j = m;
    while j < at_stk.len { av_push(vs, at_stk[j]); j += 2; }
    at_release(m);
    var t = GS { s: bs_new_inc(4294967295, 0), g: bs_new(1) };
    for k in av_len(vs) {
        let v = av_geti(vs, k);
        let base, offset = atr_strip_and_accumulate_offsets(i, v, false, true);
        let o = atr_get_aa(AAK_DEREFERENCEABLE, irp_value(base), i, DEP_REQUIRED);
        var deref: i64 = 0;
        if o < 0 || (!stripped && i == o) {
            let db, cbn = atr_deref_bytes(base);
            deref = db as i64;
            t.g = bs_pessimistic(t.g);
        } else {
            deref = aas[o].s.assumed as i64;
            t.g = bs_join_and(t.g, aas[o].g);
        }
        var os = offset;
        if os < 0 { os = 0; }
        t.s = bs_take_assumed_min(t.s, (max(0, deref - os) as u64) & 0xFFFFFFFF);
        if i == o {
            if !stripped {
                t.s = bs_take_known_max(t.s, (max(0, deref - os) as u64) & 0xFFFFFFFF);
                t.s = bs_pessimistic(t.s);
                t.g = bs_pessimistic(t.g);
            } else if os > 0 {
                t.s = bs_pessimistic(t.s);
                t.g = bs_pessimistic(t.g);
            }
        }
        if !bs_is_valid(t.s) { return aa_pessimistic(i); }
    }
    return aa_clamp_state_and_indicate(i, t);
}
recursive fn deref_deduced_attribute(i: i32) -> i32 {
    let nn, kn, x = atr_has_assumed_ir_attr(AK_NonNull, i, aas[i].pos, DEP_NONE, false);
    if nn { return attr_int(AK_Dereferenceable, aas[i].s.assumed); }
    return attr_int(AK_DereferenceableOrNull, aas[i].s.assumed);
}
recursive fn deref_manifest(i: i32) -> bool {
    let p = aas[i].pos;
    let change = aa_ir_attribute_manifest(i);
    let nn, kn, x = atr_has_assumed_ir_attr(AK_NonNull, i, p, DEP_NONE, false);
    if nn && atr_has_attr1(p, AK_DereferenceableOrNull) {
        atr_remove_attr1(p, AK_DereferenceableOrNull);
        return true;
    }
    return change;
}

// ---------------------------------------------------------------------------------------------
// AAAlign (IncIntegerState: 1..2^32)

fn atr_inst_align(x: i32) -> u64 { let a = insts[inst_of(x)].align; if a == 0 { return 0; } return (1 as u64) << ((a - 1) as u64); }
fn atr_log2(v: u64) -> u8 { var k: u8 = 0; var x = v; while x > 1 { x >>= 1; k += 1; } return k; }
fn atr_gcd(a0: u64, b0: u64) -> u64 { var a = a0; var b = b0; while b != 0 { let t = a % b; a = b; b = t; } return a; }
fn atr_bit_floor(x: u64) -> u64 { if x == 0 { return 0; } var r: u64 = 1; while r <= x / 2 { r <<= 1; } return r; }
// gcd(|offset| as uint32, alignment) floored to a power of two
fn atr_align_from_offset(offset: i64, a: u64) -> u64 {
    let o32 = ((offset as i32) as i64);
    let ao = ((if o32 < 0 { -o32 } else { o32 }) as u64) & 0xFFFFFFFF;
    return atr_bit_floor(atr_gcd(ao, a & 0xFFFFFFFF));
}

// getKnownAlignForUse: (alignment, TrackUse)
recursive fn align_known_for_use(i: i32, assoc: i32, u: i32, x: i32) -> u64, bool {
    let o = iop(x);
    if is_cast_op(o) { return 0, o != OP_PTRTOINT; }
    if o == OP_GEP {
        var allc = true;
        for k in 1..nops(x) { if vals[op(x, k)].kind != VK_CINT { allc = false; } }
        return 0, allc;
    }
    if o == OP_CALL && atr_is_intrinsic_inst(x) && call_iid(x) == IID_ptrmask {
        let cv = atr_get_aa(AAK_POTENTIAL_CONSTANT_VALUES, irp_value(cb_arg(x, 1)), i, DEP_NONE);
        let al = atr_get_aa(AAK_ALIGN, irp_value(x), i, DEP_NONE);
        if cv >= 0 && aa_is_valid(cv) && aa_is_fix(cv) {
            let shift = min(pcv_assumed_min_trailing_zeros(cv), 32);
            let ca = (1 as u64) << (shift as u64);
            if al >= 0 && ca >= atr_align_value(aas[al].s.known) { return 1, false; }
        }
        if al >= 0 { return atr_align_value(aas[al].s.known), false; }
    }
    var ma: u64 = 0;
    if is_callbase(x) {
        if atr_is_bundle_operand(x, u) || use_op_no(u) == nops(x) - 1 { return 0, false; }
        let a = atr_get_aa(AAK_ALIGN, irp_cs_argument(x, use_op_no(u)), i, DEP_NONE);
        if a >= 0 { ma = atr_align_value(aas[a].s.known); }
    }
    let use_v = uses[u].val;
    if o == OP_STORE { if op(x, 1) == use_v { ma = atr_inst_align(x); } }
    else if o == OP_LOAD { if op(x, 0) == use_v { ma = atr_inst_align(x); } }
    else if o == OP_ATOMICRMW { if op(x, 0) == use_v { ma = atr_inst_align(x); } }
    else if o == OP_CMPXCHG { if op(x, 0) == use_v { ma = atr_inst_align(x); } }
    if ma == 0 || ma <= atr_align_value(aas[i].s.known) { return 0, false; }
    var alignment = ma & 0xFFFFFFFF;
    let base = strip_and_accumulate_offsets(use_v, true, false, false);
    let off = vt_off;
    if base >= 0 && base == assoc { alignment = atr_align_from_offset(off, alignment); }
    return alignment, false;
}

recursive fn align_initialize(i: i32) {
    let p = aas[i].pos;
    let m = at_mark();
    let ks: i64[1] = [AK_Alignment];
    atr_get_attrs(p, ks, false);
    for j in m..at_stk.len { aas[i].s = bs_take_known_max(aas[i].s, attrs[at_stk[j] as i32].i1); }
    at_release(m);
    let v = atr_strip_pointer_casts(irp_assoc_value(p));
    aas[i].s = bs_take_known_max(aas[i].s, pointer_alignment(v) as u64);
    let ctx = irp_ctx_i(p);
    if ctx >= 0 { aa_follow_uses_in_mbec(i, ctx); }
}
recursive fn align_update(i: i32) -> bool {
    let pk = aas[i].pk;
    let p = aas[i].pos;
    if pk == IPK_RETURNED { return aa_returned_from_returned_values(i, 0, true); }
    if pk == IPK_ARGUMENT { return aa_argument_from_call_site_arguments(i, 0); }
    if pk == IPK_CS_RETURNED {
        let cb = irp_ctx_i(p);
        if iop(cb) == OP_CALL && atr_is_intrinsic_inst(cb) && call_iid(cb) == IID_ptrmask {
            var alignment: u64 = 1;
            var valid = false;
            let cv = atr_get_aa(AAK_POTENTIAL_CONSTANT_VALUES, irp_value(cb_arg(cb, 1)), i, DEP_REQUIRED);
            if cv >= 0 && aa_is_valid(cv) {
                let shift = min(pcv_assumed_min_trailing_zeros(cv), 32);
                alignment = (1 as u64) << (shift as u64);
                valid = true;
            }
            let al = atr_get_aa(AAK_ALIGN, irp_value(cb_arg(cb, 0)), i, DEP_REQUIRED);
            if al >= 0 { alignment = max(atr_align_value(aas[al].s.assumed), alignment); valid = true; }
            if valid {
                var r = bs_new_inc((1 as u64) << 32, 1);
                r.assumed = min(atr_align_value(aas[i].s.assumed), alignment);
                return aa_clamp(i, r);
            }
        }
        return aa_callee_to_call_site(i, 0);
    }
    let changed = align_floating_update(i);
    if pk == IPK_CS_ARGUMENT {
        let arg = irp_assoc_arg(p);
        if arg >= 0 {
            let a = atr_get_aa(AAK_ALIGN, irp_argument(arg), i, DEP_NONE);
            if a >= 0 { aas[i].s = bs_take_known_max(aas[i].s, atr_align_value(aas[a].s.known)); }
        }
    }
    return changed;
}
// AAAlignFloating::updateImpl
recursive fn align_floating_update(i: i32) -> bool {
    let p = aas[i].pos;
    let av = irp_assoc_value(p);
    var uai = false;
    let m = at_mark();
    var stripped = false;
    if !atr_get_assumed_simplified_values(p, i, AA_ANY, uai, true) {
        at_stk.push(av as i64);
        at_stk.push(irp_ctx_i(p) as i64);
    } else {
        stripped = (at_stk.len - m) != 2 || (at_stk[m] as i32) != av;
    }
    let vs = av_new();
    var j = m;
    while j < at_stk.len { av_push(vs, at_stk[j]); j += 2; }
    at_release(m);
    var t = bs_new_inc((1 as u64) << 32, 1);
    for k in av_len(vs) {
        let v = av_geti(vs, k);
        if is_undef_or_poison(v) || vals[v].kind == VK_CNULL { continue; }
        let o = atr_get_aa(AAK_ALIGN, irp_value(v), i, DEP_REQUIRED);
        if o < 0 || (!stripped && i == o) {
            var alignment: u64 = 1;
            let base = strip_and_accumulate_offsets(v, true, false, false);
            let offset = vt_off;
            if base >= 0 {
                alignment = atr_align_from_offset(offset, pointer_alignment(base) as u64);
            } else {
                alignment = pointer_alignment(v) as u64;
            }
            t = bs_take_known_max(t, alignment);
            t = bs_pessimistic(t);
        } else {
            t = bs_clamp(t, aas[o].s);
        }
        if !bs_is_valid(t) { return aa_pessimistic(i); }
    }
    return aa_clamp(i, t);
}
recursive fn align_manifest(i: i32) -> bool {
    let p = aas[i].pos;
    let pk = aas[i].pk;
    if pk == IPK_ARGUMENT {
        if atr_is_involved_in_must_tail_call(irp_assoc_arg(p)) { return false; }
    }
    if pk == IPK_CS_ARGUMENT {
        let arg = irp_assoc_arg(p);
        if arg >= 0 && atr_is_involved_in_must_tail_call(arg) { return false; }
        var changed = align_impl_manifest(i);
        if (pointer_alignment(irp_assoc_value(p)) as u64) >= atr_align_value(aas[i].s.assumed) { changed = false; }
        return changed;
    }
    return align_impl_manifest(i);
}
// AAAlignImpl::manifest
fn align_impl_manifest(i: i32) -> bool {
    let p = aas[i].pos;
    var instr_changed = false;
    let av = irp_assoc_value(p);
    if is_constant_data(av) { return false; }
    let assumed = atr_align_value(aas[i].s.assumed);
    var u = first_use(av);
    while u >= 0 {
        let user = uses[u].user;
        u = use_next(u);
        if !is_inst(user) { continue; }
        let o = iop(user);
        let ptr_idx: i64 = if o == OP_STORE { 1 } else { 0 };
        if o == OP_STORE || o == OP_LOAD || o == OP_ATOMICRMW || o == OP_CMPXCHG {
            if op(user, ptr_idx) == av && atr_inst_align(user) < assumed {
                insts[inst_of(user)].align = atr_log2(assumed) + 1;
                instr_changed = true;
            }
        }
    }
    let changed = aa_ir_attribute_manifest(i);
    if (pointer_alignment(av) as u64) >= assumed { return instr_changed; }
    return changed || instr_changed;
}
fn align_deduced_attribute(i: i32) -> i32 {
    let a = atr_align_value(aas[i].s.assumed);
    if a > 1 { return attr_int(AK_Alignment, a); }
    return -1;
}

// ---------------------------------------------------------------------------------------------
// AANoAlias

recursive fn na_update(i: i32) -> bool {
    let p = aas[i].pos;
    let pk = aas[i].pk;
    if pk == IPK_FLOAT { return aa_pessimistic(i); }
    if pk == IPK_ARGUMENT {
        if atr_has_assumed(AK_NoSync, i, irp_function_scope(p), DEP_OPTIONAL) { return aa_argument_from_call_site_arguments(i, AK_NoAlias); }
        let ro, kn = atr_is_assumed_read_only(p, i);
        if ro { return aa_argument_from_call_site_arguments(i, AK_NoAlias); }
        var uai = false;
        let ok = atr_check_call_sites(i, true, uai) { acs => !acs_is_callback(acs) };
        if ok { return aa_argument_from_call_site_arguments(i, AK_NoAlias); }
        return aa_pessimistic(i);
    }
    if pk == IPK_CS_ARGUMENT { return na_cs_argument_update(i); }
    if pk == IPK_RETURNED {
        let f = irp_assoc_fn(p);
        var uai = false;
        let m = at_mark();
        if f < 0 || !atr_get_assumed_simplified_values(irp_returned(f), i, AA_INTRA, uai, true) { at_release(m); return aa_pessimistic(i); }
        let vs = av_new();
        var j = m;
        while j < at_stk.len { av_push(vs, at_stk[j]); j += 2; }
        at_release(m);
        for k in av_len(vs) {
            let rv = av_geti(vs, k);
            if is_constant(rv) && (is_null_value(rv) || is_undef_or_poison(rv)) { continue; }
            if !irp_is_call(rv) { return aa_pessimistic(i); }
            let rp = irp_value(rv);
            if !atr_has_assumed(AK_NoAlias, i, rp, DEP_REQUIRED) { return aa_pessimistic(i); }
            let nc, kn, nca = atr_has_assumed_ir_attr(AK_Captures, i, rp, DEP_REQUIRED, false);
            if !(nc || (nca >= 0 && nc_maybe_returned(nca))) { return aa_pessimistic(i); }
        }
        return false;
    }
    if pk == IPK_CS_RETURNED { return aa_callee_to_call_site(i, AK_NoAlias); }
    return aa_pessimistic(i);
}
// mayAliasWithArgument
recursive fn na_may_alias_with_argument(i: i32, mb: i32, cb: i32, other: i64) -> bool {
    let p = aas[i].pos;
    if irp_callee_arg_no(p) == other { return false; }
    let arg_op = cb_arg(cb, other);
    if !ty_is_ptr_or_ptr_vector(vals[arg_op].ty as i32) { return false; }
    let omb = atr_get_aa(AAK_MEM_BEHAVIOR, irp_cs_argument(cb, other), i, DEP_NONE);
    if omb >= 0 && aa_is_assumed(omb, MB_NO_ACCESSES) {
        atr_record_dependence(omb, i, DEP_OPTIONAL);
        return false;
    }
    let is_ro = aa_is_assumed(mb, MB_NO_WRITES);
    if omb >= 0 && aa_is_assumed(omb, MB_NO_WRITES) && is_ro {
        atr_record_dependence(mb, i, DEP_OPTIONAL);
        atr_record_dependence(omb, i, DEP_OPTIONAL);
        return false;
    }
    let f = irp_anchor_scope(p);
    aa_begin(f);
    let r = aa_alias_simple(ml_before_or_after(irp_assoc_value(p)), ml_before_or_after(arg_op));
    return r.k != AR_NO as u8;
}
// isKnownNoAliasDueToNoAliasPreservation
recursive fn na_known_no_alias_due_to_preservation(i: i32, mb: i32) -> bool {
    let p = aas[i].pos;
    let v = irp_assoc_value(p);
    let vp = irp_value(v);
    let scope_fn = irp_anchor_scope(vp);
    let ctx = irp_ctx_i(p);
    let nc, kn, nca = atr_has_assumed_ir_attr(AK_Captures, i, vp, DEP_NONE, false);
    if !nc && (nca < 0 || !nc_maybe_returned(nca)) {
        let ok = atr_check_uses(i, v, false, DEP_OPTIONAL, true, EQU_NONE) { u => na_preservation_use_pred(i, u, ctx, scope_fn) };
        if !ok { return false; }
    }
    if nca >= 0 { atr_record_dependence(nca, i, DEP_OPTIONAL); }
    let cb = irp_anchor(p);
    for k in cb_nargs(cb) { if na_may_alias_with_argument(i, mb, cb, k) { return false; } }
    return true;
}
recursive fn na_preservation_use_pred(i: i32, u: i32, ctx: i32, scope_fn: i32) -> i64 {
    let user = uses[u].user;
    if user == ctx && nops(user) == 1 { return 1; }
    if scope_fn >= 0 {
        if is_inst(user) && is_callbase(user) && use_op_no(u) < cb_nargs(user) {
            if atr_has_assumed(AK_Captures, i, irp_cs_argument(user, use_op_no(u)), DEP_OPTIONAL) { return 1; }
        }
        if !atr_is_potentially_reachable_impl(user, ctx, inst_func(ctx), i, -1, false, scope_fn) { return 1; }
    }
    let c = ct_use_capture_kind(u, -1);
    if (c.use_cc | c.result_cc) == CC_NONE { return 1; }
    if c.use_cc == CC_NONE && c.result_cc != CC_NONE { return 2; }
    return 0;
}
recursive fn na_cs_argument_update(i: i32) -> bool {
    let p = aas[i].pos;
    let mb = atr_get_aa(AAK_MEM_BEHAVIOR, p, i, DEP_NONE);
    if mb >= 0 && aa_is_assumed(mb, MB_NO_ACCESSES) {
        atr_record_dependence(mb, i, DEP_OPTIONAL);
        return false;
    }
    let vp = irp_value(irp_assoc_value(p));
    if !atr_has_assumed(AK_NoAlias, i, vp, DEP_REQUIRED) { return aa_pessimistic(i); }
    if mb >= 0 && na_known_no_alias_due_to_preservation(i, mb) { return false; }
    return aa_pessimistic(i);
}

// Value::getPointerDereferenceableBytes(DL, CanBeNull, CanBeFreed = nullptr): a global variable counts only if
// its value type is sized
fn atr_deref_bytes(v: i32) -> u64, bool {
    if vals[v].kind == VK_GVAR {
        let g = globs[glob_of(v)];
        if !ty_is_sized(g.vty) || g.linkage as i64 == LK_EXTERN_WEAK { return 0, true; }
        return dl_store_size(g.vty) as u64, false;
    }
    let b, c = bas_deref_bytes(v);
    return b, c;
}

// Align(Value) of an IncIntegerState value (Log2_64: a non power of two rounds down)
fn atr_align_value(v: u64) -> u64 { if v == 0 { return 1; } return atr_bit_floor(v); }
