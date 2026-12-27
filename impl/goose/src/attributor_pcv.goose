// AAPotentialConstantValues (PotentialConstantIntValuesState; AAPotentialConstantValuesImpl / Floating /
// Argument / Returned / CallSiteReturned / CallSiteArgument) of llvm/lib/Transforms/IPO/AttributorAttributes.cpp.
//
// State: aas[i].s the validity, h0 the set (a SetVector of APInts, stored as indices into pcv_aps), b0 undef.
// Values wider than 64 bits fail loudly (their words would live in the shared APInt pool).
import std;
import ir;
import irutil;
import calls;
import instinfo;
import apint;
import pm;
import constfold;
import attributor;
import attributor_query;
import attributor_aas;
import attributor_fn;
import attributor_pv;

var pcv_aps: AP[>..];

fn pcv_ap_id(a: AP) -> i64 {
    if a.w > 64 { atr_not_ported("AAPotentialConstantValues of integers wider than 64 bits"); }
    let id = pcv_aps.len;
    pcv_aps.push(a);
    return id as i64;
}
fn pcv_construct(i: i32) { let h = av_new(); aas[i].h0 = h; aas[i].b0 = false; }
fn pcv_n(i: i32) -> i64 { av_len(aas[i].h0) }
fn pcv_at(h: i32, k: i64) -> AP { pcv_aps[av_get(h, k)] }
fn pcv_undef(i: i32) -> bool { aas[i].b0 }
fn pcv_const_at(i: i32, k: i64, ty: i32) -> i32 { ap_to_cint(ty, pcv_at(aas[i].h0, k)) }
fn pcv_contains(h: i32, a: AP) -> bool { for k in av_len(h) { if ap_eq(pcv_at(h, k), a) { return true; } } return false; }

// A PotentialConstantIntValuesState value: (valid state, set vector, undef)
struct PCS { s: BS, h: i32, undef: bool }
fn pcs_of(i: i32) -> PCS { PCS { s: aas[i].s, h: av_dup(aas[i].h0), undef: aas[i].b0 } }
fn pcs_best() -> PCS { PCS { s: bs_new(1), h: av_new(), undef: false } }
fn pcs_store(i: i32, t: PCS) { aas[i].s = t.s; aas[i].h0 = av_dup(t.h); aas[i].b0 = t.undef; }
// checkAndInvalidate
fn pcs_check_and_invalidate(t: PCS&) {
    if av_len(t.h) >= at_max_potential_values { t.s = bs_pessimistic(t.s); }
    else { t.undef = t.undef && av_len(t.h) == 0; }
}
fn pcs_insert(t: PCS&, a: AP) {
    if !bs_is_valid(t.s) { return; }
    if !pcv_contains(t.h, a) { av_push(t.h, pcv_ap_id(a)); }
    pcs_check_and_invalidate(t);
}
fn pcs_union_with(t: PCS&, r: PCS) {
    if !bs_is_valid(t.s) { return; }
    if !bs_is_valid(r.s) { t.s = bs_pessimistic(t.s); return; }
    for k in av_len(r.h) { let a = pcv_at(r.h, k); if !pcv_contains(t.h, a) { av_push(t.h, av_get(r.h, k)); } }
    t.undef = t.undef || r.undef;
    pcs_check_and_invalidate(t);
}
fn pcs_union_undef(t: PCS&) { t.undef = av_len(t.h) == 0; }
fn pcs_and(t: PCS&, r: PCS) { t.s = bs_join_and(t.s, r.s); pcs_union_with(t, r); }
fn pcs_clamp(t: PCS&, r: PCS) { t.s = bs_clamp(t.s, r.s); pcs_union_with(t, r); }
fn pcs_equal(a: PCS, b: PCS) -> bool {
    if bs_is_valid(a.s) != bs_is_valid(b.s) { return false; }
    if !bs_is_valid(a.s) { return true; }
    if a.undef != b.undef { return false; }
    if av_len(a.h) != av_len(b.h) { return false; }
    for k in av_len(a.h) { if !ap_eq(pcv_at(a.h, k), pcv_at(b.h, k)) { return false; } }
    return true;
}

