// RegionInfo: port of llvm/include/llvm/Analysis/RegionInfoImpl.h (RegionBase: contains, replaceEntry/Exit(Recursive),
// getEnteringBlock, getExitingBlock, isSimple, getNameStr, addSubRegion, removeSubRegion, print; RegionInfoBase:
// isCommonDomFrontier, isRegion, insertShortCut, getNextPostDom, isTrivialRegion, createRegion,
// findRegionsWithEntry, scanForRegions, getTopMostParent, buildRegionsTree, calculate, print, getRegionFor,
// setRegionFor), llvm/lib/Analysis/RegionInfo.cpp (recalculate, RegionInfoPrinterPass) and the forward
// DominanceFrontier it uses (only membership is queried, so the frontier sets are unordered here).
// Regions are ids into `rgns`; one RegionInfo (for ri_fn) at a time.
import std;
import ir;
import irutil;
import flags;
import domtree;

struct Rgn { entry: i32, exit: i32, parent: i32 }
var rgns: Rgn[>..<];
var rgn_kids: i32[>..<];            // (parent, child) pairs in addSubRegion order (children are never removed)
var ri_fn: i32 = -1;
var ri_top: i32 = -1;
var ri_bb_region: i32[>..<];          // block index -> region (BBtoRegion), -1 = none
var ri_df_at: i64[>..<];              // block index -> start in ri_df_pool, -1 = not in the dominator tree
var ri_df_n: i64[>..<];
var ri_df_pool: i32[>..<];

fn ri_new_region(entry: i32, exit: i32) -> i32 {
    let r = rgns.len as i32;
    rgns.push(Rgn { entry: entry, exit: exit, parent: -1 });
    return r;
}
fn rg_get_region_for(bb: i32) -> i32 { let b = block_of(bb) as i64; return if b < ri_bb_region.len { ri_bb_region[b] } else { -1 }; }
fn rg_set_region_for(bb: i32, r: i32) {
    let b = block_of(bb) as i64;
    while ri_bb_region.len <= b { ri_bb_region.push(-1); }
    ri_bb_region[b] = r;
}

fn ri_in_dt(bb: i32) -> bool { dt_has_node(DT_DOM, bb) }

// RegionBase::contains(BB)
fn rgn_contains(r: i32, bb: i32) -> bool {
    if !ri_in_dt(bb) { return false; }
    let en = rgns[r].entry;
    let ex = rgns[r].exit;
    if ex < 0 { return true; }
    return dt_dominates_block(DT_DOM, en, bb) && !(dt_dominates_block(DT_DOM, ex, bb) && dt_dominates_block(DT_DOM, en, ex));
}
// RegionBase::contains(const RegionT *SubRegion)
fn rgn_contains_region(r: i32, s: i32) -> bool {
    if s < 0 { return false; }
    if rgns[s].exit < 0 { return rgns[r].exit < 0; }
    return rgn_contains(r, rgns[s].entry) && (rgn_contains(r, rgns[s].exit) || rgns[r].exit == rgns[s].exit);
}

// ---------------------------------------------------------------------------------------------
// DominanceFrontier (forward)

fn ri_compute_df(fv: i32) {
    ri_df_at.clear();
    ri_df_n.clear();
    ri_df_pool.clear();
    for k in blocks.len { ri_df_at.push(-1); ri_df_n.push(0); }
    var lists: i32[>..<] = [];   // (block index, member) pairs
    var bb = func_first_block(fv);
    while bb >= 0 {
        if ri_in_dt(bb) {
            let idom = dt_idom(DT_DOM, bb);
            each_pred(bb) { p =>
                if ri_in_dt(p) {
                    var runner = p;
                    while runner >= 0 && runner != idom {
                        lists.push(block_of(runner) as i32);
                        lists.push(bb);
                        runner = dt_idom(DT_DOM, runner);
                    }
                }
            };
        }
        bb = block_next(bb);
    }
    // group by block
    var b2 = func_first_block(fv);
    while b2 >= 0 {
        let bi = block_of(b2) as i64;
        if ri_in_dt(b2) {
            ri_df_at[bi] = ri_df_pool.len;
            var k: i64 = 0;
            while k < lists.len {
                if lists[k] as i64 == bi {
                    let m = lists[k + 1];
                    var dup = false;
                    for j in ri_df_at[bi]..ri_df_pool.len { if ri_df_pool[j] == m { dup = true; } }
                    if !dup { ri_df_pool.push(m); }
                }
                k += 2;
            }
            ri_df_n[bi] = ri_df_pool.len - ri_df_at[bi];
        }
        b2 = block_next(b2);
    }
}
fn ri_df_contains(bb: i32, m: i32) -> bool {
    let bi = block_of(bb) as i64;
    let at = ri_df_at[bi];
    for k in ri_df_n[bi] { if ri_df_pool[at + k] == m { return true; } }
    return false;
}

