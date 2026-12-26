// msan: port of llvm/lib/Transforms/Instrumentation/MemorySanitizer.cpp, the x86 SIMD intrinsic handlers of
// MemorySanitizerVisitor (handleStmxcsr / handleLdmxcsr, the SSE / AVX-512 conversions, vector shifts, packs,
// blendv, dpp, sad, dot products, compares, pclmul, sd/ss, vtest, pairwise / horizontal ops, the AVX masked
// loads and stores, vpermilvar / vpermi2var, AVX-512 down conversions, generic masked FP, the scalar halfword
// ops and gf2p8affine). The dispatch is msan_switch.goose (generated from maybeHandleX86SIMDIntrinsic).
import std;
import ir;
import irutil;
import calls;
import instinfo;
import gen_iids;
import datalayout;
import constfold;
import sroa;
import autoupgrade;
import apint;
import msan;
import msan_core;
import msan_visit;
import msan_intr;

let MSN_LANES_BOTH: i64 = 0;
let MSN_LANES_EVEN: i64 = 1;
let MSN_LANES_ODD: i64 = 2;

fn msn_c32(k: i64) -> i32 { c_int(T_I32, k) }
fn msn_vec_ty(n: i64, e: i32) -> i32 { ty_vector(e, n, false) }

fn msn_h_stmxcsr(i: i32) {
    msn_at(i);
    let addr = op(i, 0);
    let sp, opp = msn_shadow_origin_ptr(addr, T_I32, 1, true);
    msn_store(msn_clean_shadow(T_I32), sp, msn_abi_align(T_I32));
    if msn_cl_check_access_address { msn_insert_check_shadow_of(addr, i); }
}
fn msn_h_ldmxcsr(i: i32) {
    if !msn_insert_checks { return; }
    msn_at(i);
    let addr = op(i, 0);
    let sp, opp = msn_shadow_origin_ptr(addr, T_I32, 1, false);
    if msn_cl_check_access_address { msn_insert_check_shadow_of(addr, i); }
    let s = msn_load(T_I32, sp, 1, "_ldmxcsr");
    let o = if msn_track != 0 { msn_load(T_I32, opp, msn_abi_align(T_I32), "") } else { msn_clean_origin() };
    msn_insert_check_shadow(s, o, i);
}

// maybeShrinkVectorShadowType / maybeExtendVectorShadowWithZeros
fn msn_maybe_shrink_vector_shadow_type(src: i32, i: i32) -> i32 {
    var st = msn_shadow_ty_v(i);
    if types[st].cnt == types[vals[src].ty as i32].cnt * 2 { st = msn_vec_ty(types[st].cnt / 2, types[st].a); }
    return st;
}
fn msn_maybe_extend_vector_shadow_with_zeros(shadow: i32, i: i32) -> i32 {
    msn_at(i);
    let full = msn_clean_shadow_v(i);
    let sn = types[vals[shadow].ty as i32].cnt;
    let fnn = types[vals[full].ty as i32].cnt;
    if sn == fnn { return shadow; }
    var mask: i32[>..<] = [];
    for k in fnn { mask.push(k as i32); }
    return msn_shuffle(shadow, msn_clean_shadow_v(shadow), mask, "");
}

// handleSSEVectorConvertIntrinsicByProp(I, HasRoundingMode)
fn msn_h_sse_vector_convert_intrinsic_by_prop(i: i32, has_rounding_mode: bool) {
    let src = op(i, 0);
    let st = msn_maybe_shrink_vector_shadow_type(src, i);
    msn_at(i);
    let s0 = msn_shadow_op(i, 0);
    let s = msn_sext(msn_icmp_ne(s0, msn_clean_shadow_v(s0)), st);
    msn_set_shadow(i, msn_maybe_extend_vector_shadow_with_zeros(s, i));
    msn_set_origin_for_nary_op(i);
}

