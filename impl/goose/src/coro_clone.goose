// The coroutine function cloner. Ports llvm/lib/Transforms/Coroutines/CoroCloner.h and from
// llvm/lib/Transforms/Coroutines/CoroSplit.cpp: BaseCloner::create, SwitchCloner::create, createCloneDeclaration,
// handleFinalSuspend, replaceRetconOrAsyncSuspendUses, replaceCoroSuspends, replaceCoroEnds (replaceCoroEnd,
// replaceFallthroughCoroEnd, replaceUnwindCoroEnd, markCoroutineAsDone, createSwitchIndexPtr), replaceCoroIsInRamp,
// replaceSwiftErrorOps, salvageDebugInfo, replaceEntryBlock, deriveNewFramePointer, updateScopeLine,
// addFramePointerAttrs; with CloneFunctionInto (llvm/lib/Transforms/Utils/CloneFunction.cpp, LocalChangesOnly)
// built from clone_function.goose / value_mapper.goose and funcspec.goose's metadata mapper (fm_*).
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
import dbgutil;
import aautil;
import value_mapper;
import clone_function;
import funcspec;
import ipo_globals;
import autoupgrade;
import build_libcalls;
import coro_base;
import coro_shape;
import coro_sci;
import coro_frame;
import coro_layout;
import coro_insert;
import profdata;
import inline_function;

let CK_SWITCH_RESUME = 0;
let CK_SWITCH_UNWIND = 1;
let CK_SWITCH_CLEANUP = 2;
let CK_CONTINUATION = 3;
let CK_ASYNC = 4;

var cl_orig: i32 = -1;
var cl_newf: i32 = -1;
var cl_vm: i32 = -1;
var cl_kind: i64 = 0;
var cl_suffix: u8[>..];
var cl_active: i32 = -1;          // ActiveSuspend
var cl_new_frame: i32 = -1;       // NewFramePtr
var cl_returns: i32[>..<];
var cl_dummies: i32[>..<];

fn cl_is_destroy() -> bool { cl_kind == CK_SWITCH_UNWIND || cl_kind == CK_SWITCH_CLEANUP }
fn cl_map(v: i32) -> i32 { vmm_get(cl_vm, v) }

// createSwitchIndexPtr / markCoroutineAsDone (on the irb_* insertion state)
fn cor_switch_index_ptr(fp: i32) -> i32 { cor_ptr_add(fp, c_int(T_I64, cs_sw_index_off), "index.addr") }
fn cor_switch_destroy_ptr(fp: i32) -> i32 { cor_ptr_add(fp, c_int(T_I64, cs_sw_destroy_off), "destroy.addr") }
fn cor_mark_coroutine_as_done(fp: i32) {
    let _ = cor_store(c_null(T_PTR), fp);
    if cs_sw_has_unwind_end && cs_sw_has_final {
        let iv = cs_index(cs_suspends.len - 1);
        let p = cor_switch_index_ptr(fp);
        let _ = cor_store(iv, p);
    }
}

// splitBasicBlock(End) + erase the new terminator: "Remove the rest of the block"
fn cor_cut_after(e: i32) {
    let bb = inst_parent(e);
    let _ = split_block(bb, e, "");
    inst_erase_from_parent(block_terminator(bb));
}
fn cor_ret_void() { let r = create_inst(OP_RET, T_VOID, []); irb_insert(r, "", false); }
fn cor_ret(v: i32) { let r = create_inst(OP_RET, T_VOID, [v]); irb_insert(r, "", false); }

