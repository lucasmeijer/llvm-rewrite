// followUsesInMBEC / followUsesInContext and the followUseInMBEC of each AA, AANonNull, AANoUndef and AANoCapture
// (initialize, the updates, checkUse, manifest): a port of their parts of
// llvm/lib/Transforms/IPO/AttributorAttributes.cpp. The dispatch is attributor_aas.goose.
import std;
import ir;
import irutil;
import calls;
import instinfo;
import gen_attrs;
import vt;
import memloc;
import capture;
import poison;
import domtree;
import aa;
import attributor;
import attributor_query;
import attributor_aas;
import attributor_fn;
import attributor_pv;
import attributor_vcr;
import apint;
import pm;
import constrange;
import datalayout;
import ipoutil;
import gen_iids;

// ---------------------------------------------------------------------------------------------
// followUsesInMBEC. The state followed is a GS (s, g) plus an AccessedBytesMap (a vector of (offset, size)
// pairs sorted by offset; -1: none) for AADereferenceable.

// DerefState::computeKnownDerefBytesFromAccessedMap / addAccessedBytes / takeKnownDerefBytesMaximum
fn deref_compute_known_from_map(s: BS, m: i32) -> BS {
    var kb = s.known as i64;
    for k in av_len(m) / 2 {
        let off = av_get(m, 2 * k);
        if kb < off { break; }
        kb = max(kb, off + av_get(m, 2 * k + 1));
    }
    return bs_take_known_max(s, (kb as u64) & 0xFFFFFFFF);
}
fn deref_add_accessed_bytes(s: BS, m: i32, off: i64, size: u64) -> BS {
    var pos: i64 = 0;
    let n = av_len(m) / 2;
    while pos < n && av_get(m, 2 * pos) < off { pos += 1; }
    if pos < n && av_get(m, 2 * pos) == off {
        av_set(m, 2 * pos + 1, max(av_get(m, 2 * pos + 1), size as i64));
    } else {
        av_push(m, 0);
        av_push(m, 0);
        var k = n;
        while k > pos { av_set(m, 2 * k, av_get(m, 2 * k - 2)); av_set(m, 2 * k + 1, av_get(m, 2 * k - 1)); k -= 1; }
        av_set(m, 2 * pos, off);
        av_set(m, 2 * pos + 1, size as i64);
    }
    return deref_compute_known_from_map(s, m);
}
fn deref_take_known_max(s: BS, m: i32, b: u64) -> BS { return deref_compute_known_from_map(bs_take_known_max(s, b & 0xFFFFFFFF), m); }

fn gs_is_fix_for(k: u8, t: GS) -> bool {
    if k == AAK_DEREFERENCEABLE { return !bs_is_valid(t.s) || (bs_is_fix(t.s) && bs_is_fix(t.g)); }
    return bs_is_fix(t.s);
}

// followUsesInMBEC(AA, A, getState(), CtxI) on AA i's own state
recursive fn aa_follow_uses_in_mbec(i: i32, ctx: i32) {
    let v = irp_assoc_value(aas[i].pos);
    if is_constant_data(v) { return; }
    let k = aas[i].kind;
    let acc = if k == AAK_DEREFERENCEABLE { aas[i].h0 } else { av_new() };
    let ul = av_new();
    let us: u32 = 0;
    var u = first_use(v);
    while u >= 0 { av_insert(ul, u as i64); u = use_next(u); }
    var st = gs_of(i);
    aa_follow_uses_in_context(i, ctx, ul, us, st, acc);
    aas[i].s = st.s;
    aas[i].g = st.g;
    if gs_is_fix_for(k, st) { return; }
    let brs = av_new();
    var it = mbe_begin(ctx);
    while !mbe_at_end(it) {
        if it.cur >= 0 && iop(it.cur) == OP_CONDBR { av_push(brs, it.cur as i64); }
        mbe_advance(it);
    }
    for b in av_len(brs) {
        let br = av_geti(brs, b);
        var ps = gs_best(st);
        ps.s = bs_optimistic(ps.s);
        ps.g = bs_optimistic(ps.g);
        for j in term_nsucc(br) {
            let bb = term_succ(br, j);
            var cs = gs_best(st);
            let cacc = av_new();
            let before = av_len(ul);
            aa_follow_uses_in_context(i, block_first(bb), ul, us, cs, cacc);
            // the uses that only appear in the child are erased
            av_truncate(ul, before);
            ps.s = bs_join_and(ps.s, cs.s);
            ps.g = bs_join_and(ps.g, cs.g);
        }
        st.s = bs_add_known_of(st.s, ps.s);
        st.g = bs_add_known_of(st.g, ps.g);
    }
    aas[i].s = st.s;
    aas[i].g = st.g;
}

