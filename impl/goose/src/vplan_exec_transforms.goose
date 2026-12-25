// The VPlan transforms LoopVectorizationPlanner::executePlan runs on the chosen plan before emitting IR
// (llvm/lib/Transforms/Vectorize/VPlanTransforms.cpp, VPlanUnroll.cpp, VPlan.cpp, VPlanConstruction.cpp):
// replaceWideCanonicalIVWithWideIV, unrollByUF (UF 1), materializePacksAndUnpacks, materializeBroadcasts,
// replicateByVF (without replicate regions), materializeConstantVectorTripCount, optimizeForVFAndUF
// (simplifyBranchConditionForVFAndUF), convertToConcreteRecipes, dissolveLoopRegions, expandBranchOnTwoConds,
// materializeBackedgeTakenCount / VectorTripCount / Factors, expandSCEVsToVPInstructions (VPSCEVExpander), cse,
// expandSCEVs, addMinimumIterationCheck. Unported paths fail loudly.
import std;
import lv_legality;
import cfold;
import constfold;
import ir;
import irutil;
import instinfo;
import gen_iids;
import datalayout;
import pm;
import apint;
import domtree;
import loopinfo;
import scev;
import scev_create;
import scev_guards;
import scev_pred;
import scev_update;
import scev_expander;
import pse;
import iv_descriptors;
import vplan;
import profdata;
import vplan_utils;
import vplan_props;
import vplan_predicate;
import vplan_transforms;
import tti;
import tti_x86;
import tti_vec;
import vplan_cost;

// replaceWideCanonicalIVWithWideIV(Plan, SE, TTI, CostKind, VF, UF, ValuesToIgnore)
fn vpx_replace_wide_canonical_iv_with_wide_iv(vf: i64, uf: i64) {
    let region = vp_vector_loop_region();
    if region < 0 { return; }
    let can_iv = vpb[region].can_iv;
    var w: i32 = -1;
    for j in vp_num_users(can_iv) { let u = vp_user(can_iv, j); if vpr[u].kind == VPR_WIDEN_CANONICAL_IV { w = u; break; } }
    if w < 0 { return; }
    let cty = vpv[can_iv].ty;
    if vp_has_scalar_vf_only() || vp_only_first_lane_used(vpr[w].def) {
        vpb_set_before(w);
        let st = vp_create_scalar_iv_steps(IK_INT, OP_ADD, -1, -1, vp_const_int(cty, 0), vp_const_int(cty, 1), vpr[w].dl);
        vp_rauw(vpr[w].def, vpr[st].def);
        vp_erase_recipe(w);
        return;
    }
    if vp_only_scalar_values_used(vpr[w].def) { return; }
    let header = vpb[region].entry;
    var phis: i32[>..<] = [];
    vp_block_phis(header, phis);
    for p in phis {
        if !vp_is_canonical_widen_iv(p) { continue; }
        vp_drop_poison_generating_flags(p);
        vp_rauw(vpr[w].def, vpr[p].def);
        vp_erase_recipe(w);
        return;
    }
    // Introduce a new VPWidenIntOrFpInductionRecipe if profitable.
    let vecty = ty_vector(cty, vf, lv_sc);
    let nomask: i32[1] = [0];
    let bcast = tv_shuffle_simple(SK_BROADCAST, vecty, vecty, nomask[..0], TCK_RECIP_THROUGHPUT);
    let phic = if tti_kind == TTI_X86 { x86_cf_cost(OP_PHI, TCK_RECIP_THROUGHPUT) } else { 0 };
    if phic > bcast { return; }
    // Bail out if the additional wide induction phi increases the expected spill cost.
    vru_calculate(vf);
    var bcls: i64[>..<] = [];
    var bn: i64[>..<] = [];
    for k in vru_max_cls.len { bcls.push(vru_max_cls[k]); bn.push(vru_max_n[k] * uf); }
    let rc = tv_register_class_for_type(true, vecty);
    var pcls: i64[>..<] = [];
    var pn: i64[>..<] = [];
    for k in bcls.len { pcls.push(bcls[k]); pn.push(bn[k]); }
    var found = false;
    for k in pcls.len { if pcls[k] == rc { pn[k] += tti_reg_usage_for_type(vecty); found = true; } }
    if !found { pcls.push(rc); pn.push(tti_reg_usage_for_type(vecty)); }
    // VPRegisterUsage::spillCost: one spill and one reload (TCC_Basic each) per register over the budget
    fn spill_cost(cls: const i64[:], ns: const i64[:]) -> i64 {
        var c: i64 = 0;
        for k in cls.len {
            let avail = tv_number_of_registers(cls[k]);
            if ns[k] > avail { c += (ns[k] - avail) * 2; }
        }
        return c;
    }
    if spill_cost(pcls, pn) > spill_cost(bcls, bn) { return; }
    // InductionDescriptor::getCanonicalIntInduction(CanIVTy, SE)
    let none_: i32[1] = [0];
    let d = ind_new(c_null(cty), IK_INT, sc_get_constant_ty(cty, 1, false), -1, none_[..0], none_[..0]);
    let nw = vp_new_widen_int_or_fp_induction(-1, vp_const_int(cty, 0), vp_const_int(cty, 1), vph.vf, d, vpr[w].f, vpr[w].dl, -1);
    vp_insert_before(nw, vp_first_non_phi(header));
    vp_rauw(vpr[w].def, vpr[nw].def);
    vp_erase_recipe(w);
}

// unrollByUF (VPlanUnroll.cpp, UnrollState)
var vpu_uf: i64 = 1;
var vpu_parts = hm_new();       // VPV2Parts: value of part 0 -> index of a run of UF-1 values in vpu_pool
var vpu_pool: i32[>..<];
var vpu_skip = hm_new();        // ToSkip

fn vpu_part(v: i32, part: i64) -> i32 {
    if part == 0 || vp_is_ir_value(v) || vp_is_symbolic(v) { return v; }
    let at = hm_get(vpu_parts, v as u64, -1);
    if at < 0 { fatal("internal: loop-vectorize: unrollByUF: accessed value does not exist"); }
    return vpu_pool[at + part - 1];
}
fn vpu_run(v: i32) -> i64 {
    var at = hm_get(vpu_parts, v as u64, -1);
    if at < 0 {
        at = vpu_pool.len;
        for k in vpu_uf - 1 { vpu_pool.push(-1); }
        hm_put(vpu_parts, v as u64, at);
    }
    return at;
}
// addRecipeForPart(OrigR, CopyR, Part)
fn vpu_add_recipe_for_part(orig: i32, copy: i32, part: i64) {
    for k in vp_num_defined_values(orig) {
        let at = vpu_run(vp_defined_value(orig, k));
        vpu_pool[at + part - 1] = vp_defined_value(copy, k);
    }
}
// addUniformForAllParts(R)
fn vpu_add_uniform(r: i32) {
    let d = vpr[r].def;
    if hm_has(vpu_parts, d as u64) { fatal("internal: loop-vectorize: uniform value already added"); }
    let at = vpu_run(d);
    for k in vpu_uf - 1 { vpu_pool[at + k] = d; }
}
fn vpu_remap_operand(r: i32, k: i64, part: i64) { vp_set_operand(r, k, vpu_part(vp_op(r, k), part)); }
fn vpu_remap_operands(r: i32, part: i64) { for k in vp_nops(r) { vpu_remap_operand(r, k, part); } }
fn vpu_const_int(part: i64) -> i32 { vp_const_int(vpv[vpb[vp_vector_loop_region()].can_iv].ty, part as u64) }

// addStartIndexForScalarSteps(Steps, Part, Plan)
fn vpu_add_start_index_for_scalar_steps(steps: i32, part: i64) {
    if part == 0 { return; }
    vpb_set_before(steps);
    let base_ty = vp_scalar_type(vp_op(steps, 0));
    let int_ty = ty_int(cf_prim_bits(ty_scalar(base_ty)));
    var si = vp_op(steps, 2);
    if part > 1 {
        si = vp_val(vpb_nary(OP_MUL as i32, [si, vp_const_int(vp_scalar_type(si), part as u64)], vpf_wrap(false, false), -1, "", -1));
    }
    si = vpb_scalar_sext_or_trunc(si, int_ty, vp_scalar_type(si), vpr[steps].dl);
    if ty_is_fp(base_ty) { si = vp_val(vpb_scalar_cast(OP_SITOFP, si, base_ty, vpr[steps].dl, vpf_none())); }
    if vp_nops(steps) == 4 { vp_set_operand(steps, 3, si); } else { vp_add_operand(steps, si); }
}

// unrollWidenInductionByUF(IV, InsertPtForPhi)
fn vpu_unroll_widen_induction(iv: i32, insert_pt: i32) {
    let is_int_or_fp = vpr[iv].kind == VPR_WIDEN_INT_OR_FP_INDUCTION;
    let ph = vp_single_pred(vp_enclosing_loop_region(vpr[iv].parent));
    let ivty = vpv[vpr[iv].def].ty;
    let d = vpr[iv].ind;
    var fmf: u8 = 0;
    var wrap = vpf_wrap(false, false);
    if is_int_or_fp {
        if vpr[iv].f.ot == VOT_FMF { fmf = vpr[iv].f.fmf; }
        if vpr[iv].f.ot == VOT_OVERFLOWING { wrap = vpf_wrap(vpr[iv].f.nuw, vpr[iv].f.nsw); }
    }
    let sstep = vp_op(iv, 1);
    vpb_set_at_end(ph);
    let vsty = if ty_kind(ivty) == TK_PTR { vp_scalar_type(sstep) } else { ivty };
    let vstep = vpb_nary(VPI_WIDE_IV_STEP, [vph.vf, sstep], vpf_fmf(fmf), vpr[iv].dl, "", vsty);
    hm_put(vpu_skip, vstep as u64, 1);
    var prev = vpr[iv].def;
    if insert_pt >= 0 { vpb_set_before(insert_pt); } else { vpb_set_at_end(vpr[iv].parent); }
    var add_opc = OP_ADD as i32;
    var add_flags = wrap;
    if ty_kind(ivty) == TK_PTR {
        add_opc = VPI_WIDE_PTR_ADD;
        add_flags = vpf_gep(0);
    } else if ty_is_fp(ivty) {
        add_opc = ind_opcode(d) as i32;
        add_flags = vpf_fmf(fmf);
    } else {
        let region = vp_vector_loop_region();
        let canonical = vpm_zero_int(vp_op(iv, 0)) && vpm_one(vp_op(iv, 1)) && ivty == vpv[vpb[region].can_iv].ty;
        if canonical { add_flags = vpf_wrap(true, false); }
    }
    for part in 1..vpu_uf {
        let nm = if part > 1 { str("step.add.", part) } else { str("step.add") };
        let add = vpb_nary(add_opc, [prev, vpr[vstep].def], add_flags, vpr[iv].dl, nm, -1);
        hm_put(vpu_skip, add as u64, 1);
        vpu_add_recipe_for_part(iv, add, part);
        prev = vpr[add].def;
    }
    vp_add_operand(iv, vpr[vstep].def);
    vp_add_operand(iv, prev);
}

