// LibCallSimplifier: port of llvm/lib/Transforms/Utils/SimplifyLibCalls.cpp (LibCallSimplifier::optimizeCall and
// its dispatchers optimizeStringMemoryLibCall / optimizeFloatingPointLibCall in LLVM's order, the helpers
// annotateNonNullNoUndefBasedOnAccess / annotateDereferenceableBytes / annotateNonNullAndDereferenceable /
// copyFlags / mergeAttributesAndFlags), plus ValueTracking's getConstantDataArrayInfo, getConstantStringInfo,
// GetStringLength and isOnlyUsedInZeroEqualityComparison, and ConstantFolding's ReadByteArrayFromGlobal.
//
// Ported optimizers: strlen/strnlen/wcslen (optimizeStringLength), strcmp, memcmp/bcmp, memcpy/memmove/memset
// (calls and intrinsics), printf, puts, exit, abs, ffs, fls, isdigit, isascii, toascii, the symmetric
// trig calls and the libm calls that become intrinsics (replaceUnaryCall/replaceBinaryCall). Every other
// optimizer fails loudly (lcs_np) when its LibFunc is called, so nothing is silently skipped.
namespace ic;
import std;
import psi;
import ir;
import irutil;
import calls;
import instinfo;
import gen_attrs;
import gen_iids;
import gen_tli;
import datalayout;
import pm;
import vt;
import knownbits;
import constfold;
import cfold;
import apint;
import tli;
import build_libcalls;
import ic;
import ic_builder;
import ic_common;
import ic_calls;
import ic_loadstorealloca;
import ic_casts;
import speculate;
import apfloat;
import fpu;
import intrinsics;
import simplify_libcalls_str;
import simplify_libcalls_fp;

fn lcs_np(what: const u8[:]) { fatal(str("LibCallSimplifier: ", what, " is not ported yet")); }

// ---------------------------------------------------------------------------------------------
// ValueTracking: constant strings

// ConstantDataArraySlice: (ok, array (-1 = nullptr: zeroinitializer), offset, length)
var lcs_slice_arr: i32 = -1;
var lcs_slice_off: u64 = 0;
var lcs_slice_len: u64 = 0;

// ReadByteArrayFromGlobal(GV, Offset): -1 = nullptr
fn read_byte_array_from_global(gv: i32, off: u64) -> i32 {
    let g = glob_of(gv);
    if globs[g].is_const == 0 || !glob_has_definitive_initializer(gv) { return -1; }
    let init = op(gv, 0);
    let isz = dl_alloc_size(vals[init].ty) as u64;
    if isz < off { return -1; }
    let nb = isz - off;
    if nb > 65535 { return -1; }
    let mark = cf_raw.len;
    for i in nb { cf_raw.push(0); }
    let ok = cf_read_data(init, off as i64, mark, nb as i64, false);
    var bytes: i32[>..<] = [];
    if ok { for i in nb { bytes.push(c_int(T_I8, cf_raw[mark + i as i64] as i64)); } }
    cf_raw.resize(mark);
    if !ok { return -1; }
    return c_aggregate(ty_array(T_I8, nb as i64), bytes);
}
// GlobalVariable::hasDefinitiveInitializer
fn glob_has_definitive_initializer(gv: i32) -> bool {
    let g = glob_of(gv);
    if nops(gv) == 0 || op(gv, 0) < 0 { return false; }
    if globs[g].ext_init != 0 { return false; }
    let lk = globs[g].linkage as i64;
    // isInterposable(): weak / linkonce / common / extern_weak; available_externally is fine
    if globs[g].dso_local == 0 && module_flag_int(globs[g].module, "SemanticInterposition") > 0 { return false; }
    return !(lk == LK_WEAK_ANY || lk == LK_LINKONCE_ANY || lk == LK_COMMON ||
             lk == LK_EXTERN_WEAK);
}

// getConstantDataArrayInfo(V, Slice, ElementSize, Offset)
fn get_constant_data_array_info(v: i32, esize: i64, offset0: u64) -> bool {
    let esb = (esize / 8) as u64;
    let gv = get_underlying_object(v, 10);
    if gv < 0 || vals[gv].kind != VK_GVAR || globs[glob_of(gv)].is_const == 0 || !glob_has_definitive_initializer(gv) { return false; }
    let base = strip_and_accumulate_offsets(v, true, false, false);
    if base != gv { return false; }
    let iw = dl_ptr(ptr_as(ty_scalar(vals[v].ty))).idx;
    let offap = ap_i64(vt_off, iw);
    let start = ap_limited(offap, 0xFFFFFFFFFFFFFFFF);
    if start == 0xFFFFFFFFFFFFFFFF { return false; }
    if start % esb != 0 { return false; }
    var offset = offset0 + start / esb;
    let init = op(gv, 0);
    if is_null_value(init) {
        let sz = dl_store_size(globs[glob_of(gv)].vty) as u64;
        let len = sz / esb;
        lcs_slice_arr = -1;
        lcs_slice_off = 0;
        lcs_slice_len = if len < offset { 0 } else { len - offset };
        return true;
    }
    var arr: i32 = -1;
    var aty: i32 = -1;
    if vals[init].kind == VK_CDARRAY {
        let et = ty_elem(vals[init].ty);
        if ty_is_int(et) && ty_bits(et) == esize { arr = init; aty = vals[init].ty; }
    }
    if arr < 0 {
        if esize != 8 { return false; }
        let ni = read_byte_array_from_global(gv, offset);
        if ni < 0 { return false; }
        offset = 0;
        arr = if vals[ni].kind == VK_CDARRAY { ni } else { -1 };
        aty = vals[ni].ty;
    }
    let ne = ty_count(aty) as u64;
    if offset > ne { return false; }
    lcs_slice_arr = arr;
    lcs_slice_off = offset;
    lcs_slice_len = ne - offset;
    return true;
}
fn slice_elem(k: u64) -> u64 { ap_zext64(ci_ap(op(lcs_slice_arr, (lcs_slice_off + k) as i64))) }

// getConstantStringInfo(V, Str, TrimAtNul): the bytes go to lcs_str
var lcs_str: u8[>..<];
fn get_constant_string_info(v: i32, trim: bool) -> bool {
    lcs_str.clear();
    if !get_constant_data_array_info(v, 8, 0) { return false; }
    if lcs_slice_arr < 0 {
        if trim { return true; }
        if lcs_slice_len == 1 { lcs_str.push(0); return true; }
        return false;
    }
    for k in lcs_slice_len {
        let c = slice_elem(k) as u8;
        if trim && c == 0 { break; }
        lcs_str.push(c);
    }
    return true;
}

// GetStringLengthH(V, PHIs, CharSize)
recursive fn get_string_length_h(v0: i32, phis: i32[>..<]&, cs: i64) -> u64 {
    let v = strip_ptr_casts(v0);
    if is_phi_inst(v) {
        for p in phis { if p == v { return 0xFFFFFFFFFFFFFFFF; } }
        phis.push(v);
        var lsf: u64 = 0xFFFFFFFFFFFFFFFF;
        for k in nops(v) {
            let len = get_string_length_h(op(v, k), phis, cs);
            if len == 0 { return 0; }
            if len == 0xFFFFFFFFFFFFFFFF { continue; }
            if len != lsf && lsf != 0xFFFFFFFFFFFFFFFF { return 0; }
            lsf = len;
        }
        return lsf;
    }
    if is_select_inst(v) {
        let l1 = get_string_length_h(op(v, 1), phis, cs);
        if l1 == 0 { return 0; }
        let l2 = get_string_length_h(op(v, 2), phis, cs);
        if l2 == 0 { return 0; }
        if l1 == 0xFFFFFFFFFFFFFFFF { return l2; }
        if l2 == 0xFFFFFFFFFFFFFFFF { return l1; }
        if l1 != l2 { return 0; }
        return l1;
    }
    if !get_constant_data_array_info(v, cs, 0) { return 0; }
    if lcs_slice_arr < 0 { return 1; }
    var ni: u64 = 0;
    while ni < lcs_slice_len {
        if slice_elem(ni) == 0 { break; }
        ni++;
    }
    return ni + 1;
}
// GetStringLength(V, CharSize = 8)
fn get_string_length(v: i32, cs: i64) -> u64 {
    if ty_kind(vals[v].ty) != TK_PTR { return 0; }
    var phis: i32[>..<] = [];
    let len = get_string_length_h(v, phis, cs);
    return if len == 0xFFFFFFFFFFFFFFFF { 1 } else { len };
}

// isOnlyUsedInZeroEqualityComparison(I)
fn is_only_used_in_zero_equality_comparison(i: i32) -> bool {
    if use_empty(i) { return false; }
    var u = vals[i].first_use;
    while u >= 0 {
        let us = uses[u].user;
        u = uses[u].next;
        if !(is_inst_op(us, OP_ICMP) && m_zero(op(us, 1)) && icmp_is_equality(inst_pred(us))) { return false; }
    }
    return true;
}
// isOnlyUsedInComparisonWithZero (SimplifyLibCalls.cpp)
fn is_only_used_in_comparison_with_zero(v: i32) -> bool {
    var u = vals[v].first_use;
    while u >= 0 {
        let us = uses[u].user;
        u = uses[u].next;
        if !(is_inst_op(us, OP_ICMP) && is_constant(op(us, 1)) && is_null_value(op(us, 1))) { return false; }
    }
    return true;
}

// ---------------------------------------------------------------------------------------------
// Call-site attribute helpers

fn cs_aset(ci: i32, k: i64) -> i32 { alist_param(insts[inst_of(ci)].attrs, k) }
fn cs_set_param(ci: i32, k: i64, s: i32) { insts[inst_of(ci)].attrs = alist_set_param(insts[inst_of(ci)].attrs, k, s); }
fn cs_add_param_attr(ci: i32, k: i64, a: i32) { cs_set_param(ci, k, aset_with(cs_aset(ci, k), a)); }
fn cs_remove_param_attr(ci: i32, k: i64, kind: i64) { cs_set_param(ci, k, aset_without(cs_aset(ci, k), kind)); }
// getParamDereferenceableBytes / getParamDereferenceableOrNullBytes: the call site's only
fn cs_deref_bytes(ci: i32, k: i64) -> u64 { aset_int(cs_aset(ci, k), AK_Dereferenceable) }
fn cs_deref_or_null_bytes(ci: i32, k: i64) -> u64 { aset_int(cs_aset(ci, k), AK_DereferenceableOrNull) }

