// PartialInlining: port of llvm/lib/Transforms/IPO/PartialInlining.cpp (PartialInlinerImpl:
// computeOutliningColdRegionsInfo, computeOutliningInfo, hasProfileData, getOutliningCallBBRelativeFreq,
// shouldPartialInline, computeBBInlineCost, computeOutliningCosts, computeCallsiteToProfCountMap, FunctionCloner
// (both constructors, normalizeReturnBlock, doMultiRegionFunctionOutlining, doSingleRegionFunctionOutlining, the
// destructor), unswitchFunction, tryPartialInline, run). CloneFunction (llvm/lib/Transforms/Utils/CloneFunction.cpp)
// reuses funcspec.goose's metadata mapper. The optimization remarks are printed for
// -pass-remarks / -pass-remarks-missed / -pass-remarks-analysis =partial-inlining (flags.goose rejects other regexes).
import std;
import ir;
import irutil;
import instinfo;
import calls;
import analyses;
import flags;
import gen_iids;
import gen_attrs;
import domtree;
import loopinfo;
import tti;
import tti_x86;
import tti_x86_intr;
import bpi;
import bfi;
import psi;
import profdata;
import inline_cost;
import inline_function;
import ipoutil;
import ipo_globals;
import ipo_args;
import sccp;
import funcspec;
import clone_function;
import autoupgrade;
import value_mapper;
import loopsimplify;
import cfgutil;
import apint;
import pm;
import dinfo;
import code_extractor;
import mem2reg;

fn pi_not_ported(what: const u8[:]) { fatal(str("PartialInlining: ", what, " is not ported yet")); }

let PI_INSTR_COST: i64 = 5;   // InlineConstants::getInstrCost()

// ---------------------------------------------------------------------------------------------
// Optimization remarks (OptimizationRemark / OptimizationRemarkMissed / OptimizationRemarkAnalysis)

let PI_REM_PASSED = 0;
let PI_REM_MISSED = 1;
let PI_REM_ANALYSIS = 2;
fn pi_remarks_on(kind: i64) -> bool {
    let fl = if kind == PI_REM_PASSED { "pass-remarks" } else if kind == PI_REM_MISSED { "pass-remarks-missed" } else { "pass-remarks-analysis" };
    return flag_given(fl) && flag_str(fl) == "partial-inlining";
}
// DiagnosticInfoWithLocationBase::getLocationStr for a DILocation (-1: <unknown>:0:0)
fn pi_loc_str(dl: i32, out: u8[>..]&) {
    if dl < 0 { out.append("<unknown>:0:0"); return; }
    let file = di_scope_file(dil_scope(dl));
    if file < 0 { out.append("<unknown>"); } else { out.append(di_str(file, "filename")); }
    let line = dil_line(dl);
    let col = dil_col(dl);
    out.append(str(":", line, ":", col));
}
fn pi_remark_at(dl: i32, msg: const u8[:]) {
    var s: u8[>..] = [];
    s.append("remark: ");
    pi_loc_str(dl, s);
    s.append(": ");
    s.append(msg);
    s.push('\n');
    errbuf.append(s);
}
// a remark at an instruction (its debug location)
fn pi_remark_inst(kind: i64, i: i32, msg: const u8[:]) { if pi_remarks_on(kind) { pi_remark_at(inst_get_md(i, MDK_DBG), msg); } }
// a remark at a function: DiagnosticLocation(SP): the subprogram's file and scope line, column 0
fn pi_remark_fn(kind: i64, f: i32, msg: const u8[:]) {
    if !pi_remarks_on(kind) { return; }
    let sp = dinfo_func_subprogram(f);
    var s: u8[>..] = [];
    s.append("remark: ");
    if sp < 0 { s.append("<unknown>:0:0"); }
    else {
        let file = di_slot(sp, "file");
        if file < 0 { s.append("<unknown>"); } else { s.append(di_str(file, "filename")); }
        let line = di_int(sp, "scopeLine");
        s.append(str(":", line, ":0"));
    }
    s.append(": ");
    s.append(msg);
    s.push('\n');
    errbuf.append(s);
}
// ore::NV of an InstructionCost
fn pi_cost_str(c: i64) -> u8[>..] {
    var r: u8[>..] = [];
    if c >= TTI_INVALID { r.append("Invalid"); } else { r.append(str(c)); }
    return r;
}

fn pi_has(xs: const i32[:], x: i32) -> bool { for y in xs { if y == x { return true; } } return false; }

