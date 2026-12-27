// AAValueConstantRange (IntegerRangeState; AAValueConstantRangeImpl / Floating / Argument / Returned /
// CallSiteReturned / CallSiteArgument) of llvm/lib/Transforms/IPO/AttributorAttributes.cpp, with the generic clamps
// instantiated with IntegerRangeState. State: vces[aas[i].x]. Integers wider than 64 bits fail loudly.
import std;
import ir;
import irutil;
import calls;
import instinfo;
import gen_attrs;
import apint;
import pm;
import constrange;
import vt;
import lvi;
import scev;
import scev_create;
import scev_eval;
import scev_range;
import loopinfo;
import domtree;
import attributor;
import attributor_query;
import attributor_aas;
import attributor_fn;
import attributor_pv;

struct VCE { bw: i64, known: CRange, assumed: CRange, num_changes: i64 }
var vces: VCE[>..];

fn vcr_construct(i: i32) {
    let bw = ty_bits(irp_assoc_type(aas[i].pos));
    if bw > 64 { atr_not_ported("AAValueConstantRange of integers wider than 64 bits"); }
    aas[i].x = vces.len as i32;
    vces.push(VCE { bw: bw, known: rg_full(bw), assumed: rg_empty(bw), num_changes: 0 });
}
fn vcr_is_valid(i: i32) -> bool { let e = vces[aas[i].x]; return e.bw > 0 && !rg_is_full(e.assumed); }
fn vcr_is_fix(i: i32) -> bool { let e = vces[aas[i].x]; return rg_eq(e.assumed, e.known); }
fn vcr_optimistic(i: i32) { let x = aas[i].x; vces[x].known = vces[x].assumed; }
fn vcr_pessimistic(i: i32) { let x = aas[i].x; vces[x].assumed = vces[x].known; }
fn vcr_union_assumed(i: i32, r: CRange) { let x = aas[i].x; vces[x].assumed = rg_intersect(rg_union(vces[x].assumed, r), vces[x].known); }
fn vcr_intersect_known(i: i32, r: CRange) {
    let x = aas[i].x;
    vces[x].assumed = rg_intersect(vces[x].assumed, r);
    vces[x].known = rg_intersect(vces[x].known, r);
}

// an IntegerRangeState value for the clamps
struct VRS { bw: i64, known: CRange, assumed: CRange }
fn vrs_of(i: i32) -> VRS { let e = vces[aas[i].x]; return VRS { bw: e.bw, known: e.known, assumed: e.assumed }; }
fn vrs_best(bw: i64) -> VRS { VRS { bw: bw, known: rg_full(bw), assumed: rg_empty(bw) } }
fn vrs_is_valid(s: VRS) -> bool { s.bw > 0 && !rg_is_full(s.assumed) }
fn vrs_union_assumed(s: VRS&, r: CRange) { s.assumed = rg_intersect(rg_union(s.assumed, r), s.known); }
fn vrs_and(s: VRS&, r: VRS) { s.known = rg_union(s.known, r.known); s.assumed = rg_union(s.assumed, r.assumed); }

