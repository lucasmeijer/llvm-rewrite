// The per-module summary index of ThinLTO: what `opt -module-summary -S` prints after the module.
// Ports of:
//   llvm/lib/Analysis/ModuleSummaryAnalysis.cpp (buildModuleSummaryIndex, computeFunctionSummary,
//                                                computeVariableSummary, computeAliasSummary, findRefEdges)
//   llvm/lib/IR/AsmWriter.cpp                   (AssemblyWriter::printModuleSummaryIndex and the summary printers,
//                                                SlotTracker::processIndex)
//   llvm/lib/IR/ModuleSummaryIndex.cpp          (ModuleSummaryIndex::getFlags)
// Not ported (fail loudly): MemProf allocation / callsite metadata, stack safety parameter
// accesses, module inline asm beyond what asm_symbols.goose scans.
import std;
import os;
import ir;
import irutil;
import calls;
import instinfo;
import gen_attrs;
import gen_iids;
import flags;
import md5;
import ipoutil;
import ipo_globals;
import psi;
import scev;
import vt;
import pm;
import datalayout;
import cfold;
import asm_symbols;

fn sm_fail(what: const u8[:]) {
    write_stderr(str("opt: module summary: ", what, " is not implemented yet in the Goose opt\n"));
    exit(1);
}

// ---------------------------------------------------------------------------------------------
// The index: ValueInfos (GUID -> name, summary) and the summaries

let SK_ALIAS = 0;
let SK_FUNCTION = 1;
let SK_VARIABLE = 2;

// CalleeInfo::HotnessType
let HT_UNKNOWN = 0;
let HT_COLD = 1;
let HT_NONE = 2;
let HT_HOT = 3;
let HT_CRITICAL = 4;

struct SmVi { guid: u64, gv: i32, sum: i32 }
struct SmSum {
    kind: u8, linkage: u8, vis: u8, not_eligible: bool, live: bool, dso_local: bool, can_auto_hide: bool,
    insts: i32, fflags: u32,
    calls_at: i32, ncalls: i32,     // sm_calls
    refs_at: i32, nrefs: i32,       // sm_refs
    ro: bool, wo: bool, constant: bool, vcall_vis: u8,
    aliasee: i32,                   // ValueInfo of the aliasee
    tid_at: i32, ntid: i32,         // the TypeIdInfo lists (sm_tid), 0 = none
    vtf_at: i32, nvtf: i32          // vTableFuncs (sm_vtf)
}
struct SmVtf { vi: i32, offset: u64 }
var sm_vtf: SmVtf[>..<];
// TypeIdCompatibleVtableMap: type id name -> (offset, vtable ValueInfo) list, printed in name order
var sm_tcv_names: i32[>..<];       // string ids, in first-insertion order
var sm_tcv_name_of: i32[>..<];     // entry -> index in sm_tcv_names
var sm_tcv_off: u64[>..<];
var sm_tcv_vi: i32[>..<];
// FunctionSummary::TypeIdInfo entries: list (0 typeTests, 1 typeTestAssumeVCalls, 2 typeCheckedLoadVCalls,
// 3 typeTestAssumeConstVCalls, 4 typeCheckedLoadConstVCalls), GUID, offset, args run in sm_tid_args
struct SmTid { list: u8, guid: u64, offset: u64, args_at: i32, nargs: i32 }
var sm_tid: SmTid[>..<];
var sm_tid_args: u64[>..<];
struct SmCall { vi: i32, hot: u8, tail: bool }
struct SmRef { vi: i32, ro: bool, wo: bool }

var sm_vis: SmVi[>..<];
var sm_vi_map: HMap;               // GUID -> ValueInfo index
var sm_sums: SmSum[>..<];
var sm_calls: SmCall[>..<];
var sm_refs: SmRef[>..<];
var sm_split_lto_unit = false;
var sm_unified_lto = false;
var sm_block_count: u64 = 0;

// GlobalValue::getGUID (the !guid metadata AssignGUIDPass attached, else the global identifier's MD5)
fn sm_guid_of(v: i32) -> u64 {
    if vals[v].kind == VK_FUNC || vals[v].kind == VK_GVAR {
        let m = ig_get_md(v, md_kind_id("guid"));
        if m >= 0 && mds[m].nops > 0 {
            let c = md_op(m, 0);
            if c >= 0 && mds[c].kind == MK_VALUE && vals[mds[c].extra].kind == VK_CINT { return cint_lo(mds[c].extra); }
        }
    }
    var id: u8[>..] = [];
    ig_global_identifier(v, id);
    return md5_hash_u64(id);
}

// ModuleSummaryIndex::getOrInsertValueInfo(GV)
fn sm_vi_for_guid(g: u64, gv: i32) -> i32 {
    let e = hm_get(sm_vi_map, g, -1);
    if e >= 0 {
        if gv >= 0 && sm_vis[e].gv < 0 { sm_vis[e].gv = gv; }
        return e as i32;
    }
    let id = sm_vis.len as i32;
    sm_vis.push(SmVi { guid: g, gv: gv, sum: -1 });
    hm_put(sm_vi_map, g, id as i64);
    return id;
}
fn sm_vi(gv: i32) -> i32 {
    // AssignGUIDPass skips ifuncs and GlobalValue::getGUID of one reads an empty optional (an assertion)
    if vals[gv].kind == VK_IFUNC { sm_fail("a reference to an ifunc (it has no GUID)"); }
    return sm_vi_for_guid(sm_guid_of(gv), gv);
}

// SetVector<ValueInfo>: insertion order, each once. Three sets per function summary (RefEdges, LoadRefEdges,
// StoreRefEdges): items in sm_set_items[sid], membership by stamp per (set, ValueInfo).
let SET_REFS = 0;
let SET_LOADS = 1;
let SET_STORES = 2;
var sm_set0: i32[>..<];
var sm_set1: i32[>..<];
var sm_set2: i32[>..<];
var sm_member: i32[>..];           // (vi * 3 + sid) -> stamp
var sm_set_stamp: i32 = 1;
fn sm_sets_reset() { sm_set0.clear(); sm_set1.clear(); sm_set2.clear(); sm_set_stamp++; }
fn sm_is_member(sid: i64, vi: i32) -> bool {
    let k = (vi as i64) * 3 + sid;
    return k < sm_member.len && sm_member[k] == sm_set_stamp;
}
fn sm_set_insert(sid: i64, vi: i32) -> bool {
    if sm_is_member(sid, vi) { return false; }
    let k = (vi as i64) * 3 + sid;
    while sm_member.len <= k { sm_member.push(0); }
    sm_member[k] = sm_set_stamp;
    if sid == SET_REFS { sm_set0.push(vi); } else if sid == SET_LOADS { sm_set1.push(vi); } else { sm_set2.push(vi); }
    return true;
}
// SetVector::remove (only LoadRefEdges is removed from)
fn sm_loads_remove(vi: i32) -> bool {
    if !sm_is_member(SET_LOADS, vi) { return false; }
    sm_member[(vi as i64) * 3 + SET_LOADS] = 0;
    var keep = 0;
    for x in sm_set1 { if x != vi { sm_set1[keep] = x; keep++; } }
    sm_set1.resize(keep);
    return true;
}

// ---------------------------------------------------------------------------------------------
// findRefEdges

var sm_visited: i32[>..];          // value id -> stamp
var sm_vstamp: i32 = 1;
fn sm_visit(v: i32) -> bool {
    while sm_visited.len <= v as i64 { sm_visited.push(0); }
    if sm_visited[v] == sm_vstamp { return false; }
    sm_visited[v] = sm_vstamp;
    return true;
}
fn sm_unvisit(v: i32) { if (v as i64) < sm_visited.len && sm_visited[v] == sm_vstamp { sm_visited[v] = 0; } }

// isa<User>: constants and instructions (not arguments, blocks, metadata or inline asm)
fn sm_is_user(v: i32) -> bool { v >= 0 && (is_constant(v) || vals[v].kind == VK_INST) }