// handleSSEVectorConvertIntrinsic(I, NumUsedElements, HasRoundingMode)
fn msn_h_sse_vector_convert_intrinsic(i: i32, num_used: i64) { msn_h_sse_vector_convert_intrinsic(i, num_used, false); }
fn msn_h_sse_vector_convert_intrinsic(i: i32, num_used: i64, has_rounding_mode: bool) {
    msn_at(i);
    var copy_op: i32 = -1;
    var conv_op: i32 = -1;
    let na = msn_nargs(i) - (if has_rounding_mode { 1 } else { 0 });
    if na == 2 { copy_op = op(i, 0); conv_op = op(i, 1); }
    else if na == 1 { conv_op = op(i, 0); }
    else { fatal("internal: msan: cvt intrinsic with unsupported number of arguments"); }
    let cs = msn_get_shadow(conv_op);
    var agg: i32 = -1;
    if ty_is_vector(vals[conv_op].ty) {
        agg = msn_extractelement(cs, msn_c32(0), "");
        for k in 1..num_used { agg = msn_or(agg, msn_extractelement(cs, msn_c32(k), "")); }
    } else {
        agg = cs;
    }
    msn_insert_check_shadow(agg, msn_get_origin(conv_op), i);
    if copy_op >= 0 {
        var rs = msn_get_shadow(copy_op);
        let et = types[vals[rs].ty as i32].a;
        for k in num_used { rs = msn_insertelement(rs, c_null(et), msn_c32(k), ""); }
        msn_set_shadow(i, rs);
        msn_set_origin(i, msn_get_origin(copy_op));
    } else {
        msn_set_clean(i);
    }
}

// Lower64ShadowExtend / LowerElementShadowExtend / VariableShadowExtend
fn msn_lower64_shadow_extend(s0: i32, t: i32) -> i32 {
    var s = s0;
    if ty_is_vector(vals[s].ty) { s = msn_shadow_cast(s, T_I64, true); }
    let s2 = msn_icmp_ne(s, msn_clean_shadow_v(s));
    return msn_shadow_cast(s2, t, true);
}
fn msn_lower_element_shadow_extend(s: i32, t: i32) -> i32 {
    let s1 = msn_extract_at(s, 0);
    let s2 = msn_icmp_ne(s1, msn_clean_shadow_v(s1));
    return msn_shadow_cast(s2, t, true);
}
fn msn_variable_shadow_extend(s: i32) -> i32 {
    let s2 = msn_icmp_ne(s, msn_clean_shadow_v(s));
    return msn_sext(s2, vals[s].ty);
}
// handleVectorShiftIntrinsic(I, Variable)
fn msn_h_vector_shift_intrinsic(i: i32, variable: bool) {
    msn_at(i);
    let s1 = msn_shadow_op(i, 0);
    let s2 = msn_shadow_op(i, 1);
    let s2c = if variable { msn_variable_shadow_extend(s2) } else { msn_lower64_shadow_extend(s2, msn_shadow_ty_v(i)) };
    let v1 = op(i, 0);
    let v2 = op(i, 1);
    var sh = msn_call_same(i, [msn_bitcast(s1, vals[v1].ty), v2]);
    sh = msn_bitcast(sh, msn_shadow_ty_v(i));
    msn_set_shadow(i, msn_or(sh, s2c));
    msn_set_origin_for_nary_op(i);
}
// getMMXVectorTy(EltSizeInBits, X86_MMXSizeInBits = 64)
fn msn_mmx_vector_ty(elt_bits: i64, mmx_bits: i64) -> i32 { msn_vec_ty(mmx_bits / elt_bits, ty_int(elt_bits)) }

