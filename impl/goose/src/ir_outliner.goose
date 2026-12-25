// IROutliner: port of llvm/lib/Transforms/IPO/IROutliner.cpp (doOutline: pruneIncompatibleRegions,
// findSameConstants, splitCandidate / reattachCandidate, findAddInputsOutputs, collectGVNStoreSets, the cost model,
// isCompatibleWithAlreadyOutlinedCode, extractSection, deduplicateExtractedSections with createFunction,
// fillOverallFunction, replaceArgumentUses, replaceConstants, the output blocks and the switch, and the remarks).
//
// The similarity groups come from ir_similarity.goose (IRSimilarityAnalysis); the regions are extracted with
// code_extractor.goose. OutlinableGroup and OutlinableRegion are rows of parallel arrays; their DenseMaps keyed by
// integers are HMaps keyed by (row, key). The maps LLVM keys by Value * are only searched, or iterated where every
// entry is handled independently; the one pointer-ordered iteration that decides the output (the exits of a region,
// a SmallPtrSet) fails loudly when the order matters.
import std;
import ir;
import irutil;
import instinfo;
import calls;
import cfgutil;
import instident;
import flags;
import scev;
import dinfo;
import domtree;
import tti;
import tti_x86;
import mem2reg;
import code_extractor;
import inline_function;
import ipoutil;
import ipo_args;
import profdata;
import llvm_densemap;
import datalayout;
import ir_similarity;
import remarks;

fn iro_not_ported(what: const u8[:]) { fatal(str("IROutliner: ", what, " is not ported yet")); }

// the options (InstructionClassifier, CostModel, OutlineFromLinkODRs)
var iro_en_branches = true;
var iro_en_indirect = true;
var iro_cost_model = true;
var iro_from_linkonce_odr = false;

// IROutliner::InstructionAllowed::visit (IntrinsicInst is not a visitor there: intrinsics are calls)
fn iro_allowed(i: i32) -> bool {
    let o = iop(i);
    if o == OP_BR || o == OP_CONDBR || o == OP_PHI { return iro_en_branches; }
    if o == OP_ALLOCA || o == OP_VAARG || o == OP_LANDINGPAD || o == OP_CATCHPAD || o == OP_CLEANUPPAD { return false; }
    if o == OP_CALL {
        let f = called_function(i);
        let indirect = sim_is_indirect_call(i);
        if indirect && !iro_en_indirect { return false; }
        if f < 0 && !indirect { return false; }
        if call_has_fn_attr(i, AK_ReturnsTwice) { return false; }
        if call_has_fn_attr(i, AK_NoMerge) { return false; }
        let cc = insts[inst_of(i)].cc as i64;
        let tailcc = cc == 20 || cc == 18;
        if tailcc { return false; }
        if insts[inst_of(i)].pred == 2 { return false; }
        return true;
    }
    if o == OP_FREEZE { return false; }
    if o == OP_INVOKE || o == OP_CALLBR { return false; }
    if is_terminator_op(o) { return false; }
    return true;
}

// ---------------------------------------------------------------------------------------------
// OutlinableGroup (og_*) and OutlinableRegion (or_*)

var og_reg_off: i64[>..<];      // Regions: og_regs[off .. off + n]
var og_reg_n: i64[>..<];
var og_regs: i32[>..<];
var og_at_off: i64[>..<];       // ArgumentTypes: og_ats[off .. off + n] (appended while the group is built)
var og_at_n: i64[>..<];
var og_ats: i32[>..<];
var og_fn: i32[>..<];           // OutlinedFunction
var og_input_types_set: bool[>..<];
var og_num_agg_inputs: i64[>..<];
var og_phi_tracker: u32[>..<];  // PHINodeGVNTracker
var og_benefit: i64[>..<];
var og_cost: i64[>..<];
var og_swifterr: i64[>..<];     // SwiftErrorArgument, -1
var og_combo_off: i64[>..<];    // OutputGVNCombinations: the distinct GVNStores lists (og_combo_rows[...] = region)
var og_combo_n: i64[>..<];
var og_combo_rows: i32[>..<];
var og_canon2agg = hm_new();    // CanonicalNumberToAggArg: (group, canonical number) -> argument
var og_endbb_key: i32[>..<];    // EndBBs of the group being outlined: return value (-1 = void) -> block
var og_endbb_bb: i32[>..<];
var og_phiblk_key: i32[>..<];   // PHIBlocks of the group being outlined
var og_phiblk_bb: i32[>..<];
// PHINodeGVNToGVNs / GVNsToPHINodeGVN: the phi records of all groups
var ogp_group: i32[>..<];
var ogp_num: u32[>..<];
var ogp_bb: i64[>..<];
var ogp_agg: i64[>..<];
var ogp_off: i64[>..<];
var ogp_n: i64[>..<];
var ogp_gvns: i64[>..<];

var or_cand: i32[>..<];
var or_group: i32[>..<];
var or_new_front: i64[>..<];
var or_new_back: i64[>..<];
var or_num_ext_inputs: i64[>..<];
var or_output_block_num: i64[>..<];   // -1
var or_changed_arg_order: bool[>..<];
var or_ends_in_branch: bool[>..<];
var or_call: i32[>..<];
var or_ext_fn: i32[>..<];
var or_split: bool[>..<];
var or_ignore: bool[>..<];
var or_prev_bb: i32[>..<];
var or_start_bb: i32[>..<];
var or_end_bb: i32[>..<];
var or_follow_bb: i32[>..<];
var or_gs_off: i64[>..<];        // GVNStores: or_gs[off .. off + n]
var or_gs_n: i64[>..<];
var or_gs: i64[>..<];
var or_ext2agg = hm_new();      // ExtractedArgToAgg: (region, index) -> index
var or_agg2ext = hm_new();      // AggArgToExtracted
var or_agg2const = hm_new();    // AggArgToConstant: (region, index) -> constant
var or_remapped = hm_new();     // RemappedArguments: (region, value) -> argument

var iro_outlined = hm_new();    // Outlined: InstrList indices of outlined candidates
var iro_output_mappings = hm_new();   // OutputMappings: value -> value

fn iro_new_region(c: i32, g: i32) -> i32 {
    let r = or_cand.len as i32;
    or_cand.push(c); or_group.push(g); or_new_front.push(-1); or_new_back.push(-1);
    or_num_ext_inputs.push(0); or_output_block_num.push(-1); or_changed_arg_order.push(false);
    or_ends_in_branch.push(false); or_call.push(-1); or_ext_fn.push(-1); or_split.push(false); or_ignore.push(false);
    or_prev_bb.push(-1); or_start_bb.push(cd_start_bb(c)); or_end_bb.push(cd_end_bb(c)); or_follow_bb.push(-1);
    or_gs_off.push(0); or_gs_n.push(0);
    return r;
}

fn hmk(a: i32, b: i64) -> u64 { hk2(a, b as i32) }

// the records of a candidate: Candidate->begin() .. back()
fn iro_cand_records(c: i32, out_ps: i64[>..<]&) {
    out_ps.clear();
    var p = cd_first[c];
    loop {
        out_ps.push(p);
        if p == cd_last[c] { break; }
        p = sd_next[p];
        if p < 0 { fatal("internal: IROutliner: candidate runs off the instruction data list"); }
    }
}
// Candidate->end(): the record after back()
fn iro_cand_end(c: i32) -> i64 { sd_next[cd_last[c]] }
fn iro_rec_inst(p: i64) -> i32 { if p < 0 { -1 } else { sd_inst[p] } }

// getBasicBlocks(BBSet, BBList) over the candidate's records as they are now
fn iro_cand_blocks(c: i32, out_bbs: i32[>..<]&) {
    out_bbs.clear();
    var ps: i64[>..<] = [];
    iro_cand_records(c, ps);
    for p in ps {
        let bb = inst_parent(sd_inst[p]);
        var seen = false;
        for x in out_bbs { if x == bb { seen = true; break; } }
        if !seen { out_bbs.push(bb); }
    }
}
fn iro_has(xs: const i32[:], x: i32) -> bool { for y in xs { if y == x { return true; } } return false; }

// ---------------------------------------------------------------------------------------------
// Regions: splitting and reattaching

// replaceTargetsFromPHINode
fn iro_replace_targets_from_phi(pbb: i32, find: i32, repl: i32, included: const i32[:]) {
    var pn = block_first(pbb);
    while pn >= 0 && iop(pn) == OP_PHI {
        for k in nops(pn) {
            let inc = phi_block(pn, k);
            if iro_has(included, inc) {
                let t = block_terminator(inc);
                for s in term_nsucc(t) { if term_succ(t, s) == find { term_set_succ(t, s, repl); } }
            }
        }
        pn = inst_next(pn);
    }
}

// BasicBlock::getFirstInsertionPt: the first instruction that is not a PHI or an EH pad
fn iro_first_insertion_pt(bb: i32) -> i32 {
    var i = first_non_phi(bb);
    if i >= 0 && inst_is_eh_pad(i) { i = inst_next(i); }
    return i;
}

