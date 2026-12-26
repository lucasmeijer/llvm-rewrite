// Coroutine infrastructure and the small coroutine passes. Ports:
//   llvm/lib/Transforms/Coroutines/Coroutines.cpp (LowererBase::makeSubFnCall, declaresIntrinsics,
//     declaresAnyIntrinsic, elideCoroFree, suppressCoroAllocs, isSuspendBlock),
//   llvm/include/llvm/Transforms/Coroutines/CoroInstr.h (the Coro*Inst accessors as cor_* functions on calls),
//   llvm/lib/Transforms/Coroutines/CoroEarly.cpp (CoroEarlyPass, whole),
//   llvm/lib/Transforms/Coroutines/CoroCleanup.cpp (CoroCleanupPass with NoopCoroElider, whole),
//   llvm/lib/Transforms/Coroutines/CoroConditionalWrapper.cpp (declaresAnyIntrinsic is pm_declares_coro_intrinsic).
// Shape::analyze and the coro-split pieces live in coro_shape.goose / coro_frame.goose / coro_split.goose.
import std;
import ir;
import irutil;
import instinfo;
import calls;
import analyses;
import flags;
import dinfo;
import datalayout;
import intrinsics;
import gen_iids;
import gen_attrs;
import autoupgrade;
import build_libcalls;
import constfold;
import sroa;
import local;
import cfgutil;
import salvage;
import ipo_globals;
import ipo_args;
import sancov;
import tli;
import passmgr;
import simplifycfg;
import parser;
import ic;

fn cor_fatal(msg: const u8[:]) { fatal(str("LLVM ERROR: ", msg)); }
fn cor_not_ported(what: const u8[:]) { fatal(str("opt: coroutines: ", what, " is not supported by the Goose opt")); }

// ---------------------------------------------------------------------------------------------
// Small helpers

fn cor_module_fn(m: i32, name: const u8[:]) -> i32 {
    let v = symtab_lookup(modules[m].symtab, intern(name));
    if v >= 0 && is_func(v) { return v; }
    return -1;
}
// coro::declaresIntrinsics (non-overloaded: Intrinsic::getDeclarationIfExists = getFunction(name))
fn cor_declares(m: i32, names: const u8[:][:]) -> bool {
    for n in names { if cor_module_fn(m, n) >= 0 { return true; } }
    return false;
}
fn cor_module_of(f: i32) -> i32 { globs[glob_of(f)].module }

// IntrinsicInst::getIntrinsicID for a call (not an invoke); 0 otherwise
fn cor_iid(v: i32) -> i64 { if is_inst(v) && iop(v) == OP_CALL { call_iid(v) as i64 } else { 0 } }
fn cor_arg(c: i32, k: i64) -> i32 { cb_arg(c, k) }
fn cor_is_one(v: i32) -> bool { is_cint(v) && cint_lo(v) == 1 }
fn cor_cint(v: i32) -> u64 { cint_lo(v) }
fn cor_cint_s(v: i32) -> i64 { cint_sext(v) }

