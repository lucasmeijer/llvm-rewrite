// VPTransformState and VPlan execution: VPlan::execute, VPBasicBlock / VPIRBasicBlock::execute
// (connectToPredecessors), VPTransformState::get / set, the IRBuilder<> (ConstantFolder) the recipes use, and every
// ported recipe's execute() as one match on the recipe kind. Ported from llvm/lib/Transforms/Vectorize/VPlan.cpp,
// VPlanHelpers.h and VPlanRecipes.cpp. Recipes whose execution is not ported yet fail loudly.
import std;
import lv_legality;
import discriminator;
import ir;
import irutil;
import instinfo;
import calls;
import gen_iids;
import datalayout;
import pm;
import apint;
import constfold;
import autoupgrade;
import domtree;
import dtu;
import loopinfo;
import loopsimplify;
import loop_utils;
import cfgutil;
import iv_descriptors;
import vplan;
import vplan_utils;
import vplan_props;
import vplan_interleave;
import vecutils;
import ic_visit_misc;
import gen_attrs;
import lv_plan;
import lv_cost;
import psi;
import assume;

// ---------------------------------------------------------------------------------------------
// the IRBuilder<> (ConstantFolder) of the state

var vxb_bb: i32 = -1;
var vxb_pos: i32 = -1;       // insert before; -1 = end of vxb_bb
var vxb_dl: i32 = -1;        // current debug location
var vxb_fmf: u8 = 0;         // the builder's FastMathFlags

fn vxb_set_end(bb: i32) { vxb_bb = bb; vxb_pos = -1; }
fn vxb_set_before(i: i32) { vxb_bb = inst_parent(i); vxb_pos = i; }
fn vxb_insert(iv: i32, name: const u8[:]) -> i32 {
    inst_insert_at(iv, vxb_bb, vxb_pos, false);
    if vals[iv].ty as i32 != T_VOID && name.len > 0 { set_name(iv, name); }
    if vxb_dl >= 0 { inst_set_md(iv, 0, vxb_dl); }
    return iv;
}
// CreateBinOp (FMF of the builder on FP operations)
fn vxb_binop(o: i64, a: i32, b: i32, name: const u8[:]) -> i32 {
    if is_constant(a) && is_constant(b) {
        let r = if is_desirable_binop(o) { ce_binop(o, a, b, 0) } else { cf_binop(o, a, b) };
        if r >= 0 { return r; }
    }
    let i = create_inst(o, vals[a].ty as i32, [a, b]);
    if is_fp_math_operator(i) { insts[inst_of(i)].fmf = vxb_fmf; }
    return vxb_insert(i, name);
}
fn vxb_fneg(a: i32, name: const u8[:]) -> i32 {
    if is_constant(a) { let r = cf_fold_unary(OP_FNEG, a); if r >= 0 { return r; } }
    let i = create_inst(OP_FNEG, vals[a].ty as i32, [a]);
    insts[inst_of(i)].fmf = vxb_fmf;
    return vxb_insert(i, name);
}
fn vxb_cmp(p: i64, a: i32, b: i32, name: const u8[:]) -> i32 {
    if is_constant(a) && is_constant(b) { let r = cf_compare(p, a, b); if r >= 0 { return r; } }
    let o = if p < 32 { OP_FCMP } else { OP_ICMP };
    let i = create_inst(o, cmp_result_ty(vals[a].ty as i32), [a, b]);
    insts[inst_of(i)].pred = p as u8;
    if o == OP_FCMP { insts[inst_of(i)].fmf = vxb_fmf; }
    return vxb_insert(i, name);
}
// LoopInfo::getSmallestCommonLoop
fn vts_smallest_common_loop(a0: i32, b0: i32) -> i32 {
    var a = a0;
    var b = b0;
    if a < 0 || b < 0 { return -1; }
    while loop_depth(a) > loop_depth(b) { a = loop_parent(a); }
    while loop_depth(b) > loop_depth(a) { b = loop_parent(b); }
    while a != b { a = loop_parent(a); b = loop_parent(b); }
    return a;
}
// IRBuilder::CreateFreeze (never folded)
fn vxb_freeze(v: i32) -> i32 { vxb_insert(create_inst(OP_FREEZE, vals[v].ty as i32, [v]), "") }
fn vxb_select(c: i32, t: i32, f: i32, name: const u8[:]) -> i32 {
    if is_constant(c) && is_constant(t) && is_constant(f) { let r = cf_select(c, t, f); if r >= 0 { return r; } }
    let i = create_inst(OP_SELECT, vals[t].ty as i32, [c, t, f]);
    if is_fp_math_operator(i) { insts[inst_of(i)].fmf = vxb_fmf; }
    return vxb_insert(i, name);
}
fn vxb_cast(o: i64, v: i32, ty: i32, name: const u8[:]) -> i32 {
    if vals[v].ty as i32 == ty { return v; }
    if is_constant(v) { let r = ce_cast(o, v, ty); if r >= 0 { return r; } }
    let i = create_inst(o, ty, [v]);
    if is_fp_math_operator(i) { insts[inst_of(i)].fmf = vxb_fmf; }
    return vxb_insert(i, name);
}
fn vxb_extract(vec: i32, idx: i32, name: const u8[:]) -> i32 {
    if is_constant(vec) && is_constant(idx) { return ce_extractelement(vec, idx); }
    return vxb_insert(create_inst(OP_EXTRACTELEMENT, ty_elem(vals[vec].ty), [vec, idx]), name);
}
// CreateExtractValue(Agg, {Idx}) / CreateInsertValue(Agg, Val, {Idx}) with the ConstantFolder
fn vxb_extract_value(agg: i32, idx: i64) -> i32 {
    if is_constant(agg) {
        let f = cf_extractvalue(agg, [idx as i32]);
        if f >= 0 { return f; }
    }
    let e = create_inst(OP_EXTRACTVALUE, ty_index(vals[agg].ty, idx), [agg]);
    let at = ints.len as i32;
    ints.push(idx as i32);
    insts[inst_of(e)].aux = at;
    insts[inst_of(e)].naux = 1;
    return vxb_insert(e, "");
}
fn vxb_insert_value(agg: i32, v: i32, idx: i64) -> i32 {
    if is_constant(agg) && is_constant(v) {
        let f = cf_insertvalue(agg, v, [idx as i32]);
        if f >= 0 { return f; }
    }
    let e = create_inst(OP_INSERTVALUE, vals[agg].ty as i32, [agg, v]);
    let at = ints.len as i32;
    ints.push(idx as i32);
    insts[inst_of(e)].aux = at;
    insts[inst_of(e)].naux = 1;
    return vxb_insert(e, "");
}
fn vxb_insert_elt(vec: i32, elt: i32, idx: i32, name: const u8[:]) -> i32 {
    if is_constant(vec) && is_constant(elt) && is_constant(idx) { return ce_insertelement(vec, elt, idx); }
    return vxb_insert(create_inst(OP_INSERTELEMENT, vals[vec].ty as i32, [vec, elt, idx]), name);
}
fn vxb_shuffle(v1: i32, v2: i32, mask: const i32[:], name: const u8[:]) -> i32 {
    let t1 = vals[v1].ty;
    let rt = ty_vector(ty_elem(t1), mask.len, ty_kind(t1) == TK_SVEC);
    if is_constant(v1) && is_constant(v2) {
        let r = ce_shufflevector(v1, v2, mask);
        if r >= 0 { return r; }
    }
    let s = create_inst(OP_SHUFFLEVECTOR, rt, [v1, v2]);
    let at = ints.len as i32;
    for m in mask { ints.push(m); }
    insts[inst_of(s)].aux = at;
    insts[inst_of(s)].naux = mask.len as i32;
    return vxb_insert(s, name);
}
// CreateVScale(Ty): llvm.vscale
fn vxb_vscale(ty: i32) -> i32 { vxb_intrinsic(IID_vscale, [ty], [], "") }
// getRuntimeVF / CreateElementCount(Ty, EC) for EC = n (scalable when lv_sc): a constant, or vscale (times n,
// a nuw mul, when n != 1)
fn vxb_element_count(ty: i32, n: i64) -> i32 {
    if !lv_sc || n == 0 { return c_int(ty, n); }
    let v = vxb_vscale(ty);
    if n == 1 { return v; }
    let m = vxb_binop(OP_MUL, v, c_int(ty, n), "");
    if is_inst(m) { insts[inst_of(m)].flags = insts[inst_of(m)].flags | FL_NUW; }
    return m;
}
// CreateStepVector(VecTy): a constant <0, 1, ...> for fixed vectors, llvm.stepvector for scalable ones (via i8 for
// elements narrower than 8 bits)
fn vxb_step_vector(vty: i32, name: const u8[:]) -> i32 {
    let ety = ty_elem(vty);
    if ty_kind(vty) != TK_SVEC {
        var elts: i32[>..<] = [];
        for i in ty_count(vty) { elts.push(c_int(ety, i)); }
        return c_aggregate(vty, elts);
    }
    var svt = vty;
    if ty_bits(ety) < 8 { svt = ty_vector(ty_int(8), ty_count(vty), true); }
    var res = vxb_intrinsic(IID_stepvector, [svt], [], name);
    if svt != vty { res = vxb_cast(OP_TRUNC, res, vty, ""); }
    return res;
}
// CreateVectorSplat(EC, V, Name)
fn vxb_splat(n: i64, v: i32, name: const u8[:]) -> i32 {
    let p = c_poison(ty_vector(vals[v].ty, n, lv_sc));
    var nm: u8[>..] = [];
    nm.append(name);
    nm.append(".splatinsert");
    let ins = vxb_insert_elt(p, v, c_int(T_I64, 0), nm);
    var zeros: i32[>..<] = [];
    for k in n { zeros.push(0); }
    var nm2: u8[>..] = [];
    nm2.append(name);
    nm2.append(".splat");
    return vxb_shuffle(ins, c_poison(vals[ins].ty as i32), zeros, nm2);
}
fn vxb_align_code(al: i64) -> u8 { if al <= 0 { 0 } else { (log2_exact(al) + 1) as u8 } }
fn vxb_load(ty: i32, p: i32, al: i64, name: const u8[:]) -> i32 {
    let li = create_inst(OP_LOAD, ty, [p]);
    insts[inst_of(li)].align = vxb_align_code(al);
    return vxb_insert(li, name);
}
fn vxb_store(v: i32, p: i32, al: i64) -> i32 {
    let si = create_inst(OP_STORE, T_VOID, [v, p]);
    insts[inst_of(si)].align = vxb_align_code(al);
    return vxb_insert(si, "");
}
// CreateGEP(Ty, Ptr, Idx, Name, NW)
fn vxb_gep(ty: i32, p: i32, idxs: const i32[:], name: const u8[:], flags: u8) -> i32 {
    var all_const = is_constant(p);
    for x in idxs { if !is_constant(x) { all_const = false; } }
    // ConstantFolder::FoldGEP: a constant pointer with constant indices folds to a GEP constant expression
    if all_const { return ce_gep(ty, p, idxs, flags, -1); }
    var opsv: i32[>..<] = [];
    opsv.push(p);
    for x in idxs { opsv.push(x); }
    var rt = vals[p].ty as i32;
    for x in idxs { if ty_is_vector(vals[x].ty) && !ty_is_vector(rt) { rt = ty_vector(rt, ty_count(vals[x].ty), ty_kind(vals[x].ty) == TK_SVEC); } }
    let g = create_inst(OP_GEP, rt, opsv);
    insts[inst_of(g)].ty2 = ty;
    insts[inst_of(g)].flags = flags;
    return vxb_insert(g, name);
}

