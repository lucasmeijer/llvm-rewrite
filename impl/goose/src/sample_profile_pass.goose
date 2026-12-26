// SampleProfileLoaderPass::run: port of llvm/lib/Transforms/IPO/SampleProfile.cpp (doInitialization, runOnModule,
// runOnFunction, emitAnnotations, generateMDProfMetadata). The base implementation is in sample_profile.goose,
// the inliner in sample_profile_inline.goose, the readers in sample_prof_reader.goose.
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
import pgo_use;
import inline_function;
import sample_prof;
import sample_prof_reader;
import sample_profile;
import sample_profile_inline;
import sample_prof_binary;
import sample_profile_probe;
import sample_profile_matcher;
import sample_context_tracker;
import remarks;

var spp_guids_in_profile = hm_new();

fn spp_adj(t: i32, f: f32) -> u64 { ((spt[t].count as f32) * f) as! u64 }

// rejectHighStalenessProfile
fn spp_reject_high_staleness(m: i32) -> bool {
    var total: u64 = 0;
    var mism: u64 = 0;
    var l: i32[>..<] = [];
    spm_list(l);
    let cutoff = flag_int("hot-func-cutoff-for-staleness-error", 800000);
    for fs in l {
        let g = spfs_guid(fs);
        if !ppm_has_desc(g) { continue; }
        let has, thr = psi_compute_threshold(cutoff);
        if !(has && spfs[fs].total >= thr) { continue; }
        total++;
        if ppm_desc_hash(g) != spfs[fs].hash && !hm_has(ppm_weak, g) { mism++; }
    }
    if total < flag_u64("min-functions-for-staleness-error", 50) { return false; }
    if mism * 100 >= total * flag_u64("precent-mismatch-for-staleness-error", 80) {
        write_stderr(str("error: ", sbytes(modules[m].module_id), ": The input profile significantly mismatches current source code. Please recollect profile to avoid performance regression.\n"));
        exit(1);
    }
    return false;
}

