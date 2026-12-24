// HotColdSplitting: port of llvm/lib/Transforms/IPO/HotColdSplitting.cpp (whole: blockEndsInUnreachable,
// analyzeProfMetadata, unlikelyExecuted, mayExtractBlock, markFunctionCold, isFunctionCold, isBasicBlockCold,
// shouldOutlineFrom, getOutliningBenefit, getOutliningPenalty, isSplittingBeneficial, extractColdRegion,
// OutliningRegion, outlineColdRegions, run). The extraction is CodeExtractor (code_extractor.goose). Each worklist
// entry keeps its extractor's block set; the extractor state is restored from it at extraction time.
import std;
import ir;
import irutil;
import instinfo;
import calls;
import analyses;
import flags;
import gen_attrs;
import domtree;
import tti;
import tti_x86;
import bpi;
import psi;
import bfi;
import profdata;
import dinfo;
import inline_function;
import mem2reg;
import ic;
import code_extractor;
import misc_util;

let HCS_CC_COLD: i64 = 9;

// blockEndsInUnreachable(BB)
fn hcs_block_ends_in_unreachable(bb: i32) -> bool {
    if block_nsucc(bb) != 0 { return false; }
    let o = iop(block_terminator(bb));
    return !(o == OP_RET || o == OP_INDIRECTBR);
}

var hcs_annotated: i32[>..<];   // AnnotatedColdBlocks
var hcs_cold: i32[>..<];        // ColdBlocks
var hcs_cannot: i32[>..<];      // CannotBeOutlinedColdBlocks

fn hcs_has(xs: const i32[:], x: i32) -> bool { for y in xs { if y == x { return true; } } return false; }
fn hcs_insert(xs: i32[>..<]&, x: i32) { if !hcs_has(xs, x) { xs.push(x); } }

// analyzeProfMetadata(BB, ColdProbThresh, AnnotatedColdBlocks)
fn hcs_analyze_prof_metadata(bb: i32, thresh: u32) {
    let t = block_terminator(bb);
    if iop(t) != OP_CONDBR { return; }
    let ok, tw, fw = pd_extract2(t);
    if !ok { return; }
    let sum = tw + fw;
    if sum == 0 { return; }
    let tp = bp_get(tw, sum);
    let fp = bp_get(fw, sum);
    if tp <= thresh { hcs_insert(hcs_annotated, term_succ(t, 0)); }
    if fp <= thresh { hcs_insert(hcs_annotated, term_succ(t, 1)); }
}

// unlikelyExecuted(BB)
fn hcs_unlikely_executed(bb: i32) -> bool {
    let fnp = first_non_phi(bb);
    let t = block_terminator(bb);
    if (fnp >= 0 && inst_is_eh_pad(fnp)) || iop(t) == OP_RESUME { return true; }
    var i = block_first(bb);
    while i >= 0 {
        let o = iop(i);
        if (o == OP_CALL || o == OP_INVOKE || o == OP_CALLBR) && call_has_fn_attr(i, AK_Cold) && inst_get_md(i, MDK_NOSANITIZE) < 0 {
            return true;
        }
        i = inst_next(i);
    }
    if hcs_block_ends_in_unreachable(bb) {
        let p = inst_prev(t);
        if p >= 0 && iop(p) == OP_CALL && call_has_fn_attr(p, AK_NoReturn) { return false; }
        return true;
    }
    return false;
}

// mayExtractBlock(BB)
fn hcs_may_extract_block(bb: i32) -> bool {
    let fnp = first_non_phi(bb);
    if ce_has_address_taken(bb) || (fnp >= 0 && inst_is_eh_pad(fnp)) { return false; }
    let o = iop(block_terminator(bb));
    if o == OP_INVOKE || o == OP_RESUME { return false; }
    var i = block_first(bb);
    while i >= 0 { if (vals[i].ty as i32) == T_TOKEN { return false; } i = inst_next(i); }
    return true;
}

// isFunctionCold(F)
fn hcs_is_function_cold(f: i32) -> bool {
    if func_has_fn_attr(f, AK_Cold) { return true; }
    if globs[glob_of(f)].cc as i64 == HCS_CC_COLD { return true; }
    if psi_is_function_entry_cold(f) { return true; }
    return false;
}

