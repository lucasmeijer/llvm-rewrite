// The processLoop tail after computeBestVF and LoopVectorizationPlanner::executePlan
// (llvm/lib/Transforms/Vectorize/LoopVectorize.cpp: processLoop's runtime-check / diagnostics / epilogue decisions,
// addMinimumIterationCheck, attachRuntimeChecks, executePlan, createVectorizedLoopSkeleton / createScalarPreheader,
// replaceVPBBWithIRVPBB, updateLoopMetadataAndProfileInfo, fixVectorizedLoop / legacyCSE;
// LoopVectorizeHints::setAlreadyVectorized from LoopVectorizationLegality.cpp; addRuntimeUnrollDisableMetaData).
import std;
import ir;
import irutil;
import instinfo;
import flags;
import analyses;
import domtree;
import dtu;
import loopinfo;
import loop_md;
import loop_utils;
import loopsimplify;
import profdata;
import psi;
import scev;
import scev_update;
import tti;
import iv_descriptors;
import lv_legality;
import lv_cm;
import lv_rtchecks;
import loop_unroll;
import vplan;
import vplan_utils;
import vplan_props;
import vplan_transforms;
import vplan_exec_transforms;
import vplan_execute;

var lvx_l: i32 = -1;
var lvx_pse: i32 = -1;
var lvx_fv: i32 = -1;

fn lvx_setup(l: i32, pse: i32, fv: i32) { lvx_l = l; lvx_pse = pse; lvx_fv = fv; }

// requiresScalarEpilogue(Plan, VF): the middle block branches unconditionally to the scalar preheader
fn lvx_requires_scalar_epilogue() -> bool { vp_single_succ(vp_middle_block()) == vp_scalar_preheader() }

// the processLoop tail for the loaded best plan with VF `vf` and interleave count `ic` (user-forced)
fn lv_execute_best_plan(vf: i64, ic: i64, min_profitable_tc: i64) -> bool {
    if vf == 1 && ic <= 1 { return false; }
    lvx_check_discriminators();
    let latch = loop_latch(lvx_l);
    let has_bw = inst_get_md(block_terminator(latch), md_kind_id("prof")) >= 0;
    let pred = loop_predecessor(lvx_l);
    vpx_add_minimum_iteration_check(vf, ic, min_profitable_tc, lvx_requires_scalar_epilogue(), vp_has_tail_folded(), lvx_l,
                                    inst_get_md(block_terminator(pred), 0), lvx_pse, has_bw);
    lvx_attach_runtime_checks(has_bw);
    lvx_execute_plan(vf, ic);
    return true;
}