// replaceFallthroughCoroEnd(End, Shape, FramePtr, InRamp)
fn cor_replace_fallthrough_end(e: i32, fp: i32, in_ramp: bool) {
    irb_set_before(e);
    if cs_abi == ABI_SWITCH {
        if in_ramp { return; }
        cor_ret_void();
    } else if cs_abi == ABI_ASYNC {
        if !cor_replace_coro_end_async(e) { return; }
    } else if cs_abi == ABI_RETCON_ONCE {
        if !cs_rc_inline_storage { cs_emit_dealloc(fp); }
        let rt = ty_fn_ret(cs_resume_fn_type());
        if !cor_end_has_results(e) {
            cor_ret_void();
        } else {
            let res = cor_end_results(e);
            let n = cb_nargs(res);
            if types[rt].kind == TK_STRUCT {
                var rv = c_poison(rt);
                for k in n { rv = irb_insertvalue(rv, cb_arg(res, k), [k as i32], ""); }
                cor_ret(rv);
            } else if n == 0 { cor_ret_void(); }
            else { cor_ret(cb_arg(res, 0)); }
            rauw(res, c_simple(VK_CTOKENNONE, T_TOKEN));
            inst_erase_from_parent(res);
        }
    } else {
        if !cs_rc_inline_storage { cs_emit_dealloc(fp); }
        let rt = ty_fn_ret(cs_resume_fn_type());
        let st = types[rt].kind == TK_STRUCT;
        let ct = if st { ty_struct_elem(rt, 0) } else { rt };
        var rv = c_null(ct);
        if st { rv = irb_insertvalue(c_poison(rt), rv, [0], ""); }
        cor_ret(rv);
    }
    cor_cut_after(e);
}

// replaceUnwindCoroEnd(End, Shape, FramePtr, InRamp)
fn cor_replace_unwind_end(e: i32, fp: i32, in_ramp: bool) {
    irb_set_before(e);
    if cs_abi == ABI_SWITCH {
        cor_mark_coroutine_as_done(fp);
        if in_ramp { return; }
    } else if cs_abi == ABI_RETCON || cs_abi == ABI_RETCON_ONCE {
        if !cs_rc_inline_storage { cs_emit_dealloc(fp); }
    }
    // a "funclet" bundle: cleanupret from the pad
    for k in cb_nbundles(e) {
        if sbytes(cb_bundle_tag(e, k)) != "funclet" { continue; }
        let from = op(e, cb_bundle_begin(e, k));
        let cr = create_inst(OP_CLEANUPRET, T_VOID, [from]);
        irb_insert(cr, "", false);
        let _ = split_block(inst_parent(e), e, "");
        inst_erase_from_parent(block_terminator(inst_parent(cr)));
    }
}

// replaceCoroEnd
fn cor_replace_coro_end(e: i32, fp: i32, in_ramp: bool) {
    if cor_end_is_unwind(e) { cor_replace_unwind_end(e, fp, in_ramp); } else { cor_replace_fallthrough_end(e, fp, in_ramp); }
    inst_erase_from_parent(e);
}

// ---------------------------------------------------------------------------------------------
// CloneFunctionInto(NewF, OrigF, VMap, LocalChangesOnly, Returns)