// annotateDereferenceableBytes(CI, ArgNos, DereferenceableBytes)
fn annotate_dereferenceable_bytes(ci: i32, k: i64, bytes: u64) {
    let fv = inst_func(ci);
    var db = bytes;
    let as_ = ptr_as(vals[cb_arg(ci, k)].ty);
    if !null_pointer_is_defined(fv, as_) || call_param_has_attr(ci, k, AK_NonNull) { db = max(cs_deref_or_null_bytes(ci, k), bytes); }
    if cs_deref_bytes(ci, k) < db {
        cs_remove_param_attr(ci, k, AK_Dereferenceable);
        if !null_pointer_is_defined(fv, as_) || call_param_has_attr(ci, k, AK_NonNull) { cs_remove_param_attr(ci, k, AK_DereferenceableOrNull); }
        cs_add_param_attr(ci, k, attr_int(AK_Dereferenceable, db));
    }
}
// annotateNonNullNoUndefBasedOnAccess(CI, ArgNos)
fn annotate_nonnull_noundef(ci: i32, k: i64) {
    if !call_param_has_attr(ci, k, AK_NoUndef) { cs_add_param_attr(ci, k, attr_enum(AK_NoUndef)); }
    if !call_param_has_attr(ci, k, AK_NonNull) {
        if null_pointer_is_defined(inst_func(ci), ptr_as(vals[cb_arg(ci, k)].ty)) { return; }
        cs_add_param_attr(ci, k, attr_enum(AK_NonNull));
    }
    annotate_dereferenceable_bytes(ci, k, 1);
}
// annotateNonNullAndDereferenceable(CI, ArgNos, Size, DL)
fn annotate_nonnull_and_dereferenceable(ci: i32, a0: i64, a1: i64, size: i32) {
    if vals[size].kind == VK_CINT && !ty_is_vector(vals[size].ty) {
        annotate_nonnull_noundef(ci, a0);
        if a1 >= 0 { annotate_nonnull_noundef(ci, a1); }
        let len = ap_zext64(ci_ap(size));
        annotate_dereferenceable_bytes(ci, a0, len);
        if a1 >= 0 { annotate_dereferenceable_bytes(ci, a1, len); }
        return;
    }
    if known_non_zero_dl(size) {
        annotate_nonnull_noundef(ci, a0);
        if a1 >= 0 { annotate_nonnull_noundef(ci, a1); }
        if is_select_inst(size) {
            let x = icx_m_cint64(op(size, 1));
            let y = icx_m_cint64(op(size, 2));
            if x >= 0 && y >= 0 && vals[op(size, 1)].kind == VK_CINT && vals[op(size, 2)].kind == VK_CINT {
                let dm = min(ap_zext64(ci_ap(x)), ap_zext64(ci_ap(y)));
                annotate_dereferenceable_bytes(ci, a0, dm);
                if a1 >= 0 { annotate_dereferenceable_bytes(ci, a1, dm); }
            }
        }
    }
}

// copyFlags(Old, New): the tail call kind
fn copy_flags(old: i32, nv: i32) -> i32 {
    if nv >= 0 && is_inst_op(nv, OP_CALL) { insts[inst_of(nv)].pred = insts[inst_of(old)].pred; }
    return nv;
}
// mergeAttributesAndFlags(NewCI, Old)
fn merge_attributes_and_flags(nc: i32, old: i32) -> i32 {
    // AttributeList::get(C, {New, Old}): per index, the union (New's attributes first, an attribute kind once)
    let ln = insts[inst_of(nc)].attrs;
    let lo = insts[inst_of(old)].attrs;
    let n = max(if ln == 0 { 0 } else { alists[ln].n as i64 }, if lo == 0 { 0 } else { alists[lo].n as i64 });
    var sets: i32[>..<] = [];
    for j in n {
        let a = if ln != 0 && j < alists[ln].n as i64 { alist_runs[alists[ln].at + j] } else { 0 };
        let b = if lo != 0 && j < alists[lo].n as i64 { alist_runs[alists[lo].at + j] } else { 0 };
        var s = a;
        for k in aset_n(b) {
            let x = aset_attr(b, k);
            let dup = if attrs[x].kind == 0 { aset_find_str(s, sbytes(attrs[x].skey)) >= 0 } else { aset_has(s, attrs[x].kind as i64) };
            if !dup { s = aset_with(s, x); }
        }
        sets.push(s);
    }
    insts[inst_of(nc)].attrs = alist_get(sets);
    // removeRetAttrs / removeParamAttrs of type-incompatible attributes
    let l2 = insts[inst_of(nc)].attrs;
    var s2: i32[>..<] = [];
    let n2 = if l2 == 0 { 0 } else { alists[l2].n as i64 };
    for j in n2 {
        var s = alist_runs[alists[l2].at + j];
        if j == 1 { s = aset_remove_incompatible(vals[nc].ty, s, 3); }
        if j >= 2 && j - 2 < cb_nargs(nc) { s = aset_remove_incompatible(vals[cb_arg(nc, j - 2)].ty, s, 3); }
        s2.push(s);
    }
    insts[inst_of(nc)].attrs = alist_get(s2);
    return copy_flags(old, nc);
}

// ---------------------------------------------------------------------------------------------
// The builder (InstCombine's IRBuilder with the simplified call's operand bundles as default bundles)

var lcs_ci: i32 = -1;   // the call being simplified (its bundles are the builder's default operand bundles)

// IRBuilder::CreateCall(Callee, Args, Name) with the default operand bundles
fn lcs_create_call(f: i32, argsv: const i32[:], name: const u8[:]) -> i32 {
    let fty = globs[glob_of(f)].vty;
    var opsv: i32[>..<] = [];
    for a in argsv { opsv.push(a); }
    var pairs: i32[>..<] = [];
    if lcs_ci >= 0 {
        for k in cb_nbundles(lcs_ci) {
            let b = cb_bundle_begin(lcs_ci, k);
            let n = cb_bundle_count(lcs_ci, k);
            for j in n { opsv.push(op(lcs_ci, b + j)); }
            pairs.push(cb_bundle_tag(lcs_ci, k));
            pairs.push(n as i32);
        }
    }
    opsv.push(f);
    let c = create_inst(OP_CALL, ty_fn_ret(fty), opsv);
    insts[inst_of(c)].ty2 = fty;
    cb_set_bundles(c, argsv.len, pairs, 0);
    if is_fp_math_operator(c) { insts[inst_of(c)].fmf = icb_fmf; }
    var nm: u8[>..] = [];
    if ty_fn_ret(fty) != T_VOID { nm.append(name); }
    return icb_insert(c, nm);
}

// emitLibCall(TheLibFunc, ReturnType, ParamTypes, Operands, B, TLI, IsVaArgs)
fn emit_lib_call(lf: i64, rt: i32, pts: const i32[:], argsv: const i32[:], va: bool) -> i32 {
    if !blc_is_emittable(lf) { return -1; }
    let fty = ty_func_of(rt, pts, va);
    let f = blc_get_or_insert(lf, fty, 0);
    var nm: u8[>..] = [];
    nm.append(tli_name(lf));
    blc_infer_by_name(nm);
    let c = lcs_create_call(f, argsv, nm);
    insts[inst_of(c)].cc = globs[glob_of(f)].cc;
    return c;
}
fn tli_int_ty() -> i32 { ty_int(tli_int_bits()) }
fn tli_sizet_ty() -> i32 { ty_int(tli_sizet_bits()) }
fn emit_strlen(p: i32) -> i32 { emit_lib_call(LF_strlen, tli_sizet_ty(), [ty_ptr(0)], [p], false) }
fn emit_memcmp(a: i32, b: i32, len: i32) -> i32 {
    let pt = ty_ptr(0);
    return emit_lib_call(LF_memcmp, tli_int_ty(), [pt, pt, tli_sizet_ty()], [a, b, len], false);
}
fn emit_bcmp(a: i32, b: i32, len: i32) -> i32 {
    let pt = ty_ptr(0);
    return emit_lib_call(LF_bcmp, tli_int_ty(), [pt, pt, tli_sizet_ty()], [a, b, len], false);
}
// emitPutChar / emitPutS (getOrInsertLibFunc + inferNonMandatoryLibFuncAttrs + CreateCall)
fn emit_putchar(ch: i32) -> i32 {
    if !blc_is_emittable(LF_putchar) { return -1; }
    let it = tli_int_ty();
    return emit_lib_call(LF_putchar, it, [it], [ch], false);
}
fn emit_puts(s: i32) -> i32 {
    if !blc_is_emittable(LF_puts) { return -1; }
    return emit_lib_call(LF_puts, tli_int_ty(), [ty_ptr(0)], [s], false);
}
// TLI->getAsSizeT(V, M)
fn tli_as_size_t(v: u64) -> i32 { c_int_ty(tli_sizet_ty(), v) }

// IRBuilder::CreateGlobalString(Str, Name): private unnamed_addr constant [N+1 x i8] (preferred i8 alignment)
fn lcs_create_global_string(bytes: const u8[:], name: const u8[:]) -> i32 {
    var els: i32[>..<] = [];
    for b in bytes { els.push(c_int(T_I8, b as i64)); }
    els.push(c_int(T_I8, 0));
    let init = c_aggregate(ty_array(T_I8, els.len), els);
    return module_new_private_string(init, name);
}

// IRBuilder::CreateMemCpy / CreateMemMove (align 1 operands) and CreateMemSet
fn lcs_memcpy_like(id: i64, d: i32, s: i32, size: i32) -> i32 { icb_mem_transfer(id, d, 1, s, 1, size, false) }

// ---------------------------------------------------------------------------------------------
// String and memory optimizers

// optimizeStringLength(CI, B, CharSize, Bound)
fn optimize_string_length(ci: i32, cs: i64, bound: i32) -> i32 {
    let src = cb_arg(ci, 0);
    let cty = ty_int(cs);
    if is_only_used_in_zero_equality_comparison(ci) {
        var ok = bound < 0;
        if !ok { ok = known_non_zero_dl(bound); }
        if ok { return icb_zext(icb_load(cty, src, "char0"), vals[ci].ty, ""); }
    }
    if bound >= 0 && vals[bound].kind == VK_CINT {
        if ap_is_zero(ci_ap(bound)) { return c_int_ty(vals[ci].ty, 0); }
        if ap_is_one(ci_ap(bound)) {
            let cv = icb_load(cty, src, "strnlen.char0");
            let cmp = icb_icmp(P_NE, cv, c_int_ty(cty, 0), "strnlen.char0cmp");
            return icb_zext(cmp, vals[ci].ty, "");
        }
    }
    let len = get_string_length(src, cs);
    if len != 0 {
        let lc = c_int_ty(vals[ci].ty, len - 1);
        if bound >= 0 { return icx_binary_intrinsic(IID_umin, lc, bound, ""); }
        return lc;
    }
    if bound >= 0 { return -1; }
    if is_gep_operator(src) {
        let bw = dl_ptr(ptr_as(vals[src].ty)).idx;
        let var_, scale, ok = gep_single_variable_offset(src);
        if !ok || scale != cs / 8 { return -1; }
        if get_constant_data_array_info(op(src, 0), cs, 0) {
            var nti: u64 = 0;
            if lcs_slice_arr >= 0 {
                nti = 0xFFFFFFFFFFFFFFFF;
                for i in lcs_slice_len { if slice_elem(i) == 0 { nti = i; break; } }
                if nti == 0xFFFFFFFFFFFFFFFF { return -1; }
            }
            kb_cxt = ci;
            let known = kb_compute_all(var_, 0);
            if (kb_is_nonneg(known) && ap_ule_u64(kb_max(known), nti)) ||
               (vals[op(src, 0)].kind == VK_GVAR && nti == lcs_slice_len - 1) {
                let off = icb_sext_or_trunc(var_, vals[ci].ty, "");
                return icb_sub(c_int_ty(vals[ci].ty, nti), off, "");
            }
        }
        if bw > 64 { lcs_np("optimizeStringLength with index widths over 64 bits"); }
    }
    if is_select_inst(src) {
        let lt = get_string_length(op(src, 1), cs);
        let lf = get_string_length(op(src, 2), cs);
        if lt != 0 && lf != 0 {
            return icb_select(op(src, 0), c_int_ty(vals[ci].ty, lt - 1), c_int_ty(vals[ci].ty, lf - 1), "", -1);
        }
    }
    return -1;
}
// GEPOperator::collectOffset with exactly one variable index and no constant offset: (var, scale, ok)
fn gep_single_variable_offset(g: i32) -> i32, i64, bool {
    var ty = gep_src_ty(g);
    var var_: i32 = -1;
    var scale: i64 = 0;
    var coff: i64 = 0;
    for k in 1..nops(g) {
        let idx = op(g, k);
        if k > 1 && ty_is_struct(ty) {
            let fi = ap_zext64(ci_ap(idx)) as i64;
            coff += dl_struct_offset(ty, fi);
            ty = ty_field(ty, fi);
            continue;
        }
        var stride: i64 = 0;
        if k > 1 { let et = ty_index(ty, 0); stride = dl_gep_stride(ty, et); ty = et; } else { stride = dl_alloc_size(ty); }
        if vals[idx].kind == VK_CINT { coff += stride * ap_sext64(ci_ap(idx)); continue; }
        if is_constant(idx) && is_null_value(idx) { continue; }
        if var_ >= 0 && var_ != idx { return -1, 0, false; }
        var_ = idx;
        scale += stride;
    }
    if var_ < 0 || coff != 0 || scale == 0 { return -1, 0, false; }
    return var_, scale, true;
}

