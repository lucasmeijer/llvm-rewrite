// SLPVectorizer: codegen. Port of llvm/lib/Transforms/Vectorize/SLPVectorizer.cpp: BoUpSLP::vectorizeTree()
// (24621-25488), vectorizeTree(TreeEntry *) (23272-24620), the ShuffleInstructionBuilder class (22131-22666) with
// BaseShuffleAnalysis::createShuffle<Value *>, BoUpSLP::gather (21931), processBuildVector instantiated with the
// ShuffleInstructionBuilder (22673), createBuildVector, setInsertPointAfterBundle (21888), optimizeGatherSequence
// (25489), removeInstructionsAndOperands and ~BoUpSLP (the deferred deletion).
//
// Not ported yet (each fails loudly): strided loads and stores (vp.strided.load / store, never legal on X86), and
// REVEC split-node resizes that overflow LLVM's mask buffer.
//
// The IRBuilder<TargetFolder> is vector_combine.goose's vcb_* with the ConstantFolder (vcb_cf). vectorizeTree(E)
// is recursive (through vectorizeOperand and createBuildVector): its cases bind the operand vectors first and only
// then use growable locals; lists that span recursive calls live on `svt_stk`.
import std;
import loads;
import apfloat;
import ir;
import dbgutil;
import vfabi;
import irutil;
import calls;
import instinfo;
import gen_iids;
import intrinsics;
import pm;
import flags;
import apint;
import datalayout;
import instsimplify;
import domtree;
import loopinfo;
import local;
import salvage;
import poison;
import laa;
import scev_update;
import ic_common;
import ic_builder;
import ic_visit_misc;
import gen_attrs;
import vecutils;
import vector_combine;
import vplan_interleave;
import constfold;
import tti;
import tti_vec;
import slp_util;
import slp_tree;
import slp_sched;
import slp_loads;
import slp_build;
import slp_gather;
import slp_reorder;
import slp_minbw;
import slp_bvcost;
import slp_entrycost;
import slp_treecost;

// ---------------------------------------------------------------- per-function state (BoUpSLP members)
let SH_GSES: i64 = 50;      // GatherShuffleExtractSeq membership
let SH_CSEB: i64 = 51;      // CSEBlocks
let SH_LI2POS: i64 = 52;    // LastInstructionToPos: instruction -> the stub position
let SH_VTMP: i64 = 53;      // short-lived sets of this file
let SH_VTMP2: i64 = 54;
var slp_gses: i32[>..<];    // GatherShuffleExtractSeq (SetVector order)
var slp_cseb: i32[>..<];    // CSEBlocks
var slp_dels: i32[>..<];    // DeletedInstructions, insertion order
var slp_postponed: i32[>..<]; // PostponedGathers (SetVector order)
var svt_stk: i32[>..<];     // operand vectors across recursive vectorizeTree calls

fn slp_vec_function_begin() {
    sh_clear(SH_GSES); sh_clear(SH_CSEB); sh_clear(SH_LI2POS);
    slp_gses.clear(); slp_cseb.clear(); slp_dels.clear(); svt_stk.clear();
}
fn sv_fail(what: const u8[:]) { slp_fail(what); }
// eraseInstruction(I): deletion is deferred to the end of the function (~BoUpSLP)
fn slp_erase_instruction(i: i32) { if sh_add(SH_DELINST, i as i64, 0) { slp_dels.push(i); } }
fn slp_cse_block_add(b: i32) { if sh_add(SH_CSEB, b as i64, 0) { slp_cseb.push(b); } }
// GatherShuffleExtractSeq.insert(I); CSEBlocks.insert(I->getParent())
fn slp_gses_add(v: i32) {
    if !is_inst(v) { return; }
    if sh_add(SH_GSES, v as i64, 0) { slp_gses.push(v); }
    slp_cse_block_add(inst_parent(v));
}

// ---------------------------------------------------------------- the IRBuilder
struct SIP { bb: i32, pos: i32, head: bool, dl: i32 }
fn sip_save() -> SIP { SIP { bb: vcb_bb, pos: vcb_pos, head: vcb_head, dl: vcb_dl } }
fn sip_restore(s: SIP) { vcb_bb = s.bb; vcb_pos = s.pos; vcb_head = s.head; vcb_dl = s.dl; }
// SetInsertPoint(BB, It): the debug location of It unless It is end()
fn sip_set(bb: i32, pos: i32, head: bool) {
    vcb_bb = bb; vcb_pos = pos; vcb_head = head;
    if pos >= 0 { vcb_dl = inst_get_md(pos, 0); }
}
// SetInsertPoint(I)
fn sip_set_inst(i: i32) { sip_set(inst_parent(i), i, false); }
fn sip_insert_block() -> i32 { vcb_bb }
// GetInsertPoint() as an instruction (-1 = end())
fn sip_pos() -> i32 { vcb_pos }

// CreateIntCast(V, DestTy, isSigned)
fn sv_int_cast(v: i32, ty: i32, signed: bool) -> i32 {
    if vals[v].ty as i32 == ty { return v; }
    let sb = ty_bits(ty_scalar(vals[v].ty));
    let db = ty_bits(ty_scalar(ty));
    let o = if sb == db { OP_BITCAST } else if sb > db { OP_TRUNC } else if signed { OP_SEXT } else { OP_ZEXT };
    return vcb_cast(o, v, ty, "");
}
fn sv_known_non_negative(v: i32) -> bool { mb_known_non_negative(v) }
fn sv_vf(v: i32) -> i64 { ty_count(vals[v].ty) }
fn sv_iota(n: i64, out: i32[>..<]&) { out.clear(); for k in n { out.push(k as i32); } }
fn sv_poison_mask(n: i64, out: i32[>..<]&) { out.clear(); for k in n { out.push(-1); } }

// ---------------------------------------------------------------- ShuffleIRBuilder
// createShuffleVector(V1, V2, Mask)
fn sib_ir_shuffle2(v1: i32, v2: i32, mask: const i32[:]) -> i32 {
    var a = v1;
    var b = v2;
    if vals[a].ty as i32 != vals[b].ty as i32 {
        if ty_bits(ty_scalar(vals[b].ty)) < ty_bits(ty_scalar(vals[a].ty)) {
            b = sv_int_cast(b, vals[a].ty, !sv_known_non_negative(b));
        } else {
            a = sv_int_cast(a, vals[b].ty, !sv_known_non_negative(a));
        }
    }
    let v = vcb_shuffle(a, b, mask, "");
    slp_gses_add(v);
    return v;
}
// createShuffleVector(V1, Mask)
fn sib_ir_shuffle1(v1: i32, mask: const i32[:]) -> i32 {
    if mask.len == 0 { return v1; }
    if mask.len == sv_vf(v1) && slp_is_identity_mask(mask, mask.len) { return v1; }
    let v = vcb_shuffle1(v1, mask, "");
    slp_gses_add(v);
    return v;
}
// resizeToMatch(V1, V2)
fn sib_ir_resize(v1: i32, v2: i32) -> i32, i32 {
    if vals[v1].ty as i32 == vals[v2].ty as i32 { return v1, v2; }
    let f1 = sv_vf(v1);
    let f2 = sv_vf(v2);
    let vf = if f1 > f2 { f1 } else { f2 };
    let mn = if f1 < f2 { f1 } else { f2 };
    var m: i32[>..<] = [];
    sv_poison_mask(vf, m);
    for k in mn { m[k] = k as i32; }
    let opv = if mn == f1 { v1 } else { v2 };
    let r = vcb_shuffle1(opv, m, "");
    slp_gses_add(r);
    if mn == f1 { return r, v2; }
    return v1, r;
}
// BaseShuffleAnalysis::createShuffle<Value *>(V1, V2, Mask, ShuffleIRBuilder, ScalarTy); v2 = -1 for none
fn sib_create_shuffle(v1_0: i32, v2_0: i32, mask0: const i32[:]) -> i32 {
    var v1 = v1_0;
    var v2 = v2_0;
    // REVEC: the "element" indices of a vector ScalarTy become lane indices
    var mask: i32[>..<] = [];
    slp_copy_list(mask0, mask);
    let stn = slp_num_elements(sib_sty);
    if stn != 1 { slp_transform_scalar_shuffle_to_vector(stn, mask); }
    if v2 >= 0 { let a, b = sib_ir_resize(v1, v2); v1 = a; v2 = b; }
    var vf = mask.len;
    if ty_kind(vals[v1].ty) == TK_FVEC { vf = sv_vf(v1); }
    if v2 >= 0 {
        var um: bool[>..<] = [];
        slp_build_use_mask(vf, mask, 1, um);
        if !vx_undef_all(v2, true, um) {
            var op1 = v1;
            var op2 = v2;
            let vf2 = sv_vf(v1);
            var cm1: i32[>..<] = [];
            var cm2: i32[>..<] = [];
            for k in mask.len { cm1.push(-1); cm2.push(-1); }
            for i in mask.len {
                if (mask[i] as i64) < vf2 { cm1[i] = mask[i]; } else { cm2[i] = (mask[i] as i64 - vf2) as i32; }
            }
            loop {
                let p1 = op1;
                let p2 = op2;
                let i1, n1 = bsa_peek_through_shuffles(op1, cm1, false);
                op1 = n1;
                let i2, n2 = bsa_peek_through_shuffles(op2, cm2, false);
                op2 = n2;
                if is_inst_op(op1, OP_SHUFFLEVECTOR) && is_inst_op(op2, OP_SHUFFLEVECTOR) {
                    let sv1 = op1;
                    let sv2 = op2;
                    var e1: i32[>..<] = [];
                    for k in mask.len { e1.push(-1); }
                    for i in cm1.len { if cm1[i] != -1 { e1[i] = sv_at(sv1, cm1[i] as i64); } }
                    var um1: bool[>..<] = [];
                    slp_build_use_mask(sv_vf(op(sv1, 1)), e1, 1, um1);
                    var e2: i32[>..<] = [];
                    for k in cm2.len { e2.push(-1); }
                    for i in cm2.len { if cm2[i] != -1 { e2[i] = sv_at(sv2, cm2[i] as i64); } }
                    var um2: bool[>..<] = [];
                    slp_build_use_mask(sv_vf(op(sv2, 1)), e2, 1, um2);
                    if vals[op(sv1, 0)].ty as i32 == vals[op(sv2, 0)].ty as i32 && vals[op(sv1, 0)].ty as i32 != vals[sv1].ty as i32 &&
                       vx_undef_all(op(sv1, 1), false, um1) && vx_undef_all(op(sv2, 1), false, um2) {
                        op1 = op(sv1, 0);
                        op2 = op(sv2, 0);
                        var s1: i32[>..<] = [];
                        sv_copy(sv1, s1);
                        var lvf = s1.len;
                        if ty_kind(vals[op1].ty) == TK_FVEC { lvf = sv_vf(op1); }
                        bsa_combine_masks(lvf, s1, cm1);
                        slp_copy_list(s1, cm1);
                        var s2: i32[>..<] = [];
                        sv_copy(sv2, s2);
                        lvf = s2.len;
                        if ty_kind(vals[op2].ty) == TK_FVEC { lvf = sv_vf(op2); }
                        bsa_combine_masks(lvf, s2, cm2);
                        slp_copy_list(s2, cm2);
                    }
                }
                if p1 == op1 && p2 == op2 { break; }
            }
            let ra, rb = sib_ir_resize(op1, op2);
            op1 = ra;
            op2 = rb;
            let a = sv_vf(op1);
            let b = sv_vf(op2);
            let vf3 = if a > b { a } else { b };
            for i in mask.len {
                if cm2[i] != -1 { cm1[i] = (cm2[i] as i64 + (if op1 == op2 { 0 } else { vf3 })) as i32; }
            }
            if op1 == op2 {
                if slp_is_identity_mask(cm1, vf3) { return op1; }
                if slp_is_zero_elt_splat_mask(cm1, vf3) && is_inst_op(op1, OP_SHUFFLEVECTOR) {
                    var sm: i32[>..<] = [];
                    sv_copy(op1, sm);
                    if slp_lists_equal(sm, cm1) { return op1; }
                }
            }
            return sib_ir_shuffle2(op1, if op1 == op2 { c_poison(vals[op1].ty) } else { op2 }, cm1);
        }
    }
    if is_poison(v1) { return c_poison(slp_widened_type(ty_scalar(vals[v1].ty), mask.len)); }
    var nm: i32[>..<] = [];
    slp_copy_list(mask, nm);
    let ident, nv1 = bsa_peek_through_shuffles(v1, nm, true);
    if !ident { return sib_ir_shuffle1(nv1, nm); }
    return nv1;
}

// ---------------------------------------------------------------- ShuffleInstructionBuilder (one at a time)
var sib_sty: i32 = -1;         // ScalarTy
var sib_in: i32[>..<];         // InVectors
var sib_cm: i32[>..<];         // CommonMask
fn sib_begin(sty: i32) { sib_sty = sty; sib_in.clear(); sib_cm.clear(); }
fn sib_transform_after(mask_copy_from_cm: bool) {
    // transformMaskAfterShuffle(CommonMask, CommonMask)
    for i in sib_cm.len { if sib_cm[i] != -1 { sib_cm[i] = i as i32; } }
}
// castToScalarTyElem(V, IsSigned); signed: 0 false, 1 true, -1 unset
fn sib_cast_to_sty_elem(v: i32, signed: i64) -> i32 {
    let vt = vals[v].ty;
    if ty_scalar(vt) == ty_scalar(sib_sty) { return v; }
    let s = if signed < 0 { !sv_known_non_negative(v) } else { signed == 1 };
    return sv_int_cast(v, ty_vector(ty_scalar(sib_sty), ty_count(vt), false), s);
}
// getVectorizedValue(E)
fn sib_vectorized_value(e: i32) -> i32 {
    let vec = slp_te[e].vv;
    if !ty_is_int(ty_scalar(vals[vec].ty)) { return vec; }
    var any = false;
    for v in te_scalars(e) { if !is_poison(v) && !sv_known_non_negative(v) { any = true; break; } }
    return sib_cast_to_sty_elem(vec, if any { 1 } else { 0 });
}
fn sib_vfx(v: i32) -> i64 { sv_vf(v) }
// add(V1, V2, Mask)
fn sib_add2(v1_0: i32, v2_0: i32, mask: const i32[:]) {
    var v1 = sib_cast_to_sty_elem(v1_0, -1);
    let v2 = sib_cast_to_sty_elem(v2_0, -1);
    if sib_in.len == 0 {
        sib_in.push(v1); sib_in.push(v2);
        slp_copy_list(mask, sib_cm);
        return;
    }
    var vec = sib_in[0];
    if sib_in.len == 2 {
        vec = sib_create_shuffle(vec, sib_in[1], sib_cm);
        sib_transform_after(true);
    } else if sv_vf(vec) != mask.len {
        vec = sib_create_shuffle(vec, -1, sib_cm);
        sib_transform_after(true);
    }
    v1 = sib_create_shuffle(v1, v2, mask);
    let a = sib_get_vf(v1);
    let b = sib_get_vf(vec);
    let vf = if a > b { a } else { b };
    for i in sib_cm.len { if mask[i] != -1 { sib_cm[i] = (i + vf) as i32; } }
    sib_in[0] = vec;
    if sib_in.len == 2 { sib_in[1] = v1; } else { sib_in.push(v1); }
}
// add(V1, Mask)
fn sib_add(v1_0: i32, mask: const i32[:]) {
    var v1 = sib_cast_to_sty_elem(v1_0, -1);
    if sib_in.len == 0 {
        sib_in.push(v1);
        slp_copy_list(mask, sib_cm);
        return;
    }
    var it: i64 = -1;
    for k in sib_in.len { if sib_in[k] == v1 { it = k; break; } }
    if it < 0 {
        if sib_in.len == 2 || vals[sib_in[0]].ty as i32 != vals[v1].ty as i32 {
            var v = sib_in[0];
            if sib_in.len == 2 {
                v = sib_create_shuffle(sib_in[0], sib_in[1], sib_cm);
                sib_transform_after(true);
            } else if sv_vf(v) != sib_cm.len {
                v = sib_create_shuffle(sib_in[0], -1, sib_cm);
                sib_transform_after(true);
            }
            let vf = if sib_cm.len > mask.len { sib_cm.len } else { mask.len };
            for i in sib_cm.len {
                if sib_cm[i] == -1 && mask[i] != -1 {
                    sib_cm[i] = if vals[v].ty as i32 != vals[v1].ty as i32 { (i + vf) as i32 } else { (mask[i] as i64 + sib_get_vf(v1)) as i32 };
                }
            }
            if vals[v].ty as i32 != vals[v1].ty as i32 { v1 = sib_create_shuffle(v1, -1, mask); }
            sib_in[0] = v;
            if sib_in.len == 2 { sib_in[1] = v1; } else { sib_in.push(v1); }
            return;
        }
        for i in sib_cm.len {
            if mask[i] != -1 && sib_cm[i] == -1 { sib_in.push(v1); break; }
        }
    }
    var vf: i64 = 0;
    for v in sib_in { if sib_get_vf(v) > vf { vf = sib_get_vf(v); } }
    for i in sib_cm.len {
        if mask[i] != -1 && sib_cm[i] == -1 { sib_cm[i] = (mask[i] as i64 + (if it == 0 { 0 } else { vf })) as i32; }
    }
}
// BaseShuffleAnalysis::getVF(V): the element count in ScalarTy units (REVEC)
fn sib_get_vf(v: i32) -> i64 { sv_vf(v) / slp_num_elements(sib_sty) }
fn sib_add_te(e: i32, mask: const i32[:]) { sib_add(sib_vectorized_value(e), mask); }
fn sib_add_te2(e1: i32, e2: i32, mask: const i32[:]) {
    let a = sib_vectorized_value(e1);
    let b = sib_vectorized_value(e2);
    sib_add2(a, b, mask);
}
// addOrdered(V1, Order)
fn sib_add_ordered(v1: i32, order: const i32[:]) {
    var nm: i32[>..<] = [];
    slp_inverse_permutation(order, nm);
    sib_add(v1, nm);
}
// the first part of finalize(..., Action): returns Vec (resized to VF)
fn sib_finalize_action_begin(vf: i64) -> i32 {
    var vec = sib_in[0];
    if sib_in.len == 2 {
        vec = sib_create_shuffle(vec, sib_in[1], sib_cm);
        sib_in.pop();
    } else {
        vec = sib_create_shuffle(vec, -1, sib_cm);
    }
    sib_transform_after(true);
    let vvf = sv_vf(vec);
    if vvf < vf {
        var rm: i32[>..<] = [];
        sv_poison_mask(vf, rm);
        for k in vvf { rm[k] = k as i32; }
        vec = sib_create_shuffle(vec, -1, rm);
    }
    return vec;
}
fn sib_finalize_action_end(vec: i32) { sib_in[0] = vec; }
// createInsertVector(Builder, Vec, V, Index) without a generator: resize V, then insert it with a shuffle
fn sv_create_insert_vector_plain(vec: i32, v: i32, index: i64) -> i32 {
    if is_poison(vec) && is_poison(v) { return vec; }
    let subvf = sv_vf(v);
    let vecvf = sv_vf(vec);
    var mask: i32[>..<] = [];
    sv_poison_mask(vecvf, mask);
    if is_poison(vec) {
        for j in subvf { mask[index + j] = j as i32; }
        return vcb_shuffle1(v, mask, "");
    }
    for j in vecvf { mask[j] = j as i32; }
    for j in subvf { mask[index + j] = (vecvf + j) as i32; }
    var rm: i32[>..<] = [];
    sv_poison_mask(vecvf, rm);
    for j in subvf { rm[j] = j as i32; }
    let r = vcb_shuffle1(v, rm, "");
    return vcb_shuffle(vec, r, mask, "");
}
// createInsertVector(Builder, Vec, V, Index, Generator = ShuffleInstructionBuilder::createShuffle)
fn sv_create_insert_vector(vec: i32, v: i32, index: i64) -> i32 {
    if is_poison(vec) && is_poison(v) { return vec; }
    let subvf = sv_vf(v);
    let vecvf = sv_vf(vec);
    var mask: i32[>..<] = [];
    sv_poison_mask(vecvf, mask);
    if is_poison(vec) {
        for j in subvf { mask[index + j] = j as i32; }
        return vcb_shuffle1(v, mask, "");
    }
    for j in vecvf { mask[j] = j as i32; }
    for j in subvf { mask[index + j] = (vecvf + j) as i32; }
    return sib_create_shuffle(vec, v, mask);
}
// finalize(ExtMask, SubVectors, SubVectorsMask)
fn sib_finalize(ext: const i32[:], sub_te: const i32[:], sub_idx: const i64[:], sub_mask: const i32[:]) -> i32 {
    if sub_te.len > 0 {
        var vec = sib_in[0];
        if sib_in.len == 2 {
            vec = sib_create_shuffle(vec, sib_in[1], sib_cm);
            sib_in.pop();
        } else {
            vec = sib_create_shuffle(vec, -1, sib_cm);
        }
        sib_transform_after(true);
        fn create_sub_vectors(v0: i32) -> i32 {
            var v = v0;
            for k in sub_te.len {
                let e = sub_te[k];
                let idx = sub_idx[k];
                let sv = sib_vectorized_value(e);
                // REVEC: the insertion index in lanes, and the shuffles of the insert by the scalar type (the masks
                // are already per lane)
                let ins_idx = idx * slp_num_elements(sib_sty);
                let orig_sty = sib_sty;
                sib_sty = ty_scalar(sib_sty);
                v = sv_create_insert_vector(v, sv, ins_idx);
                sib_sty = orig_sty;
                if sib_cm.len > 0 { for j in te_vector_factor(e) { sib_cm[idx + j] = (idx + j) as i32; } }
            }
            return v;
        }
        if sub_mask.len == 0 {
            vec = create_sub_vectors(vec);
        } else {
            var svm: i32[>..<] = [];
            sv_poison_mask(sib_cm.len, svm);
            for k in sub_mask.len { svm[k] = sub_mask[k]; }
            for k in sib_cm.len { if sib_cm[k] != -1 { svm[k] = sib_cm[k] + sib_cm.len as i32; } }
            let ins = create_sub_vectors(c_poison(vals[vec].ty));
            vec = sib_create_shuffle(ins, vec, svm);
            for k in sib_cm.len { if svm[k] != -1 { sib_cm[k] = k as i32; } }
        }
        sib_in[0] = vec;
    }
    if ext.len > 0 {
        if sib_cm.len == 0 {
            slp_copy_list(ext, sib_cm);
        } else {
            var nm: i32[>..<] = [];
            for k in ext.len { nm.push(if ext[k] == -1 { -1 } else { sib_cm[ext[k] as i64] }); }
            slp_copy_list(nm, sib_cm);
        }
    }
    if sib_cm.len == 0 { return sib_in[0]; }
    if sib_in.len == 2 { return sib_create_shuffle(sib_in[0], sib_in[1], sib_cm); }
    return sib_create_shuffle(sib_in[0], -1, sib_cm);
}

