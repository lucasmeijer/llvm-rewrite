// coro::Shape and the analyses CoroSplit builds the frame from. Ports:
//   llvm/lib/Transforms/Coroutines/Coroutines.cpp (Shape::analyze, invalidateCoroutine, cleanCoroutine,
//     SwitchABI::init, AnyRetconABI::init, AsyncABI::init, emitAlloc / emitDealloc, the checkWellFormed checks),
//   llvm/include/llvm/Transforms/Coroutines/CoroShape.h (the Shape accessors),
//   llvm/lib/Transforms/Coroutines/SuspendCrossingInfo.cpp + SuspendCrossingInfo.h (whole),
//   llvm/lib/Transforms/Coroutines/MaterializationUtils.cpp (whole: RematGraph, doRematerializations).
// The Shape is global state (cs_*): CoroSplit handles one coroutine at a time.
import std;
import ir;
import irutil;
import instinfo;
import calls;
import gen_iids;
import gen_attrs;
import intrinsics;
import datalayout;
import sroa;
import cfgutil;
import coro_base;

let ABI_SWITCH = 0;
let ABI_RETCON = 1;
let ABI_RETCON_ONCE = 2;
let ABI_ASYNC = 3;

var cs_f: i32 = -1;
var cs_begin: i32 = -1;
var cs_ends: i32[>..<];
var cs_in_ramp: i32[>..<];
var cs_sizes: i32[>..<];
var cs_aligns: i32[>..<];
var cs_suspends: i32[>..<];
var cs_awaits: i32[>..<];
var cs_symmetric: i32[>..<];
var cs_swifterr_ops: i32[>..<];
var cs_frames: i32[>..<];          // CoroFrames (analyze's out parameter)
var cs_unused_saves: i32[>..<];    // UnusedCoroSaves
var cs_abi: i64 = 0;
var cs_frame_align: i64 = 1;
var cs_frame_size: i64 = 0;
var cs_frame_ptr: i32 = -1;
var cs_alloca_spill_bb: i32 = -1;
// SwitchLowering
var cs_sw_resume_switch: i32 = -1;
var cs_sw_promise: i32 = -1;
var cs_sw_resume_entry: i32 = -1;
var cs_sw_index_ty: i32 = -1;
var cs_sw_destroy_off: i64 = 0;
var cs_sw_index_align: i64 = 0;
var cs_sw_index_off: i64 = 0;
var cs_sw_has_final: bool = false;
var cs_sw_has_unwind_end: bool = false;
var cs_sw_noalloc_variant: bool = false;
// RetconLowering
var cs_rc_prototype: i32 = -1;
var cs_rc_alloc: i32 = -1;
var cs_rc_dealloc: i32 = -1;
var cs_rc_return_block: i32 = -1;
var cs_rc_inline_storage: bool = false;
// AsyncLowering
var cs_as_context: i32 = -1;
var cs_as_cc: i32 = 0;
var cs_as_context_argno: i64 = 0;
var cs_as_header_size: i64 = 0;
var cs_as_context_align: i64 = 1;
var cs_as_frame_off: i64 = 0;
var cs_as_context_size: i64 = 0;
var cs_as_func_ptr: i32 = -1;

fn cs_clear() {
    cs_begin = -1;
    cs_ends.clear(); cs_in_ramp.clear(); cs_sizes.clear(); cs_aligns.clear(); cs_suspends.clear();
    cs_awaits.clear(); cs_symmetric.clear(); cs_swifterr_ops.clear();
    cs_frame_ptr = -1;
    cs_alloca_spill_bb = -1;
}

