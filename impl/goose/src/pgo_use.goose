// pgo_use: IR PGO profile use (pgo-instr-use, PGOInstrumentationUse). Ported from
// llvm/lib/Transforms/Instrumentation/PGOInstrumentation.cpp (PGOUseFunc: handleInstrProfError, getRecord,
// readCounters, setInstrumentedCounts, setupBBInfoEdges, setEdgeCount, populateCounters, setBranchWeights,
// annotateIrrLoopHeaderWeights, annotateValueSites, markFunctionAttributes; SelectInstVisitor::annotateOneSelectInst;
// annotateFunctionWithHashMismatch, fixFuncEntryCount, annotateAllFunctions, PGOInstrumentationUse::run,
// llvm::setProfMetadata, setIrrLoopHeaderMetadata), llvm/lib/Transforms/Utils/MisExpect.cpp
// (checkBackendInstrumentation, verifyMisExpect), llvm/lib/IR/ProfDataUtils.cpp (downscaleWeights,
// setBranchWeights), llvm/lib/IR/ProfileSummary.cpp (getMD), llvm/lib/IR/Module.cpp (setProfileSummary /
// setModuleFlag) and llvm/lib/ProfileData/InstrProf.cpp (annotateValueSite, createPGOFuncNameMetadata).
// The shared FuncPGOInstrumentation / CFGMST is pgo_gen.goose's; the reader is instrprof_reader.goose.
//
// Not ported (fail loudly): block coverage profiles (populateCoverage), per-block uniformity bits
// (setBlockUniformityAttribute), -pgo-view-counts / -pgo-view-raw-counts, -enable-vtable-profile-use.
// verifyFuncBFI and -pgo-emit-branch-prob only emit optimization remarks, which -pass-remarks does not enable
// for this pass (flags.goose), so they have no visible effect.
import std;
import ir;
import irutil;
import calls;
import instinfo;
import flags;
import gen_attrs;
import bpi;
import bfi;
import loopinfo;
import psi;
import ipoutil;
import ipo_globals;
import inline_function;
import lto_passes;
import debugify;
import passmgr;
import constfold;
import pgo_gen;
import partial_inliner;
import instrprof_reader;

// PGOUseBBInfo, parallel to pg_bi_*: Count, UnknownCountInEdge / OutEdge, InEdges / OutEdges (linked runs)
var pu_cnt: u64[>..<];
var pu_hascnt: bool[>..<];
var pu_unk_in: i32[>..<];
var pu_unk_out: i32[>..<];
var pu_in_head: i32[>..<];
var pu_in_tail: i32[>..<];
var pu_in_n: i32[>..<];
var pu_out_head: i32[>..<];
var pu_out_tail: i32[>..<];
var pu_out_n: i32[>..<];
var pu_l_edge: i32[>..<];
var pu_l_next: i32[>..<];

var pu_module: i32 = -1;
var pu_is_cs: bool = false;
var pu_program_max: u64 = 0;
var pu_count_pos: i64 = 0;

fn pu_module_name() -> const u8[:] { let s = modules[pu_module].module_id; if s >= 0 { sbytes(s) } else { "" } }
// LLVMContext::diagnose(DiagnosticInfoPGOProfile(File, Msg, DS_Warning))
fn pu_warn(file: const u8[:], msg: const u8[:]) {
    if file.len > 0 { write_stderr(str("warning: ", file, ": ", msg, "\n")); } else { write_stderr(str("warning: ", msg, "\n")); }
}
// DS_Error: opt exits
fn pu_error(file: const u8[:], msg: const u8[:]) {
    if file.len > 0 { write_stderr(str("error: ", file, ": ", msg, "\n")); } else { write_stderr(str("error: ", msg, "\n")); }
    exit(1);
}
fn pu_np(what: const u8[:]) { fatal(str("opt: pgo-instr-use: ", what, " is not implemented yet in the Goose opt")); }

