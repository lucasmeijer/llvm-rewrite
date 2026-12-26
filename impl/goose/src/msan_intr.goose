// msan: port of llvm/lib/Transforms/Instrumentation/MemorySanitizer.cpp, the target-independent intrinsic
// handlers of MemorySanitizerVisitor: visitIntrinsicInst, maybeHandleUnknownIntrinsic(Unlogged),
// handleVectorStoreIntrinsic / handleVectorLoadIntrinsic, maybeHandleSimpleNomemIntrinsic, handleInvariantGroup,
// handleLifetimeStart, handleBswap, handleCountLeadingTrailingZeros, handleFunnelShift,
// handleGenericBitManipulation, handleArithmeticWithOverflow, handleAbsIntrinsic, handleIsFpClass,
// handleIntrinsicByApplyingToShadow, the vector reductions and the masked load / store / gather / scatter /
// expandload / compressstore handlers. The dispatch is msan_switch.goose (generated), the x86 handlers
// msan_x86.goose; maybeHandleArmSIMDIntrinsic is not ported (fails loudly).
import std;
import ir;
import irutil;
import calls;
import instinfo;
import gen_attrs;
import gen_iids;
import datalayout;
import constfold;
import sroa;
import autoupgrade;
import apint;
import msan;
import msan_core;
import msan_visit;
import msan_switch;
import msan_x86;

// visitIntrinsicInst(I)
fn msn_visit_intrinsic(i: i32) {
    if msn_maybe_handle_cross_platform(i) { return; }
    if msn_maybe_handle_x86_simd(i) { return; }
    let nm = val_name(called_function(i));
    if starts_with(nm, "llvm.aarch64.") || starts_with(nm, "llvm.arm.") { msn_fail(str("the ARM SIMD intrinsic ", nm)); }
    if msn_maybe_handle_unknown(i) { return; }
    msn_visit_instruction(i);
}

fn msn_nargs(i: i32) -> i64 { cb_nargs(i) }

// maybeHandleUnknownIntrinsicUnlogged(I)
fn msn_maybe_handle_unknown(i: i32) -> bool {
    let n = msn_nargs(i);
    if n == 0 { return false; }
    let rt = vals[i].ty;
    if n == 2 && types[vals[op(i, 0)].ty as i32].kind == TK_PTR && ty_is_vector(vals[op(i, 1)].ty) && rt == T_VOID && !call_only_reads_memory(i) {
        msn_handle_vector_store_intrinsic(i);
        return true;
    }
    if n == 1 && types[vals[op(i, 0)].ty as i32].kind == TK_PTR && ty_is_vector(rt) && call_only_reads_memory(i) {
        msn_handle_vector_load_intrinsic(i);
        return true;
    }
    if call_does_not_access_memory(i) && msn_maybe_handle_simple_nomem(i, 0) { return true; }
    return false;
}

// handleVectorStoreIntrinsic / handleVectorLoadIntrinsic
fn msn_handle_vector_store_intrinsic(i: i32) {
    msn_at(i);
    let addr = op(i, 0);
    let shadow = msn_shadow_op(i, 1);
    let sp, opp = msn_shadow_origin_ptr(addr, vals[shadow].ty, 1, true);
    msn_store(shadow, sp, 1);
    if msn_cl_check_access_address { msn_insert_check_shadow_of(addr, i); }
    if msn_track != 0 { let o = msn_origin_op(i, 1); msn_store(o, opp, msn_abi_align(vals[o].ty)); }
}
fn msn_handle_vector_load_intrinsic(i: i32) {
    msn_at(i);
    let addr = op(i, 0);
    let st = msn_shadow_ty_v(i);
    var opp: i32 = -1;
    if msn_propagate {
        let sp, op2 = msn_shadow_origin_ptr(addr, st, 1, false);
        opp = op2;
        msn_set_shadow(i, msn_load(st, sp, 1, "_msld"));
    } else {
        msn_set_shadow(i, msn_clean_shadow_v(i));
    }
    if msn_cl_check_access_address { msn_insert_check_shadow_of(addr, i); }
    if msn_track != 0 {
        if msn_propagate { msn_set_origin(i, msn_load(T_I32, opp, msn_abi_align(T_I32), "")); }
        else { msn_set_origin(i, msn_clean_origin()); }
    }
}

