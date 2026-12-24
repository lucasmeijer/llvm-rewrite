// GVNHoist: port of llvm/lib/Transforms/Scalar/GVNHoist.cpp (GVNHoistPass::run, GVNHoist::run, rank, hasEH,
// hasMemoryUse, hasEHhelper, hasEHOrLoadsOnPath, hasEHOnPath, safeToHoistLdSt, safeToHoistScalar,
// valueAnticipable, checkSafety, fillRenameStack, fillChiArgs, insertCHI, computeInsertionPoints,
// findHoistableCandidates, allOperandsAvailable, allGepOperandsAvailable, makeGepsAvailable,
// makeGepOperandsAvailable, updateAlignment, rauw, raMPHIuw, removeAndReplace, hoist, hoistExpressions; the
// InsnInfo / LoadInfo / StoreInfo / CallInfo tables) with the ReverseIDFCalculator of
// llvm/include/llvm/Support/GenericIteratedDominanceFrontier.h over the post-dominator tree and
// MemorySSAUtil::defClobbersUseOrDef. The value numbers are gvn.goose's ValueTable (with MemDep, no MemorySSA).
//
// The VN tables are DenseMaps keyed by (number, uintptr): computeInsertionPoints sorts their keys by rank, so
// their order does not matter. OutValue (CHIBBs) is a DenseMap by block pointer: findHoistableCandidates walks it
// in pointer order; here the blocks are walked in the order their first CHI was inserted. A load table key's
// second half is the load's Type*: loads of one pointer with different types fail loudly when they meet in one
// block's CHI list (stable_sort by that pointer).
import std;
import ir;
import irutil;
import instinfo;
import calls;
import analyses;
import flags;
import gen_iids;
import domtree;
import vt;
import aa;
import memloc;
import memoryssa;
import mssaupdater;
import memdep;
import gvn;
import simplifycfg;
import clone_function;
import dinfo;
import stdsort;

let GH_SCALAR: i64 = 1;
let GH_LOAD: i64 = 2;
let GH_STORE: i64 = 3;
let GH_INVALID_VN: i64 = -3;          // InvalidVN = ~(uintptr_t)2

var gh_fn: i32 = -1;
var gh_nargs: i64 = 0;
var gh_dfsn: i64[>..];                // DFSNumber, by value id (0 = none)
var gh_se_known: i32[>..<];           // BBSideEffects
var gh_se_val: bool[>..<];
var gh_barrier: i32[>..<];            // HoistBarrier
var gh_q: i32 = -1;                   // the AA query context

fn gh_dfs(v: i32) -> i64 { if (v as i64) < gh_dfsn.len { gh_dfsn[v] } else { 0 } }
fn gh_set_dfs(v: i32, n: i64) { while gh_dfsn.len <= (v as i64) { gh_dfsn.push(0); } gh_dfsn[v] = n; }
fn gh_first_in_bb(a: i32, b: i32) -> bool { gh_dfs(a) < gh_dfs(b) }
fn gh_contains(xs: const i32[:], x: i32) -> bool { for y in xs { if y == x { return true; } } return false; }

// rank(V)
fn gh_rank(v: i32) -> i64 {
    let k = vals[v].kind;
    if k == VK_CEXPR { return 2; }
    if k == VK_UNDEF || k == VK_POISON { return 1; }
    if is_constant(v) { return 0; }
    if k == VK_ARG { return 3 + (args_no[vals[v].sub] as i64); }
    let r = gh_dfs(v);
    if r > 0 { return 4 + gh_nargs + r; }
    return 0xFFFFFFFF;
}

// hasEH(BB)
fn gh_has_eh(bb: i32) -> bool {
    for x, k in gh_se_known { if x == bb { return gh_se_val[k]; } }
    var r = false;
    let fnp = first_non_phi(bb);
    if (fnp >= 0 && inst_is_eh_pad(fnp)) || ghx_has_address_taken(bb) { r = true; }
    else if inst_may_throw(block_terminator(bb)) { r = true; }
    gh_se_known.push(bb);
    gh_se_val.push(r);
    return r;
}
// BasicBlock::hasAddressTaken
fn ghx_has_address_taken(bb: i32) -> bool {
    var u = vals[bb].first_use;
    while u >= 0 { if vals[uses[u].user].kind == VK_BLOCKADDR { return true; } u = uses[u].next; }
    return false;
}

