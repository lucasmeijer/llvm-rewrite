// LowerMatrixIntrinsics: port of llvm/lib/Transforms/Scalar/LowerMatrixIntrinsics.cpp (computeVectorAddr,
// ShapeInfo, isShapePreserving, getShapedOperandsForInst, computeShapeInfoForInst, LowerMatrixIntrinsics: MatrixTy,
// getNumOps, getNumNativeVectorOps, getMatrix, setShapeInfo, supportsShapeInfo, propagateShapeForward,
// propagateShapeBackward, distributeTransposes, sinkTranspose, liftTranspose, optimizeTransposes, Visit,
// VisitIntrinsicInst, getAlignForIndex, loadMatrix, storeMatrix, LowerLoad / LowerStore / LowerColumnMajorLoad /
// LowerColumnMajorStore, insertVector, createMulAdd, finalizeLowering, lowerDotProduct, capBlockSize,
// emitMatrixMultiply, getNonAliasingPointer, isFusionProfitable, getZeroMatrix, createTiledLoops, emitSIMDTiling,
// LowerMatrixMultiplyFused, LowerMultiply, LowerTranspose, VisitLoad / VisitStore / VisitPHI / VisitBinaryOperator /
// VisitUnaryOperator / VisitCastInstruction / VisitSelectInst, LowerMatrixIntrinsicsPass::run), with
// TileInfo::CreateLoop / CreateTiledLoops (llvm/lib/Transforms/Utils/MatrixUtils.cpp), MatrixBuilder's
// CreateMatrixTranspose / CreateMatrixMultiply (llvm/include/llvm/IR/MatrixBuilder.h) and concatenateVectors
// (llvm/lib/Analysis/VectorUtils.cpp). The RemarkGenerator only runs with -pass-remarks*, which opt rejects for
// this pass.
import std;
import ir;
import irutil;
import instinfo;
import calls;
import pm;
import flags;
import gen_iids;
import gen_attrs;
import datalayout;
import domtree;
import dtu;
import loopinfo;
import loop_md;
import loop_utils;
import analyses;
import aa;
import memloc;
import tti;
import tti_x86;
import tti_vec;
import sroa;
import cfold;
import constfold;
import stdsort;
import ic_vectorops;
import ic_builder;
import scalarize_masked;
import loop_versioning;

// cl::opts
var lmi_col_major: bool = true;
var lmi_fuse: bool = true;
var lmi_tile: i64 = 4;
var lmi_loops_threshold: i64 = 200;
var lmi_force_fuse: bool = false;
var lmi_allow_contract: bool = false;
var lmi_verify: bool = false;
var lmi_split_threshold: i64 = 0;
var lmi_minimal: bool = false;
var lmi_fn: i32 = -1;

fn lmi_unsupported(what: const u8[:]) { fatal(str("LowerMatrixIntrinsics: ", what, " is not ported yet")); }

// ---------------------------------------------------------------------------------------------
// ShapeInfo (NumRows, NumColumns; IsColumnMajor is the -matrix-default-layout): packed rows << 32 | cols

fn sh(r: i64, c: i64) -> i64 { (r << 32) | (c & 0xFFFFFFFF) }
fn sh_v(r: i32, c: i32) -> i64 { sh(cint_lo(r) as i64, cint_lo(c) as i64) }   // ShapeInfo(Value *, Value *)
fn sh_rows(s: i64) -> i64 { s >> 32 }
fn sh_cols(s: i64) -> i64 { s & 0xFFFFFFFF }
fn sh_stride(s: i64) -> i64 { if lmi_col_major { sh_rows(s) } else { sh_cols(s) } }
fn sh_num_vectors(s: i64) -> i64 { if lmi_col_major { sh_cols(s) } else { sh_rows(s) } }
fn sh_t(s: i64) -> i64 { sh(sh_cols(s), sh_rows(s)) }

// ShapeMap (DenseMap<Value *, ShapeInfo>; only looked up)
var lmi_shape = hm_new();
fn lmi_shape_of(v: i32) -> i64 { hm_get(lmi_shape, v as u64, -1) }
fn lmi_has_shape(v: i32) -> bool { hm_has(lmi_shape, v as u64) }

// ---------------------------------------------------------------------------------------------
// MatrixTy: a run of vectors in lmi_vecs (the OpInfo counts only feed the remarks)

struct Mx { at: i64, n: i64 }
var lmi_vecs: i32[>..<];
fn mx_from(vs: const i32[:]) -> Mx {
    let at = lmi_vecs.len;
    for v in vs { lmi_vecs.push(v); }
    return Mx { at: at, n: vs.len };
}
fn mx_empty() -> Mx { Mx { at: lmi_vecs.len, n: 0 } }
fn mx_vec(m: Mx, i: i64) -> i32 { lmi_vecs[m.at + i] }
fn mx_set(m: Mx, i: i64, v: i32) { lmi_vecs[m.at + i] = v; }
fn mx_vec_ty(m: Mx) -> i32 { vals[lmi_vecs[m.at]].ty }
fn mx_elt_ty(m: Mx) -> i32 { ty_elem(mx_vec_ty(m)) }
fn mx_ncols(m: Mx) -> i64 { if lmi_col_major { m.n } else { ty_count(mx_vec_ty(m)) } }
fn mx_nrows(m: Mx) -> i64 { if lmi_col_major { ty_count(mx_vec_ty(m)) } else { m.n } }
fn mx_stride(m: Mx) -> i64 { if lmi_col_major { mx_nrows(m) } else { mx_ncols(m) } }
// MatrixTy(NumRows, NumColumns, EltTy): poison vectors
fn mx_poison(r: i64, c: i64, elt: i32) -> Mx {
    let d = if lmi_col_major { c } else { r };
    let vt = ty_vector(elt, if lmi_col_major { r } else { c }, false);
    var vs: i32[>..<] = [];
    for j in d { vs.push(c_poison(vt)); }
    return mx_from(vs);
}

// Inst2ColumnMatrix (MapVector<Value *, MatrixTy>; iterated only by the RemarkGenerator)
var lmi_i2m = hm_new();
var lmi_i2m_v: Mx[>..<];
fn lmi_i2m_find(v: i32) -> i64 { hm_get(lmi_i2m, v as u64, -1) }
fn lmi_i2m_set(v: i32, m: Mx) {
    let k = lmi_i2m_find(v);
    if k >= 0 { lmi_i2m_v[k] = m; return; }
    hm_put(lmi_i2m, v as u64, lmi_i2m_v.len);
    lmi_i2m_v.push(m);
}

// ---------------------------------------------------------------------------------------------
// IRBuilder: sroa.goose's irb_* plus the builder's FastMathFlags

var lmi_fmf: u8 = 0;
fn lb_before(i: i32) { irb_set_before(i); irb_set_prefix(""); lmi_fmf = 0; }
fn lb_end(bb: i32) { irb_set_end(bb); irb_dl = -1; irb_set_prefix(""); lmi_fmf = 0; }
fn lmi_fp(v: i32) -> i32 {
    if v >= 0 && is_inst(v) && is_fp_math_operator(v) { insts[inst_of(v)].fmf = lmi_fmf; }
    return v;
}
fn b_binop(o: i64, a: i32, b: i32, name: const u8[:]) -> i32 { lmi_fp(irb_binop(o, a, b, name, true)) }
fn b_fneg(v: i32, name: const u8[:]) -> i32 {
    if is_constant(v) { let r = cf_fold_unary(OP_FNEG, v); if r >= 0 { return r; } }
    let iv = create_inst(OP_FNEG, vals[v].ty, [v]);
    return lmi_fp(irb_insert(iv, name, true));
}
fn b_cast(o: i64, v: i32, t: i32, name: const u8[:]) -> i32 { lmi_fp(irb_cast(o, v, t, name, true)) }
fn b_shuffle1(v: i32, mask: const i32[:], name: const u8[:]) -> i32 { irb_shuffle(v, -1, mask, name, true) }
fn b_shuffle2(a: i32, b: i32, mask: const i32[:], name: const u8[:]) -> i32 { irb_shuffle(a, b, mask, name, true) }
fn b_extract(v: i32, idx: i64) -> i32 { irb_extractelement(v, c_int(T_I64, idx), "") }
fn b_insert(v: i32, e: i32, idx: i64) -> i32 { irb_insertelement(v, e, c_int(T_I64, idx), "") }
fn b_call(id: i64, ov: const i32[:], args: const i32[:], name: const u8[:]) -> i32 {
    let c = irb_intrinsic_call(id, ov, args, []);
    if name.len > 0 && vals[c].ty != T_VOID { set_name(c, name); }
    return lmi_fp(c);
}
// CreateVectorSplat(NumElts, V, Name)
fn b_splat(n: i64, v: i32, name: const u8[:]) -> i32 {
    let vt = ty_vector(vals[v].ty, n, false);
    var n1: u8[>..] = [];
    n1.append(name); n1.append(".splatinsert");
    let ins = irb_insertelement(c_poison(vt), v, c_int(T_I64, 0), n1);
    var zs: i32[>..<] = [];
    for k in n { zs.push(0); }
    var n2: u8[>..] = [];
    n2.append(name); n2.append(".splat");
    return irb_shuffle(ins, -1, zs, n2, true);
}
// createSequentialMask(Start, NumInts, NumUndefs)
fn seq_mask(start: i64, n: i64, undefs: i64, out: i32[>..<]&) {
    for k in n { out.push((start + k) as i32); }
    for k in undefs { out.push(-1); }
}
// concatenateVectors(Builder, Vecs)
fn b_concatenate(vecs: const i32[:]) -> i32 {
    var res: i32[>..<] = [];
    for v in vecs { res.push(v); }
    while res.len > 1 {
        var tmp: i32[>..<] = [];
        var i: i64 = 0;
        while i + 1 < res.len {
            let v0 = res[i];
            var v1 = res[i + 1];
            let n1 = ty_count(vals[v0].ty);
            let n2 = ty_count(vals[v1].ty);
            if n1 > n2 {
                var m: i32[>..<] = [];
                seq_mask(0, n2, n1 - n2, m);
                v1 = b_shuffle1(v1, m, "");
            }
            var cm: i32[>..<] = [];
            seq_mask(0, n1 + n2, 0, cm);
            tmp.push(b_shuffle2(v0, v1, cm, ""));
            i += 2;
        }
        if res.len % 2 != 0 { tmp.push(res[res.len - 1]); }
        res.clear();
        for x in tmp { res.push(x); }
    }
    return res[0];
}
fn mx_embed(m: Mx) -> i32 {
    if m.n == 1 { return mx_vec(m, 0); }
    var vs: i32[>..<] = [];
    for k in m.n { vs.push(mx_vec(m, k)); }
    return b_concatenate(vs);
}
// MatrixTy::extractVector(I, J, NumElts, Builder)
fn mx_extract_vector(m: Mx, i: i64, j: i64, ne: i64) -> i32 {
    let v = if lmi_col_major { mx_vec(m, j) } else { mx_vec(m, i) };
    var mask: i32[>..<] = [];
    seq_mask(if lmi_col_major { i } else { j }, ne, 0, mask);
    return b_shuffle1(v, mask, "block");
}
// MatrixBuilder::CreateMatrixTranspose(Matrix, Rows, Columns, Name)
fn b_matrix_transpose(m: i32, r: i64, c: i64, name: const u8[:]) -> i32 {
    let rt = ty_vector(ty_elem(vals[m].ty), r * c, false);
    let cr = c_int(T_I32, r);
    let cc = c_int(T_I32, c);
    return b_call(IID_matrix_transpose, [rt], [m, cr, cc], name);
}
// MatrixBuilder::CreateMatrixMultiply(LHS, RHS, LHSRows, LHSColumns, RHSColumns, Name)
fn b_matrix_multiply(l: i32, r: i32, lr: i64, lc: i64, rc: i64, name: const u8[:]) -> i32 {
    let rt = ty_vector(ty_elem(vals[l].ty), lr * rc, false);
    let c1 = c_int(T_I32, lr);
    let c2 = c_int(T_I32, lc);
    let c3 = c_int(T_I32, rc);
    let lt = vals[l].ty as i32;
    let rtt = vals[r].ty as i32;
    return b_call(IID_matrix_multiply, [rt, lt, rtt], [l, r, c1, c2, c3], name);
}
fn lmi_name_plus(v: i32, suffix: const u8[:], out: u8[>..]&) { out.append(val_name(v)); out.append(suffix); }