// ---------------------------------------------------------------------------------------------
// RegionInfoBase

// isCommonDomFrontier(BB, entry, exit)
fn ri_is_common_dom_frontier(bb: i32, en: i32, ex: i32) -> bool {
    var ok = true;
    each_pred(bb) { p => if dt_dominates_block(DT_DOM, en, p) && !dt_dominates_block(DT_DOM, ex, p) { ok = false; } };
    return ok;
}

// isRegion(entry, exit)
fn ri_is_region(en: i32, ex: i32) -> bool {
    let ei = block_of(en) as i64;
    if !dt_dominates_block(DT_DOM, en, ex) {
        for k in ri_df_n[ei] {
            let s = ri_df_pool[ri_df_at[ei] + k];
            if s != ex && s != en { return false; }
        }
        return true;
    }
    for k in ri_df_n[ei] {
        let s = ri_df_pool[ri_df_at[ei] + k];
        if s == ex || s == en { continue; }
        if !ri_df_contains(ex, s) { return false; }
        if !ri_is_common_dom_frontier(s, en, ex) { return false; }
    }
    let xi = block_of(ex) as i64;
    for k in ri_df_n[xi] {
        let s = ri_df_pool[ri_df_at[xi] + k];
        if dt_properly_dominates_block(DT_DOM, en, s) && s != ex { return false; }
    }
    return true;
}

// ShortCut map: block index -> block (-1 none)
var ri_shortcut: i32[>..<];

fn ri_insert_shortcut(en: i32, ex: i32) {
    let e = ri_shortcut[block_of(ex)];
    ri_shortcut[block_of(en)] = if e < 0 { ex } else { e };
}
// getNextPostDom(N, ShortCut): -1 = the virtual root or none
fn ri_next_post_dom(n: i32) -> i32 {
    let e = ri_shortcut[block_of(n)];
    if e < 0 { return dt_idom(DT_POST, n); }
    return dt_idom(DT_POST, e);
}
// isTrivialRegion(entry, exit)
fn ri_is_trivial_region(en: i32, ex: i32) -> bool {
    let n = block_nsucc(en);
    return n <= 1 && n >= 1 && ex == block_succ(en, 0);
}
// createRegion(entry, exit)
fn ri_create_region(en: i32, ex: i32) -> i32 {
    if ri_is_trivial_region(en, ex) { return -1; }
    let r = ri_new_region(en, ex);
    if rg_get_region_for(en) < 0 { rg_set_region_for(en, r); }   // BBtoRegion.insert: keeps an existing entry
    return r;
}
// addSubRegion(SubRegion) without moving children
fn rgn_add_sub_region(r: i32, s: i32) {
    rgns[s].parent = r;
    rgn_kids.push(r);
    rgn_kids.push(s);
}

