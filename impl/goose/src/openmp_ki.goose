// AAKernelInfo: a port of KernelInfoState, AAKernelInfoFunction and AAKernelInfoCallSite of
// llvm/lib/Transforms/IPO/OpenMPOpt.cpp (initialize, updateImpl, updateReachingKernelEntries,
// updateParallelLevels, handleParallel60, the kernel environment setters, the virtual use and global variable
// simplification callbacks), with OpenMPIRBuilder::readThreadBoundsForKernel / readTeamBoundsForKernel of
// llvm/lib/Frontend/OpenMP/OMPIRBuilder.cpp. The manifest (SPMDization, the custom state machine) is in
// openmp_ki_manifest.goose.
//
// A KernelInfoState is a row of `kiss` (aas[i].x). Each BooleanStateWithSetVector is (assumed, known, a pool
// vector used as a SetVector).
import std;
import ir;
import irutil;
import calls;
import instinfo;
import gen_omp_kinds;
import attributor;
import attributor_query;
import attributor_aas;
import attributor_reach;
import attributor_misc;
import attributor_memory;
import attributor_pi;
import attributor_h2s;
import openmp_opt;
import openmp_ed;
import openmp_aas;

struct KIS {
    fix: bool,
    kp_a: bool, kp_k: bool, kp: i32,     // ReachedKnownParallelRegions (insert does not invalidate)
    up_a: bool, up_k: bool, up: i32,     // ReachedUnknownParallelRegions (insert invalidates)
    sp_a: bool, sp_k: bool, sp: i32,     // SPMDCompatibilityTracker (insert does not invalidate)
    init_cb: i32, env: i32, deinit_cb: i32,
    is_entry: bool,
    rk_a: bool, rk_k: bool, rk: i32,     // ReachingKernelEntries (insert does not invalidate)
    pl_a: bool, pl_k: bool, pl: i32,     // ParallelLevels (insert invalidates)
    nested: bool,
    guarded: i32,                        // AAKernelInfoFunction::GuardedInstructions
}
var kiss: KIS[>..];
fn ki_reset() { kiss.clear(); }

