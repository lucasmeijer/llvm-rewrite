// VPlan-to-VPlan transforms of llvm/lib/Transforms/Vectorize/VPlanTransforms.cpp used while building plans:
// simplifyRecipes (tryToFoldLiveIns, simplifyLogicalRecipe, simplifyRecipe), removeDeadRecipes, optimize() and its
// passes (removeRedundantInductionCasts, reassociateHeaderMask, simplifyBlends, legalizeAndOptimizeInductions with
// createScalarIVSteps, narrowToSingleScalarRecipes, removeRedundantExpandSCEVRecipes, removeBranchOnConst,
// simplifyReverses, createAndOptimizeReplicateRegions, mergeBlocksIntoPredecessors, licm),
// optimizeInductionLiveOutUsers (tryToComputeEndValueForInduction, optimizeLatchExitInductionUser),
// dropPoisonGeneratingRecipes, and the plan-building steps that are no-ops without reductions, recurrences,
// interleave groups, predication or tail folding (each checks that and fails loudly otherwise).
import std;
import ir;
import irutil;
import instinfo;
import gen_iids;
import pm;
import datalayout;
import apint;
import instsimplify;
import scev;
import scev_create;
import scev_expander;
import pse;
import iv_descriptors;
import lv_legality;
import vplan;
import vplan_utils;
import vplan_props;
import vplan_predicate;
import lv_minbw;
import memloc;
import tbaa;
import vplan_cost;
import lv_cost;
import tti_vec;
import scev_range;
import constrange;
import lv_plan;
import loopsimplify;
import remarks;
import vplan_exec_transforms;

// ---------------------------------------------------------------------------------------------
// simplifyRecipes

// getOpcodeOrIntrinsicID: (is intrinsic, opcode or IID), or (false, -1)
fn vpt_opcode_or_iid(r: i32) -> bool, i32 {
    let id = vp_intrinsic_id(r);
    if id != 0 { return true, id; }
    let k = vpr[r].kind;
    if k == VPR_INSTRUCTION || k == VPR_WIDEN || k == VPR_WIDEN_CAST || k == VPR_REPLICATE { return false, vpr[r].opcode; }
    if k == VPR_WIDEN_GEP { return false, OP_GEP as i32; }
    if k == VPR_WIDEN_PHI { return false, OP_PHI as i32; }
    if k == VPR_VECTOR_POINTER || k == VPR_PRED_INST_PHI || k == VPR_SCALAR_IV_STEPS { return false, 2000 + (k as i32); }
    return false, -1;
}

// tryToFoldLiveIns: the live-in VPValue or -1
fn vpt_try_to_fold_live_ins(r: i32) -> i32 {
    let is_iid, oc = vpt_opcode_or_iid(r);
    if oc < 0 { return -1; }
    var ops: i32[>..<] = [];
    for k in vp_nops(r) {
        var c = vp_op(r, k);
        let d = vp_def(c);
        if d >= 0 && vp_is_vpi(d, VPI_BROADCAST) { c = vp_op(d, 0); }
        let ck = vpv[c].kind;
        if ck != VVK_IR && ck != VVK_SYMBOLIC && ck != VVK_REGION { return -1; }
        let v = vpv[c].uv;
        if v < 0 { return -1; }
        ops.push(v);
    }
    var res: i32 = -1;
    let o = oc as i64;
    if is_iid {
        // VPInstructions store the called intrinsic as the last operand
        if vpr[r].kind == VPR_INSTRUCTION { ops.pop(); }
        let fmf = if vpr[r].f.ot == VOT_FMF || vpr[r].f.ot == VOT_FCMP { vpr[r].f.fmf } else { 0 };
        let q = sxf_begin();
        let mark = is_ops.len;
        for x in ops { is_ops.push(x); }
        res = simplify_intrinsic_args(oc, vpv[vpr[r].def].ty, mark, ops.len, fmf, q, -1, EB_IGNORE, RM_NEAREST);
        is_ops.resize(mark);
        sxf_end();
        if res >= 0 { return vp_live_in(res); }
        return -1;
    }
    if o >= OP_ADD && o <= OP_XOR { res = sxf_binop(o, ops[0], ops[1]); }
    else if is_cast_op(o) && oc < 1000 { res = sxf_cast(o, ops[0], vpv[vpr[r].def].ty); }
    else if oc == VPI_NOT { res = sxf_binop(OP_XOR, ops[0], c_all_ones_lv(vals[ops[0]].ty as i32)); }
    else if o == OP_SELECT { res = sxf_select(ops[0], ops[1], ops[2]); }
    else if o == OP_ICMP || o == OP_FCMP { res = sxf_cmp(vpr[r].f.pred as i64, ops[0], ops[1]); }
    else if o == OP_GEP || oc == VPI_PTR_ADD || oc == VPI_WIDE_PTR_ADD {
        let srcty = if o == OP_GEP { insts[inst_of(vp_underlying_instr(r))].ty2 } else { T_I8 };
        let q = sxf_begin();
        let mark = is_ops.len;
        for x in ops { is_ops.push(x); }
        res = simplify_gep(srcty, ops[0], mark + 1, ops.len - 1, vpr[r].f.gep, q, RECURSION_LIMIT);
        is_ops.resize(mark);
        sxf_end();
    }
    else if o == OP_EXTRACTELEMENT { res = ops[0]; }
    if res >= 0 { return vp_live_in(res); }
    return -1;
}
fn c_all_ones_lv(t: i32) -> i32 { c_int(t, -1) }

fn vpt_replace_all(r: i32, v: i32) { vp_rauw(vpr[r].def, v); }
// VPBuilder::createWidenCast at the builder's insert point
fn vpt_widen_cast(o: i64, v: i32, ty: i32) -> i32 {
    let r = vp_new_single_def(VPR_WIDEN_CAST, [v], ty, -1, -1);
    vpr[r].opcode = o as i32;
    vpr[r].f = vp_default_flags(o as i32, ty);
    return vpb_insert(r);
}

// simplifyRecipe(Def)
fn vpt_simplify_recipe(r: i32) {
    let fv = vpt_try_to_fold_live_ins(r);
    if fv >= 0 { vpt_replace_all(r, fv); return; }
    let k = vpr[r].kind;
    let def = vpr[r].def;
    // fold PredPHI LiveIn -> LiveIn
    if k == VPR_PRED_INST_PHI && vp_is_ir_value(vp_op(r, 0)) { vpt_replace_all(r, vp_op(r, 0)); }
    // drop the header mask of a predicated store whose stored value and address are uniform across VF and UF
    if k == VPR_REPLICATE && vpr[r].predicated && vpr[r].opcode == OP_STORE as i32 {
        var uni = true;
        for j in vp_nops(r) - 1 { if !vp_is_uniform_across_vfs_and_ufs(vp_op(r, j)) { uni = false; } }
        if uni && vp_is_header_mask(vp_op(r, vp_nops(r) - 1)) {
            var ops: i32[>..<] = [];
            for j in vp_nops(r) - 1 { ops.push(vp_op(r, j)); }
            let ui = vp_underlying_instr(r);
            let nr = vp_new_single_def(VPR_REPLICATE, ops, vals[ui].ty as i32, ui, vpr[r].dl);
            vpr[nr].single_scalar = vpr[r].single_scalar;
            vpr[nr].opcode = vpr[r].opcode;
            vpr[nr].f = vpr[r].f;
            vp_md_copy(nr, r);
            vp_insert_before(nr, r);
            vp_rauw(vpr[r].def, vpr[nr].def);
            vp_erase_recipe(r);
            return;
        }
    }
    let can_create = k != VPR_INSTRUCTION || vpv[def].uv < 0;
    let opc = vpm_opcode(r, true);
    // trunc (zext/sext A)
    if opc == OP_TRUNC as i32 && vpm_arity_ok(r, 1) {
        let s = vp_def(vp_op(r, 0));
        let so = vpm_opcode(s, true);
        if (so == OP_ZEXT as i32 || so == OP_SEXT as i32) && vpm_arity_ok(s, 1) {
            let a = vp_op(s, 0);
            let tty = vpv[def].ty;
            let aty = vp_scalar_type(a);
            if tty == aty {
                vpt_replace_all(r, a);
            } else if k == VPR_WIDEN_CAST {
                let ab = ty_bits(ty_scalar(aty));
                let tb = ty_bits(ty_scalar(tty));
                vpb_set_before(r);
                if ab < tb {
                    let eo = if so == OP_SEXT as i32 { OP_SEXT } else { OP_ZEXT };
                    let ext = vpt_widen_cast(eo, a, tty);
                    let ue = vpv[vp_op(r, 0)].uv;
                    if ue >= 0 && vpv[vp_op(r, 0)].kind != VVK_IR { vpv[vpr[ext].def].uv = ue; }
                    vpt_replace_all(r, vpr[ext].def);
                } else if ab > tb {
                    let tr = vpt_widen_cast(OP_TRUNC, a, tty);
                    vpt_replace_all(r, vpr[tr].def);
                }
            } else {
                return;
            }
        }
    }
    // simplifyLogicalRecipe
    if vpt_simplify_logical_recipe(r, can_create) { return; }
    if opc == OP_ADD as i32 && vpm_arity_ok(r, 2) {
        if vpm_zero_int(vp_op(r, 1)) { vpt_replace_all(r, vp_op(r, 0)); return; }
        if vpm_zero_int(vp_op(r, 0)) { vpt_replace_all(r, vp_op(r, 1)); return; }
    }
    if opc == OP_MUL as i32 && vpm_arity_ok(r, 2) {
        if vpm_one(vp_op(r, 1)) { vpt_replace_all(r, vp_op(r, 0)); return; }
        if vpm_one(vp_op(r, 0)) { vpt_replace_all(r, vp_op(r, 1)); return; }
        if vpm_zero_int(vp_op(r, 1)) || vpm_zero_int(vp_op(r, 0)) { vpt_replace_all(r, vp_const_int(vpv[def].ty, 0)); return; }
        if can_create && (vpm_all_ones(vp_op(r, 0)) || vpm_all_ones(vp_op(r, 1))) {
            let a = if vpm_all_ones(vp_op(r, 1)) { vp_op(r, 0) } else { vp_op(r, 1) };
            let nsw = vpr[r].f.ot == VOT_OVERFLOWING && vpr[r].f.nsw;
            vpb_set_before(r);
            let sub = vpb_sub(vp_const_int(vp_scalar_type(a), 0), a, vpr[r].dl, "", false, nsw);
            vpt_replace_all(r, vpr[sub].def);
            return;
        }
    }
    if can_create && opc == OP_ADD as i32 && vpm_arity_ok(r, 2) {
        // m_c_Add(m_VPValue(X), m_Sub(m_ZeroInt(), m_VPValue(Y))): the sub as operand 1 first, then as operand 0
        let order: i64[2] = [1, 0];
        for j in order {
            let ok, a, b = vpm_binary(vp_op(r, j), OP_SUB);
            if ok && vpm_zero_int(a) {
                let x = vp_op(r, 1 - j);
                let subr = vp_def(vp_op(r, j));
                let nsw = vpr[r].f.ot == VOT_OVERFLOWING && vpr[r].f.nsw && vpr[subr].f.ot == VOT_OVERFLOWING && vpr[subr].f.nsw;
                vpb_set_before(r);
                let sub = vpb_sub(x, b, vpr[r].dl, "", false, nsw);
                vpt_replace_all(r, vpr[sub].def);
                return;
            }
        }
    }
    if can_create && opc == OP_MUL as i32 && vpm_arity_ok(r, 2) {
        for j in 2 {
            let c = vp_op(r, j);
            if vp_is_constant_int(c) && ap_is_pow2(ci_ap(vp_ir(c))) {
                let a = vp_op(r, 1 - j);
                let ap = ci_ap(vp_ir(c));
                let bw = ap.w as i64;
                let sh = ap_log2(ap);
                let nuw = vpr[r].f.ot == VOT_OVERFLOWING && vpr[r].f.nuw;
                let nsw = vpr[r].f.ot == VOT_OVERFLOWING && vpr[r].f.nsw && sh != bw - 1;
                vpb_set_before(r);
                let shl = vpb_nary(OP_SHL as i32, [a, vp_const_int(ty_int(bw), sh as u64)], vpf_wrap(nuw, nsw), vpr[r].dl, "", -1);
                vpt_replace_all(r, vpr[shl].def);
                return;
            }
        }
    }
    if can_create && opc == OP_UDIV as i32 && vpm_arity_ok(r, 2) {
        let c = vp_op(r, 1);
        if vp_is_constant_int(c) && ap_is_pow2(ci_ap(vp_ir(c))) {
            let ap = ci_ap(vp_ir(c));
            vpb_set_before(r);
            let ls = vpb_nary(OP_LSHR as i32, [vp_op(r, 0), vp_const_int(ty_int(ap.w as i64), ap_log2(ap) as u64)], vpr[r].f, vpr[r].dl, "", -1);
            vpt_replace_all(r, vpr[ls].def);
            return;
        }
    }
    let not_a = vpm_not(def);
    if not_a >= 0 {
        let a = not_a;
        let ad = vp_def(a);
        let aa = vpm_not(a);
        if aa >= 0 { vpt_replace_all(r, aa); return; }
        let ao = vpm_opcode(ad, true);
        if (ao == OP_ICMP as i32 || ao == OP_FCMP as i32) && vpm_arity_ok(ad, 2) {
            var all = true;
            for j in vp_num_users(a) {
                let u = vp_user(a, j);
                let uv = vpr[u].def;
                if uv < 0 { all = false; break; }
                let is_not = vpm_not(uv) == a;
                let oks, sc, st, sf = vpm_select(uv);
                if !(is_not || (oks && sc == a)) { all = false; break; }
            }
            if all {
                let p = vpr[ad].f.pred as i64;
                let ip = if ao == OP_FCMP as i32 { 15 - p } else { pred_inverse_vpt(p) };
                vpr[ad].f.pred = ip as u8;
                var users: i32[>..<] = [];
                vp_users(a, users);
                for u in users {
                    let uv = vpr[u].def;
                    let oks, sc, st, sf = vpm_select(uv);
                    if oks && sc == a { vp_set_operand(u, 1, sf); vp_set_operand(u, 2, st); }
                    else { vp_rauw(uv, a); }
                }
                if vpr[ad].dl < 0 && vpr[r].dl >= 0 { vpr[ad].dl = vpr[r].dl; }
            }
        }
    }
    // any-of (fcmp uno %A, %A), (fcmp uno %B, %B), ... -> any-of (fcmp uno %A, %B), ...
    if opc == VPI_ANY_OF {
        var nops: i32[>..<] = [];
        var unpaired: i32 = -1;
        vpb_set_before(r);
        for k in vp_nops(r) {
            let o = vp_op(r, k);
            let od = vp_def(o);
            let is_uno = od >= 0 && vpm_opcode(od, true) == OP_FCMP as i32 && vpm_arity_ok(od, 2) && vpr[od].f.pred == 8 &&
                         vp_op(od, 0) == vp_op(od, 1);
            if vp_num_users(o) > 1 || !is_uno { nops.push(o); }
            else if unpaired < 0 { unpaired = od; }
            else {
                nops.push(vp_val(vpb_nary(OP_FCMP as i32, [vp_op(unpaired, 0), vp_op(od, 0)], vpf_fcmp(8, 0), -1, "", -1)));
                unpaired = -1;
            }
        }
        if unpaired >= 0 { nops.push(vpr[unpaired].def); }
        if nops.len < vp_nops(r) {
            let na = vpb_nary(VPI_ANY_OF, nops, vpf_none(), -1, "", -1);
            vpt_replace_all(r, vpr[na].def);
            return;
        }
    }
    if k == VPR_DERIVED_IV {
        if ((vpm_zero_int(vp_op(r, 0)) && vpm_one(vp_op(r, 2))) || (vpm_zero_int(vp_op(r, 0)) && vpm_zero_int(vp_op(r, 1)))) &&
           vp_scalar_type(vp_op(r, 1)) == vpv[def].ty {
            vpt_replace_all(r, vp_op(r, 1));
            return;
        }
    }
    if opc == VPI_WIDE_IV_STEP && vpm_arity_ok(r, 2) && vpm_one(vp_op(r, 1)) {
        var x = vp_op(r, 0);
        let wty = vpv[def].ty;
        if vp_scalar_type(x) != wty { vpb_set_before(r); let wc = vpt_widen_cast(OP_TRUNC, x, wty); x = vpr[wc].def; }
        vpt_replace_all(r, x);
        return;
    }
    if opc == VPI_MASKED_COND && !vp_is_masked(r) { vpt_replace_all(r, vp_op(r, 0)); return; }
    if opc == VPI_EXTRACT_LAST_LANE && vpm_arity_ok(r, 1) {
        let a = vp_op(r, 0);
        let ad = vp_def(a);
        if vp_is_vpi(ad, VPI_BUILD_VECTOR) { vpt_replace_all(r, vp_op(ad, vp_nops(ad) - 1)); return; }
        if vp_is_vpi(ad, VPI_BROADCAST) { vpt_replace_all(r, vp_op(ad, 0)); return; }
        if ad >= 0 && (vpr[ad].kind == VPR_INSTRUCTION || vpr[ad].kind == VPR_REPLICATE) && vp_is_single_scalar(a) { vpt_replace_all(r, a); return; }
        if vp_has_scalar_vf_only() { vpt_replace_all(r, a); return; }
    }
    if opc == VPI_EXTRACT_PENULTIMATE_ELEMENT && vpm_arity_ok(r, 1) && vp_is_vpi(vp_def(vp_op(r, 0)), VPI_BUILD_VECTOR) {
        let bv = vp_def(vp_op(r, 0));
        vpt_replace_all(r, vp_op(bv, vp_nops(bv) - 2));
        return;
    }
    if opc == OP_EXTRACTELEMENT as i32 && vpm_arity_ok(r, 2) && vp_is_vpi(vp_def(vp_op(r, 0)), VPI_BUILD_VECTOR) {
        let ok, idx = vpm_constant_int(vp_op(r, 1));
        if ok {
            vpt_replace_all(r, vp_op(vp_def(vp_op(r, 0)), idx as i64));
            return;
        }
    }
    if opc == VPI_BUILD_VECTOR {
        var eq = true;
        for j in vp_nops(r) { if vp_op(r, j) != vp_op(r, 0) { eq = false; } }
        if eq {
            vpb_set_before(r);
            let b = vpb_nary0(VPI_BROADCAST, [vp_op(r, 0)]);
            vpt_replace_all(r, vpr[b].def);
            return;
        }
        let x0 = vp_op(r, 0);
        vp_replace_uses_with_if(def, x0) { u, i => vp_uses_first_lane_only(u, def) };
    }
    if opc == OP_SELECT as i32 && vpm_arity_ok(r, 3) && vp_is_vpi(vp_def(vp_op(r, 0)), VPI_BROADCAST) {
        vp_set_operand(r, 0, vp_op(vp_def(vp_op(r, 0)), 0));
        return;
    }
    if opc == VPI_BROADCAST && vpm_arity_ok(r, 1) {
        let x = vp_op(r, 0);
        vp_replace_uses_with_if(def, x) { u, i => vp_uses_scalars(u, def) };
        return;
    }
    if vp_is_vp_phi(r) || k == VPR_WIDEN_PHI || vp_is_header_phi_kind(k) {
        if vp_nops(r) == 1 { vpt_replace_all(r, vp_op(r, 0)); return; }
        if k == VPR_FIRST_ORDER_RECURRENCE_PHI {
            var all_eq = true;
            for j in 1..vp_nops(r) { if vp_op(r, j) != vp_op(r, 0) { all_eq = false; } }
            if all_eq { vpt_replace_all(r, vp_op(r, 0)); }
        }
        return;
    }
    if opc == VPI_COMPUTE_REDUCTION_RESULT && vp_nops(r) == 1 && vp_is_ir_value(vp_op(r, 0)) { vpt_replace_all(r, vp_op(r, 0)); return; }
    if !vp_is_unrolled() { return; }
    if opc == VPI_EXTRACT_LANE && vpm_arity_ok(r, 2) {
        let lane = vp_op(r, 0);
        let a = vp_op(r, 1);
        if vp_is_single_scalar(a) { vpt_replace_all(r, a); return; }
        let ad = vp_def(a);
        if vpm_zero_int(lane) && ad >= 0 && vp_is_canonical_widen_iv(ad) {
            vpt_replace_all(r, vpb[vp_vector_loop_region()].can_iv);
            return;
        }
        vpb_set_before(r);
        let ee = vpb_nary(OP_EXTRACTELEMENT as i32, [a, lane], vp_default_flags(OP_EXTRACTELEMENT as i32, -1), vpr[r].dl, "", -1);
        vpt_replace_all(r, vpr[ee].def);
        return;
    }
    // phi(0, IVInc) + Y fold
    if opc == OP_ADD as i32 && vpm_arity_ok(r, 2) {
        let ok, x, step = vpm_binary(vp_op(r, 0), OP_ADD);
        let y = vp_op(r, 1);
        if ok && vp_is_ir_value(y) {
            let xd = vp_def(x);
            if vp_is_vp_phi(xd) && vp_nops(xd) == 2 && vpm_zero_int(vp_op(xd, 0)) && vp_op(xd, 1) == vp_op(r, 0) {
                let ivinc = vp_op(r, 0);
                if vp_num_users(ivinc) == 2 {
                    // findUserOf(Phi, m_Add(m_Specific(Phi), m_Specific(Y)))
                    var inc: i32 = -1;
                    for j in vp_num_users(x) {
                        let u = vp_user(x, j);
                        if vpr[u].def < 0 { continue; }
                        let oku, ua, ub = vpm_binary(vpr[u].def, OP_ADD);
                        if oku && ua == x && ub == y { inc = u; break; }
                    }
                    if vp_num_users(x) == 1 || (vp_num_users(x) == 2 && inc >= 0) {
                        vpt_replace_all(r, ivinc);
                        if inc >= 0 { vp_rauw(vpr[inc].def, x); }
                        vp_set_operand(xd, 0, y);
                        return;
                    }
                }
            }
        }
    }
    if k == VPR_VECTOR_POINTER {
        if vp_nops(r) < 3 || vpm_zero_int(vp_op(r, 2)) { vpt_replace_all(r, vp_op(r, 0)); return; }
    }
    if k == VPR_SCALAR_IV_STEPS {
        if vp_nops(r) < 4 && vp_only_first_lane_used(def) { vpt_replace_all(r, vp_op(r, 0)); return; }
    }
    if opc == VPI_REDUCTION_START_VECTOR && vpm_arity_ok(r, 3) {
        let sv = vp_op(r, 0);
        var users: i32[>..<] = [];
        for j in vp_num_users(def) { users.push(vp_user(def, j)); }
        for u in users {
            if vpr[u].kind != VPR_REDUCTION_PHI || vpr[u].rdx_style == VRS_UNORDERED { continue; }
            for k in vp_nops(u) { if vp_op(u, k) == def { vp_set_operand(u, k, sv); } }
        }
        return;
    }
    if xv_len(vph.ufs) == 1 && xv_get(vph.ufs, 0) == 1 && opc == VPI_EXTRACT_LAST_PART && vpm_arity_ok(r, 1) {
        vpt_replace_all(r, vp_op(r, 0));
        return;
    }
}