// maybeHandleSimpleNomemIntrinsic(I, trailingFlags)
fn msn_maybe_handle_simple_nomem(i: i32, trailing: i64) -> bool {
    let rt = vals[i].ty;
    let st = ty_scalar(rt);
    if !(ty_is_int(st) || ty_is_fp(st)) { return false; }
    let n = msn_nargs(i);
    for k in n - trailing { if vals[op(i, k)].ty != rt { return false; } }
    msn_at(i);
    var sc = msn_comb(true);
    for k in n { msn_comb_add(sc, op(i, k)); }
    msn_comb_done(sc, i);
    return true;
}

fn msn_h_shadow_or(i: i32) { msn_handle_shadow_or(i); }
fn msn_h_generic_vector_convert_intrinsic(i: i32, fixed_point: bool) { msn_handle_generic_vector_convert(i, fixed_point); }

fn msn_h_invariant_group(i: i32) {
    msn_set_shadow(i, msn_shadow_op(i, 0));
    msn_set_origin(i, msn_origin_op(i, 0));
}
fn msn_h_lifetime_start(i: i32) {
    if !msn_poison_stack { return; }
    let ai = op(i, 0);
    if is_inst(ai) && iop(ai) == OP_ALLOCA {
        msn_lifetime_ins.push(i);
        msn_lifetime_ai.push(ai);
    }
}
fn msn_h_bswap(i: i32) {
    msn_at(i);
    let x = op(i, 0);
    let sx = msn_get_shadow(x);
    msn_set_shadow(i, irb_intrinsic_call(IID_bswap as i64, [vals[x].ty as i32], [sx], []));
    msn_set_origin(i, msn_get_origin(x));
}
// handleCountLeadingTrailingZeros
fn msn_h_count_leading_trailing_zeros(i: i32) {
    msn_at(i);
    let src = op(i, 0);
    let ss = msn_get_shadow(src);
    let f = c_int(T_I1, 0);
    let id = call_iid(i) as i64;
    let conc = irb_intrinsic_call(id, [vals[i].ty as i32], [src, f], []);
    let shz = irb_intrinsic_call(id, [vals[i].ty as i32], [ss, f], []);
    let cmp = msn_icmp(MSN_UGE, conc, shz, "_mscz_cmp_zeros");
    let nz = msn_icmp(MSN_NE, ss, c_null(vals[ss].ty), "_mscz_shadow_not_null");
    var out = msn_binop(OP_AND, cmp, nz, "_mscz_main");
    if !is_null_value(op(i, 1)) {
        let bzp = msn_icmp(MSN_EQ, src, c_null(vals[src].ty), "_mscz_bzp");
        out = msn_binop(OP_OR, out, bzp, "_mscz_bs");
    }
    out = msn_cast(OP_SEXT, out, msn_shadow_ty_v(src), "_mscz_os");
    msn_set_shadow(i, out);
    msn_set_origin_for_nary_op(i);
}
// handleFunnelShift
fn msn_h_funnel_shift(i: i32) {
    msn_at(i);
    let s0 = msn_shadow_op(i, 0);
    let s1 = msn_shadow_op(i, 1);
    let s2 = msn_shadow_op(i, 2);
    let s2c = msn_sext(msn_icmp_ne(s2, msn_clean_shadow_v(s2)), vals[s2].ty);
    let sh = irb_intrinsic_call(call_iid(i) as i64, [vals[s2c].ty as i32], [s0, s1, op(i, 2)], []);
    msn_set_shadow(i, msn_or(sh, s2c));
    msn_set_origin_for_nary_op(i);
}
// a call of the same callee as I (IRB.CreateCall(I.getCalledFunction(), Args))
fn msn_call_same(i: i32, argsv: const i32[:]) -> i32 {
    let fty = insts[inst_of(i)].ty2;
    return san_call(called_function(i), fty, argsv);
}
// handleGenericBitManipulation
fn msn_h_generic_bit_manipulation(i: i32) {
    msn_at(i);
    let st = msn_shadow_ty_v(i);
    var smask = msn_shadow_op(i, 1);
    smask = msn_sext(msn_icmp_ne(smask, msn_clean_shadow(st)), st);
    let s = msn_call_same(i, [msn_shadow_op(i, 0), op(i, 1)]);
    msn_set_shadow(i, msn_or(smask, s));
    msn_set_origin_for_nary_op(i);
}
// handleArithmeticWithOverflow
fn msn_h_arithmetic_with_overflow(i: i32) {
    msn_at(i);
    let e0 = msn_or(msn_shadow_op(i, 0), msn_shadow_op(i, 1));
    let e1 = msn_icmp_ne(e0, msn_clean_shadow_v(e0));
    var s = c_poison(msn_shadow_ty_v(i));
    s = msn_insertvalue(s, e0, [0]);
    s = msn_insertvalue(s, e1, [1]);
    msn_set_shadow(i, s);
    msn_set_origin_for_nary_op(i);
}
// handleAbsIntrinsic
fn msn_h_abs_intrinsic(i: i32) {
    let src = op(i, 0);
    let flag = op(i, 1);
    msn_at(i);
    let ss = msn_get_shadow(src);
    let t = vals[src].ty;
    let mn = ap_to_cint(ty_scalar(t), ap_smin_val(ty_scalar_bits(t)));
    let minv = if ty_is_vector(t) { c_splat(t, mn) } else { mn };
    let is_min = msn_icmp(MSN_EQ, src, minv, "");
    let ps = msn_poisoned_shadow_v(src);
    let pim = msn_select(is_min, ps, ss, "");
    msn_set_shadow(i, msn_select(flag, pim, ss, ""));
    msn_set_origin(i, msn_origin_op(i, 0));
}
fn msn_h_is_fp_class(i: i32) {
    msn_at(i);
    let s = msn_shadow_op(i, 0);
    msn_set_shadow(i, msn_icmp_ne(s, msn_clean_shadow_v(s)));
    msn_set_origin(i, msn_origin_op(i, 0));
}

