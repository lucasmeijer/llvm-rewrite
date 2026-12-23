// SLPVectorizer: the gathered loads. Port of llvm/lib/Transforms/Vectorize/SLPVectorizer.cpp:
// gatherPossiblyVectorizableLoads, BoUpSLP::tryToVectorizeGatheredLoads (with its lambdas IsMaskedGatherSupported,
// GetVectorizedRanges, ProcessGatheredLoads) and the loop at the end of transformNodes that collects GatheredLoads.
//
// The segmented (interleaved) load detection in ProcessGatheredLoads only matters once
// TTI::isLegalInterleavedAccessType returns true, which it never does on X86 or in the base TTI: InterleaveFactor
// stays 0, so that part is left out (see slp_gl_process).
import std;
import ir;
import irutil;
import flags;
import vt;
import laa;
import stdsort;
import slp_util;
import slp_tree;
import slp_ops;
import slp_loads;
import slp_stores;
import slp_build;

// GatheredLoads (a SmallMapVector keyed by (block, underlying object, type)) and the FinalGatheredLoads lists: each
// list of loads is a group `SGlG` of set `set` whose (load, dist) pairs are linked nodes, in insertion order.
struct SGlN { ld: i32, dist: i64, next: i32 }
struct SGlG { set: i32, head: i32, tail: i32, n: i32 }
struct SGlKey { bb: i32, uo: i32, ty: i32 }
struct SGlP { ld: i32, dist: i64 }
struct SGlRes { at: i32, n: i32, ls: i64 }
var gl_nodes: SGlN[>..];
var gl_groups: SGlG[>..];
var gl_keys: SGlKey[>..];
var gl_nsets: i32 = 0;
let SH_GLV: i64 = 56;       // GetVectorizedRanges' VectorizedLoads

fn gl_new_group(set: i32) -> i32 {
    let g = gl_groups.len as i32;
    gl_groups.push(SGlG { set: set, head: -1, tail: -1, n: 0 });
    return g;
}
fn gl_push(g: i32, ld: i32, dist: i64) {
    let n = gl_nodes.len as i32;
    gl_nodes.push(SGlN { ld: ld, dist: dist, next: -1 });
    let t = gl_groups[g].tail;
    if t < 0 { gl_groups[g].head = n; } else { gl_nodes[t].next = n; }
    gl_groups[g].tail = n;
    gl_groups[g].n = gl_groups[g].n + 1;
}
fn gl_front(g: i32) -> i32 { gl_nodes[gl_groups[g].head].ld }
fn gl_pairs(g: i32, out: SGlP[>..<]&) {
    out.clear();
    var c = gl_groups[g].head;
    while c >= 0 { out.push(SGlP { ld: gl_nodes[c].ld, dist: gl_nodes[c].dist }); c = gl_nodes[c].next; }
}

// gatherPossiblyVectorizableLoads(R, VL, DL, SE, TTI, GatheredLoads, AddNew). Both callers pass a single value, so
// ClusteredLoads is that one load (distance 0) and FindMatchingLoads' Loads has one element.
fn slp_gather_possibly_vectorizable_loads(v: i32, set: i32, add_new: bool) {
    if !slp_is_valid_element_type(slp_value_type(v, false)) { return; }
    if !is_inst_op(v, OP_LOAD) { return; }
    if slp_is_deleted(v) || slp_is_vectorized(v) || !ld_is_simple(v) { return; }
    let bb = inst_parent(v);
    let ty = vals[v].ty;
    var to_add = false;
    var repeated = false;
    var start: i64 = 0;
    while true {
        // FindMatchingLoads(Data, GatheredLoads, LocalToAdd, Repeated, Offset, Start)
        var found: i32 = -1;
        var offset: i64 = 0;
        for gi in start..gl_groups.len {
            let g = gi as i32;
            if gl_groups[g].set != set { continue; }
            let f = gl_front(g);
            if bb != inst_parent(f) || ty != vals[f].ty { continue; }
            let ok, dist = laa_get_pointers_diff(ty, op(v, 0), vals[f].ty, op(f, 0), true, true);
            if !ok { continue; }
            var used = false;
            var has_dist = false;
            var c = gl_groups[g].head;
            while c >= 0 {
                if gl_nodes[c].ld == v { used = true; }
                if gl_nodes[c].dist == dist { has_dist = true; }
                c = gl_nodes[c].next;
            }
            if !used && !has_dist {
                // NumUniques == Loads.size() == 1
                offset = dist;
                start = gi + 1;
                found = g;
                break;
            } else if used {
                repeated = true;
            }
        }
        if found < 0 { break; }
        gl_push(found, v, offset);
        to_add = true;
    }
    if to_add || repeated { return; }
    if !add_new {
        // AddNewLoads on every list with the same parent and type
        let ng = gl_groups.len;
        for gi in ng {
            let g = gi as i32;
            if gl_groups[g].set != set { continue; }
            let f = gl_front(g);
            if inst_parent(f) == bb && vals[f].ty == ty { gl_push(g, v, 0); }
        }
    }
    // GatheredLoads.emplace_back().append(Data); AddNewLoads(GatheredLoads.emplace_back())
    gl_push(gl_new_group(set), v, 0);
    gl_push(gl_new_group(set), v, 0);
}

