// Epilogue vectorization. Port of llvm/lib/Transforms/Vectorize/LoopVectorize.cpp: selectBestEpiloguePlan,
// isCandidateForEpilogueVectorization / hasUnsupportedHeaderPhiRecipe, isEpilogueVectorizationProfitable,
// preparePlanForMainVectorLoop, preparePlanForEpilogueVectorLoop, EpilogueVectorizerEpilogueLoop::
// createVectorizedLoopSkeleton, fixScalarResumeValuesFromBypass, connectEpilogueVectorLoop and processLoop's
// epilogue branch; VPlanConstruction.cpp: addIterationCountCheckBlock, addMinimumVectorEpilogueIterationCheck.
//
// The main and the epilogue plan are archive slots (vplan.goose): one is loaded at a time. What the epilogue plan
// needs from the executed main plan (the resume values' IR values) is read out before switching.
//
// Not supported (fail loudly): find-IV / any-of reductions (the frozen start values), partial sub-reductions.
import std;
import ir;
import irutil;
import instinfo;
import flags;
import analyses;
import domtree;
import dtu;
import loopinfo;
import loop_utils;
import profdata;
import scev;
import scev_range;
import tti;
import tti_x86;
import iv_descriptors;
import lv_legality;
import lv_cm;
import lv_cost;
import lv_rtchecks;
import vplan;
import vplan_utils;
import vplan_props;
import vplan_cost;
import vplan_transforms;
import vplan_exec_transforms;
import vplan_execute;
import lv_exec;
import poison;

// ProfitableVFs of computeBestVF: (VF, cost, scalar cost, plan slot)
var lve_prof_vf: i64[>..<];
var lve_prof_cost: i64[>..<];
var lve_prof_sc: i64[>..<];
var lve_prof_plan: i32[>..<];
fn lve_reset() { lve_prof_vf.clear(); lve_prof_cost.clear(); lve_prof_sc.clear(); lve_prof_plan.clear(); }
fn lve_add_profitable(vf: i64, c: i64, sc: i64, plan: i32) { lve_prof_vf.push(vf); lve_prof_cost.push(c); lve_prof_sc.push(sc); lve_prof_plan.push(plan); }
var lve_plans: i32[>..<];        // the planner's VPlans (lvp_plans), for hasPlanWithVF / getPlanFor
fn lve_set_plans(ps: const i32[:]) { lve_plans.clear(); for p in ps { lve_plans.push(p); } }
// getPlanFor(VF): the first plan with VF, -1 if none (hasPlanWithVF)
fn lve_plan_for(vf: i64) -> i32 {
    for p in lve_plans {
        vp_load(p);
        for j in xv_len(vph.vfs) { if xv_get(vph.vfs, j) as i64 == vf { return p; } }
    }
    return -1;
}

// hasUnsupportedHeaderPhiRecipe(Plan) (the loaded plan)
fn lve_has_unsupported_header_phi() -> bool {
    var phis: i32[>..<] = [];
    vp_block_phis(vp_entry_basic_block(vp_vector_loop_region()), phis);
    for r in phis {
        let k = vpr[r].kind;
        if k == VPR_FIRST_ORDER_RECURRENCE_PHI { return true; }
        if k == VPR_WIDEN_INT_OR_FP_INDUCTION && vpv[vpr[r].def].uv < 0 { return true; }
        if k == VPR_REDUCTION_PHI {
            let rk = vpr[r].rdx_kind;
            if rk_is_fp_minmax_num(rk) || rk_is_find_last(rk) || vpv[vpr[r].def].uv < 0 { return true; }
            // FindIV reductions with a sunk expression: a non-VPInstruction user of ComputeReductionResult
            if rk_is_find_iv(rk) {
                let rr = vp_find_compute_reduction_result(r);
                if rr < 0 { fatal("internal: loop-vectorize: FindIV reduction must have ComputeReductionResult"); }
                let rv = vpr[rr].def;
                for j in vp_num_users(rv) { if vpr[vp_user(rv, j)].kind != VPR_INSTRUCTION { return true; } }
            }
        }
    }
    return false;
}
// the effective VF of the loaded plan: 1 if the exiting branch is BranchOnCount(add(CanonicalIV, UF), _)
fn lve_effective_vf(vf: i64) -> i64 {
    let region = vp_vector_loop_region();
    let exiting = vp_exiting_basic_block(region);
    let t = vpb[exiting].last;
    if t >= 0 && vpm_vpi_r(t, VPI_BRANCH_ON_COUNT, 2) {
        let a = vp_def(vp_op(t, 0));
        if a >= 0 && vpr[a].kind == VPR_INSTRUCTION && vpr[a].opcode == OP_ADD as i32 &&
           vp_op(a, 0) == vpb[region].can_iv && vp_op(a, 1) == vph.uf { return 1; }
    }
    return vf;
}