// OutlinableRegion::splitCandidate
fn iro_split_candidate(r: i32) {
    let c = or_cand[r];
    let back = cd_back_inst(c);
    var end_inst: i32 = -1;
    let fv = inst_func(back);
    if !is_terminator(back) || inst_parent(back) != globs[glob_of(fv)].last_block {
        end_inst = iro_rec_inst(iro_cand_end(c));
        if end_inst < 0 { fatal("internal: IROutliner: expected an end instruction"); }
    }
    if !is_terminator(back) && end_inst != inst_next(back) { return; }
    let start_inst = cd_front_inst(c);
    var start_bb = inst_parent(start_inst);
    let prev_bb = start_bb;
    or_start_bb[r] = start_bb;
    or_prev_bb[r] = prev_bb;
    var bbset: i32[>..<] = [];
    iro_cand_blocks(c, bbset);
    var it = start_inst;
    var end_bb = inst_parent(back);
    or_end_bb[r] = end_bb;
    var phi_pred_block: i32 = -1;
    let end_term_differs = block_terminator(end_bb) != back;
    while it >= 0 && iop(it) == OP_PHI {
        var outside = 0;
        for k in nops(it) {
            let ib = phi_block(it, k);
            if !iro_has(bbset, ib) { phi_pred_block = ib; outside++; continue; }
            if ib == end_bb && end_term_differs { phi_pred_block = ib; outside++; }
        }
        if outside > 1 { return; }
        it = inst_next(it);
    }
    if iop(start_inst) == OP_PHI && start_inst != block_first(start_bb) { return; }
    if iop(back) == OP_PHI {
        let ip = iro_first_insertion_pt(end_bb);
        let before = if ip < 0 { block_last(end_bb) } else { inst_prev(ip) };
        if back != before { return; }
    }
    var orig_name: u8[>..] = [];
    orig_name.append(val_name(prev_bb));
    var nm: u8[>..] = [];
    nm.append(orig_name);
    nm.append("_to_outline");
    start_bb = split_block(prev_bb, start_inst, nm);
    or_prev_bb[r] = prev_bb;
    or_start_bb[r] = start_bb;
    block_replace_successors_phi_uses_with(prev_bb, prev_bb, start_bb);
    if phi_pred_block >= 0 { block_replace_successors_phi_uses_with(prev_bb, phi_pred_block, prev_bb); }
    or_split[r] = true;
    if !is_terminator(back) {
        end_bb = inst_parent(end_inst);
        var nm2: u8[>..] = [];
        nm2.append(orig_name);
        nm2.append("_after_outline");
        let follow = split_block(end_bb, end_inst, nm2);
        or_follow_bb[r] = follow;
        block_replace_successors_phi_uses_with(end_bb, end_bb, follow);
        block_replace_successors_phi_uses_with(follow, prev_bb, follow);
    } else {
        end_bb = inst_parent(back);
        or_ends_in_branch[r] = true;
        or_follow_bb[r] = -1;
    }
    or_end_bb[r] = end_bb;
    iro_cand_blocks(c, bbset);
    iro_replace_targets_from_phi(start_bb, prev_bb, start_bb, bbset);
    if or_follow_bb[r] >= 0 { iro_replace_targets_from_phi(or_follow_bb[r], end_bb, or_follow_bb[r], bbset); }
}

// moveBBContents: TargetBB.splice(TargetBB.end(), &SourceBB)
fn iro_move_bb_contents(src: i32, dst: i32) {
    if block_first(src) < 0 && !block_has_trailing(src) { return; }
    block_splice(dst, -1, false, src, block_first(src), true, -1, false);
}

// BasicBlock::getUniqueSuccessor
fn iro_unique_successor(bb: i32) -> i32 {
    let t = block_terminator(bb);
    if t < 0 || term_nsucc(t) == 0 { return -1; }
    let s0 = term_succ(t, 0);
    for k in 1..term_nsucc(t) { if term_succ(t, k) != s0 { return -1; } }
    return s0;
}

// OutlinableRegion::reattachCandidate
fn iro_reattach_candidate(r: i32) {
    let c = or_cand[r];
    let prev_bb = or_prev_bb[r];
    let start_bb = or_start_bb[r];
    let end_bb = or_end_bb[r];
    let follow = or_follow_bb[r];
    let start_inst = cd_front_inst(c);
    if iop(start_inst) == OP_PHI && pred_count(prev_bb) != 0 {
        let before_prev = single_pred(prev_bb);
        block_replace_successors_phi_uses_with(prev_bb, prev_bb, before_prev);
    }
    inst_erase_from_parent(block_terminator(prev_bb));
    if or_ext_fn[r] < 0 {
        var bbset: i32[>..<] = [];
        iro_cand_blocks(c, bbset);
        iro_replace_targets_from_phi(start_bb, start_bb, prev_bb, bbset);
        if !or_ends_in_branch[r] { iro_replace_targets_from_phi(follow, follow, end_bb, bbset); }
    }
    iro_move_bb_contents(start_bb, prev_bb);
    var placement = prev_bb;
    if start_bb != end_bb { placement = end_bb; }
    if !or_ends_in_branch[r] && iro_unique_successor(placement) >= 0 {
        inst_erase_from_parent(block_terminator(placement));
        iro_move_bb_contents(follow, placement);
        block_replace_successors_phi_uses_with(placement, follow, placement);
        block_erase(follow);
    }
    block_replace_successors_phi_uses_with(prev_bb, start_bb, prev_bb);
    block_erase(start_bb);
    or_start_bb[r] = prev_bb;
    or_end_bb[r] = -1;
    or_prev_bb[r] = -1;
    or_follow_bb[r] = -1;
    or_split[r] = false;
}

// ---------------------------------------------------------------------------------------------
// Constants

// collectRegionsConstants over findSameConstants's GVNToConstant (gvn2c) and NotSame
fn iro_collect_regions_constants(r: i32, gvn2c: HMap&, not_same: HMap&) {
    let c = or_cand[r];
    var ps: i64[>..<] = [];
    iro_cand_records(c, ps);
    for p in ps {
        for k in sd_op_n[p] {
            let v = sd_opv(p, k);
            let gvn = cd_gvn(c, v);
            if gvn < 0 { fatal("internal: IROutliner: expected a GVN for operand"); }
            if hm_has(not_same, gvn as u64) { continue; }
            if is_constant(v) {
                // constantMatches
                let j = hm_find(gvn2c, gvn as u64);
                if j < 0 { hm_put(gvn2c, gvn as u64, v as i64); continue; }
                if gvn2c.slots[j].val == v as i64 { continue; }
            }
            hm_put(not_same, gvn as u64, 1);
        }
    }
}

// ---------------------------------------------------------------------------------------------
// Inputs and outputs

var iro_inputs: i32[>..<];      // ArgInputs of findAddInputsOutputs
var iro_outputs: i32[>..<];     // Outputs

// getCodeExtractorArguments: InputGVNs, ArgInputs (iro_inputs), Outputs (iro_outputs)
fn iro_code_extractor_arguments(r: i32, input_gvns: i64[>..<]&, not_same: HMap&) {
    let c = or_cand[r];
    var overall: i32[>..<] = [];
    var dummy: i32[>..<] = [];
    var premapped: i32[>..<] = [];
    iro_inputs.clear();
    iro_outputs.clear();
    ce_sink.clear();
    ce_hoist.clear();
    ce_find_inputs_outputs(overall, dummy);
    let orig = block_func(or_start_bb[r]);
    ceac_init(orig);
    if !ce_is_eligible() { or_ignore[r] = true; return; }
    ce_find_allocas();
    ce_find_inputs_outputs(premapped, iro_outputs);
    if overall.len != premapped.len { or_ignore[r] = true; return; }
    // findConstants
    let seen = ldm_new();
    var ps: i64[>..<] = [];
    iro_cand_records(c, ps);
    for p in ps {
        for k in sd_op_n[p] {
            let v = sd_opv(p, k);
            let gvn = cd_gvn(c, v);
            if is_constant(v) && hm_has(not_same, gvn as u64) {
                let ins, at = ldm_insert(seen, gvn as u32, 0);
                if ins { input_gvns.push(gvn); }
            }
        }
    }
    ldm_destroy(seen);
    // mapInputsToGVNs
    for v0 in overall {
        let v = hm_get(iro_output_mappings, v0 as u64, v0 as i64) as i32;
        let gvn = cd_gvn(c, v);
        if gvn < 0 { iro_not_ported("an input without a value number"); }
        input_gvns.push(gvn);
    }
    // remapExtractedInputs
    for v0 in premapped {
        let v = hm_get(iro_output_mappings, v0 as u64, v0 as i64) as i32;
        if !iro_has(iro_inputs, v) { iro_inputs.push(v); }
    }
    // stable_sort(InputGVNs)
    var k: i64 = 1;
    while k < input_gvns.len {
        let x = input_gvns[k];
        var j = k - 1;
        while j >= 0 && input_gvns[j] > x { input_gvns[j + 1] = input_gvns[j]; j--; }
        input_gvns[j + 1] = x;
        k++;
    }
}

fn og_argty(g: i32, k: i64) -> i32 { og_ats[og_at_off[g] + k] }
fn og_push_argty(g: i32, t: i32) {
    if og_at_off[g] + og_at_n[g] != og_ats.len { fatal("internal: IROutliner: argument types of two groups interleave"); }
    og_ats.push(t);
    og_at_n[g] += 1;
}

// findExtractedInputToOverallInputMapping
fn iro_input_to_overall_mapping(r: i32, input_gvns: const i64[:]) {
    let c = or_cand[r];
    let g = or_group[r];
    var type_index: i64 = 0;
    var orig_index: i64 = 0;
    for input_val in input_gvns {
        let canon = cd_canon(c, input_val);
        if canon < 0 { fatal("internal: IROutliner: canonical number not found"); }
        let input = cd_from_gvn(c, input_val);
        if input < 0 { fatal("internal: IROutliner: global value number not found"); }
        let agg = hm_get(og_canon2agg, hmk(g, canon), -1);
        if !og_input_types_set[g] {
            og_push_argty(g, vals[input].ty);
            if ce_is_swift_error(input) { og_swifterr[g] = type_index; }
        }
        if is_constant(input) {
            if agg >= 0 {
                if !hm_has(or_agg2const, hmk(r, agg)) { hm_put(or_agg2const, hmk(r, agg), input as i64); }
            } else {
                hm_put(og_canon2agg, hmk(g, canon), type_index);
                if !hm_has(or_agg2const, hmk(r, type_index)) { hm_put(or_agg2const, hmk(r, type_index), input as i64); }
            }
            type_index++;
            continue;
        }
        if !iro_has(iro_inputs, input) { fatal("internal: IROutliner: input cannot be found"); }
        if agg >= 0 {
            if orig_index != agg { or_changed_arg_order[r] = true; }
            if !hm_has(or_ext2agg, hmk(r, orig_index)) { hm_put(or_ext2agg, hmk(r, orig_index), agg); }
            if !hm_has(or_agg2ext, hmk(r, agg)) { hm_put(or_agg2ext, hmk(r, agg), orig_index); }
        } else {
            hm_put(og_canon2agg, hmk(g, canon), type_index);
            if !hm_has(or_ext2agg, hmk(r, orig_index)) { hm_put(or_ext2agg, hmk(r, orig_index), type_index); }
            if !hm_has(or_agg2ext, hmk(r, type_index)) { hm_put(or_agg2ext, hmk(r, type_index), orig_index); }
        }
        orig_index++;
        type_index++;
    }
    if !og_input_types_set[g] {
        og_num_agg_inputs[g] = type_index;
        og_input_types_set[g] = true;
    }
    or_num_ext_inputs[r] = orig_index;
}