var sm_local_ifunc = false;        // RefLocalLinkageIFunc / HasLocalIFuncCallOrRef
fn sm_find_ref_edges(cur: i32, refs: i64) -> bool {
    var has_ba = false;
    var wl: i32[>..<] = [];
    if sm_visit(cur) { wl.push(cur); }
    while wl.len > 0 {
        let u = wl[wl.len - 1];
        wl.resize(wl.len - 1);
        let is_cb = vals[u].kind == VK_INST && is_callbase(u);
        let n = nops(u);
        for k in n {
            let o = op(u, k);
            if !sm_is_user(o) { continue; }
            let ok = vals[o].kind as i64;
            if ok == VK_BLOCKADDR { has_ba = true; continue; }
            if ok <= VK_GVAR {
                // not the callee of a call
                if !(is_cb && k == n - 1) {
                    if ok == VK_IFUNC && gv_has_local_linkage(o) { sm_local_ifunc = true; continue; }
                    sm_set_insert(refs, sm_vi(o));
                }
                continue;
            }
            if sm_visit(o) { wl.push(o); }
        }
    }
    if vals[cur].kind == VK_INST {
        // the profiled vtables of a vtable load (IPVK_VTableTarget, at most -icp-max-num-vtables)
        sm_value_profile(cur, 2, flag_int("icp-max-num-vtables", 6) as u64);
        for g in sm_vp_vals { sm_set_insert(refs, sm_vi_for_guid(g, -1)); }
    }
    return has_ba;
}

// getValueProfDataFromInst(I, Kind, MaxNumValueData, TotalC) (GetNoICPValue = false) into sm_vp_vals / sm_vp_counts
var sm_vp_vals: u64[>..<];
var sm_vp_counts: u64[>..<];
fn sm_value_profile(i: i32, kind: u64, maxn: u64) {
    sm_vp_vals.clear();
    sm_vp_counts.clear();
    // mayHaveValueProfileOfKind
    let p = inst_get_md(i, md_kind_id("prof"));
    if p < 0 || mds[p].nops < 5 { return; }
    let t = md_op(p, 0);
    if t < 0 || mds[t].kind != MK_STRING || sbytes(mds[t].extra) != "VP" { return; }
    let k = md_op(p, 1);
    if k < 0 || mds[k].kind != MK_VALUE || vals[mds[k].extra].kind != VK_CINT || cint_lo(mds[k].extra) != kind { return; }
    let tc = md_op(p, 2);
    if tc < 0 || mds[tc].kind != MK_VALUE || vals[mds[tc].extra].kind != VK_CINT { return; }
    var q: i64 = 3;
    while q < mds[p].nops as i64 {
        if sm_vp_vals.len as u64 >= maxn { break; }
        let v = md_op(p, q);
        let c = if q + 1 < mds[p].nops as i64 { md_op(p, q + 1) } else { -1 };
        if v < 0 || c < 0 || mds[v].kind != MK_VALUE || mds[c].kind != MK_VALUE || vals[mds[v].extra].kind != VK_CINT ||
           vals[mds[c].extra].kind != VK_CINT {
            sm_vp_vals.clear();
            sm_vp_counts.clear();
            return;
        }
        let cnt = cint_lo(mds[c].extra);
        if cnt != 0xFFFFFFFFFFFFFFFF {
            sm_vp_vals.push(cint_lo(mds[v].extra));
            sm_vp_counts.push(cnt);
        }
        q += 2;
    }
}

// !prof !{!"VP", i32 kind, ...} of the given value kind
fn sm_check_no_value_profile(i: i32, kind: u64, what: const u8[:]) {
    let p = inst_get_md(i, md_kind_id("prof"));
    if p < 0 || mds[p].nops < 2 { return; }
    let s = md_op(p, 0);
    if s < 0 || mds[s].kind != MK_STRING || sbytes(mds[s].extra) != "VP" { return; }
    let k = md_op(p, 1);
    if k >= 0 && mds[k].kind == MK_VALUE && cint_lo(mds[k].extra) == kind { sm_fail(what); }
}

// ---------------------------------------------------------------------------------------------
// Summaries

fn sm_fn_has(f: i32, kind: i64) -> bool { aset_has(alist_fn(globs[glob_of(f)].attrs), kind) }

// GlobalValue::canBeOmittedFromSymbolTable
fn sm_can_auto_hide(v: i32) -> bool {
    if gv_linkage(v) != LK_LINKONCE_ODR { return false; }
    let u = globs[glob_of(v)].unnamed;
    if u == 2 { return true; }
    if vals[v].kind == VK_GVAR && globs[glob_of(v)].is_const == 0 { return false; }
    return u != 0;
}
// isNonRenamableLocal
fn sm_non_renamable_local(v: i32) -> bool { globs[glob_of(v)].section >= 0 && gv_has_local_linkage(v) }

fn sm_new_summary(kind: i64, v: i32, not_eligible: bool) -> i32 {
    let g = globs[glob_of(v)];
    let id = sm_sums.len as i32;
    sm_sums.push(SmSum { kind: kind as u8, linkage: g.linkage, vis: g.vis, not_eligible: not_eligible, live: false,
        dso_local: g.dso_local != 0, can_auto_hide: sm_can_auto_hide(v), insts: 0, fflags: 0, calls_at: 0, ncalls: 0,
        refs_at: 0, nrefs: 0, ro: false, wo: false, constant: false, vcall_vis: 0, aliasee: -1, tid_at: 0, ntid: 0, vtf_at: 0, nvtf: 0 });
    return id;
}
// addGlobalValueSummary(GV, Summary)
fn sm_add_summary(v: i32, s: i32) { let e = sm_vi(v); sm_vis[e].sum = s; }

var sm_cant_be_promoted: HMap;     // GUIDs

// FunctionSummary::FFlags bits, in the printing order
let FF_READ_NONE: u32 = 1;
let FF_READ_ONLY: u32 = 2;
let FF_NO_RECURSE: u32 = 4;
let FF_RETURN_DOES_NOT_ALIAS: u32 = 8;
let FF_NO_INLINE: u32 = 16;
let FF_ALWAYS_INLINE: u32 = 32;
let FF_NO_UNWIND: u32 = 64;
let FF_MAY_THROW: u32 = 128;
let FF_HAS_UNKNOWN_CALL: u32 = 256;
let FF_MUST_BE_UNREACHABLE: u32 = 512;

// CallGraphEdges: a MapVector<ValueInfo, CalleeInfo>
var sm_edge_vi: i32[>..<];
var sm_edge_hot: u8[>..<];
var sm_edge_tail: bool[>..<];
var sm_edge_map: HMap;
fn sm_edge(vi: i32) -> i64 {
    let e = hm_get(sm_edge_map, vi as u64, -1);
    if e >= 0 { return e; }
    sm_edge_vi.push(vi);
    sm_edge_hot.push(HT_UNKNOWN as u8);
    sm_edge_tail.push(false);
    hm_put(sm_edge_map, vi as u64, sm_edge_vi.len - 1);
    return sm_edge_vi.len - 1;
}
fn sm_update_hotness(e: i64, h: i64) { if h > sm_edge_hot[e] as i64 { sm_edge_hot[e] = h as u8; } }

// getHotness(ProfileCount, PSI)
fn sm_hotness(count: u64) -> i64 {
    if psi_is_hot_count(count) { return HT_HOT; }
    if psi_is_cold_count(count) { return HT_COLD; }
    return HT_NONE;
}

fn sm_force_cold() -> i64 {
    // -force-summary-edges-cold: none / all-non-critical (1) / all (2)
    let v = flag_str("force-summary-edges-cold");
    if v == "" || v == "none" { return 0; }
    if v == "all-non-critical" { return 1; }
    if v == "all" { return 2; }
    write_stderr(str("opt: for the --force-summary-edges-cold option: Cannot find option named '", v, "'!\n"));
    exit(1);
    return 0;
}

