// CoroSplitPass. Ports from llvm/lib/Transforms/Coroutines/CoroSplit.cpp: lowerAwaitSuspend(s),
// replaceSwitchResumeCoroFree, replaceFrameSizeAndAlignment, postSplitCleanup, handleNoSuspendCoroutine,
// hasCallsInBlockBetween / hasCallsInBlocksBetween / hasCallsBetween, simplifySuspendPoint(s),
// SwitchCoroutineSplitter (split, createResumeEntryBlock, updateCoroFrame, setCoroInfo), removeCoroEndsFromRampFunction,
// removeCoroIsInRampFromRampFunction, hasSafeElideCaller, doSplitCoroutine, updateCallGraphAfterCoroutineSplit,
// replacePrepare / replaceAllPrepares, CoroSplitPass::run; and LazyCallGraph::addSplitFunction /
// addSplitRefRecursiveFunctions (llvm/lib/Analysis/LazyCallGraph.cpp) on lcg.goose's tables.
import std;
import ir;
import irutil;
import instinfo;
import calls;
import gen_iids;
import gen_attrs;
import dinfo;
import datalayout;
import domtree;
import sroa;
import cfgutil;
import ivec;
import lcg;
import cgscc;
import analyses;
import passmgr;
import ipo_globals;
import build_libcalls;
import profdata;
import globalopt;
import coro_base;
import coro_shape;
import coro_sci;
import coro_frame;
import coro_layout;
import coro_insert;
import coro_clone;
import inline_function;

var csp_clones: i32[>..<];

// ---------------------------------------------------------------------------------------------
// lowerAwaitSuspend(Builder, CB, Shape)

fn csp_lower_await_suspend(cb: i32) {
    let wrapper = cb_arg(cb, 2);
    let awaiter = cb_arg(cb, 0);
    let fp = cb_arg(cb, 1);
    irb_set_before(cb);
    // the intrinsic's attributes without parameter 2
    let ol = insts[inst_of(cb)].attrs;
    var na = cor_alist_with(ol, 4, 0);
    let wfty = globs[glob_of(wrapper)].vty;
    var nc: i32 = -1;
    if iop(cb) == OP_INVOKE {
        if cb_nbundles(cb) > 0 { cor_not_ported("a coro.await.suspend invoke with operand bundles"); }
        let iv = create_inst(OP_INVOKE, ty_fn_ret(wfty), [awaiter, fp, invoke_normal_dest(cb), invoke_unwind_dest(cb), wrapper]);
        insts[inst_of(iv)].ty2 = wfty;
        insts[inst_of(iv)].cc = insts[inst_of(cb)].cc;
        irb_insert(iv, "", false);
        insts[inst_of(iv)].attrs = na;
        inst_set_md(iv, 0, inst_get_md(cb, 0));
        nc = iv;
    } else {
        nc = cor_call(wrapper, wfty, [awaiter, fp], "");
        insts[inst_of(nc)].attrs = na;
        inst_set_md(nc, 0, inst_get_md(cb, 0));
    }
    if func_iid(called_function(cb)) == IID_coro_await_suspend_handle {
        if iop(cb) == OP_INVOKE {
            let nd = invoke_normal_dest(cb);
            irb_set_at(nd, first_insertion_pt_cor(nd), true);
        }
        let ra = cor_make_subfn_call(nc, COR_RESUME_INDEX, if irb_pos >= 0 { irb_pos } else { -1 });
        let rty = ty_func_of(T_VOID, [T_PTR], false);
        let rc = cor_call(ra, rty, [nc], "");
        cs_symmetric.push(rc);
        nc = rc;
    }
    rauw(cb, nc);
    inst_erase_from_parent(cb);
}

// ---------------------------------------------------------------------------------------------
// replaceFrameSizeAndAlignment / handleNoSuspendCoroutine / postSplitCleanup

fn csp_replace_frame_size_and_alignment() {
    if cs_abi == ABI_ASYNC {
        let fps = ig_init(cs_as_func_ptr);
        let nsz = c_int(vals[op(fps, 1)].ty, cs_as_context_size);
        let ns = c_aggregate(vals[fps].ty, [op(fps, 0), nsz]);
        set_op(cs_as_func_ptr, 0, ns);
    }
    for ca in cs_aligns { rauw(ca, c_int(vals[ca].ty, cs_frame_align)); inst_erase_from_parent(ca); }
    if cs_sizes.len == 0 { return; }
    let sc = c_int(vals[cs_sizes[cs_sizes.len - 1]].ty, cs_frame_size);
    for s in cs_sizes { rauw(s, sc); inst_erase_from_parent(s); }
}