// ---------------------------------------------------------------------------------------------
// VPTransformState

var vts_vf: i64 = 1;
var vts_vec = hm_new();         // VPV2Vector
var vts_lane = hm_new();        // VPV2Scalars: (value << 16 | lane) -> IR value
var vts_bb = hm_new();          // VPBB2IRBB
var vts_prev_bb: i32 = -1;
var vts_exit_bb: i32 = -1;
var vts_parent_loop: i32 = -1;
var vts_fv: i32 = -1;

fn vts_reset(vf: i64, fv: i32, parent_loop: i32) {
    vts_vf = vf;
    hm_clear(vts_vec); hm_clear(vts_lane); hm_clear(vts_bb);
    vts_prev_bb = -1; vts_exit_bb = -1;
    vts_parent_loop = parent_loop;
    vts_fv = fv;
    vxb_fmf = 0; vxb_dl = -1;
}
fn vts_key(d: i32, lane: i64) -> u64 { ((d as u64) << 16) | (lane as u64) }
fn vts_has_scalar(d: i32, lane: i64) -> bool { hm_has(vts_lane, vts_key(d, lane)) }
fn vts_set(d: i32, v: i32, is_scalar: bool) {
    if is_scalar { vts_set_lane(d, v, 0); return; }
    hm_put(vts_vec, d as u64, v as i64);
}
fn vts_set_lane(d: i32, v: i32, lane: i64) { hm_put(vts_lane, vts_key(d, lane), v as i64); }
fn vts_bb_of(b: i32) -> i32 { hm_get(vts_bb, b as u64, -1) as i32 }

// VPTransformState::get(Def, Lane)
recursive fn vts_get_lane(d: i32, lane: i64) -> i32 {
    let k = vpv[d].kind;
    if k == VVK_IR || k == VVK_SYMBOLIC || k == VVK_REGION {
        if vpv[d].uv < 0 { fatal("internal: symbolic VPValue used before it is materialized"); }
        return vpv[d].uv;
    }
    if vts_has_scalar(d, lane) { return hm_get(vts_lane, vts_key(d, lane), -1) as i32; }
    if lane != 0 && vp_is_single_scalar(d) && vts_has_scalar(d, 0) { return hm_get(vts_lane, vts_key(d, 0), -1) as i32; }
    if vp_val_is_vpi(d, VPI_BUILD_VECTOR) { return vts_get(vp_op(vp_def(d), lane), true); }
    let v = hm_get(vts_vec, d as u64, -1) as i32;
    if v < 0 { fatal("internal: VPValue has no generated value"); }
    if !ty_is_vector(vals[v].ty) {
        if lane != 0 { fatal("internal: cannot get lane > 0 of a scalar"); }
        return v;
    }
    return vxb_extract(v, c_int(T_I64, lane), "");
}
// VPTransformState::get(Def, Lane) for the lane `off` from the end (VPLane::getLastLaneForVF: off 1): with a
// scalable VF a ScalableLast lane, extracted at RuntimeVF - off (getAsRuntimeExpr, i32)
fn vts_get_lane_from_end(d: i32, off: i64) -> i32 {
    if !lv_sc { return vts_get_lane(d, vts_vf - off); }
    let k = vpv[d].kind;
    if k == VVK_IR || k == VVK_SYMBOLIC || k == VVK_REGION {
        if vpv[d].uv < 0 { fatal("internal: symbolic VPValue used before it is materialized"); }
        return vpv[d].uv;
    }
    if vp_is_single_scalar(d) && vts_has_scalar(d, 0) { return hm_get(vts_lane, vts_key(d, 0), -1) as i32; }
    let v = hm_get(vts_vec, d as u64, -1) as i32;
    if v < 0 { fatal("internal: VPValue has no generated value"); }
    if !ty_is_vector(vals[v].ty) { fatal("internal: cannot get lane > 0 of a scalar"); }
    let idx = vxb_binop(OP_SUB, vxb_element_count(T_I32, vts_vf), c_int(T_I32, off), "");
    return vxb_extract(v, idx, "");
}
// VPTransformState::get(Def, NeedsScalar)
recursive fn vts_get(d: i32, needs_scalar: bool) -> i32 {
    if needs_scalar { return vts_get_lane(d, 0); }
    let x = hm_get(vts_vec, d as u64, -1);
    if x >= 0 { return x as i32; }
    let scalar = vts_get_lane(d, 0);
    let single = vp_is_single_scalar(d);
    if lv_sc && !single { fatal("internal: loop-vectorize: a replicated value broadcast with a scalable VF"); }
    let last = vts_get_lane(d, if single { 0 } else { vts_vf - 1 });
    // IRBuilderBase::InsertPointGuard: the insertion point and the debug location
    let sbb = vxb_bb;
    let spos = vxb_pos;
    let sdl = vxb_dl;
    if is_inst(last) {
        // getInsertionPointAfterDef: a phi or an invoke at the first insertion point of its block / normal
        // destination, nothing for callbr or a block without an insertion point (catchswitch)
        fn first_insertion_pt(bb: i32) -> i32 {
            var f = first_non_phi(bb);
            if f >= 0 && inst_is_eh_pad(f) { f = inst_next(f); }
            return f;
        }
        let o = iop(last);
        var ib: i32 = -1;
        var ip: i32 = -1;
        if o == OP_PHI { ib = inst_parent(last); ip = first_insertion_pt(ib); }
        else if o == OP_INVOKE { ib = term_succ(last, 0); ip = first_insertion_pt(ib); }
        else if o != OP_CALLBR { ib = inst_parent(last); ip = inst_next(last); }
        // SetInsertPoint(InsertPt): the debug location of the instruction there
        if ip >= 0 { vxb_bb = ib; vxb_pos = ip; vxb_dl = inst_get_md(ip, 0); }
    }
    var vecv = scalar;
    if vts_vf > 1 { vecv = vxb_splat(vts_vf, scalar, "broadcast"); }
    vxb_bb = sbb;
    vxb_pos = spos;
    vxb_dl = sdl;
    vts_set(d, vecv, false);
    return vecv;
}