// AAPotentialConstantValues::getAssumedConstant: OV_NOVAL, -1 or the constant
recursive fn pcv_get_assumed_constant(i: i32) -> i32 {
    if !aa_is_valid(i) { return -1; }
    let ty = vals[irp_assoc_value(aas[i].pos)].ty as i32;
    let n = pcv_n(i);
    if n == 1 {
        let a = pcv_at(aas[i].h0, 0);
        return atr_get_with_type(ap_to_cint(ty_int(a.w as i64), a), ty);
    }
    if n == 0 {
        if aas[i].b0 { return c_undef(ty); }
        return OV_NOVAL;
    }
    return -1;
}
// getAssumedMinTrailingZeros
fn pcv_assumed_min_trailing_zeros(i: i32) -> i64 {
    if !aa_is_valid(i) { return 0; }
    let n = pcv_n(i);
    if n == 0 { return 0; }
    let w = pcv_at(aas[i].h0, 0).w as i64;
    var tz = w + 1;
    for k in n { let c = ap_countr_zero(pcv_at(aas[i].h0, k)); if c < tz { tz = c; } }
    if tz > w { return 0; }
    return tz;
}

recursive fn pcv_initialize(i: i32) {
    let p = aas[i].pos;
    let pk = aas[i].pk;
    if pk == IPK_RETURNED {
        if !atr_is_ipo_amendable(irp_assoc_fn(p)) { aa_pessimistic(i); }
    }
    // AAPotentialConstantValuesImpl::initialize
    if atr_has_simplification_callback(p) { aa_pessimistic(i); return; }
    if pk != IPK_FLOAT && pk != IPK_CS_ARGUMENT { return; }
    if aa_is_fix(i) { return; }
    let v = irp_assoc_value(p);
    if vals[v].kind == VK_CINT {
        var t = pcs_of(i); pcs_insert(t, ap_from_cint(v)); pcs_store(i, t);
        aa_optimistic(i);
        return;
    }
    if is_undef_or_poison(v) {
        var t = pcs_of(i); pcs_union_undef(t); pcs_store(i, t);
        aa_optimistic(i);
        return;
    }
    if pk == IPK_CS_ARGUMENT { return; }
    if is_inst(v) {
        let o = iop(v);
        if is_binary_op(o) || o == OP_ICMP || is_cast_op(o) { return; }
        if o == OP_SELECT || o == OP_PHI || o == OP_LOAD { return; }
    }
    aa_pessimistic(i);
}

// fillSetWithConstantValues: the constants into h; (ok, contains undef)
recursive fn pcv_fill_set(i: i32, p: Irp, h: i32, for_self: bool) -> bool, bool {
    var uai = false;
    let m = at_mark();
    if !atr_get_assumed_simplified_values(p, i, AA_INTER, uai, true) {
        at_release(m);
        if for_self { return false, false; }
        if !ty_is_int(irp_assoc_type(p)) { return false, false; }
        let o = atr_get_aa(AAK_POTENTIAL_CONSTANT_VALUES, p, i, DEP_REQUIRED);
        if o < 0 || !aa_is_valid(o) { return false, false; }
        av_clear(h);
        for k in pcv_n(o) { av_push(h, av_get(aas[o].h0, k)); }
        return true, aas[o].b0;
    }
    var cu = false;
    var j = m;
    while j < at_stk.len {
        let v = at_stk[j] as i32;
        j += 2;
        if is_undef_or_poison(v) { cu = true; continue; }
        if vals[v].kind != VK_CINT { at_release(m); return false, false; }
        let c = ap_from_cint(v);
        if !pcv_contains(h, c) { av_push(h, pcv_ap_id(c)); }
    }
    at_release(m);
    return true, cu && av_len(h) == 0;
}

