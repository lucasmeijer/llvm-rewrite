// The abstract attributes of llvm/lib/Transforms/IPO/OpenMPOpt.cpp (AAICVTracker, AAExecutionDomain,
// AAHeapToShared, AAKernelInfo, AAFoldRuntimeCall) and OpenMPOpt::registerAAs / registerAAsForFunction.
import std;
import ir;
import irutil;
import calls;
import instinfo;
import gen_omp_kinds;
import attributor;
import attributor_query;
import attributor_aas;
import openmp_opt;
import openmp_ed;
import openmp_ki;
import ipoutil;
import gen_iids;
import local;
import tli;
import ipo_globals;
import ic_calls;
import ic;
import datalayout;
import attributor_pv;
import attributor_h2s;
import attributor_cleanup;
import remarks;

// OpenMPOpt::registerAAs
recursive fn omp_register_aas(is_module_pass: bool) {
    if omp_scc.len == 0 { return; }
    if is_module_pass {
        // AAKernelInfo first, without an update (registers the simplification callbacks first)
        omp_foreach_use(OMPRTL___kmpc_target_init) { u, kernel =>
            atr_get_aa_x(AAK_KERNEL_INFO, irp_function(kernel), -1, DEP_NONE, false, false);
            false
        };
        omp_register_fold_runtime_call(OMPRTL___kmpc_is_spmd_exec_mode);
        omp_register_fold_runtime_call(OMPRTL___kmpc_parallel_level);
        omp_register_fold_runtime_call(OMPRTL___kmpc_get_hardware_num_threads_in_block);
        omp_register_fold_runtime_call(OMPRTL___kmpc_get_hardware_num_blocks);
    }
    // Create CallSite AA for all Getters.
    if omp_deduce_icv_values {
        for idx in ICV_COUNT - 1 {
            let gr = ICV_GETTERS[idx];
            omp_foreach_use(gr) { u, caller =>
                let ci = omp_call_if_regular_call_use(u, gr);
                if ci >= 0 { atr_get_aa(AAK_ICV_TRACKER, irp_cs_function(ci), -1, DEP_REQUIRED); }
                false
            };
        }
    }
    if !omp_is_device() { return; }
    for k in omp_scc.len {
        let f = omp_scc[k];
        if func_is_decl(f) { continue; }
        if gv_has_local_linkage(f) {
            var all = true;
            var u = first_use(f);
            while u >= 0 {
                let usr = uses[u].user;
                if !(is_inst(usr) && is_callbase(usr) && use_op_no(u) == nops(usr) - 1 && atr_is_run_on(inst_func(usr))) { all = false; break; }
                u = use_next(u);
            }
            if all { continue; }
        }
        omp_register_aas_for_function(f);
    }
}
// registerFoldRuntimeCall
recursive fn omp_register_fold_runtime_call(r: i64) {
    omp_foreach_use(r) { u, f =>
        let ci = omp_call_if_regular_call_use(u, r);
        if ci >= 0 { atr_get_aa_x(AAK_FOLD_RUNTIME_CALL, irp_cs_returned(ci), -1, DEP_NONE, false, false); }
        false
    };
}
// OpenMPOpt::registerAAsForFunction (the InitializationCallback)
recursive fn omp_register_aas_for_function(f: i32) {
    let fpos = irp_function(f);
    atr_get_aa(AAK_EXECUTION_DOMAIN, fpos, -1, DEP_REQUIRED);
    if func_has_fn_attr(f, AK_Convergent) { atr_get_aa(AAK_NON_CONVERGENT, fpos, -1, DEP_REQUIRED); }
    var uses_shared_alloc = false;
    if !omp_disable_deglobalization {
        let uv = omp_get_use_vector(OMPRTL___kmpc_alloc_shared, f);
        uses_shared_alloc = uv >= 0 && av_len(uv) > 0;
    }
    var h2s_candidate = false;
    let insts_v = av_new();
    var b = func_first_block(f);
    while b >= 0 { var x = block_first(b); while x >= 0 { av_push(insts_v, x as i64); x = inst_next(x); } b = block_next(b); }
    for k in av_len(insts_v) {
        let x = av_geti(insts_v, k);
        let o = iop(x);
        if o == OP_LOAD {
            var uai = false;
            atr_get_assumed_simplified(irp_value(x), -1, uai, AA_INTER);
            atr_get_aa(AAK_ADDRESS_SPACE, irp_value(op(x, 0)), -1, DEP_REQUIRED);
            continue;
        }
        if is_callbase(x) {
            if !omp_disable_deglobalization && !h2s_candidate {
                tli_cur_fn = f;
                h2s_candidate = is_removable_alloc(x) || get_freed_operand(x) >= 0;
            }
            if atr_call_is_indirect(x) { atr_get_aa(AAK_INDIRECT_CALL_INFO, irp_cs_function(x), -1, DEP_REQUIRED); }
        }
        if o == OP_STORE {
            atr_get_aa(AAK_IS_DEAD, irp_value(x), -1, DEP_REQUIRED);
            atr_get_aa(AAK_ADDRESS_SPACE, irp_value(op(x, 1)), -1, DEP_REQUIRED);
            continue;
        }
        if o == OP_FENCE { atr_get_aa(AAK_IS_DEAD, irp_value(x), -1, DEP_REQUIRED); continue; }
        if inst_iid(x) == IID_assume { atr_get_aa(AAK_POTENTIAL_VALUES, irp_value(cb_arg(x, 0)), -1, DEP_REQUIRED); continue; }
    }
    if uses_shared_alloc { atr_get_aa(AAK_HEAP_TO_SHARED, fpos, -1, DEP_REQUIRED); }
    if h2s_candidate { atr_get_aa(AAK_HEAP_TO_STACK, fpos, -1, DEP_REQUIRED); }
}