// matchers for simplifyLogicalRecipe
fn vpm_i1(v: i32, x: u64) -> bool {
    let c = vpm_through_broadcast(v);
    return vp_is_constant_int(c) && ty_bits(vp_scalar_type(c)) == 1 && cint_lo(vp_ir(c)) == x;
}
fn vpm_true(v: i32) -> bool { vpm_i1(v, 1) }
fn vpm_false(v: i32) -> bool { vpm_i1(v, 0) }
// m_Select(A, B, C) (AllRecipe_match): (ok, A, B, C)
fn vpm_select(v: i32) -> bool, i32, i32, i32 {
    let r = vp_def(v);
    if vpm_opcode(r, true) != OP_SELECT as i32 || !vpm_arity_ok(r, 3) { return false, -1, -1, -1; }
    return true, vp_op(r, 0), vp_op(r, 1), vp_op(r, 2);
}
// m_LogicalAnd(A, B): logical-and(A, B) or select(A, B, false)
fn vpm_logical_and(v: i32) -> bool, i32, i32 {
    let r = vp_def(v);
    if vpm_vpi_r(r, VPI_LOGICAL_AND, 2) { return true, vp_op(r, 0), vp_op(r, 1); }
    let ok, a, b, c = vpm_select(v);
    if ok && vpm_false(c) { return true, a, b; }
    return false, -1, -1;
}
// m_Not(X): not(X) or xor with all-ones (commutative): X or -1
fn vpm_not(v: i32) -> i32 {
    let r = vp_def(v);
    if vpm_vpi_r(r, VPI_NOT, 1) { return vp_op(r, 0); }
    if vpm_opcode(r, false) == OP_XOR as i32 && vpm_arity_ok(r, 2) {
        if vpm_all_ones(vp_op(r, 0)) { return vp_op(r, 1); }
        if vpm_all_ones(vp_op(r, 1)) { return vp_op(r, 0); }
    }
    return -1;
}
// m_c_Binary<Opc> (AllRecipe_commutative_match, no casts): (ok, A, B)
fn vpm_c_binop(v: i32, o: i64) -> bool, i32, i32 {
    let r = vp_def(v);
    if vpm_opcode(r, false) != o as i32 || !vpm_arity_ok(r, 2) { return false, -1, -1; }
    return true, vp_op(r, 0), vp_op(r, 1);
}

// simplifyLogicalRecipe(Def, Builder, CanCreateNewRecipe)
fn vpt_simplify_logical_recipe(r: i32, can_create: bool) -> bool {
    let def = vpr[r].def;
    let ty = vpv[def].ty;
    // (X && Y) | (X && !Y) -> X
    let oko, o0, o1 = vpm_c_binop(def, OP_OR);
    if oko {
        for j in 2 {
            let p = if j == 0 { o0 } else { o1 };
            let q = if j == 0 { o1 } else { o0 };
            let ok1, x, y = vpm_logical_and(p);
            let ok2, x2, ny = vpm_logical_and(q);
            if ok1 && ok2 && x2 == x && vpm_not(ny) == y && y >= 0 { vp_rauw(def, x); vp_erase_recipe(r); return true; }
        }
        // x | AllOnes -> AllOnes; x | 0 -> x; x | !x -> AllOnes
        if vpm_all_ones(o1) || vpm_all_ones(o0) { vp_rauw(def, vp_live_in(c_all_ones_lv(ty))); return true; }
        if vpm_zero_int(o1) { vp_rauw(def, o0); return true; }
        if vpm_zero_int(o0) { vp_rauw(def, o1); return true; }
        if vpm_not(o1) == o0 || vpm_not(o0) == o1 { vp_rauw(def, vp_live_in(c_all_ones_lv(ty))); return true; }
    }
    let oka, a0, a1 = vpm_c_binop(def, OP_AND);
    if oka {
        if vpm_zero_int(a1) || vpm_zero_int(a0) { vp_rauw(def, vp_const_int(ty, 0)); return true; }
        if vpm_all_ones(a1) { vp_rauw(def, a0); return true; }
        if vpm_all_ones(a0) { vp_rauw(def, a1); return true; }
    }
    // m_c_LogicalAnd(X, false / true)
    let r0 = vp_def(def);
    var cla_ok = false;
    var cx: i32 = -1;
    var cy: i32 = -1;
    if vpm_vpi_r(r0, VPI_LOGICAL_AND, 2) { cla_ok = true; cx = vp_op(r0, 0); cy = vp_op(r0, 1); }
    if cla_ok {
        if vpm_false(cy) || vpm_false(cx) { vp_rauw(def, vp_false()); return true; }
        if vpm_true(cy) { vp_rauw(def, cx); return true; }
        if vpm_true(cx) { vp_rauw(def, cy); return true; }
    } else {
        // m_c_Select(X, false, false) / m_c_Select(X, true, false): select(X, Y, false) with X, Y commuted
        let oks, sc, st, sf = vpm_select(def);
        if oks && vpm_false(sf) {
            if vpm_false(st) || vpm_false(sc) { vp_rauw(def, vp_false()); return true; }
            if vpm_true(st) { vp_rauw(def, sc); return true; }
            if vpm_true(sc) { vp_rauw(def, st); return true; }
        }
    }
    // (x && y) | (x && z) -> x && (y | z), when one of the or's operands has a single user
    if can_create && oko && (!vp_has_more_than_one_unique_user(vp_op(r, 0)) || !vp_has_more_than_one_unique_user(vp_op(r, 1))) {
        // m_c_BinaryOr: the operands in order, then commuted
        for sw in 2 {
            let p = if sw == 0 { o0 } else { o1 };
            let q = if sw == 0 { o1 } else { o0 };
            let ok1, x, y = vpm_logical_and(p);
            if !ok1 { continue; }
            let ok2, x2, z = vpm_logical_and(q);
            if !ok2 || x2 != x { continue; }
            vpb_set_before(r);
            let orv = vp_val(vpb_or(y, z));
            let nv = vp_val(vpb_logical_and(x, orv, -1));
            vp_rauw(def, nv);
            return true;
        }
    }
    let okl, lx, ly = vpm_logical_and(def);
    if okl {
        let ok2, ix, iy = vpm_logical_and(ly);
        if ok2 && ix == lx { vp_rauw(def, ly); return true; }
        if ok2 && iy == lx { vp_unported("simplifying x && (y && x)"); }
        if vpm_not(ly) == lx && lx >= 0 { vp_rauw(def, vp_false()); return true; }
    }
    let oks, c, t, f = vpm_select(def);
    if oks {
        if t == f { vp_rauw(def, t); return true; }
        if can_create && vpm_false(t) && vpm_true(f) {
            vpb_set_before(r);
            vp_rauw(def, vp_val(vpb_not(c, -1, "")));
            return true;
        }
        let nc = vpm_not(c);
        if nc >= 0 {
            vp_set_operand(r, 0, nc);
            vp_set_operand(r, 1, f);
            vp_set_operand(r, 2, t);
            return true;
        }
        if can_create && vp_has_one_use(t) {
            let okb, b0, b1 = vpm_c_binop(t, OP_OR);
            // m_c_BinaryOr(m_VPValue(Y), m_VPValue(Z)) binds Y to operand 0 (no backtracking into the swapped form)
            if okb && b0 == f && ty_bits(vp_scalar_type(f)) == 1 && ty_is_int(vp_scalar_type(f)) {
                vpb_set_before(r);
                let la = vp_val(vpb_logical_and(c, b1, -1));
                vp_rauw(def, vp_val(vpb_or(f, la)));
                return true;
            }
        }
    }
    return false;
}

fn vpt_simplify_recipes() {
    var rpo: i32[>..<] = [];
    vp_rpo(vph.entry, true, rpo);
    for b in rpo {
        if !vp_is_basic(b) { continue; }
        var rs: i32[>..<] = [];
        vp_block_recipes(b, rs);
        for r in rs {
            if vpr[r].dead || vpr[r].parent != b { continue; }
            if vpr[r].def >= 0 { vpt_simplify_recipe(r); }
        }
    }
}

// removeDeadRecipes
fn vpt_remove_dead_recipes() {
    var rpo: i32[>..<] = [];
    vp_rpo(vph.entry, true, rpo);
    var k = rpo.len - 1;
    while k >= 0 {
        let b = rpo[k];
        k--;
        if !vp_is_basic(b) { continue; }
        var r = vpb[b].last;
        while r >= 0 {
            let prev = vpr[r].prev;
            if vp_is_dead_recipe(r) { vp_erase_recipe(r); r = prev; continue; }
            if vp_is_vp_phi(r) && vp_nops(r) == 2 {
                let start = vp_op(r, 0);
                let inc = vp_op(r, 1);
                let pu = vp_single_user(vpr[r].def);
                if pu >= 0 && pu == vp_def(inc) && vp_num_users(inc) == 1 {
                    vp_rauw(vpr[r].def, start);
                    // the phi and its increment; `prev` may be the increment
                    let incr = vp_def(inc);
                    var np = prev;
                    if np == incr { np = vpr[incr].prev; }
                    if np == r { np = vpr[r].prev; }
                    vp_erase_recipe(r);
                    vp_erase_recipe(incr);
                    r = np;
                    continue;
                }
            }
            r = prev;
        }
    }
}

// ---------------------------------------------------------------------------------------------
// optimize()

fn vp_header_bb() -> i32 { vpb[vp_vector_loop_region()].entry }