// outputHasNonPHI
fn iro_output_has_non_phi(v: i32, phi_loc: i64, pn: i32, exits: const i32[:], region: const i32[:]) -> bool {
    for idx in nops(pn) {
        if idx != phi_loc && v == op(pn, idx) && !iro_has(region, phi_block(pn, idx)) { return true; }
    }
    var u = vals[v].first_use;
    while u >= 0 {
        let us = uses[u].user;
        u = uses[u].next;
        if !is_inst(us) { continue; }
        let parent = inst_parent(us);
        if iro_has(region, parent) { continue; }
        if iop(us) != OP_PHI { return true; }
        if !iro_has(exits, parent) { return true; }
    }
    return false;
}

// analyzeExitPHIsForOutputUses; returns whether the exit added a PHI to the outputs
fn iro_analyze_exit_phis(exit: i32, exits: const i32[:], region: const i32[:], outputs: i32[>..<]&,
                         replaced: HMap&, non_phi: HMap&) -> bool {
    var added = false;
    var pn = block_first(exit);
    while pn >= 0 && iop(pn) == OP_PHI {
        var incoming: i64[>..<] = [];
        for k in nops(pn) { if iro_has(region, phi_block(pn, k)) { incoming.push(k); } }
        if incoming.len == 0 { pn = inst_next(pn); continue; }
        if incoming.len == 1 {
            let v = op(pn, incoming[0]);
            hm_put(non_phi, v as u64, 1);
            hm_del(replaced, v as u64);
            pn = inst_next(pn);
            continue;
        }
        if !iro_has(outputs, pn) { outputs.push(pn); }
        added = true;
        for idx in incoming {
            let v = op(pn, idx);
            if !is_constant(v) && iro_output_has_non_phi(v, idx, pn, exits, region) {
                hm_put(non_phi, v as u64, 1);
                hm_del(replaced, v as u64);
                continue;
            }
            if !hm_has(non_phi, v as u64) { hm_put(replaced, v as u64, 1); }
        }
        pn = inst_next(pn);
    }
    return added;
}

// getGVNForPHINode: (found, number)
fn iro_gvn_for_phi(r: i32, pn: i32, blocks: const i32[:], agg_arg: i64) -> bool, i64 {
    let g = or_group[r];
    let c = or_cand[r];
    let phibb = inst_parent(pn);
    var gvns: i64[>..<] = [];
    for idx in nops(pn) {
        let incoming = op(pn, idx);
        let ib = phi_block(pn, idx);
        if !iro_has(blocks, ib) { continue; }
        let gvn = cd_gvn(c, incoming);
        if gvn < 0 { or_ignore[r] = true; return false, 0; }
        gvns.push(cd_canon(c, gvn));
        var bg = cd_gvn(c, ib);
        if bg < 0 {
            if cd_start_bb(c) != ib && or_start_bb[r] != ib { fatal("internal: IROutliner: unknown basic block used in exit path PHINode"); }
            var prev_block: i32 = -1;
            each_pred(ib) { p => if prev_block < 0 && !iro_has(blocks, p) { prev_block = p; } };
            if prev_block < 0 { fatal("internal: IROutliner: expected a predecessor not in the region"); }
            bg = cd_gvn(c, prev_block);
        }
        gvns.push(cd_canon(c, bg));
    }
    let bbg = cd_gvn(c, phibb);
    if bbg < 0 { fatal("internal: IROutliner: could not find GVN for the incoming block"); }
    let bbc = cd_canon(c, bbg);
    // GVNsToPHINodeGVN (by the hash of the PHINodeData)
    for e in ogp_group.len {
        if ogp_group[e] != g || ogp_bb[e] != bbc || ogp_agg[e] != agg_arg || ogp_n[e] != gvns.len { continue; }
        var same = true;
        for k in gvns.len { if ogp_gvns[ogp_off[e] + k] != gvns[k] { same = false; break; } }
        if same { return true, ogp_num[e] as i64; }
    }
    ogp_group.push(g);
    ogp_num.push(og_phi_tracker[g]);
    ogp_bb.push(bbc);
    ogp_agg.push(agg_arg);
    ogp_off.push(ogp_gvns.len);
    ogp_n.push(gvns.len);
    for x in gvns { ogp_gvns.push(x); }
    let num = og_phi_tracker[g];
    og_phi_tracker[g] = num - 1;
    return true, num as i64;
}

// findExtractedOutputToOverallOutputMapping
fn iro_output_to_overall_mapping(r: i32) {
    let g = or_group[r];
    let c = or_cand[r];
    var be: i32[>..<] = [];
    iro_cand_blocks(c, be);
    var exits: i32[>..<] = [];
    for b in be {
        let t = block_terminator(b);
        if t < 0 { continue; }
        for k in term_nsucc(t) {
            let s = term_succ(t, k);
            if !iro_has(be, s) && !iro_has(exits, s) { exits.push(s); }
        }
    }
    var replaced = hm_new();
    var non_phi = hm_new();
    var adders = 0;
    for ex in exits { if iro_analyze_exit_phis(ex, exits, be, iro_outputs, replaced, non_phi) { adders++; } }
    // the exits are a SmallPtrSet<BasicBlock *, 1>: with two or more, LLVM visits them in address order
    if exits.len > 1 && adders > 1 { iro_not_ported("output PHI nodes in several exit blocks (their order depends on block addresses)"); }
    var orig_index = or_num_ext_inputs[r];
    var type_index = og_num_agg_inputs[g];
    let used = ldm_new();
    or_gs_off[r] = or_gs.len;
    or_gs_n[r] = 0;
    for output in iro_outputs {
        if hm_has(replaced, output as u64) { continue; }
        let argsize = og_at_n[g];
        var agg_idx: i64 = 0;
        var found = false;
        var j = type_index;
        while j < argsize {
            if types[og_argty(g, j)].kind != TK_PTR { j++; continue; }
            let ins, at = ldm_insert(used, j as u32, 0);
            if !ins { j++; continue; }
            found = true;
            if !hm_has(or_ext2agg, hmk(r, orig_index)) { hm_put(or_ext2agg, hmk(r, orig_index), j); }
            if !hm_has(or_agg2ext, hmk(r, j)) { hm_put(or_agg2ext, hmk(r, j), orig_index); }
            agg_idx = j;
            break;
        }
        if !found {
            og_push_argty(g, ty_ptr(dl_alloca_addr_space as i64));
            let idx = og_at_n[g] - 1;
            ldm_insert(used, idx as u32, 0);
            if !hm_has(or_ext2agg, hmk(r, orig_index)) { hm_put(or_ext2agg, hmk(r, orig_index), idx); }
            if !hm_has(or_agg2ext, hmk(r, idx)) { hm_put(or_agg2ext, hmk(r, idx), orig_index); }
            agg_idx = idx;
        }
        var gvn: i64 = 0;
        if is_inst(output) && iop(output) == OP_PHI && !iro_has(be, inst_parent(output)) {
            let ok, n = iro_gvn_for_phi(r, output, be, agg_idx);
            if !ok { ldm_destroy(used); return; }
            gvn = n;
        } else {
            gvn = cd_canon(c, cd_gvn(c, output));
        }
        or_gs.push(gvn);
        or_gs_n[r] += 1;
        orig_index++;
        type_index++;
    }
    ldm_destroy(used);
    // stable_sort(GVNStores) (unsigned)
    let off = or_gs_off[r];
    var k: i64 = 1;
    while k < or_gs_n[r] {
        let x = or_gs[off + k];
        var j = k - 1;
        while j >= 0 && (or_gs[off + j] as u64) > (x as u64) { or_gs[off + j + 1] = or_gs[off + j]; j--; }
        or_gs[off + j + 1] = x;
        k++;
    }
}

// findAddInputsOutputs
fn iro_find_add_inputs_outputs(r: i32, not_same: HMap&) {
    var input_gvns: i64[>..<] = [];
    iro_code_extractor_arguments(r, input_gvns, not_same);
    if or_ignore[r] { return; }
    iro_input_to_overall_mapping(r, input_gvns);
    iro_output_to_overall_mapping(r);
}

fn iro_gs_equal(a: i32, b: i32) -> bool {
    if or_gs_n[a] != or_gs_n[b] { return false; }
    for k in or_gs_n[a] { if or_gs[or_gs_off[a] + k] != or_gs[or_gs_off[b] + k] { return false; } }
    return true;
}
// collectGVNStoreSets
fn iro_collect_gvn_store_sets(g: i32) {
    og_combo_off[g] = og_combo_rows.len;
    og_combo_n[g] = 0;
    for q in og_reg_n[g] {
        let r = og_regs[og_reg_off[g] + q];
        var dup = false;
        for k in og_combo_n[g] { if iro_gs_equal(og_combo_rows[og_combo_off[g] + k], r) { dup = true; break; } }
        if !dup { og_combo_rows.push(r); og_combo_n[g] += 1; }
    }
    if og_combo_n[g] > 1 { og_push_argty(g, ty_int(32)); }
}

// ---------------------------------------------------------------------------------------------
// The cost model