// Function::getImportGUIDs: the GUIDs after the count in !prof !{!"function_entry_count", count, guids...}, as the
// DenseSet<GUID> iterates them (bucket order: mix() hash, linear probing, 64 buckets at the first insert,
// doubling when 3/4 full; a rehash re-inserts in old bucket order)
fn dm_mix(x0: u64) -> u64 { var x = x0 * 0xbf58476d1ce4e5b9; x ^= x >> 31; return x; }
fn sm_dm_place(buckets: u64[>..<]&, used: bool[>..<]&, k: u64) {
    let mask = (buckets.len - 1) as u64;
    var b = ((dm_mix(k) & 0xFFFFFFFF) & mask) as i64;
    while used[b] { b = ((b as u64 + 1) & mask) as i64; }
    used[b] = true;
    buckets[b] = k;
}
fn sm_import_guids(f: i32, out: u64[>..<]&) {
    let p = ig_get_md(f, md_kind_id("prof"));
    if p < 0 || mds[p].nops < 2 { return; }
    let s = md_op(p, 0);
    if s < 0 || mds[s].kind != MK_STRING || sbytes(mds[s].extra) != "function_entry_count" { return; }
    var buckets: u64[>..<] = [];
    var used: bool[>..<] = [];
    var count: i64 = 0;
    for k in 2..(mds[p].nops as i64) {
        let c = md_op(p, k);
        if c < 0 || mds[c].kind != MK_VALUE { continue; }
        let g = cint_lo(mds[c].extra);
        if buckets.len == 0 { buckets.resize(64, 0); used.resize(64, false); }
        var dup = false;
        for x, j in buckets { if used[j] && x == g { dup = true; } }
        if dup { continue; }
        if (count + 1) * 4 >= buckets.len * 3 {
            var nb: u64[>..<] = [];
            var nu: bool[>..<] = [];
            nb.resize(buckets.len * 2, 0);
            nu.resize(buckets.len * 2, false);
            for x, j in buckets { if used[j] { sm_dm_place(nb, nu, x); } }
            buckets.clear(); used.clear();
            for x in nb { buckets.push(x); }
            for x in nu { used.push(x); }
        }
        sm_dm_place(buckets, used, g);
        count++;
    }
    for x, j in buckets { if used[j] { out.push(x); } }
}

// The TypeIdInfo SetVectors of the function being summarized
var sm_cur_tid: SmTid[>..<];
var sm_cur_tid_args: u64[>..<];
var sm_args_tmp: u64[>..<];
fn sm_tid_insert(list: i64, guid: u64, offset: u64, args: const u64[:]) {
    for t in sm_cur_tid {
        if t.list as i64 != list || t.guid != guid || t.offset != offset || t.nargs as i64 != args.len { continue; }
        var same = true;
        for q in args.len { if sm_cur_tid_args[t.args_at + q] != args[q] { same = false; } }
        if same { return; }
    }
    let at = sm_cur_tid_args.len as i32;
    for a in args { sm_cur_tid_args.push(a); }
    sm_cur_tid.push(SmTid { list: list as u8, guid: guid, offset: offset, args_at: at, nargs: args.len as i32 });
}

// DevirtCallSite list of findDevirtualizableCalls*: (offset, call)
var sm_dv_off: u64[>..<];
var sm_dv_call: i32[>..<];

// findCallsAtConstantOffset
var sm_ustack: i32[>..<];          // the use lists the two recursive walks iterate (each frame its own range)
recursive fn sm_calls_at_offset(non_call: bool&, track: bool, fptr: i32, offset: u64, ci: i32) {
    let mark = sm_ustack.len;
    var u = first_use(fptr);
    while u >= 0 { sm_ustack.push(use_user(u)); u = use_next(u); }
    let end = sm_ustack.len;
    for q in mark..end {
        let user = sm_ustack[q];
        if !is_inst(user) { continue; }
        if inst_func(ci) != inst_func(user) { continue; }
        if !dom_inst(ci, user) { continue; }
        let o = iop(user);
        if o == OP_BITCAST { sm_calls_at_offset(non_call, track, user, offset, ci); }
        else if o == OP_CALL || o == OP_INVOKE { sm_dv_off.push(offset); sm_dv_call.push(user); }
        else if track { non_call = true; }
    }
    sm_ustack.resize(mark);
}
// findLoadCallsAtConstantOffset
recursive fn sm_load_calls_at_offset(vptr: i32, offset: i64, ci: i32) {
    let mark = sm_ustack.len;
    var u = first_use(vptr);
    while u >= 0 { sm_ustack.push(use_user(u)); u = use_next(u); }
    let end = sm_ustack.len;
    var dummy = false;
    for q in mark..end {
        let user = sm_ustack[q];
        if !is_inst(user) { continue; }
        let o = iop(user);
        if o == OP_BITCAST { sm_load_calls_at_offset(user, offset, ci); }
        else if o == OP_LOAD { sm_calls_at_offset(dummy, false, user, offset as! u64, ci); }
        else if o == OP_GEP {
            var all_const = true;
            for k in 1..nops(user) { if vals[op(user, k)].kind != VK_CINT { all_const = false; } }
            if op(user, 0) == vptr && all_const {
                let ok, goff = gep_accumulate_constant_offset(user);
                if !ok { fatal("internal: module summary: a constant-index GEP without a constant offset"); }
                sm_load_calls_at_offset(user, offset + goff, ci);
            }
        } else if o == OP_CALL && call_iid(user) == IID_load_relative {
            let lo = op(user, 1);
            if vals[lo].kind == VK_CINT { sm_calls_at_offset(dummy, false, user, (offset + ci_sval(lo)) as! u64, ci); }
        }
    }
    sm_ustack.resize(mark);
}

// The type id string of a type test argument (MetadataAsValue of an MDString), -1 otherwise
fn sm_type_id_arg(ci: i32, k: i64) -> i32 {
    let a = op(ci, k);
    if a < 0 || vals[a].kind != VK_MDVAL { return -1; }
    let m = vals[a].sub;
    if m < 0 || mds[m].kind != MK_STRING { return -1; }
    return mds[m].extra;
}

// addVCallToSet
fn sm_add_vcall(k: i64, guid: u64, vlist: i64, clist: i64) {
    let c = sm_dv_call[k];
    sm_args_tmp.clear();
    let n = cb_nargs(c);
    for j in 1..n {
        let a = op(c, j);
        if vals[a].kind != VK_CINT || ci_w(a) > 64 { sm_tid_insert(vlist, guid, sm_dv_off[k], []); return; }
        sm_args_tmp.push(cint_lo(a));
    }
    sm_tid_insert(clist, guid, sm_dv_off[k], sm_args_tmp[..]);
}

// addIntrinsicToSummary
fn sm_add_intrinsic(ci: i32, iid: i32) {
    if iid == IID_type_test || iid == IID_public_type_test {
        let tid = sm_type_id_arg(ci, 1);
        if tid < 0 { return; }
        let guid = md5_hash_u64(sbytes(tid));
        var non_assume = false;
        var has_assume = false;
        var u = first_use(ci);
        while u >= 0 {
            let us = use_user(u);
            if is_inst(us) && iop(us) == OP_CALL && call_iid(us) == IID_assume { has_assume = true; } else { non_assume = true; }
            u = use_next(u);
        }
        if non_assume { sm_tid_insert(0, guid, 0, []); }
        // findDevirtualizableCallsForTypeTest
        sm_dv_off.clear(); sm_dv_call.clear();
        if has_assume { sm_load_calls_at_offset(strip_pointer_casts(op(ci, 0)), 0, ci); }
        for k in sm_dv_call.len { sm_add_vcall(k, guid, 1, 3); }
        return;
    }
    if iid == IID_type_checked_load || iid == IID_type_checked_load_relative {
        let tid = sm_type_id_arg(ci, 2);
        if tid < 0 { return; }
        let guid = md5_hash_u64(sbytes(tid));
        // findDevirtualizableCallsForTypeCheckedLoad
        sm_dv_off.clear(); sm_dv_call.clear();
        var non_call = false;
        let off = op(ci, 1);
        if vals[off].kind != VK_CINT {
            non_call = true;
        } else {
            var loaded: i32[>..<] = [];
            var u = first_use(ci);
            while u >= 0 {
                let us = use_user(u);
                var used = false;
                if is_inst(us) && iop(us) == OP_EXTRACTVALUE && insts[inst_of(us)].naux == 1 {
                    let idx = ints[insts[inst_of(us)].aux];
                    if idx == 0 { loaded.push(us); used = true; }
                    else if idx == 1 { used = true; }
                }
                if !used { non_call = true; }
                u = use_next(u);
            }
            for lp in loaded { sm_calls_at_offset(non_call, true, lp, cint_lo(off), ci); }
        }
        if non_call { sm_tid_insert(0, guid, 0, []); }
        for k in sm_dv_call.len { sm_add_vcall(k, guid, 2, 4); }
    }
}