// Shape accessors
fn cs_switch_id() -> i32 { cor_begin_id(cs_begin) }
fn cs_retcon_id() -> i32 { cor_begin_id(cs_begin) }
fn cs_index(v: i64) -> i32 { c_int(cs_sw_index_ty, v) }
// getResumeFunctionType (not Async)
fn cs_resume_fn_type() -> i32 {
    if cs_abi == ABI_SWITCH { return ty_func_of(T_VOID, [T_PTR], false); }
    if cs_abi == ABI_RETCON || cs_abi == ABI_RETCON_ONCE { return globs[glob_of(cs_rc_prototype)].vty; }
    return -1;
}
fn cs_resume_fn_cc() -> i32 {
    if cs_abi == ABI_SWITCH { return 0; }
    if cs_abi == ABI_RETCON || cs_abi == ABI_RETCON_ONCE { return globs[glob_of(cs_rc_prototype)].cc; }
    return cs_as_cc;
}
fn cs_promise_alloca() -> i32 { if cs_abi == ABI_SWITCH { cs_sw_promise } else { -1 } }
// getInsertPtAfterFramePtr: (block, instruction or -1 = end, head bit)
fn cs_insert_pt_after_frame_ptr() -> i32, i32, bool {
    if is_inst(cs_frame_ptr) { return inst_parent(cs_frame_ptr), inst_next(cs_frame_ptr), true; }
    let e = func_entry(cs_f);
    return e, block_first(e), true;
}
// getRetconResultTypes: the struct return type's elements after the first
fn cs_retcon_result_types(out: i32[>..<]&) {
    out.clear();
    let rt = ty_fn_ret(globs[glob_of(cs_f)].vty);
    if types[rt].kind == TK_STRUCT { for k in 1..ty_struct_n(rt) { out.push(ty_struct_elem(rt, k)); } }
}
fn cs_retcon_resume_types(out: i32[>..<]&) {
    out.clear();
    let ft = globs[glob_of(cs_rc_prototype)].vty;
    for k in 1..ty_fn_nparams(ft) { out.push(ty_fn_param(ft, k)); }
}
fn ty_struct_n(t: i32) -> i64 { types[t].cnt }
fn ty_struct_elem(t: i32, k: i64) -> i32 { ints[types[t].a + k] }

// Shape::emitAlloc (retcon) with the irb_* insertion state
fn cs_emit_alloc(size0: i32) -> i32 {
    if cs_abi != ABI_RETCON && cs_abi != ABI_RETCON_ONCE { cor_fatal("can't allocate memory in this coroutine lowering"); }
    let af = cs_rc_alloc;
    let fty = globs[glob_of(af)].vty;
    let pt = ty_fn_param(fty, 0);
    var size = size0;
    if vals[size].ty != pt {
        let sb = types[vals[size].ty].n as i64;
        let db = types[pt].n as i64;
        size = irb_cast(if sb > db { OP_TRUNC } else { OP_ZEXT }, size, pt, "", false);
    }
    let c = cor_call(af, fty, [size], "");
    insts[inst_of(c)].cc = globs[glob_of(af)].cc;
    return c;
}
// Shape::emitDealloc
fn cs_emit_dealloc(p: i32) {
    if cs_abi != ABI_RETCON && cs_abi != ABI_RETCON_ONCE { cor_fatal("can't deallocate memory in this coroutine lowering"); }
    let df = cs_rc_dealloc;
    let fty = globs[glob_of(df)].vty;
    let c = cor_call(df, fty, [p], "");
    insts[inst_of(c)].cc = globs[glob_of(df)].cc;
}

// ---------------------------------------------------------------------------------------------
// checkWellFormed

fn cs_check_cint(v: i32, reason: const u8[:]) { if !is_cint(v) { cor_fatal(reason); } }
fn cs_fn_of(v: i32) -> i32 { let s = cor_strip_casts_and_aliases(v); if is_func(s) { s } else { -1 } }

