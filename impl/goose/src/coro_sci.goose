// SuspendCrossingInfo and rematerialization for CoroSplit. Ports:
//   llvm/lib/Transforms/Coroutines/SuspendCrossingInfo.cpp, llvm/include/llvm/Transforms/Coroutines/SuspendCrossingInfo.h
//     (whole; blocks are numbered in function order instead of pointer order, which only renames the bit
//     positions),
//   llvm/lib/Transforms/Coroutines/MaterializationUtils.cpp (whole: RematGraph, rewriteMaterializableInstructions,
//     defaultMaterializable, doRematerializations).
import std;
import ir;
import irutil;
import instinfo;
import calls;
import gen_iids;
import gen_attrs;
import coro_base;
import coro_shape;

// ---------------------------------------------------------------------------------------------
// SuspendCrossingInfo

var sci_idx = hm_new();          // block -> index
var sci_blocks: i32[>..<];
var sci_words: i64 = 0;
var sci_consumes: u64[>..<];     // block index * sci_words
var sci_kills: u64[>..<];
var sci_killloop: bool[>..<];
var sci_changed: bool[>..<];
var sci_always: bool[>..<];
var sci_never: bool[>..<];
var sci_rpo: i32[>..<];          // block indices in RPO
var sci_save_k: u64[>..<];
var sci_save_c: u64[>..<];

fn sci_bi(bb: i32) -> i64 {
    let r = hm_get(sci_idx, (bb as i64) as u64, -1);
    if r < 0 { fatal("internal: SuspendCrossingInfo: unknown block"); }
    return r;
}
fn sci_bit(arr: u64[>..<]&, b: i64, i: i64) -> bool { (arr[b * sci_words + i / 64] & ((1 as u64) << ((i % 64) as u64))) != 0 }
fn sci_set_never(b: i64) { sci_always[b] = false; sci_never[b] = true; }
fn sci_mark_suspend_block(bb: i32) {
    let b = sci_bi(bb);
    sci_always[b] = true; sci_never[b] = false;
    for w in sci_words { sci_kills[b * sci_words + w] |= sci_consumes[b * sci_words + w]; }
}

// post_order from the entry (successors in order), then reversed
fn cor_rpo(f: i32, out: i32[>..<]&) {
    out.clear();
    var seen = hm_new();
    var sb: i32[>..<] = [];
    var sk: i64[>..<] = [];
    let e = func_entry(f);
    hm_put(seen, (e as i64) as u64, 1);
    sb.push(e); sk.push(0);
    while sb.len > 0 {
        let top = sb.len - 1;
        let n = sb[top];
        if sk[top] < block_nsucc(n) {
            let c = block_succ(n, sk[top]);
            sk[top] = sk[top] + 1;
            if !hm_has(seen, (c as i64) as u64) { hm_put(seen, (c as i64) as u64, 1); sb.push(c); sk.push(0); }
            continue;
        }
        out.push(n);
        sb.pop(); sk.pop();
    }
    // reverse
    var i: i64 = 0;
    var j = out.len - 1;
    while i < j { let t = out[i]; out[i] = out[j]; out[j] = t; i++; j--; }
}

fn sci_compute(init: bool) -> bool {
    var changed = false;
    for b in sci_rpo {
        let bb = sci_blocks[b];
        if !init {
            var all_unchanged = true;
            each_pred(bb) { p => if sci_changed[sci_bi(p)] { all_unchanged = false; } };
            if all_unchanged { sci_changed[b] = false; continue; }
        }
        for w in sci_words { sci_save_c[w] = sci_consumes[b * sci_words + w]; sci_save_k[w] = sci_kills[b * sci_words + w]; }
        each_pred(bb) { p =>
            let pi = sci_bi(p);
            for w in sci_words {
                sci_consumes[b * sci_words + w] |= sci_consumes[pi * sci_words + w];
                sci_kills[b * sci_words + w] |= sci_kills[pi * sci_words + w];
                if sci_always[pi] { sci_kills[b * sci_words + w] |= sci_consumes[pi * sci_words + w]; }
            }
        };
        if sci_always[b] {
            for w in sci_words { sci_kills[b * sci_words + w] |= sci_consumes[b * sci_words + w]; }
        } else if sci_never[b] {
            for w in sci_words { sci_kills[b * sci_words + w] = 0; }
        } else {
            if sci_bit(sci_kills, b, b) { sci_killloop[b] = true; }
            sci_kills[b * sci_words + b / 64] &= ~((1 as u64) << ((b % 64) as u64));
        }
        if !init {
            var ch = false;
            for w in sci_words {
                if sci_save_c[w] != sci_consumes[b * sci_words + w] || sci_save_k[w] != sci_kills[b * sci_words + w] { ch = true; }
            }
            sci_changed[b] = ch;
            if ch { changed = true; }
        }
    }
    return changed;
}