fn cl_clone_function_into(nf: i32, f: i32) {
    let g = glob_of(f);
    let ng = glob_of(nf);
    // CloneFunctionAttributesInto: copyAttributesFrom, keeping NewF's attribute list, then fn / ret attributes
    globs[ng].vis = globs[g].vis;
    globs[ng].unnamed = globs[g].unnamed;
    globs[ng].tls = globs[g].tls;
    globs[ng].dll = globs[g].dll;
    globs[ng].dso_local = globs[g].dso_local;
    globs[ng].partition = globs[g].partition;
    globs[ng].sanitizer = globs[g].sanitizer;
    globs[ng].align = globs[g].align;
    globs[ng].section = globs[g].section;
    globs[ng].cc = globs[g].cc;
    globs[ng].gc = globs[g].gc;
    if globs[g].has_personality != 0 || globs[g].has_prefix != 0 || globs[g].has_prologue != 0 {
        if nops(nf) == 0 { for k in 3 { add_op_slot(nf); } }
        if globs[g].has_personality != 0 { set_op(nf, 0, map_value(op(f, 0), cl_vm, RF_NO_MODULE_LEVEL_CHANGES)); globs[ng].has_personality = 1; }
        if globs[g].has_prefix != 0 { set_op(nf, 1, map_value(op(f, 1), cl_vm, RF_NO_MODULE_LEVEL_CHANGES)); globs[ng].has_prefix = 1; }
        if globs[g].has_prologue != 0 { set_op(nf, 2, map_value(op(f, 2), cl_vm, RF_NO_MODULE_LEVEL_CHANGES)); globs[ng].has_prologue = 1; }
    }
    // NewArgAttrs: the parameter attributes of the arguments VMap maps to arguments of NewF
    let ol = globs[g].attrs;
    var sets: i32[>..<] = [];
    sets.push(alist_fn(ol));
    sets.push(alist_ret(ol));
    for k in func_nargs(nf) { sets.push(0); }
    for k in func_nargs(f) {
        let na = vmm_get(cl_vm, func_arg(f, k));
        if na >= 0 && is_arg(na) { sets[2 + args_no[vals[na].sub] as i64] = alist_param(ol, k); }
    }
    globs[ng].attrs = alist_get(sets);
    globs[ng].is_decl = 0;
    // CloneFunctionMetadataInto + CloneFunctionBodyInto with the LocalChangesOnly identity predicate
    fm_vm = cl_vm;
    fm_sp = dinfo_func_subprogram(f);
    hm_clear(fm_inprog);
    var bb = func_first_block(f);
    while bb >= 0 {
        let cbb = clone_basic_block(bb, cl_vm, "", nf, false);
        vmm_set(cl_vm, bb, cbb);
        if sc_block_address_taken_cor(bb) { cor_not_ported("cloning a coroutine whose block addresses are taken"); }
        let t = block_terminator(cbb);
        if t >= 0 && iop(t) == OP_RET { cl_returns.push(t); }
        bb = block_next(bb);
    }
    for k in globs[g].nmd { fm_map(md_att[globs[g].md + 2 * k + 1]); }
    var cb = func_first_block(nf);
    while cb >= 0 {
        var i = block_first(cb);
        while i >= 0 { cl_premap_inst(i); i = inst_next(i); }
        cb = block_next(cb);
    }
    for k in globs[g].nmd {
        let kind = md_att[globs[g].md + 2 * k];
        let node = md_att[globs[g].md + 2 * k + 1];
        glob_add_md(nf, kind, fm_map(node));
    }
    cb = func_first_block(nf);
    while cb >= 0 {
        var i = block_first(cb);
        while i >= 0 {
            remap_instruction(i, cl_vm, 0);
            remap_dbg_record_range(i, cl_vm, 0);
            i = inst_next(i);
        }
        cb = block_next(cb);
    }
    fm_cleanup_retained_nodes(dinfo_func_subprogram(nf));
}
fn sc_block_address_taken_cor(bb: i32) -> bool {
    var u = first_use(bb);
    while u >= 0 { if vals[uses[u].user].kind == VK_BLOCKADDR { return true; } u = use_next(u); }
    return false;
}

// updateScopeLine(ActiveSuspend, SP)
fn cl_set_scope_line(sp: i32, line: i64) {
    let fi = di_field_index(DIK_SUBPROGRAM, "scopeLine");
    md_ops[mds[sp].ops + fi] = if line == 0 { -1 } else { md_int(line) };
}
fn cl_loc_file(dl: i32) -> i32 { di_slot(di_slot(dl, "scope"), "file") }
fn cl_scope_file(sc: i32) -> i32 { di_slot(sc, "file") }
fn cl_update_scope_line(act: i32, sp: i32) {
    if act < 0 { return; }
    let spfile = cl_scope_file(sp);
    let adl = inst_get_md(act, 0);
    let nx = inst_next(act);
    if nx < 0 {
        if adl >= 0 && spfile == cl_loc_file(adl) { cl_set_scope_line(sp, di_int(adl, "line")); }
        return;
    }
    var succ = nx;
    for rep in 2 {
        if iop(succ) != OP_BR { break; }
        succ = first_non_phi(term_succ(succ, 0));
    }
    while succ >= 0 {
        let dl = inst_get_md(succ, 0);
        if dl < 0 || di_int(dl, "line") == 0 { succ = inst_next(succ); continue; }
        if spfile == cl_loc_file(dl) { cl_set_scope_line(sp, di_int(dl, "line")); return; }
        break;
    }
    if adl >= 0 && spfile == cl_loc_file(adl) { cl_set_scope_line(sp, di_int(adl, "line")); }
}

// addFramePointerAttrs(Attrs, ParamIndex, Size, Alignment, NoAlias)
fn cl_frame_ptr_attrs(l: i32, idx: i64, size: i64, al: i64, noalias: bool) -> i32 {
    var xs: i32[>..<] = [];
    let old = alist_param(l, idx);
    for k in aset_n(old) { xs.push(aset_attr(old, k)); }
    xs.push(attr_enum(AK_NonNull));
    xs.push(attr_enum(AK_NoUndef));
    if noalias { xs.push(attr_enum(AK_NoAlias)); }
    xs.push(attr_int(AK_Alignment, al as u64));
    xs.push(attr_int(AK_Dereferenceable, size as u64));
    return cor_alist_with(l, 2 + idx, aset_get(xs));
}