// cl::opt<float>
fn pi_flag_f32(name: const u8[:], dflt: f32) -> f32 {
    if !flag_given(name) { return dflt; }
    // a decimal number: digits, an optional fraction and exponent
    let t = flag_str(name);
    var k: i64 = 0;
    var neg = false;
    if k < t.len && (t[k] == '-' || t[k] == '+') { neg = t[k] == '-'; k++; }
    var v: f64 = 0.0;
    var any = false;
    while k < t.len && t[k] >= '0' && t[k] <= '9' { v = v * 10.0 + ((t[k] - '0') as f64); k++; any = true; }
    if k < t.len && t[k] == '.' {
        k++;
        var sc: f64 = 0.1;
        while k < t.len && t[k] >= '0' && t[k] <= '9' { v = v + ((t[k] - '0') as f64) * sc; sc = sc * 0.1; k++; any = true; }
    }
    if k < t.len && (t[k] == 'e' || t[k] == 'E') {
        k++;
        var eneg = false;
        if k < t.len && (t[k] == '-' || t[k] == '+') { eneg = t[k] == '-'; k++; }
        var e: i64 = 0;
        while k < t.len && t[k] >= '0' && t[k] <= '9' { e = e * 10 + (t[k] - '0') as i64; k++; }
        for j in e { if eneg { v = v / 10.0; } else { v = v * 10.0; } }
    }
    if !any || k != t.len { fatal(str("opt: invalid floating-point value '", t, "' for -", name)); }
    return (if neg { -v } else { v }) as f32;
}

// ---------------------------------------------------------------------------------------------
// computeBBInlineCost(BB, TTI)

fn pi_intrinsic_cost(i: i32) -> i64 {
    let id = inst_iid(i);
    if tti_kind != TTI_X86 { return base_intrinsic_cost(id, vals[i].ty); }
    let m = ica_mark();
    let mm = mk_mark();
    let ic = ica_new(id as i64, vals[i].ty, inst_fmf(i), -1, TTI_INVALID);
    for k in cb_nargs(i) { ica_add_type(ic, vals[cb_arg(i, k)].ty); }
    let r = x86_intrinsic_cost(ic, TCK_SIZE_AND_LATENCY);
    ica_release(m);
    mk_release(mm);
    return r;
}

fn pi_gep_all_zero_indices(g: i32) -> bool {
    for k in 1..nops(g) {
        let x = op(g, k);
        if vals[x].kind != VK_CINT || ty_is_vector(vals[x].ty) || !ap_is_zero(ci_ap(x)) { return false; }
    }
    return true;
}

fn pi_bb_inline_cost(bb: i32) -> i64 {
    var cost: i64 = 0;
    var i = block_first(bb);
    while i >= 0 {
        let o = iop(i);
        let next = inst_next(i);
        if o == OP_BITCAST || o == OP_PTRTOINT || o == OP_INTTOPTR || o == OP_ALLOCA || o == OP_PHI { i = next; continue; }
        if o == OP_GEP && pi_gep_all_zero_indices(i) { i = next; continue; }
        let id = inst_iid(i);
        if id == IID_lifetime_start || id == IID_lifetime_end { i = next; continue; }
        if o == OP_CALL && id != 0 { cost = tc_add(cost, pi_intrinsic_cost(i)); i = next; continue; }
        if o == OP_CALL || o == OP_INVOKE { cost = tc_add(cost, get_callsite_cost(i)); i = next; continue; }
        if o == OP_SWITCH { cost = tc_add(cost, (sw_ncases(i) + 1) * PI_INSTR_COST); i = next; continue; }
        cost = tc_add(cost, PI_INSTR_COST);
        i = next;
    }
    return cost;
}

// ---------------------------------------------------------------------------------------------
// FunctionOutliningInfo (of the original function; mapped to the clone by the cloner) and
// FunctionOutliningMultiRegionInfo

var pi_entries: i32[>..<];
var pi_ret: i32 = -1;
var pi_nonret: i32 = -1;
var pi_ret_preds: i32[>..<];

var pi_ri_start: i64[>..<];   // ORI: Region (in pi_ri_pool), EntryBlock, ExitBlock, ReturnBlock
var pi_ri_len: i64[>..<];
var pi_ri_pool: i32[>..<];
var pi_ri_entry: i32[>..<];
var pi_ri_exit: i32[>..<];
var pi_ri_ret: i32[>..<];

fn pi_is_successor(succ: i32, bb: i32) -> bool { for k in block_nsucc(bb) { if block_succ(bb, k) == succ { return true; } } return false; }
fn pi_is_return_block(bb: i32) -> bool { iop(block_terminator(bb)) == OP_RET }

// HasNonEntryPred: the lambda captures the Entries set by value, so the blocks peeled later are not in it
var pi_entries0: i32[>..<];
fn pi_has_non_entry_pred(bb: i32) -> bool {
    var r = false;
    each_pred(bb) { p => if !pi_has(pi_entries0, p) { r = true; } };
    return r;
}