fn csp_post_split_cleanup(f: i32) { let _ = cu_remove_unreachable_blocks(f); }

fn csp_handle_no_suspend_coroutine() {
    let cb = cs_begin;
    if cs_abi == ABI_SWITCH {
        let ai = cor_id_coro_alloc(cs_switch_id());
        if ai >= 0 {
            cor_elide_coro_free(cb);
            irb_set_before(ai);
            let fty = ty_array(T_I8, cs_frame_size);
            let frame = cf_create_alloca(fty, 0, -1, str(val_name(inst_func(ai)), ".Frame"));
            sr_set_inst_align(frame, cs_frame_align);
            rauw(ai, c_false());
            inst_erase_from_parent(ai);
            rauw(cb, frame);
        } else {
            rauw(cb, cor_begin_mem(cb));
        }
    } else {
        rauw(cb, c_poison(vals[cb].ty));
    }
    inst_erase_from_parent(cb);
    cs_begin = -1;
}

// ---------------------------------------------------------------------------------------------
// simplifySuspendPoints

fn csp_calls_in_range(first: i32, last: i32) -> bool {
    var i = first;
    while i >= 0 && i != last {
        if cor_iid(i) == 0 && is_callbase(i) { return true; }
        i = inst_next(i);
    }
    return false;
}
fn csp_calls_in_blocks_between(save_bb: i32, res_bb: i32) -> bool {
    var set: i32[>..<] = [];
    var wl: i32[>..<] = [];
    set.push(save_bb);
    wl.push(res_bb);
    while wl.len > 0 {
        let bb = wl.pop();
        var seen = false;
        for x in set { if x == bb { seen = true; } }
        if !seen { set.push(bb); }
        each_pred(bb) { p =>
            var s2 = false;
            for x in set { if x == p { s2 = true; } }
            if !s2 { wl.push(p); }
        };
    }
    for bb in set {
        if bb == save_bb || bb == res_bb { continue; }
        if csp_calls_in_range(first_non_phi(bb), -1) { return true; }
    }
    return false;
}
fn csp_calls_between(save: i32, rd: i32) -> bool {
    let sbb = inst_parent(save);
    let rbb = inst_parent(rd);
    if sbb == rbb { return csp_calls_in_range(inst_next(save), rd); }
    if csp_calls_in_range(inst_next(save), -1) { return true; }
    if csp_calls_in_range(first_non_phi(rbb), rd) { return true; }
    return csp_calls_in_blocks_between(sbb, rbb);
}
fn csp_simplify_suspend_point(s: i32) -> bool {
    var prev = inst_prev(s);
    if prev < 0 {
        let p = single_pred(inst_parent(s));
        if p < 0 { return false; }
        prev = block_terminator(p);
    }
    if !is_callbase(prev) { return false; }
    let callee = strip_pointer_casts(cb_callee(prev));
    if cor_iid(callee) != IID_coro_subfn_addr { return false; }
    if cor_arg(callee, 0) != cs_begin { return false; }
    let save = cor_suspend_save(s);
    if csp_calls_between(save, prev) { return false; }
    rauw(s, cor_arg(callee, 1));
    inst_erase_from_parent(s);
    inst_erase_from_parent(save);
    if iop(prev) == OP_INVOKE { build_br(invoke_normal_dest(prev), prev); }
    let cv = cb_callee(prev);
    inst_erase_from_parent(prev);
    if cv != callee && !has_uses(cv) && is_inst(cv) { inst_erase_from_parent(cv); }
    if !has_uses(callee) { inst_erase_from_parent(callee); }
    return true;
}
fn csp_simplify_suspend_points() {
    if cs_abi != ABI_SWITCH { return; }
    var n = cs_suspends.len;
    if n == 0 { return; }
    var i: i64 = 0;
    var changed_final: i64 = -1;
    loop {
        let si = cs_suspends[i];
        if !cor_suspend_is_final(si) && csp_simplify_suspend_point(si) {
            n--;
            if n == i { break; }
            let t = cs_suspends[i]; cs_suspends[i] = cs_suspends[n]; cs_suspends[n] = t;
            if cor_suspend_is_final(cs_suspends[i]) { changed_final = i; }
            continue;
        }
        i++;
        if i == n { break; }
    }
    cs_suspends.resize(n);
    if changed_final >= 0 && changed_final < n {
        let t = cs_suspends[changed_final]; cs_suspends[changed_final] = cs_suspends[n - 1]; cs_suspends[n - 1] = t;
    }
}

