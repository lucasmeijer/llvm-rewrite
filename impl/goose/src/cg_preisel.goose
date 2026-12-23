// PreISelIntrinsicLowering: port of llvm/lib/CodeGen/PreISelIntrinsicLowering.cpp (lowerIntrinsics, forEachCall,
// expandMemIntrinsicUses' decisions), as the legacy pass runs it in llc for x86-64 ELF.
// Ported: is.constant / objectsize (lowerConstantIntrinsics per function, LowerConstantIntrinsics.cpp) and the
// memcpy / memmove / memset cases that keep the libcall (every size: X86 has no inline-size threshold and the
// libcalls exist). The expansions (memcpy.inline / memset.inline with a variable length, memset.pattern,
// load.relative, VP intrinsics, ObjC ARC calls, scalable-vector math loops, ptrauth, protected.field.ptr,
// cond.loop / looptrap) fail loudly.
import std;
import ir;
import irutil;
import instinfo;
import calls;
import gen_iids;
import lower_constant_intrinsics;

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

fn pre_isel_intrinsic_lowering_run(m: i32) -> bool {
    var changed = false;
    var f = modules[m].first_func;
    while f >= 0 {
        let nf = globs[glob_of(f)].next;
        let id = func_iid(f) as i32;
        let name = val_name(f);
        if id == IID_memcpy_inline || id == IID_memset_inline {
            // only a non-constant length is expanded here
            var u = vals[f].first_use;
            while u >= 0 {
                let us = use_user(u);
                if is_inst(us) && iop(us) == OP_CALL && !is_cint(cb_arg(us, 2)) { cgpi_np(name); }
                u = use_next(u);
            }
        } else if id == IID_experimental_memset_pattern || id == IID_load_relative || id == IID_ptrauth_sign ||
                  id == IID_ptrauth_auth || id == IID_protected_field_ptr || id == IID_cond_loop || id == IID_looptrap {
            if vals[f].first_use >= 0 { cgpi_np(name); }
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
        } else if id != 0 && (starts_with(name, "llvm.vp.") || starts_with(name, "llvm.experimental.vp.")) {
            if vals[f].first_use >= 0 { cgpi_np(name); }
        } else if id != 0 && starts_with(name, "llvm.objc.") {
            if cgpi_has_call_use(f) { cgpi_np(name); }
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

fn cgpi_is_unary_math(id: i32) -> bool {
    return id == IID_acos || id == IID_asin || id == IID_atan || id == IID_cos || id == IID_cosh || id == IID_exp ||
        id == IID_exp2 || id == IID_exp10 || id == IID_log || id == IID_log2 || id == IID_log10 || id == IID_sin ||
        id == IID_sinh || id == IID_tan || id == IID_tanh;
}