// Call-site attribute edits (CallBase::addFnAttr / removeFnAttr / addRetAttr)
fn cor_call_alist(c: i32) -> i32 { insts[inst_of(c)].attrs }
fn cor_alist_parts(l: i32, xs: i32[>..<]&) {
    xs.clear();
    xs.push(alist_fn(l));
    xs.push(alist_ret(l));
    if alists[l].n > 2 { for k in alists[l].n as i64 - 2 { xs.push(alist_param(l, k)); } }
}
fn cor_aset_add(s: i32, a: i32) -> i32 {
    var xs: i32[>..<] = [];
    for k in aset_n(s) { xs.push(aset_attr(s, k)); }
    xs.push(a);
    return aset_get(xs);
}
fn cor_aset_remove(s: i32, kind: i64) -> i32 {
    if !aset_has(s, kind) { return s; }
    var xs: i32[>..<] = [];
    for k in aset_n(s) { let x = aset_attr(s, k); if attrs[x].kind as i64 != kind { xs.push(x); } }
    return aset_get(xs);
}
// index: 0 = function, 1 = return, 2 + k = parameter k
fn cor_alist_with(l: i32, index: i64, s: i32) -> i32 {
    var xs: i32[>..<] = [];
    cor_alist_parts(l, xs);
    while xs.len <= index { xs.push(0); }
    xs[index] = s;
    return alist_get(xs);
}
fn cor_alist_get_at(l: i32, index: i64) -> i32 {
    if index == 0 { return alist_fn(l); }
    if index == 1 { return alist_ret(l); }
    return alist_param(l, index - 2);
}
fn cor_alist_add_attr(l: i32, index: i64, a: i32) -> i32 { cor_alist_with(l, index, cor_aset_add(cor_alist_get_at(l, index), a)) }
fn cor_alist_remove_attr(l: i32, index: i64, kind: i64) -> i32 {
    let s = cor_alist_get_at(l, index);
    if !aset_has(s, kind) { return l; }
    return cor_alist_with(l, index, cor_aset_remove(s, kind));
}
fn cor_call_add_fn_attr(c: i32, kind: i64) { insts[inst_of(c)].attrs = cor_alist_add_attr(cor_call_alist(c), 0, attr_enum(kind)); }
fn cor_call_remove_fn_attr(c: i32, kind: i64) { insts[inst_of(c)].attrs = cor_alist_remove_attr(cor_call_alist(c), 0, kind); }
fn cor_call_add_ret_attr(c: i32, kind: i64) { insts[inst_of(c)].attrs = cor_alist_add_attr(cor_call_alist(c), 1, attr_enum(kind)); }
fn cor_fn_add_fn_attr(f: i32, kind: i64) { globs[glob_of(f)].attrs = cor_alist_add_attr(globs[glob_of(f)].attrs, 0, attr_enum(kind)); }
fn cor_fn_remove_fn_attr(f: i32, kind: i64) { globs[glob_of(f)].attrs = cor_alist_remove_attr(globs[glob_of(f)].attrs, 0, kind); }
fn cor_fn_remove_param_attr(f: i32, k: i64, kind: i64) { globs[glob_of(f)].attrs = cor_alist_remove_attr(globs[glob_of(f)].attrs, 2 + k, kind); }
fn cor_fn_param_has(f: i32, k: i64, kind: i64) -> bool { aset_has(alist_param(globs[glob_of(f)].attrs, k), kind) }
fn cor_is_presplit(f: i32) -> bool { func_has_fn_attr(f, AK_PresplitCoroutine) }

// IRBuilder helpers on the sroa.goose irb_* insertion state
fn cor_icmp(p: i64, a: i32, b: i32, name: const u8[:]) -> i32 {
    if is_constant(a) && is_constant(b) {
        let r = cf_compare(p, a, b);
        if r >= 0 { return r; }
    }
    let iv = create_inst(OP_ICMP, cmp_result_ty(vals[a].ty), [a, b]);
    insts[inst_of(iv)].pred = p as u8;
    return irb_insert(iv, name, name.len > 0);
}
let COR_EQ = 32;
let COR_NE = 33;
fn cor_ptr_align() -> i64 { dl_align(T_PTR, true) }
// CreateLoad(Ty, Ptr, Name): the ABI alignment of Ty
fn cor_load(t: i32, p: i32, name: const u8[:]) -> i32 { irb_load(t, p, dl_align(t, true), false, name, name.len > 0) }
fn cor_store(v: i32, p: i32) -> i32 { irb_store(v, p, dl_align(vals[v].ty, true), false) }
fn cor_const_gep_i8(p: i32, off: i64, name: const u8[:]) -> i32 {
    return irb_gep(T_I8, p, [c_int(T_I32, off)], GEP_INBOUNDS | GEP_NUSW, name, name.len > 0);
}
// CallInst::Create(FTy, Callee, Args, "", InsertBefore) inserted through the irb state (name optional)
fn cor_call(f: i32, fty: i32, argsv: const i32[:], name: const u8[:]) -> i32 {
    var opsv: i32[>..<] = [];
    for a in argsv { opsv.push(a); }
    opsv.push(f);
    let iv = create_inst(OP_CALL, ty_fn_ret(fty), opsv);
    insts[inst_of(iv)].ty2 = fty;
    return irb_insert(iv, name, name.len > 0);
}
// a call created detached (CallInst::Create without an insertion point / with InsertBefore and no debug loc)
fn cor_call_before(f: i32, argsv: const i32[:], name: const u8[:], before: i32) -> i32 {
    let fty = globs[glob_of(f)].vty;
    var opsv: i32[>..<] = [];
    for a in argsv { opsv.push(a); }
    opsv.push(f);
    let iv = create_inst(OP_CALL, ty_fn_ret(fty), opsv);
    insts[inst_of(iv)].ty2 = fty;
    inst_insert_before(iv, before);
    if name.len > 0 { set_name(iv, name); }
    return iv;
}
fn cor_intr_decl(id: i64) -> i32 { au_get_declaration(id, []) }