// VPIRFlags::applyFlags
fn vp_apply_flags(r: i32, i: i32) {
    let f = vpr[r].f;
    let ii = inst_of(i);
    if f.ot == VOT_OVERFLOWING || f.ot == VOT_TRUNC {
        var fl = insts[ii].flags & ~(FL_NUW | FL_NSW);
        if f.nuw { fl = fl | FL_NUW; }
        if f.nsw { fl = fl | FL_NSW; }
        insts[ii].flags = fl;
    } else if f.ot == VOT_DISJOINT {
        insts[ii].flags = (insts[ii].flags & ~FL_DISJOINT) | (if f.disjoint { FL_DISJOINT } else { 0 });
    } else if f.ot == VOT_EXACT {
        insts[ii].flags = (insts[ii].flags & ~FL_EXACT) | (if f.exact { FL_EXACT } else { 0 });
    } else if f.ot == VOT_NNEG {
        insts[ii].flags = (insts[ii].flags & ~FL_NNEG) | (if f.nneg { FL_NNEG } else { 0 });
    } else if f.ot == VOT_GEP {
        insts[ii].flags = f.gep;
    } else if f.ot == VOT_FMF || f.ot == VOT_FCMP {
        insts[ii].fmf = f.fmf;
    } else if f.ot == VOT_REDUCTION {
        fatal("internal: reduction ops should not use applyFlags");
    }
}
// VPIRMetadata::applyMetadata
fn vp_apply_metadata(r: i32, i: i32) {
    let h = vpr[r].md;
    if h < 0 { return; }
    var k: i64 = 0;
    while k < xv_len(h) { inst_set_md(i, xv_get(h, k), xv_get(h, k + 1)); k += 2; }
}
fn vp_fmf_or_none(r: i32) -> u8 { let ot = vpr[r].f.ot; if ot == VOT_FMF || ot == VOT_FCMP || ot == VOT_REDUCTION { vpr[r].f.fmf } else { 0 } }
fn vp_name(r: i32) -> const u8[:] { if vpr[r].name >= 0 { sbytes(vpr[r].name) } else { "" } }

// ---------------------------------------------------------------------------------------------
// recipe execution

// executePhiRecipe (VPPhi / VPWidenPHIRecipe)
fn vts_execute_phi(r: i32, is_scalar: bool, name: const u8[:]) {
    let n = if vp_is_header_block(vpr[r].parent) { 1 } else { vp_phi_num_incoming(r) };
    let first = vts_get(vp_op(r, 0), is_scalar);
    let phi = vxb_insert(create_inst(OP_PHI, vals[first].ty as i32, []), name);
    phi_add_incoming(phi, first, vts_bb_of(vp_phi_incoming_block(r, 0)));
    for k in 1..n { phi_add_incoming(phi, vts_get(vp_op(r, k), is_scalar), vts_bb_of(vp_phi_incoming_block(r, k))); }
    vts_set(vpr[r].def, phi, is_scalar);
}
// VPBlockUtils::isHeader with the state's VPDT
fn vp_is_header_block(b: i32) -> bool {
    if !vp_is_basic(b) { return false; }
    let r = vpb[b].parent;
    if r >= 0 { return !vp_is_replicator(r) && vp_npreds(b) == 0; }
    return vp_npreds(b) == 2 && vp_dt_dominates(b, vp_pred(b, 1));
}
fn vp_is_latch_block(b: i32) -> bool { vp_nsuccs(b) >= 2 && vp_is_header_block(vp_succ(b, vp_nsuccs(b) - 1)) }

// VPInstruction::canGenerateScalarForFirstLane
fn vpi_can_generate_scalar_for_first_lane(r: i32) -> bool {
    let o = vpr[r].opcode;
    if vp_opcode_is_binary(o) || vp_opcode_is_cast(o) { return true; }
    if vpi_is_single_scalar(r) || vpi_is_vector_to_scalar(r) { return true; }
    return o == OP_FREEZE as i32 || o == OP_ICMP as i32 || o == OP_PHI as i32 || o == OP_SELECT as i32 || o == VPI_BRANCH_ON_COND ||
           o == VPI_BRANCH_ON_TWO_CONDS || o == VPI_BRANCH_ON_COUNT || o == VPI_CALCULATE_TRIP_COUNT_MINUS_VF ||
           o == VPI_CANONICAL_IV_INCREMENT_FOR_PART || o == VPI_PTR_ADD || o == VPI_EXPLICIT_VECTOR_LENGTH || o == VPI_ANY_OF ||
           o == VPI_NOT;
}
fn vpi_has_result(r: i32) -> bool {
    let o = vpr[r].opcode;
    if o == VPI_BRANCH_ON_COND || o == VPI_BRANCH_ON_TWO_CONDS || o == VPI_BRANCH_ON_COUNT { return false; }
    if vpi_is_ir_opcode(o) {
        let io = o as i64;
        return !(io == OP_RET || io == OP_BR || io == OP_CONDBR || io == OP_STORE || io == OP_SWITCH || io == OP_INDIRECTBR ||
                 io == OP_RESUME || io == OP_CATCHRET || io == OP_UNREACHABLE || io == OP_FENCE || io == OP_ATOMICRMW);
    }
    return true;
}