// OutlinableRegion::getBenefit
fn iro_region_benefit(r: i32) -> i64 {
    // getTTI(*Region->StartBB->getParent())
    let fv = block_func(or_start_bb[r]);
    tti_init_function(fv, globs[glob_of(fv)].module);
    var ps: i64[>..<] = [];
    iro_cand_records(or_cand[r], ps);
    var b: i64 = 0;
    for p in ps {
        let i = sd_inst[p];
        let o = iop(i);
        if o == OP_FDIV || o == OP_FREM || o == OP_SDIV || o == OP_SREM || o == OP_UDIV || o == OP_UREM { b += 1; continue; }
        b += tti_instruction_cost(i, TCK_CODE_SIZE);
    }
    return b;
}

// findOutputValueInRegion
fn iro_output_value_in_region(r: i32, canon0: i64) -> i32 {
    let g = or_group[r];
    var canon = canon0;
    if (canon as u32) > og_phi_tracker[g] {
        var found = false;
        for e in ogp_group.len {
            if ogp_group[e] == g && ogp_num[e] == canon as u32 {
                if ogp_n[e] == 0 { fatal("internal: IROutliner: PHINode does not have any values"); }
                canon = ogp_gvns[ogp_off[e]];
                found = true;
                break;
            }
        }
        if !found { fatal("internal: IROutliner: could not find GVN set for PHINode number"); }
    }
    let c = or_cand[r];
    let n = cd_from_canon(c, canon);
    return cd_from_gvn(c, n);
}

fn iro_load_cost(t: i32) -> i64 { tti_memory_op_cost(OP_LOAD, t, 1, 0, TCK_CODE_SIZE) }

// findCostBenefit
fn iro_find_cost_benefit(g: i32) {
    var region_benefit: i64 = 0;
    for q in og_reg_n[g] { region_benefit += iro_region_benefit(og_regs[og_reg_off[g] + q]); }
    og_benefit[g] += region_benefit;
    // findCostOutputReloads
    var reload: i64 = 0;
    for q in og_reg_n[g] {
        let r = og_regs[og_reg_off[g] + q];
        let fv = block_func(or_start_bb[r]);
        tti_init_function(fv, globs[glob_of(fv)].module);
        for k in or_gs_n[r] {
            let v = iro_output_value_in_region(r, or_gs[or_gs_off[r] + k]);
            reload += iro_load_cost(vals[v].ty);
        }
    }
    og_cost[g] += reload;
    let nregions = og_reg_n[g];
    og_cost[g] += region_benefit / nregions;
    let nargs = og_at_n[g];
    og_cost[g] += nargs * 1;
    og_cost[g] += 2 * nargs * 1 * nregions;
    og_cost[g] += iro_cost_for_output_blocks(g);
}

// findCostForOutputBlocks
fn iro_cost_for_output_blocks(g: i32) -> i64 {
    var cost: i64 = 0;
    let first = og_regs[og_reg_off[g]];
    let c = or_cand[first];
    // getTTI(*CurrentGroup.Regions[0]->Candidate->getFunction())
    let fv = cd_function(c);
    tti_init_function(fv, globs[glob_of(fv)].module);
    var cblocks: i32[>..<] = [];
    iro_cand_blocks(c, cblocks);
    var found: i32[>..<] = [];
    var ps: i64[>..<] = [];
    iro_cand_records(c, ps);
    for p in ps {
        let i = sd_inst[p];
        if iop(i) != OP_BR && iop(i) != OP_CONDBR { continue; }
        for k in sd_op_n[p] {
            let v = sd_opv(p, k);
            // (static_cast<BasicBlock *> of every operand: a conditional branch's condition counts too)
            if !iro_has(cblocks, v) && !iro_has(found, v) { found.push(v); }
        }
    }
    let nbranches = found.len;
    for k in og_combo_n[g] {
        let r = og_combo_rows[og_combo_off[g] + k];
        for j in or_gs_n[r] {
            let v = iro_output_value_in_region(first, or_gs[or_gs_off[r] + j]);
            cost += iro_load_cost(vals[v].ty) * nbranches;
        }
        cost += tti_cf_cost(OP_BR, TCK_CODE_SIZE) * nbranches;
    }
    if og_combo_n[g] > 1 {
        let cmp = tti_cmpsel_cost(OP_ICMP, ty_int(32), ty_int(32), 42, TCK_CODE_SIZE);
        let br = tti_cf_cost(OP_CONDBR, TCK_CODE_SIZE);
        cost += cmp * br * og_combo_n[g] * nbranches;
    }
    return cost;
}

// ---------------------------------------------------------------------------------------------
// pruneIncompatibleRegions and isCompatibleWithAlreadyOutlinedCode

// nextIRInstructionDataMatchesNextInst
fn iro_next_matches(p: i64) -> bool {
    let nx = sd_next[p];
    let next_idl = iro_rec_inst(nx);
    let i = sd_inst[p];
    var next_mod: i32 = -1;
    if !is_terminator(i) { next_mod = inst_next(i); }
    else if next_idl >= 0 { next_mod = block_first(inst_parent(next_idl)); }
    if next_idl >= 0 && next_idl != next_mod { return false; }
    return true;
}
fn iro_bad_inst(c: i32) -> bool {
    var ps: i64[>..<] = [];
    iro_cand_records(c, ps);
    for p in ps {
        if !iro_next_matches(p) { return true; }
        if !iro_allowed(sd_inst[p]) { return true; }
    }
    return false;
}
fn iro_any_outlined(c: i32) -> bool {
    for idx in cd_start[c]..cd_end(c) + 1 { if hm_has(iro_outlined, idx as u64) { return true; } }
    return false;
}

// pruneIncompatibleRegions (the group's candidates are sorted by start index, in place)
fn iro_prune_incompatible(sg: i64, g: i32) {
    let off = sg_off[sg];
    let n = sg_n[sg];
    var k: i64 = 1;
    while k < n {
        let x = sg_cands[off + k];
        var j = k - 1;
        while j >= 0 && cd_start[sg_cands[off + j]] > cd_start[x] { sg_cands[off + j + 1] = sg_cands[off + j]; j--; }
        sg_cands[off + j + 1] = x;
        k++;
    }
    og_reg_off[g] = og_regs.len;
    og_reg_n[g] = 0;
    let first = sg_cands[off];
    if cd_len[first] == 2 {
        let fi = cd_front_inst(first);
        let bi = cd_back_inst(first);
        if iop(fi) == OP_CALL && (iop(bi) == OP_BR || iop(bi) == OP_CONDBR) { return; }
    }
    var cur_end: i64 = 0;
    for q in n {
        let c = sg_cands[off + q];
        let start = cd_start[c];
        let fv = cd_function(c);
        if iro_any_outlined(c) { continue; }
        var ps: i64[>..<] = [];
        iro_cand_records(c, ps);
        var addr_taken = false;
        for p in ps { if ce_has_address_taken(inst_parent(sd_inst[p])) { addr_taken = true; break; } }
        if addr_taken { continue; }
        if func_has_fn_attr(fv, AK_OptimizeNone) { continue; }
        if func_has_fn_attr(fv, AK_NoOutline) { continue; }
        if globs[glob_of(fv)].linkage as i64 == LK_LINKONCE_ODR && !iro_from_linkonce_odr { continue; }
        if cur_end != 0 && start <= cur_end { continue; }
        if iro_bad_inst(c) { continue; }
        if cd_amb[c] { iro_not_ported("a region whose canonical numbering depends on value or candidate addresses"); }
        og_regs.push(iro_new_region(c, g));
        og_reg_n[g] += 1;
        cur_end = cd_end(c);
    }
}

// isCompatibleWithAlreadyOutlinedCode
fn iro_compatible_with_outlined(r: i32) -> bool {
    let c = or_cand[r];
    if iro_any_outlined(c) { return false; }
    let back = cd_back_inst(c);
    if !is_terminator(back) {
        let new_end = inst_next(back);
        if new_end < 0 { fatal("internal: IROutliner: next instruction is a nullptr"); }
        if iro_rec_inst(iro_cand_end(c)) != new_end {
            let p = sim_new_data(new_end, iro_allowed(new_end));
            idl_insert_before(iro_cand_end(c), p);
        }
    }
    return !iro_bad_inst(c);
}

// ---------------------------------------------------------------------------------------------
// extractSection

// updateOutputMapping
fn iro_update_output_mapping(r: i32, outputs: const i32[:], li: i32) {
    let operand = op(li, 0);
    let call = or_call[r];
    var out_idx: i64 = -1;
    for a in or_num_ext_inputs[r]..cb_nargs(call) {
        if operand == cb_arg(call, a) { out_idx = a - or_num_ext_inputs[r]; break; }
    }
    if out_idx < 0 { return; }
    let o = outputs[out_idx];
    if hm_has(iro_output_mappings, li as u64) { return; }
    let j = hm_find(iro_output_mappings, o as u64);
    if j < 0 { hm_put(iro_output_mappings, li as u64, o as i64); }
    else { hm_put(iro_output_mappings, li as u64, iro_output_mappings.slots[j].val); }
}