// Builder.CreateGEP(Ty, Ptr, {Idx}) (no flags; a constant pointer would need the ConstantFolder)
fn sv_gep(ty: i32, p: i32, idx: i32) -> i32 {
    if is_constant(p) { sv_fail("CreateGEP of a constant pointer vector (REVEC masked gather)"); }
    let g = create_inst(OP_GEP, vals[p].ty as i32, [p, idx]);
    insts[inst_of(g)].ty2 = ty;
    return vcb_insert(g, "");
}
// createExtractVector(Builder, Vec, SubVecVF, Index)
fn sv_create_extract_vector(vec: i32, subvf: i64, index: i64) -> i32 {
    var mask: i32[>..<] = [];
    for k in subvf { mask.push((index + k) as i32); }
    return vcb_shuffle1(vec, mask, "");
}

// ---------------------------------------------------------------- BoUpSLP::gather
// CheckPredecessor(InstBB, InsertBB)
fn sv_check_predecessor(inst_bb: i32, insert_bb0: i32) -> bool {
    var insert_bb = insert_bb0;
    sh_clear(SH_VTMP2);
    while insert_bb >= 0 && insert_bb != inst_bb && sh_add(SH_VTMP2, insert_bb as i64, 0) { insert_bb = single_pred(insert_bb); }
    return insert_bb >= 0 && insert_bb == inst_bb;
}
// CreateInsertElement(Vec, V, Pos, Ty)
fn sv_create_insert_element(vec0: i32, v: i32, pos: i64, ty: i32) -> i32 {
    var scalar = v;
    if is_inst_op(scalar, OP_TRUNC) && (insts[inst_of(scalar)].flags & FL_NUW) != 0 {
        insts[inst_of(scalar)].flags = insts[inst_of(scalar)].flags & ~FL_NUW;
    }
    var vv = v;
    if vals[scalar].ty as i32 != ty {
        if is_inst_op(scalar, OP_SEXT) || is_inst_op(scalar, OP_ZEXT) {
            let o = op(scalar, 0);
            if !is_inst(o) || !(slp_is_deleted(o) || slp_is_vectorized(o)) { vv = o; }
        }
        scalar = sv_int_cast(vv, ty, !sv_known_non_negative(scalar));
    }
    var vec: i32 = -1;
    var inselt: i32 = -1;
    if ty_kind(vals[scalar].ty) == TK_FVEC {
        // REVEC: a subvector insert
        vec = sv_create_insert_vector_plain(vec0, scalar, pos * ty_count(vals[scalar].ty));
        if !is_inst(vec) { return vec; }
        inselt = vec;
    } else {
        vec = vcb_insert_elt(vec0, scalar, c_int(T_I64, pos), "");
        if !is_inst_op(vec, OP_INSERTELEMENT) { return vec; }
        inselt = vec;
    }
    slp_gses_add(inselt);
    if is_inst(vv) {
        var found: i32 = -1;
        var c = slp_tree_entries_head(vv);
        while c >= 0 {
            let t = slp_lk[c].x;
            c = slp_lk[c].next;
            if !slp_is_transformed_to_gather(t) && !slp_is_deleted_node(t) { found = t; break; }
        }
        if found >= 0 {
            var user_op: i32 = -1;
            if scalar != vv {
                if is_inst(scalar) { user_op = scalar; }
            } else {
                if ty_is_vector(vals[vv].ty) {
                    if is_inst_op(inselt, OP_SHUFFLEVECTOR) && op(inselt, 0) != vv && op(inselt, 1) != vv {
                        // the shufflevector of the resize uses V
                        fn find_operand(x: i32, v: i32) -> i32 {
                            if is_inst_op(x, OP_SHUFFLEVECTOR) && (op(x, 0) == v || op(x, 1) == v) { return x; }
                            return -1;
                        }
                        var u = find_operand(op(inselt, 0), vv);
                        if u < 0 { u = find_operand(op(inselt, 1), vv); }
                        if u < 0 { fatal("internal: SLP: Failed to find shufflevector, caused by resize."); }
                        inselt = u;
                    } else if slp_revec && is_inst_op(inselt, OP_SHUFFLEVECTOR) {
                        // the gather used V directly as a shufflevector operand: a nullptr-User external use
                        let fl = te_find_lane(found, vv);
                        slp_eu.push(SEU { scalar: vv, user: -1, te: found, lane: fl });
                        sh_add(SH_EUNONU, vv as i64, 0);
                    }
                }
                user_op = inselt;
            }
            if user_op >= 0 {
                let lane = te_find_lane(found, vv);
                slp_eu.push(SEU { scalar: vv, user: user_op, te: found, lane: lane });
            }
        }
    }
    return vec;
}
// gather(VL, Root, ScalarTy, CreateShuffle = the builder's createShuffle); root = -1 for none
fn sv_gather(vl: const i32[:], root0: i32, sty: i32) -> i32 {
    var pp_v: i32[>..<] = [];
    var pp_i: i64[>..<] = [];
    sh_clear(SH_VTMP);
    let l = li_loop_for(sip_insert_block());
    for i in vl.len {
        let x = vl[i];
        if !is_inst(x) { continue; }
        let c = sv_check_predecessor(inst_parent(x), sip_insert_block()) || slp_is_vectorized(x) ||
                (l >= 0 && (root0 < 0 || lu_loop_inv(l, root0)) && loop_contains(l, inst_parent(x)));
        if c && sh_add(SH_VTMP, i as i64, 0) { pp_v.push(x); pp_i.push(i); }
    }
    let vecty = slp_widened_type(sty, vl.len);
    var vec = c_poison(vecty);
    var nonc: i64[>..<] = [];
    var mask: i32[>..<] = [];
    sv_iota(vl.len, mask);
    var root = root0;
    let orig_root = root0;
    if root >= 0 && is_inst_op(root, OP_SHUFFLEVECTOR) && is_poison(op(root, 1)) && vals[op(root, 0)].ty as i32 == vecty {
        root = op(root0, 0);
        sv_copy(root0, mask);
    }
    for i in vl.len {
        if sh_has(SH_VTMP, i as i64, 0) { continue; }
        if !slp_is_constant(vl[i]) { nonc.push(i); continue; }
        if is_poison(vl[i]) { continue; }
        vec = sv_create_insert_element(vec, vl[i], i, sty);
        mask[i] = (i + vl.len) as i32;
    }
    if root >= 0 {
        if is_poison(vec) {
            vec = orig_root;
        } else {
            vec = sib_create_shuffle(root, vec, mask);
            if is_inst(orig_root) && vals[orig_root].first_use < 0 {
                var used = false;
                for t in slp_te.len { if slp_te[t].vv == orig_root { used = true; break; } }
                if !used { slp_erase_instruction(orig_root); }
            }
        }
    }
    for i in nonc { vec = sv_create_insert_element(vec, vl[i], i, sty); }
    for k in pp_v.len { vec = sv_create_insert_element(vec, pp_v[k], pp_i[k], sty); }
    return vec;
}
fn lu_loop_inv(l: i32, v: i32) -> bool { !is_inst(v) || !loop_contains(l, inst_parent(v)) }
// the builder's gather(VL, MaskVF, Root)
fn sib_gather(vl: const i32[:], root: i32) -> i32 { sv_gather(vl, root, sib_sty) }
// needToDelay(E, Deps) once a dependency has no vector value yet: the stub `load <VF x ScalarTy>, ptr poison`, and
// processBuildVector's PostponedGathers.insert(E)
fn sib_need_to_delay(e: i32) -> i32 {
    if !slp_contains(slp_postponed, e) { slp_postponed.push(e); }
    let vt = slp_widened_type(sib_sty, te_vector_factor(e));
    let pt = ty_ptr(0);
    return vcb_load(vt, c_poison(pt), dl_align(vt, true), "");
}

// ---------------------------------------------------------------- adjustExtracts (codegen)
fn sib_adjust_extracts(e: i32, mask: i32[>..<]&, kinds: const i64[:], nparts: i64) -> i32, bool {
    var bases: i32[>..<] = [];
    var vecbase: i32 = -1;
    var vl: i32[>..<] = [];
    slp_copy_list(te_scalars(e), vl);
    if slp_te[e].nreord > 0 {
        var rm: i32[>..<] = [];
        slp_copy_list(te_reorder(e), rm);
        slp_reorder_scalars(vl, rm);
    }
    fn front_vv(v: i32) -> i32 {
        let c = slp_tree_entries_head(v);
        if c >= 0 { return slp_te[slp_lk[c].x].vv; }
        return v;
    }
    for i in mask.len {
        let idx = mask[i];
        if idx == -1 { continue; }
        let ei = vl[i];
        vecbase = front_vv(op(ei, 0));
        if !slp_contains(bases, vecbase) { bases.push(vecbase); }
        var keep = !slp_has_one_use(ei) || sh_has(SH_EUORIG, ei as i64, 0);
        if !keep && slp_te[e].ui_te >= 0 && slp_te[e].ui_edge < 0 && !slp_is_vectorized(ei) {
            var c1: i64 = 0;
            var c2: i64 = 0;
            for x in te_scalars(e) { if x == ei { c1++; } }
            for x in te_scalars(slp_te[e].ui_te) { if x == ei { c2++; } }
            if c1 != c2 { keep = true; }
        }
        if !keep && nparts != 1 {
            var c: i64 = 0;
            for x in vl { if x == ei { c++; } }
            if c > 1 { keep = true; }
        }
        if !keep {
            var u = vals[ei].first_use;
            while u >= 0 && !keep {
                let usr = uses[u].user;
                u = uses[u].next;
                let n = slp_lk_count(SH_S2TE, usr as i64);
                if n == 0 || n > 1 { keep = true; break; }
                let ut = slp_lk[slp_tree_entries_head(usr)].x;
                if slp_is_deleted_node(ut) || slp_is_transformed_to_gather(ut) { keep = true; break; }
                if is_inst_op(usr, OP_GEP) && !slp_are_all_users_vectorized(usr, false) { keep = true; break; }
                var cnt: i64 = 0;
                for t in slp_te.len { if slp_te[t].ui_te == ut && slp_contains(vl, ei) { cnt++; } }
                if cnt != 1 { keep = true; break; }
            }
        }
        if keep { continue; }
        slp_erase_instruction(ei);
    }
    if nparts == 1 || bases.len == 1 { return sib_cast_to_sty_elem(vecbase, -1), false; }
    // UseVecBaseAsInput: shuffle each part independently, then join the parts into one long virtual vector
    var vec: i32 = -1;
    var vecmask: i32[>..<] = [];
    for k in mask.len { vecmask.push(-1); }
    let slice = slp_part_num_elems(vl.len, nparts);
    for part in nparts {
        let lim = slp_num_elems(vl.len, slice, part);
        let b = part * slice;
        var vf: i64 = 0;
        for i in lim {
            if mask[b + i] == -1 { continue; }
            let vo = front_vv(op(vl[b + i], 0));
            let n = ty_count(vals[vo].ty);
            if n > vf { vf = n; }
        }
        var base0: i32 = -1;
        var base1: i32 = -1;
        for i in lim {
            let ii = mask[b + i];
            if ii == -1 { continue; }
            let vo = sib_cast_to_sty_elem(front_vv(op(vl[b + i], 0)), -1);
            if (ii as i64) / vf == 0 { base0 = vo; } else { base1 = vo; }
        }
        if base0 < 0 { continue; }
        var sub: i32[>..<] = [];
        for i in lim { sub.push(mask[b + i]); }
        var subvec = base0;
        if base1 >= 0 {
            subvec = sib_create_shuffle(base0, base1, sub);
            for i in sub.len { if sub[i] != -1 { sub[i] = i as i32; } }
        }
        if vec < 0 {
            vec = subvec;
            for i in sub.len { vecmask[b + i] = sub[i]; }
        } else {
            var nvf = ty_count(vals[vec].ty);
            if vals[vec].ty != vals[subvec].ty { let sn = ty_count(vals[subvec].ty); if sn > nvf { nvf = sn; } }
            for i in sub.len { if sub[i] != -1 { sub[i] = (sub[i] as i64 + nvf) as i32; } }
            for i in sub.len { vecmask[b + i] = sub[i]; }
            vec = sib_create_shuffle(vec, subvec, vecmask);
            for i in vecmask.len { if vecmask[i] != -1 { vecmask[i] = i as i32; } }
        }
        for i in lim { mask[b + i] = sub[i]; }
    }
    for i in mask.len { mask[i] = vecmask[i]; }
    return vec, true;
}