// isBasicBlockCold(BB, ColdProbThresh, AnnotatedColdBlocks, BFI)
fn hcs_is_block_cold(bb: i32, thresh: u32, use_bfi: bool) -> bool {
    if use_bfi {
        let ok, c = bfi_block_profile_count(bb);
        if ok && psi_is_cold_count(c) { return true; }
    } else {
        hcs_analyze_prof_metadata(bb, thresh);
        if hcs_has(hcs_annotated, bb) { return true; }
    }
    if flag_bool("hot-cold-static-analysis", true) && hcs_unlikely_executed(bb) { return true; }
    return false;
}

// shouldOutlineFrom(F)
fn hcs_should_outline_from(f: i32) -> bool {
    if func_has_fn_attr(f, AK_AlwaysInline) { return false; }
    if func_has_fn_attr(f, AK_NoInline) { return false; }
    if func_has_fn_attr(f, AK_NoReturn) { return false; }
    if func_has_fn_attr(f, AK_SanitizeAddress) || func_has_fn_attr(f, AK_SanitizeHWAddress) ||
       func_has_fn_attr(f, AK_SanitizeThread) || func_has_fn_attr(f, AK_SanitizeMemory) { return false; }
    let p = ic::classify_eh_personality(f);
    if p == ic::EHP_MSVC_X86SEH || p == ic::EHP_MSVC_TABLESEH || p == ic::EHP_MSVC_CXX || p == ic::EHP_CORECLR ||
       p == ic::EHP_WASM_CXX { return false; }
    return true;
}

// getOutliningBenefit(Region, TTI)
fn hcs_outlining_benefit(region: const i32[:]) -> i64 {
    var b: i64 = 0;
    for bb in region {
        let t = block_terminator(bb);
        var i = block_first(bb);
        while i >= 0 {
            if i != t { b = tc_add(b, tti_instruction_cost(i, TCK_CODE_SIZE)); }
            i = inst_next(i);
        }
    }
    return b;
}

let HCS_INT_MAX: i64 = 2147483647;

// getOutliningPenalty(Region, NumInputs, NumOutputs)
fn hcs_outlining_penalty(region: const i32[:], n_inputs: i64, n_outputs: i64) -> i64 {
    let thr = flag_int("hotcoldsplit-threshold", 2);
    var penalty = thr;
    if thr <= 0 { return penalty; }
    var no_blocks_return = true;
    var succs_outside: i32[>..<] = [];
    for bb in region {
        if block_nsucc(bb) == 0 {
            no_blocks_return = no_blocks_return && iop(block_terminator(bb)) == OP_UNREACHABLE;
            continue;
        }
        for k in block_nsucc(bb) {
            let s = block_succ(bb, k);
            if !hcs_has(region, s) { no_blocks_return = false; hcs_insert(succs_outside, s); }
        }
    }
    var n_split_exit_phis: i64 = 0;
    for eb in succs_outside {
        var pn = block_first(eb);
        while pn >= 0 && iop(pn) == OP_PHI {
            var n = 0;
            for k in phi_nincoming(pn) {
                if hcs_has(region, phi_block(pn, k)) {
                    n++;
                    if n > 1 { n_split_exit_phis++; break; }
                }
            }
            pn = inst_next(pn);
        }
    }
    let n_outs = n_outputs + n_split_exit_phis;
    let n_params = n_inputs + n_outs;
    if n_params > flag_int("hotcoldsplit-max-params", 4) { return HCS_INT_MAX; }
    penalty += 2 * n_params;
    penalty += 3 * n_outs;
    if no_blocks_return { penalty -= region.len; }
    if succs_outside.len > 1 { penalty += succs_outside.len - 1; }
    return penalty;
}

// isSplittingBeneficial(CE, Region, TTI)
fn hcs_is_splitting_beneficial(region: const i32[:]) -> bool {
    var ins: i32[>..<] = [];
    var outs: i32[>..<] = [];
    ce_sink.clear();
    ce_find_inputs_outputs(ins, outs);
    let benefit = hcs_outlining_benefit(region);
    let penalty = hcs_outlining_penalty(region, ins.len, outs.len);
    if benefit >= TTI_INVALID || benefit <= penalty { return false; }
    return true;
}