// computeFunctionSummary
fn sm_function_summary(f: i32, has_locals_in_used_or_asm: bool, is_thin: bool, force_cold: i64) {
    var num_insts: i32 = 0;
    sm_edge_vi.clear(); sm_edge_hot.clear(); sm_edge_tail.clear(); hm_clear(sm_edge_map);
    sm_cur_tid.clear(); sm_cur_tid_args.clear();
    sm_sets_reset();
    let refs = SET_REFS;
    let load_refs = SET_LOADS;
    let store_refs = SET_STORES;
    sm_vstamp++;
    sm_local_ifunc = false;
    sm_find_ref_edges(f, refs);
    // findImplicitRefEdges
    let ik = md_kind_id("implicit.ref");
    let g = glob_of(f);
    for j in globs[g].nmd {
        if md_att[globs[g].md + 2 * j] != ik { continue; }
        let m = md_att[globs[g].md + 2 * j + 1];
        for k in mds[m].nops {
            let o = md_op(m, k as i64);
            if o >= 0 && mds[o].kind == MK_VALUE && vals[mds[o].extra].kind <= VK_GVAR { sm_set_insert(refs, sm_vi(mds[o].extra)); }
        }
    }
    var loads: i32[>..<] = [];
    var stores: i32[>..<] = [];
    var has_inline_asm_internal = false;
    var has_indirbr_to_ba = false;
    var has_unknown_call = false;
    var may_throw = false;
    var b = func_first_block(f);
    while b >= 0 {
        // BB.hasAddressTaken(): a blockaddress used by something other than a callbr
        var u = first_use(b);
        while u >= 0 {
            let ba = use_user(u);
            if vals[ba].kind == VK_BLOCKADDR {
                var x = first_use(ba);
                while x >= 0 {
                    let us = use_user(x);
                    if !(is_inst(us) && iop(us) == OP_CALLBR) { has_indirbr_to_ba = true; }
                    x = use_next(x);
                }
            }
            u = use_next(u);
        }
        var i = block_first(b);
        while i >= 0 {
            let ni = inst_next(i);
            let iid = inst_iid(i);
            if iid == IID_pseudoprobe || iid == IID_dbg_value || iid == IID_dbg_declare { i = ni; continue; }
            num_insts++;
            let o = iop(i);
            if is_thin {
                if o == OP_LOAD && !inst_is_volatile(i) {
                    sm_visit(i);
                    loads.push(i);
                    i = ni;
                    continue;
                }
                if o == OP_STORE && !inst_is_volatile(i) {
                    sm_visit(i);
                    stores.push(i);
                    let stored = op(i, 0);
                    if stored >= 0 && vals[stored].kind <= VK_GVAR { sm_set_insert(refs, sm_vi(stored)); }
                    else if sm_is_user(stored) { sm_find_ref_edges(stored, refs); }
                    i = ni;
                    continue;
                }
            }
            sm_find_ref_edges(i, refs);
            if !is_callbase(i) {
                if inst_may_throw(i) { may_throw = true; }
                i = ni;
                continue;
            }
            let is_call = o == OP_CALL;
            var called_value = cb_callee(i);
            var called_fn = called_function(i);
            if is_call && called_value >= 0 && vals[called_value].kind == VK_INLINEASM && has_locals_in_used_or_asm {
                has_inline_asm_internal = true;
            }
            if called_value >= 0 && called_fn < 0 {
                called_value = strip_pointer_casts(called_value);
                if vals[called_value].kind == VK_FUNC { called_fn = called_value; }
            }
            if called_value >= 0 && vals[called_value].kind == VK_ALIAS {
                let ao = ig_aliasee_object(called_value);
                if ao >= 0 && vals[ao].kind == VK_FUNC { called_fn = ao; }
            }
            if called_fn >= 0 {
                if is_call && func_iid(called_fn) != 0 {
                    sm_add_intrinsic(i, func_iid(called_fn) as i32);
                    i = ni;
                    continue;
                }
                let ok, cnt = psi_profile_count(i, true);
                var hot = if ok { sm_hotness(cnt) } else { HT_UNKNOWN };
                if force_cold != 0 { hot = HT_COLD; }
                let e = sm_edge(sm_vi(called_value));
                sm_update_hotness(e, hot);
                if is_call && insts[inst_of(i)].pred == 1 { sm_edge_tail[e] = true; }
                if is_call && (insts[inst_of(i)].pred == 2) { sm_edge_tail[e] = true; }
            } else {
                has_unknown_call = true;
                if called_value >= 0 && vals[called_value].kind == VK_IFUNC && gv_has_local_linkage(called_value) { sm_local_ifunc = true; }
                if is_call && called_value >= 0 && vals[called_value].kind == VK_INLINEASM { i = ni; continue; }
                if called_value < 0 || is_constant(called_value) { i = ni; continue; }
                let cm = inst_get_md(i, md_kind_id("callees"));
                if cm >= 0 {
                    for k in mds[cm].nops {
                        let x = md_op(cm, k as i64);
                        if x >= 0 && mds[x].kind == MK_VALUE && vals[mds[x].extra].kind == VK_FUNC { sm_edge(sm_vi(mds[x].extra)); }
                    }
                }
                // ICallPromotionAnalysis::getPromotionCandidatesForInstruction: every profiled target, at most
                // max(-icp-max-prom, -module-summary-max-indirect-edges)
                let maxp = flag_int("icp-max-prom", 3) as u64;
                let maxe = flag_int("module-summary-max-indirect-edges", 0) as u64;
                sm_value_profile(i, 0, if maxp > maxe { maxp } else { maxe });
                for q in sm_vp_vals.len {
                    let e = sm_edge(sm_vi_for_guid(sm_vp_vals[q], -1));
                    sm_update_hotness(e, sm_hotness(sm_vp_counts[q]));
                }
            }
            if !is_thin { i = ni; continue; }
            if inst_get_md(i, md_kind_id("callsite")) >= 0 || inst_get_md(i, md_kind_id("memprof")) >= 0 {
                sm_fail("MemProf !memprof / !callsite metadata (allocs and callsites)");
            }
            i = ni;
        }
        b = block_next(b);
    }
    // Index.addBlockCount with a partial sample profile and -scale-partial-sample-profile-working-set-size
    if psi_has_partial_sample_profile() && flag_bool("scale-partial-sample-profile-working-set-size", true) {
        var nb: u64 = 0;
        var bb = func_first_block(f);
        while bb >= 0 { nb++; bb = block_next(bb); }
        sm_block_count += nb;
    }
    var refs_out: SmRef[>..<] = [];
    if is_thin {
        // AddRefEdges(NonVolatileLoads, LoadRefEdges, Visited): each load leaves the cache first
        for l in loads { sm_unvisit(l); sm_find_ref_edges(l, load_refs); }
        sm_vstamp++;    // StoreCache: a fresh set
        for s in stores { sm_unvisit(s); sm_find_ref_edges(s, store_refs); }
        for vi in sm_set2 { if sm_loads_remove(vi) { sm_set_insert(refs, vi); } }
        let ref_cnt = sm_set0.len;
        for vi in sm_set1 { sm_set_insert(refs, vi); }
        let first_wo = sm_set0.len;
        for vi in sm_set2 { sm_set_insert(refs, vi); }
        for vi, k in sm_set0 { refs_out.push(SmRef { vi: vi, ro: k >= ref_cnt && k < first_wo, wo: k >= first_wo }); }
    } else {
        for vi in sm_set0 { refs_out.push(SmRef { vi: vi, ro: false, wo: false }); }
    }
    var imports: u64[>..<] = [];
    sm_import_guids(f, imports);
    for gid in imports {
        sm_update_hotness(sm_edge(sm_vi_for_guid(gid, -1)), if force_cold == 2 { HT_COLD } else { HT_CRITICAL });
    }
    let nrl = sm_non_renamable_local(f);
    let not_eligible = nrl || has_inline_asm_internal || has_indirbr_to_ba || sm_local_ifunc;
    let s = sm_new_summary(SK_FUNCTION, f, not_eligible);
    sm_sums[s].insts = num_insts;
    let me = aset_memory(alist_fn(globs[g].attrs));
    var ff: u32 = 0;
    if me_none(me) { ff |= FF_READ_NONE; }
    if me_only_reads(me) && !me_none(me) { ff |= FF_READ_ONLY; }
    if sm_fn_has(f, AK_NoRecurse) { ff |= FF_NO_RECURSE; }
    if aset_has(alist_ret(globs[g].attrs), AK_NoAlias) { ff |= FF_RETURN_DOES_NOT_ALIAS; }
    if sm_fn_has(f, AK_NoInline) { ff |= FF_NO_INLINE; }
    if sm_fn_has(f, AK_AlwaysInline) { ff |= FF_ALWAYS_INLINE; }
    if sm_fn_has(f, AK_NoUnwind) { ff |= FF_NO_UNWIND; }
    if may_throw { ff |= FF_MAY_THROW; }
    if has_unknown_call { ff |= FF_HAS_UNKNOWN_CALL; }
    let et = block_terminator(func_entry(f));
    if et >= 0 && iop(et) == OP_UNREACHABLE { ff |= FF_MUST_BE_UNREACHABLE; }
    sm_sums[s].fflags = ff;
    sm_sums[s].refs_at = sm_refs.len as i32;
    sm_sums[s].nrefs = refs_out.len as i32;
    for r in refs_out { sm_refs.push(r); }
    // TypeIdInfo: the five SetVectors in order
    sm_sums[s].tid_at = sm_tid.len as i32;
    for lst in 5 {
        for t in sm_cur_tid {
            if t.list as i64 != lst { continue; }
            let at = sm_tid_args.len as i32;
            for q in t.nargs { sm_tid_args.push(sm_cur_tid_args[t.args_at + q]); }
            sm_tid.push(SmTid { list: t.list, guid: t.guid, offset: t.offset, args_at: at, nargs: t.nargs });
        }
    }
    sm_sums[s].ntid = (sm_tid.len as i32) - sm_sums[s].tid_at;
    sm_sums[s].calls_at = sm_calls.len as i32;
    sm_sums[s].ncalls = sm_edge_vi.len as i32;
    for e in sm_edge_vi.len { sm_calls.push(SmCall { vi: sm_edge_vi[e], hot: sm_edge_hot[e], tail: sm_edge_tail[e] }); }
    if nrl { hm_put(sm_cant_be_promoted, sm_guid_of(f), 1); }
    sm_add_summary(f, s);
}