// ---------------------------------------------------------------- processBuildVector<ShuffleInstructionBuilder>
fn slp_pbv_gen(e: i32, sty: i32) -> i32 {
    let vf = te_vector_factor(e);
    var need_freeze = false;
    var gs: i32[>..<] = [];
    slp_copy_list(te_scalars(e), gs);
    var sub_te: i32[>..<] = [];
    var sub_idx: i64[>..<] = [];
    if !(slp_te[e].state == TE_SPLIT && slp_is_transformed_to_gather(e)) {
        for k in te_comb_n(e) {
            let ei = te_comb_idx(e, k);
            let idx = te_comb_off(e, k) as i64;
            for j in te_vector_factor(ei) { gs[idx + j] = c_poison(vals[gs[idx + j]].ty); }
            sub_te.push(ei);
            sub_idx.push(idx);
        }
    }
    var rmask: i32[>..<] = [];
    slp_copy_list(te_reorder(e), rmask);
    if rmask.len > 0 { slp_reorder_scalars(gs, rmask); }
    var svmask: i32[>..<] = [];
    slp_inverse_permutation(te_reorder(e), svmask);
    if sub_te.len > 0 && svmask.len > 0 {
        for i in gs.len { if te_scalar(e, i) == gs[rmask[i] as i64] { svmask[rmask[i] as i64] = -1; } }
    } else {
        svmask.clear();
    }
    var stored: i32[>..<] = [];
    slp_copy_list(gs, stored);
    fn find_reused_splat(m: i32[>..<]&, input_vf: i64, i: i64, slice: i64, not_poisonous: bool) -> bool {
        if !slp_is_splat(te_scalars(e)) { return false; }
        var any_undef = false;
        for v in te_scalars(e) { if is_undef_or_poison(v) && !is_poison(v) { any_undef = true; break; } }
        if !any_undef { return false; }
        let ut = slp_te[e].ui_te;
        let edge = slp_te[e].ui_edge;
        if te_num_operands(ut) != 2 { return false; }
        if !not_poisonous {
            var it: i32 = -1;
            for t in (ut as i64 + 1)..slp_te.len {
                if slp_te[t].ui_te == ut && slp_te[t].ui_edge != edge { it = t as i32; break; }
            }
            if it < 0 { return false; }
            var g2: i32[>..<] = [];
            slp_copy_list(te_scalars(it), g2);
            if slp_te[it].nreord > 0 {
                slp_inverse_permutation(te_reorder(it), rmask);
                slp_reorder_scalars(g2, rmask);
            }
            for k in gs.len {
                let v0 = gs[k];
                let v1 = g2[k];
                if !(!is_undef_or_poison(v0) || is_poison(v0) || (is_undef_or_poison(v0) && !is_poison(v0) && slp_contains(te_scalars(e), v1))) { return false; }
            }
        }
        let es, eidx = slp_is_extract_subvector_mask(m, input_vf);
        if (m.len < input_vf && es && eidx == 0) || (m.len == input_vf && slp_is_identity_mask(m, m.len)) {
            let n = slp_num_elems(m.len, slice, i);
            for k in n { m[i * slice + k] = k as i32; }
        } else {
            var ival: i32 = -1;
            for x in m { if x != -1 { ival = x; break; } }
            let n = slp_num_elems(m.len, slice, i);
            for k in n { m[i * slice + k] = ival; }
        }
        return true;
    }
    sib_begin(sty);
    var res: i32 = -1;
    var mask: i32[>..<] = [];
    var emask: i32[>..<] = [];
    for k in gs.len { emask.push(-1); }
    var eshuf: i64[>..<] = [];
    var evb: i32 = -1;
    var use_vb = false;
    var gshuf: i64[>..<] = [];
    var ents: i32[>..<] = [];
    var nents: i32[>..<] = [];
    let osty: i32 = vals[gs[0]].ty;
    let vecty = slp_widened_type(sty, gs.len);
    var nparts = slp_number_of_parts(vecty, sty, gs.len);
    var all_undef = true;
    for v in gs { if !is_undef_or_poison(v) { all_undef = false; break; } }
    if !all_undef {
        var resized = false;
        slp_gather_extract_elements(gs, emask, nparts, eshuf);
        if eshuf.len > 0 {
            var delay = false;
            for idx in emask.len {
                if emask[idx] == -1 { continue; }
                var c = slp_tree_entries_head(op(stored[idx], 0));
                while c >= 0 {
                    if slp_te[slp_lk[c].x].vv < 0 { delay = true; }
                    c = slp_lk[c].next;
                }
            }
            if delay { return sib_need_to_delay(e); }
            let vb, ub = sib_adjust_extracts(e, emask, eshuf, nparts);
            use_vb = ub;
            if vb >= 0 {
                evb = vb;
                if ty_kind(vals[vb].ty) == TK_FVEC && vf == sv_vf(vb) && gs.len != vf {
                    resized = true;
                    while gs.len < vf { gs.push(c_poison(osty)); }
                    nparts = slp_number_of_parts(slp_widened_type(osty, vf), osty, vf);
                }
            }
        }
        var go = eshuf.len > 0 || !te_has_state(e) || te_opcode(e) != OP_LOAD;
        if !go {
            var any_load = false;
            for v in te_scalars(e) { if is_inst_op(v, OP_LOAD) { any_load = true; break; } }
            if (te_has_state(e) && te_opcode(e) == OP_LOAD) || any_load {
                for v in te_scalars(e) { if is_inst_op(v, OP_LOAD) && slp_is_vectorized(v) { go = true; break; } }
            }
        }
        if !go && te_has_state(e) && te_is_alt_shuffle(e) { go = true; }
        if !go {
            var all = true;
            for v in te_scalars(e) { if !slp_is_vectorized(v) { all = false; break; } }
            if all { go = true; }
        }
        if !go && slp_is_splat(te_scalars(e)) { go = true; }
        if !go && !slp_lists_equal(te_scalars(e), gs) && gs.len <= 2 { go = true; }
        if go { slp_gather_shuffled_entry(e, gs, mask, ents, nents, nparts, false, gshuf); }
        if gshuf.len > 0 {
            var delay = false;
            for p in nents.len { for j in nents[p] { if slp_te[ents[2 * p + j as i64]].vv < 0 { delay = true; } } }
            if delay { return sib_need_to_delay(e); }
            let f0 = ents[0];
            if gshuf.len == 1 && gshuf[0] == SK_PERMUTESINGLESRC && (te_is_same(f0, te_scalars(e)) || te_is_same(e, te_scalars(f0))) {
                if slp_dbg_on { errs("SLP: perfect diamond match for gather bundle "); slp_short_bundle_name(te_scalars(e), e); errs(".\n"); slp_dbg_flush(); }
                while mask.len < te_nscalars(e) { mask.push(-1); }
                while mask.len > te_nscalars(e) { mask.pop(); }
                if slp_te[f0].nreord == 0 && slp_te[e].nreord == 0 &&
                   ((slp_te[f0].nreuse == 0 && te_nscalars(e) == te_nscalars(f0)) || te_nscalars(e) == slp_te[f0].nreuse as i64) {
                    for k in mask.len { mask[k] = k as i32; }
                } else {
                    for i in te_nscalars(e) {
                        let v = te_scalar(e, i);
                        if is_poison(v) { mask[i] = -1; continue; }
                        mask[i] = te_find_lane(f0, v) as i32;
                    }
                }
                sib_in.clear(); sib_cm.clear();
                if (te_is_same(e, te_scalars(f0)) && slp_te[f0].nreuse == 0 && slp_te[f0].nreord == 0 && te_vector_factor(e) == te_vector_factor(f0)) ||
                   (slp_lists_equal(te_scalars(e), te_scalars(f0)) && slp_lists_equal(te_reorder(e), te_reorder(f0)) &&
                    slp_lists_equal(te_reuse(e), te_reuse(f0))) {
                    sv_iota(te_vector_factor(f0), mask);
                    sib_add_te(f0, mask);
                    return sib_finalize(slp_no_mask(), slp_no_mask(), slp_no_imask(), slp_no_mask());
                }
                sib_add_te(f0, mask);
                var cm: i32[>..<] = [];
                te_common_mask(e, cm);
                return sib_finalize(cm, slp_no_mask(), slp_no_imask(), slp_no_mask());
            }
            if !resized {
                var any = false;
                for p in nents.len { for j in nents[p] { if te_vector_factor(ents[2 * p + j as i64]) == vf { any = true; } } }
                if gs.len != vf && any { while gs.len < vf { gs.push(c_poison(osty)); } }
            }
            for i in mask.len { if mask[i] != -1 { gs[i] = c_poison(osty); } }
        }
    }
    fn try_pack_scalars(sc: i32[>..<]&, rm: i32[>..<]&, root_poison: bool) {
        let is_splat = root_poison && slp_is_splat(sc) && (sc.len > 2 || sc[0] == sc[sc.len - 1]);
        while sc.len < vf { sc.push(c_poison(osty)); }
        var undef_pos: i64[>..<] = [];
        var up_v: i32[>..<] = [];
        var up_i: i64[>..<] = [];
        var nnc: i64 = 0;
        var single: i64 = 0;
        for i in sc.len {
            let v = sc[i];
            if is_undef_or_poison(v) {
                if !is_poison(v) { rm[i] = i as i32; undef_pos.push(i); }
                continue;
            }
            if slp_is_constant(v) { rm[i] = i as i32; continue; }
            nnc++;
            single = i;
            let ov = v;
            sc[i] = c_poison(osty);
            if is_splat {
                sc[0] = ov;
                rm[i] = 0;
            } else {
                var pos: i64 = -1;
                for k in up_v.len { if up_v[k] == ov { pos = up_i[k]; break; } }
                if pos < 0 { up_v.push(ov); up_i.push(i); pos = i; }
                sc[pos] = ov;
                rm[i] = pos as i32;
            }
        }
        if nnc == 1 {
            if is_splat {
                rm.clear();
                for k in vf { rm.push(-1); }
                let t = sc[0]; sc[0] = sc[single]; sc[single] = t;
                if undef_pos.len > 0 && undef_pos[0] == 0 { sc[0] = c_undef(osty); }
            }
            rm[single] = single as i32;
        } else if undef_pos.len > 0 && is_splat {
            var it: i64 = -1;
            for k in sc.len {
                let v = sc[k];
                if is_undef_or_poison(v) { continue; }
                var ok = slp_is_vectorized(v) || is_guaranteed_not_to_be_poison(v, -1, 0);
                if !ok && slp_te[e].ui_te >= 0 {
                    var u = vals[v].first_use;
                    while u >= 0 {
                        let usr = uses[u].user;
                        let opno = slp_use_opno(u);
                        u = uses[u].next;
                        if slp_te[e].ui_edge != opno && slp_contains(te_scalars(slp_te[e].ui_te), usr) { ok = true; break; }
                    }
                }
                if ok { it = k; break; }
            }
            if it >= 0 {
                for i in undef_pos { rm[i] = it as i32; if i != it { sc[i] = c_poison(osty); } }
            } else {
                for i in undef_pos { rm[i] = -1; if is_undef_or_poison(sc[i]) { sc[i] = c_poison(osty); } }
                need_freeze = true;
            }
        }
    }
    if eshuf.len > 0 || gshuf.len > 0 {
        var non_poisoned = true;
        var used_in_expr = true;
        var vec1: i32 = -1;
        if eshuf.len > 0 {
            var vec2: i32 = -1;
            for i in emask.len { if mask.len > 0 && mask[i] != -1 { emask[i] = -1; } }
            if use_vb {
                vec1 = evb;
            } else {
                for i in emask.len {
                    if emask[i] == -1 { continue; }
                    if is_undef_or_poison(stored[i]) { continue; }
                    var vo = op(stored[i], 0);
                    let c = slp_tree_entries_head(vo);
                    if c >= 0 && slp_te[slp_lk[c].x].vv >= 0 { vo = slp_te[slp_lk[c].x].vv; }
                    if vec1 == -1 { vec1 = vo; } else if vec1 != vo { vec2 = vo; }
                }
            }
            if vec2 != -1 {
                used_in_expr = false;
                non_poisoned = non_poisoned && is_guaranteed_not_to_be_poison(vec1, -1, 0) && is_guaranteed_not_to_be_poison(vec2, -1, 0);
                sib_add2(vec1, vec2, emask);
            } else if vec1 != -1 {
                let np = is_guaranteed_not_to_be_poison(vec1, -1, 0);
                used_in_expr = used_in_expr && find_reused_splat(emask, sv_vf(vec1), 0, emask.len, np);
                sib_add(vec1, emask);
                non_poisoned = non_poisoned && np;
            } else {
                used_in_expr = false;
                sib_add(c_poison(vecty), emask);
            }
        }
        if gshuf.len > 0 {
            var slice = slp_part_num_elems(vf, nparts);
            if mask.len == te_nscalars(e) {
                slice = slp_part_num_elems(te_nscalars(e), slp_number_of_parts(vecty, sty, te_nscalars(e)));
            }
            var vm: i32[>..<] = [];
            for k in mask.len { vm.push(-1); }
            for i in nents.len {
                let n = nents[i] as i64;
                if n == 0 { continue; }
                let lim = slp_num_elems(mask.len, slice, i);
                for k in vm.len { vm[k] = -1; }
                for k in lim { vm[i * slice + k] = mask[i * slice + k]; }
                if n == 1 {
                    let f = ents[2 * i];
                    let fvv = slp_te[f].vv;
                    let np = if fvv >= 0 { is_guaranteed_not_to_be_poison(fvv, -1, 0) } else { true };
                    used_in_expr = used_in_expr && find_reused_splat(vm, te_vector_factor(f), i, slice, np);
                    sib_add_te(f, vm);
                    non_poisoned = non_poisoned && np;
                } else {
                    used_in_expr = false;
                    let f = ents[2 * i];
                    let b = ents[2 * i + 1];
                    sib_add_te2(f, b, vm);
                    if slp_te[f].vv >= 0 && slp_te[b].vv >= 0 {
                        non_poisoned = non_poisoned && is_guaranteed_not_to_be_poison(slp_te[f].vv, -1, 0) &&
                                       is_guaranteed_not_to_be_poison(slp_te[b].vv, -1, 0);
                    }
                }
            }
        }
        var nonc: i32[>..<] = [];
        slp_copy_list(gs, nonc);
        let emsz = emask.len;
        let msz = mask.len;
        let single_shuffle = eshuf.len == 0 || gshuf.len == 0;
        var ident_e = use_vb;
        if !ident_e {
            ident_e = true;
            for k in eshuf { let x = if k < 0 { SK_PERMUTETWOSRC } else { k }; if x != SK_PERMUTESINGLESRC { ident_e = false; } }
        }
        if ident_e {
            for x in emask { if x as i64 >= emsz { ident_e = false; } }
            ident_e = ident_e && slp_is_identity_mask(emask, emsz);
        }
        var ident_g = gshuf.len > 0;
        if ident_g {
            for k in gshuf { let x = if k < 0 { SK_PERMUTETWOSRC } else { k }; if x != SK_PERMUTESINGLESRC { ident_g = false; } }
            for x in mask { if x as i64 >= msz { ident_g = false; } }
            ident_g = ident_g && slp_is_identity_mask(mask, msz);
        }
        let ident_shuffle = ident_e || ident_g;
        var enough = single_shuffle;
        if enough {
            var no_undef = true;
            var any_const = false;
            for v in gs {
                if is_undef_or_poison(v) && !is_poison(v) { no_undef = false; }
                if is_constant(v) && !is_undef_or_poison(v) { any_const = true; }
            }
            enough = no_undef || any_const;
        }
        if enough {
            var cnt: i64 = 0;
            var any_def = false;
            for v in gs { if is_constant(v) && !is_poison(v) { cnt++; } if !is_undef_or_poison(v) { any_def = true; } }
            enough = !ident_shuffle || (gs.len == 2 && any_def) || cnt > 1;
        }
        for i in gs.len {
            if enough && is_constant(gs[i]) { nonc[i] = c_poison(osty); } else { gs[i] = c_poison(osty); }
        }
        var all_p = true;
        for v in gs { if !is_poison(v) { all_p = false; break; } }
        if !all_p {
            var bvm: i32[>..<] = [];
            for k in gs.len { bvm.push(-1); }
            try_pack_scalars(gs, bvm, true);
            let bv = sib_gather(gs, -1);
            sib_add(bv, bvm);
        }
        var plain = true;
        for v in nonc {
            if !(is_poison(v) || (single_shuffle && ((ident_shuffle && non_poisoned) || used_in_expr) && is_undef_or_poison(v))) { plain = false; break; }
        }
        if plain {
            res = sib_finalize(te_reuse(e), sub_te, sub_idx, svmask);
        } else {
            var vec = sib_finalize_action_begin(te_nscalars(e));
            let splat = slp_is_splat(nonc);
            var bvm: i32[>..<] = [];
            for k in sib_cm.len { bvm.push(-1); }
            try_pack_scalars(nonc, bvm, false);
            fn splat_profitable() -> bool {
                var v: i32 = -1;
                for x in nonc { if !is_undef_or_poison(x) { v = x; break; } }
                if is_inst_op(v, OP_EXTRACTELEMENT) || slp_is_vectorized(v) { return false; }
                var sc = tv_vec_inst(OP_INSERTELEMENT, vecty, 0, c_poison(vecty), v, TCK_RECIP_THROUGHPUT);
                var nm: i32[>..<] = [];
                slp_copy_list(sib_cm, nm);
                for k in bvm.len { if bvm[k] != -1 { nm[k] = sib_cm.len as i32; } }
                sc = tc_add(sc, slp_shuffle_cost(SK_PERMUTETWOSRC, vecty, nm, 0, -1));
                var fi: i64 = 0;
                for x in sib_cm { if x != -1 { fi = x as i64; break; } }
                var bc = tv_vec_inst(OP_INSERTELEMENT, vecty, fi, vec, v, TCK_RECIP_THROUGHPUT);
                var np: i64 = 0;
                for x in bvm { if x == -1 { np++; } }
                if np < bvm.len - 1 {
                    var nm2: i32[>..<] = [];
                    slp_copy_list(sib_cm, nm2);
                    for k in bvm.len { if bvm[k] != -1 { nm2[k] = bvm[k]; } }
                    bc = tc_add(bc, slp_shuffle_cost(SK_PERMUTESINGLESRC, vecty, nm2, 0, -1));
                }
                return sc <= bc;
            }
            if !splat || sib_cm.len <= 2 || !splat_profitable() {
                for k in bvm.len { if bvm[k] != -1 { sib_cm[k] = bvm[k]; } }
                vec = sib_gather(nonc, vec);
            } else {
                var v: i32 = -1;
                for x in nonc { if !is_undef_or_poison(x) { v = x; break; } }
                var values: i32[>..<] = [];
                for k in nonc.len { values.push(c_poison(sty)); }
                values[0] = v;
                var bv = sib_gather(values, -1);
                var sm: i32[>..<] = [];
                for x in bvm { sm.push(if x == -1 { -1 } else { 0 }); }
                if !slp_is_identity_mask(sm, vf) { bv = sib_create_shuffle(bv, -1, sm); }
                for k in bvm.len { if bvm[k] != -1 { sib_cm[k] = (bvm.len + k) as i32; } }
                vec = sib_create_shuffle(vec, bv, sib_cm);
                for k in sib_cm.len { if sib_cm[k] != -1 { sib_cm[k] = k as i32; } }
            }
            sib_finalize_action_end(vec);
            res = sib_finalize(te_reuse(e), sub_te, sub_idx, svmask);
        }
    } else if !slp_all_constant(gs) {
        var rm: i32[>..<] = [];
        for k in gs.len { rm.push(-1); }
        try_pack_scalars(gs, rm, true);
        let bv = sib_gather(gs, -1);
        sib_add(bv, rm);
        res = sib_finalize(te_reuse(e), sub_te, sub_idx, svmask);
    } else {
        var m2: i32[>..<] = [];
        for v in gs { m2.push(-1); }
        for i in gs.len { if !is_poison(gs[i]) { m2[i] = i as i32; } }
        let bv = sib_gather(gs, -1);
        sib_add(bv, m2);
        res = sib_finalize(te_reuse(e), sub_te, sub_idx, svmask);
    }
    if need_freeze { res = vcb_freeze(res, ""); }
    return res;
}

