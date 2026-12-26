// pgo_gen: IR PGO instrumentation (pgo-instr-gen, PGOInstrumentationGen) and the pieces of FuncPGOInstrumentation
// shared with the profile use side (pgo_use.goose). Ported from
// llvm/lib/Transforms/Instrumentation/PGOInstrumentation.cpp (FuncPGOInstrumentation: computeCFGHash,
// renameComdatFunction, getInstrumentBBs, getInstrBB; FunctionInstrumenter::instrument, populateEHOperandBundle,
// SelectInstVisitor counting / instrumenting, createIRLevelProfileFlagVar, collectComdatMembers, skipPGOUse,
// skipPGOGen, InstrumentAllFunctions, PGOInstrumentationGen::run, PGOInstrumentationGenCreateVar::run),
// llvm/include/llvm/Transforms/Instrumentation/CFGMST.h (buildEdges, sortEdgesByWeight,
// computeMinimumSpanningTree, addEdge, unionGroups, findAndCompressGroup, handleCoroSuspendEdge),
// llvm/lib/Transforms/Instrumentation/ValueProfileCollector.cpp + ValueProfilePlugins.inc (MemIntrinsicPlugin,
// IndirectCallPromotionPlugin), llvm/include/llvm/Analysis/IndirectCallVisitor.h (findIndirectCalls), JamCRC
// (llvm/lib/Support/CRC.cpp) and the name helpers of llvm/lib/ProfileData/InstrProf.cpp (getPGOFuncName,
// getIRPGOFuncName, getStrippedSourceFileName, stripDirPrefix, getPGOFuncNameVarName, createPGOFuncNameVar,
// canRenameComdatFunc, createProfileFileNameVar is instrprof.goose's).
//
// Not ported (fail loudly): -pgo-block-coverage (BlockCoverageInference), vtable value profiling
// (-enable-vtable-value-profiling), ctx-instr-gen.
import std;
import ir;
import irutil;
import calls;
import instinfo;
import flags;
import gen_attrs;
import gen_iids;
import gen_tli;
import datalayout;
import triple;
import gen_triple;
import tli;
import constfold;
import sroa;
import breakcrit;
import bpi;
import bfi;
import loopinfo;
import poison;
import memloc;
import mustexec;
import ipoutil;
import ipo_globals;
import autoupgrade;
import instrprof;
import ltt;
import gcov;
import sccp;
import psi;
import md5;
import ic;

fn pg_fail(what: const u8[:]) { fatal(str("opt: PGO instrumentation: ", what, " is not implemented yet in the Goose opt")); }

let PG_IPVK_INDIRECT_CALL = 0;
let PG_IPVK_MEMOP = 1;
let PG_IPVK_VTABLE = 2;

// ---------------------------------------------------------------------------------------------
// Options

fn pg_instrument_entry() -> bool { flag_bool("pgo-instrument-entry", false) }
fn pg_instrument_loop_entries() -> bool { flag_bool("pgo-instrument-loop-entries", false) }
fn pg_function_entry_coverage() -> bool { flag_bool("pgo-function-entry-coverage", false) }
fn pg_block_coverage() -> bool { flag_bool("pgo-block-coverage", false) }
fn pg_temporal() -> bool { flag_bool("pgo-temporal-instrumentation", false) }
fn pg_instr_select() -> bool { flag_bool("pgo-instr-select", true) }
fn pg_instr_memop() -> bool { flag_bool("pgo-instr-memop", true) }
fn pg_disable_vp() -> bool { flag_bool("disable-vp", false) }
fn pg_do_comdat_renaming() -> bool { flag_bool("do-comdat-renaming", false) }
fn pg_memop_memcmp_bcmp() -> bool { flag_bool("pgo-memop-optimize-memcmp-bcmp", true) }
fn pg_vtable_vp() -> bool { flag_bool("enable-vtable-value-profiling", false) }

// ---------------------------------------------------------------------------------------------
// Names (InstrProf.cpp)