// MemorySSAUtil::defClobbersUseOrDef(Def, MU, AA)
fn gh_def_clobbers(def: i32, mu: i32) -> bool {
    let is_call, loc = mssa_loc_or_call(mu);
    let ui = macc[mu].inst;
    return mssa_def_clobbers(def, if is_call { ml_null() } else { loc }, ui, gh_q);
}

// hasMemoryUse(NewPt, Def, BB)
fn gh_has_memory_use(new_pt: i32, def: i32, bb: i32) -> bool {
    var a = mb_first(bb);
    if a < 0 { return false; }
    let old_pt = macc[def].inst;
    let old_bb = inst_parent(old_pt);
    let new_bb = inst_parent(new_pt);
    var reached = false;
    while a >= 0 {
        let next = macc[a].next;
        if macc[a].kind == MAK_USE {
            let insn = macc[a].inst;
            if bb == old_bb && gh_first_in_bb(old_pt, insn) { break; }
            var skip = false;
            if bb == new_bb && !reached {
                if gh_first_in_bb(insn, new_pt) { skip = true; } else { reached = true; }
            }
            if !skip && gh_def_clobbers(def, a) { return true; }
        }
        a = next;
    }
    return false;
}

fn gh_has_eh_helper(bb: i32, src: i32, nbbs: i64&) -> bool {
    if nbbs == 0 { return true; }
    if gh_has_eh(bb) { return true; }
    if bb != src && gh_contains(gh_barrier, bb) { return true; }
    return false;
}

// the inverse depth-first walk from Start (predecessors), not going past Stop (I.skipChildren()); calls the
// check for every other block; returns true as soon as the check does
fn gh_idf_walk(start: i32, stop: i32, def: i32, new_pt: i32, loads: bool, nbbs: i64&) -> bool {
    var seen: i32[>..<] = [];
    var st_b: i32[>..<] = [];
    var st_k: i64[>..<] = [];
    var preds: i32[>..<] = [];
    // df_iterator: visit Start, then children in order (preorder)
    seen.push(start);
    // the visit of start
    if start != stop {
        if gh_has_eh_helper(start, start, nbbs) { return true; }
        if loads && gh_has_memory_use(new_pt, def, start) { return true; }
        if nbbs != -1 { nbbs -= 1; }
        st_b.push(start);
        st_k.push(0);
    }
    while st_b.len > 0 {
        let top = st_b.len - 1;
        let b = st_b[top];
        let k = st_k[top];
        preds.clear();
        each_pred(b) { p => preds.push(p); };
        if k >= preds.len { st_b.pop(); st_k.pop(); continue; }
        st_k[top] = k + 1;
        let p = preds[k];
        if gh_contains(seen, p) { continue; }
        seen.push(p);
        if p == stop { continue; }
        if gh_has_eh_helper(p, start, nbbs) { return true; }
        if loads && gh_has_memory_use(new_pt, def, p) { return true; }
        if nbbs != -1 { nbbs -= 1; }
        st_b.push(p);
        st_k.push(0);
    }
    return false;
}

// safeToHoistLdSt(NewPt, OldPt, U, K, NBBsOnAllPaths)
fn gh_safe_to_hoist_ld_st(new_pt: i32, old_pt: i32, u: i32, kind: i64, nbbs: i64&) -> bool {
    if new_pt == old_pt { return true; }
    let new_bb = inst_parent(new_pt);
    let old_bb = inst_parent(old_pt);
    let d = macc[u].def;
    let dbb = macc[d].bb;
    if dt_properly_dominates_block(DT_DOM, new_bb, dbb) { return false; }
    if new_bb == dbb && !mssa_is_live(d) {
        if ma_is_use_or_def(d) && macc[d].kind != MAK_LIVE {
            if !gh_first_in_bb(macc[d].inst, new_pt) { return false; }
        }
    }
    if kind == GH_STORE {
        if gh_idf_walk(macc[u].bb, new_bb, u, new_pt, true, nbbs) { return false; }
    } else if gh_idf_walk(old_bb, new_bb, -1, -1, false, nbbs) { return false; }
    return true;
}

// ---------------------------------------------------------------------------------------------
// The VN tables: (key first, key second) -> instructions, in insertion order of the keys