fn iro_extract_section(r: i32) -> bool {
    let initial_start = or_start_bb[r];
    let orig = block_func(initial_start);
    ceac_init(orig);
    var ins: i32[>..<] = [];
    var outs: i32[>..<] = [];
    let nf = ce_extract_code_region(ins, outs);
    or_ext_fn[r] = nf;
    if nf < 0 {
        iro_reattach_candidate(r);
        return false;
    }
    // ExtractedFunction->user_back(): the call
    let u = first_use(nf);
    if u < 0 { fatal("internal: IROutliner: the extracted function has no call"); }
    let rewritten = inst_parent(uses[u].user);
    var prev = single_pred(rewritten);
    if prev < 0 { fatal("internal: IROutliner: PrevBB is nullptr"); }
    if prev == initial_start {
        let new_prev = single_pred(initial_start);
        inst_erase_from_parent(block_terminator(new_prev));
        iro_move_bb_contents(initial_start, new_prev);
        prev = new_prev;
        block_erase(initial_start);
    }
    or_prev_bb[r] = prev;
    or_start_bb[r] = rewritten;
    or_end_bb[r] = rewritten;
    let c = or_cand[r];
    let begin_rw = block_first(rewritten);
    let nfront = sim_new_data(begin_rw, iro_allowed(begin_rw));
    let nback = sim_new_data(begin_rw, iro_allowed(begin_rw));
    or_new_front[r] = nfront;
    or_new_back[r] = nback;
    idl_insert_before(cd_first[c], nfront);
    idl_insert_before(iro_cand_end(c), nback);
    // erase(begin(), std::prev(end())): end() is now NewBack, so the back record stays
    idl_erase_range(cd_first[c], cd_last[c]);
    var i = block_first(rewritten);
    while i >= 0 {
        if iop(i) == OP_CALL {
            if called_function(i) == nf { or_call[r] = i; }
        } else if iop(i) == OP_LOAD {
            iro_update_output_mapping(r, outs, i);
        }
        i = inst_next(i);
    }
    iro_reattach_candidate(r);
    return true;
}

// ---------------------------------------------------------------------------------------------
// The overall function

// createFunction
fn iro_create_function(m: i32, g: i32, suffix: i64) {
    var ret: i32 = T_VOID;
    for q in og_reg_n[g] {
        let r = og_regs[og_reg_off[g] + q];
        let et = ty_fn_ret(globs[glob_of(or_ext_fn[r])].vty);
        if (ret == T_VOID && et != T_VOID) || (ret == ty_int(1) && et == ty_int(16)) { ret = et; }
    }
    let at = ints.len as i32;
    ints.push(ret);
    for k in og_at_n[g] { ints.push(og_argty(g, k)); }
    let fty = ty_func_run(at, og_at_n[g] + 1, false);
    let nf = ig_new_function(m, fty, LK_INTERNAL, dl_prog_as);
    module_append_global(nf);
    set_name(nf, str("outlined_ir_func_", suffix));
    globs[glob_of(nf)].is_decl = 0;
    og_fn[g] = nf;
    if og_swifterr[g] >= 0 {
        let gg = glob_of(nf);
        let a = og_swifterr[g];
        globs[gg].attrs = alist_set_param(globs[gg].attrs, a, aset_put(alist_param(globs[gg].attrs, a), attr_enum(AK_SwiftError)));
    }
    ce_add_fn_attr(nf, AK_OptimizeForSize);
    ce_add_fn_attr(nf, AK_MinSize);
    // getSubprogramOrNull: the first region whose caller has a subprogram
    var sp: i32 = -1;
    for q in og_reg_n[g] {
        let r = og_regs[og_reg_off[g] + q];
        let s = dinfo_func_subprogram(inst_func(or_call[r]));
        if s >= 0 { sp = s; break; }
    }
    if sp < 0 { return; }
    let unit = di_slot(sp, "unit");
    let file = di_slot(sp, "file");
    // DIBuilder::createFunction(Unit, Name, Mangled name, Unit, 0, void(), 0, FlagArtificial,
    // SPFlagDefinition | SPFlagOptimized)
    let empty = md_get(MK_TUPLE, -1, [], false);
    var stops: i32[>..<] = [];
    for k in dik_count[DIK_SUBROUTINETYPE] as i64 { stops.push(-1); }
    stops[di_field_index(DIK_SUBROUTINETYPE, "types")] = empty;
    let spty = md_get(MK_DI, DIK_SUBROUTINETYPE as i32, stops, false);
    var spops: i32[>..<] = [];
    for k in dik_count[DIK_SUBPROGRAM] as i64 { spops.push(-1); }
    let nm = md_string(val_name(nf));
    // Mangler::getNameWithPrefix: the DataLayout's global prefix ('_' for MachO and x86 COFF), then the name
    var mangled: u8[>..] = [];
    let gp = iro_global_prefix(m);
    if gp != 0 { mangled.push(gp); }
    mangled.append(val_name(nf));
    spops[di_field_index(DIK_SUBPROGRAM, "scope")] = file;
    spops[di_field_index(DIK_SUBPROGRAM, "name")] = nm;
    spops[di_field_index(DIK_SUBPROGRAM, "linkageName")] = md_string(mangled);
    spops[di_field_index(DIK_SUBPROGRAM, "file")] = file;
    spops[di_field_index(DIK_SUBPROGRAM, "type")] = spty;
    spops[di_field_index(DIK_SUBPROGRAM, "flags")] = md_int(64);
    spops[di_field_index(DIK_SUBPROGRAM, "spFlags")] = md_int(8 | 16);
    spops[di_field_index(DIK_SUBPROGRAM, "unit")] = unit;
    let nsp = md_get(MK_DI, DIK_SUBPROGRAM as i32, spops, true);
    glob_set_md(nf, MDK_DBG, nsp);
}

// DataLayout::getGlobalPrefix from the module's "m:<mode>" component
fn iro_global_prefix(m: i32) -> u8 {
    let d = modules[m].datalayout;
    if d < 0 { return 0; }
    let s = sbytes(d);
    var k: i64 = 0;
    while k + 2 < s.len {
        if (k == 0 || s[k - 1] == '-') && s[k] == 'm' && s[k + 1] == ':' {
            let c = s[k + 2];
            return if c == 'o' || c == 'x' { '_' } else { 0 };
        }
        k++;
    }
    return 0;
}

// a block moved to the end of another function (removeFromParent + insertInto)
fn iro_move_block_to_end(bb: i32, nf: i32) {
    let last = globs[glob_of(nf)].last_block;
    if last >= 0 { ce_move_block(bb, nf, last); return; }
    let old_st = symtab_for(bb);
    var names: i32[>..<] = [];
    var vs: i32[>..<] = [];
    var i = block_first(bb);
    while i >= 0 {
        if vals[i].name >= 0 { vs.push(i); names.push(vals[i].name); symtab_remove(old_st, i); vals[i].name = -1; }
        i = inst_next(i);
    }
    let bname = vals[bb].name;
    if bname >= 0 { symtab_remove(old_st, bb); vals[bb].name = -1; }
    func_remove_block(bb);
    block_set_parent(bb, nf);
    func_append_block(nf, bb);
    for k in vs.len { var nm: u8[>..] = []; nm.append(sbytes(names[k])); set_name(vs[k], nm); }
    if bname >= 0 { var nm: u8[>..] = []; nm.append(sbytes(bname)); set_name(bb, nm); }
}

// updateLoopMetadataDebugLocations(I, updateLoopInfoLoc) of moveFunctionData
fn iro_update_loop_md(i: i32, sp: i32) {
    let lid = inst_get_md(i, MDK_LLVM_LOOP);
    if lid < 0 { return; }
    var ops: i32[>..] = [];
    ops.push(-1);
    for k in 1..(mds[lid].nops as i64) {
        let o = md_op(lid, k);
        if o < 0 { ops.push(-1); continue; }
        if sp >= 0 && mds[o].kind == MK_DI && di_kind(o) == DIK_LOCATION {
            ops.push(di_location_get(dil_line(o), dil_col(o), sp, -1, false));
            continue;
        }
        ops.push(o);
    }
    let n = md_get(MK_TUPLE, -1, ops, true);
    md_ops[mds[n].ops] = n;
    inst_set_md(i, MDK_LLVM_LOOP, n);
}

fn og_endbb_find(key: i32) -> i32 { for k in og_endbb_key.len { if og_endbb_key[k] == key { return og_endbb_bb[k]; } } return -1; }

// moveFunctionData(Old, New, NewEnds = the group's EndBBs)
fn iro_move_function_data(old: i32, nf: i32) {
    let sp = dinfo_func_subprogram(nf);
    var bb = func_first_block(old);
    while bb >= 0 {
        let next = block_next(bb);
        iro_move_block_to_end(bb, nf);
        let t = block_terminator(bb);
        if t >= 0 && iop(t) == OP_RET {
            let rv = if nops(t) > 0 { op(t, 0) } else { -1 };
            if og_endbb_find(rv) < 0 { og_endbb_key.push(rv); og_endbb_bb.push(bb); }
        }
        var i = block_first(bb);
        while i >= 0 {
            cu_drop_dbg_records(i);
            if iop(i) != OP_CALL {
                inst_set_md(i, MDK_DBG, -1);
                iro_update_loop_md(i, sp);
            } else if sp >= 0 {
                inst_set_md(i, MDK_DBG, di_location_get(0, 0, sp, -1, false));
            }
            i = inst_next(i);
        }
        bb = next;
    }
}

// getSortedConstantKeys + createAndInsertBasicBlocks: the new blocks for the return values in the order of their
// values; keys out_keys[k] -> out_bbs[k]
fn iro_create_and_insert_blocks(nf: i32, base: const u8[:], out_keys: i32[>..<]&, out_bbs: i32[>..<]&) {
    out_keys.clear();
    out_bbs.clear();
    for k in og_endbb_key { out_keys.push(k); }
    if out_keys.len > 1 {
        var a: i64 = 1;
        while a < out_keys.len {
            let x = out_keys[a];
            var j = a - 1;
            while j >= 0 && iro_limited_value(out_keys[j]) > iro_limited_value(x) { out_keys[j + 1] = out_keys[j]; j--; }
            out_keys[j + 1] = x;
            a++;
        }
    } else if out_keys.len == 1 && out_keys[0] >= 0 {
        fatal("internal: IROutliner: expected a single void value");
    }
    var idx: i64 = 0;
    for k in out_keys {
        let bb = create_block_after(nf, globs[glob_of(nf)].last_block, str(base, "_", idx));
        idx++;
        out_bbs.push(bb);
    }
}
fn iro_limited_value(v: i32) -> u64 {
    if !is_cint(v) { fatal("internal: IROutliner: a return value that is not a ConstantInt"); }
    return cint_zext(v);
}
fn iro_map_get(keys: const i32[:], bbs: const i32[:], k: i32) -> i32 { for j in keys.len { if keys[j] == k { return bbs[j]; } } return -1; }

