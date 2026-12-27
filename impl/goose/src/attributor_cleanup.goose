// The manifest/cleanup side of llvm/lib/Transforms/IPO/Attributor.cpp: changeUseAfterManifest /
// changeAfterManifest and the other after-manifest registrations, cleanupIR, identifyDeadInternalFunctions,
// isValidFunctionSignatureRewrite / registerFunctionSignatureRewrite (rewriteFunctionSignatures fails loudly: not
// ported yet), and the CallGraphUpdater (llvm/lib/Transforms/Utils/CallGraphUpdater.cpp) steps the passes need.
import std;
import ir;
import irutil;
import calls;
import instinfo;
import gen_attrs;
import vt;
import local;
import cfgutil;
import loopsimplify;
import tailcallelim;
import salvage;
import mem2reg;
import ipoutil;
import ipo_globals;
import dinfo;
import lcg;
import cgscc;
import passmgr;
import domtree;
import attributor;
import attributor_query;
import attributor_aas;
import attributor_dead;

// ToBeChangedUses (MapVector<Use *, Value *>): use -> index in tbc_u; ToBeChangedValues (old -> (new, droppable))
var tbc_u: i32 = -1;          // vector of (use << 32 | new)
var tbc_u_idx: u32 = 0;
var tbc_v: i32 = -1;          // vector of old, new, droppable (3 per entry)
var tbc_v_idx: u32 = 0;
var at_to_unreachable: i32 = -1;
var at_invoke_dead_succ: i32 = -1;
var at_deleted_insts: i32 = -1;
var at_deleted_blocks: i32 = -1;
var at_deleted_fns: i32 = -1;
var at_manifest_added: u32 = 0;
var at_cg_modified: i32 = -1;
var at_arg_repl_fns: i32 = -1;    // functions with registered signature rewrites
var at_cg_dead: i32[>..];         // CallGraphUpdater::DeadFunctions (survive the per-run reset until finalize)
var at_cg_replaced: i32[>..];

fn atr_reset_cleanup_state() {
    tbc_u = av_new(); tbc_u_idx = ah_new_map();
    tbc_v = av_new(); tbc_v_idx = ah_new_map();
    at_to_unreachable = av_new();
    at_invoke_dead_succ = av_new();
    at_deleted_insts = av_new();
    at_deleted_blocks = av_new();
    at_deleted_fns = av_new();
    at_manifest_added = ah_new_map();
    at_cg_modified = av_new();
    at_arg_repl_fns = av_new();
}
fn atr_is_manifest_added_block(bb: i32) -> bool { ah_has(at_manifest_added, bb as u64) }

// changeUseAfterManifest
fn atr_change_use_after_manifest(u: i32, nv: i32) -> bool {
    let k = ah_get(tbc_u_idx, u as u64, -1);
    if k >= 0 {
        let v = (av_get(tbc_u, k) & 0xFFFFFFFF) as i32;
        if v >= 0 && (atr_strip_pointer_casts(v) == atr_strip_pointer_casts(nv) || is_undef_or_poison(v)) { return false; }
        av_set(tbc_u, k, ((u as i64) << 32) | (nv as i64));
        return true;
    }
    ah_set(tbc_u_idx, u as u64, av_len(tbc_u));
    av_push(tbc_u, ((u as i64) << 32) | (nv as i64));
    return true;
}
// changeAfterManifest
fn atr_change_after_manifest(p: Irp, nv: i32, change_droppable: bool) -> bool {
    if irp_kind(p) == IPK_CS_ARGUMENT { return atr_change_use_after_manifest(p.v, nv); }
    let v = irp_assoc_value(p);
    let k = ah_get(tbc_v_idx, v as u64, -1);
    if k >= 0 {
        let cur = av_geti(tbc_v, 3 * k + 1);
        if cur >= 0 && (atr_strip_pointer_casts(cur) == atr_strip_pointer_casts(nv) || is_undef_or_poison(cur)) { return false; }
        av_set(tbc_v, 3 * k + 1, nv as i64);
        av_set(tbc_v, 3 * k + 2, if change_droppable { 1 } else { 0 });
        return true;
    }
    ah_set(tbc_v_idx, v as u64, av_len(tbc_v) / 3);
    av_push(tbc_v, v as i64);
    av_push(tbc_v, nv as i64);
    av_push(tbc_v, if change_droppable { 1 } else { 0 });
    return true;
}
fn atr_change_to_unreachable_after_manifest(x: i32) { av_insert(at_to_unreachable, x as i64); }
fn atr_register_invoke_with_dead_successor(ii: i32) { av_insert(at_invoke_dead_succ, ii as i64); }
fn atr_delete_inst_after_manifest(x: i32) { av_insert(at_deleted_insts, x as i64); }
fn atr_delete_block_after_manifest(bb: i32) { av_insert(at_deleted_blocks, bb as i64); }
fn atr_delete_fn_after_manifest(f: i32) { if at_delete_fns { av_insert(at_deleted_fns, f as i64); } }
fn atr_register_manifest_added_block(bb: i32) { ah_set(at_manifest_added, bb as u64, 1); }
// a WeakVH that is still an instruction
fn atr_alive_inst(v: i32) -> bool { v >= 0 && vals[v].kind == VK_INST && inst_parent(v) >= 0 }

