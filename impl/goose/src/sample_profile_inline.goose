// The sample profile loader's inliner: port of llvm/lib/Transforms/IPO/SampleProfile.cpp (inlineHotFunctions,
// inlineHotFunctionsWithPriority with its CandidateQueue (std::priority_queue: libstdc++'s push_heap / pop_heap),
// tryInlineCandidate, shouldInlineCandidate, shouldInlineColdCallee, getInlineCandidate,
// tryPromoteAndInlineCandidate, doesHistoryAllowICP, updateIDTMetaData, findIndirectCallFunctionSamples,
// findExternalInlineCandidate, promoteMergeNotInlinedContextSamples) and callsiteIsHot from
// llvm/lib/Transforms/Utils/SampleProfileLoaderBaseUtil.cpp.
import std;
import ir;
import irutil;
import instinfo;
import analyses;
import flags;
import scev;
import md5;
import dinfo;
import psi;
import profdata;
import inline_cost;
import inline_function;
import pgo_icp;
import pgo_gen;
import sample_prof;
import sample_prof_reader;
import sample_profile;
import sample_profile_probe;
import sample_context_tracker;
import ivec;
import remarks;

let SPI_NOMORE_ICP: u64 = 0xFFFFFFFFFFFFFFFF;   // NOMORE_ICP_MAGICNUM

var spi_lto_phase: i64 = 0;                 // 0 none, 1 ThinLTOPreLink, 2 ThinLTOPostLink, 3 FullLTOPreLink, 4 FullLTOPostLink
var spi_prof_acc_syms: bool = false;        // ProfAccForSymsInList
// notInlinedCallInfo (only used when -sample-profile-merge-inlinee=false): callee -> entry count, in insertion order
var spi_ni_fn: i32[>..];
var spi_ni_count: u64[>..];
// OutlineFunctionSamples: canonical name FunctionId -> FunctionSamples (a std::map: ordered by FunctionId... see
// spi_outline_get)
var spi_outline = hm_new();

// callsiteIsHot
fn spi_callsite_is_hot(fs: i32) -> bool {
    if fs < 0 { return false; }
    let t = spfs[fs].total;
    if spi_prof_acc_syms { return !psi_is_cold_count(t); }
    return psi_is_hot_count(t);
}
fn spi_max_num_promotions() -> i64 { flag_int("sample-profile-icp-max-prom", 3) }
fn spi_guid_of_name(s: const u8[:]) -> u64 { md5_hash_u64(s) }

// ---------------------------------------------------------------------------------------------
// Value profile metadata