// unrollHeaderPHIByUF(R, InsertPtForPhi)
fn vpu_unroll_header_phi(r: i32, insert_pt: i32) {
    let k = vpr[r].kind;
    if k == VPR_FIRST_ORDER_RECURRENCE_PHI { return; }
    if vp_is_widen_induction_kind(k) { vpu_unroll_widen_induction(r, insert_pt); return; }
    if k == VPR_REDUCTION_PHI && vpr[r].rdx_style == VRS_ORDERED { return; }
    if k != VPR_REDUCTION_PHI {
        if k != VPR_ACTIVE_LANE_MASK_PHI { fatal("internal: loop-vectorize: unexpected header phi recipe not needing unrolled part"); }
        vp_unported("unrolling active-lane-mask phis");
    }
    let next = vpr[r].next;
    for part in 1..vpu_uf {
        let c = vp_clone(r);
        if next >= 0 { vp_insert_before(c, next); } else { vp_append_recipe(vpr[r].parent, c); }
        vpu_add_recipe_for_part(r, c, part);
        let sv = vp_op(r, 0);
        let svr = vp_def(sv);
        if svr >= 0 && vpr[svr].kind == VPR_INSTRUCTION {
            if vpr[svr].opcode != VPI_REDUCTION_START_VECTOR { fatal("internal: loop-vectorize: unexpected start VPInstruction"); }
            if part != 1 { continue; }
            var startv: i32 = -1;
            if vpm_one(vp_op(svr, 2)) { startv = vp_op(svr, 1); }
            else {
                let cc = vp_clone(svr);
                vp_set_operand(cc, 0, vp_op(cc, 1));
                vp_insert_after(cc, svr);
                startv = vpr[cc].def;
            }
            let at = vpu_run(sv);
            for p2 in 1..vpu_uf { vpu_pool[at + p2 - 1] = startv; }
        }
    }
}

// unrollRecipeByUF(R)
fn vpu_unroll_recipe(r: i32) {
    if vpm_vpi_r(r, VPI_BRANCH_ON_COND, 1) || vpm_vpi_r(r, VPI_BRANCH_ON_COUNT, 2) { return; }
    if vpr[r].kind == VPR_INSTRUCTION && vp_only_first_part_used(vpr[r].def) { vpu_add_uniform(r); return; }
    if vpr[r].kind == VPR_REPLICATE {
        let ui = vp_underlying_instr(r);
        if iop(ui) == OP_STORE && vp_is_defined_outside_loop_regions(vp_op(r, 1)) { vpu_remap_operands(r, vpu_uf - 1); return; }
        if inst_iid(ui) == IID_experimental_noalias_scope_decl { vpu_add_uniform(r); return; }
    }
    let k = vpr[r].kind;
    let next = vpr[r].next;
    let bb = vpr[r].parent;
    for part in 1..vpu_uf {
        let c = vp_clone(r);
        if next >= 0 { vp_insert_before(c, next); } else { vp_append_recipe(bb, c); }
        vpu_add_recipe_for_part(r, c, part);
        if vpr[c].kind == VPR_WIDEN_PHI { continue; }
        if k == VPR_REDUCTION {
            // the chain of an ordered reduction runs through the parts of the phi
            let ph = vp_def(vp_op(r, 0));
            if ph >= 0 && vpr[ph].kind == VPR_REDUCTION_PHI && vpr[ph].rdx_style == VRS_ORDERED {
                let at = vpu_run(vpr[ph].def);
                if part == 1 { vpu_pool[at] = vpr[r].def; }
                if part < vpu_uf - 1 { vpu_pool[at + part] = vpr[c].def; }
                vp_set_operand(ph, 1, vpr[c].def);
            }
        }
        if k == VPR_VECTOR_END_POINTER {
            vp_set_operand(c, 0, vp_op(r, 0));
            vp_set_operand(c, 1, vp_op(r, 1));
            vp_end_pointer_materialize_offset(c, part);
            continue;
        }
        if vpm_vpi_r(r, VPI_FIRST_ORDER_RECURRENCE_SPLICE, 2) {
            let o = vp_op(r, 1);
            vp_set_operand(c, 0, vpu_part(o, part - 1));
            vp_set_operand(c, 1, vpu_part(o, part));
            continue;
        }
        if k == VPR_VECTOR_POINTER || k == VPR_WIDEN_CANONICAL_IV {
            vpb_set_before(r);
            let idx_ty = if k == VPR_WIDEN_CANONICAL_IV { vpv[vpb[vp_vector_loop_region()].can_iv].ty } else { ty_int(dl_ptr(types[ty_scalar(vp_scalar_type(vpr[r].def))].n as i64).idx) };
            let vfty = vp_scalar_type(vph.vf);
            let vfv = vpb_scalar_zext_or_trunc(vph.vf, idx_ty, vfty, -1);
            let m = vpb_nary(OP_MUL as i32, [vfv, vp_const_int(idx_ty, part as u64)], vpf_wrap(true, true), -1, "", -1);
            vp_add_operand(c, vpr[m].def);
            continue;
        }
        vpu_remap_operands(c, part);
        if vpr[c].kind == VPR_SCALAR_IV_STEPS { vpu_add_start_index_for_scalar_steps(c, part); }
        if vp_is_vpi(c, VPI_CANONICAL_IV_INCREMENT_FOR_PART) {
            vpb_set_before(c);
            let m = vpb_nary(OP_MUL as i32, [vp_op(c, 1), vpu_const_int(part)], vpf_wrap(false, false), -1, "", -1);
            vp_set_operand(c, 1, vpr[m].def);
        }
    }
    if k == VPR_VECTOR_END_POINTER { vp_end_pointer_materialize_offset(r, 0); }
    if k == VPR_WIDEN_CANONICAL_IV { vp_add_operand(r, vpu_const_int(0)); }
}

// VPBlockUtils::cloneFrom(Entry): (new entry, new exiting); the cloned recipes keep their operands
fn vp_clone_from(entry: i32) -> i32, i32 {
    var bs: i32[>..<] = [];
    vp_depth_first(entry, false, bs);
    var m = hm_new();
    let in_region = vpb[entry].parent >= 0;
    var exiting: i32 = -1;
    for b in bs {
        if !vp_is_basic(b) { vp_unported("cloning nested regions"); }
        let nb = vp_create_basic_block(sbytes(vpb[b].name));
        var r = vpb[b].first;
        while r >= 0 { vp_append_recipe(nb, vp_clone(r)); r = vpr[r].next; }
        hm_put(m, b as u64, nb as i64);
        if in_region && vp_nsuccs(b) == 0 { exiting = b; }
    }
    for b in bs {
        let nb = hm_get(m, b as u64, -1) as i32;
        for k in vp_npreds(b) { xv_push(vpb[nb].preds, hm_get(m, vp_pred(b, k) as u64, -1) as i32); }
        for k in vp_nsuccs(b) { xv_push(vpb[nb].succs, hm_get(m, vp_succ(b, k) as u64, -1) as i32); }
    }
    let ne = hm_get(m, entry as u64, -1) as i32;
    let nx = if exiting >= 0 { hm_get(m, exiting as u64, -1) as i32 } else { -1 };
    return ne, nx;
}
// VPRegionBlock::clone for a replicate region
fn vp_clone_replicate_region(reg: i32) -> i32 {
    let ne, nx = vp_clone_from(vpb[reg].entry);
    let nr = vp_create_replicate_region(ne, nx, sbytes(vpb[reg].name));
    var bs: i32[>..<] = [];
    vp_depth_first(ne, false, bs);
    for b in bs { vpb[b].parent = nr; }
    return nr;
}
// UnrollState::unrollReplicateRegionByUF(VPR)
fn vpu_unroll_replicate_region(reg: i32) {
    let insert_pt = vp_single_succ(reg);
    for part in 1..vpu_uf {
        let c = vp_clone_replicate_region(reg);
        vpbu_insert_block_before(c, insert_pt);
        var pi: i32[>..<] = [];
        var p0: i32[>..<] = [];
        vp_depth_first(vpb[c].entry, false, pi);
        vp_depth_first(vpb[reg].entry, false, p0);
        for j in pi.len {
            var ri = vpb[pi[j]].first;
            var r0 = vpb[p0[j]].first;
            while ri >= 0 && r0 >= 0 {
                vpu_remap_operands(ri, part);
                if vpr[ri].kind == VPR_SCALAR_IV_STEPS { vpu_add_start_index_for_scalar_steps(ri, part); }
                vpu_add_recipe_for_part(r0, ri, part);
                ri = vpr[ri].next;
                r0 = vpr[r0].next;
            }
        }
    }
}

// UnrollState::unrollBlock for a basic block
fn vpu_unroll_basic_block(b: i32) {
    let insert_pt = vp_first_non_phi(b);
    var rs: i32[>..<] = [];
    vp_block_recipes(b, rs);
    for r in rs {
        if hm_has(vpu_skip, r as u64) || vpr[r].kind == VPR_IR_INSTRUCTION { continue; }
        if vpr[r].kind == VPR_INSTRUCTION {
            let o = vpr[r].opcode;
            if (o == VPI_ANY_OF || o == VPI_FIRST_ACTIVE_LANE || o == VPI_LAST_ACTIVE_LANE || o == VPI_COMPUTE_REDUCTION_RESULT) && vp_nops(r) == 1 {
                vpu_add_uniform(r);
                let x = vp_op(r, 0);
                for part in 1..vpu_uf { vp_add_operand(r, vpu_part(x, part)); }
                continue;
            }
            if o == VPI_EXTRACT_LANE && vp_nops(r) == 2 {
                vpu_add_uniform(r);
                let x = vp_op(r, 1);
                for part in 1..vpu_uf { vp_add_operand(r, vpu_part(x, part)); }
                continue;
            }
            if o == VPI_EXTRACT_LAST_ACTIVE && vp_nops(r) == 3 {
                vpu_add_uniform(r);
                let x1 = vp_op(r, 1);
                let x2 = vp_op(r, 2);
                for part in 1..vpu_uf { vp_add_operand(r, vpu_part(x1, part)); vp_add_operand(r, vpu_part(x2, part)); }
                continue;
            }
            if vp_has_scalar_vf_only() && ((o == VPI_EXTRACT_LAST_PART || o == VPI_EXTRACT_PENULTIMATE_ELEMENT) && vp_nops(r) == 1) {
                let pi = if o == VPI_EXTRACT_PENULTIMATE_ELEMENT { vpu_uf - 2 } else { vpu_uf - 1 };
                vp_rauw(vpr[r].def, vpu_part(vp_op(r, 0), pi));
                continue;
            }
            // m_ExtractLastLaneOfLastPart(Op0) binds the operand of the ExtractLastPart
            var op0: i32 = -1;
            if o == VPI_EXTRACT_LAST_LANE && vp_nops(r) == 1 {
                let d = vp_def(vp_op(r, 0));
                if vpm_vpi_r(d, VPI_EXTRACT_LAST_PART, 1) { op0 = vp_op(d, 0); }
            }
            if o == VPI_EXTRACT_PENULTIMATE_ELEMENT && vp_nops(r) == 1 { op0 = vp_op(r, 0); }
            if op0 >= 0 {
                vpu_add_uniform(r);
                vp_set_operand(r, 0, vpu_part(op0, vpu_uf - 1));
                continue;
            }
        }
        if vpr[r].def >= 0 && vp_is_uniform_across_vfs_and_ufs(vpr[r].def) { vpu_add_uniform(r); continue; }
        if vp_is_header_phi(r) { vpu_unroll_header_phi(r, insert_pt); continue; }
        vpu_unroll_recipe(r);
    }
}