// ---------------------------------------------------------------------------------------------
// BaseCloner steps

// handleFinalSuspend
fn cl_handle_final_suspend() {
    if cl_is_destroy() && cs_sw_has_unwind_end { return; }
    let sw = cl_map(cs_sw_resume_switch);
    let ncases = (nops(sw) - 2) / 2;
    let resume_bb = op(sw, 2 + 2 * (ncases - 1) + 1);
    sw_remove_case_raw(sw, ncases - 1);
    if cl_is_destroy() {
        let old_bb = inst_parent(sw);
        let new_bb = split_block(old_bb, sw, "Switch");
        irb_set_before(block_terminator(old_bb));
        if func_has_fn_attr(cl_newf, AK_CoroDestroyOnlyWhenComplete) {
            let br = create_inst(OP_BR, T_VOID, [resume_bb]);
            irb_insert(br, "", false);
        } else {
            let ld = cor_load(T_PTR, cl_new_frame, "");
            let cond = cor_icmp(COR_EQ, ld, c_null(T_PTR), "");
            let br = create_inst(OP_CONDBR, T_VOID, [cond, resume_bb, new_bb]);
            irb_insert(br, "", false);
        }
        inst_erase_from_parent(block_terminator(old_bb));
    }
}

// replaceRetconOrAsyncSuspendUses
fn cl_replace_retcon_or_async_suspend_uses() {
    let ns = cl_map(cl_active);
    if !has_uses(ns) { return; }
    var args: i32[>..<] = [];
    let first: i64 = if cs_abi == ABI_ASYNC { 0 } else { 1 };
    for k in first..func_nargs(cl_newf) { args.push(func_arg(cl_newf, k)); }
    if types[vals[ns].ty].kind != TK_STRUCT { rauw(ns, args[0]); return; }
    var us: i32[>..<] = [];
    var u = first_use(ns);
    while u >= 0 { us.push(uses[u].user); u = use_next(u); }
    for x in us {
        if is_dead(x) || iop(x) != OP_EXTRACTVALUE || insts[inst_of(x)].naux != 1 { continue; }
        rauw(x, args[ints[insts[inst_of(x)].aux]]);
        inst_erase_from_parent(x);
    }
    if !has_uses(ns) { return; }
    var ag = c_poison(vals[ns].ty);
    for k in args.len { ag = irb_insertvalue(ag, args[k], [k as i32], ""); }
    rauw(ns, ag);
}

// replaceCoroSuspends
fn cl_replace_coro_suspends() {
    if cs_abi != ABI_SWITCH { return; }
    let res = c_int(T_I8, if cl_is_destroy() { 1 } else { 0 });
    for s in cs_suspends {
        if s == cl_active { continue; }
        let ms = cl_map(s);
        rauw(ms, res);
        inst_erase_from_parent(ms);
    }
}

// replaceSwiftErrorOps(F, Shape, VMap); vm < 0: the original function
fn cor_replace_swift_error_ops(f: i32, vm: i32) {
    if cs_abi == ABI_ASYNC && cs_suspends.len == 0 { return; }
    var slot: i32 = -1;
    for op_ in cs_swifterr_ops {
        let mo = if vm >= 0 { vmm_get(vm, op_) } else { op_ };
        irb_set_before(mo);
        var res: i32 = -1;
        if cb_nargs(op_) == 0 {
            let vt: i32 = vals[op_].ty;
            if slot < 0 { slot = cor_swifterror_slot(f, vt, mo); irb_set_before(mo); }
            res = cor_load(vt, slot, "");
        } else {
            let v = cb_arg(mo, 0);
            if slot < 0 { slot = cor_swifterror_slot(f, vals[v].ty, mo); irb_set_before(mo); }
            let _ = cor_store(v, slot);
            res = slot;
        }
        rauw(mo, res);
        inst_erase_from_parent(mo);
    }
    if vm < 0 { cs_swifterr_ops.clear(); }
}
fn cor_swifterror_slot(f: i32, vt: i32, at: i32) -> i32 {
    for k in func_nargs(f) { if cor_fn_param_has(f, k, AK_SwiftError) { return func_arg(f, k); } }
    let e = func_entry(f);
    irb_set_at(e, first_non_phi(e), false);
    let a = cf_create_alloca(vt, 0, -1, "");
    insts[inst_of(a)].bits |= 2;
    return a;
}