fn pu_infos_init() {
    pu_cnt.clear(); pu_hascnt.clear(); pu_unk_in.clear(); pu_unk_out.clear();
    pu_in_head.clear(); pu_in_tail.clear(); pu_in_n.clear(); pu_out_head.clear(); pu_out_tail.clear(); pu_out_n.clear();
    pu_l_edge.clear(); pu_l_next.clear();
    pu_grow();
}
// the infos created after the MST (edges added by critical edge splitting) get default records
fn pu_grow() {
    while pu_cnt.len < pg_bi_grp.len {
        pu_cnt.push(0); pu_hascnt.push(false); pu_unk_in.push(0); pu_unk_out.push(0);
        pu_in_head.push(-1); pu_in_tail.push(-1); pu_in_n.push(0); pu_out_head.push(-1); pu_out_tail.push(-1); pu_out_n.push(0);
    }
}
fn pu_info(bb: i32) -> i64 { let k = pg_find_bb_info(bb); if k < 0 { fatal("internal: pgo-instr-use: no BBInfo for a block"); } return k; }
fn pu_list_add(k: i64, e: i64, out: bool) {
    let l = pu_l_edge.len as i32;
    pu_l_edge.push(e as i32);
    pu_l_next.push(-1);
    if out {
        if pu_out_tail[k] >= 0 { pu_l_next[pu_out_tail[k]] = l; } else { pu_out_head[k] = l; }
        pu_out_tail[k] = l; pu_out_n[k] += 1; pu_unk_out[k] += 1;
    } else {
        if pu_in_tail[k] >= 0 { pu_l_next[pu_in_tail[k]] = l; } else { pu_in_head[k] = l; }
        pu_in_tail[k] = l; pu_in_n[k] += 1; pu_unk_in[k] += 1;
    }
}
// setupBBInfoEdges
fn pu_setup_bb_info_edges() {
    pu_grow();
    for e in pg_e_src.len {
        if pg_e_removed[e] { continue; }
        pu_list_add(pu_info(pg_e_src[e]), e, true);
        pu_list_add(pu_info(pg_e_dst[e]), e, false);
    }
}
// PGOUseEdge::setEdgeCount + the unknown-count bookkeeping
fn pu_set_edge_count_of(e: i64, v: u64) {
    pg_e_cnt[e] = v;
    pg_e_hascnt[e] = true;
    pu_unk_out[pu_info(pg_e_src[e])] -= 1;
    pu_unk_in[pu_info(pg_e_dst[e])] -= 1;
}
// sumEdgeCount
fn pu_sum_edge_count(k: i64, out: bool) -> u64 {
    var t: u64 = 0;
    var l = if out { pu_out_head[k] } else { pu_in_head[k] };
    while l >= 0 {
        let e = pu_l_edge[l] as i64;
        if !pg_e_removed[e] && pg_e_hascnt[e] { t = t + pg_e_cnt[e]; }
        l = pu_l_next[l];
    }
    return t;
}
// PGOUseFunc::setEdgeCount(Edges, Value): the one unknown edge
fn pu_set_unknown_edge(k: i64, out: bool, v: u64) {
    var l = if out { pu_out_head[k] } else { pu_in_head[k] };
    while l >= 0 {
        let e = pu_l_edge[l] as i64;
        if !pg_e_hascnt[e] { pu_set_edge_count_of(e, v); return; }
        l = pu_l_next[l];
    }
    fatal("internal: pgo-instr-use: Cannot find the unknown count edge");
}