// AnyCoroIdRetconInst::checkWellFormed
fn cs_retcon_id_check(id: i32) {
    cs_check_cint(cor_arg(id, 0), "size argument to coro.id.retcon.* must be constant");
    cs_check_cint(cor_arg(id, 1), "alignment argument to coro.id.retcon.* must be constant");
    let p = cs_fn_of(cor_arg(id, 3));
    if p < 0 { cor_fatal("llvm.coro.id.retcon.* prototype not a Function"); }
    let ft = globs[glob_of(p)].vty;
    if cor_iid(id) == IID_coro_id_retcon {
        let rt = ty_fn_ret(ft);
        var ok = false;
        if types[rt].kind == TK_PTR { ok = true; }
        else if types[rt].kind == TK_STRUCT {
            ok = (types[rt].flags & TF_OPAQUE) == 0 && ty_struct_n(rt) > 0 && types[ty_struct_elem(rt, 0)].kind == TK_PTR;
        }
        if !ok { cor_fatal("llvm.coro.id.retcon prototype must return pointer as first result"); }
        if rt != ty_fn_ret(globs[glob_of(inst_func(id))].vty) {
            cor_fatal("llvm.coro.id.retcon prototype return type must be same ascurrent function return type");
        }
    }
    if ty_fn_nparams(ft) == 0 || types[ty_fn_param(ft, 0)].kind != TK_PTR {
        cor_fatal("llvm.coro.id.retcon.* prototype must take pointer as its first parameter");
    }
    let a = cs_fn_of(cor_arg(id, 4));
    if a < 0 { cor_fatal("llvm.coro.* allocator not a Function"); }
    let aft = globs[glob_of(a)].vty;
    if types[ty_fn_ret(aft)].kind != TK_PTR { cor_fatal("llvm.coro.* allocator must return a pointer"); }
    if ty_fn_nparams(aft) != 1 || types[ty_fn_param(aft, 0)].kind != TK_INT { cor_fatal("llvm.coro.* allocator must take integer as only param"); }
    let d = cs_fn_of(cor_arg(id, 5));
    if d < 0 { cor_fatal("llvm.coro.* deallocator not a Function"); }
    let dft = globs[glob_of(d)].vty;
    if ty_fn_ret(dft) != T_VOID { cor_fatal("llvm.coro.* deallocator must return void"); }
    if ty_fn_nparams(dft) != 1 || types[ty_fn_param(dft, 0)].kind != TK_PTR { cor_fatal("llvm.coro.* deallocator must take pointer as only param"); }
}
// CoroIdAsyncInst::checkWellFormed
fn cs_async_id_check(id: i32) {
    cs_check_cint(cor_arg(id, 0), "size argument to coro.id.async must be constant");
    cs_check_cint(cor_arg(id, 1), "alignment argument to coro.id.async must be constant");
    cs_check_cint(cor_arg(id, 2), "storage argument offset to coro.id.async must be constant");
    if !is_gvar(cor_strip_casts_and_aliases(cor_arg(id, 3))) { cor_fatal("llvm.coro.id.async async function pointer not a global"); }
}
// CoroSuspendAsyncInst::checkWellFormed
fn cs_suspend_async_check(s: i32) {
    let f = strip_pointer_casts(cor_arg(s, 2));
    let ft = globs[glob_of(f)].vty;
    if types[ty_fn_ret(ft)].kind != TK_PTR {
        cor_fatal("llvm.coro.suspend.async resume function projection function must return a ptr type");
    }
    if ty_fn_nparams(ft) != 1 || types[ty_fn_param(ft, 0)].kind != TK_PTR {
        cor_fatal("llvm.coro.suspend.async resume function projection function must take one ptr type as parameter");
    }
}
// CoroAsyncEndInst::checkWellFormed
fn cs_end_async_check(e: i32) {
    if cb_nargs(e) < 3 { return; }
    let f = strip_pointer_casts(cor_arg(e, 2));
    if ty_fn_nparams(globs[glob_of(f)].vty) != cb_nargs(e) - 3 {
        cor_fatal("llvm.coro.end.async must tail call function argument type must match the tail arguments");
    }
}

// ---------------------------------------------------------------------------------------------
// Shape::analyze