// replaceCoroEnds / replaceCoroIsInRamp
fn cl_replace_coro_ends() { for ce in cs_ends { cor_replace_coro_end(cl_map(ce), cl_new_frame, false); } }
fn cl_replace_in_ramp() {
    for ii in cs_in_ramp { let n = cl_map(ii); rauw(n, c_false()); inst_erase_from_parent(n); }
}

// collectDbgVariableRecords(F)
fn cor_collect_dvrs(f: i32, out: i32[>..<]&) {
    out.clear();
    var b = func_first_block(f);
    while b >= 0 {
        var i = block_first(b);
        while i >= 0 {
            var r = inst_first_dbg(i);
            while r >= 0 { if dbgrecs[r].kind as i64 != DR_LABEL { out.push(r); } r = dbgrecs[r].next; }
            i = inst_next(i);
        }
        b = block_next(b);
    }
}

// BaseCloner::salvageDebugInfo
fn cl_salvage_debug_info() {
    var rs: i32[>..<] = [];
    cor_collect_dvrs(cl_newf, rs);
    ci_a2a_clear();
    let use_entry = cor_triple_is_64bit(cor_module_of(cl_orig));
    for r in rs { cor_salvage_debug_info(r, use_entry); }
    dt_recalculate(cl_newf, DT_DOM);
    let entry = func_entry(cl_newf);
    for r in rs {
        if dbgrecs[r].dead != 0 { continue; }
        let o = dbgrecs[r].owner;
        let rb = if o >= 0 { inst_parent(o) } else { -2 - o };
        if !cfr_block_reachable(entry, rb, true, false, false) { dbg_delete_record(r); continue; }
        var lops: i32[>..<] = [];
        dbg_location_ops(r, lops);
        if lops.len > 0 && is_inst(lops[0]) && iop(lops[0]) == OP_ALLOCA {
            var n = 0;
            var u = first_use(lops[0]);
            while u >= 0 {
                let us = uses[u].user;
                if is_inst(us) && iop(us) != OP_ALLOCA && cfr_block_reachable(entry, inst_parent(us), true, false, false) { n++; }
                u = use_next(u);
            }
            if n == 0 { dbg_delete_record(r); }
        }
    }
}
fn cor_triple_is_64bit(m: i32) -> bool {
    let t = modules[m].triple;
    if t < 0 { return false; }
    let s = sbytes(t);
    return find(s, "x86_64") == 0 || find(s, "aarch64") == 0 || find(s, "arm64") == 0 || find(s, "powerpc64") == 0 ||
        find(s, "riscv64") == 0 || find(s, "mips64") == 0 || find(s, "s390x") == 0 || find(s, "sparcv9") == 0 ||
        find(s, "wasm64") == 0 || find(s, "loongarch64") == 0 || find(s, "nvptx64") == 0 || find(s, "amdgcn") == 0;
}

