// ExpandVectorPredication: the llvm.vp.* lowering PreISelIntrinsicLowering runs (expandVectorPredicationIntrinsic).
// Port of llvm/lib/CodeGen/ExpandVectorPredication.cpp, with the VPIntrinsic queries of llvm/lib/IR/IntrinsicInst.cpp
// (getMaskParamPos, getVectorLengthParamPos, getStaticVectorLength, canIgnoreVectorLengthParam, the functional
// opcode / intrinsic / constrained-intrinsic maps from gen_vp.goose, VPCmpIntrinsic::getPredicate) and
// getReductionIdentity (llvm/lib/Transforms/Utils/LoopUtils.cpp).
//
// X86 keeps TargetTransformInfo's default VP legalization (EVL Discard, operation Convert);
// -expandvp-override-evl-transform / -expandvp-override-mask-transform replace it (both, once either is given).
import std;
import ir;
import irutil;
import instinfo;
import calls;
import flags;
import datalayout;
import constfold;
import cfold;
import intrinsics;
import autoupgrade;
import gen_iids;
import gen_attrs;
import gen_vp;
import instsimplify;
import speculate;
import vecutils;
import apfloat;
import fpu;
import ic_calls;
import sroa;

let VPL_LEGAL = 0;
let VPL_DISCARD = 1;
let VPL_CONVERT = 2;
// VPExpansionDetails
let VPX_UNCHANGED = 0;
let VPX_UPDATED = 1;
let VPX_REPLACED = 2;

fn evp_np(what: const u8[:]) { fatal(str("pre-isel-intrinsic-lowering: ExpandVectorPredication: ", what, " is not ported yet")); }

// the gen_vp.goose row of a VP intrinsic, -1 if it is none
fn evp_row(id: i64) -> i64 {
    for x, k in VP_IID { if x == id { return k as i64; } }
    return -1;
}
fn evp_is_vp(id: i64) -> bool { id != 0 && evp_row(id) >= 0 }
fn evp_mask_pos(vpi: i32) -> i64 { VP_MASK_POS[evp_row(inst_iid(vpi) as i64)] }
fn evp_evl_pos(vpi: i32) -> i64 { VP_EVL_POS[evp_row(inst_iid(vpi) as i64)] }
fn evp_func_opc(vpi: i32) -> i64 { VP_FUNC_OPC[evp_row(inst_iid(vpi) as i64)] }
fn evp_func_iid(vpi: i32) -> i64 { VP_FUNC_IID[evp_row(inst_iid(vpi) as i64)] }
fn evp_cfp_iid(vpi: i32) -> i64 { VP_CFP_IID[evp_row(inst_iid(vpi) as i64)] }
fn evp_mask(vpi: i32) -> i32 { let p = evp_mask_pos(vpi); if p < 0 { -1 } else { cb_arg(vpi, p) } }
fn evp_evl(vpi: i32) -> i32 { let p = evp_evl_pos(vpi); if p < 0 { -1 } else { cb_arg(vpi, p) } }

fn evp_is_reduction(id: i64) -> bool {
    id == IID_vp_reduce_add || id == IID_vp_reduce_mul || id == IID_vp_reduce_and || id == IID_vp_reduce_or ||
    id == IID_vp_reduce_xor || id == IID_vp_reduce_smax || id == IID_vp_reduce_smin || id == IID_vp_reduce_umax ||
    id == IID_vp_reduce_umin || id == IID_vp_reduce_fmax || id == IID_vp_reduce_fmin ||
    id == IID_vp_reduce_fmaximum || id == IID_vp_reduce_fminimum || id == IID_vp_reduce_fadd ||
    id == IID_vp_reduce_fmul
}
// VPCastIntrinsic::isVPCast: a functional opcode that is a cast
fn evp_is_cast(vpi: i32) -> bool {
    let o = evp_func_opc(vpi);
    return o == OP_TRUNC || o == OP_ZEXT || o == OP_SEXT || o == OP_FPTOUI || o == OP_FPTOSI || o == OP_UITOFP ||
           o == OP_SITOFP || o == OP_FPTRUNC || o == OP_FPEXT || o == OP_PTRTOINT || o == OP_INTTOPTR ||
           o == OP_BITCAST || o == OP_ADDRSPACECAST;
}