var spi_vd_val: u64[>..];
var spi_vd_cnt: u64[>..];
// getValueProfDataFromInst(Inst, IPVK_IndirectCallTarget, MaxNumPromotions, TotalC, GetNoICPValue = true)
fn spi_value_prof_data(i: i32, maxn: i64) -> u64 {
    spi_vd_val.resize(0); spi_vd_cnt.resize(0);
    let md = inst_get_md(i, MDK_PROF);
    if md < 0 || mds[md].nops < 5 { return 0; }
    if !pd_md_string_is(md_op(md, 0), "VP") { return 0; }
    let ko = md_op(md, 1);
    if ko < 0 || mds[ko].kind != MK_VALUE || vals[mds[ko].extra].kind != VK_CINT || cint_lo(mds[ko].extra) != 0 { return 0; }
    let to = md_op(md, 2);
    if to < 0 || mds[to].kind != MK_VALUE || vals[mds[to].extra].kind != VK_CINT { return 0; }
    let total = cint_lo(mds[to].extra);
    let n = mds[md].nops as i64;
    var k: i64 = 3;
    while k < n {
        if spi_vd_val.len >= maxn { break; }
        let vo = md_op(md, k);
        let co = if k + 1 < n { md_op(md, k + 1) } else { -1 };
        if vo < 0 || co < 0 || mds[vo].kind != MK_VALUE || mds[co].kind != MK_VALUE || vals[mds[vo].extra].kind != VK_CINT ||
           vals[mds[co].extra].kind != VK_CINT {
            spi_vd_val.resize(0); spi_vd_cnt.resize(0);
            return total;
        }
        spi_vd_val.push(cint_lo(mds[vo].extra));
        spi_vd_cnt.push(cint_lo(mds[co].extra));
        k += 2;
    }
    return total;
}
// doesHistoryAllowICP
fn spi_history_allows_icp(i: i32, cand: const u8[:]) -> bool {
    let maxp = spi_max_num_promotions();
    let t = spi_value_prof_data(i, maxp);
    if spi_vd_val.len == 0 { return true; }
    var np: i64 = 0;
    let g = spi_guid_of_name(cand);
    for k in spi_vd_val.len {
        if spi_vd_cnt[k] != SPI_NOMORE_ICP { continue; }
        if spi_vd_val[k] == g { return false; }
        np++;
        if np == maxp { return false; }
    }
    return true;
}
// annotateValueSite(M, Inst, VDs, Sum, IPVK_IndirectCallTarget, MaxMDCount)
fn spi_annotate_value_site(inst: i32, vv: const u64[:], vc: const u64[:], sum: u64, max_md: i64) {
    if vv.len == 0 { return; }
    var opsv: i32[>..<] = [];
    opsv.push(md_string("VP"));
    opsv.push(md_value(c_int(T_I32, 0)));
    opsv.push(md_value(c_int(T_I64, sum as! i64)));
    var mdc = max_md;
    var zero: u64 = 0;
    var seen: u64[>..<] = [];
    for j in vv.len {
        let v = vv[j];
        let c = vc[j];
        var dup = false;
        for x in seen { if x == v { dup = true; } }
        if !dup { seen.push(v); }
        if v != 0 && dup { continue; }
        if v == 0 { zero = zero + c; }
        else {
            opsv.push(md_value(c_int(T_I64, v as! i64)));
            opsv.push(md_value(c_int(T_I64, c as! i64)));
        }
        mdc = mdc - 1;
        if mdc == 0 { break; }
    }
    if zero != 0 {
        opsv.push(md_value(c_int(T_I64, 0)));
        opsv.push(md_value(c_int(T_I64, zero as! i64)));
    }
    inst_set_md(inst, MDK_PROF, md_get(MK_TUPLE, -1, opsv, false));
}
// updateIDTMetaData(Inst, CallTargets, Sum)
fn spi_update_idt_metadata(i: i32, tv: const u64[:], tc: const u64[:], sum0: u64) {
    let maxp = spi_max_num_promotions();
    if maxp == 0 { return; }
    var old_sum = spi_value_prof_data(i, maxp);
    var mv: u64[>..<] = [];   // ValueCountMap
    var mc: u64[>..<] = [];
    var sum = sum0;
    if sum == 0 {
        for k in spi_vd_val.len { spi_map_set(mv, mc, spi_vd_val[k], spi_vd_cnt[k]); }
        let j = spi_map_find(mv, tv[0]);
        if j >= 0 {
            old_sum -= mc[j];
            mc[j] = SPI_NOMORE_ICP;
        } else { mv.push(tv[0]); mc.push(tc[0]); }
        sum = old_sum;
    } else {
        for k in spi_vd_val.len { if spi_vd_cnt[k] == SPI_NOMORE_ICP { spi_map_set(mv, mc, spi_vd_val[k], spi_vd_cnt[k]); } }
        for k in tv.len {
            if spi_map_find(mv, tv[k]) < 0 { mv.push(tv[k]); mc.push(tc[k]); continue; }
            sum -= tc[k];
        }
    }
    // sort by (Count, Value) descending
    var idx: i64[>..<] = [];
    for k in mv.len { idx.push(k); }
    sort(idx) { a, b => mc[a] > mc[b] || (mc[a] == mc[b] && mv[a] > mv[b]) };
    var sv: u64[>..<] = [];
    var sc: u64[>..<] = [];
    for k in idx { sv.push(mv[k]); sc.push(mc[k]); }
    let maxmd = if sv.len < maxp { sv.len } else { maxp };
    spi_annotate_value_site(i, sv[..], sc[..], sum, maxmd);
}
fn spi_map_find(mv: u64[>..<]&, v: u64) -> i64 { for k in mv.len { if mv[k] == v { return k; } } return -1; }
fn spi_map_set(mv: u64[>..<]&, mc: u64[>..<]&, v: u64, c: u64) {
    let j = spi_map_find(mv, v);
    if j >= 0 { mc[j] = c; } else { mv.push(v); mc.push(c); }
}

