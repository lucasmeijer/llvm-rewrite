// chr: ControlHeightReduction (the `chr` function pass). Port of
// llvm/lib/Transforms/Instrumentation/ControlHeightReduction.cpp (shouldApply, CHRScope: appendable / append /
// addSub / split, isHoistable, getBaseValues, checkHoistValue, extractBranchProbabilities, checkBias,
// checkBiasedBranch / Select, getBranchInsertPoint, CHR::findScope / findScopes / checkScopeHoistable,
// getCHRConditionValuesForRegion, shouldSplit, getSelectsInScope, splitScopes / splitScope,
// classifyBiasedScopes, filterScopes, setCHRRegions, sortScopes, hoistValue, hoistScopeConditions,
// negateICmpIfUsedByBranchOrSelectOnly, insertTrivialPHIs, transformScopes, cloneScopeBlocks,
// createMergedBranch, fixupBranchesAndSelects, fixupBranch, fixupSelect, addToMergedCondition, run,
// ControlHeightReductionPass::run), with RegionBase::blocks() / elements() / getSubRegionNode / getDepth /
// replaceEntryRecursive (llvm/include/llvm/Analysis/RegionInfoImpl.h, RegionIterator.h) over regioninfo.goose's
// tree and SplitBlock's DominatorTree update (llvm/lib/Transforms/Utils/BasicBlockUtils.cpp).
// Optimization remarks are not emitted (-pass-remarks does not enable them for this pass). Not ported (fail
// loudly): -chr-module-list / -chr-function-list.
import std;
import ir;
import irutil;
import calls;
import instinfo;
import flags;
import gen_attrs;
import gen_iids;
import domtree;
import regioninfo;
import bpi;
import bfi;
import psi;
import profdata;
import poison;
import speculate;
import cfgutil;
import simplifycfg;
import clone_function;
import value_mapper;
import loopsimplify;
import sroa;
import instsimplify;

fn chr_np(what: const u8[:]) { fatal(str("opt: chr: ", what, " is not implemented yet in the Goose opt")); }

// ---------------------------------------------------------------------------------------------
// Regions

fn chr_rgn_parent(r: i32) -> i32 { rgns[r].parent }
fn chr_rgn_depth(r: i32) -> i64 { var d: i64 = 0; var x = rgns[r].parent; while x >= 0 { d++; x = rgns[x].parent; } return d; }
// the children of r in order
fn chr_rgn_children(r: i32, out: i32[>..<]&) {
    out.clear();
    var k: i64 = 0;
    while k < rgn_kids.len { if rgn_kids[k] == r { out.push(rgn_kids[k + 1]); } k += 2; }
}
// RegionBase::blocks(): df_iterator from the entry with the exit pre-marked visited
fn chr_rgn_blocks(r: i32, out: i32[>..<]&) {
    out.clear();
    var seen: i32[>..<] = [];
    let ex = rgns[r].exit;
    if ex >= 0 { seen.push(ex); }
    var stk_b: i32[>..<] = [];
    var stk_k: i64[>..<] = [];
    let en = rgns[r].entry;
    seen.push(en);
    out.push(en);
    stk_b.push(en); stk_k.push(0);
    while stk_b.len > 0 {
        let top = stk_b.len - 1;
        let b = stk_b[top];
        let t = block_terminator(b);
        let ns = if t >= 0 { term_nsucc(t) } else { 0 };
        let k = stk_k[top];
        if k >= ns { stk_b.pop(); stk_k.pop(); continue; }
        stk_k[top] = k + 1;
        let s = term_succ(t, k);
        if position(seen, s) >= 0 { continue; }
        seen.push(s);
        out.push(s);
        stk_b.push(s); stk_k.push(0);
    }
}
// getSubRegionNode(BB) of r: the child region whose entry is bb, or -1
fn chr_sub_region_node(r: i32, bb: i32) -> i32 {
    var x = rg_get_region_for(bb);
    if x < 0 || x == r { return -1; }
    while x >= 0 && rgns[x].parent != r { x = rgns[x].parent; }
    if x < 0 || rgns[x].entry != bb { return -1; }
    return x;
}
// getNode(BB): -(subregion + 2) or the block
fn chr_rnode(r: i32, bb: i32) -> i32 { let s = chr_sub_region_node(r, bb); if s >= 0 { -(s + 2) } else { bb } }
// the basic blocks of R->elements() that are not subregions, in the region-node DFS order
fn chr_rgn_element_blocks(r: i32, out: i32[>..<]&) {
    out.clear();
    var seen: i32[>..<] = [];
    var stk_n: i32[>..<] = [];
    var stk_k: i64[>..<] = [];
    let ex = rgns[r].exit;
    let first = chr_rnode(r, rgns[r].entry);
    seen.push(first);
    if first >= 0 { out.push(first); }
    stk_n.push(first); stk_k.push(0);
    while stk_n.len > 0 {
        let top = stk_n.len - 1;
        let n = stk_n[top];
        let k = stk_k[top];
        // the k-th successor node, or -1 when done (-2 = skip this successor)
        var nx: i32 = -1;
        var done = false;
        if n >= 0 {
            let t = block_terminator(n);
            let ns = if t >= 0 { term_nsucc(t) } else { 0 };
            if k >= ns { done = true; }
            else {
                let s = term_succ(t, k);
                nx = if s == ex { -2 - 1000000000 } else { chr_rnode(r, s) };
            }
        } else {
            let sr = -n - 2;
            if k >= 1 { done = true; }
            else {
                let s = rgns[sr].exit;
                nx = if s == ex || s < 0 { -2 - 1000000000 } else { chr_rnode(r, s) };
            }
        }
        if done { stk_n.pop(); stk_k.pop(); continue; }
        stk_k[top] = k + 1;
        if nx == -2 - 1000000000 { continue; }
        if position(seen, nx) >= 0 { continue; }
        seen.push(nx);
        if nx >= 0 { out.push(nx); }
        stk_n.push(nx); stk_k.push(0);
    }
}
// replaceEntryRecursive(NewEntry)
fn chr_replace_entry_recursive(r: i32, ne: i32) {
    let old = rgns[r].entry;
    var q: i32[>..<] = [];
    var kids: i32[>..<] = [];
    q.push(r);
    while q.len > 0 {
        let x = q.pop();
        rgns[x].entry = ne;
        chr_rgn_children(x, kids);
        for c in kids { if rgns[c].entry == old { q.push(c); } }
    }
}

// ---------------------------------------------------------------------------------------------
// Data: RegInfo records, CHRScopes, sets