// SuspendCrossingInfo(F, Shape)
fn sci_build(f: i32) {
    hm_clear(sci_idx);
    sci_blocks.clear();
    var b = func_first_block(f);
    while b >= 0 { hm_put(sci_idx, (b as i64) as u64, sci_blocks.len); sci_blocks.push(b); b = block_next(b); }
    let n = sci_blocks.len;
    sci_words = (n + 63) / 64;
    sci_consumes.clear(); sci_kills.clear();
    sci_consumes.resize(n * sci_words, 0); sci_kills.resize(n * sci_words, 0);
    sci_save_c.clear(); sci_save_k.clear();
    sci_save_c.resize(sci_words, 0); sci_save_k.resize(sci_words, 0);
    sci_killloop.clear(); sci_changed.clear(); sci_always.clear(); sci_never.clear();
    sci_killloop.resize(n, false); sci_changed.resize(n, true); sci_always.resize(n, false); sci_never.resize(n, false);
    for i in n { sci_consumes[i * sci_words + i / 64] |= (1 as u64) << ((i % 64) as u64); }
    for ce in cs_ends { sci_set_never(sci_bi(inst_parent(ce))); }
    for ir in cs_in_ramp {
        var u = first_use(ir);
        while u >= 0 {
            let us = uses[u].user;
            if is_inst(us) && iop(us) == OP_CONDBR {
                let tb = term_succ(us, 0);
                if single_pred(tb) >= 0 { sci_set_never(sci_bi(tb)); }
            }
            u = use_next(u);
        }
    }
    for s in cs_suspends {
        sci_mark_suspend_block(inst_parent(s));
        let save = cor_suspend_save(s);
        if save >= 0 { sci_mark_suspend_block(inst_parent(save)); }
    }
    var rpo: i32[>..<] = [];
    cor_rpo(f, rpo);
    sci_rpo.clear();
    for bb in rpo { sci_rpo.push(sci_bi(bb) as i32); }
    let _ = sci_compute(true);
    while sci_compute(false) { }
}

fn sci_has_path_crossing(from: i32, to: i32) -> bool { sci_bit(sci_kills, sci_bi(to), sci_bi(from)) }
fn sci_has_path_or_loop_crossing(from: i32, to: i32) -> bool {
    let fi = sci_bi(from);
    let ti = sci_bi(to);
    return sci_bit(sci_kills, ti, fi) || (from == to && sci_killloop[ti]);
}
// isDefinitionAcrossSuspend(DefBB, U)
fn sci_across_bb(def_bb: i32, u: i32) -> bool {
    if iop(u) == OP_PHI && nops(u) > 1 { return false; }
    var ubb = inst_parent(u);
    let id = cor_iid(u);
    if id == IID_coro_suspend_retcon || id == IID_coro_suspend_async {
        ubb = single_pred(ubb);
        if ubb < 0 { fatal("internal: coro: should have split coro.suspend into its own block"); }
    }
    return sci_has_path_crossing(def_bb, ubb);
}
// isDefinitionAcrossSuspend(Value &V, User *U)
fn sci_across(v: i32, u: i32) -> bool {
    if is_arg(v) { return sci_across_bb(func_entry(cs_f), u); }
    var dbb = inst_parent(v);
    if cor_is_any_suspend(v) {
        dbb = cor_single_succ(dbb);
        if dbb < 0 { fatal("internal: coro: should have split coro.suspend into its own block"); }
    }
    return sci_across_bb(dbb, u);
}
// BasicBlock::getSingleSuccessor
fn cor_single_succ(bb: i32) -> i32 {
    let t = block_terminator(bb);
    if t < 0 { return -1; }
    let n = term_nsucc(t);
    if n == 0 { return -1; }
    let s = term_succ(t, 0);
    for k in 1..n { if term_succ(t, k) != s { return -1; } }
    return s;
}