// findFuncPointers
recursive fn sm_find_func_pointers(c: i32, start: u64, orig: i32) {
    if c < 0 { return; }
    let ty = vals[c].ty as i32;
    if ty_kind(ty) == TK_PTR {
        let x = strip_pointer_casts(c);
        let is_fn = vals[x].kind == VK_FUNC || (vals[x].kind == VK_ALIAS && op(x, 0) >= 0 && vals[op(x, 0)].kind == VK_FUNC);
        if is_fn {
            if val_name(x) != "__cxa_pure_virtual" { sm_vtf.push(SmVtf { vi: sm_vi(x), offset: start }); }
            return;
        }
    }
    let k = vals[c].kind as i64;
    if k == VK_CSTRUCT {
        let n = types[ty].cnt;
        for e in n {
            let off = dl_struct_offset(ty, e);
            // getElementContainingOffset: the last element starting at or before off
            var opi: i64 = 0;
            for q in n { if dl_struct_offset(ty, q) <= off { opi = q; } }
            sm_find_func_pointers(op(c, opi), start + off as u64, orig);
        }
    } else if k == VK_CARRAY {
        let es = dl_alloc_size(types[ty].a) as u64;
        for e in nops(c) { sm_find_func_pointers(op(c, e), start + (e as u64) * es, orig); }
    } else if k == VK_CEXPR {
        // a relative vtable: trunc (sub (ptrtoint F), (ptrtoint OrigGV + off))
        if csts[vals[c].sub].op as i64 != OP_TRUNC { return; }
        let ce = op(c, 0);
        if vals[ce].kind != VK_CEXPR || csts[vals[ce].sub].op as i64 != OP_SUB { return; }
        let lhs = constant_offset_from_global(op(ce, 0));
        let loff = vt_off;
        let rhs = constant_offset_from_global(op(ce, 1));
        let roff = vt_off;
        if lhs >= 0 && rhs == orig && loff == 0 && roff <= dl_alloc_size(vals[op(orig, 0)].ty as i32) {
            sm_find_func_pointers(lhs, start, orig);
        }
    }
}

// computeVariableSummary
fn sm_variable_summary(v: i32) {
    sm_sets_reset();
    sm_vstamp++;
    sm_local_ifunc = false;
    let has_ba = sm_find_ref_edges(v, SET_REFS);
    let not_eligible = has_ba || sm_local_ifunc;
    let nrl = sm_non_renamable_local(v);
    let s = sm_new_summary(SK_VARIABLE, v, nrl);
    if !sm_split_lto_unit {
        // V.getMetadata(MD_type, Types)
        let tk = md_kind_id("type");
        let gg = glob_of(v);
        var types_md: i32[>..<] = [];
        for j in globs[gg].nmd { if md_att[globs[gg].md + 2 * j] == tk { types_md.push(md_att[globs[gg].md + 2 * j + 1]); } }
        if types_md.len > 0 {
            // computeVTableFuncs
            sm_sums[s].vtf_at = sm_vtf.len as i32;
            if globs[gg].is_const != 0 { sm_find_func_pointers(op(v, 0), 0, v); }
            sm_sums[s].nvtf = (sm_vtf.len as i32) - sm_sums[s].vtf_at;
            // recordTypeIdCompatibleVtableReferences
            for t in types_md {
                let off = cint_lo(mds[md_op(t, 0)].extra);
                let tid = md_op(t, 1);
                if tid >= 0 && mds[tid].kind == MK_STRING {
                    var ni: i32 = -1;
                    for x, q in sm_tcv_names { if x == mds[tid].extra { ni = q as i32; } }
                    if ni < 0 { ni = sm_tcv_names.len as i32; sm_tcv_names.push(mds[tid].extra); }
                    sm_tcv_name_of.push(ni);
                    sm_tcv_off.push(off);
                    sm_tcv_vi.push(sm_vi(v));
                }
            }
        }
    }
    let g = globs[glob_of(v)];
    let can_internalize = g.comdat < 0 && g.linkage as i64 != LK_APPENDING && !gv_is_interposable(v, true) &&
        g.linkage as i64 != LK_AVAILABLE_EXTERNALLY && g.dll != 2;
    let constant = g.is_const != 0;
    sm_sums[s].ro = can_internalize;
    sm_sums[s].wo = if constant { false } else { can_internalize };
    sm_sums[s].constant = constant;
    // GlobalObject::getVCallVisibility
    let vm = ig_get_md(v, md_kind_id("vcall_visibility"));
    if vm >= 0 && mds[vm].nops > 0 {
        let c = md_op(vm, 0);
        if c >= 0 && mds[c].kind == MK_VALUE { sm_sums[s].vcall_vis = cint_lo(mds[c].extra) as u8; }
    }
    sm_sums[s].refs_at = sm_refs.len as i32;
    sm_sums[s].nrefs = sm_set0.len as i32;
    for vi in sm_set0 { sm_refs.push(SmRef { vi: vi, ro: false, wo: false }); }
    if nrl { hm_put(sm_cant_be_promoted, sm_guid_of(v), 1); }
    if not_eligible { sm_sums[s].not_eligible = true; }
    sm_add_summary(v, s);
}

// computeAliasSummary
fn sm_alias_summary(a: i32) {
    let ao = ig_aliasee_object(a);
    if ao < 0 { sm_fail("an alias without an aliasee object"); }
    if vals[ao].kind == VK_IFUNC { return; }
    let nrl = sm_non_renamable_local(a);
    let s = sm_new_summary(SK_ALIAS, a, nrl);
    let avi = hm_get(sm_vi_map, sm_guid_of(ao), -1);
    if avi < 0 || sm_vis[avi].sum < 0 { fatal("internal: module summary: alias expects aliasee summary to be available"); }
    sm_sums[s].aliasee = avi as i32;
    if nrl { hm_put(sm_cant_be_promoted, sm_guid_of(a), 1); }
    sm_add_summary(a, s);
}

// findBaseObject(C, Aliases, Op) with Op = Index.getGlobalValueSummary(GV)->setLive(true)
fn sm_set_live_gv(v: i32) {
    let e = hm_get(sm_vi_map, sm_guid_of(v), -1);
    if e < 0 || sm_vis[e].sum < 0 { sm_fail("an ifunc resolver path through a global without a summary"); }
    sm_sums[sm_vis[e].sum].live = true;
}
recursive fn sm_resolver_path(c: i32, seen: i32[>..<]&) -> i32 {
    if c < 0 { return -1; }
    let k = vals[c].kind as i64;
    if k == VK_FUNC || k == VK_GVAR || k == VK_IFUNC { sm_set_live_gv(c); return c; }
    if k == VK_ALIAS {
        sm_set_live_gv(c);
        for x in seen { if x == c { return -1; } }
        seen.push(c);
        return sm_resolver_path(op(c, 0), seen);
    }
    if k == VK_CEXPR {
        let o = csts[vals[c].sub].op as i64;
        if o == OP_ADD {
            let l = sm_resolver_path(op(c, 0), seen);
            let r = sm_resolver_path(op(c, 1), seen);
            if l >= 0 && r >= 0 { return -1; }
            return if l >= 0 { l } else { r };
        }
        if o == OP_SUB {
            if sm_resolver_path(op(c, 1), seen) >= 0 { return -1; }
            return sm_resolver_path(op(c, 0), seen);
        }
        if o == OP_INTTOPTR || o == OP_PTRTOADDR || o == OP_PTRTOINT || o == OP_BITCAST || o == OP_ADDRSPACECAST || o == OP_GEP {
            return sm_resolver_path(op(c, 0), seen);
        }
    }
    return -1;
}