// getStaticVectorLength: (known minimum, scalable) of the mask, or of the result for vp.merge / vp.select
fn evp_static_vl(vpi: i32) -> i64, bool {
    let m = evp_mask(vpi);
    let t = if m < 0 { vals[vpi].ty as i32 } else { vals[m].ty as i32 };
    return ty_count(t), types[t].kind == TK_SVEC;
}
fn evp_is_vscale(v: i32) -> bool { is_inst(v) && iop(v) == OP_CALL && inst_iid(v) == IID_vscale }

// canIgnoreVectorLengthParam
fn evp_can_ignore_evl(vpi: i32) -> bool {
    let n, scalable = evp_static_vl(vpi);
    let vl = evp_evl(vpi);
    if vl < 0 { return true; }
    if scalable {
        // m_Mul(m_VScale(), m_ConstantInt(VScaleFactor))
        if is_inst(vl) && iop(vl) == OP_MUL && evp_is_vscale(op(vl, 0)) && is_cint(op(vl, 1)) &&
           ty_bits(vals[op(vl, 1)].ty as i32) <= 64 {
            return cint_lo(op(vl, 1)) >= n as u64;
        }
        return n == 1 && evp_is_vscale(vl);
    }
    if !is_cint(vl) { return false; }
    if ty_bits(vals[vl].ty as i32) > 64 { evp_np("an EVL wider than 64 bits"); }
    return cint_lo(vl) >= n as u64;
}

// isAllTrueMask
fn evp_is_all_true_mask(m: i32) -> bool {
    let s = get_splat_value_v(m);
    return s >= 0 && is_constant(s) && is_cint(s) && ap_is_all_ones(ci_ap(s));
}

// maySpeculateLanes
fn evp_may_speculate_lanes(vpi: i32) -> bool {
    let id = inst_iid(vpi) as i64;
    if evp_is_reduction(id) { return false; }
    let fid = evp_func_iid(vpi);
    if fid != 0 {
        // Intrinsic::getFnAttributes(Ctx, ID).hasAttribute(Speculatable)
        return aset_has(alist_fn(intr_attributes(fid, insts[inst_of(vpi)].ty2)), AK_Speculatable);
    }
    let o = evp_func_opc(vpi);
    if o >= 0 {
        // isSafeToSpeculativelyExecuteWithOpcode(Opc, &VPI): a load needs a LoadInst
        if o == OP_LOAD { return false; }
        return spec_safe_opc(o, vpi, -1, false, true);
    }
    return false;
}

// FPMathOperator flags of the VP call (0 if it is none)
fn evp_fmf(vpi: i32) -> u8 { if is_fp_math_operator(vpi) { insts[inst_of(vpi)].fmf } else { 0 } }

// transferDecorations(NewVal, VPI)
fn evp_transfer_decorations(nv: i32, vpi: i32) {
    if !is_inst(nv) || !is_fp_math_operator(nv) { return; }
    if !is_fp_math_operator(vpi) { return; }
    insts[inst_of(nv)].fmf = insts[inst_of(vpi)].fmf;
}
// replaceOperation(NewOp, OldOp)
fn evp_replace(nv: i32, vpi: i32) {
    evp_transfer_decorations(nv, vpi);
    if is_inst(nv) && vals[nv].name < 0 && vals[vpi].name >= 0 {
        var nm: u8[>..] = [];
        nm.append(sbytes(vals[vpi].name));
        set_name(vpi, "");
        set_name(nv, nm);
    }
    rauw(vpi, nv);
    inst_erase_from_parent(vpi);
}