fn optimize_strlen(ci: i32) -> i32 {
    let v = optimize_string_length(ci, 8, -1);
    if v >= 0 { return v; }
    annotate_nonnull_noundef(ci, 0);
    return -1;
}
fn optimize_strnlen(ci: i32) -> i32 {
    let bound = cb_arg(ci, 1);
    let v = optimize_string_length(ci, 8, bound);
    if v >= 0 { return v; }
    if known_non_zero_dl(bound) { annotate_nonnull_noundef(ci, 0); }
    return -1;
}
fn optimize_wcslen(ci: i32) -> i32 {
    let wcs = tli_wchar_size(globs[glob_of(inst_func(ci))].module) * 8;
    if wcs == 0 { return -1; }
    return optimize_string_length(ci, wcs, -1);
}

// optimizeStrCmp(CI, B)
fn optimize_strcmp(ci: i32) -> i32 {
    let s1 = cb_arg(ci, 0);
    let s2 = cb_arg(ci, 1);
    let rty = vals[ci].ty;
    if s1 == s2 { return c_int_ty(rty, 0); }
    let h1 = get_constant_string_info(s1, true);
    var str1: u8[>..<] = [];
    for c in lcs_str { str1.push(c); }
    let h2 = get_constant_string_info(s2, true);
    var str2: u8[>..<] = [];
    for c in lcs_str { str2.push(c); }
    if h1 && h2 {
        var r: i64 = 0;
        let mn = min(str1.len, str2.len);
        var i: i64 = 0;
        while i < mn && str1[i] == str2[i] { i++; }
        if i < mn { r = if str1[i] < str2[i] { -1 } else { 1 }; }
        else if str1.len != str2.len { r = if str1.len < str2.len { -1 } else { 1 }; }
        return c_int_ty_s(rty, r);
    }
    if h1 && str1.len == 0 {
        return icb_neg(icb_zext(icb_load(T_I8, s2, "strcmpload"), rty, ""), "", false);
    }
    if h2 && str2.len == 0 { return icb_zext(icb_load(T_I8, s1, "strcmpload"), rty, ""); }
    let l1 = get_string_length(s1, 8);
    if l1 != 0 { annotate_dereferenceable_bytes(ci, 0, l1); }
    let l2 = get_string_length(s2, 8);
    if l2 != 0 { annotate_dereferenceable_bytes(ci, 1, l2); }
    if l1 != 0 && l2 != 0 { return copy_flags(ci, emit_memcmp(s1, s2, tli_as_size_t(min(l1, l2)))); }
    if !h1 && h2 {
        if can_transform_to_memcmp(ci, s1, l2) { return copy_flags(ci, emit_memcmp(s1, s2, tli_as_size_t(l2))); }
    } else if h1 && !h2 {
        if can_transform_to_memcmp(ci, s2, l1) { return copy_flags(ci, emit_memcmp(s1, s2, tli_as_size_t(l1))); }
    }
    annotate_nonnull_noundef(ci, 0);
    annotate_nonnull_noundef(ci, 1);
    return -1;
}
// canTransformToMemCmp(CI, Str, Len, SQ)
fn can_transform_to_memcmp(ci: i32, s: i32, len: u64) -> bool {
    if !is_only_used_in_comparison_with_zero(ci) { return false; }
    if !ld_is_dereferenceable_pointer_size(s, len, ci) { return false; }
    if func_has_fn_attr(inst_func(ci), AK_SanitizeMemory) { return false; }
    return true;
}

// optimizeMemCmpVarSize(CI, LHS, RHS, Size, StrNCmp, B, DL)
fn optimize_memcmp_var_size(ci: i32, l: i32, r: i32, size: i32, strncmp: bool) -> i32 {
    if l == r { return c_null(vals[ci].ty); }
    if !get_constant_string_info(l, false) { return -1; }
    var ls: u8[>..<] = [];
    for c in lcs_str { ls.push(c); }
    if !get_constant_string_info(r, false) { return -1; }
    var rs: u8[>..<] = [];
    for c in lcs_str { rs.push(c); }
    var pos: i64 = 0;
    let zero = c_int_ty(vals[ci].ty, 0);
    let mn = min(ls.len, rs.len);
    loop {
        if pos == mn || (strncmp && ls[pos] == 0 && rs[pos] == 0) { return zero; }
        if ls[pos] != rs[pos] { break; }
        pos++;
    }
    let ires: i64 = if ls[pos] < rs[pos] { -1 } else { 1 };
    let maxsz = c_int_ty(vals[size].ty, pos as u64);
    let cmp = icb_icmp(P_ULE, size, maxsz, "");
    return icb_select(cmp, zero, c_int_ty_s(vals[ci].ty, ires), "", -1);
}
// optimizeMemCmpConstantSize(CI, LHS, RHS, Len, B, DL)
fn optimize_memcmp_constant_size(ci: i32, l: i32, r: i32, len: u64) -> i32 {
    let rty = vals[ci].ty;
    if len == 0 { return c_null(rty); }
    if len == 1 {
        let lv = icb_zext(icb_load(T_I8, l, "lhsc"), rty, "lhsv");
        let rv = icb_zext(icb_load(T_I8, r, "rhsc"), rty, "rhsv");
        return icb_sub(lv, rv, "chardiff");
    }
    if len <= 0x7FFFFFFF && dl_is_legal_integer((len * 8) as i64) && is_only_used_in_zero_equality_comparison(ci) {
        let it = ty_int((len * 8) as i64);
        let pref = dl_align(it, false);
        var lv: i32 = -1;
        if is_constant(l) { lv = cf_fold_load_from_const_ptr(l, it, 0, false); }
        var rv: i32 = -1;
        if is_constant(r) { rv = cf_fold_load_from_const_ptr(r, it, 0, false); }
        if (lv >= 0 || get_known_alignment(l, ci) >= pref) && (rv >= 0 || get_known_alignment(r, ci) >= pref) {
            if lv < 0 { lv = icb_load(it, l, "lhsv"); }
            if rv < 0 { rv = icb_load(it, r, "rhsv"); }
            return icb_zext(icb_icmp(P_NE, lv, rv, ""), rty, "memcmp");
        }
    }
    return -1;
}
// optimizeMemCmpBCmpCommon(CI, B)
fn optimize_memcmp_bcmp_common(ci: i32) -> i32 {
    let l = cb_arg(ci, 0);
    let r = cb_arg(ci, 1);
    let size = cb_arg(ci, 2);
    annotate_nonnull_and_dereferenceable(ci, 0, 1, size);
    let res = optimize_memcmp_var_size(ci, l, r, size, false);
    if res >= 0 { return res; }
    if vals[size].kind != VK_CINT || ty_is_vector(vals[size].ty) { return -1; }
    return optimize_memcmp_constant_size(ci, l, r, ap_zext64(ci_ap(size)));
}
fn optimize_memcmp(ci: i32) -> i32 {
    let v = optimize_memcmp_bcmp_common(ci);
    if v >= 0 { return v; }
    if blc_is_emittable(LF_bcmp) && is_only_used_in_zero_equality_comparison(ci) {
        return copy_flags(ci, emit_bcmp(cb_arg(ci, 0), cb_arg(ci, 1), cb_arg(ci, 2)));
    }
    return -1;
}

// optimizeMemCpy / optimizeMemMove / optimizeMemSet (calls and intrinsics)
fn optimize_memcpy(ci: i32) -> i32 {
    let size = cb_arg(ci, 2);
    annotate_nonnull_and_dereferenceable(ci, 0, 1, size);
    if call_iid(ci) != 0 { return -1; }
    let nc = lcs_memcpy_like(IID_memcpy, cb_arg(ci, 0), cb_arg(ci, 1), size);
    merge_attributes_and_flags(nc, ci);
    return cb_arg(ci, 0);
}
fn optimize_memmove(ci: i32) -> i32 {
    let size = cb_arg(ci, 2);
    annotate_nonnull_and_dereferenceable(ci, 0, 1, size);
    if call_iid(ci) != 0 { return -1; }
    let nc = lcs_memcpy_like(IID_memmove, cb_arg(ci, 0), cb_arg(ci, 1), size);
    merge_attributes_and_flags(nc, ci);
    return cb_arg(ci, 0);
}
fn optimize_memset(ci: i32) -> i32 {
    let size = cb_arg(ci, 2);
    annotate_nonnull_and_dereferenceable(ci, 0, -1, size);
    if call_iid(ci) != 0 { return -1; }
    let v = icb_int_cast(cb_arg(ci, 1), T_I8, false, "");
    let nc = icb_memset(cb_arg(ci, 0), v, size, 1);
    merge_attributes_and_flags(nc, ci);
    return cb_arg(ci, 0);
}

// ---------------------------------------------------------------------------------------------
// printf, puts, exit, integer libcalls