// selectBestEpiloguePlan(MainPlan, MainLoopVF, IC): an archive slot holding the epilogue plan, or -1
fn lve_select_best_epilogue_plan(main_slot: i32, main_vf0: i64, ic: i64, pse: i32, l: i32, fv: i32) -> i32 {
    if !flag_bool("enable-epilogue-vectorization", true) { lv_dbg("LEV: Epilogue vectorization is disabled.\n"); return -1; }
    if !cm_is_epilogue_allowed() { lv_dbg("LEV: Unable to vectorize epilogue because no epilogue is allowed.\n"); return -1; }
    if cm_mask_partial_aliasing() { lv_dbg("LEV: Epilogue vectorization not supported with alias masking.\n"); return -1; }
    vp_load(main_slot);
    if lve_has_unsupported_header_phi() || lvx_exiting_block(l) != loop_latch(l) {
        lv_dbg("LEV: Unable to vectorize epilogue because the loop is not a supported candidate.\n");
        return -1;
    }
    let forced = flag_int("epilogue-vectorization-force-VF", 0);
    if forced != 0 && forced != 1 {
        if forced >= ic * main_vf0 {
            lv_dbg("LEV: Forced epilogue VF results in dead epilogue vector loop, skipping vectorizing epilogue.\n");
            return -1;
        }
        lv_dbg("LEV: Epilogue vectorization factor is forced.\n");
        let p = lve_plan_for(forced);
        if p >= 0 {
            vp_duplicate_load(p);
            vp_set_vf(forced);
            return vp_save();
        }
        lv_dbg("LEV: Epilogue vectorization forced factor is not viable.\n");
        return -1;
    }
    if func_has_fn_attr(fv, AK_OptimizeForSize) || func_has_fn_attr(fv, AK_MinSize) {
        lv_dbg("LEV: Epilogue vectorization skipped due to opt for size.\n");
        return -1;
    }
    // isEpilogueVectorizationProfitable(VF, IC): TTI::preferEpilogueVectorization(VF * IC) and the minimum VF
    let pref = if tti_kind == TTI_X86 { x86_max_interleave_factor_lv(main_vf0 * ic) > 1 } else { true };
    let minvf = if flag_given("epilogue-vectorization-minimum-VF") { flag_int("epilogue-vectorization-minimum-VF", 16) } else { 16 };
    if !pref || main_vf0 * ic < minvf {
        lv_dbg("LEV: Epilogue vectorization is not profitable for this loop\n");
        return -1;
    }
    vp_load(main_slot);
    let main_vf = lve_effective_vf(main_vf0);
    let main_tail_folded = vp_has_tail_folded();
    let tc_ty = lvl_widest_ind_ty;
    let tc = vp_scev_for_value(vph.trip_count, pse, -1);
    if sc_is_cnc(tc) { fatal("internal: loop-vectorize: Trip count SCEV must be computable"); }
    let rem = sc_get_urem(tc, sc_get_constant_ty(tc_ty, (main_vf * ic) as u64, false));
    if sc_is_zero(rem) { return -1; }
    var max_tc = main_vf * ic - 1;
    if sc_is_known_predicate(P_ULT_LV, rem, sc_get_constant_ty(tc_ty, max_tc as u64, false)) {
        max_tc = ap_zext_u64(sc_get_unsigned_range_max(rem)) as i64;
    }
    if lv_dbg_on() { var s: u8[>..] = []; s.append("LEV: Maximum Trip Count for Epilogue: "); format(s, max_tc); s.append("\n"); write_stderr(s); }
    var rvf: i64 = 1;
    var rcost: i64 = 0;
    var rsc: i64 = 0;
    var best: i32 = -1;
    for k in lve_prof_vf.len {
        let nvf = lve_prof_vf[k];
        let p = lve_plan_for(nvf);
        if p < 0 { continue; }
        vp_load(p);
        let evf = lve_effective_vf(nvf);
        if evf > main_vf { continue; }
        if sc_is_known_predicate(P_UGT_LV, sc_get_constant_ty(tc_ty, evf as u64, false), rem) { continue; }
        if rvf == 1 || vpc_is_more_profitable(lve_prof_cost[k], nvf, lve_prof_sc[k], rcost, rvf, rsc, max_tc, !main_tail_folded) {
            rvf = nvf; rcost = lve_prof_cost[k]; rsc = lve_prof_sc[k]; best = p;
        }
    }
    if best < 0 { return -1; }
    if lv_dbg_on() { var s: u8[>..] = []; s.append("LEV: Vectorizing epilogue loop with VF = "); format(s, rvf); s.append("\n"); write_stderr(s); }
    vp_duplicate_load(best);
    vp_set_vf(rvf);
    return vp_save();
}
let P_ULT_LV: i64 = 36;
let P_UGT_LV: i64 = 34;
fn ap_zext_u64(a: AP) -> u64 { a.lo as u64 }