// ---------------------------------------------------------------------------------------------
// SwitchCoroutineSplitter

// createResumeEntryBlock(F, Shape)
fn csp_create_resume_entry_block(f: i32) {
    let dis = dinfo_func_subprogram(f);
    var add_labels = false;
    if dis >= 0 {
        let cu = di_slot(dis, "unit");
        if cu >= 0 && di_int(cu, "emissionKind") == 1 { add_labels = true; }
    }
    let new_entry = create_block_after(f, -1, "resume.entry");
    let unreach = create_block_after(f, -1, "unreachable");
    irb_set_end(new_entry);
    irb_dl = -1;
    let fp = cs_frame_ptr;
    let gi = cor_switch_index_ptr(fp);
    let index = cor_load(cs_sw_index_ty, gi, "index");
    let sw = cor_new_switch(index, unreach, cs_suspends.len);
    irb_insert(sw, "", false);
    cs_sw_resume_switch = sw;
    var idx: i64 = 0;
    for s in cs_suspends {
        let iv = cs_index(idx);
        let save = cor_suspend_save(s);
        irb_set_before(save);
        if cor_suspend_is_final(s) { cor_mark_coroutine_as_done(fp); }
        else { let gp = cor_switch_index_ptr(fp); let _ = cor_store(iv, gp); }
        rauw(save, c_simple(VK_CTOKENNONE, T_TOKEN));
        inst_erase_from_parent(save);
        let sbb = inst_parent(s);
        let rbb = split_block(sbb, s, str("resume.", idx));
        let lbb = split_block(rbb, inst_next(s), str(val_name(rbb), ".landing"));
        sw_add_case_raw(sw, iv, rbb);
        term_set_succ(block_terminator(sbb), 0, lbb);
        let pn = create_inst(OP_PHI, T_I8, []);
        inst_insert_before_head(pn, block_first(lbb));
        rauw(s, pn);
        phi_add_incoming(pn, c_int(T_I8, -1), sbb);
        phi_add_incoming(pn, s, rbb);
        if add_labels {
            let sl = inst_get_md(s, 0);
            if sl >= 0 { csp_insert_resume_label(dis, sl, idx, rbb); }
        }
        idx++;
    }
    irb_set_end(unreach);
    let un = create_inst(OP_UNREACHABLE, T_VOID, []);
    irb_insert(un, "", false);
    cs_sw_resume_entry = new_entry;
}
// DIBuilder::createLabel(DIS, "__coro_resume_N", File, Line, Col, IsArtificial, CoroSuspendIdx) + insertLabel
fn csp_insert_resume_label(dis: i32, sl: i32, idx: i64, rbb: i32) {
    var dl = sl;
    loop { let ia = di_slot(dl, "inlinedAt"); if ia < 0 { break; } dl = ia; }
    var ops: i32[>..<] = [];
    for k in dik_count[DIK_LABEL] as i64 { ops.push(-1); }
    ops[di_field_index(DIK_LABEL, "scope")] = dis;
    ops[di_field_index(DIK_LABEL, "name")] = md_string(str("__coro_resume_", idx));
    ops[di_field_index(DIK_LABEL, "file")] = di_slot(di_slot(dl, "scope"), "file");
    let line = di_int(sl, "line");
    let col = di_int(sl, "column");
    if line != 0 { ops[di_field_index(DIK_LABEL, "line")] = md_int(line); }
    if col != 0 { ops[di_field_index(DIK_LABEL, "column")] = md_int(col); }
    ops[di_field_index(DIK_LABEL, "isArtificial")] = md_int(1);
    ops[di_field_index(DIK_LABEL, "coroSuspendIdx")] = md_int(idx);
    let label = md_get(MK_DI, DIK_LABEL as i32, ops, false);
    let r = new_dbgrec(DR_LABEL);
    dbgrecs[r].dvar = label;
    dbgrecs[r].dl = dl;
    marker_absorb(rbb, block_first(rbb), r, true);
}

