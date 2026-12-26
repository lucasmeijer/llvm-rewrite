// Profile inference (profi): port of llvm/lib/Transforms/Utils/SampleProfileInference.cpp (MinCostMaxFlow,
// FlowAdjuster, initializeNetwork, assignBlockCosts, assignJumpCosts, extractWeights, applyFlowInference) and the
// SampleProfileInference<Function> template of llvm/include/llvm/Transforms/Utils/SampleProfileInference.h
// (apply, createFlowFunction) with the Function specializations in llvm/lib/Transforms/IPO/SampleProfile.cpp
// (isExit, findUnlikelyJumps).
import std;
import ir;
import irutil;
import flags;
import scev;

let PFI_INF: i64 = 1125899906842624;          // 1 << 50
let PFI_COST_UNLIKELY: i64 = 1073741824;      // 1 << 30
let PFI_MAX_DFS_CALLS: u64 = 10;

// ---------------------------------------------------------------------------------------------
// FlowFunction

var pfb_weight: u64[>..];
var pfb_unknown: bool[>..];
var pfb_unlikely: bool[>..];
var pfb_flow: u64[>..];
var pfb_succ_at: i64[>..];    // SuccJumps / PredJumps: runs of jump ids in pfb_lists
var pfb_succ_n: i64[>..];
var pfb_pred_at: i64[>..];
var pfb_pred_n: i64[>..];
var pfb_lists: i64[>..];
var pfj_src: u64[>..];
var pfj_dst: u64[>..];
var pfj_weight: u64[>..];
var pfj_unknown: bool[>..];
var pfj_unlikely: bool[>..];
var pfj_flow: u64[>..];
var pf_entry: u64 = 0;

fn pf_nblocks() -> i64 { pfb_weight.len }
fn pf_is_entry(b: i64) -> bool { pfb_pred_n[b] == 0 }
fn pf_is_exit(b: i64) -> bool { pfb_succ_n[b] == 0 }
fn pf_succ(b: i64, k: i64) -> i64 { pfb_lists[pfb_succ_at[b] + k] }
fn pf_pred(b: i64, k: i64) -> i64 { pfb_lists[pfb_pred_at[b] + k] }
fn pf_reset() {
    pfb_weight.resize(0); pfb_unknown.resize(0); pfb_unlikely.resize(0); pfb_flow.resize(0);
    pfb_succ_at.resize(0); pfb_succ_n.resize(0); pfb_pred_at.resize(0); pfb_pred_n.resize(0); pfb_lists.resize(0);
    pfj_src.resize(0); pfj_dst.resize(0); pfj_weight.resize(0); pfj_unknown.resize(0); pfj_unlikely.resize(0); pfj_flow.resize(0);
}
fn pf_add_block(w: u64, unknown: bool) {
    pfb_weight.push(w); pfb_unknown.push(unknown); pfb_unlikely.push(false); pfb_flow.push(0);
    pfb_succ_at.push(0); pfb_succ_n.push(0); pfb_pred_at.push(0); pfb_pred_n.push(0);
}
fn pf_add_jump(s: u64, d: u64, w: u64, unknown: bool) {
    pfj_src.push(s); pfj_dst.push(d); pfj_weight.push(w); pfj_unknown.push(unknown); pfj_unlikely.push(false); pfj_flow.push(0);
}
// SuccJumps / PredJumps in jump order
fn pf_link() {
    let nb = pf_nblocks();
    pfb_lists.resize(0);
    for b in nb {
        pfb_succ_at[b] = pfb_lists.len;
        var n: i64 = 0;
        for j in pfj_src.len { if pfj_src[j] == (b as u64) { pfb_lists.push(j); n++; } }
        pfb_succ_n[b] = n;
        pfb_pred_at[b] = pfb_lists.len;
        n = 0;
        for j in pfj_src.len { if pfj_dst[j] == (b as u64) { pfb_lists.push(j); n++; } }
        pfb_pred_n[b] = n;
    }
}