// ---------------------------------------------------------------------------------------------
// preparePlanForMainVectorLoop(MainPlan, EpiPlan) on the loaded main plan: the ResumeForEpilogue recipes of the
// scalar header phis (returned in `resume`)
// the AddFreezeForFindLastIVReductions lambda of preparePlanForMainVectorLoop (on the loaded plan)
fn lve_add_freeze_for_find_last_iv_reductions(update_resume_phis: bool) {
    var rs: i32[>..<] = [];
    vp_block_recipes(vp_middle_block(), rs);
    for r in rs {
        if vpr[r].kind != VPR_INSTRUCTION || !vp_is_vpi(r, OP_SELECT as i32) || !vpm_arity_ok(r, 3) { continue; }
        // matchFindIVResult(VPI, m_VPValue(), m_VPValue(OrigStart))
        let c = vp_def(vp_op(r, 0));
        if c < 0 || vpm_opcode(c, true) != OP_ICMP as i32 || !vpm_arity_ok(c, 2) || vpr[c].f.pred != 33 { continue; }
        if !vpm_vpi_r(vp_def(vp_op(c, 0)), VPI_COMPUTE_REDUCTION_RESULT, 1) { continue; }
        if !vpm_vpi_r(vp_def(vp_op(r, 1)), VPI_COMPUTE_REDUCTION_RESULT, 1) { continue; }
        let orig = vp_op(r, 2);
        if is_guaranteed_not_to_be_undef_or_poison(vp_ir(orig), -1, 0) { continue; }
        vpb_set_at_end(vph.entry);
        let fz = vpb_nary(OP_FREEZE as i32, [orig], vpf_none(), -1, "fr", -1);
        vp_set_operand(r, 2, vpr[fz].def);
        if update_resume_phis { vp_replace_uses_with_if(orig, vpr[fz].def) { u, k => u != fz && vp_is_vp_phi(u) }; }
    }
}
fn lve_prepare_main(resume: i32[>..<]&) {
    lve_add_freeze_for_find_last_iv_reductions(true);
    let region = vp_vector_loop_region();
    let term = vpb[vp_exiting_basic_block(region)].last;
    if !vpm_vpi_r(term, VPI_BRANCH_ON_COUNT, 2) { fatal("internal: loop-vectorize: must match vector trip count"); }
    let vtc = vp_op(term, 1);
    let sph = vp_scalar_preheader();
    var phis: i32[>..<] = [];
    vp_block_phis(sph, phis);
    var rphi: i32 = -1;
    for r in phis {
        if vpr[r].kind == VPR_INSTRUCTION && vpr[r].opcode == OP_PHI as i32 && vp_nops(r) == 2 &&
           vp_op(r, 0) == vtc && vp_is_const_int_zero(vp_op(r, 1)) { rphi = r; break; }
    }
    if rphi < 0 {
        let ty = vp_scalar_type(vtc);
        vpb_set_at(sph, vpb[sph].first);
        rphi = vpb_scalar_phi([vtc, vp_const_int(ty, 0)], -1, "vec.epilog.resume.val", vpf_none(), -1);
    } else {
        vpr[rphi].name = intern("vec.epilog.resume.val");
        if vpb[sph].first != rphi { vp_move_before(rphi, sph, vpb[sph].first); }
    }
    vpb_set_at_end(sph);
    vpb_nary0(VPI_RESUME_FOR_EPILOGUE, [vp_val(rphi), vp_op(rphi, 1)]);
    resume.clear();
    var hphis: i32[>..<] = [];
    vp_block_phis(vph.scalar_header, hphis);
    for r in hphis {
        let mrp = vp_op(r, 0);
        let bypass = vp_op(vp_def(mrp), 1);
        vpb_set_at_end(sph);
        resume.push(vpb_nary0(VPI_RESUME_FOR_EPILOGUE, [mrp, bypass]));
    }
}