// createBuildVector(E, ScalarTy)
recursive fn slp_create_build_vector(e: i32, sty: i32) -> i32 {
    if slp_te[e].state != TE_SPLIT || !slp_is_transformed_to_gather(e) {
        for k in te_comb_n(e) { slp_vt(te_comb_idx(e, k)); }
    }
    return slp_pbv_gen(e, sty);
}

// ---------------------------------------------------------------- setInsertPointAfterBundle
recursive fn slp_set_insert_point_after_bundle(e: i32) {
    let front = te_main(e);
    let last = slp_last_instruction_in_bundle(e);
    let bb = inst_parent(last);
    let is_phi = iop(last) == OP_PHI;
    var pos = last;
    var head = false;
    if is_phi {
        pos = first_non_phi(bb);
        head = true;
        if pos >= 0 && iop(pos) == OP_LANDINGPAD { pos = inst_next(pos); head = false; }
    }
    var at_last = is_phi;
    if !at_last && !te_is_gather(e) && slp_te[e].state != TE_SPLIT {
        if slp_te[e].no_sched { at_last = true; }
        else if te_has_copyable_elements(e) && !te_is_copyable_element(e, last) && slp_is_used_outside_block(last) { at_last = true; }
    }
    if !at_last && slp_gathered_loads_first >= 0 && (e as i64) >= slp_gathered_loads_first && !te_is_gather(e) && te_opcode(e) == OP_LOAD {
        at_last = true;
    }
    if at_last {
        sip_set(bb, pos, head);
    } else {
        sip_set(bb, inst_next(last), false);
        let res = sh_get(SH_LI2POS, last as i64, 0, -1) as i32;
        if res >= 0 {
            sip_set(bb, res, false);
        } else {
            let pt = ty_ptr(0);
            let stub = vcb_load(pt, c_poison(pt), dl_align(pt, true), "");
            sip_set(bb, stub, false);
            slp_erase_instruction(stub);
            if slp_te[e].state != TE_SPLIT { sh_set(SH_LI2POS, last as i64, 0, stub as i64); }
        }
    }
    vcb_dl = inst_get_md(front, 0);
}

// ---------------------------------------------------------------- vectorizeTree(TreeEntry *E)
recursive fn slp_vt(e: i32) -> i32 {
    let saved = sip_save();
    let r = slp_vt_body(e);
    sip_restore(saved);
    return r;
}
// vectorizeTree(E) of a SplitVectorize node
recursive fn slp_vt_split(e: i32, sty: i32) -> i32 {
    slp_set_insert_point_after_bundle(e);
    let t1 = te_comb_idx(e, 0);
    let t2 = te_comb_idx(e, te_comb_n(e) - 1);
    var op1 = slp_vt(t1);
    var op2 = slp_vt(t2);
    let v0 = te_scalar(e, 0);
    fn signedness(t: i32) -> bool {
        if slp_te[t].mbw > 0 { return slp_te[t].mbw_s; }
        // LLVM tests the entry's first scalar for poison here, not R
        if is_poison(v0) { return false; }
        for r in te_scalars(t) { if !sv_known_non_negative(r) { return true; } }
        return false;
    }
    if ty_elem(vals[op1].ty) != ty_scalar(sty) { op1 = sv_int_cast(op1, slp_widened_type(sty, sv_vf(op1)), signedness(t1)); }
    if ty_elem(vals[op2].ty) != ty_scalar(sty) { op2 = sv_int_cast(op2, slp_widened_type(sty, sv_vf(op2)), signedness(t2)); }
    let off = te_comb_off(e, te_comb_n(e) - 1) as i64;
    // REVEC: every "scalar" is Scale lanes
    let scale = slp_num_elements(sty);
    if slp_te[e].nreord == 0 {
        var mask: i32[>..<] = [];
        sv_poison_mask(te_vector_factor(e), mask);
        for j in off { mask[j] = j as i32; }
        if scale != 1 { slp_transform_scalar_shuffle_to_vector(scale, mask); }
        var vec = vcb_shuffle1(op1, mask, "");
        vec = sv_create_insert_vector_plain(vec, op2, off * scale);
        slp_te[e].vv = vec;
        return vec;
    }
    var cvf = te_vector_factor(t1);
    if te_vector_factor(t2) > cvf { cvf = te_vector_factor(t2); }
    cvf *= scale;
    // copy(createReplicatedMask(Scale, VF * Scale), Mask.begin()) into a CommonVF-sized mask
    fn replicated_resize(opv: i32, vf: i64) -> i32 {
        let n = vf * scale * scale;
        if n > cvf { sv_fail("REVEC split node resize (createReplicatedMask overflows the CommonVF mask in LLVM)"); }
        var mask: i32[>..<] = [];
        sv_poison_mask(cvf, mask);
        for k in n { mask[k] = (k / scale) as i32; }
        return vcb_shuffle1(opv, mask, "");
    }
    if sv_vf(op1) != cvf { op1 = replicated_resize(op1, te_vector_factor(t1)); }
    if sv_vf(op2) != cvf { op2 = replicated_resize(op2, te_vector_factor(t2)); }
    var sm: i32[>..<] = [];
    te_split_mask(e, sm);
    let vec = vcb_shuffle(op1, op2, sm, "");
    slp_te[e].vv = vec;
    return vec;
}
// vectorizeOperand(E, NodeIdx)
recursive fn slp_vop(e: i32, k: i64) -> i32 { slp_vt(slp_operand_entry(e, k)) }
// the ScalarTy of E (getValueType of the first scalar, narrowed by MinBWs)
fn slp_vt_scalar_ty(e: i32) -> i32 {
    var sty = slp_value_type(te_scalar(e, 0), false);
    if slp_te[e].mbw > 0 {
        let vt = ty_kind(sty) == TK_FVEC;
        let n = if vt { ty_count(sty) } else { 0 };
        sty = ty_int(slp_te[e].mbw as i64);
        if vt { sty = slp_widened_type(sty, n); }
    }
    return sty;
}
// GetOperandSignedness(Idx)
fn slp_operand_signedness(e: i32, k: i64) -> bool {
    let ope = slp_operand_entry(e, k);
    if slp_te[ope].mbw > 0 { return slp_te[ope].mbw_s; }
    let v = te_scalar(e, 0);
    for r in te_scalars(ope) {
        if is_poison(v) { continue; }
        if !sv_known_non_negative(r) { return true; }
    }
    return false;
}
// Builder.CreateExtractValue(Agg, EV->getIndices()) (ConstantFolder: constants fail loudly)
fn sv_extract_value_like(agg: i32, ev: i32) -> i32 {
    if is_constant(agg) { sv_fail("CreateExtractValue of a constant struct of vectors"); }
    let x = insts[inst_of(ev)];
    var t = vals[agg].ty as i32;
    for k in x.naux as i64 {
        let ix = ints[x.aux as i64 + k] as i64;
        if ty_is_struct(t) { t = ty_field(t, ix); } else { t = ty_elem(t); }
    }
    let e = create_inst(OP_EXTRACTVALUE, t, [agg]);
    let at = ints.len as i32;
    for k in x.naux as i64 { let ix = ints[x.aux as i64 + k]; ints.push(ix); }
    insts[inst_of(e)].aux = at;
    insts[inst_of(e)].naux = x.naux;
    return vcb_insert(e, "");
}
// FinalShuffle(V, E)
fn slp_final_shuffle(v: i32, e: i32, sty: i32) -> i32 {
    if ty_is_struct(sty) { return v; }
    sib_begin(sty);
    let st = slp_te[e].state;
    let reverse = slp_te[e].nreord > 0 && slp_is_reverse_order(te_reorder(e));
    if (st == TE_STRIDED && reverse) || st == TE_COMPRESS {
        sib_add(v, slp_no_mask());
    } else if te_opcode(e) == OP_STORE && (st == TE_VECTORIZE || st == TE_STRIDED || st == TE_EXPAND) {
        sib_add(v, te_reorder(e));
    } else {
        sib_add_ordered(v, te_reorder(e));
    }
    var sub_te: i32[>..<] = [];
    var sub_idx: i64[>..<] = [];
    for k in te_comb_n(e) { sub_te.push(te_comb_idx(e, k)); sub_idx.push(te_comb_off(e, k) as i64); }
    return sib_finalize(te_reuse(e), sub_te, sub_idx, slp_no_mask());
}
// PropagateIRFlags(V, Opcode, VL); use_vl = false: E->Scalars
fn slp_propagate_flags(e: i32, v: i32, opcode0: i64, vl: const i32[:], use_vl: bool) -> i32 {
    let scalars = if use_vl { vl } else { te_scalars(e) };
    var uniq: i32[>..<] = [];
    sh_clear(SH_VTMP);
    for s in scalars {
        if !is_inst(s) { continue; }
        if te_has_copyable_elements(e) && te_is_copyable_element(e, s) { continue; }
        if sh_add(SH_VTMP, s as i64, 0) { uniq.push(s); }
    }
    let opcode = if opcode0 == 0 { te_opcode(e) } else { opcode0 };
    let no_mbw = slp_te[e].mbw == 0;
    vu_propagate_ir_flags(v, uniq, -1, no_mbw);
    if !is_inst(v) { return v; }
    let i = v;
    vig_propagate_metadata(i, uniq);
    let x = inst_of(i);
    if te_has_copyable_elements(e) && is_fp_math_operator(i) {
        var nnan = true;
        var ninf = true;
        for s in scalars {
            if !te_is_copyable_element(e, s) { continue; }
            if is_inst(s) && is_fp_math_operator(s) {
                let f = insts[inst_of(s)].fmf;
                nnan = nnan && (f & FMF_NNAN) != 0;
                ninf = ninf && (f & FMF_NINF) != 0;
                continue;
            }
            if vals[s].kind == VK_CFP {
                let cat = fp_decompose(cfp_kind(s), cint_lo(s), cint_hi(s)).cat;
                nnan = nnan && cat != FC_NAN;
                ninf = ninf && cat != FC_INF;
                continue;
            }
            nnan = false;
            ninf = false;
            break;
        }
        if !nnan { insts[x].fmf = insts[x].fmf & ~FMF_NNAN; }
        if !ninf { insts[x].fmf = insts[x].fmf & ~FMF_NINF; }
    }
    if no_mbw && opcode == OP_SUB {
        var any = te_has_copyable_elements(e);
        if !any { for s in scalars { if !is_inst(s) || slp_is_commutative(s) { any = true; break; } } }
        if any { insts[x].flags = insts[x].flags & ~FL_NUW; }
    }
    if no_mbw && (opcode == OP_ADD || opcode == OP_SUB) {
        for si in uniq {
            if iop(si) == opcode || !(iop(si) == OP_ADD || iop(si) == OP_SUB) { continue; }
            for k in nops(si) {
                let c = op(si, k);
                if !is_cint(c) { continue; }
                let a = ci_ap(c);
                if ap_is_zero(a) { continue; }
                insts[x].flags = insts[x].flags & ~FL_NUW;
                if ap_is_min_signed(a) { insts[x].flags = insts[x].flags & ~FL_NSW; }
            }
        }
    }
    if no_mbw && opcode == OP_SHL {
        var any = false;
        for si in uniq {
            if iop(si) != OP_MUL { continue; }
            for k in nops(si) { let c = op(si, k); if is_cint(c) && ap_is_min_signed(ci_ap(c)) { any = true; } }
        }
        if any { insts[x].flags = insts[x].flags & ~FL_NSW; }
    }
    if iop(i) == OP_ICMP && no_mbw { insts[x].flags = insts[x].flags & ~FL_SAMESIGN; }
    return i;
}