// setInstrumentedCounts(CountFromProfile)
fn pu_set_instrumented_counts(fv: i32) -> bool {
    var ibbs: i32[>..<] = [];
    let n0 = pg_e_src.len;
    for e in n0 { let b = pg_get_instr_bb(e); if b >= 0 { ibbs.push(b); } }
    pu_setup_bb_info_edges();
    let ncounters = ibbs.len + pg_nselects;
    if ncounters != pr_r_counts.len { return false; }
    let entry = func_entry(fv);
    var i: i64 = 0;
    for b in ibbs {
        var c = pr_r_counts[i];
        i++;
        if b == entry && c == 0 { c = 1; }
        let k = pu_info(b);
        pu_cnt[k] = c;
        pu_hascnt[k] = true;
    }
    pu_count_pos = i;
    for e in pg_e_src.len {
        if pg_e_removed[e] || pg_e_inmst[e] { continue; }
        let sk = pu_info(pg_e_src[e]);
        if pu_hascnt[sk] && pu_out_n[sk] == 1 { pu_set_edge_count_of(e, pu_cnt[sk]); }
        else {
            let dk = pu_info(pg_e_dst[e]);
            if pu_hascnt[dk] && pu_in_n[dk] == 1 { pu_set_edge_count_of(e, pu_cnt[dk]); }
        }
        if pg_e_hascnt[e] { continue; }
        pu_set_edge_count_of(e, 0);
    }
    return true;
}

// populateCounters (without the select annotation and the entry count, done by the caller)
fn pu_populate_counters(fv: i32) {
    var changes = true;
    while changes {
        changes = false;
        var bb = func_last_block(fv);
        while bb >= 0 {
            let k = pg_find_bb_info(bb);
            if k >= 0 {
                if !pu_hascnt[k] {
                    if pu_unk_out[k] == 0 { pu_cnt[k] = pu_sum_edge_count(k, true); pu_hascnt[k] = true; changes = true; }
                    else if pu_unk_in[k] == 0 { pu_cnt[k] = pu_sum_edge_count(k, false); pu_hascnt[k] = true; changes = true; }
                }
                if pu_hascnt[k] {
                    if pu_unk_out[k] == 1 {
                        var total: u64 = 0;
                        let s = pu_sum_edge_count(k, true);
                        if pu_cnt[k] > s { total = pu_cnt[k] - s; }
                        pu_set_unknown_edge(k, true, total);
                        changes = true;
                    }
                    if pu_unk_in[k] == 1 {
                        var total: u64 = 0;
                        let s = pu_sum_edge_count(k, false);
                        if pu_cnt[k] > s { total = pu_cnt[k] - s; }
                        pu_set_unknown_edge(k, false, total);
                        changes = true;
                    }
                }
            }
            bb = block_prev(bb);
        }
    }
}

// ---------------------------------------------------------------------------------------------
// setProfMetadata(TI, EdgeCounts, MaxCount): downscaleWeights, the misexpect check, setBranchWeights

// misexpect::checkBackendInstrumentation(I, RealWeights)
fn pu_misexpect(i: i32, real: const u64[:]) {
    let m = inst_get_md(i, MDK_PROF);
    // hasBranchWeightOrigin: !{!"branch_weights", !"expected", ...}
    if m < 0 || mds[m].nops < 2 || !pd_md_string_is(md_op(m, 0), "branch_weights") || !pd_md_string_is(md_op(m, 1), "expected") { return; }
    var expw: u64[>..<] = [];
    pd_extract_md(m, expw);
    if expw.len != term_nsucc(i) && iop(i) != OP_SELECT { return; }
    // verifyMisExpect
    var likely: u64 = 0;
    var unlikely: u64 = 0xFFFFFFFF;
    var maxi: i64 = 0;
    for v, k in expw {
        if likely < v { likely = v; maxi = k; }
        if unlikely > v { unlikely = v; }
    }
    let prof = real[maxi];
    var total: u64 = 0;
    for w in real { total = total + w; }
    let nunlikely = (real.len - 1) as u64;
    let tbw = likely + unlikely * nunlikely;
    var thr = bp_scale(bp_get(likely, tbw), total);
    let tol0 = flag_int("misexpect-tolerance", 0);
    let tol = if tol0 > 99 { 99 } else { tol0 };
    if tol > 0 { thr = ((thr as f64) * (1.0 - (tol as f64) / 100.0)) as u64; }
    if prof < thr {
        if flag_bool("pgo-warn-misexpect", false) {
            // emitMisexpectDiagnostic: DiagnosticInfoMisExpect(Cond, "<percent> (<count> / <total>)")
            var cond = i;
            let o = iop(i);
            if (o == OP_CONDBR || o == OP_SWITCH) && is_inst(op(i, 0)) { cond = op(i, 0); }
            var s: u8[>..] = [];
            s.append("warning: ");
            pi_loc_str(inst_get_md(cond, MDK_DBG), s);
            s.append(": ");
            let pct = ((prof as f64) / (total as f64)) * 100.0;
            let cents = (pct * 100.0 + 0.5) as! u64;
            format_u64_dec(s, cents / 100);
            s.push('.');
            if cents % 100 < 10 { s.push('0'); }
            format_u64_dec(s, cents % 100);
            s.append(str("% (", prof, " / ", total, ")\n"));
            write_stderr(s[..]);
        }
    }
}