fn sm_set_live_root(name: const u8[:]) {
    let e = hm_get(sm_vi_map, md5_hash_u64(name), -1);
    if e >= 0 && sm_vis[e].sum >= 0 { sm_sums[sm_vis[e].sum].live = true; }
}

fn sm_module_flag_int(m: i32, key: const u8[:]) -> bool, u64 {
    for nm in named_mds {
        if nm.module != m || sbytes(nm.name) != "llvm.module.flags" { continue; }
        for j in nm.nops {
            let f = md_ops[nm.ops + j];
            if f < 0 || mds[f].nops < 3 { continue; }
            let k = md_op(f, 1);
            if k < 0 || mds[k].kind != MK_STRING || sbytes(mds[k].extra) != key { continue; }
            let v = md_op(f, 2);
            if v >= 0 && mds[v].kind == MK_VALUE && vals[mds[v].extra].kind == VK_CINT { return true, cint_lo(mds[v].extra); }
            return false, 0;
        }
    }
    return false, 0;
}

// buildModuleSummaryIndex
fn sm_build(m: i32) {
    sm_vis.clear(); hm_clear(sm_vi_map); sm_sums.clear(); sm_calls.clear(); sm_refs.clear(); hm_clear(sm_cant_be_promoted);
    sm_tid.clear(); sm_tid_args.clear(); sm_vtf.clear();
    sm_tcv_names.clear(); sm_tcv_name_of.clear(); sm_tcv_off.clear(); sm_tcv_vi.clear();
    sm_block_count = 0;
    psi_get(m);
    let s1, v1 = sm_module_flag_int(m, "EnableSplitLTOUnit");
    sm_split_lto_unit = s1 && v1 != 0;
    let s2, v2 = sm_module_flag_int(m, "UnifiedLTO");
    sm_unified_lto = s2 && v2 != 0;
    // collectUsedGlobalVariables: the local ones can't be promoted
    var used: i32[>..<] = [];
    ig_collect_used(m, false, used);
    ig_collect_used(m, true, used);
    var locals_used: i32[>..<] = [];
    for u in used {
        if u >= 0 && vals[u].kind <= VK_GVAR && gv_has_local_linkage(u) {
            var dup = false;
            for x in locals_used { if x == u { dup = true; } }
            if !dup { locals_used.push(u); }
            hm_put(sm_cant_be_promoted, sm_guid_of(u), 1);
        }
    }
    // the local symbols of module inline asm (ModuleSymbolTable::CollectAsmSymbols)
    var has_local_asm = false;
    if modules[m].asm_ >= 0 && strs[modules[m].asm_].len > 0 {
        collect_asm_symbols(sbytes(modules[m].asm_));
        for k in as_names.len {
            // only Defined has neither SF_Weak nor SF_Global
            if as_states[k] != RS_DEFINED { continue; }
            has_local_asm = true;
            let gv = symtab_lookup(modules[m].symtab, as_names[k]);
            if gv < 0 { continue; }
            if !ig_is_declaration(gv) { fatal("internal: module summary: Def in module asm already has definition"); }
            let isf = vals[gv].kind == VK_FUNC;
            let s = sm_new_summary(if isf { SK_FUNCTION } else { SK_VARIABLE }, gv, true);
            sm_sums[s].linkage = LK_INTERNAL as u8;
            sm_sums[s].vis = 0;
            sm_sums[s].live = true;
            hm_put(sm_cant_be_promoted, sm_guid_of(gv), 1);
            if isf {
                var ff: u32 = FF_MAY_THROW | FF_HAS_UNKNOWN_CALL;
                if sm_fn_has(gv, AK_ReadNone) { ff |= FF_READ_NONE; }
                if sm_fn_has(gv, AK_ReadOnly) { ff |= FF_READ_ONLY; }
                if sm_fn_has(gv, AK_NoRecurse) { ff |= FF_NO_RECURSE; }
                if aset_has(alist_ret(globs[glob_of(gv)].attrs), AK_NoAlias) { ff |= FF_RETURN_DOES_NOT_ALIAS; }
                if sm_fn_has(gv, AK_AlwaysInline) { ff |= FF_ALWAYS_INLINE; }
                if sm_fn_has(gv, AK_NoUnwind) { ff |= FF_NO_UNWIND; }
                sm_sums[s].fflags = ff;
            } else {
                sm_sums[s].constant = globs[glob_of(gv)].is_const != 0;
            }
            sm_add_summary(gv, s);
        }
    }
    var is_thin = true;
    let s3, v3 = sm_module_flag_int(m, "ThinLTO");
    if s3 { is_thin = v3 != 0; }
    var f = modules[m].first_func;
    while f >= 0 {
        if !func_is_decl(f) && aset_has(alist_fn(globs[glob_of(f)].attrs), AK_SanitizeMemTag) {
            sm_fail("stack safety parameter accesses (sanitize_memtag)");
        }
        f = globs[glob_of(f)].next;
    }
    if flag_bool("stack-safety-run", false) { sm_fail("stack safety parameter accesses (-stack-safety-run)"); }
    let force_cold = sm_force_cold();
    f = modules[m].first_func;
    while f >= 0 {
        if !func_is_decl(f) { sm_function_summary(f, locals_used.len > 0 || has_local_asm, is_thin, force_cold); }
        f = globs[glob_of(f)].next;
    }
    var v = modules[m].first_gvar;
    while v >= 0 {
        if !ig_is_declaration(v) { sm_variable_summary(v); }
        v = globs[glob_of(v)].next;
    }
    var a = modules[m].first_alias;
    while a >= 0 { sm_alias_summary(a); a = globs[glob_of(a)].next; }
    // GlobalIFunc::applyAlongResolverPath: every global on the resolver path is live
    var ifn = modules[m].first_ifunc;
    while ifn >= 0 {
        var seen: i32[>..<] = [];
        sm_resolver_path(op(ifn, 0), seen);
        ifn = globs[glob_of(ifn)].next;
    }
    for u in locals_used {
        let e = hm_get(sm_vi_map, sm_guid_of(u), -1);
        if e < 0 || sm_vis[e].sum < 0 { fatal("internal: module summary: missing summary for global value"); }
        sm_sums[sm_vis[e].sum].not_eligible = true;
    }
    sm_set_live_root("llvm.used");
    sm_set_live_root("llvm.compiler.used");
    sm_set_live_root("llvm.global_ctors");
    sm_set_live_root("llvm.global_dtors");
    sm_set_live_root("llvm.global.annotations");
    for x in sm_vis {
        if x.sum < 0 { continue; }
        let s = x.sum;
        if !is_thin { sm_sums[s].not_eligible = true; continue; }
        var ok = true;
        for k in sm_sums[s].nrefs { if hm_has(sm_cant_be_promoted, sm_vis[sm_refs[sm_sums[s].refs_at + k].vi].guid) { ok = false; } }
        if !ok { sm_sums[s].not_eligible = true; continue; }
        if sm_sums[s].kind as i64 == SK_FUNCTION {
            for k in sm_sums[s].ncalls { if hm_has(sm_cant_be_promoted, sm_vis[sm_calls[sm_sums[s].calls_at + k].vi].guid) { ok = false; } }
            if !ok { sm_sums[s].not_eligible = true; }
        }
    }
    if flag_given("module-summary-dot-file") && flag_str("module-summary-dot-file").len > 0 {
        var dot: u8[>..] = [];
        sm_export_to_dot(dot);
        if !write_file(flag_str("module-summary-dot-file"), dot) {
            write_stderr(str("LLVM ERROR: Failed to open dot file ", flag_str("module-summary-dot-file"), "\n"));
            exit(1);
        }
    }
}

// ---------------------------------------------------------------------------------------------
// ModuleSummaryIndex::exportToDot (one module, ID 0, path "": the per-module index has no module paths yet)

let SM_DOT_LINKAGE: const u8[:][] = ["extern", "av_ext", "linkonce", "linkonce_odr", "weak", "weak_odr", "appending",
    "internal", "private", "extern_weak", "common"];