// ---------------------------------------------------------------------------------------------
// MaterializationUtils

// defaultMaterializable
fn cor_materializable(v: i32) -> bool {
    let o = iop(v);
    if is_cast_op(o) || o == OP_GEP || is_binary_op(o) || o == OP_FNEG || o == OP_ICMP || o == OP_FCMP || o == OP_SELECT { return true; }
    let id = cor_iid(v);
    if id == 0 { return false; }
    return id == IID_fabs || id == IID_sqrt || id == IID_sin || id == IID_cos || id == IID_exp2 || id == IID_log2 ||
        id == IID_minnum || id == IID_maxnum || id == IID_minimum || id == IID_maximum || id == IID_copysign || id == IID_ldexp ||
        id == IID_fptoui_sat || id == IID_fptosi_sat || id == IID_is_fpclass ||
        id == IID_floor || id == IID_ceil || id == IID_trunc || id == IID_rint || id == IID_nearbyint || id == IID_round || id == IID_roundeven ||
        id == IID_ctpop || id == IID_ctlz || id == IID_cttz || id == IID_bitreverse ||
        id == IID_sadd_sat || id == IID_uadd_sat || id == IID_ssub_sat || id == IID_usub_sat ||
        id == IID_smax || id == IID_smin || id == IID_umax || id == IID_umin;
}

// A SpillInfo-shaped list: (def, user) pairs in insertion order of the def, users in push order.
// sp_defs[k] owns sp_users[sp_first[k] ..] linked through sp_next.
struct RgNode { inst: i32, first_edge: i32, nedges: i32 }
var rg_nodes: RgNode[>..<];
var rg_edges: i32[>..<];         // operand node ids
var rg_map = hm_new();           // inst -> node (Remats)
var rg_queue: i32[>..<];         // the WorkList deque (node ids)
var rg_qhead: i64 = 0;

// RematGraph::addNode
fn rg_add_node(n: i32, first_use: i32) {
    let inst = rg_nodes[n].inst;
    if hm_has(rg_map, (inst as i64) as u64) { return; }
    hm_put(rg_map, (inst as i64) as u64, n as i64);
    rg_nodes[n].first_edge = rg_edges.len as i32;
    // the edges of n go into a scratch list first: later nodes may push edges of their own only after n is done
    for k in nops(inst) {
        let d = op(inst, k);
        if !is_inst(d) || !cor_materializable(d) || !sci_across(d, first_use) { continue; }
        let ex = hm_get(rg_map, (d as i64) as u64, -1);
        if ex >= 0 { rg_edges.push(ex as i32); continue; }
        var found: i32 = -1;
        for q in rg_qhead..rg_queue.len { if rg_nodes[rg_queue[q]].inst == d { found = rg_queue[q]; break; } }
        if found >= 0 { rg_edges.push(found); continue; }
        let c = rg_nodes.len as i32;
        rg_nodes.push(RgNode { inst: d, first_edge: -1, nedges: 0 });
        rg_edges.push(c);
        rg_queue.push(c);
    }
    rg_nodes[n].nedges = (rg_edges.len as i32) - rg_nodes[n].first_edge;
}

// RematGraph(I) + ReversePostOrderTraversal: the instructions to rematerialize, the use first
fn rg_build(i: i32, out: i32[>..<]&) {
    rg_nodes.clear(); rg_edges.clear(); hm_clear(rg_map); rg_queue.clear(); rg_qhead = 0;
    rg_nodes.push(RgNode { inst: i, first_edge: -1, nedges: 0 });
    rg_add_node(0, i);
    while rg_qhead < rg_queue.len {
        let n = rg_queue[rg_qhead];
        rg_qhead++;
        rg_add_node(n, i);
    }
    // post order over Operands from node 0
    out.clear();
    var seen = hm_new();
    var sb: i32[>..<] = [];
    var sk: i64[>..<] = [];
    hm_put(seen, 0, 1);
    sb.push(0); sk.push(0);
    while sb.len > 0 {
        let top = sb.len - 1;
        let n = sb[top];
        if sk[top] < rg_nodes[n].nedges as i64 {
            let c = rg_edges[rg_nodes[n].first_edge + sk[top]];
            sk[top] = sk[top] + 1;
            if !hm_has(seen, (c as i64) as u64) { hm_put(seen, (c as i64) as u64, 1); sb.push(c); sk.push(0); }
            continue;
        }
        out.push(rg_nodes[n].inst);
        sb.pop(); sk.pop();
    }
    var a: i64 = 0;
    var b = out.len - 1;
    while a < b { let t = out[a]; out[a] = out[b]; out[b] = t; a++; b--; }
}