// RegInfo: region, HasBranch, Selects (a run in ch_selpool)
var ch_ri_r: i32[>..<];
var ch_ri_br: bool[>..<];
var ch_ri_sat: i32[>..<];
var ch_ri_sn: i32[>..<];
var ch_selpool: i32[>..<];
fn ch_ri_new(r: i32, br: bool) -> i32 {
    ch_ri_r.push(r); ch_ri_br.push(br); ch_ri_sat.push(ch_selpool.len as i32); ch_ri_sn.push(0);
    return (ch_ri_r.len - 1) as i32;
}
fn ch_ri_sel(ri: i32, k: i64) -> i32 { ch_selpool[(ch_ri_sat[ri] as i64) + k] }
fn ch_ri_nsel(ri: i32) -> i64 { ch_ri_sn[ri] as i64 }

// CHRScope: RegInfos (run in ch_rpool), Subs (run in ch_spool), BranchInsertPoint, CHRRegions (run in ch_cpool)
var ch_sc_rat: i32[>..<];
var ch_sc_rn: i32[>..<];
var ch_sc_sat: i32[>..<];
var ch_sc_sn: i32[>..<];
var ch_sc_cat: i32[>..<];
var ch_sc_cn: i32[>..<];
var ch_sc_bip: i32[>..<];
var ch_sc_ntr: i64[>..<];   // sizes of TrueBiasedRegions, FalseBiasedRegions, TrueBiasedSelects, FalseBiasedSelects
var ch_sc_nfr: i64[>..<];
var ch_sc_nts: i64[>..<];
var ch_sc_nfs: i64[>..<];
var ch_rpool: i32[>..<];
var ch_spool: i32[>..<];
var ch_cpool: i32[>..<];

fn ch_scope_new() -> i32 {
    ch_sc_rat.push(ch_rpool.len as i32); ch_sc_rn.push(0);
    ch_sc_sat.push(ch_spool.len as i32); ch_sc_sn.push(0);
    ch_sc_cat.push(ch_cpool.len as i32); ch_sc_cn.push(0);
    ch_sc_bip.push(-1);
    ch_sc_ntr.push(0); ch_sc_nfr.push(0); ch_sc_nts.push(0); ch_sc_nfs.push(0);
    return (ch_sc_rat.len - 1) as i32;
}
fn ch_reg(s: i32, k: i64) -> i32 { ch_rpool[(ch_sc_rat[s] as i64) + k] }
fn ch_nreg(s: i32) -> i64 { ch_sc_rn[s] as i64 }
fn ch_sub(s: i32, k: i64) -> i32 { ch_spool[(ch_sc_sat[s] as i64) + k] }
fn ch_nsub(s: i32) -> i64 { ch_sc_sn[s] as i64 }
fn ch_creg(s: i32, k: i64) -> i32 { ch_cpool[(ch_sc_cat[s] as i64) + k] }
fn ch_ncreg(s: i32) -> i64 { ch_sc_cn[s] as i64 }
// append one RegInfo / Sub / CHRRegion (the run moves to the end of its pool unless it is already there)
fn ch_push_reg(s: i32, ri: i32) {
    let at = ch_sc_rat[s] as i64;
    let n = ch_sc_rn[s] as i64;
    if at + n != ch_rpool.len {
        let na = ch_rpool.len;
        for k in n { ch_rpool.push(ch_rpool[at + k]); }
        ch_sc_rat[s] = na as i32;
    }
    ch_rpool.push(ri);
    ch_sc_rn[s] += 1;
}
fn ch_push_sub(s: i32, x: i32) {
    let at = ch_sc_sat[s] as i64;
    let n = ch_sc_sn[s] as i64;
    if at + n != ch_spool.len {
        let na = ch_spool.len;
        for k in n { ch_spool.push(ch_spool[at + k]); }
        ch_sc_sat[s] = na as i32;
    }
    ch_spool.push(x);
    ch_sc_sn[s] += 1;
}
fn ch_push_creg(s: i32, ri: i32) {
    let at = ch_sc_cat[s] as i64;
    let n = ch_sc_cn[s] as i64;
    if at + n != ch_cpool.len {
        let na = ch_cpool.len;
        for k in n { ch_cpool.push(ch_cpool[at + k]); }
        ch_sc_cat[s] = na as i32;
    }
    ch_cpool.push(ri);
    ch_sc_cn[s] += 1;
}
// CHRScope(RegInfo RI)
fn ch_scope_of(ri: i32) -> i32 { let s = ch_scope_new(); ch_push_reg(s, ri); return s; }
fn ch_entry_block(s: i32) -> i32 { rgns[ch_ri_r[ch_reg(s, 0)]].entry }
fn ch_exit_block(s: i32) -> i32 { rgns[ch_ri_r[ch_reg(s, ch_nreg(s) - 1)]].exit }
fn ch_parent_region(s: i32) -> i32 { rgns[ch_ri_r[ch_reg(s, 0)]].parent }

// sets keyed (owner, id) with flag bits: per-scope TrueBiasedRegions 1, FalseBiasedRegions 2, TrueBiasedSelects 4,
// FalseBiasedSelects 8 (owner = scope); the globals with owner -1; Unhoistables sets 16 (owner = set id + 1000000);
// HoistedSet 32 (owner -2); TrivialPHIs 64 (owner -3)
var ch_sets = hm_new();
fn ch_key(o: i32, id: i32) -> u64 { hk2(o, id) }
fn ch_has(o: i32, id: i32, bit: i64) -> bool { (hm_get(ch_sets, ch_key(o, id), 0) & bit) != 0 }
fn ch_set(o: i32, id: i32, bit: i64) -> bool {
    let k = ch_key(o, id);
    let v = hm_get(ch_sets, k, 0);
    if (v & bit) != 0 { return false; }
    hm_put(ch_sets, k, v | bit);
    return true;
}
fn ch_unset(o: i32, id: i32, bit: i64) {
    let k = ch_key(o, id);
    let v = hm_get(ch_sets, k, 0);
    if (v & bit) != 0 { hm_put(ch_sets, k, v & ~bit); }
}
// BranchBiasMap / SelectBiasMap (by region / select id), DuplicationCount
var ch_bias = hm_new();
var ch_dup = hm_new();
// HoistStopMap: (scope, region) -> stop-set id; stop sets keyed (set id + 2000000, inst)
var ch_hsmap = hm_new();
var ch_next_set: i32 = 0;
fn ch_new_set() -> i32 { ch_next_set++; return ch_next_set; }
fn ch_uh_has(set: i32, i: i32) -> bool { set >= 0 && ch_has(set + 1000000, i, 16) }
fn ch_uh_add(set: i32, i: i32) { ch_set(set + 1000000, i, 16); }
fn ch_uh_del(set: i32, i: i32) { ch_unset(set + 1000000, i, 16); }
fn ch_hs_has(set: i32, i: i32) -> bool { ch_has(set + 2000000, i, 16) }
fn ch_hs_add(set: i32, i: i32) { ch_set(set + 2000000, i, 16); }

// ---------------------------------------------------------------------------------------------
// Hoistability