// VPInstruction::generate
fn vpi_generate(r: i32) -> i32 {
    let o = vpr[r].opcode;
    let name = vp_name(r);
    if vp_opcode_is_binary(o) {
        let ofl = vp_only_first_lane_used(vpr[r].def);
        let a = vts_get(vp_op(r, 0), ofl);
        let b = vts_get(vp_op(r, 1), ofl);
        let res = vxb_binop(o as i64, a, b, name);
        if is_inst(res) { vp_apply_flags(r, res); }
        return res;
    }
    if o == VPI_REVERSE { return vxb_vector_reverse(vts_get(vp_op(r, 0), false), "reverse"); }
    if o == OP_INSERTELEMENT as i32 {
        let vec = vts_get(vp_op(r, 0), false);
        let elt = vts_get(vp_op(r, 1), true);
        let idx = vts_get(vp_op(r, 2), true);
        return vxb_insert_elt(vec, elt, idx, name);
    }
    if o == VPI_LOGICAL_AND || o == VPI_LOGICAL_OR {
        let a = vts_get(vp_op(r, 0), false);
        let b = vts_get(vp_op(r, 1), false);
        // CreateLogicalAnd / CreateLogicalOr: select a, b, false / select a, true, b
        if o == VPI_LOGICAL_AND { return vxb_select(a, b, c_null(vals[b].ty as i32), name); }
        return vxb_select(a, c_all_ones_v(vals[b].ty as i32), b, name);
    }
    if o == VPI_NOT {
        let a = vts_get(vp_op(r, 0), vp_only_first_lane_used(vpr[r].def));
        return vxb_binop(OP_XOR, a, c_all_ones_v(vals[a].ty as i32), name);
    }
    if o == OP_ICMP as i32 || o == OP_FCMP as i32 {
        let ofl = vp_only_first_lane_used(vpr[r].def);
        let a = vts_get(vp_op(r, 0), ofl);
        let b = vts_get(vp_op(r, 1), ofl);
        return vxb_cmp(vpr[r].f.pred as i64, a, b, name);
    }
    if o == OP_FREEZE as i32 {
        let v = vts_get(vp_op(r, 0), vp_only_first_lane_used(vpr[r].def));
        return vxb_insert(create_inst(OP_FREEZE, vals[v].ty as i32, [v]), name);
    }
    if o == OP_SELECT as i32 {
        let ofl = vp_only_first_lane_used(vpr[r].def);
        let c = vts_get(vp_op(r, 0), ofl || vp_is_single_scalar(vp_op(r, 0)));
        let a = vts_get(vp_op(r, 1), ofl);
        let b = vts_get(vp_op(r, 2), ofl);
        let sfmf = vxb_fmf;
        vxb_fmf = vp_fmf_or_none(r);
        let s = vxb_select(c, a, b, name);
        vxb_fmf = sfmf;
        return s;
    }
    if o == OP_EXTRACTELEMENT as i32 {
        if vp_is_constant_int(vp_op(r, 1)) { return vts_get_lane(vp_op(r, 0), cint_lo(vp_ir(vp_op(r, 1))) as i64); }
        return vxb_extract(vts_get(vp_op(r, 0), false), vts_get(vp_op(r, 1), true), name);
    }
    if o == VPI_BRANCH_ON_COND {
        let cond = vts_get_lane(vp_op(r, 0), 0);
        let bb = vpr[r].parent;
        let second = vp_succ(bb, 1);
        let second_ir = vts_bb_of(second);
        let irbb = vts_bb_of(bb);
        let br = vxb_insert(create_inst(OP_CONDBR, T_VOID, [cond, irbb, second_ir]), "");
        term_set_succ(br, 0, -1);
        inst_erase_from_parent(block_terminator_before(irbb, br));
        vp_apply_metadata(r, br);
        return br;
    }
    if o == VPI_BROADCAST { return vxb_splat(vts_vf, vts_get(vp_op(r, 0), true), "broadcast"); }
    if o == VPI_RESUME_FOR_EPILOGUE { return vts_get(vp_op(r, 0), true); }
    if o == VPI_ANY_OF {
        var res = vxb_freeze(vts_get(vp_op(r, 0), false));
        for k in 1..vp_nops(r) { res = vxb_binop(OP_OR, res, vxb_freeze(vts_get(vp_op(r, k), false)), ""); }
        return if vts_vf == 1 { res } else { vxb_simple_reduction(res, RK_OR) };
    }
    if o == VPI_ACTIVE_LANE_MASK {
        // the first lane of the vector IV and the trip count; a compare for a scalar VF
        let v0 = vts_get_lane(vp_op(r, 0), 0);
        let tc = vts_get_lane(vp_op(r, 1), 0);
        if vts_vf == 1 && !lv_sc { return vxb_cmp(36, v0, tc, name); }
        let mul = cint_lo(vp_ir(vp_op(r, 2))) as i64;
        let pt = ty_vector(T_I1, vts_vf * mul, lv_sc);
        let tct = vals[tc].ty as i32;
        return vxb_intrinsic(IID_get_active_lane_mask, [pt, tct], [v0, tc], name);
    }
    if o == VPI_NUM_ACTIVE_LANES {
        // zext the i1 mask to the result type and add-reduce it
        let m = vts_get(vp_op(r, 0), false);
        let mt = vals[m].ty as i32;
        let ty = vpv[vpr[r].def].ty;
        let zt = ty_vector(ty, ty_count(mt), ty_kind(mt) == TK_SVEC);
        let z = vxb_cast(OP_ZEXT, m, zt, "");
        return vxb_intrinsic(IID_vector_reduce_add, [zt], [z], "");
    }
    if o == VPI_FIRST_ACTIVE_LANE {
        let ty = vpv[vpr[r].def].ty;
        let c_false = c_int(T_I1, 0);
        if vp_nops(r) == 1 {
            let m = vts_get(vp_op(r, 0), false);
            let mty = vals[m].ty as i32;
            return vxb_intrinsic(IID_experimental_cttz_elts, [ty, mty], [m, c_false], name);
        }
        // a chain of selects picks the first operand with an active lane (adding the lanes of the preceding ones)
        let rvf = vxb_element_count(ty, vts_vf);
        var res: i32 = -1;
        var idx = vp_nops(r) - 1;
        while idx >= 0 {
            var tz: i32 = -1;
            if vts_vf == 1 {
                let x = vts_get(vp_op(r, idx), false);
                tz = vxb_cast(OP_ZEXT, vxb_cmp(32, x, c_false, ""), ty, "");
            } else {
                let m = vts_get(vp_op(r, idx), false);
                let mty = vals[m].ty as i32;
                tz = vxb_intrinsic(IID_experimental_cttz_elts, [ty, mty], [m, c_false], name);
            }
            let ci = c_int(ty, idx);
            let cur = vxb_binop(OP_ADD, vxb_binop(OP_MUL, rvf, ci, ""), tz, "");
            if res >= 0 { res = vxb_select(vxb_cmp(33, tz, rvf, ""), cur, res, ""); } else { res = cur; }
            idx--;
        }
        return res;
    }
    if o == VPI_EXTRACT_LANE {
        if vp_nops(r) == 2 { fatal("internal: loop-vectorize: ExtractLane from single source should be simplified to ExtractElement."); }
        let lane = vts_get(vp_op(r, 0), true);
        let ity = vp_scalar_type(vp_op(r, 0));
        let rvf = vxb_element_count(ity, vts_vf);
        var res: i32 = -1;
        for idx in 1..vp_nops(r) {
            let ci = c_int(ity, idx - 1);
            let vs = vxb_binop(OP_MUL, rvf, ci, "");
            let vi = if idx == 1 { lane } else { vxb_binop(OP_SUB, lane, vs, "") };
            let ext = if vts_vf == 1 { vts_get(vp_op(r, idx), false) } else { vxb_extract(vts_get(vp_op(r, idx), false), vi, "") };
            if res >= 0 { res = vxb_select(vxb_cmp(35, lane, vs, ""), ext, res, ""); } else { res = ext; }
        }
        return res;
    }
    if o == VPI_EXTRACT_LAST_ACTIVE {
        var res = vts_get(vp_op(r, 0), true);
        var k: i64 = 1;
        while k < vp_nops(r) {
            let data = vts_get(vp_op(r, k), false);
            let mask = vts_get(vp_op(r, k + 1), false);
            if vts_vf == 1 { res = vxb_select(mask, data, res, ""); }
            else { res = vxb_intrinsic(IID_experimental_vector_extract_last_active, [vals[data].ty as i32], [data, mask, res], ""); }
            k += 2;
        }
        return res;
    }
    if o == VPI_FIRST_ORDER_RECURRENCE_SPLICE {
        let v1 = vts_get(vp_op(r, 0), false);
        if !ty_is_vector(vals[v1].ty) { return v1; }
        let v2 = vts_get(vp_op(r, 1), false);
        // CreateVectorSpliceRight(V1, V2, 1): a shufflevector of the last element of V1 and the first VF-1 of V2;
        // llvm.vector.splice.right for scalable vectors
        if ty_kind(vals[v1].ty) == TK_SVEC {
            let one = c_int(T_I32, 1);
            let vt = vals[v1].ty as i32;
            return vxb_intrinsic(IID_vector_splice_right, [vt], [v1, v2, one], name);
        }
        let n = ty_count(vals[v1].ty);
        var m: i32[>..<] = [];
        for j in n { m.push((n - 1 + j) as i32); }
        return vxb_shuffle(v1, v2, m, "");
    }
    if o == VPI_BUILD_STRUCT_VECTOR {
        // a struct of vectors, filled field by field for each lane
        let sty = vp_scalar_type(vp_op(r, 0));
        var res = c_poison(lv_vec_ty(sty, vts_vf));
        for lane in vp_nops(r) {
            for f in ty_count(sty) {
                let sv = vxb_extract_value(vts_get(vp_op(r, lane), true), f);
                var vv = vxb_extract_value(res, f);
                vv = vxb_insert_elt(vv, sv, c_int(T_I64, lane), "");
                res = vxb_insert_value(res, vv, f);
            }
        }
        return res;
    }
    if o == VPI_BUILD_VECTOR {
        let sty = vp_scalar_type(vp_op(r, 0));
        var res = c_poison(ty_vector(sty, vp_nops(r), false));
        for k in vp_nops(r) { res = vxb_insert_elt(res, vts_get(vp_op(r, k), true), c_int(T_I32, k), ""); }
        return res;
    }
    if o == VPI_EXTRACT_LAST_LANE || o == VPI_EXTRACT_PENULTIMATE_ELEMENT {
        let off: i64 = if o == VPI_EXTRACT_PENULTIMATE_ELEMENT { 2 } else { 1 };
        var res: i32 = -1;
        if vts_vf > 1 || lv_sc { res = vts_get_lane_from_end(vp_op(r, 0), off); } else { res = vts_get(vp_op(r, 0), false); }
        if is_inst(res) && iop(res) == OP_EXTRACTELEMENT && name.len > 0 { set_name(res, name); }
        return res;
    }
    if o == VPI_REDUCTION_START_VECTOR {
        if vts_vf == 1 { return vts_get(vp_op(r, 0), true); }
        let scale = cint_lo(vp_ir(vp_op(r, 2))) as i64;
        let iden = vxb_splat(vts_vf / scale, vts_get(vp_op(r, 1), true), "");
        return vxb_insert_elt(iden, vts_get(vp_op(r, 0), true), c_int(T_I32, 0), name);
    }
    if o == VPI_COMPUTE_REDUCTION_RESULT {
        let f = vpr[r].f;
        let rk = f.rk;
        if rk_is_find_iv(rk) { fatal("internal: loop-vectorize: FindIV should use min/max reduction kinds"); }
        let n = vp_nops(r);
        var parts: i32[>..<] = [];
        for k in n { parts.push(vts_get(vp_op(r, k), f.inloop)); }
        var red = parts[0];
        if f.ordered { red = parts[n - 1]; }
        else {
            for k in 1..n {
                if rk_is_minmax(rk) { red = vxb_min_max_op(rk, red, parts[k]); }
                else {
                    var o2 = rk_opcode(rk);
                    if rk == RK_SUB { o2 = OP_ADD; } else if rk == RK_FSUB { o2 = OP_FADD; }
                    red = vxb_binop(o2, parts[k], red, "bin.rdx");
                }
            }
        }
        if vts_vf > 1 && !f.inloop { red = vxb_simple_reduction(red, rk); }
        return red;
    }
    if o == VPI_WIDE_PTR_ADD {
        let p = vts_get(vp_op(r, 0), vp_is_single_scalar(vp_op(r, 0)));
        let a = vts_get(vp_op(r, 1), false);
        return vxb_gep(ty_int(8), p, [a], name, vpr[r].f.gep);
    }
    if o == VPI_PTR_ADD {
        let p = vts_get_lane(vp_op(r, 0), 0);
        let a = vts_get_lane(vp_op(r, 1), 0);
        return vxb_gep(ty_int(8), p, [a], name, vpr[r].f.gep);
    }
    vp_unported(str("executing VPInstruction opcode ", o));
    return -1;
}
// CreateIntrinsic(RetTy, ID, Args) at the insert point (FMF of the builder on FP results)
// IRBuilder::CreateMaskedIntrinsic (no folding) + the alignment parameter attribute of the pointer argument
fn vxb_masked_intrinsic(id: i64, ov: const i32[:], args: const i32[:], name: const u8[:], ptr_arg: i64, al: i64) -> i32 {
    let f = au_get_declaration(id, ov);
    let fty = globs[glob_of(f)].vty;
    var opsv: i32[>..<] = [];
    for a in args { opsv.push(a); }
    opsv.push(f);
    let ci = create_inst(OP_CALL, ty_fn_ret(fty), opsv);
    insts[inst_of(ci)].ty2 = fty;
    ic::ic_call_add_param_attr(ci, ptr_arg, attr_int(AK_Alignment, al as u64));
    return vxb_insert(ci, name);
}
fn vxb_intrinsic(id: i64, ov: const i32[:], args: const i32[:], name: const u8[:]) -> i32 {
    let f = au_get_declaration(id, ov);
    let fty = globs[glob_of(f)].vty;
    var opsv: i32[>..<] = [];
    for a in args { opsv.push(a); }
    opsv.push(f);
    let ci = create_inst(OP_CALL, ty_fn_ret(fty), opsv);
    insts[inst_of(ci)].ty2 = fty;
    if is_fp_math_operator(ci) { insts[inst_of(ci)].fmf = vxb_fmf; }
    return vxb_insert(ci, name);
}
// createMinMaxOp(Builder, RK, Left, Right)
fn vxb_min_max_op(rk: i32, l: i32, r: i32) -> i32 {
    let ty = vals[l].ty as i32;
    if ty_is_int(ty_scalar(ty)) || rk == RK_FMINNUM || rk == RK_FMAXNUM || rk == RK_FMINIMUM || rk == RK_FMAXIMUM ||
       rk == RK_FMINIMUMNUM || rk == RK_FMAXIMUMNUM {
        if is_constant(l) && is_constant(r) { vp_unported("constant-folding min/max intrinsics"); }
        return vxb_intrinsic(vxb_min_max_intrinsic(rk) as i64, [ty], [l, r], "rdx.minmax");
    }
    // FMin / FMax: compare and select (fcmp olt / ogt)
    let pred: i64 = if rk == RK_FMIN { 4 } else if rk == RK_FMAX { 2 } else { -1 };
    if pred < 0 { fatal("internal: loop-vectorize: Unknown min/max recurrence kind"); }
    let cmp = vxb_cmp(pred, l, r, "rdx.minmax.cmp");
    let sel = vxb_select(cmp, l, r, "rdx.minmax.select");
    // setExplicitlyUnknownBranchWeightsIfProfiled(*SI, DEBUG_TYPE) with LoopUtils.cpp's DEBUG_TYPE
    if is_inst_op(sel, OP_SELECT) {
        let ok, ec = fn_entry_count(block_func(inst_parent(sel)));
        if ok && ec > 0 { inst_set_md(sel, MDK_PROF, md_get(MK_TUPLE, -1, [md_string("unknown"), md_string("loop-utils")], false)); }
    }
    return sel;
}
// getMinMaxReductionIntrinsicOp(RecurKind)
fn vxb_min_max_intrinsic(rk: i32) -> i32 {
    if rk == RK_UMIN { return IID_umin; }
    if rk == RK_UMAX { return IID_umax; }
    if rk == RK_SMIN { return IID_smin; }
    if rk == RK_SMAX { return IID_smax; }
    if rk == RK_FMIN || rk == RK_FMINNUM { return IID_minnum; }
    if rk == RK_FMAX || rk == RK_FMAXNUM { return IID_maxnum; }
    if rk == RK_FMINIMUM { return IID_minimum; }
    if rk == RK_FMAXIMUM { return IID_maximum; }
    if rk == RK_FMINIMUMNUM { return IID_minimumnum; }
    if rk == RK_FMAXIMUMNUM { return IID_maximumnum; }
    fatal("internal: loop-vectorize: unknown min/max recurrence kind");
    return 0;
}
// getReductionIntrinsicID(RecurKind)
fn vxb_reduction_intrinsic(rk: i32) -> i32 {
    if rk == RK_ADD_CHAIN_WITH_SUBS || rk == RK_SUB || rk == RK_ADD { return IID_vector_reduce_add; }
    if rk == RK_MUL { return IID_vector_reduce_mul; }
    if rk == RK_AND { return IID_vector_reduce_and; }
    if rk == RK_OR { return IID_vector_reduce_or; }
    if rk == RK_XOR { return IID_vector_reduce_xor; }
    if rk == RK_FMULADD || rk == RK_FADD_CHAIN_WITH_SUBS || rk == RK_FSUB || rk == RK_FADD { return IID_vector_reduce_fadd; }
    if rk == RK_FMUL { return IID_vector_reduce_fmul; }
    if rk == RK_SMAX { return IID_vector_reduce_smax; }
    if rk == RK_SMIN { return IID_vector_reduce_smin; }
    if rk == RK_UMAX { return IID_vector_reduce_umax; }
    if rk == RK_UMIN { return IID_vector_reduce_umin; }
    if rk == RK_FMAX || rk == RK_FMAXNUM || rk == RK_FMAXIMUMNUM { return IID_vector_reduce_fmax; }
    if rk == RK_FMIN || rk == RK_FMINNUM || rk == RK_FMINIMUMNUM { return IID_vector_reduce_fmin; }
    if rk == RK_FMAXIMUM { return IID_vector_reduce_fmaximum; }
    if rk == RK_FMINIMUM { return IID_vector_reduce_fminimum; }
    fatal("internal: loop-vectorize: Unexpected recurrence kind");
    return 0;
}
// createSimpleReduction(Builder, Src, RdxKind)
fn vxb_simple_reduction(src: i32, rk: i32) -> i32 {
    let vty = vals[src].ty as i32;
    let elt = ty_elem(vty);
    let id = vxb_reduction_intrinsic(rk) as i64;
    if rk == RK_FMULADD || rk == RK_FADD_CHAIN_WITH_SUBS || rk == RK_FSUB || rk == RK_FADD || rk == RK_FMUL {
        var iden: i32 = -1;
        if rk == RK_FMUL { iden = binop_identity(OP_FMUL, elt, false); }
        else if (vxb_fmf & FMF_NSZ) != 0 { iden = c_null(elt); }
        else { iden = binop_identity(OP_FADD, elt, false); }
        return vxb_intrinsic(id, [vty], [iden, src], "");
    }
    if rk_is_any_of(rk) || rk_is_find(rk) { fatal("internal: loop-vectorize: Unhandled opcode in createSimpleReduction"); }
    return vxb_intrinsic(id, [vty], [src], "");
}
// the terminator of irbb other than `except` (the temporary unreachable)
fn block_terminator_before(bb: i32, except: i32) -> i32 {
    let t = block_last(bb);
    if t == except { return inst_prev(except); }
    return t;
}