// removeRedundantInductionCasts
fn vpt_remove_redundant_induction_casts() {
    var phis: i32[>..<] = [];
    vp_block_phis(vp_header_bb(), phis);
    for p in phis {
        if vpr[p].kind != VPR_WIDEN_INT_OR_FP_INDUCTION || vpr[p].ir_inst >= 0 { continue; }
        let d = vpr[p].ind;
        var find = vpr[p].def;
        var k = (ind_descs[d].casts_n as i64) - 1;
        while k >= 0 {
            let cast = ind_cast(d, k);
            k--;
            var found: i32 = -1;
            for j in vp_num_users(find) {
                let u = vp_user(find, j);
                if vpr[u].def >= 0 && vpv[vpr[u].def].uv == cast { found = vpr[u].def; break; }
            }
            if found < 0 { break; }
            find = found;
        }
        if find != vpr[p].def { vp_rauw(find, vpr[p].def); }
    }
}

// VPBuilder::createDerivedIV + createScalarIVSteps
fn vp_new_derived_iv(kind: i32, fp_binop: i32, start: i32, iv: i32, step: i32) -> i32 {
    let r = vp_new_single_def(VPR_DERIVED_IV, [start, iv, step], vp_scalar_type(start), -1, -1);
    vpr[r].ind_kind = kind as u8;
    vpr[r].fp_binop = fp_binop;
    return r;
}
fn vp_create_scalar_iv_steps(kind: i32, ind_opcode: i64, fp_binop: i32, trunc: i32, start: i32, step0: i32, dl: i32) -> i32 {
    let region = vp_vector_loop_region();
    let header = vpb[region].entry;
    let can_iv = vpb[region].can_iv;
    let dr = vp_new_derived_iv(kind, fp_binop, start, can_iv, step0);
    var base = vpb_insert(dr);
    var rty = vpv[vpr[base].def].ty;
    if trunc >= 0 {
        let tt = vals[trunc].ty as i32;
        base = vpb_scalar_cast(OP_TRUNC, vpr[base].def, tt, dl, vpf_none());
        rty = tt;
    }
    var step = step0;
    if rty != vp_scalar_type(step) {
        let ph = vp_single_hierarchical_pred(header);
        let sbb = vpbld_bb;
        let sip = vpbld_ip;
        vpb_set_at_end(ph);
        step = vp_val(vpb_scalar_cast(OP_TRUNC, step, rty, dl, vpf_none()));
        vpbld_bb = sbb;
        vpbld_ip = sip;
    }
    let fmf: u8 = if fp_binop >= 0 { insts[inst_of(fp_binop)].fmf } else { 0 };
    let s = vp_new_single_def(VPR_SCALAR_IV_STEPS, [vpr[base].def, step, vph.vf], vp_scalar_type(vpr[base].def), -1, dl);
    vpr[s].ind_opcode = ind_opcode;
    vpr[s].f = vpf_fmf(fmf);
    return vpb_insert(s);
}

// legalizeAndOptimizeInductions
fn vpt_legalize_and_optimize_inductions() {
    let header = vp_header_bb();
    let has_only_vector_vfs = !vp_has_scalar_vf_only();
    var wide: i32[>..<] = [];
    var phis: i32[>..<] = [];
    vp_block_phis(header, phis);
    for p in phis { if vp_is_widen_induction_kind(vpr[p].kind) { wide.push(p); } }
    for p in wide {
        // collectUsersRecursively
        var users: i32[>..<] = [];
        var seen = hm_new();
        for j in vp_num_users(vpr[p].def) { let u = vp_user(vpr[p].def, j); if ivd_set_add(seen, u) { users.push(u); } }
        var i: i64 = 0;
        while i < users.len {
            let cur = users[i];
            i++;
            for d in vp_num_defined_values(cur) {
                let v = vp_defined_value(cur, d);
                for j in vp_num_users(v) { let u = vp_user(v, j); if ivd_set_add(seen, u) { users.push(u); } }
            }
        }
        var k = users.len - 1;
        while k >= 0 {
            let u = users[k];
            k--;
            if vpr[u].dead { continue; }
            let uk = vpr[u].kind;
            if uk != VPR_REPLICATE && uk != VPR_WIDEN { continue; }
            if vp_num_users(vpr[u].def) == 0 || vpv[vpr[u].def].uv < 0 { continue; }
            if uk == VPR_REPLICATE && (vpr[u].single_scalar || vpr[u].predicated) { continue; }
            if !vp_is_single_scalar(vpr[u].def) && !vp_only_first_lane_used(vpr[u].def) { continue; }
            if vpm_opcode(u, true) == OP_EXTRACTVALUE as i32 { continue; }
            var ops: i32[>..<] = [];
            xv_to(vpr[u].ops, ops);
            let ui = vp_underlying_instr(u);
            let c = vp_create_single_scalar_op(iop(ui) as i32, ops, -1, vpr[u].f, -1, -1, ui);
            vp_insert_after(c, u);
            vp_rauw(vpr[u].def, vpr[c].def);
            vp_erase_recipe(u);
        }
    }
    vpb_set_at(header, vp_first_non_phi(header));
    for p in wide {
        if vpr[p].kind == VPR_WIDEN_POINTER_INDUCTION {
            // only scalar values used: PtrAdd(IndStart, ScalarIVSteps(0, Step)) (scalarizeVPWidenPointerInduction)
            // onlyScalarsGenerated(IsScalable): and only the first lane with a scalable VF
            if !vp_has_scalar_vf_only() && !(vp_only_scalar_values_used(vpr[p].def) && (!lv_sc || vp_only_first_lane_used(vpr[p].def))) { continue; }
            let d = vpr[p].ind;
            let zero = vp_live_in(c_null(sc_ty(ind_descs[d].step)));
            let steps = vp_create_scalar_iv_steps(IK_INT, OP_ADD, -1, -1, zero, vp_op(p, 1), vpr[p].dl);
            let pa = vpb_nary(VPI_PTR_ADD, [vp_op(p, 0), vpr[steps].def], vpf_gep(0), vpr[p].dl, "next.gep", -1);
            vp_rauw(vpr[p].def, vpr[pa].def);
            continue;
        }
        let def = vpr[p].def;
        if has_only_vector_vfs {
            var any = false;
            for j in vp_num_users(def) { if vp_uses_scalars(vp_user(def, j), def) { any = true; } }
            if !any { continue; }
        }
        let d = vpr[p].ind;
        let bop = ind_descs[d].binop;
        let fpb = if bop >= 0 && is_fp_math_operator(bop) { bop } else { -1 };
        let steps = vp_create_scalar_iv_steps(ind_descs[d].kind, ind_opcode(d), fpb, vpr[p].ir_inst, vp_op(p, 0), vp_op(p, 1), vpr[p].dl);
        let sv = vpr[steps].def;
        if !has_only_vector_vfs { vp_rauw(def, sv); }
        else if lv_sc { vp_replace_uses_with_if(def, sv) { u, i => vp_uses_first_lane_only(u, def) }; }
        else { vp_replace_uses_with_if(def, sv) { u, i => vp_uses_scalars(u, def) }; }
    }
}
// VPReplicateRecipe::computeScalarType(I, Operands)
fn vp_replicate_scalar_type(i: i32, ops: const i32[:]) -> i32 {
    let o = iop(i);
    if is_cast_op(o) || o == OP_EXTRACTVALUE || o == OP_LOAD || o == OP_ALLOCA || vals[i].ty as i32 == T_VOID || ops.len == 0 { return vals[i].ty as i32; }
    return vp_compute_scalar_type_for_instruction(o as i32, ops);
}
fn vp_create_single_scalar_op(opc: i32, ops: const i32[:], mask: i32, f: VPF, md_from: i32, dl: i32, uv: i32) -> i32 {
    if vp_opcode_is_cast(opc) {
        let r = vp_new_instruction(opc, ops, f, dl, val_name(uv), vals[uv].ty as i32);
        vpr[r].with_type = true;
        vp_set_underlying(vpr[r].def, uv);
        if md_from >= 0 { vp_md_copy(r, md_from); }
        return r;
    }
    let r = vp_new_single_def(VPR_REPLICATE, ops, vp_replicate_scalar_type(uv, ops), uv, dl);
    if mask >= 0 { vp_add_operand(r, mask); vpr[r].predicated = true; }
    vpr[r].single_scalar = true;
    vpr[r].opcode = iop(uv) as i32;
    vpr[r].f = f;
    if md_from >= 0 { vp_md_copy(r, md_from); }
    return r;
}

// narrowToSingleScalarRecipes
fn vpt_narrow_to_single_scalar_recipes() {
    if vp_has_scalar_vf_only() { return; }
    var bs: i32[>..<] = [];
    vp_all_basic_blocks_deep(bs);
    for b in bs {
        var r = vpb[b].last;
        while r >= 0 {
            let prev = vpr[r].prev;
            let k = vpr[r].kind;
            if k != VPR_WIDEN && k != VPR_WIDEN_GEP && k != VPR_REPLICATE && k != VPR_WIDEN_INTRINSIC { r = prev; continue; }
            if k == VPR_REPLICATE && (vpr[r].single_scalar || vpr[r].predicated) { r = prev; continue; }
            if k == VPR_REPLICATE && vpr[r].opcode == OP_STORE as i32 && vp_is_single_scalar(vp_op(r, 1)) {
                // a single-scalar store of the last lane (of the last part when the address is uniform across UFs)
                var ops: i32[>..<] = [];
                xv_to(vpr[r].ops, ops);
                let ui = vp_underlying_instr(r);
                let cl = vp_new_single_def(VPR_REPLICATE, ops, vals[ui].ty as i32, ui, vpr[r].dl);
                vpr[cl].single_scalar = true;
                vpr[cl].opcode = vpr[r].opcode;
                vpr[cl].f = vpr[r].f;
                vp_md_copy(cl, r);
                vp_insert_before(cl, r);
                vpb_set_before(cl);
                var ex = vp_op(cl, 0);
                if vp_is_uniform_across_vfs_and_ufs(vp_op(r, 1)) {
                    let lp = vpb_nary(VPI_EXTRACT_LAST_PART, [ex], vpf_none(), -1, "", -1);
                    ex = vpr[lp].def;
                }
                let ll = vpb_nary(VPI_EXTRACT_LAST_LANE, [ex], vpf_none(), -1, "", -1);
                vp_set_operand(cl, 0, vpr[ll].def);
                vp_erase_recipe(r);
                r = prev;
                continue;
            }
            if k == VPR_WIDEN_INTRINSIC {
                // only llvm.masked.{u,s}{div,rem} with a first-lane-only use are narrowed
                let id = vpr[r].iid;
                if vp_only_first_lane_used(vpr[r].def) && (id == IID_masked_udiv || id == IID_masked_sdiv || id == IID_masked_urem || id == IID_masked_srem) {
                    let opc = if id == IID_masked_udiv { OP_UDIV } else if id == IID_masked_sdiv { OP_SDIV } else if id == IID_masked_urem { OP_UREM } else { OP_SREM };
                    vpb_set_before(r);
                    let one = vp_const_int(vp_scalar_type(vpr[r].def), 1);
                    let sd = vpb_nary(OP_SELECT as i32, [vp_op(r, 2), vp_op(r, 1), one], vpf_none(), -1, "", -1);
                    let cl = vpb_nary(opc as i32, [vp_op(r, 0), vpr[sd].def], vp_default_flags(opc as i32, -1), vpr[r].dl, "", -1);
                    vp_rauw(vpr[r].def, vpr[cl].def);
                    vp_erase_recipe(r);
                }
                r = prev;
                continue;
            }
            if !vp_is_single_scalar(vpr[r].def) { r = prev; continue; }
            let def = vpr[r].def;
            fn intro_bcast(opv: i32, u: i32) -> bool {
                if vpr[u].kind == VPR_INSTRUCTION {
                    let o = vpr[u].opcode;
                    if o == VPI_EXTRACT_LAST_LANE || o == VPI_EXTRACT_LAST_PART || o == VPI_EXTRACT_PENULTIMATE_ELEMENT { return false; }
                }
                return !vp_uses_scalars(u, opv);
            }
            var any_user = false;
            for j in vp_num_users(def) { if intro_bcast(def, vp_user(def, j)) { any_user = true; } }
            var none_ops = true;
            for i in vp_nops(r) {
                let o = vp_op(r, i);
                var other_bcast = false;
                for j in vp_num_users(o) { let u = vp_user(o, j); if u != r && intro_bcast(o, u) { other_bcast = true; } }
                if other_bcast { continue; }
                let li_needs = vp_is_ir_value(o) && !vp_is_constant(o);
                let od = vp_def(o);
                if li_needs || (od >= 0 && vpr[od].kind == VPR_REPLICATE && vpr[od].single_scalar) { none_ops = false; }
            }
            if any_user && none_ops { r = prev; continue; }
            let is_iid, oc = vpt_opcode_or_iid(r);
            var ops: i32[>..<] = [];
            xv_to(vpr[r].ops, ops);
            let c = vp_create_single_scalar_op(oc, ops, -1, vpr[r].f, -1, -1, vpv[def].uv);
            vp_insert_before(c, r);
            vp_rauw(def, vpr[c].def);
            if vp_is_dead_recipe(r) { vp_erase_recipe(r); }
            r = prev;
        }
    }
}

// removeRedundantExpandSCEVRecipes
fn vpt_remove_redundant_expand_scev_recipes() {
    var m = hm_new();
    var rs: i32[>..<] = [];
    vp_block_recipes(vp_entry_basic_block(vph.entry), rs);
    for r in rs {
        if vpr[r].kind != VPR_EXPAND_SCEV { continue; }
        let e = vpr[r].expr;
        let x = hm_get(m, e as u64, -1);
        if x < 0 { hm_put(m, e as u64, vpr[r].def as i64); continue; }
        vp_rauw(vpr[r].def, x as i32);
        if vph.trip_count == vpr[r].def { vph.trip_count = x as i32; }
        vp_erase_recipe(r);
    }
}

// removeBranchOnConst(Plan, OnlyLatches)
fn vpt_remove_branch_on_const(only_latches: bool) -> bool {
    if only_latches { fatal("internal: loop-vectorize: removeBranchOnConst(OnlyLatches) needs the latches (vpt_remove_branch_on_const_only)"); }
    let none_: i32[1] = [0];
    return vpt_remove_branch_on_const_only(false, none_[..0]);
}
// removeBranchOnConst(Plan, OnlyLatches): with `only`, the branches of the blocks in `latches` (VPBlockUtils::isLatch
// with the VPDT of the plan before the changes)
fn vpt_remove_branch_on_const_only(only: bool, latches: const i32[:]) -> bool {
    var all: i32[>..<] = [];
    vp_depth_first(vph.entry, false, all);
    var simplified = false;
    for b in all {
        if !vp_is_basic(b) || vp_block_empty(b) { continue; }
        let t = vpb[b].last;
        if !vpm_vpi_r(t, VPI_BRANCH_ON_COND, 1) { continue; }
        if only {
            var is_latch = false;
            for x in latches { if x == b { is_latch = true; break; } }
            if !is_latch { continue; }
        }
        let c = vp_op(t, 0);
        var removed: i64 = -1;
        if vp_is_constant_int(c) && ty_bits(vp_scalar_type(c)) == 1 {
            removed = if vp_is_const_int_one(c) { 1 } else { 0 };
        } else { continue; }
        let rs = vp_succ(b, removed);
        var phis: i32[>..<] = [];
        vp_block_phis(rs, phis);
        for p in phis { vp_phi_remove_incoming_value_for(p, b); }
        if phis.len > 0 { simplified = true; }
        vpbu_disconnect(b, rs);
        vp_erase_recipe(vpb[b].last);
    }
    var reach: i32[>..<] = [];
    vp_depth_first(vph.entry, false, reach);
    var rset = hm_new();
    for b in reach { hm_put(rset, b as u64, 1); }
    let tmp = vp_new_symbolic(-1);
    for b in all {
        if hm_has(rset, b as u64) { continue; }
        var ss: i32[>..<] = [];
        xv_to(vpb[b].succs, ss);
        for s in ss {
            if vp_is_basic(s) {
                var phis: i32[>..<] = [];
                vp_block_phis(s, phis);
                for p in phis { vp_phi_remove_incoming_value_for(p, b); }
            }
            vpbu_disconnect(b, s);
        }
        var dead: i32[>..<] = [];
        vp_depth_first(b, true, dead);
        vp_only_basic(dead);
        for db in dead {
            var rs: i32[>..<] = [];
            vp_block_recipes(db, rs);
            for r in rs {
                for d in vp_num_defined_values(r) { vp_rauw(vp_defined_value(r, d), tmp); }
                vp_erase_recipe(r);
            }
        }
    }
    return simplified;
}