// ---------------------------------------------------------------------------------------------
// Signature rewrites

let ARI_NONE: u8 = 0;
let ARI_PRIV: u8 = 1;

fn alist_has_somewhere(l: i32, k: i64) -> bool {
    if l == 0 { return false; }
    for j in alists[l].n { if aset_has(alist_runs[alists[l].at + j], k) { return true; } }
    return false;
}
// isValidFunctionSignatureRewrite (types: a vector of replacement types, -1 for none)
fn atr_is_valid_function_signature_rewrite(arg: i32, types: i32) -> bool {
    if !at_rewrite_signatures { return false; }
    let f = arg_parent(arg);
    if ty_fn_vararg(globs[glob_of(f)].vty) { return false; }
    let l = globs[glob_of(f)].attrs;
    if alist_has_somewhere(l, AK_Nest) || alist_has_somewhere(l, AK_StructRet) || alist_has_somewhere(l, AK_InAlloca) || alist_has_somewhere(l, AK_Preallocated) { return false; }
    var uai = false;
    let ok = atr_check_call_sites_of(f, true, -1, uai, true) { acs =>
        let cf = acs_called_function(acs);
        let cb = acs.cb;
        !(cf < 0 || vals[cb].ty as i32 != ty_fn_ret(globs[glob_of(cf)].vty) || vals[cb_callee(cb)].ty != vals[f].ty ||
          acs_num_args(acs) != func_nargs(f) || acs_is_callback(acs) || insts[inst_of(cb)].pred == 2)
    };
    if !ok { return false; }
    let h = atr_op_vec(f, OP_CALL);
    for k in av_len(h) { if insts[inst_of(av_geti(h, k))].pred == 2 { return false; } }
    return true;
}
// registerFunctionSignatureRewrite
fn atr_register_function_signature_rewrite(arg: i32, types: i32, repair: u8, aa: i32) -> bool {
    av_insert(at_arg_repl_fns, arg_parent(arg) as i64);
    atr_not_ported("rewriteFunctionSignatures");
    return true;
}

// ---------------------------------------------------------------------------------------------
// The CallGraphUpdater