fn cs_analyze(f: i32) {
    cs_clear();
    cs_f = f;
    cs_frames.clear();
    cs_unused_saves.clear();
    var has_final = false;
    var has_unwind_end = false;
    var final_idx: i64 = 0;
    var b = func_first_block(f);
    while b >= 0 {
        var i = block_first(b);
        while i >= 0 {
            if cor_is_await_suspend(i) {
                cs_awaits.push(i);
            } else {
                let id = cor_iid(i);
                if id == IID_coro_size { cs_sizes.push(i); }
                else if id == IID_coro_align { cs_aligns.push(i); }
                else if id == IID_coro_frame { cs_frames.push(i); }
                else if id == IID_coro_save { if !has_uses(i) { cs_unused_saves.push(i); } }
                else if id == IID_coro_suspend_async { cs_suspend_async_check(i); cs_suspends.push(i); }
                else if id == IID_coro_suspend_retcon { cs_suspends.push(i); }
                else if id == IID_coro_suspend {
                    cs_suspends.push(i);
                    if cor_suspend_is_final(i) {
                        if has_final { cor_fatal("Only one suspend point can be marked as final"); }
                        has_final = true;
                        final_idx = cs_suspends.len - 1;
                    }
                } else if id == IID_coro_begin || id == IID_coro_begin_custom_abi {
                    let cid = cor_begin_id(i);
                    if cor_iid(cid) == IID_coro_id && !cor_id_is_pre_split(cid) {
                        // ignore coro ids that aren't pre-split
                    } else {
                        if cs_begin >= 0 { cor_fatal("coroutine should have exactly one defining @llvm.coro.begin"); }
                        cor_call_add_ret_attr(i, AK_NonNull);
                        cor_call_add_ret_attr(i, AK_NoAlias);
                        cor_call_remove_fn_attr(i, AK_NoDuplicate);
                        cs_begin = i;
                    }
                } else if id == IID_coro_end_async || id == IID_coro_end {
                    cs_ends.push(i);
                    if id == IID_coro_end_async { cs_end_async_check(i); }
                    if cor_end_is_unwind(i) { has_unwind_end = true; }
                    if cor_end_is_fallthrough(i) && id == IID_coro_end {
                        if cs_ends.len > 1 {
                            if cor_end_is_fallthrough(cs_ends[0]) { cor_fatal("Only one coro.end can be marked as fallthrough"); }
                            let t = cs_ends[0];
                            cs_ends[0] = cs_ends[cs_ends.len - 1];
                            cs_ends[cs_ends.len - 1] = t;
                        }
                    }
                } else if id == IID_coro_is_in_ramp { cs_in_ramp.push(i); }
            }
            i = inst_next(i);
        }
        b = block_next(b);
    }
    if cs_begin < 0 { return; }
    let cid = cor_begin_id(cs_begin);
    let iid = cor_iid(cid);
    if iid == IID_coro_id {
        cs_abi = ABI_SWITCH;
        cs_sw_has_final = has_final;
        cs_sw_has_unwind_end = has_unwind_end;
        cs_sw_noalloc_variant = false;
        cs_sw_resume_switch = -1;
        cs_sw_promise = cor_id_promise(cid);
        cs_sw_resume_entry = -1;
        if has_final && final_idx != cs_suspends.len - 1 {
            let t = cs_suspends[final_idx];
            cs_suspends[final_idx] = cs_suspends[cs_suspends.len - 1];
            cs_suspends[cs_suspends.len - 1] = t;
        }
    } else if iid == IID_coro_id_async {
        cs_abi = ABI_ASYNC;
        cs_async_id_check(cid);
        let argno = cor_cint(cor_arg(cid, 2)) as i64;
        cs_as_context = func_arg(inst_func(cid), argno);
        cs_as_context_argno = argno;
        cs_as_header_size = cor_cint(cor_arg(cid, 0)) as i64;
        cs_as_context_align = cor_cint(cor_arg(cid, 1)) as i64;
        cs_as_func_ptr = strip_pointer_casts(cor_arg(cid, 3));
        cs_as_cc = globs[glob_of(f)].cc;
    } else if iid == IID_coro_id_retcon || iid == IID_coro_id_retcon_once {
        cs_abi = if iid == IID_coro_id_retcon { ABI_RETCON } else { ABI_RETCON_ONCE };
        cs_retcon_id_check(cid);
        cs_rc_prototype = cs_fn_of(cor_arg(cid, 3));
        cs_rc_alloc = cs_fn_of(cor_arg(cid, 4));
        cs_rc_dealloc = cs_fn_of(cor_arg(cid, 5));
        cs_rc_return_block = -1;
        cs_rc_inline_storage = false;
    } else {
        cor_fatal("coro.begin is not dependent on a coro.id call");
    }
}