// ---------------------------------------------------------------------------------------------
// CoroInstr.h accessors

let COR_RESUME_INDEX = 0;
let COR_DESTROY_INDEX = 1;
let COR_CLEANUP_INDEX = 2;

fn cor_is_any_suspend(v: i32) -> bool { let id = cor_iid(v); id == IID_coro_suspend || id == IID_coro_suspend_async || id == IID_coro_suspend_retcon }
fn cor_is_any_end(v: i32) -> bool { let id = cor_iid(v); id == IID_coro_end || id == IID_coro_end_async }
fn cor_is_begin(v: i32) -> bool { let id = cor_iid(v); id == IID_coro_begin || id == IID_coro_begin_custom_abi }
fn cor_is_any_id(v: i32) -> bool {
    let id = cor_iid(v);
    id == IID_coro_id || id == IID_coro_id_retcon || id == IID_coro_id_retcon_once || id == IID_coro_id_async
}
// CoroAwaitSuspendInst::classof: a CallBase whose called function is one of the await.suspend intrinsics
fn cor_is_await_suspend(v: i32) -> bool {
    if !is_callbase(v) { return false; }
    let f = called_function(v);
    if f < 0 { return false; }
    let id = func_iid(f);
    return id == IID_coro_await_suspend_void || id == IID_coro_await_suspend_bool || id == IID_coro_await_suspend_handle;
}
// CoroSuspendInst::isFinal / getCoroSave
fn cor_suspend_is_final(s: i32) -> bool { cor_iid(s) == IID_coro_suspend && cor_is_one(cor_arg(s, 1)) }
fn cor_suspend_save(s: i32) -> i32 {
    if cor_iid(s) != IID_coro_suspend { return -1; }
    let a = cor_arg(s, 0);
    if cor_iid(a) == IID_coro_save { return a; }
    return -1;
}
// AnyCoroEndInst
fn cor_end_is_unwind(e: i32) -> bool { cor_is_one(cor_arg(e, 1)) }
fn cor_end_is_fallthrough(e: i32) -> bool { !cor_end_is_unwind(e) }
fn cor_end_has_results(e: i32) -> bool { vals[cor_arg(e, 2)].kind != VK_CTOKENNONE }
fn cor_end_results(e: i32) -> i32 { cor_arg(e, 2) }
// CoroBeginInst
fn cor_begin_id(b: i32) -> i32 { cor_arg(b, 0) }
fn cor_begin_mem(b: i32) -> i32 { cor_arg(b, 1) }
// CoroIdInst::getInfo: (has a global info, post-split = initializer is an array)
fn cor_id_raw_info(id: i32) -> i32 { strip_pointer_casts(cor_arg(id, 3)) }
fn cor_id_is_post_split(id: i32) -> bool {
    let gv = cor_id_raw_info(id);
    if !is_gvar(gv) { return false; }
    if nops(gv) == 0 { return false; }
    let init = op(gv, 0);
    if init < 0 { return false; }
    if vals[init].kind == VK_CSTRUCT { return false; }
    return true;
}
fn cor_id_is_pre_split(id: i32) -> bool { !cor_id_is_post_split(id) }
// CoroIdInst::getPromise: null or the alloca
fn cor_id_promise(id: i32) -> i32 {
    let a = cor_arg(id, 1);
    if vals[a].kind == VK_CNULL { return -1; }
    let s = strip_pointer_casts(a);
    if !is_inst(s) || iop(s) != OP_ALLOCA { cor_fatal("coro.id promise is not an alloca"); }
    return s;
}
// AnyCoroIdInst::getCoroAlloc / getCoroBegin
fn cor_id_coro_alloc(id: i32) -> i32 {
    var u = first_use(id);
    while u >= 0 { let us = uses[u].user; if cor_iid(us) == IID_coro_alloc { return us; } u = use_next(u); }
    return -1;
}
fn cor_id_coro_begin(id: i32) -> i32 {
    var u = first_use(id);
    while u >= 0 { let us = uses[u].user; if cor_is_begin(us) { return us; } u = use_next(u); }
    cor_fatal("no coro.begin associated with coro.id");
    return -1;
}
// CoroIdInst::getCoroutine
fn cor_id_coroutine(id: i32) -> i32 { cor_strip_casts_and_aliases(cor_arg(id, 2)) }