// CallGraphUpdater::removeFunction
fn atr_cg_remove_function(f: i32) {
    ig_delete_body(f);
    globs[glob_of(f)].linkage = LK_EXTERNAL as u8;
    at_cg_dead.push(f);
    fam_clear(f);
}
fn atr_replace_non_metadata_uses_with(v: i32, nv: i32) {
    loop { let u = first_use(v); if u < 0 { break; } use_set(u, nv); }
}
// CallGraphUpdater::finalize for the module pass (no LazyCallGraph: the functions are erased)
fn atr_finish_deleted_functions() {
    for f in at_cg_dead {
        ig_remove_dead_constant_users(f);
        if f < val_vam.len && val_vam[f] >= 0 { vam_handle_deletion(f); }
        atr_replace_non_metadata_uses_with(f, c_poison(vals[f].ty as i32));
        func_erase_from_parent(f);
    }
    at_cg_dead.clear();
    at_cg_replaced.clear();
}
// The CGSCC pass: reanalyzeFunction of the modified functions, then finalize with the LazyCallGraph
fn atr_cgscc_update(c0: i32) {
    var c = c0;
    for k in av_len(at_cg_modified) {
        let f = av_geti(at_cg_modified, k);
        if !atr_fn_in_set(f) || av_has(at_deleted_fns, f as i64) { continue; }
        let n = lcg_lookup(f);
        if n < 0 { continue; }
        c = cg_update_for_pass(c, n, false);
    }
    for f in at_cg_dead {
        ig_remove_dead_constant_users(f);
        if f < val_vam.len && val_vam[f] >= 0 { vam_handle_deletion(f); }
        atr_replace_non_metadata_uses_with(f, c_poison(vals[f].ty as i32));
        lcg_mark_dead_function(f);
        let dc = lcg_lookup_scc(lcg_lookup(f));
        ur_mark_invalid(dc);
        ur_dead_fns.push(f);
    }
    at_cg_dead.clear();
    at_cg_replaced.clear();
}

// ---------------------------------------------------------------------------------------------
// cleanupIR

// identifyDeadInternalFunctions
recursive fn atr_identify_dead_internal_functions() {
    if !at_delete_fns { return; }
    let internal = av_new();
    for f in at_functions {
        if !gv_has_local_linkage(f) { continue; }
        if !at_is_module_pass && atr_tli_is_lib_func(f) { continue; }
        av_push(internal, f as i64);
    }
    let live = ah_new_map();
    var found_live = true;
    while found_live {
        found_live = false;
        for k in av_len(internal) {
            let f = av_geti(internal, k);
            if f < 0 { continue; }
            var uai = false;
            let ok = atr_check_call_sites_of(f, true, -1, uai, false) { acs =>
                let caller = inst_func(acs.cb);
                av_has(at_deleted_fns, caller as i64) || (atr_fn_in_set(caller) && gv_has_local_linkage(caller) && !ah_has(live, caller as u64))
            };
            if ok { continue; }
            ah_set(live, f as u64, 1);
            av_set(internal, k, -1);
            found_live = true;
        }
    }
    for k in av_len(internal) { let f = av_geti(internal, k); if f >= 0 { av_insert(at_deleted_fns, f as i64); } }
}
fn atr_tli_is_lib_func(f: i32) -> bool { atr_not_ported("TLI->getLibFunc in the CGSCC pass"); return false; }

fn atr_is_trivially_dead(i: i32) -> bool { !has_uses(i) && atr_would_be_trivially_dead(i) }

var at_dead_insts: i32 = -1;
var at_terms_to_fold: i32 = -1;

recursive fn atr_replace_use(u: i32, nv0: i32) {
    let old = uses[u].val;
    var nv = nv0;
    loop {
        let k = ah_get(tbc_v_idx, nv as u64, -1);
        if k < 0 { break; }
        let e = av_geti(tbc_v, 3 * k + 1);
        if e < 0 { break; }
        nv = e;
    }
    let user = uses[u].user;
    let ui = if is_inst(user) { user } else { -1 };
    if ui >= 0 && iop(ui) == OP_RET {
        let ci = atr_strip_pointer_casts(old);
        if is_inst(ci) && iop(ci) == OP_CALL && insts[inst_of(ci)].pred == 2 && !av_has(at_deleted_insts, ci as i64) { return; }
        if vals[nv].kind != VK_ARG {
            let f = inst_func(ui);
            for k in func_nargs(f) { tre_remove_param_attr(f, k, AK_Returned); }
        }
    }
    use_set(u, nv);
    if is_inst(old) {
        av_insert(at_cg_modified, inst_func(old) as i64);
        if !is_phi(old) && !av_has(at_deleted_insts, old as i64) && atr_is_trivially_dead(old) { av_push(at_dead_insts, old as i64); }
    }
    if is_undef_or_poison(nv) && irp_is_call(user) {
        let idx = use_op_no(u);
        if idx < cb_nargs(user) {
            let cl = insts[inst_of(user)].attrs;
            let cs = alist_set_at(cl, 2 + idx);
            if aset_has(cs, AK_NoUndef) { insts[inst_of(user)].attrs = alist_with_set_at(cl, 2 + idx, aset_without(cs, AK_NoUndef)); }
            let callee = cb_callee(user);
            if vals[callee].kind == VK_FUNC && func_nargs(callee) > idx { tre_remove_param_attr(callee, idx, AK_NoUndef); }
        }
    }
    if is_constant(nv) && ui >= 0 && iop(ui) == OP_CONDBR {
        if is_undef_or_poison(nv) { atr_change_to_unreachable_after_manifest(ui); }
        else { av_push(at_terms_to_fold, ui as i64); }
    }
}