// stripDirPrefix(PathNameStr, NumPrefix)
fn pg_strip_dir_prefix(p: const u8[:], num: u64) -> const u8[:] {
    var count = num;
    var pos: i64 = 0;
    var last: i64 = 0;
    for c in p {
        pos += 1;
        if c == '/' { last = pos; count = count - 1; }
        if count == 0 { break; }
    }
    return p[last..];
}
// getStrippedSourceFileName(GO)
fn pg_stripped_source_file_name(f: i32) -> const u8[:] {
    let sf = modules[globs[glob_of(f)].module].source_filename;
    let name = if sf >= 0 { sbytes(sf) } else { "" };
    var level: u64 = if flag_bool("static-func-full-module-prefix", true) { 0 } else { 0xFFFFFFFF };
    let d = flag_int("static-func-strip-dirname-prefix", 0) as u64;
    if level < d { level = d; }
    if level != 0 { return pg_strip_dir_prefix(name, level); }
    return name;
}
// getIRPGOFuncName(F, InLTO = false): GlobalValue::getGlobalIdentifier(Name, Linkage, stripped file name)
fn pg_irpgo_func_name(f: i32, out: u8[>..]&) {
    out.clear();
    var nm = val_name(f);
    if nm.len > 0 && nm[0] == 1 { nm = nm[1..]; }
    if gv_has_local_linkage(f) {
        let fname = pg_stripped_source_file_name(f);
        if fname.len == 0 { out.append("<unknown>"); } else { out.append(fname); }
        out.push(';');
    }
    out.append(nm);
}
// getPGOFuncName(F, InLTO = false): the deprecated "<file>:<name>" form
fn pg_legacy_func_name(f: i32, out: u8[>..]&) {
    out.clear();
    var nm = val_name(f);
    if nm.len > 0 && nm[0] == 1 { nm = nm[1..]; }
    if gv_has_local_linkage(f) {
        let fname = pg_stripped_source_file_name(f);
        if fname.len == 0 { out.append("<unknown>:"); } else { out.append(fname); out.push(':'); }
    }
    out.append(nm);
}
// getPGOFuncNameVarName(FuncName, Linkage)
fn pg_func_name_var_name(fname: const u8[:], linkage: i64, out: u8[>..]&) {
    out.clear();
    out.append("__profn_");
    let start = out.len;
    out.append(fname);
    if linkage != LK_INTERNAL && linkage != LK_PRIVATE { return; }
    for k in start..out.len {
        let c = out[k];
        if c == '-' || c == ':' || c == ';' || c == '<' || c == '>' || c == '/' || c == '"' || c == '\'' { out[k] = '_'; }
    }
}
// createPGOFuncNameVar(F, PGOFuncName)
fn pg_create_func_name_var(f: i32, fname: const u8[:]) -> i32 {
    var linkage = gv_linkage(f);
    if linkage == LK_EXTERN_WEAK { linkage = LK_LINKONCE_ANY; }
    else if linkage == LK_AVAILABLE_EXTERNALLY { linkage = LK_LINKONCE_ODR; }
    else if linkage == LK_INTERNAL || linkage == LK_EXTERNAL { linkage = LK_PRIVATE; }
    let init = ipl_c_string(fname, false);
    var vn: u8[>..] = [];
    pg_func_name_var_name(fname, linkage, vn);
    let gv = ipl_new_gvar(vals[init].ty, true, linkage, init, vn[..]);
    // setPGOFuncVisibility
    if linkage != LK_INTERNAL && linkage != LK_PRIVATE { ig_set_visibility(gv, 1); }
    return gv;
}

// ---------------------------------------------------------------------------------------------
// JamCRC (llvm/lib/Support/CRC.cpp): the CRC-32 table walk without the init / final inversion

var pg_crc_table: u32[>..];
fn pg_crc_init() {
    if pg_crc_table.len == 256 { return; }
    for i in 256 {
        var c = i as u32;
        for j in 8 { c = if (c & 1) != 0 { 0xEDB88320 ^ (c >> 1) } else { c >> 1 }; }
        pg_crc_table.push(c);
    }
}
fn pg_jamcrc(crc0: u32, data: const u8[:]) -> u32 {
    pg_crc_init();
    var c = crc0;
    for b in data { c = pg_crc_table[((c ^ (b as u32)) & 0xFF) as i64] ^ (c >> 8); }
    return c;
}
fn pg_jamcrc_u64(crc0: u32, v: u64) -> u32 {
    var d: u8[8] = [0, 0, 0, 0, 0, 0, 0, 0];
    for k in 8 { d[k] = ((v >> ((k as u64) * 8)) & 0xFF) as u8; }
    return pg_jamcrc(crc0, d[..]);
}

// ---------------------------------------------------------------------------------------------
// CFGMST<Edge, BBInfo> (AllEdges as parallel arrays; block -1 = the fake entry / exit node)

var pg_e_src: i32[>..<];
var pg_e_dst: i32[>..<];
var pg_e_w: u64[>..<];
var pg_e_inmst: bool[>..<];
var pg_e_removed: bool[>..<];
var pg_e_crit: bool[>..<];
var pg_e_cnt: u64[>..<];       // PGOUseEdge::Count
var pg_e_hascnt: bool[>..<];
// BBInfos: block + 1 -> info index (= its Index); Group / Rank of the union-find
var pg_bi = hm_new();
var pg_bi_bb: i32[>..<];
var pg_bi_grp: i32[>..<];
var pg_bi_rank: u32[>..<];
var pg_exit_found: bool = false;
var pg_instr_entry: bool = false;      // InstrumentFuncEntry
var pg_instr_loop_entries: bool = false;