// generateMDProfMetadata
fn spp_generate_md_prof(fv: i32) {
    var targets: i32[>..<] = [];
    var tv: u64[>..<] = [];
    var tc: u64[>..<] = [];
    let overwrite = flag_bool("overwrite-existing-weights", false);
    var bb = func_first_block(fv);
    while bb >= 0 {
        let bw = spl_bw_get(bb);
        if bw != 0 {
            var i = block_first(bb);
            while i >= 0 {
                let o = iop(i);
                if o == OP_CALL || o == OP_INVOKE {
                    if called_function(i) < 0 {
                        let dl = inst_get_md(i, MDK_DBG);
                        if dl >= 0 {
                            let fs = spl_find_function_samples(i);
                            if fs >= 0 {
                                let l, d = spl_callsite_id(dl);
                                let b = spfs_find_call_target_map_at(fs, l, d);
                                if b >= 0 && spb[b].tg >= 0 {
                                    var adj: f32 = 1.0;
                                    if sp_is_probe_based && pp_extract(i) && pp_factor < 1.0 { adj = pp_factor; }
                                    spb_sorted_targets(b, targets);
                                    if adj < 1.0 {
                                        // SampleRecord::adjustCallTargets(T, Factor): Frequency * Factor, then sorted again
                                        sort(targets) { x, y => spp_adj(x, adj) > spp_adj(y, adj) || (spp_adj(x, adj) == spp_adj(y, adj) && spid_cmp(spt[x].fid, spt[y].fid) < 0) };
                                    }
                                    tv.resize(0); tc.resize(0);
                                    var sum: u64 = 0;
                                    for t in targets {
                                        let c = if adj < 1.0 { spp_adj(t, adj) } else { spt[t].count };
                                        tv.push(spid_hash(spt[t].fid)); tc.push(c); sum += c;
                                    }
                                    if !sp_is_cs {
                                        let ml, md = spfs_map_loc(fs, l, d);
                                        var c = spfs_cs_first_at(fs, ml, md);
                                        while spc_at(c, ml, md) { sum += spfs_head_estimate(spc[c].fs); c = spc[c].next; }
                                    }
                                    if sum != 0 { spi_update_idt_metadata(i, tv[..], tc[..], sum); }
                                    else if overwrite { inst_erase_md(i, MDK_PROF); }
                                }
                            }
                        }
                    } else if !spl_is_intrinsic(i) {
                        let w: u64[1] = [bw & 0xFFFFFFFF];
                        pd_set(i, w[..], false, false);
                    }
                }
                i = inst_next(i);
            }
        } else if overwrite {
            var i = block_first(bb);
            while i >= 0 {
                let o = iop(i);
                if o == OP_CALL || o == OP_INVOKE {
                    if spl_is_indirect_call(i) { inst_erase_md(i, MDK_PROF); }
                    else { let z: u64[1] = [0]; pd_set(i, z[..], false, false); }
                }
                i = inst_next(i);
            }
        }
        let ti = block_terminator(bb);
        let ns = term_nsucc(ti);
        let to = iop(ti);
        if ns == 1 || !(to == OP_CONDBR || to == OP_SWITCH || to == OP_INDIRECTBR) { bb = block_next(bb); continue; }
        var ws: u64[>..<] = [];
        var maxw: u64 = 0;
        var mult: i64[>..<] = [];
        var eidx: i64[>..<] = [];
        if spo_use_profi {
            for k in ns {
                let s = term_succ(ti, k);
                var c: i64 = 0;
                for j in k { if term_succ(ti, j) == s { c++; } }
                eidx.push(c);
            }
        }
        for k in ns {
            let s = term_succ(ti, k);
            var w = spl_ew_get(bb, s);
            if w > 0xFFFFFFFF { w = 0xFFFFFFFF; }
            if !spo_use_profi {
                ws.push(if w == 0xFFFFFFFF { w } else { w + 1 });
            } else {
                var m: u64 = 0;
                for j in ns { if term_succ(ti, j) == s { m++; } }
                var x = w / m;
                if (eidx[k] as u64) < w % m { x++; }
                ws.push(x & 0xFFFFFFFF);
            }
            if w != 0 && w > maxw { maxw = w; }
        }
        pu_misexpect(ti, ws[..]);
        let has, tw = prof_extract_total_weight(ti);
        if maxw > 0 && (!has || overwrite) {
            pd_set(ti, ws[..], false, false);
            if rm_enabled(RK_PASSED, "sample-profile") {
                // MaxDestInst: the hottest successor's getFirstNonPHIOrDbgOrLifetime()
                var md: i32 = -1;
                var mw: u64 = 0;
                for k in ns {
                    let sb = term_succ(ti, k);
                    var w = spl_ew_get(bb, sb);
                    if w > 0xFFFFFFFF { w = 0xFFFFFFFF; }
                    if w != 0 && w > mw { mw = w; md = sb; }
                }
                var mi = block_first(md);
                while mi >= 0 && (iop(mi) == OP_PHI || inst_iid(mi) == IID_pseudoprobe || inst_is_lifetime_start_or_end(mi)) { mi = inst_next(mi); }
                rm_start(RK_PASSED, "sample-profile", "PopularDest", inst_get_md(mi, MDK_DBG), md);
                rm_str("most popular destination for conditional branches at ");
                var lb: u8[>..] = [];
                rm_debug_loc_arg(inst_get_md(ti, MDK_DBG), lb);
                rm_nv("CondBranchesLoc", lb[..], inst_get_md(ti, MDK_DBG));
                rm_finish();
            }
        } else if overwrite {
            inst_erase_md(ti, MDK_PROF);
        }
        bb = block_next(bb);
    }
}