// updateCoroFrame(Shape, ResumeFn, DestroyFn, CleanupFn)
fn csp_update_coro_frame(resume_fn: i32, destroy_fn: i32, cleanup_fn: i32) {
    let b, p, h = cs_insert_pt_after_frame_ptr();
    irb_set_at(b, p, h);
    let _ = cor_store(resume_fn, cs_frame_ptr);
    var doc = destroy_fn;
    let ca = cor_id_coro_alloc(cs_switch_id());
    if ca >= 0 { doc = irb_select(ca, destroy_fn, cleanup_fn, "", -1); }
    let da = cor_switch_destroy_ptr(cs_frame_ptr);
    let _ = cor_store(doc, da);
}

// setCoroInfo(F, Shape, Fns)
fn csp_set_coro_info(f: i32, fns: const i32[:]) {
    let m = cor_module_of(f);
    let at = ty_array(vals[fns[0]].ty, fns.len);
    let cv = c_aggregate(at, fns);
    let gv = ig_new_gvar(m, at, true, LK_PRIVATE, cv, 0, dl_globals_as);
    module_append_global(gv);
    set_name(gv, str(val_name(f), ".resumers"));
    set_op(cs_switch_id(), 3, gv);
}

// replaceSwitchResumeCoroFree(Shape, Resume, Cleanup)
fn csp_replace_switch_resume_coro_free(resume: i32, cleanup: i32) {
    let fp = func_arg(resume, 0);
    irb_set_before(block_terminator(func_entry(resume)));
    let da = cor_switch_destroy_ptr(fp);
    let dfn = cor_load(T_PTR, da, "destroy");
    let cfn = ce_pointer_bitcast_or_addrspacecast(cleanup, vals[dfn].ty);
    let el = cor_icmp(COR_EQ, dfn, cfn, "is.elided");
    var frees: i32[>..<] = [];
    var u = first_use(fp);
    while u >= 0 { let us = uses[u].user; if cor_iid(us) == IID_coro_free { frees.push(us); } u = use_next(u); }
    for cf in frees {
        irb_set_before(cf);
        let r = irb_select(el, c_null(vals[cf].ty), fp, "coro.free", -1);
        rauw(cf, r);
        inst_erase_from_parent(cf);
    }
}

// SwitchCoroutineSplitter::split
fn csp_switch_split(f: i32) {
    csp_create_resume_entry_block(f);
    let rc = cor_switch_create_clone(f, ".resume", CK_SWITCH_RESUME);
    let dc = cor_switch_create_clone(f, ".destroy", CK_SWITCH_UNWIND);
    let cc = cor_switch_create_clone(f, ".cleanup", CK_SWITCH_CLEANUP);
    if cs_sw_noalloc_variant { csp_replace_switch_resume_coro_free(rc, cc); }
    csp_post_split_cleanup(rc);
    csp_post_split_cleanup(dc);
    csp_post_split_cleanup(cc);
    csp_update_coro_frame(rc, dc, cc);
    csp_clones.push(rc); csp_clones.push(dc); csp_clones.push(cc);
    csp_set_coro_info(f, csp_clones);
}

// SwitchCoroutineSplitter::createNoAllocVariant(F, Shape, Clones)
fn csp_create_noalloc_variant(f: i32) {
    let oft = globs[glob_of(f)].vty;
    var ps: i32[>..<] = [];
    for k in ty_fn_nparams(oft) { ps.push(ty_fn_param(oft, k)); }
    ps.push(T_PTR);
    let nft = ty_func_of(ty_fn_ret(oft), ps, (types[oft].flags & TF_VARARG) != 0);
    let m = cor_module_of(f);
    let nf = ig_new_function(m, nft, globs[glob_of(f)].linkage as i64, globs[glob_of(f)].addrspace as i64);
    let mark = vmm_mark();
    cl_vm = vmm_new_tracking();
    for k in func_nargs(f) { vmm_set(cl_vm, func_arg(f, k), func_arg(nf, k)); }
    let fidx = func_nargs(nf) - 1;
    cl_returns.clear();
    cl_clone_function_into(nf, f);
    if cs_begin >= 0 {
        let nb = vmm_get(cl_vm, cs_begin);
        cor_elide_coro_free(nb);
        cor_suppress_coro_allocs(cor_begin_id(nb));
        rauw(nb, func_arg(nf, fidx));
        inst_erase_from_parent(nb);
    }
    vmm_release(mark);
    module_append_global(nf);
    set_name(nf, str(val_name(f), ".noalloc"));
    func_update_iid(nf);
    let _ = cu_remove_unreachable_blocks(nf);
    globs[glob_of(nf)].attrs = cl_frame_ptr_attrs(globs[glob_of(nf)].attrs, fidx, cs_frame_size, cs_frame_align, false);
    csp_clones.push(nf);
    csp_set_coro_info(f, csp_clones);
    ig_set_linkage(nf, LK_INTERNAL);
}