// isHoistableInstructionType
fn ch_hoistable_type(i: i32) -> bool {
    let o = iop(i);
    return is_binary_op(o) || is_cast_op(o) || o == OP_SELECT || o == OP_GEP || o == OP_ICMP || o == OP_FCMP ||
        o == OP_INSERTELEMENT || o == OP_EXTRACTELEMENT || o == OP_SHUFFLEVECTOR || o == OP_EXTRACTVALUE || o == OP_INSERTVALUE;
}
// isHoistable(I, DT)
fn ch_hoistable(i: i32) -> bool {
    if !ch_hoistable_type(i) { return false; }
    spec_use_dt = true;
    let r = spec_safe(i, -1, false);
    spec_use_dt = false;
    return r;
}

// checkHoistValue(V, InsertPoint, DT, Unhoistables, HoistStops, Visited): the stops go on ch_hs_stk (the
// caller keeps or drops them); Visited is ch_vis (cleared by the caller of the outermost call)
var ch_vis = hm_new();
var ch_hs_stk: i32[>..<];
recursive fn ch_check_hoist_value(v: i32, ip: i32, uh: i32, want_stops: bool) -> bool {
    if !is_inst(v) { return true; }
    let key = (v as i64) as u64;
    let seen = hm_get(ch_vis, key, -1);
    if seen >= 0 { return seen == 1; }
    if ch_uh_has(uh, v) { hm_put(ch_vis, key, 0); return false; }
    if dt_value_dominates_inst(v, ip) {
        if want_stops { ch_hs_stk.push(v); }
        hm_put(ch_vis, key, 1);
        return true;
    }
    if ch_hoistable(v) {
        let base = ch_hs_stk.len;
        var all = true;
        for k in nops(v) {
            if !ch_check_hoist_value(op(v, k), ip, uh, true) { all = false; break; }
        }
        if all {
            if !want_stops { ch_hs_stk.resize(base); }
            hm_put(ch_vis, key, 1);
            return true;
        }
        ch_hs_stk.resize(base);
    }
    hm_put(ch_vis, key, 0);
    return false;
}
// a fresh top-level checkHoistValue call with HoistStops = nullptr
fn ch_hoistable_to(v: i32, ip: i32, uh: i32) -> bool {
    hm_clear(ch_vis);
    let base = ch_hs_stk.len;
    let r = ch_check_hoist_value(v, ip, uh, false);
    ch_hs_stk.resize(base);
    return r;
}

// getBaseValues(V) for a set of values, as a set (iterative; the memo table of LLVM does not change the result)
fn ch_base_values(vs: const i32[:], out: i32[>..<]&) {
    out.clear();
    var seen: i32[>..<] = [];
    var wl: i32[>..<] = [];
    for v in vs { wl.push(v); }
    while wl.len > 0 {
        let v = wl.pop();
        if position(seen, v) >= 0 { continue; }
        seen.push(v);
        if is_inst(v) {
            if !ch_hoistable(v) { if position(out, v) < 0 { out.push(v); } continue; }
            for k in nops(v) { wl.push(op(v, k)); }
            continue;
        }
        if vals[v].kind == VK_ARG { if position(out, v) < 0 { out.push(v); } }
    }
}

// extractBranchProbabilities(I): (ok, TrueProb, FalseProb)
fn ch_branch_probs(i: i32) -> bool, u32, u32 {
    var ws: u64[>..<] = [];
    if !pd_extract(i, ws) || ws.len != 2 { return false, 0, 0; }
    let sum = ws[0] + ws[1];
    if sum == 0 { return false, 0, 0; }
    return true, bp_get(ws[0], sum), bp_get(ws[1], sum);
}
// a cl::opt<double> value: [digits][.digits] (fails loudly on anything else)
fn ch_parse_f64(t: const u8[:]) -> f64 {
    var mant: u64 = 0;
    var scale: f64 = 1.0;
    var frac = false;
    for c in t {
        if c == '.' && !frac { frac = true; continue; }
        if c < '0' || c > '9' { fatal(str("opt: chr: cannot parse the double '", t, "'")); }
        mant = mant * 10 + ((c - '0') as u64);
        if frac { scale = scale * 10.0; }
    }
    return (mant as f64) / scale;
}
// getCHRBiasThreshold
fn ch_threshold() -> u32 {
    let t = if flag_given("chr-bias-threshold") { ch_parse_f64(flag_str("chr-bias-threshold")) } else { 0.99 };
    return bp_get((t * 1000000.0) as! u64, 1000000);
}
// checkBias(Key, TrueProb, FalseProb, TrueSet, FalseSet, BiasMap) on the global sets (bits 1/2 regions, 4/8 selects)
fn ch_check_bias(key: i32, tp: u32, fp: u32, tbit: i64, fbit: i64) -> bool {
    let th = ch_threshold();
    if tp >= th { ch_set(-1, key, tbit); hm_put(ch_bias, hk2(tbit as i32, key), tp as i64); return true; }
    if fp >= th { ch_set(-1, key, fbit); hm_put(ch_bias, hk2(tbit as i32, key), fp as i64); return true; }
    return false;
}
// checkBiasedBranch(BI, R, ...)
fn ch_check_biased_branch(bi: i32, r: i32) -> bool {
    let ok, tp0, fp0 = ch_branch_probs(bi);
    if !ok { return false; }
    var tp = tp0;
    var fp = fp0;
    if term_succ(bi, 0) == rgns[r].exit { tp = fp0; fp = tp0; }
    return ch_check_bias(r, tp, fp, 1, 2);
}
fn ch_check_biased_select(si: i32) -> bool {
    let ok, tp, fp = ch_branch_probs(si);
    if !ok { return false; }
    return ch_check_bias(si, tp, fp, 4, 8);
}
// getBranchInsertPoint(RI)
fn ch_branch_insert_point(ri: i32) -> i32 {
    let en = rgns[ch_ri_r[ri]].entry;
    for k in ch_ri_nsel(ri) { let si = ch_ri_sel(ri, k); if inst_parent(si) == en { return si; } }
    return block_terminator(en);
}

// ---------------------------------------------------------------------------------------------
// Finding scopes