// ---------------------------------------------------------------------------------------------
// Shapes

fn lmi_iid(v: i32) -> i64 { if is_inst(v) && iop(v) == OP_CALL { inst_iid(v) as i64 } else { -1 } }
fn lmi_is_matrix_intrinsic(v: i32) -> bool {
    let id = lmi_iid(v);
    return id == IID_matrix_multiply || id == IID_matrix_transpose || id == IID_matrix_column_major_load || id == IID_matrix_column_major_store;
}
fn lmi_is_cast_op(o: i64) -> bool { is_cast_op(o) || o == OP_PTRTOADDR }

// isShapePreserving(V)
fn lmi_is_shape_preserving(v: i32) -> bool {
    if !is_inst(v) { return true; }
    let o = iop(v);
    if o == OP_SELECT { return true; }
    if is_binary_op(o) { return true; }
    if lmi_is_cast_op(o) {
        if o == OP_TRUNC || o == OP_ZEXT || o == OP_SEXT || o == OP_FPTOUI || o == OP_FPTOSI || o == OP_UITOFP || o == OP_SITOFP || o == OP_FPTRUNC || o == OP_FPEXT { return true; }
        if o == OP_BITCAST {
            let st = vals[op(v, 0)].ty;
            let dt = vals[v].ty;
            if ty_kind(st) == TK_FVEC && ty_kind(dt) == TK_FVEC { return ty_count(st) == ty_count(dt); }
            return false;
        }
        return false;
    }
    if o == OP_CALL && inst_iid(v) as i64 != 0 {
        let id = inst_iid(v) as i64;
        return id == IID_abs || id == IID_fabs;
    }
    return o == OP_PHI || o == OP_FNEG;
}
// getShapedOperandsForInst(I): the operand range (a select's condition is left out)
fn lmi_shaped_ops_begin(i: i32) -> i64 { if iop(i) == OP_SELECT { 1 } else { 0 } }
fn lmi_nshaped_ops(i: i32) -> i64 { nops(i) }   // a call's operands end with the callee

// computeShapeInfoForInst(I, ShapeMap): -1 = std::nullopt
fn lmi_compute_shape(i: i32) -> i64 {
    let id = lmi_iid(i);
    if id == IID_matrix_multiply { return sh_v(cb_arg(i, 2), cb_arg(i, 4)); }
    if id == IID_matrix_transpose { return sh_v(cb_arg(i, 2), cb_arg(i, 1)); }
    if id == IID_matrix_column_major_store { return sh_v(cb_arg(i, 5), cb_arg(i, 4)); }
    if id == IID_matrix_column_major_load { return sh_v(cb_arg(i, 3), cb_arg(i, 4)); }
    if iop(i) == OP_STORE {
        let s = lmi_shape_of(op(i, 0));
        if s >= 0 { return s; }
    }
    if lmi_is_shape_preserving(i) {
        for k in lmi_shaped_ops_begin(i)..lmi_nshaped_ops(i) {
            let s = lmi_shape_of(op(i, k));
            if s >= 0 { return s; }
        }
    }
    return -1;
}

// supportsShapeInfo(V)
fn lmi_supports_shape_info(v: i32) -> bool {
    if !is_inst(v) { return false; }
    if lmi_is_matrix_intrinsic(v) { return true; }
    return lmi_is_shape_preserving(v) || iop(v) == OP_STORE || iop(v) == OP_LOAD;
}

// setShapeInfo(V, Shape)
fn lmi_set_shape(v: i32, s: i64) -> bool {
    let k = vals[v].kind;
    if k == VK_UNDEF || k == VK_POISON || !lmi_supports_shape_info(v) { return false; }
    let old = lmi_shape_of(v);
    if old >= 0 {
        if lmi_verify && old != s {
            write_stderr(str("Conflicting shapes (", sh_rows(old), "x", sh_cols(old), " vs ", sh_rows(s), "x", sh_cols(s), ") for ..."));
            fatal("LowerMatrixIntrinsics: -verify-matrix-shapes found conflicting shapes (printing the value is not ported)");
        }
        return false;
    }
    hm_put(lmi_shape, v as u64, s);
    return true;
}

// propagateShapeForward(WorkList)
fn lmi_propagate_forward(wl: i32[>..<]&, out: i32[>..<]&) {
    while wl.len > 0 {
        let i = wl.pop();
        var prop = false;
        let s = lmi_compute_shape(i);
        if s >= 0 { prop = lmi_set_shape(i, s); }
        if prop {
            out.push(i);
            var u = vals[i].first_use;
            while u >= 0 {
                let us = uses[u].user;
                if !lmi_has_shape(us) { wl.push(us); }
                u = uses[u].next;
            }
        }
    }
}

// propagateShapeBackward(WorkList)
fn lmi_propagate_backward(wl: i32[>..<]&, out: i32[>..<]&) {
    fn push_inst(wl: i32[>..<]&, v: i32) { if is_inst(v) { wl.push(v); } }
    while wl.len > 0 {
        let v = wl.pop();
        let before = wl.len;
        if !is_inst(v) { continue; }
        let id = lmi_iid(v);
        if id == IID_matrix_multiply {
            let a = cb_arg(v, 0);
            let b = cb_arg(v, 1);
            if lmi_set_shape(a, sh_v(cb_arg(v, 2), cb_arg(v, 3))) { push_inst(wl, a); }
            if lmi_set_shape(b, sh_v(cb_arg(v, 3), cb_arg(v, 4))) { push_inst(wl, b); }
        } else if id == IID_matrix_transpose {
            let a = cb_arg(v, 0);
            if lmi_set_shape(a, sh_v(cb_arg(v, 1), cb_arg(v, 2))) { push_inst(wl, a); }
        } else if id == IID_matrix_column_major_store {
            let a = cb_arg(v, 0);
            if lmi_set_shape(a, sh_v(cb_arg(v, 4), cb_arg(v, 5))) { push_inst(wl, a); }
        } else if iop(v) == OP_LOAD || id == IID_matrix_column_major_load {
        } else if iop(v) == OP_STORE {
        } else if lmi_is_shape_preserving(v) {
            var s = lmi_shape_of(v);
            if s < 0 { s = 0; hm_put(lmi_shape, v as u64, 0); }   // ShapeMap[V] default-inserts
            for k in lmi_shaped_ops_begin(v)..lmi_nshaped_ops(v) {
                let o = op(v, k);
                if lmi_set_shape(o, s) { push_inst(wl, o); }
            }
        }
        for j in before..wl.len {
            var u = vals[wl[j]].first_use;
            while u >= 0 {
                let us = uses[u].user;
                if is_inst(us) && v != us { out.push(us); }
                u = uses[u].next;
            }
        }
    }
}

// ---------------------------------------------------------------------------------------------
// Transpose optimizations

fn lmi_erase_and_unmap(i: i32) { hm_del(lmi_shape, i as u64); inst_erase_from_parent(i); }

// eraseFromParentAndMove(V, II, BB): II is the reverse iterator (the next instruction to visit, -1 = rend)
var lmi_rit: i32 = -1;
fn lmi_erase_and_move(v: i32) {
    if vals[v].first_use >= 0 { return; }
    if lmi_rit >= 0 && v == lmi_rit { lmi_rit = inst_prev(v); }
    lmi_erase_and_unmap(v);
}

// updateShapeAndReplaceAllUsesWith(Old, New)
fn lmi_update_shape_and_rauw(old: i32, nw: i32) {
    let s = lmi_shape_of(old);
    if s >= 0 {
        hm_del(lmi_shape, old as u64);
        if lmi_supports_shape_info(nw) { hm_put(lmi_shape, nw as u64, s); }
    }
    rauw(old, nw);
}

// isSplat(V)
fn lmi_is_splat(v: i32) -> bool { is_inst(v) && iop(v) == OP_SHUFFLEVECTOR && sv_is_zero_elt_splat(v) }

fn lmi_is_transpose(v: i32) -> bool { lmi_iid(v) == IID_matrix_transpose }
fn lmi_is_multiply(v: i32) -> bool { lmi_iid(v) == IID_matrix_multiply }