// replaceEntryBlock
fn cl_replace_entry_block() {
    let entry = cl_map(cs_alloca_spill_bb);
    let old_entry = func_entry(cl_newf);
    set_name(entry, str("entry", cl_suffix));
    block_move_before(entry, old_entry);
    inst_erase_from_parent(block_terminator(entry));
    var br_to: i32 = -1;
    var u = first_use(entry);
    while u >= 0 { br_to = uses[u].user; u = use_next(u); }
    irb_set_before(br_to);
    let un = create_inst(OP_UNREACHABLE, T_VOID, []);
    irb_insert(un, "", false);
    inst_erase_from_parent(br_to);
    irb_set_end(entry);
    if cs_abi == ABI_SWITCH {
        let swbb = cl_map(cs_sw_resume_entry);
        let br = create_inst(OP_BR, T_VOID, [swbb]);
        irb_insert(br, "", false);
        block_move_after(swbb, entry);
    } else {
        let ms = cl_map(cl_active);
        let b = inst_next(ms);
        let br = create_inst(OP_BR, T_VOID, [term_succ(b, 0)]);
        irb_insert(br, "", false);
    }
    // static allocas still used but not reachable from the new entry move to it
    let f = cl_newf;
    dt_recalculate(f, DT_DOM);
    var mv: i32[>..<] = [];
    var bb = func_first_block(f);
    while bb >= 0 {
        var i = block_first(bb);
        while i >= 0 {
            if iop(i) == OP_ALLOCA && has_uses(i) && !dt_has_node(DT_DOM, bb) && is_cint(op(i, 0)) { mv.push(i); }
            i = inst_next(i);
        }
        bb = block_next(bb);
    }
    for i in mv { inst_move_before_head_or_end(i, entry); }
}
fn inst_move_before_head_or_end(i: i32, bb: i32) {
    let p = first_insertion_pt_cor(bb);
    if p >= 0 { inst_move_before_head(i, p); } else { inst_move_to_end(i, bb); }
}

// BaseCloner::create()
fn cl_create() {
    let f = cl_orig;
    let nf = cl_newf;
    cl_dummies.clear();
    cl_returns.clear();
    for k in func_nargs(f) {
        let a = func_arg(f, k);
        let d = create_inst(OP_FREEZE, vals[a].ty, [c_poison(vals[a].ty)]);
        cl_dummies.push(d);
        vmm_set(cl_vm, a, d);
    }
    let g = glob_of(nf);
    let saved_vis = globs[g].vis;
    let saved_unnamed = globs[g].unnamed;
    let saved_dll = globs[g].dll;
    let saved_linkage = globs[g].linkage as i64;
    ig_set_linkage(nf, LK_EXTERNAL);
    cl_clone_function_into(nf, f);
    let sp = dinfo_func_subprogram(nf);
    if sp >= 0 {
        cl_update_scope_line(cl_active, sp);
        let nln = md_string(val_name(nf));
        let li = di_field_index(DIK_SUBPROGRAM, "linkageName");
        md_ops[mds[sp].ops + li] = nln;
        let decl = di_slot(sp, "declaration");
        if decl >= 0 {
            var ops: i32[>..<] = [];
            for k in mds[decl].nops as i64 { ops.push(md_op(decl, k)); }
            ops[li] = nln;
            let nd = md_get(MK_DI, DIK_SUBPROGRAM as i32, ops, false);
            md_ops[mds[sp].ops + di_field_index(DIK_SUBPROGRAM, "declaration")] = nd;
        }
    }
    ig_set_linkage(nf, saved_linkage);
    globs[g].vis = saved_vis;
    globs[g].unnamed = saved_unnamed;
    globs[g].dll = saved_dll;
    if cs_abi == ABI_SWITCH { glob_set_md_remove(nf, MDK_FUNC_SANITIZE_C); }
    var nattrs: i32 = 0;
    if cs_abi == ABI_SWITCH {
        nattrs = alist_get([alist_fn(globs[glob_of(f)].attrs)]);
        nattrs = cl_frame_ptr_attrs(nattrs, 0, cs_frame_size, cs_frame_align, false);
    } else if cs_abi == ABI_ASYNC {
        nattrs = 0;
        if cor_fn_param_has(f, cs_as_context_argno, AK_SwiftAsync) {
            let ai = cor_cint(cor_arg(cl_active, 0)) as i64;
            let ci = ai & 0xff;
            nattrs = cor_alist_add_attr(nattrs, 2 + ci, attr_enum(AK_SwiftAsync));
            let si = ai >> 8;
            if si != 0 { nattrs = cor_alist_add_attr(nattrs, 2 + si, attr_enum(AK_SwiftSelf)); }
        }
        nattrs = cor_alist_with(nattrs, 0, alist_fn(globs[glob_of(f)].attrs));
    } else {
        nattrs = globs[glob_of(cs_rc_prototype)].attrs;
        let id = cs_retcon_id();
        nattrs = cl_frame_ptr_attrs(nattrs, 0, cor_cint(cor_arg(id, 0)) as i64, cor_cint(cor_arg(id, 1)) as i64, true);
    }
    if cs_abi == ABI_SWITCH || cs_abi == ABI_RETCON_ONCE {
        for r in cl_returns { let _ = cu_change_to_unreachable(r); }
    }
    globs[g].attrs = nattrs;
    globs[g].cc = cs_resume_fn_cc();
    cl_replace_entry_block();
    for rc0 in cs_symmetric {
        let rc = cl_map(rc0);
        // TTI.supportsTailCallFor: x86 supports it for these calls
        insts[inst_of(rc)].pred = 2;
        let bb = inst_parent(rc);
        let _ = split_block(bb, inst_next(rc), "");
        irb_set_before(block_terminator(bb));
        cor_ret_void();
        inst_erase_from_parent(block_terminator(bb));
    }
    let e = func_entry(nf);
    irb_set_at(e, block_first(e), false);
    if cs_abi == ABI_SWITCH { cl_new_frame = func_arg(nf, 0); }
    else if cs_abi == ABI_ASYNC { cl_new_frame = cl_async_frame_pointer(); }
    else if cs_abi == ABI_RETCON || cs_abi == ABI_RETCON_ONCE {
        let st = func_arg(nf, 0);
        if cs_rc_inline_storage { cl_new_frame = st; } else { cl_new_frame = cor_load(T_PTR, st, ""); }
    }
    let old_fp = cl_map(cs_frame_ptr);
    cor_take_name(cl_new_frame, old_fp);
    rauw(old_fp, cl_new_frame);
    let old_vf = cl_map(cs_begin);
    if old_vf != cl_new_frame { rauw(old_vf, cl_new_frame); }
    for d in cl_dummies {
        rauw(d, c_poison(vals[d].ty));
        drop_all_refs(d);
        val_set_dead(d);
    }
    if cs_abi == ABI_SWITCH { if cs_sw_has_final { cl_handle_final_suspend(); } }
    else { cl_replace_retcon_or_async_suspend_uses(); }
    cl_replace_coro_suspends();
    cor_replace_swift_error_ops(nf, cl_vm);
    cl_replace_coro_ends();
    cl_replace_in_ramp();
    cl_salvage_debug_info();
}
let MDK_FUNC_SANITIZE_C: i32 = 32;
fn glob_set_md_remove(f: i32, kind: i32) {
    let g = glob_of(f);
    let at = globs[g].md;
    let n = globs[g].nmd;
    var found = false;
    for k in n { if md_att[at + 2 * k] == kind { found = true; } }
    if !found { return; }
    let nat = md_att.len as i32;
    var cnt: i32 = 0;
    for k in n {
        if md_att[at + 2 * k] == kind { continue; }
        let a = md_att[at + 2 * k]; let b = md_att[at + 2 * k + 1];
        md_att.push(a); md_att.push(b); cnt++;
    }
    globs[g].md = nat;
    globs[g].nmd = cnt;
}