// VPInstruction::execute
fn vpi_execute(r: i32) {
    let o = vpr[r].opcode;
    let sfmf = vxb_fmf;
    vxb_fmf = vp_fmf_or_none(r);
    if o == OP_PHI as i32 { vts_execute_phi(r, true, vp_name(r)); vxb_fmf = sfmf; return; }
    if vp_is_instruction_with_type(r) { vpi_with_type_execute(r); vxb_fmf = sfmf; return; }
    let gv = vpi_generate(r);
    vxb_fmf = sfmf;
    if !vpi_has_result(r) { return; }
    let d = vpr[r].def;
    let per_first = vpi_can_generate_scalar_for_first_lane(r) && (vp_only_first_lane_used(d) || vpi_is_vector_to_scalar(r) || vpi_is_single_scalar(r));
    vts_set(d, gv, per_first);
    if o == VPI_RESUME_FOR_EPILOGUE || o == OP_FREEZE as i32 { vp_set_underlying(d, gv); }
}
// VPInstructionWithType::execute
fn vpi_with_type_execute(r: i32) {
    let rty = vpv[vpr[r].def].ty;
    let o = vpr[r].opcode;
    if vp_opcode_is_cast(o) {
        let a = vts_get_lane(vp_op(r, 0), 0);
        // CreateCast without a name
        let c = vxb_cast(o as i64, a, rty, "");
        if is_inst(c) && c != a { vp_apply_flags(r, c); vp_apply_metadata(r, c); }
        vts_set_lane(vpr[r].def, c, 0);
        return;
    }
    if o == VPI_STEP_VECTOR {
        vts_set(vpr[r].def, vxb_step_vector(ty_vector(rty, vts_vf, lv_sc), vp_name(r)), false);
        return;
    }
    if o == VPI_INTRINSIC {
        var args: i32[>..<] = [];
        for k in vp_nops(r) - 1 { args.push(vts_get(vp_op(r, k), true)); }
        let id = vp_intrinsic_id(r);
        if id != IID_umax && id != IID_smax && id != IID_umin && id != IID_smin && id != IID_vscale { vp_unported("executing scalar intrinsics other than min/max and vscale"); }
        let c = vxb_intrinsic(id as i64, [rty], args, vp_name(r));
        vts_set(vpr[r].def, c, true);
        return;
    }
    vp_unported(str("executing VPInstructionWithType opcode ", o));
}

// VPWidenRecipe::execute
fn vp_widen_execute(r: i32) {
    let o = vpr[r].opcode as i64;
    let d = vpr[r].def;
    if (o >= OP_ADD && o <= OP_XOR) || o == OP_FNEG {
        var ops: i32[>..<] = [];
        for k in vp_nops(r) { ops.push(vts_get(vp_op(r, k), false)); }
        var v: i32 = -1;
        if o == OP_FNEG { v = vxb_fneg(ops[0], ""); } else { v = vxb_binop(o, ops[0], ops[1], ""); }
        if is_inst(v) { vp_apply_flags(r, v); vp_apply_metadata(r, v); }
        vts_set(d, v, false);
        return;
    }
    if o == OP_ICMP || o == OP_FCMP {
        let a = vts_get(vp_op(r, 0), false);
        let b = vts_get(vp_op(r, 1), false);
        let c = vxb_cmp(vpr[r].f.pred as i64, a, b, "");
        if is_inst(c) { vp_apply_flags(r, c); vp_apply_metadata(r, c); }
        vts_set(d, c, false);
        return;
    }
    if o == OP_SELECT {
        let co = vp_op(r, 0);
        let c = vts_get(co, vp_is_single_scalar(co));
        let a = vts_get(vp_op(r, 1), false);
        let b = vts_get(vp_op(r, 2), false);
        let sel = vxb_select(c, a, b, "");
        vts_set(d, sel, false);
        if is_inst(sel) && iop(sel) == OP_SELECT {
            if is_fp_math_operator(sel) { vp_apply_flags(r, sel); }
            vp_apply_metadata(r, sel);
        }
        return;
    }
    if o == OP_FREEZE {
        let a = vts_get(vp_op(r, 0), false);
        vts_set(d, vxb_insert(create_inst(OP_FREEZE, vals[a].ty as i32, [a]), ""), false);
        return;
    }
    if o == OP_EXTRACTVALUE {
        if vp_nops(r) != 2 { fatal("internal: loop-vectorize: expected single level extractvalue"); }
        let a = vts_get(vp_op(r, 0), false);
        vts_set(d, vxb_extract_value(a, cint_lo(vp_ir(vp_op(r, 1))) as i64), false);
        return;
    }
    vp_unported(str("widening opcode ", o));
}