fn pg_mst_clear() {
    pg_e_src.clear(); pg_e_dst.clear(); pg_e_w.clear(); pg_e_inmst.clear(); pg_e_removed.clear(); pg_e_crit.clear();
    pg_e_cnt.clear(); pg_e_hascnt.clear();
    hm_clear(pg_bi); pg_bi_bb.clear(); pg_bi_grp.clear(); pg_bi_rank.clear();
    pg_exit_found = false;
}
fn pg_bi_key(bb: i32) -> u64 { ((bb as i64) + 1) as u64 }
fn pg_bi_touch(bb: i32) {
    if hm_has(pg_bi, pg_bi_key(bb)) { return; }
    let k = pg_bi_grp.len as i32;
    hm_put(pg_bi, pg_bi_key(bb), k as i64);
    pg_bi_bb.push(bb);
    pg_bi_grp.push(k);
    pg_bi_rank.push(0);
}
// findBBInfo: the info index, -1 if none
fn pg_find_bb_info(bb: i32) -> i64 { hm_get(pg_bi, pg_bi_key(bb), -1) }
// addEdge(Src, Dest, W): the edge index
fn pg_add_edge(src: i32, dst: i32, w: u64) -> i64 {
    pg_bi_touch(src);
    pg_bi_touch(dst);
    let e = pg_e_src.len;
    pg_e_src.push(src); pg_e_dst.push(dst); pg_e_w.push(w); pg_e_inmst.push(false); pg_e_removed.push(false);
    pg_e_crit.push(false); pg_e_cnt.push(0); pg_e_hascnt.push(false);
    return e;
}
// findAndCompressGroup (iteratively: every node on the path ends up pointing at the root)
fn pg_find(g0: i32) -> i32 {
    var r = g0;
    while pg_bi_grp[r] != r { r = pg_bi_grp[r]; }
    var g = g0;
    while pg_bi_grp[g] != g { let nx = pg_bi_grp[g]; pg_bi_grp[g] = r; g = nx; }
    return r;
}
// unionGroups(BB1, BB2)
fn pg_union(b1: i32, b2: i32) -> bool {
    let g1 = pg_find(pg_find_bb_info(b1) as i32);
    let g2 = pg_find(pg_find_bb_info(b2) as i32);
    if g1 == g2 { return false; }
    if pg_bi_rank[g1] < pg_bi_rank[g2] { pg_bi_grp[g1] = g2; }
    else {
        pg_bi_grp[g2] = g1;
        if pg_bi_rank[g1] == pg_bi_rank[g2] { pg_bi_rank[g1] += 1; }
    }
    return true;
}
fn pg_is_landing_pad(bb: i32) -> bool { let i = first_non_phi(bb); i >= 0 && iop(i) == OP_LANDINGPAD }

// buildEdges
fn pg_build_edges(fv: i32) {
    let entry = func_entry(fv);
    var entry_w = bfi_freq(entry);
    if pg_instr_entry { entry_w = 0; }
    var entry_out: i64 = -1;
    var exit_out: i64 = -1;
    var exit_in: i64 = -1;
    var max_entry_out: u64 = 0;
    var max_exit_out: u64 = 0;
    var max_exit_in: u64 = 0;
    let entry_in = pg_add_edge(-1, entry, entry_w);
    if block_nsucc(entry) == 0 { pg_add_edge(entry, -1, entry_w); return; }
    var bb = entry;
    while bb >= 0 {
        let ti = block_terminator(bb);
        let bbw = bfi_freq(bb);
        let ns = term_nsucc(ti);
        if ns > 0 {
            for i in ns {
                let tb = term_succ(ti, i);
                let crit = is_critical_edge(ti, i, false);
                var scale = bbw;
                if crit {
                    if scale < 0xFFFFFFFFFFFFFFFF / 1000 { scale = scale * 1000; } else { scale = 0xFFFFFFFFFFFFFFFF; }
                }
                var w = bp_scale(bpi_edge_prob_to(bb, tb), scale);
                if pg_instr_loop_entries && li_is_loop_header(tb) {
                    if !loop_contains(li_loop_for(tb), bb) { w = 0; }
                }
                if w == 0 { w = 1; }
                let e = pg_add_edge(bb, tb, w);
                pg_e_crit[e] = crit;
                // handleCoroSuspendEdge
                if gcv_presplit_coro_suspend_exit_edge(bb, tb) { pg_e_removed[e] = true; }
                if bb == entry && w > max_entry_out { max_entry_out = w; entry_out = e; }
                let tt = block_terminator(tb);
                if tt >= 0 && term_nsucc(tt) == 0 && w > max_exit_in { max_exit_in = w; exit_in = e; }
            }
        } else {
            pg_exit_found = true;
            let e = pg_add_edge(bb, -1, bbw);
            if bbw > max_exit_out { max_exit_out = bbw; exit_out = e; }
        }
        bb = block_next(bb);
    }
    let ein = entry_w;
    if ein >= max_exit_out && ein * 2 < max_exit_out * 3 {
        pg_e_w[entry_in] = max_exit_out;
        pg_e_w[exit_out] = ein + 1;
    }
    if max_entry_out >= max_exit_in && max_entry_out * 2 < max_exit_in * 3 {
        pg_e_w[entry_out] = max_exit_in;
        pg_e_w[exit_in] = max_entry_out + 1;
    }
}

// reorder the edge arrays by perm (new position k holds old edge perm[k])
fn pg_permute_edges(perm: const i32[:]) {
    var s: i32[>..<] = []; var d: i32[>..<] = []; var w: u64[>..<] = [];
    var im: bool[>..<] = []; var rm: bool[>..<] = []; var cr: bool[>..<] = [];
    for p in perm { s.push(pg_e_src[p]); d.push(pg_e_dst[p]); w.push(pg_e_w[p]); im.push(pg_e_inmst[p]); rm.push(pg_e_removed[p]); cr.push(pg_e_crit[p]); }
    for k in perm.len { pg_e_src[k] = s[k]; pg_e_dst[k] = d[k]; pg_e_w[k] = w[k]; pg_e_inmst[k] = im[k]; pg_e_removed[k] = rm[k]; pg_e_crit[k] = cr[k]; }
}
// sortEdgesByWeight: llvm::stable_sort by Weight, descending (a bottom-up merge sort of a permutation)
fn pg_sort_edges_by_weight() {
    let n = pg_e_src.len;
    var a: i32[>..<] = [];
    var t: i32[>..<] = [];
    for k in n { a.push(k as i32); t.push(k as i32); }
    var width: i64 = 1;
    while width < n {
        var lo: i64 = 0;
        while lo < n {
            let mid = if lo + width < n { lo + width } else { n };
            let hi = if lo + 2 * width < n { lo + 2 * width } else { n };
            var i = lo;
            var j = mid;
            var k = lo;
            while i < mid || j < hi {
                if j >= hi || (i < mid && !(pg_e_w[a[j]] > pg_e_w[a[i]])) { t[k] = a[i]; i++; }
                else { t[k] = a[j]; j++; }
                k++;
            }
            lo = hi;
        }
        for k in n { a[k] = t[k]; }
        width = width * 2;
    }
    pg_permute_edges(a[..]);
}