fn vpx_unroll_by_uf(uf: i64) {
    vp_set_uf(uf);
    if uf != 1 {
        vpu_uf = uf;
        hm_clear(vpu_parts); vpu_pool.clear(); hm_clear(vpu_skip);
        var top: i32[>..<] = [];
        vp_rpo(vph.entry, false, top);
        for b in top {
            if vp_is_region(b) {
                if vp_is_replicator(b) { vpu_unroll_replicate_region(b); continue; }
                var inner: i32[>..<] = [];
                vp_rpo(vpb[b].entry, false, inner);
                for ib in inner {
                    if vp_is_region(ib) {
                        if !vp_is_replicator(ib) { vp_unported("unrolling nested loop regions"); }
                        vpu_unroll_replicate_region(ib);
                        continue;
                    }
                    vpu_unroll_basic_block(ib);
                }
            } else {
                vpu_unroll_basic_block(b);
            }
        }
        var part: i64 = 1;
        var phis: i32[>..<] = [];
        vp_block_phis(vp_entry_basic_block(vp_vector_loop_region()), phis);
        for h in phis {
            if vpr[h].kind == VPR_FIRST_ORDER_RECURRENCE_PHI { vpu_remap_operand(h, 1, uf - 1); continue; }
            if hm_has(vpu_parts, vpr[h].def as u64) { part = 1; continue; }
            vpu_remap_operands(h, part);
            part++;
        }
        vpt_remove_dead_recipes();
    }
    var bs: i32[>..<] = [];
    vp_all_basic_blocks_deep(bs);
    for b in bs {
        var rs: i32[>..<] = [];
        vp_block_recipes(b, rs);
        for r in rs {
            if vp_is_vpi(r, VPI_CANONICAL_IV_INCREMENT_FOR_PART) && vp_op(r, 1) == vph.vf {
                vp_rauw(vpr[r].def, vp_op(r, 0));
                vp_erase_recipe(r);
            }
        }
    }
    let tcty = vp_scalar_type(vph.trip_count);
    vp_rauw(vph.uf, vp_const_int(tcty, uf as u64));
}

// VPInstruction::doesGeneratePerAllLanes
fn vpi_does_generate_per_all_lanes(r: i32) -> bool { vpr[r].opcode == VPI_PTR_ADD && !vp_only_first_lane_used(vpr[r].def) }

// materializePacksAndUnpacks
fn vpx_materialize_packs_and_unpacks() {
    if vp_has_scalar_vf_only() { return; }
    let region = vp_vector_loop_region();
    var outside: i32[>..<] = [];
    vp_depth_first(vph.entry, false, outside);
    vp_only_basic(outside);
    var inside: i32[>..<] = [];
    vp_depth_first(vpb[region].entry, false, inside);
    vp_only_basic(inside);
    var all: i32[>..<] = [];
    for b in outside { all.push(b); }
    for b in inside { all.push(b); }
    for bb in all {
        var rs: i32[>..<] = [];
        vp_block_recipes(bb, rs);
        for r in rs {
            let k = vpr[r].kind;
            if k != VPR_SCALAR_IV_STEPS && k != VPR_REPLICATE && k != VPR_INSTRUCTION { continue; }
            let d = vpr[r].def;
            if k == VPR_REPLICATE && vpr[r].single_scalar { continue; }
            if k == VPR_INSTRUCTION && (vp_only_first_lane_used(d) || !vpi_does_generate_per_all_lanes(r)) { continue; }
            var any = false;
            for j in vp_num_users(d) { let u = vp_user(d, j); if !vp_uses_scalars(u, d) || vp_recipe_region(u) != region { any = true; } }
            if !any { continue; }
            let bvo = if ty_is_struct(vp_scalar_type(d)) { VPI_BUILD_STRUCT_VECTOR } else { VPI_BUILD_VECTOR };
            let bv = vp_new_instruction(bvo, [d], vpf_none(), -1, "", -1);
            vp_insert_after(bv, r);
            let bvd = vpr[bv].def;
            vp_replace_uses_with_if(d, bvd) { u, i => u != bv && (!vp_uses_scalars(u, d) || vp_recipe_region(u) != region) };
        }
    }
    for bb in inside {
        var rs: i32[>..<] = [];
        vp_block_recipes(bb, rs);
        for r in rs {
            let k = vpr[r].kind;
            if k == VPR_REPLICATE || k == VPR_INSTRUCTION || k == VPR_SCALAR_IV_STEPS || k == VPR_DERIVED_IV { continue; }
            for di in vp_num_defined_values(r) {
                let d = vp_defined_value(r, di);
                if vp_is_single_scalar(d) { continue; }
                var n: i64 = 0;
                for j in vp_num_users(d) { if vp_uses_first_lane_only(vp_user(d, j), d) { n++; } }
                if n == 0 || n == vp_num_users(d) { continue; }
                let up = vp_new_instruction(VPI_UNPACK, [d], vpf_none(), -1, "", -1);
                if vp_is_phi_recipe(r) { vp_insert_recipe(up, bb, vp_first_non_phi(bb)); } else { vp_insert_after(up, r); }
                vp_replace_uses_with_if(d, vpr[up].def) { u, i => vp_uses_first_lane_only(u, d) };
            }
        }
    }
}

// materializeBroadcasts
fn vpx_materialize_broadcasts() {
    if vp_has_scalar_vf_only() { return; }
    var values: i32[>..<] = [];
    if vph.btc >= 0 { values.push(vph.btc); }
    for j in xv_len(vph.live_in_order) { let x = vp_get_live_in(xv_get(vph.live_in_order, j)); if x >= 0 { values.push(x); } }
    var r = vpb[vph.entry].first;
    while r >= 0 { for k in vp_num_defined_values(r) { values.push(vp_defined_value(r, k)); } r = vpr[r].next; }
    let vph_ = vp_vector_preheader();
    for v in values {
        if vp_only_scalar_values_used(v) || vp_is_constant(v) { continue; }
        var hoist: i32 = -1;
        for j in vp_num_users(v) {
            let u = vp_user(v, j);
            if vp_uses_scalars(u, v) { continue; }
            if vpr[u].parent == vph_ { hoist = vpb[vph_].first; }
        }
        vpb_set_at(vph_, hoist);
        let bc = vpb_nary(VPI_BROADCAST, [v], vpf_none(), -1, "", -1);
        vp_replace_uses_with_if(v, vpr[bc].def) { u, i => bc != u && !vp_uses_scalars(u, v) };
    }
}

// replicateByVF (no replicate regions)
var vpx_lane_defs = hm_new();        // VPValue -> index of its first lane in vpx_lane_pool
var vpx_lane_pool: i32[>..<];
fn vpx_lane_def(v: i32, lane: i64) -> i32 { let x = hm_get(vpx_lane_defs, v as u64, -1); if x < 0 { -1 } else { vpx_lane_pool[x + lane] } }

// addLaneToStartIndex
fn vpx_add_lane_to_start_index(steps: i32, lane: i64, insert_pt: i32) {
    let base_ty = vp_scalar_type(vp_op(steps, 0));
    let old = if vp_nops(steps) == 4 { vp_op(steps, 3) } else { -1 };
    if ty_is_fp(base_ty) {
        var sl = lane;
        if old < 0 && vpr[steps].ind_opcode == OP_FSUB { sl = -sl; }
        let lo = vp_live_in(c_fp_from_f64(base_ty, sl as f64));
        let ao = vpr[steps].ind_opcode;
        var nwf = lo;
        if old >= 0 {
            vpb_set_before(insert_pt);
            nwf = vp_val(vpb_nary(ao as i32, [old, lo], vpf_fmf(0), -1, "", -1));
        }
        if vp_nops(steps) == 4 { vp_set_operand(steps, 3, nwf); } else { vp_add_operand(steps, nwf); }
        return;
    }
    let bits = ty_bits(base_ty);
    let mask: u64 = if bits >= 64 { 0xFFFFFFFFFFFFFFFF } else { ((1 as u64) << (bits as u64)) - 1 };
    let lane_off = vp_const_int(base_ty, (lane as u64) & mask);
    var nw = lane_off;
    if old >= 0 {
        vpb_set_before(insert_pt);
        nw = vp_val(vpb_nary(OP_ADD as i32, [old, lane_off], vpf_wrap(false, false), -1, "", -1));
    }
    if vp_nops(steps) == 4 { vp_set_operand(steps, 3, nw); } else { vp_add_operand(steps, nw); }
}

// cloneForLane
fn vpx_clone_for_lane(idx_ty: i32, defr: i32, lane: i64) -> i32 {
    vpb_set_before(defr);
    if vp_is_vpi(defr, VPI_UNPACK) {
        let o = vp_op(defr, 0);
        let ld = vpx_lane_def(o, lane);
        if ld >= 0 { return ld; }
        return vp_val(vpb_nary(OP_EXTRACTELEMENT as i32, [o, vp_const_int(idx_ty, lane as u64)], vpf_none(), -1, "", -1));
    }
    var nops_: i32[>..<] = [];
    for k in vp_nops(defr) {
        let o = vp_op(defr, k);
        let ld = vpx_lane_def(o, lane);
        if ld >= 0 { nops_.push(ld); continue; }
        if vp_is_single_scalar(o) { nops_.push(o); continue; }
        if vp_val_is_vpi(o, VPI_BUILD_VECTOR) { nops_.push(vp_op(vp_def(o), lane)); continue; }
        vpb_set_before(defr);
        nops_.push(vp_val(vpb_nary(OP_EXTRACTELEMENT as i32, [o, vp_const_int(idx_ty, lane as u64)], vpf_none(), -1, "", -1)));
    }
    var nw: i32 = -1;
    if vpr[defr].kind == VPR_REPLICATE {
        let ui = vp_underlying_instr(defr);
        nw = vp_create_single_scalar_op(iop(ui) as i32, nops_, -1, vpr[defr].f, defr, vpr[defr].dl, ui);
    } else {
        nw = vp_clone(defr);
        for k in nops_.len { vp_set_operand(nw, k, nops_[k]); }
        if vpr[nw].kind == VPR_SCALAR_IV_STEPS && lane != 0 { vpx_add_lane_to_start_index(nw, lane, defr); }
    }
    vp_insert_before(nw, defr);
    return vpr[nw].def;
}

fn vpx_replicate_by_vf(vf: i64) {
    let idx_ty = ty_int(32);
    hm_clear(vpx_lane_defs);
    vpx_lane_pool.clear();
    let region = vp_vector_loop_region();
    var bs: i32[>..<] = [];
    vp_depth_first(vpb[region].entry, false, bs);
    if vp_has_scalar_vf_only() { vpx_replicate_regions_by_vf(vf, idx_ty); return; }
    var blocks: i32[>..<] = [];
    vp_depth_first(vph.entry, false, blocks);
    vp_only_basic(blocks);
    var inner: i32[>..<] = [];
    vp_depth_first(vpb[region].entry, false, inner);
    vp_only_basic(inner);
    for b in inner { blocks.push(b); }
    var to_remove: i32[>..<] = [];
    for bb in blocks {
        var rs: i32[>..<] = [];
        vp_block_recipes(bb, rs);
        for r in rs {
            let k = vpr[r].kind;
            if k != VPR_INSTRUCTION && k != VPR_REPLICATE && k != VPR_SCALAR_IV_STEPS { continue; }
            if k == VPR_REPLICATE && vpr[r].single_scalar { continue; }
            if k == VPR_INSTRUCTION && !vpi_does_generate_per_all_lanes(r) && vpr[r].opcode != VPI_UNPACK { continue; }
            let d = vpr[r].def;
            if vp_num_users(d) == 0 {
                for i in vf { vpx_clone_for_lane(idx_ty, r, i); }
                vp_erase_recipe(r);
                continue;
            }
            var defs: i32[>..<] = [];
            for i in vf { defs.push(vpx_clone_for_lane(idx_ty, r, i)); }
            let at = vpx_lane_pool.len;
            for x in defs { vpx_lane_pool.push(x); }
            hm_put(vpx_lane_defs, d as u64, at);
            vp_replace_uses_with_if(d, defs[0]) { u, i => vp_uses_first_lane_only(u, d) || (vp_is_instruction_with_type(u) && vp_opcode_is_cast(vpr[u].opcode)) };
            var users: i32[>..<] = [];
            vp_users(d, users);
            for us in users {
                if !(vp_is_vpi(us, VPI_BUILD_VECTOR) || vp_is_vpi(us, VPI_BUILD_STRUCT_VECTOR)) { continue; }
                vp_set_operand(us, 0, defs[0]);
                for i in 1..defs.len { vp_add_operand(us, defs[i]); }
            }
            to_remove.push(r);
        }
    }
    var k = to_remove.len - 1;
    while k >= 0 { vp_erase_recipe(to_remove[k]); k--; }
    vpx_replicate_regions_by_vf(vf, idx_ty);
}