// IRBuilder helpers (ConstantFolder)
fn evp_binop(o: i64, a: i32, b: i32) -> i32 { irb_binop(o, a, b, "", false) }
fn evp_select(c: i32, a: i32, b: i32) -> i32 {
    if is_constant(c) && is_constant(a) && is_constant(b) {
        let r = cf_select(c, a, b);
        if r >= 0 { return r; }
    }
    return irb_insert(create_inst(OP_SELECT, vals[a].ty as i32, [c, a, b]), "", false);
}
fn evp_cmp(p: i64, a: i32, b: i32) -> i32 {
    if is_constant(a) && is_constant(b) {
        let r = cf_compare(p, a, b);
        if r >= 0 { return r; }
    }
    let t = vals[a].ty as i32;
    let rt = if ty_is_vector(t) { ty_vector(T_I1, ty_count(t), types[t].kind == TK_SVEC) } else { T_I1 };
    let o = if p < 32 { OP_FCMP } else { OP_ICMP };
    let c = create_inst(o, rt, [a, b]);
    insts[inst_of(c)].pred = p as u8;
    return irb_insert(c, "", false);
}
// CreateVectorSplat(EC, V, "")
fn evp_splat(n: i64, scalable: bool, v: i32) -> i32 {
    let vt = ty_vector(vals[v].ty as i32, n, scalable);
    if scalable {
        if !is_constant(v) { evp_np("a scalable splat of a non-constant"); }
        return c_splat(vt, v);
    }
    let ins = irb_insertelement(c_poison(vt), v, c_int(T_I64, 0), ".splatinsert");
    var zeros: i32[>..<] = [];
    for k in n { zeros.push(0); }
    return irb_shuffle(ins, -1, zeros, ".splat", true);
}
// CreateIntrinsic(ID, Types, Args) / CreateUnaryIntrinsic / CreateBinaryIntrinsic (no folding)
fn evp_intrinsic(id: i64, ov: const i32[:], argsv: const i32[:]) -> i32 {
    let none: i32[0] = [];
    return irb_intrinsic_call(id, ov, argsv, none[..]);
}

// convertEVLToMask(Builder, EVLParam, ElemCount)
fn evp_evl_to_mask(evl: i32, n: i64, scalable: bool) -> i32 {
    if scalable {
        let bt = ty_vector(T_I1, n, true);
        let z = c_int(T_I32, 0);
        let et = vals[evl].ty as i32;
        return evp_intrinsic(IID_get_active_lane_mask, [bt, et], [z, evl]);
    }
    let lt = vals[evl].ty as i32;
    let spl = evp_splat(n, false, evl);
    // CreateStepVector of a fixed vector: <0, 1, ..., n-1>
    var idx: i32[>..<] = [];
    for k in n { idx.push(c_int(lt, k)); }
    let iv = c_aggregate(ty_vector(lt, n, false), idx);
    return evp_cmp(P_ULT, iv, spl);
}

// discardEVLParameter
fn evp_discard_evl(vpi: i32) -> bool {
    if evp_can_ignore_evl(vpi) { return false; }
    let vl = evp_evl(vpi);
    if vl < 0 { return false; }
    let n, scalable = evp_static_vl(vpi);
    var mx: i32 = -1;
    if scalable {
        irb_set_before(vpi);
        let fc = c_int(T_I32, n);
        let vs = evp_intrinsic(IID_vscale, [T_I32], []);
        set_name(vs, "vscale");
        mx = irb_binop(OP_MUL, vs, fc, "scalable_size", true);
        if is_inst(mx) { insts[inst_of(mx)].flags = FL_NUW; }
    } else {
        mx = c_int(T_I32, n);
    }
    set_op(vpi, evp_evl_pos(vpi), mx);
    return true;
}

// foldEVLIntoMask
fn evp_fold_evl_into_mask(vpi: i32) -> bool {
    irb_set_before(vpi);
    if evp_can_ignore_evl(vpi) { return false; }
    let id = inst_iid(vpi) as i64;
    var om = evp_mask(vpi);
    if om < 0 { om = cb_arg(vpi, 0); }
    let ovl = evp_evl(vpi);
    let n, scalable = evp_static_vl(vpi);
    let vlm = evp_evl_to_mask(ovl, n, scalable);
    let nm = evp_binop(OP_AND, vlm, om);
    if id == IID_vp_merge || id == IID_vp_select { set_op(vpi, 0, nm); } else { set_op(vpi, evp_mask_pos(vpi), nm); }
    evp_discard_evl(vpi);
    return true;
}