var gh_tk1: i64[>..<];
var gh_tk2: i64[>..<];
var gh_tab: i64[>..<];        // table id of each key
var gh_tins_at: i64[>..<];    // per key: the run of instructions in gh_tins
var gh_tins_n: i64[>..<];
var gh_tins: i32[>..<];
var gh_tnext: i64[>..<];      // per instruction entry: the next entry of the same key (-1)
var gh_tlast: i64[>..<];      // per key: last entry

fn gh_tab_insert(tab: i64, k1: i64, k2: i64, i: i32) {
    var key: i64 = -1;
    for x in gh_tk1.len { if gh_tab[x] == tab && gh_tk1[x] == k1 && gh_tk2[x] == k2 { key = x as i64; break; } }
    let e = gh_tins.len as i64;
    gh_tins.push(i);
    gh_tnext.push(-1);
    if key < 0 {
        gh_tk1.push(k1); gh_tk2.push(k2); gh_tab.push(tab);
        gh_tins_at.push(e); gh_tins_n.push(1); gh_tlast.push(e);
        return;
    }
    gh_tnext[gh_tlast[key]] = e;
    gh_tlast[key] = e;
    gh_tins_n[key] += 1;
}
fn gh_key_insts(key: i64, out: i32[>..<]&) {
    out.clear();
    var e = gh_tins_at[key];
    while e >= 0 { out.push(gh_tins[e]); e = gh_tnext[e]; }
}

// ---------------------------------------------------------------------------------------------
// computeInsertionPoints / insertCHI / findHoistableCandidates

// CHIArgs of the OutValue map: per entry (block, vn1, vn2, dest, inst)
var gh_chi_bb: i32[>..<];
var gh_chi_v1: i64[>..<];
var gh_chi_v2: i64[>..<];
var gh_chi_dest: i32[>..<];
var gh_chi_i: i32[>..<];
var gh_chi_blocks: i32[>..<];    // the blocks of OutValue, in first-insertion order
// InValue: per entry (block, vn1, vn2, inst)
var gh_in_bb: i32[>..<];
var gh_in_v1: i64[>..<];
var gh_in_v2: i64[>..<];
var gh_in_i: i32[>..<];
// HoistingPointList: (block, run of instructions in gh_hp_insts)
var gh_hp_bb: i32[>..<];
var gh_hp_at: i64[>..<];
var gh_hp_n: i64[>..<];
var gh_hp_insts: i32[>..<];

// ReverseIDFCalculator(PDT).calculate with the defining blocks
fn gh_reverse_idf(defs: const i32[:], out: i32[>..<]&) {
    let fv = gh_fn;
    dt_update_dfs_numbers(fv, DT_POST);
    var pq: i64[>..<] = [];
    var pqb: i32[>..<] = [];
    var visited_pq: i32[>..<] = [];
    var visited_wl: i32[>..<] = [];
    var kids: i32[>..<] = [];
    out.clear();
    for bb in defs {
        if dt_has_node(DT_POST, bb) {
            let lvl = dt_level(DT_POST, bb) as i64;
            let dfs = dt_dfs_in(fv, DT_POST, bb) as i64;
            let idx = pqb.len as i64;
            pqb.push(bb);
            heap_push(pq, (((1 << 20) - 1 - lvl) << 42) | (((1 << 21) - 1 - dfs) << 21) | idx);
            visited_wl.push(bb);
        }
    }
    var wl: i32[>..<] = [];
    while pq.len > 0 {
        let top = heap_pop(pq);
        let root = pqb[top & 0x1FFFFF];
        let root_level = dt_level(DT_POST, root);
        wl.push(root);
        while wl.len > 0 {
            let n = wl.pop();
            kids.clear();
            each_pred(n) { p => kids.push(p); };
            for s in kids {
                if !dt_has_node(DT_POST, s) { continue; }
                let sl = dt_level(DT_POST, s);
                if sl > root_level { continue; }
                if gh_contains(visited_pq, s) { continue; }
                visited_pq.push(s);
                out.push(s);
                if !gh_contains(defs, s) {
                    let dfs = dt_dfs_in(fv, DT_POST, s) as i64;
                    let idx = pqb.len as i64;
                    pqb.push(s);
                    heap_push(pq, (((1 << 20) - 1 - (sl as i64)) << 42) | (((1 << 21) - 1 - dfs) << 21) | idx);
                }
            }
            var c = dt_first_child(fv, DT_POST, n);
            while c >= 0 {
                if !gh_contains(visited_wl, c) { visited_wl.push(c); wl.push(c); }
                c = dt_next_sibling(DT_POST, c);
            }
        }
    }
}