// followUsesInContext
recursive fn aa_follow_uses_in_context(i: i32, ctx: i32, ul: i32, us0: u32, st: GS&, acc: i32) {
    var it = mbe_begin(ctx);
    var x: i64 = 0;
    while x < av_len(ul) {
        let cu = av_geti(ul, x);
        x += 1;
        let user = uses[cu].user;
        if !is_inst(user) { continue; }
        let found = mbe_find_in_context_of(user, it);
        if found && aa_follow_use_in_mbec(i, cu, user, st, acc) {
            var y = first_use(user);
            while y >= 0 { av_insert(ul, y as i64); y = use_next(y); }
        }
    }
}

// the followUseInMBEC of each AA
recursive fn aa_follow_use_in_mbec(i: i32, u: i32, user: i32, st: GS&, acc: i32) -> bool {
    let k = aas[i].kind;
    let av = irp_assoc_value(aas[i].pos);
    if k == AAK_NON_NULL {
        let d, non_null, track = nn_known_non_null_and_deref_bytes_for_use(i, av, u, user);
        st.s = bs_set_known(st.s, non_null);
        return track;
    }
    if k == AAK_NO_UNDEF {
        let f = irp_anchor_scope(aas[i].pos);
        st.s = bs_set_known(st.s, atr_guaranteed_not_undef_or_poison_ctx(uses[u].val, user, f));
        let o = iop(user);
        return is_cast_op(o) || o == OP_GEP;
    }
    if k == AAK_DEREFERENCEABLE {
        let d, nn, track = nn_known_non_null_and_deref_bytes_for_use(i, av, u, user);
        st.s = deref_add_accessed_bytes_for_use(i, u, user, st.s, acc);
        st.s = deref_take_known_max(st.s, acc, d as u64);
        return track;
    }
    if k == AAK_ALIGN {
        let ka, track = align_known_for_use(i, av, u, user);
        st.s = bs_take_known_max(st.s, ka);
        return track;
    }
    if k == AAK_NO_FPCLASS {
        if !is_callbase(user) || use_op_no(u) >= cb_nargs(user) { return false; }
        let o = atr_get_aa(AAK_NO_FPCLASS, irp_cs_argument(user, use_op_no(u)), i, DEP_NONE);
        if o >= 0 { st.s = bs_add_known(st.s, aas[o].s.known); }
        return false;
    }
    atr_fatal(str("internal: followUseInMBEC for ", aa_kind_name(k)));
    return false;
}
// isGuaranteedNotToBeUndefOrPoison(V, AC, CtxI, DT) with the Attributor's analyses
fn atr_guaranteed_not_undef_or_poison_ctx(v: i32, ctx: i32, f: i32) -> bool {
    let have = f >= 0 && atr_have_analyses() && !func_is_decl(f);
    if have { dt_get(f, DT_DOM); }
    let sdt = sq_no_dt;
    let sac = sq_no_ac;
    sq_no_dt = !have; sq_no_ac = !have;
    let r = is_guaranteed_not_to_be_undef_or_poison(v, ctx, 0);
    sq_no_dt = sdt; sq_no_ac = sac;
    return r;
}