// ---------------------------------------------------------------------------------------------
// df_iterator / idf_iterator over blocks, with skipChildren and getPathLength

var hcs_df_node: i32[>..<];
var hcs_df_idx: i64[>..<];
var hcs_df_seen: i32[>..<];
var hcs_df_inv: bool = false;
var hcs_preds_tmp: i32[>..<];

fn hcs_df_child(b: i32, k: i64) -> i32 {
    if !hcs_df_inv { if k < block_nsucc(b) { return block_succ(b, k); } return -1; }
    hcs_preds_tmp.clear();
    each_pred(b) { p => hcs_preds_tmp.push(p); };
    if k < hcs_preds_tmp.len { return hcs_preds_tmp[k]; }
    return -1;
}
fn hcs_df_begin(start: i32, inv: bool) {
    hcs_df_inv = inv;
    hcs_df_node.clear(); hcs_df_idx.clear(); hcs_df_seen.clear();
    hcs_df_seen.push(start);
    hcs_df_node.push(start); hcs_df_idx.push(0);
}
fn hcs_df_to_next() {
    while hcs_df_node.len > 0 {
        let top = hcs_df_node.len - 1;
        let n = hcs_df_node[top];
        loop {
            let c = hcs_df_child(n, hcs_df_idx[top]);
            if c < 0 { break; }
            hcs_df_idx[top] += 1;
            if !hcs_has(hcs_df_seen, c) {
                hcs_df_seen.push(c);
                hcs_df_node.push(c); hcs_df_idx.push(0);
                return;
            }
        }
        hcs_df_node.pop(); hcs_df_idx.pop();
    }
}
fn hcs_df_skip_children() {
    hcs_df_node.pop(); hcs_df_idx.pop();
    if hcs_df_node.len > 0 { hcs_df_to_next(); }
}
fn hcs_df_done() -> bool { hcs_df_node.len == 0 }
fn hcs_df_cur() -> i32 { hcs_df_node[hcs_df_node.len - 1] }

// ---------------------------------------------------------------------------------------------
// OutliningRegion: up to two regions per sink, (block, score) lists

var hcs_rg_bb: i32[>..<];        // blocks of every region, flat
var hcs_rg_score: i64[>..<];
var hcs_rg_of: i32[>..<];        // region index of each entry
var hcs_rg_entry: i32[>..<];     // SuggestedEntryPoint per region (-1: empty)
var hcs_rg_whole: bool[>..<];    // EntireFunctionCold per region

fn hcs_score(bb: i32, score: i64) -> i64 { if hcs_may_extract_block(bb) { score } else { 0 } }

// OutliningRegion::create(SinkBB, DT, PDT)
fn hcs_region_create(sink: i32) {
    hcs_rg_bb.clear(); hcs_rg_score.clear(); hcs_rg_of.clear(); hcs_rg_entry.clear(); hcs_rg_whole.clear();
    var r: i32 = 0;
    hcs_rg_entry.push(-1); hcs_rg_whole.push(false);
    var region_blocks: i32[>..<] = [];
    let sink_score = hcs_score(sink, 1);
    hcs_rg_entry[r] = if sink_score > 0 { sink } else { -1 };
    var best = sink_score;
    hcs_df_begin(sink, true);
    hcs_df_to_next();
    while !hcs_df_done() {
        let pb = hcs_df_cur();
        let post_dom = dt_dominates_block(DT_POST, sink, pb);
        if post_dom && pred_count(pb) == 0 { hcs_rg_whole[r] = true; return; }
        if !post_dom || !hcs_may_extract_block(pb) { hcs_df_skip_children(); continue; }
        let ps = hcs_score(pb, hcs_df_node.len);
        if ps > best { hcs_rg_entry[r] = pb; best = ps; }
        region_blocks.push(pb);
        hcs_rg_bb.push(pb); hcs_rg_score.push(ps); hcs_rg_of.push(r);
        hcs_df_to_next();
    }
    if hcs_may_extract_block(sink) {
        region_blocks.push(sink);
        hcs_rg_bb.push(sink); hcs_rg_score.push(sink_score); hcs_rg_of.push(r);
        if pred_count(sink) == 0 { hcs_rg_whole[r] = true; return; }
    } else {
        hcs_rg_entry.push(-1); hcs_rg_whole.push(false);
        r = 1;
        best = 0;
    }
    hcs_df_begin(sink, false);
    hcs_df_to_next();
    while !hcs_df_done() {
        let sb = hcs_df_cur();
        let dom = dt_dominates_block(DT_DOM, sink, sb);
        let dup = hcs_has(region_blocks, sb);
        if dup || !dom || !hcs_may_extract_block(sb) { hcs_df_skip_children(); continue; }
        let ss = hcs_score(sb, 1);
        if ss > best { hcs_rg_entry[r] = sb; best = ss; }
        region_blocks.push(sb);
        hcs_rg_bb.push(sb); hcs_rg_score.push(ss); hcs_rg_of.push(r);
        hcs_df_to_next();
    }
}