// IRB.CreateIntrinsic(RetTy, ID, Args) for I's own intrinsic or a non-overloaded one
fn msn_intrinsic_like(i: i32, id: i64, argsv: const i32[:]) -> i32 {
    if id == call_iid(i) as i64 { return msn_call_same(i, argsv); }
    let none: i32[0] = [];
    let f = au_get_declaration(id, none[..]);
    let fty = globs[glob_of(f)].vty;
    if ty_fn_nparams(fty) != argsv.len || ty_fn_ret(fty) != vals[i].ty { msn_fail("an overloaded shadow intrinsic"); }
    for a, k in argsv { if vals[a].ty != ty_fn_param(fty, k as i64) { msn_fail("a shadow intrinsic with mismatched argument types"); } }
    return san_call(f, fty, argsv);
}
// handleIntrinsicByApplyingToShadow(I, shadowIntrinsicID, trailingVerbatimArgs)
fn msn_h_intrinsic_by_applying_to_shadow(i: i32, sid: i64, trailing: i64) {
    msn_at(i);
    let n = msn_nargs(i);
    var argsv: i32[>..<] = [];
    for k in n - trailing { argsv.push(msn_bitcast(msn_shadow_op(i, k), vals[op(i, k)].ty)); }
    for k in (n - trailing)..n { argsv.push(op(i, k)); }
    var combined = msn_intrinsic_like(i, sid, argsv);
    for k in (n - trailing)..n {
        let s = msn_shadow_cast(msn_shadow_op(i, k), vals[combined].ty, false);
        combined = msn_binop(OP_OR, s, combined, "_msprop");
    }
    msn_set_shadow(i, msn_bitcast(combined, msn_shadow_ty_v(i)));
    msn_set_origin_for_nary_op(i);
}

// ---------------------------------------------------------------------------------------------
// Vector reductions