// CHR::findScope(R): a scope id or -1
fn ch_find_scope(r: i32) -> i32 {
    var result: i32 = -1;
    let en = rgns[r].entry;
    let ex = rgns[r].exit;
    if rg_get_region_for(en) != r { return -1; }
    var bad = false;
    each_pred(en) { p => if rgn_contains(r, p) { bad = true; } };
    if bad { return -1; }
    var bbs: i32[>..<] = [];
    chr_rgn_blocks(r, bbs);
    for bb in bbs {
        if cu_has_address_taken(bb) { return -1; }
        var i = block_first(bb);
        while i >= 0 {
            if inst_iid(i) == IID_coro_id { return -1; }
            if is_callbase(i) && (cb_cannot_duplicate(i) || cb_is_convergent(i)) { return -1; }
            i = inst_next(i);
        }
    }
    if ex >= 0 {
        let bi = block_terminator(en);
        if iop(bi) == OP_CONDBR {
            let s0 = term_succ(bi, 0);
            let s1 = term_succ(bi, 1);
            if s0 != s1 && (s0 == ex || s1 == ex) {
                let ri = ch_ri_new(r, ch_check_biased_branch(bi, r));
                result = ch_scope_of(ri);
            }
        }
    }
    var sels: i32[>..<] = [];
    var ebs: i32[>..<] = [];
    chr_rgn_element_blocks(r, ebs);
    for bb in ebs {
        var i = block_first(bb);
        while i >= 0 { if iop(i) == OP_SELECT { sels.push(i); } i = inst_next(i); }
    }
    if sels.len > 0 {
        var ri: i32 = -1;
        if result < 0 { ri = ch_ri_new(r, false); }
        else { ri = ch_reg(result, 0); }
        // AddSelects: the selects run of a fresh RegInfo is the last one in ch_selpool
        if (ch_ri_sat[ri] as i64) + ch_ri_nsel(ri) != ch_selpool.len { fatal("internal: chr: the RegInfo selects are not last"); }
        for si in sels {
            if ch_check_biased_select(si) { ch_selpool.push(si); ch_ri_sn[ri] += 1; }
        }
        if result < 0 { result = ch_scope_of(ri); }
    }
    if result >= 0 { ch_check_scope_hoistable(result); }
    return result;
}

// checkScopeHoistable(Scope)
fn ch_check_scope_hoistable(s: i32) {
    let ri = ch_reg(s, 0);
    let r = ch_ri_r[ri];
    let en = rgns[r].entry;
    let br = if ch_ri_br[ri] { block_terminator(en) } else { -1 };
    if !ch_ri_br[ri] && ch_ri_nsel(ri) == 0 { return; }
    var ip = ch_branch_insert_point(ri);
    let uh = ch_new_set();
    for k in ch_ri_nsel(ri) { ch_uh_add(uh, ch_ri_sel(ri, k)); }
    // erase the unhoistable selects (in place: compact the run)
    let at = ch_ri_sat[ri] as i64;
    var w: i64 = 0;
    for k in ch_ri_nsel(ri) {
        let si = ch_selpool[at + k];
        if si == ip { ch_selpool[at + w] = si; w++; continue; }
        if !ch_hoistable_to(op(si, 0), ip, uh) { ch_uh_del(uh, si); continue; }
        ch_selpool[at + w] = si; w++;
    }
    ch_ri_sn[ri] = w as i32;
    ip = ch_branch_insert_point(ri);
    if ch_ri_br[ri] && ip != br {
        if !ch_hoistable_to(op(br, 0), ip, uh) {
            // drop the selects in the entry block
            var w2: i64 = 0;
            for k in ch_ri_nsel(ri) {
                let si = ch_selpool[at + k];
                if inst_parent(si) == en { continue; }
                ch_selpool[at + w2] = si; w2++;
            }
            ch_ri_sn[ri] = w2 as i32;
        }
    }
}

// appendable(Next)
fn ch_appendable(s: i32, nx: i32) -> bool {
    let ne = ch_entry_block(nx);
    if ch_exit_block(s) != ne { return false; }
    let last = ch_ri_r[ch_reg(s, ch_nreg(s) - 1)];
    var ok = true;
    each_pred(ne) { p => if !rgn_contains(last, p) { ok = false; } };
    return ok;
}
// append(Next)
fn ch_append(s: i32, nx: i32) {
    for k in ch_nreg(nx) { ch_push_reg(s, ch_reg(nx, k)); }
    for k in ch_nsub(nx) { ch_push_sub(s, ch_sub(nx, k)); }
}

// findScopes(R, NextRegion, ParentRegion, Scopes): Subscopes on ch_fs_stk; the top-level output in ch_all
var ch_fs_stk: i32[>..<];
var ch_kids_stk: i32[>..<];
var ch_all: i32[>..<];
recursive fn ch_find_scopes(r: i32) -> i32 {
    let result = ch_find_scope(r);
    var consec: i32 = -1;
    let base = ch_fs_stk.len;
    let kb = ch_kids_stk.len;
    var k: i64 = 0;
    while k < rgn_kids.len { if rgn_kids[k] == r { ch_kids_stk.push(rgn_kids[k + 1]); } k += 2; }
    let nk = ch_kids_stk.len - kb;
    for j in nk {
        let sub = ch_find_scopes(ch_kids_stk[kb + j]);
        if sub >= 0 {
            if consec < 0 { consec = sub; }
            else if !ch_appendable(consec, sub) { ch_fs_stk.push(consec); consec = sub; }
            else { ch_append(consec, sub); }
        } else {
            if consec >= 0 { ch_fs_stk.push(consec); }
            consec = -1;
        }
    }
    if consec >= 0 { ch_fs_stk.push(consec); }
    let n = ch_fs_stk.len - base;
    for j in n {
        let sub = ch_fs_stk[base + j];
        if result >= 0 { ch_push_sub(result, sub); } else { ch_all.push(sub); }
    }
    ch_fs_stk.resize(base);
    ch_kids_stk.resize(kb);
    return result;
}

// ---------------------------------------------------------------------------------------------
// Splitting scopes

// condition-value sets are runs (at, n) in ch_cv
var ch_cv: i32[>..<];
fn ch_cv_has(at: i64, n: i64, v: i32) -> bool { for k in n { if ch_cv[at + k] == v { return true; } } return false; }
// getCHRConditionValuesForRegion(RI): a new run
fn ch_cond_values(ri: i32) -> i64, i64 {
    let at = ch_cv.len;
    if ch_ri_br[ri] { ch_cv.push(op(block_terminator(rgns[ch_ri_r[ri]].entry), 0)); }
    for k in ch_ri_nsel(ri) {
        let c = op(ch_ri_sel(ri, k), 0);
        if !ch_cv_has(at, ch_cv.len - at, c) { ch_cv.push(c); }
    }
    return at, ch_cv.len - at;
}
// the union of two runs, as a new run
fn ch_cv_union(a: i64, an: i64, b: i64, bn: i64) -> i64, i64 {
    let at = ch_cv.len;
    for k in an { let v = ch_cv[a + k]; if !ch_cv_has(at, ch_cv.len - at, v) { ch_cv.push(v); } }
    for k in bn { let v = ch_cv[b + k]; if !ch_cv_has(at, ch_cv.len - at, v) { ch_cv.push(v); } }
    return at, ch_cv.len - at;
}

// shouldSplit(InsertPoint, PrevConditionValues, ConditionValues, DT, Unhoistables)
fn ch_should_split(ip: i32, pa: i64, pn: i64, ca: i64, cn: i64, uh: i32) -> bool {
    for k in cn { if !ch_hoistable_to(ch_cv[ca + k], ip, uh) { return true; } }
    if pn > 0 && cn > 0 {
        var pv: i32[>..<] = [];
        var cv: i32[>..<] = [];
        for k in pn { pv.push(ch_cv[pa + k]); }
        for k in cn { cv.push(ch_cv[ca + k]); }
        var pb: i32[>..<] = [];
        var cb: i32[>..<] = [];
        ch_base_values(pv[..], pb);
        ch_base_values(cv[..], cb);
        var inter = false;
        for x in pb { if position(cb, x) >= 0 { inter = true; } }
        if !inter { return true; }
    }
    return false;
}