// getKnownNonNullAndDerefBytesForUse: (deref bytes, IsNonNull, TrackUse)
recursive fn nn_known_non_null_and_deref_bytes_for_use(q: i32, assoc: i32, u: i32, x: i32) -> i64, bool, bool {
    let use_v = uses[u].val;
    if !ty_is_ptr(vals[use_v].ty as i32) { return 0, false, false; }
    let o = iop(x);
    if is_cast_op(o) || o == OP_GEP { return 0, false, true; }
    let npid = null_pointer_is_defined(inst_func(x), ptr_as(vals[use_v].ty as i32));
    if is_callbase(x) {
        if atr_is_bundle_operand(x, u) {
            let found, kind, arg = atr_knowledge_from_use(u);
            if found { return arg as i64, kind == AK_NonNull || !npid, false; }
            return 0, false, false;
        }
        if use_op_no(u) == nops(x) - 1 { return 0, !npid, false; }
        let cpos = irp_cs_argument(x, use_op_no(u));
        let a, known, y = atr_has_assumed_ir_attr(AK_NonNull, q, cpos, DEP_NONE, false);
        let d = atr_get_aa(AAK_DEREFERENCEABLE, cpos, q, DEP_NONE);
        var db: i64 = 0;
        if d >= 0 { db = aas[d].s.known as i64; }
        return db, known, false;
    }
    let loc = ml_get_or_none(x);
    if loc.ptr == ML_NONE || loc.ptr != use_v || !ls_has_value(loc.size) || !ls_is_precise(loc.size) || ls_is_scalable(loc.size) || inst_is_volatile(x) {
        return 0, false, false;
    }
    let base, offset = atr_minimal_base_of_pointer(q, loc.ptr, false);
    if base >= 0 && base == assoc {
        let deref = (ls_value(loc.size) as i64) + offset;
        return max(0, deref), !npid, false;
    }
    let base2 = strip_and_accumulate_offsets(loc.ptr, true, false, false);
    let off2 = vt_off;
    if base2 >= 0 && base2 == assoc && off2 == 0 { return ls_value(loc.size) as i64, !npid, false; }
    return 0, false, false;
}

// ---------------------------------------------------------------------------------------------
// AANonNull

recursive fn nn_initialize(i: i32) {
    if aas[i].pk == IPK_RETURNED { return; }   // AANonNullReturned derives from AANonNull, not AANonNullImpl
    let v = atr_strip_pointer_casts(irp_assoc_value(aas[i].pos));
    if vals[v].kind == VK_CNULL { aa_pessimistic(i); return; }
    let ctx = irp_ctx_i(aas[i].pos);
    if ctx >= 0 { aa_follow_uses_in_mbec(i, ctx); }
}
recursive fn nn_update(i: i32) -> bool {
    let pk = aas[i].pk;
    if pk == IPK_ARGUMENT { return aa_argument_from_call_site_arguments(i, AK_NonNull); }
    if pk == IPK_RETURNED { return aa_returned_from_returned_values(i, AK_NonNull, false); }
    if pk == IPK_CS_RETURNED { return aa_callee_to_call_site(i, AK_NonNull); }
    return nn_floating_update(i);
}
// AANonNullFloating::updateImpl
recursive fn nn_floating_update(i: i32) -> bool {
    let p = aas[i].pos;
    let v = irp_assoc_value(p);
    var uai = false;
    let m = at_mark();
    var stripped = false;
    if atr_get_assumed_simplified_values(p, i, AA_ANY, uai, true) {
        stripped = (at_stk.len - m) != 2 || (at_stk[m] as i32) != v;
    }
    if !stripped {
        at_release(m);
        if is_phi(v) {
            var all = true;
            for k in nops(v) { if !atr_has_assumed(AK_NonNull, i, irp_value(op(v, k)), DEP_OPTIONAL) { all = false; break; } }
            if all { return false; }
        }
        if is_inst(v) && iop(v) == OP_SELECT {
            if atr_has_assumed(AK_NonNull, i, irp_value(op(v, 2)), DEP_OPTIONAL) {
                if atr_has_assumed(AK_NonNull, i, irp_value(op(v, 1)), DEP_OPTIONAL) { return false; }
            }
        }
        let avp = irp_value(v);
        if irp_eq(avp, p) { return aa_pessimistic(i); }
        if !atr_has_assumed(AK_NonNull, i, avp, DEP_OPTIONAL) { return aa_pessimistic(i); }
        return false;
    }
    let vs = av_new();
    var j = m;
    while j < at_stk.len { av_push(vs, at_stk[j]); j += 2; }
    at_release(m);
    for k in av_len(vs) {
        if !atr_has_assumed(AK_NonNull, i, irp_value(av_geti(vs, k)), DEP_OPTIONAL) { return aa_pessimistic(i); }
    }
    return false;
}