fn pu_set_prof_metadata(ti: i32, counts: const u64[:], maxc: u64) {
    let scale: u64 = if maxc < 0xFFFFFFFF { 1 } else { maxc / 0xFFFFFFFF + 1 };
    var ws: u64[>..<] = [];
    for c in counts { ws.push(c / scale); }
    pu_misexpect(ti, ws[..]);
    var opsv: i32[>..<] = [];
    opsv.push(md_string("branch_weights"));
    for w in ws { opsv.push(md_value(c_int(T_I32, w as! i64))); }
    inst_set_md(ti, MDK_PROF, md_get(MK_TUPLE, -1, opsv, false));
}

// SelectInstVisitor::annotateSelects (VM_annotate)
fn pu_annotate_selects(fv: i32) {
    if !pg_selects_enabled(false) { return; }
    var bb = func_first_block(fv);
    while bb >= 0 {
        var si = block_first(bb);
        while si >= 0 {
            if pg_select_counted(si) {
                // annotateOneSelectInst
                if pu_count_pos >= pr_r_counts.len { fatal("internal: pgo-instr-use: Out of bound access of counters"); }
                var sc: u64[2] = [pr_r_counts[pu_count_pos], 0];
                pu_count_pos++;
                var total: u64 = 0;
                let k = pg_find_bb_info(inst_parent(si));
                if k >= 0 {
                    total = pu_cnt[k];
                    if total < sc[0] { pu_cnt[k] = sc[0]; }
                }
                sc[1] = if total > sc[0] { total - sc[0] } else { 0 };
                let mx = if sc[0] > sc[1] { sc[0] } else { sc[1] };
                if mx != 0 { pu_set_prof_metadata(si, sc[..], mx); }
            }
            si = inst_next(si);
        }
        bb = block_next(bb);
    }
}

// setBranchWeights
fn pu_set_branch_weights(fv: i32) {
    var bb = func_first_block(fv);
    while bb >= 0 {
        let ti = block_terminator(bb);
        let ns = term_nsucc(ti);
        let o = iop(ti);
        if ns >= 2 && (o == OP_CONDBR || o == OP_SWITCH || o == OP_INDIRECTBR || o == OP_INVOKE || o == OP_CALLBR) {
            let k = pu_info(bb);
            if pu_cnt[k] != 0 {
                var ec: u64[>..<] = [];
                for j in ns { ec.push(0); }
                var mx: u64 = 0;
                var l = pu_out_head[k];
                while l >= 0 {
                    let e = pu_l_edge[l] as i64;
                    l = pu_l_next[l];
                    let d = pg_e_dst[e];
                    if d < 0 { continue; }
                    var sn: i64 = 0;
                    for j in ns { if term_succ(ti, j) == d { sn = j; break; } }
                    let c = pg_e_cnt[e];
                    if c > mx { mx = c; }
                    ec[sn] = c;
                }
                if mx != 0 { pu_set_prof_metadata(ti, ec[..], mx); }
                else {
                    pu_warn(pu_module_name(), str("Profile in ", val_name(fv), " partially ignored, possibly due to the lack of a return path."));
                }
            }
        }
        bb = block_next(bb);
    }
}