// expandPredicationInBinaryOperator
fn evp_expand_binop(vpi: i32) -> bool {
    let o = evp_func_opc(vpi);
    let a = cb_arg(vpi, 0);
    var b = cb_arg(vpi, 1);
    let m = evp_mask(vpi);
    if m >= 0 && !evp_is_all_true_mask(m) {
        if o == OP_UDIV || o == OP_SDIV || o == OP_UREM || o == OP_SREM {
            // getSafeDivisor
            let t = vals[vpi].ty as i32;
            let one = c_int(ty_scalar(t), 1);
            let sd = if ty_is_vector(t) { c_splat(t, one) } else { one };
            b = evp_select(m, b, sd);
        }
    }
    evp_replace(evp_binop(o, a, b), vpi);
    return true;
}

// the leading (non mask / EVL) arguments
fn evp_leading_args(vpi: i32, out: i32[>..<]&) { for k in cb_nargs(vpi) - 2 { out.push(cb_arg(vpi, k)); } }

// expandPredicationToIntCall
fn evp_expand_to_int_call(vpi: i32) -> bool {
    let fid = evp_func_iid(vpi);
    if fid == 0 { return false; }
    var args: i32[>..<] = [];
    evp_leading_args(vpi, args);
    evp_replace(evp_intrinsic(fid, [vals[vpi].ty as i32], args), vpi);
    return true;
}

// expandPredicationToFPCall(Builder, VPI, UnpredicatedIntrinsicID)
fn evp_expand_to_fp_call(vpi: i32, uid: i64) -> bool {
    let rt = vals[vpi].ty as i32;
    if uid == IID_fabs || uid == IID_copysign || uid == IID_sqrt || uid == IID_maxnum || uid == IID_minnum ||
       uid == IID_maximum || uid == IID_minimum || uid == IID_ceil || uid == IID_floor || uid == IID_round ||
       uid == IID_roundeven || uid == IID_trunc || uid == IID_rint || uid == IID_nearbyint || uid == IID_lrint ||
       uid == IID_llrint || uid == IID_is_fpclass {
        var args: i32[>..<] = [];
        evp_leading_args(vpi, args);
        // CreateIntrinsic(RetTy, ID, Args): the overloaded types follow from the signature
        var nv: i32 = -1;
        if uid == IID_lrint || uid == IID_llrint { nv = evp_intrinsic(uid, [rt, vals[args[0]].ty as i32], args); }
        else if uid == IID_is_fpclass { nv = evp_intrinsic(uid, [vals[args[0]].ty as i32], args); }
        else { nv = evp_intrinsic(uid, [rt], args); }
        evp_replace(nv, vpi);
        return true;
    }
    if uid == IID_fma || uid == IID_fmuladd {
        let nv = evp_intrinsic(uid, [rt], [cb_arg(vpi, 0), cb_arg(vpi, 1), cb_arg(vpi, 2)]);
        evp_replace(nv, vpi);
        return true;
    }
    if uid == IID_experimental_constrained_fma || uid == IID_experimental_constrained_fmuladd {
        evp_np("constrained FP calls (CreateConstrainedFPCall)");
    }
    return false;
}