// replicateReplicateRegionsByVF(Plan, VF, IdxTy)
fn vpx_replicate_regions_by_vf(vf: i64, idx_ty: i32) {
    var bs: i32[>..<] = [];
    vp_depth_first(vpb[vp_vector_loop_region()].entry, false, bs);
    var regs: i32[>..<] = [];
    for b in bs { if vp_is_region(b) && vp_is_replicator(b) { regs.push(b); } }
    var k = regs.len - 1;
    while k >= 0 { vpx_dissolve_replicate_region(regs[k], vf, idx_ty); k--; }
    vpt_merge_blocks_into_predecessors();
}

// convertRecipesInRegionBlocksToSingleScalar(Plan, IdxTy, Entry, VF)
fn vpx_convert_region_recipes_to_single_scalar(idx_ty: i32, entry: i32, vf: i64) {
    let idx0 = vp_const_int(idx_ty, 0);
    var bs: i32[>..<] = [];
    vp_depth_first(entry, false, bs);
    for b in bs {
        var rs: i32[>..<] = [];
        vp_block_recipes(b, rs);
        for r in rs {
            vpb_set_before(r);
            let odl = vpr[r].dl;
            if vf > 1 {
                for i in vp_nops(r) {
                    let o = vp_op(r, i);
                    let d = vp_def(o);
                    if (d >= 0 && vpr[d].kind == VPR_SCALAR_IV_STEPS && vpr[d].parent == b) || vp_is_single_scalar(o) { continue; }
                    let ex = vpb_nary(OP_EXTRACTELEMENT as i32, [o, idx0], vpf_none(), odl, "", -1);
                    vp_set_operand(r, i, vpr[ex].def);
                }
            }
            let k = vpr[r].kind;
            if k == VPR_REPLICATE {
                var ops: i32[>..<] = [];
                xv_to(vpr[r].ops, ops);
                let ui = vp_underlying_instr(r);
                let nr = vp_create_single_scalar_op(vpr[r].opcode, ops, -1, vpr[r].f, r, odl, ui);
                vp_insert_before(nr, r);
                vp_rauw(vpr[r].def, vpr[nr].def);
                vp_erase_recipe(r);
            } else if k == VPR_BRANCH_ON_MASK {
                vpb_nary(VPI_BRANCH_ON_COND, [vp_op(r, 0)], vpf_none(), odl, "", -1);
                vp_erase_recipe(r);
            } else if k == VPR_PRED_INST_PHI {
                let po = vp_op(r, 0);
                let ph = vpb_scalar_phi([vp_poison(vp_scalar_type(po)), po], odl, "", vpf_none(), -1);
                vp_rauw(vpr[r].def, vpr[ph].def);
                vp_erase_recipe(r);
            }
        }
    }
}

// processLaneForReplicateRegion(Plan, IdxTy, Lane, OldEntry, NewEntry)
fn vpx_process_lane_for_replicate_region(idx_ty: i32, lane: i64, old_entry: i32, new_entry: i32) {
    var m = hm_new();
    let il = vp_const_int(idx_ty, lane as u64);
    var ob: i32[>..<] = [];
    var nb: i32[>..<] = [];
    vp_depth_first(old_entry, false, ob);
    vp_depth_first(new_entry, false, nb);
    for j in ob.len {
        var o = vpb[ob[j]].first;
        var n = vpb[nb[j]].first;
        while o >= 0 && n >= 0 {
            for d in vp_num_defined_values(o) { hm_put(m, vp_defined_value(o, d) as u64, vp_defined_value(n, d) as i64); }
            for i in vp_nops(n) {
                let x = hm_get(m, vp_op(n, i) as u64, -1);
                if x >= 0 { vp_set_operand(n, i, x as i32); }
            }
            if vpr[n].kind == VPR_SCALAR_IV_STEPS {
                vpx_add_lane_to_start_index(n, lane, n);
            } else if vpm_vpi_r(n, OP_EXTRACTELEMENT as i32, 2) {
                vp_set_operand(n, 1, il);
            } else if vp_is_vp_phi(n) {
                let u = vp_single_user(vpr[o].def);
                if u >= 0 && (vp_is_vpi(u, VPI_BUILD_VECTOR) || vp_is_vpi(u, VPI_BUILD_STRUCT_VECTOR)) {
                    vp_set_operand(u, lane, vpr[n].def);
                }
            }
            o = vpr[o].next;
            n = vpr[n].next;
        }
    }
}

// dissolveReplicateRegion(Region, VF, Plan, IdxTy)
fn vpx_dissolve_replicate_region(reg: i32, vf: i64, idx_ty: i32) {
    let fe = vpb[reg].entry;
    let fx = vpb[reg].exiting;
    let pred = vp_single_pred(reg);
    let succ = vp_single_succ(reg);
    vpbu_disconnect(pred, reg);
    vpbu_disconnect(reg, succ);
    let parent = vpb[reg].parent;
    var bs: i32[>..<] = [];
    vp_depth_first(fe, false, bs);
    for b in bs { vpb[b].parent = parent; }
    vpb[reg].dead = true;
    vpx_convert_region_recipes_to_single_scalar(idx_ty, fe, vf);
    if vf == 1 {
        vpbu_connect(pred, fe);
        vpbu_connect(fx, succ);
        return;
    }
    var bvs: i32[>..<] = [];
    var phis: i32[>..<] = [];
    vp_block_phis(fx, phis);
    for p in phis {
        if vp_only_first_lane_used(vpr[p].def) { continue; }
        let sty = vpv[vpr[p].def].ty;
        let is_struct = ty_is_struct(sty);
        let pz = vp_poison(sty);
        var ops: i32[>..<] = [];
        for k in vf { ops.push(pz); }
        let bv = vp_new_instruction(if is_struct { VPI_BUILD_STRUCT_VECTOR } else { VPI_BUILD_VECTOR }, ops, vpf_none(), -1, "", -1);
        if !is_struct { bvs.push(bv); }
        vp_rauw(vpr[p].def, vpr[bv].def);
        vp_set_operand(bv, 0, vpr[p].def);
        vp_insert_recipe(bv, succ, vp_first_non_phi(succ));
    }
    var next = succ;
    var lane = vf - 1;
    while lane > 0 {
        let ce, cx = vp_clone_from(fe);
        var cbs: i32[>..<] = [];
        vp_depth_first(ce, false, cbs);
        for b in cbs { vpb[b].parent = parent; }
        vpx_process_lane_for_replicate_region(idx_ty, lane, fe, ce);
        vpbu_connect(cx, next);
        next = ce;
        lane--;
    }
    vpbu_connect(pred, fe);
    vpbu_connect(fx, next);
    // fold the build vectors fed by scalar phis into widen phis with an insertelement per lane
    for bv in bvs {
        for idx in vp_nops(bv) {
            let sp = vp_def(vp_op(bv, idx));
            let dl = vpr[sp].dl;
            let pv = vp_op(sp, 1);
            let pr = vp_def(pv);
            let poison = vp_op(sp, 0);
            let prev = if idx == 0 { poison } else { vp_op(bv, idx - 1) };
            vpb_set_after(pr);
            let ins = vpb_nary(OP_INSERTELEMENT as i32, [prev, pv, vp_const_int(T_I64, idx as u64)], vpf_none(), dl, "", -1);
            vpb_set_before(sp);
            let wp = vp_new_single_def(VPR_WIDEN_PHI, [prev, vpr[ins].def], vp_scalar_type(prev), -1, dl);
            vpb_insert(wp);
            vp_rauw(vpr[sp].def, vpr[wp].def);
            vp_erase_recipe(sp);
        }
        vp_rauw(vpr[bv].def, vp_op(bv, vp_nops(bv) - 1));
        vp_erase_recipe(bv);
    }
}

// materializeConstantVectorTripCount
fn vpx_materialize_constant_vector_trip_count(vf: i64, uf: i64) {
    let tc = vph.trip_count;
    if vp_num_users(tc) == 0 { return; }
    if vp_has_tail_folded() || !vp_has_scalar_tail() || vp_single_succ(vp_middle_block()) == vp_scalar_preheader() || !vp_is_ir_value(tc) { return; }
    let tcs = sc_get_scev(vp_ir(tc));
    if !sc_is_const(tcs) { return; }
    // SE.getElementCount(Ty, BestVF * BestUF): vscale * (VF * UF) with a scalable VF
    var vfxuf = sc_get_constant_ty(sc_ty(tcs), (vf * uf) as u64, false);
    if lv_sc { vfxuf = sc_mul(vfxuf, sc_get_vscale(sc_ty(tcs))); }
    let vtc = sc_mul(sc_get_udiv(tcs, vfxuf), vfxuf);
    if sc_is_const(vtc) { vp_set_underlying(vph.vtc, sc_value(vtc)); }
}