fn kis_new() -> i32 {
    let a = av_new(); let b = av_new(); let c = av_new(); let d = av_new(); let e = av_new(); let g = av_new();
    let k = kiss.len as i32;
    kiss.push(KIS { fix: false, kp_a: true, kp_k: false, kp: a, up_a: true, up_k: false, up: b, sp_a: true, sp_k: false, sp: c,
                    init_cb: -1, env: -1, deinit_cb: -1, is_entry: false, rk_a: true, rk_k: false, rk: d,
                    pl_a: true, pl_k: false, pl: e, nested: false, guarded: g });
    return k;
}
// a deep copy (the state of `src`, a fresh GuardedInstructions)
fn kis_copy(src: i32) -> i32 {
    let n = kis_new();
    kis_assign(n, src);
    return n;
}
// getState() = Other.getState()
fn kis_assign(dst: i32, src: i32) {
    let s = kiss[src];
    kiss[dst].fix = s.fix;
    kiss[dst].kp_a = s.kp_a; kiss[dst].kp_k = s.kp_k; av_copy(kiss[dst].kp, s.kp);
    kiss[dst].up_a = s.up_a; kiss[dst].up_k = s.up_k; av_copy(kiss[dst].up, s.up);
    kiss[dst].sp_a = s.sp_a; kiss[dst].sp_k = s.sp_k; av_copy(kiss[dst].sp, s.sp);
    kiss[dst].init_cb = s.init_cb; kiss[dst].env = s.env; kiss[dst].deinit_cb = s.deinit_cb;
    kiss[dst].is_entry = s.is_entry;
    kiss[dst].rk_a = s.rk_a; kiss[dst].rk_k = s.rk_k; av_copy(kiss[dst].rk, s.rk);
    kiss[dst].pl_a = s.pl_a; kiss[dst].pl_k = s.pl_k; av_copy(kiss[dst].pl, s.pl);
    kiss[dst].nested = s.nested;
}
fn av_eq(a: i32, b: i32) -> bool {
    if av_len(a) != av_len(b) { return false; }
    for k in av_len(a) { if av_get(a, k) != av_get(b, k) { return false; } }
    return true;
}
// KernelInfoState::operator==
fn kis_eq(x: i32, y: i32) -> bool {
    let a = kiss[x];
    let b = kiss[y];
    if a.sp_a != b.sp_a || a.sp_k != b.sp_k || !av_eq(a.sp, b.sp) { return false; }
    if a.kp_a != b.kp_a || a.kp_k != b.kp_k || !av_eq(a.kp, b.kp) { return false; }
    if a.up_a != b.up_a || a.up_k != b.up_k || !av_eq(a.up, b.up) { return false; }
    if a.rk_a != b.rk_a || a.rk_k != b.rk_k || !av_eq(a.rk, b.rk) { return false; }
    if a.pl_a != b.pl_a || a.pl_k != b.pl_k || !av_eq(a.pl, b.pl) { return false; }
    return a.nested == b.nested;
}
// KernelInfoState::operator^=
fn kis_clamp(d: i32, s: i32) {
    let r = kiss[s];
    if r.init_cb >= 0 {
        if kiss[d].init_cb >= 0 && kiss[d].init_cb != r.init_cb { omp_fail("a kernel that calls another kernel (LLVM: llvm_unreachable)"); }
        kiss[d].init_cb = r.init_cb;
    }
    if r.deinit_cb >= 0 {
        if kiss[d].deinit_cb >= 0 && kiss[d].deinit_cb != r.deinit_cb { omp_fail("a kernel that calls another kernel (LLVM: llvm_unreachable)"); }
        kiss[d].deinit_cb = r.deinit_cb;
    }
    if r.env >= 0 {
        if kiss[d].env >= 0 && kiss[d].env != r.env { omp_fail("a kernel that calls another kernel (LLVM: llvm_unreachable)"); }
        kiss[d].env = r.env;
    }
    if !r.sp_a { kiss[d].sp_a = kiss[d].sp_k; }
    for k in av_len(r.sp) { av_insert(kiss[d].sp, av_get(r.sp, k)); }
    if !r.kp_a { kiss[d].kp_a = kiss[d].kp_k; }
    for k in av_len(r.kp) { av_insert(kiss[d].kp, av_get(r.kp, k)); }
    if !r.up_a { kiss[d].up_a = kiss[d].up_k; }
    for k in av_len(r.up) { av_insert(kiss[d].up, av_get(r.up, k)); }
    if r.nested { kiss[d].nested = true; }
}
fn kis_pessimistic(k: i32) {
    kiss[k].fix = true;
    kiss[k].pl_a = kiss[k].pl_k;
    kiss[k].rk_a = kiss[k].rk_k;
    kiss[k].sp_a = kiss[k].sp_k;
    kiss[k].kp_a = kiss[k].kp_k;
    kiss[k].up_a = kiss[k].up_k;
    kiss[k].nested = true;
}
fn kis_optimistic(k: i32) {
    kiss[k].fix = true;
    kiss[k].pl_k = kiss[k].pl_a;
    kiss[k].rk_k = kiss[k].rk_a;
    kiss[k].sp_k = kiss[k].sp_a;
    kiss[k].kp_k = kiss[k].kp_a;
    kiss[k].up_k = kiss[k].up_a;
}
fn kis_may_contain_parallel_region(k: i32) -> bool { av_len(kiss[k].kp) > 0 || av_len(kiss[k].up) > 0 }
fn ki(i: i32) -> i32 { aas[i].x }
// SPMDCompatibilityTracker.insert / ReachedUnknownParallelRegions.insert (invalidates) / ParallelLevels
fn ki_sp_insert(i: i32, x: i32) { av_insert(kiss[ki(i)].sp, x as i64); }
fn ki_sp_pessimistic(i: i32) { kiss[ki(i)].sp_a = kiss[ki(i)].sp_k; }
fn ki_sp_optimistic(i: i32) { kiss[ki(i)].sp_k = kiss[ki(i)].sp_a; }
fn ki_sp_is_fix(i: i32) -> bool { kiss[ki(i)].sp_a == kiss[ki(i)].sp_k }
fn ki_up_insert(i: i32, x: i32) { kiss[ki(i)].up_a = kiss[ki(i)].up_k; av_insert(kiss[ki(i)].up, x as i64); }

fn ki_construct(i: i32) { aas[i].x = kis_new(); }
fn ki_is_fix(i: i32) -> bool { kiss[ki(i)].fix }

// The kernel environment setters (ConstantFoldInsertValueInstruction of the configuration field)
fn c_replace_element(agg: i32, k: i64, v: i32) -> i32 {
    let t = vals[agg].ty as i32;
    var els: i32[>..<] = [];
    let n = ty_count(t);
    for j in n { let e = c_aggregate_element(agg, j); els.push(e); }
    els[k] = v;
    return c_aggregate(t, els);
}
fn ki_set_config_field(i: i32, field: i64, v: i32) {
    let k = ki(i);
    let cfg = omp_kernel_env_config(kiss[k].env);
    kiss[k].env = c_replace_element(kiss[k].env, 0, c_replace_element(cfg, field, v));
}
fn ki_set_config_int(i: i32, field: i64, v: i64) {
    let old = omp_kernel_env_config_field(kiss[ki(i)].env, field);
    ki_set_config_field(i, field, c_int(vals[old].ty as i32, v));
}