// calculateBinaryOperator: (result, skip, unsupported)
fn pcv_calc_binop(o: i64, l: AP, r: AP) -> AP, bool, bool {
    if o == OP_ADD { return ap_add(l, r), false, false; }
    if o == OP_SUB { return ap_sub(l, r), false, false; }
    if o == OP_MUL { return ap_mul(l, r), false, false; }
    if o == OP_UDIV { if ap_is_zero(r) { return l, true, false; } return ap_udiv(l, r), false, false; }
    if o == OP_SDIV { if ap_is_zero(r) { return l, true, false; } return ap_sdiv(l, r), false, false; }
    if o == OP_UREM { if ap_is_zero(r) { return l, true, false; } return ap_urem(l, r), false, false; }
    if o == OP_SREM { if ap_is_zero(r) { return l, true, false; } return ap_srem(l, r), false, false; }
    if o == OP_SHL { return ap_shl_ap(l, r), false, false; }
    if o == OP_LSHR { return ap_lshr_ap(l, r), false, false; }
    if o == OP_ASHR { return ap_ashr_ap(l, r), false, false; }
    if o == OP_AND { return ap_and(l, r), false, false; }
    if o == OP_OR { return ap_or(l, r), false, false; }
    if o == OP_XOR { return ap_xor(l, r), false, false; }
    return l, false, true;
}
fn pcv_take(t: PCS&, o: i64, l: AP, r: AP) -> bool {
    let res, skip, unsupported = pcv_calc_binop(o, l, r);
    if unsupported { return false; }
    if !skip { pcs_insert(t, res); }
    return bs_is_valid(t.s);
}