// optimizePrintFString(CI, B)
fn optimize_printf_string(ci: i32) -> i32 {
    if !get_constant_string_info(cb_arg(ci, 0), true) { return -1; }
    var fs: u8[>..<] = [];
    for c in lcs_str { fs.push(c); }
    if fs.len == 0 { return if use_empty(ci) { ci } else { c_int_ty(vals[ci].ty, 0) }; }
    if !use_empty(ci) { return -1; }
    let ity = vals[ci].ty;
    if fs.len == 1 || (fs.len == 2 && fs[0] == '%' && fs[1] == '%') {
        return copy_flags(ci, emit_putchar(c_int_ty(ity, fs[0] as u64)));
    }
    if fs.len == 2 && fs[0] == '%' && fs[1] == 's' && cb_nargs(ci) > 1 {
        if !get_constant_string_info(op(ci, 1), true) { return -1; }
        var os: u8[>..<] = [];
        for c in lcs_str { os.push(c); }
        if os.len == 0 { return ci; }
        if os.len == 1 { return copy_flags(ci, emit_putchar(c_int_ty(ity, os[0] as u64))); }
        if os[os.len - 1] == '\n' {
            if !blc_is_emittable(LF_puts) { return -1; }
            let gv = lcs_create_global_string(os[..os.len - 1], "str");
            return copy_flags(ci, emit_puts(gv));
        }
        return -1;
    }
    var has_pct = false;
    for c in fs { if c == '%' { has_pct = true; } }
    if fs[fs.len - 1] == '\n' && !has_pct {
        if !blc_is_emittable(LF_puts) { return -1; }
        let gv = lcs_create_global_string(fs[..fs.len - 1], "str");
        return copy_flags(ci, emit_puts(gv));
    }
    if fs.len == 2 && fs[0] == '%' && fs[1] == 'c' && cb_nargs(ci) > 1 && ty_is_int(vals[cb_arg(ci, 1)].ty) {
        let ic = icb_int_cast(cb_arg(ci, 1), ity, false, "");
        return copy_flags(ci, emit_putchar(ic));
    }
    if fs.len == 3 && fs[0] == '%' && fs[1] == 's' && fs[2] == '\n' && cb_nargs(ci) > 1 && ty_kind(vals[cb_arg(ci, 1)].ty) == TK_PTR {
        return copy_flags(ci, emit_puts(cb_arg(ci, 1)));
    }
    return -1;
}
// optimizePrintF(CI, B)
fn optimize_printf(ci: i32) -> i32 {
    let v = optimize_printf_string(ci);
    if v >= 0 { return v; }
    annotate_nonnull_noundef(ci, 0);
    return lcs_printf_variants(ci, LF_iprintf, LF_small_printf);
}
// optimizePuts(CI, B)
fn optimize_puts(ci: i32) -> i32 {
    annotate_nonnull_noundef(ci, 0);
    if !use_empty(ci) { return -1; }
    if get_constant_string_info(cb_arg(ci, 0), true) && lcs_str.len == 0 {
        return copy_flags(ci, emit_putchar(c_int_ty(vals[ci].ty, 10)));
    }
    return -1;
}
// optimizeExit(CI)
fn optimize_exit(ci: i32) -> i32 {
    let a = cb_arg(ci, 0);
    if !call_has_fn_attr(ci, AK_Cold) && has_apint(a) && !ap_is_zero(ap_c(a)) {
        let ii = inst_of(ci);
        let l = insts[ii].attrs;
        let n = if l == 0 { 0 } else { alists[l].n as i64 };
        var sets: i32[>..<] = [];
        for j in 0..max(n, 1) {
            var s: i32 = 0;
            if j < n { s = alist_runs[alists[l].at + j]; }
            if j == 0 { s = aset_with(s, attr_enum(AK_Cold)); }
            sets.push(s);
        }
        insts[ii].attrs = alist_get(sets);
    }
    return -1;
}
// optimizeFFS / optimizeFls / optimizeAbs / optimizeIsDigit / optimizeIsAscii / optimizeToAscii
fn optimize_ffs(ci: i32) -> i32 {
    let rt = vals[ci].ty;
    let o = cb_arg(ci, 0);
    let at = vals[o].ty;
    let t = c_true();
    var v = icb_intrinsic(IID_cttz, [at as i32], [o, t], "cttz");
    v = icb_add(v, c_int_ty(vals[v].ty, 1), "");
    v = icb_int_cast(v, rt, false, "");
    let cond = icb_icmp(P_NE, o, c_null(at), "");
    return icb_select(cond, v, c_int_ty(rt, 0), "", -1);
}
fn optimize_fls(ci: i32) -> i32 {
    let o = cb_arg(ci, 0);
    let at = vals[o].ty;
    let f = c_false();
    var v = icb_intrinsic(IID_ctlz, [at as i32], [o, f], "ctlz");
    v = icb_sub(c_int_ty(vals[v].ty, ty_bits(at) as u64), v, "");
    return icb_int_cast(v, vals[ci].ty, false, "");
}
fn optimize_abs(ci: i32) -> i32 {
    let x = cb_arg(ci, 0);
    let isneg = icb_icmp(P_SLT, x, c_null(vals[x].ty), "");
    let negx = icb_neg(x, "neg", true);
    return icb_select(isneg, negx, x, "", -1);
}
fn optimize_isdigit(ci: i32) -> i32 {
    var o = cb_arg(ci, 0);
    let at = vals[o].ty;
    o = icb_sub(o, c_int_ty(at, 48), "isdigittmp");
    o = icb_icmp(P_ULT, o, c_int_ty(at, 10), "isdigit");
    return icb_zext(o, vals[ci].ty, "");
}
fn optimize_isascii(ci: i32) -> i32 {
    var o = cb_arg(ci, 0);
    o = icb_icmp(P_ULT, o, c_int_ty(vals[o].ty, 128), "isascii");
    return icb_zext(o, vals[ci].ty, "");
}
fn optimize_toascii(ci: i32) -> i32 { icb_and(cb_arg(ci, 0), c_int_ty(vals[ci].ty, 0x7F), "") }

// ---------------------------------------------------------------------------------------------
// Floating point

// replaceUnaryCall(CI, B, IID) / replaceBinaryCall
fn replace_unary_call(ci: i32, id: i64) -> i32 {
    let sv = icb_fmf;
    icb_fmf = icx_fmf(ci);
    let v = icx_unary_intrinsic(id, cb_arg(ci, 0), "");
    icb_fmf = sv;
    if is_inst(v) { ic_take_name(v, ci); }
    return copy_flags(ci, v);
}
fn replace_binary_call(ci: i32, id: i64) -> i32 {
    let sv = icb_fmf;
    icb_fmf = icx_fmf(ci);
    let v = icx_binary_intrinsic(id, cb_arg(ci, 0), cb_arg(ci, 1), "");
    icb_fmf = sv;
    if is_inst(v) { ic_take_name(v, ci); }
    return copy_flags(ci, v);
}

// optimizeSymmetricCall(CI, IsEven, B)
fn optimize_symmetric_call(ci: i32, even: bool) -> i32 {
    let src = cb_arg(ci, 0);
    if one_use(src) {
        let x = m_fneg(src);
        if x >= 0 {
            let sv = icb_fmf;
            icb_fmf = icx_fmf(ci);
            let c = lcs_create_call(called_function(ci), [x], "");
            icb_fmf = sv;
            copy_flags(ci, c);
            if even { return c; }
            return icx_fneg(c, icx_fmf(ci), "");
        }
    }
    if even {
        var x = m_fabs_x(src);
        if x < 0 && m_intrinsic(src, IID_copysign) { x = op(src, 0); }
        if x >= 0 {
            let sv = icb_fmf;
            icb_fmf = icx_fmf(ci);
            let c = lcs_create_call(called_function(ci), [x], "");
            icb_fmf = sv;
            return copy_flags(ci, c);
        }
    }
    return -1;
}
fn lf_in(lf: i64, xs: const i64[:]) -> bool { for x in xs { if x == lf { return true; } } return false; }

// optimizeSymmetric(CI, Func, B)
fn optimize_symmetric(ci: i32, lf: i64) -> i32 {
    if lf_in(lf, [LF_cos, LF_cosf, LF_cosl, LF_cosh, LF_coshf, LF_coshl]) { return optimize_symmetric_call(ci, true); }
    if lf_in(lf, [LF_sin, LF_sinf, LF_sinl, LF_sinh, LF_sinhf, LF_sinhl, LF_tan, LF_tanf, LF_tanl, LF_tanh, LF_tanhf,
                  LF_tanhl, LF_erf, LF_erff, LF_erfl]) { return optimize_symmetric_call(ci, false); }
    return -1;
}

// optimizeFloatingPointLibCall(CI, Func, B)
fn optimize_floating_point_libcall(ci: i32, lf: i64, unsafe_shrink: bool) -> i32 {
    if call_is_strictfp(ci) { return -1; }
    let v = optimize_symmetric(ci, lf);
    if v >= 0 { return v; }
    if lf == LF_sinpif || lf == LF_sinpi { return optimize_sincospi(ci, true); }
    if lf == LF_cospif || lf == LF_cospi { return optimize_sincospi(ci, false); }
    if lf_in(lf, [LF_powf, LF_pow, LF_powl]) { return optimize_pow(ci, unsafe_shrink); }
    if lf_in(lf, [LF_exp2l, LF_exp2, LF_exp2f]) { return optimize_exp2(ci, unsafe_shrink); }
    if lf_in(lf, [LF_fabsf, LF_fabs, LF_fabsl]) { return replace_unary_call(ci, IID_fabs); }
    if lf_in(lf, [LF_sqrtf, LF_sqrt, LF_sqrtl]) { return optimize_sqrt(ci, unsafe_shrink); }
    if lf_in(lf, [LF_fmod, LF_fmodf, LF_fmodl]) { return optimize_fmod(ci); }
    if lf_in(lf, [LF_logf, LF_log, LF_logl, LF_log10f, LF_log10, LF_log10l, LF_log1pf, LF_log1p, LF_log1pl, LF_log2f,
                  LF_log2, LF_log2l, LF_logbf, LF_logb, LF_logbl]) { return optimize_log(ci, unsafe_shrink); }
    if lf_in(lf, [LF_tan, LF_tanf, LF_tanl, LF_sinh, LF_sinhf, LF_sinhl, LF_asinh, LF_asinhf, LF_asinhl, LF_cosh,
                  LF_coshf, LF_coshl, LF_atanh, LF_atanhf, LF_atanhl]) { return optimize_trig_inversion_pairs(ci, unsafe_shrink); }
    if lf == LF_ceil { return replace_unary_call(ci, IID_ceil); }
    if lf == LF_floor { return replace_unary_call(ci, IID_floor); }
    if lf == LF_round { return replace_unary_call(ci, IID_round); }
    if lf == LF_roundeven { return replace_unary_call(ci, IID_roundeven); }
    if lf == LF_nearbyint { return replace_unary_call(ci, IID_nearbyint); }
    if lf == LF_rint { return replace_unary_call(ci, IID_rint); }
    if lf == LF_trunc { return replace_unary_call(ci, IID_trunc); }
    if lf_in(lf, [LF_acos, LF_acosh, LF_asin, LF_atan, LF_cbrt, LF_exp, LF_exp10, LF_expm1, LF_cos, LF_sin, LF_tanh]) {
        if unsafe_shrink && lcs_has_float_version(ci) { return optimize_double_fp(ci, false, true); }
        return -1;
    }
    if lf == LF_copysign {
        if lcs_has_float_version(ci) { return optimize_double_fp(ci, true, false); }
        return -1;
    }
    if lf_in(lf, [LF_fdim, LF_fdimf, LF_fdiml]) { return optimize_fdim(ci); }
    if lf_in(lf, [LF_fminf, LF_fmin, LF_fminl]) { return optimize_fmin_fmax(ci, IID_minnum); }
    if lf_in(lf, [LF_fmaxf, LF_fmax, LF_fmaxl]) { return optimize_fmin_fmax(ci, IID_maxnum); }
    if lf_in(lf, [LF_fminimum_numf, LF_fminimum_num, LF_fminimum_numl]) { return replace_binary_call(ci, IID_minimumnum); }
    if lf_in(lf, [LF_fmaximum_numf, LF_fmaximum_num, LF_fmaximum_numl]) { return replace_binary_call(ci, IID_maximumnum); }
    if lf_in(lf, [LF_cabs, LF_cabsf, LF_cabsl]) { return optimize_cabs(ci); }
    if lf_in(lf, [LF_remquo, LF_remquof, LF_remquol]) { return optimize_remquo(ci); }
    if lf_in(lf, [LF_nan, LF_nanf, LF_nanl]) { return optimize_nan(ci); }
    return -1;
}
// hasFloatVersion(M, FuncName)
fn lcs_has_float_version(ci: i32) -> bool {
    var nm: u8[>..] = [];
    nm.append(val_name(called_function(ci)));
    nm.push('f');
    return blc_is_emittable_name(nm);
}

