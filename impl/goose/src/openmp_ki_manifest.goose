// AAKernelInfoFunction::manifest: a port of its part of llvm/lib/Transforms/IPO/OpenMPOpt.cpp (manifest,
// changeToSPMDMode, insertInstructionGuardsHelper, forceSingleThreadPerWorkgroupHelper, buildCustomStateMachine,
// sanitizeForGlobalName), with OpenMPIRBuilder::getOrCreateSrcLocStr(DebugLoc) of
// llvm/lib/Frontend/OpenMP/OMPIRBuilder.cpp.
import std;
import ir;
import irutil;
import calls;
import instinfo;
import datalayout;
import dinfo;
import mem2reg;
import ipo_globals;
import gen_omp_kinds;
import remarks;
import attributor;
import attributor_query;
import attributor_aas;
import attributor_cleanup;
import openmp_opt;
import openmp_ed;
import openmp_ki;

// getOrCreateSrcLocStr(DebugLoc DL, SrcLocStrSize, F)
fn omp_get_or_create_src_loc_str_dl(dl: i32, f: i32) -> i32, i64 {
    if dl < 0 { let c, n = omp_get_or_create_default_src_loc_str(); return c, n; }
    let scope = di_slot(dl, "scope");
    let file = di_scope_file(scope);
    var fname: u8[>..] = [];
    if file >= 0 { fname.append(di_str(file, "filename")); }
    if fname.len == 0 { let mid = modules[omp_m].module_id; if mid >= 0 { fname.append(sbytes(mid)); } }
    let sp = di_scope_subprogram(scope);
    var func: u8[>..] = [];
    if sp >= 0 { func.append(di_str(sp, "name")); }
    if func.len == 0 && f >= 0 { func.append(val_name(f)); }
    var s: u8[>..] = [];
    s.append(";");
    s.append(fname);
    s.append(";");
    s.append(func);
    s.append(";");
    format(s, di_int(dl, "line"));
    s.append(";");
    format(s, di_int(dl, "column"));
    s.append(";;");
    let c, n = omp_get_or_create_src_loc_str(s);
    return c, n;
}