// computeOutliningInfo(F): false = no candidate
fn pi_compute_outlining_info(f: i32) -> bool {
    pi_entries.clear(); pi_ret_preds.clear(); pi_ret = -1; pi_nonret = -1;
    let entry = func_entry(f);
    if iop(block_terminator(entry)) != OP_CONDBR { return false; }
    let max_blocks = flag_int("max-num-inline-blocks", 5);
    var cur = entry;
    var found = false;
    loop {
        if pi_entries.len + 1 >= max_blocks { break; }
        if block_nsucc(cur) != 2 { break; }
        let s1 = block_succ(cur, 0);
        let s2 = block_succ(cur, 1);
        var rb: i32 = -1;
        var nrb: i32 = -1;
        if pi_is_return_block(s1) { rb = s1; nrb = s2; } else if pi_is_return_block(s2) { rb = s2; nrb = s1; }
        if rb >= 0 {
            pi_entries.push(cur);
            pi_ret = rb;
            pi_nonret = nrb;
            found = true;
            break;
        }
        var comm: i32 = -1;
        var other: i32 = -1;
        if pi_is_successor(s1, s2) { comm = s1; other = s2; } else if pi_is_successor(s2, s1) { comm = s2; other = s1; }
        if comm < 0 { break; }
        pi_entries.push(cur);
        cur = other;
    }
    if !found { return false; }
    pi_entries0.clear();
    for e in pi_entries { pi_entries0.push(e); }
    // CheckAndNormalizeCandidate
    for e in pi_entries {
        for k in block_nsucc(e) {
            let s = block_succ(e, k);
            if pi_has(pi_entries, s) { continue; }
            if s == pi_ret { pi_ret_preds.push(e); }
            else if s != pi_nonret { return false; }
        }
        if pi_has_non_entry_pred(e) { return false; }
    }
    // peel dominating blocks off the outlining region
    while pi_entries.len + 1 < max_blocks {
        let cand = pi_nonret;
        if block_nsucc(cand) != 2 { break; }
        if pi_has_non_entry_pred(cand) { break; }
        let s1 = block_succ(cand, 0);
        let s2 = block_succ(cand, 1);
        var rb: i32 = -1;
        var nrb: i32 = -1;
        if pi_is_return_block(s1) { rb = s1; nrb = s2; } else if pi_is_return_block(s2) { rb = s2; nrb = s1; }
        if rb < 0 || rb != pi_ret { break; }
        if single_pred(nrb) != cand { break; }
        pi_entries.push(cand);
        pi_nonret = nrb;
        pi_ret_preds.push(cand);
    }
    return true;
}

// computeOutliningColdRegionsInfo(F, ORE): false = no cold candidate
fn pi_compute_cold_regions_info(f: i32) -> bool {
    pi_ri_start.clear(); pi_ri_len.clear(); pi_ri_pool.clear(); pi_ri_entry.clear(); pi_ri_exit.clear(); pi_ri_ret.clear();
    let entry = func_entry(f);
    dt_get(f, DT_DOM);
    li_get(f);
    bpi_get(f);
    pi_bfi_query(f);
    bfi_get(f);
    if !psi_has_instrumentation_profile() { return false; }
    tti_init_function(f, globs[glob_of(f)].module);
    var overall: i64 = 0;
    var bb = func_first_block(f);
    while bb >= 0 { overall = tc_add(overall, pi_bb_inline_cost(bb)); bb = block_next(bb); }
    // OverallFunctionCost.map(Cost * MinRegionSizeRatio): map hands the lambda the raw fixed-point value (4 x the
    // cost; InstructionCost::CostGranularity) and the result is a cost again
    let min_region_cost: i64 = if overall >= TTI_INVALID { overall } else { (((overall * 4) as f32) * pi_flag_f32("min-region-size-ratio", 0.1)) as i64 };
    let min_exec = flag_int("min-block-execution", 100);
    let min_prob = bp_from_ratio(((pi_flag_f32("cold-branch-ratio", 0.1) * (min_exec as f32)) as i64) as u64, min_exec as u64);
    let skip_cost = flag_bool("skip-partial-inlining-cost-analysis", false);
    var found = false;
    var dfs: i32[>..<] = [entry];
    var visited: i32[>..<] = [entry];
    var dom: i32[>..<] = [];
    var wl: i32[>..<] = [];
    while dfs.len > 0 {
        let this_bb = dfs.pop();
        let okc, cnt = bfi_block_profile_count(this_bb);
        if (okc && psi_is_cold_count(cnt)) || (if okc { cnt } else { 0 }) < (min_exec as u64) { continue; }
        for k in block_nsucc(this_bb) {
            let si = block_succ(this_bb, k);
            if pi_has(visited, si) { continue; }
            visited.push(si);
            dfs.push(si);
            if bpi_edge_prob_to(this_bb, si) > min_prob { continue; }
            // DT.getDescendants(SI)
            dom.clear(); wl.clear();
            if dt_has_node(DT_DOM, si) { wl.push(si); }
            while wl.len > 0 {
                let n = wl.pop();
                dom.push(n);
                var c = dt_first_child(f, DT_DOM, n);
                while c >= 0 { wl.push(c); c = dt_next_sibling(DT_DOM, c); }
            }
            if pred_count(dom[0]) != 1 { continue; }
            // IsSingleExit
            var exit_block: i32 = -1;
            var multi = false;
            for b in dom {
                for j in block_nsucc(b) {
                    if !pi_has(dom, block_succ(b, j)) {
                        if exit_block >= 0 {
                            pi_remark_inst(PI_REM_MISSED, block_first(block_succ(b, j)),
                                           str("Region dominated by ", val_name(dom[0]), " has more than one region exit edge."));
                            multi = true;
                            break;
                        }
                        exit_block = b;
                    }
                }
                if multi { break; }
            }
            if multi || exit_block < 0 { continue; }
            var region_cost: i64 = 0;
            for b in dom { region_cost = tc_add(region_cost, pi_bb_inline_cost(b)); }
            if !skip_cost && region_cost < min_region_cost {
                pi_remark_inst(PI_REM_ANALYSIS, block_first(si), str(val_name(f), " inline cost-savings smaller than ", pi_cost_str(min_region_cost)));
                continue;
            }
            for b in dom { if !pi_has(visited, b) { visited.push(b); } }
            pi_ri_start.push(pi_ri_pool.len);
            pi_ri_len.push(dom.len);
            for b in dom { pi_ri_pool.push(b); }
            pi_ri_entry.push(dom[0]);
            pi_ri_exit.push(exit_block);
            pi_ri_ret.push(cu_single_succ(exit_block));
            found = true;
        }
    }
    return found;
}