// ---------------------------------------------------------------------------------------------
// optimizeStringMemoryLibCall and optimizeCall

fn optimize_string_memory_libcall(ci: i32, lf: i64) -> i32 {
    if lf == LF_strlen { return optimize_strlen(ci); }
    if lf == LF_strnlen { return optimize_strnlen(ci); }
    if lf == LF_wcslen { return optimize_wcslen(ci); }
    if lf == LF_strcmp { return optimize_strcmp(ci); }
    if lf == LF_memcmp { return optimize_memcmp(ci); }
    if lf == LF_bcmp { return optimize_memcmp_bcmp_common(ci); }
    if lf == LF_memcpy { return optimize_memcpy(ci); }
    if lf == LF_memmove { return optimize_memmove(ci); }
    if lf == LF_memset { return optimize_memset(ci); }
    if lf == LF_strcat { return optimize_strcat(ci); }
    if lf == LF_strncat { return optimize_strncat(ci); }
    if lf == LF_strchr { return optimize_strchr(ci); }
    if lf == LF_strrchr { return optimize_strrchr(ci); }
    if lf == LF_strncmp { return optimize_strncmp(ci); }
    if lf == LF_strcpy { return optimize_strcpy(ci); }
    if lf == LF_stpcpy { return optimize_stpcpy(ci); }
    if lf == LF_strlcpy { return optimize_strlcpy(ci); }
    if lf == LF_stpncpy { return optimize_string_ncpy(ci, true); }
    if lf == LF_strncpy { return optimize_string_ncpy(ci, false); }
    if lf == LF_strpbrk { return optimize_strpbrk(ci); }
    if lf == LF_strndup { return optimize_strndup(ci); }
    if lf_in(lf, [LF_strtol, LF_strtod, LF_strtof, LF_strtoul, LF_strtoll, LF_strtold, LF_strtoull]) {
        // optimizeStrTo: annotate the string argument (and the end pointer's capture is the callee's business)
        let ep = cb_arg(ci, 1);
        if vals[ep].kind == VK_CNULL { cs_add_param_attr(ci, 0, attr_int(AK_Captures, 0)); }
        return -1;
    }
    if lf == LF_strspn { return optimize_strspn(ci); }
    if lf == LF_strcspn { return optimize_strcspn(ci); }
    if lf == LF_strstr { return optimize_strstr(ci); }
    if lf == LF_memchr { return optimize_memchr(ci); }
    if lf == LF_memrchr { return optimize_memrchr(ci); }
    if lf == LF_memccpy { return optimize_memccpy(ci); }
    if lf == LF_mempcpy { return optimize_mempcpy(ci); }
    if lf == LF_realloc { return optimize_realloc(ci); }
    if lf == LF_bcopy { return optimize_bcopy(ci); }
    if lf_is_new_without_hint(lf) || lf_is_new_with_hint(lf) { return optimize_new(ci, lf); }
    return -1;
}

// ignoreCallingConv(Func)
fn ignore_calling_conv(lf: i64) -> bool { lf == LF_abs || lf == LF_labs || lf == LF_llabs || lf == LF_strlen }

// LibCallSimplifier::optimizeCall(CI, Builder)
fn lcs_optimize_call(ci: i32) -> i32 {
    if call_is_nobuiltin(ci) { return maybe_optimize_nobuiltin_operator_new(ci); }
    let callee = called_function(ci);
    let is_ccc = is_calling_conv_c_compatible(insts[inst_of(ci)].cc as i64, insts[inst_of(ci)].ty2, inst_func(ci));
    let save_ci = lcs_ci;
    lcs_ci = ci;
    let r = lcs_optimize_call_impl(ci, callee, is_ccc);
    lcs_ci = save_ci;
    return r;
}
fn lcs_optimize_call_impl(ci: i32, callee: i32, is_ccc: bool) -> i32 {
    var unsafe_shrink = false;
    if flag_given("enable-double-float-shrink") { unsafe_shrink = flag_bool("enable-double-float-shrink", false); }
    else if is_fp_math_operator(ci) && (icx_fmf(ci) & FMF_FAST) == FMF_FAST { unsafe_shrink = true; }
    let id = call_iid(ci);
    if id != 0 {
        if !is_ccc { return -1; }
        if id == IID_pow { return optimize_pow(ci, unsafe_shrink); }
        if id == IID_exp2 { return optimize_exp2(ci, unsafe_shrink); }
        if id == IID_log || id == IID_log2 || id == IID_log10 { return optimize_log(ci, unsafe_shrink); }
        if id == IID_sqrt { return optimize_sqrt(ci, unsafe_shrink); }
        if id == IID_memset { return optimize_memset(ci); }
        if id == IID_memcpy { return optimize_memcpy(ci); }
        if id == IID_memmove { return optimize_memmove(ci); }
        if id == IID_sin || id == IID_cos {
            if unsafe_shrink { return optimize_double_fp(ci, false, true); }
            return -1;
        }
        return -1;
    }
    // FortifiedLibCallSimplifier::optimizeCall
    let flf = tli_get_libfunc(callee);
    if flf >= 0 {
        let fv = fortified_optimize_call(ci, flf as i64, is_ccc);
        if fv >= 0 { return fv; }
    }
    let lf0 = tli_get_libfunc(callee);
    if lf0 < 0 || !blc_is_emittable(lf0 as i64) { return -1; }
    let lf = lf0 as i64;
    if !ignore_calling_conv(lf) && !is_ccc { return -1; }
    let v = optimize_string_memory_libcall(ci, lf);
    if v >= 0 { return v; }
    let v2 = optimize_floating_point_libcall(ci, lf, unsafe_shrink);
    if v2 >= 0 { return v2; }
    if lf == LF_ffs || lf == LF_ffsl || lf == LF_ffsll { return optimize_ffs(ci); }
    if lf == LF_fls || lf == LF_flsl || lf == LF_flsll { return optimize_fls(ci); }
    if lf == LF_abs || lf == LF_labs || lf == LF_llabs { return optimize_abs(ci); }
    if lf == LF_isdigit { return optimize_isdigit(ci); }
    if lf == LF_isascii { return optimize_isascii(ci); }
    if lf == LF_toascii { return optimize_toascii(ci); }
    if lf == LF_atoi || lf == LF_atol || lf == LF_atoll { return optimize_atoi(ci); }
    if lf == LF_strtol || lf == LF_strtoll { return optimize_str_to_int(ci, true); }
    if lf == LF_strtoul || lf == LF_strtoull { return optimize_str_to_int(ci, false); }
    if lf == LF_printf { return optimize_printf(ci); }
    if lf == LF_sprintf { return optimize_sprintf(ci); }
    if lf == LF_snprintf { return optimize_snprintf(ci); }
    if lf == LF_fprintf { return optimize_fprintf(ci); }
    if lf == LF_fwrite { return optimize_fwrite(ci); }
    if lf == LF_fputs { return optimize_fputs(ci); }
    if lf == LF_puts { return optimize_puts(ci); }
    if lf == LF_perror { return optimize_error_reporting(ci, -1); }
    if lf == LF_vfprintf || lf == LF_fiprintf { return optimize_error_reporting(ci, 0); }
    if lf == LF_exit || lf == LF_Exit { return optimize_exit(ci); }
    return -1;
}

// new GlobalVariable(M, Ty, true, PrivateLinkage, Init, Name) with unnamed_addr and the preferred i8 alignment (CreateGlobalString)
fn module_new_private_string(init: i32, name: const u8[:]) -> i32 {
    let m = globs[glob_of(inst_func(icb_pos_or_end()))].module;
    let gv = new_glob(VK_GVAR, ty_ptr(0), -1, 1);
    let g = glob_of(gv);
    globs[g].module = m;
    globs[g].vty = vals[init].ty;
    globs[g].is_const = 1;
    globs[g].is_decl = 0;
    globs[g].linkage = LK_PRIVATE as u8;
    globs[g].dso_local = 1;
    globs[g].unnamed = 2;
    globs[g].align = (log2_exact(dl_align(T_I8, false)) + 1) as u8;   // DL.getPrefTypeAlign(i8)
    set_op(gv, 0, init);
    symtab_set_name(modules[m].symtab, gv, name, true);
    module_append_global(gv);
    return gv;
}
fn icb_pos_or_end() -> i32 { if icb_pos >= 0 { icb_pos } else { block_last(icb_bb) } }
fn ends_with(s: const u8[:], t: const u8[:]) -> bool { s.len >= t.len && s[s.len - t.len..] == t }

// isOnlyUsedInEqualityComparison(V, With)
fn is_only_used_in_equality_comparison(v: i32, with: i32) -> bool {
    var u = vals[v].first_use;
    while u >= 0 {
        let us = uses[u].user;
        u = uses[u].next;
        if is_inst_op(us, OP_ICMP) && icmp_is_equality(inst_pred(us)) && op(us, 1) == with { continue; }
        return false;
    }
    return true;
}
// isKnownNonZero(V, DL): SimplifyQuery(DL) has no CxtI, DT, AC, DC or TLI. The PHI case recurses with the
// incoming terminators as context, so without sq_no_dt/sq_no_ac it would still use dominating conditions and
// assumptions (lua.ll @lmemfind: memchr's length phi is non-zero only under the loop guard)
fn known_non_zero_dl(v: i32) -> bool {
    let sv = kb_cxt;
    let s1 = sq_no_dt; let s2 = sq_no_ac; let s3 = sq_no_tli;
    kb_cxt = -1; sq_no_dt = true; sq_no_ac = true; sq_no_tli = true;
    let r = is_known_non_zero(v, 0);
    kb_cxt = sv; sq_no_dt = s1; sq_no_ac = s2; sq_no_tli = s3;
    return r;
}
// memChrToCharCompare(CI, NBytes, B, DL)
fn memchr_to_char_compare(ci: i32, nbytes: i32) -> i32 {
    let src = cb_arg(ci, 0);
    var cv = cb_arg(ci, 1);
    let c0 = icb_load(T_I8, src, "");
    cv = icb_trunc(cv, T_I8, "");
    var cmp = icb_icmp(P_EQ, c0, cv, "char0cmp");
    if nbytes >= 0 {
        let a = icb_icmp(P_NE, nbytes, c_int_ty(vals[nbytes].ty, 0), "");
        cmp = icb_logical_and(a, cmp, "");
    }
    return icb_select(cmp, src, c_null(vals[ci].ty), "", -1);
}
fn icb_inbounds_gep_i8(p: i32, off: i32, name: const u8[:]) -> i32 { icb_gep(T_I8, p, [off], name, GEP_INBOUNDS | GEP_NUSW) }
fn lcs_find(s: const u8[:], c: u8, from: i64) -> i64 { for i in from..s.len { if s[i] == c { return i; } } return -1; }
fn lcs_find_not(s: const u8[:], c: u8, from: i64) -> i64 { for i in from..s.len { if s[i] != c { return i; } } return -1; }