// findIndirectCallFunctionSamples: the callee profiles sorted (head estimate descending, then GUID); Sum
fn spi_indirect_call_fs(i: i32, out: i32[>..<]&) -> u64 {
    out.resize(0);
    let dl = inst_get_md(i, MDK_DBG);
    if dl < 0 { return 0; }
    if sp_is_cs {
        sct_indirect_callee_samples(dl, out);
        if out.len == 0 { return 0; }
        var sum: u64 = 0;
        for fs in out { sum += spfs_head_estimate(fs); }
        sort(out) { x, y => spi_fs_less(x, y) };
        return sum;
    }
    let fs = spl_find_function_samples(i);
    if fs < 0 { return 0; }
    let l, d = spl_callsite_id(dl);
    var sum: u64 = 0;
    let b = spfs_find_call_target_map_at(fs, l, d);
    if b >= 0 { sum += spb_target_sum(b); }
    let ml, md = spfs_map_loc(fs, l, d);
    var c = spfs_cs_first_at(fs, ml, md);
    if c >= 0 {
        while spc_at(c, ml, md) {
            sum += spfs_head_estimate(spc[c].fs);
            out.push(spc[c].fs);
            c = spc[c].next;
        }
        sort(out) { x, y => spi_fs_less(x, y) };
    }
    return sum;
}
fn spi_fs_less(x: i32, y: i32) -> bool {
    let hx = spfs_head_estimate(x);
    let hy = spfs_head_estimate(y);
    if hx != hy { return hx > hy; }
    return spfs_guid(x) < spfs_guid(y);
}

// ---------------------------------------------------------------------------------------------
// Inline decisions

// shouldInlineColdCallee
fn spi_should_inline_cold_callee(cb: i32) -> bool {
    if !spo_size_inline { return false; }
    let callee = called_function(cb);
    if callee < 0 { return false; }
    let c = get_inline_cost(cb, callee, get_inline_params(), false, false);
    if icost_is_never(c) { return false; }
    if icost_is_always(c) { return true; }
    return c.cost <= flag_int("sample-profile-cold-inline-threshold", 45);
}
// shouldInlineCandidate
fn spi_should_inline_candidate(cb: i32, cfs: i32, count: u64) -> ICost {
    let cold_t = flag_int("sample-profile-cold-inline-threshold", 45);
    let hot_t = flag_int("sample-profile-hot-inline-threshold", 3000);
    var thr = cold_t;
    if spo_prioritized {
        let hc: u64 = if psi_has_hot { psi_hot } else { 0 };
        if count > hc { thr = hot_t; }
        else if !spo_size_inline { return icost_never("cold callsite"); }
    }
    let callee = called_function(cb);
    var p = get_inline_params();
    p.compute_full = true;
    p.allow_recursive_call = spo_recursive_inline;
    let c = get_inline_cost(cb, callee, p, false, false);
    if icost_is_never(c) || icost_is_always(c) { return c; }
    if spo_use_preinliner && cfs >= 0 {
        if (spfs[cfs].state & SPC_SYNTHETIC) == 0 && (spfs[cfs].attrs & SPA_SHOULD_BE_INLINED) != 0 { return icost_always("preinliner"); }
    }
    if !spo_prioritized { return icost_get(c.cost, hot_t, 0); }
    return icost_get(c.cost, thr, 0);
}
// tryInlineCandidate: inlined call sites in ifi_inlined_call_sites
fn spi_try_inline_candidate(cb: i32, cfs: i32, count: u64, dist: f32) -> bool {
    if spo_disable_inlining { return false; }
    let callee = called_function(cb);
    let dl = inst_get_md(cb, MDK_DBG);
    let bb = inst_parent(cb);
    let cost = spi_should_inline_candidate(cb, cfs, count);
    if icost_is_never(cost) { spi_remark_simple(RK_ANALYSIS, "InlineFail", dl, bb, "incompatible inlining"); return false; }
    if !icost_bool(cost) { return false; }
    ifi_update_profile = false;
    let ok = inline_function(cb, true, true, false, false, false, -1);
    ifi_update_profile = true;
    if !ok { return false; }
    spi_remark_inlined(dl, bb, callee, block_func(bb), cost);
    if sp_is_cs { sct_mark_inlined(cfs); }
    if dist < 1.0 {
        var sites: i32[>..<] = [];
        for i in ifi_inlined_call_sites { sites.push(i); }
        for i in sites { if pp_extract(i) { pp_set_factor(i, pp_factor * dist); } }
    }
    return true;
}