fn omp_set_dl(x: i32, dl: i32) { if dl >= 0 { inst_set_md(x, MDK_DBG, dl); } }
fn omp_abi_align(t: i32) -> u8 { (log2_exact(dl_align(t, true)) + 1) as u8 }
fn omp_pref_align(t: i32) -> u8 { (log2_exact(dl_align(t, false)) + 1) as u8 }
// a call of `callee` (type fty) appended to bb or inserted before `before` (no head bit)
fn omp_new_call(fty: i32, callee: i32, args: const i32[:]) -> i32 {
    var opsv: i32[>..<] = [];
    for a in args { opsv.push(a); }
    opsv.push(callee);
    let c = create_inst(OP_CALL, ty_fn_ret(fty), opsv);
    insts[inst_of(c)].ty2 = fty;
    return c;
}
fn omp_icmp(pred: u8, a: i32, b: i32) -> i32 {
    let c = create_inst(OP_ICMP, T_I1, [a, b]);
    insts[inst_of(c)].pred = pred;
    return c;
}
fn omp_append_named(bb: i32, x: i32, name: const u8[:]) -> i32 { block_append_inst(bb, x); if name.len > 0 { set_name(x, name); } return x; }
// BasicBlock::Create(Ctx, Name, F, InsertBefore)
fn omp_create_block_before(f: i32, before: i32, name: const u8[:]) -> i32 { create_block_after(f, block_prev(before), name) }
// llvm::SplitBlock(Old, SplitPt, nullptr DT / LI / MSSAU, Name): skips PHIs and EH pads
fn omp_split_block(old: i32, at0: i32, name: const u8[:]) -> i32 {
    var at = at0;
    while iop(at) == OP_PHI || inst_is_eh_pad(at) { at = inst_next(at); }
    return split_block(old, at, name);
}
// sanitizeForGlobalName
fn omp_sanitize_for_global_name(s: const u8[:], out: u8[>..]&) {
    for c in s {
        let ok = (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || (c >= '0' && c <= '9') || c == '_';
        out.push(if ok { c } else { '.' });
    }
}

// AAKernelInfoFunction::manifest
recursive fn ki_manifest(i: i32) -> bool {
    if aas[i].pk != IPK_FUNCTION { return false; }
    let k = ki(i);
    if kiss[k].init_cb < 0 || kiss[k].deinit_cb < 0 { return false; }
    var changed = false;
    var built = true;
    if !ki_change_to_spmd_mode(i, changed) {
        if !func_is_decl(called_function(kiss[k].init_cb)) { built = ki_build_custom_state_machine(i, changed); }
        else { built = false; }
    }
    let existing = omp_kernel_env(kiss[k].init_cb);
    let old_use_generic = omp_kernel_env_config_field(existing, KE_USE_GENERIC_SM);
    if !built { ki_set_config_field(i, KE_USE_GENERIC_SM, old_use_generic); }
    let gv = omp_kernel_env_gv(kiss[k].init_cb);
    if op(gv, 0) != kiss[k].env { ig_set_initializer(gv, kiss[k].env); changed = true; }
    return changed;
}

// changeToSPMDMode
recursive fn ki_change_to_spmd_mode(i: i32, changed: bool&) -> bool {
    let k = ki(i);
    if !kiss[k].sp_a {
        if rm_enabled(RK_ANALYSIS, "openmp-opt") {
            for j in av_len(kiss[k].sp) {
                let x = av_geti(kiss[k].sp, j);
                if is_callbase(x) && omp_is_rtl_function(called_function(x)) { continue; }
                omp_remark(RK_ANALYSIS);
            }
        }
        return false;
    }
    let mode = cint_sext(omp_kernel_env_config_field(omp_kernel_env(kiss[k].init_cb), KE_EXEC_MODE));
    if mode != OMP_TGT_EXEC_MODE_GENERIC { return true; }
    changed = true;
    if kis_may_contain_parallel_region(k) { ki_insert_instruction_guards(i); }
    else { ki_force_single_thread_per_workgroup(i); }
    ki_set_config_int(i, KE_EXEC_MODE, mode | OMP_TGT_EXEC_MODE_GENERIC_SPMD);
    omp_remark(RK_PASSED);
    return true;
}

// forceSingleThreadPerWorkgroupHelper
fn ki_force_single_thread_per_workgroup(i: i32) {
    let k = ki(i);
    let init_cb = kiss[k].init_cb;
    let kernel = irp_assoc_fn(aas[i].pos);
    let init_bb = inst_parent(init_cb);
    let user_bb = split_block(init_bb, inst_next(init_cb), "main.thread.user_code");
    let ret_bb = omp_create_block_before(kernel, user_bb, "exit.threads");
    atr_register_manifest_added_block(init_bb);
    atr_register_manifest_added_block(user_bb);
    atr_register_manifest_added_block(ret_bb);
    let dl = inst_get_md(init_cb, MDK_DBG);
    let r = create_inst(OP_RET, T_VOID, []);
    block_append_inst(ret_bb, r);
    omp_set_dl(r, dl);
    inst_erase_from_parent(block_terminator(init_bb));
    let fty, fnv = omp_get_or_create_runtime_function(OMPRTL___kmpc_get_hardware_thread_id_in_block);
    let tid = omp_append_named(init_bb, omp_new_call(fty, fnv, []), "thread_id.in.block");
    omp_set_calling_convention(fnv, tid);
    omp_set_dl(tid, dl);
    let is_main = omp_append_named(init_bb, omp_icmp(33, tid, c_int(vals[tid].ty as i32, 0)), "thread.is_main");
    omp_set_dl(is_main, dl);
    block_append_inst(init_bb, create_inst(OP_CONDBR, T_VOID, [is_main, ret_bb, user_bb]));
}

// insertInstructionGuardsHelper
recursive fn ki_insert_instruction_guards(i: i32) {
    let k = ki(i);
    let sp = av_dup(kiss[k].sp);
    let visited = av_new();
    for j in av_len(sp) {
        let gi = av_geti(sp, j);
        let bb = inst_parent(gi);
        if !av_insert(visited, bb as i64) { continue; }
        let reorders = av_new();
        var last: i32 = -1;
        var ip = inst_prev(block_last(bb));
        while ip >= 0 {
            let x = ip;
            ip = inst_prev(ip);
            if !inst_may_have_side_effects(x) && !inst_may_read_memory(x) { continue; }
            if omp_call_if_regular_call(x, OMPRTL___kmpc_alloc_shared) >= 0 { continue; }
            if first_use(x) >= 0 || !av_has(kiss[k].sp, x as i64) { last = -1; continue; }
            if last >= 0 { av_push(reorders, x as i64); av_push(reorders, last as i64); }
            last = x;
        }
        for r in av_len(reorders) / 2 { inst_move_before(av_geti(reorders, 2 * r), av_geti(reorders, 2 * r + 1)); }
    }
    let regions = av_new();
    for j in av_len(sp) {
        let gi = av_geti(sp, j);
        let bb = inst_parent(gi);
        let ca = atr_lookup(AAK_KERNEL_INFO, irp_function(inst_func(gi)), -1, DEP_NONE, true);
        if ca < 0 { fatal("internal: openmp-opt: expected a callee AAKernelInfo"); }
        let guarded = kiss[ki(ca)].guarded;
        if av_has(guarded, gi as i64) { continue; }
        var start: i32 = -1;
        var end: i32 = -1;
        var x = block_first(bb);
        while x >= 0 {
            if av_has(kiss[k].sp, x as i64) {
                av_insert(guarded, x as i64);
                if start >= 0 { end = x; } else { start = x; end = x; }
            } else if start >= 0 {
                av_push(regions, start as i64);
                av_push(regions, end as i64);
                start = -1;
                end = -1;
            }
            x = inst_next(x);
        }
    }
    for r in av_len(regions) / 2 { ki_create_guarded_region(av_geti(regions, 2 * r), av_geti(regions, 2 * r + 1)); }
}

// CreateGuardedRegion
fn ki_create_guarded_region(start_i: i32, end_i: i32) {
    let parent_bb = inst_parent(start_i);
    let end_bb = omp_split_block(parent_bb, inst_next(end_i), "region.guarded.end");
    let barrier_bb = omp_split_block(end_bb, first_insertion_pt(end_bb), "region.barrier");
    let exit_bb = omp_split_block(barrier_bb, first_insertion_pt(barrier_bb), "region.exit");
    let start_bb = omp_split_block(parent_bb, start_i, "region.guarded");
    let check_bb = omp_split_block(parent_bb, block_terminator(parent_bb), "region.check.tid");
    atr_register_manifest_added_block(end_bb);
    atr_register_manifest_added_block(barrier_bb);
    atr_register_manifest_added_block(exit_bb);
    atr_register_manifest_added_block(start_bb);
    atr_register_manifest_added_block(check_bb);
    var broadcast = false;
    var x = block_first(start_bb);
    while x >= 0 {
        let outside = av_new();
        var u = first_use(x);
        while u >= 0 { if inst_parent(uses[u].user) != start_bb { av_push(outside, u as i64); } u = use_next(u); }
        if av_len(outside) > 0 {
            broadcast = true;
            let t = vals[x].ty as i32;
            let sm = ig_new_gvar(omp_m, t, false, LK_INTERNAL, c_undef(t), 0, 3);
            module_append_global(sm);
            var raw: u8[>..] = [];
            raw.append(val_name(x));
            raw.append(".guarded.output.alloc");
            var nm: u8[>..] = [];
            omp_sanitize_for_global_name(raw, nm);
            set_name(sm, nm);
            let st = create_inst(OP_STORE, T_VOID, [x, sm]);
            insts[inst_of(st)].align = omp_abi_align(t);
            inst_insert_before(st, block_terminator(end_bb));
            let ld = create_inst(OP_LOAD, t, [sm]);
            insts[inst_of(ld)].align = omp_abi_align(t);
            inst_insert_before(ld, block_terminator(barrier_bb));
            var ln: u8[>..] = [];
            ln.append(val_name(x));
            ln.append(".guarded.output.load");
            set_name(ld, ln);
            for j in av_len(outside) { atr_change_use_after_manifest(av_geti(outside, j), ld); }
        }
        x = inst_next(x);
    }
    let pterm = block_terminator(parent_bb);
    let dl = inst_get_md(pterm, MDK_DBG);
    inst_erase_from_parent(pterm);
    let src, size = omp_get_or_create_src_loc_str_dl(dl, block_func(parent_bb));
    let ident = omp_get_or_create_ident(src, size, 0, 0);
    let br = create_inst(OP_BR, T_VOID, [check_bb]);
    block_append_inst(parent_bb, br);
    omp_set_dl(br, dl);
    inst_erase_from_parent(block_terminator(check_bb));
    let tty, tfn = omp_get_or_create_runtime_function(OMPRTL___kmpc_get_hardware_thread_id_in_block);
    let tid = omp_new_call(tty, tfn, []);
    block_append_inst(check_bb, tid);
    omp_set_dl(tid, dl);
    omp_set_calling_convention(tfn, tid);
    let chk = omp_icmp(32, tid, c_int(vals[tid].ty as i32, 0));
    block_append_inst(check_bb, chk);
    omp_set_dl(chk, dl);
    let cbr = create_inst(OP_CONDBR, T_VOID, [chk, start_bb, barrier_bb]);
    block_append_inst(check_bb, cbr);
    omp_set_dl(cbr, dl);
    let bty, bfn = omp_get_or_create_runtime_function(OMPRTL___kmpc_barrier_simple_spmd);
    let b1 = omp_new_call(bty, bfn, [ident, tid]);
    let fip = first_insertion_pt(barrier_bb);
    if fip >= 0 { inst_insert_before_head(b1, fip); } else { block_append_inst(barrier_bb, b1); }
    omp_set_dl(b1, dl);
    omp_set_calling_convention(bfn, b1);
    if broadcast {
        let b2 = omp_new_call(bty, bfn, [ident, tid]);
        inst_insert_before(b2, block_terminator(barrier_bb));
        omp_set_dl(b2, dl);
        omp_set_calling_convention(bfn, b2);
    }
}

// buildCustomStateMachine
recursive fn ki_build_custom_state_machine(i: i32, changed: bool&) -> bool {
    if omp_disable_state_machine_rewrite { return false; }
    let k = ki(i);
    if !kiss[k].kp_a { return false; }
    let rts: i64[5] = [OMPRTL___kmpc_get_hardware_num_threads_in_block, OMPRTL___kmpc_get_warp_size, OMPRTL___kmpc_barrier_simple_generic,
                       OMPRTL___kmpc_kernel_parallel, OMPRTL___kmpc_kernel_end_parallel];
    if !omp_runtime_fns_available(rts[..]) { return false; }
    let init_cb = kiss[k].init_cb;
    let existing = omp_kernel_env(init_cb);
    let use_sm = omp_kernel_env_config_field(existing, KE_USE_GENERIC_SM);
    let mode = omp_kernel_env_config_field(existing, KE_EXEC_MODE);
    if cint_is_zero(use_sm) || (cint_sext(mode) & OMP_TGT_EXEC_MODE_SPMD) != 0 { return false; }
    changed = true;
    ki_set_config_field(i, KE_USE_GENERIC_SM, c_int(vals[use_sm].ty as i32, 0));
    if !kis_may_contain_parallel_region(k) { omp_remark(RK_PASSED); return true; }
    if av_len(kiss[k].up) == 0 { omp_remark(RK_PASSED); }
    else { omp_remark(RK_ANALYSIS); }
    let kernel = irp_assoc_fn(aas[i].pos);
    let init_bb = inst_parent(init_cb);
    let user_bb = split_block(init_bb, inst_next(init_cb), "thread.user_code.check");
    let is_worker_bb = omp_create_block_before(kernel, user_bb, "is_worker_check");
    let begin_bb = omp_create_block_before(kernel, user_bb, "worker_state_machine.begin");
    let finished_bb = omp_create_block_before(kernel, user_bb, "worker_state_machine.finished");
    let active_bb = omp_create_block_before(kernel, user_bb, "worker_state_machine.is_active.check");
    var cascade_bb = omp_create_block_before(kernel, user_bb, "worker_state_machine.parallel_region.check");
    let end_par_bb = omp_create_block_before(kernel, user_bb, "worker_state_machine.parallel_region.end");
    let done_bb = omp_create_block_before(kernel, user_bb, "worker_state_machine.done.barrier");
    atr_register_manifest_added_block(init_bb);
    atr_register_manifest_added_block(user_bb);
    atr_register_manifest_added_block(is_worker_bb);
    atr_register_manifest_added_block(begin_bb);
    atr_register_manifest_added_block(finished_bb);
    atr_register_manifest_added_block(active_bb);
    atr_register_manifest_added_block(cascade_bb);
    atr_register_manifest_added_block(end_par_bb);
    atr_register_manifest_added_block(done_bb);
    let dl = inst_get_md(init_cb, MDK_DBG);
    let r = create_inst(OP_RET, T_VOID, []);
    block_append_inst(finished_bb, r);
    omp_set_dl(r, dl);
    inst_erase_from_parent(block_terminator(init_bb));
    let it = vals[init_cb].ty as i32;
    let is_worker = omp_append_named(init_bb, omp_icmp(33, init_cb, c_int(it, -1)), "thread.is_worker");
    omp_set_dl(is_worker, dl);
    block_append_inst(init_bb, create_inst(OP_CONDBR, T_VOID, [is_worker, is_worker_bb, user_bb]));
    let hty, hfn = omp_get_or_create_runtime_function(OMPRTL___kmpc_get_hardware_num_threads_in_block);
    let wty, wfn = omp_get_or_create_runtime_function(OMPRTL___kmpc_get_warp_size);
    let hw = omp_append_named(is_worker_bb, omp_new_call(hty, hfn, []), "block.hw_size");
    omp_set_calling_convention(hfn, hw);
    omp_set_dl(hw, dl);
    let ws = omp_append_named(is_worker_bb, omp_new_call(wty, wfn, []), "warp.size");
    omp_set_calling_convention(wfn, ws);
    omp_set_dl(ws, dl);
    let bs = omp_append_named(is_worker_bb, create_inst(OP_SUB, vals[hw].ty as i32, [hw, ws]), "block.size");
    omp_set_dl(bs, dl);
    let mw = omp_append_named(is_worker_bb, omp_icmp(40, init_cb, bs), "thread.is_main_or_worker");
    omp_set_dl(mw, dl);
    block_append_inst(is_worker_bb, create_inst(OP_CONDBR, T_VOID, [mw, begin_bb, finished_bb]));
    // new AllocaInst(ptr, AllocaAddrSpace, nullptr, "worker.work_fn.addr", Kernel->getEntryBlock().begin())
    let one: i32[1] = [c_int(T_I32, 1)];
    var wfa = create_inst(OP_ALLOCA, ty_ptr(dl_alloca_addr_space), one[..]);
    insts[inst_of(wfa)].ty2 = T_PTR;
    insts[inst_of(wfa)].align = omp_pref_align(T_PTR);
    insts[inst_of(wfa)].as_ = dl_alloca_addr_space as i32;
    let ebb = func_entry(kernel);
    inst_insert_before_head(wfa, block_first(ebb));
    set_name(wfa, "worker.work_fn.addr");
    omp_set_dl(wfa, dl);
    let ident = c_aggregate_element(kiss[k].env, 1);
    let gtid = init_cb;
    let bty, bfn = omp_get_or_create_runtime_function(OMPRTL___kmpc_barrier_simple_generic);
    let barrier = omp_append_named(begin_bb, omp_new_call(bty, bfn, [ident, gtid]), "");
    omp_set_calling_convention(bfn, barrier);
    omp_set_dl(barrier, dl);
    if ptr_as(vals[wfa].ty) != 0 {
        let asc = create_inst(OP_ADDRSPACECAST, T_PTR, [wfa]);
        var nm: u8[>..] = [];
        nm.append(val_name(wfa));
        nm.append(".generic");
        omp_append_named(begin_bb, asc, nm);
        omp_set_dl(asc, dl);
        wfa = asc;
    }
    let pty, pfn = omp_get_or_create_runtime_function(OMPRTL___kmpc_kernel_parallel);
    let active = omp_append_named(begin_bb, omp_new_call(pty, pfn, [wfa]), "worker.is_active");
    omp_set_calling_convention(pfn, active);
    omp_set_dl(active, dl);
    let wf = create_inst(OP_LOAD, T_PTR, [wfa]);
    insts[inst_of(wf)].align = omp_abi_align(T_PTR);
    omp_append_named(begin_bb, wf, "worker.work_fn");
    omp_set_dl(wf, dl);
    let pr_ty = omp_fn_type2(T_VOID, ty_int(16), T_I32);
    let done = omp_append_named(begin_bb, omp_icmp(32, wf, c_null(T_PTR)), "worker.is_done");
    omp_set_dl(done, dl);
    let b1 = create_inst(OP_CONDBR, T_VOID, [done, finished_bb, active_bb]);
    block_append_inst(begin_bb, b1);
    omp_set_dl(b1, dl);
    let b2 = create_inst(OP_CONDBR, T_VOID, [active, cascade_bb, done_bb]);
    block_append_inst(active_bb, b2);
    omp_set_dl(b2, dl);
    let zero = c_int(ty_int(16), 0);
    let kp = av_dup(kiss[k].kp);
    let e = av_len(kp);
    for j in e {
        let cb = av_geti(kp, j);
        let pr = atr_strip_pointer_casts(cb_arg(cb, 6));
        if vals[pr].kind != VK_FUNC { omp_fail("a state machine parallel region that is not a function"); }
        let exec_bb = omp_create_block_before(kernel, end_par_bb, "worker_state_machine.parallel_region.execute");
        let c = omp_new_call(globs[glob_of(pr)].vty, pr, [zero, gtid]);
        block_append_inst(exec_bb, c);
        omp_set_dl(c, dl);
        let br = create_inst(OP_BR, T_VOID, [end_par_bb]);
        block_append_inst(exec_bb, br);
        omp_set_dl(br, dl);
        let next_bb = omp_create_block_before(kernel, end_par_bb, "worker_state_machine.parallel_region.check");
        atr_register_manifest_added_block(exec_bb);
        atr_register_manifest_added_block(next_bb);
        var is_pr = c_true();
        if j + 1 < e || av_len(kiss[k].up) > 0 {
            let cmp = omp_append_named(cascade_bb, omp_icmp(32, wf, pr), "worker.check_parallel_region");
            omp_set_dl(cmp, dl);
            is_pr = cmp;
        }
        let cb2 = create_inst(OP_CONDBR, T_VOID, [is_pr, exec_bb, next_bb]);
        block_append_inst(cascade_bb, cb2);
        omp_set_dl(cb2, dl);
        cascade_bb = next_bb;
    }
    if av_len(kiss[k].up) > 0 {
        set_name(cascade_bb, "worker_state_machine.parallel_region.fallback.execute");
        let c = omp_new_call(pr_ty, wf, [zero, gtid]);
        block_append_inst(cascade_bb, c);
        omp_set_dl(c, dl);
    }
    let br3 = create_inst(OP_BR, T_VOID, [end_par_bb]);
    block_append_inst(cascade_bb, br3);
    omp_set_dl(br3, dl);
    let ety, efn = omp_get_or_create_runtime_function(OMPRTL___kmpc_kernel_end_parallel);
    let ep = omp_new_call(ety, efn, []);
    block_append_inst(end_par_bb, ep);
    omp_set_calling_convention(efn, ep);
    omp_set_dl(ep, dl);
    let br4 = create_inst(OP_BR, T_VOID, [done_bb]);
    block_append_inst(end_par_bb, br4);
    omp_set_dl(br4, dl);
    let b3 = omp_new_call(bty, bfn, [ident, gtid]);
    block_append_inst(done_bb, b3);
    omp_set_dl(b3, dl);
    let br5 = create_inst(OP_BR, T_VOID, [begin_bb]);
    block_append_inst(done_bb, br5);
    omp_set_dl(br5, dl);
    return true;
}
fn omp_fn_type2(r: i32, a: i32, b: i32) -> i32 {
    let at = ints.len as i32;
    ints.push(r); ints.push(a); ints.push(b);
    return ty_func_run(at, 3, false);
}