// IsMaskedGatherSupported(Loads)
fn slp_gl_masked_gather_supported(loads: const i32[:]) -> bool {
    let vt = slp_widened_type(vals[loads[0]].ty, loads.len);
    return slp_tti_legal_masked_gather(vt) && !slp_tti_force_scalarize_masked_gather(vt);
}

fn slp_gl_contains(xs: const i32[:], v: i32) -> bool { for x in xs { if x == v { return true; } } return false; }

// GetVectorizedRanges(Loads, VectorizedLoads, NonVectorized, Final, MaxVF): the results' values are appended to rv
// (each result is a run of rv); VectorizedLoads is the slot SH_GLV, cleared here (every call starts with an empty set)
fn slp_gl_vectorized_ranges(loads: const i32[:], final: bool, maxvf: i64, nonvec: i32[>..<]&, rv: i32[>..<]&, rs: SGlRes[>..<]&) {
    sh_clear(SH_GLV);
    rv.clear();
    rs.clear();
    var start: i64 = 0;
    var cands: i64[>..<] = [];
    if slp_allowed_non_pow2_vf(maxvf) { cands.push(maxvf); }
    let lty = vals[loads[0]].ty;
    var ne = slp_floor_full_vector_number_of_elements(lty, maxvf);
    while ne > 1 {
        cands.push(ne);
        if slp_vectorize_non_pow2() && ne > 2 { cands.push(ne - 1); }
        ne = slp_floor_full_vector_number_of_elements(lty, ne - 1);
    }
    if final && cands.len == 0 { return; }
    var best_vf: i64 = if final { cands[cands.len - 1] } else { 0 };
    let e = loads.len;
    for ne in cands {
        if final && ne > best_vf { continue; }
        var mgv: i64[>..<] = [];
        var cnt = start;
        while cnt < e {
            let n = if ne < e - cnt { ne } else { e - cnt };
            let sl = loads[cnt..(cnt + n)];
            if sh_has(SH_GLV, sl[0] as i64, 0) || sh_has(SH_GLV, sl[n - 1] as i64, 0) || slp_known_nonvect_loads(sl) { cnt++; continue; }
            var allow = false;
            if ne == 2 {
                // CheckIfAllowed(Slice). The "number of uses equals number of users" test always holds: a user
                // iterator steps over uses.
                let legal_bcast = slp_tti_legal_broadcast_load(vals[sl[0]].ty, ne);
                allow = true;
                for li in sl {
                    if slp_has_one_use(li) { continue; }
                    if !legal_bcast { continue; }
                    if slp_has_n_uses_or_more(li, SLP_USES_LIMIT) { allow = false; break; }
                    var u = vals[li].first_use;
                    while u >= 0 && allow {
                        let usr = uses[u].user;
                        u = uses[u].next;
                        if is_inst(usr) && slp_is_deleted(usr) { continue; }
                        var c = slp_tree_entries_head(usr);
                        while c >= 0 && allow {
                            let ute = slp_lk[c].x;
                            c = slp_lk[c].next;
                            for i in te_num_operands(ute) {
                                var all = true;
                                for x in te_operand(ute, i) { if x != li && !is_poison(x) { all = false; break; } }
                                if all { allow = false; break; }
                            }
                        }
                    }
                    if !allow { break; }
                }
            } else {
                allow = ne >= 3;
                if !allow {
                    var c = slp_lk_head(SH_V2G, sl[0] as i64);
                    while c >= 0 {
                        let te = slp_lk[c].x;
                        c = slp_lk[c].next;
                        if te_nscalars(te) != 2 { continue; }
                        let f = te_scalar(te, 0);
                        let b = te_scalar(te, 1);
                        if (f == sl[0] && b == sl[n - 1]) || (f == sl[n - 1] && b == sl[0]) { allow = true; break; }
                    }
                }
            }
            if allow {
                var order: i32[>..<] = [];
                var ptrs: i32[>..<] = [];
                let ls = slp_can_vectorize_loads(sl, sl[0], order, ptrs, true, true);
                best_vf = slp_cvl_best_vf;
                if ls != LS_GATHER || (best_vf > 1 && ne == 2 * best_vf) {
                    if ls == LS_SCATTER {
                        if mgv.len == 0 || cnt >= mgv[mgv.len - 1] + ne { mgv.push(cnt); }
                        cnt++;
                        continue;
                    }
                    if ls != LS_GATHER {
                        rs.push(SGlRes { at: rv.len as i32, n: n as i32, ls: ls });
                        for x in sl { rv.push(x); sh_add(SH_GLV, x as i64, 0); }
                        if cnt == start { start += ne; }
                    }
                    if start >= e { break; }
                    if mgv.len > 0 && cnt < mgv[mgv.len - 1] + ne { mgv.pop(); }
                    cnt += ne;
                    continue;
                }
            }
            if !allow || best_vf == 0 { slp_register_nonvect_loads(sl); }
            cnt++;
        }
        for c in mgv {
            let n = if ne < e - c { ne } else { e - c };
            rs.push(SGlRes { at: rv.len as i32, n: n as i32, ls: LS_SCATTER });
            for x in loads[c..(c + n)] { rv.push(x); sh_add(SH_GLV, x as i64, 0); }
            if c == start { start += ne; }
        }
    }
    for li in loads { if !sh_has(SH_GLV, li as i64, 0) { nonvec.push(li); } }
}