// distributeTransposes(Op0, Shape0, Op1, Shape1, Builder, Operation): (T0, T1)
fn lmi_distribute_transposes(op0: i32, s0: i64, op1: i32, s1: i64) -> i32, i32 {
    var n0: u8[>..] = [];
    lmi_name_plus(op0, "_t", n0);
    let t0 = b_matrix_transpose(op0, sh_rows(s0), sh_cols(s0), n0);
    lmi_set_shape(t0, sh_t(s0));
    var n1: u8[>..] = [];
    lmi_name_plus(op1, "_t", n1);
    let t1 = b_matrix_transpose(op1, sh_rows(s1), sh_cols(s1), n1);
    lmi_set_shape(t1, sh_t(s1));
    return t0, t1;
}

fn lmi_is_any_binop(v: i32, a: i64, b: i64) -> bool { (is_inst(v) || vals[v].kind == VK_CEXPR) && (opcode_of(v) == a || opcode_of(v) == b) }
fn lmi_ty_is_fp(t: i32) -> bool { ty_is_fp(ty_scalar(t)) }

// sinkTranspose(I, II, Changed): (new instruction or -1, changed)
fn lmi_sink_transpose(i: i32) -> i32, bool {
    if !lmi_is_transpose(i) { return -1, false; }
    let ta = cb_arg(i, 0);
    let r0 = cb_arg(i, 1);
    let c0 = cb_arg(i, 2);
    if !is_cint(r0) || !is_cint(c0) { return -1, false; }
    lb_before(i);
    if lmi_is_transpose(ta) && cb_arg(ta, 1) == c0 && cb_arg(ta, 2) == r0 {
        let tata = cb_arg(ta, 0);
        lmi_update_shape_and_rauw(i, tata);
        lmi_erase_and_move(i);
        lmi_erase_and_move(ta);
        return -1, true;
    }
    if lmi_is_splat(ta) {
        lmi_update_shape_and_rauw(i, ta);
        lmi_erase_and_move(i);
        return -1, true;
    }
    if lmi_is_multiply(ta) && is_cint(cb_arg(ta, 2)) && is_cint(cb_arg(ta, 3)) && is_cint(cb_arg(ta, 4)) {
        let tama = cb_arg(ta, 0);
        let tamb = cb_arg(ta, 1);
        let r = cb_arg(ta, 2);
        let k = cb_arg(ta, 3);
        let c = cb_arg(ta, 4);
        let t0, t1 = lmi_distribute_transposes(tamb, sh_v(k, c), tama, sh_v(r, k));
        let s0 = sh_t(sh_v(k, c));
        let s1 = sh_t(sh_v(r, k));
        let ni = b_matrix_multiply(t0, t1, sh_rows(s0), sh_cols(s0), sh_cols(s1), "mmul");
        lmi_update_shape_and_rauw(i, ni);
        lmi_erase_and_move(i);
        lmi_erase_and_move(ta);
        return ni, true;
    }
    if lmi_is_any_binop(ta, OP_MUL, OP_FMUL) && (lmi_is_splat(op(ta, 0)) || lmi_is_splat(op(ta, 1))) {
        let tama = op(ta, 0);
        let tamb = op(ta, 1);
        let s = sh_v(r0, c0);
        let t0, t1 = lmi_distribute_transposes(tama, s, tamb, s);
        lb_before(i);   // LocalBuilder(&I)
        let fp = lmi_ty_is_fp(vals[i].ty);
        let mul = b_binop(if fp { OP_FMUL } else { OP_MUL }, t0, t1, "mmul");
        if !is_inst(mul) { fatal("internal: LowerMatrixIntrinsics: the distributed multiply folded"); }
        lmi_set_shape(mul, sh_t(s));
        lmi_update_shape_and_rauw(i, mul);
        lmi_erase_and_move(i);
        lmi_erase_and_move(ta);
        return mul, true;
    }
    if lmi_is_any_binop(ta, OP_ADD, OP_FADD) {
        let tama = op(ta, 0);
        let tamb = op(ta, 1);
        let s = sh_v(r0, c0);
        let t0, t1 = lmi_distribute_transposes(tama, s, tamb, s);
        lb_before(i);
        let fp = lmi_ty_is_fp(vals[i].ty);
        let add = b_binop(if fp { OP_FADD } else { OP_ADD }, t0, t1, "madd");
        if !is_inst(add) { fatal("internal: LowerMatrixIntrinsics: the distributed add folded"); }
        lmi_set_shape(add, sh_t(s));
        lmi_update_shape_and_rauw(i, add);
        lmi_erase_and_move(i);
        lmi_erase_and_move(ta);
        return add, true;
    }
    return -1, false;
}

// liftTranspose(I)
fn lmi_lift_transpose(i: i32) -> bool {
    fn cleanup(t: i32, a: i32, b: i32) {
        if vals[t].first_use < 0 { lmi_erase_and_unmap(t); }
        if vals[a].first_use < 0 { lmi_erase_and_unmap(a); }
        if a != b && vals[b].first_use < 0 { lmi_erase_and_unmap(b); }
    }
    if lmi_is_multiply(i) && is_cint(cb_arg(i, 2)) && is_cint(cb_arg(i, 3)) && is_cint(cb_arg(i, 4)) &&
       lmi_is_transpose(cb_arg(i, 0)) && lmi_is_transpose(cb_arg(i, 1)) {
        let a = cb_arg(i, 0);
        let b = cb_arg(i, 1);
        let at = cb_arg(a, 0);
        let bt = cb_arg(b, 0);
        let r = cint_lo(cb_arg(i, 2)) as i64;
        let k = cint_lo(cb_arg(i, 3)) as i64;
        let c = cint_lo(cb_arg(i, 4)) as i64;
        lb_before(i);
        let m = b_matrix_multiply(bt, at, c, k, r, "");
        lmi_set_shape(m, sh(c, r));
        let ni = b_matrix_transpose(m, c, r, "");
        lmi_update_shape_and_rauw(i, ni);
        cleanup(i, a, b);
        return true;
    }
    if is_inst(i) && iop(i) == OP_FADD {
        let a = op(i, 0);
        let b = op(i, 1);
        if lmi_is_transpose(a) && is_cint(cb_arg(a, 1)) && is_cint(cb_arg(a, 2)) &&
           lmi_is_transpose(b) && is_cint(cb_arg(b, 1)) && is_cint(cb_arg(b, 2)) {
            let at = cb_arg(a, 0);
            let bt = cb_arg(b, 0);
            let r = cint_lo(cb_arg(a, 1)) as i64;
            let c = cint_lo(cb_arg(a, 2)) as i64;
            lb_before(i);
            let add = b_binop(OP_FADD, at, bt, "mfadd");
            let ni = b_matrix_transpose(add, r, c, "mfadd_t");
            lmi_update_shape_and_rauw(i, ni);
            cleanup(i, a, b);
            if is_inst(add) { lmi_set_shape(add, sh(r, c)); }
            return true;
        }
    }
    return false;
}

// optimizeTransposes()
fn lmi_optimize_transposes(fv: i32) -> bool {
    var changed = false;
    var bb = globs[glob_of(fv)].last_block;
    while bb >= 0 {
        lmi_rit = block_last(bb);
        while lmi_rit >= 0 {
            let i = lmi_rit;
            lmi_rit = inst_prev(i);
            let ni, ch = lmi_sink_transpose(i);
            if ch { changed = true; }
            if ni >= 0 { lmi_rit = inst_prev(ni); }
        }
        bb = block_prev(bb);
    }
    bb = func_first_block(fv);
    while bb >= 0 {
        var i = block_first(bb);
        while i >= 0 {
            let n = inst_next(i);
            if lmi_lift_transpose(i) { changed = true; }
            i = n;
        }
        bb = block_next(bb);
    }
    return changed;
}

// ---------------------------------------------------------------------------------------------
// Costs and sizes

fn lmi_reg_bits() -> i64 { tv_register_bit_width(1) }
// getNumOps(ST, N)
fn lmi_num_ops(st: i32, n: i64) -> i64 {
    let bits = (dl_size_bits(st) * n) as f64;
    let q = bits / (lmi_reg_bits() as f64);
    var c = q as i64;
    if (c as f64) < q { c++; }
    return c & 0xFFFFFFFF;
}
fn lmi_num_ops_vt(vt: i32) -> i64 { lmi_num_ops(ty_elem(vt), ty_count(vt)) }
// getNumNativeVectorOps(EltType, R, M, C)
fn lmi_num_native_vector_ops(elt: i32, r: i64, m: i64, c: i64) -> i64 {
    let fmas = c * lmi_num_ops(elt, r) * m;
    let al = lmi_num_ops(elt, r) * m;
    let bl = lmi_num_ops(elt, m) * c;
    let st = lmi_num_ops(elt, r) * c;
    return (fmas + al + bl + st) & 0xFFFFFFFF;
}

// getFastMathFlags(Inst)
fn lmi_fmf_of(i: i32) -> u8 {
    var f: u8 = 0;
    if is_fp_math_operator(i) { f = insts[inst_of(i)].fmf; }
    if lmi_allow_contract { f |= FMF_CONTRACT; }
    return f;
}

// ---------------------------------------------------------------------------------------------
// getMatrix(MatrixVal, SI, Builder)

fn lmi_get_matrix(v0: i32, s: i64) -> Mx {
    var v = v0;
    let vt = vals[v].ty;
    let k = lmi_i2m_find(v);
    if k >= 0 {
        let m = lmi_i2m_v[k];
        if sh_rows(s) == mx_nrows(m) && sh_cols(s) == mx_ncols(m) { return m; }
        v = mx_embed(m);
    }
    var split: i32[>..<] = [];
    var ms: i64 = 0;
    while ms < ty_count(vt) {
        var mask: i32[>..<] = [];
        seq_mask(ms, sh_stride(s), 0, mask);
        split.push(b_shuffle1(v, mask, "split"));
        ms += sh_stride(s);
    }
    return mx_from(split);
}

// ---------------------------------------------------------------------------------------------
// Loads and stores

