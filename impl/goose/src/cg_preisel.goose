// PreISelIntrinsicLowering: port of llvm/lib/CodeGen/PreISelIntrinsicLowering.cpp (lowerIntrinsics, forEachCall,
// expandMemIntrinsicUses' decisions), as the legacy pass runs it in llc for x86-64 ELF.
// Ported: is.constant / objectsize (lowerConstantIntrinsics per function, LowerConstantIntrinsics.cpp) and the
// memcpy / memmove / memset cases that keep the libcall (every size: X86 has no inline-size threshold and the
// libcalls exist), load.relative (lowerLoadRelative), the ObjC ARC intrinsics (lowerObjCCall, with
// ObjCARCInstKind's GetFunctionClass / IsAlwaysTail / IsNeverTail for the tail kind). The expansions
// (memcpy.inline / memset.inline with a variable length, memset.pattern, VP intrinsics, scalable-vector math loops,
// ptrauth, protected.field.ptr) fail loudly.
import std;
import ir;
import irutil;
import instinfo;
import calls;
import gen_iids;
import lower_constant_intrinsics;
import sroa;
import gen_attrs;
import autoupgrade;
import build_libcalls;
import cg_lower_mem;
import cg_expand_vp;
import tti;

fn cgpi_np(what: const u8[:]) {
    fatal(str("llc: pre-isel-intrinsic-lowering of ", what, " is not implemented yet in the Goose llc"));
}

// any call to fv (a use whose user is a call)
fn cgpi_has_call_use(fv: i32) -> bool {
    var u = vals[fv].first_use;
    while u >= 0 {
        let us = use_user(u);
        if is_inst(us) && iop(us) == OP_CALL { return true; }
        u = use_next(u);
    }
    return false;
}

// expandLoopTrap(Intr): a looptrap reached only through side-effect-free code from a conditional branch becomes a
// cond.loop on the branch's condition there; every looptrap becomes cond.loop(true)
fn cgpi_expand_loop_trap(f: i32) -> bool {
    var calls_: i32[>..<] = [];
    var u = vals[f].first_use;
    while u >= 0 { calls_.push(uses[u].user); u = uses[u].next; }
    for c in calls_ {
        let bb = inst_parent(c);
        var pure = bb != func_entry(inst_func(c));
        var i = block_first(bb);
        while pure && i != c { if inst_may_have_side_effects(i) { pure = false; } i = inst_next(i); }
        if pure {
            var preds: i32[>..<] = [];
            each_pred(bb) { p => preds.push(p); };
            for p in preds {
                let bi = block_terminator(p);
                if iop(bi) != OP_CONDBR { continue; }
                irb_set_prefix("");
                irb_set_before(bi);
                var cond: i32 = -1;
                if term_succ(bi, 0) == bb {
                    cond = op(bi, 0);
                    set_op(bi, 0, c_int(T_I1, 0));
                } else {
                    // CreateNot: xor with true (constants fold)
                    cond = irb_binop(OP_XOR, op(bi, 0), c_int(T_I1, -1), "", false);
                    set_op(bi, 0, c_int(T_I1, -1));
                }
                let none: i32[0] = [];
                let a: i32[1] = [cond];
                irb_intrinsic_call(IID_cond_loop, none[..], a[..], none[..]);
            }
        }
        irb_set_prefix("");
        irb_set_before(c);
        let none: i32[0] = [];
        let t = c_int(T_I1, -1);
        let a: i32[1] = [t];
        irb_intrinsic_call(IID_cond_loop, none[..], a[..], none[..]);
        inst_erase_from_parent(c);
    }
    return true;
}