// getReductionIdentity(RdxID, Ty, FMF)
fn evp_reduction_identity(rid: i64, t: i32, fmf: u8) -> i32 {
    if rid == IID_vector_reduce_add || rid == IID_vector_reduce_mul || rid == IID_vector_reduce_or ||
       rid == IID_vector_reduce_xor || rid == IID_vector_reduce_and || rid == IID_vector_reduce_fadd ||
       rid == IID_vector_reduce_fmul {
        let o = vu_arith_reduction_instruction(rid as i32);
        if o == OP_FADD && (fmf & FMF_NSZ) != 0 { return c_null(t); }
        return binop_identity(o, t, false);
    }
    if rid == IID_vector_reduce_umax || rid == IID_vector_reduce_umin || rid == IID_vector_reduce_smin ||
       rid == IID_vector_reduce_smax {
        // ConstantExpr::getIntrinsicIdentity(getMinMaxReductionIntrinsicOp(RdxID), Ty)
        let sid = vu_minmax_reduction_op(rid as i32);
        let bits = ty_bits(ty_scalar(t));
        if sid == IID_umax { return c_null(t); }
        if sid == IID_umin { return c_all_ones(t); }
        if sid == IID_smax { return ap_to_cint(t, ap_smin_val(bits)); }
        return ap_to_cint(t, ap_smax_val(bits));
    }
    let neg = rid == IID_vector_reduce_fmax || rid == IID_vector_reduce_fmaximum;
    let nan_prop = rid == IID_vector_reduce_fminimum || rid == IID_vector_reduce_fmaximum;
    let k = fp_kind_ty(t);
    let lo, hi = evp_fp_identity_bits(k, fmf, nan_prop);
    if neg { let nl, nh = fp_neg_bits(k, lo, hi); return c_fp_bits_ty(t, nl, nh); }
    return c_fp_bits_ty(t, lo, hi);
}
// QNaN unless nnan or NaN-propagating, else infinity unless ninf, else the largest finite value
fn evp_fp_identity_bits(k: i64, fmf: u8, nan_prop: bool) -> u64, u64 {
    if (fmf & FMF_NNAN) == 0 && !nan_prop { return fp_default_nan(k); }
    if (fmf & FMF_NINF) == 0 { return fp_encode(k, false, 0, 0, 0, true); }
    return ic::fp_largest_bits(k);
}

// expandPredicationInReduction
fn evp_expand_reduction(vpi: i32) -> bool {
    let id = inst_iid(vpi) as i64;
    let m = evp_mask(vpi);
    var red = cb_arg(vpi, 1);   // getVectorParamPos
    let rid = evp_func_iid(vpi);
    if m >= 0 && !evp_is_all_true_mask(m) {
        let ne = evp_reduction_identity(rid, vals[vpi].ty as i32, evp_fmf(vpi));
        let rt = vals[red].ty as i32;
        let nvec = evp_splat(ty_count(rt), types[rt].kind == TK_SVEC, ne);
        red = evp_select(m, red, nvec);
    }
    let start = cb_arg(vpi, 0);  // getStartParamPos
    var r: i32 = -1;
    if id == IID_vp_reduce_add || id == IID_vp_reduce_mul || id == IID_vp_reduce_and || id == IID_vp_reduce_or ||
       id == IID_vp_reduce_xor {
        let o = vu_arith_reduction_instruction(rid as i32);
        r = evp_intrinsic(rid, [vals[red].ty as i32], [red]);
        r = evp_binop(o, r, start);
    } else if id == IID_vp_reduce_fadd || id == IID_vp_reduce_fmul {
        // CreateFAddReduce / CreateFMulReduce(Acc, Src)
        r = evp_intrinsic(rid, [vals[red].ty as i32], [start, red]);
    } else {
        let sid = vu_minmax_reduction_op(rid as i32) as i64;
        r = evp_intrinsic(rid, [vals[red].ty as i32], [red]);
        evp_transfer_decorations(r, vpi);
        r = evp_intrinsic(sid, [vals[r].ty as i32], [r, start]);
    }
    evp_replace(r, vpi);
    return true;
}

// expandPredicationToCastIntrinsic
fn evp_expand_cast(vpi: i32) -> bool {
    evp_replace(irb_cast(evp_func_opc(vpi), cb_arg(vpi, 0), vals[vpi].ty as i32, "", false), vpi);
    return true;
}

// VPIntrinsic::getPointerAlignment (MaybeAlign: 0 = none)
fn evp_ptr_align(vpi: i32, pos: i64) -> i64 {
    let a = aset_find(alist_param(insts[inst_of(vpi)].attrs, pos), AK_Alignment);
    return if a < 0 { 0 } else { attrs[a].i1 as i64 };
}
fn evp_masked_call(id: i64, ov: const i32[:], argsv: const i32[:], align_pos: i64, al: i64) -> i32 {
    var pattrs: i32[>..<] = [];
    for k in align_pos { pattrs.push(0); }
    pattrs.push(align_attr_set(al));
    return irb_intrinsic_call(id, ov, argsv, pattrs);
}