// computeCoverage(Used, Total) (unsigned)
fn spp_coverage(used: u64, total: u64) -> u64 {
    let u = used & 0xFFFFFFFF;
    let t = total & 0xFFFFFFFF;
    if t == 0 { return 100; }
    return ((u * 100) & 0xFFFFFFFF) / t;
}
// emitCoverageRemarks
fn spp_emit_coverage_remarks(fv: i32) {
    let rc = flag_u64("sample-profile-check-record-coverage", 0) & 0xFFFFFFFF;
    let sc = flag_u64("sample-profile-check-sample-coverage", 0) & 0xFFFFFFFF;
    if rc == 0 && sc == 0 { return; }
    let sp = dinfo_func_subprogram(fv);
    let file = if sp >= 0 && di_slot(sp, "file") >= 0 { di_str(di_slot(sp, "file"), "filename") } else { "" };
    let line = if sp >= 0 { di_int(sp, "line") } else { 0 };
    if rc != 0 {
        let used = spl_cov_used_records(spl_samples, spi_prof_acc_syms);
        let total = spl_cov_body_records(spl_samples, spi_prof_acc_syms);
        let cov = spp_coverage(used, total);
        if cov < rc {
            errbuf.append(str("warning: ", file, ":", line, ": ", used & 0xFFFFFFFF, " of ", total & 0xFFFFFFFF, " available profile records (", cov, "%) were applied\n"));
        }
    }
    if sc != 0 {
        let used = spl_cov_total;
        let total = spl_cov_body_samples(spl_samples, spi_prof_acc_syms);
        let cov = spp_coverage(used, total);
        if cov < sc {
            errbuf.append(str("warning: ", file, ":", line, ": ", used, " of ", total, " available profile samples (", cov, "%) were applied\n"));
        }
    }
}

// emitAnnotations
fn spp_emit_annotations(fv: i32) -> bool {
    var changed = false;
    if sp_is_probe_based {
        if !ppm_profile_is_valid(fv, spl_samples) && !spm_salvage_stale { return false; }
    } else {
    let sp = dinfo_func_subprogram(fv);
    if sp < 0 {
        // getFunctionLoc: the warning
        if !flag_bool("no-warn-sample-unused", false) {
            errbuf.append(str("warning: No debug information found in function ", val_name(fv), ": Function profile not used\n"));
        }
        return false;
    }
    if di_int(sp, "line") == 0 { return false; }
    }
    var guids: u64[>..<] = [];
    if spo_prioritized { if spi_inline_hot_functions_with_priority(fv, guids) { changed = true; } }
    else { if spi_inline_hot_functions(fv, guids) { changed = true; } }
    if spl_compute_and_propagate(fv, guids) { changed = true; }
    if changed { spp_generate_md_prof(fv); }
    spp_emit_coverage_remarks(fv);
    return changed;
}

// runOnFunction
fn spp_run_on_function(fv: i32, psl: bool) -> bool {
    hm_clear(spl_dil_cache);
    var initial: u64 = 0xFFFFFFFFFFFFFFFF;
    spi_prof_acc_syms = flag_bool("profile-accurate-for-symsinlist", true) && psl;
    if spo_profile_sample_accurate || spl_fn_has_str_attr(fv, "profile-sample-accurate") {
        initial = 0;
        spi_prof_acc_syms = false;
    }
    if spi_prof_acc_syms {
        if sp_psl_contains(val_name(fv)) { initial = 0; }
        let canon = spl_canonical_name(fv);
        if (sp_use_md5 && hm_has(spp_guids_in_profile, md5_hash_u64(canon))) ||
           (!sp_use_md5 && hm_has(spp_guids_in_profile, (intern(canon) as i64) as u64)) {
            initial = 0xFFFFFFFFFFFFFFFF;
        }
    }
    let has, ec = fn_entry_count(fv);
    if !has { fn_set_entry_count(fv, initial); }
    if sp_is_cs { spl_samples = sct_base_samples_for(sp_rep_in_format(spl_canonical_name(fv))); }
    else { spl_samples = sp_get_samples_for_name(spl_canonical_name(fv)); }
    if spl_samples < 0 && !sp_is_cs {
        let key = (spid_of_name(spl_canonical_name(fv)) as i64) as u64;
        let e = hm_get(spi_outline, key, -1);
        if e >= 0 { spl_samples = e as i32; }
    }
    spl_fn = fv;
    if spl_samples >= 0 && spfs[spl_samples].total != 0 { return spp_emit_annotations(fv); }
    return false;
}