// mergeBlocksIntoPredecessors
fn vpt_merge_blocks_into_predecessors() -> bool {
    var wl: i32[>..<] = [];
    var bs: i32[>..<] = [];
    vp_all_basic_blocks_deep(bs);
    for b in bs {
        if vpb[b].parent < 0 { continue; }
        let p = vp_single_pred(b);
        if p < 0 || !vp_is_basic(p) || vp_nsuccs(p) != 1 || vp_is_ir_basic(p) { continue; }
        wl.push(b);
    }
    for b in wl {
        let p = vp_single_pred(b);
        var rs: i32[>..<] = [];
        vp_block_recipes(b, rs);
        for r in rs { vp_move_before(r, p, -1); }
        vpbu_disconnect(p, b);
        let pr = vpb[b].parent;
        if pr >= 0 && vpb[pr].exiting == b { vp_region_set_exiting(pr, p); }
        vpbu_transfer_successors(b, p);
        vpb[b].dead = true;
    }
    return wl.len > 0;
}

// isDefinedOutsideLoopRegions
fn vp_is_defined_outside_loop_regions(v: i32) -> bool {
    if vpv[v].kind == VVK_REGION { return false; }
    let r = vp_def(v);
    if r < 0 { return true; }
    if vp_vector_loop_region() < 0 { return false; }
    return vp_enclosing_loop_region(vpr[r].parent) < 0;
}

// licm
fn vpt_licm() {
    let ph = vp_vector_preheader();
    let region = vp_vector_loop_region();
    var bs: i32[>..<] = [];
    vp_depth_first(vpb[region].entry, false, bs);
    vp_only_basic(bs);
    for b in bs {
        var rs: i32[>..<] = [];
        vp_block_recipes(b, rs);
        for r in rs {
            if vpt_cannot_hoist_or_sink(r, false) { continue; }
            var inside = false;
            for k in vp_nops(r) { if !vp_is_defined_outside_loop_regions(vp_op(r, k)) { inside = true; } }
            if inside { continue; }
            vp_move_before(r, ph, -1);
        }
    }
    var rpo: i32[>..<] = [];
    vp_rpo(vpb[region].entry, false, rpo);
    var k = rpo.len - 1;
    while k >= 0 {
        let b = rpo[k];
        k--;
        if !vp_is_basic(b) { continue; }
        var r = vpb[b].last;
        while r >= 0 {
            let prev = vpr[r].prev;
            if vpt_cannot_hoist_or_sink(r, true) { r = prev; continue; }
            if vpr[r].kind == VPR_REPLICATE {
                if !vpr[r].single_scalar { r = prev; continue; }
                if vpr[r].opcode == OP_STORE as i32 && !vp_is_defined_outside_loop_regions(vp_op(r, 1)) { r = prev; continue; }
            }
            if vpr[r].def < 0 { vp_unported("licm sinking a multi-def recipe"); }
            let def = vpr[r].def;
            var sink: i32 = -1;
            var bad = false;
            for j in vp_num_users(def) {
                let u = vp_user(def, j);
                let par = vpr[u].parent;
                if sink >= 0 && sink != par { bad = true; break; }
                sink = par;
                if vp_is_phi_recipe(u) || vp_enclosing_loop_region(par) >= 0 || vp_single_pred(par) != region { bad = true; break; }
            }
            if bad { r = prev; continue; }
            if sink < 0 { sink = vp_single_succ(region); }
            vp_move_before(r, sink, vp_first_non_phi(sink));
            r = prev;
        }
    }
}
// cannotHoistOrSinkRecipe(R, FirstBB, LastBB, Sinking)
fn vpt_cannot_hoist_or_sink(r: i32, sinking: bool) -> bool {
    if vpr[r].kind != VPR_REPLICATE || !vp_may_read_or_write_memory(r) || vp_intrinsic_id(r) == IID_assume {
        return vp_cannot_hoist_or_sink_recipe(r, sinking);
    }
    // !canHoistOrSinkWithNoAliasCheck(getMemoryLocation(R), loop entry, loop exiting, SinkStoreInfo(R) when sinking)
    let region = vp_vector_loop_region();
    return !vpt_can_hoist_or_sink_with_no_alias_check(vpt_memory_location(r), vp_entry_basic_block(region),
                                                      vp_exiting_basic_block(region), if sinking { r } else { -1 });
}
// VPIRMetadata recipes (the ones vputils::getMemoryLocation gives a location for)
fn vpt_is_ir_metadata_recipe(r: i32) -> bool {
    let k = vpr[r].kind;
    return k == VPR_INSTRUCTION || k == VPR_WIDEN || k == VPR_WIDEN_CAST || k == VPR_WIDEN_INTRINSIC || k == VPR_WIDEN_MEM_INTRINSIC ||
           k == VPR_WIDEN_CALL || k == VPR_HISTOGRAM || k == VPR_INTERLEAVE || k == VPR_INTERLEAVE_EVL || k == VPR_REPLICATE ||
           vp_is_widen_memory_kind(k);
}
// vputils::getMemoryLocation(R): only the scoped-noalias tags matter
fn vpt_memory_location(r: i32) -> ML {
    var m = ml_make(-1, 0);
    m.noalias = vp_md_get(r, MDK_NOALIAS);
    m.scope = vp_md_get(r, MDK_ALIAS_SCOPE);
    return m;
}
// canHoistOrSinkWithNoAliasCheck(MemLoc, FirstBB, LastBB, SinkInfo): leader >= 0 is SinkStoreInfo(leader)
fn vpt_can_hoist_or_sink_with_no_alias_check(loc: ML, first: i32, last: i32, leader: i32) -> bool {
    let check_reads = leader >= 0;
    var bs: i32[>..<] = [];
    vp_depth_first(first, true, bs);
    vp_only_basic(bs);
    for b in bs {
        var r = vpb[b].first;
        while r >= 0 {
            let nx = vpr[r].next;
            // SinkStoreInfo::shouldSkip: isNoAliasViaDistance without PSE is "both stores and the same recipe"
            if leader >= 0 && r == leader && vpr[r].kind == VPR_REPLICATE && vpr[r].opcode == OP_STORE as i32 { r = nx; continue; }
            if !vp_may_write_to_memory(r) && !(check_reads && vp_may_read_from_memory(r)) { r = nx; continue; }
            if !vpt_is_ir_metadata_recipe(r) { return false; }
            if sna_alias_may(vpt_memory_location(r), loc) { return false; }
            r = nx;
        }
        if b == last { break; }
    }
    return true;
}


fn vpt_simplify_reverses() {
    var bs: i32[>..<] = [];
    vp_all_basic_blocks_deep(bs);
    // pullOutPermutations: binop(reverse(x), reverse(y)) -> reverse(binop(x, y))
    for b in bs {
        var rs: i32[>..<] = [];
        vp_block_recipes(b, rs);
        for r in rs {
            if vpr[r].dead || vpr[r].def < 0 { continue; }
            let k = vpr[r].kind;
            if k != VPR_INSTRUCTION && k != VPR_WIDEN { continue; }
            let o = vpr[r].opcode;
            if !(vpi_is_ir_opcode(o) && (o == OP_FNEG as i32 || vp_opcode_is_binary(o))) { continue; }
            var any = false;
            var all = true;
            for j in vp_nops(r) {
                let v = vp_op(r, j);
                let isrev = vpm_vpi_r(vp_def(v), VPI_REVERSE, 1);
                if isrev { any = true; }
                if !((isrev && vp_num_users(v) == 1) || vp_is_ir_value(v)) { all = false; }
            }
            if !any || !all { continue; }
            for j in vp_nops(r) {
                let d = vp_def(vp_op(r, j));
                if vpm_vpi_r(d, VPI_REVERSE, 1) { vp_set_operand(r, j, vp_op(d, 0)); }
            }
            let def = vpr[r].def;
            let res = vp_new_instruction(VPI_REVERSE, [def], vpf_none(), -1, "", -1);
            vp_insert_after(res, r);
            let rv = vpr[res].def;
            vp_replace_uses_with_if(def, rv) { u, i => u != res };
        }
    }
    // reverse(reverse(x)) -> x
    for b in bs {
        var r = vpb[b].first;
        while r >= 0 {
            if vpm_vpi_r(r, VPI_REVERSE, 1) {
                let d = vp_def(vp_op(r, 0));
                if vpm_vpi_r(d, VPI_REVERSE, 1) { vp_rauw(vpr[r].def, vp_op(d, 0)); }
            }
            r = vpr[r].next;
        }
    }
}
// VPVectorEndPointerRecipe::materializeOffset(Part)
fn vp_end_pointer_materialize_offset(r: i32, part: i64) {
    vpb_set_before(r);
    let vfv = vp_op(r, 1);
    let ity = ty_int(dl_ptr(types[ty_scalar(vpv[vpr[r].def].ty)].n as i64).idx);
    let st = vpr[r].stride;
    let stride = vp_const_int(ity, st as u64);
    let vf = vpb_scalar_zext_or_trunc(vfv, ity, vp_scalar_type(vfv), -1);
    let vm1 = vpb_sub(vf, vp_const_int(ity, 1), -1, "", true, true);
    let off0 = vpb_nary(OP_MUL as i32, [vpr[vm1].def, stride], vpf_wrap(false, false), -1, "", -1);
    let pxs = vp_const_int(ity, (part * st) as u64);
    let m = vpb_nary(OP_MUL as i32, [pxs, vf], vpf_wrap(false, false), -1, "", -1);
    let off = vpb_add(vpr[off0].def, vpr[m].def, -1, "", false, false);
    vp_add_operand(r, vpr[off].def);
}

// VPlanTransforms::attachAliasMaskToHeaderMask: the header mask's users get HeaderMask & IncomingAliasMask (a
// placeholder in the vector preheader, replaced by materializeAliasMask)
fn vpt_attach_alias_mask_to_header_mask() {
    let region = vp_vector_loop_region();
    let hm = vpb[region].header_mask;
    vpb_set_at_end(vp_vector_preheader());
    let am = vpb_nary(VPI_INCOMING_ALIAS_MASK, [], vpf_none(), -1, "incoming.alias.mask", T_I1);
    let header = vpb[region].entry;
    vpb_set_at(header, vp_first_non_phi(header));
    let a = vpb_nary(OP_AND as i32, [hm, vpr[am].def], vp_default_flags(OP_AND as i32, -1), -1, "", -1);
    vp_replace_uses_with_if(hm, vpr[a].def) { u, i => u != a };
}
// VPlanTransforms::optimize
fn vpt_optimize() {
    vpt_remove_redundant_induction_casts();
    vpt_reassociate_header_mask();
    vpt_simplify_recipes();
    vpt_remove_dead_recipes();
    vpt_simplify_blends();
    vpt_legalize_and_optimize_inductions();
    vpt_narrow_to_single_scalar_recipes();
    vpt_remove_redundant_expand_scev_recipes();
    vpt_reassociate_header_mask();
    vpt_simplify_recipes();
    vpt_remove_branch_on_const(false);
    vpt_simplify_reverses();
    vpt_remove_dead_recipes();
    vpt_create_and_optimize_replicate_regions();
    vpt_merge_blocks_into_predecessors();
    vpt_licm();
}

// ---------------------------------------------------------------------------------------------
// optimizeInductionLiveOutUsers

// m_CanonicalWidenIV: an int induction starting at 0 with step 1 of the canonical IV's type, untruncated
fn vp_is_canonical_widen_iv(r: i32) -> bool {
    if vpr[r].kind != VPR_WIDEN_INT_OR_FP_INDUCTION || vpr[r].ir_inst >= 0 { return false; }
    let d = vpr[r].ind;
    if ind_descs[d].kind != IK_INT { return false; }
    return vpm_zero_int(vp_op(r, 0)) && vpm_one(vp_op(r, 1)) && vp_scalar_type(vp_op(r, 0)) == vpv[vpb[vp_vector_loop_region()].can_iv].ty;
}

// tryToComputeEndValueForInduction: the end value or -1 (the builder is at the vector preheader's start)
fn vpt_end_value_for_induction(w: i32, vtc: i32) -> i32 {
    if vpr[w].kind == VPR_WIDEN_INT_OR_FP_INDUCTION && vpr[w].ir_inst >= 0 { return -1; }
    let start = vp_op(w, 0);
    let step = vp_op(w, 1);
    let d = vpr[w].ind;
    var end = vtc;
    if !vp_is_canonical_widen_iv(w) {
        let b = ind_descs[d].binop;
        let fpb = if b >= 0 && is_fp_math_operator(b) { b } else { -1 };
        let dr = vpb_insert(vp_new_derived_iv(ind_descs[d].kind, fpb, start, vtc, step));
        end = vpr[dr].def;
    }
    let sty = vpv[vpr[w].def].ty;
    if sty != vp_scalar_type(end) {
        end = vp_val(vpb_scalar_cast(OP_TRUNC, end, sty, vpr[w].dl, vpf_none()));
    }
    return end;
}

fn vpt_optimize_induction_live_out_users(pse: i32) {
    let region = vp_vector_loop_region();
    let vph_ = vp_single_pred(region);
    var ends = hm_new();
    let resume_tc = if vp_has_tail_folded() { vph.trip_count } else { vph.vtc };
    var phis: i32[>..<] = [];
    vp_block_phis(vpb[region].entry, phis);
    // one VPBuilder(VectorPH, VectorPH->begin()): the end values are inserted in phi order before the first recipe
    vpb_set_at(vph_, vpb[vph_].first);
    for p in phis {
        if !vp_is_widen_induction_kind(vpr[p].kind) { continue; }
        let e = vpt_end_value_for_induction(p, resume_tc);
        if e >= 0 { hm_put(ends, p as u64, e as i64); }
    }
    let middle = vp_middle_block();
    var rs: i32[>..<] = [];
    vp_block_recipes(middle, rs);
    for r in rs {
        if !vpm_vpi_r(r, VPI_EXITING_IV_VALUE, 1) { continue; }
        let w = vp_def(vp_op(r, 0));
        let e = hm_get(ends, w as u64, -1);
        if e >= 0 { vp_rauw(vpr[r].def, e as i32); vp_erase_recipe(r); }
    }
    for j in xv_len(vph.exit_blocks) {
        let eb = xv_get(vph.exit_blocks, j);
        var ephis: i32[>..<] = [];
        vp_block_phis(eb, ephis);
        for p in ephis {
            for idx in vp_npreds(eb) {
                let pb = vp_pred(eb, idx);
                if pb == middle {
                    let esc = vpt_optimize_latch_exit_induction_user(vp_op(p, idx), ends, pse);
                    if esc >= 0 { vp_set_operand(p, idx, esc); }
                } else {
                    let esc = vpt_optimize_early_exit_induction_user(vp_op(p, idx), pse);
                    if esc >= 0 { vp_set_operand(p, idx, esc); }
                }
            }
        }
    }
}