// getSignedPackIntrinsic(id)
fn msn_signed_pack_intrinsic(id: i64) -> i64 {
    if id == IID_x86_sse2_packsswb_128 || id == IID_x86_sse2_packuswb_128 { return IID_x86_sse2_packsswb_128; }
    if id == IID_x86_sse2_packssdw_128 || id == IID_x86_sse41_packusdw { return IID_x86_sse2_packssdw_128; }
    if id == IID_x86_avx2_packsswb || id == IID_x86_avx2_packuswb { return IID_x86_avx2_packsswb; }
    if id == IID_x86_avx2_packssdw || id == IID_x86_avx2_packusdw { return IID_x86_avx2_packssdw; }
    if id == IID_x86_mmx_packsswb || id == IID_x86_mmx_packuswb { return IID_x86_mmx_packsswb; }
    if id == IID_x86_mmx_packssdw { return IID_x86_mmx_packssdw; }
    if id == IID_x86_avx512_packssdw_512 || id == IID_x86_avx512_packusdw_512 { return IID_x86_avx512_packssdw_512; }
    if id == IID_x86_avx512_packsswb_512 || id == IID_x86_avx512_packuswb_512 { return IID_x86_avx512_packsswb_512; }
    fatal("internal: msan: unexpected pack intrinsic");
    return 0;
}
// handleVectorPackIntrinsic(I, MMXEltSizeInBits)
fn msn_h_vector_pack_intrinsic(i: i32) { msn_h_vector_pack_intrinsic(i, 0); }
fn msn_h_vector_pack_intrinsic(i: i32, mmx_elt_bits: i64) {
    msn_at(i);
    var s1 = msn_shadow_op(i, 0);
    var s2 = msn_shadow_op(i, 1);
    let t = if mmx_elt_bits > 0 { msn_mmx_vector_ty(mmx_elt_bits, 64) } else { vals[s1].ty };
    if mmx_elt_bits > 0 { s1 = msn_bitcast(s1, t); s2 = msn_bitcast(s2, t); }
    var s1e = msn_sext(msn_icmp_ne(s1, c_null(t)), t);
    var s2e = msn_sext(msn_icmp_ne(s2, c_null(t)), t);
    if mmx_elt_bits > 0 {
        s1e = msn_bitcast(s1e, msn_mmx_vector_ty(64, 64));
        s2e = msn_bitcast(s2e, msn_mmx_vector_ty(64, 64));
    }
    let pk = msn_signed_pack_intrinsic(call_iid(i) as i64);
    let none: i32[0] = [];
    let f = au_get_declaration(pk, none[..]);
    var s = san_call(f, globs[glob_of(f)].vty, [s1e, s2e]);
    set_name(s, "_msprop_vector_pack");
    if mmx_elt_bits > 0 { s = msn_bitcast(s, msn_shadow_ty_v(i)); }
    msn_set_shadow(i, s);
    msn_set_origin_for_nary_op(i);
}

// createDppMask / findDppPoisonedOutput / handleDppIntrinsic
fn msn_dpp_mask(width: i64, mask0: u64) -> i32 {
    var els: i32[>..<] = [];
    var mask = mask0;
    for k in width { els.push(c_int(T_I1, (mask & 1) as i64)); mask = mask >> 1; }
    return c_aggregate(msn_vec_ty(width, T_I1), els);
}
fn msn_find_dpp_poisoned_output(s0: i32, src_mask: u64, dst_mask: u64) -> i32 {
    let width = types[vals[s0].ty as i32].cnt;
    let s = msn_select(msn_dpp_mask(width, src_mask), s0, c_null(vals[s0].ty), "");
    let se = msn_or_reduce(s);
    let is_clean = msn_icmp(MSN_EQ, se, c_null(vals[se].ty), "_msdpp");
    let dm = msn_dpp_mask(width, dst_mask);
    return msn_select(is_clean, c_null(vals[dm].ty), dm, "");
}
fn msn_h_dpp_intrinsic(i: i32) {
    msn_at(i);
    var s = msn_or(msn_shadow_op(i, 0), msn_shadow_op(i, 1));
    let width = types[vals[s].ty as i32].cnt;
    let mask = cint_lo(op(i, 2));
    let src_mask = mask >> 4;
    let dst_mask = mask & 0xf;
    var si1 = msn_find_dpp_poisoned_output(s, src_mask, dst_mask);
    if width == 8 { si1 = msn_or(si1, msn_find_dpp_poisoned_output(s, src_mask << 4, dst_mask << 4)); }
    s = msn_cast(OP_SEXT, si1, vals[s].ty, "_msdpp");
    msn_set_shadow(i, s);
    msn_set_origin_for_nary_op(i);
}