// getSelectsInScope(Scope, Output) into the Unhoistables set uh
recursive fn ch_selects_in_scope(s: i32, uh: i32) {
    for k in ch_nreg(s) { let ri = ch_reg(s, k); for j in ch_ri_nsel(ri) { ch_uh_add(uh, ch_ri_sel(ri, j)); } }
    for k in ch_nsub(s) { ch_selects_in_scope(ch_sub(s, k), uh); }
}

// CHRScope::split(Boundary): the tail scope, or -1
fn ch_scope_split(s: i32, boundary: i32) -> i32 {
    var idx: i64 = -1;
    for k in ch_nreg(s) { if ch_ri_r[ch_reg(s, k)] == boundary { idx = k; break; } }
    if idx < 0 { return -1; }
    let t = ch_scope_new();
    var tail_regions: i32[>..<] = [];
    for k in idx..ch_nreg(s) { ch_push_reg(t, ch_reg(s, k)); tail_regions.push(ch_ri_r[ch_reg(s, k)]); }
    var head_subs: i32[>..<] = [];
    for k in ch_nsub(s) {
        let sub = ch_sub(s, k);
        if position(tail_regions, ch_parent_region(sub)) >= 0 { ch_push_sub(t, sub); } else { head_subs.push(sub); }
    }
    ch_sc_rn[s] = idx as i32;
    ch_sc_sat[s] = ch_spool.len as i32;
    ch_sc_sn[s] = 0;
    for x in head_subs { ch_push_sub(s, x); }
    return t;
}

// splitScope frames: Splits, SplitsSplitFromOuter, SplitsConditionValues, SplitsInsertPoints
var sp_scope: i32[>..<];
var sp_outer: bool[>..<];
var sp_cva: i64[>..<];
var sp_cvn: i64[>..<];
var sp_ip: i32[>..<];
var sp_regs: i32[>..<];      // the RegInfos copy
var ch_ns_stk: i32[>..<];    // the results (NewSubs)
var ch_split_out: i32[>..<]; // Output

// splitScope(Scope, Outer, OuterConditionValues, OuterInsertPoint, Output, Unhoistables): pushes the result on
// ch_ns_stk and returns how many
recursive fn ch_split_scope(scope0: i32, has_outer: bool, oa: i64, on: i64, oip: i32, uh: i32) -> i64 {
    var scope = scope0;
    var prev_from_outer = true;
    var pa: i64 = 0;
    var pn: i64 = 0;
    var pip: i32 = -1;
    let fb = sp_scope.len;
    let rb = sp_regs.len;
    for k in ch_nreg(scope) { sp_regs.push(ch_reg(scope, k)); }
    let nregs = sp_regs.len - rb;
    let first_r = ch_ri_r[sp_regs[rb]];
    for j in nregs {
        let ri = sp_regs[rb + j];
        let ip = ch_branch_insert_point(ri);
        let ca, cn = ch_cond_values(ri);
        if ch_ri_r[ri] == first_r {
            if has_outer {
                if ch_should_split(oip, oa, on, ca, cn, uh) {
                    pa = ca; pn = cn; pip = ip;
                } else {
                    prev_from_outer = false;
                    let ua, un = ch_cv_union(oa, on, ca, cn);
                    pa = ua; pn = un;
                    pip = oip;
                }
            } else { pa = ca; pn = cn; pip = ip; }
        } else {
            if ch_should_split(pip, pa, pn, ca, cn, uh) {
                let tail = ch_scope_split(scope, ch_ri_r[ri]);
                sp_scope.push(scope); sp_outer.push(prev_from_outer); sp_cva.push(pa); sp_cvn.push(pn); sp_ip.push(pip);
                scope = tail;
                pa = ca; pn = cn; pip = ip;
                prev_from_outer = true;
            } else {
                let ua, un = ch_cv_union(pa, pn, ca, cn);
                pa = ua; pn = un;
            }
        }
    }
    sp_regs.resize(rb);
    sp_scope.push(scope); sp_outer.push(prev_from_outer); sp_cva.push(pa); sp_cvn.push(pn); sp_ip.push(pip);
    let nsplits = sp_scope.len - fb;
    for i in nsplits {
        let split = sp_scope[fb + i];
        let suh = ch_new_set();
        ch_selects_in_scope(split, suh);
        let nb = ch_ns_stk.len;
        let nsub = ch_nsub(split);
        let sat = ch_sc_sat[split] as i64;
        for k in nsub {
            let sub = ch_spool[sat + k];
            ch_split_scope(sub, true, sp_cva[fb + i], sp_cvn[fb + i], sp_ip[fb + i], suh);
        }
        // Split->Subs = NewSubs
        ch_sc_sat[split] = ch_spool.len as i32;
        ch_sc_sn[split] = 0;
        let nn = ch_ns_stk.len - nb;
        for k in nn { ch_push_sub(split, ch_ns_stk[nb + k]); }
        ch_ns_stk.resize(nb);
    }
    var nres: i64 = 0;
    for i in nsplits {
        let split = sp_scope[fb + i];
        if sp_outer[fb + i] {
            ch_split_out.push(split);
            ch_sc_bip[split] = sp_ip[fb + i];
        } else {
            ch_ns_stk.push(split);
            nres++;
        }
    }
    sp_scope.resize(fb); sp_outer.resize(fb); sp_cva.resize(fb); sp_cvn.resize(fb); sp_ip.resize(fb);
    return nres;
}

// classifyBiasedScopes(Scope, OutermostScope)
recursive fn ch_classify(s: i32, outer: i32) {
    for k in ch_nreg(s) {
        let ri = ch_reg(s, k);
        if ch_ri_br[ri] {
            let r = ch_ri_r[ri];
            if ch_has(-1, r, 1) { if ch_set(outer, r, 1) { ch_sc_ntr[outer] += 1; } }
            else if ch_has(-1, r, 2) { if ch_set(outer, r, 2) { ch_sc_nfr[outer] += 1; } }
            else { fatal("internal: chr: Must be biased"); }
        }
        for j in ch_ri_nsel(ri) {
            let si = ch_ri_sel(ri, j);
            if ch_has(-1, si, 4) { if ch_set(outer, si, 4) { ch_sc_nts[outer] += 1; } }
            else if ch_has(-1, si, 8) { if ch_set(outer, si, 8) { ch_sc_nfs[outer] += 1; } }
            else { fatal("internal: chr: Must be biased"); }
        }
    }
    for k in ch_nsub(s) { ch_classify(ch_sub(s, k), outer); }
}