recursive fn slp_vt_body(e: i32) -> i32 {
    let v0 = te_scalar(e, 0);
    let sty = slp_vt_scalar_ty(e);
    if slp_te[e].vv >= 0 { return slp_te[e].vv; }
    var vecty = slp_widened_type(sty, te_nscalars(e));
    if te_is_gather(e) || slp_is_transformed_to_gather(e) {
        if te_has_state(e) && e == 0 && !slp_uil_on { slp_set_insert_point_after_bundle(e); }
        let vec = slp_create_build_vector(e, sty);
        slp_te[e].vv = vec;
        return vec;
    }
    let st = slp_te[e].state;
    if st == TE_SPLIT { return slp_vt_split(e, sty); }
    if st != TE_VECTORIZE && st != TE_COMBINED && !((st == TE_COMPRESS || st == TE_SCATTER) && te_has_state(e) && te_opcode(e) == OP_LOAD) &&
       !(st == TE_EXPAND && te_has_state(e) && te_opcode(e) == OP_STORE) {
        sv_fail("vectorizeTree of strided / scatter / compress / expand nodes");
    }
    let cop = slp_te[e].cop;
    if !te_is_alt_shuffle(e) && (cop == CO_RBITCAST || cop == CO_RBITCAST_BSWAP) {
        slp_set_insert_point_after_bundle(e);
        let ze = slp_operand_entry(e, 0);
        slp_te[ze].vv = c_poison(slp_widened_type(vals[te_main(ze)].ty as i32, te_vector_factor(ze)));
        let ce = slp_operand_entry(e, 1);
        slp_te[ce].vv = c_poison(slp_widened_type(vals[te_scalar(ce, 0)].ty as i32, te_vector_factor(ce)));
        var opv = slp_vop(ze, 0);
        let zsrc = vals[op(te_main(ze), 0)].ty as i32;
        let src_type = ty_int(dl_size_bits(zsrc) * te_vector_factor(e));
        opv = slp_final_shuffle(opv, e, zsrc);
        var v = vcb_cast(OP_BITCAST, opv, src_type, "");
        if cop == CO_RBITCAST_BSWAP { v = vcb_intrinsic(IID_bswap, [src_type], [v], 0, ""); }
        if src_type != sty { v = sv_int_cast(v, sty, false); }
        slp_te[e].vv = v;
        return v;
    }
    if !te_is_alt_shuffle(e) && (cop == CO_RBITCAST_LOADS || cop == CO_RBITCAST_BSWAP_LOADS) {
        let ze = slp_operand_entry(e, 0);
        let le = slp_operand_entry(ze, 0);
        slp_set_insert_point_after_bundle(le);
        slp_te[ze].vv = c_poison(slp_widened_type(vals[te_main(ze)].ty as i32, te_vector_factor(ze)));
        let ce = slp_operand_entry(e, 1);
        slp_te[ce].vv = c_poison(slp_widened_type(vals[te_scalar(ce, 0)].ty as i32, te_vector_factor(ce)));
        slp_te[le].vv = c_poison(slp_widened_type(vals[te_main(le)].ty as i32, te_vector_factor(le)));
        let li = te_main(le);
        let zsrc = vals[op(te_main(ze), 0)].ty as i32;
        let src_type = ty_int(dl_size_bits(zsrc) * te_vector_factor(e));
        var v = vcb_load(src_type, op(li, 0), ld_inst_align(li), "");
        if cop == CO_RBITCAST_BSWAP_LOADS { v = vcb_intrinsic(IID_bswap, [src_type], [v], 0, ""); }
        if src_type != sty { v = sv_int_cast(v, sty, false); }
        slp_te[e].vv = v;
        return v;
    }
    if !te_is_alt_shuffle(e) && cop == CO_RCMP_BITCAST {
        slp_set_insert_point_after_bundle(e);
        let o1 = slp_operand_entry(e, 1);
        let o2 = slp_operand_entry(e, 2);
        slp_te[o1].vv = c_poison(slp_widened_type(sty, te_vector_factor(o1)));
        slp_te[o2].vv = c_poison(slp_widened_type(sty, te_vector_factor(o2)));
        let cmp = slp_vop(e, 0);
        let dst = ty_int(te_vector_factor(e));
        var v = vcb_cast(OP_BITCAST, cmp, dst, "");
        if dst != sty { v = sv_int_cast(v, sty, false); }
        slp_te[e].vv = v;
        return v;
    }
    let opc = if te_is_alt_shuffle(e) { OP_SHUFFLEVECTOR } else { te_opcode(e) };
    // MinMax / FMulAdd combined nodes only change the cost: they are emitted as their select / fadd / fsub
    let vl0 = te_main(e);
    if opc == OP_PHI {
        let ph = vl0;
        let bb = inst_parent(ph);
        let fnp = first_non_phi(bb);
        sip_set(bb, fnp, true);
        vcb_dl = inst_get_md(ph, 0);
        let newphi = vcb_phi(vecty, "");
        var v = newphi;
        // getFirstInsertionPt
        var ip = first_non_phi(bb);
        if ip >= 0 && (iop(ip) == OP_LANDINGPAD || iop(ip) == OP_CATCHPAD || iop(ip) == OP_CLEANUPPAD) { ip = inst_next(ip); }
        sip_set(bb, ip, true);
        vcb_dl = inst_get_md(ph, 0);
        v = slp_final_shuffle(v, e, sty);
        slp_te[e].vv = v;
        if phi_nincoming(newphi) != 0 { return newphi; }
        let n = phi_nincoming(ph);
        let mark = svt_stk.len;
        for i in n {
            let ibb = phi_block(ph, i);
            if phi_nincoming(newphi) == n {
                if slp_dbg_on { errs("SLP: Diamond merged for "); slp_dv(vl0); errs(".\n"); slp_dbg_flush(); }
                svt_stk.resize(mark);
                return newphi;
            }
            // VisitedBBs: (block, first index) pairs on svt_stk
            var first: i64 = -1;
            var k = mark;
            while k < svt_stk.len { if svt_stk[k] == ibb { first = svt_stk[k + 1] as i64; break; } k += 2; }
            if first < 0 {
                svt_stk.push(ibb);
                svt_stk.push(i as i32);
            } else {
                let opte = slp_operand_entry(e, i);
                if te_is_gather(opte) || slp_is_deleted_node(opte) || slp_is_transformed_to_gather(opte) {
                    let vecop = phi_value(newphi, first);
                    phi_add_incoming(newphi, vecop, ibb);
                    slp_te[opte].vv = vecop;
                    continue;
                }
            }
            sip_set_inst(block_terminator(ibb));
            vcb_dl = inst_get_md(ph, 0);
            var vec = slp_vop(e, i);
            if vals[vec].ty as i32 != vecty { vec = sv_int_cast(vec, vecty, slp_operand_signedness(e, i)); }
            phi_add_incoming(newphi, vec, ibb);
        }
        svt_stk.resize(mark);
        return slp_te[e].vv;
    }
    if opc == OP_EXTRACTELEMENT {
        var v = te_operand(e, 0)[0];
        slp_set_insert_point_after_bundle(e);
        v = slp_final_shuffle(v, e, sty);
        slp_te[e].vv = v;
        return v;
    }
    if opc == OP_EXTRACTVALUE {
        if slp_te[e].struct_ev {
            slp_set_insert_point_after_bundle(e);
            var v = slp_vop(e, 0);
            v = sv_extract_value_like(v, te_main(e));
            if is_inst(v) { vig_propagate_metadata(v, te_scalars(e)); }
            v = slp_final_shuffle(v, e, sty);
            slp_te[e].vv = v;
            return v;
        }
        // the aggregate is a load: load the vector from its pointer
        let li = te_operand(e, 0)[0];
        if !is_inst_op(li, OP_LOAD) { fatal("internal: SLP: extractvalue node without a load operand"); }
        sip_set_inst(li);
        vcb_dl = inst_get_md(li, 0);
        var nv = vcb_load(vecty, op(li, 0), ld_inst_align(li), "");
        nv = slp_propagate_flags(e, nv, 0, slp_no_mask(), false);
        nv = slp_final_shuffle(nv, e, sty);
        slp_te[e].vv = nv;
        return nv;
    }
    if opc == OP_INSERTELEMENT { return slp_vt_insertelement(e, sty); }
    if opc == OP_INSERTVALUE {
        var v = slp_vt_insertelement(e, sty);
        if !slp_can_vector_store_insert_value(e) {
            // a store + load roundtrip through an entry-block stack slot
            let agg = vals[te_main(e)].ty as i32;
            let a1 = dl_align(vals[v].ty as i32, false);
            let a2 = dl_align(agg, false);
            let sa = if a1 > a2 { a1 } else { a2 };
            let sv = sip_save();
            // SetInsertPointPastAllocas(F): past the leading static allocas of the entry block
            let fe = func_entry(block_func(inst_parent(vl0)));
            var ip = first_non_phi(fe);
            while ip >= 0 && iop(ip) == OP_ALLOCA && is_static_alloca(ip) { ip = inst_next(ip); }
            vcb_bb = fe; vcb_pos = ip; vcb_head = false;
            let ai = create_inst(OP_ALLOCA, ty_ptr(dl_alloca_addr_space), [c_int(T_I32, 1)]);
            insts[inst_of(ai)].ty2 = agg;
            insts[inst_of(ai)].align = vcb_align_code(sa);
            let slot = vcb_insert(ai, "vec2struct.slot");
            sip_restore(sv);
            let st = create_inst(OP_STORE, T_VOID, [v, slot]);
            insts[inst_of(st)].align = vcb_align_code(sa);
            vcb_insert(st, "");
            v = vcb_load(agg, slot, sa, "vec2struct");
            slp_te[e].vv = v;
        }
        return v;
    }
    if is_cast_op(opc) {
        slp_set_insert_point_after_bundle(e);
        var invec = slp_vop(e, 0);
        let ci = vl0;
        var vo = iop(ci);
        let src_sty = ty_scalar(vals[invec].ty);
        let ope = slp_operand_entry(e, 0);
        let src_mbw = slp_te[ope].mbw > 0;
        let mbw = slp_te[e].mbw > 0;
        if !ty_is_fp(ty_scalar(sty)) && !ty_is_fp(src_sty) && (src_mbw || mbw || src_sty != ty_scalar(vals[op(ci, 0)].ty)) {
            var src_bw = dl_size_bits(src_sty);
            if src_mbw { src_bw = slp_te[ope].mbw as i64; }
            let bw = dl_size_bits(ty_scalar(sty));
            if bw == src_bw { vo = OP_BITCAST; }
            else if bw < src_bw { vo = OP_TRUNC; }
            else if mbw { vo = if slp_te[e].mbw_s { OP_SEXT } else { OP_ZEXT }; }
            else if src_mbw { vo = if slp_te[ope].mbw_s { OP_SEXT } else { OP_ZEXT }; }
        } else if vo == OP_SITOFP && src_mbw && !slp_te[ope].mbw_s {
            vo = OP_UITOFP;
        } else if vo == OP_BITCAST && src_mbw && ty_is_fp(ty_scalar(sty)) {
            let osty: i32 = vals[op(ci, 0)].ty;
            invec = sv_int_cast(invec, slp_widened_type(osty, te_nscalars(e)), slp_te[ope].mbw_s);
        }
        var v = if vo != opc && vo == OP_BITCAST { invec } else { vcb_cast(vo, invec, vecty, "") };
        v = slp_final_shuffle(v, e, sty);
        slp_te[e].vv = v;
        return v;
    }
    if opc == OP_ICMP || opc == OP_FCMP {
        slp_set_insert_point_after_bundle(e);
        var l = slp_vop(e, 0);
        var r = slp_vop(e, 1);
        if vals[l].ty as i32 != vals[r].ty as i32 {
            let lbw = ty_bits(ty_scalar(vals[l].ty));
            let rbw = ty_bits(ty_scalar(vals[r].ty));
            let signed = inst_pred_is_signed(vl0);
            fn req_bits(c: i32) -> i64 { let a = ci_ap(c); return if signed { ap_significant_bits(a) } else { ap_active_bits(a) }; }
            var cast_l = false;
            if lbw < rbw {
                var bad = !slp_all_constant(te_operand(e, 1));
                if !bad { for x in te_operand(e, 1) { if !is_cint(x) || req_bits(x) > lbw { bad = true; break; } } }
                cast_l = bad;
            }
            if !cast_l && lbw > rbw && slp_all_constant(te_operand(e, 0)) {
                var all = true;
                for x in te_operand(e, 1) { if !is_cint(x) || req_bits(x) > rbw { all = false; break; } }
                cast_l = all;
            }
            if cast_l { l = sv_int_cast(l, vals[r].ty, slp_operand_signedness(e, 0)); }
            else { r = sv_int_cast(r, vals[l].ty, slp_operand_signedness(e, 1)); }
        }
        var v = vcb_cmp(inst_pred(vl0) as i64, l, r, "");
        v = slp_propagate_flags(e, v, 0, slp_no_mask(), false);
        v = slp_final_shuffle(v, e, sty);
        slp_te[e].vv = v;
        return v;
    }
    if opc == OP_SELECT {
        slp_set_insert_point_after_bundle(e);
        var c = slp_vop(e, 0);
        var t = slp_vop(e, 1);
        var f = slp_vop(e, 2);
        if vals[t].ty as i32 != vecty || vals[f].ty as i32 != vecty {
            if vals[t].ty as i32 != vecty { t = sv_int_cast(t, vecty, slp_operand_signedness(e, 1)); }
            if vals[f].ty as i32 != vecty { f = sv_int_cast(f, vecty, slp_operand_signedness(e, 2)); }
        }
        let cn = slp_num_elements(vals[c].ty);
        let tn = slp_num_elements(vals[t].ty);
        if cn != tn {
            // REVEC: an i1 condition of vector "scalars" is replicated per lane (createReplicatedMask)
            var rm: i32[>..<] = [];
            for i in cn { for j in tn / cn { rm.push(i as i32); } }
            c = vcb_shuffle1(c, rm, "");
        }
        var v = slp_create_select_unknown_profile(c, t, f);
        v = slp_final_shuffle(v, e, sty);
        slp_te[e].vv = v;
        return v;
    }
    if opc == OP_FNEG {
        slp_set_insert_point_after_bundle(e);
        let o = slp_vop(e, 0);
        var v = vcb_fneg(o, 0, "");
        v = slp_propagate_flags(e, v, 0, slp_no_mask(), false);
        v = slp_final_shuffle(v, e, sty);
        slp_te[e].vv = v;
        return v;
    }
    if opc == OP_FREEZE {
        slp_set_insert_point_after_bundle(e);
        var o = slp_vop(e, 0);
        if vals[o].ty as i32 != vecty { o = sv_int_cast(o, vecty, slp_operand_signedness(e, 0)); }
        var v = vcb_freeze(o, "");
        v = slp_final_shuffle(v, e, sty);
        slp_te[e].vv = v;
        return v;
    }
    if is_binary_op(opc) {
        slp_set_insert_point_after_bundle(e);
        var lhs = slp_vop(e, 0);
        var rhs = slp_vop(e, 1);
        if opc == OP_AND && slp_te[e].mbw > 0 {
            for k in te_num_operands(e) {
                var all = true;
                for x in te_operand(e, k) { if !is_cint(x) || ap_countr_one(ci_ap(x)) < slp_te[e].mbw as i64 { all = false; break; } }
                if all {
                    let v = slp_final_shuffle(if k == 0 { rhs } else { lhs }, e, sty);
                    slp_te[e].vv = v;
                    return v;
                }
            }
        }
        if vals[lhs].ty as i32 != vecty || vals[rhs].ty as i32 != vecty {
            if vals[lhs].ty as i32 != vecty { lhs = sv_int_cast(lhs, vecty, slp_operand_signedness(e, 0)); }
            if vals[rhs].ty as i32 != vecty { rhs = sv_int_cast(rhs, vecty, slp_operand_signedness(e, 1)); }
        }
        var v = vcb_binop(opc, lhs, rhs, "", 0);
        v = slp_propagate_flags(e, v, 0, slp_no_mask(), false);
        v = slp_final_shuffle(v, e, sty);
        slp_te[e].vv = v;
        return v;
    }
    if opc == OP_LOAD {
        slp_set_insert_point_after_bundle(e);
        let li = vl0;
        var v: i32 = -1;
        if st == TE_VECTORIZE {
            let newli = vcb_load(vecty, op(li, 0), vc_align_of(li), "");
            v = slp_propagate_flags(e, newli, 0, slp_no_mask(), false);
        } else if st == TE_COMPRESS {
            let k = slp_ced_find(e);
            if k < 0 { fatal("internal: SLP: no CompressEntryToData for a compress node"); }
            let lvt = slp_ced_lvt[k];
            var cmask: i32[>..<] = [];
            for j in slp_ced_n[k] { cmask.push(slp_ced_pool[slp_ced_at[k] + j]); }
            // REVEC: a vector-typed load is n lanes per "element"
            let lin = slp_num_elements(vals[li].ty);
            var nl: i32 = -1;
            if slp_ced_masked[k] {
                let vfn = ty_count(lvt);
                var mv0: i32[>..<] = [];
                for j in vfn / lin { mv0.push(c_int(ty_int(1), 0)); }
                for x in cmask { mv0[x as i64] = c_int(ty_int(1), 1); }
                // replicateMask(MaskValues, n)
                var mv: i32[>..<] = [];
                for x in mv0 { for j in lin { mv.push(x); } }
                let maskc = c_aggregate(ty_vector(ty_int(1), vfn, false), mv);
                let pt: i32 = vals[op(li, 0)].ty;
                let pz = c_poison(lvt);
                let c = ic::ic_new_intrinsic(IID_masked_load, [lvt, pt], [op(li, 0), maskc, pz]);
                ic::ic_call_add_param_attr(c, 0, attr_int(AK_Alignment, vc_align_of(li) as u64));
                nl = vcb_insert(c, "");
            } else {
                nl = vcb_load(lvt, op(li, 0), vc_align_of(li), "");
            }
            nl = slp_propagate_flags(e, nl, 0, slp_no_mask(), false);
            if lin != 1 { slp_transform_scalar_shuffle_to_vector(lin, cmask); }
            v = vcb_shuffle1(nl, cmask, "");
        } else {
            // ScatterVectorize: a masked gather of the vectorized pointers
            var vecptr = slp_vop(e, 0);
            if ty_kind(sty) == TK_FVEC {
                // REVEC: expand the pointers to one per lane (a GEP of the replicated pointers by the lane index)
                let stn = ty_count(sty);
                let vtn = ty_count(vecty);
                let rvf = vtn / stn;
                var rm: i32[>..<] = [];
                for i in rvf { for j in stn { rm.push(i as i32); } }
                let sh = vcb_shuffle1(vecptr, rm, "");
                var idxs: i32[>..<] = [];
                for i in vtn { idxs.push(c_int(T_I64, i % stn)); }
                vecptr = sv_gep(ty_scalar(vecty), sh, c_aggregate(ty_vector(T_I64, vtn, false), idxs));
            }
            let calign = slp_common_alignment(te_scalars(e));
            let n = ty_count(vecty);
            let allones = c_all_ones(ty_vector(ty_int(1), n, false));
            let pvt: i32 = vals[vecptr].ty;
            let pz = c_poison(vecty);
            let c = ic::ic_new_intrinsic(IID_masked_gather, [vecty, pvt], [vecptr, allones, pz]);
            ic::ic_call_add_param_attr(c, 0, attr_int(AK_Alignment, calign as u64));
            let g = vcb_insert(c, "");
            v = slp_propagate_flags(e, g, 0, slp_no_mask(), false);
        }
        v = slp_final_shuffle(v, e, sty);
        slp_te[e].vv = v;
        return v;
    }
    if opc == OP_STORE {
        let si = vl0;
        slp_set_insert_point_after_bundle(e);
        var vv = slp_vop(e, 0);
        if vals[vv].ty as i32 != vecty { vv = sv_int_cast(vv, vecty, slp_operand_signedness(e, 0)); }
        vv = slp_final_shuffle(vv, e, sty);
        var stv: i32 = -1;
        if slp_te[e].state == TE_EXPAND {
            // CreateMaskedStore(VecValue, BasePtr, CommonAlignment, the expand mask's lanes as a constant mask)
            let sst = slp_te[e].spi_ty;
            let calign = slp_common_alignment(te_scalars(e));
            let em = te_reuse(e);
            let vn = ty_count(sst);
            if vals[vv].ty as i32 != sst || em.len != vn { fatal("internal: SLP: FinalShuffle must expand the value to the masked store type."); }
            var mv: i32[>..<] = [];
            for j in vn { mv.push(c_int(ty_int(1), if em[j] != -1 { 1 } else { 0 })); }
            let maskc = c_aggregate(ty_vector(ty_int(1), vn, false), mv);
            let bp = op(te_scalar(e, 0), 1);
            let c = ic::ic_new_intrinsic(IID_masked_store, [sst, vals[bp].ty as i32], [vv, bp, maskc]);
            ic::ic_call_add_param_attr(c, 1, attr_int(AK_Alignment, calign as u64));
            stv = vcb_insert(c, "");
        } else {
            stv = create_inst(OP_STORE, T_VOID, [vv, op(si, 1)]);
            insts[inst_of(stv)].align = insts[inst_of(si)].align;
            vcb_insert(stv, "");
        }
        let v = slp_propagate_flags(e, stv, 0, slp_no_mask(), false);
        slp_te[e].vv = v;
        return v;
    }
    if opc == OP_GEP {
        let gep0 = vl0;
        slp_set_insert_point_after_bundle(e);
        let op0 = slp_vop(e, 0);
        let mark = svt_stk.len;
        svt_stk.push(op0);
        for j in 1..nops(gep0) {
            let ov = slp_vop(e, j);
            svt_stk.push(ov);
        }
        var opsv: i32[>..<] = [];
        for k in mark..svt_stk.len { opsv.push(svt_stk[k]); }
        svt_stk.resize(mark);
        var v = slp_create_gep(insts[inst_of(gep0)].ty2, opsv);
        if is_inst_op(v, OP_GEP) { v = slp_propagate_flags(e, v, 0, slp_no_mask(), false); }
        v = slp_final_shuffle(v, e, sty);
        slp_te[e].vv = v;
        return v;
    }
    if opc == OP_CALL { return slp_vt_call(e, sty, vecty); }
    if opc == OP_SHUFFLEVECTOR {
        if slp_revec && !te_is_alt_shuffle(e) {
            // REVEC: the groups of extract-subvector shuffles as one shuffle of the vectorized source
            slp_set_insert_point_after_bundle(e);
            let src = slp_vop(e, 0);
            var tm: i32[>..<] = [];
            slp_calculate_shufflevector_mask(te_scalars(e), tm);
            var v: i32 = -1;
            if is_inst_op(src, OP_SHUFFLEVECTOR) {
                var nm: i32[>..<] = [];
                for x in tm { nm.push(shuf_mask_elt(src, x as i64) as i32); }
                v = vcb_shuffle(op(src, 0), op(src, 1), nm, "");
            } else {
                v = vcb_shuffle1(src, tm, "");
            }
            v = slp_propagate_flags(e, v, 0, slp_no_mask(), false);
            v = slp_final_shuffle(v, e, sty);
            slp_te[e].vv = v;
            return v;
        }
        return slp_vt_alt(e, sty, vecty);
    }
    sv_fail("vectorizeTree of this opcode");
    return -1;
}

fn slp_pred_is_signed(p: i64) -> bool { p >= 38 && p <= 41 }
fn inst_pred_is_signed(i: i32) -> bool { iop(i) == OP_ICMP && slp_pred_is_signed(inst_pred(i)) }
fn ap_significant_bits(a: AP) -> i64 { (a.w as i64) - ap_num_sign_bits(a) + 1 }
// CreateSelectWithUnknownProfile(C, True, False, "SLP")
fn slp_create_select_unknown_profile(c: i32, t: i32, f: i32) -> i32 {
    let s = vcb_select(c, t, f, 0, "");
    if is_inst_op(s, OP_SELECT) && slp_fn >= 0 && ic::ic_fn_entry_count(slp_fn) != 0 {
        let ops: i32[2] = [md_string("unknown"), md_string("SLP")];
        inst_set_md(s, md_kind_id("prof"), md_get(MK_TUPLE, -1, ops, false));
    }
    return s;
}
// CreateGEP(Ty, Ptr, IdxList) with the TargetFolder: no flags
fn slp_create_gep(srcty: i32, opsv: const i32[:]) -> i32 {
    var allc = true;
    for x in opsv { if !is_constant(x) { allc = false; break; } }
    if allc { sv_fail("CreateGEP of constants (TargetFolder::FoldGEP)"); }
    var n: i64 = 0;
    for x in opsv { if ty_kind(vals[x].ty) == TK_FVEC { n = sv_vf(x); } }
    var rty: i32 = vals[opsv[0]].ty;
    if n > 0 && !ty_is_vector(rty) { rty = ty_vector(rty, n, false); }
    let g = create_inst(OP_GEP, rty, opsv);
    insts[inst_of(g)].ty2 = srcty;
    insts[inst_of(g)].flags = 0;
    return vcb_insert(g, "");
}