// ProcessGatheredLoads(GatheredLoads, Final) over the lists of set `set`; the loads of LoadEntriesToVectorize's
// entries are runs (lat, ln) of les.
fn slp_gl_process(set: i32, final: bool, les: const i32[:], lat: const i64[:], ln: const i64[:], nonvec: i32[>..<]&) {
    let ng = gl_groups.len;
    var pairs: SGlP[>..<] = [];
    for gi in ng {
        let g = gi as i32;
        if gl_groups[g].set != set { continue; }
        gl_pairs(g, pairs);
        if pairs.len <= 1 { nonvec.push(pairs[pairs.len - 1].ld); continue; }
        var orig: i32[>..<] = [];
        for p in pairs { orig.push(p.ld); }
        std_stable_sort(pairs, 0, pairs.len) { a, b => a.dist > b.dist };
        var loads: i32[>..<] = [];
        var max_cd: i64 = 0;
        var cur_cd: i64 = 1;
        var last_dist = pairs[0].dist;
        let amg = slp_gl_masked_gather_supported(orig);
        for p in pairs {
            if slp_is_vectorized(p.ld) { continue; }
            if (last_dist - p.dist) as u64 == cur_cd as u64 {
                cur_cd++;
                if cur_cd > max_cd { max_cd = cur_cd; }
                loads.push(p.ld);
                continue;
            }
            if !amg && cur_cd == 1 && loads.len > 0 { loads.pop(); }
            cur_cd = 1;
            last_dist = p.dist;
            loads.push(p.ld);
        }
        if loads.len <= 1 { continue; }
        if amg { max_cd = loads.len; } else if max_cd < 2 { continue; }
        var snv: i32[>..<] = [];
        var rv: i32[>..<] = [];
        var rs: SGlRes[>..<] = [];
        slp_gl_vectorized_ranges(loads, final, max_cd, snv, rv, rs);
        if rs.len > 0 && snv.len > 0 && orig.len == loads.len && max_cd == loads.len {
            var all_scatter = true;
            for r in rs { if r.ls != LS_SCATTER { all_scatter = false; break; } }
            if all_scatter {
                var unv: i32[>..<] = [];
                var urv: i32[>..<] = [];
                var urs: SGlRes[>..<] = [];
                slp_gl_vectorized_ranges(orig, final, orig.len, unv, urv, urs);
                if snv.len >= unv.len {
                    snv.clear(); for x in unv { snv.push(x); }
                    rv.clear(); for x in urv { rv.push(x); }
                    rs.clear(); for x in urs { rs.push(x); }
                }
            }
        }
        for r in rs {
            var slice: i32[>..<] = [];
            for k in r.n as i64 { slice.push(rv[r.at as i64 + k]); }
            if slp_dbg_on { errs("SLP: Trying to vectorize gathered loads ("); errs_int(slice.len); errs(")\n"); slp_dbg_flush(); }
            var any_vec = false;
            for x in slice { if slp_is_vectorized(x) { any_vec = true; break; } }
            if any_vec {
                for x in slice { if !slp_is_vectorized(x) { snv.push(x); } }
                continue;
            }
            var maxvf = slice.len;
            var user_max_vf: i64 = 0;
            if maxvf == 2 {
                user_max_vf = maxvf;
            } else {
                // EntryToPosition; the interleaved-load analysis is dead without a legal interleaved access type
                var e2p_te: i32[>..<] = [];
                var e2p_pos: i64[>..<] = [];
                for idx in slice.len {
                    var c = slp_lk_head(SH_V2G, slice[idx] as i64);
                    while c >= 0 {
                        let te = slp_lk[c].x;
                        c = slp_lk[c].next;
                        if te_nscalars(te) > user_max_vf { user_max_vf = te_nscalars(te); }
                        var pos: i64 = -1;
                        for k in e2p_te.len { if e2p_te[k] == te { pos = e2p_pos[k]; break; } }
                        if pos < 0 { pos = idx; e2p_te.push(te); e2p_pos.push(idx); }
                        if idx - pos + 1 > user_max_vf { user_max_vf = idx - pos + 1; }
                    }
                }
                // Cannot represent the loads as consecutive vectorizable nodes - just exit.
                var consec_size: i64 = 0;
                var skip = false;
                for li in lat.len {
                    let set_ = les[(lat[li])..(lat[li] + ln[li])];
                    var st: i64 = -1;
                    for k in slice.len { if slp_gl_contains(set_, slice[k]) { st = k; break; } }
                    if st < 0 { continue; }
                    let te = slp_gl_les_te(li);
                    var vl: i32[>..<] = [];
                    for x in te_scalars(te) { vl.push(x); }
                    var order: i32[>..<] = [];
                    var ptrs: i32[>..<] = [];
                    let state = slp_can_vectorize_loads(vl, vl[0], order, ptrs, false, true);
                    if state == LS_SCATTER || state == LS_COMPRESS { continue; }
                    consec_size += vl.len;
                    let sz = slice.len - st;
                    if sz < vl.len { skip = true; break; }
                    var same = true;
                    for k in vl.len { if slice[st + k] != vl[k] { same = false; break; } }
                    if !same { skip = true; break; }
                }
                if skip { continue; }
                // Try to build long masked gather loads.
                user_max_vf = slp_bit_ceil(user_max_vf);
                for idx in slice.len / user_max_vf {
                    let sub = slice[(idx * user_max_vf)..((idx + 1) * user_max_vf)];
                    var order: i32[>..<] = [];
                    var ptrs: i32[>..<] = [];
                    if slp_can_vectorize_loads(sub, sub[0], order, ptrs, false, true) == LS_SCATTER { user_max_vf = maxvf; break; }
                }
                if slice.len != consec_size && user_max_vf < maxvf { maxvf = user_max_vf; }
            }
            var vf = maxvf;
            while vf >= 2 {
                var is_vec = true;
                var i: i64 = 0;
                let e = slice.len;
                while i < e {
                    let n = if vf < e - i { vf } else { e - i };
                    var sub: i32[>..<] = [];
                    for k in n { sub.push(slice[i + k]); }
                    if slp_is_vectorized(sub[0]) { i += vf; continue; }
                    var in_entry = false;
                    for li in lat.len {
                        let set_ = les[(lat[li])..(lat[li] + ln[li])];
                        let te = slp_gl_les_te(li);
                        var eq = te_nscalars(te) == n;
                        if eq { for k in n { if te_scalar(te, k) != sub[k] { eq = false; break; } } }
                        if eq { continue; }
                        var subset = true;
                        for x in sub { if !slp_gl_contains(set_, x) { subset = false; break; } }
                        if subset { in_entry = true; break; }
                    }
                    if in_entry { i += vf; continue; }
                    let sz = slp_te.len;
                    slp_build_tree_rec(slp_vrun(sub), sub.len, 0, -1, -1, 0);
                    if sz == slp_te.len { is_vec = false; }
                    i += vf;
                }
                if is_vec { break; }
                vf /= 2;
            }
        }
        for x in snv { nonvec.push(x); }
    }
}
fn slp_gl_les_te(li: i64) -> i32 { slp_load_entries[li] }