// Value::stripPointerCastsAndAliases
fn cor_strip_casts_and_aliases(v0: i32) -> i32 {
    var v = v0;
    var n = 0;
    loop {
        let s = strip_pointer_casts(v);
        if vals[s].kind == VK_ALIAS && n < 64 { v = op(s, 0); n++; continue; }
        return s;
    }
    return v;
}

// ---------------------------------------------------------------------------------------------
// Coroutines.cpp

// LowererBase::makeSubFnCall(Arg, Index, InsertPt): call ptr @llvm.coro.subfn.addr(ptr %Arg, i8 Index)
fn cor_make_subfn_call(arg: i32, index: i64, before: i32) -> i32 {
    let fnv = cor_intr_decl(IID_coro_subfn_addr);
    return cor_call_before(fnv, [arg, c_int(T_I8, index)], "", before);
}

// coro::elideCoroFree(FramePtr)
fn cor_elide_coro_free(frame: i32) {
    var frees: i32[>..<] = [];
    var deads: i32[>..<] = [];
    var u = first_use(frame);
    while u >= 0 {
        let us = uses[u].user;
        let id = cor_iid(us);
        if id == IID_coro_free { frees.push(us); } else if id == IID_coro_dead { deads.push(us); }
        u = use_next(u);
    }
    let nullp = c_null(ty_ptr(0));
    for cf in frees { rauw(cf, nullp); inst_erase_from_parent(cf); }
    for cd in deads { inst_erase_from_parent(cd); }
}

// coro::suppressCoroAllocs(CoroId)
fn cor_suppress_coro_allocs(id: i32) {
    var cas: i32[>..<] = [];
    var u = first_use(id);
    while u >= 0 { let us = uses[u].user; if cor_iid(us) == IID_coro_alloc { cas.push(us); } u = use_next(u); }
    for ca in cas { rauw(ca, c_false()); inst_erase_from_parent(ca); }
}

// coro::isSuspendBlock
fn cor_is_suspend_block(bb: i32) -> bool { let f = block_first(bb); f >= 0 && cor_is_any_suspend(f) }

// ---------------------------------------------------------------------------------------------
// CoroEarly.cpp

// Lowerer::lowerResumeOrDestroy
fn ce_lower_resume_or_destroy(cb: i32, index: i64) {
    let addr = cor_make_subfn_call(cb_arg(cb, 0), index, cb);
    set_op(cb, nops(cb) - 1, addr);
}

// Lowerer::lowerCoroPromise
fn cor_lower_coro_promise(ii: i32) {
    let operand = cor_arg(ii, 0);
    var al = cor_cint(cor_arg(ii, 1)) as i64;
    if al < 1 { al = 1; }
    let sample = cor_struct_ty([T_PTR, T_PTR, T_I8]);
    var offset = align_to(dl_struct_offset(sample, 2), al);
    if cor_is_one(cor_arg(ii, 2)) { offset = -offset; }
    irb_set_before(ii);
    let r = cor_const_gep_i8(operand, offset, "");
    rauw(ii, r);
    inst_erase_from_parent(ii);
}

// Lowerer::lowerCoroDone
fn cor_lower_coro_done(ii: i32) {
    let operand = cor_arg(ii, 0);
    irb_set_before(ii);
    let ld = cor_load(T_PTR, operand, "");
    let cond = cor_icmp(COR_EQ, ld, c_null(T_PTR), "");
    rauw(ii, cond);
    inst_erase_from_parent(ii);
}