// the InsertElement case
recursive fn slp_vt_insertelement(e: i32, sty0: i32) -> i32 {
    let ope = slp_operand_entry(e, 1);
    if ope >= 0 && !te_is_gather(ope) && te_has_state(ope) && !te_has_copyable_elements(ope) {
        sip_set_inst(te_scalar(e, te_nscalars(e) - 1));
    } else {
        slp_set_insert_point_after_bundle(e);
    }
    var v = slp_vop(e, 1);
    let opl = te_operand(e, 1);
    let sty: i32 = vals[opl[0]].ty;
    if ty_scalar(vals[v].ty) != sty {
        let r = slp_te[ope].mbw;
        v = sv_int_cast(v, slp_widened_type(sty, sv_vf(v)), slp_te[ope].mbw_s);
        if r <= 0 { fatal("internal: SLP: expected item in MinBWs"); }
    }
    var first_insert: i32 = -1;
    for s in te_scalars(e) { if !slp_contains(te_scalars(e), op(s, 0)) { first_insert = s; break; } }
    let ns = te_nscalars(e);
    let srcty = slp_insert_build_vector_src_ty(e);
    let ne = ty_count(srcty);
    let vl0 = te_main(e);
    let offset = slp_element_index(vl0, 0);
    var mask: i32[>..<] = [];
    if slp_te[e].nreord > 0 {
        slp_inverse_permutation(te_reorder(e), mask);
        for k in ne - ns { mask.push(-1); }
    } else {
        sv_poison_mask(ne, mask);
        for k in ns { mask[k] = k as i32; }
    }
    var is_identity = true;
    var prev: i32[>..<] = [];
    sv_poison_mask(ne, prev);
    // Mask.swap(PrevMask)
    var tmp: i32[>..<] = [];
    slp_copy_list(mask, tmp);
    slp_copy_list(prev, mask);
    slp_copy_list(tmp, prev);
    for i in ns {
        let s = te_scalar(e, prev[i] as i64);
        let ii = slp_element_index(s, 0);
        is_identity = is_identity && ii - offset == i;
        mask[ii - offset] = i as i32;
    }
    if !is_identity || ne != ns {
        var v2: i32 = -1;
        let v_nonpoison = !slp_is_constant(v) && is_guaranteed_not_to_be_poison(v, -1, 0);
        var imask: i32[>..<] = [];
        slp_copy_list(mask, imask);
        if ne != ns && offset == 0 {
            var ins = vl0;
            loop {
                let ii = slp_element_index(ins, 0);
                if ii < 0 { break; }
                if imask[ii] == -1 { imask[ii] = ii as i32; }
                if !slp_has_one_use(ins) { break; }
                let o = ins;
                let nx = uses[vals[ins].first_use].user;
                if !is_inst(nx) || op(nx, 0) != o { break; }
                ins = nx;
            }
            var um: bool[>..<] = [];
            slp_build_use_mask(ne, imask, 2, um);
            var fp: bool[>..<] = [];
            var fu: bool[>..<] = [];
            slp_undef_vector_mask(op(first_insert, 0), true, um, fp);
            slp_undef_vector_mask(op(first_insert, 0), false, um, fu);
            var all_fp = true;
            for b in fp { if !b { all_fp = false; } }
            if !all_fp {
                var idx: i64 = 0;
                for i in ne {
                    if imask[i] == -1 && !fp[i] && fu[i] {
                        if v_nonpoison { imask[i] = if i < ns { i as i32 } else { 0 }; continue; }
                        if v2 < 0 { v2 = c_undef(vals[v].ty); }
                        if idx >= ns { idx = ns - 1; }
                        imask[i] = (ns + idx) as i32;
                        idx++;
                    } else if imask[i] != -1 && mask[i] == -1 {
                        imask[i] = -1;
                    }
                }
            } else {
                slp_copy_list(mask, imask);
            }
        }
        if v2 < 0 { v2 = c_poison(vals[v].ty); }
        v = vcb_shuffle(v, v2, imask, "");
        slp_gses_add(v);
    }
    var imask2: i32[>..<] = [];
    sv_poison_mask(ne, imask2);
    for i in ne { if mask[i] != -1 { imask2[offset + i] = i as i32; } }
    var um2: bool[>..<] = [];
    slp_build_use_mask(ne, imask2, 2, um2);
    var fu2: bool[>..<] = [];
    slp_undef_vector_mask(op(first_insert, 0), false, um2, fu2);
    var all_fu = true;
    for b in fu2 { if !b { all_fu = false; } }
    if (!is_identity || offset != 0 || !all_fu) && ne != ns {
        let last = te_scalar(e, ns - 1);
        var nm: u8[>..] = [];
        if vals[last].name >= 0 { nm.append(sbytes(vals[last].name)); }
        if all_fu {
            if !slp_is_identity_mask(imask2, ne) {
                var fp2: bool[>..<] = [];
                slp_undef_vector_mask(op(first_insert, 0), true, um2, fp2);
                var all_fp2 = true;
                for b in fp2 { if !b { all_fp2 = false; } }
                if !all_fp2 { for i in ne { if imask2[i] == -1 && !fp2[i] { imask2[i] = (i + ne) as i32; } } }
                v = vcb_shuffle(v, if all_fp2 { c_poison(vals[v].ty) } else { op(first_insert, 0) }, imask2, nm);
                slp_gses_add(v);
            }
        } else {
            var fp2: bool[>..<] = [];
            slp_undef_vector_mask(op(first_insert, 0), true, um2, fp2);
            for i in ne {
                if imask2[i] == -1 { imask2[i] = if fp2[i] { -1 } else { i as i32 }; } else { imask2[i] = (imask2[i] as i64 + ne) as i32; }
            }
            v = vcb_shuffle(op(first_insert, 0), v, imask2, nm);
            slp_gses_add(v);
        }
    }
    slp_te[e].vv = v;
    return v;
}

// the Call case
recursive fn slp_vt_call(e: i32, sty: i32, vecty: i32) -> i32 {
    let ci = te_main(e);
    slp_set_insert_point_after_bundle(e);
    let id = laa_vector_intrinsic_id_for_call(ci);
    let nvf = slp_num_elements(vecty);
    let mbw = slp_te[e].mbw as i64;
    let mark = svt_stk.len;
    // the decision first (it needs growable locals)
    var use_intr = false;
    if true {
        var tys: i32[>..<] = [];
        slp_intrinsic_arg_types(ci, id, nvf, mbw, tys);
        let ic, lc = slp_vector_call_costs(ci, vecty, tys);
        use_intr = id != 0 && ic <= lc;
    }
    if cb_nbundles(ci) > 0 { sv_fail("operand bundles on vectorized calls"); }
    // svt_stk: [OpVecs...] then [TysForDecl...] after a separator count
    let tys_mark = svt_stk.len;
    if use_intr && vu_overload_type_at_arg(id, -1, true) {
        // getContainedTypes(VecTy)
        if ty_is_struct(vecty) {
            for f in ty_count(vecty) { if vu_struct_return_overload_at_field(id, f, true) { svt_stk.push(ty_field(vecty, f)); } }
        } else if vu_struct_return_overload_at_field(id, 0, true) {
            svt_stk.push(vecty);
        }
    }
    let ntys0 = svt_stk.len - tys_mark;
    let ops_mark = svt_stk.len;
    // TysForDecl and OpVecs interleave in LLVM's order; keep a parallel run: (kind, value) pairs
    for i in cb_nargs(ci) {
        if use_intr && vu_scalar_op_at_arg(id, i, true) {
            var sa = cb_arg(ci, i);
            if id == IID_abs && mbw > 0 && mbw < dl_size_bits(vals[ci].ty) { sa = c_false(); }
            svt_stk.push(0); svt_stk.push(sa);
            if vu_overload_type_at_arg(id, i, true) { svt_stk.push(1); svt_stk.push(vals[sa].ty); }
            continue;
        }
        var opvec = slp_vop(e, i);
        let sa = cb_arg(ci, i);
        if ty_scalar(vals[opvec].ty) != ty_scalar(vals[sa].ty) && mbw == 0 {
            opvec = sv_int_cast(opvec, slp_widened_type(vals[sa].ty, nvf), slp_operand_signedness(e, i));
        } else if mbw > 0 {
            opvec = sv_int_cast(opvec, vecty, slp_operand_signedness(e, i));
        }
        svt_stk.push(0); svt_stk.push(opvec);
        if use_intr && vu_overload_type_at_arg(id, i, true) { svt_stk.push(1); svt_stk.push(vals[opvec].ty); }
    }
    var opsv: i32[>..<] = [];
    var tfd: i32[>..<] = [];
    for k in tys_mark..ops_mark { tfd.push(svt_stk[k]); }
    var k = ops_mark;
    while k < svt_stk.len {
        if svt_stk[k] == 0 { opsv.push(svt_stk[k + 1]); } else { tfd.push(svt_stk[k + 1]); }
        k += 2;
    }
    svt_stk.resize(mark);
    var cf: i32 = -1;
    if !use_intr {
        // VFDatabase(*CI).getVectorizedFunction(VFShape::get(FTy, VF, false))
        cf = vf_vectorized_function(ci, nvf, false);
        if cf < 0 { fatal("internal: SLP: no vectorized function for a vectorizable call"); }
    } else {
        cf = au_get_declaration(id as i64, tfd);
    }
    var v = vcb_call(cf, opsv, 0, "");
    v = slp_propagate_flags(e, v, 0, slp_no_mask(), false);
    insts[inst_of(v)].cc = globs[glob_of(cf)].cc;
    v = slp_final_shuffle(v, e, sty);
    slp_te[e].vv = v;
    return v;
}

// the ShuffleVector case (alternate opcodes)
recursive fn slp_vt_alt(e: i32, sty: i32, vecty: i32) -> i32 {
    let vl0 = te_main(e);
    let o0 = te_opcode(e);
    let o1 = te_alt_opcode(e);
    let is_cmp = iop(vl0) == OP_ICMP || iop(vl0) == OP_FCMP;
    var lhs: i32 = -1;
    var rhs: i32 = -1;
    slp_set_insert_point_after_bundle(e);
    if is_binary_op(o0) || is_cmp {
        lhs = slp_vop(e, 0);
        rhs = slp_vop(e, 1);
    } else {
        lhs = slp_vop(e, 0);
    }
    if lhs >= 0 && rhs >= 0 && ((is_binary_op(o0) && (vals[lhs].ty as i32 != vecty || vals[rhs].ty as i32 != vecty)) ||
                                (is_cmp && vals[lhs].ty as i32 != vals[rhs].ty as i32)) {
        var cast_ty = vecty;
        if is_cmp && vals[lhs].ty as i32 != vals[rhs].ty as i32 {
            cast_ty = if ty_bits(ty_scalar(vals[lhs].ty)) < ty_bits(ty_scalar(vals[rhs].ty)) { vals[rhs].ty } else { vals[lhs].ty };
        }
        if vals[lhs].ty as i32 != cast_ty { lhs = sv_int_cast(lhs, cast_ty, slp_operand_signedness(e, 0)); }
        if vals[rhs].ty as i32 != cast_ty { rhs = sv_int_cast(rhs, cast_ty, slp_operand_signedness(e, 1)); }
    }
    var v0: i32 = -1;
    var v1: i32 = -1;
    if is_binary_op(o0) {
        v0 = vcb_binop(o0, lhs, rhs, "", 0);
        v1 = vcb_binop(o1, lhs, rhs, "", 0);
    } else if is_cmp {
        v0 = vcb_cmp(inst_pred(vl0), lhs, rhs, "");
        v1 = vcb_cmp(inst_pred(te_alt(e)), lhs, rhs, "");
    } else {
        if ty_is_int(ty_scalar(vals[lhs].ty)) && ty_is_int(sty) {
            let src_bw = dl_size_bits(ty_scalar(vals[lhs].ty));
            let bw = dl_size_bits(sty);
            if bw <= src_bw {
                if bw < src_bw { lhs = sv_int_cast(lhs, vecty, slp_te[e].mbw > 0); }
                lhs = slp_propagate_flags(e, lhs, 0, slp_no_mask(), false);
                lhs = slp_final_shuffle(lhs, e, sty);
                slp_te[e].vv = lhs;
                return lhs;
            }
        }
        v0 = vcb_cast(o0, lhs, vecty, "");
        v1 = vcb_cast(o1, lhs, vecty, "");
    }
    slp_gses_add(v0);
    slp_gses_add(v1);
    // buildAltOpShuffleMask with OpScalars / AltScalars
    let sz = te_nscalars(e);
    var mask: i32[>..<] = [];
    sv_poison_mask(sz, mask);
    var om: i32[>..<] = [];
    let has_ord = slp_te[e].nreord > 0;
    if has_ord { slp_inverse_permutation(te_reorder(e), om); }
    var ops_: i32[>..<] = [];
    var alts: i32[>..<] = [];
    for i in sz {
        var idx = i;
        if has_ord { idx = om[i] as i64; }
        let s = te_scalar(e, idx);
        if is_poison(s) { continue; }
        if slp_is_alternate_instruction(s, te_main(e), te_alt(e)) { mask[i] = (sz + idx) as i32; alts.push(s); }
        else { mask[i] = idx as i32; ops_.push(s); }
    }
    if slp_te[e].nreuse > 0 {
        var nm: i32[>..<] = [];
        for x in te_reuse(e) { nm.push(if x != -1 { mask[x as i64] } else { -1 }); }
        slp_copy_list(nm, mask);
    }
    slp_propagate_flags(e, v0, o0, ops_, true);
    slp_propagate_flags(e, v1, o1, alts, true);
    if ty_kind(sty) == TK_FVEC { slp_transform_scalar_shuffle_to_vector(ty_count(sty), mask); }
    let v = vcb_shuffle(v0, v1, mask, "");
    slp_gses_add(v);
    slp_te[e].vv = v;
    return v;
}

// ---------------------------------------------------------------- vectorizeTree()
// ScalarToEEs: (scalar, struct-field index path, block) -> (Ex, ExV); the index path is that of s2ee_ev (an
// extractvalue, -1 = none)
var s2ee_s: i32[>..<];
var s2ee_ev: i32[>..<];
var s2ee_b: i32[>..<];
var s2ee_ex: i32[>..<];
var s2ee_exv: i32[>..<];
// StructFieldExtracts: (struct-of-vectors Vec, field-index path, block) -> extractvalue
var sfe_vec: i32[>..<];
var sfe_ev: i32[>..<];
var sfe_b: i32[>..<];
var sfe_val: i32[>..<];
fn s2ee_find(s: i32, ev: i32, b: i32) -> i64 {
    for k in s2ee_s.len { if s2ee_s[k] == s && s2ee_b[k] == b && slp_same_ev_indices(s2ee_ev[k], ev) { return k; } }
    return -1;
}
fn s2ee_has(s: i32, ev: i32) -> bool {
    for k in s2ee_s.len { if s2ee_s[k] == s && slp_same_ev_indices(s2ee_ev[k], ev) { return true; } }
    return false;
}
fn sfe_find(vec: i32, ev: i32, b: i32) -> i64 {
    for k in sfe_vec.len { if sfe_vec[k] == vec && sfe_b[k] == b && slp_same_ev_indices(sfe_ev[k], ev) { return k; } }
    return -1;
}
var slp_ignored_extracts: i32[>..<];