let SM_DOT_EDGE: const u8[:][] = [" [style=dotted]; // alias", " [style=dashed]; // ref",
    " [style=dashed,color=forestgreen]; // const-ref", " [style=dashed,color=violetred]; // writeOnly-ref",
    " // call (hotness : Unknown)", " [color=blue]; // call (hotness : Cold)", " // call (hotness : None)",
    " [color=brown]; // call (hotness : Hot)", " [style=bold,color=red]; // call (hotness : Critical)"];

// getNodeVisualName(VI)
fn sm_dot_name(vi: i32, out: u8[>..]&) {
    let x = sm_vis[vi];
    if x.gv >= 0 && vals[x.gv].name >= 0 && strs[vals[x.gv].name].len > 0 { out.append(sbytes(vals[x.gv].name)); }
    else { out.push('@'); format_u64_dec(out, x.guid); }
}
// NodeId(ModId, Id): M<mod>_<guid>, or the bare GUID for an external node
fn sm_dot_node(m: i64, g: u64, out: u8[>..]&) {
    if m >= 0 { out.append("M"); format_u64_dec(out, m as u64); out.push('_'); }
    format_u64_dec(out, g);
}
fn sm_dot_comment(c: u8[>..]&, t: const u8[:]) {
    if c.len == 0 { c.append(" // "); } else { c.append(", "); }
    c.append(t);
}
fn sm_dot_edge(out: u8[>..]&, pfx: const u8[:], sm: i64, sg: u64, dm: i64, dg: u64, kind: i64) {
    out.append(pfx);
    sm_dot_node(sm, sg, out);
    out.append(" -> ");
    sm_dot_node(dm, dg, out);
    out.append(SM_DOT_EDGE[kind + 4]);
    out.push('\n');
}

fn sm_export_to_dot(out: u8[>..]&) {
    // the defined summaries in GUID order (std::map)
    var order: i32[>..<] = [];
    for k in sm_vis.len { if sm_vis[k].sum >= 0 { order.push(k as i32); } }
    sm_sort_by_guid(order);
    var cross_src: u64[>..<] = [];
    var cross_dst: i32[>..<] = [];
    var cross_kind: i64[>..<] = [];
    out.append("digraph Summary {\n");
    if order.len > 0 {
        out.append("  // Module: \n  subgraph cluster_0 {\n    style = filled;\n    color = lightgrey;\n    label = \"\";\n");
        out.append("    node [style=filled,fillcolor=lightblue];\n");
        for e in order {
            let x = sm_sums[sm_vis[e].sum];
            let k = x.kind as i64;
            var attrs: u8[>..] = [];
            var comments: u8[>..] = [];
            if k == SK_FUNCTION { attrs.append("shape=\"record\","); sm_dot_comment(comments, "function"); }
            else if k == SK_ALIAS { attrs.append("style=\"dotted,filled\","); sm_dot_comment(comments, "alias"); attrs.append("shape=\"box\","); }
            else {
                attrs.append("shape=\"Mrecord\","); sm_dot_comment(comments, "variable");
                if x.live && x.ro { sm_dot_comment(comments, "immutable"); }
                if x.live && x.wo { sm_dot_comment(comments, "writeOnly"); }
                if x.live && x.constant { sm_dot_comment(comments, "constant"); }
            }
            if x.vis != 0 { sm_dot_comment(comments, "visibility"); }
            if x.dso_local { sm_dot_comment(comments, "dsoLocal"); }
            if x.can_auto_hide { sm_dot_comment(comments, "canAutoHide"); }
            sm_dot_comment(comments, "definition");
            // getNodeLabel
            attrs.append("label=\"");
            sm_dot_name(e, attrs);
            if k != SK_ALIAS {
                attrs.push('|');
                attrs.append(SM_DOT_LINKAGE[x.linkage as i64]);
                if k == SK_FUNCTION {
                    attrs.append(" (inst: "); format_u64_dec(attrs, x.insts as u64); attrs.append(", ffl: ");
                    for j in 10 { attrs.push(if (x.fflags & ((1 as u32) << (j as u32))) != 0 { '1' } else { '0' }); }
                    attrs.push(')');
                }
                attrs.push('}');
            }
            attrs.append("\",");
            if !x.live { attrs.append("fillcolor=\"red\","); sm_dot_comment(comments, "dead"); }
            else if x.not_eligible { attrs.append("fillcolor=\"yellow\","); sm_dot_comment(comments, "not eligible to import"); }
            attrs.resize(attrs.len - 1);
            out.append("    ");
            sm_dot_node(0, sm_vis[e].guid, out);
            out.append(" [");
            out.append(attrs);
            out.append("];");
            out.append(comments);
            out.push('\n');
        }
        out.append("    // Edges:\n");
        for e in order {
            let x = sm_sums[sm_vis[e].sum];
            let src = sm_vis[e].guid;
            var draws: i32[>..<] = [];
            var kinds: i64[>..<] = [];
            for j in x.nrefs {
                let r = sm_refs[x.refs_at + j];
                draws.push(r.vi);
                kinds.push(if r.wo { -1 } else if r.ro { -2 } else { -3 });
            }
            if x.kind as i64 == SK_ALIAS { draws.push(x.aliasee); kinds.push(-4); }
            else if x.kind as i64 == SK_FUNCTION {
                for j in x.ncalls { let c = sm_calls[x.calls_at + j]; draws.push(c.vi); kinds.push(c.hot as i64); }
            }
            for q in draws.len {
                let d = draws[q];
                if sm_vis[d].sum < 0 { cross_src.push(src); cross_dst.push(d); cross_kind.push(kinds[q]); continue; }
                sm_dot_edge(out, "    ", 0, src, 0, sm_vis[d].guid, kinds[q]);
            }
        }
        out.append("  }\n");
    }
    out.append("  // Cross-module edges:\n");
    var external: bool[>..<] = [];
    external.resize(sm_vis.len, false);
    for q in cross_dst.len {
        let d = cross_dst[q];
        if !external[d] {
            out.append("  "); format_u64_dec(out, sm_vis[d].guid); out.append(" [label=\"");
            sm_dot_name(d, out);
            out.append("\"]; // defined externally\n");
            external[d] = true;
        }
        sm_dot_edge(out, "  ", 0, cross_src[q], -1, sm_vis[d].guid, cross_kind[q]);
    }
    out.push('}');
}

// ---------------------------------------------------------------------------------------------
// Printing (AssemblyWriter::printModuleSummaryIndex)

let SM_LINKAGE_NAMES: const u8[:][] = ["external", "available_externally", "linkonce", "linkonce_odr", "weak", "weak_odr",
    "appending", "internal", "private", "extern_weak", "common"];
let SM_VIS_NAMES: const u8[:][] = ["default", "hidden", "protected"];
let SM_HOT_NAMES: const u8[:][] = ["unknown", "cold", "none", "hot", "critical"];

var sm_slot: i32[>..<];            // ValueInfo -> slot
fn sm_bit(b: bool) -> const u8[:] { if b { "1" } else { "0" } }

// printTypeIdInfo (a per-module index has no TypeIdMap: type tests print as GUIDs, vFuncIds as guid: ...)
fn sm_print_vfunc(t: SmTid, out: u8[>..]&) {
    out.append("vFuncId: (guid: "); format_u64_dec(out, t.guid);
    out.append(", offset: "); format_u64_dec(out, t.offset); out.push(')');
}
fn sm_print_type_id_info(at: i32, n: i32, out: u8[>..]&) {
    let tags: const u8[:][] = ["typeTests", "typeTestAssumeVCalls", "typeCheckedLoadVCalls", "typeTestAssumeConstVCalls",
        "typeCheckedLoadConstVCalls"];
    out.append(", typeIdInfo: (");
    var first_list = true;
    for lst in 5 {
        var any = false;
        for j in n { if sm_tid[at + j].list as i64 == lst { any = true; } }
        if !any { continue; }
        if !first_list { out.append(", "); }
        first_list = false;
        out.append(tags[lst]);
        out.append(": (");
        var first = true;
        for j in n {
            let t = sm_tid[at + j];
            if t.list as i64 != lst { continue; }
            if !first { out.append(", "); }
            first = false;
            if lst == 0 { format_u64_dec(out, t.guid); }
            else if lst <= 2 { sm_print_vfunc(t, out); }
            else {
                out.push('(');
                sm_print_vfunc(t, out);
                if t.nargs > 0 {
                    out.append(", args: (");
                    for q in t.nargs { if q > 0 { out.append(", "); } format_u64_dec(out, sm_tid_args[t.args_at + q]); }
                    out.push(')');
                }
                out.push(')');
            }
        }
        out.push(')');
    }
    out.push(')');
}