// Function::getFnAttributeAsParsedInteger (StringRef::getAsInteger with radix 0)
fn omp_fn_attr_as_parsed_integer(f: i32, key: const u8[:], dflt: u64) -> u64 {
    let a = aset_find_str(fn_aset(f, 0), key);
    if a < 0 { return dflt; }
    let s = if attrs[a].sval >= 0 { sbytes(attrs[a].sval) } else { "" };
    var radix: u64 = 10;
    var b: i64 = 0;
    if s.len >= 2 && s[0] == '0' && (s[1] == 'x' || s[1] == 'X') { radix = 16; b = 2; }
    else if s.len >= 2 && s[0] == '0' && (s[1] == 'b' || s[1] == 'B') { radix = 2; b = 2; }
    else if s.len >= 2 && s[0] == '0' && (s[1] == 'o' || s[1] == 'O') { radix = 8; b = 2; }
    else if s.len >= 2 && s[0] == '0' { radix = 8; b = 1; }
    if b >= s.len { fatal(str("cannot parse integer attribute ", key)); }
    var r: u64 = 0;
    for k in b..s.len {
        let c = s[k];
        var d: u64 = 99;
        if c >= '0' && c <= '9' { d = (c - '0') as u64; }
        else if c >= 'a' && c <= 'z' { d = (c - 'a') as u64 + 10; }
        else if c >= 'A' && c <= 'Z' { d = (c - 'A') as u64 + 10; }
        if d >= radix { fatal(str("cannot parse integer attribute ", key)); }
        r = r * radix + d;
    }
    return r;
}

// GlobalVariableSimplificationCallbacks (gv -> the AAKernelInfoFunction) and VirtualUseCallbacks
// (value -> vector of (kind << 32 | aa))
var ki_gv_cbs: u32 = 0;
var ki_vu_cbs: u32 = 0;
let VU_CUSTOM_SM: i64 = 1;
let VU_HW_TID: i64 = 2;
let VU_SPMD_BARRIER: i64 = 3;
fn ki_callbacks_reset() { ki_gv_cbs = ah_new_map(); ki_vu_cbs = ah_new_map(); }
fn ki_register_virtual_use(r: i64, kind: i64, i: i32) {
    let d = omp_rfi_decl[r];
    if d < 0 { return; }
    var h = ah_get(ki_vu_cbs, d as u64, -1) as i32;
    if h < 0 { h = av_new(); ah_set(ki_vu_cbs, d as u64, h as i64); }
    av_push(h, (kind << 32) | (i as i64));
}
// the virtual use callbacks of v: false if one says no
fn ki_virtual_uses_ok(v: i32, q: i32) -> bool {
    if ki_vu_cbs == 0 { return true; }
    let h = ah_get(ki_vu_cbs, v as u64, -1) as i32;
    if h < 0 { return true; }
    for k in av_len(h) {
        let e = av_get(h, k);
        let kind = e >> 32;
        let i = (e & 0xFFFFFFFF) as i32;
        let s = kiss[ki(i)];
        var ok = false;
        if kind == VU_CUSTOM_SM { ok = s.sp_a || !s.kp_a; }
        else if kind == VU_HW_TID { ok = !s.sp_a; }
        else { ok = !s.sp_a || av_len(s.sp) == 0 || !kis_may_contain_parallel_region(ki(i)); }
        if !ok { return false; }
        if q >= 0 { atr_record_dependence(i, q, DEP_OPTIONAL); }
    }
    return true;
}
// KernelConfigurationSimplifyCB: -2 no callback, -1 nullptr, else the kernel environment
fn ki_gv_simplified_initializer(gv: i32, q: i32) -> i32 {
    if ki_gv_cbs == 0 { return -2; }
    let i = ah_get(ki_gv_cbs, gv as u64, -1) as i32;
    if i < 0 { return -2; }
    if !ki_is_fix(i) {
        if q < 0 { return -1; }
        atr_record_dependence(i, q, DEP_OPTIONAL);
    }
    return kiss[ki(i)].env;
}