fn lmi_index_type(p: i32) -> i32 { ty_int(dl_ptr(ptr_as(ty_scalar(vals[p].ty))).idx) }
fn lmi_get_index(p: i32, v: i64) -> i32 { c_int(lmi_index_type(p), v) }
// castToIndexType(Ptr, V, Builder)
fn lmi_cast_to_index_type(p: i32, v: i32) -> i32 {
    let it = lmi_index_type(p);
    if vals[v].ty == it { return v; }
    var nm: u8[>..] = [];
    lmi_name_plus(v, ".cast", nm);
    let o = if ty_bits(vals[v].ty) < ty_bits(it) { OP_ZEXT } else { OP_TRUNC };
    return irb_cast(o, v, it, nm, true);
}
fn lmi_common_align(a: i64, off: i64) -> i64 { let x = (a as u64) | (off as u64); return (x & (0 - x)) as i64; }
// getAlignForIndex(Idx, Stride, ElementTy, A): a = 0 for an unset MaybeAlign
fn lmi_align_for_index(idx: i64, stride: i32, et: i32, a: i64) -> i64 {
    let init = if a > 0 { a } else { dl_align(et, true) };
    if idx == 0 { return init; }
    let bits = dl_size_bits(et);
    if is_cint(stride) {
        let sb = (cint_lo(stride) as i64) * bits / 8;
        return lmi_common_align(init, idx * sb);
    }
    return lmi_common_align(init, bits / 8);
}
// computeVectorAddr(BasePtr, VecIdx, Stride, NumElements, EltType, Builder)
fn lmi_compute_vector_addr(base: i32, idx: i32, stride: i32, elt: i32) -> i32 {
    let st = irb_binop(OP_MUL, idx, stride, "vec.start", true);
    if is_cint(st) && cint_is_zero(st) { return base; }
    return irb_gep(elt, base, [st], GEP_INBOUNDS | GEP_NUSW, "vec.gep", true);
}
// loadMatrix(Ty, Ptr, MAlign, Stride, IsVolatile, Shape, Builder)
fn lmi_load_matrix(ty: i32, p: i32, al: i64, stride0: i32, vol: bool, s: i64) -> Mx {
    let elt = ty_elem(ty);
    let vt = ty_vector(elt, sh_stride(s), false);
    let stride = lmi_cast_to_index_type(p, stride0);
    var vs: i32[>..<] = [];
    for i in sh_num_vectors(s) {
        let g = lmi_compute_vector_addr(p, c_int(vals[stride].ty, i), stride, elt);
        vs.push(irb_load(vt, g, lmi_align_for_index(i, stride, elt, al), vol, "col.load", true));
    }
    return mx_from(vs);
}
// loadMatrix(MatrixPtr, Align, IsVolatile, MatrixShape, I, J, ResultShape, EltTy, Builder)
fn lmi_load_tile(mp: i32, al: i64, vol: bool, ms: i64, i: i32, j: i32, rs: i64, elt: i32) -> Mx {
    let off = irb_binop(OP_ADD, irb_binop(OP_MUL, j, lmi_get_index(mp, sh_stride(ms)), "", true), i, "", true);
    let ts = irb_gep(elt, mp, [off], GEP_INBOUNDS | GEP_NUSW, "", true);
    let tt = ty_vector(elt, sh_rows(rs) * sh_cols(rs), false);
    return lmi_load_matrix(tt, ts, al, lmi_get_index(mp, sh_stride(ms)), vol, rs);
}
// storeMatrix(Ty, StoreVal, Ptr, MAlign, Stride, IsVolatile, Builder)
fn lmi_store_matrix(ty: i32, sv: Mx, p: i32, al: i64, stride0: i32, vol: bool) {
    let stride = lmi_cast_to_index_type(p, stride0);
    let elt = ty_elem(ty);
    for k in sv.n {
        let g = lmi_compute_vector_addr(p, c_int(vals[stride].ty, k), stride, elt);
        irb_store(mx_vec(sv, k), g, lmi_align_for_index(k, stride, elt, al), vol);
    }
}
// storeMatrix(StoreVal, MatrixPtr, MAlign, IsVolatile, MatrixShape, I, J, EltTy, Builder)
fn lmi_store_tile(sv: Mx, mp: i32, al: i64, vol: bool, ms: i64, i: i32, j: i32, elt: i32) {
    let off = irb_binop(OP_ADD, irb_binop(OP_MUL, j, lmi_get_index(mp, sh_stride(ms)), "", true), i, "", true);
    let ts = irb_gep(elt, mp, [off], GEP_INBOUNDS | GEP_NUSW, "", true);
    let tt = ty_vector(elt, mx_nrows(sv) * mx_ncols(sv), false);
    lmi_store_matrix(tt, sv, ts, al, lmi_get_index(mp, sh_stride(ms)), vol);
}
fn lmi_param_align(c: i32, k: i64) -> i64 { ic::cb_param_align(c, k) as i64 }
fn lmi_is_one(v: i32) -> bool { is_cint(v) && cint_lo(v) == 1 }

// ---------------------------------------------------------------------------------------------
// Multiplication

// insertVector(Col, I, Block, Builder)
fn lmi_insert_vector(col: i32, i: i64, block0: i32) -> i32 {
    let bn = ty_count(vals[block0].ty);
    let n = ty_count(vals[col].ty);
    var m1: i32[>..<] = [];
    seq_mask(0, bn, n - bn, m1);
    let blk = b_shuffle1(block0, m1, "");
    var mask: i32[>..<] = [];
    var k: i64 = 0;
    while k < i { mask.push(k as i32); k++; }
    while k < i + bn { mask.push((k - i + n) as i32); k++; }
    while k < n { mask.push(k as i32); k++; }
    return b_shuffle2(col, blk, mask, "");
}

// createMulAdd(Sum, A, B, UseFPOp, Builder, AllowContraction, NumComputeOps)
fn lmi_create_mul_add(sum: i32, a: i32, b: i32, fp: bool, contract: bool) -> i32 {
    if sum < 0 { return b_binop(if fp { OP_FMUL } else { OP_MUL }, a, b, ""); }
    if fp {
        if contract { return b_call(IID_fmuladd, [vals[a].ty as i32], [a, b, sum], ""); }
        let mul = b_binop(OP_FMUL, a, b, "");
        return b_binop(OP_FADD, sum, mul, "");
    }
    let mul = b_binop(OP_MUL, a, b, "");
    return b_binop(OP_ADD, sum, mul, "");
}

// capBlockSize(BlockSize, Remainder, EltType)
fn lmi_cap_block_size(bs0: i64, rem: i64, elt: i32) -> i64 {
    var bs = bs0;
    if bs <= rem { return bs; }
    let vt = ty_vector(elt, rem, false);
    if tti_is_type_legal(vt) { return rem; }
    if dl_size_bits(vt) <= lmi_split_threshold { return rem; }
    while true { bs /= 2; if bs <= rem { break; } }
    return bs;
}

fn lmi_vf(elt: i32) -> i64 {
    let v = lmi_reg_bits() / dl_size_bits(elt);
    return if v > 1 { v } else { 1 };
}

// emitMatrixMultiply(Result, A, B, Builder, IsTiled, IsScalarMatrixTransposed, FMF)
fn lmi_emit_matrix_multiply(res: Mx, a: Mx, b: Mx, tiled: bool, scalar_t: bool, fmf: u8) {
    let elt = mx_elt_ty(res);
    let vf = lmi_vf(elt);
    let r = mx_nrows(res);
    let c = mx_ncols(res);
    let m = mx_ncols(a);
    let fp = ty_is_fp(elt);
    lmi_fmf = fmf;
    let contract = (fmf & FMF_CONTRACT) != 0;
    if lmi_col_major {
        for j in c {
            var bs = vf;
            let zero = vals[mx_vec(res, j)].kind == VK_AGGZERO;
            var i: i64 = 0;
            while i < r {
                bs = lmi_cap_block_size(bs, r - i, elt);
                var sum = if tiled { mx_extract_vector(res, i, j, bs) } else { -1 };
                for k in m {
                    let l = mx_extract_vector(a, i, k, bs);
                    let rh = b_extract(mx_vec(b, if scalar_t { k } else { j }), if scalar_t { j } else { k });
                    let sp = b_splat(bs, rh, "splat");
                    sum = lmi_create_mul_add(if zero && k == 0 { -1 } else { sum }, l, sp, fp, contract);
                }
                let nv = lmi_insert_vector(mx_vec(res, j), i, sum);
                mx_set(res, j, nv);
                i += bs;
            }
        }
    } else {
        for i in r {
            var bs = vf;
            let zero = vals[mx_vec(res, i)].kind == VK_AGGZERO;
            var j: i64 = 0;
            while j < c {
                bs = lmi_cap_block_size(bs, c - j, elt);
                var sum: i32 = -1;
                for k in m {
                    let rr = mx_extract_vector(b, k, j, bs);
                    let lh = b_extract(mx_vec(a, if scalar_t { k } else { i }), if scalar_t { i } else { k });
                    let sp = b_splat(bs, lh, "splat");
                    sum = lmi_create_mul_add(if zero && k == 0 { -1 } else { sum }, sp, rr, fp, contract);
                }
                let nv = lmi_insert_vector(mx_vec(res, i), j, sum);
                mx_set(res, i, nv);
                j += bs;
            }
        }
    }
}

// LowerMultiply(MatMul, Builder)
fn lmi_lower_multiply(mm: i32) -> Mx {
    let elt = ty_elem(vals[mm].ty);
    let ls = sh_v(cb_arg(mm, 2), cb_arg(mm, 3));
    let rs = sh_v(cb_arg(mm, 3), cb_arg(mm, 4));
    let lhs = lmi_get_matrix(cb_arg(mm, 0), ls);
    let rhs = lmi_get_matrix(cb_arg(mm, 1), rs);
    let res = mx_poison(sh_rows(ls), sh_cols(rs), elt);
    lmi_emit_matrix_multiply(res, lhs, rhs, false, false, lmi_fmf_of(mm));
    return res;
}

// LowerTranspose(Inst, Builder)
fn lmi_lower_transpose(i: i32) -> Mx {
    let iv = cb_arg(i, 0);
    let vt = vals[iv].ty;
    let as_ = sh_v(cb_arg(i, 1), cb_arg(i, 2));
    let im = lmi_get_matrix(iv, as_);
    let nvecs = if lmi_col_major { sh_rows(as_) } else { sh_cols(as_) };
    let nelts = if lmi_col_major { sh_cols(as_) } else { sh_rows(as_) };
    var vs: i32[>..<] = [];
    for k in nvecs {
        var rv = c_poison(ty_vector(ty_elem(vt), nelts, false));
        for j in im.n {
            let e = b_extract(mx_vec(im, j), k);
            rv = b_insert(rv, e, j);
        }
        vs.push(rv);
    }
    return mx_from(vs);
}