// optimizeStrChr(CI, B)
fn optimize_strchr(ci: i32) -> i32 {
    let src = cb_arg(ci, 0);
    let cv = cb_arg(ci, 1);
    annotate_nonnull_noundef(ci, 0);
    if is_only_used_in_equality_comparison(ci, src) { return memchr_to_char_compare(ci, -1); }
    let cc = if vals[cv].kind == VK_CINT && !ty_is_vector(vals[cv].ty) { cv } else { -1 };
    if cc < 0 {
        let len = get_string_length(src, 8);
        if len != 0 { annotate_dereferenceable_bytes(ci, 0, len); } else { return -1; }
        let ft = globs[glob_of(called_function(ci))].vty;
        let p1 = ty_fn_param(ft, 1);
        if !(ty_is_int(p1) && ty_bits(p1) == 32) { return -1; }
        let pt = ty_ptr(0);
        let it = tli_int_ty();
        let st = tli_sizet_ty();
        let lv = c_int_ty(st, len);
        return copy_flags(ci, emit_lib_call(LF_memchr, pt, [pt, it, st], [src, cv, lv], false));
    }
    if ap_is_zero(ci_ap(cc)) {
        let np = c_null(vals[ci].ty);
        if is_only_used_in_equality_comparison(ci, np) { return icb_cast(OP_INTTOPTR, c_true(), vals[ci].ty, ""); }
    }
    if !get_constant_string_info(src, true) {
        if ap_is_zero(ci_ap(cc)) {
            let sl = emit_strlen(src);
            if sl >= 0 { return icb_inbounds_gep_i8(src, sl, "strchr"); }
        }
        return -1;
    }
    let ch = (ap_sext64(ci_ap(cc)) & 0xFF) as u8;
    var i: i64 = 0;
    if ch == 0 { i = lcs_str.len; } else {
        // StringRef::find(char(getSExtValue()))
        i = lcs_find(lcs_str[..], ch, 0);
    }
    if i < 0 { return c_null(vals[ci].ty); }
    return icb_inbounds_gep_i8(src, c_int(T_I64, i), "strchr");
}

// optimizeStrRChr(CI, B)
fn optimize_strrchr(ci: i32) -> i32 {
    let src = cb_arg(ci, 0);
    let cv = cb_arg(ci, 1);
    let cc = if vals[cv].kind == VK_CINT && !ty_is_vector(vals[cv].ty) { cv } else { -1 };
    annotate_nonnull_noundef(ci, 0);
    if !get_constant_string_info(src, true) {
        if cc >= 0 && ap_is_zero(ci_ap(cc)) {
            let pt = ty_ptr(0);
            let it = tli_int_ty();
            let z = c_int_ty(it, 0);
            return copy_flags(ci, emit_lib_call(LF_strchr, pt, [pt, it], [src, z], false));
        }
        return -1;
    }
    let nb = (lcs_str.len + 1) as u64;
    let pt = ty_ptr(0);
    let it = tli_int_ty();
    let st = tli_sizet_ty();
    let sz = c_int_ty(st, nb);
    return copy_flags(ci, emit_lib_call(LF_memrchr, pt, [pt, it, st], [src, cv, sz], false));
}

// optimizeStrNCmp(CI, B)
fn optimize_strncmp(ci: i32) -> i32 {
    let s1 = cb_arg(ci, 0);
    let s2 = cb_arg(ci, 1);
    let size = cb_arg(ci, 2);
    let rty = vals[ci].ty;
    if s1 == s2 { return c_int_ty(rty, 0); }
    if known_non_zero_dl(size) { annotate_nonnull_noundef(ci, 0); annotate_nonnull_noundef(ci, 1); }
    if !(vals[size].kind == VK_CINT && !ty_is_vector(vals[size].ty)) { return optimize_memcmp_var_size(ci, s1, s2, size, true); }
    let length = ap_zext64(ci_ap(size));
    if length == 0 { return c_int_ty(rty, 0); }
    if length == 1 { return copy_flags(ci, emit_memcmp(s1, s2, size)); }
    let h1 = get_constant_string_info(s1, true);
    var str1: u8[>..<] = [];
    for c in lcs_str { str1.push(c); }
    let h2 = get_constant_string_info(s2, true);
    var str2: u8[>..<] = [];
    for c in lcs_str { str2.push(c); }
    if h1 && h2 {
        let n1 = if length >= str1.len as u64 { str1.len } else { length as i64 };
        let n2 = if length >= str2.len as u64 { str2.len } else { length as i64 };
        var r: i64 = 0;
        let mn = min(n1, n2);
        var i: i64 = 0;
        while i < mn && str1[i] == str2[i] { i++; }
        if i < mn { r = if str1[i] < str2[i] { -1 } else { 1 }; }
        else if n1 != n2 { r = if n1 < n2 { -1 } else { 1 }; }
        return c_int_ty_s(rty, r);
    }
    if h1 && str1.len == 0 { return icb_neg(icb_zext(icb_load(T_I8, s2, "strcmpload"), rty, ""), "", false); }
    if h2 && str2.len == 0 { return icb_zext(icb_load(T_I8, s1, "strcmpload"), rty, ""); }
    var l1 = get_string_length(s1, 8);
    if l1 != 0 { annotate_dereferenceable_bytes(ci, 0, l1); }
    var l2 = get_string_length(s2, 8);
    if l2 != 0 { annotate_dereferenceable_bytes(ci, 1, l2); }
    if !h1 && h2 {
        l2 = min(l2, length);
        if can_transform_to_memcmp_dl(ci, s1, l2) { return copy_flags(ci, emit_memcmp(s1, s2, tli_as_size_t(l2))); }
    } else if h1 && !h2 {
        l1 = min(l1, length);
        if can_transform_to_memcmp_dl(ci, s2, l1) { return copy_flags(ci, emit_memcmp(s1, s2, tli_as_size_t(l1))); }
    }
    return -1;
}
// canTransformToMemCmp(CI, Str, Len, SimplifyQuery(DL)): no context, no assumptions
fn can_transform_to_memcmp_dl(ci: i32, s: i32, len: u64) -> bool {
    if !is_only_used_in_comparison_with_zero(ci) { return false; }
    let sc = spec_cxt;
    let sa = spec_use_ac;
    spec_cxt = -1;
    spec_use_ac = false;
    spec_visited.clear();
    let d = spec_deref_aligned(s, 1, ap_u64(len, 64), 16);
    spec_cxt = sc;
    spec_use_ac = sa;
    if !d { return false; }
    if func_has_fn_attr(inst_func(ci), AK_SanitizeMemory) { return false; }
    return true;
}

// shouldOptimizeForSize(BB, PSI, BFI): without a profile summary, the function's optsize/minsize
// llvm::shouldOptimizeForSize(CI->getParent(), PSI, BFI, PGSOQueryType::IRPass) with InstCombine's PSI (the cached
// one) and BFI (only when that PSI has a profile summary)
fn lcs_opt_for_size(ci: i32) -> bool {
    let pc = psi_cached();
    return should_optimize_for_size_bb(inst_parent(ci), pc, pc && psi_has_summary);
}

// optimizeMemChr(CI, B)
fn optimize_memchr(ci: i32) -> i32 {
    let src = cb_arg(ci, 0);
    let size = cb_arg(ci, 2);
    if known_non_zero_dl(size) {
        annotate_nonnull_noundef(ci, 0);
        if is_only_used_in_equality_comparison(ci, src) { return memchr_to_char_compare(ci, size); }
    }
    var cv = cb_arg(ci, 1);
    let cc = if vals[cv].kind == VK_CINT && !ty_is_vector(vals[cv].ty) { cv } else { -1 };
    let lc = if vals[size].kind == VK_CINT && !ty_is_vector(vals[size].ty) { size } else { -1 };
    let np = c_null(vals[ci].ty);
    if lc >= 0 {
        if ap_is_zero(ci_ap(lc)) { return np; }
        if ap_is_one(ci_ap(lc)) {
            let v = icb_load(T_I8, src, "memchr.char0");
            cv = icb_trunc(cv, T_I8, "");
            let cmp = icb_icmp(P_EQ, v, cv, "memchr.char0cmp");
            return icb_select(cmp, src, np, "memchr.sel", -1);
        }
    }
    if !get_constant_string_info(src, false) { return -1; }
    var str: u8[>..<] = [];
    for c in lcs_str { str.push(c); }
    if cc >= 0 {
        // StringRef::find(char(getZExtValue()))
        let pos = lcs_find(str[..], ap_zext64(ci_ap(cc)) as u8, 0);
        if pos < 0 { return np; }
        let cmp = icb_icmp(P_ULE, size, c_int_ty(vals[size].ty, pos as u64), "memchr.cmp");
        let sp = icb_inbounds_gep_i8(src, c_int(T_I64, pos), "memchr.ptr");
        return icb_select(cmp, np, sp, "", -1);
    }
    if str.len == 0 { return np; }
    if lc >= 0 {
        let l = ap_zext64(ci_ap(lc));
        if l < str.len as u64 { str.resize(l as i64); }
    }
    let pos = lcs_find_not(str[..], str[0], 0);
    if pos < 0 || lcs_find_not(str[..], str[pos], pos) < 0 {
        let szt = vals[size].ty;
        cv = icb_trunc(cv, T_I8, "");
        var sel1 = np;
        if pos >= 0 {
            let pv = c_int_ty(szt, pos as u64);
            let sposc = c_int(T_I8, str[pos] as i64);
            let ceq = icb_icmp(P_EQ, cv, sposc, "");
            let ngt = icb_icmp(P_UGT, size, pv, "");
            let a = icb_and(ceq, ngt, "");
            let sp = icb_inbounds_gep_i8(src, pv, "");
            sel1 = icb_select(a, sp, np, "memchr.sel1", -1);
        }
        let s0 = c_int(T_I8, str[0] as i64);
        let ceq0 = icb_icmp(P_EQ, s0, cv, "");
        let nnez = icb_icmp(P_NE, size, c_int_ty(szt, 0), "");
        let a = icb_and(nnez, ceq0, "");
        return icb_select(a, src, sel1, "memchr.sel2", -1);
    }
    if lc < 0 {
        if is_only_used_in_equality_comparison(ci, src) { return memchr_to_char_compare(ci, size); }
        return -1;
    }
    if lcs_opt_for_size(ci) || str.len == 0 || !is_only_used_in_zero_equality_comparison(ci) { return -1; }
    var mx: u8 = 0;
    for c in str { if c > mx { mx = c; } }
    if !dl_fits_in_legal_integer((mx as i64) + 1) {
        var sorted: u8[>..<] = [];
        for c in str { sorted.push(c); }
        sort(sorted) { a, b => a < b };
        var ncr = 1;
        for i in 1..sorted.len { if (sorted[i] as i64) > (sorted[i - 1] as i64) + 1 { ncr++; } }
        if ncr > 2 { return -1; }
        cv = icb_trunc(cv, T_I8, "");
        var acc: i32 = -1;
        for c in sorted {
            let e = icb_icmp(P_EQ, cv, c_int(T_I8, c as i64), "");
            acc = if acc < 0 { e } else { icb_or(acc, e, "") };
        }
        return icb_cast(OP_INTTOPTR, acc, vals[ci].ty, "");
    }
    var width: i64 = 1;
    let base = max(7, mx as i64);
    while width <= base { width *= 2; }
    var bf = ap_zero(width);
    for c in str { bf = ap_set_bit(bf, c as i64); }
    let wt = ty_int(width);
    let bfc = c_int_ap(wt, bf);
    var c = icb_zext_or_trunc(cv, wt, "");
    c = icb_and(c, c_int_ty(wt, 0xFF), "");
    let bounds = icb_icmp(P_ULT, c, c_int_ty(wt, width as u64), "memchr.bounds");
    let shl = icb_shl(c_int_ty(wt, 1), c, "");
    let bits = icb_is_not_null(icb_and(shl, bfc, ""), "memchr.bits");
    return icb_cast(OP_INTTOPTR, icb_logical_and(bounds, bits, "memchr"), vals[ci].ty, "");
}
// DataLayout::fitsInLegalInteger(Width): Width <= the largest legal integer
fn dl_fits_in_legal_integer(w: i64) -> bool {
    var mx: i64 = 0;
    for x in dl_native { if x > mx { mx = x; } }
    return w <= mx;
}