// AAKernelInfoFunction::initialize
recursive fn ki_fn_initialize(i: i32) {
    let k = ki(i);
    let f = irp_anchor_scope(aas[i].pos);
    omp_foreach_use_in(OMPRTL___kmpc_target_init, f) { u, uf =>
        let cb = omp_call_if_regular_call_use(u, OMPRTL___kmpc_target_init);
        if cb < 0 || kiss[k].init_cb >= 0 { omp_fail("an unexpected use of __kmpc_target_init"); }
        kiss[k].init_cb = cb;
        false
    };
    omp_foreach_use_in(OMPRTL___kmpc_target_deinit, f) { u, uf =>
        let cb = omp_call_if_regular_call_use(u, OMPRTL___kmpc_target_deinit);
        if cb < 0 || kiss[k].deinit_cb >= 0 { omp_fail("an unexpected use of __kmpc_target_deinit"); }
        kiss[k].deinit_cb = cb;
        false
    };
    if kiss[k].init_cb < 0 || kiss[k].deinit_cb < 0 { return; }
    av_insert(kiss[k].rk, f as i64);
    kiss[k].is_entry = true;
    kiss[k].env = omp_kernel_env(kiss[k].init_cb);
    let gv = omp_kernel_env_gv(kiss[k].init_cb);
    ah_set(ki_gv_cbs, gv as u64, i as i64);
    let rts: i64[2] = [OMPRTL___kmpc_get_hardware_thread_id_in_block, OMPRTL___kmpc_barrier_simple_spmd];
    let can_spmd = omp_runtime_fns_available(rts[..]);
    let mode = cint_sext(omp_kernel_env_config_field(kiss[k].env, KE_EXEC_MODE));
    if (mode & OMP_TGT_EXEC_MODE_SPMD) != 0 { ki_sp_optimistic(i); }
    else if omp_disable_spmdization || !can_spmd { ki_sp_pessimistic(i); }
    else { ki_set_config_int(i, KE_EXEC_MODE, mode | OMP_TGT_EXEC_MODE_GENERIC_SPMD); }
    // readThreadBoundsForKernel / readTeamBoundsForKernel (no AMDGPU triples here)
    let tl = omp_fn_attr_as_parsed_integer(f, "omp_target_thread_limit", 0) as! i32;
    var max_threads = tl;
    if aset_find_str(fn_aset(f, 0), "nvvm.maxntid") >= 0 {
        let ub = omp_fn_attr_as_parsed_integer(f, "nvvm.maxntid", 0) as! i32;
        max_threads = if tl != 0 { if tl < ub { tl } else { ub } } else { ub };
    }
    if max_threads != 0 { ki_set_config_field(i, KE_MAX_THREADS, c_int(T_I32, max_threads as i64)); }
    let max_teams = omp_fn_attr_as_parsed_integer(f, "omp_target_num_teams", 0) as! i32;
    if max_teams != 0 { ki_set_config_field(i, KE_MAX_TEAMS, c_int(T_I32, max_teams as i64)); }
    ki_set_config_int(i, KE_MAY_USE_NESTED, if kiss[k].nested { 1 } else { 0 });
    if !omp_disable_state_machine_rewrite { ki_set_config_int(i, KE_USE_GENERIC_SM, 0); }
    if !func_is_decl(called_function(kiss[k].init_cb)) {
        ki_register_virtual_use(OMPRTL___kmpc_get_hardware_num_threads_in_block, VU_CUSTOM_SM, i);
        ki_register_virtual_use(OMPRTL___kmpc_get_warp_size, VU_CUSTOM_SM, i);
        ki_register_virtual_use(OMPRTL___kmpc_barrier_simple_generic, VU_CUSTOM_SM, i);
        ki_register_virtual_use(OMPRTL___kmpc_kernel_parallel, VU_CUSTOM_SM, i);
        ki_register_virtual_use(OMPRTL___kmpc_kernel_end_parallel, VU_CUSTOM_SM, i);
    }
    if ki_sp_is_fix(i) { return; }
    ki_register_virtual_use(OMPRTL___kmpc_get_hardware_thread_id_in_block, VU_HW_TID, i);
    ki_register_virtual_use(OMPRTL___kmpc_barrier_simple_spmd, VU_SPMD_BARRIER, i);
}