// isConditionTrueViaVFAndUF
recursive fn vpx_is_condition_true_via_vf_and_uf(cond: i32, vf: i64, uf: i64, pse: i32) -> bool {
    let r = vp_def(cond);
    let ok, a, b = vpm_binary(cond, OP_OR);
    if ok && vpr[r].kind != VPR_WIDEN_CAST {
        for k in vp_nops(r) { if vpx_is_condition_true_via_vf_and_uf(vp_op(r, k), vf, uf, pse) { return true; } }
        return false;
    }
    let can_iv = vpb[vp_vector_loop_region()].can_iv;
    let okc, l, rr = vpm_binary(cond, OP_ICMP);
    if !okc || vpr[r].f.pred != 32 { return false; }
    if rr != vph.vtc { return false; }
    let x = vpm_c_binary_with(l, OP_ADD, can_iv);
    if x < 0 || x != vph.vfxuf { return false; }
    var vtc = vp_scev_for_value(vph.vtc, pse, -1);
    if sc_is_cnc(vtc) { vtc = vp_scev_for_value(vph.trip_count, pse, -1); }
    let c = vpx_scev_element_count(sc_ty(vtc), vf * uf);
    return sc_is_known_predicate(32, vtc, c);
}
// ScalarEvolution::getElementCount(Ty, EC) for EC = n (scalable when lv_sc): n, or n * vscale
fn vpx_scev_element_count(ty: i32, n: i64) -> i32 {
    let c = sc_get_constant_ty(ty, n as u64, false);
    return if lv_sc { sc_mul(c, sc_get_vscale(ty)) } else { c };
}
// simplifyBranchConditionForVFAndUF
fn vpx_simplify_branch_condition_for_vf_and_uf(vf: i64, uf: i64, pse: i32) -> bool {
    let region = vp_vector_loop_region();
    let exiting = vp_exiting_basic_block(region);
    let term = vpb[exiting].last;
    fn is_can_iv_inc(v: i32) -> bool { let ok, a, b = vpm_binary(v, OP_ADD); ok && b == vph.vfxuf }
    var matched_count = false;
    if vpm_vpi_r(term, VPI_BRANCH_ON_COUNT, 2) {
        let civ = vp_op(term, 0);
        if is_can_iv_inc(civ) { matched_count = true; }
        else {
            let ok, a, b = vpm_binary(civ, OP_ADD);
            if ok && ((is_can_iv_inc(a) && vp_is_ir_value(b)) || (is_can_iv_inc(b) && vp_is_ir_value(a))) { matched_count = true; }
        }
    }
    let okb = vpm_vpi_r(term, VPI_BRANCH_ON_COND, 1);
    var alm_not = false;
    if okb {
        let nd = vp_def(vp_op(term, 0));
        if vpm_vpi_r(nd, VPI_NOT, 1) && vp_val_is_vpi(vp_op(nd, 0), VPI_ACTIVE_LANE_MASK) { alm_not = true; }
    }
    if matched_count || alm_not {
        var vtc = vp_scev_for_value(vph.vtc, pse, -1);
        if sc_is_cnc(vtc) { vtc = vp_scev_for_value(vph.trip_count, pse, -1); }
        let c = vpx_scev_element_count(sc_ty(vtc), vf * uf);
        if !sc_is_known_predicate(37, vtc, c) { return false; }
    } else if okb {
        if !vpx_is_condition_true_via_vf_and_uf(vp_op(term, 0), vf, uf, pse) { return false; }
    } else if vpm_vpi_r(term, VPI_BRANCH_ON_TWO_CONDS, 2) {
        if !vpx_is_condition_true_via_vf_and_uf(vp_op(term, 1), vf, uf, pse) { return false; }
    } else { return false; }
    if vpm_vpi_r(term, VPI_BRANCH_ON_TWO_CONDS, 2) { vp_set_operand(term, 1, vp_true()); return true; }
    let boc = vp_new_instruction(VPI_BRANCH_ON_COND, [vp_true()], vpf_none(), vpr[term].dl, "", -1);
    vp_append_recipe(exiting, boc);
    vp_erase_recipe(term);
    return true;
}
// optimizeForVFAndUF
fn vpx_optimize_for_vf_and_uf(vf: i64, uf: i64, pse: i32) {
    var phis: i32[>..<] = [];
    vp_block_phis(vp_entry_basic_block(vp_vector_loop_region()), phis);
    for p in phis {
        // tryToReplaceALMWithWideALM: only with -enable-wide-active-lane-mask, a vector VF and UF > 1
        if vpr[p].kind == VPR_ACTIVE_LANE_MASK_PHI && flag_bool("enable-wide-active-lane-mask", false) && (vf > 1 || lv_sc) && uf > 1 {
            vp_unported("wide active lane masks");
        }
    }
    var changed = vpx_simplify_branch_condition_for_vf_and_uf(vf, uf, pse);
    if vpx_optimize_vector_induction_width(vf, uf) { changed = true; }
    if changed { vp_set_vf(vf); }
}
// optimizeVectorInductionWidthForTCAndVFUF
fn vpx_optimize_vector_induction_width(vf: i64, uf: i64) -> bool {
    if vp_vector_loop_region() < 0 || lv_sc { return false; }
    if !vp_is_constant_int(vph.trip_count) { return false; }
    let tcv = vp_ir(vph.trip_count);
    // ComputeBitWidth(TC, VF * UF): the minimum power-of-2 width that fits the aligned trip count, at least 8 (it has
    // no side effects: computed once a canonical widened IV needs it)
    fn compute_bit_width() -> i64 {
        let w = ty_bits(vals[tcv].ty);
        if w > 64 { vp_unported("optimizeVectorInductionWidthForTCAndVFUF with a trip count wider than 64 bits"); }
        let wmask: u64 = if w == 64 { 0xFFFFFFFFFFFFFFFF } else { ((1 as u64) << (w as u64)) - 1 };
        let tc = (ci_ap(tcv).lo as u64) & wmask;
        let al = ((vf * uf) as u64) & wmask;
        var q = tc / al;
        if tc % al != 0 { q += 1; }
        let max_val = (al * q - 1) & wmask;
        var active: i64 = 0;
        var x = max_val;
        while x != 0 { active++; x = x >> 1; }
        var nbw: i64 = 1;
        if active == 0 { nbw = 0; } else { while nbw < active { nbw *= 2; } }
        if nbw < 8 { nbw = 8; }
        return nbw;
    }
    var new_ty: i32 = -1;
    var changed = false;
    var phis: i32[>..<] = [];
    vp_block_phis(vp_entry_basic_block(vp_vector_loop_region()), phis);
    for p in phis {
        if !vp_is_canonical_widen_iv(p) { continue; }
        if new_ty < 0 { new_ty = ty_int(compute_bit_width()); }
        let wv = vp_val(p);
        if vp_has_more_than_one_unique_user(wv) || new_ty == vp_scalar_type(wv) { continue; }
        // the single user must be a header-mask comparison with the backedge-taken count
        let cmp = vp_single_user(wv);
        if cmp < 0 || vpr[cmp].kind != VPR_INSTRUCTION || vpr[cmp].opcode != OP_ICMP as i32 { continue; }
        if vp_op(cmp, 0) != wv || vph.btc < 0 { continue; }
        let b = vp_def(vp_op(cmp, 1));
        if b < 0 || vpr[b].kind != VPR_INSTRUCTION || vpr[b].opcode != VPI_BROADCAST || vp_op(b, 0) != vph.btc { continue; }
        let zero = vp_const_int(new_ty, 0);
        let one = vp_const_int(new_ty, 1);
        let nw = vp_new_widen_int_or_fp_induction(vpv[wv].uv, zero, one, vp_op(p, 2), vpr[p].ind, vpr[p].f, vpr[p].dl, -1);
        vp_insert_before(nw, p);
        let nbtc = vp_new_single_def(VPR_WIDEN_CAST, [vp_or_create_backedge_taken_count()], new_ty, -1, -1);
        vpr[nbtc].opcode = OP_TRUNC as i32;
        vpr[nbtc].f = vp_default_flags(OP_TRUNC as i32, new_ty);
        vp_append_recipe(vp_vector_preheader(), nbtc);
        vpb_set_before(cmp);
        let ncmp = vpb_icmp(vpr[cmp].f.pred as i64, vp_val(nw), vp_val(nbtc), -1, "");
        vp_rauw(vp_val(cmp), vp_val(ncmp));
        changed = true;
    }
    return changed;
}