// addIterationCountCheckBlock(Plan, VF, UF, RequiresScalarEpilogue, OrigLoop, MinItersBypassWeights, DL, PSE)
fn lve_add_iteration_count_check_block(vf: i64, uf: i64, rse: bool, l: i32, bw: bool, dl: i32, pse: i32) {
    let cb = vp_create_basic_block("vector.main.loop.iter.check");
    // insertCheckBlockBeforeVectorLoop
    let vector_ph = vp_vector_preheader();
    let sph = vp_scalar_preheader();
    let pre = vp_single_pred(vector_ph);
    vpbu_insert_on_edge(pre, vector_ph, cb);
    vpbu_connect(cb, sph);
    vp_swap_succs(cb);
    let np = vp_npreds(sph);
    var phis: i32[>..<] = [];
    vp_block_phis(sph, phis);
    for r in phis {
        if vp_nops(r) != np - 1 { fatal("internal: must have incoming values for all predecessors"); }
        vp_add_operand(r, vp_op(r, np - 2));
    }
    vpx_add_minimum_iteration_check_in(vf, uf, 0, rse, false, l, dl, pse, bw, cb);
}

// the main plan's resume values, read out after it executed: (scalar header IR phi, IR value of its
// ResumeForEpilogue) and the canonical IV's resume value
var lve_rv_phi: i32[>..<];
var lve_rv_val: i32[>..<];
var lve_rv_byp: i32[>..<];   // the IR value of the ResumeForEpilogue's bypass operand (-1 when it has none)
var lve_insts_to_move: i32[>..<];
var lve_can_resume: i32 = -1;
fn lve_read_main_resume_values(resume: const i32[:]) {
    lve_rv_phi.clear(); lve_rv_val.clear(); lve_rv_byp.clear();
    var hphis: i32[>..<] = [];
    vp_block_phis(vph.scalar_header, hphis);
    if hphis.len != resume.len { fatal("internal: loop-vectorize: resume values do not match the scalar header phis"); }
    for k in hphis.len {
        lve_rv_phi.push(vpr[hphis[k]].ir_inst);
        lve_rv_val.push(vpv[vp_val(resume[k])].uv);
        lve_rv_byp.push(if vp_nops(resume[k]) > 1 { vpv[vp_op(resume[k], 1)].uv } else { -1 });
    }
    let first = vp_first_non_phi(vp_scalar_preheader());
    if first < 0 || !vpm_vpi_r(first, VPI_RESUME_FOR_EPILOGUE, 2) { fatal("internal: loop-vectorize: expected the canonical ResumeForEpilogue"); }
    lve_can_resume = vpv[vp_val(first)].uv;
}
fn lve_bypass_for(phi: i32) -> i32 {
    for k in lve_rv_phi.len { if lve_rv_phi[k] == phi { return lve_rv_byp[k]; } }
    return -1;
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
fn lve_resume_for(phi: i32) -> i32 {
    for k in lve_rv_phi.len { if lve_rv_phi[k] == phi { return lve_rv_val[k]; } }
    fatal("internal: loop-vectorize: no ResumeForEpilogue for a header phi");
    return -1;
}

// preparePlanForEpilogueVectorLoop(MainPlan, Plan, L, ExpandedSCEVs, EPI, LVP, Config, SE, ResumeValues) on the
// loaded epilogue plan; returns EPI.VectorTripCount (InstsToMove in lve_insts_to_move)
var lve_to_frozen_k: i32[>..<];
var lve_to_frozen_v: i32[>..<];
fn lve_prepare_epilogue(main_vf: i64, main_uf: i64, epi_vf: i64, epi_uf: i64) -> i32 {
    lve_insts_to_move.clear(); lve_to_frozen_k.clear(); lve_to_frozen_v.clear();
    let region = vp_vector_loop_region();
    let header = vp_entry_basic_block(region);
    vpb[header].name = intern("vec.epilog.vector.body");
    let iv = vpb[region].can_iv;
    let ep = lve_can_resume;
    var vtc: i32 = -1;
    if is_inst_op(ep, OP_PHI) {
        for k in phi_nincoming(ep) {
            let inc = phi_value(ep, k);
            if vals[inc].kind == VK_CINT && cint_is_zero(inc) { continue; }
            if vtc >= 0 { fatal("internal: loop-vectorize: Must only have a single non-zero incoming value"); }
            vtc = inc;
        }
        if vtc < 0 { vtc = phi_value(ep, 0); }
    } else {
        vtc = ep;
    }
    let vpv_ = vp_live_in(ep);
    vpb_set_at(header, vp_first_non_phi(header));
    let add = vpb_add(iv, vpv_, -1, "", false, false);
    let inc = vpx_find_canonical_iv_increment(region);
    if inc < 0 { fatal("internal: loop-vectorize: Must have a canonical IV increment at this point"); }
    vp_replace_uses_with_if(iv, vp_val(add)) { u, k => u != add && u != inc };
    vpb_set_after(inc);
    let off = vpb_add(vp_val(inc), vpv_, -1, "", false, false);
    vp_rauw(vp_val(inc), vp_val(off));
    vp_set_operand(off, 0, vp_val(inc));
    // the start values of the header phis
    var phis: i32[>..<] = [];
    vp_block_phis(header, phis);
    for r in phis {
        var resume_v: i32 = -1;
        if vpr[r].kind == VPR_REDUCTION_PHI {
            let rk = vpr[r].rdx_kind;
            resume_v = lve_resume_for(vpv[vpr[r].def].uv);
            let rdx = vp_find_user_recipe_vpi(vp_op(r, 1), VPI_COMPUTE_REDUCTION_RESULT);
            if rdx < 0 { fatal("internal: loop-vectorize: expected to find reduction result"); }
            // FindIV: select(icmp ne RdxResult, Sentinel), RdxResult, Start
            var sentinel: i32 = -1;
            let rv = vpr[rdx].def;
            for j in vp_num_users(rv) {
                let u = vp_user(rv, j);
                if vpm_opcode(u, true) == OP_ICMP as i32 && vpm_arity_ok(u, 2) && vpr[u].f.pred == 33 && vp_op(u, 0) == rv {
                    sentinel = vp_op(u, 1);
                    break;
                }
            }
            if rk_is_any_of(rk) || sentinel >= 0 {
                let start_v = lve_bypass_for(vpv[vpr[r].def].uv);
                if start_v < 0 { fatal("internal: loop-vectorize: expected live-in or Freeze"); }
                let rbb = inst_parent(resume_v);
                vxb_set_before(first_non_phi(rbb));
                if rk_is_any_of(rk) {
                    resume_v = vxb_cmp(33, resume_v, start_v, "");
                    if is_inst(resume_v) { lve_insts_to_move.push(resume_v); }
                } else {
                    if is_inst_op(start_v, OP_FREEZE) { lve_to_frozen_k.push(op(start_v, 0)); lve_to_frozen_v.push(start_v); }
                    let cmp = vxb_cmp(32, resume_v, start_v, "");
                    if is_inst(cmp) { lve_insts_to_move.push(cmp); }
                    resume_v = vxb_select(cmp, vp_ir(sentinel), resume_v, "");
                    if is_inst(resume_v) { lve_insts_to_move.push(resume_v); }
                }
                vp_set_operand(r, 0, vp_live_in(resume_v));
                continue;
            }
            let start = vp_op(r, 0);
            let sd = vp_def(start);
            if sd >= 0 && vpr[sd].kind == VPR_INSTRUCTION {
                if vpr[sd].opcode != VPI_REDUCTION_START_VECTOR { fatal("internal: loop-vectorize: unexpected start value"); }
                if vpr[r].rdx_scale > 1 && rk_is_sub(rk) { vp_unported("epilogue vectorization of partial sub-reductions"); }
                vp_set_operand(sd, 0, vp_live_in(resume_v));
                continue;
            }
        } else {
            resume_v = lve_resume_for(vpv[vpr[r].def].uv);
        }
        vp_set_operand(r, 0, vp_live_in(resume_v));
    }
    // re-use the expanded SCEVs of the main plan
    var rs: i32[>..<] = [];
    vp_block_recipes(vph.entry, rs);
    for r in rs {
        if vpr[r].kind == VPR_INSTRUCTION && vpr[r].opcode == OP_FREEZE as i32 {
            let x = vp_ir(vp_op(r, 0));
            var fz: i32 = -1;
            for j in lve_to_frozen_k.len { if lve_to_frozen_k[j] == x { fz = lve_to_frozen_v[j]; } }
            if fz < 0 { fatal("internal: loop-vectorize: no frozen value of the main plan"); }
            vp_rauw(vpr[r].def, vp_live_in(fz));
            continue;
        }
        if vpr[r].kind != VPR_EXPAND_SCEV { continue; }
        let e = vpr[r].expr;
        let x = lvx_expanded_scev(e);
        if x < 0 { fatal("internal: loop-vectorize: the SCEV was not expanded for the main loop"); }
        let ev = vp_live_in(x);
        vp_rauw(vpr[r].def, ev);
        if vph.trip_count == vpr[r].def { vph.trip_count = ev; }
        vp_erase_recipe(r);
    }
    let main_step = main_vf * main_uf;
    let epi_step = epi_vf * epi_uf;
    lve_add_minimum_vector_epilogue_iteration_check(vtc, lvx_requires_scalar_epilogue(), epi_vf, epi_uf, main_step, epi_step);
    return vtc;
}

// addMinimumVectorEpilogueIterationCheck(Plan, VectorTripCount, RequiresScalarEpilogue, EpilogueVF, EpilogueUF,
// MainLoopStep, EpilogueLoopStep, SE)
fn lve_add_minimum_vector_epilogue_iteration_check(vtc: i32, rse: bool, epi_vf: i64, epi_uf: i64, main_step: i64, epi_step: i64) {
    let tc = vph.trip_count;
    let tcv = vp_ir(tc);
    let entry = vph.entry;
    vpb_set_at_end(entry);
    let vfxuf = vp_get_or_create_value_for_scev_at_end(sc_get_constant_ty(vals[tcv].ty, (epi_vf * epi_uf) as u64, false));
    vpb_set_at_end(entry);
    let count = vpb_sub(tc, vp_live_in(vtc), -1, "n.vec.remaining", false, false);
    let p: i64 = if rse { 37 } else { 36 };
    let check = vpb_icmp(p, vp_val(count), vfxuf, -1, "min.epilog.iters.check");
    let br = vpb_nary0(VPI_BRANCH_ON_COND, [vp_val(check)]);
    let skip = if main_step < epi_step { main_step } else { epi_step };
    let ws: u64[2] = [skip as u64, (main_step - skip) as u64];
    vp_md_set(br, md_kind_id("prof"), pd_create(ws, false));
}
// VPBuilder::createExpandSCEV(Expr) at the builder's insert point (a VPExpandSCEVRecipe; expandSCEVs turns it into
// the expanded value, a constant here)
fn vp_get_or_create_value_for_scev_at_end(e: i32) -> i32 {
    let r = vp_new_single_def(VPR_EXPAND_SCEV, [], sc_ty(e), -1, -1);
    vpr[r].expr = e;
    vpb_insert(r);
    return vp_val(r);
}

// fixScalarResumeValuesFromBypass(BypassBlock, L, BestEpiPlan, ResumeValues) (the epilogue plan is loaded)
fn lve_fix_scalar_resume_values_from_bypass(bypass: i32, l: i32) {
    let ph = loop_preheader(l);
    var preds: i32[>..<] = [];
    each_pred(ph) { p => preds.push(p); };
    for pred in preds {
        var i = block_first(ph);
        while i >= 0 && iop(i) == OP_PHI {
            if phi_block_index(i, pred) < 0 { phi_add_incoming(i, phi_value(i, phi_block_index(i, bypass)), pred); }
            i = inst_next(i);
        }
    }
    let sph = vp_scalar_preheader();
    if vp_npreds(sph) == 0 { return; }
    var hphis: i32[>..<] = [];
    vp_block_phis(vph.scalar_header, hphis);
    let n = if hphis.len < lve_rv_val.len { hphis.len } else { lve_rv_val.len };
    for k in n {
        let ir = vpr[hphis[k]].ir_inst;
        let epi_rp = phi_value(ir, phi_block_index(ir, ph));
        if phi_block_index(epi_rp, bypass) < 0 { continue; }
        let main_rp = lve_rv_val[k];
        let v = phi_value(main_rp, phi_block_index(main_rp, bypass));
        set_op(epi_rp, phi_block_index(epi_rp, bypass), v);
    }
}

// connectEpilogueVectorLoop(EpiPlan, L, EPI, DT, Checks, InstsToMove, ResumeValues)
fn lve_connect_epilogue_vector_loop(l: i32, fv: i32, main_iter_check: i32, epi_iter_check: i32) {
    let check = vpb[vph.entry].irbb;
    let epi_ph = term_succ(block_terminator(check), 1);
    dtu_begin(fv, true, false, false);
    fn redirect(bb: i32, nsucc: i32) {
        let t = block_terminator(bb);
        for k in nops(t) { if op(t, k) == check { set_op(t, k, nsucc); } }
        dtu_apply_updates([DTUpdate { kind: DT_DELETE, from: bb, to: check }, DTUpdate { kind: DT_INSERT, from: bb, to: nsucc }]);
    }
    redirect(main_iter_check, epi_ph);
    let sph = vpb[vp_scalar_preheader()].irbb;
    redirect(epi_iter_check, sph);
    let sc, scev_bb = lrt_scev_checks();
    let mc, mem_bb = lrt_mem_checks();
    if scev_bb >= 0 { redirect(scev_bb, sph); }
    if mem_bb >= 0 { redirect(mem_bb, sph); }
    // the phis of vec.epilog.iter.check move to the epilogue preheader
    var phis: i32[>..<] = [];
    var i = block_first(check);
    while i >= 0 && iop(i) == OP_PHI { phis.push(i); i = inst_next(i); }
    let check_pred = single_pred(check);
    for p in phis {
        inst_move_before(p, first_non_phi(epi_ph));
        for k in phi_nincoming(p) { if phi_block(p, k) == check_pred { phi_set_block(p, k, check); } }
        if phi_block_index(p, epi_iter_check) < 0 { continue; }
        phi_remove_incoming_block(p, epi_iter_check, false);
        if scev_bb >= 0 { phi_remove_incoming_block(p, scev_bb, false); }
        if mem_bb >= 0 { phi_remove_incoming_block(p, mem_bb, false); }
    }
    let mip = first_non_phi(epi_ph);
    for x in lve_insts_to_move { inst_move_before(x, mip); }
    lve_fix_scalar_resume_values_from_bypass(check, l);
    var dead: i32[>..<] = [];
    var j = block_first(epi_ph);
    while j >= 0 && iop(j) == OP_PHI { if vals[j].first_use < 0 { dead.push(j); } j = inst_next(j); }
    for d in dead { inst_erase_from_parent(d); }
    dtu_end();
}

// processLoop's epilogue branch: the best plan is loaded (slot `main_slot`)
fn lve_execute_best_plan(vf: i64, ic: i64, min_profitable_tc: i64) -> bool {
    if vf == 1 && ic <= 1 { return false; }
    let main_slot = vp_cur_slot;
    if main_slot < 0 { return lv_execute_best_plan(vf, ic, min_profitable_tc); }
    let epi_slot = lve_select_best_epilogue_plan(main_slot, vf, ic, lvx_pse, lvx_l, lvx_fv);
    vp_load(main_slot);
    if epi_slot < 0 { return lv_execute_best_plan(vf, ic, min_profitable_tc); }
    lvx_check_discriminators();
    let l = lvx_l;
    let latch = loop_latch(l);
    let has_bw = inst_get_md(block_terminator(latch), md_kind_id("prof")) >= 0;
    // the epilogue plan's names
    vp_load(epi_slot);
    let epi_vf = vp_single_vf();
    vpb[vp_middle_block()].name = intern("vec.epilog.middle.block");
    vpb[vp_vector_preheader()].name = intern("vec.epilog.ph");
    lve_add_freeze_for_find_last_iv_reductions(false);
    vp_save_to(epi_slot);
    // the main plan
    vp_load(main_slot);
    var resume: i32[>..<] = [];
    lve_prepare_main(resume);
    let pred = loop_predecessor(l);
    let dl = inst_get_md(block_terminator(pred), 0);
    vpx_add_minimum_iteration_check(epi_vf, 1, 0, lvx_requires_scalar_epilogue(), vp_has_tail_folded(), l, dl, lvx_pse, has_bw);
    lvx_attach_runtime_checks(has_bw);
    lve_add_iteration_count_check_block(vf, ic, lvx_requires_scalar_epilogue(), l, has_bw, dl, lvx_pse);
    if lv_dbg_on() {
        var s: u8[>..] = [];
        s.append("Create Skeleton for epilogue vectorized loop (first pass)\nMain Loop VF:"); format(s, vf);
        s.append(", Main Loop UF:"); format(s, ic); s.append(", Epilogue Loop VF:"); format(s, epi_vf);
        s.append(", Epilogue Loop UF:1\n");
        write_stderr(s);
    }
    lvx_execute_plan_kind(vf, ic, LVX_KIND_MAIN);
    // EPI fields from the generated IR
    let entry_bb = vpb[vph.entry].irbb;
    set_name(entry_bb, "iter.check");
    var last_check = entry_bb;
    let sc, scev_bb = lrt_scev_checks();
    let mc, mem_bb = lrt_mem_checks();
    if mem_bb >= 0 { last_check = mem_bb; } else if scev_bb >= 0 { last_check = scev_bb; }
    let sph = loop_preheader(l);
    let bi = block_terminator(last_check);
    let main_iter_check = term_succ(bi, if term_succ(bi, 0) == sph { 1 } else { 0 });
    lve_read_main_resume_values(resume);
    vp_save_to(main_slot);
    // the epilogue plan
    vp_load(epi_slot);
    let ovtc = lve_prepare_epilogue(vf, ic, epi_vf, 1);
    lvx_attach_runtime_checks(has_bw);
    if lv_dbg_on() {
        var s: u8[>..] = [];
        s.append("Create Skeleton for epilogue vectorized loop (second pass)\nEpilogue Loop VF:"); format(s, epi_vf);
        s.append(", Epilogue Loop UF:1\n");
        write_stderr(s);
    }
    lvx_execute_plan_kind(epi_vf, 1, LVX_KIND_EPILOGUE);
    lve_connect_epilogue_vector_loop(l, lvx_fv, main_iter_check, entry_bb);
    return true;
}