// expandPredicationInMemoryIntrinsic
fn evp_expand_memory(vpi: i32) -> bool {
    let id = inst_iid(vpi) as i64;
    let m = evp_mask(vpi);
    let unmasked = evp_is_all_true_mask(m);
    var nv: i32 = -1;
    if id == IID_vp_store {
        let data = cb_arg(vpi, 0);
        let p = cb_arg(vpi, 1);
        let al = evp_ptr_align(vpi, 1);
        if unmasked {
            nv = irb_store(data, p, if al > 0 { al } else { dl_align(vals[data].ty as i32, true) }, false);
        } else {
            nv = evp_masked_call(IID_masked_store, [vals[data].ty as i32, vals[p].ty as i32], [data, p, m], 1,
                                 if al > 0 { al } else { 1 });
        }
    } else if id == IID_vp_load {
        let p = cb_arg(vpi, 0);
        let al = evp_ptr_align(vpi, 0);
        let t = vals[vpi].ty as i32;
        if unmasked {
            nv = irb_load(t, p, if al > 0 { al } else { dl_align(t, true) }, false, "", false);
        } else {
            let pz = c_poison(t);
            let pt = vals[p].ty as i32;
            nv = evp_masked_call(IID_masked_load, [t, pt], [p, m, pz], 0, if al > 0 { al } else { 1 });
        }
    } else if id == IID_vp_scatter {
        let data = cb_arg(vpi, 0);
        let p = cb_arg(vpi, 1);
        var al = evp_ptr_align(vpi, 1);
        if al == 0 { al = dl_align(ty_scalar(vals[data].ty as i32), false); }
        nv = evp_masked_call(IID_masked_scatter, [vals[data].ty as i32, vals[p].ty as i32], [data, p, m], 1, al);
    } else if id == IID_vp_gather {
        let p = cb_arg(vpi, 0);
        let t = vals[vpi].ty as i32;
        var al = evp_ptr_align(vpi, 0);
        if al == 0 { al = dl_align(ty_scalar(t), false); }
        let pz = c_poison(t);
        let pt = vals[p].ty as i32;
        nv = evp_masked_call(IID_masked_gather, [t, pt], [p, m, pz], 0, al);
    }
    evp_replace(nv, vpi);
    return true;
}

// VPCmpIntrinsic::getPredicate: the metadata string argument
fn evp_cmp_pred(vpi: i32) -> i64 {
    let a = cb_arg(vpi, 2);
    if !(vals[a].kind == VK_MDVAL && mds[vals[a].sub].kind == MK_STRING) { evp_np("a vp.cmp predicate that is no metadata string"); }
    let s = sbytes(mds[vals[a].sub].extra);
    if inst_iid(vpi) == IID_vp_fcmp {
        let p = cf_fcmp_pred_name(s);
        if p < 0 || p == 0 || p == 15 { evp_np("an invalid vp.fcmp predicate"); }
        return p;
    }
    let names: const u8[:][] = ["eq", "ne", "ugt", "uge", "ult", "ule", "sgt", "sge", "slt", "sle"];
    for x, i in names { if x == s { return 32 + i as i64; } }
    evp_np("an invalid vp.icmp predicate");
    return -1;
}