// ---------------------------------------------------------------------------------------------
// MinCostMaxFlow (edges in a CSR: each node's edges in insertion order; rev = the partner's global index)

var mcf_n: i64 = 0;
var mcf_source: i64 = 0;
var mcf_target: i64 = 0;
var mcf_even: bool = false;
// pending edges (Src side and Dst side of each addEdge)
var mcfp_from: i64[>..];
var mcfp_dst: i64[>..];
var mcfp_cap: i64[>..];
var mcfp_cost: i64[>..];
var mcfp_rev: i64[>..];       // the index of the partner in the pending list
// CSR
var mcf_at: i64[>..];
var mcf_cnt: i64[>..];
var mcf_dst: i64[>..];
var mcf_cap: i64[>..];
var mcf_cost: i64[>..];
var mcf_flow: i64[>..];
var mcf_rev: i64[>..];
var mcf_short: bool[>..];
var mcf_aug: u64[>..];
// nodes
var mcn_dist: i64[>..];
var mcn_pnode: i64[>..];
var mcn_pedge: i64[>..];     // the global edge index of the parent edge
var mcn_taken: bool[>..];
var mcn_frac: f64[>..];
var mcn_int: u64[>..];
var mcn_disc: u64[>..];
var mcn_fin: u64[>..];
var mcn_calls: u64[>..];
// AugmentingEdges: per node a run in mcf_augl
var mcn_aug_at: i64[>..];
var mcn_aug_n: i64[>..];
var mcf_augl: i64[>..];

fn mcf_initialize(n: i64, s: i64, t: i64) {
    mcf_n = n; mcf_source = s; mcf_target = t;
    mcfp_from.resize(0); mcfp_dst.resize(0); mcfp_cap.resize(0); mcfp_cost.resize(0); mcfp_rev.resize(0);
}
fn mcf_add_edge_cap(src: i64, dst: i64, cap: i64, cost: i64) {
    let a = mcfp_from.len;
    mcfp_from.push(src); mcfp_dst.push(dst); mcfp_cap.push(cap); mcfp_cost.push(cost); mcfp_rev.push(a + 1);
    mcfp_from.push(dst); mcfp_dst.push(src); mcfp_cap.push(0); mcfp_cost.push(-cost); mcfp_rev.push(a);
}
fn mcf_add_edge(src: i64, dst: i64, cost: i64) { mcf_add_edge_cap(src, dst, PFI_INF, cost); }
fn mcf_build() {
    mcf_at.resize(0); mcf_cnt.resize(0);
    for k in mcf_n { mcf_at.push(0); mcf_cnt.push(0); }
    for e in mcfp_from.len { mcf_cnt[mcfp_from[e]] += 1; }
    var s: i64 = 0;
    for k in mcf_n { mcf_at[k] = s; s += mcf_cnt[k]; }
    var pos: i64[>..<] = [];
    for k in mcf_n { pos.push(mcf_at[k]); }
    var gidx: i64[>..<] = [];
    for e in mcfp_from.len { gidx.push(0); }
    mcf_dst.resize(0); mcf_cap.resize(0); mcf_cost.resize(0); mcf_flow.resize(0); mcf_rev.resize(0); mcf_short.resize(0); mcf_aug.resize(0);
    for e in s { mcf_dst.push(0); mcf_cap.push(0); mcf_cost.push(0); mcf_flow.push(0); mcf_rev.push(0); mcf_short.push(false); mcf_aug.push(0); }
    for e in mcfp_from.len {
        let u = mcfp_from[e];
        let g = pos[u];
        pos[u] += 1;
        gidx[e] = g;
        mcf_dst[g] = mcfp_dst[e];
        mcf_cap[g] = mcfp_cap[e];
        mcf_cost[g] = mcfp_cost[e];
    }
    for e in mcfp_from.len { mcf_rev[gidx[e]] = gidx[mcfp_rev[e]]; }
    mcn_dist.resize(0); mcn_pnode.resize(0); mcn_pedge.resize(0); mcn_taken.resize(0); mcn_frac.resize(0); mcn_int.resize(0);
    mcn_disc.resize(0); mcn_fin.resize(0); mcn_calls.resize(0); mcn_aug_at.resize(0); mcn_aug_n.resize(0); mcf_augl.resize(0);
    for k in mcf_n {
        mcn_dist.push(0); mcn_pnode.push(-1); mcn_pedge.push(-1); mcn_taken.push(false); mcn_frac.push(0.0); mcn_int.push(0);
        mcn_disc.push(0); mcn_fin.push(0); mcn_calls.push(0); mcn_aug_at.push(0); mcn_aug_n.push(0);
    }
}