// createCloneDeclaration(OrigF, Shape, Suffix, InsertBefore = end, ActiveSuspend) for the switch ABI
fn cl_create_clone_declaration(f: i32, suffix: const u8[:]) -> i32 {
    let fty = cs_resume_fn_type();
    let m = cor_module_of(f);
    let nf = ig_new_function(m, fty, LK_INTERNAL, globs[glob_of(f)].addrspace as i64);
    module_append_global(nf);
    set_name(nf, str(val_name(f), suffix));
    func_update_iid(nf);
    return nf;
}

// SwitchCloner::createClone(OrigF, Suffix, Shape, FKind)
fn cor_switch_create_clone(f: i32, suffix: const u8[:], kind: i64) -> i32 {
    cl_orig = f;
    cl_kind = kind;
    cl_suffix.clear();
    cl_suffix.append(suffix);
    cl_active = -1;
    let mark = vmm_mark();
    cl_vm = vmm_new_tracking();
    cl_newf = cl_create_clone_declaration(f, suffix);
    cl_create();
    if kind == CK_SWITCH_CLEANUP { cor_elide_coro_free(cl_new_frame); }
    vmm_release(mark);
    return cl_newf;
}

// BaseCloner::createClone(OrigF, Suffix, Shape, NewF, ActiveSuspend, TTI) (continuation / async)
fn cor_continuation_create_clone(f: i32, suffix: const u8[:], nf: i32, active: i32) {
    cl_orig = f;
    cl_kind = if cs_abi == ABI_ASYNC { CK_ASYNC } else { CK_CONTINUATION };
    cl_suffix.clear();
    cl_suffix.append(suffix);
    cl_active = active;
    let mark = vmm_mark();
    cl_vm = vmm_new_tracking();
    cl_newf = nf;
    cl_create();
    vmm_release(mark);
}