// VPScalarIVStepsRecipe::execute
fn vp_scalar_iv_steps_execute(r: i32) {
    let sfmf = vxb_fmf;
    vxb_fmf = vp_fmf_or_none(r);
    let base = vts_get_lane(vp_op(r, 0), 0);
    let step = vts_get_lane(vp_op(r, 1), 0);
    let bty = ty_scalar(vals[base].ty);
    let is_int = ty_is_int(bty);
    let add_op = if is_int { OP_ADD } else { vpr[r].ind_opcode };
    let mul_op = if is_int { OP_MUL } else { OP_FMUL };
    let first_only = vp_only_first_lane_used(vpr[r].def);
    let end_lane = if first_only { 1 } else { vts_vf };
    let si = if vp_nops(r) == 4 { vp_op(r, 3) } else { -1 };
    let start0 = if si >= 0 { vts_get(si, true) } else { c_null(bty) };
    for lane in end_lane {
        let lv = if is_int { c_int(bty, lane) } else { c_fp_from_f64(bty, lane as f64) };
        let start = vxb_binop(add_op, start0, lv, "");
        let mul = vxb_binop(mul_op, start, step, "");
        let add = vxb_binop(add_op, base, mul, "");
        vts_set_lane(vpr[r].def, add, lane);
    }
    vxb_fmf = sfmf;
}

// VPReplicateRecipe::execute (single-scalar after replicateByVF)
fn vp_replicate_execute(r: i32) {
    if !vpr[r].single_scalar { fatal("internal: VPReplicateRecipes must be unrolled before ::execute"); }
    let ui = vp_underlying_instr(r);
    let c = inst_clone(ui);
    let rty = vpv[vpr[r].def].ty;
    // the operands may have been narrowed: mutateType to the recipe's type
    if rty != T_VOID && rty != vals[c].ty as i32 { vals[c].ty = rty as TyId; }
    vp_apply_flags(r, c);
    vp_apply_metadata(r, c);
    let ot = vpr[r].f.ot;
    if ot == VOT_CMP || ot == VOT_FCMP { insts[inst_of(c)].pred = vpr[r].f.pred; }
    for k in vp_nops(r) { set_op(c, k, vts_get(vp_op(r, k), true)); }
    vxb_insert(c, "");
    vts_set(vpr[r].def, c, true);
    if iop(c) == OP_CALL && call_iid(c) == IID_assume { ac_register_assumption(c); }
}

fn vp_execute_recipe(r: i32) {
    let k = vpr[r].kind;
    if k == VPR_IR_INSTRUCTION {
        let i = vpr[r].ir_inst;
        if iop(i) == OP_PHI {
            for idx in vp_nops(r) {
                let o = vp_op(r, idx);
                let single = vp_is_single_scalar(o);
                let pred = vp_pred(vpr[r].parent, idx);
                let pbb = vts_bb_of(vp_exiting_basic_block(pred));
                vxb_set_before(block_terminator(pbb));
                let v = if single { vts_get_lane(o, 0) } else { vts_get_lane_from_end(o, 1) };
                let pk = phi_block_index(i, pbb);
                if pk < 0 { phi_add_incoming(i, v, pbb); } else { set_op(i, pk, v); }
            }
        }
        let nx = inst_next(i);
        // IRBuilder::SetInsertPoint(BB, IP) also takes IP's debug location
        if nx >= 0 { vxb_bb = inst_parent(i); vxb_pos = nx; vxb_dl = inst_get_md(nx, 0); } else { vxb_set_end(inst_parent(i)); }
        return;
    }
    if k == VPR_INSTRUCTION { vpi_execute(r); return; }
    if k == VPR_WIDEN { vp_widen_execute(r); return; }
    if k == VPR_WIDEN_CAST {
        let dty = ty_vector(vpv[vpr[r].def].ty, vts_vf, lv_sc);
        let a = vts_get(vp_op(r, 0), false);
        let c = vxb_cast(vpr[r].opcode as i64, a, dty, "");
        vts_set(vpr[r].def, c, false);
        if is_inst(c) && c != a { vp_apply_flags(r, c); vp_apply_metadata(r, c); }
        return;
    }
    if k == VPR_WIDEN_GEP {
        var ops: i32[>..<] = [];
        for j in vp_nops(r) { let o = vp_op(r, j); ops.push(vts_get(o, vp_is_single_scalar(o))); }
        var idxs: i32[>..<] = [];
        for j in 1..ops.len { idxs.push(ops[j]); }
        let g = vxb_gep(vpr[r].src_elt_ty, ops[0], idxs, "wide.gep", vpr[r].f.gep);
        vts_set(vpr[r].def, g, vp_is_single_scalar(vpr[r].def));
        return;
    }
    if k == VPR_VECTOR_POINTER {
        if vp_nops(r) <= 2 { fatal("internal: Expected prior simplification of recipe without VFxPart"); }
        let p = vts_get_lane(vp_op(r, 0), 0);
        var off = vts_get(vp_op(r, 2), true);
        if !vpm_one(vp_op(r, 1)) { vp_unported("vector pointers with a non-unit stride"); }
        let g = vxb_gep(vpr[r].src_elt_ty, p, [off], "", vpr[r].f.gep);
        vts_set(vpr[r].def, g, true);
        return;
    }
    if k == VPR_VECTOR_END_POINTER {
        if vp_nops(r) < 3 { fatal("internal: Expected prior materialization of offset"); }
        let p = vts_get(vp_op(r, 0), true);
        let off = vts_get(vp_op(r, 2), true);
        let g = vxb_gep(vpr[r].src_elt_ty, p, [off], "", vpr[r].f.gep);
        vts_set(vpr[r].def, g, true);
        return;
    }
    if k == VPR_SCALAR_IV_STEPS { vp_scalar_iv_steps_execute(r); return; }
    if k == VPR_REPLICATE { vp_replicate_execute(r); return; }
    if k == VPR_WIDEN_LOAD {
        let sty = vpv[vpr[r].def].ty;
        let dty = ty_vector(sty, vts_vf, lv_sc);
        let gather = !vpr[r].consecutive;
        let mask = if vpr[r].masked { vts_get(vp_op(r, vp_nops(r) - 1), false) } else { -1 };
        let addr = vts_get(vp_op(r, 0), !gather);
        var ld: i32 = -1;
        if gather {
            let m = if mask >= 0 { mask } else { c_all_ones(ty_vector(ty_int(1), vts_vf, lv_sc)) };
            let pz = c_poison(dty);
            let pty: i32 = vals[addr].ty;
            ld = vxb_masked_intrinsic(IID_masked_gather, [dty, pty], [addr, m, pz], "wide.masked.gather", 0, vpr[r].align);
        } else if mask >= 0 {
            let pz = c_poison(dty);
            let pty: i32 = vals[addr].ty;
            ld = vxb_masked_intrinsic(IID_masked_load, [dty, pty], [addr, mask, pz], "wide.masked.load", 0, vpr[r].align);
        } else {
            ld = vxb_load(dty, addr, vpr[r].align, "wide.load");
        }
        vp_apply_metadata(r, ld);
        vts_set(vpr[r].def, ld, false);
        return;
    }
    if k == VPR_WIDEN_STORE {
        let scatter = !vpr[r].consecutive;
        let mask = if vpr[r].masked { vts_get(vp_op(r, vp_nops(r) - 1), false) } else { -1 };
        let val = vts_get(vp_op(r, 1), false);
        let addr = vts_get(vp_op(r, 0), !scatter);
        var st: i32 = -1;
        let vty: i32 = vals[val].ty;
        let pty: i32 = vals[addr].ty;
        if scatter {
            let m = if mask >= 0 { mask } else { c_all_ones(ty_vector(ty_int(1), ty_count(vty), ty_kind(vty) == TK_SVEC)) };
            st = vxb_masked_intrinsic(IID_masked_scatter, [vty, pty], [val, addr, m], "", 1, vpr[r].align);
        } else if mask >= 0 {
            st = vxb_masked_intrinsic(IID_masked_store, [vty, pty], [val, addr, mask], "", 1, vpr[r].align);
        } else {
            st = vxb_store(val, addr, vpr[r].align);
        }
        vp_apply_metadata(r, st);
        return;
    }
    if k == VPR_INTERLEAVE { vp_interleave_execute(r); return; }
    if k == VPR_WIDEN_INTRINSIC { vp_widen_intrinsic_execute(r); return; }
    if k == VPR_WIDEN_CALL { vp_widen_call_execute(r); return; }
    if k == VPR_WIDEN_PHI { vts_execute_phi(r, false, vp_name(r)); return; }
    if k == VPR_REDUCTION {
        // VPReductionRecipe::execute
        let rk = vpr[r].rdx_kind;
        if rk_is_any_of(rk) { fatal("internal: loop-vectorize: In-loop AnyOf reductions aren't currently supported"); }
        let save_fmf = vxb_fmf;
        vxb_fmf = vp_fmf_or_none(r);
        var vec_op = vts_get(vp_op(r, 1), false);
        let cond = if vp_nops(r) > 2 { vp_op(r, vp_nops(r) - 1) } else { -1 };
        if cond >= 0 {
            let nc = vts_get(cond, vts_vf == 1);
            let vt = vals[vec_op].ty as i32;
            let et = if ty_is_vector(vt) { ty_elem(vt) } else { vt };
            var start = lvp_recurrence_identity(rk, et, vp_fmf_or_none(r));
            if vts_vf > 1 { start = vxb_splat(vts_vf, start, ""); }
            vec_op = vxb_select(nc, vec_op, start, "");
        }
        var next: i32 = -1;
        if vpr[r].rdx_style == VRS_ORDERED {
            let prev = vts_get(vp_op(r, 0), true);
            if vts_vf > 1 {
                if rk != RK_FADD && rk != RK_FMULADD { fatal("internal: loop-vectorize: Unexpected reduction kind"); }
                next = vxb_intrinsic(IID_vector_reduce_fadd, [vals[vec_op].ty as i32], [prev, vec_op], "");
            } else {
                next = vxb_binop(rk_opcode(rk), prev, vec_op, "");
            }
        } else {
            if vpr[r].rdx_scale > 1 { vp_unported("partial reductions"); }
            let prev = vts_get(vp_op(r, 0), true);
            let red = vxb_simple_reduction(vec_op, rk);
            next = if rk_is_minmax(rk) { vxb_min_max_op(rk, red, prev) } else { vxb_binop(rk_opcode(rk), prev, red, "") };
        }
        vxb_fmf = save_fmf;
        vts_set(vpr[r].def, next, true);
        return;
    }
    if k == VPR_HISTOGRAM {
        // VPHistogramRecipe::execute: llvm.experimental.vector.histogram.add(addresses, increment, mask)
        let addr = vts_get(vp_op(r, 0), false);
        var inc = vts_get(vp_op(r, 1), true);
        let vty = vals[addr].ty as i32;
        var mask: i32 = -1;
        if vpr[r].masked { mask = vts_get(vp_op(r, 2), false); }
        else { mask = vxb_splat(ty_count(vty), c_int(T_I1, 1), ""); }
        if vpr[r].opcode == OP_SUB as i32 { inc = vxb_binop(OP_SUB, c_null(vals[inc].ty as i32), inc, ""); }
        let it = vals[inc].ty as i32;
        let hc = vxb_intrinsic(IID_experimental_vector_histogram_add, [vty, it], [addr, inc, mask], "");
        vp_apply_metadata(r, hc);
        return;
    }
    if k == VPR_ACTIVE_LANE_MASK_PHI {
        // VPActiveLaneMaskPHIRecipe::execute
        let vector_ph = vts_bb_of(vp_cfg_predecessor(vpr[r].parent, 0));
        let sm = vts_get(vp_op(r, 0), false);
        let header = vts_prev_bb;
        let phi = create_inst(OP_PHI, vals[sm].ty as i32, []);
        inst_insert_at(phi, header, first_non_phi(header), false);
        set_name(phi, "active.lane.mask");
        phi_add_incoming(phi, sm, vector_ph);
        vts_set(vpr[r].def, phi, false);
        return;
    }
    if k == VPR_FIRST_ORDER_RECURRENCE_PHI {
        // VPFirstOrderRecurrencePHIRecipe::execute
        var init = vp_ir(vp_op(r, 0));
        let sty: i32 = vals[init].ty;
        let vecty = if vts_vf == 1 && !lv_sc { sty } else { ty_vector(sty, vts_vf, lv_sc) };
        let vector_ph = vts_bb_of(vp_cfg_predecessor(vpr[r].parent, 0));
        if vts_vf > 1 {
            let sb = vxb_bb;
            let sp = vxb_pos;
            vxb_set_before(block_terminator(vector_ph));
            // getRuntimeVF(IdxTy = i32) - 1
            let last = vxb_binop(OP_SUB, vxb_element_count(T_I32, vts_vf), c_int(T_I32, 1), "");
            init = vxb_insert_elt(c_poison(vecty), init, last, "vector.recur.init");
            vxb_bb = sb;
            vxb_pos = sp;
        }
        let header = vts_prev_bb;
        let phi = create_inst(OP_PHI, vecty, []);
        inst_insert_at(phi, header, first_non_phi(header), false);
        set_name(phi, "vector.recur");
        phi_add_incoming(phi, init, vector_ph);
        vts_set(vpr[r].def, phi, false);
        return;
    }
    if k == VPR_REDUCTION_PHI {
        let in_loop = vpr[r].rdx_style != VRS_UNORDERED;
        let scalar_phi = vts_vf == 1 || in_loop;
        let vector_ph = vts_bb_of(vp_cfg_predecessor(vpr[r].parent, 0));
        let start = vts_get(vp_op(r, 0), scalar_phi);
        let header = vts_prev_bb;
        let phi = create_inst(OP_PHI, vals[start].ty as i32, []);
        inst_insert_at(phi, header, first_non_phi(header), false);
        set_name(phi, "vec.phi");
        vts_set(vpr[r].def, phi, in_loop);
        phi_add_incoming(phi, start, vector_ph);
        return;
    }
    vp_unported(str("executing recipe kind ", k));
}