// findAugmentingPath (SPFA)
fn mcf_find_augmenting_path() -> bool {
    for k in mcf_n { mcn_dist[k] = PFI_INF; mcn_pnode[k] = -1; mcn_pedge[k] = -1; mcn_taken[k] = false; }
    var q: i64[>..<] = [];
    var qh: i64 = 0;
    q.push(mcf_source);
    mcn_dist[mcf_source] = 0;
    mcn_taken[mcf_source] = true;
    while qh < q.len {
        let src = q[qh];
        qh++;
        mcn_taken[src] = false;
        if !mcf_even && mcn_dist[mcf_target] == 0 { break; }
        if mcn_dist[src] > mcn_dist[mcf_target] { continue; }
        for ei in mcf_cnt[src] {
            let e = mcf_at[src] + ei;
            if mcf_flow[e] < mcf_cap[e] {
                let dst = mcf_dst[e];
                let nd = mcn_dist[src] + mcf_cost[e];
                if mcn_dist[dst] > nd {
                    mcn_dist[dst] = nd;
                    mcn_pnode[dst] = src;
                    mcn_pedge[dst] = e;
                    if !mcn_taken[dst] { q.push(dst); mcn_taken[dst] = true; }
                }
            }
        }
    }
    return mcn_dist[mcf_target] != PFI_INF;
}
fn mcf_path_capacity() -> u64 {
    var cap = PFI_INF as u64;
    var now = mcf_target;
    while now != mcf_source {
        let e = mcn_pedge[now];
        let c = (mcf_cap[e] - mcf_flow[e]) as u64;
        if c < cap { cap = c; }
        now = mcn_pnode[now];
    }
    return cap;
}
fn mcf_augment_path(cap: u64) {
    var now = mcf_target;
    while now != mcf_source {
        let e = mcn_pedge[now];
        mcf_flow[e] += cap as i64;
        mcf_flow[mcf_rev[e]] -= cap as i64;
        now = mcn_pnode[now];
    }
}
// identifyShortestEdges
fn mcf_identify_shortest(cap: u64) {
    var minc = cap / 2;
    if minc < 1 { minc = 1; }
    for src in mcf_n {
        if mcn_dist[src] > mcn_dist[mcf_target] { continue; }
        for ei in mcf_cnt[src] {
            let e = mcf_at[src] + ei;
            let dst = mcf_dst[e];
            mcf_short[e] = src != mcf_target && dst != mcf_source && mcn_dist[dst] <= mcn_dist[mcf_target] &&
                mcn_dist[dst] == mcn_dist[src] + mcf_cost[e] && mcf_cap[e] > mcf_flow[e] && ((mcf_cap[e] - mcf_flow[e]) as u64) >= minc;
        }
    }
}
// findAugmentingDAG: the order in `order`
fn mcf_find_augmenting_dag(order: i64[>..<]&) {
    order.resize(0);
    for k in mcf_n { mcn_disc[k] = 0; mcn_fin[k] = 0; mcn_calls[k] = 0; mcn_taken[k] = false; }
    var time: u64 = 0;
    mcn_taken[mcf_target] = true;
    var sn: i64[>..<] = [];
    var se: i64[>..<] = [];
    sn.push(mcf_source); se.push(0);
    time++;
    mcn_disc[mcf_source] = time;
    while sn.len > 0 {
        let top = sn.len - 1;
        let nd = sn[top];
        let ei = se[top];
        if ei < mcf_cnt[nd] {
            let e = mcf_at[nd] + ei;
            let d = mcf_dst[e];
            se[top] = ei + 1;
            if mcf_short[e] {
                if mcn_disc[d] == 0 && mcn_calls[d] < PFI_MAX_DFS_CALLS {
                    time++;
                    mcn_disc[d] = time;
                    sn.push(d); se.push(0);
                    mcn_calls[d] += 1;
                } else if mcn_taken[d] && mcn_fin[d] != 0 {
                    mcn_taken[nd] = true;
                }
            }
        } else {
            let _ = sn.pop();
            let _ = se.pop();
            if !mcn_taken[nd] { mcn_disc[nd] = 0; }
            else {
                time++;
                mcn_fin[nd] = time;
                if nd != mcf_source { mcn_taken[sn[sn.len - 1]] = true; }
                order.push(nd);
            }
        }
    }
    var a: i64 = 0;
    var b = order.len - 1;
    while a < b { let t = order[a]; order[a] = order[b]; order[b] = t; a++; b--; }
    for src in order {
        mcn_aug_at[src] = mcf_augl.len;
        var n: i64 = 0;
        for ei in mcf_cnt[src] {
            let e = mcf_at[src] + ei;
            let dst = mcf_dst[e];
            if mcf_short[e] && mcn_taken[src] && mcn_taken[dst] && mcn_fin[dst] < mcn_fin[src] { mcf_augl.push(e); n++; }
        }
        mcn_aug_n[src] = n;
    }
}
// augmentFlowAlongDAG
fn mcf_augment_dag(order: i64[>..<]&) -> bool {
    for src in order {
        mcn_frac[src] = 0.0;
        mcn_int[src] = 0;
        for k in mcn_aug_n[src] { mcf_aug[mcf_augl[mcn_aug_at[src] + k]] = 0; }
    }
    var maxf = PFI_INF as u64;
    mcn_frac[mcf_source] = 1.0;
    for src in order {
        let deg = mcn_aug_n[src] as u64;
        for k in mcn_aug_n[src] {
            let e = mcf_augl[mcn_aug_at[src] + k];
            let ef = mcn_frac[src] / (deg as f64);
            mcn_frac[mcf_dst[e]] = mcn_frac[mcf_dst[e]] + ef;
            if mcf_cap[e] == PFI_INF { continue; }
            let mi = (((mcf_cap[e] - mcf_flow[e]) as f64) / ef) as! u64;
            if mi < maxf { maxf = mi; }
        }
    }
    if maxf == 0 { return false; }
    mcn_int[mcf_source] = maxf;
    for src in order {
        if src == mcf_target { break; }
        let deg = mcn_aug_n[src] as u64;
        let succf = (mcn_int[src] + deg - 1) / deg;
        for k in mcn_aug_n[src] {
            let e = mcf_augl[mcn_aug_at[src] + k];
            let dst = mcf_dst[e];
            var ef = if mcn_int[src] < succf { mcn_int[src] } else { succf };
            let room = (mcf_cap[e] - mcf_flow[e]) as u64;
            if room < ef { ef = room; }
            mcn_int[dst] += ef;
            mcn_int[src] -= ef;
            mcf_aug[e] += ef;
        }
    }
    mcn_int[mcf_target] = 0;
    var idx = order.len - 1;
    while idx > 0 {
        let src = order[idx - 1];
        for k in mcn_aug_n[src] {
            let e = mcf_augl[mcn_aug_at[src] + k];
            let dst = mcf_dst[e];
            if mcn_int[dst] == 0 { continue; }
            let ef = if mcn_int[dst] < mcf_aug[e] { mcn_int[dst] } else { mcf_aug[e] };
            mcn_int[dst] -= ef;
            mcn_int[src] += ef;
            mcf_aug[e] -= ef;
        }
        idx--;
    }
    var sat = false;
    for src in order {
        for k in mcn_aug_n[src] {
            let e = mcf_augl[mcn_aug_at[src] + k];
            mcf_flow[e] += mcf_aug[e] as i64;
            mcf_flow[mcf_rev[e]] -= mcf_aug[e] as i64;
            if mcf_cap[e] == mcf_flow[e] && mcf_aug[e] > 0 { sat = true; }
        }
    }
    return sat;
}
// run (applyFlowAugmentation)
fn mcf_run() {
    var order: i64[>..<] = [];
    while mcf_find_augmenting_path() {
        var cap = mcf_path_capacity();
        while cap > 0 {
            var progress = false;
            if mcf_even {
                mcf_identify_shortest(cap);
                mcf_find_augmenting_dag(order);
                progress = mcf_augment_dag(order);
                cap = mcf_path_capacity();
            }
            if !progress { mcf_augment_path(cap); cap = 0; }
        }
    }
}
// getFlow(Src, Dst)
fn mcf_get_flow(src: i64, dst: i64) -> i64 {
    var f: i64 = 0;
    for ei in mcf_cnt[src] { let e = mcf_at[src] + ei; if mcf_dst[e] == dst { f += mcf_flow[e]; } }
    return f;
}