// computeMinimumSpanningTree
fn pg_compute_mst() {
    for e in pg_e_src.len {
        if pg_e_removed[e] { continue; }
        if pg_e_crit[e] {
            let d = pg_e_dst[e];
            if d >= 0 && pg_is_landing_pad(d) {
                if pg_union(pg_e_src[e], d) { pg_e_inmst[e] = true; }
            }
        }
    }
    for e in pg_e_src.len {
        if pg_e_removed[e] { continue; }
        if !pg_exit_found && pg_e_src[e] < 0 { continue; }
        if pg_union(pg_e_src[e], pg_e_dst[e]) { pg_e_inmst[e] = true; }
    }
}

// CFGMST(F, InstrumentFuncEntry, InstrumentLoopEntries, BPI, BFI, LI)
fn pg_build_mst(fv: i32, instr_entry: bool, loop_entries: bool) {
    pg_mst_clear();
    pg_instr_entry = instr_entry;
    pg_instr_loop_entries = loop_entries;
    pg_build_edges(fv);
    pg_sort_edges_by_weight();
    pg_compute_mst();
    let n = pg_e_src.len;
    if n > 1 && instr_entry {
        // std::iter_swap(AllEdges.begin(), AllEdges.begin() + size - 1)
        var perm: i32[>..<] = [];
        for k in n { perm.push(k as i32); }
        perm[0] = (n - 1) as i32;
        perm[n - 1] = 0;
        pg_permute_edges(perm[..]);
    }
}

// ---------------------------------------------------------------------------------------------
// ValueProfileCollector: the candidates of one kind, in visit order (CandidateInfo{V, InsertPt, AnnotatedInst})

var pg_vs_kind: i32[>..<];
var pg_vs_v: i32[>..<];
var pg_vs_ip: i32[>..<];
var pg_vs_ann: i32[>..<];

fn pg_vs_count(kind: i64) -> i64 { var n: i64 = 0; for k in pg_vs_kind { if k as i64 == kind { n++; } } return n; }
fn pg_vs_add(kind: i64, v: i32, ip: i32, ann: i32) { pg_vs_kind.push(kind as i32); pg_vs_v.push(v); pg_vs_ip.push(ip); pg_vs_ann.push(ann); }

// CallBase::isIndirectCall
fn pg_is_indirect_call(c: i32) -> bool {
    let v = cb_callee(c);
    if is_func(v) || is_constant(v) { return false; }
    return vals[v].kind != VK_INLINEASM;
}
fn pg_is_mem_intrinsic(id: i64) -> bool {
    id == IID_memcpy || id == IID_memcpy_inline || id == IID_memmove || id == IID_memset || id == IID_memset_inline
}
// ValueProfileCollector::get(Kind)
fn pg_vp_collect(fv: i32, kind: i64) {
    var bb = func_first_block(fv);
    while bb >= 0 {
        var i = block_first(bb);
        while i >= 0 {
            if kind == PG_IPVK_MEMOP && iop(i) == OP_CALL {
                let id = call_iid(i) as i64;
                if pg_is_mem_intrinsic(id) {
                    // MemIntrinsicPlugin::visitMemIntrinsic
                    let len = cb_arg(i, 2);
                    if vals[len].kind != VK_CINT { pg_vs_add(kind, len, i, i); }
                } else {
                    // MemIntrinsicPlugin::visitCallInst (every other call, intrinsics included)
                    if pg_memop_memcmp_bcmp() && called_function(i) >= 0 {
                        let lf = ml_call_libfunc(i);
                        if lf == LF_memcmp || lf == LF_bcmp {
                            let len = cb_arg(i, 2);
                            if vals[len].kind != VK_CINT { pg_vs_add(kind, len, i, i); }
                        }
                    }
                }
            } else if kind == PG_IPVK_INDIRECT_CALL && is_callbase(i) {
                // IndirectCallPromotionPlugin: findIndirectCalls
                if pg_is_indirect_call(i) { pg_vs_add(kind, cb_callee(i), i, i); }
            }
            i = inst_next(i);
        }
        bb = block_next(bb);
    }
}

// ---------------------------------------------------------------------------------------------
// FuncPGOInstrumentation

var pg_fn: i32 = -1;
var pg_is_cs: bool = false;
var pg_nselects: i64 = 0;
var pg_func_name: u8[>..];
var pg_dep_func_name: u8[>..];
var pg_func_name_var: i32 = -1;
var pg_hash: u64 = 0;
// collectComdatMembers: the comdat ids of the module's functions / variables / aliases (DoComdatRenaming only)
var pg_cm_comdat: i32[>..<];
var pg_cm_member: i32[>..<];