// takeSingleEntrySubRegion(DT) for region r
fn hcs_take_sub_region(r: i32, out: i32[>..<]&) {
    let sep = hcs_rg_entry[r];
    out.clear();
    out.push(sep);
    var next_entry: i32 = -1;
    var next_score: i64 = 0;
    var w: i64 = 0;
    for k in hcs_rg_bb.len {
        let bb = hcs_rg_bb[k];
        let score = hcs_rg_score[k];
        var remove = false;
        if hcs_rg_of[k] == r {
            let in_sub = bb == sep || dt_dominates_block(DT_DOM, sep, bb);
            if !in_sub && score > next_score { next_entry = bb; next_score = score; }
            if in_sub && bb != sep { out.push(bb); }
            remove = in_sub;
        }
        if remove { continue; }
        hcs_rg_bb[w] = bb; hcs_rg_score[w] = score; hcs_rg_of[w] = hcs_rg_of[k];
        w++;
    }
    hcs_rg_bb.resize(w); hcs_rg_score.resize(w); hcs_rg_of.resize(w);
    hcs_rg_entry[r] = next_entry;
}

// ---------------------------------------------------------------------------------------------
// Outlining

var hcs_wl_start: i64[>..<];     // OutliningWorklist: each extractor's block set in hcs_wl_pool
var hcs_wl_len: i64[>..<];
var hcs_wl_id: i64[>..<];        // its OutlinedFunctionID (the suffix)
var hcs_wl_pool: i32[>..<];

fn hcs_remarks_on() -> bool {
    if !flag_given("pass-remarks") { return false; }
    // flags.goose rejects any other -pass-remarks regex
    let r = flag_str("pass-remarks");
    return r == "hotcoldsplit";
}

// OptimizationRemark at an instruction: DiagnosticInfoWithLocationBase::getLocationStr
fn hcs_remark(at: i32, msg: const u8[:]) {
    var s: u8[>..] = [];
    s.append("remark: ");
    let dl = inst_get_md(at, 0);
    if dl < 0 { s.append("<unknown>:0:0"); }
    else {
        let file = di_scope_file(dil_scope(dl));
        if file < 0 { s.append("<unknown>"); } else { s.append(di_str(file, "filename")); }
        s.append(str(":", dil_line(dl), ":", dil_col(dl)));
    }
    s.append(": ");
    s.append(msg);
    s.push('\n');
    errbuf.append(s);
}

// extractColdRegion(EntryPoint, CE, CEAC, BFI, TTI, ORE)
fn hcs_extract_cold_region(entry: i32, orig: i32) -> i32 {
    var ins: i32[>..<] = [];
    var outs: i32[>..<] = [];
    let nf = ce_extract_code_region(ins, outs);
    if nf < 0 {
        if hcs_remarks_on() { fatal("HotColdSplitting: the ExtractFailed remark is not ported yet"); }
        fatal("internal: HotColdSplitting: region should be outlined");
    }
    let u = vals[nf].first_use;
    let ci = uses[u].user;
    // TTI.useColdCCForColdCall is false on x86
    cb_add_fn_attr_enum(ci, AK_NoInline);
    let ng = glob_of(nf);
    if flag_bool("enable-cold-section", false) {
        let nm = if flag_given("hotcoldsplit-cold-section-name") { flag_str("hotcoldsplit-cold-section-name") } else { "__llvm_cold" };
        globs[ng].section = intern(nm);
    } else if globs[glob_of(orig)].section >= 0 {
        globs[ng].section = globs[glob_of(orig)].section;
    }
    // markFunctionCold(OutF, /*UpdateEntryCount=*/true)
    ce_add_fn_attr(nf, AK_Cold);
    ce_add_fn_attr(nf, AK_MinSize);
    fn_set_entry_count(nf, 0);
    if hcs_remarks_on() {
        hcs_remark(block_first(entry), str(val_name(orig), " split cold code into ", val_name(nf)));
    }
    return nf;
}