// ---------------------------------------------------------------------------------------------
// ProfiParams (block costs from the cl::opts; the jump costs stay 0)

var pfp_block_inc: i64 = 10;
var pfp_block_dec: i64 = 20;
var pfp_entry_inc: i64 = 40;
var pfp_entry_dec: i64 = 10;
var pfp_zero_inc: i64 = 11;
var pfp_unknown_inc: i64 = 0;
var pfp_rebalance: bool = true;
var pfp_join: bool = true;
fn pfp_init() {
    mcf_even = flag_bool("sample-profile-even-flow-distribution", true);
    pfp_rebalance = flag_bool("sample-profile-rebalance-unknown", true);
    pfp_join = flag_bool("sample-profile-join-islands", true);
    pfp_block_inc = flag_int("sample-profile-profi-cost-block-inc", 10) & 0xFFFFFFFF;
    pfp_block_dec = flag_int("sample-profile-profi-cost-block-dec", 20) & 0xFFFFFFFF;
    pfp_entry_inc = flag_int("sample-profile-profi-cost-block-entry-inc", 40) & 0xFFFFFFFF;
    pfp_entry_dec = flag_int("sample-profile-profi-cost-block-entry-dec", 10) & 0xFFFFFFFF;
    pfp_zero_inc = flag_int("sample-profile-profi-cost-block-zero-inc", 11) & 0xFFFFFFFF;
    pfp_unknown_inc = flag_int("sample-profile-profi-cost-block-unknown-inc", 0) & 0xFFFFFFFF;
}
// assignBlockCosts
fn pf_block_costs(b: i64) -> i64, i64 {
    if pfb_unlikely[b] { return PFI_COST_UNLIKELY, PFI_COST_UNLIKELY; }
    var inc = pfp_block_inc;
    var dec = pfp_block_dec;
    if pfb_unknown[b] { inc = pfp_unknown_inc; dec = 0; }
    else {
        if pfb_weight[b] == 0 { inc = pfp_zero_inc; }
        if pf_is_entry(b) { inc = pfp_entry_inc; dec = pfp_entry_dec; }
    }
    return inc, dec;
}
// assignJumpCosts (CostJump* are 0)
fn pf_jump_costs(j: i64) -> i64, i64 {
    if pfj_unlikely[j] { return PFI_COST_UNLIKELY, PFI_COST_UNLIKELY; }
    return 0, 0;
}
// initializeNetwork
fn pf_initialize_network() {
    let nb = pf_nblocks();
    let s = 2 * nb;
    let t = s + 1;
    let s1 = s + 2;
    let t1 = s + 3;
    mcf_initialize(2 * nb + 4, s1, t1);
    for b in nb {
        let bin = 2 * b;
        let bout = 2 * b + 1;
        if pf_is_entry(b) { mcf_add_edge(s, bin, 0); }
        else if pf_is_exit(b) { mcf_add_edge(bout, t, 0); }
        let inc, dec = pf_block_costs(b);
        mcf_add_edge(bin, bout, inc);
        if pfb_weight[b] > 0 {
            let w = pfb_weight[b] as i64;
            mcf_add_edge_cap(bout, bin, w, dec);
            mcf_add_edge_cap(s1, bout, w, 0);
            mcf_add_edge_cap(bin, t1, w, 0);
        }
    }
    for j in pfj_src.len {
        let jin = 2 * (pfj_src[j] as i64) + 1;
        let jout = 2 * (pfj_dst[j] as i64);
        let inc, dec = pf_jump_costs(j);
        mcf_add_edge(jin, jout, inc);
        if pfj_weight[j] > 0 {
            let w = pfj_weight[j] as i64;
            mcf_add_edge_cap(jout, jin, w, dec);
            mcf_add_edge_cap(s1, jout, w, 0);
            mcf_add_edge_cap(jin, t1, w, 0);
        }
    }
    mcf_add_edge(t, s, 0);
    mcf_build();
}
// extractWeights
fn pf_extract_weights() {
    let nb = pf_nblocks();
    for j in pfj_src.len {
        let aux = mcf_get_flow(2 * (pfj_src[j] as i64) + 1, 2 * (pfj_dst[j] as i64));
        var fl: i64 = 0;
        if pfj_src[j] != pfj_dst[j] { fl = (pfj_weight[j] as i64) + aux; }
        else { fl = (pfj_weight[j] as i64) + (if aux > 0 { aux } else { 0 }); }
        pfj_flow[j] = fl as u64;
    }
    var inf: u64[>..<] = [];
    var outf: u64[>..<] = [];
    for b in nb { inf.push(0); outf.push(0); }
    for j in pfj_src.len { inf[pfj_dst[j] as i64] += pfj_flow[j]; outf[pfj_src[j] as i64] += pfj_flow[j]; }
    for b in nb { pfb_flow[b] = if outf[b] > inf[b] { outf[b] } else { inf[b] }; }
}