// ExtractAndExtendIfNeeded(Vec) for scalar `s` with external user `usr` (-1 = none)
fn slp_extract_and_extend(vec0: i32, s: i32, lane: i64, usr: i32) -> i32 {
    var vec = vec0;
    if is_inst_op(s, OP_INSERTVALUE) { return vec; }
    if vals[s].ty as i32 == vals[vec].ty as i32 {
        if is_inst_op(s, OP_INSERTELEMENT) { return vec; }
        fatal("internal: SLP: in-tree scalar of vector type is not insertelement");
    }
    let is_struct = ty_is_struct(vals[s].ty);
    var key_ev: i32 = -1;
    if is_struct {
        if usr < 0 || !is_inst_op(usr, OP_EXTRACTVALUE) { fatal("internal: SLP: User expected for StructType extract."); }
        key_ev = usr;
    }
    var ex: i32 = -1;
    var exv: i32 = -1;
    let replace = is_inst(s) && sh_has(SH_EUORIG, s as i64, 0);
    if s2ee_has(s, key_ev) {
        let k = s2ee_find(s, key_ev, if replace { inst_parent(s) } else { sip_insert_block() });
        if k >= 0 {
            let prev = s2ee_ex[k];
            if is_inst(prev) && !replace && sip_pos() >= 0 && slp_comes_before(sip_pos(), prev) {
                if is_struct {
                    let f = sfe_find(vec, key_ev, sip_insert_block());
                    if f >= 0 {
                        let fi = sfe_val[f];
                        if is_inst(fi) && inst_parent(fi) == sip_insert_block() && slp_comes_before(sip_pos(), fi) { inst_move_before(fi, sip_pos()); }
                    }
                }
                inst_move_before(prev, sip_pos());
                if is_inst(s2ee_exv[k]) && s2ee_exv[k] != prev { inst_move_after(s2ee_exv[k], prev); }
            }
            ex = prev;
            exv = if s2ee_exv[k] >= 0 { s2ee_exv[k] } else { ex };
        }
    }
    if ex < 0 {
        if replace {
            if is_inst_op(s, OP_EXTRACTELEMENT) {
                slp_ignored_extracts.push(s);
                ex = s;
            } else {
                let cl = inst_clone(s);
                inst_insert_before(cl, s);
                if vals[s].name >= 0 { take_name_slp(cl, s); }
                ex = cl;
            }
        } else if is_inst_op(s, OP_EXTRACTELEMENT) && is_inst(vec) {
            var v = op(s, 0);
            let c = slp_tree_entries_head(v);
            if c >= 0 { v = slp_te[slp_lk[c].x].vv; }
            if !is_inst(v) || v == vec || inst_parent(v) != inst_parent(vec) || slp_comes_before(v, vec) {
                ex = vcb_extract(v, op(s, 1), "");
            } else {
                ex = vcb_extract(vec, c_int(T_I64, lane), "");
            }
        } else if ty_kind(vals[s].ty) == TK_FVEC {
            // REVEC: extract the vector "scalar"
            let n = ty_count(vals[s].ty);
            ex = sv_create_extract_vector(vec, n, lane * n);
        } else {
            if ty_is_struct(vals[vec].ty) {
                if !is_struct { fatal("internal: SLP: Vec is struct of vectors only when Scalar is struct."); }
                let evbb = sip_insert_block();
                var fv: i32 = -1;
                let f = sfe_find(vec, key_ev, evbb);
                if f >= 0 { fv = sfe_val[f]; }
                if fv < 0 {
                    fv = sv_extract_value_like(vec, key_ev);
                    sfe_vec.push(vec); sfe_ev.push(key_ev); sfe_b.push(evbb); sfe_val.push(fv);
                } else if is_inst(fv) && sip_pos() >= 0 && slp_comes_before(sip_pos(), fv) {
                    inst_move_before(fv, sip_pos());
                }
                vec = fv;
            }
            ex = vcb_extract(vec, c_int(T_I64, lane), "");
        }
        exv = ex;
        if !is_struct && vals[s].ty as i32 != vals[ex].ty as i32 { exv = sv_int_cast(ex, vals[s].ty, !sv_known_non_negative(s)); }
        let b = if is_inst(ex) { inst_parent(ex) } else { func_entry_block(slp_fn) };
        if s2ee_find(s, key_ev, b) < 0 { s2ee_s.push(s); s2ee_ev.push(key_ev); s2ee_b.push(b); s2ee_ex.push(ex); s2ee_exv.push(exv); }
    }
    if is_inst(ex) && iop(ex) != OP_PHI && !slp_may_have_non_def_use_dependency(ex) { slp_gses_add(ex); }
    return exv;
}
fn take_name_slp(dst: i32, src: i32) {
    var buf: u8[>..] = [];
    buf.append(sbytes(vals[src].name));
    set_name(src, "");
    set_name(dst, buf);
}
fn func_entry_block(f: i32) -> i32 { func_first_block(f) }
fn sv_set_entry_begin() {
    let eb = func_entry_block(slp_fn);
    sip_set(eb, block_first(eb), true);
}
// SetInsertPoint after the vector instruction (first non-PHI for PHIs)
fn sv_set_after(veci: i32) {
    if iop(veci) == OP_PHI {
        let bb = inst_parent(veci);
        let f = first_non_phi(bb);
        if f >= 0 && iop(f) == OP_LANDINGPAD { sip_set(bb, inst_next(f), false); }
        else { sip_set(bb, f, true); }
    } else {
        sip_set(inst_parent(veci), inst_next(veci), false);
    }
}

fn slp_vectorize_tree() -> i32 { let none_: i32[1] = [0]; return slp_vectorize_tree_rdx(-1, none_[..0]); }
// vectorizeTree(ExternallyUsedValues, ReductionRoot, VectorValuesAndScales) (the vectors of VectorValuesAndScales
// are `vvas`; ExternallyUsedValues only feed an assertion)
fn slp_vectorize_tree_rdx(rdx_root: i32, vvas: const i32[:]) -> i32 {
    sh_clear(SH_E2LI);
    slp_postponed.clear();
    for b in slp_bs.len { slp_schedule_block(b as i32); }
    for t in slp_te.len {
        let te = t as i32;
        if te_is_gather(te) || slp_is_deleted_node(te) { continue; }
        let cop = slp_te[te].cop;
        if slp_te[te].state == TE_COMBINED && (cop == CO_RBITCAST || cop == CO_RBITCAST_BSWAP ||
           ((cop == CO_RBITCAST_LOADS || cop == CO_RBITCAST_BSWAP_LOADS || cop == CO_RCMP_BITCAST) && (!te_has_state(te) || te_opcode(te) != OP_LOAD))) {
            continue;
        }
        slp_last_instruction_in_bundle(te);
    }
    vcb_cf = true;
    vcb_tf = true;
    if rdx_root >= 0 { sip_set_inst(rdx_root); } else { sv_set_entry_begin(); }
    // gather operands of nodes with external uses only
    var ge_te: i32[>..<] = [];
    var ge_last: i32[>..<] = [];
    sh_clear(SH_VTMP2);   // UserTE -> 1 + all used outside block
    for t in slp_te.len {
        let te = t as i32;
        if slp_is_deleted_node(te) { continue; }
        let ut = slp_te[te].ui_te;
        if te_is_gather(te) && slp_te[te].vv < 0 && ut >= 0 && te_has_state(ut) && slp_te[ut].state == TE_VECTORIZE &&
           (te_opcode(ut) != OP_PHI || te_is_alt_shuffle(ut)) && !te_has_copyable_elements(ut) {
            var r = sh_get(SH_VTMP2, ut as i64, 0, -1);
            if r < 0 {
                var all = true;
                for v in te_scalars(ut) { if !slp_is_used_outside_block(v) { all = false; break; } }
                r = if all { 1 } else { 0 };
                sh_set(SH_VTMP2, ut as i64, 0, r);
            }
            if r == 0 { continue; }
            ge_te.push(te);
            ge_last.push(slp_last_instruction_in_bundle(ut));
        }
    }
    for k in ge_te.len {
        let saved = sip_save();
        sip_set_inst(ge_last[k]);
        vcb_dl = inst_get_md(ge_last[k], 0);
        slp_vt(ge_te[k]);
        sip_restore(saved);
    }
    if slp_gathered_loads_first >= 0 {
        for t in slp_te.len {
            let te = t as i32;
            if slp_is_deleted_node(te) { continue; }
            if t >= slp_gathered_loads_first && slp_te[te].vv < 0 && (!te_is_gather(te) || slp_te[te].ui_te >= 0) { slp_vt(te); }
        }
    }
    slp_vt(0);
    slp_emit_postponed_gathers();
    if slp_dbg_on { errs("SLP: Extracting "); errs_int(slp_eu.len); errs(" values .\n"); slp_dbg_flush(); }
    s2ee_s.clear(); s2ee_ev.clear(); s2ee_b.clear(); s2ee_ex.clear(); s2ee_exv.clear();
    sfe_vec.clear(); sfe_ev.clear(); sfe_b.clear(); sfe_val.clear();
    slp_ignored_extracts.clear();
    var null_users: i32[>..<] = [];
    var used_inserts: i32[>..<] = [];
    si_first.clear(); sie_g.clear(); sie_v.clear(); svm_g.clear(); svm_v.clear(); svm_at.clear(); svm_pool.clear();
    vcast_from.clear(); vcast_ty.clear(); vcast_to.clear();
    for k in slp_eu.len {
        let s = slp_eu[k].scalar;
        let usr = slp_eu[k].user;
        let lane = slp_eu[k].lane;
        if usr >= 0 {
            var found = false;
            var u = vals[s].first_use;
            while u >= 0 { if uses[u].user == usr { found = true; break; } u = uses[u].next; }
            if !found { continue; }
        }
        let e = slp_eu[k].te;
        if te_opcode(e) == OP_GEP && !is_inst_op(s, OP_GEP) { continue; }
        let vec = slp_te[e].vv;
        if vec < 0 { fatal("internal: SLP: can't find vectorizable value"); }
        if usr < 0 {
            if slp_contains(null_users, s) { continue; }
            null_users.push(s);
            if is_inst(vec) { sv_set_after(vec); } else { sv_set_entry_begin(); }
            let ni = slp_extract_and_extend(vec, s, lane, -1);
            if s != ni { rauw(s, ni); }
            continue;
        }
        if is_inst_op(usr, OP_INSERTELEMENT) && op(usr, 1) == s && !ty_is_vector(vals[s].ty) && is_inst(vec) &&
           ty_kind(vals[usr].ty) == TK_FVEC {
            if slp_contains(used_inserts, usr) { continue; }
            used_inserts.push(usr);
            var v = vec;
            if slp_te[e].mbw > 0 && vals[v].ty as i32 != vals[usr].ty as i32 {
                let ety = ty_elem(vals[usr].ty);
                var found: i32 = -1;
                for c in vcast_from.len { if vcast_from[c] == v && vcast_ty[c] == ety { found = vcast_to[c]; } }
                if found < 0 {
                    let saved = sip_save();
                    if iop(v) == OP_PHI {
                        let bb = inst_parent(v);
                        let f = first_non_phi(bb);
                        if f >= 0 && iop(f) == OP_LANDINGPAD { sip_set(bb, inst_next(f), false); }
                        else { sip_set_inst(first_non_phi_or_dbg_or_lifetime_slp(bb)); }
                    } else {
                        sip_set(inst_parent(v), inst_next(v), false);
                    }
                    found = sv_int_cast(v, slp_widened_type(ety, sv_vf(v)), slp_te[e].mbw_s);
                    sip_restore(saved);
                    vcast_from.push(v); vcast_ty.push(ety); vcast_to.push(found);
                }
                v = found;
            }
            let iidx = slp_element_index(usr, 0);
            if iidx >= 0 {
                var g: i64 = -1;
                for gi in si_first.len { if slp_two_inserts_same_bv_g(usr, si_first[gi], true) { g = gi; break; } }
                if g < 0 { g = si_first.len; si_first.push(usr); }
                // ValueMasks[Vec] of group g
                var m: i64 = -1;
                for j in svm_g.len { if svm_g[j] == g as i32 && svm_v[j] == v { m = j; break; } }
                if m < 0 {
                    m = svm_g.len;
                    svm_g.push(g as i32); svm_v.push(v); svm_at.push(svm_pool.len);
                    for x in ty_count(vals[usr].ty) { svm_pool.push(-1); }
                }
                svm_pool[svm_at[m] + iidx] = lane as i32;
                sie_g.push(g as i32); sie_v.push(usr);
                continue;
            }
        }
        if is_inst(vec) {
            if is_inst_op(usr, OP_PHI) {
                for i in phi_nincoming(usr) {
                    if phi_value(usr, i) != s { continue; }
                    let t = block_terminator(phi_block(usr, i));
                    if iop(t) == OP_CATCHSWITCH { sip_set(inst_parent(vec), inst_next(vec), false); }
                    else { sip_set_inst(t); }
                    let ni = slp_extract_and_extend(vec, s, lane, usr);
                    set_op(usr, i, ni);
                }
            } else {
                sip_set_inst(usr);
                let ni = slp_extract_and_extend(vec, s, lane, usr);
                if ty_is_struct(vals[s].ty) && is_inst_op(usr, OP_EXTRACTVALUE) && !ty_is_struct(vals[ni].ty) {
                    rauw(usr, ni);
                    slp_erase_instruction(usr);
                } else {
                    ic::replace_uses_of_with(usr, s, ni);
                }
            }
        } else {
            sv_set_entry_begin();
            let ni = slp_extract_and_extend(vec, s, lane, usr);
            ic::replace_uses_of_with(usr, s, ni);
        }
        if slp_dbg_on { errs("SLP: Replaced:"); slp_dv(usr); errs(".\n"); slp_dbg_flush(); }
    }
    slp_emit_shuffled_inserts();
    // the scalars to remove
    var removed: i32[>..<] = [];
    for t in slp_te.len {
        let te = t as i32;
        if te_is_gather(te) || slp_te[te].state == TE_SPLIT || slp_is_deleted_node(te) || slp_is_transformed_to_gather(te) { continue; }
        let cop = slp_te[te].cop;
        if cop == CO_RBITCAST || cop == CO_RBITCAST_BSWAP || cop == CO_RBITCAST_LOADS || cop == CO_RBITCAST_BSWAP_LOADS || cop == CO_RCMP_BITCAST {
            // the constant node is skipped; the scalars of the other combined nodes are erased
            if !te_has_state(te) { continue; }
            for lane in te_nscalars(te) {
                let s = te_scalar(te, lane);
                if !is_inst(s) || (te_has_copyable_elements(te) && te_is_copyable_element(te, s)) { continue; }
                removed.push(s);
            }
            continue;
        }
        for lane in te_nscalars(te) {
            let s = te_scalar(te, lane);
            if te_opcode(te) == OP_GEP && !is_inst_op(s, OP_GEP) { continue; }
            if is_inst_op(s, OP_EXTRACTELEMENT) && slp_contains(slp_ignored_extracts, s) { continue; }
            if !is_inst(s) || te_is_copyable_element(te, s) { continue; }
            if slp_dbg_on { errs("SLP: \tErasing scalar:"); slp_dv(s); errs(".\n"); slp_dbg_flush(); }
            removed.push(s);
        }
    }
    // tree-entry vectors without live uses
    let rootvec = slp_te[0].vv;
    sh_clear(SH_VTMP);    // DeadSet
    for r in removed { sh_add(SH_VTMP, r as i64, 0); }
    sh_clear(SH_VTMP2);   // Candidates
    var wl: i32[>..<] = [];
    for t in slp_te.len {
        let vv = slp_te[t].vv;
        if vv < 0 || vv == rootvec || vals[vv].ty as i32 == T_VOID || sh_has(SH_VTMP, vv as i64, 0) || !is_inst(vv) { continue; }
        if sh_add(SH_VTMP2, vv as i64, 0) { wl.push(vv); }
    }
    while wl.len > 0 {
        let i = wl.pop();
        if sh_has(SH_VTMP, i as i64, 0) { continue; }
        var dead = true;
        var u = vals[i].first_use;
        while u >= 0 { if !sh_has(SH_VTMP, uses[u].user as i64, 0) { dead = false; break; } u = uses[u].next; }
        if !dead { continue; }
        sh_add(SH_VTMP, i as i64, 0);
        removed.push(i);
        for k in nops(i) {
            let o = op(i, k);
            if is_inst(o) && sh_has(SH_VTMP2, o as i64, 0) && !sh_has(SH_VTMP, o as i64, 0) { wl.push(o); }
        }
    }
    // merge the DIAssignIDs of the about-to-be-deleted instructions into the new vector instruction
    let root_v = slp_te[0].vv;
    if root_v >= 0 && is_inst(root_v) { inst_merge_di_assign_id(root_v, removed); }
    // Clear up reduction references, if any.
    if slp_uil_on {
        for i in removed {
            let c0 = slp_tree_entries_head(i);
            if c0 < 0 { continue; }
            var ie = slp_lk[c0].x;
            let cs = slp_lk_head(SH_SPLIT, i as i64);
            if cs >= 0 && slp_lk[cs].x < ie { ie = slp_lk[cs].x; }
            let g0 = te_is_gather(0);
            let has_user = slp_te[ie].ui_te >= 0;
            let keep = ie != 0 &&
                !(g0 && has_user && (slp_lk_contains(SH_V2G, i as i64, 0) || (slp_te[ie].ui_te == 0 && slp_te[ie].ui_edge < 0))) &&
                !(slp_te[0].state == TE_SPLIT && has_user && slp_contains(te_scalars(0), i)) &&
                !(slp_gathered_loads_first >= 0 && (ie as i64) >= slp_gathered_loads_first && g0 && slp_contains(te_scalars(0), i)) &&
                !(!g0 && te_is_copyable_element(0, i));
            if keep { continue; }
            // replaceUsesWithIf(poison, user in UserIgnoreList), except the condition of a logical and/or select
            var lsel: i32[>..<] = [];
            var us_u: i32[>..<] = [];
            var us_k: i64[>..<] = [];
            var u = vals[i].first_use;
            while u >= 0 {
                let usr = uses[u].user;
                let k = (u - vals[usr].ops) as i64;
                u = uses[u].next;
                if is_inst_op(usr, OP_SELECT) && k == 0 && (sv_is_logical_and(usr) || sv_is_logical_or(usr)) {
                    lsel.push(usr);
                    continue;
                }
                if slp_uil_contains(usr) { us_u.push(usr); us_k.push(k); }
            }
            for j in us_u.len { set_op(us_u[j], us_k[j], c_poison(vals[i].ty)); }
            for sel in lsel { set_op(sel, 0, c_null(vals[op(sel, 0)].ty)); }
        }
    }
    slp_remove_instructions_and_operands_vvas(removed, vvas);
    sh_clear(SH_INSTRSZ);
    slots_invalidate();
    var vec = slp_te[0].vv;
    if slp_reduction_bw != 0 && slp_te[0].mbw > 0 && slp_reduction_bw != slp_te[0].mbw as i64 {
        let saved = sip_save();
        sip_set_inst(rdx_root);
        if slp_is_reduced_bitcast_root() || (te_has_state(0) && slp_te[0].cop == CO_RCMP_BITCAST && slp_te[0].state == TE_VECTORIZE) {
            vec = sv_int_cast(vec, ty_int(slp_reduction_bw), slp_te[0].mbw_s);
        } else {
            vec = sv_int_cast(vec, ty_vector(ty_int(slp_reduction_bw), ty_count(vals[vec].ty), false), slp_te[0].mbw_s);
        }
        sip_restore(saved);
    }
    vcb_tf = false;
    return vec;
}
// Constant::isOneValue for an i1 / <N x i1> constant
fn sv_is_one_value(c: i32) -> bool {
    if vals[c].kind == VK_CINT { return ap_is_one(ci_ap(c)); }
    if ty_is_vector(vals[c].ty) && is_constant(c) { let sp = c_splat_value(c); return sp >= 0 && vals[sp].kind == VK_CINT && ap_is_one(ci_ap(sp)); }
    return false;
}
// m_LogicalAnd / m_LogicalOr of a select
fn sv_is_logical_and(s: i32) -> bool {
    let c = op(s, 0);
    return vals[c].ty == vals[s].ty && ty_bits(ty_scalar(vals[s].ty)) == 1 && ty_is_int(ty_scalar(vals[s].ty)) && is_null_value(op(s, 2));
}
fn sv_is_logical_or(s: i32) -> bool {
    let c = op(s, 0);
    return vals[c].ty == vals[s].ty && ty_bits(ty_scalar(vals[s].ty)) == 1 && ty_is_int(ty_scalar(vals[s].ty)) && sv_is_one_value(op(s, 1));
}