// outlineColdRegions(F, HasProfileSummary)
fn hcs_outline_cold_regions(f: i32, m: i32, has_summary: bool) -> bool {
    hcs_cold.clear(); hcs_cannot.clear(); hcs_annotated.clear();
    hcs_wl_start.clear(); hcs_wl_len.clear(); hcs_wl_id.clear(); hcs_wl_pool.clear();
    var rpo: i32[>..<] = [];
    mu_rpo(f, rpo);
    var have_dt = false;
    if has_summary { bfi_get(f); }
    tti_init_function(f, m);
    var thresh = bp_compl(tti_predictable_branch_threshold());
    if flag_given("hotcoldsplit-cold-probability-denom") {
        thresh = bp_from_ratio(1, flag_int("hotcoldsplit-cold-probability-denom", 100) as u64);
    }
    var id: i64 = 1;
    var sub: i32[>..<] = [];
    for bb in rpo {
        if hcs_has(hcs_cold, bb) { continue; }
        if hcs_has(hcs_cannot, bb) { continue; }
        if !hcs_is_block_cold(bb, thresh, has_summary) { continue; }
        if !have_dt { dt_get(f, DT_DOM); dt_get(f, DT_POST); have_dt = true; }
        hcs_region_create(bb);
        for r in hcs_rg_entry.len {
            if hcs_rg_entry[r] < 0 { continue; }
            if hcs_rg_whole[r] { return false; }
            loop {
                hcs_take_sub_region(r as i32, sub);
                ce_init(sub, true, false, false, false, false, false, -1, str("cold.", id), false, false);
                var ok = ce_is_eligible() && hcs_is_splitting_beneficial(sub);
                if ok { for b in sub { if hcs_has(hcs_cold, b) { ok = false; break; } } }
                if ok {
                    for b in sub { hcs_insert(hcs_cold, b); }
                    hcs_wl_start.push(hcs_wl_pool.len);
                    hcs_wl_len.push(ce_blocks.len);
                    hcs_wl_id.push(id);
                    for b in ce_blocks { hcs_wl_pool.push(b); }
                    id++;
                } else {
                    for b in sub {
                        if (dt_dominates_block(DT_DOM, bb, b) && dt_dominates_block(DT_POST, b, bb)) ||
                           (dt_dominates_block(DT_POST, bb, b) && dt_dominates_block(DT_DOM, b, bb)) {
                            hcs_insert(hcs_cannot, b);
                        }
                    }
                }
                if hcs_rg_entry[r] < 0 { break; }
            }
        }
    }
    if hcs_wl_start.len == 0 { return false; }
    // CodeExtractorAnalysisCache CEAC(F), shared by the extractions
    ceac_init(f);
    var bbs: i32[>..<] = [];
    for k in hcs_wl_start.len {
        bbs.clear();
        for j in hcs_wl_len[k] { bbs.push(hcs_wl_pool[hcs_wl_start[k] + j]); }
        var none: i32[>..<] = [];
        ce_init(none, true, false, false, false, false, false, -1, str("cold.", hcs_wl_id[k]), false, false);
        ce_blocks.append(bbs);
        hcs_extract_cold_region(bbs[0], f);
    }
    return true;
}

// HotColdSplittingPass::run(M)
fn hot_cold_split_run(m: i32) -> u32 {
    psi_get(m);
    let has_summary = psi_module_flag(m, "ProfileSummary") >= 0;
    var changed = false;
    var f = modules[m].first_func;
    while f >= 0 {
        let next_check = f;
        if !func_is_decl(f) && !func_has_fn_attr(f, AK_OptimizeNone) && !hcs_is_function_cold(f) && hcs_should_outline_from(f) {
            if hcs_outline_cold_regions(f, m, has_summary) { changed = true; }
        }
        f = globs[glob_of(next_check)].next;
    }
    return if changed { PA_NONE } else { PA_ALL };
}