fn msn_h_vector_reduce_intrinsic(i: i32, allow_shadow_cast: bool) {
    msn_at(i);
    var s = msn_or_reduce(msn_shadow_op(i, 0));
    if allow_shadow_cast { s = msn_shadow_cast(s, msn_shadow_ty_v(i), false); }
    msn_set_shadow(i, s);
    msn_set_origin_for_nary_op(i);
}
fn msn_h_vector_reduce_with_starter_intrinsic(i: i32) {
    msn_at(i);
    let s0 = msn_shadow_op(i, 0);
    let s1 = msn_or_reduce(msn_shadow_op(i, 1));
    msn_set_shadow(i, msn_or(s0, s1));
    msn_set_origin_for_nary_op(i);
}
fn msn_h_vector_reduce_or_intrinsic(i: i32) {
    msn_at(i);
    let os = msn_shadow_op(i, 0);
    let unset = msn_not(op(i, 0));
    let uop = msn_or(unset, os);
    let mask = msn_and_reduce(uop);
    let ors = msn_or_reduce(os);
    msn_set_shadow(i, msn_and(mask, ors));
    msn_set_origin(i, msn_origin_op(i, 0));
}
fn msn_h_vector_reduce_and_intrinsic(i: i32) {
    msn_at(i);
    let os = msn_shadow_op(i, 0);
    let sop = msn_or(op(i, 0), os);
    let mask = msn_and_reduce(sop);
    let ors = msn_or_reduce(os);
    msn_set_shadow(i, msn_and(mask, ors));
    msn_set_origin(i, msn_origin_op(i, 0));
}

// ---------------------------------------------------------------------------------------------
// Masked memory intrinsics

// CallBase::getParamAlign(ArgNo): the call site attributes only
fn msn_param_align(i: i32, k: i64) -> i64 { aset_int_of(cb_param_set(i, k), AK_Alignment) as i64 }
// IRBuilder::CreateMasked*: the intrinsic with an align attribute on the pointer parameter k
fn msn_masked(id: i64, ov: const i32[:], argsv: const i32[:], ptr_k: i64, align: i64, name: const u8[:]) -> i32 {
    var ps: i32[>..<] = [];
    for k in ptr_k { ps.push(0); }
    ps.push(align_attr_set(align));
    let c = irb_intrinsic_call(id, ov, argsv, ps);
    if name.len > 0 && vals[c].ty != T_VOID { set_name(c, name); }
    return c;
}