// expandPredication(VPI)
fn evp_expand_predication(vpi: i32) -> bool {
    irb_set_before(vpi);
    irb_set_prefix("");
    let id = inst_iid(vpi) as i64;
    let o = evp_func_opc(vpi);
    if o >= 0 && is_binary_op(o) { return evp_expand_binop(vpi); }
    if evp_is_reduction(id) { return evp_expand_reduction(vpi); }
    if id == IID_vp_fcmp || id == IID_vp_icmp {
        evp_replace(evp_cmp(evp_cmp_pred(vpi), cb_arg(vpi, 0), cb_arg(vpi, 1)), vpi);
        return true;
    }
    if evp_is_cast(vpi) { return evp_expand_cast(vpi); }
    if id == IID_vp_fneg {
        let a = cb_arg(vpi, 0);
        var nv: i32 = -1;
        if is_constant(a) { nv = cf_fold_unary(OP_FNEG, a); }
        if nv < 0 { nv = irb_insert(create_inst(OP_FNEG, vals[a].ty as i32, [a]), "", false); }
        evp_replace(nv, vpi);
        return true;
    }
    if id == IID_vp_select || id == IID_vp_merge {
        evp_replace(evp_select(cb_arg(vpi, 0), cb_arg(vpi, 1), cb_arg(vpi, 2)), vpi);
        return true;
    }
    if id == IID_vp_abs || id == IID_vp_smax || id == IID_vp_smin || id == IID_vp_umax || id == IID_vp_umin ||
       id == IID_vp_bswap || id == IID_vp_bitreverse || id == IID_vp_ctpop || id == IID_vp_ctlz || id == IID_vp_cttz ||
       id == IID_vp_sadd_sat || id == IID_vp_uadd_sat || id == IID_vp_ssub_sat || id == IID_vp_usub_sat ||
       id == IID_vp_fshl || id == IID_vp_fshr {
        return evp_expand_to_int_call(vpi);
    }
    if id == IID_vp_fabs || id == IID_vp_copysign || id == IID_vp_sqrt || id == IID_vp_maxnum || id == IID_vp_minnum ||
       id == IID_vp_maximum || id == IID_vp_minimum || id == IID_vp_ceil || id == IID_vp_floor || id == IID_vp_round ||
       id == IID_vp_roundeven || id == IID_vp_roundtozero || id == IID_vp_rint || id == IID_vp_nearbyint ||
       id == IID_vp_lrint || id == IID_vp_llrint || id == IID_vp_fma || id == IID_vp_fmuladd || id == IID_vp_is_fpclass {
        return evp_expand_to_fp_call(vpi, evp_func_iid(vpi));
    }
    if id == IID_vp_load || id == IID_vp_store || id == IID_vp_gather || id == IID_vp_scatter {
        return evp_expand_memory(vpi);
    }
    let cid = evp_cfp_iid(vpi);
    if cid != 0 && evp_expand_to_fp_call(vpi, cid) { return true; }
    return false;
}

// parseOverrideOption
fn evp_parse_override(name: const u8[:]) -> i64 {
    let s = if flag_given(name) { flag_str(name) } else { "" };
    if s == "Legal" { return VPL_LEGAL; }
    if s == "Discard" { return VPL_DISCARD; }
    if s == "Convert" { return VPL_CONVERT; }
    // StringSwitch without a Default: an unknown text is undefined in LLVM
    fatal(str("-", name, ": unknown VP legalization '", s, "'"));
    return VPL_LEGAL;
}

// CachingVPExpander::expandVectorPredication(VPI): VPExpansionDetails
fn evp_expand_vector_predication(vpi: i32) -> i64 {
    // getVPLegalizationStrategy
    var evl_s = VPL_DISCARD;
    var op_s = VPL_CONVERT;
    let ov_evl = flag_given("expandvp-override-evl-transform") && flag_str("expandvp-override-evl-transform").len > 0;
    let ov_mask = flag_given("expandvp-override-mask-transform") && flag_str("expandvp-override-mask-transform").len > 0;
    if ov_evl || ov_mask {
        evl_s = evp_parse_override("expandvp-override-evl-transform");
        op_s = evp_parse_override("expandvp-override-mask-transform");
    }
    // sanitizeStrategy
    if evp_may_speculate_lanes(vpi) {
        if op_s == VPL_CONVERT { evl_s = VPL_DISCARD; }
    } else if evl_s == VPL_DISCARD || op_s == VPL_CONVERT {
        evl_s = VPL_CONVERT;
    }
    var changed = VPX_UNCHANGED;
    if evl_s == VPL_DISCARD {
        if evp_discard_evl(vpi) { changed = VPX_UPDATED; }
    } else if evl_s == VPL_CONVERT {
        if evp_fold_evl_into_mask(vpi) { changed = VPX_UPDATED; }
    }
    if op_s == VPL_DISCARD { fatal("pre-isel-intrinsic-lowering: Invalid strategy for operators."); }
    if op_s == VPL_CONVERT {
        if evp_expand_predication(vpi) { changed = VPX_REPLACED; }
    }
    return changed;
}