// convertBlendvToSelectMask / handleBlendvIntrinsic
fn msn_blendv_to_select_mask(c0: i32) -> i32 {
    var c = msn_app_to_shadow_cast(c0);
    let ct = vals[c].ty;
    let el = ty_scalar_bits(ct);
    c = irb_binop(OP_ASHR, c, c_splat(ct, c_int(types[ct].a, el - 1)), "", false);
    return msn_trunc(c, msn_vec_ty(types[ct].cnt, T_I1));
}
fn msn_h_blendv_intrinsic(i: i32) {
    var c = op(i, 2);
    let t = op(i, 1);
    let f = op(i, 0);
    var sc = msn_shadow_op(i, 2);
    let oc = if msn_track != 0 { msn_get_origin(c) } else { -1 };
    msn_at(i);
    c = msn_blendv_to_select_mask(c);
    sc = msn_blendv_to_select_mask(sc);
    msn_set_shadow(c, sc);
    msn_set_origin(c, oc);
    msn_handle_select_like(i, c, t, f);
}

// handleVectorSadIntrinsic(I, IsMMX)
fn msn_h_vector_sad_intrinsic(i: i32) { msn_h_vector_sad_intrinsic(i, false); }
fn msn_h_vector_sad_intrinsic(i: i32, is_mmx: bool) {
    let rt = if is_mmx { T_I64 } else { vals[i].ty };
    let sbits = ty_scalar_bits(rt);
    let zero_bits = sbits - 16;
    msn_at(i);
    var s = msn_or(msn_shadow_op(i, 0), msn_shadow_op(i, 1));
    s = msn_bitcast(s, rt);
    s = msn_sext(msn_icmp_ne(s, c_null(rt)), rt);
    let zc = c_int(ty_scalar(rt), zero_bits);
    s = irb_binop(OP_LSHR, s, if ty_is_vector(rt) { c_splat(rt, zc) } else { zc }, "", false);
    s = msn_bitcast(s, msn_shadow_ty_v(i));
    msn_set_shadow(i, s);
    msn_set_origin_for_nary_op(i);
}

// getPclmulMask(Width, OddElements)
fn msn_pclmul_mask(width: i64, odd: bool, out: i32[>..<]&) {
    var x: i64 = if odd { 1 } else { 0 };
    while x < width { out.push(x as i32); out.push(x as i32); x += 2; }
}

// handleVectorDotProductIntrinsic(I, ReductionFactor, ZeroPurifies, EltSizeInBits, Lanes)
fn msn_h_vector_dot_product_intrinsic(i: i32, reduction: i64, zero_purifies: bool, elt_bits: i64, lanes: i64) {
    msn_at(i);
    let rt = vals[i].ty;
    var va: i32 = -1;
    var vb: i32 = -1;
    var sa: i32 = -1;
    var sb: i32 = -1;
    let na = msn_nargs(i);
    if na == 2 {
        va = op(i, 0); vb = op(i, 1); sa = msn_shadow_op(i, 0); sb = msn_shadow_op(i, 1);
    } else {
        va = op(i, 1); vb = op(i, 2); sa = msn_shadow_op(i, 1); sb = msn_shadow_op(i, 2);
        if lanes == MSN_LANES_EVEN || lanes == MSN_LANES_ODD {
            let w = types[vals[sa].ty as i32].cnt;
            var m: i32[>..<] = [];
            msn_pclmul_mask(w, lanes == MSN_LANES_ODD, m);
            sa = msn_shuffle(sa, -1, m, "");
            sb = msn_shuffle(sb, -1, m, "");
        }
    }
    var param_ty: i32 = vals[va].ty as i32;
    var implicit_rt = msn_shadow_ty(rt);
    if elt_bits > 0 {
        let pbits = dl_size_bits(param_ty);
        implicit_rt = msn_mmx_vector_ty(elt_bits * reduction, pbits);
        param_ty = msn_mmx_vector_ty(elt_bits, pbits);
        va = msn_bitcast(va, param_ty);
        vb = msn_bitcast(vb, param_ty);
        sa = msn_bitcast(sa, msn_shadow_ty(param_ty));
        sb = msn_bitcast(sb, msn_shadow_ty(param_ty));
    }
    let sa_nz = msn_icmp_ne(sa, c_null(vals[sa].ty));
    let sb_nz = msn_icmp_ne(sb, c_null(vals[sb].ty));
    var and_: i32 = -1;
    if zero_purifies {
        var vai = va;
        var vbi = vb;
        if types[vals[va].ty as i32].kind != TK_INT { vai = msn_app_to_shadow_cast(va); vbi = msn_app_to_shadow_cast(vb); }
        let va_nz = msn_icmp_ne(vai, c_null(vals[vai].ty));
        let vb_nz = msn_icmp_ne(vbi, c_null(vals[vbi].ty));
        and_ = msn_handle_bitwise_and(va_nz, vb_nz, sa_nz, sb_nz);
    } else {
        and_ = msn_or(sa_nz, sb_nz);
    }
    and_ = msn_sext(and_, vals[sa].ty);
    let horizontal = msn_bitcast(and_, implicit_rt);
    var out = msn_sext(msn_icmp_ne(horizontal, c_null(vals[horizontal].ty)), implicit_rt);
    if elt_bits > 0 { out = msn_shadow_cast(out, msn_shadow_ty_v(i), false); }
    if na == 3 { out = msn_or(out, msn_shadow_op(i, 0)); }
    msn_set_shadow(i, out);
    msn_set_origin_for_nary_op(i);
}