// AAKernelInfoFunction::updateImpl with UpdateKernelEnvCRAII
recursive fn ki_fn_update(i: i32) -> bool {
    let before = kis_copy(ki(i));
    ki_fn_update_impl(i);
    // ~UpdateKernelEnvCRAII (isValidState() is always true)
    let k = ki(i);
    if kiss[k].env >= 0 {
        let existing = omp_kernel_env(kiss[k].init_cb);
        if !kiss[k].kp_a { ki_set_config_field(i, KE_USE_GENERIC_SM, omp_kernel_env_config_field(existing, KE_USE_GENERIC_SM)); }
        if !kiss[k].sp_a { ki_set_config_field(i, KE_EXEC_MODE, omp_kernel_env_config_field(existing, KE_EXEC_MODE)); }
        ki_set_config_int(i, KE_MAY_USE_NESTED, if kiss[k].nested { 1 } else { 0 });
    }
    return !kis_eq(before, ki(i));
}
recursive fn ki_fn_update_impl(i: i32) {
    let k = ki(i);
    var uai_rw = false;
    if !ki_sp_is_fix(i) {
        let ok = atr_check_rw_insts(i, uai_rw) { x =>
            var need_guard = true;
            if is_callbase(x) || !inst_may_write_memory(x) { need_guard = false; }
            else if iop(x) == OP_STORE {
                let uo = atr_get_aa(AAK_UNDERLYING_OBJECTS, irp_value(op(x, 1)), i, DEP_OPTIONAL);
                let hs = atr_get_aa(AAK_HEAP_TO_STACK, irp_function(inst_func(x)), i, DEP_OPTIONAL);
                if uo >= 0 {
                    let objs = av_new();
                    uo_objects(uo, false, objs);
                    var all = true;
                    for j in av_len(objs) {
                        let obj = av_geti(objs, j);
                        if atr_is_assumed_thread_local_object(obj, i) { continue; }
                        if is_inst(obj) && is_callbase(obj) && hs >= 0 && h2s_is_assumed_heap_to_stack(hs, obj) { continue; }
                        all = false;
                        break;
                    }
                    if all { need_guard = false; }
                }
            }
            if need_guard { ki_sp_insert(i, x); }
            true
        };
        if !ok { ki_sp_pessimistic(i); }
    }
    var uai_rk = false;
    if !kiss[k].is_entry {
        ki_update_parallel_levels(i);
        var all_known = true;
        ki_update_reaching_kernel_entries(i, all_known);
        uai_rk = !all_known;
        if av_len(kiss[k].sp) > 0 {
            if !kiss[k].pl_a { ki_sp_pessimistic(i); }
            else if !kiss[k].rk_a { ki_sp_pessimistic(i); }
            else {
                var nspmd: i64 = 0;
                var ngeneric: i64 = 0;
                let rk = av_dup(kiss[k].rk);
                for j in av_len(rk) {
                    let cb = atr_get_aa(AAK_KERNEL_INFO, irp_function(av_geti(rk, j)), i, DEP_OPTIONAL);
                    if cb >= 0 && kiss[ki(cb)].sp_a { nspmd += 1; } else { ngeneric += 1; }
                    if cb < 0 || !ki_sp_is_fix(cb) { uai_rk = true; }
                }
                if nspmd != 0 && ngeneric != 0 { ki_sp_pessimistic(i); }
            }
        }
    }
    var all_pr_fixed = true;
    var all_sp_fixed = true;
    var uai_cc = false;
    let ok = atr_check_call_like(i, uai_cc, false, false) { x =>
        var good = false;
        let cb = atr_get_aa(AAK_KERNEL_INFO, irp_cs_function(x), i, DEP_OPTIONAL);
        if cb >= 0 {
            kis_clamp(ki(i), ki(cb));
            if !ki_sp_is_fix(cb) { all_sp_fixed = false; }
            let c = kiss[ki(cb)];
            if c.kp_a != c.kp_k { all_pr_fixed = false; }
            if c.up_a != c.up_k { all_pr_fixed = false; }
            good = true;
        }
        good
    };
    if !ok { kis_pessimistic(ki(i)); return; }
    if !uai_cc && all_pr_fixed {
        kiss[k].kp_k = kiss[k].kp_a;
        kiss[k].up_k = kiss[k].up_a;
    }
    if !uai_rw && !uai_cc && !uai_rk && all_sp_fixed { ki_sp_optimistic(i); }
}
// updateReachingKernelEntries
recursive fn ki_update_reaching_kernel_entries(i: i32, all_known: bool&) {
    let ok = atr_check_call_sites(i, true, all_known) { acs =>
        let caller = inst_func(acs.cb);
        let ca = atr_get_aa(AAK_KERNEL_INFO, irp_function(caller), i, DEP_REQUIRED);
        let k = ki(i);
        if ca >= 0 && kiss[ki(ca)].rk_a {
            let r = kiss[ki(ca)];
            for j in av_len(r.rk) { av_insert(kiss[k].rk, av_get(r.rk, j)); }
        } else {
            kiss[k].rk_a = kiss[k].rk_k;
        }
        true
    };
    if !ok { kiss[ki(i)].rk_a = kiss[ki(i)].rk_k; }
}
// updateParallelLevels
recursive fn ki_update_parallel_levels(i: i32) {
    let p60 = omp_rfi_decl[OMPRTL___kmpc_parallel_60];
    var all_known = true;
    let ok = atr_check_call_sites(i, true, all_known) { acs =>
        let caller = inst_func(acs.cb);
        let ca = atr_get_aa(AAK_KERNEL_INFO, irp_function(caller), -1, DEP_REQUIRED);
        let k = ki(i);
        if ca >= 0 && kiss[ki(ca)].pl_a {
            if caller == p60 { kiss[k].pl_a = kiss[k].pl_k; }
            else {
                let r = kiss[ki(ca)];
                if !r.pl_a { kiss[k].pl_a = kiss[k].pl_k; }
                for j in av_len(r.pl) { av_insert(kiss[k].pl, av_get(r.pl, j)); }
            }
        } else {
            kiss[k].pl_a = kiss[k].pl_k;
        }
        true
    };
    if !ok { kiss[ki(i)].pl_a = kiss[ki(i)].pl_k; }
}