// tryPromoteAndInlineCandidate: (inlined, the new Sum); the candidate's call becomes the promoted direct call
var spi_cand_call: i32 = -1;
fn spi_try_promote_and_inline(fv: i32, cb: i32, cfs: i32, count: u64, dist: f32, sum_origin: u64, sum0: u64) -> bool, u64 {
    var sum = sum0;
    spi_cand_call = cb;
    if spo_disable_inlining { return false, sum; }
    if spi_max_num_promotions() == 0 { return false, sum; }
    let cname = spfs[cfs].fid;
    if !spl_symbol_has(cname) { return false, sum; }
    let r = spl_symbol_lookup(cname);
    if r < 0 { return false, sum; }
    if !spi_history_allows_icp(cb, val_name(r)) { return false, sum; }
    if !func_is_decl(r) && dinfo_func_subprogram(r) >= 0 && spl_fn_has_str_attr(r, "use-sample-profile") && r != fv &&
       icp_legal_to_promote(cb, r).len == 0 {
        let gv: u64[1] = [spi_guid_of_name(val_name(r))];
        let gc: u64[1] = [SPI_NOMORE_ICP];
        spi_update_idt_metadata(cb, gv[..], gc[..], 0);
        let di = icp_promote_indirect_call(cb, r, count, sum, false);
        if di >= 0 {
            sum -= count;
            spi_cand_call = di;
            if iop(di) == OP_CALL || iop(di) == OP_INVOKE {
                let inl = spi_try_inline_candidate(di, cfs, count, dist);
                if !inl { pp_set_factor(di, (count as f32) / (sum_origin as f32)); }
                return inl, sum;
            }
        }
    }
    return false, sum;
}

// findExternalInlineCandidate (ThinLTO pre-link): the GUIDs to import
fn spi_find_external_candidate(cb: i32, fs: i32, guids: u64[>..<]&, thr0: u64) {
    if fs < 0 { return; }
    var thr = thr0;
    if !sp_is_cs {
        if spo_use_preinliner { thr = 0; }
        spi_find_inlined_functions(fs, guids, thr);
        return;
    }
    // the trie under the profile's context node
    var q: i32[>..<] = [];
    q.push(sct_node_for_profile(fs));
    var qi: i64 = 0;
    while qi < q.len {
        let node = q[qi];
        qi++;
        let cs = ctn[node].fs;
        if cs < 0 { continue; }
        let pre = spo_use_preinliner && (spfs[cs].attrs & SPA_SHOULD_BE_INLINED) != 0;
        if !pre && spfs_head_estimate(cs) < thr { continue; }
        let f = if spl_symbol_has(spfs[cs].fid) { spl_symbol_lookup(spfs[cs].fid) } else { -1 };
        if f < 0 || func_is_decl(f) { spi_guid_add(guids, spfs_guid(cs)); }
        var b = spfs[cs].body;
        while b >= 0 {
            var t = spb[b].tg;
            while t >= 0 {
                if spt[t].count > thr {
                    let c = if spl_symbol_has(spt[t].fid) { spl_symbol_lookup(spt[t].fid) } else { -1 };
                    if c < 0 || func_is_decl(c) { spi_guid_add(guids, spid_hash(spt[t].fid)); }
                }
                t = spt[t].next;
            }
            b = spb[b].next;
        }
        let ch = ctn[node].children;
        for k in spv_len(ch) { q.push(spv_get(ch, k)); }
    }
}
fn spi_guid_add(guids: u64[>..<]&, g: u64) { for x in guids { if x == g { return; } } guids.push(g); }
// FunctionSamples::findInlinedFunctions
recursive fn spi_find_inlined_functions(fs: i32, guids: u64[>..<]&, thr: u64) {
    if spfs[fs].total <= thr { return; }
    let f = if spl_symbol_has(spfs[fs].fid) { spl_symbol_lookup(spfs[fs].fid) } else { -1 };
    if f < 0 || func_is_decl(f) { spi_guid_add(guids, spfs_guid(fs)); }
    var b = spfs[fs].body;
    while b >= 0 {
        var t = spb[b].tg;
        while t >= 0 {
            if spt[t].count > thr {
                let c = if spl_symbol_has(spt[t].fid) { spl_symbol_lookup(spt[t].fid) } else { -1 };
                if c < 0 || func_is_decl(c) { spi_guid_add(guids, spid_hash(spt[t].fid)); }
            }
            t = spt[t].next;
        }
        b = spb[b].next;
    }
    var c = spfs[fs].cs;
    while c >= 0 { spi_find_inlined_functions(spc[c].fs, guids, thr); c = spc[c].next; }
}