// M->getFunctionList().insert(Before, NF) for a function not yet in the list (before = -1: the end)
fn csp_insert_function_before(nf: i32, before: i32) {
    if before < 0 { module_append_global(nf); return; }
    let m = globs[glob_of(nf)].module;
    let p = globs[glob_of(before)].prev;
    globs[glob_of(nf)].prev = p;
    globs[glob_of(nf)].next = before;
    globs[glob_of(before)].prev = nf;
    if p >= 0 { globs[glob_of(p)].next = nf; } else { modules[m].first_func = nf; }
}

// AnyRetconABI::splitCoroutine(F, Shape, Clones, TTI)
fn csp_retcon_split(f: i32) {
    cor_fn_remove_fn_attr(f, AK_NoReturn);
    globs[glob_of(f)].attrs = cor_alist_remove_attr(globs[glob_of(f)].attrs, 1, AK_NoAlias);
    globs[glob_of(f)].attrs = cor_alist_remove_attr(globs[glob_of(f)].attrs, 1, AK_NonNull);
    let id = cs_retcon_id();
    var raw: i32 = -1;
    if cs_rc_inline_storage {
        raw = cor_arg(id, 2);
    } else {
        irb_set_before(id);
        raw = cs_emit_alloc(c_int(T_I64, cs_frame_size));
        let _ = cor_store(raw, cor_arg(id, 2));
    }
    // TrackingVH on Shape.FramePtr: FramePtr is coro.begin, which follows the RAUW
    let fp_is_begin = cs_frame_ptr == cs_begin;
    rauw(cs_begin, raw);
    if fp_is_begin { cs_frame_ptr = raw; }
    var ret_bb: i32 = -1;
    var cphi: i32 = -1;
    var rphis: i32[>..<] = [];
    var rtys: i32[>..<] = [];
    cs_retcon_result_types(rtys);
    let next_f = globs[glob_of(f)].next;
    let m = cor_module_of(f);
    for idx in cs_suspends.len {
        let s = cs_suspends[idx];
        let cont = ig_new_function(m, cs_resume_fn_type(), LK_INTERNAL, globs[glob_of(f)].addrspace as i64);
        csp_insert_function_before(cont, next_f);
        set_name(cont, str(val_name(f), ".resume.", idx));
        func_update_iid(cont);
        csp_clones.push(cont);
        let sbb = inst_parent(s);
        let nsbb = split_block(sbb, s, "");
        let br = block_terminator(sbb);
        if ret_bb < 0 {
            ret_bb = create_block_after(f, block_prev(nsbb), "coro.return");
            cs_rc_return_block = ret_bb;
            irb_set_end(ret_bb);
            irb_dl = -1;
            cphi = irb_phi(vals[cont].ty, cs_suspends.len, "");
            for t in rtys { rphis.push(irb_phi(t, cs_suspends.len, "")); }
            let rt = ty_fn_ret(globs[glob_of(f)].vty);
            let cct = if rphis.len == 0 { rt } else { ty_struct_elem(rt, 0) };
            let casted = irb_cast(OP_BITCAST, cphi, cct, "", false);
            var rv = casted;
            if rphis.len > 0 {
                rv = irb_insertvalue(c_poison(rt), casted, [0], "");
                for k in rphis.len { rv = irb_insertvalue(rv, rphis[k], [(k + 1) as i32], ""); }
            }
            cor_ret(rv);
        }
        term_set_succ(br, 0, ret_bb);
        phi_add_incoming(cphi, cont, sbb);
        for k in rphis.len { phi_add_incoming(rphis[k], cb_arg(s, k), sbb); }
    }
    for idx in cs_suspends.len {
        cor_continuation_create_clone(f, str("resume.", idx), csp_clones[idx], cs_suspends[idx]);
    }
}

// replaceAsyncResumeFunction(Suspend, Continuation)
fn csp_replace_async_resume_function(s: i32, cont: i32) {
    let ri = strip_pointer_casts(cor_arg(s, 1));
    irb_set_before(ri);
    let v = cor_bit_or_pointer_cast(cont, T_PTR);
    rauw(ri, v);
    inst_erase_from_parent(ri);
    set_op(s, 1, c_poison(T_PTR));
}