// ---------------------------------------------------------------------------------------------
// blocks

// VPBasicBlock::connectToPredecessors
fn vts_connect_to_predecessors(vpbb: i32) {
    let new_bb = vts_bb_of(vpbb);
    var parent_loop = vts_parent_loop;
    var soe = vp_single_succ(vpbb);
    if soe < 0 { soe = vpbb; }
    if vp_is_exit_block(soe) { parent_loop = li_loop_for(vpb[soe].irbb); }
    if parent_loop >= 0 && li_loop_for(new_bb) < 0 { loop_add_basic_block_to_loop(parent_loop, new_bb); }
    var preds: i32[>..<] = [];
    if vp_is_header_block(vpbb) { preds.push(vp_pred(vpbb, 0)); } else { xv_to(vpb[vpbb].preds, preds); }
    for p in preds {
        let pvpbb = vp_exiting_basic_block(p);
        let pe = vp_enclosing_block_with_succs(pvpbb);
        let pbb = vts_bb_of(pvpbb);
        if pbb < 0 { fatal("internal: Predecessor basic-block not found building successor."); }
        let t = block_terminator(pbb);
        if iop(t) == OP_UNREACHABLE {
            let dl = inst_get_md(t, 0);
            inst_erase_from_parent(t);
            let br = create_inst(OP_BR, T_VOID, [new_bb]);
            block_append_inst(pbb, br);
            if dl >= 0 { inst_set_md(br, 0, dl); }
        } else if iop(t) == OP_BR {
            term_set_succ(t, 0, new_bb);
        } else {
            let idx: i64 = if vp_succ(pe, 0) == vpbb { 0 } else { 1 };
            term_set_succ(t, idx, new_bb);
        }
        dtu_apply_updates([DTUpdate { kind: DT_INSERT, from: pbb, to: new_bb }]);
    }
}

// VPIRBasicBlock::execute
fn vts_execute_ir_block(b: i32) {
    let irbb = vpb[b].irbb;
    if pred_count(irbb) == 0 && block_nsucc(irbb) == 0 { block_move_after(irbb, vts_prev_bb); }
    // IRBuilder::SetInsertPoint(Instruction) also takes the instruction's debug location
    vxb_set_before(block_terminator(irbb));
    vxb_dl = inst_get_md(block_terminator(irbb), 0);
    vts_prev_bb = irbb;
    hm_put(vts_bb, b as u64, irbb as i64);
    vts_execute_recipes(b);
    let t = block_terminator(irbb);
    if vp_single_succ(b) >= 0 && iop(t) == OP_UNREACHABLE {
        let br = vxb_insert(create_inst(OP_BR, T_VOID, [irbb]), "");
        set_op(br, 0, -1);
        inst_erase_from_parent(t);
    }
    vts_connect_to_predecessors(b);
}

// VPBasicBlock::execute
fn vts_execute_basic_block(b: i32) {
    if vp_is_header_block(b) {
        let prev = vts_parent_loop;
        vts_parent_loop = li_allocate_loop(vts_fv);
        if prev >= 0 { loop_add_child(prev, vts_parent_loop); } else { li_add_top_level_loop(vts_fv, vts_parent_loop); }
    }
    let new_bb = create_block_before(vts_fv, vts_exit_bb, sbytes(vpb[b].name));
    vxb_set_end(new_bb);
    let term = create_inst(OP_UNREACHABLE, T_VOID, []);
    block_append_inst(new_bb, term);
    if vxb_dl >= 0 { inst_set_md(term, 0, vxb_dl); }
    vxb_set_before(term);
    vts_prev_bb = new_bb;
    hm_put(vts_bb, b as u64, new_bb as i64);
    vts_connect_to_predecessors(b);
    vts_execute_recipes(b);
    if vp_is_latch_block(b) { vts_parent_loop = loop_parent(vts_parent_loop); }
}