// setCHRRegions(Scope, OutermostScope)
recursive fn ch_set_chr_regions(s: i32, outer: i32) {
    let uh = ch_new_set();
    for k in ch_nreg(s) { let ri = ch_reg(s, k); for j in ch_ri_nsel(ri) { ch_uh_add(uh, ch_ri_sel(ri, j)); } }
    let ip = ch_sc_bip[outer];
    for k in ch_nreg(s) {
        let ri = ch_reg(s, k);
        let r = ch_ri_r[ri];
        let base = ch_hs_stk.len;
        var hoisted = false;
        if ch_ri_br[ri] {
            hm_clear(ch_vis);
            if !ch_check_hoist_value(op(block_terminator(rgns[r].entry), 0), ip, uh, true) { fatal("internal: chr: Must be hoistable"); }
            hoisted = true;
        }
        for j in ch_ri_nsel(ri) {
            hm_clear(ch_vis);
            if !ch_check_hoist_value(op(ch_ri_sel(ri, j), 0), ip, uh, true) { fatal("internal: chr: Must be hoistable"); }
            hoisted = true;
        }
        if hoisted {
            ch_push_creg(outer, ri);
            let hs = ch_new_set();
            for x in base..ch_hs_stk.len { ch_hs_add(hs, ch_hs_stk[x]); }
            hm_put(ch_hsmap, hk2(outer, r), hs as i64);
        }
        ch_hs_stk.resize(base);
    }
    for k in ch_nsub(s) { ch_set_chr_regions(ch_sub(s, k), outer); }
}

// ---------------------------------------------------------------------------------------------
// The transformation

// hoistValue(V, HoistPoint, R, HoistStopMap, HoistedSet (bit 32 of owner -2), TrivialPHIs (bit 64 of owner -3), DT)
recursive fn ch_hoist_value(v: i32, hp: i32, hs: i32) {
    if !is_inst(v) { return; }
    if v == hp { return; }
    if ch_hs_has(hs, v) { return; }
    if iop(v) == OP_PHI && ch_has(-3, v, 64) { return; }
    if ch_has(ch_hoisted_owner(), v, 32) { return; }
    if !ch_hoistable_type(v) { fatal("internal: chr: Unhoistable instruction type"); }
    if dt_value_dominates_inst(v, hp) { return; }
    for k in nops(v) { ch_hoist_value(op(v, k), hp, hs); }
    inst_move_before(v, hp);
    ch_set(ch_hoisted_owner(), v, 32);
}
// hoistScopeConditions(Scope, HoistPoint, TrivialPHIs, DT)
fn ch_hoist_scope_conditions(s: i32, hp: i32) {
    // HoistedSet is fresh
    for k in ch_ncreg(s) {
        let ri = ch_creg(s, k);
        let r = ch_ri_r[ri];
        let hs = hm_get(ch_hsmap, hk2(s, r), -1) as i32;
        if hs < 0 { fatal("internal: chr: Region must be in hoist stop map"); }
        if ch_ri_br[ri] && (ch_has(s, r, 1) || ch_has(s, r, 2)) {
            ch_hoist_value(op(block_terminator(rgns[r].entry), 0), hp, hs);
        }
        for j in ch_ri_nsel(ri) {
            let si = ch_ri_sel(ri, j);
            if !(ch_has(s, si, 4) || ch_has(s, si, 8)) { continue; }
            ch_hoist_value(op(si, 0), hp, hs);
        }
    }
}

// negateICmpIfUsedByBranchOrSelectOnly(ICmp, ExcludedUser, Scope)
fn ch_negate_icmp(ic0: i32, excl: i32, s: i32) -> bool {
    var us: i32[>..<] = [];
    var u = first_use(ic0);
    while u >= 0 { us.push(uses[u].user); u = use_next(u); }
    for x in us {
        if x == excl { continue; }
        if iop(x) == OP_CONDBR { continue; }
        if iop(x) == OP_SELECT && op(x, 0) == ic0 { continue; }
        return false;
    }
    for x in us {
        if x == excl { continue; }
        if iop(x) == OP_CONDBR { cu_swap_successors(x); continue; }
        if iop(x) == OP_SELECT {
            cu_use_swap(vals[x].ops + 1, vals[x].ops + 2);
            cu_swap_prof_metadata(x);
            if ch_has(s, x, 4) { ch_set(s, x, 8); }
            else if ch_has(s, x, 8) { ch_set(s, x, 4); }
            continue;
        }
        fatal("internal: chr: Must be a branch or a select");
    }
    let ii = inst_of(ic0);
    insts[ii].pred = cmp_inverse_pred(insts[ii].pred as i64) as u8;
    return true;
}

// insertTrivialPHIs(Scope, EntryBlock, ExitBlock, TrivialPHIs)
fn ch_insert_trivial_phis(s: i32, entry: i32, exit: i32) {
    var bis: i32[>..<] = [];
    var tmp: i32[>..<] = [];
    for k in ch_nreg(s) {
        chr_rgn_blocks(ch_ri_r[ch_reg(s, k)], tmp);
        for b in tmp { if position(bis, b) < 0 { bis.push(b); } }
    }
    var npreds: i64 = 0;
    each_pred(exit) { p => npreds++; };
    for bb in bis {
        var i = block_first(bb);
        while i >= 0 {
            let nx = inst_next(i);
            var users: i32[>..<] = [];
            var u = first_use(i);
            while u >= 0 {
                let ui = uses[u].user;
                if is_inst(ui) {
                    let pb = inst_parent(ui);
                    if position(bis, pb) < 0 && !(iop(ui) == OP_PHI && pb == exit) { users.push(ui); }
                    else if pb == entry && iop(ui) == OP_PHI { users.push(ui); }
                }
                u = use_next(u);
            }
            if users.len > 0 {
                let pn = new_inst(OP_PHI, vals[i].ty, npreds);
                vals[pn].nops = 0;
                let first = block_first(exit);
                if first >= 0 { inst_insert_before_head(pn, first); } else { block_append_inst(exit, pn); }
                each_pred(exit) { p => phi_add_incoming(pn, i, p); };
                ch_set(-3, pn, 64);
                var found_lt = false;
                for ui in users {
                    if is_dead(ui) { continue; }
                    if inst_is_lifetime_start_or_end(ui) { inst_erase_from_parent(ui); found_lt = true; continue; }
                    for j in nops(ui) { if op(ui, j) == i { set_op(ui, j, pn); } }
                }
                if found_lt {
                    var u2 = first_use(i);
                    while u2 >= 0 {
                        let nu = use_next(u2);
                        let x = uses[u2].user;
                        if is_inst(x) && inst_is_lifetime_start_or_end(x) { inst_erase_from_parent(x); }
                        u2 = nu;
                    }
                }
            }
            i = nx;
        }
    }
}