recursive fn pcv_update(i: i32) -> bool {
    let pk = aas[i].pk;
    let p = aas[i].pos;
    if pk == IPK_ARGUMENT { return pcv_argument_from_call_site_arguments(i); }
    if pk == IPK_RETURNED { return pcv_returned_from_returned_values(i); }
    if pk == IPK_CS_RETURNED { return pcv_callee_to_call_site(i); }
    if pk == IPK_FUNCTION || pk == IPK_CALL_SITE { return aa_pessimistic(i); }
    let before = pcs_of(i);
    if pk == IPK_CS_ARGUMENT {
        let o = atr_get_aa(AAK_POTENTIAL_CONSTANT_VALUES, irp_value(irp_assoc_value(p)), i, DEP_REQUIRED);
        if o < 0 { return aa_pessimistic(i); }
        var t = pcs_of(i);
        pcs_union_with(t, pcs_of(o));
        pcs_store(i, t);
        return !pcs_equal(before, pcs_of(i));
    }
    let v = irp_assoc_value(p);
    if !is_inst(v) { return aa_pessimistic(i); }
    let o = iop(v);
    var t = pcs_of(i);
    if o == OP_ICMP {
        let lhs = op(v, 0);
        let rhs = op(v, 1);
        let ls = av_new();
        let rs = av_new();
        let okl, lu = pcv_fill_set(i, irp_value(lhs), ls, false);
        if !okl { return aa_pessimistic(i); }
        let okr, ru = pcv_fill_set(i, irp_value(rhs), rs, false);
        if !okr { return aa_pessimistic(i); }
        var maybe_true = false;
        var maybe_false = false;
        let zero = ap_zero(ty_bits(vals[rhs].ty));
        let pred = insts[inst_of(v)].pred as i64;
        if lu && ru {
            pcs_union_undef(t);
        } else if lu {
            for k in av_len(rs) { let c = ap_icmp(zero, pcv_at(rs, k), pred); if c { maybe_true = true; } else { maybe_false = true; } if maybe_true && maybe_false { return aa_pessimistic(i); } }
        } else if ru {
            for k in av_len(ls) { let c = ap_icmp(pcv_at(ls, k), zero, pred); if c { maybe_true = true; } else { maybe_false = true; } if maybe_true && maybe_false { return aa_pessimistic(i); } }
        } else {
            for a in av_len(ls) {
                for b in av_len(rs) {
                    let c = ap_icmp(pcv_at(ls, a), pcv_at(rs, b), pred);
                    if c { maybe_true = true; } else { maybe_false = true; }
                    if maybe_true && maybe_false { return aa_pessimistic(i); }
                }
            }
        }
        if maybe_true { pcs_insert(t, ap_small(1, 1)); }
        if maybe_false { pcs_insert(t, ap_small(0, 1)); }
    } else if o == OP_SELECT {
        let lhs = op(v, 1);
        let rhs = op(v, 2);
        var uai = false;
        let c = atr_get_assumed_constant(irp_value(op(v, 0)), i, uai);
        var only_left = false;
        var only_right = false;
        if c != OV_NOVAL && c >= 0 && vals[c].kind == VK_CINT && cint_lo(c) == 1 { only_left = true; }
        else if c != OV_NOVAL && c >= 0 && is_null_value(c) { only_right = true; }
        let ls = av_new();
        let rs = av_new();
        var lu = false;
        var ru = false;
        if !only_right { let ok, u = pcv_fill_set(i, irp_value(lhs), ls, false); if !ok { return aa_pessimistic(i); } lu = u; }
        if !only_left { let ok, u = pcv_fill_set(i, irp_value(rhs), rs, false); if !ok { return aa_pessimistic(i); } ru = u; }
        if only_left || only_right {
            let h = if only_left { ls } else { rs };
            let u = if only_left { lu } else { ru };
            if u { pcs_union_undef(t); } else { for k in av_len(h) { pcs_insert(t, pcv_at(h, k)); } }
        } else if lu && ru {
            pcs_union_undef(t);
        } else {
            for k in av_len(ls) { pcs_insert(t, pcv_at(ls, k)); }
            for k in av_len(rs) { pcs_insert(t, pcv_at(rs, k)); }
        }
    } else if is_cast_op(o) {
        if !(o == OP_TRUNC || o == OP_ZEXT || o == OP_SEXT || (o == OP_BITCAST && ty_is_int(vals[v].ty) && ty_is_int(vals[op(v, 0)].ty))) { return aa_pessimistic(i); }
        let rbw = ty_bits(vals[v].ty);
        let ss = av_new();
        let ok, su = pcv_fill_set(i, irp_value(op(v, 0)), ss, false);
        if !ok { return aa_pessimistic(i); }
        if su { pcs_union_undef(t); }
        else {
            for k in av_len(ss) {
                let x = pcv_at(ss, k);
                var r = x;
                if o == OP_TRUNC { r = ap_trunc(x, rbw); } else if o == OP_SEXT { r = ap_sext(x, rbw); } else if o == OP_ZEXT { r = ap_zext(x, rbw); }
                pcs_insert(t, r);
            }
        }
    } else if is_binary_op(o) {
        let lhs = op(v, 0);
        let rhs = op(v, 1);
        let ls = av_new();
        let rs = av_new();
        let okl, lu = pcv_fill_set(i, irp_value(lhs), ls, false);
        if !okl { return aa_pessimistic(i); }
        let okr, ru = pcv_fill_set(i, irp_value(rhs), rs, false);
        if !okr { return aa_pessimistic(i); }
        let zero = ap_zero(ty_bits(vals[lhs].ty));
        if lu && ru {
            if !pcv_take(t, o, zero, zero) { return aa_pessimistic(i); }
        } else if lu {
            for k in av_len(rs) { if !pcv_take(t, o, zero, pcv_at(rs, k)) { return aa_pessimistic(i); } }
        } else if ru {
            for k in av_len(ls) { if !pcv_take(t, o, pcv_at(ls, k), zero) { return aa_pessimistic(i); } }
        } else {
            for a in av_len(ls) { for b in av_len(rs) { if !pcv_take(t, o, pcv_at(ls, a), pcv_at(rs, b)) { return aa_pessimistic(i); } } }
        }
    } else if o == OP_PHI || o == OP_LOAD {
        let inc = av_new();
        let ok, u = pcv_fill_set(i, irp_value(v), inc, true);
        if !ok { return aa_pessimistic(i); }
        if u { pcs_union_undef(t); } else { for k in av_len(inc) { pcs_insert(t, pcv_at(inc, k)); } }
    } else {
        return aa_pessimistic(i);
    }
    pcs_store(i, t);
    return !pcs_equal(before, pcs_of(i));
}