// SelectInstVisitor::visitSelectInst's filter
fn pg_select_counted(i: i32) -> bool {
    if iop(i) != OP_SELECT { return false; }
    return !ty_is_vector(vals[op(i, 0)].ty);
}
fn pg_selects_enabled(has_sbc: bool) -> bool { pg_instr_select() && !pg_function_entry_coverage() && !has_sbc }
// countSelects
fn pg_count_selects(fv: i32, has_sbc: bool) -> i64 {
    if !pg_selects_enabled(has_sbc) { return 0; }
    var n: i64 = 0;
    var bb = func_first_block(fv);
    while bb >= 0 {
        var i = block_first(bb);
        while i >= 0 { if pg_select_counted(i) { n++; } i = inst_next(i); }
        bb = block_next(bb);
    }
    return n;
}

// computeCFGHash
fn pg_compute_cfg_hash(fv: i32) {
    var idx: u8[>..<] = [];
    var bb = func_first_block(fv);
    while bb >= 0 {
        let t = block_terminator(bb);
        if t >= 0 {
            for k in term_nsucc(t) {
                let bi = pg_find_bb_info(term_succ(t, k));
                if bi < 0 { continue; }
                let x = bi as u64;
                for j in 4 { idx.push(((x >> ((j as u64) * 8)) & 0xFF) as u8); }
            }
        }
        bb = block_next(bb);
    }
    let jc = pg_jamcrc(0xFFFFFFFF, idx[..]);
    var jch: u32 = 0xFFFFFFFF;
    jch = pg_jamcrc_u64(jch, pg_nselects as u64);
    jch = pg_jamcrc_u64(jch, pg_vs_count(PG_IPVK_INDIRECT_CALL) as u64);
    jch = pg_jamcrc_u64(jch, pg_vs_count(PG_IPVK_MEMOP) as u64);
    jch = pg_jamcrc_u64(jch, pg_e_src.len as u64);
    pg_hash = ((jch as u64) << 28) + (jc as u64);
    pg_hash = pg_hash & 0x0FFFFFFFFFFFFFFF;       // NamedInstrProfRecord::FUNC_HASH_MASK
    if pg_is_cs { pg_hash = pg_hash | ((1 as u64) << 60); }   // setCSFlagInHash
}

// canRenameComdatFunc(F, CheckAddressTaken = true)
fn pg_can_rename_comdat_func(f: i32) -> bool {
    if val_name(f).len == 0 { return false; }
    if !ipl_needs_comdat_for_counter(f) { return false; }
    if sc_has_address_taken(f) { return false; }
    return gv_is_discardable_if_unused(f);
}
// canRenameComdat
fn pg_can_rename_comdat(f: i32) -> bool {
    if !pg_do_comdat_renaming() || !pg_can_rename_comdat_func(f) { return false; }
    let c = globs[glob_of(f)].comdat;
    for k in pg_cm_comdat.len { if pg_cm_comdat[k] == c && pg_cm_member[k] != f { return false; } }
    return true;
}
// renameComdatFunction
fn pg_rename_comdat_function(f: i32) {
    if !pg_can_rename_comdat(f) { return; }
    var orig: u8[>..] = [];
    orig.append(val_name(f));
    var nn: u8[>..] = [];
    nn.append(orig);
    nn.push('.');
    format_u64_dec(nn, pg_hash);
    set_name(f, nn[..]);
    // GlobalAlias::create(WeakAnyLinkage, OrigName, &F)
    let fg = glob_of(f);
    let ga = new_glob(VK_ALIAS, ty_ptr(globs[fg].addrspace as i64), -1, 1);
    let ag = glob_of(ga);
    globs[ag].module = globs[fg].module;
    globs[ag].vty = globs[fg].vty;
    globs[ag].addrspace = globs[fg].addrspace;
    ig_set_linkage(ga, LK_WEAK_ANY);
    set_op(ga, 0, f);
    module_append_global(ga);
    set_name(ga, orig[..]);
    pg_func_name.push('.');
    format_u64_dec(pg_func_name, pg_hash);
    let m = globs[fg].module;
    if globs[fg].comdat < 0 {
        globs[fg].comdat = wpd_get_or_insert_comdat(m, nn[..]);
        ig_set_linkage(f, LK_LINKONCE_ODR);
        return;
    }
    let oc = globs[fg].comdat;
    var cn: u8[>..] = [];
    cn.append(sbytes(comdats[oc].name));
    cn.push('.');
    format_u64_dec(cn, pg_hash);
    let nc = wpd_get_or_insert_comdat(m, cn[..]);
    comdats[nc].kind = comdats[oc].kind;
    for k in pg_cm_comdat.len { if pg_cm_comdat[k] == oc { globs[glob_of(pg_cm_member[k])].comdat = nc; } }
}

// FuncPGOInstrumentation::FuncPGOInstrumentation
fn pg_func_info(fv: i32, create_var: bool, is_cs: bool, instr_entry: bool, loop_entries: bool, has_sbc: bool) {
    pg_fn = fv;
    pg_is_cs = is_cs;
    pg_func_name_var = -1;
    pg_vs_kind.clear(); pg_vs_v.clear(); pg_vs_ip.clear(); pg_vs_ann.clear();
    pg_build_mst(fv, instr_entry, loop_entries);
    if has_sbc { pg_fail("-pgo-block-coverage (BlockCoverageInference)"); }
    pg_nselects = pg_count_selects(fv, has_sbc);
    pg_vp_collect(fv, PG_IPVK_MEMOP);
    if !is_cs {
        pg_vp_collect(fv, PG_IPVK_INDIRECT_CALL);
        if pg_vtable_vp() { pg_fail("vtable value profiling (-enable-vtable-value-profiling)"); }
    }
    pg_irpgo_func_name(fv, pg_func_name);
    pg_legacy_func_name(fv, pg_dep_func_name);
    pg_compute_cfg_hash(fv);
    if pg_cm_comdat.len > 0 { pg_rename_comdat_function(fv); }
    if create_var { pg_func_name_var = pg_create_func_name_var(fv, pg_func_name[..]); }
}