fn pre_isel_intrinsic_lowering_run(m: i32) -> bool {
    var changed = false;
    lm_begin_module();
    var f = modules[m].first_func;
    while f >= 0 {
        let nf = globs[glob_of(f)].next;
        let id = func_iid(f) as i32;
        let name = val_name(f);
        if id == IID_memcpy_inline || id == IID_memset_inline || id == IID_experimental_memset_pattern {
            // memcpy.inline / memset.inline: only a non-constant length is expanded here
            if lm_expand_mem_intrinsic_uses(f, id as i64) { changed = true; }
        } else if id == IID_cond_loop {
            // X86TargetMachine::canLowerCondLoop(): nothing to expand
        } else if id == IID_looptrap {
            if cgpi_expand_loop_trap(f) { changed = true; }
        } else if id == IID_ptrauth_sign || id == IID_ptrauth_auth || id == IID_protected_field_ptr {
            if vals[f].first_use >= 0 { cgpi_np(name); }
        } else if id == IID_load_relative {
            if cgpi_lower_load_relative(f) { changed = true; }
        } else if id == IID_is_constant || id == IID_objectsize {
            // forEachCall: each call's function is lowered whole (lowerConstantIntrinsics with DT = null); calls
            // left behind (unreachable code) are skipped
            var last: i32 = -1;
            while vals[f].first_use >= 0 && (last < 0 || use_next(last) >= 0) {
                let cu = if last >= 0 { use_next(last) } else { vals[f].first_use };
                var removed = false;
                let us = use_user(cu);
                if is_inst(us) && iop(us) == OP_CALL {
                    let pf = inst_func(us);
                    if lower_constant_intrinsics_run(pf) != PA_ALL { removed = true; changed = true; }
                }
                if !removed { last = cu; }
            }
        } else if evp_is_vp(id as i64) {
            if cgpi_expand_vp_calls(f) { changed = true; }
        } else if id != 0 && (starts_with(name, "llvm.vp.") || starts_with(name, "llvm.experimental.vp.")) {
            if vals[f].first_use >= 0 { cgpi_np(name); }
        } else if id != 0 && starts_with(name, "llvm.objc.") {
            let rt = cgpi_objc_runtime_name(id);
            if rt.len > 0 {
                if cgpi_lower_objc_call(f, id, rt, id == IID_objc_release || id == IID_objc_retain) { changed = true; }
            } else if cgpi_has_call_use(f) { cgpi_np(name); }
        } else if id >= IID_acos && id <= IID_tanh && cgpi_is_unary_math(id) {
            var u = vals[f].first_use;
            while u >= 0 {
                let us = use_user(u);
                if is_inst(us) && iop(us) == OP_CALL && types[vals[cb_arg(us, 0)].ty].kind == TK_SVEC { cgpi_np(name); }
                u = use_next(u);
            }
        }
        f = nf;
    }
    return changed;
}

// forEachCall(F, expandVectorPredicationIntrinsic): a call that was only updated stays and is not visited again
fn cgpi_expand_vp_calls(f: i32) -> bool {
    var changed = false;
    var last: i32 = -1;
    while vals[f].first_use >= 0 && (last < 0 || use_next(last) >= 0) {
        let cu = if last >= 0 { use_next(last) } else { vals[f].first_use };
        var removed = false;
        let us = use_user(cu);
        if is_inst(us) && iop(us) == OP_CALL {
            let pf = inst_func(us);
            tti_init_function(pf, globs[glob_of(pf)].module);
            let ed = evp_expand_vector_predication(us);
            if ed != VPX_UNCHANGED { changed = true; }
            removed = ed == VPX_REPLACED;
        }
        if !removed { last = cu; }
    }
    return changed;
}

// lowerLoadRelative(F): ptr + load i32 (ptr + offset), align 4
fn cgpi_lower_load_relative(f: i32) -> bool {
    var changed = false;
    var u = vals[f].first_use;
    while u >= 0 {
        let nu = use_next(u);
        let ci = use_user(u);
        if is_inst(ci) && iop(ci) == OP_CALL && cb_callee(ci) == f {
            irb_set_before(ci);
            irb_set_prefix("");
            let base = cb_arg(ci, 0);
            let offp = irb_gep(T_I8, base, [cb_arg(ci, 1)], 0, "", false);
            let off32 = irb_load(T_I32, offp, 4, false, "", false);
            let res = irb_gep(T_I8, base, [off32], 0, "", false);
            rauw(ci, res);
            inst_erase_from_parent(ci);
            changed = true;
        }
        u = nu;
    }
    return changed;
}

fn cgpi_is_unary_math(id: i32) -> bool {
    return id == IID_acos || id == IID_asin || id == IID_atan || id == IID_cos || id == IID_cosh || id == IID_exp ||
        id == IID_exp2 || id == IID_exp10 || id == IID_log || id == IID_log2 || id == IID_log10 || id == IID_sin ||
        id == IID_sinh || id == IID_tan || id == IID_tanh;
}