fn gh_push_chi(bb: i32, v1: i64, v2: i64) {
    if !gh_contains(gh_chi_blocks, bb) { gh_chi_blocks.push(bb); }
    gh_chi_bb.push(bb); gh_chi_v1.push(v1); gh_chi_v2.push(v2); gh_chi_dest.push(-1); gh_chi_i.push(-1);
}

// RenameStack: (vn1, vn2) -> stack of instructions
var gh_rs_v1: i64[>..<];
var gh_rs_v2: i64[>..<];
var gh_rs_i: i32[>..<];

fn gh_rs_pop(v1: i64, v2: i64, pred: i32) -> i32 {
    // the stack's top (the last pushed entry of this VN), if Pred properly dominates its block
    var k = gh_rs_v1.len;
    while k > 0 {
        k -= 1;
        if gh_rs_v1[k] == v1 && gh_rs_v2[k] == v2 && gh_rs_i[k] >= 0 {
            let i = gh_rs_i[k];
            if !dt_properly_dominates_block(DT_DOM, pred, inst_parent(i)) { return -1; }
            gh_rs_i[k] = -1;
            return i;
        }
    }
    return -1;
}

// insertCHI(InValue, OutValue)
fn gh_insert_chi() {
    let fv = gh_fn;
    if dt_root(fv, DT_POST) != DT_VROOT { return; }
    // depth_first over the post-dominator tree from its (virtual) root
    var st: i32[>..<] = [];
    st.push(DT_VROOT);
    var order: i32[>..<] = [];
    // preorder: push children in reverse so the first child is visited first
    var kids: i32[>..<] = [];
    while st.len > 0 {
        let n = st.pop();
        order.push(n);
        kids.clear();
        var c = dt_first_child(fv, DT_POST, n);
        while c >= 0 { kids.push(c); c = dt_next_sibling(DT_POST, c); }
        var k = kids.len;
        while k > 0 { k -= 1; st.push(kids[k]); }
    }
    for bb in order {
        if bb == DT_VROOT { continue; }
        // RenameStack is local to each block: fillRenameStack pushes this block's values (reversed)
        gh_rs_v1.clear(); gh_rs_v2.clear(); gh_rs_i.clear();
        var k = gh_in_bb.len;
        while k > 0 {
            k -= 1;
            if gh_in_bb[k] != bb { continue; }
            gh_rs_v1.push(gh_in_v1[k]); gh_rs_v2.push(gh_in_v2[k]); gh_rs_i.push(gh_in_i[k]);
        }
        // fillChiArgs: for each predecessor with CHIs
        each_pred(bb) { pred =>
            if gh_contains(gh_chi_blocks, pred) {
                // for It over VCHI: an unassigned CHI takes the stack top of its VN, then skips the rest of its VN
                var j: i64 = 0;
                let n = gh_chi_bb.len;
                while j < n {
                    if gh_chi_bb[j] != pred { j += 1; continue; }
                    if gh_chi_dest[j] < 0 {
                        let i = gh_rs_pop(gh_chi_v1[j], gh_chi_v2[j], pred);
                        if i >= 0 { gh_chi_dest[j] = bb; gh_chi_i[j] = i; }
                        // It = find_if(It, end, not_equal_to(*It)): the next CHI of this block with another VN
                        let v1 = gh_chi_v1[j];
                        let v2 = gh_chi_v2[j];
                        j += 1;
                        while j < n && (gh_chi_bb[j] != pred || (gh_chi_v1[j] == v1 && gh_chi_v2[j] == v2)) { j += 1; }
                    } else {
                        j += 1;
                    }
                }
            }
        };
    }
}

// valueAnticipable(C, TI)
fn gh_value_anticipable(dests: const i32[:], ti: i32) -> bool {
    if term_nsucc(ti) > dests.len { return false; }
    for d in dests {
        var found = false;
        for k in term_nsucc(ti) { if term_succ(ti, k) == d { found = true; } }
        if !found { return false; }
    }
    return true;
}