// AsyncABI::splitCoroutine(F, Shape, Clones, TTI)
fn csp_async_split(f: i32) {
    cor_fn_remove_fn_attr(f, AK_NoReturn);
    globs[glob_of(f)].attrs = cor_alist_remove_attr(globs[glob_of(f)].attrs, 1, AK_NoAlias);
    globs[glob_of(f)].attrs = cor_alist_remove_attr(globs[glob_of(f)].attrs, 1, AK_NonNull);
    let id = cor_begin_id(cs_begin);
    irb_set_before(id);
    var fp = cor_bit_or_pointer_cast(cs_as_context, T_PTR);
    fp = cor_ptr_add(fp, c_int(T_I64, cs_as_frame_off), "async.ctx.frameptr");
    let fp_is_begin = cs_frame_ptr == cs_begin;
    rauw(cs_begin, fp);
    if fp_is_begin { cs_frame_ptr = fp; }
    let next_f = globs[glob_of(f)].next;
    let m = cor_module_of(f);
    for idx in cs_suspends.len {
        let s = cs_suspends[idx];
        let proj = strip_pointer_casts(cor_arg(s, 2));
        let pname = val_name(proj);
        var suffix: u8[>..] = [];
        if pname == "__swift_async_resume_project_context" { suffix.append(str("TQ", idx, "_")); }
        else if pname == "__swift_async_resume_get_context" { suffix.append(str("TY", idx, "_")); }
        else { suffix.append(str(".resume.", idx)); }
        let st = vals[s].ty;
        var ps: i32[>..<] = [];
        for k in ty_struct_n(st) { ps.push(ty_struct_elem(st, k)); }
        let fty = ty_func_of(T_VOID, ps, false);
        let cont = ig_new_function(m, fty, LK_INTERNAL, globs[glob_of(f)].addrspace as i64);
        csp_insert_function_before(cont, next_f);
        set_name(cont, str(val_name(f), suffix));
        func_update_iid(cont);
        csp_clones.push(cont);
        let sbb = inst_parent(s);
        let nsbb = split_block(sbb, s, "");
        let br = block_terminator(sbb);
        let ret_bb = create_block_after(f, block_prev(nsbb), "coro.return");
        term_set_succ(br, 0, ret_bb);
        irb_set_end(ret_bb);
        irb_dl = -1;
        let mtf = strip_pointer_casts(cor_arg(s, 3));
        var args: i32[>..<] = [];
        for k in 4..cb_nargs(s) { args.push(cb_arg(s, k)); }
        let tc = cor_create_musttail_call(inst_get_md(s, 0), mtf, args);
        cor_ret_void();
        let _ = inline_function(tc, false, true, false, false, false, -1);
        csp_replace_async_resume_function(s, cont);
    }
    for idx in cs_suspends.len {
        cor_continuation_create_clone(f, str("resume.", idx), csp_clones[idx], cs_suspends[idx]);
    }
}

// removeCoroEndsFromRampFunction / removeCoroIsInRampFromRampFunction
fn csp_remove_coro_ends_from_ramp() {
    if cs_abi != ABI_SWITCH { for e in cs_ends { cor_replace_coro_end(e, cs_frame_ptr, true); } }
    else { for e in cs_ends { inst_erase_from_parent(e); } }
}
fn csp_remove_in_ramp_from_ramp() { for ii in cs_in_ramp { rauw(ii, c_true()); inst_erase_from_parent(ii); } }

// hasSafeElideCaller(F)
fn csp_has_safe_elide_caller(f: i32) -> bool {
    var u = first_use(f);
    while u >= 0 {
        let us = uses[u].user;
        u = use_next(u);
        if !is_callbase(us) { continue; }
        let caller = inst_func(us);
        if cor_is_presplit(caller) && call_has_fn_attr(us, AK_CoroElideSafe) { return true; }
    }
    return false;
}

// doSplitCoroutine(F, Clones, ABI, TTI, OptimizeFrame)
fn csp_do_split(f: i32, optimize: bool) {
    for a in cs_awaits { csp_lower_await_suspend(a); }
    csp_simplify_suspend_points();
    cf_normalize_coroutine(f);
    cor_build_coroutine_frame(f, optimize);
    csp_replace_frame_size_and_alignment();
    let no_suspend = cs_suspends.len == 0;
    let noalloc = !no_suspend && cs_abi == ABI_SWITCH && csp_has_safe_elide_caller(f) && !func_has_fn_attr(f, AK_NoInline);
    if cs_abi == ABI_SWITCH { cs_sw_noalloc_variant = noalloc; }
    if no_suspend { csp_handle_no_suspend_coroutine(); }
    else if cs_abi == ABI_SWITCH { csp_switch_split(f); }
    else if cs_abi == ABI_RETCON || cs_abi == ABI_RETCON_ONCE { csp_retcon_split(f); }
    else { csp_async_split(f); }
    cor_replace_swift_error_ops(f, -1);
    var rs: i32[>..<] = [];
    cor_collect_dvrs(f, rs);
    ci_a2a_clear();
    for r in rs { cor_salvage_debug_info(r, false); }
    csp_remove_coro_ends_from_ramp();
    csp_remove_in_ramp_from_ramp();
    if noalloc { csp_create_noalloc_variant(f); }
}