// handleVectorComparePackedIntrinsic / handleVectorCompareScalarIntrinsic
fn msn_h_vector_compare_packed_intrinsic(i: i32, predicate_as_operand: bool) {
    msn_at(i);
    let rt = msn_shadow_ty_v(i);
    let s0 = msn_or(msn_shadow_op(i, 0), msn_shadow_op(i, 1));
    msn_set_shadow(i, msn_sext(msn_icmp_ne(s0, c_null(rt)), rt));
    msn_set_origin_for_nary_op(i);
}
fn msn_h_vector_compare_scalar_intrinsic(i: i32) {
    msn_at(i);
    let s0 = msn_or(msn_shadow_op(i, 0), msn_shadow_op(i, 1));
    msn_set_shadow(i, msn_lower_element_shadow_extend(s0, msn_shadow_ty_v(i)));
    msn_set_origin_for_nary_op(i);
}

// handlePclmulIntrinsic
fn msn_h_pclmul_intrinsic(i: i32) {
    msn_at(i);
    let width = types[vals[op(i, 0)].ty as i32].cnt;
    let imm = cint_lo(op(i, 2));
    var m0: i32[>..<] = [];
    msn_pclmul_mask(width, (imm & 0x01) != 0, m0);
    var m1: i32[>..<] = [];
    msn_pclmul_mask(width, (imm & 0x10) != 0, m1);
    let s0 = msn_shuffle(msn_shadow_op(i, 0), -1, m0, "");
    let s1 = msn_shuffle(msn_shadow_op(i, 1), -1, m1, "");
    var soc = msn_comb(true);
    msn_comb_add_so(soc, s0, msn_origin_op(i, 0));
    msn_comb_add_so(soc, s1, msn_origin_op(i, 1));
    msn_comb_done(soc, i);
}

// handleUnarySdSsIntrinsic / handleBinarySdSsIntrinsic: mask {Width, 1, ..., Width-1}
fn msn_sd_ss_mask(width: i64, out: i32[>..<]&) {
    out.push(width as i32);
    for k in 1..width { out.push(k as i32); }
}
fn msn_h_unary_sd_ss_intrinsic(i: i32) {
    msn_at(i);
    let width = types[vals[op(i, 0)].ty as i32].cnt;
    var m: i32[>..<] = [];
    msn_sd_ss_mask(width, m);
    msn_set_shadow(i, msn_shuffle(msn_shadow_op(i, 0), msn_shadow_op(i, 1), m, ""));
    msn_set_origin_for_nary_op(i);
}
fn msn_h_binary_sd_ss_intrinsic(i: i32) {
    msn_at(i);
    let width = types[vals[op(i, 0)].ty as i32].cnt;
    let first = msn_shadow_op(i, 0);
    let second = msn_shadow_op(i, 1);
    let ors = msn_or(first, second);
    var m: i32[>..<] = [];
    msn_sd_ss_mask(width, m);
    msn_set_shadow(i, msn_shuffle(first, ors, m, ""));
    msn_set_origin_for_nary_op(i);
}
// handleVtestIntrinsic
fn msn_h_vtest_intrinsic(i: i32) {
    msn_at(i);
    let o = msn_or(msn_shadow_op(i, 0), msn_shadow_op(i, 1));
    let nz = msn_icmp_ne(o, c_null(vals[o].ty));
    let scalar = msn_shadow_to_scalar(nz);
    msn_set_shadow(i, msn_zext(scalar, msn_shadow_ty_v(i)));
    msn_set_origin_for_nary_op(i);
}
// handleRoundPdPsIntrinsic
fn msn_h_round_pd_ps_intrinsic(i: i32) {
    msn_at(i);
    var sc = msn_comb(true);
    msn_comb_add(sc, op(i, 0));
    msn_comb_done(sc, i);
}