// coro::doRematerializations
fn cor_do_rematerializations(f: i32) {
    if func_has_fn_attr(f, AK_OptimizeNone) { return; }
    // Spills: for every materializable def, its users across a suspend (MapVector order)
    var users: i32[>..<] = [];          // all users in Spills order (defs in instruction order)
    var b = func_first_block(f);
    while b >= 0 {
        var i = block_first(b);
        while i >= 0 {
            if cor_materializable(i) {
                var ul: i32[>..<] = [];
                var u = first_use(i);
                while u >= 0 { ul.push(uses[u].user); u = use_next(u); }
                for us in ul { if sci_across(i, us) { users.push(us); } }
            }
            i = inst_next(i);
        }
        b = block_next(b);
    }
    // AllRemats: one graph per distinct use, in first-seen order
    var useq: i32[>..<] = [];
    var useen = hm_new();
    for us in users { if !hm_has(useen, (us as i64) as u64) { hm_put(useen, (us as i64) as u64, 1); useq.push(us); } }
    // graphs are built before rewriting starts (all of them, as LLVM's AllRemats)
    var gstart: i64[>..<] = [];
    var gnodes: i32[>..<] = [];
    var order: i32[>..<] = [];
    for us in useq {
        rg_build(us, order);
        gstart.push(gnodes.len);
        for x in order { gnodes.push(x); }
    }
    gstart.push(gnodes.len);
    // rewriteMaterializableInstructions
    var fin_use: i32[>..<] = [];
    var fin_def: i32[>..<] = [];
    var fin_remat: i32[>..<] = [];
    var processed: i32[>..<] = [];
    for g in useq.len {
        let use = useq[g];
        processed.clear();
        var ip_bb = inst_parent(use);
        var ip = first_insertion_pt_cor(ip_bb);
        var ip_head = true;
        if cor_is_any_suspend(use) {
            let pb = single_pred(inst_parent(use));
            if pb < 0 { fatal("internal: coro: malformed coro suspend instruction"); }
            ip_bb = pb;
            ip = block_terminator(pb);
            ip_head = false;
        }
        for k in (gstart[g] + 1)..gstart[g + 1] {
            let d = gnodes[k];
            let cm = inst_clone(d);
            inst_insert_at(cm, ip_bb, ip, ip_head);
            if vals[d].name >= 0 { set_name(cm, val_name(d)); }
            ip = cm;
            ip_head = false;
            for p in processed { inst_replace_uses_of_with(p, d, cm); }
            for j in nops(use) { if op(use, j) == d { fin_use.push(use); fin_def.push(d); fin_remat.push(cm); } }
            processed.push(cm);
        }
    }
    for k in fin_use.len {
        let u = fin_use[k];
        if is_dead(u) { continue; }
        if iop(u) == OP_PHI {
            rauw(u, fin_remat[k]);
            inst_erase_from_parent(u);
            continue;
        }
        inst_replace_uses_of_with(u, fin_def[k], fin_remat[k]);
    }
}

// BasicBlock::getFirstInsertionPt (-1 = end)
fn first_insertion_pt_cor(bb: i32) -> i32 {
    var i = block_first(bb);
    while i >= 0 && (iop(i) == OP_PHI || inst_is_eh_pad_cor(i)) { i = inst_next(i); }
    return i;
}
fn inst_is_eh_pad_cor(i: i32) -> bool {
    let o = iop(i);
    return o == OP_LANDINGPAD || o == OP_CLEANUPPAD || o == OP_CATCHPAD || o == OP_CATCHSWITCH;
}
// User::replaceUsesOfWith
fn inst_replace_uses_of_with(u: i32, from: i32, to: i32) {
    for k in nops(u) { if op(u, k) == from { set_op(u, k, to); } }
}