// VPTransformState::setDebugLocFrom multiplies the duplication factor of the locations (DILocation discriminators)
fn lvx_check_discriminators() {
    if func_subprogram(lvx_fv) >= 0 && di_debug_info_for_profiling(func_subprogram(lvx_fv)) && !flag_bool("enable-fs-discriminator", false) {
        vp_unported("duplication-factor discriminators (debug-info-for-profiling)");
    }
}
// VPlanTransforms::materializeAliasMask(Plan, AliasCheckVPBB, DiffChecks): the AND of the
// llvm.loop.dependence.war.mask of every diff check replaces the incoming alias mask; returns the clamped VF
// (NumActiveLanes of the mask, zext-or-trunc to the canonical IV type)
fn lvx_materialize_alias_mask(check: i32) -> i32 {
    vpb_set_at_end(check);
    var inc: i32 = -1;
    var r = vpb[vp_vector_preheader()].first;
    while r >= 0 { if vpr[r].kind == VPR_INSTRUCTION && vpr[r].opcode == VPI_INCOMING_ALIAS_MASK { inc = r; break; } r = vpr[r].next; }
    if inc < 0 { fatal("internal: loop-vectorize: Expected an alias mask!"); }
    var mask: i32 = -1;
    var k: i64 = 0;
    while k < rpc_diff.len {
        var src = vp_get_or_create_value_for_scev(rpc_diff[k]);
        var sink = vp_get_or_create_value_for_scev(rpc_diff[k + 1]);
        let size = rpc_diff[k + 2] as i64;
        let freeze = rpc_diff[k + 3] != 0;
        k += 4;
        let at = vp_scalar_type(src);
        vpb_set_at_end(check);
        if freeze {
            src = vp_val(vpb_nary(OP_FREEZE as i32, [src], vpf_none(), -1, "", at));
            sink = vp_val(vpb_nary(OP_FREEZE as i32, [sink], vpf_none(), -1, "", at));
        }
        let w = vp_new_single_def(VPR_WIDEN_INTRINSIC, [src, sink, vp_const_int(at, size as u64)], T_I1, -1, -1);
        vpr[w].iid = IID_loop_dependence_war_mask;
        vpb_insert(w);
        if mask >= 0 { mask = vp_val(vpb_nary(OP_AND as i32, [mask, vpr[w].def], vp_default_flags(OP_AND as i32, -1), -1, "", -1)); }
        else { mask = vpr[w].def; }
    }
    let ivty = vpv[vpb[vp_vector_loop_region()].can_iv].ty;
    let ity = ty_int(dl_ptr(0).idx);
    let na = vp_val(vpb_nary(VPI_NUM_ACTIVE_LANES, [mask], vpf_none(), -1, "num.active.lanes", ity));
    let cvf = vpb_scalar_zext_or_trunc(na, ivty, ity, -1);
    vp_rauw(vpr[inc].def, mask);
    return cvf;
}
// VPlanTransforms::materializeAliasMaskCheckBlock: "vector.clamped.vf.check" bypasses the vector loop when the
// clamped VF is at most 1 or the step could overflow; VF and VFxUF become the clamped VF
fn lvx_materialize_alias_mask_check_block(has_bw: bool) {
    let check = vp_create_basic_block("vector.clamped.vf.check");
    let cvf = lvx_materialize_alias_mask(check);
    vpb_set_at_end(check);
    let tcty = vp_scalar_type(vph.trip_count);
    let is_scalar = vpb_icmp(P_ULE, cvf, vp_const_int(tcty, 1), -1, "vf.is.scalar");
    let wmask: u64 = if ty_bits(tcty) >= 64 { 0xFFFFFFFFFFFFFFFF } else { ((1 as u64) << (ty_bits(tcty) as u64)) - 1 };
    let dist = vpb_sub(vp_const_int(tcty, wmask), vph.trip_count, -1, "", false, false);
    let tcc = vpb_icmp(P_ULT, vpr[dist].def, cvf, -1, "vf.step.overflow");
    let cond = vpb_nary(OP_OR as i32, [vpr[is_scalar].def, vpr[tcc].def], vp_default_flags(OP_OR as i32, -1), -1, "", -1);
    lvx_attach_vp_check_block(vpr[cond].def, check, has_bw);
    vpx_materialize_vector_trip_count(vp_vector_preheader(), true, false, vph.vfxuf);
    if xv_get(vph.ufs, 0) != 1 { fatal("internal: loop-vectorize: Clamped VF not supported with interleaving"); }
    vp_rauw(vph.vf, cvf);
    vp_rauw(vph.vfxuf, cvf);
}
// attachRuntimeChecks(Plan, RTChecks, HasBranchWeights)
fn lvx_attach_runtime_checks(has_bw: bool) {
    let sc, sb = lrt_scev_checks();
    if sb >= 0 && pred_count(sb) == 0 { lvx_attach_check_block(sc, sb, has_bw); }
    let mc, mb = lrt_mem_checks();
    if mb >= 0 && pred_count(mb) == 0 {
        if lv_opt_for_size {
            lv_analysis_at_loop(lvx_l, "Code-size may be reduced by not forcing vectorization, or by source-code modifications eliminating the need for runtime checks (e.g., adding 'restrict').");
        }
        lvx_attach_check_block(mc, mb, has_bw);
    }
}
// VPlanTransforms::attachCheckBlock: insertCheckBlockBeforeVectorLoop + addBypassBranch
fn lvx_attach_check_block(cond: i32, bb: i32, has_bw: bool) {
    lvx_attach_vp_check_block(vp_live_in(cond), vp_create_ir_basic_block(bb), has_bw);
}
// attachVPCheckBlock(Plan, Cond, CheckBlock, AddBranchWeights): insertCheckBlockBeforeVectorLoop + addBypassBranch
fn lvx_attach_vp_check_block(cv: i32, cb: i32, has_bw: bool) {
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
    let dl = vpv[vpb[vp_vector_loop_region()].can_iv].dl;
    vpb_set_at_end(cb);
    let t = vpb_nary(VPI_BRANCH_ON_COND, [cv], vpf_none(), dl, "", -1);
    // CheckBypassWeights
    if has_bw { let ws: u64[2] = [1, 127]; vp_md_set(t, md_kind_id("prof"), pd_create(ws, false)); }
}