// Lowerer::lowerEarlyIntrinsics
fn cor_lower_early_intrinsics(f: i32) {
    var coro_id: i32 = -1;
    var coro_begin: i32 = -1;
    var frees: i32[>..<] = [];
    var has_suspend = false;
    var b = func_first_block(f);
    while b >= 0 {
        let nb = block_next(b);
        var i = block_first(b);
        while i >= 0 {
            let ni = inst_next(i);
            if is_callbase(i) {
                let id = call_iid(i) as i64;
                if id == IID_coro_begin || id == IID_coro_begin_custom_abi {
                    if coro_begin >= 0 { cor_fatal("coroutine should have exactly one defining @llvm.coro.begin"); }
                    coro_begin = i;
                } else if id == IID_coro_free {
                    frees.push(i);
                } else if id == IID_coro_suspend {
                    if cor_is_one(cb_arg(i, 1)) { cor_call_add_fn_attr(i, AK_NoDuplicate); }
                    has_suspend = true;
                } else if id == IID_coro_end_async || id == IID_coro_end {
                    if !cor_is_one(cb_arg(i, 1)) { cor_call_add_fn_attr(i, AK_NoDuplicate); }
                } else if id == IID_coro_id {
                    if cor_id_is_pre_split(i) {
                        // setCannotDuplicate(CII)
                        var u = first_use(i);
                        while u >= 0 {
                            let us = uses[u].user;
                            if is_inst(us) && cor_is_begin(us) { cor_call_add_fn_attr(us, AK_NoDuplicate); }
                            u = use_next(u);
                        }
                        // setCoroutineSelf
                        set_op(i, 2, f);
                        coro_id = i;
                    }
                } else if id == IID_coro_id_retcon || id == IID_coro_id_retcon_once || id == IID_coro_id_async {
                    cor_fn_add_fn_attr(f, AK_PresplitCoroutine);
                } else if id == IID_coro_resume {
                    ce_lower_resume_or_destroy(i, COR_RESUME_INDEX);
                } else if id == IID_coro_destroy {
                    ce_lower_resume_or_destroy(i, COR_DESTROY_INDEX);
                } else if id == IID_coro_promise {
                    cor_lower_coro_promise(i);
                } else if id == IID_coro_done {
                    cor_lower_coro_done(i);
                }
            }
            i = ni;
        }
        b = nb;
    }
    if coro_id >= 0 { for cf in frees { set_op(cf, 0, coro_id); } }
    if has_suspend {
        for k in func_nargs(f) {
            if cor_fn_param_has(f, k, AK_NoAlias) { cor_fn_remove_param_attr(f, k, AK_NoAlias); }
        }
    }
}

// CoroEarlyPass::run
fn coro_early_run(m: i32) -> u32 {
    cor_irb_reset();
    if !cor_declares(m, ["llvm.coro.id", "llvm.coro.id.retcon", "llvm.coro.id.retcon.once", "llvm.coro.id.async",
                         "llvm.coro.destroy", "llvm.coro.done", "llvm.coro.end", "llvm.coro.end.async",
                         "llvm.coro.free", "llvm.coro.promise", "llvm.coro.resume"]) {
        return PA_ALL;
    }
    var f = modules[m].first_func;
    while f >= 0 {
        let nf = globs[glob_of(f)].next;
        cor_lower_early_intrinsics(f);
        f = nf;
    }
    return PA_CFG;
}

// ---------------------------------------------------------------------------------------------
// CoroCleanup.cpp

// lowerSubFn: load the resume / destroy pointer out of the frame header { ptr, ptr }
fn cc_lower_subfn(subfn: i32) {
    irb_set_before(subfn);
    let frame = cor_arg(subfn, 0);
    let index = cor_cint_s(cor_arg(subfn, 1));
    let fty = cor_struct_ty([T_PTR, T_PTR]);
    let gep = irb_gep(fty, frame, [c_int(T_I32, 0), c_int(T_I32, index)], GEP_INBOUNDS | GEP_NUSW, "", false);
    let ld = cor_load(T_PTR, gep, "");
    rauw(subfn, ld);
}

// the first DICompileUnit of !llvm.dbg.cu (M.debug_compile_units_begin())
fn cor_first_debug_cu(m: i32) -> i32 {
    for &nm in named_mds {
        if nm.module != m || sbytes(nm.name) != "llvm.dbg.cu" || nm.nops == 0 { continue; }
        return md_ops[nm.ops];
    }
    return -1;
}