recursive fn atr_cleanup_ir() -> bool {
    at_dead_insts = av_new();
    at_terms_to_fold = av_new();
    for k in av_len(tbc_u) {
        let e = av_get(tbc_u, k);
        atr_replace_use((e >> 32) as i32, (e & 0xFFFFFFFF) as i32);
    }
    var k: i64 = 0;
    while k < av_len(tbc_v) / 3 {
        let old = av_geti(tbc_v, 3 * k);
        let nv = av_geti(tbc_v, 3 * k + 1);
        let done = av_get(tbc_v, 3 * k + 2) != 0;
        k += 1;
        let us = av_new();
        var u = first_use(old);
        while u >= 0 {
            if done || !atr_is_droppable(uses[u].user) { av_push(us, u as i64); }
            u = use_next(u);
        }
        for j in av_len(us) {
            let x = av_geti(us, j);
            let usr = uses[x].user;
            if is_inst(usr) && !atr_is_run_on(inst_func(usr)) { continue; }
            atr_replace_use(x, nv);
        }
    }
    for j in av_len(at_invoke_dead_succ) {
        let ii = av_geti(at_invoke_dead_succ, j);
        if !atr_alive_inst(ii) || iop(ii) != OP_INVOKE { continue; }
        let unwind_dead = call_has_fn_attr(ii, AK_NoUnwind);
        let normal_dead = call_has_fn_attr(ii, AK_NoReturn);
        let invoke2call = !dead_may_catch_asynchronous_exceptions(inst_func(ii));
        let bb = inst_parent(ii);
        var normal = invoke_normal_dest(ii);
        if unwind_dead {
            var next_ip = block_first(normal);
            if invoke2call {
                cu_change_to_call(ii);
                next_ip = block_terminator(bb);
            }
            if normal_dead { atr_change_to_unreachable_after_manifest(next_ip); }
        } else {
            if block_unique_predecessor(normal) < 0 {
                let preds: i32[1] = [bb];
                normal = split_block_predecessors(normal, preds, ".dead", false, false, false);
            }
            atr_change_to_unreachable_after_manifest(block_first(normal));
        }
    }
    for j in av_len(at_terms_to_fold) {
        let t = av_geti(at_terms_to_fold, j);
        av_insert(at_cg_modified, inst_func(t) as i64);
        cu_constant_fold_terminator(inst_parent(t), false);
    }
    for j in av_len(at_to_unreachable) {
        let x = av_geti(at_to_unreachable, j);
        if !atr_alive_inst(x) { continue; }
        av_insert(at_cg_modified, inst_func(x) as i64);
        let bb = inst_parent(x);
        cu_change_to_unreachable(x);
        block_flush_terminator_records(bb);   // changeToUnreachable ends with BB->flushTerminatorDbgRecords()
    }
    for j in av_len(at_deleted_insts) {
        let x = av_geti(at_deleted_insts, j);
        if !atr_alive_inst(x) { continue; }
        // Instruction::dropDroppableUses
        loop {
            var du: i32 = -1;
            var u = first_use(x);
            while u >= 0 { if atr_is_droppable(uses[u].user) { du = u; break; } u = use_next(u); }
            if du < 0 { break; }
            m2r_drop_droppable_use(du);
        }
        av_insert(at_cg_modified, inst_func(x) as i64);
        if ty_kind(vals[x].ty) != TK_VOID { rauw(x, c_undef(vals[x].ty as i32)); }
        if !is_phi(x) && atr_is_trivially_dead(x) { av_push(at_dead_insts, x as i64); }
        else { inst_erase_from_parent(x); }
    }
    var live_dead: i32[>..<] = [];
    for j in av_len(at_dead_insts) { let x = av_geti(at_dead_insts, j); if atr_alive_inst(x) { live_dead.push(x); } }
    let had_dead_insts = live_dead.len != 0;
    atr_recursively_delete_trivially_dead(live_dead);
    if av_len(at_deleted_blocks) > 0 {
        var bbs: i32[>..<] = [];
        for j in av_len(at_deleted_blocks) {
            let bb = av_geti(at_deleted_blocks, j);
            av_insert(at_cg_modified, block_func(bb) as i64);
            if ah_has(at_manifest_added, bb as u64) { continue; }
            bbs.push(bb);
        }
        atr_detach_dead_blocks(bbs);
    }
    atr_identify_dead_internal_functions();
    var changed = false;
    if av_len(at_arg_repl_fns) > 0 { atr_not_ported("rewriteFunctionSignatures"); }
    for j in av_len(at_deleted_fns) {
        let f = av_geti(at_deleted_fns, j);
        if !atr_fn_in_set(f) { continue; }
        atr_cg_remove_function(f);
    }
    if av_len(tbc_u) > 0 || av_len(at_to_unreachable) > 0 || av_len(at_deleted_fns) > 0 || av_len(at_deleted_blocks) > 0 ||
       av_len(at_deleted_insts) > 0 || av_len(at_invoke_dead_succ) > 0 || had_dead_insts {
        changed = true;
    }
    return changed;
}