// VPTransformState::setDebugLocFrom(DL): with debug-info-for-profiling (and no FS discriminators) the location's
// duplication factor is multiplied by UF * VF (vscale counted as 1); when that cannot be encoded the builder keeps its
// current location
fn vts_set_debug_loc_from(dl: i32) {
    let sp = func_subprogram(vts_fv);
    if dl >= 0 && sp >= 0 && di_debug_info_for_profiling(sp) && !flag_bool("enable-fs-discriminator", false) {
        let uf = xv_get(vph.ufs, 0) as i64;
        let ok, nd = dil_clone_by_multiplying_duplication_factor(dl, (uf * vts_vf) as! u32);
        if ok { vxb_dl = nd; }
        return;
    }
    vxb_dl = dl;
}
// VPBasicBlock::executeRecipes
fn vts_execute_recipes(b: i32) {
    var r = vpb[b].first;
    while r >= 0 {
        vts_set_debug_loc_from(vpr[r].dl);
        vp_execute_recipe(r);
        r = vpr[r].next;
    }
}

// VPlan::execute
fn vts_execute_plan() {
    var shallow: i32[>..<] = [];
    vp_depth_first(vph.entry, false, shallow);
    for b in shallow { if vp_is_region(b) { fatal("internal: all region blocks must be dissolved before ::execute"); } }
    vts_exit_bb = vts_single_succ_bb(vts_prev_bb);
    vp_dt_build();
    let vector_ph = vts_prev_bb;
    term_set_succ(block_terminator(vector_ph), 0, -1);
    dtu_apply_updates([DTUpdate { kind: DT_DELETE, from: vector_ph, to: vts_exit_bb }]);
    vph.name = intern("Final VPlan");
    let scalar_ph = vts_exit_bb;
    let sph = vp_scalar_preheader();
    if sph >= 0 { dtu_apply_updates([DTUpdate { kind: DT_DELETE, from: scalar_ph, to: vts_single_succ_bb(scalar_ph) }]); }
    var rpo: i32[>..<] = [];
    vp_rpo(vph.entry, false, rpo);
    for b in rpo {
        if vp_is_ir_basic(b) { vts_execute_ir_block(b); } else { vts_execute_basic_block(b); }
    }
    if vp_has_early_exit() {
        // LoopInfo for the extra dispatch blocks: the innermost loop containing all successors that are in a loop
        var k = rpo.len - 1;
        while k >= 0 {
            let b = rpo[k];
            k--;
            if !vp_is_basic(b) || vp_is_ir_basic(b) { continue; }
            let bb = vts_bb_of(b);
            let l = li_loop_for(bb);
            if l < 0 { continue; }
            let t = block_terminator(bb);
            var inside = false;
            for j in term_nsucc(t) { if loop_contains(l, term_succ(t, j)) { inside = true; } }
            if inside { continue; }
            var target: i32 = -1;
            for j in term_nsucc(t) {
                let sl = li_loop_for(term_succ(t, j));
                if sl < 0 { continue; }
                target = if target < 0 { sl } else { vts_smallest_common_loop(target, sl) };
            }
            li_remove_block(bb);
            if target >= 0 { loop_add_basic_block_to_loop(target, bb); }
        }
    }
    if sph < 0 {
        // the original loop is unreachable: delete it and all its blocks
        for j in xv_len(vph.exit_blocks) {
            let eb = xv_get(vph.exit_blocks, j);
            var phis: i32[>..<] = [];
            vp_block_phis(eb, phis);
            for r in phis { if vp_nops(r) == 1 { vp_erase_recipe(r); } }
        }
        let orig = li_loop_for(vpb[vph.scalar_header].irbb);
        var blocks: i32[>..<] = [];
        for k in loop_nblocks(orig) { blocks.push(loop_block(orig, k)); }
        blocks.push(scalar_ph);
        while !loop_is_innermost(orig) { lu_li_erase(vts_fv, loop_sub(orig, 0)); }
        lu_li_erase(vts_fv, orig);
        for b in blocks { li_remove_block(b); }
        let sdtu = cu_dtu;
        cu_dtu = true;
        cu_delete_dead_blocks(blocks, false);
        cu_dtu = sdtu;
    }
    dtu_flush();
    for vb_ in shallow {
        if !vp_is_header_block(vb_) { continue; }
        let latch = vp_pred(vb_, 1);
        let latch_bb = vts_bb_of(latch);
        var phis: i32[>..<] = [];
        vp_block_phis(vb_, phis);
        for r in phis {
            let needs_scalar = vp_is_vp_phi(r) || (vpr[r].kind == VPR_REDUCTION_PHI && vpr[r].rdx_style != VRS_UNORDERED);
            let phi = vts_get(vpr[r].def, needs_scalar);
            let val = vts_get(vp_op(r, 1), needs_scalar);
            phi_add_incoming(phi, val, latch_bb);
        }
    }
}
fn vts_single_succ_bb(bb: i32) -> i32 { if block_nsucc(bb) == 1 { block_succ(bb, 0) } else { -1 } }

// VPWidenIntrinsicRecipe::execute (createVectorCall)
fn vp_widen_intrinsic_execute(r: i32) {
    let id = vpr[r].iid;
    var tys: i32[>..<] = [];
    let sty = vpv[vpr[r].def].ty;
    if vu_overload_type_at_arg(id, -1, true) {
        // getContainedTypes(toVectorizedTy(RetTy, VF)) with the struct-return overload fields
        var cts: i32[>..<] = [];
        lv_contained_types(lv_vec_ty(sty, vts_vf), cts);
        for f in cts.len { if vu_struct_return_overload_at_field(id, f, true) { tys.push(cts[f]); } }
    }
    var args: i32[>..<] = [];
    for k in vp_nops(r) {
        let o = vp_op(r, k);
        var a: i32 = -1;
        if vu_scalar_op_at_arg(id, k, true) { a = vts_get_lane(o, 0); }
        else { a = vts_get(o, vp_uses_first_lane_only(r, o)); }
        if vu_overload_type_at_arg(id, k, true) { tys.push(vals[a].ty as i32); }
        args.push(a);
    }
    let f = au_get_declaration(id as i64, tys);
    let fty = globs[glob_of(f)].vty;
    var opsv: i32[>..<] = [];
    for a in args { opsv.push(a); }
    // the underlying call's operand bundles (getOperandBundlesAsDefs), with their original operands
    let ui = vpv[vpr[r].def].uv;
    var pairs: i32[>..<] = [];
    if ui >= 0 && is_inst_op(ui, OP_CALL) {
        for k in cb_nbundles(ui) {
            let b = cb_bundle_begin(ui, k);
            let n = cb_bundle_count(ui, k);
            for j in n { opsv.push(op(ui, b + j)); }
            pairs.push(cb_bundle_tag(ui, k));
            pairs.push(n as i32);
        }
    }
    opsv.push(f);
    let ci = create_inst(OP_CALL, ty_fn_ret(fty), opsv);
    insts[inst_of(ci)].ty2 = fty;
    cb_set_bundles(ci, args.len, pairs, 0);
    if is_fp_math_operator(ci) { insts[inst_of(ci)].fmf = vxb_fmf; }
    vxb_insert(ci, "");
    vp_apply_flags(r, ci);
    vp_apply_metadata(r, ci);
    if vals[ci].ty as i32 != T_VOID { vts_set(vpr[r].def, ci, false); }
}

// VPWidenCallRecipe::execute
fn vp_widen_call_execute(r: i32) {
    let variant = vpr[r].variant;
    let fty = func_type(variant);
    var args: i32[>..<] = [];
    for k in vp_nops(r) - 1 {
        let o = vp_op(r, k);
        if !ty_is_vector(ty_fn_param(fty, k)) { args.push(vts_get_lane(o, 0)); }
        else { args.push(vts_get(o, vp_uses_first_lane_only(r, o))); }
    }
    let ui = vp_underlying_instr(r);
    if ui >= 0 && cb_nbundles(ui) != 0 { vp_unported("widening calls to vector variants with operand bundles"); }
    var opsv: i32[>..<] = [];
    for a in args { opsv.push(a); }
    opsv.push(variant);
    let ci = create_inst(OP_CALL, ty_fn_ret(fty), opsv);
    insts[inst_of(ci)].ty2 = fty;
    if is_fp_math_operator(ci) { insts[inst_of(ci)].fmf = vxb_fmf; }
    vxb_insert(ci, "");
    vp_apply_flags(r, ci);
    vp_apply_metadata(r, ci);
    insts[inst_of(ci)].cc = globs[glob_of(variant)].cc;
    if vals[ci].ty as i32 != T_VOID { vts_set(vpr[r].def, ci, false); }
}

fn c_all_ones_v(t: i32) -> i32 {
    // a scalable all-ones vector is a splat constant
    if ty_kind(t) == TK_SVEC { return c_all_ones(t); }
    if ty_is_vector(t) {
        var es: i32[>..<] = [];
        let one = c_int(ty_elem(t), -1);
        for k in ty_count(t) { es.push(one); }
        return c_aggregate(t, es);
    }
    return c_int(t, -1);
}