// BasicBlock::getFirstNonPHIOrDbgOrAlloca (-1 = end)
fn pg_first_non_phi_or_dbg_or_alloca(bb: i32) -> i32 {
    var i = first_non_phi(bb);
    if i < 0 { return -1; }
    if inst_is_eh_pad(i) { i = inst_next(i); }
    if bb == func_entry(block_func(bb)) {
        while i >= 0 && (iop(i) == OP_ALLOCA || inst_iid(i) == IID_pseudoprobe as i32) {
            if iop(i) == OP_ALLOCA && !is_static_alloca(i) { break; }
            i = inst_next(i);
        }
    }
    return i;
}
fn pg_can_instrument(bb: i32) -> i32 { if pg_first_non_phi_or_dbg_or_alloca(bb) < 0 { -1 } else { bb } }

// getInstrBB(E): the block to instrument, or -1
fn pg_get_instr_bb(e: i64) -> i32 {
    if pg_e_inmst[e] || pg_e_removed[e] { return -1; }
    let src = pg_e_src[e];
    let dst = pg_e_dst[e];
    if src < 0 { return dst; }
    if dst < 0 { return src; }
    let ti = block_terminator(src);
    if term_nsucc(ti) <= 1 { return pg_can_instrument(src); }
    if !pg_e_crit[e] { return pg_can_instrument(dst); }
    // GetSuccessorNumber(SrcBB, DestBB)
    var succ: i64 = 0;
    for k in term_nsucc(ti) { if term_succ(ti, k) == dst { succ = k; break; } }
    var ib: i32 = -1;
    if iop(ti) != OP_INDIRECTBR { ib = split_critical_edge(ti, succ, ces_opts(false, false, false), ""); }
    if ib < 0 { return -1; }
    pg_add_edge(src, ib, 0);
    let ne = pg_add_edge(ib, dst, 0);
    pg_e_inmst[ne] = true;
    pg_e_removed[e] = true;
    return pg_can_instrument(ib);
}

// ---------------------------------------------------------------------------------------------
// FunctionInstrumenter::instrument

// ConstantExpr::getPointerBitCastOrAddrSpaceCast(Name, ptr addrspace(0))
fn pg_normalized_name(v: i32) -> i32 {
    let t = ty_ptr(0);
    if vals[v].ty == t { return v; }
    return ce_cast(OP_ADDRSPACECAST, v, t);
}
// a call to the intrinsic id (no overloads) at the IRBuilder position, with an optional "funclet" bundle
fn pg_intrinsic_call(id: i64, argsv: const i32[:], funclet: i32) -> i32 {
    if funclet < 0 { return irb_intrinsic_call(id, [], argsv, []); }
    let f = au_get_declaration(id, []);
    let fty = globs[glob_of(f)].vty;
    var opsv: i32[>..<] = [];
    for a in argsv { opsv.push(a); }
    opsv.push(funclet);
    opsv.push(f);
    let iv = create_inst(OP_CALL, ty_fn_ret(fty), opsv);
    insts[inst_of(iv)].ty2 = fty;
    cb_set_bundles(iv, argsv.len, [intern("funclet"), 1], 0);
    return irb_insert(iv, "", false);
}

// SelectInstVisitor::instrumentSelects (VM_instrument)
fn pg_instrument_selects(fv: i32, idx0: i64, total: i64, name_var: i32, hash: u64, has_sbc: bool) -> i64 {
    var idx = idx0;
    if !pg_selects_enabled(has_sbc) { return idx; }
    var bb = func_first_block(fv);
    while bb >= 0 {
        var si = block_first(bb);
        while si >= 0 {
            let nx = inst_next(si);
            if pg_select_counted(si) {
                // instrumentOneSelectInst
                irb_set_before(si);
                irb_set_prefix("");
                var cond = op(si, 0);
                if !is_guaranteed_not_to_be_poison(cond, -1, 0) {
                    cond = irb_insert(create_inst(OP_FREEZE, vals[cond].ty, [cond]), "", false);
                }
                let step = irb_cast(OP_ZEXT, cond, T_I64, "", false);
                let np = pg_normalized_name(name_var);
                let ch = c_int(T_I64, hash as! i64);
                let ct = c_int(T_I32, total);
                let ci = c_int(T_I32, idx);
                let none: i32[0] = [];
                let args: i32[5] = [np, ch, ct, ci, step];
                irb_intrinsic_call(IID_instrprof_increment_step, none[..], args[..], none[..]);
                idx++;
            }
            si = nx;
        }
        bb = block_next(bb);
    }
    return idx;
}