// findCorrespondingValueIn(Other, V)
fn iro_corresponding_value(r: i32, other: i32, v: i32) -> i32 {
    let c = or_cand[r];
    let gvn = cd_gvn(c, v);
    if gvn < 0 { fatal("internal: IROutliner: no GVN for incoming value"); }
    let canon = cd_canon(c, gvn);
    let first = cd_from_canon(or_cand[other], canon);
    if first < 0 { fatal("internal: IROutliner: no value for a canonical number"); }
    return cd_from_gvn(or_cand[other], first);
}
// findCorrespondingBlockIn(Other, BB)
fn iro_corresponding_block(r: i32, other: i32, bb: i32) -> i32 {
    let fnp = first_non_phi(bb);
    if fnp < 0 { fatal("internal: IROutliner: block is empty"); }
    let v = iro_corresponding_value(r, other, fnp);
    if v < 0 { return -1; }
    return inst_parent(v);
}

// findOrCreatePHIBlock
fn iro_find_or_create_phi_block(g: i32, ret: i32) -> i32 {
    for k in og_phiblk_key.len { if og_phiblk_key[k] == ret { return og_phiblk_bb[k]; } }
    let ret_bb = og_endbb_find(ret);
    if ret_bb < 0 { fatal("internal: IROutliner: could not find output value"); }
    let fv = block_func(ret_bb);
    let pb = create_block_after(fv, globs[glob_of(fv)].last_block, "phi_block");
    og_phiblk_key.push(ret);
    og_phiblk_bb.push(pb);
    rauw(ret_bb, pb);
    block_append_inst(pb, create_inst(OP_BR, T_VOID, [ret_bb]));
    return pb;
}

// findCanonNumsForPHI: (canonical number, incoming block) pairs
fn iro_canon_nums_for_phi(pn: i32, r: i32, replaced_with_call: bool, nums: i64[>..<]&, blks: i32[>..<]&) {
    nums.clear();
    blks.clear();
    for idx in nops(pn) {
        var iv = op(pn, idx);
        let ib = phi_block(pn, idx);
        if is_arg(iv) {
            let argno = args_no[vals[iv].sub] as i64;
            if replaced_with_call { iv = cb_arg(or_call[r], argno); }
            else {
                let j = hm_find(or_agg2const, hmk(r, argno));
                if j >= 0 { iv = or_agg2const.slots[j].val as i32; }
                else { iv = cb_arg(or_call[r], hm_get(or_agg2ext, hmk(r, argno), -1)); }
            }
        }
        iv = hm_get(iro_output_mappings, iv as u64, iv as i64) as i32;
        let gvn = cd_gvn(or_cand[r], iv);
        if gvn < 0 { fatal("internal: IROutliner: no GVN for incoming value"); }
        let canon = cd_canon(or_cand[r], gvn);
        if canon < 0 { fatal("internal: IROutliner: no canonical number for GVN"); }
        nums.push(canon);
        blks.push(ib);
    }
}

// findOrCreatePHIInBlock
fn iro_find_or_create_phi_in_block(pn: i32, r: i32, phi_bb: i32, used: i32[>..<]&) -> i32 {
    let g = or_group[r];
    let first = og_regs[og_reg_off[g]];
    var pnums: i64[>..<] = [];
    var pblks: i32[>..<] = [];
    iro_canon_nums_for_phi(pn, r, false, pnums, pblks);
    var cnums: i64[>..<] = [];
    var cblks: i32[>..<] = [];
    var cur = block_first(phi_bb);
    while cur >= 0 && iop(cur) == OP_PHI {
        if iro_has(used, cur) { cur = inst_next(cur); continue; }
        iro_canon_nums_for_phi(cur, first, true, cnums, cblks);
        if pnums.len == cnums.len {
            var ok = true;
            for k in pnums.len {
                if cnums[k] != pnums[k] { ok = false; break; }
                let cb = iro_corresponding_block(r, first, pblks[k]);
                if cb < 0 { fatal("internal: IROutliner: found block is nullptr"); }
                if cb != cblks[k] { ok = false; break; }
            }
            if ok { used.push(cur); return cur; }
        }
        cur = inst_next(cur);
    }
    let np = inst_clone(pn);
    let at = block_first(phi_bb);
    if at >= 0 { inst_insert_before_head(np, at); } else { block_append_inst(phi_bb, np); }
    for idx in nops(np) {
        let iv0 = op(np, idx);
        let ib = phi_block(np, idx);
        phi_set_block(np, idx, iro_corresponding_block(r, first, ib));
        if is_arg(iv0) {
            set_op(np, idx, func_arg(og_fn[g], args_no[vals[iv0].sub] as i64));
            continue;
        }
        let iv = hm_get(iro_output_mappings, iv0 as u64, iv0 as i64) as i32;
        var v = iro_corresponding_value(r, first, iv);
        if v < 0 { fatal("internal: IROutliner: value is nullptr"); }
        v = hm_get(or_remapped, hk2(first, v), v as i64) as i32;
        set_op(np, idx, v);
    }
    return np;
}

// DominatorTree::getDescendants(BB) of the dominating function, with DT.insertEdge(entry, BB) first when BB is
// unreachable: the blocks reachable from BB that the entry cannot reach without passing BB (with the added edge,
// those are the blocks BB dominates). The order does not matter here: every return value has its own output block.
fn iro_descendants(fv: i32, bb: i32, out_bbs: i32[>..<]&) {
    out_bbs.clear();
    let entry = func_entry(fv);
    var avoid: i32[>..<] = [];
    if entry != bb {
        avoid.push(entry);
        var k: i64 = 0;
        while k < avoid.len {
            let b = avoid[k];
            k++;
            let t = block_terminator(b);
            if t < 0 { continue; }
            for s in term_nsucc(t) {
                let x = term_succ(t, s);
                if x != bb && !iro_has(avoid, x) { avoid.push(x); }
            }
        }
    }
    out_bbs.push(bb);
    var k: i64 = 0;
    while k < out_bbs.len {
        let b = out_bbs[k];
        k++;
        let t = block_terminator(b);
        if t < 0 { continue; }
        for s in term_nsucc(t) {
            let x = term_succ(t, s);
            if !iro_has(out_bbs, x) && !iro_has(avoid, x) { out_bbs.push(x); }
        }
    }
}

// replaceArgumentUses(Region, OutputBBs, OutputMappings, FirstFunction)
fn iro_replace_argument_uses(r: i32, okeys: const i32[:], obbs: const i32[:], first_fn: bool) {
    let g = or_group[r];
    let ext = or_ext_fn[r];
    let dom_fn = if first_fn { og_fn[g] } else { ext };
    var used_phis: i32[>..<] = [];
    var desc: i32[>..<] = [];
    for argi in func_nargs(ext) {
        let aggi = hm_get(or_ext2agg, hmk(r, argi), -1);
        if aggi < 0 { fatal("internal: IROutliner: no mapping from extracted to outlined"); }
        let agg_arg = func_arg(og_fn[g], aggi);
        let arg = func_arg(ext, argi);
        if argi < or_num_ext_inputs[r] {
            rauw(arg, agg_arg);
            let v = cb_arg(or_call[r], argi);
            if !hm_has(or_remapped, hk2(r, v)) { hm_put(or_remapped, hk2(r, v), agg_arg as i64); }
            continue;
        }
        let u = first_use(arg);
        if u < 0 || uses[u].next >= 0 { fatal("internal: IROutliner: output argument can only have one use"); }
        let si = uses[u].user;
        if !is_inst(si) || iop(si) != OP_STORE { fatal("internal: IROutliner: the use of an output argument is not a store"); }
        let bb = inst_parent(si);
        iro_descendants(dom_fn, bb, desc);
        for d in desc {
            let t = block_terminator(d);
            if t < 0 || iop(t) != OP_RET { continue; }
            let rv = if nops(t) > 0 { op(t, 0) } else { -1 };
            let obb = iro_map_get(okeys, obbs, rv);
            if obb < 0 { fatal("internal: IROutliner: could not find output value"); }
            let valop = op(si, 0);
            let ni = inst_clone(si);
            inst_set_md(ni, MDK_DBG, -1);
            block_append_inst(obb, ni);
            if !is_inst(valop) || iop(valop) != OP_PHI || cd_gvn(or_cand[r], valop) >= 0 {
                if first_fn { continue; }
                let corr = iro_corresponding_value(r, og_regs[og_reg_off[g]], valop);
                if corr < 0 { fatal("internal: IROutliner: value is nullptr"); }
                set_op(ni, 0, corr);
                continue;
            }
            if first_fn {
                var have = false;
                for k in og_phiblk_key { if k == rv { have = true; } }
                if !have { og_phiblk_key.push(rv); og_phiblk_bb.push(inst_parent(valop)); }
                continue;
            }
            let pb = iro_find_or_create_phi_block(g, rv);
            let np = iro_find_or_create_phi_in_block(valop, r, pb, used_phis);
            set_op(ni, 0, np);
        }
        inst_erase_from_parent(si);
        rauw(arg, agg_arg);
    }
}