// RecursivelyDeleteTriviallyDeadInstructions(DeadInsts) (TLI = nullptr): every listed instruction is deleted
fn atr_recursively_delete_trivially_dead(dead: i32[>..<]&) {
    while dead.len > 0 {
        let i = dead[dead.len - 1];
        dead.pop();
        if !atr_alive_inst(i) { continue; }
        salvage_debug_info(i);
        let n = nops(i);
        for k in n {
            let o = op(i, k);
            if o < 0 { continue; }
            set_op(i, k, -1);
            if has_use_list(o) && has_uses(o) { continue; }
            if is_inst(o) && atr_is_trivially_dead(o) { dead.push(o); }
        }
        inst_erase_from_parent(i);
    }
}

// detachDeadBlocks(BBs, nullptr, false). Erasing the last instruction of a block moves its debug records to the
// head of the block's trailing marker (DbgMarker::removeMarker / getNextMarker), so the records end up in
// instruction order before the new unreachable.
fn atr_detach_dead_blocks(bbs: const i32[:]) {
    for bb in bbs {
        let fnp = first_non_phi(bb);
        if fnp >= 0 && (iop(fnp) == OP_CLEANUPPAD || iop(fnp) == OP_CATCHPAD) {
            var rets: i32[>..<] = [];
            var u = first_use(fnp);
            while u >= 0 {
                let us = uses[u].user;
                if is_inst(us) && (iop(us) == OP_CATCHRET || iop(us) == OP_CLEANUPRET) {
                    var dup = false;
                    for r in rets { if r == inst_parent(us) { dup = true; } }
                    if !dup { rets.push(inst_parent(us)); }
                }
                u = use_next(u);
            }
            for r in rets { atr_empty_and_detach_block(r); }
        }
        atr_empty_and_detach_block(bb);
    }
}
fn atr_empty_and_detach_block(bb: i32) {
    var succs: i32[>..<] = [];
    let n = block_nsucc(bb);
    for k in n { succs.push(block_succ(bb, k)); }
    for s in succs { block_remove_predecessor(s, bb, false); }
    loop {
        let i = block_last(bb);
        if i < 0 { break; }
        if vals[i].first_use >= 0 { rauw(i, c_poison(vals[i].ty as i32)); }
        let recs = marker_take(bb, i);
        inst_erase_from_parent(i);
        if recs >= 0 { marker_absorb(bb, -1, recs, true); }
    }
    block_append_inst(bb, create_inst(OP_UNREACHABLE, T_VOID, []));
}