// IRBuilder::CreateBitOrPointerCast
fn cor_bit_or_pointer_cast(v: i32, t: i32) -> i32 {
    let vt: i32 = vals[v].ty;
    if vt == t { return v; }
    if types[vt].kind == TK_PTR && types[t].kind == TK_INT { return irb_cast(OP_PTRTOINT, v, t, "", false); }
    if types[vt].kind == TK_INT && types[t].kind == TK_PTR { return irb_cast(OP_INTTOPTR, v, t, "", false); }
    return irb_cast(OP_BITCAST, v, t, "", false);
}
// coro::createMustTailCall(Loc, MustTailCallFn, TTI, Arguments, Builder)
fn cor_create_musttail_call(loc: i32, fnv: i32, args: const i32[:]) -> i32 {
    let fty = globs[glob_of(fnv)].vty;
    var cargs: i32[>..<] = [];
    for k in ty_fn_nparams(fty) {
        let a = args[k];
        let pt = ty_fn_param(fty, k);
        cargs.push(if vals[a].ty != pt { cor_bit_or_pointer_cast(a, pt) } else { a });
    }
    let c = cor_call(fnv, fty, cargs, "");
    insts[inst_of(c)].pred = 2;
    if loc >= 0 { inst_set_md(c, 0, loc); } else { inst_set_md(c, 0, -1); }
    insts[inst_of(c)].cc = globs[glob_of(fnv)].cc;
    return c;
}

// replaceCoroEndAsync(End): true if the coro.end block still needs the cleanup
fn cor_replace_coro_end_async(e: i32) -> bool {
    irb_set_before(e);
    if cor_iid(e) != IID_coro_end_async || cb_nargs(e) < 3 { cor_ret_void(); return true; }
    let ebb = inst_parent(e);
    let mbb = single_pred(ebb);
    if mbb < 0 { fatal("internal: coro.end.async: must have a single predecessor block"); }
    let mt = inst_prev(block_terminator(mbb));
    inst_move_before(mt, e);
    irb_set_before(e);
    cor_ret_void();
    let bb = inst_parent(e);
    let _ = split_block(bb, e, "");
    inst_erase_from_parent(block_terminator(bb));
    let _ = inline_function(mt, false, true, false, false, false, -1);
    return false;
}

// deriveNewFramePointer for the async ABI: the caller context from the projection function, inlined
fn cl_async_frame_pointer() -> i32 {
    let ci = (cor_cint(cor_arg(cl_active, 0)) as i64) & 0xff;
    let callee_ctx = func_arg(cl_newf, ci);
    let proj = strip_pointer_casts(cor_arg(cl_active, 2));
    let dl = inst_get_md(cl_map(cl_active), 0);
    let pfty = globs[glob_of(proj)].vty;
    let cc = cor_call(proj, pfty, [callee_ctx], "");
    insts[inst_of(cc)].cc = globs[glob_of(proj)].cc;
    inst_set_md(cc, 0, dl);
    let fpa = cor_ptr_add(cc, c_int(T_I64, cs_as_frame_off), "async.ctx.frameptr");
    let _ = inline_function(cc, false, true, false, false, false, -1);
    return fpa;
}

// funcspec's fm_premap_inst, with #dbg_assign records (their DIAssignID and address expression) too
fn cl_premap_inst(i: i32) {
    let ii = inst_of(i);
    for k in insts[ii].nmd { fm_map(md_att[insts[ii].md + 2 * k + 1]); }
    for k in nops(i) {
        let o = op(i, k);
        if o >= 0 && vals[o].kind == VK_MDVAL { fm_map(vals[o].sub); }
    }
    var r = inst_first_dbg(i);
    while r >= 0 {
        let x = dbgrecs[r];
        fm_map(x.dl);
        fm_map(x.dvar);
        fm_map(x.expr);
        if x.kind as i64 == DR_ASSIGN { fm_map(x.aid); fm_map(x.aexpr); }
        r = x.next;
    }
}