// convertToConcreteRecipes
fn vpx_widen_phi(incoming: const i32[:], dl: i32, name: const u8[:]) -> i32 {
    let r = vp_new_single_def(VPR_WIDEN_PHI, incoming, vp_scalar_type(incoming[0]), -1, dl);
    vpr[r].name = intern(name);
    return vpb_insert(r);
}
fn vpx_widen_cast(o: i64, v: i32, ty: i32) -> i32 {
    let r = vp_new_single_def(VPR_WIDEN_CAST, [v], ty, -1, -1);
    vpr[r].opcode = o as i32;
    vpr[r].f = vp_default_flags(o as i32, ty);
    return vpb_insert(r);
}
// expandVPWidenPointerInduction(R)
fn vpx_expand_widen_pointer_induction(r: i32) {
    let start = vp_op(r, 0);
    let step = vp_op(r, 1);
    var vf = vp_op(r, 2);
    let dl = vpr[r].dl;
    vpb_set_before(r);
    let sphi = vpb_scalar_phi([start], dl, "pointer.phi", vpf_none(), -1);
    let bb = vpr[r].parent;
    vpb_set_at(bb, vp_first_non_phi(bb));
    let sty = vp_scalar_type(step);
    let sv = vpb_nary(VPI_STEP_VECTOR, [], vpf_none(), -1, "", sty);
    vpr[sv].with_type = true;
    let off = vpb_nary(OP_MUL as i32, [vpr[sv].def, step], vpf_wrap(false, false), -1, "", -1);
    let pa = vpb_nary(VPI_WIDE_PTR_ADD, [vpr[sphi].def, vpr[off].def], vpf_gep(0), dl, "vector.gep", -1);
    vp_rauw(vpr[r].def, vpr[pa].def);
    let ex = vp_exiting_basic_block(vp_vector_loop_region());
    vpb_set_before(vp_terminator(ex));
    vf = vpb_scalar_zext_or_trunc(vf, sty, vp_scalar_type(vf), dl);
    let inc = vpb_nary(OP_MUL as i32, [step, vf], vpf_wrap(false, false), -1, "", -1);
    let ig = vpb_nary(VPI_PTR_ADD, [vpr[sphi].def, vpr[inc].def], vpf_gep(0), dl, "ptr.ind", -1);
    vp_add_operand(sphi, vpr[ig].def);
}
// expandVPWidenIntOrFpInduction
fn vpx_expand_widen_int_or_fp_induction(w: i32) {
    var start = vp_op(w, 0);
    var step = vp_op(w, 1);
    let vfv = vp_op(w, 2);
    let dl = vpr[w].dl;
    let ty = vpv[vpr[w].def].ty;
    let d = vpr[w].ind;
    let f = vpr[w].f;
    var add_op = OP_ADD;
    var mul_op = OP_MUL;
    if ind_descs[d].kind != IK_INT { add_op = ind_opcode(d); mul_op = OP_FMUL; }
    vpb_set_at_end(vp_vector_preheader());
    var step_ty = vp_scalar_type(step);
    if ty_bits(ty_scalar(ty)) < ty_bits(ty_scalar(step_ty)) {
        step = vp_val(vpb_scalar_cast(OP_TRUNC, step, ty, dl, vpf_none()));
        start = vp_val(vpb_scalar_cast(OP_TRUNC, start, ty, dl, vpf_none()));
        step_ty = ty;
    }
    let iv_int_ty = ty_int(cf_prim_bits(ty_scalar(step_ty)));   // getScalarSizeInBits (also for FP steps)
    var init = vp_val(vpb_nary(VPI_STEP_VECTOR, [], vpf_none(), -1, "", iv_int_ty));
    if ty_is_fp(step_ty) { init = vp_val(vpx_widen_cast(OP_UITOFP, init, step_ty)); }
    let splat_start = vp_val(vpb_nary(VPI_BROADCAST, [start], vpf_none(), -1, "", -1));
    let splat_step = vp_val(vpb_nary(VPI_BROADCAST, [step], vpf_none(), -1, "", -1));
    init = vp_val(vpb_nary(mul_op as i32, [init, splat_step], f, -1, "", -1));
    init = vp_val(vpb_nary(add_op as i32, [splat_start, init], f, -1, "induction", -1));
    vpb_set_before(w);
    let wide_phi = vpx_widen_phi([init], dl, "vec.ind");
    var inc: i32 = -1;
    var prev: i32 = -1;
    if vp_nops(w) == 5 {
        inc = vp_op(w, 3);
        prev = vp_op(w, 4);
    } else {
        let vr_ = vp_def(vfv);
        vpb_set_at_end(vp_vector_preheader());
        if vr_ >= 0 && vp_enclosing_loop_region(vpr[vr_].parent) >= 0 { vpb_set_after(vr_); }
        var vf2: i32 = -1;
        if ty_is_fp(step_ty) { vf2 = vp_val(vpb_scalar_cast(OP_UITOFP, vfv, step_ty, dl, vpf_none())); }
        else { vf2 = vpb_scalar_zext_or_trunc(vfv, step_ty, vp_scalar_type(vfv), dl); }
        inc = vp_val(vpb_nary(mul_op as i32, [step, vf2], f, -1, "", -1));
        inc = vp_val(vpb_nary(VPI_BROADCAST, [inc], vpf_none(), -1, "", -1));
        prev = vpr[wide_phi].def;
    }
    let exiting = vp_exiting_basic_block(vp_vector_loop_region());
    vpb_set_before(vp_terminator(exiting));
    let nxt = vpb_nary(add_op as i32, [prev, inc], f, dl, "vec.ind.next", -1);
    vp_add_operand(wide_phi, vpr[nxt].def);
    vp_rauw(vpr[w].def, vpr[wide_phi].def);
}
// expandVPDerivedIV
fn vpx_expand_derived_iv(r: i32) {
    vpb_set_before(r);
    let start = vp_op(r, 0);
    var index = vp_op(r, 1);
    let step = vp_op(r, 2);
    let step_ty = vp_scalar_type(step);
    let index_ty = vp_scalar_type(index);
    if ty_is_int(ty_scalar(step_ty)) { index = vpb_scalar_sext_or_trunc(index, step_ty, index_ty, -1); }
    else { index = vp_val(vpb_scalar_cast(OP_SITOFP, index, step_ty, -1, vpf_none())); }
    let d = vpr[r].def;
    let k = vpr[r].ind_kind as i32;
    if k == IK_INT {
        let m = vpb_nary(OP_MUL as i32, [index, step], vpf_wrap(false, false), -1, "", -1);
        vp_rauw(d, vp_val(vpb_add(start, vp_val(m), -1, "", false, false)));
    } else if k == IK_PTR {
        let m = vpb_nary(OP_MUL as i32, [index, step], vpf_wrap(false, false), -1, "", -1);
        vp_rauw(d, vp_val(vpb_nary(VPI_PTR_ADD, [start, vp_val(m)], vpf_gep(0), -1, "", -1)));
    } else if k == IK_FP {
        let fpb = vpr[r].fp_binop;
        let fmf = insts[inst_of(fpb)].fmf;
        let fm = vpb_nary(OP_FMUL as i32, [step, index], vpf_fmf(fmf), -1, "", -1);
        vp_rauw(d, vp_val(vpb_nary(iop(fpb) as i32, [start, vp_val(fm)], vpf_fmf(fmf), -1, "", -1)));
    }
}
fn vpx_convert_to_concrete_recipes() {
    var bs: i32[>..<] = [];
    vp_all_basic_blocks_deep(bs);
    for bb in bs {
        var rs: i32[>..<] = [];
        vp_block_recipes(bb, rs);
        for r in rs {
            if vpr[r].dead { continue; }
            let k = vpr[r].kind;
            if k == VPR_WIDEN_INT_OR_FP_INDUCTION { vpx_expand_widen_int_or_fp_induction(r); vp_erase_recipe(r); continue; }
            if k == VPR_WIDEN_POINTER_INDUCTION {
                // onlyScalarsGenerated(Plan.hasScalableVF())
                if vp_only_scalar_values_used(vpr[r].def) && (!lv_sc || vp_only_first_lane_used(vpr[r].def)) { vp_unported("scalarizing pointer inductions in convertToConcreteRecipes"); }
                vpx_expand_widen_pointer_induction(r);
                vp_erase_recipe(r);
                continue;
            }
            if k == VPR_DERIVED_IV { vpx_expand_derived_iv(r); vp_erase_recipe(r); continue; }
            if k == VPR_BLEND {
                // expand a blend into a chain of selects
                vpb_set_before(r);
                var sel = vp_blend_incoming(r, 0);
                for i in 1..vp_blend_num_incoming(r) {
                    let sr = vpb_nary(OP_SELECT as i32, [vp_blend_mask(r, i), vp_blend_incoming(r, i), sel], vpr[r].f, vpr[r].dl, "predphi", -1);
                    sel = vpr[sr].def;
                }
                vp_rauw(vpr[r].def, sel);
                vp_erase_recipe(r);
                continue;
            }
            if k == VPR_VECTOR_END_POINTER {
                if vp_nops(r) < 3 { vp_end_pointer_materialize_offset(r, 0); }
                continue;
            }
            if k == VPR_WIDEN_CANONICAL_IV {
                vpb_set_before(r);
                let civ = vp_op(r, 0);
                let cty = vp_scalar_type(civ);
                var step = if vp_nops(r) > 1 { vp_op(r, 1) } else { vp_const_int(cty, 0) };
                let bc = vpb_nary(VPI_BROADCAST, [civ], vpf_none(), -1, "", -1);
                let bs = vpb_nary(VPI_BROADCAST, [step], vpf_none(), -1, "", -1);
                let sv = vpb_nary(VPI_STEP_VECTOR, [], vpf_none(), -1, "", cty);
                vpr[sv].with_type = true;
                let st = vpb_add(vpr[bs].def, vpr[sv].def, -1, "", false, false);
                let f = vpr[r].f;
                let cv = vpb_add(vpr[bc].def, vpr[st].def, vpr[r].dl, "vec.iv", f.nuw, f.nsw);
                vp_rauw(vpr[r].def, vpr[cv].def);
                vp_erase_recipe(r);
                continue;
            }
            if k == VPR_EXPRESSION {
                // VPExpressionRecipe::decompose: the members go back before the expression (duplicates once), the
                // placeholders become the external operands, the users get the last member
                let n = vpe_num_members(r);
                for i in n { let m = vpe_member(r, i); if vpr[m].parent < 0 { vp_insert_before(m, r); } }
                for j in vp_nops(r) { vp_rauw(vpe_placeholder(r, j), vp_op(r, j)); }
                vp_rauw(vpr[r].def, vpr[vpe_member(r, n - 1)].def);
                xv_clear(vpr[r].expr_recipes);
                vp_erase_recipe(r);
                continue;
            }
            // expand LastActiveLane into Not + FirstActiveLane + Sub
            if vp_is_vpi(r, VPI_LAST_ACTIVE_LANE) {
                vpb_set_before(r);
                var nots: i32[>..<] = [];
                for k in vp_nops(r) { nots.push(vp_val(vpb_not(vp_op(r, k), vpr[r].dl, ""))); }
                let idx_ty = ty_int(dl_ptr(0).idx);
                let fil = vp_val(vpb_nary(VPI_FIRST_ACTIVE_LANE, nots, vpf_none(), vpr[r].dl, "first.inactive.lane", idx_ty));
                let one = vp_const_int(vp_scalar_type(fil), 1);
                let ll = vpb_sub(fil, one, vpr[r].dl, "last.active.lane", false, false);
                vp_rauw(vpr[r].def, vp_val(ll));
                vp_erase_recipe(r);
                continue;
            }
            // lower MaskedCond with a block mask to LogicalAnd
            if vp_is_vpi(r, VPI_MASKED_COND) {
                if !vp_is_masked(r) { fatal("internal: loop-vectorize: Unmasked MaskedCond should be simplified earlier"); }
                vpb_set_before(r);
                let la = vpb_nary(VPI_LOGICAL_AND, [vp_mask_of(r), vp_op(r, 0)], vpf_none(), -1, "", -1);
                vp_rauw(vpr[r].def, vp_val(la));
                vp_erase_recipe(r);
                continue;
            }
            if vp_is_vpi(r, VPI_CANONICAL_IV_INCREMENT_FOR_PART) {
                vpb_set_before(r);
                let f = vpr[r].f;
                let add = vpb_nary(OP_ADD as i32, [vp_op(r, 0), vp_op(r, 1)], vpf_wrap(f.nuw, f.nsw), vpr[r].dl, "", -1);
                vp_rauw(vpr[r].def, vp_val(add));
                vp_erase_recipe(r);
                continue;
            }
            if vpm_vpi_r(r, VPI_BRANCH_ON_COUNT, 2) {
                vpb_set_before(r);
                let dl = vpr[r].dl;
                let c = vpb_icmp(32, vp_op(r, 0), vp_op(r, 1), dl, "");
                vpb_nary(VPI_BRANCH_ON_COND, [vp_val(c)], vpf_none(), dl, "", -1);
                vp_erase_recipe(r);
                continue;
            }
            if vpm_vpi_r(r, VPI_WIDE_IV_STEP, 2) {
                vpb_set_before(r);
                var vstep = vp_op(r, 0);
                var sstep = vp_op(r, 1);
                let ivty = vpv[vpr[r].def].ty;
                if vp_scalar_type(vstep) != ivty { let wc = vpx_widen_cast(if ty_is_fp(ivty) { OP_UITOFP } else { OP_TRUNC }, vstep, ivty); vstep = vpr[wc].def; }
                if vp_scalar_type(sstep) != ivty { let wc = vpx_widen_cast(OP_TRUNC, sstep, ivty); sstep = vpr[wc].def; }
                var mf = vp_default_flags(OP_MUL as i32, -1);
                var mo = OP_MUL as i32;
                if ty_is_fp(ivty) { mo = OP_FMUL as i32; mf = vpf_fmf(if vpr[r].f.ot == VOT_FMF { vpr[r].f.fmf } else { 0 }); }
                let m = vpb_nary(mo, [vstep, sstep], mf, vpr[r].dl, "", -1);
                vp_rauw(vpr[r].def, vpr[m].def);
                vp_erase_recipe(r);
                continue;
            }
        }
    }
}