// optimizeCAbs(CI, B)
fn optimize_cabs(ci: i32) -> i32 {
    let fmf = icx_fmf(ci);
    let fast = (fmf & FMF_FAST) == FMF_FAST;
    var re: i32 = -1;
    var im: i32 = -1;
    if cb_nargs(ci) == 1 {
        if !fast { return -1; }
        let o = cb_arg(ci, 0);
        re = icb_extract_value(o, [0], "real");
        im = icb_extract_value(o, [1], "imag");
    } else {
        re = cb_arg(ci, 0);
        im = cb_arg(ci, 1);
        var absop: i32 = -1;
        if vals[re].kind == VK_CFP && !ty_is_vector(vals[re].ty) {
            if cfp_parts(re).cat == FC_ZERO { absop = im; }
        } else if vals[im].kind == VK_CFP && !ty_is_vector(vals[im].ty) {
            if cfp_parts(im).cat == FC_ZERO { absop = re; }
        }
        if absop >= 0 { return copy_flags(ci, icx_unary_intrinsic_f(IID_fabs, absop, fmf, "cabs")); }
        if !fast { return -1; }
    }
    let rr = icx_fbinop(OP_FMUL, re, re, fmf, "");
    let ii = icx_fbinop(OP_FMUL, im, im, fmf, "");
    let sum = icx_fbinop(OP_FADD, rr, ii, fmf, "");
    return copy_flags(ci, icx_unary_intrinsic_f(IID_sqrt, sum, fmf, "cabs"));
}

// valueHasFloatPrecision(Val)
fn value_has_float_precision(v: i32) -> i32 {
    if is_inst_op(v, OP_FPEXT) && ty_kind(vals[op(v, 0)].ty) == TK_FLOAT { return op(v, 0); }
    if vals[v].kind == VK_CFP && !ty_is_vector(vals[v].ty) {
        let k = types[vals[v].ty].kind as i64;
        let lo, hi = fp_convert(k, TK_FLOAT, cint_lo(v), cint_hi(v));
        let blo, bhi = fp_convert(TK_FLOAT, k, lo, hi);
        let p = fp_decompose(k, cint_lo(v), cint_hi(v));
        var same = blo == cint_lo(v) && bhi == cint_hi(v);
        if p.cat == FC_NAN {
            let q1, q2 = fp_make_quiet(k, cint_lo(v), cint_hi(v));
            let r1, r2 = fp_make_quiet(k, blo, bhi);
            same = q1 == r1 && q2 == r2;
        }
        if same { return c_fp(ty_simple(TK_FLOAT), lo, hi); }
    }
    return -1;
}

// emitUnaryFloatFnCall(Op, TLI, Name, B, Attrs) / emitBinaryFloatFnCall: the name gets the type suffix
fn emit_float_fn_call(a: i32, b: i32, name0: const u8[:], attrs_l: i32) -> i32 {
    var nm: u8[>..] = [];
    nm.append(name0);
    let k = ty_kind(vals[a].ty);
    if k != TK_DOUBLE { if k == TK_FLOAT { nm.push('f'); } else { nm.push('l'); } }
    let lf = tli_lookup_name(nm);
    let t: i32 = vals[a].ty;
    var f: i32 = -1;
    if b < 0 {
        f = blc_get_or_insert(lf as i64, ty_func_of(t, [t], false), 0);
    } else {
        let bt: i32 = vals[b].ty;
        f = blc_get_or_insert(lf as i64, ty_func_of(t, [t, bt], false), 0);
        blc_infer_by_name(nm);
    }
    let c = if b < 0 { lcs_create_call(f, [a], nm) } else { lcs_create_call(f, [a, b], nm) };
    // Attrs.removeFnAttribute(Speculatable)
    let l = attrs_l;
    var sets: i32[>..<] = [];
    let n = if l == 0 { 0 } else { alists[l].n as i64 };
    for j in n {
        var s = alist_runs[alists[l].at + j];
        if j == 0 { s = aset_without(s, AK_Speculatable); }
        sets.push(s);
    }
    insts[inst_of(c)].attrs = alist_get(sets);
    insts[inst_of(c)].cc = globs[glob_of(f)].cc;
    return c;
}

// optimizeDoubleFP(CI, B, isBinary, TLI, isPrecise)
fn optimize_double_fp(ci: i32, binary: bool, precise: bool) -> i32 {
    let cf = called_function(ci);
    if ty_kind(vals[ci].ty) != TK_DOUBLE || cf < 0 { return -1; }
    if precise {
        var u = vals[ci].first_use;
        while u >= 0 {
            let us = uses[u].user;
            u = uses[u].next;
            if !is_inst_op(us, OP_FPTRUNC) || ty_kind(vals[us].ty) != TK_FLOAT { return -1; }
        }
    }
    let v0 = value_has_float_precision(cb_arg(ci, 0));
    let v1 = if binary { value_has_float_precision(cb_arg(ci, 1)) } else { -1 };
    if v0 < 0 || (binary && v1 < 0) { return -1; }
    var cname: u8[>..] = [];
    cname.append(val_name(cf));
    let intr = globs[glob_of(cf)].intrinsic != 0;
    if !intr {
        let caller = val_name(inst_func(ci));
        if ends_with(caller, "f") && caller.len == cname.len + 1 && starts_with(caller, cname) { return -1; }
    }
    let sv = icb_fmf;
    icb_fmf = icx_fmf(ci);
    var r: i32 = -1;
    let ft = ty_simple(TK_FLOAT);
    if intr {
        let id = call_iid(ci) as i64;
        r = if binary { icx_intrinsic_f(id, [ft], [v0, v1], icb_fmf, "") } else { icx_intrinsic_f(id, [ft], [v0], icb_fmf, "") };
    } else {
        r = emit_float_fn_call(v0, if binary { v1 } else { -1 }, cname, insts[inst_of(ci)].attrs);
    }
    let res = icb_cast(OP_FPEXT, r, ty_simple(TK_DOUBLE), "");
    icb_fmf = sv;
    return res;
}

// mergeSqrtToExp(CI, B)
fn merge_sqrt_to_exp(ci: i32) -> i32 {
    if (icx_fmf(ci) & FMF_REASSOC) == 0 { return -1; }
    let sf = called_function(ci);
    let arg = cb_arg(ci, 0);
    if !is_inst_op(arg, OP_CALL) || !is_fp_math_operator(arg) || (icx_fmf(arg) & FMF_REASSOC) == 0 || !has_one_use(arg) { return -1; }
    let aid = call_iid(arg);
    var alb: i64 = -1;
    let acf = called_function(arg);
    if acf >= 0 && !call_is_nobuiltin(arg) { alb = tli_get_libfunc(acf) as i64; }
    var e: i64 = -1;
    var e2: i64 = -1;
    var e10: i64 = -1;
    let slb = tli_lookup_name(val_name(sf));
    if slb >= 0 {
        if slb == LF_sqrtf { e = LF_expf; e2 = LF_exp2f; e10 = LF_exp10f; }
        else if slb == LF_sqrt { e = LF_exp; e2 = LF_exp2; e10 = LF_exp10; }
        else if slb == LF_sqrtl { e = LF_expl; e2 = LF_exp2l; e10 = LF_exp10l; }
        else { return -1; }
    } else if call_iid(ci) == IID_sqrt {
        let st = ty_kind(ty_scalar(vals[ci].ty));
        if st == TK_FLOAT { e = LF_expf; e2 = LF_exp2f; e10 = LF_exp10f; }
        else if st == TK_DOUBLE { e = LF_exp; e2 = LF_exp2; e10 = LF_exp10; }
        else { return -1; }
    } else { return -1; }
    if alb != e && alb != e2 && alb != e10 && aid != IID_exp && aid != IID_exp2 { return -1; }
    let sp = icb_pos; let sb = icb_bb; let sd = icb_dl;
    icb_set_insert_point(arg);
    let eo = op(arg, 0);
    let fm = icx_fbinop(OP_FMUL, eo, c_fp_from_f64(vals[eo].ty, 0.5), icx_fmf(ci), "merged.sqrt");
    icb_pos = sp; icb_bb = sb; icb_dl = sd;
    set_op(arg, 0, fm);
    return arg;
}

// optimizeSqrt(CI, B)
fn optimize_sqrt(ci: i32, unsafe_shrink: bool) -> i32 {
    let cf = called_function(ci);
    var ret: i32 = -1;
    if blc_is_emittable(LF_sqrtf) && (val_name(cf) == "sqrt" || call_iid(ci) == IID_sqrt) {
        ret = optimize_double_fp(ci, false, true);
    }
    let o = merge_sqrt_to_exp(ci);
    if o >= 0 { return o; }
    if (icx_fmf(ci) & FMF_FAST) != FMF_FAST { return ret; }
    let i = cb_arg(ci, 0);
    if !is_inst_op(i, OP_FMUL) || (icx_fmf(i) & FMF_FAST) != FMF_FAST { return ret; }
    let o0 = op(i, 0);
    let o1 = op(i, 1);
    var rep: i32 = -1;
    var oth: i32 = -1;
    if o0 == o1 { rep = o0; }
    else if is_inst_op(o0, OP_FMUL) && op(o0, 0) == op(o0, 1) && (icx_fmf(o0) & FMF_FAST) == FMF_FAST { rep = op(o0, 0); oth = o1; }
    else if is_inst_op(o1, OP_FMUL) && op(o1, 0) == op(o1, 1) && (icx_fmf(o1) & FMF_FAST) == FMF_FAST { rep = op(o1, 0); oth = o0; }
    if rep < 0 { return ret; }
    let fab = icx_unary_intrinsic_f(IID_fabs, rep, icx_fmf(i), "fabs");
    if oth >= 0 {
        let sq = icx_unary_intrinsic_f(IID_sqrt, oth, icx_fmf(i), "sqrt");
        return copy_flags(ci, icx_fbinop(OP_FMUL, fab, sq, icx_fmf(i), ""));
    }
    return copy_flags(ci, fab);
}