// ---------------------------------------------------------------------------------------------
// AANoUndef

recursive fn nu_undef_initialize(i: i32) {
    let p = aas[i].pos;
    if is_undef_or_poison(irp_assoc_value(p)) { aa_pessimistic(i); }
    let pk = aas[i].pk;
    if pk != IPK_FLOAT && pk != IPK_CS_ARGUMENT { return; }
    let f = irp_anchor_scope(p);
    if !aa_is_fix(i) && f >= 0 && !func_is_decl(f) {
        let ctx = irp_ctx_i(p);
        if ctx >= 0 { aa_follow_uses_in_mbec(i, ctx); }
    }
}
recursive fn nu_undef_update(i: i32) -> bool {
    let pk = aas[i].pk;
    let p = aas[i].pos;
    if pk == IPK_RETURNED { return aa_returned_from_returned_values(i, AK_NoUndef, true); }
    if pk == IPK_ARGUMENT { return aa_argument_from_call_site_arguments(i, AK_NoUndef); }
    if pk == IPK_CS_RETURNED { return aa_callee_to_call_site(i, AK_NoUndef); }
    let v = irp_assoc_value(p);
    var uai = false;
    let m = at_mark();
    var stripped = false;
    if atr_get_assumed_simplified_values(p, i, AA_ANY, uai, true) {
        stripped = (at_stk.len - m) != 2 || (at_stk[m] as i32) != v;
    }
    if !stripped {
        at_release(m);
        let avp = irp_value(v);
        if irp_eq(avp, p) { return aa_pessimistic(i); }
        if !atr_has_assumed(AK_NoUndef, i, avp, DEP_REQUIRED) { return aa_pessimistic(i); }
        return false;
    }
    let vs = av_new();
    var j = m;
    while j < at_stk.len { av_push(vs, at_stk[j]); j += 2; }
    at_release(m);
    for k in av_len(vs) {
        if !atr_has_assumed(AK_NoUndef, i, irp_value(av_geti(vs, k)), DEP_REQUIRED) { return aa_pessimistic(i); }
    }
    return false;
}
recursive fn nu_undef_manifest(i: i32) -> bool {
    let p = aas[i].pos;
    var uai = false;
    if atr_is_assumed_dead_irp(p, -1, -1, uai, false, DEP_OPTIONAL) { return false; }
    if atr_get_assumed_simplified(p, i, uai, AA_INTER) == OV_NOVAL { return false; }
    return aa_ir_attribute_manifest(i);
}

// ---------------------------------------------------------------------------------------------
// AANoCapture