// getConstantRangeFromSCEV
recursive fn vcr_range_from_scev(i: i32, ctx: i32) -> CRange {
    let bw = vces[aas[i].x].bw;
    let f = irp_anchor_scope(aas[i].pos);
    if f < 0 || at_cached_only || func_is_decl(f) { return rg_full(bw); }
    scev_get(f);
    li_get(f);
    var s = sc_get_scev(irp_assoc_value(aas[i].pos));
    if ctx >= 0 { s = sc_get_scev_at_scope(s, li_loop_for(inst_parent(ctx))); }
    return sc_get_unsigned_range(s);
}
// getConstantRangeFromLVI
fn vcr_range_from_lvi(i: i32, ctx: i32) -> CRange {
    let bw = vces[aas[i].x].bw;
    let f = irp_anchor_scope(aas[i].pos);
    if f < 0 || at_cached_only || func_is_decl(f) || ctx < 0 { return rg_full(bw); }
    lvi_get(f);
    return lvi_get_constant_range(irp_assoc_value(aas[i].pos), ctx, false);
}
// isValidCtxInstructionForOutsideAnalysis
fn vcr_valid_ctx_for_outside_analysis(i: i32, ctx: i32, allow_aa_ctx: bool) -> bool {
    if ctx < 0 || (!allow_aa_ctx && ctx == irp_ctx_i(aas[i].pos)) { return false; }
    let v = irp_assoc_value(aas[i].pos);
    if !atr_is_valid_in_scope(v, inst_func(ctx)) { return false; }
    if is_inst(v) {
        if !atr_dt(inst_func(v)) { return false; }
        return dt_value_dominates_inst(v, ctx);
    }
    return true;
}
recursive fn vcr_get_assumed_range(i: i32, ctx: i32) -> CRange {
    if !vcr_valid_ctx_for_outside_analysis(i, ctx, false) { return vces[aas[i].x].assumed; }
    let lr = vcr_range_from_lvi(i, ctx);
    let sr = vcr_range_from_scev(i, ctx);
    return rg_intersect(rg_intersect(vces[aas[i].x].assumed, sr), lr);
}
// AAValueConstantRange::getAssumedConstant: OV_NOVAL, -1 or the constant
recursive fn vcr_get_assumed_constant(i: i32, ctx: i32) -> i32 {
    let r = vcr_get_assumed_range(i, ctx);
    if rg_is_single(r) {
        let c = rg_single_elt(r);
        let ty = vals[irp_assoc_value(aas[i].pos)].ty as i32;
        return atr_get_with_type(ap_to_cint(ty_int(c.w as i64), c), ty);
    }
    if rg_is_empty(r) { return OV_NOVAL; }
    return -1;
}

recursive fn vcr_initialize(i: i32) {
    let p = aas[i].pos;
    let pk = aas[i].pk;
    if pk == IPK_RETURNED {
        if !atr_is_ipo_amendable(irp_assoc_fn(p)) { aa_pessimistic(i); }
        return;
    }
    if pk == IPK_CS_RETURNED {
        let cb = irp_assoc_value(p);
        if iop(cb) == OP_CALL {
            if call_range(cb) { vcr_intersect_known(i, vt_cr); }
        }
    }
    // AAValueConstantRangeImpl::initialize
    if atr_has_simplification_callback(p) { aa_pessimistic(i); return; }
    let ctx = irp_ctx_i(p);
    vcr_intersect_known(i, vcr_range_from_scev(i, ctx));
    vcr_intersect_known(i, vcr_range_from_lvi(i, ctx));
    if pk != IPK_FLOAT && pk != IPK_CS_ARGUMENT { return; }
    // AAValueConstantRangeFloating::initialize
    if aa_is_fix(i) { return; }
    let v = irp_assoc_value(p);
    if vals[v].kind == VK_CINT { vcr_union_assumed(i, rg_single(ap_from_cint(v))); aa_optimistic(i); return; }
    if is_undef_or_poison(v) { vcr_union_assumed(i, rg_single(ap_zero(vces[aas[i].x].bw))); aa_optimistic(i); return; }
    if irp_is_call(v) { return; }
    if is_inst(v) {
        let o = iop(v);
        if is_binary_op(o) || o == OP_ICMP || o == OP_FCMP || is_cast_op(o) { return; }
        if o == OP_LOAD {
            let md = inst_get_md(v, MDK_RANGE);
            if md >= 0 { vcr_intersect_known(i, rg_from_range_md(md)); return; }
        }
        if o == OP_SELECT || o == OP_PHI { return; }
    }
    aa_pessimistic(i);
}

// the simplified operand: (continue, value or OV_NOVAL)
recursive fn vcr_simplified_operand(i: i32, v: i32) -> bool, i32 {
    var uai = false;
    let sv = atr_get_assumed_simplified(irp_value_ctx(v, aas[i].pos.ctx), i, uai, AA_INTER);
    if sv == OV_NOVAL { return true, OV_NOVAL; }
    if sv < 0 { return false, -1; }
    return true, sv;
}