// SplitBlock(Old, SplitPt, &DT): the new block, named Old's name + ".split"; the DominatorTree is updated
fn ch_split_block(old: i32, at: i32) -> i32 {
    let fv = block_func(old);
    let nb = split_block(old, at, str(val_name(old), ".split"));
    if dt_has_node(DT_DOM, old) {
        var kids: i32[>..<] = [];
        var c = dt_first_child(fv, DT_DOM, old);
        while c >= 0 { kids.push(c); c = dt_next_sibling(DT_DOM, c); }
        dt_add_new_block(fv, DT_DOM, nb, old);
        for c2 in kids { dt_change_idom(fv, DT_DOM, c2, nb); }
    }
    return nb;
}

// cloneScopeBlocks(Scope, PreEntryBlock, ExitBlock, LastRegion, VMap)
fn ch_clone_scope_blocks(s: i32, exit: i32, last: i32, vm: i32) {
    let fv = block_func(ch_entry_block(s));
    var nbs: i32[>..<] = [];
    var tmp: i32[>..<] = [];
    for k in ch_nreg(s) {
        chr_rgn_blocks(ch_ri_r[ch_reg(s, k)], tmp);
        for bb in tmp {
            let nb = clone_basic_block(bb, vm, ".nonchr", fv, true);
            nbs.push(nb);
            vmm_set(vm, bb, nb);
            // removeIncomingValueIf(!DT.isReachableFromEntry(incoming block)): stable, deletes an empty PHI
            var p = block_first(nb);
            while p >= 0 && iop(p) == OP_PHI {
                let np = inst_next(p);
                var keep_v: i32[>..<] = [];
                var keep_b: i32[>..<] = [];
                var any = false;
                for j in phi_nincoming(p) {
                    let ib = phi_block(p, j);
                    if dt_has_node(DT_DOM, ib) { keep_v.push(phi_value(p, j)); keep_b.push(ib); } else { any = true; }
                }
                if any {
                    while phi_nincoming(p) > 0 { phi_remove_incoming(p, phi_nincoming(p) - 1); }
                    for j in keep_v.len { phi_add_incoming(p, keep_v[j], keep_b[j]); }
                    if phi_nincoming(p) == 0 { rauw(p, c_poison(vals[p].ty)); inst_erase_from_parent(p); }
                }
                p = np;
            }
        }
    }
    // F.splice(ExitBlock, F, NewBlocks[0], F.end()): the new blocks are the last ones
    if exit >= 0 && nbs.len > 0 {
        var b = nbs[0];
        while b >= 0 { let nx = block_next(b); block_move_before(b, exit); b = nx; }
    }
    for nb in nbs {
        var i = block_first(nb);
        while i >= 0 { remap_instruction(i, vm, RF_NO_MODULE_LEVEL_CHANGES | RF_IGNORE_MISSING_LOCALS); i = inst_next(i); }
    }
    if exit >= 0 {
        var p = block_first(exit);
        while p >= 0 && iop(p) == OP_PHI {
            let n = phi_nincoming(p);
            for j in n {
                let pred = phi_block(p, j);
                if rgn_contains(last, pred) {
                    var v = phi_value(p, j);
                    let mv = vmm_get(vm, v);
                    if mv >= 0 { v = mv; }
                    let mp = vmm_get(vm, pred);
                    if mp < 0 { fatal("internal: chr: Pred must have been cloned"); }
                    phi_add_incoming(p, v, mp);
                }
            }
            p = inst_next(p);
        }
    }
}

// addToMergedCondition(IsTrueBiased, Cond, BranchOrSelect, Scope, IRB, MergedCondition)
fn ch_add_to_merged(true_biased: bool, cond0: i32, bos: i32, s: i32, merged: i32) -> i32 {
    var cond = cond0;
    if !true_biased {
        let neg = is_inst(cond) && iop(cond) == OP_ICMP && ch_negate_icmp(cond, bos, s);
        if !neg { cond = irb_binop(OP_XOR, c_true(), cond, "", false); }
    }
    if !is_guaranteed_not_to_be_undef_or_poison(cond, -1, 0) {
        cond = irb_insert(create_inst(OP_FREEZE, vals[cond].ty, [cond]), "", false);
    }
    // CreateLogicalAnd(Merged, Cond) = CreateSelect(Merged, Cond, false): the ConstantFolder folds only when all
    // three operands are constants
    var m = merged;
    if is_constant(merged) && is_constant(cond) { m = if merged == c_false() { c_false() } else { cond }; }
    else { m = irb_insert(create_inst(OP_SELECT, T_I1, [merged, cond, c_false()]), "", false); }
    if is_inst(m) {
        // setExplicitlyUnknownBranchWeightsIfProfiled(*MergedInst, "chr", &F)
        let has, ec = fn_entry_count(block_func(irb_bb));
        if has && ec > 0 { inst_set_md(m, MDK_PROF, md_get(MK_TUPLE, -1, [md_string("unknown"), md_string("chr")], false)); }
    }
    return m;
}

var ch_merged_cond: i32 = -1;
var ch_branch_bias: u32 = 0;

// fixupBranch(R, Scope, IRB, MergedCondition, CHRBranchBias)
fn ch_fixup_branch(r: i32, s: i32) {
    let tb = ch_has(s, r, 1);
    let bi = block_terminator(rgns[r].entry);
    let bias = hm_get(ch_bias, hk2(1, r), -1);
    if bias < 0 { fatal("internal: chr: Must be in the bias map"); }
    if (ch_branch_bias as i64) > bias { ch_branch_bias = bias as u32; }
    var if_then = term_succ(bi, 1);
    var if_else = term_succ(bi, 0);
    if if_then == rgns[r].exit { let t = if_then; if_then = if_else; if_else = t; }
    let cond = op(bi, 0);
    let hot = if tb { if_then } else { if_else };
    let ct = hot == term_succ(bi, 0);
    ch_merged_cond = ch_add_to_merged(ct, cond, bi, s, ch_merged_cond);
    set_op(bi, 0, if ct { c_true() } else { c_false() });
}
// fixupSelect(SI, Scope, IRB, MergedCondition, CHRBranchBias)
fn ch_fixup_select(si: i32, s: i32) {
    let tb = ch_has(s, si, 4);
    let bias = hm_get(ch_bias, hk2(4, si), -1);
    if bias < 0 { fatal("internal: chr: Must be in the bias map"); }
    if (ch_branch_bias as i64) > bias { ch_branch_bias = bias as u32; }
    let cond = op(si, 0);
    ch_merged_cond = ch_add_to_merged(tb, cond, si, s, ch_merged_cond);
    set_op(si, 0, if tb { c_true() } else { c_false() });
}