// buildDebugInfoForNoopResumeDestroyFunc
fn cc_build_noop_debug_info(m: i32, noop_fn: i32) {
    let cu = cor_first_debug_cu(m);
    if cu < 0 { return; }
    let types = md_get(MK_TUPLE, -1, [-1, -1], false);
    var stops: i32[>..<] = [];
    for k in dik_count[DIK_SUBROUTINETYPE] as i64 { stops.push(-1); }
    stops[di_field_index(DIK_SUBROUTINETYPE, "types")] = types;
    let spty = md_get(MK_DI, DIK_SUBROUTINETYPE as i32, stops, false);
    var spops: i32[>..<] = [];
    for k in dik_count[DIK_SUBPROGRAM] as i64 { spops.push(-1); }
    let nm = md_string(val_name(noop_fn));
    spops[di_field_index(DIK_SUBPROGRAM, "name")] = nm;
    spops[di_field_index(DIK_SUBPROGRAM, "linkageName")] = nm;
    spops[di_field_index(DIK_SUBPROGRAM, "file")] = di_slot(cu, "file");
    spops[di_field_index(DIK_SUBPROGRAM, "type")] = spty;
    spops[di_field_index(DIK_SUBPROGRAM, "flags")] = md_int(64);      // DIFlagArtificial
    spops[di_field_index(DIK_SUBPROGRAM, "spFlags")] = md_int(8);     // SPFlagDefinition
    spops[di_field_index(DIK_SUBPROGRAM, "unit")] = cu;
    let sp = md_get(MK_DI, DIK_SUBPROGRAM as i32, spops, true);
    glob_set_md(noop_fn, MDK_DBG, sp);
}

var cc_noop_coro: i32 = -1;

// Lowerer::lowerCoroNoop
fn cc_lower_coro_noop(m: i32, ii: i32) {
    if cc_noop_coro < 0 {
        let fty = ty_func_of(T_VOID, [T_PTR], false);
        let frame_ty = ty_named_struct(intern("NoopCoro.Frame"));
        let at = ints.len as i32;
        ints.push(T_PTR); ints.push(T_PTR);
        ty_set_body(frame_ty, at, 2, false);
        let noop_fn = san_create_with_default_attr(m, fty, LK_INTERNAL, "__NoopCoro_ResumeDestroy");
        cc_build_noop_debug_info(m, noop_fn);
        let entry = create_block_after(noop_fn, -1, "entry");
        let ret = create_inst(OP_RET, T_VOID, []);
        block_append_inst(entry, ret);
        globs[glob_of(noop_fn)].is_decl = 0;
        let c = c_aggregate(frame_ty, [noop_fn, noop_fn]);
        let gv = ig_new_gvar(m, frame_ty, true, LK_PRIVATE, c, 0, dl_globals_as);
        module_append_global(gv);
        set_name(gv, "NoopCoro.Frame.Const");
        globs[glob_of(gv)].sanitizer |= 3;   // setNoSanitizeMetadata: no_sanitize_address, no_sanitize_hwaddress
        cc_noop_coro = gv;
    }
    rauw(ii, cc_noop_coro);   // CreateBitCast(NoopCoro, ptr) folds to NoopCoro
}

// NoopCoroElider: a PtrUseVisitor over the uses of a coro.noop result
var nce_worklist: i32[>..<];     // use ids
var nce_visited = hm_new();