// LocalNotInlinedCallSites: a MapVector<CallBase *, const FunctionSamples *>
var spi_nis_call: i32[>..];
var spi_nis_fs: i32[>..];
var spi_nis_dead: bool[>..];
fn spi_nis_clear() { spi_nis_call.resize(0); spi_nis_fs.resize(0); spi_nis_dead.resize(0); }
fn spi_nis_find(cb: i32) -> i64 { for k in spi_nis_call.len { if !spi_nis_dead[k] && spi_nis_call[k] == cb { return k; } } return -1; }
fn spi_nis_insert(cb: i32, fs: i32) { if spi_nis_find(cb) >= 0 { return; } spi_nis_call.push(cb); spi_nis_fs.push(fs); spi_nis_dead.push(false); }
fn spi_nis_lookup(cb: i32) -> i32 { let k = spi_nis_find(cb); if k < 0 { -1 } else { spi_nis_fs[k] } }
fn spi_nis_erase(cb: i32) { let k = spi_nis_find(cb); if k >= 0 { spi_nis_dead[k] = true; } }

// inlineHotFunctions
fn spi_inline_hot_functions(fv: i32, guids: u64[>..<]&) -> bool {
    spi_nis_clear();
    var changed = false;
    var local_changed = true;
    var cis: i32[>..<] = [];
    var all: i32[>..<] = [];
    var cold: i32[>..<] = [];
    var tmp: i32[>..<] = [];
    var ifs: i32[>..<] = [];
    while local_changed {
        local_changed = false;
        cis.resize(0);
        var bb = func_first_block(fv);
        while bb >= 0 {
            var hot = false;
            all.resize(0);
            cold.resize(0);
            var i = block_first(bb);
            while i >= 0 {
                if is_callbase(i) && !spl_is_intrinsic(i) {
                    let fs = spl_find_callee_fs(i);
                    if fs >= 0 {
                        all.push(i);
                        if spfs_head_estimate(fs) > 0 || sp_is_cs { spi_nis_insert(i, fs); }
                        if spi_callsite_is_hot(fs) { hot = true; }
                        else if spi_should_inline_cold_callee(i) { cold.push(i); }
                    }
                }
                i = inst_next(i);
            }
            // CIS.insert(CIS.begin(), ...)
            tmp.resize(0);
            if hot { for x in all { tmp.push(x); } spi_remark_candidates(all, fv, true); }
            else { for x in cold { tmp.push(x); } spi_remark_candidates(cold, fv, false); }
            for x in cis { tmp.push(x); }
            cis.resize(0);
            for x in tmp { cis.push(x); }
            bb = block_next(bb);
        }
        for i in cis {
            let callee = called_function(i);
            let cfs = spi_nis_lookup(i);
            if callee == fv { continue; }
            if spl_is_indirect_call(i) {
                var sum = spi_indirect_call_fs(i, ifs);
                for fs in ifs {
                    let sum_origin = sum;
                    if spi_lto_phase == 1 {
                        spi_find_external_candidate(i, fs, guids, psi_hot_count_threshold_or_max());
                        continue;
                    }
                    if !spi_callsite_is_hot(fs) { continue; }
                    let inl, ns = spi_try_promote_and_inline(fv, i, fs, spfs_head_estimate(fs), 1.0, sum_origin, sum);
                    sum = ns;
                    if inl { spi_nis_erase(i); local_changed = true; }
                }
            } else if callee >= 0 && dinfo_func_subprogram(callee) >= 0 && !func_is_decl(callee) {
                if spi_try_inline_candidate(i, cfs, 0, 1.0) { spi_nis_erase(i); local_changed = true; }
            } else if spi_lto_phase == 1 {
                spi_find_external_candidate(i, spl_find_callee_fs(i), guids, psi_hot_count_threshold_or_max());
            }
        }
        if local_changed { changed = true; }
    }
    if !sp_is_cs { spi_promote_merge_not_inlined(fv); }
    return changed;
}