// AAValueConstantRangeFloating::updateImpl
recursive fn vcr_floating_update(i: i32) -> bool {
    let p = aas[i].pos;
    let bw = vces[aas[i].x].bw;
    var t = vrs_best(bw);
    let v = irp_assoc_value(p);
    let ctx = irp_ctx_i(p);
    let queried = av_new();
    var ok = true;
    if !is_inst(v) || is_callbase(v) {
        let cont, sv = vcr_simplified_operand(i, v);
        if !cont { ok = false; }
        else if sv != OV_NOVAL {
            let o = atr_get_aa(AAK_VALUE_CONSTANT_RANGE, irp_value_ctx(sv, p.ctx), i, DEP_REQUIRED);
            if o >= 0 { vrs_union_assumed(t, vcr_get_assumed_range(o, ctx)); ok = vrs_is_valid(t); }
            else { ok = false; }
        }
    } else {
        let o = iop(v);
        if is_binary_op(o) { ok = vcr_calc_binop(i, v, t, ctx, queried); }
        else if o == OP_ICMP || o == OP_FCMP { ok = vcr_calc_cmp(i, v, t, ctx, queried); }
        else if is_cast_op(o) { ok = vcr_calc_cast(i, v, t, ctx, queried); }
        else { t.assumed = t.known; ok = false; }
        if ok {
            for k in av_len(queried) {
                if av_geti(queried, k) != i { continue; }
                if rg_eq(t.assumed, vces[aas[i].x].assumed) { continue; }
                t.assumed = t.known;
            }
            ok = vrs_is_valid(t);
        }
    }
    if !ok { return aa_pessimistic(i); }
    let before = vces[aas[i].x].assumed;
    vcr_union_assumed(i, t.assumed);
    if rg_eq(before, vces[aas[i].x].assumed) { return false; }
    vces[aas[i].x].num_changes += 1;
    if vces[aas[i].x].num_changes > 5 { return aa_pessimistic(i); }
    return true;
}
recursive fn vcr_calc_binop(i: i32, bo: i32, t: VRS&, ctx: i32, queried: i32) -> bool {
    let c1, lhs = vcr_simplified_operand(i, op(bo, 0));
    if !c1 { return false; }
    if lhs == OV_NOVAL { return true; }
    let c2, rhs = vcr_simplified_operand(i, op(bo, 1));
    if !c2 { return false; }
    if rhs == OV_NOVAL { return true; }
    if !ty_is_int(vals[lhs].ty) || !ty_is_int(vals[rhs].ty) { return false; }
    let la = atr_get_aa(AAK_VALUE_CONSTANT_RANGE, irp_value_ctx(lhs, aas[i].pos.ctx), i, DEP_REQUIRED);
    if la < 0 { return false; }
    av_push(queried, la as i64);
    let lr = vcr_get_assumed_range(la, ctx);
    let ra = atr_get_aa(AAK_VALUE_CONSTANT_RANGE, irp_value_ctx(rhs, aas[i].pos.ctx), i, DEP_REQUIRED);
    if ra < 0 { return false; }
    av_push(queried, ra as i64);
    let rr = vcr_get_assumed_range(ra, ctx);
    vrs_union_assumed(t, rg_binop(iop(bo), lr, rr));
    return vrs_is_valid(t);
}
recursive fn vcr_calc_cast(i: i32, ci: i32, t: VRS&, ctx: i32, queried: i32) -> bool {
    let c1, ov = vcr_simplified_operand(i, op(ci, 0));
    if !c1 { return false; }
    if ov == OV_NOVAL { return true; }
    if !ty_is_int(vals[ov].ty) { return false; }
    let oa = atr_get_aa(AAK_VALUE_CONSTANT_RANGE, irp_value_ctx(ov, aas[i].pos.ctx), i, DEP_REQUIRED);
    if oa < 0 { return false; }
    av_push(queried, oa as i64);
    vrs_union_assumed(t, rg_cast(iop(ci), vces[aas[oa].x].assumed, vces[aas[i].x].bw));
    return vrs_is_valid(t);
}
recursive fn vcr_calc_cmp(i: i32, cmp: i32, t: VRS&, ctx: i32, queried: i32) -> bool {
    let c1, lhs = vcr_simplified_operand(i, op(cmp, 0));
    if !c1 { return false; }
    if lhs == OV_NOVAL { return true; }
    let c2, rhs = vcr_simplified_operand(i, op(cmp, 1));
    if !c2 { return false; }
    if rhs == OV_NOVAL { return true; }
    if !ty_is_int(vals[lhs].ty) || !ty_is_int(vals[rhs].ty) { return false; }
    let la = atr_get_aa(AAK_VALUE_CONSTANT_RANGE, irp_value_ctx(lhs, aas[i].pos.ctx), i, DEP_REQUIRED);
    if la < 0 { return false; }
    av_push(queried, la as i64);
    let ra = atr_get_aa(AAK_VALUE_CONSTANT_RANGE, irp_value_ctx(rhs, aas[i].pos.ctx), i, DEP_REQUIRED);
    if ra < 0 { return false; }
    av_push(queried, ra as i64);
    let lr = vcr_get_assumed_range(la, ctx);
    let rr = vcr_get_assumed_range(ra, ctx);
    if rg_is_empty(lr) || rg_is_empty(rr) { return true; }
    let pred = insts[inst_of(cmp)].pred as i64;
    var must_true = false;
    var must_false = false;
    let allowed = rg_allowed_icmp(pred, rr);
    if rg_is_empty(rg_intersect(allowed, lr)) { must_false = true; }
    if rg_icmp(pred, lr, rr) { must_true = true; }
    if must_true { vrs_union_assumed(t, rg_single(ap_small(1, 1))); }
    else if must_false { vrs_union_assumed(t, rg_single(ap_small(0, 1))); }
    else { vrs_union_assumed(t, rg_full(1)); }
    return vrs_is_valid(t);
}