fn lvx_epilogue_candidate(vf: i64, ic: i64) -> bool {
    if !flag_bool("enable-epilogue-vectorization", true) { return false; }
    if !lvx_epilogue_allowed { return false; }
    // (not with alias masking)
    if cm_mask_partial_aliasing() { return false; }
    if lvx_exiting_block(lvx_l) != loop_latch(lvx_l) { return false; }
    if func_has_fn_attr(lvx_fv, AK_OptimizeForSize) || func_has_fn_attr(lvx_fv, AK_MinSize) { return false; }
    let mif = if tti_kind == TTI_X86 { x86_max_interleave_factor_lv(vf * ic) } else { 1 };
    if mif <= 1 { return false; }
    let minvf = if flag_given("epilogue-vectorization-minimum-VF") { flag_int("epilogue-vectorization-minimum-VF", 16) } else { 16 };
    let r = vf * ic >= minvf;
    if r { lv_vf_unported_if_scalable("epilogue vectorization"); }
    return r;
}
var lvx_epilogue_allowed: bool = true;
fn x86_max_interleave_factor_lv(vf: i64) -> i64 { x86_max_interleave_factor(vf) }
fn lvx_exiting_block(l: i32) -> i32 {
    var ex: i32[>..<] = [];
    loop_exiting_blocks(l, ex);
    return if ex.len == 1 { ex[0] } else { -1 };
}

// EpilogueVectorizerEpilogueLoop::createVectorizedLoopSkeleton: a new scalar preheader; the previous one becomes the
// epilogue plan's entry (vec.epilog.iter.check)
fn lvx_epilogue_skeleton() -> i32 {
    let ph = loop_preheader(lvx_l);
    let nsph = lu_split_block_named(ph, block_terminator(ph), "vec.epilog.scalar.ph", false);
    let osph = single_pred(nsph);
    set_name(osph, "vec.epilog.iter.check");
    let ne = vp_create_ir_basic_block(osph);
    let oe = vph.entry;
    var rs: i32[>..<] = [];
    vp_block_recipes(oe, rs);
    for r in rs {
        if vpr[r].kind == VPR_IR_INSTRUCTION { continue; }
        vp_move_before(r, ne, -1);
    }
    // reassociateBlocks(OldEntry, NewEntry)
    var ps: i32[>..<] = [];
    xv_to(vpb[oe].preds, ps);
    var ss: i32[>..<] = [];
    xv_to(vpb[oe].succs, ss);
    for p in ps { vp_replace_succ(p, oe, ne); }
    for x in ss { vp_replace_pred(x, oe, ne); }
    for p in ps { xv_push(vpb[ne].preds, p); }
    for x in ss { xv_push(vpb[ne].succs, x); }
    xv_clear(vpb[oe].preds);
    xv_clear(vpb[oe].succs);
    vpb[oe].dead = true;
    vph.entry = ne;
    return osph;
}