// findHoistableCandidates(CHIBBs, K, HPL)
fn gh_find_hoistable_candidates(kind: i64) {
    for bb in gh_chi_blocks {
        // stable_sort(CHIs, cmpVN)
        var idx: i64[>..<] = [];
        for j in gh_chi_bb.len { if gh_chi_bb[j] == bb { idx.push(j as i64); } }
        var a: i64 = 1;
        while a < idx.len {
            var b = a;
            while b > 0 {
                let x = idx[b - 1];
                let y = idx[b];
                let lt = gh_chi_v1[y] < gh_chi_v1[x] || (gh_chi_v1[y] == gh_chi_v1[x] && gh_vn2_lt(gh_chi_v2[y], gh_chi_v2[x], kind));
                if lt { idx[b - 1] = y; idx[b] = x; b -= 1; } else { break; }
            }
            a += 1;
        }
        let ti = block_terminator(bb);
        var s: i64 = 0;
        while s < idx.len {
            var e = s + 1;
            while e < idx.len && gh_chi_v1[idx[e]] == gh_chi_v1[idx[s]] && gh_chi_v2[idx[e]] == gh_chi_v2[idx[s]] { e += 1; }
            // checkSafety(PrevIt..PHIIt)
            var safe_i: i32[>..<] = [];
            var safe_d: i32[>..<] = [];
            var nbbs = flag_int("gvn-hoist-max-bbs", 4);
            for q in s..e {
                let j = idx[q];
                let insn = gh_chi_i[j];
                if insn < 0 { continue; }
                if vals[ti].first_use >= 0 {
                    var uses_t = false;
                    for o in nops(insn) { if op(insn, o) == ti { uses_t = true; } }
                    if uses_t { continue; }
                }
                if kind == GH_SCALAR {
                    if !gh_idf_walk(inst_parent(insn), bb, -1, -1, false, nbbs) { safe_i.push(insn); safe_d.push(gh_chi_dest[j]); }
                } else {
                    let ud = mssa_access_of(insn);
                    if ud >= 0 && gh_safe_to_hoist_ld_st(ti, insn, ud, kind, nbbs) { safe_i.push(insn); safe_d.push(gh_chi_dest[j]); }
                }
            }
            if gh_value_anticipable(safe_d, ti) {
                gh_hp_bb.push(bb);
                gh_hp_at.push(gh_hp_insts.len);
                gh_hp_n.push(safe_i.len);
                for x in safe_i { gh_hp_insts.push(x); }
            }
            s = e;
        }
    }
}

// the second half of a VN key: a load's is its Type* (pointer order is not reproducible)
fn gh_vn2_lt(a: i64, b: i64, kind: i64) -> bool {
    if a == b { return false; }
    if kind == GH_LOAD && a >= 0 && b >= 0 { fatal("GVNHoist: loads of one pointer with different types in one CHI list (Type* order) are not supported"); }
    // InvalidVN = ~2 is the largest uintptr_t value but one
    let ua = if a == GH_INVALID_VN { 0x7FFFFFFFFFFFFFFE } else { a };
    let ub = if b == GH_INVALID_VN { 0x7FFFFFFFFFFFFFFE } else { b };
    return ua < ub;
}

fn gh_compute_insertion_points(tab: i64, kind: i64) {
    // Ranks: the keys of this table, sorted by the rank of their first instruction
    var keys: i64[>..<] = [];
    for x in gh_tk1.len { if gh_tab[x] == tab { keys.push(x as i64); } }
    var a: i64 = 1;
    while a < keys.len {
        var b = a;
        while b > 0 && gh_rank(gh_tins[gh_tins_at[keys[b]]]) < gh_rank(gh_tins[gh_tins_at[keys[b - 1]]]) {
            let t = keys[b]; keys[b] = keys[b - 1]; keys[b - 1] = t; b -= 1;
        }
        a += 1;
    }
    gh_chi_bb.clear(); gh_chi_v1.clear(); gh_chi_v2.clear(); gh_chi_dest.clear(); gh_chi_i.clear(); gh_chi_blocks.clear();
    gh_in_bb.clear(); gh_in_v1.clear(); gh_in_v2.clear(); gh_in_i.clear();
    var v: i32[>..<] = [];
    var vn_blocks: i32[>..<] = [];
    var idf: i32[>..<] = [];
    for key in keys {
        gh_key_insts(key, v);
        if v.len < 2 { continue; }
        vn_blocks.clear();
        for i in v { let b = inst_parent(i); if !gh_has_eh(b) && !gh_contains(vn_blocks, b) { vn_blocks.push(b); } }
        gh_reverse_idf(vn_blocks, idf);
        for i in v { gh_in_bb.push(inst_parent(i)); gh_in_v1.push(gh_tk1[key]); gh_in_v2.push(gh_tk2[key]); gh_in_i.push(i); }
        for ib in idf {
            for i in v {
                if dt_properly_dominates_block(DT_DOM, ib, inst_parent(i)) { gh_push_chi(ib, gh_tk1[key], gh_tk2[key]); }
            }
        }
    }
    gh_insert_chi();
    gh_find_hoistable_candidates(kind);
}