// replaceConstants: RemapFunction(OutlinedFunction, {constant -> argument})
fn iro_replace_constants(r: i32) {
    let g = or_group[r];
    let nf = og_fn[g];
    var from: i32[>..<] = [];
    var to: i32[>..<] = [];
    for k in og_at_n[g] {
        let j = hm_find(or_agg2const, hmk(r, k));
        if j >= 0 { from.push(or_agg2const.slots[j].val as i32); to.push(func_arg(nf, k)); }
    }
    if from.len == 0 { return; }
    var bb = func_first_block(nf);
    while bb >= 0 {
        var i = block_first(bb);
        while i >= 0 {
            for k in nops(i) {
                let o = op(i, k);
                if o < 0 { continue; }
                // ValueMapper: a VMap hit first; module-level metadata and locals stay (RF_NoModuleLevelChanges,
                // RF_IgnoreMissingLocals); a constant expression around a mapped constant would be rebuilt with an
                // Argument operand (cast<Constant> of a non-constant)
                var mapped = false;
                for j in from.len { if from[j] == o { set_op(i, k, to[j]); mapped = true; break; } }
                if !mapped && vals[o].kind == VK_CEXPR && iro_cexpr_uses_any(o, from) {
                    iro_not_ported("a constant expression using a constant that became an argument");
                }
            }
            i = inst_next(i);
        }
        bb = block_next(bb);
    }
}
recursive fn iro_cexpr_uses_any(c: i32, from: const i32[:]) -> bool {
    for k in nops(c) {
        let o = op(c, k);
        if o < 0 { continue; }
        for f in from { if f == o { return true; } }
        if vals[o].kind == VK_CEXPR && iro_cexpr_uses_any(o, from) { return true; }
    }
    return false;
}

// the OutputStoreBBs: entry e has keys/blocks osb_keys/osb_bbs[osb_off[e] .. osb_off[e] + osb_n[e]]
var osb_off: i64[>..<];
var osb_n: i64[>..<];
var osb_keys: i32[>..<];
var osb_bbs: i32[>..<];

// analyzeAndPruneOutputBlocks; the pruned blocks are -1 in obbs
fn iro_prune_output_blocks(okeys: i32[>..<]&, obbs: i32[>..<]&, r: i32) -> bool {
    var all = true;
    var nk: i32[>..<] = [];
    var nb: i32[>..<] = [];
    for k in okeys.len {
        let b = obbs[k];
        if block_first(b) < 0 { block_erase(b); continue; }
        all = false;
        nk.push(okeys[k]);
        nb.push(b);
    }
    okeys.clear(); obbs.clear();
    for k in nk.len { okeys.push(nk[k]); obbs.push(nb[k]); }
    if all { or_output_block_num[r] = -1; }
    return all;
}

fn block_size(b: i32) -> i64 { var n: i64 = 0; var i = block_first(b); while i >= 0 { n++; i = inst_next(i); } return n; }

// findDuplicateOutputBlock
fn iro_find_duplicate_output_block(okeys: const i32[:], obbs: const i32[:]) -> i64 {
    for e in osb_off.len {
        var mismatch = false;
        for k in osb_n[e] {
            let key = osb_keys[osb_off[e] + k];
            let comp = osb_bbs[osb_off[e] + k];
            let ob = iro_map_get(okeys, obbs, key);
            if ob < 0 { mismatch = true; break; }
            if block_size(comp) - 1 != block_size(ob) { mismatch = true; break; }
            var ni = block_first(ob);
            var i = block_first(comp);
            while i >= 0 {
                if iop(i) == OP_BR || iop(i) == OP_CONDBR { i = inst_next(i); continue; }
                if !cu_identical(i, ni) { mismatch = true; break; }
                ni = inst_next(ni);
                i = inst_next(i);
            }
        }
        if !mismatch { return e; }
    }
    return -1;
}

fn iro_push_output_store_bbs(okeys: const i32[:], obbs: const i32[:]) {
    osb_off.push(osb_keys.len);
    osb_n.push(okeys.len);
    for k in okeys.len {
        let eb = og_endbb_find(okeys[k]);
        block_append_inst(obbs[k], create_inst(OP_BR, T_VOID, [eb]));
        osb_keys.push(okeys[k]);
        osb_bbs.push(obbs[k]);
    }
}

// alignOutputBlockWithAggFunc
fn iro_align_output_block(r: i32, okeys: i32[>..<]&, obbs: i32[>..<]&) {
    if iro_prune_output_blocks(okeys, obbs, r) { return; }
    let m = iro_find_duplicate_output_block(okeys, obbs);
    if m >= 0 {
        or_output_block_num[r] = m;
        for b in obbs { block_erase(b); }
        return;
    }
    or_output_block_num[r] = osb_off.len;
    iro_push_output_store_bbs(okeys, obbs);
}

// createSwitchStatement
fn iro_create_switch(g: i32) {
    let nf = og_fn[g];
    if og_combo_n[g] > 1 {
        var rkeys: i32[>..<] = [];
        var rbbs: i32[>..<] = [];
        iro_create_and_insert_blocks(nf, "final_block", rkeys, rbbs);
        for k in rkeys.len {
            let key = rkeys[k];
            let ret_block = rbbs[k];
            let end_bb = og_endbb_find(key);
            let term = block_terminator(end_bb);
            inst_move_to_end(term, ret_block);
            let si = create_inst(OP_SWITCH, T_VOID, [func_arg(nf, func_nargs(nf) - 1), ret_block]);
            block_append_inst(end_bb, si);
            var idx: i64 = 0;
            for e in osb_off.len {
                let bb = iro_map_get(osb_keys[osb_off[e]..osb_off[e] + osb_n[e]], osb_bbs[osb_off[e]..osb_off[e] + osb_n[e]], key);
                if bb < 0 { continue; }
                sw_add_case_raw(si, c_int(ty_int(32), idx), bb);
                term_set_succ(block_terminator(bb), 0, ret_block);
                idx++;
            }
        }
        return;
    }
    if osb_off.len > 1 { fatal("internal: IROutliner: different store sets not handled"); }
    if osb_off.len == 1 {
        for k in osb_n[0] {
            let key = osb_keys[k];
            let ob = osb_bbs[k];
            let end_bb = og_endbb_find(key);
            if end_bb < 0 { fatal("internal: IROutliner: could not find end block"); }
            inst_erase_from_parent(block_terminator(ob));
            let term = block_terminator(end_bb);
            iro_move_bb_contents(ob, end_bb);
            inst_move_to_end(term, end_bb);
            block_erase(ob);
        }
    }
}

// replaceCalledFunction
fn iro_replace_called_function(r: i32) -> i32 {
    let g = or_group[r];
    let call = or_call[r];
    let agg = og_fn[g];
    let fty = globs[glob_of(agg)].vty;
    let nargs = func_nargs(agg);
    if !or_changed_arg_order[r] && nargs == cb_nargs(call) {
        set_op(call, nops(call) - 1, agg);
        insts[inst_of(call)].ty2 = fty;
        return call;
    }
    var args: i32[>..<] = [];
    for a in nargs {
        if a == nargs - 1 && og_combo_n[g] > 1 {
            args.push(c_int(ty_int(32), (or_output_block_num[r] as u32) as i64));
            continue;
        }
        let e = hm_get(or_agg2ext, hmk(r, a), -1);
        if e >= 0 { args.push(cb_arg(call, e)); continue; }
        let j = hm_find(or_agg2const, hmk(r, a));
        if j >= 0 { args.push(or_agg2const.slots[j].val as i32); continue; }
        args.push(c_null(vals[func_arg(agg, a)].ty));
    }
    args.push(agg);
    let nc = create_inst(OP_CALL, ty_fn_ret(fty), args);
    insts[inst_of(nc)].ty2 = fty;
    inst_insert_before(nc, call);
    if or_new_front[r] >= 0 && sd_inst[or_new_front[r]] == call { sd_inst[or_new_front[r]] = nc; }
    if or_new_back[r] >= 0 && sd_inst[or_new_back[r]] == call { sd_inst[or_new_back[r]] = nc; }
    inst_set_md(nc, MDK_DBG, inst_get_md(call, MDK_DBG));
    rauw(call, nc);
    inst_erase_from_parent(call);
    or_call[r] = nc;
    if og_swifterr[g] >= 0 {
        let ii = inst_of(nc);
        let a = og_swifterr[g];
        insts[ii].attrs = alist_set_param(insts[ii].attrs, a, aset_put(alist_param(insts[ii].attrs, a), attr_enum(AK_SwiftError)));
    }
    return nc;
}

// fillOverallFunction
fn iro_fill_overall_function(g: i32, to_remove: i32[>..<]&) {
    let r0 = og_regs[og_reg_off[g]];
    let nf = og_fn[g];
    let ext = or_ext_fn[r0];
    iro_move_function_data(ext, nf);
    // the function attributes (TTI::shouldCopyAttributeWhenOutliningFrom: all)
    let fs = alist_fn(func_attrs(ext));
    for k in aset_n(fs) { iro_add_fn_attr(nf, aset_attr(fs, k)); }
    var okeys: i32[>..<] = [];
    var obbs: i32[>..<] = [];
    iro_create_and_insert_blocks(nf, "output_block_0", okeys, obbs);
    or_output_block_num[r0] = 0;
    iro_replace_argument_uses(r0, okeys, obbs, true);
    iro_replace_constants(r0);
    if !iro_prune_output_blocks(okeys, obbs, r0) { iro_push_output_store_bbs(okeys, obbs); }
    or_call[r0] = iro_replace_called_function(r0);
    to_remove.push(ext);
}

// Function::addFnAttr(Attribute)
fn iro_add_fn_attr(fv: i32, a: i32) {
    let gg = glob_of(fv);
    let l = globs[gg].attrs;
    let s = alist_fn(l);
    var xs: i32[>..<] = [];
    for k in aset_n(s) { xs.push(aset_attr(s, k)); }
    xs.push(a);
    var sets: i32[>..<] = [];
    sets.push(aset_get(xs));
    sets.push(alist_ret(l));
    for k in func_nargs(fv) { sets.push(alist_param(l, k)); }
    globs[gg].attrs = alist_get(sets);
}