// tryToVectorizeGatheredLoads(GatheredLoads): the map's sets are 0..gl_keys.len
fn slp_try_to_vectorize_gathered_loads() {
    slp_gathered_loads_first = slp_te.len;
    // LoadSetsToVectorize
    var les: i32[>..<] = [];
    var lat: i64[>..<] = [];
    var ln: i64[>..<] = [];
    for idx in slp_load_entries {
        lat.push(les.len);
        for x in te_scalars(idx) { if !slp_gl_contains(les[(lat[lat.len - 1])..les.len], x) { les.push(x); } }
        ln.push(les.len - lat[lat.len - 1]);
    }
    let nkeys = gl_keys.len;
    for k in nkeys {
        let set = k as i32;
        var nonvec: i32[>..<] = [];
        slp_gl_process(set, false, les, lat, ln, nonvec);
        var total: i64 = 0;
        var any_group = false;
        for g in gl_groups { if g.set == set { total += g.n as i64; any_group = true; } }
        if any_group && nonvec.len > 0 && total != nonvec.len && slp_gl_masked_gather_supported(nonvec) {
            let fset = gl_nsets;
            gl_nsets++;
            for li in nonvec { slp_gather_possibly_vectorizable_loads(li, fset, false); }
            var unused: i32[>..<] = [];
            slp_gl_process(fset, true, les, lat, ln, unused);
        }
    }
    // Try to vectorize postponed load entries, previously marked as gathered.
    for idx in slp_load_entries {
        var gs: i32[>..<] = [];
        for x in te_scalars(idx) { gs.push(x); }
        if te_reorder(idx).len > 0 {
            var ri: i32[>..<] = [];
            for x in te_reorder(idx) { ri.push(x); }
            var mask: i32[>..<] = [];
            slp_inverse_permutation(ri, mask);
            slp_reorder_scalars(gs, mask);
        }
        slp_build_tree_rec(slp_vrun(gs), gs.len, 0, -1, -1, 0);
    }
    if slp_gathered_loads_first == slp_te.len { slp_gathered_loads_first = -1; }
}