// ---------------------------------------------------------------------------------------------
// hoist

fn gh_all_operands_available(i: i32, hp: i32) -> bool {
    for k in nops(i) {
        let o = op(i, k);
        if o >= 0 && is_inst(o) && !dt_dominates_block(DT_DOM, inst_parent(o), hp) { return false; }
    }
    return true;
}
recursive fn gh_all_gep_operands_available(i: i32, hp: i32) -> bool {
    for k in nops(i) {
        let o = op(i, k);
        if o >= 0 && is_inst(o) && !dt_dominates_block(DT_DOM, inst_parent(o), hp) {
            if iop(o) == OP_GEP {
                if !gh_all_gep_operands_available(o, hp) { return false; }
            } else {
                return false;
            }
        }
    }
    return true;
}

// makeGepsAvailable(Repl, HoistPt, InstructionsToHoist, Gep)
recursive fn gh_make_geps_available(repl: i32, hp: i32, hp_at: i64, hp_n: i64, gep: i32) {
    let cl = inst_clone(gep);
    for k in nops(gep) {
        let o = op(gep, k);
        if o >= 0 && is_inst(o) {
            if dt_dominates_block(DT_DOM, inst_parent(o), hp) { continue; }
            if iop(o) == OP_GEP { gh_make_geps_available(cl, hp, hp_at, hp_n, o); }
        }
    }
    inst_insert_before(cl, block_terminator(hp));
    gvn_drop_unknown_md(cl, []);
    for x in hp_at..(hp_at + hp_n) {
        let other = gh_hp_insts[x];
        let og = if iop(other) == OP_LOAD { op(other, 0) } else { op(other, 1) };
        if !is_inst_op(og, OP_GEP) { fatal("internal: GVNHoist: cast<GetElementPtrInst> failed"); }
        and_ir_flags(cl, og);
        if og != gep {
            apply_merged_location(cl, inst_get_md(cl, MDK_DBG), inst_get_md(og, MDK_DBG));
        }
    }
    for k in nops(repl) { if op(repl, k) == gep { set_op(repl, k, cl); } }
}

fn gh_make_gep_operands_available(repl: i32, hp: i32, hp_at: i64, hp_n: i64) -> bool {
    var gep: i32 = -1;
    var val: i32 = -1;
    if iop(repl) == OP_LOAD {
        if is_inst_op(op(repl, 0), OP_GEP) { gep = op(repl, 0); }
    } else if iop(repl) == OP_STORE {
        if is_inst_op(op(repl, 1), OP_GEP) { gep = op(repl, 1); }
        let v = op(repl, 0);
        if is_inst(v) {
            val = v;
            if iop(v) == OP_GEP {
                if !gh_all_gep_operands_available(v, hp) { return false; }
            } else if !dt_dominates_block(DT_DOM, inst_parent(v), hp) { return false; }
        }
    }
    if gep < 0 || !gh_all_gep_operands_available(gep, hp) { return false; }
    gh_make_geps_available(repl, hp, hp_at, hp_n, gep);
    if val >= 0 && iop(val) == OP_GEP { gh_make_geps_available(repl, hp, hp_at, hp_n, val); }
    return true;
}

// updateAlignment(I, Repl)
fn gh_update_alignment(i: i32, repl: i32) {
    let o = iop(repl);
    if o == OP_LOAD || o == OP_STORE {
        let a = insts[inst_of(repl)].align;
        let b = insts[inst_of(i)].align;
        if b < a { insts[inst_of(repl)].align = b; }
    } else if o == OP_ALLOCA {
        let a = insts[inst_of(repl)].align;
        let b = insts[inst_of(i)].align;
        if b > a { insts[inst_of(repl)].align = b; }
    }
}