// deduplicateExtractedSections
fn iro_deduplicate(m: i32, g: i32, to_remove: i32[>..<]&, num: i64) {
    iro_create_function(m, g, num);
    osb_off.clear(); osb_n.clear(); osb_keys.clear(); osb_bbs.clear();
    iro_fill_overall_function(g, to_remove);
    for idx in 1..og_reg_n[g] {
        let r = og_regs[og_reg_off[g] + idx];
        merge_attributes_for_inlining(og_fn[g], or_ext_fn[r]);
        var okeys: i32[>..<] = [];
        var obbs: i32[>..<] = [];
        iro_create_and_insert_blocks(og_fn[g], str("output_block_", idx), okeys, obbs);
        iro_replace_argument_uses(r, okeys, obbs, false);
        iro_align_output_block(r, okeys, obbs);
        or_call[r] = iro_replace_called_function(r);
        to_remove.push(or_ext_fn[r]);
    }
    iro_create_switch(g);
}

// ---------------------------------------------------------------------------------------------
// Remarks

fn iro_remarks_on(missed: bool) -> bool { rm_enabled(if missed { RK_MISSED } else { RK_PASSED }, "iroutliner") }
// DiagnosticInfoOptimizationBase "<file>:<line>:<col>" of a DebugLoc argument
fn iro_put_loc(s: u8[>..]&, i: i32) {
    let dl = inst_get_md(i, MDK_DBG);
    if dl < 0 { s.append("<UNKNOWN LOCATION>"); return; }
    let file = di_scope_file(dil_scope(dl));
    if file < 0 { s.append("<unknown>"); } else { s.append(di_str(file, "filename")); }
    let line = dil_line(dl);
    let col = dil_col(dl);
    s.append(str(":", line, ":", col));
}
fn iro_remark(at: i32, msg: const u8[:], g: i32) {
    var s: u8[>..] = [];
    s.append("remark: ");
    let dl = inst_get_md(at, MDK_DBG);
    if dl < 0 { s.append("<unknown>:0:0"); }
    else {
        let file = di_scope_file(dil_scope(dl));
        if file < 0 { s.append("<unknown>"); } else { s.append(di_str(file, "filename")); }
        let line = dil_line(dl);
    let col = dil_col(dl);
    s.append(str(":", line, ":", col));
    }
    s.append(": ");
    s.append(msg);
    for q in og_reg_n[g] {
        if q > 0 { s.push(' '); }
        iro_put_loc(s, cd_front_inst(or_cand[og_regs[og_reg_off[g] + q]]));
    }
    s.push('\n');
    errbuf.append(s);
}

// ---------------------------------------------------------------------------------------------
// doOutline

fn iro_reset() {
    og_reg_off.clear(); og_reg_n.clear(); og_regs.clear(); og_at_off.clear(); og_at_n.clear(); og_ats.clear();
    og_fn.clear(); og_input_types_set.clear(); og_num_agg_inputs.clear(); og_phi_tracker.clear();
    og_benefit.clear(); og_cost.clear(); og_swifterr.clear(); og_combo_off.clear(); og_combo_n.clear(); og_combo_rows.clear();
    hm_clear(og_canon2agg);
    og_endbb_key.clear(); og_endbb_bb.clear(); og_phiblk_key.clear(); og_phiblk_bb.clear();
    ogp_group.clear(); ogp_num.clear(); ogp_bb.clear(); ogp_agg.clear(); ogp_off.clear(); ogp_n.clear(); ogp_gvns.clear();
    or_cand.clear(); or_group.clear(); or_new_front.clear(); or_new_back.clear(); or_num_ext_inputs.clear();
    or_output_block_num.clear(); or_changed_arg_order.clear(); or_ends_in_branch.clear(); or_call.clear();
    or_ext_fn.clear(); or_split.clear(); or_ignore.clear(); or_prev_bb.clear(); or_start_bb.clear(); or_end_bb.clear();
    or_follow_bb.clear(); or_gs_off.clear(); or_gs_n.clear(); or_gs.clear();
    hm_clear(or_ext2agg); hm_clear(or_agg2ext); hm_clear(or_agg2const); hm_clear(or_remapped);
    hm_clear(iro_outlined); hm_clear(iro_output_mappings);
}

fn og_set_regions(g: i32, rs: const i32[:]) {
    og_reg_off[g] = og_regs.len;
    og_reg_n[g] = rs.len;
    for r in rs { og_regs.push(r); }
}

fn iro_do_outline(m: i32) -> i64 {
    iro_en_branches = !flag_bool("no-ir-sim-branch-matching", false);
    iro_en_indirect = !flag_bool("no-ir-sim-indirect-calls", false);
    sim_find_similarity(m);
    iro_reset();
    // sort the groups by the number of instructions they would outline
    let ng = sg_off.len;
    var order: i64[>..<] = [];
    for k in ng { order.push(k); }
    if ng > 1 {
        var k: i64 = 1;
        while k < ng {
            let x = order[k];
            var j = k - 1;
            while j >= 0 && iro_group_size(order[j]) < iro_group_size(x) { order[j + 1] = order[j]; j--; }
            order[j + 1] = x;
            k++;
        }
    }
    for k in ng {
        og_reg_off.push(0); og_reg_n.push(0); og_at_off.push(0); og_at_n.push(0); og_fn.push(-1);
        og_input_types_set.push(false); og_num_agg_inputs.push(0); og_phi_tracker.push(0xFFFFFFFD);
        og_benefit.push(0); og_cost.push(0); og_swifterr.push(-1); og_combo_off.push(0); og_combo_n.push(0);
    }
    var negative: i32[>..<] = [];
    var outlined_rs: i32[>..<] = [];
    for gi in ng {
        let g = gi as i32;
        let sg = order[gi];
        og_at_off[g] = og_ats.len;
        iro_prune_incompatible(sg, g);
        if og_reg_n[g] < 2 { continue; }
        var not_same = hm_new();
        var gvn2c = hm_new();
        for q in og_reg_n[g] { iro_collect_regions_constants(og_regs[og_reg_off[g] + q], gvn2c, not_same); }
        outlined_rs.clear();
        for q in og_reg_n[g] {
            let r = og_regs[og_reg_off[g] + q];
            iro_split_candidate(r);
            if !or_split[r] { continue; }
            var be: i32[>..<] = [];
            iro_cand_blocks(or_cand[r], be);
            ce_init(be, false, false, false, false, false, false, -1, "outlined", false, true);
            iro_find_add_inputs_outputs(r, not_same);
            if !or_ignore[r] { outlined_rs.push(r); }
            iro_reattach_candidate(r);
        }
        og_set_regions(g, outlined_rs);
        if og_reg_n[g] == 0 { continue; }
        iro_collect_gvn_store_sets(g);
        if iro_cost_model { iro_find_cost_benefit(g); }
        if og_cost[g] >= og_benefit[g] && iro_cost_model {
            if iro_remarks_on(true) {
                let c = or_cand[og_regs[og_reg_off[g]]];
                iro_remark(cd_front_inst(c), str("did not outline ", og_reg_n[g], " regions due to estimated increase of ",
                           og_cost[g] - og_benefit[g], " instructions at locations "), g);
            }
            continue;
        }
        negative.push(g);
    }
    // stable_sort by decreasing benefit - cost
    if negative.len > 1 {
        var k: i64 = 1;
        while k < negative.len {
            let x = negative[k];
            var j = k - 1;
            while j >= 0 && og_benefit[negative[j]] - og_cost[negative[j]] < og_benefit[x] - og_cost[x] { negative[j + 1] = negative[j]; j--; }
            negative[j + 1] = x;
            k++;
        }
    }
    var to_remove: i32[>..<] = [];
    var num: i64 = 0;
    for g in negative {
        outlined_rs.clear();
        for q in og_reg_n[g] {
            let r = og_regs[og_reg_off[g] + q];
            if !iro_compatible_with_outlined(r) { continue; }
            outlined_rs.push(r);
        }
        if outlined_rs.len < 2 { continue; }
        og_set_regions(g, outlined_rs);
        if iro_cost_model {
            og_benefit[g] = 0;
            og_cost[g] = 0;
            iro_find_cost_benefit(g);
            if og_cost[g] >= og_benefit[g] { continue; }
        }
        outlined_rs.clear();
        for q in og_reg_n[g] {
            let r = og_regs[og_reg_off[g] + q];
            iro_split_candidate(r);
            if !or_split[r] { continue; }
            outlined_rs.push(r);
        }
        og_set_regions(g, outlined_rs);
        if og_reg_n[g] < 2 {
            for q in og_reg_n[g] { iro_reattach_candidate(og_regs[og_reg_off[g] + q]); }
            continue;
        }
        outlined_rs.clear();
        for q in og_reg_n[g] {
            let r = og_regs[og_reg_off[g] + q];
            var be: i32[>..<] = [];
            iro_cand_blocks(or_cand[r], be);
            ce_init(be, false, false, false, false, false, false, -1, "outlined", false, true);
            if iro_extract_section(r) {
                let c = or_cand[r];
                for idx in cd_start[c]..cd_end(c) + 1 { hm_put(iro_outlined, idx as u64, 1); }
                outlined_rs.push(r);
            }
        }
        og_set_regions(g, outlined_rs);
        if og_reg_n[g] == 0 { continue; }
        if iro_remarks_on(false) {
            let c = or_cand[og_regs[og_reg_off[g]]];
            iro_remark(cd_front_inst(c), str("outlined ", og_reg_n[g], " regions with decrease of ",
                       og_benefit[g] - og_cost[g], " instructions at locations "), g);
        }
        og_endbb_key.clear(); og_endbb_bb.clear(); og_phiblk_key.clear(); og_phiblk_bb.clear();
        iro_deduplicate(m, g, to_remove, num);
        num++;
    }
    for f in to_remove { func_erase_from_parent(f); }
    return num;
}
fn iro_group_size(sg: i64) -> i64 { cd_len[sg_cands[sg_off[sg]]] * sg_n[sg] }

// IROutlinerPass::run
fn ir_outliner_run(m: i32) -> u32 {
    iro_cost_model = !flag_bool("ir-outlining-no-cost", false);
    iro_from_linkonce_odr = flag_bool("enable-linkonceodr-ir-outlining", false);
    let n = iro_do_outline(m);
    return if n > 0 { PA_NONE } else { PA_ALL };
}