// Shape::invalidateCoroutine
fn cs_invalidate_coroutine() {
    let poison = c_poison(ty_ptr(0));
    for cf in cs_frames { rauw(cf, poison); inst_erase_from_parent(cf); }
    cs_frames.clear();
    for s in cs_suspends {
        rauw(s, c_poison(vals[s].ty));
        let save = cor_suspend_save(s);
        if save >= 0 { inst_erase_from_parent(save); }
        inst_erase_from_parent(s);
    }
    cs_suspends.clear();
    for e in cs_ends { let _ = cu_change_to_unreachable(e); }
}

// Shape::cleanCoroutine
fn cs_clean_coroutine() {
    for cf in cs_frames { rauw(cf, cs_begin); inst_erase_from_parent(cf); }
    cs_frames.clear();
    for s in cs_unused_saves { inst_erase_from_parent(s); }
    cs_unused_saves.clear();
}

// Shape(F)
fn cs_build(f: i32) {
    cs_analyze(f);
    if cs_begin < 0 { cs_invalidate_coroutine(); return; }
    cs_clean_coroutine();
}

// SwitchABI::init: every suspend needs a coro.save
fn cs_switch_init() {
    for s in cs_suspends {
        if cor_iid(s) != IID_coro_suspend { cor_fatal("coro.id must be paired with coro.suspend"); }
        if cor_suspend_save(s) < 0 {
            let fnv = cor_intr_decl(IID_coro_save);
            let save = cor_call_before(fnv, [cs_begin], "", s);
            set_op(s, 0, save);
        }
    }
}

// AnyRetconABI::init
fn cs_retcon_init() {
    var rtys: i32[>..<] = [];
    var stys: i32[>..<] = [];
    cs_retcon_result_types(rtys);
    cs_retcon_resume_types(stys);
    for s in cs_suspends {
        if cor_iid(s) != IID_coro_suspend_retcon { cor_fatal("coro.id.retcon.* must be paired with coro.suspend.retcon"); }
        let na = cb_nargs(s);
        var k: i64 = 0;
        while k < na && k < rtys.len {
            let v = cb_arg(s, k);
            let st = vals[v].ty;
            if st != rtys[k] {
                if cor_is_bitcastable(st, rtys[k]) {
                    let bc = create_inst(OP_BITCAST, rtys[k], [v]);
                    inst_insert_before(bc, s);
                    set_op(s, k, bc);
                    k++;
                    continue;
                }
                cor_fatal("argument to coro.suspend.retcon does not match corresponding prototype function result");
            }
            k++;
        }
        if na != rtys.len { cor_fatal("wrong number of arguments to coro.suspend.retcon"); }
        let srt = vals[s].ty;
        var n: i64 = 0;
        if srt == T_VOID { n = 0; } else if types[srt].kind == TK_STRUCT { n = ty_struct_n(srt); } else { n = 1; }
        if n != stys.len { cor_fatal("wrong number of results from coro.suspend.retcon"); }
        for j in n {
            let t = if types[srt].kind == TK_STRUCT { ty_struct_elem(srt, j) } else { srt };
            if t != stys[j] { cor_fatal("result from coro.suspend.retcon does not match corresponding prototype function param"); }
        }
    }
}
// CastInst::isBitCastable for the first-class types that show up here
fn cor_is_bitcastable(a: i32, b: i32) -> bool {
    if a == b { return true; }
    let ka = types[a].kind;
    let kb = types[b].kind;
    if ka == TK_PTR && kb == TK_PTR { return types[a].n == types[b].n; }
    if ka == TK_STRUCT || kb == TK_STRUCT || ka == TK_ARRAY || kb == TK_ARRAY { return false; }
    if ka == TK_PTR || kb == TK_PTR { return false; }
    return dl_size_bits(a) == dl_size_bits(b) && dl_size_bits(a) > 0;
}

fn cs_init_abi() {
    if cor_iid(cs_begin) == IID_coro_begin_custom_abi { cor_fatal("Custom ABI not found amoung those specified"); }
    if cs_abi == ABI_SWITCH { cs_switch_init(); }
    else if cs_abi == ABI_RETCON || cs_abi == ABI_RETCON_ONCE { cs_retcon_init(); }
}