// horizontalReduce(I, ReductionFactor, Shards, VectorA, VectorB)
fn msn_horizontal_reduce(i: i32, reduction: i64, shards: i64, va: i32, vb: i32) -> i32 {
    let n = types[vals[va].ty as i32].cnt;
    var or_: i32 = -1;
    msn_at(i);
    for r in reduction {
        var mask: i32[>..<] = [];
        for j in shards {
            let off = n / shards * j;
            var x: i64 = 0;
            while x < n / shards { mask.push((off + x + r) as i32); x += reduction; }
            if vb >= 0 {
                x = 0;
                while x < n / shards { mask.push((n + off + x + r) as i32); x += reduction; }
            }
        }
        let masked = msn_shuffle(va, vb, mask, "");
        or_ = if or_ >= 0 { msn_or(or_, masked) } else { masked };
    }
    return or_;
}
// handlePairwiseShadowOrIntrinsic(I, Shards, ReinterpretElemWidth)
fn msn_h_pairwise_shadow_or_intrinsic(i: i32, shards: i64) { msn_h_pairwise_shadow_or_intrinsic(i, shards, 0); }
fn msn_h_pairwise_shadow_or_intrinsic(i: i32, shards: i64, rew: i64) {
    msn_at(i);
    var first = msn_shadow_op(i, 0);
    var second: i32 = -1;
    if rew > 0 {
        let pbits = dl_size_bits(vals[op(i, 0)].ty);
        let rt = msn_vec_ty(pbits / rew, ty_int(rew));
        first = msn_bitcast(first, rt);
        if msn_nargs(i) == 2 { second = msn_bitcast(msn_shadow_op(i, 1), rt); }
    } else if msn_nargs(i) == 2 {
        second = msn_shadow_op(i, 1);
    }
    var ors = msn_horizontal_reduce(i, 2, shards, first, second);
    ors = msn_shadow_cast(ors, msn_shadow_ty_v(i), false);
    msn_set_shadow(i, ors);
    msn_set_origin_for_nary_op(i);
}

// handleAVXMaskedStore / handleAVXMaskedLoad
fn msn_h_avx_masked_store(i: i32) {
    msn_at(i);
    let dst = op(i, 0);
    let mask = op(i, 1);
    let src = op(i, 2);
    let ss = msn_get_shadow(src);
    if msn_cl_check_access_address { msn_insert_check_shadow_of(dst, i); msn_insert_check_shadow_of(mask, i); }
    let dsp, dop = msn_shadow_origin_ptr(dst, vals[ss].ty, 1, true);
    let ci = msn_call_same(i, [dsp, mask, msn_bitcast(ss, vals[src].ty)]);
    msn_set_shadow(i, ci);
    if msn_track == 0 { return; }
    let sz, sc = msn_store_size(vals[ss].ty);
    msn_paint_origin(msn_get_origin(src), dop, sz, sc, MSN_MIN_ORIGIN_ALIGN);
}
fn msn_h_avx_masked_load(i: i32) {
    msn_at(i);
    let src = op(i, 0);
    let mask = op(i, 1);
    if msn_cl_check_access_address { msn_insert_check_shadow_of(mask, i); }
    let sst = msn_shadow_ty_v(src);
    let ssp, sop = msn_shadow_origin_ptr(src, sst, 1, false);
    let ci = msn_call_same(i, [ssp, mask]);
    msn_set_shadow(i, msn_bitcast(ci, msn_shadow_ty_v(i)));
    if msn_track == 0 { return; }
    msn_set_origin(i, msn_load(T_I32, sop, msn_abi_align(T_I32), ""));
}