// annotateIrrLoopHeaderWeights (BFI is the analysis computed before the counts were set)
fn pu_annotate_irr_loop_header_weights(fv: i32) {
    var bb = func_first_block(fv);
    while bb >= 0 {
        var ibr_target = false;
        each_pred(bb) { p => if iop(block_terminator(p)) == OP_INDIRECTBR { ibr_target = true; } };
        let n = bf_get_node(bb);
        let irr = n >= 0 && bf_irr[n];
        if irr || ibr_target {
            let k = pu_info(bb);
            let md = md_get(MK_TUPLE, -1, [md_string("loop_header_weight"), md_value(c_int(T_I64, pu_cnt[k] as! i64))], false);
            inst_set_md(block_terminator(bb), MDK_IRR_LOOP, md);
        }
        bb = block_next(bb);
    }
}

// ---------------------------------------------------------------------------------------------
// Value sites

// createPGOFuncNameMetadata(F, PGOFuncName)
fn pu_create_pgo_func_name_md(f: i32, name: const u8[:]) {
    if val_name(f) == name { return; }
    let k = md_kind_id("PGOFuncName");
    let g = glob_of(f);
    for j in globs[g].nmd { if md_att[globs[g].md + 2 * j] == k { return; } }
    glob_set_md(f, k, md_get(MK_TUPLE, -1, [md_string(name)], false));
}