fn nce_enqueue_users(v: i32) {
    var u = first_use(v);
    while u >= 0 {
        if !hm_has(nce_visited, (u as i64) as u64) { hm_put(nce_visited, (u as i64) as u64, 1); nce_worklist.push(u); }
        u = use_next(u);
    }
}
// eraseFromWorklist
fn nce_erase_from_worklist(i: i32) {
    var k: i64 = 0;
    for j in nce_worklist.len {
        let u = nce_worklist[j];
        if uses[u].user != i { nce_worklist[k] = u; k++; }
    }
    nce_worklist.resize(k);
}
// tryEraseCallInvoke
fn nce_try_erase_call_invoke(i: i32) -> bool {
    if iop(i) == OP_CALL {
        nce_erase_from_worklist(i);
        inst_erase_from_parent(i);
        return true;
    }
    if iop(i) == OP_INVOKE {
        irb_set_before(i);
        let normal = invoke_normal_dest(i);
        let unwind = invoke_unwind_dest(i);
        let br = create_inst(OP_BR, T_VOID, [normal]);
        irb_insert(br, "", false);
        nce_erase_from_worklist(i);
        block_remove_predecessor(unwind, inst_parent(i), false);
        inst_erase_from_parent(i);
        return true;
    }
    return false;
}
// RecursivelyDeleteTriviallyDeadInstructions(V, nullptr, nullptr, AboutToDeleteCallback = eraseFromWorklist)
fn nce_recursively_delete_dead(v: i32) {
    if !is_inst(v) || is_dead(v) { return; }
    let save = local_have_tli;
    local_have_tli = false;
    if !is_instruction_trivially_dead(v) { local_have_tli = save; return; }
    var dead: i32[>..<] = [];
    dead.push(v);
    while dead.len > 0 {
        let i = dead.pop();
        if i < 0 || is_dead(i) { continue; }
        salvage_debug_info(i);
        nce_erase_from_worklist(i);
        for k in nops(i) {
            let ov = op(i, k);
            set_op(i, k, -1);
            if ov < 0 || !has_use_list(ov) || vals[ov].first_use >= 0 { continue; }
            if is_inst(ov) && is_instruction_trivially_dead(ov) { dead.push(ov); }
        }
        inst_erase_from_parent(i);
    }
    local_have_tli = save;
}
// User::getUniqueUndroppableUser
fn cor_unique_undroppable_user(v: i32) -> i32 {
    var r: i32 = -1;
    var u = first_use(v);
    while u >= 0 {
        let us = uses[u].user;
        let id = cor_iid(us);
        if !(id == IID_assume || id == IID_pseudoprobe) {
            if r >= 0 && r != us { return -1; }
            r = us;
        }
        u = use_next(u);
    }
    return r;
}
// NoopCoroElider::run(II)
fn nce_run(ii: i32) {
    nce_worklist.clear();
    hm_clear(nce_visited);
    nce_enqueue_users(ii);
    while nce_worklist.len > 0 {
        let u = nce_worklist.pop();
        let i = uses[u].user;
        if !is_inst(i) { continue; }
        let o = iop(i);
        if o == OP_LOAD { nce_enqueue_users(i); continue; }
        if o == OP_BITCAST || o == OP_ADDRSPACECAST { nce_enqueue_users(i); continue; }
        if o == OP_GEP { if has_uses(i) { nce_enqueue_users(i); } continue; }
        if !is_callbase(i) { continue; }
        let id = call_iid(i) as i64;
        if o == OP_CALL && id != 0 {
            // InstVisitor: memory intrinsics go to visitMemIntrinsic (nothing), the rest to visitIntrinsicInst
            if id == IID_memcpy || id == IID_memmove || id == IID_memset || id == IID_memcpy_inline || id == IID_memset_inline ||
               id == IID_memcpy_element_unordered_atomic || id == IID_memmove_element_unordered_atomic || id == IID_memset_element_unordered_atomic {
                continue;
            }
            if id == IID_coro_subfn_addr {
                let usr = cor_unique_undroppable_user(i);
                if usr < 0 { cor_fatal("coro-cleanup: broken module (coro.subfn.addr without a unique user)"); }
                if !nce_try_erase_call_invoke(usr) { continue; }
                nce_erase_from_worklist(i);
                inst_erase_from_parent(i);
            }
            continue;
        }
        // visitCallBase
        let v = uses[u].val;
        if v == cb_callee(i) {
            let _ = nce_try_erase_call_invoke(i);
            nce_recursively_delete_dead(v);
        }
    }
    nce_worklist.clear();
    hm_clear(nce_visited);
}