// replaceVPBBWithIRVPBB
fn lvx_replace_vpbb_with_irvpbb(vpbb: i32, irbb: i32) -> i32 {
    let n = vp_create_ir_basic_block(irbb);
    let ip = vpb[n].first;
    var phis: i32[>..<] = [];
    vp_block_phis(vpbb, phis);
    for r in phis { vp_move_before(r, n, ip); }
    var rest: i32[>..<] = [];
    var r = vp_first_non_phi(vpbb);
    while r >= 0 { rest.push(r); r = vpr[r].next; }
    for x in rest { vp_move_before(x, n, -1); }
    // reassociateBlocks
    var ps: i32[>..<] = [];
    xv_to(vpb[vpbb].preds, ps);
    var ss: i32[>..<] = [];
    xv_to(vpb[vpbb].succs, ss);
    for p in ps { vp_replace_succ(p, vpbb, n); }
    for s in ss { vp_replace_pred(s, vpbb, n); }
    for p in ps { xv_push(vpb[n].preds, p); }
    for s in ss { xv_push(vpb[n].succs, s); }
    xv_clear(vpb[vpbb].preds);
    xv_clear(vpb[vpbb].succs);
    if vph.scalar_header == vpbb { vph.scalar_header = n; }
    vpb[vpbb].dead = true;
    return n;
}

// OptimizationRemarkEmitter::enabled(): a remark filter is given
fn lvx_ore_enabled() -> bool {
    return opt_remarks_enabled;
}
// Loop::addIntLoopAttribute(Name, Value) (no prefixes removed)
fn lvx_add_int_loop_attribute(l: i32, name: const u8[:], v: i64) {
    let attr = md_get(MK_TUPLE, -1, [md_string(name), md_value(c_int(T_I32, v))], false);
    let removes: const u8[:][0] = [];
    let nid = make_post_transformation_metadata(loop_id(l), removes, [attr]);
    lmd_set_loop_id(l, nid);
}
// Loop::addIntLoopAttribute / LoopVectorizeHints::setAlreadyVectorized
fn lvx_set_already_vectorized(l: i32) {
    let attr = md_get(MK_TUPLE, -1, [md_string("llvm.loop.isvectorized"), md_value(c_int(T_I32, 1))], false);
    let removes: const u8[:][2] = ["llvm.loop.vectorize.", "llvm.loop.interleave."];
    let nid = make_post_transformation_metadata(loop_id(l), removes, [attr]);
    lmd_set_loop_id(l, nid);
}

// addRuntimeUnrollDisableMetaData
fn lvx_add_runtime_unroll_disable_metadata(l: i32) {
    var opsv: i32[>..<] = [];
    opsv.push(-1);
    var is_unroll = false;
    let id = loop_id(l);
    if id >= 0 {
        for k in 1..(mds[id].nops as i64) {
            let o = md_op(id, k);
            if o >= 0 && md_is_node(o) {
                if mds[o].nops == 0 { opsv.push(o); continue; }
                let s = md_op(o, 0);
                if s < 0 || mds[s].kind != MK_STRING { continue; }
                let nm = sbytes(mds[s].extra);
                if starts_with(nm, "llvm.loop.unroll.runtime.disable") { continue; }
                is_unroll = starts_with(nm, "llvm.loop.unroll.disable");
            }
            opsv.push(o);
        }
    }
    if is_unroll { return; }
    opsv.push(md_get(MK_TUPLE, -1, [md_string("llvm.loop.unroll.runtime.disable")], false));
    lmd_set_loop_id(l, lvx_self_ref_loop_id(opsv));
}