// hasProfileData(F, OI) (the cloned OI's entries)
fn pi_has_profile_data(f: i32) -> bool {
    if fn_has_profile_data(f) { return true; }
    for e in pi_entries {
        let t = block_terminator(e);
        if iop(t) == OP_CONDBR && pd_has_branch_weights(t) { return true; }
    }
    return false;
}

// ---------------------------------------------------------------------------------------------
// FunctionCloner

var pi_orig: i32 = -1;
var pi_cloned: i32 = -1;
var pi_single: bool = false;         // ClonedOI (else ClonedOMRI)
var pi_out_fn: i32[>..<];            // OutlinedFunctions
var pi_out_bb: i32[>..<];
var pi_inlined: bool = false;        // IsFunctionInlined
var pi_region_cost: i64 = 0;         // OutlinedRegionCost

// CloneFunction(F, VMap): the k-th block of the clone is the clone of F's k-th block
fn pi_clone_function(f: i32) -> i32 {
    let g = glob_of(f);
    let m = globs[g].module;
    cur_module = m;
    let mark = vmm_mark();
    fm_vm = vmm_new();
    hm_clear(fm_inprog);
    var fname: u8[>..] = [];
    fname.append(val_name(f));
    let nf = au_create_function(fname, globs[g].vty);
    let ng = glob_of(nf);
    globs[ng].linkage = globs[g].linkage;
    globs[ng].addrspace = globs[g].addrspace;
    for k in func_nargs(f) {
        let oa = func_arg(f, k);
        let na = func_arg(nf, k);
        if vals[oa].name >= 0 { set_name(na, val_name(oa)); }
        vmm_set(fm_vm, oa, na);
    }
    // copyAttributesFrom (GlobalValue, GlobalObject, Function: personality / prefix / prologue)
    ig_fn_copy_attributes_from(nf, f);
    globs[ng].is_decl = 0;
    fm_sp = func_get_md_fs(f, 0);
    var bb = func_first_block(f);
    while bb >= 0 {
        let cbb = clone_basic_block(bb, fm_vm, "", nf, false);
        vmm_set(fm_vm, bb, cbb);
        if sc_block_address_taken(bb) { pi_not_ported("cloning a function whose block addresses are taken"); }
        bb = block_next(bb);
    }
    for k in globs[g].nmd { fm_map(md_att[globs[g].md + 2 * k + 1]); }
    var cb = func_first_block(nf);
    while cb >= 0 {
        var i = block_first(cb);
        while i >= 0 { fm_premap_inst(i); i = inst_next(i); }
        cb = block_next(cb);
    }
    for k in globs[g].nmd {
        let kind = md_att[globs[g].md + 2 * k];
        let node = md_att[globs[g].md + 2 * k + 1];
        glob_add_md(nf, kind, fm_map(node));
    }
    cb = func_first_block(nf);
    while cb >= 0 {
        var i = block_first(cb);
        while i >= 0 {
            remap_instruction(i, fm_vm, 0);
            remap_dbg_record_range(i, fm_vm, 0);
            i = inst_next(i);
        }
        cb = block_next(cb);
    }
    fm_cleanup_retained_nodes(func_get_md_fs(nf, 0));
    vmm_release(mark);
    func_update_iid(nf);
    return nf;
}

// VMap[BB] for a block of the original function
var pi_map_from: i32[>..<];
var pi_map_to: i32[>..<];
fn pi_map(bb: i32) -> i32 {
    if bb < 0 { return -1; }
    for k in pi_map_from.len { if pi_map_from[k] == bb { return pi_map_to[k]; } }
    fatal("internal: PartialInlining: block not in the clone map");
    return -1;
}