// the tail of transformNodes: collect GatheredLoads and try to vectorize them
fn slp_transform_gathered_loads() {
    gl_nodes.clear();
    gl_groups.clear();
    gl_keys.clear();
    for t in slp_te.len {
        let x = t as i32;
        if !te_is_gather(x) { continue; }
        var cand = te_has_state(x) && te_opcode(x) == OP_LOAD;
        if !cand && !te_has_state(x) {
            for v in te_scalars(x) { if is_inst_op(v, OP_LOAD) && !slp_is_vectorized(v) && !slp_is_deleted(v) { cand = true; break; } }
        }
        if !cand || slp_is_splat(te_scalars(x)) { continue; }
        for k in te_nscalars(x) {
            let v = te_scalar(x, k);
            if !is_inst_op(v, OP_LOAD) { continue; }
            if slp_is_deleted(v) || slp_is_vectorized(v) || !ld_is_simple(v) { continue; }
            let key = SGlKey { bb: inst_parent(v), uo: get_underlying_object(op(v, 0), slp_recursion_max_depth_opt()), ty: vals[v].ty };
            var set: i32 = -1;
            for j in gl_keys.len { let q = gl_keys[j]; if q.bb == key.bb && q.uo == key.uo && q.ty == key.ty { set = j as i32; break; } }
            if set < 0 { set = gl_keys.len as i32; gl_keys.push(key); }
            slp_gather_possibly_vectorizable_loads(v, set, true);
        }
    }
    gl_nsets = gl_keys.len as i32;
    if gl_keys.len > 0 { slp_try_to_vectorize_gathered_loads(); }
}