// dissolveLoopRegions (VPRegionBlock::dissolveToCFGLoop)
fn vpx_find_canonical_iv_increment(region: i32) -> i32 {
    let can_iv = vpb[region].can_iv;
    var inc: i32 = -1;
    for j in vp_num_users(can_iv) {
        let u = vp_user(can_iv, j);
        if vpr[u].kind != VPR_INSTRUCTION { continue; }
        let step = vpm_c_binary_with(vpr[u].def, OP_ADD, can_iv);
        if step < 0 { continue; }
        var is_step = false;
        // m_VScale: a scalar llvm.vscale VPInstruction::Intrinsic
        fn is_vscale(v: i32) -> bool { let d = vp_def(v); return d >= 0 && vpr[d].kind == VPR_INSTRUCTION && vpr[d].opcode == VPI_INTRINSIC && vp_intrinsic_id(d) == IID_vscale; }
        if !vpv[vph.vfxuf].materialized { is_step = step == vph.vfxuf; }
        else {
            if !vpv[vph.uf].materialized {
                is_step = step == vph.uf || vpm_c_binary_with(step, OP_MUL, vph.uf) >= 0 && is_vscale(vpm_c_binary_with(step, OP_MUL, vph.uf));
            } else {
                let cuf = xv_get(vph.ufs, 0) as u64;
                // alias masking: the number of active lanes of the dependence mask (zext / trunc or itself)
                var na = step;
                let nd = vp_def(step);
                if nd >= 0 && vpr[nd].kind == VPR_INSTRUCTION && (vpr[nd].opcode == OP_ZEXT as i32 || vpr[nd].opcode == OP_TRUNC as i32) { na = vp_op(nd, 0); }
                let nad = vp_def(na);
                // fixed VF: the concrete UF; scalable VF: vscale, vscale * UF, or shl(vscale, log2(UF))
                if nad >= 0 && vpr[nad].kind == VPR_INSTRUCTION && vpr[nad].opcode == VPI_NUM_ACTIVE_LANES { is_step = true; }
                else if vpm_specific_int(step, cuf) { is_step = true; }
                else if cuf == 1 { is_step = is_vscale(step); }
                else {
                    let okm, ma, mb = vpm_binary(step, OP_MUL);
                    if okm && ((vpm_specific_int(ma, cuf) && is_vscale(mb)) || (vpm_specific_int(mb, cuf) && is_vscale(ma))) { is_step = true; }
                    else if (cuf & (cuf - 1)) == 0 {
                        let oks, sa, sb = vpm_binary(step, OP_SHL);
                        var lg: u64 = 0;
                        while ((1 as u64) << lg) < cuf { lg++; }
                        is_step = oks && is_vscale(sa) && vpm_specific_int(sb, lg);
                    }
                }
            }
        }
        if is_step { inc = u; }
    }
    return inc;
}
fn vpx_dissolve_to_cfg_loop(region: i32) {
    let header = vpb[region].entry;
    let latch = vpb[region].exiting;
    let can_iv = vpb[region].can_iv;
    if vp_num_users(can_iv) != 0 {
        let zero = vp_const_int(vpv[can_iv].ty, 0);
        let dl = vpv[can_iv].dl;
        var inc = vpx_find_canonical_iv_increment(region);
        if inc < 0 {
            if vpv[vph.vfxuf].materialized { fatal("internal: VFxUF can be used only before it is materialized"); }
            vpb_set_before(vp_terminator(latch));
            inc = vpb_nary(OP_ADD as i32, [can_iv, vph.vfxuf], vpf_wrap(vpb[region].can_iv_nuw, false), dl, "index.next", -1);
        }
        vpb_set_at(header, vpb[header].first);
        let sc = vpb_scalar_phi([zero, vpr[inc].def], dl, "index", vpf_none(), -1);
        vp_rauw(can_iv, vpr[sc].def);
    }
    let ph = vp_single_pred(region);
    vpbu_disconnect(ph, region);
    var bs: i32[>..<] = [];
    vp_depth_first(vpb[region].entry, false, bs);
    for b in bs { vpb[b].parent = vpb[region].parent; }
    vpbu_connect(ph, header);
    vpbu_transfer_successors(region, latch);
    vpbu_connect(latch, header);
    vpb[region].dead = true;
}
fn vpx_dissolve_loop_regions() {
    var bs: i32[>..<] = [];
    vp_depth_first(vph.entry, true, bs);
    vp_only_regions(bs);
    var regions: i32[>..<] = [];
    for r in bs { if !vp_is_replicator(r) { regions.push(r); } }
    for r in regions { vpx_dissolve_to_cfg_loop(r); }
}

// expandBranchOnTwoConds
fn vpx_expand_branch_on_two_conds() {
    var wl: i32[>..<] = [];
    var bs: i32[>..<] = [];
    vp_depth_first(vph.entry, false, bs);
    for b in bs {
        if !vp_is_basic(b) || vp_block_empty(b) { continue; }
        if vpm_vpi_r(vpb[b].last, VPI_BRANCH_ON_TWO_CONDS, 2) { wl.push(vpb[b].last); }
    }
    for br in wl {
        let dl = vpr[br].dl;
        let bb = vpr[br].parent;
        var succs: i32[>..<] = [];
        xv_to(vpb[bb].succs, succs);
        if succs.len != 3 { fatal("internal: loop-vectorize: BranchOnTwoConds must have exactly 3 successors"); }
        for sc in succs { vpbu_disconnect(bb, sc); }
        let c0 = vp_op(br, 0);
        let c1 = vp_op(br, 1);
        if succs[0] == succs[1] {
            vpb_set_before(br);
            let comb = vpb_nary(OP_OR as i32, [c0, c1], vpf_disjoint(false), dl, "", -1);
            vpb_nary(VPI_BRANCH_ON_COND, [vp_val(comb)], vpf_none(), dl, "", -1);
            vpbu_connect(bb, succs[0]);
            vpbu_connect(bb, succs[2]);
            vp_erase_recipe(br);
            continue;
        }
        var nm: u8[>..<] = [];
        nm.append(sbytes(vpb[bb].name));
        nm.append(".interim");
        let interim = vp_create_basic_block(nm);
        vp_erase_recipe(br);
        vpb_set_at_end(bb);
        vpb_nary(VPI_BRANCH_ON_COND, [c0], vpf_none(), dl, "", -1);
        vpbu_connect(bb, succs[0]);
        vpbu_connect(bb, interim);
        vpb_set_at_end(interim);
        vpb_nary(VPI_BRANCH_ON_COND, [c1], vpf_none(), dl, "", -1);
        vpbu_connect(interim, succs[1]);
        vpbu_connect(interim, succs[2]);
    }
}

// materializeBackedgeTakenCount
fn vpx_materialize_backedge_taken_count(vector_ph: i32) {
    let btc = vp_or_create_backedge_taken_count();
    if vp_num_users(btc) == 0 { return; }
    vpb_set_at(vector_ph, vpb[vector_ph].first);
    let tcty = vp_scalar_type(vph.trip_count);
    let t = vpb_sub(vph.trip_count, vp_const_int(tcty, 1), -1, "trip.count.minus.1", false, false);
    vp_rauw(btc, vp_val(t));
}
// materializeVectorTripCount
fn vpx_materialize_vector_trip_count(vector_ph: i32, tail_by_masking: bool, rse: bool, step: i32) {
    let vtc = vph.vtc;
    if vp_num_users(vtc) == 0 || vpv[vtc].uv >= 0 { return; }
    var tc = vph.trip_count;
    let tcty = vp_scalar_type(tc);
    var ip = vpb[vector_ph].first;
    let sr = vp_def(step);
    if sr >= 0 { ip = vpr[sr].next; }
    vpb_set_at(vector_ph, ip);
    // (no vscale_range: MaxRuntimeStep is std::nullopt on X86 / NoTTI)
    // tail folded: round N up to a multiple of Step (adding Step - 1 may wrap; the vector IV then wraps to zero)
    if tail_by_masking {
        let sm1 = vpb_sub(step, vp_const_int(tcty, 1), -1, "", false, false);
        tc = vp_val(vpb_add(tc, vp_val(sm1), -1, "n.rnd.up", false, false));
    }
    var r = vp_val(vpb_nary(OP_UREM as i32, [tc, step], vpf_none(), -1, "n.mod.vf", -1));
    if rse {
        let z = vpb_icmp(32, r, vp_const_int(tcty, 0), -1, "");
        r = vp_val(vpb_nary(OP_SELECT as i32, [vp_val(z), step, r], vpf_none(), -1, "", -1));
    }
    let res = vpb_sub(tc, r, -1, "n.vec", false, false);
    vp_rauw(vtc, vp_val(res));
}
// VPBuilder::createElementCount(Ty, EC) (EC = n, scalable when lv_sc): a constant, or vscale (createVScale: a scalar
// llvm.vscale VPInstruction::Intrinsic) times n (a nuw mul) when n != 1
fn vpb_element_count(ty: i32, n: i64) -> i32 {
    let c = vp_const_int(ty, n as u64);
    if !lv_sc { return c; }
    let vs = vp_val(vpb_nary(VPI_INTRINSIC, [vp_const_int(T_I32, IID_vscale as u64)], vpf_none(), -1, "", ty));
    if n == 1 { return vs; }
    return vp_val(vpb_nary(OP_MUL as i32, [vs, c], vpf_wrap(true, false), -1, "", -1));
}
// materializeFactors
fn vpx_materialize_factors(vector_ph: i32, vf: i64) {
    if vpv[vph.vf].materialized { return; }
    vpb_set_at(vector_ph, vpb[vector_ph].first);
    let tcty = vp_scalar_type(vph.trip_count);
    let uf = xv_get(vph.ufs, 0) as i64;
    if vp_num_users(vph.vf) == 0 {
        vp_rauw(vph.vfxuf, vpb_element_count(tcty, vf * uf));
        return;
    }
    let rvf = vpb_element_count(tcty, vf);
    if !vp_only_scalar_values_used(vph.vf) {
        let bc = vpb_nary(VPI_BROADCAST, [rvf], vpf_none(), -1, "", -1);
        let vfv = vph.vf;
        vp_replace_uses_with_if(vfv, vpr[bc].def) { u, i => !vp_uses_scalars(u, vfv) };
    }
    vp_rauw(vph.vf, rvf);
    let mul = vpb_nary(OP_MUL as i32, [rvf, vp_const_int(tcty, uf as u64)], vpf_wrap(true, false), -1, "", -1);
    vp_rauw(vph.vfxuf, vp_val(mul));
}

// VPSCEVExpander::tryToExpand: a VPValue or -1
var vpsx_dl: i32 = -1;
recursive fn vpsx_try_to_expand(s: i32) -> i32 {
    // tryToReuseIRValue
    if !sc_is_const(s) && !sc_is_unknown(s) {
        var vs: i32[>..<] = [];
        sc_get_scev_values(s, vs);
        let ph = vpb[vph.entry].irbb;
        for v in vs {
            if !is_inst(v) { return vp_live_in(v); }
            if !dt_dominates_block(DT_DOM, inst_parent(v), ph) { continue; }
            var drop: i32[>..<] = [];
            if !sc_can_reuse_instruction(s, v, drop) { continue; }
            for di in drop { sx_drop_poison_annotations_and_reinfer(di); }
            return vp_live_in(v);
        }
    }
    let k = sc_kind(s);
    if k == SC_CONST || k == SC_UNKNOWN { return vp_live_in(sc_value(s)); }
    // createVScale(Ty, DL)
    if k == SC_VSCALE { return vp_val(vpb_nary(VPI_INTRINSIC, [vp_const_int(T_I32, IID_vscale as u64)], vpf_none(), vpsx_dl, "", sc_ty(s))); }
    if k == SC_ADD || k == SC_MUL {
        let nuw = sc_has_nuw(s);
        let nsw = sc_has_nsw(s);
        if ty_kind(sc_ty(s)) == TK_PTR {
            // a ptradd of the pointer base and the integer offset, matching SCEVExpander
            let base = vpsx_try_to_expand(sc_get_pointer_base(s));
            if base < 0 { return -1; }
            let off = vpsx_try_to_expand(sc_remove_pointer_base(s));
            if off < 0 { return -1; }
            return vp_val(vpb_nary(VPI_PTR_ADD, [base, off], vpf_gep(if nuw { GEP_NUW } else { 0 }), vpsx_dl, "", -1));
        }
        let o = if k == SC_ADD { OP_ADD } else { OP_MUL };
        let mark = vpsx_stack.len;
        var j = sc_nops(s) - 1;
        while j >= 0 {
            let ov = vpsx_try_to_expand(sc_op(s, j));
            if ov < 0 { vpsx_stack.resize(mark); return -1; }
            vpsx_stack.push(ov);
            j--;
        }
        var res = vpsx_stack[mark];
        for i in mark + 1..vpsx_stack.len {
            res = vp_val(vpb_nary(o as i32, [res, vpsx_stack[i]], vpf_wrap(nuw, nsw), vpsx_dl, "", -1));
        }
        vpsx_stack.resize(mark);
        return res;
    }
    if k == SC_UDIV {
        let l = vpsx_try_to_expand(sc_op(s, 0));
        if l < 0 { return -1; }
        let r = vpsx_try_to_expand(sc_op(s, 1));
        if r < 0 { return -1; }
        return vp_val(vpb_nary(OP_UDIV as i32, [l, r], vpf_exact(false), vpsx_dl, "", -1));
    }
    if k == SC_TRUNC || k == SC_ZEXT || k == SC_SEXT {
        let o = vpsx_try_to_expand(sc_op(s, 0));
        if o < 0 { return -1; }
        let opc = if k == SC_TRUNC { OP_TRUNC } else if k == SC_ZEXT { OP_ZEXT } else { OP_SEXT };
        return vp_val(vpb_scalar_cast(opc, o, sc_ty(s), vpsx_dl, vp_default_flags(opc as i32, sc_ty(s))));
    }
    if k == SC_UMAX || k == SC_SMAX || k == SC_UMIN || k == SC_SMIN {
        let id = if k == SC_UMAX { IID_umax } else if k == SC_SMAX { IID_smax } else if k == SC_UMIN { IID_umin } else { IID_smin };
        let mark = vpsx_stack.len;
        var j = sc_nops(s) - 1;
        while j >= 0 {
            let ov = vpsx_try_to_expand(sc_op(s, j));
            if ov < 0 { vpsx_stack.resize(mark); return -1; }
            vpsx_stack.push(ov);
            j--;
        }
        var res = vpsx_stack[mark];
        // createScalarIntrinsic: the intrinsic id is a trailing i32 operand
        for i in mark + 1..vpsx_stack.len {
            res = vp_val(vpb_nary(VPI_INTRINSIC, [res, vpsx_stack[i], vp_const_int(T_I32, id as u64)], vpf_none(), vpsx_dl, "", sc_ty(s)));
        }
        vpsx_stack.resize(mark);
        return res;
    }
    return -1;
}
var vpsx_stack: i32[>..<];