// FunctionCloner(F, OI) / FunctionCloner(F, OMRI)
fn pi_cloner_init(f: i32, single: bool) {
    pi_orig = f;
    pi_single = single;
    pi_out_fn.clear(); pi_out_bb.clear();
    pi_inlined = false;
    pi_region_cost = 0;
    pi_cloned = pi_clone_function(f);
    pi_map_from.clear(); pi_map_to.clear();
    var a = func_first_block(f);
    var b = func_first_block(pi_cloned);
    while a >= 0 { pi_map_from.push(a); pi_map_to.push(b); a = block_next(a); b = block_next(b); }
    if single {
        pi_ret = pi_map(pi_ret);
        pi_nonret = pi_map(pi_nonret);
        for k in pi_entries.len { pi_entries[k] = pi_map(pi_entries[k]); }
        for k in pi_ret_preds.len { pi_ret_preds[k] = pi_map(pi_ret_preds[k]); }
    } else {
        for k in pi_ri_pool.len { pi_ri_pool[k] = pi_map(pi_ri_pool[k]); }
        for k in pi_ri_entry.len {
            pi_ri_entry[k] = pi_map(pi_ri_entry[k]);
            pi_ri_exit[k] = pi_map(pi_ri_exit[k]);
            pi_ri_ret[k] = pi_map(pi_ri_ret[k]);
        }
    }
    ig_rauw(f, pi_cloned);
}

// ~FunctionCloner
fn pi_cloner_done() {
    ig_rauw(pi_cloned, pi_orig);
    bfi_invalidate(pi_cloned);
    bpi_invalidate(pi_cloned);
    dt_invalidate(pi_cloned, DT_DOM);
    dt_invalidate(pi_cloned, DT_POST);
    li_invalidate(pi_cloned);
    func_erase_from_parent(pi_cloned);
    if !pi_inlined {
        for fo in pi_out_fn { func_erase_from_parent(fo); }
    }
    pi_cloned = -1;
}

// normalizeReturnBlock()
fn pi_normalize_return_block() {
    let pre = pi_ret;
    let first = block_first(pre);
    if first < 0 || iop(first) != OP_PHI { return; }
    let npreds = pi_ret_preds.len;
    if phi_nincoming(first) <= npreds + 1 { return; }
    // splitBasicBlock(getFirstNonPHIIt()): the iterator has the head bit
    pi_ret = split_block_head(pre, first_non_phi(pre), "");
    var dead: i32[>..<] = [];
    var i = block_first(pre);
    while i >= 0 && iop(i) == OP_PHI {
        let old = i;
        let rp = create_inst(OP_PHI, vals[old].ty, []);
        inst_insert_before(rp, first_non_phi(pi_ret));
        rauw(old, rp);
        phi_add_incoming(rp, old, pre);
        for e in pi_ret_preds {
            phi_add_incoming(rp, phi_value_for_block(old, e), e);
            phi_remove_incoming(old, phi_block_index(old, e));
        }
        // the old phi may have become trivial
        var same = true;
        for k in 1..phi_nincoming(old) { if op(old, k) != op(old, 0) { same = false; } }
        if same {
            rauw(old, op(old, 0));
            dead.push(old);
        }
        i = inst_next(i);
    }
    for d in dead { inst_erase_from_parent(d); }
    for e in pi_ret_preds {
        let t = block_terminator(e);
        for k in nops(t) { if op(t, k) == pre { set_op(t, k, pi_ret); } }
    }
}

// getOneCallSiteTo(F)->getParent()
fn pi_one_call_site_to(f: i32) -> i32 {
    let u = first_use(f);
    let us = uses[u].user;
    if !(is_inst(us) && (iop(us) == OP_CALL || iop(us) == OP_INVOKE)) { fatal("internal: PartialInlining: all uses must be calls"); }
    return us;
}

// The ClonedFuncBFI values read by getOutliningCallBBRelativeFreq (BFI keeps one function at a time)
var pi_cl_entry_freq: u64 = 0;
var pi_cl_call_freq: u64 = 0;

fn pi_clone_analyses() {
    dt_invalidate(pi_cloned, DT_DOM);
    dt_get(pi_cloned, DT_DOM);
    li_invalidate(pi_cloned);
    li_get(pi_cloned);
    bpi_invalidate(pi_cloned);
    bpi_get(pi_cloned);
    bfi_invalidate(pi_cloned);
    bfi_get(pi_cloned);
}

// doMultiRegionFunctionOutlining()
fn pi_do_multi_region_outlining() -> bool {
    if pi_ri_start.len == 0 { return false; }
    pi_clone_analyses();
    tti_init_function(pi_cloned, globs[glob_of(pi_cloned)].module);
    ceac_init(pi_cloned);
    // Inputs, Outputs and Sinks live across the regions
    var ins: i32[>..<] = [];
    var outs: i32[>..<] = [];
    var region: i32[>..<] = [];
    let force_live_exit = flag_bool("pi-force-live-exit-outline", false);
    for r in pi_ri_start.len {
        region.clear();
        for j in pi_ri_len[r] { region.push(pi_ri_pool[pi_ri_start[r] + j]); }
        var cost: i64 = 0;
        for b in region { cost = tc_add(cost, pi_bb_inline_cost(b)); }
        dt_get(pi_cloned, DT_DOM);
        bfi_get(pi_cloned);
        ce_init(region, true, false, true, false, false, false, -1, "", false, false);
        ce_sink.clear();
        ce_find_inputs_outputs(ins, outs);
        if outs.len > 0 && !force_live_exit { continue; }
        var ci: i32[>..<] = [];
        var co: i32[>..<] = [];
        let fo = ce_extract_code_region(ci, co);
        if fo < 0 {
            pi_remark_inst(PI_REM_MISSED, block_first(region[0]), str("Failed to extract region at block ", val_name(region[0])));
            continue;
        }
        let ocs = pi_one_call_site_to(fo);
        pi_out_fn.push(fo);
        pi_out_bb.push(inst_parent(ocs));
        pi_region_cost = tc_add(pi_region_cost, cost);
        if flag_bool("pi-mark-coldcc", false) {
            globs[glob_of(fo)].cc = 9;
            insts[inst_of(ocs)].cc = 9;
        }
    }
    return pi_out_fn.len > 0;
}