// ---------------------------------------------------------------------------------------------
// inlineHotFunctionsWithPriority

struct SpiCand { call: i32, fs: i32, count: u64, dist: f32 }
var spi_q: SpiCand[>..];
// CandidateComparer: LHS < RHS
fn spi_cand_less(l: SpiCand, r: SpiCand) -> bool {
    if l.count != r.count { return l.count < r.count; }
    if l.fs < 0 || r.fs < 0 { return l.fs >= 0; }
    let lb = spfs_body_size(l.fs);
    let rb = spfs_body_size(r.fs);
    if lb != rb { return lb > rb; }
    return spfs_guid(l.fs) < spfs_guid(r.fs);
}
// std::push_heap
fn spi_q_push(c: SpiCand) {
    spi_q.push(c);
    var hole = spi_q.len - 1;
    var parent = (hole - 1) / 2;
    while hole > 0 && spi_cand_less(spi_q[parent], c) { spi_q[hole] = spi_q[parent]; hole = parent; parent = (hole - 1) / 2; }
    spi_q[hole] = c;
}
// std::pop_heap + pop_back
fn spi_q_pop() -> SpiCand {
    let top = spi_q[0];
    let n = spi_q.len - 1;
    let v = spi_q[n];
    spi_q[n] = top;
    // __adjust_heap(first, 0, n, v)
    var hole: i64 = 0;
    var second: i64 = 0;
    while second < (n - 1) / 2 {
        second = 2 * (second + 1);
        if spi_cand_less(spi_q[second], spi_q[second - 1]) { second--; }
        spi_q[hole] = spi_q[second];
        hole = second;
    }
    if (n & 1) == 0 && second == (n - 2) / 2 && n >= 2 {
        second = 2 * (second + 1);
        spi_q[hole] = spi_q[second - 1];
        hole = second - 1;
    }
    // __push_heap(first, hole, 0, v)
    var parent = (hole - 1) / 2;
    while hole > 0 && spi_cand_less(spi_q[parent], v) { spi_q[hole] = spi_q[parent]; hole = parent; parent = (hole - 1) / 2; }
    spi_q[hole] = v;
    let _ = spi_q.pop();
    return top;
}
// getInlineCandidate
fn spi_get_candidate(cb: i32) -> bool, SpiCand {
    let none = SpiCand { call: cb, fs: -1, count: 0, dist: 1.0 };
    if spl_is_intrinsic(cb) { return false, none; }
    let cfs = spl_find_callee_fs(cb);
    if cfs < 0 { return false, none; }
    var factor: f32 = 1.0;
    if pp_extract(cb) { factor = pp_factor; }
    let cnt = (((spfs_head_estimate(cfs) as f32) * factor) as u64);
    return true, SpiCand { call: cb, fs: cfs, count: cnt, dist: factor };
}
fn spi_inline_hot_functions_with_priority(fv: i32, guids: u64[>..<]&) -> bool {
    spi_q.resize(0);
    var bb = func_first_block(fv);
    while bb >= 0 {
        var i = block_first(bb);
        while i >= 0 {
            if is_callbase(i) { let ok, c = spi_get_candidate(i); if ok { spi_q_push(c); } }
            i = inst_next(i);
        }
        bb = block_next(bb);
    }
    let growth = flag_u64("sample-profile-inline-growth-limit", 12);
    var limit: u64 = ((pg_instruction_count(fv) as u64) * growth) & 0xFFFFFFFF;
    let lmax = spo_inline_limit_max & 0xFFFFFFFF;
    let lmin = spo_inline_limit_min & 0xFFFFFFFF;
    if limit > lmax { limit = lmax; }
    if limit < lmin { limit = lmin; }
    spi_nis_clear();
    var changed = false;
    var ifs: i32[>..<] = [];
    var sites: i32[>..<] = [];
    while spi_q.len > 0 && (pg_instruction_count(fv) as u64) < limit {
        var cand = spi_q_pop();
        let i = cand.call;
        let callee = called_function(i);
        if callee == fv { continue; }
        if spl_is_indirect_call(i) {
            var sum = spi_indirect_call_fs(i, ifs);
            let sum_origin = sum;
            sum = ((sum as f32) * cand.dist) as u64;
            var icp_count: u64 = 0;
            for fs in ifs {
                if spi_lto_phase == 1 {
                    spi_find_external_candidate(i, fs, guids, psi_hot_count_threshold_or_max());
                    continue;
                }
                let ecd = ((spfs_head_estimate(fs) as f32) * cand.dist) as u64;
                if icp_count >= flag_u64("sample-profile-icp-relative-hotness-skip", 1) &&
                   ecd * 100 < sum_origin * flag_u64("sample-profile-icp-relative-hotness", 25) { break; }
                if !psi_is_hot_count(ecd) { break; }
                cand = SpiCand { call: i, fs: fs, count: ecd, dist: cand.dist };
                let inl, ns = spi_try_promote_and_inline(fv, i, fs, ecd, cand.dist, sum_origin, sum);
                sum = ns;
                if inl {
                    sites.resize(0);
                    for x in ifi_inlined_call_sites { sites.push(x); }
                    for x in sites { let ok, c = spi_get_candidate(x); if ok { spi_q_push(c); } }
                    icp_count++;
                    changed = true;
                } else if !sp_is_cs {
                    spi_nis_insert(i, fs);
                }
            }
        } else if callee >= 0 && dinfo_func_subprogram(callee) >= 0 && !func_is_decl(callee) {
            if spi_try_inline_candidate(i, cand.fs, cand.count, cand.dist) {
                sites.resize(0);
                for x in ifi_inlined_call_sites { sites.push(x); }
                for x in sites { let ok, c = spi_get_candidate(x); if ok { spi_q_push(c); } }
                changed = true;
            } else if !sp_is_cs {
                spi_nis_insert(i, cand.fs);
            }
        } else if spi_lto_phase == 1 {
            spi_find_external_candidate(i, spl_find_callee_fs(i), guids, psi_hot_count_threshold_or_max());
        }
    }
    if !sp_is_cs { spi_promote_merge_not_inlined(fv); }
    return changed;
}