fn gh_remove_and_replace(hp_at: i64, hp_n: i64, repl: i32, dest: i32, move_access: bool) -> i64 {
    let nma = mssa_access_of(repl);
    if move_access && nma >= 0 { msu_move_to_place(nma, dest, MSP_BEFORE_TERMINATOR); }
    var nr: i64 = 0;
    for x in hp_at..(hp_at + hp_n) {
        let i = gh_hp_insts[x];
        if i == repl { continue; }
        nr += 1;
        gh_update_alignment(i, repl);
        if nma >= 0 {
            let old = mssa_access_of(i);
            msu_rauw(old, nma);
            msu_remove_memory_access(old, false);
        }
        combine_metadata_for_cse(repl, i, true);
        and_ir_flags(repl, i);
        rauw(i, repl);
        mdep_remove_instruction(i);
        inst_erase_from_parent(i);
    }
    if nma >= 0 {
        // raMPHIuw: the MemoryPhis that only see NewMemAcc
        var phis: i32[>..<] = [];
        var u = macc[nma].first_use;
        while u >= 0 {
            let us = mssa_use_user(u);
            if macc[us].kind == MAK_PHI && !gh_contains(phis, us) { phis.push(us); }
            u = mssa_use_next(u);
        }
        for p in phis {
            var all = true;
            for k in mphi_n(p) { if mphi_val(p, k) != nma { all = false; } }
            if all {
                msu_rauw(p, nma);
                msu_remove_memory_access(p, false);
            }
        }
    }
    return nr;
}

// hoist(HPL): (scalars hoisted, memory instructions hoisted)
fn gh_hoist() -> i64, i64 {
    var ni: i64 = 0;
    var nm: i64 = 0;
    for h in gh_hp_bb.len {
        let dest = gh_hp_bb[h];
        let at = gh_hp_at[h];
        let n = gh_hp_n[h];
        var repl: i32 = -1;
        for x in at..(at + n) {
            let i = gh_hp_insts[x];
            if inst_parent(i) == dest && (repl < 0 || gh_first_in_bb(i, repl)) { repl = i; }
        }
        var move_access = true;
        if repl >= 0 {
            move_access = false;
        } else {
            repl = gh_hp_insts[at];
            if !gh_all_operands_available(repl, dest) {
                if !gh_make_gep_operands_available(repl, dest, at, n) { continue; }
            }
            let last = block_terminator(dest);
            mdep_remove_instruction(repl);
            inst_move_before(repl, last);
            gh_set_dfs(repl, gh_dfs(last));
            gh_set_dfs(last, gh_dfs(last) + 1);
        }
        scf_drop_location(repl);
        gh_remove_and_replace(at, n, repl, dest, move_access);
        let o = iop(repl);
        if o == OP_LOAD || o == OP_STORE || o == OP_CALL { nm += 1; } else { ni += 1; }
    }
    return ni, nm;
}

// hoistExpressions(F)
fn gh_hoist_expressions(fv: i32) -> i64, i64 {
    gh_tk1.clear(); gh_tk2.clear(); gh_tab.clear(); gh_tins_at.clear(); gh_tins_n.clear(); gh_tins.clear();
    gh_tnext.clear(); gh_tlast.clear();
    let max_depth = flag_int("gvn-hoist-max-depth", 100);
    var dfs: i32[>..<] = [];
    gh_dfs_blocks(fv, dfs);
    for bb in dfs {
        var nb: i64 = 0;
        var i = block_first(bb);
        while i >= 0 {
            let next = inst_next(i);
            if !guaranteed_to_transfer(i) { if !gh_contains(gh_barrier, bb) { gh_barrier.push(bb); } break; }
            if max_depth != -1 { let c = nb; nb += 1; if c >= max_depth { break; } }
            if is_terminator(i) { break; }
            let o = iop(i);
            if o == OP_LOAD {
                if ghx_is_simple(i) { gh_tab_insert(1, vn_lookup_or_add(op(i, 0)), vals[i].ty as i64, i); }
            } else if o == OP_STORE {
                if ghx_is_simple(i) {
                    let p = vn_lookup_or_add(op(i, 1));
                    let v = vn_lookup_or_add(op(i, 0));
                    gh_tab_insert(2, p, v, i);
                }
            } else if o == OP_CALL {
                let id = inst_iid(i);
                if id == IID_assume || id == IID_sideeffect { i = next; continue; }
                if inst_may_have_side_effects(i) { break; }
                if call_has_fn_attr(i, AK_Convergent) { break; }
                let vn = vn_lookup_or_add(i);
                if call_does_not_access_memory(i) { gh_tab_insert(3, vn, GH_INVALID_VN, i); }
                else if call_only_reads_memory(i) { gh_tab_insert(4, vn, GH_INVALID_VN, i); }
                else { gh_tab_insert(5, vn, GH_INVALID_VN, i); }
            } else if o != OP_GEP {
                gh_tab_insert(0, vn_lookup_or_add(i), GH_INVALID_VN, i);
            }
            i = next;
        }
    }
    gh_hp_bb.clear(); gh_hp_at.clear(); gh_hp_n.clear(); gh_hp_insts.clear();
    gh_compute_insertion_points(0, GH_SCALAR);
    gh_compute_insertion_points(1, GH_LOAD);
    gh_compute_insertion_points(2, GH_STORE);
    gh_compute_insertion_points(3, GH_SCALAR);
    gh_compute_insertion_points(4, GH_LOAD);
    gh_compute_insertion_points(5, GH_STORE);
    return gh_hoist();
}