// finalizeLowering(Inst, Matrix, Builder)
var lmi_to_remove: i32[>..<];
fn lmi_finalize_lowering(i: i32, m: Mx) {
    if lmi_i2m_find(i) < 0 { lmi_i2m_set(i, m); }
    lmi_to_remove.push(i);
    var flat: i32 = -1;
    var u = vals[i].first_use;
    while u >= 0 {
        let nx = uses[u].next;
        if !lmi_has_shape(uses[u].user) {
            if flat < 0 { flat = mx_embed(m); }
            use_set(u, flat);
        }
        u = nx;
    }
}

// ---------------------------------------------------------------------------------------------
// Fusion

var lmi_fused = hm_new();      // FusedInsts
fn lmi_is_fused(i: i32) -> bool { hm_has(lmi_fused, i as u64) }
fn lmi_fuse_add(i: i32) { hm_put(lmi_fused, i as u64, 1); }

// InstructionCost: (valid, value)
struct IC { ok: bool, v: i64 }
fn ic_v(x: i64) -> IC { IC { ok: true, v: x } }
fn ic_add(a: IC, b: IC) -> IC { IC { ok: a.ok && b.ok, v: a.v + b.v } }
fn ic_sub(a: IC, b: IC) -> IC { IC { ok: a.ok && b.ok, v: a.v - b.v } }
// InstructionCost::operator< : the state first (Valid < Invalid), then the value
fn ic_lt(a: IC, b: IC) -> bool { if a.ok != b.ok { return a.ok; } return a.v < b.v; }

fn lmi_has_one_use(v: i32) -> bool { let u = vals[v].first_use; u >= 0 && uses[u].next < 0 }
fn lmi_is_binop_inst(v: i32) -> bool { is_inst(v) && is_binary_op(iop(v)) }
// CanBeFlattened(Op)
fn lmi_can_be_flattened(o: i32) -> bool {
    if lmi_is_binop_inst(o) { return true; }
    if !lmi_has_one_use(o) { return false; }
    if is_inst(o) && iop(o) == OP_LOAD { return true; }
    if lmi_is_transpose(o) { return true; }
    return lmi_iid(o) == IID_matrix_column_major_load && lmi_is_one(cb_arg(o, 1));
}
fn lmi_splice_cost(et: i32) -> i64 {
    let t1 = ty_vector(et, 1, false);
    return tv_shuffle_simple(SK_SPLICE, t1, t1, [], TCK_RECIP_THROUGHPUT);
}
// GetCostForArg(Op, N)
fn lmi_cost_for_arg(o: i32, n: i64) -> IC {
    if !lmi_has_shape(o) { return IC { ok: false, v: 0 }; }
    if !is_inst(o) { return ic_v(0); }
    let vt = vals[o].ty;
    let et = ty_elem(vt);
    if !lmi_can_be_flattened(o) {
        var c: i64 = 0;
        for i in 1..n { c += lmi_splice_cost(et); }
        return ic_v(c);
    }
    if lmi_is_binop_inst(o) && lmi_has_shape(o) {
        let orig = tv_arith0(iop(o), et, TCK_RECIP_THROUGHPUT) * n;
        let nw = tv_arith0(iop(o), vt, TCK_RECIP_THROUGHPUT);
        return ic_v(nw - orig);
    }
    if lmi_is_transpose(o) {
        var c: i64 = 0;
        for i in 1..n { c -= lmi_splice_cost(et); }
        return ic_v(c);
    }
    if n == 1 { return ic_v(0); }
    return ic_v(tv_mem(OP_LOAD, vt, 1, 0, TCK_RECIP_THROUGHPUT) - n * tv_mem(OP_LOAD, et, 1, 0, TCK_RECIP_THROUGHPUT));
}

// lowerDotProduct(MatMul, FusedInsts, FMF)
fn lmi_lower_dot_product(mm: i32, fmf: u8) {
    if lmi_is_fused(mm) || !lmi_col_major { return; }
    let ls = sh_v(cb_arg(mm, 2), cb_arg(mm, 3));
    let rs = sh_v(cb_arg(mm, 3), cb_arg(mm, 4));
    if sh_rows(ls) != 1 || sh_cols(rs) != 1 { return; }
    var lhs = cb_arg(mm, 0);
    let rhs = cb_arg(mm, 1);
    let et = ty_elem(vals[lhs].ty);
    let is_int = ty_kind(et) == TK_INT;
    if !is_int && (fmf & FMF_REASSOC) == 0 { return; }
    var seen = hm_new();
    var wl: i32[>..<] = [];
    var to_flatten: i32[>..<] = [];
    wl.push(lhs);
    var lc = ic_v(0);
    while wl.len > 0 {
        let o = wl.pop();
        if hm_has(seen, o as u64) { continue; }
        hm_put(seen, o as u64, 1);
        let oc = lmi_cost_for_arg(o, sh_cols(ls));
        if !ic_lt(ic_add(oc, lc), lc) { continue; }
        lc = ic_add(lc, oc);
        to_flatten.push(o);
        if is_inst(o) { for k in nops(o) { wl.push(op(o, k)); } }
    }
    let addo = if is_int { OP_ADD } else { OP_FADD };
    let mulo = if is_int { OP_MUL } else { OP_FMUL };
    let red = tv_arith_reduction(addo, vals[lhs].ty, false, TCK_RECIP_THROUGHPUT) + tv_arith0(mulo, vals[lhs].ty, TCK_RECIP_THROUGHPUT);
    let seqc = tv_arith0(addo, et, TCK_RECIP_THROUGHPUT) * (sh_cols(ls) - 1) + tv_arith0(mulo, et, TCK_RECIP_THROUGHPUT) * sh_cols(ls);
    let tot = ic_sub(ic_add(lc, ic_v(red)), ic_v(seqc));
    if ic_lt(ic_v(0), tot) { return; }
    lmi_fuse_add(mm);
    lb_before(mm);
    for o in to_flatten {
        if !lmi_can_be_flattened(o) { continue; }
        if lmi_is_binop_inst(o) {
            let s = lmi_shape_of(o);
            if s >= 0 { hm_put(lmi_shape, o as u64, sh_t(s)); continue; }
        }
        lmi_fuse_add(o);
        if lmi_iid(o) == IID_matrix_column_major_load {
            let arg = cb_arg(o, 0);
            let vol = lmi_is_one(cb_arg(o, 2));
            let al = lmi_align_for_index(0, cb_arg(o, 1), ty_elem(vals[o].ty), lmi_param_align(o, 0));
            let nl = irb_load(vals[o].ty, arg, al, vol, "", true);
            rauw(o, nl);
            lmi_erase_and_unmap(o);
            continue;
        }
        if lmi_is_transpose(o) {
            lmi_to_remove.push(o);
            rauw(o, cb_arg(o, 0));
            continue;
        }
    }
    lhs = cb_arg(mm, 0);
    let mul = b_binop(mulo, lhs, rhs, "");
    var res: i32 = -1;
    if is_int {
        res = b_call(IID_vector_reduce_add, [vals[mul].ty as i32], [mul], "");
    } else {
        let z = c_fp(et, 0, 0);
        let mt = vals[mul].ty as i32;
        res = b_call(IID_vector_reduce_fadd, [mt], [z, mul], "");
        insts[inst_of(res)].fmf = fmf;
    }
    res = b_insert(c_poison(vals[mm].ty), res, 0);
    rauw(mm, res);
    lmi_fuse_add(mm);
    lmi_to_remove.push(mm);
}

// SplitBlock(Old, SplitPt, DT or no DT, LI, nullptr, BBName)
fn lmi_split_block(old: i32, at0: i32, name: const u8[:], with_dt: bool) -> i32 {
    var at = at0;
    while iop(at) == OP_PHI || inst_is_eh_pad(at) { at = inst_next(at); }
    var nm: u8[>..] = [];
    if name.len == 0 { nm.append(val_name(old)); nm.append(".split"); } else { nm.append(name); }
    let nb = split_block(old, at, nm);
    let l = li_loop_for(old);
    if l >= 0 { loop_add_basic_block_to_loop(l, nb); }
    if with_dt {
        let fv = block_func(old);
        var children: i32[>..<] = [];
        var c = dt_first_child(fv, DT_DOM, old);
        while c >= 0 { children.push(c); c = dt_next_sibling(DT_DOM, c); }
        dt_add_new_block(fv, DT_DOM, nb, old);
        for ch in children { dt_change_idom(fv, DT_DOM, ch, nb); }
    }
    return nb;
}

// setExplicitlyUnknownBranchWeightsIfProfiled(I, DEBUG_TYPE)
fn lmi_unknown_weights_if_profiled(i: i32) {
    let g = glob_of(lmi_fn);
    for j in globs[g].nmd {
        if md_att[globs[g].md + 2 * j] != MDK_PROF { continue; }
        let m = md_att[globs[g].md + 2 * j + 1];
        if mds[m].nops < 2 || !pd_md_string_is(md_op(m, 0), "function_entry_count") { return; }
        let o = md_op(m, 1);
        if o < 0 || mds[o].kind != MK_VALUE || !is_cint(mds[o].extra) || cint_is_zero(mds[o].extra) { return; }
        let ops: i32[2] = [md_string("unknown"), md_string("lower-matrix-intrinsics")];
        inst_set_md(i, MDK_PROF, md_get(MK_TUPLE, -1, ops, false));
        return;
    }
}

fn lmi_icmp(p: i64, a: i32, b: i32, name: const u8[:]) -> i32 {
    if is_constant(a) && is_constant(b) { let r = cf_compare(p, a, b); if r >= 0 { return r; } }
    let c = create_inst(OP_ICMP, cmp_result_ty(vals[a].ty), [a, b]);
    insts[inst_of(c)].pred = p as u8;
    return irb_insert(c, name, true);
}
fn lmi_condbr(c: i32, t: i32, f: i32) -> i32 { irb_insert(create_inst(OP_CONDBR, T_VOID, [c, t, f]), "", false) }
fn lmi_alloca(ty: i32, as_: i64) -> i32 {
    let ai = create_inst(OP_ALLOCA, ty_ptr(as_), [c_int(T_I32, 1)]);
    insts[inst_of(ai)].ty2 = ty;
    insts[inst_of(ai)].as_ = as_ as i32;
    sr_set_inst_align(ai, dl_align(ty, false));
    return irb_insert(ai, "", true);
}