// doSingleRegionFunctionOutlining()
fn pi_do_single_region_outlining() -> i32 {
    pi_clone_analyses();
    tti_init_function(pi_cloned, globs[glob_of(pi_cloned)].module);
    var to_extract: i32[>..<] = [pi_nonret];
    pi_region_cost = tc_add(pi_region_cost, pi_bb_inline_cost(pi_nonret));
    // depth_first(&ClonedFunc->getEntryBlock())
    var seen: i32[>..<] = [];
    var st_n: i32[>..<] = [];
    var st_i: i64[>..<] = [];
    let entry = func_entry(pi_cloned);
    seen.push(entry);
    st_n.push(entry); st_i.push(0);
    var order: i32[>..<] = [entry];
    while st_n.len > 0 {
        let top = st_n.len - 1;
        let n = st_n[top];
        if st_i[top] < block_nsucc(n) {
            let c = block_succ(n, st_i[top]);
            st_i[top] += 1;
            if !pi_has(seen, c) { seen.push(c); st_n.push(c); st_i.push(0); order.push(c); }
            continue;
        }
        st_n.pop(); st_i.pop();
    }
    for b in order {
        if b == pi_ret || pi_has(pi_entries, b) || b == pi_nonret { continue; }
        to_extract.push(b);
        pi_region_cost = tc_add(pi_region_cost, pi_bb_inline_cost(b));
    }
    ceac_init(pi_cloned);
    dt_get(pi_cloned, DT_DOM);
    bfi_get(pi_cloned);
    ce_init(to_extract, true, false, true, false, true, false, -1, "", false, false);
    var ci: i32[>..<] = [];
    var co: i32[>..<] = [];
    let fo = ce_extract_code_region(ci, co);
    if fo >= 0 {
        let ocs = pi_one_call_site_to(fo);
        pi_out_fn.push(fo);
        pi_out_bb.push(inst_parent(ocs));
        // ClonedFuncBFI, read later by getOutliningCallBBRelativeFreq
        pi_cl_entry_freq = bfi_freq(func_entry(pi_cloned));
        pi_cl_call_freq = bfi_freq(inst_parent(ocs));
    } else {
        pi_remark_inst(PI_REM_MISSED, block_first(to_extract[0]), str("Failed to extract region at block ", val_name(to_extract[0])));
    }
    return fo;
}

// ---------------------------------------------------------------------------------------------
// PartialInlinerImpl

var pi_num_partial_inlining: i64 = 0;

// LLVM's FAM keeps a function's BlockFrequencyInfo from its first query until the end of the pass, also after
// partial inlining changed the function: a block the inlining created gets frequency 0, the others keep theirs.
// Goose's BFI keeps one function at a time and recomputes, so the frequencies of a queried function are saved
// before the first inlining into it, and a later query of the caller's BFI (getInlineCost's call-site
// frequencies) overwrites the recomputed result with them. With a profile summary getInlineCost and
// computeCallsiteToProfCountMap also read other functions' BFI in between (evicting the emulation), so a query
// of a stale function's BFI fails loudly there.
var pi_bfi_seen: i32[>..<];
var pi_bfi_stale: i32[>..<];
var pi_snap_fn: i32[>..<];
var pi_snap_bb: i32[>..<];
var pi_snap_freq: u64[>..<];
fn pi_bfi_query(f: i32) {
    if pi_has(pi_bfi_stale, f) && psi_has_summary {
        pi_not_ported("BlockFrequencyInfo of a function changed by an earlier partial inlining, with a profile summary (LLVM reuses its stale cached result)");
    }
    if !pi_has(pi_bfi_seen, f) { pi_bfi_seen.push(f); }
}
// before inlining into caller: save its BFI if it was queried and is not stale yet
fn pi_bfi_before_change(caller: i32) {
    if !pi_has(pi_bfi_seen, caller) || pi_has(pi_bfi_stale, caller) { return; }
    bfi_get(caller);
    var b = func_first_block(caller);
    while b >= 0 { pi_snap_fn.push(caller); pi_snap_bb.push(b); pi_snap_freq.push(bfi_freq(b)); b = block_next(b); }
    pi_bfi_stale.push(caller);
}
// make the BFI of a stale function the saved one
fn pi_bfi_emulate_stale(f: i32) {
    if !pi_has(pi_bfi_stale, f) { return; }
    bfi_get(f);
    var b = func_first_block(f);
    while b >= 0 {
        var fr: u64 = 0;
        for k in pi_snap_fn.len { if pi_snap_fn[k] == f && pi_snap_bb[k] == b { fr = pi_snap_freq[k]; } }
        bfi_set_freq(b, fr);
        b = block_next(b);
    }
}