recursive fn nc_initialize(i: i32) {
    let pk = aas[i].pk;
    if pk == IPK_RETURNED { atr_fatal("internal: NoCapture is not applicable to function returns"); }
    if pk == IPK_CS_RETURNED { aas[i].s = nc_determine_function_capture_capabilities(aas[i].pos, irp_anchor_scope(aas[i].pos), aas[i].s); }
}
recursive fn nc_update_dispatch(i: i32) -> bool {
    if aas[i].pk == IPK_CS_ARGUMENT {
        let arg = irp_assoc_arg(aas[i].pos);
        if arg < 0 { return aa_pessimistic(i); }
        let has, kn, arg_aa = atr_has_assumed_ir_attr(AK_Captures, i, irp_argument(arg), DEP_REQUIRED, false);
        if has { return false; }
        if arg_aa < 0 || !nc_maybe_returned(arg_aa) { return aa_pessimistic(i); }
        return aa_clamp(i, aas[arg_aa].s);
    }
    return nc_update(i);
}
// CheckReturnedArgs
recursive fn nc_check_returned_args(i: i32, f: i32, uai: bool&) -> bool {
    let m = at_mark();
    if !atr_get_assumed_simplified_values(irp_returned(f), i, AA_INTRA, uai, true) { at_release(m); return false; }
    var seen_constant = false;
    let aarg = irp_assoc_arg(aas[i].pos);
    var j = m;
    while j < at_stk.len {
        let v = at_stk[j] as i32;
        j += 2;
        if is_constant(v) {
            if seen_constant { at_release(m); return false; }
            seen_constant = true;
        } else if vals[v].kind != VK_ARG || v == aarg { at_release(m); return false; }
    }
    at_release(m);
    return true;
}
// AANoCaptureImpl::updateImpl
recursive fn nc_update(i: i32) -> bool {
    let p = aas[i].pos;
    let is_arg = irp_is_argument_position(p);
    let v = if is_arg { irp_assoc_arg(p) } else { irp_assoc_value(p) };
    if v < 0 { return aa_pessimistic(i); }
    let f = if is_arg { irp_assoc_fn(p) } else { irp_anchor_scope(p) };
    if f < 0 { return aa_pessimistic(i); }
    var t = bs_new(NC_NO_CAPTURE);
    let fpos = irp_function(f);
    let ro, ro_known = atr_is_assumed_read_only(fpos, i);
    if ro {
        t = bs_add_known(t, NC_NOT_CAPTURED_IN_MEM);
        if ro_known { aa_add_known(i, NC_NOT_CAPTURED_IN_MEM); }
    }
    let nu, nu_known, nx = atr_has_assumed_ir_attr(AK_NoUnwind, i, fpos, DEP_OPTIONAL, false);
    if nu {
        let is_void = ty_kind(ty_fn_ret(globs[glob_of(f)].vty)) == TK_VOID;
        var uai = false;
        if is_void || nc_check_returned_args(i, f, uai) {
            t = bs_add_known(t, NC_NOT_CAPTURED_IN_RET);
            if bs_is_known(t, NC_NOT_CAPTURED_IN_MEM) { return false; }
            if nu_known && (is_void || !uai) {
                aa_add_known(i, NC_NOT_CAPTURED_IN_RET);
                if aa_is_known(i, NC_NOT_CAPTURED_IN_MEM) { return aa_optimistic(i); }
            }
        }
    }
    let ok = atr_check_uses(i, v, false, DEP_OPTIONAL, true, EQU_NONE) { u => nc_use_pred(i, u, t) };
    if !ok { return aa_pessimistic(i); }
    let old = aas[i].s.assumed;
    aa_intersect_assumed(i, t.assumed);
    if !nc_maybe_returned(i) { return aa_pessimistic(i); }
    return old != aas[i].s.assumed;
}
recursive fn nc_use_pred(i: i32, u: i32, t: BS&) -> i64 {
    let c = ct_use_capture_kind(u, -1);
    if (c.use_cc | c.result_cc) == CC_NONE { return 1; }
    if c.use_cc == CC_NONE && c.result_cc != CC_NONE { return 2; }
    var follow = false;
    if !nc_check_use(i, t, u, follow) { return 0; }
    return if follow { 2 } else { 1 };
}
fn nc_captured_in(t: BS&, mem: bool, in_int: bool, ret: bool) -> bool {
    if mem { t = bs_remove_assumed(t, NC_NOT_CAPTURED_IN_MEM); }
    if in_int { t = bs_remove_assumed(t, NC_NOT_CAPTURED_IN_INT); }
    if ret { t = bs_remove_assumed(t, NC_NOT_CAPTURED_IN_RET); }
    return bs_is_assumed(t, NC_NO_CAPTURE_MAYBE_RETURNED);
}
// AANoCaptureImpl::checkUse
recursive fn nc_check_use(i: i32, t: BS&, u: i32, follow: bool&) -> bool {
    let user = uses[u].user;
    let o = iop(user);
    if o == OP_PTRTOINT { return nc_captured_in(t, true, true, true); }
    if o == OP_STORE { return nc_captured_in(t, true, true, true); }
    if o == OP_RET {
        if inst_func(user) == irp_anchor_scope(aas[i].pos) { return nc_captured_in(t, false, false, true); }
        return nc_captured_in(t, true, true, true);
    }
    if !is_callbase(user) || use_op_no(u) >= cb_nargs(user) { return nc_captured_in(t, true, true, true); }
    let cpos = irp_cs_argument(user, use_op_no(u));
    let has, kn, nc = atr_has_assumed_ir_attr(AK_Captures, i, cpos, DEP_REQUIRED, false);
    if has { return nc_captured_in(t, false, false, false); }
    if nc >= 0 && nc_maybe_returned(nc) {
        follow = true;
        return nc_captured_in(t, false, false, false);
    }
    return nc_captured_in(t, true, true, true);
}
// getDeducedAttributes of AANoCapture: -1 none, -2 the "no-capture-maybe-returned" string attribute
fn nc_deduced_attribute(i: i32) -> i32 {
    if !nc_maybe_returned(i) { return -1; }
    if irp_is_argument_position(aas[i].pos) {
        if aa_is_assumed(i, NC_NO_CAPTURE) { return attr_int(AK_Captures, 0); }
        if at_manifest_internal { return attr_str("no-capture-maybe-returned", "", false); }
    }
    return -1;
}

