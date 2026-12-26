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

var spp_guids_in_profile = hm_new();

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
                                    if sp_is_probe_based { sp_not_ported("pseudo-probe call target factors"); }
                                    spb_sorted_targets(b, targets);
                                    tv.resize(0); tc.resize(0);
                                    var sum: u64 = 0;
                                    for t in targets { tv.push(spid_hash(spt[t].fid)); tc.push(spt[t].count); sum += spt[t].count; }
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
        } else if overwrite {
            inst_erase_md(ti, MDK_PROF);
        }
        bb = block_next(bb);
    }
}

// emitAnnotations
fn spp_emit_annotations(fv: i32) -> bool {
    var changed = false;
    if sp_is_probe_based { sp_not_ported("pseudo-probe-based sample profiles"); }
    let sp = dinfo_func_subprogram(fv);
    if sp < 0 {
        // getFunctionLoc: the warning
        if !flag_bool("no-warn-sample-unused", false) {
            write_stderr(str("warning: No debug information found in function ", val_name(fv), ": Function profile not used\n"));
        }
        return false;
    }
    if di_int(sp, "line") == 0 { return false; }
    var guids: u64[>..<] = [];
    if spo_prioritized { if spi_inline_hot_functions_with_priority(fv, guids) { changed = true; } }
    else { if spi_inline_hot_functions(fv, guids) { changed = true; } }
    spl_clear_function_data();
    if spl_compute_and_propagate(fv, guids) { changed = true; }
    if changed { spp_generate_md_prof(fv); }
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
    if sp_is_cs { sp_not_ported("CS profiles (SampleContextTracker)"); }
    spl_samples = sp_get_samples_for_name(spl_canonical_name(fv));
    if spl_samples < 0 {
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
    if sp_is_cs || sp_is_preinlined || sp_is_probe_based {
        sp_not_ported("CS / pre-inlined / pseudo-probe sample profiles");
    }
    // runOnModule
    psi_get(m);
    if psi_module_flag(m, "ProfileSummary") < 0 {
        sp_set_profile_summary(m);
        // PSI->refresh(): reads the summary only when it had none
        if !psi_has_summary { psi_compute(m); }
    }
    spl_build_symbol_map(m);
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