// AAKernelInfoCallSite::initialize
fn omp_rtf_of(f: i32) -> i64 { if f < 0 { return -1; } return ah_get(omp_rtf_id, f as u64, 0) - 1; }
recursive fn ki_cs_initialize(i: i32) {
    let cb = irp_assoc_value(aas[i].pos);
    let asi = atr_get_aa(AAK_ASSUMPTION_INFO, irp_cs_function(cb), i, DEP_OPTIONAL);
    if asi >= 0 && asi_has_assumption(asi, "ompx_spmd_amenable") { kis_optimistic(ki(i)); return; }
    if !inst_may_write_memory(cb) || call_iid(cb) != 0 { kis_optimistic(ki(i)); return; }
    let ace = atr_get_aa(AAK_CALL_EDGES, aas[i].pos, i, DEP_OPTIONAL);
    if ace < 0 || !aa_is_valid(ace) || ce_has_unknown_callee(ace) {
        ki_cs_init_check_callee(i, cb, asi, irp_assoc_fn(aas[i].pos), 1);
        return;
    }
    let edges = av_dup(aas[ace].h0);
    for j in av_len(edges) {
        ki_cs_init_check_callee(i, cb, asi, av_geti(edges, j), av_len(edges));
        if ki_is_fix(i) { break; }
    }
}
recursive fn ki_cs_init_check_callee(i: i32, cb: i32, asi: i32, callee: i32, ncallees: i64) {
    let rf = omp_rtf_of(callee);
    if rf < 0 {
        if callee < 0 || !atr_is_ipo_amendable(callee) {
            if asi < 0 || !(asi_has_assumption(asi, "omp_no_openmp") || asi_has_assumption(asi, "omp_no_parallelism")) { ki_up_insert(i, cb); }
            if !ki_sp_is_fix(i) { ki_sp_pessimistic(i); ki_sp_insert(i, cb); }
            kis_optimistic(ki(i));
        }
        return;
    }
    if ncallees > 1 { kis_pessimistic(ki(i)); return; }
    if rf == OMPRTL___kmpc_is_spmd_exec_mode || rf == OMPRTL___kmpc_distribute_static_fini || rf == OMPRTL___kmpc_for_static_fini ||
       rf == OMPRTL___kmpc_global_thread_num || rf == OMPRTL___kmpc_get_hardware_num_threads_in_block || rf == OMPRTL___kmpc_get_hardware_num_blocks ||
       rf == OMPRTL___kmpc_single || rf == OMPRTL___kmpc_end_single || rf == OMPRTL___kmpc_master || rf == OMPRTL___kmpc_end_master ||
       rf == OMPRTL___kmpc_barrier || rf == OMPRTL___kmpc_nvptx_parallel_reduce_nowait_v2 || rf == OMPRTL___kmpc_gpu_xteam_reduce_nowait ||
       rf == OMPRTL___kmpc_error || rf == OMPRTL___kmpc_flush || rf == OMPRTL___kmpc_get_hardware_thread_id_in_block || rf == OMPRTL___kmpc_get_warp_size ||
       rf == OMPRTL_omp_get_thread_num || rf == OMPRTL_omp_get_num_threads || rf == OMPRTL_omp_get_max_threads || rf == OMPRTL_omp_in_parallel ||
       rf == OMPRTL_omp_get_dynamic || rf == OMPRTL_omp_get_cancellation || rf == OMPRTL_omp_get_nested || rf == OMPRTL_omp_get_schedule ||
       rf == OMPRTL_omp_get_thread_limit || rf == OMPRTL_omp_get_supported_active_levels || rf == OMPRTL_omp_get_max_active_levels ||
       rf == OMPRTL_omp_get_level || rf == OMPRTL_omp_get_ancestor_thread_num || rf == OMPRTL_omp_get_team_size || rf == OMPRTL_omp_get_active_level ||
       rf == OMPRTL_omp_in_final || rf == OMPRTL_omp_get_proc_bind || rf == OMPRTL_omp_get_num_places || rf == OMPRTL_omp_get_num_procs ||
       rf == OMPRTL_omp_get_place_proc_ids || rf == OMPRTL_omp_get_place_num || rf == OMPRTL_omp_get_partition_num_places ||
       rf == OMPRTL_omp_get_partition_place_nums || rf == OMPRTL_omp_get_wtime {
    } else if rf == OMPRTL___kmpc_distribute_static_init_4 || rf == OMPRTL___kmpc_distribute_static_init_4u ||
              rf == OMPRTL___kmpc_distribute_static_init_8 || rf == OMPRTL___kmpc_distribute_static_init_8u ||
              rf == OMPRTL___kmpc_for_static_init_4 || rf == OMPRTL___kmpc_for_static_init_4u ||
              rf == OMPRTL___kmpc_for_static_init_8 || rf == OMPRTL___kmpc_for_static_init_8u {
        let st = cb_arg(cb, 2);
        let sv: u64 = if vals[st].kind == VK_CINT { cint_lo(st) } else { 0 };
        if !(sv == 33 || sv == 34 || sv == 91 || sv == 92) { ki_sp_pessimistic(i); ki_sp_insert(i, cb); }
    } else if rf == OMPRTL___kmpc_target_init {
        kiss[ki(i)].init_cb = cb;
    } else if rf == OMPRTL___kmpc_target_deinit {
        kiss[ki(i)].deinit_cb = cb;
    } else if rf == OMPRTL___kmpc_parallel_60 {
        if !ki_handle_parallel60(i, cb) { kis_pessimistic(ki(i)); }
        return;
    } else if rf == OMPRTL___kmpc_omp_task {
        ki_sp_pessimistic(i); ki_sp_insert(i, cb); ki_up_insert(i, cb);
    } else if rf == OMPRTL___kmpc_alloc_shared || rf == OMPRTL___kmpc_free_shared {
        return;
    } else if rf == OMPRTL___kmpc_distribute_static_loop_4 || rf == OMPRTL___kmpc_distribute_static_loop_4u ||
              rf == OMPRTL___kmpc_distribute_static_loop_8 || rf == OMPRTL___kmpc_distribute_static_loop_8u ||
              rf == OMPRTL___kmpc_distribute_for_static_loop_4 || rf == OMPRTL___kmpc_distribute_for_static_loop_4u ||
              rf == OMPRTL___kmpc_distribute_for_static_loop_8 || rf == OMPRTL___kmpc_distribute_for_static_loop_8u ||
              rf == OMPRTL___kmpc_for_static_loop_4 || rf == OMPRTL___kmpc_for_static_loop_4u ||
              rf == OMPRTL___kmpc_for_static_loop_8 || rf == OMPRTL___kmpc_for_static_loop_8u {
        ki_up_insert(i, cb); ki_sp_pessimistic(i); ki_sp_insert(i, cb);
    } else {
        ki_sp_pessimistic(i); ki_sp_insert(i, cb);
    }
    kis_optimistic(ki(i));
}
// handleParallel60
recursive fn ki_handle_parallel60(i: i32, cb: i32) -> bool {
    let argno: i64 = if kiss[ki(i)].sp_a { 5 } else { 6 };
    let pr = atr_strip_pointer_casts(cb_arg(cb, argno));
    if vals[pr].kind != VK_FUNC { return false; }
    av_insert(kiss[ki(i)].kp, cb as i64);
    let fa = atr_get_aa(AAK_KERNEL_INFO, irp_function(pr), i, DEP_OPTIONAL);
    var n = fa < 0;
    if !n {
        let s = kiss[ki(fa)];
        n = av_len(s.kp) > 0 || !s.kp_a || !s.up_a || av_len(s.up) > 0;
    }
    if n { kiss[ki(i)].nested = true; }
    return true;
}
// AAKernelInfoCallSite::updateImpl
recursive fn ki_cs_update(i: i32) -> bool {
    let before = kis_copy(ki(i));
    let cb = irp_assoc_value(aas[i].pos);
    let ace = atr_get_aa(AAK_CALL_EDGES, aas[i].pos, i, DEP_OPTIONAL);
    if ace < 0 || !aa_is_valid(ace) || ce_has_unknown_callee(ace) {
        let f = irp_assoc_fn(aas[i].pos);
        if f >= 0 { ki_cs_update_check_callee(i, cb, f, 1); }
    } else {
        let edges = av_dup(aas[ace].h0);
        for j in av_len(edges) {
            ki_cs_update_check_callee(i, cb, av_geti(edges, j), av_len(edges));
            if ki_is_fix(i) { break; }
        }
    }
    return !kis_eq(before, ki(i));
}
recursive fn ki_cs_update_check_callee(i: i32, cb: i32, f: i32, ncallees: i64) {
    let rf = omp_rtf_of(f);
    if rf < 0 {
        let fa = atr_get_aa(AAK_KERNEL_INFO, irp_function(f), i, DEP_REQUIRED);
        if fa < 0 { kis_pessimistic(ki(i)); return; }
        if kis_eq(ki(i), ki(fa)) { return; }
        kis_assign(ki(i), ki(fa));
        return;
    }
    if ncallees > 1 { kis_pessimistic(ki(i)); return; }
    if rf == OMPRTL___kmpc_parallel_60 {
        if !ki_handle_parallel60(i, cb) { kis_pessimistic(ki(i)); }
        return;
    }
    let caller = inst_func(cb);
    let hs = atr_get_aa(AAK_HEAP_TO_STACK, irp_function(caller), i, DEP_OPTIONAL);
    let hsh = atr_get_aa(AAK_HEAP_TO_SHARED, irp_function(caller), i, DEP_OPTIONAL);
    if rf == OMPRTL___kmpc_alloc_shared {
        if (hs < 0 || !h2s_is_assumed_heap_to_stack(hs, cb)) && (hsh < 0 || !hsh_is_assumed_heap_to_shared(hsh, cb)) { ki_sp_insert(i, cb); }
    } else if rf == OMPRTL___kmpc_free_shared {
        if (hs < 0 || !h2s_is_assumed_removed_free(hs, cb)) && (hsh < 0 || !hsh_is_assumed_removed_free(hsh, cb)) { ki_sp_insert(i, cb); }
    } else {
        ki_sp_pessimistic(i); ki_sp_insert(i, cb);
    }
}