// ---------------------------------------------------------------------------------------------
// stripAndAccumulateOffsets / getMinimalBaseOfPointer

// the AttributorAnalysis external analysis: the AAValueConstantRange of a GEP index (ok, value)
recursive fn atr_offset_analysis(q: i32, v: i32, use_assumed: bool, get_min: bool) -> bool, AP {
    let o = atr_get_aa(AAK_VALUE_CONSTANT_RANGE, irp_value(v), q, if use_assumed { DEP_OPTIONAL } else { DEP_NONE });
    if o < 0 { return false, ap_zero(1); }
    let r = if use_assumed { vces[aas[o].x].assumed } else { vces[aas[o].x].known };
    if rg_is_full(r) { return false, ap_zero(1); }
    if get_min { return true, rg_smin(r); }
    return true, rg_smax(r);
}
// GEPOperator::accumulateConstantOffset(DL, Offset, ExternalAnalysis)
recursive fn atr_gep_accumulate_offset(q: i32, g: i32, bw: i64, use_assumed: bool, get_min: bool) -> bool, AP {
    var offset = ap_zero(bw);
    var used_external = false;
    let src = gep_src_ty(g);
    var t = src;
    for k in 1..nops(g) {
        let ix = op(g, k);
        var indexed = t;
        var is_struct = false;
        var stride: i64 = 0;
        if k == 1 { indexed = src; stride = dl_alloc_size(src); }
        else if ty_is_struct(t) {
            is_struct = true;
            if vals[ix].kind != VK_CINT || ty_kind(vals[ix].ty) != TK_INT { return false, offset; }
            indexed = ty_field(t, ci_val(ix) as i64);
        } else { indexed = types[t].a; stride = dl_gep_stride(t, indexed); }
        let scalable = vt_is_scalable_ty(indexed);
        if vals[ix].kind == VK_CINT && ty_kind(vals[ix].ty) == TK_INT {
            if cint_is_zero(ix) { t = indexed; continue; }
            if scalable { return false, offset; }
            if is_struct {
                let ok, no = atr_accumulate(offset, ap_small(dl_struct_offset(t, ci_val(ix) as i64) as u64, bw), ap_small(1, bw), used_external);
                if !ok { return false, offset; }
                offset = no;
            } else {
                let ok, no = atr_accumulate(offset, ap_sext_or_trunc(ap_from_cint(ix), bw), ap_small(stride as u64, bw), used_external);
                if !ok { return false, offset; }
                offset = no;
            }
            t = indexed;
            continue;
        }
        if is_struct || scalable { return false, offset; }
        let ok, ai = atr_offset_analysis(q, ix, use_assumed, get_min);
        if !ok { return false, offset; }
        used_external = true;
        let ok2, no = atr_accumulate(offset, ap_sext_or_trunc(ai, bw), ap_small(stride as u64, bw), used_external);
        if !ok2 { return false, offset; }
        offset = no;
        t = indexed;
    }
    return true, offset;
}
fn atr_accumulate(offset: AP, idx: AP, size: AP, used_external: bool) -> bool, AP {
    if !used_external { return true, ap_add(offset, ap_mul(idx, size)); }
    let plus, ov = ap_smul_ov(idx, size);
    if ov { return false, offset; }
    let r, ov2 = ap_sadd_ov(offset, plus);
    if ov2 { return false, offset; }
    return true, r;
}
// stripAndAccumulateOffsets: Value::stripAndAccumulateConstantOffsets(DL, Offset, AllowNonInbounds,
// AllowInvariant = true, AttributorAnalysis): (base, offset sign-extended to i64)
recursive fn atr_strip_and_accumulate_offsets(q: i32, v0: i32, get_min: bool, allow_non_inbounds: bool) -> i32, i64 {
    var v = v0;
    if !ty_is_ptr_or_ptr_vector(vals[v].ty as i32) { return v, 0; }
    let bw = dl_ptr(ptr_as(vals[v0].ty as i32)).idx;
    if bw > 64 { atr_not_ported("index widths over 64 bits"); }
    var offset = ap_zero(bw);
    let visited = av_new();
    av_push(visited, v as i64);
    loop {
        let o = opcode_of(v);
        if o == OP_GEP {
            if !allow_non_inbounds && (gep_flags(v) & GEP_INBOUNDS) == 0 { break; }
            let gw = dl_ptr(ptr_as(vals[v].ty as i32)).idx;
            let ok, go = atr_gep_accumulate_offset(q, v, gw, false, get_min);
            if !ok { break; }
            if ap_sig_bits(go) > bw { break; }
            let st = ap_sext_or_trunc(go, bw);
            let r, ov = ap_sadd_ov(offset, st);
            if ov { break; }
            offset = r;
            v = op(v, 0);
        } else if o == OP_BITCAST {
            let sv = op(v, 0);
            if !ty_is_ptr_or_ptr_vector(vals[sv].ty as i32) { break; }
            v = sv;
        } else if o == OP_ADDRSPACECAST {
            v = op(v, 0);
        } else if vals[v].kind == VK_ALIAS {
            if gv_is_interposable(v, false) { break; }
            v = op(v, 0);
        } else if is_inst(v) && is_callbase(v) {
            let c = v;
            let rv = returned_arg_operand(c);
            if rv >= 0 { v = rv; }
            let id = call_iid(c);
            if id == IID_launder_invariant_group || id == IID_strip_invariant_group { v = cb_arg(c, 0); }
            if v == c { break; }
        } else { break; }
        if av_has(visited, v as i64) { break; }
        av_push(visited, v as i64);
    }
    return v, sext64(offset.lo, bw);
}
// getMinimalBaseOfPointer
recursive fn atr_minimal_base_of_pointer(q: i32, ptr: i32, allow_non_inbounds: bool) -> i32, i64 {
    let b, o = atr_strip_and_accumulate_offsets(q, ptr, true, allow_non_inbounds);
    return b, o;
}
recursive fn deref_add_accessed_bytes_for_use(i: i32, u: i32, x: i32, s: BS, acc: i32) -> BS { atr_not_ported("AADereferenceable"); return s; }
recursive fn align_known_for_use(i: i32, av: i32, u: i32, x: i32) -> u64, bool { atr_not_ported("AAAlign"); return 0, false; }