// getIntToFPVal(I2F, B, DstWidth)
fn get_int_to_fp_val(i2f: i32, dw: i64) -> i32 {
    if is_inst_op(i2f, OP_SITOFP) || is_inst_op(i2f, OP_UITOFP) {
        let o = op(i2f, 0);
        let bw = ty_scalar_bits(vals[o].ty);
        if bw < dw || (bw == dw && iop(i2f) == OP_SITOFP) {
            let it = ty_with_new_bits(vals[o].ty, dw);
            return if iop(i2f) == OP_SITOFP { icb_sext(o, it, "") } else { icb_zext(o, it, "") };
        }
    }
    return -1;
}

// optimizeExp2(CI, B)
fn optimize_exp2(ci: i32, unsafe_shrink: bool) -> i32 {
    let cf = called_function(ci);
    var ret: i32 = -1;
    if unsafe_shrink && val_name(cf) == "exp2" && lcs_has_float_version(ci) { ret = optimize_double_fp(ci, false, true); }
    let ui = globs[glob_of(cf)].intrinsic != 0;
    let ty: i32 = vals[ci].ty;
    if !ui && ty_is_vector(ty) { return ret; }
    let o = cb_arg(ci, 0);
    if (is_inst_op(o, OP_SITOFP) || is_inst_op(o, OP_UITOFP)) && (ui || blc_has_float_fn(ty, LF_ldexp, LF_ldexpf, LF_ldexpl)) {
        let e = get_int_to_fp_val(o, tli_int_bits());
        if e >= 0 {
            let one = c_fp_from_f64(ty, 1.0);
            if ui { return copy_flags(ci, icx_intrinsic_f(IID_ldexp, [ty, vals[e].ty as i32], [one, e], icx_fmf(ci), "")); }
            let sv = icb_fmf;
            icb_fmf = icx_fmf(ci);
            let lf = blc_get_float_fn(ty, LF_ldexp, LF_ldexpf, LF_ldexpl);
            var nm: u8[>..] = [];
            nm.append(tli_name(lf));
            let f = blc_get_or_insert(lf, ty_func_of(ty, [ty, vals[e].ty as i32], false), 0);
            blc_infer_by_name(nm);
            let c = lcs_create_call(f, [one, e], nm);
            insts[inst_of(c)].cc = globs[glob_of(f)].cc;
            icb_fmf = sv;
            return copy_flags(ci, c);
        }
    }
    return ret;
}

// optimizeFMinFMax(CI, B, IID)
fn optimize_fmin_fmax(ci: i32, id: i64) -> i32 {
    let fmf = icx_fmf(ci) | FMF_NSZ;
    return copy_flags(ci, icx_binary_intrinsic_f(id, cb_arg(ci, 0), cb_arg(ci, 1), fmf, ""));
}

// optimizeMemRChr(CI, B)
fn optimize_memrchr(ci: i32) -> i32 {
    let src = cb_arg(ci, 0);
    let size = cb_arg(ci, 2);
    annotate_nonnull_and_dereferenceable(ci, 0, -1, size);
    var cv = cb_arg(ci, 1);
    let lc = if vals[size].kind == VK_CINT && !ty_is_vector(vals[size].ty) { size } else { -1 };
    let np = c_null(vals[ci].ty);
    if lc >= 0 {
        if ap_is_zero(ci_ap(lc)) { return np; }
        if ap_is_one(ci_ap(lc)) {
            let v = icb_load(T_I8, src, "memrchr.char0");
            cv = icb_trunc(cv, T_I8, "");
            let cmp = icb_icmp(P_EQ, v, cv, "memrchr.char0cmp");
            return icb_select(cmp, src, np, "memrchr.sel", -1);
        }
    }
    if !get_constant_string_info(src, false) { return -1; }
    var str: u8[>..<] = [];
    for c in lcs_str { str.push(c); }
    if str.len == 0 { return np; }
    var endoff: u64 = 0xFFFFFFFFFFFFFFFF;
    if lc >= 0 {
        endoff = ap_zext64(ci_ap(lc));
        if (str.len as u64) < endoff { return -1; }
    }
    if vals[cv].kind == VK_CINT && !ty_is_vector(vals[cv].ty) {
        let ch = ap_zext64(ci_ap(cv)) as u8;
        var i: i64 = if endoff < str.len as u64 { endoff as i64 } else { str.len };
        var pos: i64 = -1;
        while i != 0 { i--; if str[i] == ch { pos = i; break; } }
        if pos < 0 { return np; }
        if lc >= 0 { return icb_inbounds_gep_i8(src, c_int(T_I64, pos), ""); }
        if lcs_find(str[..], str[pos], 0) == pos {
            let cmp = icb_icmp(P_ULE, size, c_int_ty(vals[size].ty, pos as u64), "memrchr.cmp");
            let sp = icb_inbounds_gep_i8(src, c_int(T_I64, pos), "memrchr.ptr_plus");
            return icb_select(cmp, np, sp, "memrchr.sel", -1);
        }
    }
    if endoff < str.len as u64 { str.resize(endoff as i64); }
    if lcs_find_not(str[..], str[0], 0) >= 0 { return -1; }
    let szt = vals[size].ty;
    let nnez = icb_icmp(P_NE, size, c_int_ty(szt, 0), "");
    cv = icb_trunc(cv, T_I8, "");
    let ceq = icb_icmp(P_EQ, c_int(T_I8, str[0] as i64), cv, "");
    let a = icb_logical_and(nnez, ceq, "");
    let sm1 = icb_sub(size, c_int_ty(szt, 1), "");
    let sp = icb_inbounds_gep_i8(src, sm1, "memrchr.ptr_plus");
    return icb_select(a, sp, np, "memrchr.sel", -1);
}

// optimizeTrigInversionPairs(CI, B)
fn optimize_trig_inversion_pairs(ci: i32, unsafe_shrink: bool) -> i32 {
    let cf = called_function(ci);
    var ret: i32 = -1;
    let nm = val_name(cf);
    if unsafe_shrink && (nm == "tan" || nm == "atanh" || nm == "sinh" || nm == "cosh" || nm == "asinh") && lcs_has_float_version(ci) {
        ret = optimize_double_fp(ci, false, true);
    }
    let opc = cb_arg(ci, 0);
    if !is_inst_op(opc, OP_CALL) { return ret; }
    if (icx_fmf(ci) & FMF_FAST) != FMF_FAST || !is_fp_math_operator(opc) || (icx_fmf(opc) & FMF_FAST) != FMF_FAST { return ret; }
    let f = called_function(opc);
    if f < 0 { return ret; }
    let flf = tli_lookup_name(val_name(f));
    if flf < 0 || !blc_is_emittable(flf as i64) { return ret; }
    let names: const u8[:][] = ["tan", "atanh", "sinh", "cosh", "tanf", "atanhf", "sinhf", "coshf", "tanl", "atanhl", "sinhl",
                                "coshl", "asinh", "asinhf", "asinhl"];
    let invs: const u8[:][] = ["atan", "tanh", "asinh", "acosh", "atanf", "tanhf", "asinhf", "acoshf", "atanl", "tanhl",
                               "asinhl", "acoshl", "sinh", "sinhf", "sinhl"];
    var inv: i64 = -1;
    for k in names.len { if names[k] == val_name(cf) { inv = tli_lookup_name(invs[k]) as i64; } }
    if flf as i64 == inv { ret = cb_arg(opc, 0); }
    return ret;
}

// convertStrToInt(CI, Str, EndPtr, Base, AsSigned, B); the string is in lcs_str
fn convert_str_to_int(ci: i32, endptr: i32, base0: i64, signed: bool) -> i32 {
    var base = base0;
    if base < 2 || base > 36 { if base != 0 { return -1; } }
    var str: u8[>..<] = [];
    for c in lcs_str { str.push(c); }
    var off: i64 = 0;
    var start: i64 = 0;
    fn is_space(c: u8) -> bool { c == ' ' || c == 9 || c == 10 || c == 11 || c == 12 || c == 13 }
    while off != str.len {
        if !is_space(str[off]) { start = off; break; }
        off++;
    }
    if off == str.len { return -1; }
    var s = start;
    let neg = str[s] == '-';
    if str[s] == '-' || str[s] == '+' {
        s++;
        if s == str.len { return -1; }
        off++;
    }
    let rty = vals[ci].ty;
    let nb = ty_bits(rty);
    var mx: u64 = if signed && neg { 1 } else { 0 };
    if signed { mx += ((1 as u64) << (nb - 1) as u64) - 1; } else { mx += if nb >= 64 { 0xFFFFFFFFFFFFFFFF } else { ((1 as u64) << nb as u64) - 1 }; }
    let len = str.len - s;
    if len > 1 {
        if str[s] == '0' {
            let c1 = str[s + 1];
            if c1 == 'x' || c1 == 'X' {
                if len == 2 || (base != 0 && base != 16) { return -1; }
                s += 2;
                off += 2;
                base = 16;
            } else if base == 0 { base = 8; }
        } else if base == 0 { base = 10; }
    } else if base == 0 { base = 10; }
    var result: u64 = 0;
    for i in s..str.len {
        var d = str[i] as u64;
        if d >= '0' as u64 && d <= '9' as u64 { d = d - '0' as u64; }
        else {
            if d >= 'a' as u64 && d <= 'z' as u64 { d = d - 32; }
            if d >= 'A' as u64 && d <= 'Z' as u64 { d = d - 'A' as u64 + 10; } else { return -1; }
        }
        if d >= base as u64 { return -1; }
        // SaturatingMultiplyAdd(Result, Base, DigVal, &Overflow)
        let lo, hi = ap_mul64(result, base as u64);
        if hi != 0 { return -1; }
        let r2 = lo + d;
        if r2 < lo { return -1; }
        result = r2;
        if result > mx { return -1; }
    }
    if endptr >= 0 {
        let o = c_int(T_I64, (off + (str.len - s)) as i64);
        let se = icb_inbounds_gep_i8(cb_arg(ci, 0), o, "endptr");
        icb_aligned_store(se, endptr, dl_align(vals[se].ty, true));
    }
    if neg {
        result = ~result + 1;
        if !signed && nb < 64 { result &= ((1 as u64) << nb as u64) - 1; }
    }
    return c_int_ty(rty, result);
}
// optimizeAtoi(CI, B)
fn optimize_atoi(ci: i32) -> i32 {
    if !get_constant_string_info(cb_arg(ci, 0), true) { return -1; }
    return convert_str_to_int(ci, -1, 10, true);
}
// optimizeStrToInt(CI, B, AsSigned)
fn optimize_str_to_int(ci: i32, signed: bool) -> i32 {
    var ep = cb_arg(ci, 1);
    if vals[ep].kind == VK_CNULL {
        cs_add_param_attr(ci, 0, attr_int(AK_Captures, 0));
        ep = -1;
    } else if !known_non_zero_dl(ep) { return -1; }
    if !get_constant_string_info(cb_arg(ci, 0), true) { return -1; }
    let b = cb_arg(ci, 2);
    if vals[b].kind == VK_CINT && !ty_is_vector(vals[b].ty) { return convert_str_to_int(ci, ep, ap_sext64(ci_ap(b)), signed); }
    return -1;
}