// isScopedEHPersonality(classifyEHPersonality(F.getPersonalityFn()))
fn pg_scoped_eh(f: i32) -> bool {
    if globs[glob_of(f)].has_personality == 0 { return false; }
    let p = ic::classify_eh_personality(f);
    return p == ic::EHP_MSVC_X86SEH || p == ic::EHP_MSVC_TABLESEH || p == ic::EHP_MSVC_CXX || p == ic::EHP_CORECLR || p == ic::EHP_WASM_CXX;
}
// populateEHOperandBundle: the funclet pad to bundle, or -1
fn pg_eh_bundle(ann: i32, colored: bool) -> i32 {
    if !is_callbase(ann) { return -1; }
    if inst_iid(ann) == 0 || iop(ann) != OP_CALL {
        for k in cb_nbundles(ann) {
            if sbytes(cb_bundle_tag(ann, k)) == "funclet" { return op(ann, cb_bundle_begin(ann, k)); }
        }
        return -1;
    }
    if !colored { return -1; }
    let bb = inst_parent(ann);
    if lsi_ncolors(bb) != 1 { fatal("opt: pgo-instr-gen: non-unique color for block"); }
    let fpad = first_non_phi(lsi_first_color(bb));
    if fpad >= 0 && inst_is_eh_pad(fpad) { return fpad; }
    return -1;
}

fn pg_instrument(fv: i32, is_cs: bool) {
    if !pg_block_coverage() { gcv_split_indirectbr_critical_edges(fv); }
    pg_func_info(fv, true, is_cs, pg_instrument_entry(), pg_instrument_loop_entries(), pg_block_coverage());
    let name = pg_func_name_var;
    let hash = pg_hash;
    let chash = c_int(T_I64, hash as! i64);
    let np = pg_normalized_name(name);
    if pg_function_entry_coverage() {
        let e = func_entry(fv);
        irb_set_at(e, pg_first_non_phi_or_dbg_or_alloca(e), false);
        irb_set_prefix("");
        let c1 = c_int(T_I32, 1);
        let c0 = c_int(T_I32, 0);
        let none: i32[0] = [];
        let args: i32[4] = [np, chash, c1, c0];
        irb_intrinsic_call(IID_instrprof_cover, none[..], args[..], none[..]);
        return;
    }
    // getInstrumentBBs (the edge list is snapshotted: edges added while splitting are not visited)
    var ibbs: i32[>..<] = [];
    let n0 = pg_e_src.len;
    for e in n0 { let b = pg_get_instr_bb(e); if b >= 0 { ibbs.push(b); } }
    var ncounters = ibbs.len + pg_nselects;
    var idx: i64 = 0;
    if pg_temporal() {
        ncounters += 1;
        let e = func_entry(fv);
        irb_set_at(e, pg_first_non_phi_or_dbg_or_alloca(e), false);
        irb_set_prefix("");
        { let cn = c_int(T_I32, ncounters); let cx = c_int(T_I32, idx); let none: i32[0] = []; let args: i32[4] = [np, chash, cn, cx]; irb_intrinsic_call(IID_instrprof_timestamp, none[..], args[..], none[..]); }
        idx += 1;
    }
    for b in ibbs {
        let pt = pg_first_non_phi_or_dbg_or_alloca(b);
        if pt < 0 { fatal("opt: pgo-instr-gen: Cannot get the Instrumentation point"); }
        irb_set_at(b, pt, false);
        irb_set_prefix("");
        { let cn = c_int(T_I32, ncounters); let cx = c_int(T_I32, idx); let none: i32[0] = []; let args: i32[4] = [np, chash, cn, cx]; irb_intrinsic_call(IID_instrprof_increment, none[..], args[..], none[..]); }
        idx++;
    }
    idx = pg_instrument_selects(fv, idx, ncounters, name, hash, false);
    // isValueProfilingDisabled
    if pg_disable_vp() || ipl_is_gpu() { return; }
    var colored = false;
    if pg_scoped_eh(fv) {
        lsi_col_epoch++;
        lsi_col_pool.clear();
        lsi_color_eh_funclets(fv);
        colored = true;
    }
    for kind in 3 {
        var site: i64 = 0;
        if kind == PG_IPVK_MEMOP && !pg_instr_memop() { continue; }
        for k in pg_vs_kind.len {
            if pg_vs_kind[k] as i64 != kind { continue; }
            let v = pg_vs_v[k];
            irb_set_before(pg_vs_ip[k]);
            irb_set_prefix("");
            var tp: i32 = -1;
            let vt = vals[v].ty;
            if ty_is_int(vt) {
                let w = ty_bits(vt);
                tp = if w < 64 { irb_cast(OP_ZEXT, v, T_I64, "", false) } else if w > 64 { irb_cast(OP_TRUNC, v, T_I64, "", false) } else { v };
            } else if ty_kind(vt) == TK_PTR {
                tp = irb_cast(OP_PTRTOINT, v, T_I64, "", false);
            } else { fatal("opt: pgo-instr-gen: value profiling Value is of unexpected type"); }
            let fpad = pg_eh_bundle(pg_vs_ann[k], colored);
            pg_intrinsic_call(IID_instrprof_value_profile,
                [np, c_int(T_I64, hash as! i64), tp, c_int(T_I32, kind), c_int(T_I32, site)], fpad);
            site++;
        }
    }
}