fn pi_is_limit_reached() -> bool {
    let mx = flag_int("max-partial-inlining", -1);
    return mx != -1 && pi_num_partial_inlining >= mx;
}

// getOutliningCallBBRelativeFreq(Cloner)
fn pi_outlining_call_bb_relative_freq() -> u32 {
    var call_freq = pi_cl_call_freq;
    let entry_freq = pi_cl_entry_freq;
    if call_freq > entry_freq { call_freq = entry_freq; }
    var rel = bp_get(call_freq, entry_freq);
    if pi_has_profile_data(pi_orig) { return rel; }
    if rel < bp_from_ratio(45, 100) { return rel; }
    let pct = bp_from_ratio(flag_int("outline-region-freq-percent", 75) as u64, 100);
    if pct > rel { rel = pct; }
    return rel;
}

// computeOutliningCosts(Cloner): (OutliningFuncCallCost, OutliningRuntimeOverhead)
fn pi_compute_outlining_costs() -> i64, i64 {
    var call_cost: i64 = 0;
    var fn_cost: i64 = 0;
    for k in pi_out_fn.len {
        let fo = pi_out_fn[k];
        tti_init_function(fo, globs[glob_of(fo)].module);
        call_cost = tc_add(call_cost, pi_bb_inline_cost(pi_out_bb[k]));
        var b = func_first_block(fo);
        while b >= 0 { fn_cost = tc_add(fn_cost, pi_bb_inline_cost(b)); b = block_next(b); }
    }
    fn_cost = fn_cost - 2 * PI_INSTR_COST * pi_out_fn.len;
    let overhead = call_cost + (fn_cost - pi_region_cost) + flag_int("partial-inlining-extra-penalty", 0);
    return call_cost, overhead;
}

// shouldPartialInline(CB, Cloner, WeightedOutliningRcost, ORE)
fn pi_should_partial_inline(cb: i32, weighted_rcost: u64) -> bool {
    let callee = called_function(cb);
    if flag_bool("skip-partial-inlining-cost-analysis", false) {
        let ok, why = is_inline_viable(callee);
        return ok;
    }
    tti_init_function(callee, globs[glob_of(callee)].module);
    let caller = inst_func(cb);
    var p = get_inline_params();
    // getInlineCost gets the ORE when missed remarks are on: ComputeFullInlineCost
    if pi_remarks_on(PI_REM_MISSED) { p.compute_full = true; }
    // the analysis (InlineCostCallAnalyzer::updateThreshold at its start) asks for the caller's BFI unless an
    // attribute decides
    let ad, adwhy = get_attribute_based_inlining_decision(cb, callee);
    if ad == 0 && !flag_bool("inline-all-viable-calls", false) {
        pi_bfi_query(caller);
        pi_bfi_emulate_stale(caller);
    }
    let ic = get_inline_cost(cb, callee, p, true, true);
    let on = val_name(pi_orig);
    let cn = val_name(caller);
    if icost_is_always(ic) {
        pi_remark_inst(PI_REM_ANALYSIS, cb, str(on, " should always be fully inlined, not partially"));
        return false;
    }
    if icost_is_never(ic) {
        pi_remark_inst(PI_REM_MISSED, cb, str(on, " not partially inlined into ", cn, " because it should never be inlined (cost=never)"));
        return false;
    }
    if !icost_bool(ic) {
        pi_remark_inst(PI_REM_ANALYSIS, cb, str(on, " not partially inlined into ", cn, " because too costly to inline (cost=",
                       ic.cost, ", threshold=", icost_delta(ic) + ic.cost, ")"));
        return false;
    }
    let savings = get_callsite_cost(cb);
    if (savings as! u64) < weighted_rcost {
        pi_remark_inst(PI_REM_ANALYSIS, cb, str(on, " not partially inlined into ", cn, " runtime overhead (overhead=",
                       (weighted_rcost & 0xFFFFFFFF), ", savings=", ((savings as! u64) & 0xFFFFFFFF), ") of making the outlined call is too high"));
        return false;
    }
    pi_remark_inst(PI_REM_ANALYSIS, cb, str(on, " can be partially inlined into ", cn, " with cost=", ic.cost, " (threshold=",
                   icost_delta(ic) + ic.cost, ")"));
    return true;
}