fn sm_print_summary(s: i32, out: u8[>..]&) {
    let x = sm_sums[s];
    let k = x.kind as i64;
    out.append(if k == SK_ALIAS { "alias" } else if k == SK_FUNCTION { "function" } else { "variable" });
    out.append(": (module: ^0, flags: (linkage: ");
    out.append(SM_LINKAGE_NAMES[x.linkage as i64]);
    out.append(", visibility: "); out.append(SM_VIS_NAMES[x.vis as i64]);
    out.append(", notEligibleToImport: "); out.append(sm_bit(x.not_eligible));
    out.append(", live: "); out.append(sm_bit(x.live));
    out.append(", dsoLocal: "); out.append(sm_bit(x.dso_local));
    out.append(", canAutoHide: "); out.append(sm_bit(x.can_auto_hide));
    out.append(", importType: definition, noRenameOnPromotion: 0)");
    if k == SK_ALIAS {
        out.append(", aliasee: ^");
        format_u64_dec(out, sm_slot[x.aliasee] as u64);
    } else if k == SK_FUNCTION {
        out.append(", insts: ");
        format_u64_dec(out, x.insts as u64);
        if x.fflags != 0 {
            let names: const u8[:][] = ["readNone", "readOnly", "noRecurse", "returnDoesNotAlias", "noInline", "alwaysInline",
                "noUnwind", "mayThrow", "hasUnknownCall", "mustBeUnreachable"];
            out.append(", funcFlags: (");
            for n, j in names {
                if j > 0 { out.append(", "); }
                out.append(n);
                out.append(": ");
                out.append(sm_bit((x.fflags & ((1 as u32) << (j as u32))) != 0));
            }
            out.push(')');
        }
        if x.ncalls > 0 {
            out.append(", calls: (");
            for j in x.ncalls {
                if j > 0 { out.append(", "); }
                let c = sm_calls[x.calls_at + j];
                out.append("(callee: ^");
                format_u64_dec(out, sm_slot[c.vi] as u64);
                if c.hot as i64 != HT_UNKNOWN { out.append(", hotness: "); out.append(SM_HOT_NAMES[c.hot as i64]); }
                if c.tail { out.append(", tail: 1"); }
                out.push(')');
            }
            out.push(')');
        }
        if x.ntid > 0 { sm_print_type_id_info(x.tid_at, x.ntid, out); }
    } else {
        out.append(", varFlags: (readonly: "); out.append(sm_bit(x.ro));
        out.append(", writeonly: "); out.append(sm_bit(x.wo));
        out.append(", constant: "); out.append(sm_bit(x.constant));
        if x.nvtf > 0 { out.append(", vcall_visibility: "); format_u64_dec(out, x.vcall_vis as u64); }
        out.push(')');
        if x.nvtf > 0 {
            out.append(", vTableFuncs: (");
            for j in x.nvtf {
                if j > 0 { out.append(", "); }
                let t = sm_vtf[x.vtf_at + j];
                out.append("(virtFunc: ^"); format_u64_dec(out, sm_slot[t.vi] as u64);
                out.append(", offset: "); format_u64_dec(out, t.offset); out.push(')');
            }
            out.push(')');
        }
    }
    if x.nrefs > 0 {
        out.append(", refs: (");
        for j in x.nrefs {
            if j > 0 { out.append(", "); }
            let r = sm_refs[x.refs_at + j];
            if r.ro { out.append("readonly "); } else if r.wo { out.append("writeonly "); }
            out.push('^');
            format_u64_dec(out, sm_slot[r.vi] as u64);
        }
        out.push(')');
    }
    out.push(')');
}

fn sm_print(out: u8[>..]&) {
    // SlotTracker::processIndex: the module paths (one, "" = "[Regular LTO]"), then the GUIDs in order
    var order: i32[>..<] = [];
    for k in sm_vis.len { order.push(k as i32); }
    sm_sort_by_guid(order);
    sm_slot.clear();
    sm_slot.resize(sm_vis.len, -1);
    var next: i32 = 1;
    for e in order { sm_slot[e] = next; next++; }
    out.append("\n^0 = module: (path: \"[Regular LTO]\", hash: (0, 0, 0, 0, 0))\n");
    for e in order {
        let x = sm_vis[e];
        out.push('^');
        format_u64_dec(out, sm_slot[e] as u64);
        out.append(" = gv: (");
        let named = x.gv >= 0 && vals[x.gv].name >= 0 && strs[vals[x.gv].name].len > 0;
        if named { out.append("name: \""); out.append(sbytes(vals[x.gv].name)); out.push('"'); }
        else { out.append("guid: "); format_u64_dec(out, x.guid); }
        if x.sum >= 0 {
            out.append(", summaries: (");
            sm_print_summary(x.sum, out);
            out.push(')');
        }
        out.push(')');
        if named { out.append(" ; guid = "); format_u64_dec(out, x.guid); }
        out.push('\n');
    }
    // the TypeIdCompatibleVtableMap entries (std::map: by name), slots after the GUIDs
    var norder: i32[>..<] = [];
    for q in sm_tcv_names.len { norder.push(q as i32); }
    var a: i64 = 1;
    while a < norder.len {
        let xq = norder[a];
        var b = a;
        while b > 0 && sm_str_lt(sm_tcv_names[xq], sm_tcv_names[norder[b - 1]]) { norder[b] = norder[b - 1]; b--; }
        norder[b] = xq;
        a++;
    }
    for ni in norder {
        out.push('^'); format_u64_dec(out, next as u64);
        next++;
        out.append(" = typeidCompatibleVTable: (name: \""); out.append(sbytes(sm_tcv_names[ni])); out.append("\", summary: (");
        var first = true;
        for q in sm_tcv_name_of.len {
            if sm_tcv_name_of[q] != ni { continue; }
            if !first { out.append(", "); }
            first = false;
            out.append("(offset: "); format_u64_dec(out, sm_tcv_off[q]);
            out.append(", ^"); format_u64_dec(out, sm_slot[sm_tcv_vi[q]] as u64); out.push(')');
        }
        out.append(")) ; guid = "); format_u64_dec(out, md5_hash_u64(sbytes(sm_tcv_names[ni]))); out.push('\n');
    }
    // ModuleSummaryIndex::getFlags
    var fl: u64 = 0;
    if sm_split_lto_unit { fl |= 0x8; }
    if sm_unified_lto { fl |= 0x200; }
    if fl != 0 {
        out.push('^'); format_u64_dec(out, next as u64); out.append(" = flags: "); format_u64_dec(out, fl); out.push('\n');
        next++;
    }
    out.push('^'); format_u64_dec(out, next as u64); out.append(" = blockcount: "); format_u64_dec(out, sm_block_count); out.push('\n');
}

fn sm_str_lt(a: i32, b: i32) -> bool {
    let x = sbytes(a);
    let y = sbytes(b);
    let n = if x.len < y.len { x.len } else { y.len };
    for k in n { if x[k] != y[k] { return x[k] < y[k]; } }
    return x.len < y.len;
}

// std::map<GUID, ...> order: a bottom-up merge sort by GUID (the GUIDs are distinct)
fn sm_sort_by_guid(xs: i32[>..<]&) {
    let n = xs.len;
    var tmp: i32[>..<] = [];
    tmp.resize(n, 0);
    var w: i64 = 1;
    while w < n {
        var lo: i64 = 0;
        while lo < n {
            let mid = if lo + w < n { lo + w } else { n };
            let hi = if lo + 2 * w < n { lo + 2 * w } else { n };
            var i = lo;
            var j = mid;
            var k = lo;
            while i < mid && j < hi {
                if sm_vis[xs[j]].guid < sm_vis[xs[i]].guid { tmp[k] = xs[j]; j++; } else { tmp[k] = xs[i]; i++; }
                k++;
            }
            while i < mid { tmp[k] = xs[i]; i++; k++; }
            while j < hi { tmp[k] = xs[j]; j++; k++; }
            lo = hi;
        }
        for q in n { xs[q] = tmp[q]; }
        w *= 2;
    }
}

// PrintModulePass with EmitSummaryIndex: the module's summary after the module text
fn module_summary_print(m: i32, out: u8[>..]&) {
    sm_build(m);
    sm_print(out);
}