// getNonAliasingPointer(Load, Store, MatMul): (pointer, alloca or -1)
fn lmi_non_aliasing_pointer(ld: i32, st: i32, mm: i32) -> i32, i32 {
    let sl = ml_get(st);
    let ll = ml_get(ld);
    let q = aq_push(CA_SIMPLE);
    let na = ar_k(aa_alias(ll, sl, q, -1)) == AR_NO;
    aq_pop(q);
    if na { return op(ld, 0), -1; }
    let entry_front = block_first(func_entry(lmi_fn));
    let lp = op(ld, 0);
    let lvt = vals[ld].ty;
    let arr = ty_array(ty_elem(lvt), ty_count(lvt));
    let las = ptr_as(vals[lp].ty) as i64;
    if las != (ptr_as(vals[op(st, 1)].ty) as i64) {
        lb_before(entry_front);
        let al = lmi_alloca(arr, las);
        lb_before(mm);
        irb_lifetime(true, al);
        irb_memcpy(al, inst_align(al), lp, inst_align(ld), c_int(T_I64, ls_value(ll.size) as i64), false);
        return al, al;
    }
    let check0 = inst_parent(mm);
    var ups: DTUpdate[>..<] = [];
    let t0 = block_terminator(check0);
    for k in term_nsucc(t0) { ups.push(DTUpdate { kind: DT_DELETE, from: check0, to: term_succ(t0, k) }); }
    let check1 = lmi_split_block(inst_parent(mm), mm, "alias_cont", false);
    let copy = lmi_split_block(inst_parent(mm), mm, "copy", false);
    let fusion = lmi_split_block(inst_parent(mm), mm, "no_alias", false);
    lb_before(mm);
    let mmdl = irb_dl;
    inst_erase_from_parent(block_terminator(check0));
    irb_set_end(check0);
    irb_dl = mmdl;
    let sp = op(st, 1);
    let addr_ty = ty_int(dl_ptr(ptr_as(vals[sp].ty) as i64).idx);
    let send = irb_gep(T_I8, sp, [c_int(addr_ty, ls_value(sl.size) as i64)], GEP_INBOUNDS | GEP_NUSW | GEP_NUW, "store.end", true);
    let br1 = lmi_condbr(lmi_icmp(P_ULT, lp, send, ""), check1, fusion);
    lmi_unknown_weights_if_profiled(br1);
    inst_erase_from_parent(block_terminator(check1));
    irb_set_end(check1);
    irb_dl = mmdl;
    lb_before(entry_front);
    let al = lmi_alloca(arr, las);
    irb_set_end(check1);
    irb_dl = mmdl;
    lmi_fmf = 0;
    irb_lifetime(true, al);
    let lend = irb_gep(T_I8, lp, [c_int(addr_ty, ls_value(ll.size) as i64)], GEP_INBOUNDS | GEP_NUSW | GEP_NUW, "load.end", true);
    let br2 = lmi_condbr(lmi_icmp(P_ULT, sp, lend, ""), copy, fusion);
    lmi_unknown_weights_if_profiled(br2);
    irb_set_at(copy, block_first(copy), false);
    irb_memcpy(al, inst_align(al), lp, inst_align(ld), c_int(T_I64, ls_value(ll.size) as i64), false);
    irb_set_at(fusion, block_first(fusion), false);
    let phi = irb_phi(vals[lp].ty, 3, "");
    phi_add_incoming(phi, lp, check0);
    phi_add_incoming(phi, lp, check1);
    phi_add_incoming(phi, al, copy);
    ups.push(DTUpdate { kind: DT_INSERT, from: check0, to: check1 });
    ups.push(DTUpdate { kind: DT_INSERT, from: check0, to: fusion });
    ups.push(DTUpdate { kind: DT_INSERT, from: check1, to: copy });
    ups.push(DTUpdate { kind: DT_INSERT, from: check1, to: fusion });
    dtu_begin(lmi_fn, true, false, false);
    dtu_apply_updates(ups);
    dtu_end();
    return phi, al;
}

// isFusionProfitable(MatMul)
fn lmi_is_fusion_profitable(mm: i32) -> bool {
    if lmi_force_fuse { return true; }
    let ls = sh_v(cb_arg(mm, 2), cb_arg(mm, 3));
    let rs = sh_v(cb_arg(mm, 3), cb_arg(mm, 4));
    let r = sh_rows(ls);
    let c = sh_cols(rs);
    let m = sh_cols(ls);
    let vf = lmi_vf(ty_elem(vals[mm].ty));
    if r <= vf && c == 1 { return false; }
    let r0 = (r + vf - 1) / vf * m;
    let r1 = (m + vf - 1) / vf * c;
    return r0 + r1 > tv_number_of_registers(tv_register_class_for_type(true, -1));
}

// getZeroMatrix(EltType, R, C)
fn lmi_zero_matrix(et: i32, r: i64, c: i64) -> Mx {
    let ct = ty_vector(et, r, false);
    var vs: i32[>..<] = [];
    for i in c { vs.push(c_simple(VK_AGGZERO, ct)); }
    return mx_from(vs);
}

// TileInfo::CreateLoop(Preheader, Exit, Bound, Step, Name, B, DTU, L, LI): (body, header, latch, iv)
fn lmi_create_loop(ph: i32, ex: i32, bound: i64, step: i64, name: const u8[:], l: i32) -> i32, i32, i32, i32 {
    fn nm(name: const u8[:], s: const u8[:], out: u8[>..]&) { out.append(name); out.append(s); }
    var n1: u8[>..] = []; nm(name, ".header", n1);
    var n2: u8[>..] = []; nm(name, ".body", n2);
    var n3: u8[>..] = []; nm(name, ".latch", n3);
    let header = create_block_before(lmi_fn, ex, n1);
    let body = create_block_before(lmi_fn, ex, n2);
    let latch = create_block_before(lmi_fn, ex, n3);
    block_append_inst(header, create_inst(OP_BR, T_VOID, [body]));
    block_append_inst(body, create_inst(OP_BR, T_VOID, [latch]));
    let iv = create_inst(OP_PHI, T_I64, []);
    inst_insert_before(iv, block_terminator(header));
    var n4: u8[>..] = []; nm(name, ".iv", n4);
    set_name(iv, n4);
    phi_add_incoming(iv, c_int(T_I64, 0), ph);
    let save_dl = irb_dl;
    irb_set_end(latch);
    irb_dl = save_dl;
    var n5: u8[>..] = []; nm(name, ".step", n5);
    let inc = irb_binop(OP_ADD, iv, c_int(T_I64, step), n5, true);
    var n6: u8[>..] = []; nm(name, ".cond", n6);
    let cond = lmi_icmp(P_NE, inc, c_int(T_I64, bound), n6);
    let br = lmi_condbr(cond, header, ex);
    // setFittedBranchWeights(*BR, {Bound / Step, 1}, false)
    let ops: i32[3] = [md_string("branch_weights"), md_value(c_int(T_I32, bound / step)), md_value(c_int(T_I32, 1))];
    inst_set_md(br, MDK_PROF, md_get(MK_TUPLE, -1, ops, false));
    phi_add_incoming(iv, inc, latch);
    let pbr = block_terminator(ph);
    let tmp = term_succ(pbr, 0);
    term_set_succ(pbr, 0, header);
    var ups: DTUpdate[>..<] = [];
    ups.push(DTUpdate { kind: DT_DELETE, from: ph, to: tmp });
    ups.push(DTUpdate { kind: DT_INSERT, from: header, to: body });
    ups.push(DTUpdate { kind: DT_INSERT, from: body, to: latch });
    ups.push(DTUpdate { kind: DT_INSERT, from: latch, to: header });
    ups.push(DTUpdate { kind: DT_INSERT, from: latch, to: ex });
    ups.push(DTUpdate { kind: DT_INSERT, from: ph, to: header });
    dtu_apply_updates_permissive(ups);
    loop_add_basic_block_to_loop(l, header);
    loop_add_basic_block_to_loop(l, body);
    loop_add_basic_block_to_loop(l, latch);
    return body, header, latch, iv;
}

// createTiledLoops(MatMul, LPtr, LShape, RPtr, RShape, Store)
fn lmi_create_tiled_loops(mm: i32, lptr: i32, ls: i64, rptr: i32, rs: i64, st: i32) {
    let et = ty_elem(vals[mm].ty);
    dtu_begin(lmi_fn, true, false, true);
    let start = inst_parent(mm);
    let end = lmi_split_block(inst_parent(mm), mm, "continue", true);
    lb_before(mm);
    // TileInfo::CreateTiledLoops(Start, End, Builder, DTU, LI)
    let cl = li_allocate_loop(lmi_fn);
    let rl = li_allocate_loop(lmi_fn);
    let kl = li_allocate_loop(lmi_fn);
    loop_add_child(rl, kl);
    loop_add_child(cl, rl);
    let pl = li_loop_for(start);
    if pl >= 0 { loop_add_child(pl, cl); } else { li_add_top_level_loop(lmi_fn, cl); }
    let col_body, col_h, x1, col_iv = lmi_create_loop(start, end, sh_cols(rs), lmi_tile, "cols", cl);
    let col_latch = block_succ(col_body, 0);
    let row_body, row_h, x2, row_iv = lmi_create_loop(col_body, col_latch, sh_rows(ls), lmi_tile, "rows", rl);
    let row_latch = block_succ(row_body, 0);
    let inner_body, k_h, x3, k_iv = lmi_create_loop(row_body, row_latch, sh_cols(ls), lmi_tile, "inner", kl);
    let k_latch = block_succ(inner_body, 0);
    let tvt = ty_vector(ty_scalar(vals[mm].ty), lmi_tile, false);
    irb_set_before(block_terminator(k_h));
    irb_set_prefix("");
    var phis: i32[>..<] = [];
    for i in lmi_tile {
        var n: u8[>..] = [];
        format(n, "result.vec.", i);
        let p = irb_phi(tvt, 2, n);
        phi_add_incoming(p, c_simple(VK_AGGZERO, tvt), block_succ(row_h, 0));
        phis.push(p);
    }
    let tr = mx_from(phis);
    irb_set_before(block_terminator(inner_body));
    irb_set_prefix("");
    let a = lmi_load_tile(lptr, 0, false, ls, row_iv, k_iv, sh(lmi_tile, lmi_tile), et);
    let b = lmi_load_tile(rptr, 0, false, rs, k_iv, col_iv, sh(lmi_tile, lmi_tile), et);
    lmi_emit_matrix_multiply(tr, a, b, true, false, lmi_fmf_of(mm));
    irb_set_before(block_terminator(row_latch));
    irb_set_prefix("");
    lmi_store_tile(tr, op(st, 1), inst_align(st), (insts[inst_of(st)].bits & 1) != 0, sh(sh_rows(ls), sh_cols(rs)), row_iv, col_iv, et);
    for i in tr.n { phi_add_incoming(phis[i], mx_vec(tr, i), k_latch); }
    let cnt = if sh_cols(ls) / lmi_tile < 10 { sh_cols(ls) / lmi_tile } else { 10 };
    add_string_metadata_to_loop(li_loop_for(k_h), "llvm.loop.unroll.count", cnt);
    dtu_end();
}