// ---------------------------------------------------------------------------------------------
// LazyCallGraph::addSplitFunction / addSplitRefRecursiveFunctions

// getEdgeKind(OriginalFunction, NewFunction): a call edge if F calls NewF directly
fn csp_edge_is_call(f: i32, nf: i32) -> bool {
    var r = false;
    each_inst(f) { i => if !r && is_callbase(i) && called_function(i) == nf { r = true; } };
    return r;
}
// RefSCCs.insert(PostOrderRefSCCs.begin() + idx, rc) with RefSCCIndices updated
fn csp_insert_postorder(idx: i64, rc: i32) {
    iv_insert(lcg_postorder, idx, rc);
    for k in idx..iv_len(lcg_postorder) { lcg_rcs[iv_get(lcg_postorder, k)].pidx = k as i32; }
}
fn csp_new_scc_with(rc: i32, n: i32) -> i32 {
    let c = lcg_create_scc(rc);
    iv_push(lcg_sccs[c].nodes, n);
    return c;
}
fn lcg_add_split_function(f: i32, nf: i32) {
    let on = lcg_lookup(f);
    let oc = lcg_lookup_scc(on);
    let orc = lcg_sccs[oc].rc;
    let nn = lcg_get_node(nf);
    lcg_populate(nn);
    let call = csp_edge_is_call(f, nf);
    var nc: i32 = -1;
    let s = lcg_edges(nn);
    var i = lcg_next_edge(s, 0);
    while i < iv_len(s) {
        let e = iv_get(s, i);
        if call && lcg_e_call(e) && lcg_lookup_scc(lcg_e_node(e)) == oc {
            nc = oc;
            iv_push(lcg_sccs[oc].nodes, nn);
            break;
        }
        i = lcg_next_edge(s, i + 1);
    }
    if nc < 0 {
        i = lcg_next_edge(s, 0);
        while i < iv_len(s) {
            let e = iv_get(s, i);
            if lcg_lookup_rc(lcg_e_node(e)) == orc {
                nc = csp_new_scc_with(orc, nn);
                let at = if call { lcg_sccs[oc].idx as i64 } else { lcg_rc_size(orc) };
                iv_insert(lcg_rcs[orc].sccs, at, nc);
                for k in at..lcg_rc_size(orc) { lcg_sccs[lcg_rc_scc(orc, k)].idx = k as i32; }
                break;
            }
            i = lcg_next_edge(s, i + 1);
        }
    }
    if nc < 0 {
        let nrc = lcg_create_rc();
        nc = csp_new_scc_with(nrc, nn);
        lcg_sccs[nc].idx = 0;
        iv_push(lcg_rcs[nrc].sccs, nc);
        csp_insert_postorder(lcg_rcs[orc].pidx as i64, nrc);
    }
    lcg_set_scc(nn, nc);
    lcg_insert_edge_internal(on, nn, call);
}
fn lcg_add_split_ref_recursive_functions(f: i32, nfs: const i32[:]) {
    let on = lcg_lookup(f);
    let orc = lcg_lookup_rc(on);
    var exists_ref = false;
    for nf in nfs {
        let nn = lcg_get_node(nf);
        lcg_populate(nn);
        lcg_insert_edge_internal(on, nn, false);
        let s = lcg_edges(nn);
        var i = lcg_next_edge(s, 0);
        while i < iv_len(s) {
            if lcg_lookup_rc(lcg_e_node(iv_get(s, i))) == orc { exists_ref = true; break; }
            i = lcg_next_edge(s, i + 1);
        }
    }
    var nrc = orc;
    if !exists_ref {
        nrc = lcg_create_rc();
        csp_insert_postorder(lcg_rcs[orc].pidx as i64, nrc);
    }
    for nf in nfs {
        let nn = lcg_lookup(nf);
        let nc = csp_new_scc_with(nrc, nn);
        lcg_sccs[nc].idx = lcg_rc_size(nrc) as i32;
        iv_push(lcg_rcs[nrc].sccs, nc);
        lcg_set_scc(nn, nc);
    }
}