// maskedCheckAVXIndexShadow(IRB, Idx, I)
fn msn_masked_check_avx_index_shadow(idx: i32, i: i32) {
    let n = types[vals[idx].ty as i32].cnt;
    if is_constant(idx) { return; }
    let is_ = msn_get_shadow(idx);
    var lg: i64 = 0;
    while ((1 as i64) << (lg as u64)) < n { lg++; }
    let t = msn_trunc(is_, msn_vec_ty(n, ty_int(lg)));
    msn_insert_check_shadow(t, msn_get_origin(idx), i);
}
fn msn_h_avx_vpermilvar(i: i32) {
    msn_at(i);
    var s = msn_shadow_op(i, 0);
    msn_masked_check_avx_index_shadow(op(i, 1), i);
    s = msn_bitcast(s, vals[op(i, 0)].ty);
    let ci = msn_call_same(i, [s, op(i, 1)]);
    msn_set_shadow(i, msn_bitcast(ci, msn_shadow_ty_v(i)));
    msn_set_origin_for_nary_op(i);
}
fn msn_h_avx_vpermi2var(i: i32) {
    msn_at(i);
    var as_ = msn_shadow_op(i, 0);
    let idx = op(i, 1);
    var bs = msn_shadow_op(i, 2);
    msn_masked_check_avx_index_shadow(idx, i);
    as_ = msn_bitcast(as_, vals[op(i, 0)].ty);
    bs = msn_bitcast(bs, vals[op(i, 2)].ty);
    let ci = msn_call_same(i, [as_, idx, bs]);
    msn_set_shadow(i, msn_bitcast(ci, msn_shadow_ty_v(i)));
    msn_set_origin_for_nary_op(i);
}

// handleAVX512VectorConvertFPToInt(I, LastMask)
fn msn_h_avx512_vector_convert_fp_to_int(i: i32, last_mask: bool) {
    msn_at(i);
    let a = op(i, 0);
    var wt: i32 = -1;
    var mask: i32 = -1;
    var rm: i32 = -1;
    if last_mask { wt = op(i, 2); mask = op(i, 3); rm = op(i, 1); }
    else { wt = op(i, 1); mask = op(i, 2); rm = op(i, 3); }
    let an = types[vals[a].ty as i32].cnt;
    let mn = ty_bits(vals[mask].ty);
    msn_insert_check_shadow_of(mask, i);
    msn_insert_check_shadow_of(rm, i);
    var ash = msn_get_shadow(a);
    ash = msn_maybe_extend_vector_shadow_with_zeros(ash, i);
    if an * 2 == mn {
        mask = msn_cast(OP_TRUNC, mask, ty_int(an), "_ms_mask_trunc");
        mask = msn_cast(OP_ZEXT, mask, ty_int(mn), "_ms_mask_zext");
    }
    mask = msn_bitcast_named(mask, msn_vec_ty(mn, T_I1), "_ms_mask_bitcast");
    ash = msn_cast(OP_SEXT, msn_icmp_ne(ash, msn_clean_shadow(vals[ash].ty)), msn_shadow_ty_v(i), "_ms_a_shadow");
    let wts = msn_get_shadow(wt);
    msn_set_shadow(i, msn_select(mask, ash, wts, "_ms_writethru_select"));
    msn_set_origin_for_nary_op(i);
}