// emitSIMDTiling(MatMul, LoadOp0, LoadOp1, Store, FusedInsts)
fn lmi_emit_simd_tiling(mm: i32, l0: i32, l1: i32, st: i32) {
    if !lmi_is_fusion_profitable(mm) { return; }
    let ls = sh_v(cb_arg(mm, 2), cb_arg(mm, 3));
    let rs = sh_v(cb_arg(mm, 3), cb_arg(mm, 4));
    let r = sh_rows(ls);
    let c = sh_cols(rs);
    let m = sh_cols(ls);
    let et = ty_elem(vals[mm].ty);
    let ap, aal = lmi_non_aliasing_pointer(l0, st, mm);
    let bp, bal = lmi_non_aliasing_pointer(l1, st, mm);
    let cp = op(st, 1);
    let nops_ = lmi_num_native_vector_ops(et, r, m, c);
    let use_loops = nops_ > lmi_loops_threshold && r % lmi_tile == 0 && c % lmi_tile == 0;
    let svol = (insts[inst_of(st)].bits & 1) != 0;
    if use_loops {
        lmi_create_tiled_loops(mm, ap, ls, bp, rs, st);
    } else {
        lb_before(st);
        var j: i64 = 0;
        while j < c {
            var i: i64 = 0;
            while i < r {
                let tr = if r - i < lmi_tile { r - i } else { lmi_tile };
                let tc = if c - j < lmi_tile { c - j } else { lmi_tile };
                let res = lmi_zero_matrix(et, tr, tc);
                var k: i64 = 0;
                while k < m {
                    let tm = if m - k < lmi_tile { m - k } else { lmi_tile };
                    let a = lmi_load_tile(ap, inst_align(l0), (insts[inst_of(l0)].bits & 1) != 0, ls, lmi_get_index(ap, i), lmi_get_index(ap, k), sh(tr, tm), et);
                    let b = lmi_load_tile(bp, inst_align(l1), (insts[inst_of(l1)].bits & 1) != 0, rs, lmi_get_index(bp, k), lmi_get_index(bp, j), sh(tm, tc), et);
                    lmi_emit_matrix_multiply(res, a, b, true, false, lmi_fmf_of(mm));
                    k += lmi_tile;
                }
                lmi_store_tile(res, cp, inst_align(st), svol, sh(r, m), lmi_get_index(cp, i), lmi_get_index(cp, j), et);
                i += lmi_tile;
            }
            j += lmi_tile;
        }
    }
    lb_before(st);
    if aal >= 0 { irb_lifetime(false, aal); }
    if bal >= 0 { irb_lifetime(false, bal); }
    lmi_fuse_add(st);
    lmi_fuse_add(mm);
    lmi_erase_and_unmap(st);
    lmi_erase_and_unmap(mm);
    if vals[l0].first_use < 0 { lmi_fuse_add(l0); lmi_erase_and_unmap(l0); }
    if l1 != l0 && vals[l1].first_use < 0 { lmi_fuse_add(l1); lmi_erase_and_unmap(l1); }
}

// LowerMatrixMultiplyFused(MatMul, FusedInsts, LifetimeEnds)
fn lmi_lower_multiply_fused(mm: i32, lifetime_ends: i32[>..<]&) {
    if !lmi_fuse || lmi_minimal || lmi_tile == 0 { return; }
    let a = cb_arg(mm, 0);
    let b = cb_arg(mm, 1);
    let tsrc = if lmi_col_major { b } else { a };
    if lmi_is_transpose(tsrc) {
        let t = cb_arg(tsrc, 0);
        lb_before(mm);
        let et = ty_elem(vals[mm].ty);
        let ls = sh_v(cb_arg(mm, 2), cb_arg(mm, 3));
        let rs = sh_v(cb_arg(mm, 3), cb_arg(mm, 4));
        let r = sh_rows(ls);
        let m = sh_cols(ls);
        let c = sh_cols(rs);
        var ma = mx_empty();
        var mb = mx_empty();
        if lmi_col_major {
            ma = lmi_get_matrix(a, sh(r, m));
            mb = lmi_get_matrix(t, sh(c, m));
        } else {
            ma = lmi_get_matrix(t, sh(r, m));
            mb = lmi_get_matrix(b, sh(c, m));
        }
        let res = mx_poison(r, c, et);
        lmi_emit_matrix_multiply(res, ma, mb, false, true, lmi_fmf_of(mm));
        lmi_fuse_add(mm);
        if lmi_has_one_use(tsrc) {
            lmi_fuse_add(tsrc);
            lmi_to_remove.push(tsrc);
            lmi_i2m_set(tsrc, mx_poison(m, c, et));
        }
        lmi_finalize_lowering(mm, res);
        return;
    }
    if !lmi_has_one_use(mm) || !lmi_col_major { return; }
    let st = uses[vals[mm].first_use].user;
    if !(is_inst(a) && iop(a) == OP_LOAD && is_inst(b) && iop(b) == OP_LOAD && iop(st) == OP_STORE) { return; }
    // SetVector WorkList over Store->getOperand(1)
    var wl: i32[>..<] = [];
    var inwl = hm_new();
    wl.push(op(st, 1)); hm_put(inwl, op(st, 1) as u64, 1);
    var hoist: i32[>..<] = [];
    var i: i64 = 0;
    while i < wl.len {
        let cur = wl[i];
        i++;
        if !is_inst(cur) { continue; }
        if iop(cur) == OP_PHI { return; }
        if dt_value_dominates_inst(cur, mm) { continue; }
        if inst_may_have_side_effects(cur) || inst_may_read_memory(cur) { return; }
        hoist.push(cur);
        for k in nops(cur) {
            let o = op(cur, k);
            if !hm_has(inwl, o as u64) { hm_put(inwl, o as u64, 1); wl.push(o); }
        }
    }
    std_sort(hoist, 0, hoist.len) { x, y => dt_value_dominates_inst(x, y) };
    for h in hoist { inst_move_before(h, mm); }
    let l0loc = ml_get(a);
    let l1loc = ml_get(b);
    let sp = inst_parent(st);
    let same = inst_parent(a) == sp && inst_parent(b) == sp;
    var idx: i64 = 0;
    while idx < lifetime_ends.len {
        let e = lifetime_ends[idx];
        if dt_value_dominates_inst(e, a) && dt_value_dominates_inst(e, b) { idx++; continue; }
        if dt_value_dominates_inst(st, e) { idx++; continue; }
        if same && inst_parent(e) != sp { idx++; continue; }
        let eloc = ml_for_argument(e, 0, false);
        if eloc.ptr < 0 { idx++; continue; }
        let q = aq_push(CA_SIMPLE);
        let n0 = ar_k(aa_alias(l0loc, eloc, q, -1)) == AR_NO;
        let n1 = ar_k(aa_alias(l1loc, eloc, q, -1)) == AR_NO;
        aq_pop(q);
        if n0 && n1 { idx++; continue; }
        if inst_parent(e) == sp { inst_move_after(e, st); idx++; continue; }
        lmi_to_remove.push(e);
        lifetime_ends[idx] = lifetime_ends[lifetime_ends.len - 1];
        lifetime_ends.pop();
    }
    lmi_emit_simd_tiling(mm, a, b, st);
}

// ---------------------------------------------------------------------------------------------
// Visitors

// VisitIntrinsicInst(Inst, SI, Builder)
fn lmi_visit_intrinsic(i: i32, s: i64) -> Mx {
    let id = inst_iid(i) as i64;
    if id == IID_matrix_multiply { return lmi_lower_multiply(i); }
    if id == IID_matrix_transpose { return lmi_lower_transpose(i); }
    if id == IID_matrix_column_major_load {
        // LowerColumnMajorLoad
        return lmi_load_matrix(vals[i].ty, cb_arg(i, 0), lmi_param_align(i, 0), cb_arg(i, 1), lmi_is_one(cb_arg(i, 2)), sh_v(cb_arg(i, 3), cb_arg(i, 4)));
    }
    if id == IID_matrix_column_major_store {
        // LowerColumnMajorStore -> LowerStore
        let mv = cb_arg(i, 0);
        let sv = lmi_get_matrix(mv, sh_v(cb_arg(i, 4), cb_arg(i, 5)));
        lmi_store_matrix(vals[mv].ty, sv, cb_arg(i, 1), lmi_param_align(i, 1), cb_arg(i, 2), lmi_is_one(cb_arg(i, 3)));
        return mx_empty();
    }
    if id == IID_abs || id == IID_fabs {
        let m = lmi_get_matrix(cb_arg(i, 0), s);
        lmi_fmf = lmi_fmf_of(i);
        var vs: i32[>..<] = [];
        for k in m.n {
            let v = mx_vec(m, k);
            if id == IID_abs { vs.push(b_call(IID_abs, [vals[v].ty as i32], [v, cb_arg(i, 1)], "")); }
            else { vs.push(b_call(IID_fabs, [vals[v].ty as i32], [v], "")); }
        }
        return mx_from(vs);
    }
    fatal("internal: LowerMatrixIntrinsics: only intrinsics supporting shape info should be seen here");
    return mx_empty();
}