// The generic clamps instantiated with PotentialConstantIntValuesState
fn pcv_clamp_and_indicate(i: i32, r: PCS) -> bool {
    let before = pcs_of(i);
    var t = pcs_of(i);
    pcs_clamp(t, r);
    pcs_store(i, t);
    return !pcs_equal(before, pcs_of(i));
}
// AAReturnedFromReturnedValues (clampReturnedValueStates)
recursive fn pcv_returned_from_returned_values(i: i32) -> bool {
    var s = pcs_best();
    var t = pcs_best();
    var have_t = false;
    var failed = false;
    let f = irp_assoc_fn(aas[i].pos);
    var uai = false;
    let m = at_mark();
    if f < 0 || !atr_get_assumed_simplified_values(irp_returned(f), i, AA_INTRA, uai, true) { failed = true; at_release(m); }
    else {
        let vs = av_new();
        var j = m;
        while j < at_stk.len { av_push(vs, at_stk[j]); j += 2; }
        at_release(m);
        for k in av_len(vs) {
            let o = atr_get_aa(AAK_POTENTIAL_CONSTANT_VALUES, irp_value(av_geti(vs, k)), i, DEP_REQUIRED);
            if o < 0 { failed = true; break; }
            if !have_t { t = pcs_best(); have_t = true; }
            pcs_and(t, pcs_of(o));
            if !bs_is_valid(t.s) { failed = true; break; }
        }
    }
    if failed { s.s = bs_pessimistic(s.s); } else if have_t { pcs_clamp(s, t); }
    return pcv_clamp_and_indicate(i, s);
}
// AAArgumentFromCallSiteArguments (clampCallSiteArgumentStates)
recursive fn pcv_argument_from_call_site_arguments(i: i32) -> bool {
    let p = aas[i].pos;
    if p.ctx >= 0 { atr_not_ported("call-site-specific deduction for arguments"); }
    var s = pcs_best();
    var t = pcs_best();
    var have_t = false;
    let argno = irp_cs_arg_no(p);
    var uai = false;
    let ok = atr_check_call_sites(i, true, uai) { acs =>
        let cpos = irp_acs_argument(acs, argno);
        var good = irp_kind(cpos) != IPK_INVALID;
        if good {
            let o = atr_get_aa(AAK_POTENTIAL_CONSTANT_VALUES, cpos, i, DEP_REQUIRED);
            if o < 0 { good = false; }
            else {
                if !have_t { t = pcs_best(); have_t = true; }
                pcs_and(t, pcs_of(o));
                good = bs_is_valid(t.s);
            }
        }
        good
    };
    if !ok { s.s = bs_pessimistic(s.s); } else if have_t { pcs_clamp(s, t); }
    return pcv_clamp_and_indicate(i, s);
}
// AACalleeToCallSite
recursive fn pcv_callee_to_call_site(i: i32) -> bool {
    let cb = irp_anchor(aas[i].pos);
    let m = at_mark();
    if !atr_callees(i, cb) { at_release(m); return aa_pessimistic(i); }
    let cs = av_new();
    for j in m..at_stk.len { av_push(cs, at_stk[j]); }
    at_release(m);
    var changed = false;
    for k in av_len(cs) {
        let callee = av_geti(cs, k);
        let o = atr_get_aa(AAK_POTENTIAL_CONSTANT_VALUES, irp_returned(callee), i, DEP_REQUIRED);
        if o < 0 { return aa_pessimistic(i); }
        if pcv_clamp_and_indicate(i, pcs_of(o)) { changed = true; }
        if aa_is_fix(i) {
            if aa_is_valid(i) { return changed; }
            return aa_pessimistic(i);
        }
    }
    return changed;
}