// Lowerer::lower
fn cc_lower(m: i32, f: i32) -> bool {
    let private_unprocessed = cor_is_presplit(f) && cor_has_local_linkage(f);
    var changed = false;
    var dead: i32[>..<] = [];
    var b = func_first_block(f);
    while b >= 0 {
        var i = block_first(b);
        while i >= 0 {
            let id = cor_iid(i);
            var hit = true;
            if id == 0 { hit = false; }
            else if id == IID_coro_begin || id == IID_coro_begin_custom_abi { rauw(i, cor_arg(i, 1)); }
            else if id == IID_coro_free { rauw(i, cor_arg(i, 1)); }
            else if id == IID_coro_dead { }
            else if id == IID_coro_alloc { rauw(i, c_true()); }
            else if id == IID_coro_async_resume { rauw(i, c_null(vals[i].ty)); }
            else if id == IID_coro_id || id == IID_coro_id_retcon || id == IID_coro_id_retcon_once || id == IID_coro_id_async {
                rauw(i, c_simple(VK_CTOKENNONE, T_TOKEN));
            } else if id == IID_coro_noop {
                nce_run(i);
                if has_uses(i) { cc_lower_coro_noop(m, i); }
            } else if id == IID_coro_subfn_addr {
                cc_lower_subfn(i);
            } else if id == IID_coro_suspend_retcon || id == IID_coro_is_in_ramp {
                if private_unprocessed { rauw(i, c_poison(vals[i].ty)); } else { hit = false; }
            } else if id == IID_coro_async_size_replace {
                let target = ig_init(cor_strip_casts_and_aliases(cor_arg(i, 0)));
                let source = ig_init(cor_strip_casts_and_aliases(cor_arg(i, 1)));
                let tsize = op(target, 1);
                let ssize = op(source, 1);
                if tsize != ssize {
                    let nfp = c_aggregate(vals[target].ty, [op(target, 0), ssize]);
                    rauw_with_constants(target, nfp);
                }
            } else { hit = false; }
            if hit {
                var seen = false;
                for d in dead { if d == i { seen = true; } }
                if !seen { dead.push(i); }
                changed = true;
            }
            i = inst_next(i);
        }
        b = block_next(b);
    }
    for d in dead { inst_erase_from_parent(d); }
    return changed;
}
fn cor_has_local_linkage(v: i32) -> bool { let l = globs[glob_of(v)].linkage as i64; l == LK_INTERNAL || l == LK_PRIVATE }

// The FunctionPassManager{SimplifyCFGPass()} CoroCleanup runs on a changed function: the pass instrumentation
// counts it for -opt-bisect-limit and skips optnone functions
fn cor_run_simplifycfg(f: i32) {
    if bisect_limit >= 0 {
        bisect_count++;
        let run = bisect_count <= bisect_limit;
        write_stderr(str("BISECT: ", if run { "" } else { "NOT " }, "running pass (", bisect_count, ") simplifycfg on ", val_name(f), "\n"));
        if !run { return; }
    }
    if func_has_fn_attr(f, AK_OptimizeNone) { return; }
    fam_enter(f);
    let pa = simplifycfg_run(f, scf_default_opts());
    invalidate_function(f, pa);
}

// CoroCleanupPass::run
fn coro_cleanup_run(m: i32) -> u32 {
    cor_irb_reset();
    if !cor_declares(m, ["llvm.coro.alloc", "llvm.coro.begin", "llvm.coro.subfn.addr", "llvm.coro.free",
                         "llvm.coro.dead", "llvm.coro.id", "llvm.coro.id.retcon", "llvm.coro.id.async",
                         "llvm.coro.id.retcon.once", "llvm.coro.noop", "llvm.coro.async.size.replace",
                         "llvm.coro.async.resume", "llvm.coro.begin.custom.abi"]) {
        return PA_ALL;
    }
    cc_noop_coro = -1;
    var f = modules[m].first_func;
    while f >= 0 {
        if cc_lower(m, f) {
            invalidate_function(f, PA_CFG);
            cor_run_simplifycfg(f);
        }
        f = globs[glob_of(f)].next;
    }
    return PA_NONE;
}
// StructType::get(Ctx, Elts) (literal, not packed)
fn cor_struct_ty(es: const i32[:]) -> i32 {
    let at = ints.len as i32;
    for e in es { ints.push(e); }
    return ty_struct_run(at, es.len, false);
}

// a fresh IRBuilder<> (no name prefix, no tracking, no debug location)
fn cor_irb_reset() { irb_set_prefix(""); irb_track = false; irb_dl = -1; irb_head = false; }