fn msn_h_masked_expand_load(i: i32) {
    msn_at(i);
    let ptr = op(i, 0);
    let al = msn_param_align(i, 0);
    let mask = op(i, 1);
    let pass = op(i, 2);
    if msn_cl_check_access_address { msn_insert_check_shadow_of(ptr, i); msn_insert_check_shadow_of(mask, i); }
    if !msn_propagate { msn_set_clean(i); return; }
    let st = msn_shadow_ty_v(i);
    let sp, opp = msn_shadow_origin_ptr(ptr, types[st].a, al, false);
    let pshadow = msn_get_shadow(pass);
    let s = msn_masked(IID_masked_expandload as i64, [st, vals[sp].ty as i32], [sp, mask, pshadow], 0, al, "_msmaskedexpload");
    msn_set_shadow(i, s);
    msn_set_origin(i, msn_clean_origin());
}
fn msn_h_masked_compress_store(i: i32) {
    msn_at(i);
    let v = op(i, 0);
    let ptr = op(i, 1);
    let al = msn_param_align(i, 1);
    let mask = op(i, 2);
    if msn_cl_check_access_address { msn_insert_check_shadow_of(ptr, i); msn_insert_check_shadow_of(mask, i); }
    let s = msn_get_shadow(v);
    let est = msn_shadow_ty(types[vals[v].ty as i32].a);
    let sp, opp = msn_shadow_origin_ptr(ptr, est, al, true);
    msn_masked(IID_masked_compressstore as i64, [vals[s].ty as i32, vals[sp].ty as i32], [s, sp, mask], 1, al, "");
}
fn msn_h_masked_gather(i: i32) {
    msn_at(i);
    let ptrs = op(i, 0);
    let al = max(msn_param_align(i, 0), 1);
    let mask = op(i, 1);
    let pass = op(i, 2);
    let pst = msn_shadow_ty_v(ptrs);
    if msn_cl_check_access_address {
        msn_insert_check_shadow_of(mask, i);
        let mps = msn_select(mask, msn_get_shadow(ptrs), c_null(pst), "_msmaskedptrs");
        msn_insert_check_shadow(mps, msn_get_origin(ptrs), i);
    }
    if !msn_propagate { msn_set_clean(i); return; }
    let st = msn_shadow_ty_v(i);
    let sps, opp = msn_shadow_origin_ptr(ptrs, types[st].a, al, false);
    let pshadow = msn_get_shadow(pass);
    let s = msn_masked(IID_masked_gather as i64, [st, vals[sps].ty as i32], [sps, mask, pshadow], 0, al, "_msmaskedgather");
    msn_set_shadow(i, s);
    msn_set_origin(i, msn_clean_origin());
}
fn msn_h_masked_scatter(i: i32) {
    msn_at(i);
    let v = op(i, 0);
    let ptrs = op(i, 1);
    let al = max(msn_param_align(i, 1), 1);
    let mask = op(i, 2);
    let pst = msn_shadow_ty_v(ptrs);
    if msn_cl_check_access_address {
        msn_insert_check_shadow_of(mask, i);
        let mps = msn_select(mask, msn_get_shadow(ptrs), c_null(pst), "_msmaskedptrs");
        msn_insert_check_shadow(mps, msn_get_origin(ptrs), i);
    }
    let s = msn_get_shadow(v);
    let est = msn_shadow_ty(types[vals[v].ty as i32].a);
    let sps, opp = msn_shadow_origin_ptr(ptrs, est, al, true);
    msn_masked(IID_masked_scatter as i64, [vals[s].ty as i32, vals[sps].ty as i32], [s, sps, mask], 1, al, "");
}
fn msn_h_masked_store(i: i32) {
    msn_at(i);
    let v = op(i, 0);
    let ptr = op(i, 1);
    let al = max(msn_param_align(i, 1), 1);
    let mask = op(i, 2);
    let s = msn_get_shadow(v);
    if msn_cl_check_access_address { msn_insert_check_shadow_of(ptr, i); msn_insert_check_shadow_of(mask, i); }
    let sp, opp = msn_shadow_origin_ptr(ptr, vals[s].ty, al, true);
    msn_masked(IID_masked_store as i64, [vals[s].ty as i32, vals[sp].ty as i32], [s, sp, mask], 1, al, "");
    if msn_track == 0 { return; }
    let sz, sc = msn_store_size(vals[s].ty);
    msn_paint_origin(msn_get_origin(v), opp, sz, sc, max(al, MSN_MIN_ORIGIN_ALIGN));
}
fn msn_h_masked_load(i: i32) {
    msn_at(i);
    let ptr = op(i, 0);
    let al = max(msn_param_align(i, 0), 1);
    let mask = op(i, 1);
    let pass = op(i, 2);
    if msn_cl_check_access_address { msn_insert_check_shadow_of(ptr, i); msn_insert_check_shadow_of(mask, i); }
    if !msn_propagate { msn_set_clean(i); return; }
    let st = msn_shadow_ty_v(i);
    let sp, opp = msn_shadow_origin_ptr(ptr, st, al, false);
    let pshadow = msn_get_shadow(pass);
    let s = msn_masked(IID_masked_load as i64, [st, vals[sp].ty as i32], [sp, mask, pshadow], 0, al, "_msmaskedld");
    msn_set_shadow(i, s);
    if msn_track == 0 { return; }
    let neg = irb_binop(OP_SUB, c_null(vals[mask].ty), mask, "", false);
    let mpts = msn_and(msn_get_shadow(pass), msn_sext(neg, st));
    let nn = msn_to_bool(mpts, "_mscmp");
    let po = msn_load(T_I32, opp, msn_abi_align(T_I32), "");
    msn_set_origin(i, msn_select(nn, msn_get_origin(pass), po, ""));
}