recursive fn vcr_update(i: i32) -> bool {
    let pk = aas[i].pk;
    if pk == IPK_ARGUMENT { return vcr_argument_from_call_site_arguments(i); }
    if pk == IPK_RETURNED { return vcr_returned_from_returned_values(i); }
    if pk == IPK_CS_RETURNED { return vcr_callee_to_call_site(i); }
    if pk == IPK_FUNCTION || pk == IPK_CALL_SITE { atr_fatal("internal: AAValueConstantRange(Function|CallSite)::updateImpl"); }
    return vcr_floating_update(i);
}

// isBetterRange
fn vcr_is_better_range(assumed: CRange, x: i32) -> bool {
    if rg_is_full(assumed) { return false; }
    var have = false;
    var known = assumed;
    if is_callbase(x) {
        have = call_range(x);
        known = vt_cr;
    } else {
        let md = inst_get_md(x, MDK_RANGE);
        if md >= 0 {
            if mds[md].nops > 2 { return false; }
            have = true;
            known = rg_from_range_md(md);
        }
    }
    return !have || (!rg_eq(known, assumed) && rg_contains(known, assumed));
}
fn vcr_manifest(i: i32) -> bool {
    if aas[i].pk == IPK_CS_ARGUMENT { return false; }
    var changed = false;
    let r = vces[aas[i].x].assumed;
    let v = irp_assoc_value(aas[i].pos);
    if !rg_is_empty(r) && !rg_is_single(r) && is_inst(v) {
        if iop(v) == OP_LOAD && vcr_is_better_range(r, v) {
            let ty = vals[v].ty as i32;
            let lo = md_value(ap_to_cint(ty, r.lo));
            let hi = md_value(ap_to_cint(ty, r.hi));
            let ops: i32[2] = [lo, hi];
            inst_set_md(v, MDK_RANGE, md_get(MK_TUPLE, -1, ops, false));
            changed = true;
        }
        if iop(v) == OP_CALL && vcr_is_better_range(r, v) {
            atr_manifest_attr1(aas[i].pos, rg_attr(r), true);
            changed = true;
        }
    }
    return changed;
}