// LoadInst / StoreInst::isSimple: not atomic, not volatile
fn ghx_is_simple(i: i32) -> bool { insts[inst_of(i)].ord == 0 && (insts[inst_of(i)].bits & 1) == 0 }

// depth_first(&F.getEntryBlock())
fn gh_dfs_blocks(fv: i32, out: i32[>..<]&) {
    var seen: i32[>..<] = [];
    var st_b: i32[>..<] = [];
    var st_k: i64[>..<] = [];
    let e = func_entry(fv);
    out.push(e); seen.push(e); st_b.push(e); st_k.push(0);
    while st_b.len > 0 {
        let top = st_b.len - 1;
        let b = st_b[top];
        let k = st_k[top];
        if k >= block_nsucc(b) { st_b.pop(); st_k.pop(); continue; }
        st_k[top] = k + 1;
        let s = block_succ(b, k);
        if gh_contains(seen, s) { continue; }
        seen.push(s); out.push(s); st_b.push(s); st_k.push(0);
    }
}

fn gvn_hoist_run(fv: i32) -> u32 {
    gh_fn = fv;
    tli_cur_fn = fv;
    dt_get(fv, DT_DOM);
    dt_get(fv, DT_POST);
    aa_begin(fv);
    mdep_begin(fv);
    mssa_get(fv);
    msu_reset();
    mssa_ensure_optimized();
    gh_q = aq_push(CA_SIMPLE);
    // VN.setDomTree / setAliasAnalysis / setMemDep (no MemorySSA)
    let s_md = gv_md; let s_mssa = gv_mssa; let s_mssa_en = gv_mssa_enabled; let s_fn = gv_fn;
    gv_md = true; gv_mssa = false; gv_mssa_enabled = false; gv_fn = fv;
    vn_clear();
    gh_nargs = func_nargs(fv);
    gh_dfsn.clear();
    gh_se_known.clear(); gh_se_val.clear(); gh_barrier.clear();
    var dfs: i32[>..<] = [];
    gh_dfs_blocks(fv, dfs);
    var bbi: i64 = 0;
    for bb in dfs {
        bbi += 1;
        gh_set_dfs(bb, bbi);
        var n: i64 = 0;
        var i = block_first(bb);
        while i >= 0 { n += 1; gh_set_dfs(i, n); i = inst_next(i); }
    }
    var res = false;
    var chain: i64 = 0;
    let max_chain = flag_int("gvn-hoist-max-chain-length", 10);
    loop {
        if max_chain != -1 { chain += 1; if chain >= max_chain { break; } }
        let a, b = gh_hoist_expressions(fv);
        if a + b == 0 { break; }
        if b > 0 { vn_clear(); }
        res = true;
    }
    gv_md = s_md; gv_mssa = s_mssa; gv_mssa_enabled = s_mssa_en; gv_fn = s_fn;
    aq_pop(gh_q);
    mdep_end();
    if !res { return PA_ALL; }
    return ((1 as u32) << A_DOMTREE) | ((1 as u32) << A_MEMORYSSA);
}