// getOptimizableIVOf(VPV, PSE): the header IV recipe or -1
fn vpt_optimizable_iv_of(v: i32, pse: i32) -> i32 {
    let d = vp_def(v);
    if d >= 0 && vp_is_widen_induction_kind(vpr[d].kind) {
        if vpr[d].kind == VPR_WIDEN_INT_OR_FP_INDUCTION && vpr[d].ir_inst >= 0 { return -1; }
        return d;
    }
    if d < 0 || vp_nops(d) != 2 { return -1; }
    var w = vp_def(vp_op(d, 0));
    if w < 0 || !vp_is_widen_induction_kind(vpr[w].kind) { w = vp_def(vp_op(d, 1)); }
    if w < 0 || !vp_is_widen_induction_kind(vpr[w].kind) { return -1; }
    let desc = vpr[w].ind;
    let step = vp_op(w, 1);
    let wv = vpr[w].def;
    let o = ind_opcode(desc);
    var is_inc = false;
    if o == OP_ADD { let x = vpm_c_binary_with(v, OP_ADD, wv); is_inc = x == step && x >= 0; }
    else if o == OP_FADD { let x = vpm_c_binary_with(v, OP_FADD, wv); is_inc = x == step && x >= 0; }
    else if o == OP_FSUB { let ok, a, b = vpm_binary(v, OP_FSUB); is_inc = ok && a == wv && b == step; }
    else if o == OP_SUB {
        // the step of the sub is the negated IV step: Step == -1 * IVStep by SCEV
        let ok, a, st = vpm_binary(v, OP_SUB);
        if ok {
            let ivs = vp_scev_for_value(step, pse, -1);
            let ss = vp_scev_for_value(st, pse, -1);
            is_inc = !sc_is_cnc(ivs) && !sc_is_cnc(ss) && ivs == sc_get_negative(ss, SF_ANY);
        }
    }
    else { is_inc = ind_descs[desc].kind == IK_PTR && vpm_gep2(v, wv, step); }
    return if is_inc { w } else { -1 };
}
// m_GetElementPtr(m_Specific(A), m_Specific(B)): a replicated or widened GEP, or a PtrAdd / WidePtrAdd
fn vpm_gep2(v: i32, a: i32, b: i32) -> bool {
    let r = vp_def(v);
    if r < 0 { return false; }
    let k = vpr[r].kind;
    var ok = false;
    if k == VPR_REPLICATE { ok = iop(vp_underlying_instr(r)) == OP_GEP && vpm_arity_ok(r, 2); }
    else if k == VPR_WIDEN_GEP { ok = vp_nops(r) == 2; }
    else if k == VPR_INSTRUCTION { ok = (vpr[r].opcode == VPI_PTR_ADD || vpr[r].opcode == VPI_WIDE_PTR_ADD) && vpm_arity_ok(r, 2); }
    return ok && vp_op(r, 0) == a && vp_op(r, 1) == b;
}

// optimizeEarlyExitInductionUser(Plan, Op, PSE)
fn vpt_optimize_early_exit_induction_user(opv: i32, pse: i32) -> i32 {
    let ex = vp_def(opv);
    if !vpm_vpi_r(ex, VPI_EXTRACT_LANE, 2) { return -1; }
    let fl = vp_def(vp_op(ex, 0));
    if !vpm_vpi_r(fl, VPI_FIRST_ACTIVE_LANE, 1) { return -1; }
    let mask = vp_op(fl, 0);
    let incoming = vp_op(ex, 1);
    let w = vpt_optimizable_iv_of(incoming, pse);
    if w < 0 { return -1; }
    if vpr[w].kind == VPR_WIDEN_INT_OR_FP_INDUCTION && vpr[w].ir_inst >= 0 { return -1; }
    let region = vp_vector_loop_region();
    let can_iv = vpb[region].can_iv;
    let cty = vpv[can_iv].ty;
    let dl = vpr[ex].dl;
    vpb_set_before(ex);
    let idx_ty = ty_int(dl_ptr(0).idx);
    var fal = vp_val(vpb_nary(VPI_FIRST_ACTIVE_LANE, [mask], vpf_none(), dl, "", idx_ty));
    fal = vpb_scalar_zext_or_trunc(fal, cty, vp_scalar_type(fal), dl);
    var end = vp_val(vpb_add(can_iv, fal, dl, "", false, false));
    if incoming != vpr[w].def { end = vp_val(vpb_add(end, vp_const_int(cty, 1), dl, "", false, false)); }
    if !(vpr[w].kind == VPR_WIDEN_INT_OR_FP_INDUCTION && vpt_widen_iv_is_canonical(w)) {
        let d = vpr[w].ind;
        let b = ind_descs[d].binop;
        let fpb = if b >= 0 && is_fp_math_operator(b) { b } else { -1 };
        let dr = vpb_insert(vp_new_derived_iv(ind_descs[d].kind, fpb, vp_op(w, 0), end, vp_op(w, 1)));
        end = vpr[dr].def;
    }
    return end;
}
// optimizeLatchExitInductionUser
fn vpt_optimize_latch_exit_induction_user(opv: i32, ends: HMap&, pse: i32) -> i32 {
    // m_ExtractLastLaneOfLastPart
    let r = vp_def(opv);
    var incoming: i32 = -1;
    let r2 = if vpm_vpi_r(r, VPI_EXTRACT_LAST_LANE, 1) { vp_def(vp_op(r, 0)) } else { -1 };
    if vpm_vpi_r(r2, VPI_EXTRACT_LAST_PART, 1) { incoming = vp_op(r2, 0); }
    else {
        // m_ExtractLane(m_LastActiveLane(m_VPValue(Mask)), m_VPValue(Incoming)) with Mask the header mask
        if !vpm_vpi_r(r, VPI_EXTRACT_LANE, 2) { return -1; }
        let la = vp_def(vp_op(r, 0));
        if !vpm_vpi_r(la, VPI_LAST_ACTIVE_LANE, 1) || !vp_is_header_mask(vp_op(la, 0)) { return -1; }
        incoming = vp_op(r, 1);
    }
    let w = vpt_optimizable_iv_of(incoming, pse);
    if w < 0 { return -1; }
    let e = hm_get(ends, w as u64, -1) as i32;
    if incoming != vpr[w].def { return e; }
    vpb_set_before(r);
    let step = vp_op(w, 1);
    let sty = vpv[vpr[w].def].ty;
    if ty_is_int(sty) { return vp_val(vpb_sub(e, step, -1, "ind.escape", false, false)); }
    if types[sty].kind == TK_PTR {
        let zero = vp_live_in(c_null(vp_scalar_type(step)));
        let neg = vp_val(vpb_sub(zero, step, -1, "", false, false));
        return vp_val(vpb_nary(VPI_PTR_ADD, [e, neg], vpf_gep(0), -1, "ind.escape", -1));
    }
    if ty_is_fp(sty) {
        let b = ind_descs[vpr[w].ind].binop;
        let o = if iop(b) == OP_FADD { OP_FSUB } else { OP_FADD };
        return vp_val(vpb_nary(o as i32, [e, step], vpf_fmf(insts[inst_of(b)].fmf), -1, "", -1));
    }
    fatal("internal: loop-vectorize: all possible induction types must be handled");
    return -1;
}

// ---------------------------------------------------------------------------------------------
// dropPoisonGeneratingRecipes

fn vp_is_recipe_with_ir_flags(k: u8) -> bool {
    k == VPR_BLEND || k == VPR_INSTRUCTION || k == VPR_WIDEN || k == VPR_WIDEN_GEP || k == VPR_WIDEN_CALL || k == VPR_WIDEN_CAST ||
    k == VPR_WIDEN_INTRINSIC || k == VPR_WIDEN_MEM_INTRINSIC || k == VPR_REDUCTION || k == VPR_REDUCTION_EVL ||
    k == VPR_REPLICATE || k == VPR_VECTOR_END_POINTER || k == VPR_VECTOR_POINTER || k == VPR_WIDEN_CANONICAL_IV
}
// VPIRFlags::dropPoisonGeneratingFlags
fn vp_drop_poison_generating_flags(r: i32) {
    let ot = vpr[r].f.ot;
    if ot == VOT_OVERFLOWING || ot == VOT_TRUNC { vpr[r].f.nuw = false; vpr[r].f.nsw = false; }
    else if ot == VOT_DISJOINT { vpr[r].f.disjoint = false; }
    else if ot == VOT_EXACT { vpr[r].f.exact = false; }
    else if ot == VOT_GEP { vpr[r].f.gep = 0; }
    else if ot == VOT_FMF || ot == VOT_FCMP { vpr[r].f.fmf = vpr[r].f.fmf & ~(FMF_NNAN | FMF_NINF); }
    else if ot == VOT_NNEG { vpr[r].f.nneg = false; }
}
fn vpt_drop_poison_generating_recipes() {
    var visited = hm_new();
    fn collect(root: i32) {
        var wl: i32[>..<] = [];
        wl.push(root);
        while wl.len > 0 {
            var cur = wl.pop();
            if !ivd_set_add(visited, cur) { continue; }
            let k = vpr[cur].kind;
            if vp_is_widen_memory_kind(k) || k == VPR_INTERLEAVE || k == VPR_SCALAR_IV_STEPS || vp_is_header_phi_kind(k) { continue; }
            if vp_is_recipe_with_ir_flags(k) {
                if vpm_opcode(cur, true) == OP_OR as i32 && vpm_arity_ok(cur, 2) && vpr[cur].f.ot == VOT_DISJOINT && vpr[cur].f.disjoint {
                    // replace the disjoint or with an equivalent add (dropping disjoint may be incorrect)
                    vpb_set_before(cur);
                    let nw = vpb_add(vp_op(cur, 0), vp_op(cur, 1), vpr[cur].dl, "", false, false);
                    vp_set_underlying(vpr[nw].def, vpv[vpr[cur].def].uv);
                    vp_rauw(vpr[cur].def, vpr[nw].def);
                    vp_erase_recipe(cur);
                    cur = nw;
                } else {
                    vp_drop_poison_generating_flags(cur);
                }
            }
            for k2 in vp_nops(cur) { let d = vp_def(vp_op(cur, k2)); if d >= 0 { wl.push(d); } }
        }
    }
    // IsNotHeaderMask(Mask): a mask that is not the abstract header mask (or its Reverse)
    let region = vp_vector_loop_region();
    let hm = vpb[region].header_mask;
    fn is_not_header_mask(m: i32) -> bool {
        if m < 0 { return false; }
        if hm >= 0 && m == hm { return false; }
        let d = vp_def(m);
        if hm >= 0 && d >= 0 && vpm_vpi_r(d, VPI_REVERSE, 1) && vp_op(d, 0) == hm { return false; }
        return true;
    }
    var bs: i32[>..<] = [];
    vp_depth_first(vp_header_bb(), false, bs);
    vp_only_basic(bs);
    for b in bs {
        var r = vpb[b].first;
        while r >= 0 {
            let k = vpr[r].kind;
            if vp_is_widen_memory_kind(k) {
                let ad = vp_def(vp_op(r, 0));
                let mask = if vpr[r].masked { vp_op(r, vp_nops(r) - 1) } else { -1 };
                if ad >= 0 && vpr[r].consecutive && is_not_header_mask(mask) { collect(ad); }
            } else if k == VPR_INTERLEAVE {
                // IsNotHeaderMask(nullptr) is false: unmasked groups keep their address flags
                let ad = vp_def(vp_op(r, 0));
                let mask = if vpr[r].masked { vp_op(r, vp_nops(r) - 1) } else { -1 };
                if ad >= 0 && is_not_header_mask(mask) { collect(ad); }
            }
            r = vpr[r].next;
        }
    }
}

// ---------------------------------------------------------------------------------------------
// plan-building steps that need reductions / recurrences / groups / predication (loud until ported)

fn vpt_header_has_kind(kind: u8) -> bool {
    var phis: i32[>..<] = [];
    vp_block_phis(vp_header_bb(), phis);
    for p in phis { if vpr[p].kind == kind { return true; } }
    return false;
}
// VPReductionRecipe(RdxKind, FMFs, I, ChainOp, VecOp, CondOp, Style, DL)
fn vp_new_reduction(rk: i32, fmf: u8, ui: i32, chain: i32, vec_op: i32, cond: i32, style: u8, dl: i32) -> i32 {
    let r = vp_new_single_def(VPR_REDUCTION, [chain, vec_op], vp_scalar_type(chain), ui, dl);
    if cond >= 0 { vp_add_operand(r, cond); }
    vpr[r].rdx_kind = rk;
    vpr[r].rdx_style = style;
    vpr[r].rdx_scale = 1;
    vpr[r].f = vpf_fmf(fmf);
    return r;
}
fn vp_reduction_cond_op(r: i32) -> i32 { if vp_nops(r) > 2 { vp_op(r, vp_nops(r) - 1) } else { -1 } }
fn vp_fmf_or_none_r(r: i32) -> u8 { let ot = vpr[r].f.ot; if ot == VOT_FMF || ot == VOT_FCMP || ot == VOT_REDUCTION { vpr[r].f.fmf } else { 0 } }