// ---------------------------------------------------------------------------------------------
// promoteMergeNotInlinedContextSamples

fn spi_promote_merge_not_inlined(fv: i32) {
    for k in spi_nis_call.len {
        if spi_nis_dead[k] { continue; }
        let i = spi_nis_call[k];
        let callee = called_function(i);
        if callee < 0 || func_is_decl(callee) { continue; }
        if rm_enabled(RK_ANALYSIS, SPI_RPASS) {
            rm_start(RK_ANALYSIS, SPI_RPASS, "NotInline", inst_get_md(i, MDK_DBG), inst_parent(i));
            rm_str("previous inlining not repeated: '");
            rm_nv("Callee", val_name(callee), -1);
            rm_str("' into '");
            rm_nv("Caller", val_name(fv), -1);
            rm_str("'");
            rm_finish();
        }
        let fs = spi_nis_fs[k];
        if spfs[fs].total == 0 && spfs_head_estimate(fs) == 0 { continue; }
        if (spfs[fs].attrs & SPA_DUPLICATED_INTO_BASE) != 0 { continue; }
        if spo_merge_inlinee {
            if spfs[fs].head == 0 {
                let _ = spfs_add_head(fs, spfs_head_estimate(fs), 1);
                var ofs = sp_get_samples_for_name(spl_canonical_name(callee));
                if ofs < 0 {
                    let key = (spid_of_name(spl_canonical_str(val_name(callee))) as i64) as u64;
                    let e = hm_get(spi_outline, key, -1);
                    if e >= 0 { ofs = e as i32; }
                    else { ofs = spfs_new(); hm_put(spi_outline, key, ofs as i64); }
                }
                let _ = spfs_merge(ofs, fs, 1);
                spfs_set_context_synthetic(ofs);
            }
        } else {
            var j: i64 = -1;
            for x in spi_ni_fn.len { if spi_ni_fn[x] == callee { j = x; } }
            if j < 0 { spi_ni_fn.push(callee); spi_ni_count.push(0); j = spi_ni_fn.len - 1; }
            spi_ni_count[j] += spfs_head_estimate(fs);
        }
    }
}