// updateLoopMetadataAndProfileInfo
fn lvx_update_loop_metadata(vloop: i32, has_header: bool, orig_id: i32, disable_runtime_unroll: bool, has_avg: bool, avg0: u64,
                            weight0: u64, vfxuf: i64, epilogue: bool) {
    let l = lvx_l;
    let sph = vp_scalar_preheader();
    let fu_all: const u8[:] = "llvm.loop.vectorize.followup_all";
    if sph >= 0 && !epilogue {
        let opts: const u8[:][2] = ["llvm.loop.vectorize.followup_all", "llvm.loop.vectorize.followup_epilogue"];
        let has, rid = lvx_make_followup_loop_id(orig_id, opts);
        if has { lmd_set_loop_id(l, rid); }
        else {
            if disable_runtime_unroll { lvx_add_runtime_unroll_disable_metadata(l); }
            lvx_set_already_vectorized(l);
        }
    }
    // tag the scalar remainder (only with remarks enabled)
    if lvx_ore_enabled() && sph >= 0 && vp_npreds(sph) > 0 { lvx_add_int_loop_attribute(l, "llvm.loop.vectorize.epilogue", 1); }
    if vloop < 0 { return; }
    let opts2: const u8[:][2] = ["llvm.loop.vectorize.followup_all", "llvm.loop.vectorize.followup_vectorized"];
    let has2, vid = lvx_make_followup_loop_id(orig_id, opts2);
    if has2 { lmd_set_loop_id(vloop, vid); }
    else {
        if orig_id >= 0 { lmd_set_loop_id(vloop, orig_id); }
        if !epilogue { lvx_set_already_vectorized(vloop); }
    }
    // tag the vector loop body (only with remarks enabled)
    if lvx_ore_enabled() { lvx_add_int_loop_attribute(vloop, "llvm.loop.vectorize.body", 1); }
    lvx_add_runtime_unroll_disable_metadata(vloop);
    // set/update profile weights for the vector and remainder loops
    var avg_vtc: u64 = 0;
    var rem_tc: u64 = 0;
    var weight = weight0;
    let has_ec, ec = fn_entry_count(lvx_fv);
    let profiled = has_ec && ec != 0;
    if !has_avg {
        if !profiled { return; }
        avg_vtc = (sc_get_small_constant_trip_count(vloop) as u64) & 0xFFFFFFFF;
        if flag_bool("profcheck-disable-metadata-fixes", false) || avg_vtc == 0 { return; }
        if sph >= 0 { rem_tc = ((sc_get_small_constant_trip_count(l) as u64) & 0xFFFFFFFF) % (vfxuf as u64); }
        weight = 1;
    } else {
        avg_vtc = avg0 / (vfxuf as u64);
        rem_tc = avg0 % (vfxuf as u64);
    }
    if has_header { let ok = set_loop_estimated_trip_count(vloop, avg_vtc, true, weight); }
    if sph >= 0 { let ok = set_loop_estimated_trip_count(l, rem_tc, true, weight); }
}
// makeFollowupLoopID(OrigLoopID, {opts}) (InheritOptionsAttrsPrefix "", AlwaysNew false)
fn lvx_make_followup_loop_id(orig: i32, opts: const u8[:][2]) -> bool, i32 {
    let o: const u8[:][] = [opts[0], opts[1]];
    return make_followup_loop_id(orig, o, "", false);
}
// MDNode::getDistinct with a self reference in operand 0
fn lvx_self_ref_loop_id(opsv: i32[>..<]&) -> i32 {
    let n = md_get(MK_TUPLE, -1, opsv, true);
    md_ops[mds[n].ops] = n;
    return n;
}

// legacyCSE(BB)
fn lvx_legacy_cse(bb: i32) {
    var seen: i32[>..<] = [];
    var i = block_first(bb);
    while i >= 0 {
        let nx = inst_next(i);
        let o = iop(i);
        if o == OP_INSERTELEMENT || o == OP_EXTRACTELEMENT || o == OP_SHUFFLEVECTOR || o == OP_GEP {
            var found: i32 = -1;
            for s in seen { if lvx_identical(s, i) { found = s; break; } }
            if found >= 0 { rauw(i, found); inst_erase_from_parent(i); }
            else { seen.push(i); }
        }
        i = nx;
    }
}