// transformScopes(Scope, TrivialPHIs)
fn ch_transform_scope(s: i32) {
    for k in ch_nreg(s) {
        var r = ch_ri_r[ch_reg(s, k)];
        var dup: i64 = 0;
        while r >= 0 { dup += hm_get(ch_dup, (r as i64) as u64, 0); r = rgns[r].parent; }
        if dup >= flag_int("chr-dup-threshold", 3) { return; }
    }
    for k in ch_nreg(s) { let r = ch_ri_r[ch_reg(s, k)]; hm_put(ch_dup, (r as i64) as u64, hm_get(ch_dup, (r as i64) as u64, 0) + 1); }
    let first_r = ch_ri_r[ch_reg(s, 0)];
    let entry = rgns[first_r].entry;
    let last_r = ch_ri_r[ch_reg(s, ch_nreg(s) - 1)];
    let exit = rgns[last_r].exit;
    var allocas: i32[>..<] = [];
    var i = block_first(entry);
    while i >= 0 { if iop(i) == OP_ALLOCA && is_static_alloca(i) { allocas.push(i); } i = inst_next(i); }
    let new_entry = ch_split_block(entry, ch_sc_bip[s]);
    chr_replace_entry_recursive(first_r, new_entry);
    let pre = entry;
    for a in allocas {
        let f = block_first(entry);
        if f != a { inst_move_before_head(a, f); }
    }
    if exit >= 0 { ch_insert_trivial_phis(s, entry, exit); }
    let vmark = vmm_mark();
    let vm = vmm_new();
    ch_clone_scope_blocks(s, exit, last_r, vm);
    // createMergedBranch(PreEntryBlock, EntryBlock, NewEntryBlock, VMap)
    let old_br = block_terminator(pre);
    if iop(old_br) != OP_BR || op(old_br, 0) != new_entry { fatal("internal: chr: SplitBlock did not work correctly"); }
    let cloned_entry = vmm_get(vm, new_entry);
    vmm_release(vmark);
    inst_erase_from_parent(old_br);
    let mbr = create_inst(OP_CONDBR, T_VOID, [c_true(), new_entry, cloned_entry]);
    block_append_inst(pre, mbr);
    // hoistScopeConditions(Scope, PreEntryBlock->getTerminator(), TrivialPHIs, DT)
    hm_clear_bit_owner_hoisted();
    ch_hoist_scope_conditions(s, block_terminator(pre));
    // fixupBranchesAndSelects(Scope, PreEntryBlock, MergedBR, ProfileCount)
    ch_merged_cond = c_true();
    ch_branch_bias = BP_D as u32;
    irb_set_before(block_terminator(pre));
    irb_set_prefix("");
    for k in ch_ncreg(s) {
        let ri = ch_creg(s, k);
        let r = ch_ri_r[ri];
        if ch_ri_br[ri] { ch_fixup_branch(r, s); }
        for j in ch_ri_nsel(ri) { ch_fixup_select(ch_ri_sel(ri, j), s); }
    }
    set_op(mbr, 0, ch_merged_cond);
    let w1 = bp_scale_impl(1000, ch_branch_bias, BP_D as u32);
    let w2 = bp_scale_impl(1000, bp_compl(ch_branch_bias), BP_D as u32);
    inst_set_md(mbr, MDK_PROF, md_get(MK_TUPLE, -1, [md_string("branch_weights"), md_value(c_int(T_I32, w1 as! i64)), md_value(c_int(T_I32, w2 as! i64))], false));
}
// HoistedSet is per hoistScopeConditions call: a fresh owner id would do; the bit is cleared by scanning
var ch_hoisted_epoch: i32 = 0;
fn hm_clear_bit_owner_hoisted() { ch_hoisted_epoch++; }
fn ch_hoisted_owner() -> i32 { -10 - ch_hoisted_epoch }

// shouldApply(F, PSI)
fn ch_should_apply(fv: i32) -> bool {
    if flag_bool("disable-chr", false) { return false; }
    if flag_bool("force-chr", false) { return true; }
    if flag_str("chr-module-list").len > 0 || flag_str("chr-function-list").len > 0 { chr_np("-chr-module-list / -chr-function-list"); }
    return psi_is_function_entry_hot(fv);
}

fn ch_reset() {
    ch_ri_r.clear(); ch_ri_br.clear(); ch_ri_sat.clear(); ch_ri_sn.clear(); ch_selpool.clear();
    ch_sc_rat.clear(); ch_sc_rn.clear(); ch_sc_sat.clear(); ch_sc_sn.clear(); ch_sc_cat.clear(); ch_sc_cn.clear();
    ch_sc_bip.clear(); ch_sc_ntr.clear(); ch_sc_nfr.clear(); ch_sc_nts.clear(); ch_sc_nfs.clear();
    ch_rpool.clear(); ch_spool.clear(); ch_cpool.clear();
    hm_clear(ch_sets); hm_clear(ch_bias); hm_clear(ch_dup); hm_clear(ch_hsmap);
    ch_cv.clear(); ch_all.clear(); ch_split_out.clear(); ch_ns_stk.clear(); ch_hs_stk.clear();
}

// CHR::run
fn ch_run(fv: i32) -> bool {
    if !ch_should_apply(fv) { return false; }
    ch_reset();
    ri_compute(fv);
    // findScopes(Output)
    let top = ch_find_scopes(ri_top);
    if top >= 0 { ch_all.push(top); }
    // splitScopes
    for sc in ch_all {
        let uh = ch_new_set();
        ch_selects_in_scope(sc, uh);
        ch_split_scope(sc, false, 0, 0, -1, uh);
        ch_ns_stk.clear();
    }
    // classifyBiasedScopes
    for sc in ch_split_out { ch_classify(sc, sc); }
    // filterScopes
    var filtered: i32[>..<] = [];
    let thr = flag_int("chr-merge-threshold", 2);
    for sc in ch_split_out {
        let n = ch_sc_ntr[sc] + ch_sc_nfr[sc] + ch_sc_nts[sc] + ch_sc_nfs[sc];
        if n >= thr { filtered.push(sc); }
    }
    // setCHRRegions
    for sc in filtered { ch_set_chr_regions(sc, sc); }
    // sortScopes: stable by the depth of the first region
    var sorted: i32[>..<] = [];
    for sc in filtered { sorted.push(sc); }
    var a: i64 = 1;
    while a < sorted.len {
        var b = a;
        while b > 0 && chr_rgn_depth(ch_ri_r[ch_reg(sorted[b], 0)]) < chr_rgn_depth(ch_ri_r[ch_reg(sorted[b - 1], 0)]) {
            let t = sorted[b]; sorted[b] = sorted[b - 1]; sorted[b - 1] = t;
            b--;
        }
        a++;
    }
    if sorted.len == 0 { return false; }
    for sc in sorted { ch_transform_scope(sc); }
    return true;
}

// ControlHeightReductionPass::run
fn chr_run(fv: i32) -> u32 {
    if !psi_cached() || !psi_has_summary { return PA_ALL; }
    bfi_get(fv);
    dt_get(fv, DT_DOM);
    if !ch_run(fv) { return PA_ALL; }
    return PA_NONE;
}