// ---------------------------------------------------------------------------------------------
// AAHeapToShared: h0 = MallocCalls (SetVector), h1 = PotentialRemovedFreeCalls, u0 = SharedMemoryUsed

fn hsh_construct(i: i32) { aas[i].h0 = av_new(); aas[i].h1 = av_new(); }
// the users of `cb` that call __kmpc_free_shared, pushed on a new vector
fn hsh_free_calls(cb: i32) -> i32 {
    let out = av_new();
    let fr = omp_rfi_decl[OMPRTL___kmpc_free_shared];
    var u = first_use(cb);
    while u >= 0 {
        let usr = uses[u].user;
        if is_inst(usr) && is_callbase(usr) && called_function(usr) == fr { av_push(out, usr as i64); }
        u = use_next(u);
    }
    return out;
}
// findPotentialRemovedFreeCalls
fn hsh_find_potential_removed_free_calls(i: i32) {
    av_clear(aas[i].h1);
    for k in av_len(aas[i].h0) {
        let fc = hsh_free_calls(av_geti(aas[i].h0, k));
        if av_len(fc) != 1 { continue; }
        av_insert(aas[i].h1, av_get(fc, 0));
    }
}
fn hsh_initialize(i: i32) {
    if omp_disable_deglobalization { aa_pessimistic(i); return; }
    let r = OMPRTL___kmpc_alloc_shared;
    if omp_rfi_decl[r] < 0 { return; }
    let f = irp_anchor_scope(aas[i].pos);
    let uv = omp_get_use_vector(r, f);
    if uv < 0 { return; }
    for k in av_len(uv) {
        let usr = uses[av_geti(uv, k)].user;
        if is_inst(usr) && is_callbase(usr) {
            av_insert(aas[i].h0, usr as i64);
            atr_register_simplification_callback(irp_cs_returned(usr), SCB_NULL, -1);
        }
    }
    hsh_find_potential_removed_free_calls(i);
}
fn hsh_is_assumed_heap_to_shared(i: i32, cb: i32) -> bool { aa_is_valid(i) && av_has(aas[i].h0, cb as i64) }
fn hsh_is_assumed_removed_free(i: i32, cb: i32) -> bool { aa_is_valid(i) && av_has(aas[i].h1, cb as i64) }
recursive fn hsh_update(i: i32) -> bool {
    if av_len(aas[i].h0) == 0 { aa_pessimistic(i); return true; }
    let d = omp_rfi_decl[OMPRTL___kmpc_alloc_shared];
    if d < 0 { return false; }
    let f = irp_anchor_scope(aas[i].pos);
    let n0 = av_len(aas[i].h0);
    let us = av_new();
    var u = first_use(d);
    while u >= 0 { av_push(us, uses[u].user as i64); u = use_next(u); }
    for k in av_len(us) {
        let cb = av_geti(us, k);
        if !is_inst(cb) || !is_callbase(cb) { continue; }
        if inst_func(cb) != f { continue; }
        let p = av_find(aas[i].h0, cb as i64);
        if p < 0 { continue; }
        if vals[cb_arg(cb, 0)].kind != VK_CINT { av_erase_at(aas[i].h0, p); continue; }
        let ed = atr_get_aa(AAK_EXECUTION_DOMAIN, irp_function(f), i, DEP_REQUIRED);
        if ed < 0 || !ed_is_executed_by_initial_thread_only(ed, inst_parent(cb)) { av_erase_at(aas[i].h0, av_find(aas[i].h0, cb as i64)); }
    }
    hsh_find_potential_removed_free_calls(i);
    return n0 != av_len(aas[i].h0);
}
fn hsh_manifest(i: i32) -> bool {
    if av_len(aas[i].h0) == 0 { return false; }
    let f = irp_anchor_scope(aas[i].pos);
    let hs = atr_lookup(AAK_HEAP_TO_STACK, irp_function(f), i, DEP_OPTIONAL, false);
    var changed = false;
    for k in av_len(aas[i].h0) {
        let cb = av_geti(aas[i].h0, k);
        if hs >= 0 && h2s_is_assumed_heap_to_stack(hs, cb) { continue; }
        let fc = hsh_free_calls(cb);
        if av_len(fc) != 1 { continue; }
        let size = cint_lo(cb_arg(cb, 0));
        if size + aas[i].u0 > omp_shared_limit { continue; }
        let aty = ty_array(T_I8, size as i64);
        let sm = ig_new_gvar(omp_m, aty, false, LK_INTERNAL, c_poison(aty), 0, 3);
        module_append_global(sm);
        var nm: u8[>..] = [];
        nm.append(val_name(cb));
        nm.append("_shared");
        set_name(sm, nm);
        let nb = c_expr(OP_ADDRSPACECAST, T_PTR, [sm], 0, 0, -1, -1);   // ConstantExpr::getPointerCast to ptr
        omp_remark(RK_PASSED);
        let al = ic::icx_ret_align(cb);
        if al == 0 { fatal("internal: openmp-opt: HeapToShared on an allocation without an alignment attribute"); }
        globs[glob_of(sm)].align = (log2_exact(al as i64) + 1) as u8;
        atr_change_after_manifest(irp_cs_returned(cb), nb, true);
        atr_delete_inst_after_manifest(cb);
        atr_delete_inst_after_manifest(av_geti(fc, 0));
        aas[i].u0 = aas[i].u0 + size;
        changed = true;
    }
    return changed;
}