// tryPartialInline(Cloner)
fn pi_try_partial_inline() -> bool {
    if pi_out_fn.len == 0 { return false; }
    let size_cost, rcost = pi_compute_outlining_costs();
    let rel: u32 = if pi_single { pi_outlining_call_bb_relative_freq() } else { 0 };
    let weighted = bp_scale(rel, rcost as! u64);
    if !flag_bool("skip-partial-inlining-cost-analysis", false) && pi_region_cost < size_cost {
        // at getOneDebugLoc(ClonedFunc)
        let cs = pi_one_call_site_to(pi_cloned);
        if pi_remarks_on(PI_REM_ANALYSIS) {
            pi_remark_at(inst_get_md(cs, MDK_DBG), str(val_name(pi_orig), " not partially inlined into callers (Original Size = ",
                         pi_cost_str(pi_region_cost), ", Size of call sequence to outlined function = ", pi_cost_str(size_cost), ")"));
        }
        return false;
    }
    if first_use(pi_orig) >= 0 { fatal("internal: PartialInlining: F's users should all be replaced"); }
    var users: i32[>..<] = [];
    var u = first_use(pi_cloned);
    while u >= 0 { users.push(uses[u].user); u = use_next(u); }
    let has_count, entry_count = fn_entry_count(pi_orig);
    var site_counts: u64[>..<] = [];
    if has_count {
        // computeCallsiteToProfCountMap
        for us in users {
            if !(is_inst(us) && (iop(us) == OP_CALL || iop(us) == OP_INVOKE)) { fatal("internal: PartialInlining: all uses must be calls"); }
            pi_bfi_query(inst_func(us));
            let ok, c = bfi_block_profile_count(inst_parent(us));
            site_counts.push(if ok { c } else { 0 });
        }
    }
    var count_v: u64 = if has_count { entry_count } else { 0 };
    var any = false;
    for k in users.len {
        let cb = users[k];
        if !(is_inst(cb) && (iop(cb) == OP_CALL || iop(cb) == OP_INVOKE)) { fatal("internal: PartialInlining: all uses must be calls"); }
        if pi_is_limit_reached() { continue; }
        if !pi_should_partial_inline(cb, weighted) { continue; }
        let caller = inst_func(cb);
        // the remark is built before inlining (the call site goes away)
        let rdl = inst_get_md(cb, MDK_DBG);
        let rmsg = str(val_name(pi_orig), " partially inlined into ", val_name(caller));
        pi_bfi_before_change(caller);
        if_forward_varargs_to = if pi_single { pi_out_fn[pi_out_fn.len - 1] } else { -1 };
        let ok = inline_function(cb, false, true, true, true, false, -1);
        if_forward_varargs_to = -1;
        bfi_invalidate(caller);
        bpi_invalidate(caller);
        dt_invalidate(caller, DT_DOM);
        dt_invalidate(caller, DT_POST);
        li_invalidate(caller);
        if !ok { continue; }
        if pi_remarks_on(PI_REM_PASSED) { pi_remark_at(rdl, rmsg); }
        if count_v != 0 && has_count {
            let sc = site_counts[k];
            count_v -= if count_v < sc { count_v } else { sc };
        }
        any = true;
        pi_num_partial_inlining += 1;
    }
    if any {
        pi_inlined = true;
        if has_count { fn_set_entry_count(pi_orig, count_v); }
        pi_remark_fn(PI_REM_PASSED, pi_orig, "Partially inlined into at least one caller");
    }
    return any;
}

// unswitchFunction(F): (changed, the outlined function to revisit or -1)
fn pi_unswitch_function(f: i32) -> bool, i32 {
    if sc_has_address_taken(f) { return false, -1; }
    if func_has_fn_attr(f, AK_AlwaysInline) { return false, -1; }
    if func_has_fn_attr(f, AK_NoInline) { return false, -1; }
    if psi_is_function_entry_cold(f) { return false, -1; }
    if first_use(f) < 0 { return false, -1; }
    if psi_has_summary && fn_has_profile_data(f) && !flag_bool("disable-mr-partial-inlining", false) {
        if pi_compute_cold_regions_info(f) {
            pi_cloner_init(f, false);
            let did = pi_do_multi_region_outlining();
            if did && pi_try_partial_inline() { pi_cloner_done(); return true, -1; }
            pi_cloner_done();
        }
    }
    if !pi_compute_outlining_info(f) { return false, -1; }
    pi_cloner_init(f, true);
    pi_normalize_return_block();
    let fo = pi_do_single_region_outlining();
    if fo < 0 { pi_cloner_done(); return false, -1; }
    if pi_try_partial_inline() { pi_cloner_done(); return true, fo; }
    pi_cloner_done();
    return false, -1;
}

// PartialInlinerPass::run(M)
fn partial_inliner_run(m: i32) -> u32 {
    if flag_bool("disable-partial-inlining", false) { return PA_ALL; }
    psi_get(m);
    pi_num_partial_inlining = 0;
    pi_bfi_seen.clear();
    pi_bfi_stale.clear();
    pi_snap_fn.clear(); pi_snap_bb.clear(); pi_snap_freq.clear();
    var wl: i32[>..<] = [];
    var f = modules[m].first_func;
    while f >= 0 {
        if first_use(f) >= 0 && !func_is_decl(f) { wl.push(f); }
        f = globs[glob_of(f)].next;
    }
    var changed = false;
    while wl.len > 0 {
        let cur = wl.pop();
        if first_use(cur) < 0 { continue; }
        let ch, fo = pi_unswitch_function(cur);
        if fo >= 0 { wl.push(fo); }
        if ch { changed = true; }
    }
    return if changed { PA_NONE } else { PA_ALL };
}