// updateCallGraphAfterCoroutineSplit(N, Shape, Clones, C, CG, AM, UR, FAM)
fn csp_update_call_graph(n: i32, c0: i32) -> i32 {
    var c = c0;
    let f = lcg_fn(n);
    if csp_clones.len > 0 {
        if cs_abi == ABI_SWITCH {
            if cs_sw_noalloc_variant {
                lcg_add_split_function(f, csp_clones[2]);
                lcg_add_split_function(f, csp_clones[1]);
                lcg_add_split_function(f, csp_clones[0]);
                for k in 3..csp_clones.len { lcg_add_split_function(f, csp_clones[k]); }
            } else {
                for cl in csp_clones { lcg_add_split_function(f, cl); }
            }
        } else {
            lcg_add_split_ref_recursive_functions(f, csp_clones);
        }
        c = cg_update_for_pass(c, n, false);
    }
    csp_post_split_cleanup(f);
    c = cg_update_for_pass(c, n, true);
    return c;
}

// ---------------------------------------------------------------------------------------------
// CoroSplitPass::run(C, AM, CG, UR); arg = OptimizeFrame

fn csp_prepare_fn(m: i32, name: const u8[:]) -> i32 {
    let f = cor_module_fn(m, name);
    if f >= 0 && has_uses(f) { return f; }
    return -1;
}

// replacePrepare(Prepare, CG, C)
fn csp_replace_prepare(prep: i32) {
    var castfn = cb_arg(prep, 0);
    let fnv = strip_pointer_casts(castfn);
    var us: i32[>..<] = [];
    var u = first_use(prep);
    while u >= 0 { us.push(uses[u].user); u = use_next(u); }
    for x in us {
        if is_dead(x) || !is_inst(x) || iop(x) != OP_BITCAST || vals[x].ty != vals[fnv].ty { continue; }
        rauw(x, fnv);
        inst_erase_from_parent(x);
    }
    rauw(prep, castfn);
    inst_erase_from_parent(prep);
    while is_inst(castfn) && iop(castfn) == OP_BITCAST {
        if has_uses(castfn) { break; }
        let nx = op(castfn, 0);
        inst_erase_from_parent(castfn);
        castfn = nx;
    }
}

fn coro_split_run_scc(c0: i32, optimize: bool) -> u32 {
    cor_irb_reset();
    if lcg_scc_size(c0) == 0 { return PA_ALL; }
    let m = globs[glob_of(lcg_fn(lcg_scc_node(c0, 0)))].module;
    cur_module = m;
    var preps: i32[>..<] = [];
    let p1 = csp_prepare_fn(m, "llvm.coro.prepare.retcon");
    if p1 >= 0 { preps.push(p1); }
    let p2 = csp_prepare_fn(m, "llvm.coro.prepare.async");
    if p2 >= 0 { preps.push(p2); }
    var coros: i32[>..<] = [];
    for k in lcg_scc_size(c0) { let n = lcg_scc_node(c0, k); if cor_is_presplit(lcg_fn(n)) { coros.push(n); } }
    if coros.len == 0 && preps.len == 0 { return PA_ALL; }
    var cur = c0;
    for n in coros {
        let f = lcg_fn(n);
        fam_enter(f);
        let _ = cu_remove_unreachable_blocks(f);
        cs_build(f);
        if cs_begin < 0 { continue; }
        // F.setSplittedCoroutine(): presplitcoroutine goes
        cor_fn_remove_fn_attr(f, AK_PresplitCoroutine);
        cs_init_abi();
        csp_clones.clear();
        csp_do_split(f, optimize);
        invalidate_function(f, PA_NONE);
        cur = csp_update_call_graph(n, cur);
        if cs_suspends.len > 0 {
            cwl_insert(cur);
            for cl in csp_clones { cwl_insert(lcg_lookup_scc(lcg_lookup(cl))); }
        } else if cs_abi == ABI_ASYNC {
            cwl_insert(c0);
        }
    }
    for p in preps {
        var calls: i32[>..<] = [];
        var u = first_use(p);
        while u >= 0 { calls.push(uses[u].user); u = use_next(u); }
        for ci in calls { csp_replace_prepare(ci); }
    }
    return PA_NONE;
}