// lowerIntrinsics' ObjC cases: the runtime function each intrinsic becomes ("" = not lowered here)
fn cgpi_objc_runtime_name(id: i32) -> const u8[:] {
    if id == IID_objc_autorelease { return "objc_autorelease"; }
    if id == IID_objc_autoreleasePoolPop { return "objc_autoreleasePoolPop"; }
    if id == IID_objc_autoreleasePoolPush { return "objc_autoreleasePoolPush"; }
    if id == IID_objc_autoreleaseReturnValue { return "objc_autoreleaseReturnValue"; }
    if id == IID_objc_copyWeak { return "objc_copyWeak"; }
    if id == IID_objc_destroyWeak { return "objc_destroyWeak"; }
    if id == IID_objc_initWeak { return "objc_initWeak"; }
    if id == IID_objc_loadWeak { return "objc_loadWeak"; }
    if id == IID_objc_loadWeakRetained { return "objc_loadWeakRetained"; }
    if id == IID_objc_moveWeak { return "objc_moveWeak"; }
    if id == IID_objc_release { return "objc_release"; }
    if id == IID_objc_retain { return "objc_retain"; }
    if id == IID_objc_retainAutorelease { return "objc_retainAutorelease"; }
    if id == IID_objc_retainAutoreleaseReturnValue { return "objc_retainAutoreleaseReturnValue"; }
    if id == IID_objc_retainAutoreleasedReturnValue { return "objc_retainAutoreleasedReturnValue"; }
    if id == IID_objc_claimAutoreleasedReturnValue { return "objc_claimAutoreleasedReturnValue"; }
    if id == IID_objc_retainBlock { return "objc_retainBlock"; }
    if id == IID_objc_storeStrong { return "objc_storeStrong"; }
    if id == IID_objc_storeWeak { return "objc_storeWeak"; }
    if id == IID_objc_unsafeClaimAutoreleasedReturnValue { return "objc_unsafeClaimAutoreleasedReturnValue"; }
    if id == IID_objc_retainedObject { return "objc_retainedObject"; }
    if id == IID_objc_unretainedObject { return "objc_unretainedObject"; }
    if id == IID_objc_unretainedPointer { return "objc_unretainedPointer"; }
    if id == IID_objc_retain_autorelease { return "objc_retain_autorelease"; }
    if id == IID_objc_sync_enter { return "objc_sync_enter"; }
    if id == IID_objc_sync_exit { return "objc_sync_exit"; }
    return "";
}
// getOverridingTailCallKind(F): objcarc::GetFunctionClass + IsAlwaysTail (tail) / IsNeverTail (notail); 0 = none
fn cgpi_objc_overriding_tck(id: i32) -> u8 {
    if id == IID_objc_retain || id == IID_objc_retainAutoreleasedReturnValue ||
       id == IID_objc_unsafeClaimAutoreleasedReturnValue || id == IID_objc_autoreleaseReturnValue { return 1; }
    if id == IID_objc_autorelease { return 3; }
    return 0;
}
// GlobalValue::isWeakForLinker
fn cgpi_is_weak_for_linker(fv: i32) -> bool {
    let l = globs[glob_of(fv)].linkage as i64;
    return l == LK_WEAK_ANY || l == LK_WEAK_ODR || l == LK_LINKONCE_ANY || l == LK_LINKONCE_ODR || l == LK_COMMON || l == LK_EXTERN_WEAK;
}
// lowerObjCCall(F, NewFn, setNonLazyBind)
fn cgpi_lower_objc_call(f: i32, id: i32, nm: const u8[:], non_lazy: bool) -> bool {
    if vals[f].first_use < 0 { return false; }
    let fty = globs[glob_of(f)].vty as i32;
    // M->getOrInsertFunction(NewFnName, F.getFunctionType())
    let ex = symtab_lookup(modules[cur_module].symtab, intern(nm));
    var nf: i32 = -1;
    if ex >= 0 {
        if vals[ex].kind != VK_FUNC { cgpi_np("an ObjC runtime name used by a non-function"); }
        nf = ex;
    } else {
        nf = au_create_function(nm, fty);
    }
    globs[glob_of(nf)].linkage = globs[glob_of(f)].linkage;
    if non_lazy && !cgpi_is_weak_for_linker(nf) { fn_add_attr(nf, 0, attr_enum(AK_NonLazyBind)); }
    let otck = cgpi_objc_overriding_tck(id);
    // F.getAttributes().hasAttrSomewhere(Attribute::Returned, &Index) && Index: a parameter's
    let fal = globs[glob_of(f)].attrs;
    var rj: i64 = -1;
    if fal != 0 { for j in alists[fal].n as i64 { if aset_has(alist_runs[alists[fal].at + j], AK_Returned) { rj = j; break; } } }
    var u = vals[f].first_use;
    while u >= 0 {
        let nu = use_next(u);
        let cb = use_user(u);
        if cb_callee(cb) != f {
            // the "clang.arc.attachedcall" bundle operand
            use_set(u, nf);
            u = nu;
            continue;
        }
        // IRBuilder<> Builder(CI->getParent(), CI->getIterator()); CreateCall(FCache, Args, BundleList)
        let nci = inst_clone(cb);
        insts[inst_of(nci)].attrs = 0;
        // a new call: no metadata but the builder's debug location
        let dl = inst_get_md(cb, 0);
        insts[inst_of(nci)].nmd = 0;
        if dl >= 0 { inst_set_md(nci, 0, dl); }
        for k in nops(nci) { if op(nci, k) == f { set_op(nci, k, nf); } }
        insts[inst_of(nci)].ty2 = fty;
        insts[inst_of(nci)].cc = 0;   // CallInst::Create: the C calling convention
        inst_insert_before(nci, cb);
        if vals[cb].name >= 0 { var buf: u8[>..] = []; buf.append(sbytes(vals[cb].name)); set_name(nci, buf); }
        let tck = insts[inst_of(cb)].pred;
        insts[inst_of(nci)].pred = if tck > otck { tck } else { otck };
        if rj >= 2 {
            var sets: i32[>..<] = [];
            sets.push(0); sets.push(0);
            for k in (rj - 2) { sets.push(0); }
            sets.push(aset_get([attr_enum(AK_Returned)]));
            insts[inst_of(nci)].attrs = alist_get(sets);
        }
        if vals[cb].first_use >= 0 { rauw(cb, nci); }
        inst_erase_from_parent(cb);
        u = nu;
    }
    return true;
}