// vectorizeTree(): run through the list of postponed gathers and emit them, replacing the stub loads
fn slp_emit_postponed_gathers() {
    var pv_vec: i32[>..<] = [];   // PostponedValues: vector -> entries
    var pv_te: i32[>..<] = [];
    let n = slp_postponed.len;
    for k in n {
        let te = slp_postponed[k];
        let prev = slp_te[te].vv;
        slp_te[te].vv = -1;
        let ut = slp_te[te].ui_te;
        let useri = slp_te[ut].vv;
        if iop(useri) == OP_PHI || (te_has_state(ut) && slp_te[ut].state != TE_SPLIT && te_opcode(ut) == OP_PHI) {
            var ip = block_terminator(inst_parent(prev));
            var u = vals[prev].first_use;
            while u >= 0 {
                let usr = uses[u].user;
                u = uses[u].next;
                if usr == useri { continue; }
                if !is_inst(usr) || iop(usr) == OP_PHI || inst_parent(usr) != inst_parent(ip) { continue; }
                if comes_before(usr, ip) { ip = usr; }
            }
            sip_set_inst(ip);
        } else {
            sip_set_inst(prev);
        }
        vcb_dl = inst_get_md(useri, 0);
        var vec = slp_vt(te);
        if is_inst(vec) && inst_parent(vec) == sip_insert_block() && sip_pos() >= 0 && comes_before(sip_pos(), vec) {
            inst_move_before_preserving(vec, sip_pos());
        }
        if vals[vec].ty != vals[prev].ty {
            var known = false;
            var signed = false;
            for v in te_scalars(te) {
                if !slp_is_vectorized(v) { continue; }
                var c = slp_tree_entries_head(v);
                while c >= 0 {
                    let m = slp_lk[c].x;
                    c = slp_lk[c].next;
                    if slp_te[m].mbw > 0 { signed = signed || slp_te[m].mbw_s; known = true; if signed { break; } }
                }
                if known && signed { break; }
                c = slp_lk_head(SH_V2G, v as i64);
                while c >= 0 {
                    let m = slp_lk[c].x;
                    c = slp_lk[c].next;
                    if slp_te[m].mbw > 0 { signed = signed || slp_te[m].mbw_s; known = true; if signed { break; } }
                }
                if known && signed { break; }
                if is_inst_op(v, OP_EXTRACTELEMENT) {
                    signed = signed || !sv_known_non_negative(op(v, 0));
                    known = true;
                    continue;
                }
            }
            if known && signed && slp_te[ut].mbw > 0 { signed = slp_te[ut].mbw_s; }
            if !known { fatal("internal: SLP: expected user node or perfect diamond match in MinBWs"); }
            vec = sv_int_cast(vec, vals[prev].ty, signed);
        }
        rauw(prev, vec);
        pv_vec.push(vec);
        pv_te.push(te);
        for j in pv_vec.len { if pv_vec[j] == prev { slp_te[pv_te[j]].vv = vec; } }
        slp_erase_instruction(prev);
    }
}
// removeInstructionsAndOperands(DeadVals, VectorValuesAndScales)
fn slp_remove_instructions_and_operands(dead_vals: const i32[:]) { let none_: i32[1] = [0]; slp_remove_instructions_and_operands_vvas(dead_vals, none_[..0]); }
fn slp_remove_instructions_and_operands_vvas(dead_vals: const i32[:], vvas: const i32[:]) {
    var dead: i32[>..<] = [];
    for i in dead_vals { slp_erase_instruction(i); }
    sh_clear(SH_VTMP);
    for i in dead_vals {
        if !sh_add(SH_VTMP, i as i64, 0) { continue; }
        salvage_debug_info(i);
        for k in nops(i) {
            let o = op(i, k);
            if !is_inst(o) || slp_is_deleted(o) || !slp_has_one_user(o) || !would_be_trivially_dead(o) { continue; }
            var is_vv = false;
            var c = slp_tree_entries_head(i);
            while c >= 0 { if slp_te[slp_lk[c].x].vv == o { is_vv = true; } c = slp_lk[c].next; }
            if !is_vv { dead.push(o); }
        }
        drop_all_refs(i);
    }
    for i in dead_vals {
        if inst_parent(i) < 0 { continue; }
        inst_remove_from_parent(i);
        sc_forget_value(i);
    }
    while dead.len > 0 {
        let vi = dead.pop();
        if !is_inst(vi) || inst_parent(vi) < 0 { continue; }
        salvage_debug_info(vi);
        for k in nops(vi) {
            let ov = op(vi, k);
            if ov < 0 { continue; }
            set_op(vi, k, -1);
            if !has_use_list(ov) || vals[ov].first_use >= 0 { continue; }
            if is_inst(ov) && !slp_is_deleted(ov) && (!ty_is_vector(vals[ov].ty) || !slp_contains(vvas, ov)) && is_instruction_trivially_dead(ov) { dead.push(ov); }
        }
        inst_remove_from_parent(vi);
        slp_erase_instruction(vi);
        sc_forget_value(vi);
    }
}

// ~BoUpSLP: erase the deleted instructions, then the dead scalar code feeding them
fn slp_r_end() {
    var dead: i32[>..<] = [];
    for i in slp_dels {
        if inst_parent(i) < 0 {
            // Temporarily insert instruction back to erase them from parent and memory later: at the entry
            // block's terminator (a phi at its first non-phi); the name is reinserted into the symbol table
            // (ValueSymbolTable::reinsertValue: uniqued when it was taken meanwhile)
            let entry = func_entry(slp_fv);
            if iop(i) == OP_PHI { inst_insert_before_head(i, first_non_phi(entry)); }
            else { inst_insert_before(i, block_terminator(entry)); }
            ic::ic_register_name(i);
            continue;
        }
        for k in nops(i) {
            let o = op(i, k);
            if is_inst(o) && !slp_is_deleted(o) && slp_has_one_user(o) && would_be_trivially_dead(o) { dead.push(o); }
        }
        drop_all_refs(i);
    }
    for i in slp_dels {
        if vals[i].first_use >= 0 { fatal("internal: SLP: trying to erase an instruction with users"); }
        inst_erase_from_parent(i);
    }
    slp_dels.clear();
    recursively_delete_trivially_dead(dead);
}

// ---------------------------------------------------------------- optimizeGatherSequence
fn slp_optimize_gather_sequence() {
    if slp_dbg_on { errs("SLP: Optimizing "); errs_int(slp_gses.len); errs(" gather sequences instructions.\n"); slp_dbg_flush(); }
    for i in slp_gses {
        if slp_is_deleted(i) { continue; }
        let l = li_loop_for(inst_parent(i));
        if l < 0 { continue; }
        let ph = loop_preheader(l);
        if ph < 0 { continue; }
        var inside = false;
        for k in nops(i) { let o = op(i, k); if is_inst(o) && loop_contains(l, inst_parent(o)) { inside = true; break; } }
        if inside { continue; }
        inst_move_before(i, block_terminator(ph));
        slp_cse_block_add(ph);
    }
    var wl: i32[>..<] = [];
    for b in slp_cseb { if dt_has_node(DT_DOM, b) { wl.push(b); } }
    for a in wl.len {
        for b in (a + 1)..wl.len {
            if slp_dfs(wl[b]) < slp_dfs(wl[a]) { let t = wl[a]; wl[a] = wl[b]; wl[b] = t; }
        }
    }
    var visited: i32[>..<] = [];
    for bb in wl {
        var in_ = block_first(bb);
        while in_ >= 0 {
            let cur = in_;
            in_ = inst_next(in_);
            if slp_is_deleted(cur) { continue; }
            let o = iop(cur);
            if o != OP_INSERTELEMENT && o != OP_EXTRACTELEMENT && o != OP_SHUFFLEVECTOR && !sh_has(SH_GSES, cur as i64, 0) { continue; }
            var replaced = false;
            for vk in visited.len {
                let v = visited[vk];
                var nm: i32[>..<] = [];
                if sv_identical_or_less_defined(cur, v, nm) && dt_dominates_blocks(inst_parent(v), inst_parent(cur)) {
                    rauw(cur, v);
                    slp_erase_instruction(cur);
                    if is_inst_op(v, OP_SHUFFLEVECTOR) && nm.len > 0 { sv_set_mask(v, nm); }
                    replaced = true;
                    break;
                }
                if is_inst_op(cur, OP_SHUFFLEVECTOR) && is_inst_op(v, OP_SHUFFLEVECTOR) && sh_has(SH_GSES, v as i64, 0) &&
                   sv_identical_or_less_defined(v, cur, nm) && dt_dominates_blocks(inst_parent(cur), inst_parent(v)) {
                    inst_move_after(cur, v);
                    if nm.len > 0 { sv_set_mask(cur, nm); }
                    rauw(v, cur);
                    slp_erase_instruction(v);
                    visited[vk] = cur;
                    replaced = true;
                    break;
                }
            }
            if !replaced { visited.push(cur); }
        }
    }
    slp_gses.clear();
    sh_clear(SH_GSES);
    slp_cseb.clear();
    sh_clear(SH_CSEB);
}
fn sv_set_mask(s: i32, m: const i32[:]) {
    let at = ints.len as i32;
    for x in m { ints.push(x); }
    insts[inst_of(s)].aux = at;
    insts[inst_of(s)].naux = m.len as i32;
}
fn dt_dominates_blocks(a: i32, b: i32) -> bool { dt_dominates_block(DT_DOM, a, b) }
// IsIdenticalOrLessDefined(I1, I2, NewMask)
fn sv_identical_or_less_defined(i1: i32, i2: i32, nm: i32[>..<]&) -> bool {
    if vals[i1].ty as i32 != vals[i2].ty as i32 { return false; }
    if !is_inst_op(i1, OP_SHUFFLEVECTOR) || !is_inst_op(i2, OP_SHUFFLEVECTOR) { return ic::is_identical_to(i1, i2); }
    if ic::is_identical_to(i1, i2) { return true; }
    for k in nops(i1) { if op(i1, k) != op(i2, k) { return false; } }
    sv_copy(i2, nm);
    var last_undefs: i64 = 0;
    for i in nm.len {
        let s1 = sv_at(i1, i);
        if s1 == -1 { last_undefs++; } else { last_undefs = 0; }
        if nm[i] != -1 && s1 != -1 && nm[i] != s1 { return false; }
        if nm[i] == -1 { nm[i] = s1; }
    }
    let n1 = sv_n_of(i1);
    let ety = ty_scalar(vals[i1].ty);
    return n1 - last_undefs > 1 &&
           slp_number_of_parts(vals[i1].ty, ety, ty_count(vals[i1].ty)) == slp_number_of_parts(slp_widened_type(ety, n1 - last_undefs), ety, n1 - last_undefs);
}

// ---------------------------------------------------------------- ShuffledInserts
var si_first: i32[>..<];     // per group: InsertElements.front() at creation
var sie_g: i32[>..<];        // InsertElements: (group, insertelement) in push order
var sie_v: i32[>..<];
var svm_g: i32[>..<];        // ValueMasks (MapVector per group): (group, vector, mask run)
var svm_v: i32[>..<];
var svm_at: i64[>..<];
var svm_pool: i32[>..<];
var vcast_from: i32[>..<];   // VectorCasts: (vector, element type) -> cast
var vcast_ty: i32[>..<];
var vcast_to: i32[>..<];
fn first_non_phi_or_dbg_or_lifetime_slp(bb: i32) -> i32 {
    var i = first_non_phi(bb);
    while i >= 0 && (inst_iid(i) == IID_lifetime_start || inst_iid(i) == IID_lifetime_end) { i = inst_next(i); }
    return i;
}
// the CreateShuffle lambda of vectorizeTree(): a fresh ShuffleInstructionBuilder
fn sv_create_shuffle_fresh(v1: i32, v2: i32, mask: const i32[:]) -> i32 {
    var cm1: i32[>..<] = [];
    var cm2: i32[>..<] = [];
    let vf = sv_vf(v1);
    for k in mask.len { cm1.push(-1); cm2.push(-1); }
    for i in mask.len { if (mask[i] as i64) < vf { cm1[i] = mask[i]; } else { cm2[i] = (mask[i] as i64 - vf) as i32; } }
    sib_begin(ty_elem(vals[v1].ty));
    sib_add(v1, cm1);
    if v2 >= 0 { sib_add(v2, cm2); }
    return sib_finalize(slp_no_mask(), slp_no_mask(), slp_no_imask(), slp_no_mask());
}
// ResizeToVF(Vec, Mask, ForSingleMask)
fn sv_resize_to_vf(vec: i32, mask: const i32[:], single: bool) -> i32, bool {
    let vf = mask.len;
    let vvf = sv_vf(vec);
    if vf != vvf {
        var big = false;
        for x in mask { if (x as i64) >= vf { big = true; } }
        if big { return sv_create_shuffle_fresh(vec, -1, mask), true; }
        if !single {
            var rm: i32[>..<] = [];
            sv_poison_mask(vf, rm);
            for i in vf { if mask[i] != -1 { rm[mask[i] as i64] = mask[i]; } }
            return sv_create_shuffle_fresh(vec, -1, rm), false;
        }
    }
    return vec, false;
}
fn slp_emit_shuffled_inserts() {
    for g0 in si_first.len {
        let g = g0 as i32;
        var ies: i32[>..<] = [];
        for k in sie_g.len { if sie_g[k] == g { ies.push(sie_v[k]); } }
        // sort(InsertElements, isFirstInsertElement)
        for a in 1..ies.len {
            var j = a;
            while j > 0 && slp_is_first_insert_element(ies[j], ies[j - 1]) { let t = ies[j]; ies[j] = ies[j - 1]; ies[j - 1] = t; j--; }
        }
        let first = ies[0];
        let last = ies[ies.len - 1];
        sip_set_inst(last);
        let base = op(first, 0);
        var ents: i32[>..<] = [];
        var mat: i64[>..<] = [];
        for j in svm_g.len { if svm_g[j] == g { ents.push(svm_v[j]); mat.push(svm_at[j]); } }
        let n = ty_count(vals[first].ty);
        fn action(m: const i32[:], a: i32, b: i32, two: bool) -> i32 {
            if !two {
                if m.len != sv_vf(a) || !slp_is_identity_mask(m, m.len) { return sv_create_shuffle_fresh(a, -1, m); }
                return a;
            }
            return sv_create_shuffle_fresh(if a >= 0 { a } else { base }, b, m);
        }
        // performExtractsShuffleAction
        var mask: i32[>..<] = [];
        for k in n { mask.push(svm_pool[mat[0] + k]); }
        var vmi: i64 = 1;
        var prev: i32 = -1;
        var um: bool[>..<] = [];
        slp_build_use_mask(mask.len, mask, 2, um);
        var bu: bool[>..<] = [];
        slp_undef_vector_mask(base, false, um, bu);
        var base_undef = true;
        for b in bu { if !b { base_undef = false; } }
        if !base_undef {
            let r1, r = sv_resize_to_vf(ents[0], mask, false);
            var bp: bool[>..<] = [];
            slp_undef_vector_mask(base, true, um, bp);
            let mvf = mask.len;
            for i in mvf {
                if mask[i] == -1 { mask[i] = if bp[i] { -1 } else { i as i32 }; }
                else { mask[i] = ((if r { i as i64 } else { mask[i] as i64 }) + mvf) as i32; }
            }
            prev = action(mask, -1, r1, true);
        } else if ents.len == 1 {
            let r1, r = sv_resize_to_vf(ents[0], mask, true);
            if r { prev = r1; } else { prev = action(mask, ents[0], -1, false); }
        } else {
            let v1 = sv_vf(ents[0]);
            let v2 = sv_vf(ents[1]);
            var sec: i32[>..<] = [];
            for k in n { sec.push(svm_pool[mat[1] + k]); }
            if v1 == v2 {
                for i in mask.len { if sec[i] != -1 { mask[i] = (sec[i] as i64 + v1) as i32; } }
                prev = action(mask, ents[0], ents[1], true);
            } else {
                let a1, r1 = sv_resize_to_vf(ents[0], mask, false);
                let a2, r2 = sv_resize_to_vf(ents[1], sec, false);
                let mvf = mask.len;
                for i in mvf {
                    if mask[i] != -1 { if r1 { mask[i] = i as i32; } }
                    else if sec[i] != -1 { mask[i] = ((if r2 { i as i64 } else { sec[i] as i64 }) + mvf) as i32; }
                }
                prev = action(mask, a1, a2, true);
            }
            vmi = 2;
        }
        while vmi < ents.len {
            var sec: i32[>..<] = [];
            for k in n { sec.push(svm_pool[mat[vmi] + k]); }
            let a, r = sv_resize_to_vf(ents[vmi], sec, false);
            let mvf = mask.len;
            for i in mvf {
                if sec[i] != -1 { mask[i] = ((if r { i as i64 } else { sec[i] as i64 }) + mvf) as i32; }
                else if mask[i] != -1 { mask[i] = i as i32; }
            }
            prev = action(mask, prev, a, true);
            vmi++;
        }
        var newinst = prev;
        // rebuild the buildvector chain
        var it = ies.len;
        var ii: i32 = -1;
        if it > 0 { ii = ies[it - 1]; }
        var inserts: i32[>..<] = [];
        while it > 0 {
            if ii < 0 { fatal("internal: SLP: must be an insertelement instruction"); }
            if ies[it - 1] == ii { it--; } else { inserts.push(ii); }
            let o = op(ii, 0);
            ii = if is_inst_op(o, OP_INSERTELEMENT) { o } else { -1 };
        }
        var k = inserts.len;
        while k > 0 {
            k--;
            let x = inserts[k];
            ic::replace_uses_of_with(x, op(x, 0), newinst);
            if is_inst(newinst) && inst_parent(x) == inst_parent(newinst) && slp_comes_before(x, newinst) { inst_move_after(x, newinst); }
            newinst = x;
        }
        rauw(last, newinst);
        k = ies.len;
        while k > 0 {
            k--;
            let ie = ies[k];
            ic::replace_uses_of_with(ie, op(ie, 0), c_poison(vals[op(ie, 0)].ty));
            ic::replace_uses_of_with(ie, op(ie, 1), c_poison(vals[op(ie, 1)].ty));
            slp_erase_instruction(ie);
        }
        slp_cse_block_add(inst_parent(last));
    }
}