// SampleProfileLoaderPass::run(M): lto_phase as in sample_profile_inline.goose; file "" = -sample-profile-file
fn sample_profile_run(m: i32, file0: const u8[:], lto_phase: i64) -> u32 {
    spo_init();
    spi_lto_phase = lto_phase;
    hm_clear(spi_outline);
    spi_ni_fn.resize(0);
    spi_ni_count.resize(0);
    var file: u8[>..] = [];
    file.append(if file0.len > 0 { file0 } else { flag_str("sample-profile-file") });
    let remap = flag_str("sample-profile-remapping-file");
    // doInitialization
    sp_skip_flat_prof = lto_phase == 2;
    sp_create(file[..], remap, m);
    sp_read_profile();
    // NamesInProfile / GUIDsInProfile (keyed by string id, or by GUID for MD5 profiles)
    hm_clear(spp_guids_in_profile);
    if flag_bool("profile-accurate-for-symsinlist", true) && sp_has_psl && !spo_profile_sample_accurate {
        for f in sp_name_table {
            if sp_use_md5 { hm_put(spp_guids_in_profile, spid_hash(f), 1); }
            else { hm_put(spp_guids_in_profile, (spid[f].name as i64) as u64, 1); }
        }
    }
    if flag_given("disable-sample-loader-inlining") { spo_disable_inlining = flag_bool("disable-sample-loader-inlining", false); }
    // the tweaks for CS / pre-inlined / probe-based profiles
    spm_salvage_stale = spo_bool("salvage-stale-profile", false);
    spm_salvage_unused = spo_bool("salvage-unused-profile", false);
    spm_report = spo_bool("report-profile-staleness", false);
    spm_persist = spo_bool("persist-profile-staleness", false);
    if sp_is_cs || sp_is_preinlined || sp_is_probe_based {
        // UseIterativeBFIInference: later BFI computations of the pipeline fail loudly (bfi.goose)
        if !flag_given("use-iterative-bfi-inference") { flag_set("use-iterative-bfi-inference", "true"); }
        if !flag_given("sample-profile-use-profi") { spo_use_profi = true; }
        if !flag_given("sample-profile-inline-size") { spo_size_inline = true; }
        if !flag_given("sample-profile-prioritized-inline") { spo_prioritized = true; }
        if !flag_given("sample-profile-recursive-inline") { spo_recursive_inline = true; }
        if sp_is_preinlined && !flag_given("sample-profile-use-preinliner") { spo_use_preinliner = true; }
        if sp_is_probe_based {
            if !flag_given("salvage-stale-profile") { spm_salvage_stale = true; }
            if !flag_given("salvage-unused-profile") { spm_salvage_unused = true; }
        }
        if !sp_is_cs {
            if !flag_given("sample-profile-inline-limit-min") { spo_inline_limit_min = 0xFFFFFFFF; }
            if !flag_given("sample-profile-inline-limit-max") { spo_inline_limit_max = 0xFFFFFFFF; }
        }
    }
    if sp_is_cs { sct_build(); } else { sct_active = false; }
    if sp_is_probe_based {
        ppm_init(m);
        if !ppm_probed {
            write_stderr(str("warning: ", sbytes(modules[m].module_id), ": Pseudo-probe-based profile requires SampleProfileProbePass\n"));
            return PA_ALL;
        }
        // GUIDIsWeakSymbol
        var wf = modules[m].first_func;
        while wf >= 0 {
            let l = globs[glob_of(wf)].linkage as i64;
            if l == LK_WEAK_ANY || l == LK_WEAK_ODR || l == LK_EXTERN_WEAK {
                let g = md5_hash_u64(spl_canonical_name(wf));
                if ppm_has_desc(g) { hm_put(ppm_weak, g, 1); }
            }
            wf = globs[glob_of(wf)].next;
        }
    }
    let use_matcher = spm_report || spm_persist || spm_salvage_stale;
    // runOnModule
    psi_get(m);
    if psi_module_flag(m, "ProfileSummary") < 0 {
        sp_set_profile_summary(m);
        // PSI->refresh(): reads the summary only when it had none
        if !psi_has_summary { psi_compute(m); }
    }
    if sp_is_probe_based && spp_reject_high_staleness(m) { return PA_ALL; }
    spl_build_symbol_map(m);
    if use_matcher { spm_run_on_module(m, lto_phase); }
    var order: i32[>..<] = [];
    spl_function_order(m, order);
    var changed = false;
    for fv in order {
        spl_clear_function_data();
        if spp_run_on_function(fv, sp_has_psl) { changed = true; }
    }
    if !sp_is_cs {
        for k in spi_ni_fn.len { update_profile_callee(spi_ni_fn[k], spi_ni_count[k] as! i64, -1); }
    }
    if !changed { return PA_ALL; }
    return PA_NONE;
}