// annotateValueSite(M, Inst, InstrProfR, ValueKind, SiteIdx, MaxMDCount)
fn pu_annotate_value_site(inst: i32, kind: i64, site: i64, max_md: i64) {
    let first, n = pr_value_site(kind, site);
    if n == 0 { return; }
    var sum: u64 = 0;
    for j in n {
        let c = pr_r_vd_cnt[first + j];
        sum = if sum + c < sum { 0xFFFFFFFFFFFFFFFF } else { sum + c };
    }
    var opsv: i32[>..<] = [];
    opsv.push(md_string("VP"));
    opsv.push(md_value(c_int(T_I32, kind)));
    opsv.push(md_value(c_int(T_I64, sum as! i64)));
    var mdc = max_md;
    var zero: u64 = 0;
    var seen: u64[>..<] = [];
    for j in n {
        let v = pr_r_vd_val[first + j];
        let c = pr_r_vd_cnt[first + j];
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
    if opsv.len >= 5 { inst_set_md(inst, MDK_PROF, md_get(MK_TUPLE, -1, opsv, false)); }
}

let PU_KIND_DESCR: const u8[:][3] = ["indirect call target", "memory intrinsic functions size", "The profiled address point of virtual tables"];

// annotateValueSites
fn pu_annotate_value_sites(fv: i32) {
    if pg_disable_vp() { return; }
    pu_create_pgo_func_name_md(fv, pg_func_name[..]);
    for kind in 3 {
        let nsites = pr_num_value_sites(kind);
        if nsites > 0 && kind == PG_IPVK_VTABLE && nsites != pg_vs_count(kind) && flag_int("icp-max-num-vtables", 6) != 0 {
            pu_np("value profiles of vtables (IPVK_VTableTarget)");
        }
        if nsites != pg_vs_count(kind) {
            pu_warn(pu_module_name(), str("Inconsistent number of value sites for ", PU_KIND_DESCR[kind], " profiling in \"", val_name(fv),
                "\", possibly due to the use of a stale profile."));
            continue;
        }
        let max_md = if kind == PG_IPVK_MEMOP { flag_int("memop-max-annotations", 4) } else if kind == PG_IPVK_VTABLE { flag_int("icp-max-num-vtables", 6) } else { flag_int("icp-max-annotations", 3) };
        var site: i64 = 0;
        for k in pg_vs_kind.len {
            if pg_vs_kind[k] as i64 != kind { continue; }
            pu_annotate_value_site(pg_vs_ann[k], kind, site, max_md);
            site++;
        }
    }
}

// ---------------------------------------------------------------------------------------------
// The driver

// fixFuncEntryCount(Func, LI, NBPI): BFI computed again over the annotated function
fn pu_fix_func_entry_count(fv: i32) {
    invalidate_function(fv, PA_NONE);
    li_get(fv);
    bpi_get(fv);
    bfi_get(fv);
    var sum: f64 = 0.0;
    var sum_bfi: f64 = 0.0;
    var bb = func_first_block(fv);
    while bb >= 0 {
        let k = pg_find_bb_info(bb);
        if k >= 0 {
            let ok, bc = bfi_block_profile_count(bb);
            if !ok { fatal("internal: pgo-instr-use: no BFI count in fixFuncEntryCount"); }
            sum = sum + (pu_cnt[k] as f64);
            sum_bfi = sum_bfi + (bc as f64);
        }
        bb = block_next(bb);
    }
    if sum == 0.0 { return; }
    if sum_bfi == sum { return; }
    let scale = sum / sum_bfi;
    if scale < 1.001 && scale > 0.999 { return; }
    let fec = pu_cnt[pu_info(func_entry(fv))];
    var nec = (0.5 + (fec as f64) * scale) as! u64;
    if nec == 0 { nec = 1; }
    if nec != fec { fn_set_entry_count(fv, nec); }
}

// annotateFunctionWithHashMismatch
fn pu_annotate_hash_mismatch(fv: i32) {
    var names: i32[>..<] = [];
    let ex = func_get_md(fv, MDK_ANNOTATION);
    if ex >= 0 {
        for j in mds[ex].nops as i64 {
            let o = md_op(ex, j);
            if pd_md_string_is(o, "instr_prof_hash_mismatch") { return; }
            names.push(o);
        }
    }
    names.push(md_string("instr_prof_hash_mismatch"));
    glob_set_md(fv, MDK_ANNOTATION, md_get(MK_TUPLE, -1, names, false));
}

// handleInstrProfError
fn pu_handle_error(fv: i32, err: i64, sum: u64) {
    var skip = false;
    if err == PR_UNKNOWN_FUNCTION { skip = !flag_bool("pgo-warn-missing-function", false); }
    else if err == PR_HASH_MISMATCH || err == PR_MALFORMED {
        let l = gv_linkage(fv);
        skip = flag_bool("no-pgo-warn-mismatch", false) ||
            (flag_bool("no-pgo-warn-mismatch-comdat-weak", true) && (globs[glob_of(fv)].comdat >= 0 || l == LK_WEAK_ANY || l == LK_AVAILABLE_EXTERNALLY));
        pu_annotate_hash_mismatch(fv);
    }
    if skip { return; }
    var msg: u8[>..] = [];
    msg.append(pr_error_string(err));
    msg.push(' ');
    msg.append(val_name(fv));
    msg.append(" Hash = ");
    format_u64_dec(msg, pg_hash);
    msg.append(" up to ");
    format_u64_dec(msg, sum);
    msg.append(" count discarded");
    pu_warn(pu_module_name(), msg[..]);
}

// ProfileSummary::getMD + Module::setProfileSummary
fn pu_set_profile_summary(m: i32, cs: bool) {
    let w: i32 = if cs { 1 } else { 0 };
    var c: i32[>..<] = [];
    c.push(md_get(MK_TUPLE, -1, [md_string("ProfileFormat"), md_string(if cs { "CSInstrProf" } else { "InstrProf" })], false));
    let keys: const u8[:][6] = ["TotalCount", "MaxCount", "MaxInternalCount", "MaxFunctionCount", "NumCounts", "NumFunctions"];
    for key, k in keys {
        let v = c_int(T_I64, pr_summary_field(cs, k as i64) as! i64);
        c.push(md_get(MK_TUPLE, -1, [md_string(key), md_value(v)], false));
    }
    let zero = c_int(T_I64, 0);
    c.push(md_get(MK_TUPLE, -1, [md_string("IsPartialProfile"), md_value(zero)], false));
    let dz = c_fp_from_f64(T_DOUBLE, 0.0);
    c.push(md_get(MK_TUPLE, -1, [md_string("PartialProfileRatio"), md_value(dz)], false));
    var es: i32[>..<] = [];
    for k in pr_sd_which.len {
        if pr_sd_which[k] != w { continue; }
        let a = c_int(T_I32, pr_sd_cutoff[k] as! i64);
        let b = c_int(T_I64, pr_sd_min[k] as! i64);
        let n = c_int(T_I32, (pr_sd_num[k] & 0xFFFFFFFF) as! i64);
        es.push(md_get(MK_TUPLE, -1, [md_value(a), md_value(b), md_value(n)], false));
    }
    let det = md_get(MK_TUPLE, -1, es, false);
    c.push(md_get(MK_TUPLE, -1, [md_string("DetailedSummary"), det], false));
    let summary = md_get(MK_TUPLE, -1, c, false);
    let key = if cs { "CSProfileSummary" } else { "ProfileSummary" };
    let one = c_int(T_I32, 1);
    let flag = md_get(MK_TUPLE, -1, [md_value(one), md_string(key), summary], false);
    let nk = dbgify_named_md_get_or_insert(m, "llvm.module.flags");
    for j in named_mds[nk].nops {
        let f = md_ops[named_mds[nk].ops + j];
        if f < 0 || mds[f].kind != MK_TUPLE || mds[f].nops < 2 { continue; }
        if pd_md_string_is(md_op(f, 1), key) { md_ops[named_mds[nk].ops + j] = flag; return; }
    }
    dbgify_named_md_add(nk, flag);
}

// annotateAllFunctions + PGOInstrumentationUse::run (file: the constructor's ProfileFileName)
fn pgo_instr_use_run(m: i32, file0: const u8[:], remap0: const u8[:], cs: bool) -> u32 {
    psi_get(m);
    pu_module = m;
    pu_is_cs = cs;
    var file: u8[>..] = [];
    file.append(file0);
    if flag_str("pgo-test-profile-file").len > 0 { file.clear(); file.append(flag_str("pgo-test-profile-file")); }
    var remap: u8[>..] = [];
    remap.append(remap0);
    if flag_str("pgo-test-profile-remapping-file").len > 0 { remap.clear(); remap.append(flag_str("pgo-test-profile-remapping-file")); }
    let err = pr_open(file[..], remap[..]);
    if err.len > 0 { pu_error(file[..], err); }
    if !pr_has_cs_ir_level() && cs { return PA_ALL; }
    if !pr_is_ir_level() { pu_error(file[..], "Not an IR level instrumentation profile"); }
    if pr_function_entry_only() { pu_error(file[..], "Function entry profiles are not yet supported for optimization"); }
    if flag_bool("enable-vtable-profile-use", false) { pu_np("-enable-vtable-profile-use"); }
    if flag_given("pgo-view-counts") || flag_given("pgo-view-raw-counts") { pu_np("-pgo-view-counts / -pgo-view-raw-counts"); }
    pu_set_profile_summary(m, cs);
    // PSI->refresh(): reads the summary only when it had none
    if !psi_has_summary { psi_compute(m); }
    psi_get(m);
    pg_set_module(m);
    pg_collect_comdat_members(m);
    var hot: i32[>..<] = [];
    var cold: i32[>..<] = [];
    var instr_entry = pr_instr_entry_enabled();
    if flag_given("pgo-instrument-entry") { instr_entry = pg_instrument_entry(); }
    var loop_entries = pr_loop_entries_enabled();
    if flag_given("pgo-instrument-loop-entries") { loop_entries = pg_instrument_loop_entries(); }
    let sbc = pr_single_byte_coverage();
    var fns: i32[>..<] = [];
    var f0 = modules[m].first_func;
    while f0 >= 0 { fns.push(f0); f0 = globs[glob_of(f0)].next; }
    for fv in fns {
        if pg_skip_use(fv) { continue; }
        tli_cur_fn = fv;
        bpi_get(fv);
        bfi_get(fv);
        li_get(fv);
        if !sbc { gcv_split_indirectbr_critical_edges(fv); }
        pg_func_info(fv, false, cs, instr_entry, loop_entries, sbc);
        pu_infos_init();
        // getRecord
        let e, sum = pr_get_instr_prof_record(pg_func_name[..], pg_hash, pg_dep_func_name[..]);
        if e != PR_OK { pu_handle_error(fv, e, sum); continue; }
        pu_program_max = pr_max_function_count(cs);
        if sbc { pu_np("block coverage profiles (populateCoverage)"); }
        // readCounters
        let first: u64 = if pr_r_counts.len > 0 { pr_r_counts[0] } else { 0 };
        if first == 0xFFFFFFFFFFFFFFFF || first == 0xFFFFFFFFFFFFFFFE {
            // PseudoHot / PseudoWarm
            if func_has_fn_attr(fv, AK_Cold) { fa_remove(fv, AK_Cold); }
            if first == 0xFFFFFFFFFFFFFFFF && !func_has_fn_attr(fv, AK_Hot) { fa_add(fv, AK_Hot); }
            continue;
        }
        var vsum: u64 = 0;
        for c in pr_r_counts { vsum = vsum + c; }
        let all_zeros = vsum == 0;
        let fake = pg_find_bb_info(-1);
        pu_unk_out[fake] = 2;
        pu_unk_in[fake] = 2;
        if !pu_set_instrumented_counts(fv) {
            pu_warn(pu_module_name(), str("Inconsistent number of counts in ", val_name(fv),
                ": the profile may be stale or there is a function name collision."));
            continue;
        }
        if all_zeros {
            fn_set_entry_count(fv, 0);
            if pu_program_max != 0 { cold.push(fv); }
            continue;
        }
        pu_populate_counters(fv);
        pu_annotate_selects(fv);
        let ek = pu_info(func_entry(fv));
        var fec = pu_cnt[ek];
        var fmax = fec;
        var bb = func_first_block(fv);
        while bb >= 0 {
            let k = pg_find_bb_info(bb);
            if k >= 0 && pu_cnt[k] > fmax { fmax = pu_cnt[k]; }
            bb = block_next(bb);
        }
        if fmax > 0 && fec == 0 { fec = 1; }
        fn_set_entry_count(fv, fec);
        // markFunctionAttributes
        var attr: i64 = 0;
        if psi_is_hot_count(fec) { attr = 2; } else if psi_is_cold_count(fmax) { attr = 1; }
        pu_set_branch_weights(fv);
        pu_annotate_value_sites(fv);
        pu_annotate_irr_loop_header_weights(fv);
        if pr_r_uni.len > 0 { pu_np("per-block uniformity profiles (setBlockUniformityAttribute)"); }
        if attr == 1 { cold.push(fv); } else if attr == 2 { hot.push(fv); }
        if flag_bool("pgo-verify-bfi", false) || flag_bool("pgo-verify-hot-bfi", false) || flag_bool("pgo-fix-entry-count", true) {
            if flag_bool("pgo-fix-entry-count", true) { pu_fix_func_entry_count(fv); }
            // verifyFuncBFI: optimization remarks only
        }
    }
    for f in hot { if !func_has_fn_attr(f, AK_InlineHint) { fa_add(f, AK_InlineHint); } }
    for f in cold {
        if func_has_fn_attr(f, AK_Hot) {
            pu_warn(pu_module_name(), str("Function ", val_name(f), " is annotated as a hot function but the profile is cold"));
            continue;
        }
        if !func_has_fn_attr(f, AK_Cold) { fa_add(f, AK_Cold); }
    }
    return PA_NONE;
}