// The generic clamps instantiated with IntegerRangeState
fn vcr_clamp_and_indicate(i: i32, r: VRS) -> bool {
    if r.bw != vces[aas[i].x].bw {
        // a call whose callee returns another type: LLVM mixes the bit widths; the callee's full range makes
        // the state invalid
        if rg_is_full(r.assumed) { vcr_pessimistic(i); return true; }
        atr_not_ported("value ranges of different bit widths");
    }
    let before = vces[aas[i].x].assumed;
    vcr_union_assumed(i, r.assumed);
    return !rg_eq(before, vces[aas[i].x].assumed);
}
recursive fn vcr_returned_from_returned_values(i: i32) -> bool {
    let bw = vces[aas[i].x].bw;
    var s = vrs_best(bw);
    var t = vrs_best(bw);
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
            let o = atr_get_aa(AAK_VALUE_CONSTANT_RANGE, irp_value_ctx(av_geti(vs, k), aas[i].pos.ctx), i, DEP_REQUIRED);
            if o < 0 { failed = true; break; }
            let os = vrs_of(o);
            if !have_t { t = vrs_best(os.bw); have_t = true; }
            if os.bw != t.bw { atr_not_ported("value ranges of different bit widths"); }
            vrs_and(t, os);
            if !vrs_is_valid(t) { failed = true; break; }
        }
    }
    if failed { s.assumed = s.known; } else if have_t { vrs_union_assumed(s, t.assumed); }
    return vcr_clamp_and_indicate(i, s);
}
recursive fn vcr_argument_from_call_site_arguments(i: i32) -> bool {
    let p = aas[i].pos;
    if p.ctx >= 0 { atr_not_ported("call-site-specific deduction for arguments"); }
    let bw = vces[aas[i].x].bw;
    var s = vrs_best(bw);
    var t = vrs_best(bw);
    var have_t = false;
    let argno = irp_cs_arg_no(p);
    var uai = false;
    let ok = atr_check_call_sites(i, true, uai) { acs =>
        let cpos = irp_acs_argument(acs, argno);
        var good = irp_kind(cpos) != IPK_INVALID;
        if good {
            let o = atr_get_aa(AAK_VALUE_CONSTANT_RANGE, cpos, i, DEP_REQUIRED);
            if o < 0 { good = false; }
            else {
                let os = vrs_of(o);
                if !have_t { t = vrs_best(os.bw); have_t = true; }
                if os.bw != t.bw { atr_not_ported("value ranges of different bit widths"); }
                vrs_and(t, os);
                good = vrs_is_valid(t);
            }
        }
        good
    };
    if !ok { s.assumed = s.known; } else if have_t { vrs_union_assumed(s, t.assumed); }
    return vcr_clamp_and_indicate(i, s);
}
recursive fn vcr_callee_to_call_site(i: i32) -> bool {
    let cb = irp_anchor(aas[i].pos);
    let m = at_mark();
    if !atr_callees(i, cb) { at_release(m); return aa_pessimistic(i); }
    let cs = av_new();
    for j in m..at_stk.len { av_push(cs, at_stk[j]); }
    at_release(m);
    var changed = false;
    for k in av_len(cs) {
        let callee = av_geti(cs, k);
        let o = atr_get_aa(AAK_VALUE_CONSTANT_RANGE, irp_returned(callee), i, DEP_REQUIRED);
        if o < 0 { return aa_pessimistic(i); }
        if vcr_clamp_and_indicate(i, vrs_of(o)) { changed = true; }
        if aa_is_fix(i) {
            if aa_is_valid(i) { return changed; }
            return aa_pessimistic(i);
        }
    }
    return changed;
}