// expandSCEVsToVPInstructions
fn vpx_expand_scevs_to_vp_instructions() {
    let entry = vph.entry;
    vpsx_dl = inst_get_md(block_terminator(vpb[entry].irbb), 0);
    var rs: i32[>..<] = [];
    vp_block_recipes(entry, rs);
    for r in rs {
        if vpr[r].kind != VPR_EXPAND_SCEV || vp_num_users(vpr[r].def) == 0 { continue; }
        vpb_set_before(r);
        let e = vpsx_try_to_expand(vpr[r].expr);
        if e < 0 { continue; }
        vp_rauw(vpr[r].def, e);
        if vph.trip_count == vpr[r].def { vph.trip_count = vp_poison(vp_scalar_type(vpr[r].def)); }
        vp_erase_recipe(r);
    }
}

// cse
fn vpx_cse_can_handle(r: i32) -> bool {
    let is_iid, oc = vpt_opcode_or_iid(r);
    if oc < 0 { return false; }
    if !is_iid && (oc == OP_INSERTVALUE as i32 || oc == OP_EXTRACTVALUE as i32 || oc == OP_ALLOCA as i32) { return false; }
    return !vp_may_read_or_write_memory(r);
}
fn vpx_cse_gep_src(r: i32) -> i32 {
    let k = vpr[r].kind;
    if k == VPR_REPLICATE { let ui = vp_underlying_instr(r); if iop(ui) == OP_GEP { return insts[inst_of(ui)].ty2; } return -1; }
    if k == VPR_VECTOR_POINTER || k == VPR_WIDEN_GEP { return vpr[r].src_elt_ty; }
    return -1;
}
fn vpx_cse_is_equal(l: i32, r: i32) -> bool {
    if vpr[l].kind != vpr[r].kind { return false; }
    let i1, o1 = vpt_opcode_or_iid(l);
    let i2, o2 = vpt_opcode_or_iid(r);
    if i1 != i2 || o1 != o2 { return false; }
    if vpx_cse_gep_src(l) != vpx_cse_gep_src(r) { return false; }
    if vp_is_single_scalar(vpr[l].def) != vp_is_single_scalar(vpr[r].def) { return false; }
    if vp_nops(l) != vp_nops(r) { return false; }
    for k in vp_nops(l) { if vp_op(l, k) != vp_op(r, k) { return false; } }
    let ot = vpr[l].f.ot;
    if vp_is_recipe_with_ir_flags(vpr[l].kind) && (ot == VOT_CMP || ot == VOT_FCMP) && vpr[l].f.pred != vpr[r].f.pred { return false; }
    if vpr[l].kind == VPR_SCALAR_IV_STEPS && vpr[l].ind_opcode != vpr[r].ind_opcode { return false; }
    if vpr[l].kind == VPR_WIDEN_PHI && vpr[l].parent != vpr[r].parent { return false; }
    let rl = vp_recipe_region(l);
    let rr = vp_recipe_region(r);
    if ((rl >= 0 && vp_is_replicator(rl)) || (rr >= 0 && vp_is_replicator(rr))) && vpr[l].parent != vpr[r].parent { return false; }
    return vp_scalar_type(vpr[l].def) == vp_scalar_type(vpr[r].def);
}
fn vpx_intersect_flags(a: i32, b: VPF) {
    let ot = vpr[a].f.ot;
    if ot == VOT_OVERFLOWING || ot == VOT_TRUNC { vpr[a].f.nuw = vpr[a].f.nuw && b.nuw; vpr[a].f.nsw = vpr[a].f.nsw && b.nsw; }
    else if ot == VOT_DISJOINT { vpr[a].f.disjoint = vpr[a].f.disjoint && b.disjoint; }
    else if ot == VOT_EXACT { vpr[a].f.exact = vpr[a].f.exact && b.exact; }
    else if ot == VOT_GEP { vpr[a].f.gep = vpr[a].f.gep & b.gep; }
    else if ot == VOT_FMF || ot == VOT_FCMP || ot == VOT_REDUCTION { vpr[a].f.fmf = vpr[a].f.fmf & b.fmf; }
    else if ot == VOT_NNEG { vpr[a].f.nneg = vpr[a].f.nneg && b.nneg; }
}
fn vpx_cse() {
    vp_dt_build();
    var seen: i32[>..<] = [];
    var rpo: i32[>..<] = [];
    vp_rpo(vph.entry, true, rpo);
    vp_only_basic(rpo);
    for bb in rpo {
        var r = vpb[bb].first;
        while r >= 0 {
            let nx = vpr[r].next;
            if vpr[r].def < 0 || !vpx_cse_can_handle(r) { r = nx; continue; }
            var found: i32 = -1;
            for c in seen { if !vpr[c].dead && vpx_cse_is_equal(c, r) { found = c; break; } }
            if found >= 0 {
                if !vp_dt_dominates(vpr[found].parent, bb) { r = nx; continue; }
                if vp_is_recipe_with_ir_flags(vpr[found].kind) { vpx_intersect_flags(found, vpr[r].f); }
                vp_rauw(vpr[r].def, vpr[found].def);
                r = nx;
                continue;
            }
            seen.push(r);
            r = nx;
        }
    }
}

// expandSCEVs: the remaining VPExpandSCEVRecipes become IR in the entry block; new entry instructions get
// VPIRInstructions
var vpx_exp_scev: i32[>..<];   // expandSCEVs' result: SCEV -> expanded value
var vpx_exp_val: i32[>..<];
fn vpx_expand_scevs(entry_irbb: i32) {
    vpx_exp_scev.clear();
    vpx_exp_val.clear();
    let entry = vph.entry;
    var rs: i32[>..<] = [];
    vp_block_recipes(entry, rs);
    var started = false;
    for r in rs {
        if vpr[r].kind != VPR_EXPAND_SCEV { continue; }
        if !started { sx_begin("induction", false); started = true; }
        let e = vpr[r].expr;
        let res = sx_expand_code_for_at(e, sc_ty(e), block_terminator(entry_irbb));
        vpx_exp_scev.push(e);
        vpx_exp_val.push(res);
        let ex = vp_live_in(res);
        vp_rauw(vpr[r].def, ex);
        if vph.trip_count == vpr[r].def { vph.trip_count = ex; }
        vp_erase_recipe(r);
    }
    if started { sx_end(); }
    var ei = vpb[entry].first;
    let t = block_terminator(entry_irbb);
    var i = block_first(entry_irbb);
    while i >= 0 && i != t {
        if ei >= 0 && vpr[ei].kind == VPR_IR_INSTRUCTION && vpr[ei].ir_inst == i { ei = vpr[ei].next; i = inst_next(i); continue; }
        let n = vp_new_ir_instruction(i);
        vp_insert_recipe(n, entry, ei);
        i = inst_next(i);
    }
}

// addMinimumIterationCheck (into the plan entry)
fn vpx_add_minimum_iteration_check(vf: i64, uf: i64, min_profitable: i64, rse: bool, tail_folded: bool, l: i32, dl: i32, pse: i32, bw: bool) {
    vpx_add_minimum_iteration_check_in(vf, uf, min_profitable, rse, tail_folded, l, dl, pse, bw, vph.entry);
}
fn vpx_add_minimum_iteration_check_in(vf: i64, uf: i64, min_profitable: i64, rse: bool, tail_folded: bool, l: i32, dl: i32, pse: i32, bw: bool, check: i32) {
    let pred: i64 = if rse { 37 } else { 36 };
    let tcv = vph.trip_count;
    let tc = vp_scev_for_value(tcv, pse, -1);
    let tc_ty = sc_ty(tc);
    // SE.getElementCount(TripCountTy, VF * UF, NUW): vscale * (VF * UF) with a scalable VF
    var vfxuf = sc_get_constant_ty(tc_ty, (vf * uf) as u64, false);
    if lv_sc { vfxuf = sc_mul2(vfxuf, sc_get_vscale(tc_ty), SF_NUW, 0); }
    var step = vfxuf;
    // max(MinProfitableTripCount, UF * VF): both constants, so the umax folds
    if uf * vf < min_profitable {
        if lv_sc { vp_unported("a minimum profitable trip count with a scalable VF"); }
        step = sc_get_constant_ty(tc_ty, min_profitable as u64, false);
    }
    vpb_set_at_end(check);
    var tc_check = vp_false();
    if !tail_folded {
        let tcg = sc_apply_loop_guards(tc, l);
        if sc_is_known_predicate(pred, tcg, step) {
            tc_check = vp_true();
        } else if !sc_is_known_predicate(pred_inverse_lv(pred), tcg, step) {
            vpsx_dl = dl;
            var min_tc = vpsx_try_to_expand(step);
            if min_tc < 0 { vp_unported("min.iters.check with an unexpandable step"); }
            vpb_set_at_end(check);
            tc_check = vp_val(vpb_icmp(pred, tcv, min_tc, dl, "min.iters.check"));
        }
    }
    vpb_set_at_end(check);
    let term = vpb_nary(VPI_BRANCH_ON_COND, [tc_check], vpf_none(), dl, "", -1);
    // MinItersBypassWeights
    if bw { let ws: u64[2] = [1, 127]; vp_md_set(term, md_kind_id("prof"), pd_create(ws, false)); }
}
fn pred_inverse_lv(p: i64) -> i64 {
    if p == 32 { return 33; } if p == 33 { return 32; }
    if p == 34 { return 37; } if p == 35 { return 36; } if p == 36 { return 35; } if p == 37 { return 34; }
    if p == 38 { return 41; } if p == 39 { return 40; } if p == 40 { return 39; } if p == 41 { return 38; }
    return p;
}