// LoopVectorizationPlanner::executePlan
let LVX_KIND_NONE: i64 = 0;
let LVX_KIND_MAIN: i64 = 1;
let LVX_KIND_EPILOGUE: i64 = 2;
fn lvx_execute_plan(vf: i64, uf: i64) { lvx_execute_plan_kind(vf, uf, LVX_KIND_NONE); }
// the ExpandedSCEVs that executePlan returns (vpx_expand_scevs records them)
fn lvx_expanded_scev(e: i32) -> i32 {
    for k in vpx_exp_scev.len { if vpx_exp_scev[k] == e { return vpx_exp_val[k]; } }
    return -1;
}
// executePlan(BestVF, BestUF, BestVPlan, ILV, DT, EpilogueVecKind)
fn lvx_execute_plan_kind(vf: i64, uf: i64, kind: i64) {
    let pse = lvx_pse;
    vpx_replace_wide_canonical_iv_with_wide_iv(vf, uf);
    vpx_unroll_by_uf(uf);
    vpx_materialize_packs_and_unpacks();
    vpx_materialize_broadcasts();
    vpx_replicate_by_vf(vf);
    let latch = loop_latch(lvx_l);
    let has_bw = inst_get_md(block_terminator(latch), md_kind_id("prof")) >= 0;
    if has_bw {
        // addBranchWeightToMiddleTerminator: TripCount % VectorStep assumed equally distributed
        let mb = vp_middle_block();
        let mt = vp_terminator(mb);
        if mt >= 0 && vpr[mt].kind == VPR_INSTRUCTION {
            if vpr[mt].opcode != VPI_BRANCH_ON_COND { fatal("internal: loop-vectorize: must have a BranchOnCond"); }
            let ws: u64[2] = [1, (uf * vf - 1) as u64];
            vp_md_set(mt, md_kind_id("prof"), pd_create(ws, false));
        }
    }
    if cm_mask_partial_aliasing() {
        if !vp_has_tail_folded() { fatal("internal: loop-vectorize: Expected tail folding to be enabled"); }
        lvx_materialize_alias_mask_check_block(has_bw);
    }
    let vector_ph = vp_vector_preheader();
    vpx_materialize_constant_vector_trip_count(vf, uf);
    vpx_optimize_for_vf_and_uf(vf, uf, pse);
    vpt_simplify_recipes();
    let rse = lvx_requires_scalar_epilogue();
    if kind == LVX_KIND_NONE { vpt_remove_branch_on_const(false); }
    if vp_single_succ(vph.entry) == vp_scalar_preheader() {
        // the vector loop would be dead: nothing is generated; the epilogue path would go on with an unexecuted
        // main plan
        lv_analysis_at_loop(lvx_l, "Created vector loop never executes due to insufficient trip count.");
        if kind != LVX_KIND_NONE { vp_unported("a vector loop that never executes, with epilogue vectorization"); }
        return;
    }
    vpt_remove_dead_recipes();
    vpx_convert_to_concrete_recipes();
    let tail_folded = vp_has_tail_folded();
    vpx_dissolve_loop_regions();
    vpx_expand_branch_on_two_conds();
    vpt_remove_branch_on_const_latches();
    vpx_materialize_backedge_taken_count(vector_ph);
    vpx_materialize_vector_trip_count(vector_ph, tail_folded, rse, vph.vfxuf);
    vpx_materialize_factors(vector_ph, vf);
    if kind == LVX_KIND_NONE { vpx_expand_scevs_to_vp_instructions(); }
    vpx_cse();
    vpt_simplify_recipes();
    // removeBranchOnConst(OnlyLatches = Kind != None)
    if vpt_remove_branch_on_const_latches_or_all(kind != LVX_KIND_NONE) { vpt_simplify_recipes(); }
    let entry_irbb = vpb[vph.entry].irbb;
    vpx_expand_scevs(entry_irbb);
    vts_reset(vf, lvx_fv, loop_parent(lvx_l));
    dtu_begin(lvx_fv, true, false, true);
    if kind == LVX_KIND_EPILOGUE {
        vts_prev_bb = lvx_epilogue_skeleton();
    } else {
        // createVectorizedLoopSkeleton: createScalarPreheader("")
        let ph = loop_preheader(lvx_l);
        let sph_bb = lu_split_block_named(ph, block_terminator(ph), "scalar.ph", false);
        vts_prev_bb = single_pred(sph_bb);
    }
    let sph = vp_scalar_preheader();
    if sph >= 0 { lvx_replace_vpbb_with_irvpbb(sph, vts_single_succ_bb(vts_prev_bb)); }
    vpt_remove_dead_recipes();
    for j in xv_len(vph.exit_blocks) {
        let eb = xv_get(vph.exit_blocks, j);
        if vp_npreds(eb) == 0 { continue; }
        var phis: i32[>..<] = [];
        vp_block_phis(eb, phis);
        for r in phis { sc_forget_lcssa_phi_with_new_predecessor(lvx_l, vpr[r].ir_inst); }
    }
    sc_forget_loop(lvx_l);
    sc_forget_block_and_loop_dispositions_all();
    let lid = loop_id(lvx_l);
    let has_avg, avg, weight = get_loop_estimated_trip_count_w(lvx_l, true);
    vts_execute_plan();
    dtu_end();
    var header_vpbb: i32 = -1;
    var sh: i32[>..<] = [];
    vp_depth_first(vph.entry, false, sh);
    for b in sh { if vp_is_header_block(b) { header_vpbb = b; break; } }
    let disable_runtime_unroll = !lrt_has_checks() && vf > 1;
    var vloop: i32 = -1;
    if header_vpbb >= 0 { vloop = li_loop_for(vts_bb_of(header_vpbb)); }
    lvx_update_loop_metadata(vloop, header_vpbb >= 0, lid, disable_runtime_unroll, has_avg, avg, weight, vf * uf, kind == LVX_KIND_EPILOGUE);
    if header_vpbb >= 0 { lvx_legacy_cse(vts_bb_of(header_vpbb)); }
}
// removeBranchOnConst(Plan, OnlyLatches = true)
fn vpt_remove_branch_on_const_latches_or_all(only_latches: bool) -> bool {
    if only_latches { return vpt_remove_branch_on_const_latches(); }
    return vpt_remove_branch_on_const(false);
}
fn vpt_remove_branch_on_const_latches() -> bool {
    var bs: i32[>..<] = [];
    vp_depth_first(vph.entry, false, bs);
    vp_dt_build();
    var latches: i32[>..<] = [];
    for b in bs { if vp_is_basic(b) && vp_is_latch_block(b) { latches.push(b); } }
    return vpt_remove_branch_on_const_only(true, latches);
}

// Instruction::isIdenticalTo for the instructions legacyCSE handles (insertelement, extractelement, shufflevector, GEP)
fn lvx_identical(a: i32, b: i32) -> bool {
    if iop(a) != iop(b) || vals[a].ty != vals[b].ty || nops(a) != nops(b) { return false; }
    for k in nops(a) { if op(a, k) != op(b, k) { return false; } }
    let x = insts[inst_of(a)];
    let y = insts[inst_of(b)];
    if x.flags != y.flags || x.ty2 != y.ty2 || x.naux != y.naux { return false; }
    for k in x.naux as i64 { if ints[(x.aux as i64) + k] != ints[(y.aux as i64) + k] { return false; } }
    return true;
}