// VisitPHI(Inst, SI, Builder)
fn lmi_visit_phi(p: i32, s: i64) -> Mx {
    let bb = inst_parent(p);
    let ip = first_insertion_pt(bb);
    irb_set_at(bb, ip, true);
    let pm = lmi_get_matrix(p, s);
    // ReshapedIncoming (SmallDenseMap<BasicBlock *, MatrixTy>, only looked up)
    var rb: i32[>..<] = [];
    var rm: Mx[>..<] = [];
    for k in nops(p) {
        let iv = phi_value(p, k);
        let ib = phi_block(p, k);
        irb_set_before(block_terminator(ib));
        if is_inst(iv) {
            let at = ic::insertion_point_after_def(iv);
            if at >= 0 { irb_set_at(inst_parent(at), at, iop(iv) == OP_PHI || iop(iv) == OP_INVOKE); }
        }
        var j: i64 = -1;
        for x in rb.len { if rb[x] == ib { j = x; } }
        if j < 0 {
            let m = lmi_get_matrix(iv, s);
            rb.push(ib);
            rm.push(m);
            j = rb.len - 1;
        }
        let om = rm[j];
        for vi in pm.n { phi_add_incoming(mx_vec(pm, vi), mx_vec(om, vi), ib); }
    }
    irb_set_at(bb, ip, true);
    return pm;
}

// VisitBinaryOperator / VisitUnaryOperator / VisitCastInstruction / VisitSelectInst
fn lmi_visit_binop(i: i32, s: i64) -> Mx {
    let a = lmi_get_matrix(op(i, 0), s);
    let b = lmi_get_matrix(op(i, 1), s);
    lmi_fmf = lmi_fmf_of(i);
    var vs: i32[>..<] = [];
    for k in a.n { vs.push(b_binop(iop(i), mx_vec(a, k), mx_vec(b, k), "")); }
    return mx_from(vs);
}
fn lmi_visit_unop(i: i32, s: i64) -> Mx {
    let m = lmi_get_matrix(op(i, 0), s);
    lmi_fmf = lmi_fmf_of(i);
    var vs: i32[>..<] = [];
    for k in m.n { vs.push(b_fneg(mx_vec(m, k), "")); }
    return mx_from(vs);
}
fn lmi_visit_cast(i: i32, s: i64) -> Mx {
    let m = lmi_get_matrix(op(i, 0), s);
    lmi_fmf = lmi_fmf_of(i);
    let nt = ty_vector(ty_elem(vals[i].ty), mx_stride(m), false);
    var vs: i32[>..<] = [];
    for k in m.n { vs.push(b_cast(iop(i), mx_vec(m, k), nt, "")); }
    return mx_from(vs);
}
fn lmi_visit_select(i: i32, s: i64) -> Mx {
    let cnd = op(i, 0);
    let a = lmi_get_matrix(op(i, 1), s);
    let b = lmi_get_matrix(op(i, 2), s);
    var cv: i32[>..<] = [];
    var mdfrom: i32 = -1;
    if ty_kind(vals[cnd].ty) == TK_FVEC {
        let c = lmi_get_matrix(cnd, s);
        for k in c.n { cv.push(mx_vec(c, k)); }
    } else {
        for k in a.n { cv.push(cnd); }
        mdfrom = i;
    }
    var vs: i32[>..<] = [];
    for k in a.n { vs.push(lmi_fp(irb_select(cv[k], mx_vec(a, k), mx_vec(b, k), "", mdfrom))); }
    return mx_from(vs);
}

// ---------------------------------------------------------------------------------------------
// Visit()

fn lmi_reset() {
    hm_clear(lmi_shape);
    hm_clear(lmi_i2m);
    lmi_i2m_v.clear();
    lmi_vecs.clear();
    lmi_to_remove.clear();
    hm_clear(lmi_fused);
    lmi_fmf = 0;
}

fn lmi_visit(fv: i32) -> bool {
    var wl: i32[>..<] = [];
    var bb = func_first_block(fv);
    while bb >= 0 {
        var i = block_first(bb);
        while i >= 0 { if lmi_is_matrix_intrinsic(i) { wl.push(i); } i = inst_next(i); }
        bb = block_next(bb);
    }
    if wl.len == 0 { return false; }
    if !lmi_minimal {
        aa_begin(fv);
        dt_get(fv, DT_DOM);
        li_get(fv);
    }
    while wl.len > 0 {
        var nw: i32[>..<] = [];
        lmi_propagate_forward(wl, nw);
        var nw2: i32[>..<] = [];
        lmi_propagate_backward(nw, nw2);
        wl.clear();
        for x in nw2 { wl.push(x); }
    }
    var changed = false;
    if !lmi_minimal {
        if lmi_optimize_transposes(fv) { changed = true; }
        if flag_bool("matrix-print-after-transpose-opt", false) { lmi_unsupported("-matrix-print-after-transpose-opt"); }
    }
    var fusable: i32[>..<] = [];
    var minsts: i32[>..<] = [];
    var lends: i32[>..<] = [];
    var rpo: i32[>..<] = [];
    ra_rpo(fv, rpo);
    for b in rpo {
        var i = block_first(b);
        while i >= 0 {
            if lmi_iid(i) == IID_lifetime_end { lends.push(i); }
            if lmi_has_shape(i) {
                if lmi_iid(i) == IID_matrix_multiply { fusable.push(i); }
                minsts.push(i);
            }
            i = inst_next(i);
        }
    }
    for c in fusable { lmi_lower_dot_product(c, lmi_fmf_of(c)); }
    for c in fusable { if !lmi_is_fused(c) { lmi_lower_multiply_fused(c, lends); } }
    if lmi_fused.n > 0 { changed = true; }
    for i in minsts {
        if lmi_is_fused(i) || iop(i) != OP_PHI { continue; }
        let s = lmi_shape_of(i);
        let et = ty_elem(vals[i].ty);
        let pm = mx_poison(sh_rows(s), sh_cols(s), et);
        lb_before(i);
        for vi in pm.n {
            var nm: u8[>..] = [];
            nm.append(val_name(i));
            let np = irb_phi(vals[mx_vec(pm, vi)].ty, nops(i), nm);
            mx_set(pm, vi, np);
        }
        lmi_i2m_set(i, pm);
    }
    for i in minsts {
        if lmi_is_fused(i) { continue; }
        let s = lmi_shape_of(i);
        lb_before(i);
        let o = iop(i);
        var res = mx_empty();
        if is_binary_op(o) { res = lmi_visit_binop(i, s); }
        else if is_cast_op(o) || o == OP_PTRTOADDR { res = lmi_visit_cast(i, s); }
        else if o == OP_FNEG { res = lmi_visit_unop(i, s); }
        else if o == OP_CALL && inst_iid(i) as i64 != 0 { res = lmi_visit_intrinsic(i, s); }
        else if o == OP_SELECT { res = lmi_visit_select(i, s); }
        else if o == OP_LOAD {
            // VisitLoad
            let p = op(i, 0);
            res = lmi_load_matrix(vals[i].ty, p, inst_align(i), lmi_get_index(p, sh_stride(s)), (insts[inst_of(i)].bits & 1) != 0, s);
        } else if o == OP_STORE {
            // VisitStore -> LowerStore
            let sv0 = op(i, 0);
            let p = op(i, 1);
            let sv = lmi_get_matrix(sv0, s);
            lmi_store_matrix(vals[sv0].ty, sv, p, inst_align(i), lmi_get_index(p, sh_stride(s)), (insts[inst_of(i)].bits & 1) != 0);
            res = mx_empty();
        } else if o == OP_PHI { res = lmi_visit_phi(i, s); }
        else { continue; }
        lmi_finalize_lowering(i, res);
        changed = true;
    }
    // remove the lowered instructions: their remaining uses become poison
    var poisoned = hm_new();
    var k = lmi_to_remove.len;
    while k > 0 {
        k--;
        let i = lmi_to_remove[k];
        var u = vals[i].first_use;
        while u >= 0 {
            let nx = uses[u].next;
            let us = uses[u].user;
            if is_inst(us) { hm_put(poisoned, us as u64, 1); }
            use_set(u, c_poison(vals[i].ty));
            u = nx;
        }
        inst_erase_from_parent(i);
        hm_del(poisoned, i as u64);
    }
    if poisoned.n > 0 { fatal("LLVM ERROR: Poisoned but instruction not removed (LowerMatrixIntrinsics)"); }
    return changed;
}

// LowerMatrixIntrinsicsPass::run(F, AM)
fn lower_matrix_intrinsics_run(fv: i32, minimal: bool) -> u32 {
    lmi_fn = fv;
    lmi_minimal = minimal;
    let layout = flag_str("matrix-default-layout");
    if layout == "" || layout == "column-major" { lmi_col_major = true; }
    else if layout == "row-major" { lmi_col_major = false; }
    else { fatal(str("opt: for the --matrix-default-layout option: Cannot find option named '", layout, "'!")); }
    lmi_fuse = flag_bool("fuse-matrix", true);
    lmi_tile = flag_int("fuse-matrix-tile-size", 4) & 0xFFFFFFFF;
    lmi_loops_threshold = flag_int("fuse-matrix-loops-threshold", 200) & 0xFFFFFFFF;
    lmi_force_fuse = flag_bool("force-fuse-matrix", false);
    lmi_allow_contract = flag_bool("matrix-allow-contract", false);
    lmi_verify = flag_bool("verify-matrix-shapes", false);
    lmi_split_threshold = flag_int("matrix-split-matmul-remainder-over-threshold", 0) & 0xFFFFFFFF;
    tti_init_function(fv, globs[glob_of(fv)].module);
    if lmi_reg_bits() == 0 { lmi_unsupported("a target without fixed-width vector registers"); }
    lmi_reset();
    let changed = lmi_visit(fv);
    lmi_reset();
    if !changed { return PA_ALL; }
    if lmi_minimal { return PA_NONE; }
    return ((1 as u32) << A_LOOPS) | ((1 as u32) << A_DOMTREE);
}