// handleAVX512VectorDownConvert
fn msn_h_avx512_vector_down_convert(i: i32) {
    msn_at(i);
    let a = op(i, 0);
    let wt = op(i, 1);
    var mask = op(i, 2);
    let an = types[vals[a].ty as i32].cnt;
    let on = types[vals[wt].ty as i32].cnt;
    msn_insert_check_shadow_of(mask, i);
    if ty_bits(vals[mask].ty) == 8 && on < 8 { mask = msn_trunc(mask, ty_int(on)); }
    if an != on {
        mask = msn_not(mask);
        mask = msn_cast(OP_ZEXT, mask, ty_int(on), "_ms_widen_mask");
        mask = msn_not(mask);
    }
    mask = msn_bitcast(mask, msn_vec_ty(on, T_I1));
    var ash = msn_get_shadow(a);
    let st = msn_maybe_shrink_vector_shadow_type(a, i);
    msn_at(i);
    ash = msn_cast(OP_TRUNC, ash, st, "_ms_trunc_shadow");
    ash = msn_maybe_extend_vector_shadow_with_zeros(ash, i);
    let wts = msn_get_shadow(wt);
    msn_set_shadow(i, msn_select(mask, ash, wts, ""));
    msn_set_origin_for_nary_op(i);
}

// handleAVX512VectorGenericMaskedFP(I, DataIndices, WriteThruIndex, MaskIndex)
fn msn_h_avx512_vector_generic_masked_fp(i: i32, data: const i64[:], wt_index: i64, mask_index: i64) {
    msn_at(i);
    let na = msn_nargs(i);
    let wt = op(i, wt_index);
    let on = types[vals[wt].ty as i32].cnt;
    var mask = op(i, mask_index);
    for k in na {
        var is_data = false;
        for d in data { if d == k { is_data = true; } }
        if !is_data && k != wt_index { msn_insert_check_shadow_of(op(i, k), i); }
    }
    if ty_bits(vals[mask].ty) == 8 && on < 8 { mask = msn_trunc(mask, ty_int(on)); }
    mask = msn_bitcast(mask, msn_vec_ty(on, T_I1));
    var ds: i32 = -1;
    for d in data {
        let s = msn_get_shadow(op(i, d));
        ds = if ds >= 0 { msn_or(ds, s) } else { s };
    }
    ds = msn_sext(msn_icmp_ne(ds, msn_clean_shadow_v(ds)), vals[ds].ty);
    let wts = msn_get_shadow(wt);
    msn_set_shadow(i, msn_select(mask, ds, wts, ""));
    msn_set_origin_for_nary_op(i);
}

// extractLowerShadow / visitGenericScalarHalfwordInst
fn msn_extract_lower_shadow(v: i32) -> i32 { msn_extractelement(msn_get_shadow(v), msn_c32(0), "") }
fn msn_h_generic_scalar_halfword(i: i32) {
    msn_at(i);
    let a = op(i, 0);
    let b = op(i, 1);
    let wt = op(i, 2);
    var mask = op(i, 3);
    let rm = op(i, 4);
    msn_insert_check_shadow_of(mask, i);
    msn_insert_check_shadow_of(rm, i);
    let n = types[vals[a].ty as i32].cnt;
    let al = msn_extract_lower_shadow(a);
    let bl = msn_extract_lower_shadow(b);
    let abl = msn_or(al, bl);
    let wtl = msn_extract_lower_shadow(wt);
    mask = msn_bitcast(mask, msn_vec_ty(n, T_I1));
    let ml = msn_extractelement(mask, msn_c32(0), "");
    let ash = msn_get_shadow(a);
    let dl_ = msn_select(ml, abl, wtl, "");
    msn_set_shadow(i, msn_insertelement(ash, dl_, msn_c32(0), "_msprop"));
    msn_set_origin_for_nary_op(i);
}

// handleAVXGF2P8Affine
fn msn_h_avx_gf2p8_affine(i: i32) {
    msn_at(i);
    let a = op(i, 0);
    let x = op(i, 1);
    let bv = op(i, 2);
    let ash = msn_get_shadow(a);
    let xsh = msn_get_shadow(x);
    let bz = msn_clean_shadow_v(bv);
    let axs = msn_call_same(i, [xsh, ash, bz]);
    let ax = msn_call_same(i, [x, ash, bz]);
    let xa = msn_call_same(i, [xsh, a, bz]);
    let n = types[vals[i].ty as i32].cnt;
    let bsh = msn_get_shadow(bv);
    var bb = msn_clean_shadow_v(ash);
    for k in n { bb = msn_insert_at(bb, bsh, k); }
    msn_set_shadow(i, msn_or(msn_or(msn_or(axs, ax), xa), bb));
    msn_set_origin_for_nary_op(i);
}