// findRegionsWithEntry(entry, ShortCut)
fn ri_find_regions_with_entry(en: i32) {
    if !dt_has_node(DT_POST, en) { return; }
    var last_region: i32 = -1;
    var last_exit = en;
    var n = en;
    while true {
        n = ri_next_post_dom(n);
        if n < 0 { break; }
        let ex = n;
        if ri_is_region(en, ex) {
            let nr = ri_create_region(en, ex);
            if last_region >= 0 {
                // createRegion returns nullptr for a trivial region: LLVM's addSubRegion would crash
                if nr < 0 { fatal("RegionInfo: a trivial region after a real one"); }
                rgn_add_sub_region(nr, last_region);
            }
            last_region = nr;
            last_exit = ex;
        }
        if !dt_dominates_block(DT_DOM, en, ex) { break; }
    }
    if last_exit != en { ri_insert_shortcut(en, last_exit); }
}

// buildRegionsTree(N, region)
recursive fn ri_build_regions_tree(bb: i32, region0: i32) {
    var region = region0;
    while bb == rgns[region].exit { region = rgns[region].parent; }
    let existing = rg_get_region_for(bb);
    if existing < 0 {
        rg_set_region_for(bb, region);
    } else {
        var top = existing;
        while rgns[top].parent >= 0 { top = rgns[top].parent; }
        rgn_add_sub_region(region, top);
        region = existing;
    }
    var c = dt_first_child(ri_fn, DT_DOM, bb);
    while c >= 0 {
        ri_build_regions_tree(c, region);
        c = dt_next_sibling(DT_DOM, c);
    }
}

// post_order(DT root)
fn ri_dt_post_order(root: i32, out: i32[>..<]&) {
    var stk: i32[>..<] = [];
    var nxt: i32[>..<] = [];
    stk.push(root);
    nxt.push(dt_first_child(ri_fn, DT_DOM, root));
    while stk.len > 0 {
        let top = stk.len - 1;
        let c = nxt[top];
        if c >= 0 {
            nxt[top] = dt_next_sibling(DT_DOM, c);
            stk.push(c);
            nxt.push(dt_first_child(ri_fn, DT_DOM, c));
        } else {
            out.push(stk[top]);
            stk.pop();
            nxt.pop();
        }
    }
}

// RegionInfo::recalculate(F, DT, PDT, DF)
fn ri_compute(fv: i32) {
    dt_get(fv, DT_DOM);
    dt_get(fv, DT_POST);
    ri_fn = fv;
    rgns.clear();
    rgn_kids.clear();
    ri_bb_region.clear();
    for k in blocks.len { ri_bb_region.push(-1); }
    ri_shortcut.clear();
    for k in blocks.len { ri_shortcut.push(-1); }
    ri_compute_df(fv);
    let entry = func_entry(fv);
    ri_top = ri_new_region(entry, -1);
    var po: i32[>..<] = [];
    ri_dt_post_order(entry, po);
    for b in po { ri_find_regions_with_entry(b); }
    ri_build_regions_tree(entry, ri_top);
}

// getNameStr
fn rgn_errs_name(r: i32) {
    let en = rgns[r].entry;
    if vals[en].name >= 0 { errs(sbytes(vals[en].name)); } else { errs_operand(en, ri_fn, false); }
    errs(" => ");
    let ex = rgns[r].exit;
    if ex < 0 { errs("<Function Return>"); }
    else if vals[ex].name >= 0 { errs(sbytes(vals[ex].name)); }
    else { errs_operand(ex, ri_fn, false); }
}
// RegionBase::print(OS, print_tree = true, level, PrintNone)
recursive fn rgn_print(r: i32, level: i64) {
    for k in level * 2 { errs(" "); }
    errs("["); errs_int(level); errs("] ");
    rgn_errs_name(r);
    errs("\n");
    var k: i64 = 0;
    while k < rgn_kids.len { if rgn_kids[k] == r { rgn_print(rgn_kids[k + 1], level + 1); } k += 2; }
}

// RegionInfoPrinterPass::run
fn print_regions(fv: i32) {
    let st = flag_str("print-region-style");
    if st.len > 0 && st != "none" { fatal("print<regions>: -print-region-style other than none is not ported yet"); }
    ri_compute(fv);
    errs("Region Tree for function: ");
    errs(val_name(fv));
    errs("\n");
    errs("Region tree:\n");
    rgn_print(ri_top, 0);
    errs("End region tree\n");
}