// ---------------------------------------------------------------------------------------------
// FlowAdjuster

fn pfa_find_reachable(src0: i64, vis: bool[>..<]&) {
    if vis[src0] { return; }
    var q: i64[>..<] = [];
    var qh: i64 = 0;
    q.push(src0);
    vis[src0] = true;
    while qh < q.len {
        let src = q[qh];
        qh++;
        for k in pfb_succ_n[src] {
            let j = pf_succ(src, k);
            let d = pfj_dst[j] as i64;
            if pfj_flow[j] > 0 && !vis[d] { q.push(d); vis[d] = true; }
        }
    }
}
// jumpDistance
fn pfa_jump_distance(j: i64) -> i64 {
    if pfj_unlikely[j] { return PFI_COST_UNLIKELY; }
    let nb = pf_nblocks() as u64;
    var bd = pfb_flow[pf_entry as i64];
    let lim = (PFI_COST_UNLIKELY as u64) / (2 * (nb + 1));
    if lim < bd { bd = lim; }
    if bd < 10000 { bd = 10000; }
    if pfj_flow[j] > 0 { return (bd + bd / pfj_flow[j]) as i64; }
    return (2 * bd * (nb + 1)) as i64;
}
// findShortestPath(Source, Target) (target -1 = AnyExitBlock): the jumps appended to `out`
fn pfa_shortest_path(src0: i64, target0: i64, out: i64[>..<]&) {
    if src0 == target0 { return; }
    if pf_is_exit(src0) && target0 == -1 { return; }
    let nb = pf_nblocks();
    var dist: i64[>..<] = [];
    var parent: i64[>..<] = [];
    var inq: bool[>..<] = [];
    for b in nb { dist.push(PFI_INF); parent.push(-1); inq.push(false); }
    dist[src0] = 0;
    inq[src0] = true;
    loop {
        // Queue.begin(): the smallest (distance, block)
        var src: i64 = -1;
        for b in nb { if inq[b] && (src < 0 || dist[b] < dist[src]) { src = b; } }
        if src < 0 { break; }
        inq[src] = false;
        if src == target0 || (pf_is_exit(src) && target0 == -1) { break; }
        for k in pfb_succ_n[src] {
            let j = pf_succ(src, k);
            let d = pfj_dst[j] as i64;
            let jd = pfa_jump_distance(j);
            if dist[d] > dist[src] + jd {
                dist[d] = dist[src] + jd;
                parent[d] = j;
                inq[d] = true;
            }
        }
    }
    var target = target0;
    if target0 == -1 {
        for b in nb {
            if pf_is_exit(b) && parent[b] >= 0 {
                if target == -1 || dist[target] > dist[b] { target = b; }
            }
        }
    }
    if target < 0 || parent[target] < 0 { fatal("profi: a path does not exist"); }
    let at = out.len;
    var now = target;
    while now != src0 { out.push(parent[now]); now = pfj_src[parent[now]] as i64; }
    var a = at;
    var b = out.len - 1;
    while a < b { let t = out[a]; out[a] = out[b]; out[b] = t; a++; b--; }
}
// joinIsolatedComponents
fn pfa_join_isolated() {
    let nb = pf_nblocks();
    var vis: bool[>..<] = [];
    for b in nb { vis.push(false); }
    pfa_find_reachable(pf_entry as i64, vis);
    var path: i64[>..<] = [];
    for i in nb {
        if pfb_flow[i] > 0 && !vis[i] {
            path.resize(0);
            pfa_shortest_path(pf_entry as i64, i, path);
            pfa_shortest_path(i, -1, path);
            pfb_flow[pf_entry as i64] += 1;
            for j in path {
                pfj_flow[j] += 1;
                pfb_flow[pfj_dst[j] as i64] += 1;
                pfa_find_reachable(pfj_dst[j] as i64, vis);
            }
        }
    }
}
// ignoreJump (dst -1 = nullptr)
fn pfa_ignore_jump(src: i64, dst: i64, j: i64) -> bool {
    if pfj_unlikely[j] && pfj_flow[j] == 0 { return true; }
    let js = pfj_src[j] as i64;
    let jt = pfj_dst[j] as i64;
    if dst >= 0 && jt == dst { return false; }
    if !pfb_unknown[jt] && js == src { return true; }
    if !pfb_unknown[jt] && pfb_flow[jt] == 0 { return true; }
    return false;
}
fn pfa_rebalance_unknown() {
    let nb = pf_nblocks();
    var known: i64[>..<] = [];
    var unknown: i64[>..<] = [];
    var vis: bool[>..<] = [];
    var indeg: u64[>..<] = [];
    var acyc: i64[>..<] = [];
    var q: i64[>..<] = [];
    for src in nb {
        // canRebalanceAtRoot
        if pfb_unknown[src] || pfb_flow[src] == 0 { continue; }
        var has_unknown = false;
        for k in pfb_succ_n[src] { if pfb_unknown[pfj_dst[pf_succ(src, k)] as i64] { has_unknown = true; break; } }
        if !has_unknown { continue; }
        // findUnknownSubgraph
        known.resize(0); unknown.resize(0);
        vis.resize(0);
        for b in nb { vis.push(false); }
        q.resize(0);
        var qh: i64 = 0;
        q.push(src);
        vis[src] = true;
        while qh < q.len {
            let blk = q[qh];
            qh++;
            for k in pfb_succ_n[blk] {
                let j = pf_succ(blk, k);
                if pfa_ignore_jump(src, -1, j) { continue; }
                let d = pfj_dst[j] as i64;
                if vis[d] { continue; }
                vis[d] = true;
                if !pfb_unknown[d] { known.push(d); } else { q.push(d); unknown.push(d); }
            }
        }
        // canRebalanceSubgraph
        if unknown.len == 0 || known.len > 1 { continue; }
        let dst: i64 = if known.len == 0 { -1 } else { known[0] };
        var ok = true;
        for blk in unknown {
            if pfb_succ_n[blk] == 0 { if dst >= 0 { ok = false; break; } continue; }
            var nig: i64 = 0;
            for k in pfb_succ_n[blk] { if pfa_ignore_jump(src, dst, pf_succ(blk, k)) { nig++; } }
            if nig == pfb_succ_n[blk] { ok = false; break; }
        }
        if !ok { continue; }
        // isAcyclicSubgraph
        indeg.resize(0);
        for b in nb { indeg.push(0); }
        for k in pfb_succ_n[src] { let j = pf_succ(src, k); if !pfa_ignore_jump(src, dst, j) { indeg[pfj_dst[j] as i64] += 1; } }
        for blk in unknown { for k in pfb_succ_n[blk] { let j = pf_succ(blk, k); if !pfa_ignore_jump(src, dst, j) { indeg[pfj_dst[j] as i64] += 1; } } }
        if indeg[src] > 0 { continue; }
        acyc.resize(0);
        q.resize(0);
        qh = 0;
        q.push(src);
        while qh < q.len {
            let blk = q[qh];
            qh++;
            if dst >= 0 && blk == dst { break; }
            if pfb_unknown[blk] && blk != src { acyc.push(blk); }
            for k in pfb_succ_n[blk] {
                let j = pf_succ(blk, k);
                if pfa_ignore_jump(src, dst, j) { continue; }
                let d = pfj_dst[j] as i64;
                indeg[d] -= 1;
                if indeg[d] == 0 { q.push(d); }
            }
        }
        if unknown.len != acyc.len { continue; }
        // rebalanceUnknownSubgraph
        var bf: u64 = 0;
        for k in pfb_succ_n[src] { let j = pf_succ(src, k); if !pfa_ignore_jump(src, dst, j) { bf += pfj_flow[j]; } }
        pfa_rebalance_block(src, dst, src, bf);
        for blk in acyc {
            var f: u64 = 0;
            for k in pfb_pred_n[blk] { f += pfj_flow[pf_pred(blk, k)]; }
            pfb_flow[blk] = f;
            pfa_rebalance_block(src, dst, blk, f);
        }
    }
}
fn pfa_rebalance_block(src: i64, dst: i64, blk: i64, bf0: u64) {
    var bf = bf0;
    var deg: u64 = 0;
    for k in pfb_succ_n[blk] { if !pfa_ignore_jump(src, dst, pf_succ(blk, k)) { deg++; } }
    if dst < 0 && deg == 0 { return; }
    let succf = (bf + deg - 1) / deg;
    for k in pfb_succ_n[blk] {
        let j = pf_succ(blk, k);
        if pfa_ignore_jump(src, dst, j) { continue; }
        let f = if succf < bf { succf } else { bf };
        pfj_flow[j] = f;
        bf -= f;
    }
}

// applyFlowInference(Func)
fn pf_apply_flow_inference() {
    pfp_init();
    var has = false;
    for b in pf_nblocks() { if pfb_weight[b] > 0 { has = true; } pfb_flow[b] = pfb_weight[b]; }
    for j in pfj_src.len { if pfj_weight[j] > 0 { has = true; } pfj_flow[j] = pfj_weight[j]; }
    if pf_nblocks() <= 1 || !has { return; }
    pf_initialize_network();
    mcf_run();
    pf_extract_weights();
    if pfp_join { pfa_join_isolated(); }
    if pfp_rebalance { pfa_rebalance_unknown(); }
}