// ---------------------------------------------------------------------------------------------
// Remarks (pass "sample-profile-inline": CSINLINE_DEBUG; -annotate-sample-profile-inline-phase fails loudly)

let SPI_RPASS: const u8[:] = "sample-profile-inline";
// emitOptimizationRemarksForInlineCandidates
fn spi_remark_candidates(cands: i32[>..<]&, fv: i32, hot: bool) {
    if !rm_enabled(RK_ANALYSIS, SPI_RPASS) { return; }
    for i in cands {
        let cf = called_function(i);
        if cf < 0 { continue; }
        rm_start(RK_ANALYSIS, SPI_RPASS, "InlineAttempt", inst_get_md(i, MDK_DBG), inst_parent(i));
        rm_str(if hot { "previous inlining reattempted for hotness: '" } else { "previous inlining reattempted for size: '" });
        rm_nv("Callee", val_name(cf), -1);
        rm_str("' into '");
        rm_nv("Caller", val_name(fv), -1);
        rm_str("'");
        rm_finish();
    }
}
// operator<<(Remark, InlineCost)
fn spi_remark_cost(c: ICost) {
    if icost_is_always(c) { rm_str("(cost=always)"); }
    else if icost_is_never(c) { rm_str("(cost=never)"); }
    else {
        rm_str("(cost=");
        rm_nv("Cost", str(c.cost), -1);
        rm_str(", threshold=");
        rm_nv("Threshold", str(c.threshold), -1);
        rm_str(")");
    }
    if c.reason >= 0 { rm_str(": "); rm_nv("Reason", sbytes(c.reason), -1); }
}
// emitInlinedIntoBasedOnCost(ORE, DLoc, Block, Callee, Caller, IC, ForProfileContext = true, PassName)
fn spi_remark_inlined(dl: i32, bb: i32, callee: i32, caller: i32, c: ICost) {
    if !rm_enabled(RK_PASSED, SPI_RPASS) { return; }
    rm_start(RK_PASSED, SPI_RPASS, if icost_is_always(c) { "AlwaysInline" } else { "Inlined" }, dl, bb);
    rm_str("'");
    rm_nv("Callee", val_name(callee), -1);
    rm_str("' inlined into '");
    rm_nv("Caller", val_name(caller), -1);
    rm_str("'");
    rm_str(" to match profiling context");
    rm_str(" with ");
    spi_remark_cost(c);
    // addLocationToRemarks
    if dl >= 0 {
        rm_str(" at callsite ");
        var first = true;
        var d = dl;
        while d >= 0 {
            if !first { rm_str(" @ "); }
            let sp = di_scope_subprogram(di_slot(d, "scope"));
            let off = ((di_int(d, "line") - (if sp >= 0 { di_int(sp, "line") } else { 0 })) & 0xFFFFFFFF) as u64;
            let disc = spl_base_disc(d);
            var nm: const u8[:] = "";
            if sp >= 0 { nm = di_str(sp, "linkageName"); if nm.len == 0 { nm = di_str(sp, "name"); } }
            rm_str(nm);
            rm_str(":");
            rm_nv("Line", str(off), -1);
            rm_str(":");
            rm_nv("Column", str(di_int(d, "column")), -1);
            if disc != 0 { rm_str("."); rm_nv("Disc", str(disc), -1); }
            first = false;
            d = di_slot(d, "inlinedAt");
        }
        rm_str(";");
    }
    rm_finish();
}
fn spi_remark_simple(kind: i64, name: const u8[:], dl: i32, bb: i32, msg: const u8[:]) {
    if !rm_enabled(kind, SPI_RPASS) { return; }
    rm_start(kind, SPI_RPASS, name, dl, bb);
    rm_str(msg);
    rm_finish();
}