// VPlanTransforms::createInLoopReductionRecipes(Plan, MinVF) (VPlanConstruction.cpp)
fn vpt_create_in_loop_reduction_recipes(min_vf: i64) {
    var phis: i32[>..<] = [];
    vp_block_phis(vp_header_bb(), phis);
    var to_delete: i32[>..<] = [];
    for phir in phis {
        if vpr[phir].kind != VPR_REDUCTION_PHI || vpr[phir].rdx_style == VRS_UNORDERED { continue; }
        if min_vf == 1 && vpr[phir].rdx_style != VRS_ORDERED { continue; }
        let rk = vpr[phir].rdx_kind;
        let ordered = vpr[phir].rdx_style == VRS_ORDERED;
        let is_fp = rk_is_fp(rk);
        var fmfs: u8 = if is_fp { FMF_FAST } else { 0 };
        // the chain of link recipes starting at the phi
        var wl: i32[>..<] = [];
        var seen = hm_new();
        wl.push(phir);
        hm_put(seen, phir as u64, 1);
        var i: i64 = 0;
        while i < wl.len {
            let cur = wl[i];
            i++;
            let cv = vpr[cur].def;
            for j in vp_num_users(cv) {
                let u = vp_user(cv, j);
                if vp_enclosing_loop_region(vpr[u].parent) < 0 { continue; }
                if vp_is_vpi(u, OP_STORE as i32) { continue; }
                if !hm_has(seen, u as u64) { hm_put(seen, u as u64, 1); wl.push(u); }
            }
        }
        var prev = phir;
        for wi in 1..wl.len {
            let cur = wl[wi];
            if vpr[cur].kind == VPR_BLEND {
                if vp_blend_num_incoming(cur) != 2 { fatal("internal: loop-vectorize: Blend must have 2 incoming values"); }
                let pi = if vp_blend_incoming(cur, 0) == vpr[phir].def { 0 } else { 1 };
                vp_rauw(vpr[cur].def, vp_blend_incoming(cur, 1 - pi));
                continue;
            }
            if is_fp {
                var cf = vp_fmf_or_none_r(cur);
                let oks, _, _, _ = vpm_select(vpr[cur].def);
                if oks { let cd = vp_def(vp_op(cur, 0)); if cd >= 0 { cf = cf | vp_fmf_or_none_r(cd); } }
                fmfs = fmfs & cf;
            }
            let cui = vp_underlying_instr(cur);
            let lbb = vpr[cur].parent;
            var vec_op: i32 = -1;
            if rk == RK_FMULADD {
                if vp_op(cur, 2) != vpr[prev].def { fatal("internal: loop-vectorize: expected a call where the previous link is the added operand"); }
                let fm = vp_new_instruction(OP_FMUL as i32, [vp_op(cur, 0), vp_op(cur, 1)], vpf_fmf(insts[inst_of(cui)].fmf), -1, "", -1);
                vp_insert_before(fm, cur);
                vec_op = vpr[fm].def;
            } else if rk == RK_ADD_CHAIN_WITH_SUBS && vpm_opcode(cur, false) == OP_SUB as i32 && vpm_arity_ok(cur, 2) {
                let pty = vpv[vpr[phir].def].ty;
                vpb_set_before(cur);
                let sb = vpb_sub(vp_const_int(pty, 0), vp_op(cur, 1), vpr[cur].dl, "", false, false);
                vp_set_underlying(vpr[sb].def, cui);
                vec_op = vpr[sb].def;
            } else {
                var first: i64 = 0;
                if rk_is_minmax(rk) {
                    let co = vpm_opcode(cur, true);
                    if (co == OP_ICMP as i32 || co == OP_FCMP as i32) && vpm_arity_ok(cur, 2) { continue; }
                    first = 1;
                }
                let vid = if vp_op(cur, first) == vpr[prev].def { first + 1 } else { first };
                vec_op = vp_op(cur, vid);
            }
            let cond = if vpr[cur].kind == VPR_INSTRUCTION { vp_mask_of(cur) } else { -1 };
            let red = vp_new_reduction(rk, fmfs, cui, vpr[prev].def, vec_op, cond, if ordered { VRS_ORDERED } else { VRS_IN_LOOP }, vpr[cur].dl);
            if vp_nsuccs(lbb) == 0 {
                // insert before the last two recipes of the exiting block
                vp_insert_before(red, vpr[vpb[lbb].last].prev);
            } else {
                vp_append_recipe(lbb, red);
            }
            vp_rauw(vpr[cur].def, vpr[red].def);
            // stores using the reduction that appear before it in the same block move just after it
            var us: i32[>..<] = [];
            for j in vp_num_users(vpr[red].def) { us.push(vp_user(vpr[red].def, j)); }
            for u in us {
                if vpr[u].parent != lbb || !vp_is_vpi(u, OP_STORE as i32) { continue; }
                vp_move_after(u, red);
            }
            to_delete.push(cur);
            prev = red;
        }
    }
    for r in to_delete { vp_erase_recipe(r); }
}
// adjustFirstOrderRecurrenceMiddleUsers(Plan, Range): extracts of the splice in the middle block for exit phis take
// the penultimate element (no scalable VFs, so the vscale x 1 bail-out never applies)
fn vpt_adjust_first_order_recurrence_middle_users() {
    let region = vp_vector_loop_region();
    let mid = vp_middle_block();
    // MiddleBuilder(MiddleVPBB, MiddleVPBB->getFirstNonPhi()): one insert point for all recurrences
    let ip = vp_first_non_phi(mid);
    var phis: i32[>..<] = [];
    vp_block_phis(vpb[region].entry, phis);
    for f in phis {
        if vpr[f].kind != VPR_FIRST_ORDER_RECURRENCE_PHI { continue; }
        var sp: i32 = -1;
        let fv = vpr[f].def;
        for j in vp_num_users(fv) { let u = vp_user(fv, j); if vp_is_vpi(u, VPI_FIRST_ORDER_RECURRENCE_SPLICE) { sp = u; break; } }
        if sp < 0 { fatal("internal: loop-vectorize: expected FirstOrderRecurrenceSplice"); }
        var rs: i32[>..<] = [];
        var x = vp_first_non_phi(mid);
        while x >= 0 { rs.push(x); x = vpr[x].next; }
        for r in rs {
            // m_ExtractLastLaneOfLastPart(m_Specific(RecurSplice))
            if !vpm_vpi_r(r, VPI_EXTRACT_LAST_LANE, 1) { continue; }
            let p = vp_def(vp_op(r, 0));
            if p < 0 || !vpm_vpi_r(p, VPI_EXTRACT_LAST_PART, 1) || vp_op(p, 0) != vpr[sp].def { continue; }
            vpb_set_at(mid, ip);
            let pen = vpb_nary(VPI_EXTRACT_PENULTIMATE_ELEMENT, [vp_op(sp, 1)], vpf_none(), -1, "vector.recur.extract.for.phi", -1);
            var us: i32[>..<] = [];
            let ev = vpr[r].def;
            for j in vp_num_users(ev) { us.push(vp_user(ev, j)); }
            for u in us { if vp_is_ir_phi(u) { vp_replace_uses_of_with(u, ev, vpr[pen].def); } }
        }
    }
}
// VPBuilder::createAnyOfReduction(ChainOp, TrueVal, FalseVal, DL)
fn vpb_any_of_reduction(chain: i32, tv: i32, fv: i32, dl: i32) -> i32 {
    let orr = vpb_nary(VPI_COMPUTE_REDUCTION_RESULT, [chain], vpf_reduction(RK_OR, false, false, 0), dl, "", -1);
    let fr = vpb_nary(OP_FREEZE as i32, [vpr[orr].def], vpf_none(), dl, "", -1);
    return vpb_nary(OP_SELECT as i32, [vpr[fr].def, tv, fv], vpf_none(), dl, "rdx.select", -1);
}
// m_SelectLike(Cond, T, F) on a recipe: a select (VPInstruction, VPWidenRecipe, VPReplicateRecipe) or a blend with
// two incoming values (mask 1, incoming 1, incoming 0)
fn vpm_select_like_r(r: i32) -> bool, i32, i32, i32 {
    if r < 0 { return false, -1, -1, -1; }
    if vpm_opcode(r, true) == OP_SELECT as i32 && vpm_arity_ok(r, 3) { return true, vp_op(r, 0), vp_op(r, 1), vp_op(r, 2); }
    if vpr[r].kind == VPR_BLEND && vp_blend_num_incoming(r) == 2 {
        return true, vp_blend_mask(r, 1), vp_blend_incoming(r, 1), vp_blend_incoming(r, 0);
    }
    return false, -1, -1, -1;
}
// vputils::findRecipe(Start, Pred): breadth-first over the users of Start's defined values
fn vp_find_user_recipe_vpi(start: i32, opc: i32) -> i32 {
    var wl: i32[>..<] = [];
    var seen = hm_new();
    wl.push(start);
    hm_put(seen, start as u64, 1);
    var i: i64 = 0;
    while i < wl.len {
        let cur = wl[i];
        i++;
        let r = vp_def(cur);
        if r < 0 { continue; }
        if vp_is_vpi(r, opc) { return r; }
        for j in vp_num_users(cur) {
            let u = vp_user(cur, j);
            if vpr[u].def >= 0 {
                if !hm_has(seen, vpr[u].def as u64) { hm_put(seen, vpr[u].def as u64, 1); wl.push(vpr[u].def); }
            } else if vpr[u].defs >= 0 {
                for k in xv_len(vpr[u].defs) {
                    let x = xv_get(vpr[u].defs, k);
                    if !hm_has(seen, x as u64) { hm_put(seen, x as u64, 1); wl.push(x); }
                }
            }
        }
    }
    return -1;
}
// findUserOf<Opcode>(V): the first direct user that is a VPInstruction with the opcode
fn vp_find_user_recipe_vpi_direct(v: i32, opc: i32) -> i32 {
    for j in vp_num_users(v) { let u = vp_user(v, j); if vp_is_vpi(u, opc) { return u; } }
    return -1;
}
// getExpressionIV(V): a binary (not div/rem) VPWidenRecipe of a widened int/fp IV and a value defined outside the loop
fn vpt_get_expression_iv(v: i32) -> i32 {
    let r = vp_def(v);
    if r < 0 || vpr[r].kind != VPR_WIDEN || !is_binary_op(vpr[r].opcode as i64) || vp_nops(r) != 2 { return -1; }
    let o = vpr[r].opcode as i64;
    if o == OP_UDIV || o == OP_SDIV || o == OP_UREM || o == OP_SREM { return -1; }
    var iv = vp_op(r, 0);
    var inv = vp_op(r, 1);
    let d0 = vp_def(iv);
    if d0 < 0 || vpr[d0].kind != VPR_WIDEN_INT_OR_FP_INDUCTION { let x = iv; iv = inv; inv = x; }
    if !vp_is_defined_outside_loop_regions(inv) { return -1; }
    let d = vp_def(iv);
    return if d >= 0 && vpr[d].kind == VPR_WIDEN_INT_OR_FP_INDUCTION { d } else { -1 };
}
// the CheckSentinel lambda: an extreme value outside the IV's range, signed first (found, value, signed)
fn vpt_check_sentinel(ivs: i32, use_max: bool) -> bool, AP, bool {
    let bw = ty_bits(ty_scalar(sc_ty(ivs))) as i64;
    for si in 2 {
        let signed = si == 0;
        let sent = if use_max { if signed { ap_smin_val(bw) } else { ap_umin_val(bw) } }
                   else { if signed { ap_smax_val(bw) } else { ap_umax_val(bw) } };
        let rg = if signed { sc_get_signed_range(ivs) } else { sc_get_unsigned_range(ivs) };
        if !rg_contains_ap(rg, sent) { return true, sent, signed; }
    }
    return false, ap_zero(bw), false;
}
// cloneBinOpForScalarIV(BinOp, ScalarIV, WidenIV)
fn vpt_clone_binop_for_scalar_iv(binop: i32, scalar_iv: i32, widen_iv: i32) -> i32 {
    let c = vp_clone(binop);
    if vp_op(c, 0) == vpr[widen_iv].def { vp_set_operand(c, 0, scalar_iv); } else { vp_set_operand(c, 1, scalar_iv); }
    vp_insert_after(c, vp_def(scalar_iv));
    return vpr[c].def;
}
// VPlanTransforms::optimizeFindIVReductions(Plan, PSE, L): FindLast reductions of an IV (or a simple expression of
// one) become FindIV reductions with a min/max result and a sentinel, or a min/max plus a boolean any-of reduction
fn vpt_optimize_find_iv_reductions(pse: i32, l: i32) {
    let region = vp_vector_loop_region();
    let hm = vpb[region].header_mask;
    var phis: i32[>..<] = [];
    vp_block_phis(vpb[region].entry, phis);
    for phir in phis {
        if vpr[phir].kind != VPR_REDUCTION_PHI || !rk_is_find_last(vpr[phir].rdx_kind) { continue; }
        let pv = vpr[phir].def;
        let phi_ty = vpv[pv].ty;
        if types[phi_ty].kind == TK_PTR || ty_is_fp(phi_ty) { continue; }
        let be = vp_op(phir, 1);
        var fls = vp_def(be);
        if hm >= 0 {
            let ok, c, t, f = vpm_select(be);
            if !ok || c != hm || f != pv || vp_def(t) < 0 || vpr[vp_def(t)].def != t { continue; }
            fls = vp_def(t);
        }
        if fls < 0 { continue; }
        let ok1, c1, t1, f1 = vpm_select_like_r(fls);
        if !ok1 { continue; }
        var cond: i32 = -1;
        var fle: i32 = -1;
        if t1 == pv { cond = c1; fle = f1; } else if f1 == pv { cond = c1; fle = t1; } else { continue; }
        var ivr = vpt_get_expression_iv(fle);
        var ivs = vp_scev_for_value(if ivr >= 0 { vpr[ivr].def } else { fle }, pse, l);
        if !sc_is_addrec(ivs) || !sc_is_affine(ivs) { continue; }
        var step = sc_get_step_recurrence(ivs);
        if !sc_is_known_non_zero(step) { continue; }
        var use_max = sc_is_known_positive(step);
        var has_sent, sent, use_signed = vpt_check_sentinel(ivs, use_max);
        if !has_sent { use_signed = false; }
        if ivr >= 0 {
            let fs = vp_scev_for_value(fle, pse, l);
            if sc_is_addrec(fs) && sc_is_affine(fs) {
                let nmax = sc_is_known_positive(sc_get_step_recurrence(fs));
                let h2, s2, sg2 = vpt_check_sentinel(fs, nmax);
                if h2 {
                    has_sent = true; sent = s2; use_signed = sg2; use_max = nmax; ivs = fs; ivr = -1;
                }
            }
        }
        if !has_sent {
            if sc_has_nsw(ivs) { use_signed = true; } else if sc_has_nuw(ivs) { use_signed = false; } else { continue; }
        }
        let rdx = vp_find_user_recipe_vpi(be, VPI_COMPUTE_REDUCTION_RESULT);
        if rdx < 0 { fatal("internal: loop-vectorize: FindLast reduction without ComputeReductionResult"); }
        var new_fls = be;
        var sel_cond = cond;
        if !has_sent || ivr >= 0 {
            let dl = vpr[fls].dl;
            vpb_set_before(fls);
            if t1 == pv { sel_cond = vp_val(vpb_not(sel_cond, -1, "")); }
            if hm >= 0 { sel_cond = vp_val(vpb_logical_and(hm, sel_cond, -1)); }
            if sel_cond != cond || ivr >= 0 {
                new_fls = vp_val(vpb_nary(OP_SELECT as i32, [sel_cond, if ivr >= 0 { vpr[ivr].def } else { fle }, pv], vpf_none(), dl, "", -1));
            }
        }
        let mmk = if use_max { if use_signed { RK_SMAX } else { RK_UMAX } } else { if use_signed { RK_SMIN } else { RK_UMIN } };
        let exit_dl = vpr[rdx].dl;
        vpb_set_before(rdx);
        let reduced = vp_val(vpb_nary(VPI_COMPUTE_REDUCTION_RESULT, [new_fls], vpf_reduction(mmk, false, false, 0), exit_dl, "", -1));
        var exiting = reduced;
        if ivr >= 0 { exiting = vpt_clone_binop_for_scalar_iv(vp_def(fle), reduced, ivr); vpb_set_before(rdx); }
        var new_rdx: i32 = -1;
        var start = vp_op(phir, 0);
        let ivty = sc_ty(ivs);
        if has_sent {
            let sv = vp_live_in(c_int_ap(ivty, sent));
            let cmp = vp_val(vpb_icmp(33, reduced, sv, exit_dl, ""));
            new_rdx = vp_val(vpb_nary(OP_SELECT as i32, [cmp, exiting, start], vpf_none(), exit_dl, "", -1));
            start = sv;
        } else {
            let ap = vp_new_reduction_phi(-1, RK_OR, vp_false(), vp_false(), VRS_UNORDERED, 1, vpf_none(), false);
            vp_insert_after(ap, phir);
            vpb_set_before(vp_def(be));
            let orv = vp_val(vpb_or(vpr[ap].def, sel_cond));
            vp_set_operand(ap, 1, orv);
            vpb_set_before(rdx);
            new_rdx = vp_val(vpb_any_of_reduction(orv, exiting, start, exit_dl));
            start = vp_live_in(lvp_recurrence_identity(mmk, ivty, 0));
        }
        vp_rauw(vpr[rdx].def, new_rdx);
        vp_erase_recipe(rdx);
        let np = vp_new_reduction_phi(vp_underlying_instr(phir), RK_FINDIV, start, new_fls, VRS_UNORDERED, 1, vpf_none(), vpr[phir].outside);
        vp_insert_before(np, phir);
        vp_rauw(pv, vpr[np].def);
        vp_erase_recipe(phir);
    }
}
// findFindIVSelect(BackedgeVal): select(icmp ne ComputeReductionResult(BackedgeVal), Sentinel),
// ComputeReductionResult(BackedgeVal), Start
fn vpt_is_find_iv_result(r: i32, be: i32) -> bool {
    if !vp_is_vpi(r, OP_SELECT as i32) || !vpm_arity_ok(r, 3) { return false; }
    let c = vp_def(vp_op(r, 0));
    if c < 0 || vpm_opcode(c, true) != OP_ICMP as i32 || !vpm_arity_ok(c, 2) || vpr[c].f.pred != 33 { return false; }
    let a = vp_def(vp_op(c, 0));
    if !vpm_vpi_r(a, VPI_COMPUTE_REDUCTION_RESULT, 1) || vp_op(a, 0) != be { return false; }
    let b = vp_def(vp_op(r, 1));
    return vpm_vpi_r(b, VPI_COMPUTE_REDUCTION_RESULT, 1) && vp_op(b, 0) == be;
}
fn vpt_find_find_iv_select(be: i32) -> i32 {
    var wl: i32[>..<] = [];
    var seen = hm_new();
    wl.push(be);
    hm_put(seen, be as u64, 1);
    var i: i64 = 0;
    while i < wl.len {
        let cur = wl[i];
        i++;
        let r = vp_def(cur);
        if r < 0 { continue; }
        if vpt_is_find_iv_result(r, be) { return r; }
        for j in vp_num_users(cur) {
            let u = vp_user(cur, j);
            if vpr[u].def >= 0 && !hm_has(seen, vpr[u].def as u64) { hm_put(seen, vpr[u].def as u64, 1); wl.push(vpr[u].def); }
            else if vpr[u].def < 0 && vpr[u].defs >= 0 {
                for k in xv_len(vpr[u].defs) {
                    let x = xv_get(vpr[u].defs, k);
                    if !hm_has(seen, x as u64) { hm_put(seen, x as u64, 1); wl.push(x); }
                }
            }
        }
    }
    fatal("internal: loop-vectorize: FindIV result select not found");
    return -1;
}
// VPWidenIntOrFpInductionRecipe::isCanonical
fn vpt_widen_iv_is_canonical(r: i32) -> bool {
    return vpm_zero_int(vp_op(r, 0)) && vpm_one(vp_op(r, 1)) && vp_is_ir_value(vp_op(r, 0)) && vp_is_ir_value(vp_op(r, 1)) &&
           vpv[vpr[r].def].ty == vpv[vpb[vp_vector_loop_region()].can_iv].ty;
}
// handleFirstArgMinOrMax: the strict-predicate argmin/argmax (the first index of the min/max value)
fn vpt_handle_first_arg_min_or_max(mm_phi: i32, fiv_phi: i32, wide: i32, mm_res: i32, fiv_sel: i32, fiv_cmp: i32, fiv_rdx: i32) -> bool {
    let region = vp_vector_loop_region();
    let ty = vpv[vpb[region].can_iv].ty;
    if ty != vpv[vpr[wide].def].ty { return false; }
    let fsr = vp_def(vp_op(fiv_phi, 1));
    let wv = vpr[wide].def;
    if vp_op(fsr, 1) != wv && vp_op(fsr, 2) != wv { return false; }
    let canonical = vpt_widen_iv_is_canonical(wide);
    if !canonical {
        let f = vpf_wrap(true, false);
        let w = vp_new_widen_int_or_fp_induction(-1, vp_const_int(ty, 0), vp_const_int(ty, 1), vp_op(wide, 2), vpr[wide].ind, f, vpr[wide].dl, -1);
        vp_insert_before(w, wide);
        vp_set_operand(fsr, if vp_op(fsr, 1) == wv { 1 } else { 2 }, vpr[w].def);
    }
    vp_set_operand(fiv_phi, 0, vp_poison(ty));
    vpb_set_before(fiv_rdx);
    let mm_exiting = vp_op(mm_res, 0);
    let fcmp = vp_val(vpb_icmp(32, mm_exiting, vpr[mm_res].def, -1, ""));
    let last_iv = vp_op(fiv_rdx, 0);
    let max_iv = vp_live_in(c_int_ap(ty, ap_umax_val(ty_bits(ty) as i64)));
    let fsel = vp_val(vpb_nary(OP_SELECT as i32, [fcmp, last_iv, max_iv], vpf_none(), -1, "", -1));
    var fcan = vp_val(vpb_nary(VPI_COMPUTE_REDUCTION_RESULT, [fsel], vpf_reduction(RK_UMIN, false, false, 0), vpr[fiv_rdx].dl, "", -1));
    if !canonical {
        let d = vp_new_derived_iv(IK_INT, -1, vp_op(wide, 0), fcan, vp_op(wide, 1));
        vp_insert_before(d, fiv_rdx);
        fcan = vpr[d].def;
    }
    let af = vp_val(vpb_icmp(32, vpr[mm_res].def, vp_op(mm_phi, 0), -1, ""));
    let fin = vp_val(vpb_nary(OP_SELECT as i32, [af, vp_op(fiv_sel, 2), fcan], vpf_none(), -1, "", -1));
    vp_rauw(vpr[fiv_sel].def, fin);
    vp_erase_recipe(fiv_sel);
    vp_erase_recipe(fiv_cmp);
    vp_erase_recipe(fiv_rdx);
    return true;
}
fn vpt_min_max_intrinsic_of(rk: i32) -> i32 {
    if rk == RK_SMIN { return IID_smin as i32; }
    if rk == RK_SMAX { return IID_smax as i32; }
    if rk == RK_UMIN { return IID_umin as i32; }
    if rk == RK_UMAX { return IID_umax as i32; }
    fatal("internal: loop-vectorize: unexpected min/max recurrence kind");
    return -1;
}
// VPlanTransforms::handleMultiUseReductions(Plan, ORE, TheLoop): a min/max reduction whose phi also feeds the compare
// of a FindLastIV reduction (argmin / argmax)
fn vpt_handle_multi_use_reductions() -> bool {
    let region = vp_vector_loop_region();
    var phis: i32[>..<] = [];
    vp_block_phis(vpb[region].entry, phis);
    for mm_phi in phis {
        if vpr[mm_phi].dead || vpr[mm_phi].kind != VPR_REDUCTION_PHI || !vpr[mm_phi].outside { continue; }
        let rk = vpr[mm_phi].rdx_kind;
        let mpv = vpr[mm_phi].def;
        let mm_op = vp_def(vp_op(mm_phi, 1));
        if mm_op < 0 { return false; }
        if vp_intrinsic_id(mm_op) != vpt_min_max_intrinsic_of(rk) { return false; }
        var mm_val = vp_op(mm_op, 0);
        if mm_val == mpv { mm_val = vp_op(mm_op, 1); }
        var cmp: i32 = -1;
        for j in vp_num_users(mpv) {
            let u = vp_user(mpv, j);
            let o = vpm_opcode(u, true);
            if (o == OP_ICMP as i32 || o == OP_FCMP as i32) && vpm_arity_ok(u, 2) { cmp = u; break; }
        }
        if cmp < 0 || vp_num_users(vpr[cmp].def) != 1 { return false; }
        let ca = vp_op(cmp, 0);
        let cb = vp_op(cmp, 1);
        if ca != mm_val && cb != mm_val { return false; }
        var pred = vpr[cmp].f.pred as i64;
        if mm_val != cb { pred = pred_swapped(pred); }
        if vp_num_users(mpv) != 2 { return false; }
        let mm_res = vp_find_user_recipe_vpi_direct(vpr[mm_op].def, VPI_COMPUTE_REDUCTION_RESULT);
        if mm_res < 0 { fatal("internal: loop-vectorize: MinOrMaxResult must be a user of MinOrMaxOp"); }
        let sel = vp_user(vpr[cmp].def, 0);
        if vpr[sel].def < 0 || vp_num_users(vpr[sel].def) != 2 { return false; }
        let oks, sc, st, sf = vpm_select(vpr[sel].def);
        if !oks || sc != vpr[cmp].def { return false; }
        var ivop = st;
        var fiv = sf;
        let fd0 = vp_def(fiv);
        if fd0 < 0 || vpr[fd0].kind != VPR_REDUCTION_PHI { let x = fiv; fiv = ivop; ivop = x; pred = pred_inverse(pred); }
        let fiv_phi = vp_def(fiv);
        if fiv_phi < 0 || vpr[fiv_phi].kind != VPR_REDUCTION_PHI || !rk_is_find_iv(vpr[fiv_phi].rdx_kind) { return false; }
        let fiv_res = vp_find_user_recipe_vpi_direct(vp_op(fiv_phi, 1), VPI_COMPUTE_REDUCTION_RESULT);
        if fiv_res < 0 { fatal("internal: loop-vectorize: must be able to retrieve the FindIVResult VPInstruction"); }
        let fk = vpr[fiv_res].f.rk;
        if fk != RK_SMAX && fk != RK_UMAX { return false; }
        // m_TruncOrSelf(IVOp)
        let td = vp_def(ivop);
        if td >= 0 && vpm_opcode(td, true) == OP_TRUNC as i32 && vpm_arity_ok(td, 1) { ivop = vp_op(td, 0); }
        let ivr = vp_def(ivop);
        if ivr < 0 || vpr[ivr].kind != VPR_WIDEN_INT_OR_FP_INDUCTION { return false; }
        var valid = false;
        if rk == RK_UMIN { valid = pred == 35 || pred == 34; }
        else if rk == RK_UMAX { valid = pred == 37 || pred == 36; }
        else if rk == RK_SMAX { valid = pred == 41 || pred == 40; }
        else if rk == RK_SMIN { valid = pred == 39 || pred == 38; }
        if !valid {
            // OptimizationRemarkMissed(DEBUG_TYPE = "vplan", ...) at the loop's start location
            if rm_enabled(RK_MISSED, "vplan") {
                rm_start(RK_MISSED, "vplan", "VectorizationMultiUseReductionPredicate", loop_start_loc(lvp_l), loop_header(lvp_l));
                rm_str("Multi-use reduction with predicate ");
                rm_str(sc_pred_name(pred));
                rm_str(" incompatible with reduction kind");
                rm_finish();
            }
            return false;
        }
        let fsel = vpt_find_find_iv_select(vp_op(fiv_phi, 1));
        let fcmp = vp_def(vp_op(fsel, 0));
        let frdx = vp_def(vp_op(fcmp, 0));
        vp_move_before(mm_res, vpr[frdx].parent, frdx);
        let strict = pred == 34 || pred == 36 || pred == 38 || pred == 40;
        if strict {
            if !vpt_handle_first_arg_min_or_max(mm_phi, fiv_phi, ivr, mm_res, fsel, fcmp, frdx) { return false; }
            continue;
        }
        vpb_set_before(frdx);
        let mm_exiting = vp_op(mm_res, 0);
        let fmc = vp_val(vpb_icmp(32, mm_exiting, vpr[mm_res].def, -1, ""));
        let sentinel = vp_op(fcmp, 1);
        let fis = vp_val(vpb_nary(OP_SELECT as i32, [fmc, vp_op(frdx, 0), sentinel], vpf_none(), -1, "", -1));
        vp_set_operand(frdx, 0, fis);
    }
    return true;
}
// vputils::findComputeReductionResult(PhiR)
fn vp_find_compute_reduction_result(phir: i32) -> i32 {
    let be = vp_op(phir, 1);
    let res = vp_find_user_recipe_vpi_direct(be, VPI_COMPUTE_REDUCTION_RESULT);
    if res >= 0 { return res; }
    for j in vp_num_users(be) {
        let u = vp_user(be, j);
        if vpm_opcode(u, true) == OP_SELECT as i32 && vpm_arity_ok(u, 3) { return vp_find_user_recipe_vpi_direct(vpr[u].def, VPI_COMPUTE_REDUCTION_RESULT); }
    }
    return -1;
}
// VPlanTransforms::handleMaxMinNumReductions(Plan): fmaxnum / fminnum reductions leave the vector loop early when a
// lane is NaN and redo the last vector iteration in the scalar loop
fn vpt_handle_max_min_num_reductions() -> bool {
    let region = vp_vector_loop_region();
    var phis: i32[>..<] = [];
    vp_block_phis(vpb[region].entry, phis);
    var rphis: i32[>..<] = [];
    var rops: i32[>..<] = [];
    var unsupported = false;
    for r in phis {
        if vpr[r].kind == VPR_WIDEN_INT_OR_FP_INDUCTION { continue; }
        if vpr[r].kind != VPR_REDUCTION_PHI || !rk_is_fp_minmax_num(vpr[r].rdx_kind) { unsupported = true; continue; }
        // GetMinOrMaxCompareValue
        let mm = vp_def(vp_op(r, 1));
        if mm < 0 { return false; }
        let rk = vpr[r].rdx_kind;
        let want = if rk == RK_FMAXNUM { IID_maxnum } else { IID_minnum };
        if vp_intrinsic_id(mm) as i64 != want as i64 { return false; }
        var o: i32 = -1;
        if vp_op(mm, 0) == vpr[r].def { o = vp_op(mm, 1); } else { o = vp_op(mm, 0); }
        rphis.push(r);
        rops.push(o);
    }
    if rphis.len == 0 { return true; }
    if unsupported || !vp_has_scalar_tail() { return false; }
    var bs: i32[>..<] = [];
    vp_depth_first(vpb[region].entry, false, bs);
    for b in bs {
        var x = vpb[b].first;
        while x >= 0 { if vp_may_write_to_memory(x) && !vpm_vpi_r(x, VPI_BRANCH_ON_COUNT, 2) { return false; } x = vpr[x].next; }
    }
    let latch = vp_exiting_basic_block(region);
    let lterm = vp_terminator(latch);
    vpb_set_before(lterm);
    var all_nan: i32 = -1;
    for o in rops {
        let nan = vp_val(vpb_nary(OP_FCMP as i32, [o, o], vpf_fcmp(8, 0), -1, "", -1));
        all_nan = if all_nan >= 0 { vp_val(vpb_or(all_nan, nan)) } else { nan };
    }
    let any_nan = vp_val(vpb_nary(VPI_ANY_OF, [all_nan], vpf_none(), -1, "", -1));
    let middle = vp_middle_block();
    let mip = vpb[middle].first;
    var rdx_results: i32[>..<] = [];
    for r in rphis {
        let rr = vp_find_compute_reduction_result(r);
        if rr < 0 { fatal("internal: loop-vectorize: must find a ComputeReductionResult"); }
        vpb_set_at(middle, mip);
        let ns = vp_val(vpb_nary(OP_SELECT as i32, [any_nan, vpr[r].def, vp_op(rr, 0)], vpf_none(), -1, "", -1));
        vp_set_operand(rr, 0, ns);
        rdx_results.push(vpr[rr].def);
    }
    if !vpm_vpi_r(lterm, VPI_BRANCH_ON_COUNT, 2) { fatal("internal: loop-vectorize: Unexpected terminator"); }
    vpb_set_before(lterm);
    let taken = vp_val(vpb_icmp(32, vp_op(lterm, 0), vp_op(lterm, 1), -1, ""));
    let any_exit = vp_val(vpb_or(any_nan, taken));
    vpb_nary(VPI_BRANCH_ON_COND, [any_exit], vpf_none(), -1, "", -1);
    vp_erase_recipe(lterm);
    // the resume phis of the inductions: from the start of the last vector iteration when a NaN was seen
    fn is_tc(v: i32) -> bool { v == vph.vtc || v == vph.trip_count }
    let can_iv = vpb[region].can_iv;
    var sps: i32[>..<] = [];
    vp_block_phis(vp_scalar_preheader(), sps);
    for rp in sps {
        let vv = vp_op(rp, 0);
        var is_rdx = false;
        for x in rdx_results { if x == vv { is_rdx = true; } }
        if is_rdx { continue; }
        let dv = vp_def(vv);
        if dv >= 0 && vpr[dv].kind == VPR_DERIVED_IV {
            let tc = vp_op(dv, 1);
            if vp_num_users(vv) == 1 && is_tc(tc) {
                vpb_set_at(middle, mip);
                let ns = vp_val(vpb_nary(OP_SELECT as i32, [any_nan, can_iv, tc], vpf_none(), -1, "", -1));
                vp_move_after(dv, mip);
                vp_set_operand(dv, 1, ns);
                continue;
            }
        }
        if !is_tc(vv) { return false; }
        vpb_set_at(middle, mip);
        let ns = vp_val(vpb_nary(OP_SELECT as i32, [any_nan, can_iv, vv], vpf_none(), -1, "", -1));
        vp_set_operand(rp, 0, ns);
    }
    let mt = vp_terminator(middle);
    vpb_set_before(mt);
    let nn = vp_val(vpb_not(any_nan, -1, ""));
    let nc = vp_val(vpb_nary(OP_AND as i32, [vp_op(mt, 0), nn], vp_default_flags(OP_AND as i32, -1), -1, "", -1));
    vp_set_operand(mt, 0, nc);
    return true;
}
// VPlanTransforms::handleFindLastReductions(Plan): the remaining FindLast reductions keep a whole-vector select of
// the data and of the mask of the last iteration with an active lane; ExtractLastActive computes the result
fn vpt_handle_find_last_reductions() -> bool {
    if vp_has_scalar_vf_only() { return false; }
    let region = vp_vector_loop_region();
    var phis: i32[>..<] = [];
    vp_block_phis(vpb[region].entry, phis);
    var frs: i32[>..<] = [];
    for r in phis { if vpr[r].kind == VPR_REDUCTION_PHI && rk_is_find_last(vpr[r].rdx_kind) { frs.push(r); } }
    if frs.len == 0 { return true; }
    let hm = vpb[region].header_mask;
    for phir in frs {
        let pv = vpr[phir].def;
        let bsel = vp_op(phir, 1);
        var csel = bsel;
        if hm >= 0 {
            let ok, c, t, f = vpm_select_like_r(vp_def(bsel));
            if !ok || c != hm || f != pv { return false; }
            csel = t;
        }
        let sr = vp_def(csel);
        var cond: i32 = -1;
        var op1: i32 = -1;
        var op2: i32 = -1;
        let oks, sc, st, sf = vpm_select(csel);
        if oks { cond = sc; op1 = st; op2 = sf; }
        else {
            // MatchBlend
            if sr < 0 || vpr[sr].kind != VPR_BLEND { return false; }
            var nd: i64 = 0;
            for i in vp_blend_num_incoming(sr) {
                let inc = vp_blend_incoming(sr, i);
                if inc != pv { nd++; cond = vp_blend_mask(sr, i); op1 = inc; op2 = pv; }
            }
            if nd != 1 { return false; }
        }
        let rdx = vp_find_user_recipe_vpi_direct(bsel, VPI_COMPUTE_REDUCTION_RESULT);
        if rdx < 0 { fatal("internal: loop-vectorize: Could not find reduction result"); }
        vpb_set_after(phir);
        let mphi = vpx_widen_phi([vp_false()], -1, "");
        vpb_set_before(sr);
        if op1 == pv {
            let x = op1; op1 = op2; op2 = x;
            cond = vp_val(vpb_not(cond, -1, ""));
        }
        if hm >= 0 { cond = vp_val(vpb_logical_and(hm, cond, -1)); }
        let any = vp_val(vpb_nary(VPI_ANY_OF, [cond], vpf_none(), -1, "", -1));
        let msel = vp_val(vpb_nary(OP_SELECT as i32, [any, cond, vpr[mphi].def], vpf_none(), -1, "", -1));
        vp_add_operand(mphi, msel);
        let dsel = vp_val(vpb_nary(OP_SELECT as i32, [any, op1, op2], vpf_none(), vpr[sr].dl, "", -1));
        vp_rauw(vpr[sr].def, dsel);
        vp_set_operand(phir, 1, dsel);
        vp_erase_recipe(sr);
        vpb_set_before(rdx);
        let ela = vpb_nary(VPI_EXTRACT_LAST_ACTIVE, [vp_op(phir, 0), dsel, msel], vpf_none(), vpr[rdx].dl, "", -1);
        vp_rauw(vpr[rdx].def, vpr[ela].def);
        vp_erase_recipe(rdx);
    }
    return true;
}
fn vpt_create_partial_reductions() {}
// the cast opcode of a VPWidenCastRecipe defining v (-1 when v is not one)
fn vpt_widen_cast_opc(v: i32) -> i64 { let d = vp_def(v); return if d >= 0 && vpr[d].kind == VPR_WIDEN_CAST { vpr[d].opcode as i64 } else { -1 }; }
fn vpt_is_zext_or_sext_cast(v: i32) -> bool { let o = vpt_widen_cast_opc(v); return o == OP_ZEXT || o == OP_SEXT; }
// the ExtendAndReplaceConstantOp lambda: reduce.add(mul(ext, const)) -> reduce.add(mul(ext, ext(trunc(const))));
// returns the (possibly new) ExtB and ValB
fn vpt_extend_and_replace_constant_op(ext_a: i32, ext_b0: i32, val_b0: i32, mul: i32) -> i32, i32 {
    if ext_a < 0 || ext_b0 >= 0 || !vp_is_ir_value(val_b0) { return ext_b0, val_b0; }
    let narrow = vp_scalar_type(vp_op(ext_a, 0));
    let eo = vpr[ext_a].opcode as i64;
    let c = vp_ir(val_b0);
    if vals[c].kind != VK_CINT { return ext_b0, val_b0; }
    // canConstantBeExtended(Const, NarrowTy, getPartialReductionExtendKind(ExtOpc))
    let ap = ci_ap(c);
    let tr = ap_trunc(ap, ty_bits(narrow) as i64);
    let ext = if eo == OP_SEXT { ap_sext(tr, ap.w as i64) } else if eo == OP_ZEXT { ap_zext(tr, ap.w as i64) } else { return ext_b0, val_b0; };
    if !ap_eq(ext, ap) { return ext_b0, val_b0; }
    vpb_set_before(mul);
    let t = vpt_widen_cast(OP_TRUNC, val_b0, narrow);
    let wide = vp_scalar_type(vpr[ext_a].def);
    let eb = vpt_widen_cast(eo, vpr[t].def, wide);
    vp_set_operand(mul, 1, vpr[eb].def);
    return eb, vpr[eb].def;
}
var vpt_ma_red: i32 = -1;
var vpt_ma_mul: i32 = -1;
var vpt_ma_e0: i32 = -1;
var vpt_ma_e1: i32 = -1;
var vpt_ma_outer: i32 = -1;
var vpt_ma_opc: i64 = 0;
// the IsMulAccValidAndClampRange lambda (operands in vpt_ma_*)
fn vpt_is_mul_acc_valid_and_clamp_range() -> bool {
    return lvp_decide() { vf =>
        let red_ty = vp_scalar_type(vpr[vpt_ma_red].def);
        let src_ty = if vpt_ma_e0 >= 0 { vp_scalar_type(vp_op(vpt_ma_e0, 0)) } else { red_ty };
        var ok = true;
        if vpt_ma_e0 >= 0 && vpt_ma_e1 >= 0 && (vpr[vpt_ma_e0].opcode != vpr[vpt_ma_e1].opcode || vpr[vpt_ma_e0].opcode == OP_FPEXT as i32) { ok = false; }
        if ok {
            let is_zext = vpt_ma_e0 < 0 || vpr[vpt_ma_e0].opcode == OP_ZEXT as i32;
            let ma = lcv(tv_mul_acc_reduction(is_zext, vpt_ma_opc, red_ty, lv_vec_ty(src_ty, vf), TCK_RECIP_THROUGHPUT));
            let mc = vpc_compute_cost(vpt_ma_mul, vf);
            let rc = vpc_compute_cost(vpt_ma_red, vf);
            var ec: i64 = 0;
            if vpt_ma_e0 >= 0 { ec = lc_add(ec, vpc_compute_cost(vpt_ma_e0, vf)); }
            if vpt_ma_e1 >= 0 { ec = lc_add(ec, vpc_compute_cost(vpt_ma_e1, vf)); }
            if vpt_ma_outer >= 0 { ec = lc_add(ec, vpc_compute_cost(vpt_ma_outer, vf)); }
            ok = lc_valid(ma) && ma < lc_add(lc_add(ec, mc), rc);
        }
        ok
    };
}
fn vpt_mul_acc_check(red: i32, mul: i32, e0: i32, e1: i32, outer: i32, opc: i64) -> bool {
    vpt_ma_red = red; vpt_ma_mul = mul; vpt_ma_e0 = e0; vpt_ma_e1 = e1; vpt_ma_outer = outer; vpt_ma_opc = opc;
    return vpt_is_mul_acc_valid_and_clamp_range();
}
// the members and the type of the VPExpressionRecipe the matchers below decided on
var vpt_expr_members: i32[>..<];
var vpt_expr_type: u8 = 0;
fn vpt_set_expr(et: u8, ms: const i32[:]) { vpt_expr_type = et; vpt_expr_members.clear(); for m in ms { vpt_expr_members.push(m); } }
// tryToMatchAndCreateMulAccumulateReduction: true when it forms a VPExpressionRecipe (vpt_expr_*)
fn vpt_match_mul_accumulate_reduction(red: i32) -> bool {
    let opc = rk_opcode(vpr[red].rdx_kind);
    if opc != OP_ADD && opc != OP_SUB && opc != OP_FADD { return false; }
    let red_ty = vp_scalar_type(vpr[red].def);
    if ty_is_fp(red_ty) { return false; }
    var vec_op = vp_op(red, 1);
    var sub: i32 = -1;
    let okq, q0, q1 = vpm_binary(vec_op, OP_SUB);
    if okq && vpm_zero_int(q0) { sub = vp_def(vec_op); vec_op = q1; }
    let okm, a, b0 = vpm_binary(vec_op, OP_MUL);
    if okm {
        let mul = vp_def(vec_op);
        let ra = if vpt_widen_cast_opc(a) >= 0 { vp_def(a) } else { -1 };
        let rb0 = if vpt_widen_cast_opc(b0) >= 0 { vp_def(b0) } else { -1 };
        let rb, _ = vpt_extend_and_replace_constant_op(ra, rb0, b0, mul);
        if ra >= 0 && rb >= 0 && vpt_is_zext_or_sext_cast(a) && vpt_is_zext_or_sext_cast(vpr[rb].def) && vpt_mul_acc_check(red, mul, ra, rb, -1, opc) {
            if sub >= 0 { vpt_set_expr(ET_EXT_NEGATED_MUL_ACC_REDUCTION, [ra, rb, mul, sub, red]); }
            else { vpt_set_expr(ET_EXT_MUL_ACC_REDUCTION, [ra, rb, mul, red]); }
            return true;
        }
        if sub < 0 && vpt_mul_acc_check(red, mul, -1, -1, -1, opc) { vpt_set_expr(ET_MUL_ACC_REDUCTION, [mul, red]); return true; }
    }
    if sub >= 0 { return false; }
    // reduce.add(ext(mul(A, B)))
    if vpt_is_zext_or_sext_cast(vec_op) {
        let ext = vp_def(vec_op);
        let okm2, a2, b2 = vpm_binary(vp_op(ext, 0), OP_MUL);
        if okm2 {
            let mul = vp_def(vp_op(ext, 0));
            let e0 = if vpt_widen_cast_opc(a2) >= 0 { vp_def(a2) } else { -1 };
            let e10 = if vpt_widen_cast_opc(b2) >= 0 { vp_def(b2) } else { -1 };
            let e1, _ = vpt_extend_and_replace_constant_op(e0, e10, b2, mul);
            if e0 >= 0 && e1 >= 0 && (vpr[ext].opcode == vpr[e0].opcode || e0 == e1) && vpr[e0].opcode == vpr[e1].opcode &&
               vpt_mul_acc_check(red, mul, e0, e1, ext, opc) && vp_num_users(vpr[mul].def) == 1 {
                // reduce.add(ext(mul(ext(A), ext(B)))) -> reduce.add(mul(wider_ext(A), wider_ext(B)))
                let wide = vp_scalar_type(vpr[ext].def);
                fn wider_ext(x: i32) -> i32 {
                    let n = vp_new_single_def(VPR_WIDEN_CAST, [vp_op(x, 0)], wide, -1, vpr[x].dl);
                    vpr[n].opcode = vpr[x].opcode;
                    vpr[n].f = vpr[x].f;
                    vp_md_copy(n, x);
                    vp_insert_before(n, x);
                    return n;
                }
                let n0 = wider_ext(e0);
                let n1 = if e0 != e1 { wider_ext(e1) } else { n0 };
                // Mul->cloneWithOperands({NewExt0, NewExt1}): the wider type follows the operands
                let nm = vp_clone(mul);
                vp_set_operand(nm, 0, vpr[n0].def);
                vp_set_operand(nm, 1, vpr[n1].def);
                vpv[vpr[nm].def].ty = wide;
                vp_insert_before(nm, mul);
                vp_rauw(vpr[ext].def, vpr[nm].def);
                vp_erase_recipe(ext);
                vp_erase_recipe(mul);
                vpt_set_expr(ET_EXT_MUL_ACC_REDUCTION, [n0, n1, nm, red]);
                return true;
            }
        }
    }
    return false;
}
// tryToMatchAndCreateExtendedReduction: true when it forms a VPExpressionRecipe (vpt_expr_*)
fn vpt_match_extended_reduction(red: i32) -> bool {
    let vec_op = vp_op(red, 1);
    if !vpt_is_zext_or_sext_cast(vec_op) { return false; }
    let ext = vp_def(vec_op);
    vpt_ma_red = red; vpt_ma_e0 = ext;
    vpt_set_expr(ET_EXTENDED_REDUCTION, [ext, red]);
    return lvp_decide() { vf =>
        let red_ty = vp_scalar_type(vpr[vpt_ma_red].def);
        let src_ty = vp_scalar_type(vp_op(vpt_ma_e0, 0));
        let ec = vpc_compute_cost(vpt_ma_e0, vf);
        let rc = vpc_compute_cost(vpt_ma_red, vf);
        let fo = vpr[vpt_ma_red].f.ot;
        let fmf = if fo == VOT_FMF || fo == VOT_FCMP || fo == VOT_REDUCTION { vpr[vpt_ma_red].f.fmf } else { 0 };
        let erc = lcv(tv_extended_reduction(rk_opcode(vpr[vpt_ma_red].rdx_kind), vpr[vpt_ma_e0].opcode == OP_ZEXT as i32, red_ty,
                                            lv_vec_ty(src_ty, vf), fmf, (fmf & FMF_REASSOC) == 0, TCK_RECIP_THROUGHPUT));
        lc_valid(erc) && erc < lc_add(ec, rc)
    };
}
// VPlanTransforms::convertToAbstractRecipes(Plan, Ctx, Range)
fn vpt_convert_to_abstract_recipes() {
    var bs: i32[>..<] = [];
    vp_depth_first(vp_vector_loop_region(), true, bs);
    for b in bs {
        if !vp_is_basic(b) { continue; }
        var r = vpb[b].first;
        while r >= 0 {
            let nx = vpr[r].next;
            if vpr[r].kind == VPR_REDUCTION {
                if vpr[r].rdx_scale > 1 { fatal("internal: loop-vectorize: This path does not support partial reductions"); }
                // tryToCreateAbstractReductionRecipe: the expression goes where the reduction was
                let ip = vpr[r].next;
                let pb = vpr[r].parent;
                if vpt_match_mul_accumulate_reduction(r) || vpt_match_extended_reduction(r) {
                    let e = vp_new_expression(vpt_expr_type, vpt_expr_members);
                    vp_insert_recipe(e, pb, ip);
                    vp_rauw(vpr[r].def, vpr[e].def);
                }
            }
            r = nx;
        }
    }
}
// convertToStridedAccesses: a gather becomes a strided load only if TTI::isLegalStridedLoadStore, which is false on
// X86 and in the base TTI, so the transform never fires (its SCEV analysis has no effect on the output)
fn vpt_convert_to_strided_accesses() {}
// truncateToMinimalBitwidths(Plan, MinBWs)
fn vpt_truncate_to_minimal_bitwidths() {
    if vp_has_scalar_vf_only() || lmb_keys.len == 0 { return; }
    var processed = hm_new();      // ProcessedTruncs: VPValue -> trunc recipe value
    let ph = vp_vector_preheader();
    var bs: i32[>..<] = [];
    vp_depth_first(vp_vector_loop_region(), true, bs);
    vp_only_basic(bs);
    for b in bs {
        var rs: i32[>..<] = [];
        vp_block_recipes(b, rs);
        for r in rs {
            if vpr[r].dead { continue; }
            let k = vpr[r].kind;
            if k != VPR_WIDEN && k != VPR_WIDEN_CAST && k != VPR_REPLICATE && k != VPR_WIDEN_LOAD && k != VPR_WIDEN_INTRINSIC { continue; }
            let res = vpr[r].def;
            let ui = vpv[res].uv;
            let nb = if ui >= 0 && is_inst(ui) { lmb_lookup(ui) } else { 0 };
            if nb == 0 { continue; }
            if k == VPR_REPLICATE || k == VPR_WIDEN_CAST { continue; }
            let old_ty = vpv[res].ty;
            let ob = ty_bits(ty_scalar(old_ty));
            let nty = ty_int(nb);
            vp_drop_poison_generating_flags(r);
            if k == VPR_WIDEN_LOAD || k == VPR_WIDEN_INTRINSIC {
                if ob != nb {
                    vpb_set_after(r);
                    let ext = vpt_widen_cast(OP_ZEXT, res, old_ty);
                    vp_rauw(res, vpr[ext].def);
                    vp_set_operand(ext, 0, res);
                }
                continue;
            }
            let start: i64 = if vpm_opcode(r, true) == OP_SELECT as i32 && vpm_arity_ok(r, 3) { 1 } else { 0 };
            var nops_: i32[>..<] = [];
            xv_to(vpr[r].ops, nops_);
            for j in start..nops_.len {
                let o = nops_[j];
                if ty_bits(ty_scalar(vp_scalar_type(o))) == nb { continue; }
                var t = hm_get(processed, o as u64, -1) as i32;
                if t < 0 {
                    if vp_is_ir_value(o) { vpb_set_at_end(ph); } else { vpb_set_before(r); }
                    let tr = vpt_widen_cast(OP_TRUNC, o, nty);
                    t = vpr[tr].def;
                    hm_put(processed, o as u64, t as i64);
                }
                nops_[j] = t;
            }
            // VPWidenRecipe::cloneWithOperands
            let nw = vp_clone(r);
            for j in nops_.len { vp_set_operand(nw, j, nops_[j]); }
            if vpm_opcode(r, true) != OP_ICMP as i32 { vpv[vpr[nw].def].ty = nty; }
            vp_insert_before(nw, r);
            var rep = vpr[nw].def;
            if ob != nb {
                vpb_set_after(nw);
                let ext = vpt_widen_cast(OP_ZEXT, rep, old_ty);
                rep = vpr[ext].def;
            }
            vp_rauw(res, rep);
            vp_erase_recipe(r);
        }
    }
}


fn pred_inverse_vpt(p: i64) -> i64 {
    if p == 32 { return 33; } if p == 33 { return 32; }
    if p == 34 { return 37; } if p == 35 { return 36; } if p == 36 { return 35; } if p == 37 { return 34; }
    if p == 38 { return 41; } if p == 39 { return 40; } if p == 40 { return 39; } if p == 41 { return 38; }
    return p;
}