// ---------------------------------------------------------------------------------------------
// AAFoldRuntimeCallCallSiteReturned: u0 = SimplifiedValue (OV_NOVAL: std::nullopt, -1: nullptr), u1 = RFKind

fn frc_val(i: i32) -> i32 { aas[i].u0 as i64 as i32 }
fn frc_set(i: i32, v: i32) { aas[i].u0 = v as i64 as u64; }
fn frc_construct(i: i32) { frc_set(i, OV_NOVAL); }
fn frc_pessimistic(i: i32) -> bool { frc_set(i, -1); aas[i].s = bs_pessimistic(aas[i].s); return true; }
fn frc_initialize(i: i32) {
    if omp_disable_folding { frc_pessimistic(i); }
    let rf = omp_rtf_of(irp_assoc_fn(aas[i].pos));
    if rf < 0 { fatal("internal: openmp-opt: AAFoldRuntimeCall of an unknown runtime function"); }
    aas[i].u1 = rf as u64;
    atr_register_simplification_callback(irp_cs_returned(irp_assoc_value(aas[i].pos)), SCB_FOLD_RUNTIME_CALL, i);
}
// the simplification callback
fn frc_simplified(i: i32, q: i32, uai: bool&) -> i32 {
    if !bs_is_fix(aas[i].s) {
        uai = true;
        if q >= 0 { atr_record_dependence(i, q, DEP_OPTIONAL); }
    }
    return frc_val(i);
}
recursive fn frc_update(i: i32) -> bool {
    let rf = aas[i].u1 as i64;
    if rf == OMPRTL___kmpc_is_spmd_exec_mode { return frc_fold_spmd_or_level(i, false); }
    if rf == OMPRTL___kmpc_parallel_level { return frc_fold_spmd_or_level(i, true); }
    if rf == OMPRTL___kmpc_get_hardware_num_threads_in_block { return frc_fold_kernel_fn_attribute(i, "omp_target_thread_limit"); }
    if rf == OMPRTL___kmpc_get_hardware_num_blocks { return frc_fold_kernel_fn_attribute(i, "omp_target_num_teams"); }
    fatal("internal: openmp-opt: unhandled OpenMP runtime function");
    return false;
}
// foldIsSPMDExecMode / foldParallelLevel
recursive fn frc_fold_spmd_or_level(i: i32, level: bool) -> bool {
    let before = frc_val(i);
    let ca = atr_get_aa(AAK_KERNEL_INFO, irp_function(irp_anchor_scope(aas[i].pos)), i, DEP_REQUIRED);
    if ca < 0 || !kiss[ki(ca)].rk_a { return frc_pessimistic(i); }
    if level {
        if !kiss[ki(ca)].pl_a { return frc_pessimistic(i); }
        if av_len(kiss[ki(ca)].rk) == 0 { return false; }
    }
    var spmd: i64 = 0;
    var generic: i64 = 0;
    let rk = av_dup(kiss[ki(ca)].rk);
    for j in av_len(rk) {
        let a = atr_get_aa(AAK_KERNEL_INFO, irp_function(av_geti(rk, j)), i, DEP_REQUIRED);
        if level {
            if a < 0 || !kiss[ki(a)].sp_a { return frc_pessimistic(i); }
        } else {
            if a < 0 { frc_set(i, -1); return frc_pessimistic(i); }
        }
        if kiss[ki(a)].sp_a { spmd += 1; } else { generic += 1; }
    }
    if spmd > 0 && generic > 0 { return frc_pessimistic(i); }
    if spmd > 0 { frc_set(i, c_int(T_I8, 1)); }
    else if generic > 0 || level { frc_set(i, c_int(T_I8, 0)); }
    return frc_val(i) != before;
}
// foldKernelFnAttribute
recursive fn frc_fold_kernel_fn_attribute(i: i32, attr: const u8[:]) -> bool {
    var cur: i32 = -1;
    let before = frc_val(i);
    let ca = atr_get_aa(AAK_KERNEL_INFO, irp_function(irp_anchor_scope(aas[i].pos)), i, DEP_REQUIRED);
    if ca < 0 || !kiss[ki(ca)].rk_a { return frc_pessimistic(i); }
    let rk = kiss[ki(ca)].rk;
    for j in av_len(rk) {
        let nv = omp_fn_attr_as_parsed_integer(av_geti(rk, j), attr, 0xFFFFFFFFFFFFFFFF) as! i32;
        if nv == -1 || (cur != -1 && cur != nv) { return frc_pessimistic(i); }
        cur = nv;
    }
    if cur != -1 { frc_set(i, c_int(T_I32, cur as i64)); }
    return frc_val(i) != before;
}
fn frc_manifest(i: i32) -> bool {
    let v = frc_val(i);
    if v < 0 { return false; }
    let x = irp_ctx_i(aas[i].pos);
    atr_change_after_manifest(irp_inst(x), v, true);
    atr_delete_inst_after_manifest(x);
    return true;
}