// createIRLevelProfileFlagVar(M, InstrumentationType)
fn pg_create_irlevel_flag_var(m: i32, cs: bool) -> i32 {
    var ver: u64 = 11 | ((1 as u64) << 56);              // INSTR_PROF_RAW_VERSION | VARIANT_MASK_IR_PROF
    if cs { ver = ver | ((1 as u64) << 57); }
    if pg_instrument_entry() { ver = ver | ((1 as u64) << 58); }
    if pg_instrument_loop_entries() { ver = ver | ((1 as u64) << 55); }
    if flag_str("profile-correlate") == "debug-info" { ver = ver | ((1 as u64) << 59); }
    if pg_function_entry_coverage() { ver = ver | ((1 as u64) << 60) | ((1 as u64) << 61); }
    if pg_block_coverage() { ver = ver | ((1 as u64) << 60); }
    if pg_temporal() { ver = ver | ((1 as u64) << 63); }
    let gv = ipl_new_gvar(T_I64, true, LK_WEAK_ANY, c_int(T_I64, ver as! i64), "__llvm_profile_raw_version");
    ig_set_visibility(gv, 1);
    if ipl_supports_comdat() {
        ig_set_linkage(gv, LK_EXTERNAL);
        globs[glob_of(gv)].comdat = wpd_get_or_insert_comdat(m, "__llvm_profile_raw_version");
    }
    return gv;
}

// Function::getInstructionCount
fn pg_instruction_count(fv: i32) -> i64 {
    var n: i64 = 0;
    var bb = func_first_block(fv);
    while bb >= 0 { var i = block_first(bb); while i >= 0 { n++; i = inst_next(i); } bb = block_next(bb); }
    return n;
}
// skipPGOUse
fn pg_skip_use(fv: i32) -> bool {
    if func_is_decl(fv) { return true; }
    var n: i64 = 0;
    var bb = func_first_block(fv);
    while bb >= 0 {
        let t = block_terminator(bb);
        for k in term_nsucc(t) { if is_critical_edge(t, k, false) { n++; } }
        bb = block_next(bb);
    }
    return n > flag_int("pgo-critical-edge-threshold", 20000);
}
// skipPGOGen
fn pg_skip_gen(fv: i32) -> bool {
    if pg_skip_use(fv) { return true; }
    if func_has_fn_attr(fv, AK_Naked) || func_has_fn_attr(fv, AK_NoProfile) || func_has_fn_attr(fv, AK_SkipProfile) { return true; }
    if pg_instruction_count(fv) < flag_int("pgo-function-size-threshold", 0) { return true; }
    if flag_bool("pgo-instrument-cold-function-only", false) {
        let has, c = fn_entry_count(fv);
        if has { return c > flag_u64("pgo-cold-instrument-entry-threshold", 0); }
        return !flag_bool("pgo-treat-unknown-as-cold", false);
    }
    return false;
}

// pass-wide state of instrprof.goose's helpers used here (ipl_new_gvar, ipl_supports_comdat, ...)
fn pg_set_module(m: i32) {
    ipl_m = m;
    let t = triple_parse(tli_triple_str(m));
    ipl_arch = t.arch; ipl_os = t.os; ipl_vendor = t.vendor; ipl_fmt = t.fmt;
}
// collectComdatMembers
fn pg_collect_comdat_members(m: i32) {
    pg_cm_comdat.clear(); pg_cm_member.clear();
    if !pg_do_comdat_renaming() { return; }
    var f = modules[m].first_func;
    while f >= 0 { let c = globs[glob_of(f)].comdat; if c >= 0 { pg_cm_comdat.push(c); pg_cm_member.push(f); } f = globs[glob_of(f)].next; }
    var g = modules[m].first_gvar;
    while g >= 0 { let c = globs[glob_of(g)].comdat; if c >= 0 { pg_cm_comdat.push(c); pg_cm_member.push(g); } g = globs[glob_of(g)].next; }
    var a = modules[m].first_alias;
    while a >= 0 { let c = globs[glob_of(a)].comdat; if c >= 0 { pg_cm_comdat.push(c); pg_cm_member.push(a); } a = globs[glob_of(a)].next; }
}

// PGOInstrumentationGen::run / InstrumentAllFunctions (cs = CSFDO)
fn pgo_instr_gen_run(m: i32, cs: bool) -> u32 {
    pg_set_module(m);
    if !cs { pg_create_irlevel_flag_var(m, false); }
    if pg_vtable_vp() { pg_fail("vtable value profiling (-enable-vtable-value-profiling)"); }
    pg_collect_comdat_members(m);
    var fns: i32[>..<] = [];
    var f = modules[m].first_func;
    while f >= 0 { fns.push(f); f = globs[glob_of(f)].next; }
    for fv in fns {
        if pg_skip_gen(fv) { continue; }
        tli_cur_fn = fv;
        bpi_get(fv);
        bfi_get(fv);
        if pg_instrument_loop_entries() { li_get(fv); }
        pg_instrument(fv, cs);
    }
    return PA_NONE;
}

// PGOInstrumentationGenCreateVar::run (CSInstrName = -cs-profilegen-file, ProfileSampling = -enable-sampled-instr)
fn pgo_instr_gen_create_var(m: i32) -> u32 {
    pg_set_module(m);
    ipl_create_profile_file_name_var(flag_str("cs-profilegen-file"));
    let gv = pg_create_irlevel_flag_var(m, true);
    lt_append_to_used(m, "llvm.compiler.used", [gv]);
    if flag_bool("enable-sampled-instr", false) { ipl_create_sampling_var(m); }
    // PA.preserve<FunctionAnalysisManagerModuleProxy>(); PA.preserveSet<AllAnalysesOn<Function>>()
    return PA_ALL;
}
