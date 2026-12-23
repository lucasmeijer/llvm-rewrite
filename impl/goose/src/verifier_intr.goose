// The IR Verifier: intrinsic calls. Port of Verifier::visitIntrinsicCall, verifyStatepoint, visitVPIntrinsic,
// visitConstrainedFPIntrinsic, verifyFrameRecoverIndices, verifyDeoptimizeCallingConvs and
// verifyNoAliasScopeDecl (llvm/lib/IR/Verifier.cpp).
// Not ported: verifyAMDGPUIntrinsicCall, the noalias.scope.decl domination check (off by default:
// -verify-noalias-scope-decl-dom), APFloatBase::isValidArbitraryFPFormat (convert_*_arbitrary_fp fail loudly).
import std;
import ir;
import irutil;
import calls;
import intrinsics;
import instinfo;
import datalayout;
import gen_attrs;
import gen_iids;
import verifier;
import verifier_calls;
import verifier_md;
import verifier_eh;
import mustexec;

// FrameEscapeInfo (a MapVector: function -> (escaped count, max recovered index + 1)), per verify run
var vf_fe_fn: i32[>..];
var vf_fe_esc: i64[>..];
var vf_fe_rec: i64[>..];
var vf_saw_frame_escape: bool = false;
var vf_noalias_decls: i32[>..];

fn vf_intr_reset_run() { vf_fe_fn.clear(); vf_fe_esc.clear(); vf_fe_rec.clear(); }
var vf_colors_done: bool = false;   // BlockEHFuncletColors computed for this function
fn vf_intr_reset_fn() { vf_saw_frame_escape = false; vf_noalias_decls.clear(); vf_colors_done = false; }

fn vf_fe_entry(f: i32) -> i64 {
    for x, i in vf_fe_fn { if x == f { return i as i64; } }
    vf_fe_fn.push(f); vf_fe_esc.push(0); vf_fe_rec.push(0);
    return vf_fe_fn.len - 1;
}

fn vf_is_cint(v: i32) -> bool { v >= 0 && vals[v].kind == VK_CINT }
fn vf_is_undef(v: i32) -> bool { vals[v].kind == VK_UNDEF || vals[v].kind == VK_POISON }
fn vf_is_call(v: i32) -> bool { vals[v].kind == VK_INST && iop(v) == OP_CALL }
fn vf_is_call_base(v: i32) -> bool { vals[v].kind == VK_INST && is_call_base_op(iop(v)) }
// CallBase::getIntrinsicID of a value (0 unless a call)
fn vf_cb_iid(v: i32) -> i64 { if vf_is_call_base(v) { vf_call_iid(v) } else { 0 } }
// the intrinsic of getCalledFunction() (which requires the call's function type), as the classof of
// IntrinsicInst / GCStatepointInst use
fn vf_typed_iid(v: i32) -> i64 { if vf_is_call_base(v) { let f = vf_called_function(v); if f >= 0 { func_iid(f) } else { 0 } } else { 0 } }
// IntrinsicInst (a CallInst) with this ID
fn vf_is_intr_inst(v: i32, id: i64) -> bool { vf_is_call(v) && vf_typed_iid(v) == id }
fn vf_is_statepoint(v: i32) -> bool { vf_typed_iid(v) == IID_experimental_gc_statepoint }
fn vf_scalar_bits(t: i32) -> i64 { vf_prim_bits(ty_scalar(t)) }
fn vf_same_ec(a: i32, b: i32) -> bool { types[a].cnt == types[b].cnt && vf_ty_scalable(a) == vf_ty_scalable(b) }
fn vf_md_arg(v: i32) -> i32 { if vals[v].kind == VK_MDVAL { vals[v].sub } else { -1 } }
fn vf_md_arg_str(v: i32) -> bool, const u8[:] {
    let m = vf_md_arg(v);
    if m >= 0 && mds[m].kind == MK_STRING { return true, sbytes(mds[m].extra); }
    return false, "";
}
fn vf_param_elem_type(cb: i32, i: i64) -> i32 { let a = vf_param_attr(cb, i, AK_ElementType); if a >= 0 { attrs[a].ty } else { -1 } }
fn vf_count_bundles(cb: i32, tag: const u8[:]) -> i64 {
    var n = 0;
    for k in cb_nbundles(cb) { if sbytes(cb_bundle_tag(cb, k)) == tag { n++; } }
    return n;
}
fn vf_find_bundle(cb: i32, tag: const u8[:]) -> i64 {
    for k in cb_nbundles(cb) { if sbytes(cb_bundle_tag(cb, k)) == tag { return k; } }
    return -1;
}
fn vf_fn_has_gc(f: i32) -> bool { globs[glob_of(f)].gc >= 0 }

// convertStrToRoundingMode: -1 none, 0 dynamic, 1.. the others
fn vf_rounding_mode(s: const u8[:]) -> i64 {
    if s == "round.dynamic" { return 0; }
    if s == "round.tonearest" || s == "round.tonearestaway" || s == "round.downward" || s == "round.upward" || s == "round.towardzero" { return 1; }
    return -1;
}
fn vf_is_fp_pred_str(s: const u8[:]) -> bool {
    let ps: const u8[:][] = ["oeq", "ogt", "oge", "olt", "ole", "one", "ord", "uno", "ueq", "ugt", "uge", "ult", "ule", "une"];
    for p in ps { if p == s { return true; } }
    return false;
}
fn vf_is_int_pred_str(s: const u8[:]) -> bool {
    let ps: const u8[:][] = ["eq", "ne", "ugt", "uge", "ult", "ule", "sgt", "sge", "slt", "sle"];
    for p in ps { if p == s { return true; } }
    return false;
}

// ConstrainedOps.def: the intrinsics without a rounding mode operand
fn vf_constrained_no_rounding(nm: const u8[:]) -> bool {
    let ns: const u8[:][] = ["fpext", "fptosi", "fptoui", "fcmp", "fcmps", "ceil", "floor", "lround", "llround", "maxnum",
        "minnum", "maximum", "minimum", "round", "roundeven", "trunc"];
    for n in ns { if n == nm { return true; } }
    return false;
}

fn vf_visit_intrinsic_call(id: i64, cb: i32) {
    let intr_f = vf_called_function(cb);
    let caller = inst_func(cb);
    let na = cb_nargs(cb);
    for i in na {
        let v = op(cb, i);
        if vals[v].kind == VK_MDVAL { vf_visit_md_as_value(vals[v].sub, caller); }
        if is_constant(v) && ty_kind(vals[v].ty) == TK_X86_AMX { vf_fail("const x86_amx is not allowed in argument!"); return; }
    }
    let rty = vals[cb].ty as i32;
    let iname = intr_name(id);
    if starts_with(iname, "llvm.vp.") || starts_with(iname, "llvm.experimental.vp.") { vf_visit_vp_intrinsic(id, cb); }
    else if starts_with(iname, "llvm.experimental.constrained.") { vf_visit_constrained_fp(id, cb); }
    else if id == IID_assume {
        if cb_nbundles(cb) > 0 {
            let c = op(cb, 0);
            if !(vf_is_cint(c) && cint_lo(c) == 1) { vf_fail("assume with operand bundles must have i1 true condition"); vf_wv(cb); return; }
        }
        for k in cb_nbundles(cb) {
            let tag = sbytes(cb_bundle_tag(cb, k));
            let b = cb_bundle_begin(cb, k);
            let n = cb_bundle_count(cb, k);
            // getBundleAttrFromOBU (BundleAttributes.def)
            if tag == "ignore" { continue; }
            if tag == "align" {
                if !(n >= 2 && n <= 3) { vf_fail("alignment assumptions should have 2 or 3 arguments"); vf_wv(cb); return; }
                if !vf_ty_is_ptr(vals[op(cb, b)].ty) { vf_fail("first argument should be a pointer"); vf_wv(cb); return; }
                let t1 = vals[op(cb, b + 1)].ty;
                if !(ty_is_int(t1) && ty_bits(t1) <= 64) { vf_fail("second argument should be an integer with a maximum width of 64 bits"); vf_wv(cb); return; }
                if n >= 3 {
                    let t2 = vals[op(cb, b + 2)].ty;
                    if !(ty_is_int(t2) && ty_bits(t2) <= 64) { vf_fail("third argument should be an integer with a maximum width of 64 bits if present"); vf_wv(cb); return; }
                }
            } else if tag == "cold" {
                if n != 0 { vf_fail("cold assumptions should have no arguments"); vf_wv(cb); return; }
            } else if tag == "dereferenceable" || tag == "dereferenceable_or_null" {
                if n != 2 { vf_fail("dereferenceable assumptions should have 2 arguments"); vf_wv(cb); return; }
                if !vf_ty_is_ptr(vals[op(cb, b)].ty) { vf_fail("first argument should be a pointer"); vf_wv(cb); return; }
                let t1 = vals[op(cb, b + 1)].ty;
                if !(ty_is_int(t1) && ty_bits(t1) <= 64) { vf_fail("second argument should be an integer with a maximum width of 64 bits"); vf_wv(cb); return; }
            } else if tag == "nonnull" {
                if n != 1 { vf_fail("nonnull assumptions should have 1 argument"); vf_wv(cb); return; }
                if !vf_ty_is_ptr(vals[op(cb, b)].ty) { vf_fail("first argument should be a pointer"); vf_wv(cb); return; }
            } else if tag == "noundef" {
                if n != 1 { vf_fail("noundef assumptions should have 1 argument"); vf_wv(cb); return; }
            } else if tag == "separate_storage" {
                if n != 2 { vf_fail("separate_storage assumptions should have 2 arguments"); vf_wv(cb); return; }
                if !(vf_ty_is_ptr(vals[op(cb, b)].ty) && vf_ty_is_ptr(vals[op(cb, b + 1)].ty)) { vf_fail("arguments to separate_storage assumptions should be pointers"); vf_wv(cb); return; }
            } else {
                vf_fail("tags must be valid attribute names"); vf_wv(cb);
            }
        }
    }
    else if id == IID_ucmp || id == IID_scmp {
        let st = vals[op(cb, 0)].ty as i32;
        if vf_scalar_bits(rty) < 2 { vf_fail("result type must be at least 2 bits wide"); vf_wv(cb); return; }
        if ty_is_vector(st) != ty_is_vector(rty) { vf_fail("ucmp/scmp argument and result types must both be either vector or scalar types"); vf_wv(cb); return; }
        if ty_is_vector(rty) && !vf_same_ec(st, rty) { vf_fail("return type and arguments must have the same number of elements"); vf_wv(cb); return; }
    }
    else if id == IID_coro_begin || id == IID_coro_begin_custom_abi {
        let a = op(cb, 0);
        let iid0 = vf_typed_iid(a);
        // AnyCoroIdInst: coro.id, coro.id.async, coro.id.retcon, coro.id.retcon.once
        if !(vf_is_call(a) && (iid0 == IID_coro_id || iid0 == IID_coro_id_async || iid0 == IID_coro_id_retcon || iid0 == IID_coro_id_retcon_once)) {
            vf_fail("id argument of llvm.coro.begin must refer to coro.id"); return;
        }
    }
    else if id == IID_coro_id {
        if !vf_is_cint(op(cb, 0)) { vf_fail("align argument only accepts constants"); return; }
        let promise = op(cb, 1);
        if !(vals[promise].kind == VK_CNULL || is_inst_op(promise, OP_ALLOCA)) { vf_fail("promise argument must refer to an alloca"); return; }
        let coro_addr = vf_strip_casts(op(cb, 2), true);
        let before_early = vals[coro_addr].kind == VK_CNULL;
        if !(before_early || vals[coro_addr].kind == VK_FUNC) { vf_fail("coro argument must refer to a function"); return; }
        let info = op(cb, 3);
        if vals[info].kind != VK_CNULL {
            if before_early { vf_fail("cannot run CoroSplit before CoroEarly"); return; }
            var ok = vals[info].kind == VK_GVAR;
            if ok {
                let g = glob_of(info);
                // isConstant && hasDefinitiveInitializer
                ok = globs[g].is_const != 0 && nops(info) > 0 && !vf_is_interposable(info) && globs[g].ext_init == 0;
            }
            if !ok { vf_fail("info argument of llvm.coro.id must refer to an initialized constant"); return; }
            let init = op(info, 0);
            let k = vals[init].kind;
            // ConstantStruct / ConstantArray (not ConstantAggregateZero or ConstantDataArray)
            if !(k == VK_CSTRUCT || k == VK_CARRAY) { vf_fail("info argument of llvm.coro.id must refer to either a struct or an array"); return; }
        }
    }
    else if id == IID_is_fpclass {
        if (cint_lo(op(cb, 1)) & ~(1023 as u64)) != 0 { vf_fail("unsupported bits for llvm.is.fpclass test mask"); return; }
    }
    else if id == IID_fptrunc_round {
        let md = vf_md_arg(op(cb, 1));
        if md < 0 { vf_fail("missing rounding mode argument"); vf_wv(cb); return; }
        if mds[md].kind != MK_STRING { vf_fail("invalid value for llvm.fptrunc.round metadata operand (the operand should be a string)"); vf_wm(md); return; }
        let rm = vf_rounding_mode(sbytes(mds[md].extra));
        if rm <= 0 { vf_fail("unsupported rounding mode argument"); vf_wv(cb); return; }
    }
    else if id == IID_convert_to_arbitrary_fp || id == IID_convert_from_arbitrary_fp {
        fatal("verifier: llvm.convert.{to,from}.arbitrary.fp checks (APFloatBase::isValidArbitraryFPFormat) are not ported yet");
    }
    else if id == IID_experimental_memset_pattern {
        if !vf_ty_sized(vals[op(cb, 1)].ty) { vf_fail("unsized types cannot be used as memset patterns"); vf_wv(cb); return; }
    }
    else if id == IID_memcpy_element_unordered_atomic || id == IID_memmove_element_unordered_atomic || id == IID_memset_element_unordered_atomic {
        // getRawElementSizeInBytes: argument 3; isPowerOf2 of the APInt
        let es = op(cb, 3);
        let mark = ap_mark();
        let ev = ci_ap(es);
        let pow2 = ap_is_pow2(ev);
        if !pow2 { ap_release(mark); vf_fail("element size of the element-wise atomic memory intrinsic must be a power of 2"); vf_wv(cb); return; }
        // IsValidAlignment: Alignment && ElementSizeVal.ule(Alignment->value())
        let da = vf_param_attr(cb, 0, AK_Alignment);
        let dok = da >= 0 && ap_ule(ev, ap_u64(attrs[da].i1, ev.w as i64));
        if !dok { ap_release(mark); vf_fail("incorrect alignment of the destination argument"); vf_wv(cb); return; }
        if id != IID_memset_element_unordered_atomic {
            let sa = vf_param_attr(cb, 1, AK_Alignment);
            let sok = sa >= 0 && ap_ule(ev, ap_u64(attrs[sa].i1, ev.w as i64));
            if !sok { ap_release(mark); vf_fail("incorrect alignment of the source argument"); vf_wv(cb); return; }
        }
        ap_release(mark);
    }
    else if id == IID_call_preallocated_setup {
        let num_args = op(cb, 0);
        var found_call = false;
        var u = vals[cb].first_use;
        while u >= 0 {
            let uc = uses[u].user;
            u = uses[u].next;
            if !vf_is_call_base(uc) { vf_fail("Uses of llvm.call.preallocated.setup must be calls"); return; }
            let uid = vf_call_iid(uc);
            if uid == IID_call_preallocated_arg {
                let idx = op(uc, 1);
                if !vf_is_cint(idx) { vf_fail("llvm.call.preallocated.alloc arg index must be a constant"); return; }
                let mark = ap_mark();
                let iv = ci_ap(idx);
                let ok = !ap_is_neg(iv) && ap_slt(iv, ci_ap(num_args));
                ap_release(mark);
                if !ok { vf_fail("llvm.call.preallocated.alloc arg index must be between 0 and corresponding llvm.call.preallocated.setup's argument count"); return; }
            } else if uid == IID_call_preallocated_teardown {
            } else {
                if found_call { vf_fail("Can have at most one call corresponding to a llvm.call.preallocated.setup"); return; }
                found_call = true;
                var npa: u64 = 0;
                for i in cb_nargs(uc) { if vf_param_has_attr(uc, i, AK_Preallocated) { npa++; } }
                if npa == 0 { vf_fail("cannot use preallocated intrinsics on a call without preallocated arguments"); return; }
                // ConstantInt::equalsInt
                if !(ap_fits_u64(ci_ap(num_args)) && cint_lo(num_args) == npa) {
                    vf_fail("llvm.call.preallocated.setup arg size must be equal to number of preallocated arguments at call site"); vf_wv(cb); vf_wv(uc); return;
                }
                if vf_count_bundles(uc, "preallocated") > 1 { return; }
                let bk = vf_find_bundle(uc, "preallocated");
                if bk < 0 { vf_fail("Use of llvm.call.preallocated.setup outside intrinsics must be in \"preallocated\" operand bundle"); return; }
                if op(uc, cb_bundle_begin(uc, bk)) != cb { vf_fail("preallocated bundle must have token from corresponding llvm.call.preallocated.setup"); return; }
            }
        }
    }
    else if id == IID_call_preallocated_arg {
        let t = op(cb, 0);
        if !(vf_cb_iid(t) == IID_call_preallocated_setup) { vf_fail("llvm.call.preallocated.arg token argument must be a llvm.call.preallocated.setup"); return; }
        if !aset_has(alist_fn(insts[inst_of(cb)].attrs), AK_Preallocated) && !vf_fn_has_attr(cb, AK_Preallocated) {
            vf_fail("llvm.call.preallocated.arg must be called with a \"preallocated\" call site attribute"); return;
        }
    }
    else if id == IID_call_preallocated_teardown {
        let t = op(cb, 0);
        if !(vf_cb_iid(t) == IID_call_preallocated_setup) { vf_fail("llvm.call.preallocated.teardown token argument must be a llvm.call.preallocated.setup"); return; }
    }
    else if id == IID_gcroot || id == IID_gcwrite || id == IID_gcread {
        if id == IID_gcroot {
            let ai = vf_strip_casts(op(cb, 0), false);
            if !is_inst_op(ai, OP_ALLOCA) { vf_fail("llvm.gcroot parameter #1 must be an alloca."); vf_wv(cb); return; }
            if !is_constant(op(cb, 1)) { vf_fail("llvm.gcroot parameter #2 must be a constant."); vf_wv(cb); return; }
            if !vf_ty_is_ptr(insts[inst_of(ai)].ty2) {
                if vals[op(cb, 1)].kind == VK_CNULL { vf_fail("llvm.gcroot parameter #1 must either be a pointer alloca, or argument #2 must be a non-null constant."); vf_wv(cb); return; }
            }
        }
        if !vf_fn_has_gc(caller) { vf_fail("Enclosing function does not use GC."); vf_wv(cb); return; }
    }
    else if id == IID_init_trampoline {
        if vals[vf_strip_casts(op(cb, 1), false)].kind != VK_FUNC { vf_fail("llvm.init_trampoline parameter #2 must resolve to a function."); vf_wv(cb); return; }
    }
    else if id == IID_reloc_none {
        let m = vf_md_arg(op(cb, 0));
        if !(m >= 0 && mds[m].kind == MK_STRING) { vf_fail("llvm.reloc.none argument must be a metadata string"); vf_wv(cb); return; }
    }
    else if id == IID_stackprotector {
        if !is_inst_op(vf_strip_casts(op(cb, 1), false), OP_ALLOCA) { vf_fail("llvm.stackprotector parameter #2 must resolve to an alloca."); vf_wv(cb); return; }
    }
    else if id == IID_localescape {
        let bb = inst_parent(cb);
        if bb != func_entry(caller) { vf_fail("llvm.localescape used outside of entry block"); vf_wv(cb); return; }
        if vf_saw_frame_escape { vf_fail("multiple calls to llvm.localescape in one function"); vf_wv(cb); return; }
        for i in na {
            let a = op(cb, i);
            if vals[a].kind == VK_CNULL { continue; }
            let ai = vf_strip_casts(a, false);
            if !is_static_alloca(ai) { vf_fail("llvm.localescape only accepts static allocas"); vf_wv(cb); return; }
        }
        let e = vf_fe_entry(caller);
        vf_fe_esc[e] = na;
        vf_saw_frame_escape = true;
    }
    else if id == IID_localrecover {
        let fa = vf_strip_casts(op(cb, 0), false);
        if !(vals[fa].kind == VK_FUNC && !func_is_decl(fa)) { vf_fail("llvm.localrecover first argument must be function defined in this module"); vf_wv(cb); return; }
        let ix = op(cb, 2);
        let mark = ap_mark();
        let lim = ap_limited(ci_ap(ix), 0xFFFFFFFF);
        ap_release(mark);
        let e = vf_fe_entry(fa);
        // unsigned(max(uint64_t(Entry.second), getLimitedValue(~0U) + 1))
        let m = if (vf_fe_rec[e] as u64) > lim + 1 { vf_fe_rec[e] as u64 } else { lim + 1 };
        vf_fe_rec[e] = (m & 0xFFFFFFFF) as! i64;
    }
    else if id == IID_experimental_gc_statepoint {
        if vf_is_call(cb) && vals[cb_callee(cb)].kind == VK_INLINEASM { vf_fail("gc.statepoint support for inline assembly unimplemented"); vf_wv(cb); return; }
        if !vf_fn_has_gc(caller) { vf_fail("Enclosing function does not use GC."); vf_wv(cb); return; }
        vf_verify_statepoint(cb);
    }
    else if id == IID_experimental_gc_result {
        if !vf_fn_has_gc(caller) { vf_fail("Enclosing function does not use GC."); vf_wv(cb); return; }
        let sp = op(cb, 0);
        if !vf_is_undef(sp) {
            if !(vf_cb_iid(sp) == IID_experimental_gc_statepoint) { vf_fail("gc.result operand #1 must be from a statepoint"); vf_wv(cb); vf_wv(sp); return; }
            let tft = vf_param_elem_type(sp, 2);
            if rty != ty_fn_ret(tft) { vf_fail("gc.result result type does not match wrapped callee"); vf_wv(cb); return; }
        }
    }
    else if id == IID_experimental_gc_relocate { vf_visit_gc_relocate(cb); }
    else if id == IID_experimental_patchpoint {
        if insts[inst_of(cb)].cc == 13 {   // CallingConv::AnyReg
            // isSingleValueType
            let k = ty_kind(rty);
            let single = k == TK_INT || ty_is_fp(rty) || k == TK_PTR || ty_is_vector(rty) || k == TK_X86_AMX || k == TK_BYTE || (k == TK_TARGETEXT && vf_ty_is_ptr(target_layout_type(rty)));
            if !single { vf_fail("patchpoint: invalid return type used with anyregcc"); vf_wv(cb); return; }
        }
    }
    else if id == IID_eh_exceptioncode || id == IID_eh_exceptionpointer {
        if !is_inst_op(op(cb, 0), OP_CATCHPAD) { vf_fail("eh.exceptionpointer argument must be a catchpad"); vf_wv(cb); return; }
    }
    else if id == IID_get_active_lane_mask {
        let et = ty_scalar(rty);
        if !(ty_is_int(et) && ty_bits(et) == 1) { vf_fail("get_active_lane_mask: element type is not i1"); vf_wv(cb); return; }
    }
    else if id == IID_experimental_get_vector_length {
        let vf = op(cb, 1);
        let mark = ap_mark();
        let x = ci_ap(vf);
        let bad = ap_is_neg(x) || ap_is_zero(x);
        ap_release(mark);
        if bad { vf_fail("get_vector_length: VF must be positive"); vf_wv(cb); return; }
    }
    else if id == IID_experimental_guard {
        if !vf_is_call(cb) { vf_fail("experimental_guard cannot be invoked"); vf_wv(cb); return; }
        if vf_count_bundles(cb, "deopt") != 1 { vf_fail("experimental_guard must have exactly one \"deopt\" operand bundle"); return; }
    }
    else if id == IID_experimental_deoptimize {
        if !vf_is_call(cb) { vf_fail("experimental_deoptimize cannot be invoked"); vf_wv(cb); return; }
        if vf_count_bundles(cb, "deopt") != 1 { vf_fail("experimental_deoptimize must have exactly one \"deopt\" operand bundle"); return; }
        if rty != ty_fn_ret(func_type(caller)) { vf_fail("experimental_deoptimize return type must match caller return type"); return; }
        let nx = inst_next(cb);
        let ri = if nx >= 0 && iop(nx) == OP_RET { nx } else { -1 };
        if ri < 0 { vf_fail("calls to experimental_deoptimize must be followed by a return"); return; }
        if rty != T_VOID {
            if !(nops(ri) > 0 && op(ri, 0) == cb) { vf_fail("calls to experimental_deoptimize must be followed by a return of the value computed by experimental_deoptimize"); return; }
        }
    }
    else if id == IID_va_start {
        if !ty_fn_vararg(func_type(caller)) { vf_fail("va_start called in a non-varargs function"); return; }
    }
    else if id == IID_get_dynamic_area_offset {
        if !(ty_is_int(rty) && dl_ptr(dl_alloca_addr_space).bits == ty_bits(rty)) {
            vf_fail("get_dynamic_area_offset result type must be scalar integer matching alloca address space width"); vf_wv(cb); return;
        }
    }
    else if id == IID_smul_fix || id == IID_smul_fix_sat || id == IID_umul_fix || id == IID_umul_fix_sat ||
            id == IID_sdiv_fix || id == IID_sdiv_fix_sat || id == IID_udiv_fix || id == IID_udiv_fix_sat {
        let w = vf_scalar_bits(vals[op(cb, 0)].ty);
        let sc = cint_lo(op(cb, 2));
        if id == IID_smul_fix || id == IID_smul_fix_sat || id == IID_sdiv_fix || id == IID_sdiv_fix_sat {
            if !(sc < (w as u64)) { vf_fail("the scale of s[mul|div]_fix[_sat] must be less than the width of the operands"); return; }
        } else {
            if !(sc <= (w as u64)) { vf_fail("the scale of u[mul|div]_fix[_sat] must be less than or equal to the width of the operands"); return; }
        }
    }
    else if id == IID_lrint || id == IID_llrint || id == IID_lround || id == IID_llround {
        let vt = vals[op(cb, 0)].ty as i32;
        if ty_is_vector(vt) != ty_is_vector(rty) { vf_fail(str(val_name(intr_f), ": argument and result disagree on vector use")); vf_wv(cb); return; }
        if ty_is_vector(vt) && !vf_same_ec(vt, rty) { vf_fail(str(val_name(intr_f), ": argument must be same length as result")); vf_wv(cb); return; }
    }
    else if id == IID_bswap {
        if vf_scalar_bits(rty) % 16 != 0 { vf_fail("bswap must be an even number of bytes"); vf_wv(cb); return; }
    }
    else if id == IID_invariant_start {
        let s = op(cb, 0);
        var ok = vf_is_cint(s);
        if ok {
            let mark = ap_mark();
            let x = ci_ap(s);
            ok = !ap_is_neg(x) || ap_is_all_ones(x);
            ap_release(mark);
        }
        if !ok { vf_fail("invariant_start parameter must be -1, 0 or a positive number"); vf_wv(cb); return; }
    }
    else if id == IID_matrix_multiply || id == IID_matrix_transpose || id == IID_matrix_column_major_load || id == IID_matrix_column_major_store {
        vf_visit_matrix(id, cb, intr_f);
    }
    else if id == IID_stepvector {
        if !(ty_is_vector(rty) && ty_is_int(ty_scalar(rty)) && ty_bits(ty_scalar(rty)) >= 8) {
            vf_fail("stepvector only supported for vectors of integers with a bitwidth of at least 8."); vf_wv(cb); return;
        }
    }
    else if id == IID_experimental_vector_match {
        let t1 = vals[op(cb, 0)].ty as i32;
        let t2 = vals[op(cb, 1)].ty as i32;
        let tm = vals[op(cb, 2)].ty as i32;
        if !(ty_is_vector(t1) && ty_is_vector(t2) && ty_is_vector(tm)) { vf_fail("Operands must be vectors."); vf_wv(cb); return; }
        if ty_kind(t2) != TK_FVEC { vf_fail("Second operand must be a fixed length vector."); vf_wv(cb); return; }
        if !ty_is_int(ty_elem(t1)) { vf_fail("First operand must be a vector of integers."); vf_wv(cb); return; }
        if ty_elem(t1) != ty_elem(t2) { vf_fail("First two operands must have the same element type."); vf_wv(cb); return; }
        if !vf_same_ec(t1, tm) { vf_fail("First operand and mask must have the same number of elements."); vf_wv(cb); return; }
        if !(ty_is_int(ty_elem(tm)) && ty_bits(ty_elem(tm)) == 1) { vf_fail("Mask must be a vector of i1's."); vf_wv(cb); return; }
        if rty != tm { vf_fail("Return type must match the mask type."); vf_wv(cb); return; }
    }
    else if id == IID_vector_insert {
        let vt = vals[op(cb, 0)].ty as i32;
        let st = vals[op(cb, 1)].ty as i32;
        let idx = (cint_lo(op(cb, 2)) & 0xFFFFFFFF) as! i64;
        if ty_elem(vt) != ty_elem(st) { vf_fail("vector_insert parameters must have the same element type."); vf_wv(cb); return; }
        if idx % (types[st].cnt as i64) != 0 { vf_fail("vector_insert index must be a constant multiple of the subvector's known minimum vector length."); return; }
        if vf_ty_scalable(vt) == vf_ty_scalable(st) {
            if !(idx < (types[vt].cnt as i64) && idx + (types[st].cnt as i64) <= (types[vt].cnt as i64)) {
                vf_fail("subvector operand of vector_insert would overrun the vector being inserted into."); return;
            }
        }
    }
    else if id == IID_vector_extract {
        let vt = vals[op(cb, 0)].ty as i32;
        let idx = (cint_lo(op(cb, 1)) & 0xFFFFFFFF) as! i64;
        if ty_elem(rty) != ty_elem(vt) { vf_fail("vector_extract result must have the same element type as the input vector."); vf_wv(cb); return; }
        if idx % (types[rty].cnt as i64) != 0 { vf_fail("vector_extract index must be a constant multiple of the result type's known minimum vector length."); return; }
        if vf_ty_scalable(vt) == vf_ty_scalable(rty) {
            if !(idx < (types[vt].cnt as i64) && idx + (types[rty].cnt as i64) <= (types[vt].cnt as i64)) { vf_fail("vector_extract would overrun."); return; }
        }
    }
    else if id == IID_vector_partial_reduce_fadd || id == IID_vector_partial_reduce_add {
        let acc = vals[op(cb, 0)].ty as i32;
        let vt = vals[op(cb, 1)].ty as i32;
        if (types[vt].cnt as i64) % (types[acc].cnt as i64) != 0 {
            vf_fail("Invalid vector widths for partial reduction. The width of the input vector must be a positive integer multiple of the width of the accumulator vector."); return;
        }
    }
    else if id == IID_experimental_noalias_scope_decl { vf_noalias_decls.push(cb); }
    else if id == IID_preserve_array_access_index || id == IID_preserve_struct_access_index || id == IID_aarch64_ldaxr ||
            id == IID_aarch64_ldxr || id == IID_arm_ldaex || id == IID_arm_ldrex {
        if vf_param_elem_type(cb, 0) < 0 { vf_fail("Intrinsic requires elementtype attribute on first argument."); vf_wv(cb); return; }
    }
    else if id == IID_aarch64_stlxr || id == IID_aarch64_stxr || id == IID_arm_stlex || id == IID_arm_strex {
        // Call.getAttributes().getParamElementType(1): the call site's attributes only
        if aset_find(alist_param(insts[inst_of(cb)].attrs, 1), AK_ElementType) < 0 { vf_fail("Intrinsic requires elementtype attribute on second argument."); vf_wv(cb); return; }
    }
    else if id == IID_aarch64_prefetch {
        if !(cint_lo(op(cb, 1)) < 2) { vf_fail("write argument to llvm.aarch64.prefetch must be 0 or 1"); vf_wv(cb); return; }
        if !(cint_lo(op(cb, 2)) < 4) { vf_fail("target argument to llvm.aarch64.prefetch must be 0-3"); vf_wv(cb); return; }
        if !(cint_lo(op(cb, 3)) < 2) { vf_fail("stream argument to llvm.aarch64.prefetch must be 0 or 1"); vf_wv(cb); return; }
        if !(cint_lo(op(cb, 4)) < 2) { vf_fail("isdata argument to llvm.aarch64.prefetch must be 0 or 1"); vf_wv(cb); return; }
    }
    else if id == IID_aarch64_range_prefetch {
        if !(cint_lo(op(cb, 1)) < 2) { vf_fail("write argument to llvm.aarch64.range.prefetch must be 0 or 1"); vf_wv(cb); return; }
        if !(cint_lo(op(cb, 2)) < 2) { vf_fail("stream argument to llvm.aarch64.range.prefetch must be 0 or 1"); vf_wv(cb); return; }
    }
    else if id == IID_callbr_landingpad {
        let cbr = op(cb, 0);
        if !is_inst_op(cbr, OP_CALLBR) { vf_fail("intrinstic requires callbr operand"); vf_wv(cb); return; }
        let lbb = inst_parent(cb);
        let pred = vf_unique_pred(lbb);
        if pred < 0 { vf_fail("Intrinsic in block must have 1 unique predecessor"); vf_wv(cb); return; }
        let pt = block_last(pred);
        if !(pt >= 0 && iop(pt) == OP_CALLBR) { vf_fail("Intrinsic must have corresponding callbr in predecessor"); vf_wv(cb); return; }
        var found = false;
        for k in cb_nindirect(cbr) { if callbr_indirect_dest(cbr, k) == lbb { found = true; } }
        if !found { vf_fail("Intrinsic's corresponding callbr must have intrinsic's parent basic block in indirect destination list"); vf_wv(cb); return; }
        if block_first(lbb) != cb { vf_fail("No other instructions may proceed intrinsic"); vf_wv(cb); return; }
    }
    else if id == IID_structured_gep {
        if !vf_param_has_attr(cb, 0, AK_ElementType) { vf_fail("Intrinsic first parameter is missing an ElementType attribute"); vf_wv(cb); return; }
        var t = vf_param_elem_type(cb, 0);
        for i in 1..na {
            let ix = op(cb, i);
            if !ty_is_int(vals[ix].ty) { vf_fail("Index operand type must be an integer"); vf_wv(cb); return; }
            let k = ty_kind(t);
            if k == TK_ARRAY { t = ty_elem(t); }
            else if k == TK_STRUCT {
                if !vf_is_cint(ix) { vf_fail("Indexing into a struct requires a constant int"); vf_wv(cb); return; }
                if !(cint_lo(ix) < (types[t].cnt as u64)) { vf_fail("Indexing in a struct should be inbounds"); vf_wv(cb); return; }
                t = ty_field(t, cint_lo(ix) as! i64);
            }
            else if ty_is_vector(t) { t = ty_elem(t); }
            else { vf_fail("Reached a non-composite type with more indices to process"); vf_wv(cb); }
        }
    }
    else if id == IID_structured_alloca {
        if !aset_has(alist_ret(insts[inst_of(cb)].attrs), AK_ElementType) && !(intr_f >= 0 && aset_has(alist_ret(globs[glob_of(intr_f)].attrs), AK_ElementType)) {
            vf_fail("@llvm.structured.alloca calls require elementtype attribute."); vf_wv(cb); return;
        }
    }
    else if id == IID_nvvm_setmaxnreg_inc_sync_aligned_u32 || id == IID_nvvm_setmaxnreg_dec_sync_aligned_u32 {
        if ((cint_lo(op(cb, 0)) & 0xFFFFFFFF) % 8) != 0 { vf_fail("reg_count argument to nvvm.setmaxnreg must be in multiples of 8"); return; }
    }
    else if id == IID_ptrmask {
        let t0 = vals[op(cb, 0)].ty as i32;
        let t1 = vals[op(cb, 1)].ty as i32;
        if !vf_ty_is_ptr_or_ptrvec(t0) { vf_fail("llvm.ptrmask intrinsic first argument must be pointer or vector of pointers"); vf_wv(cb); return; }
        if ty_is_vector(t0) != ty_is_vector(t1) { vf_fail("llvm.ptrmask intrinsic arguments must be both scalars or both vectors"); vf_wv(cb); return; }
        if ty_is_vector(t0) && !vf_same_ec(t0, t1) { vf_fail("llvm.ptrmask intrinsic arguments must have the same number of elements"); vf_wv(cb); return; }
        if dl_ptr(types[ty_scalar(t0)].n as i64).idx != vf_scalar_bits(t1) {
            vf_fail("llvm.ptrmask intrinsic second argument bitwidth must match pointer index type size of first argument"); vf_wv(cb); return;
        }
    }
    else if id == IID_thread_pointer {
        // DataLayout::getDefaultGlobalsAddressSpace: datalayout.goose keeps no G<n> (0)
        if (types[rty].n as i64) != 0 { vf_fail("llvm.thread.pointer intrinsic return type must be for the globals address space"); vf_wv(cb); return; }
    }
    else if id == IID_threadlocal_address {
        let a = op(cb, 0);
        if !(vals[a].kind <= VK_GVAR) { vf_fail("llvm.threadlocal.address first argument must be a GlobalValue"); return; }
        if globs[glob_of(a)].tls == 0 { vf_fail("llvm.threadlocal.address operand isThreadLocal() must be true"); return; }
    }
    else if id == IID_lifetime_start || id == IID_lifetime_end {
        let p = op(cb, 0);
        if !(is_inst_op(p, OP_ALLOCA) || vals[p].kind == VK_POISON || vf_is_intr_inst(p, IID_structured_alloca)) {
            vf_fail("llvm.lifetime.start/end can only be used on alloca or poison"); vf_wv(cb); return;
        }
    }
    else if id == IID_sponentry {
        let rt = ty_fn_ret(insts[inst_of(cb)].ty2);
        if (types[ty_scalar(rt)].n as i64) != dl_alloca_addr_space { vf_fail("llvm.sponentry must return a pointer to the stack"); vf_wv(cb); return; }
    }
    else if id == IID_write_volatile_register {
        let m = vf_md_arg(op(cb, 0));
        if !(mds[m].nops == 1 && md_op(m, 0) >= 0 && mds[md_op(m, 0)].kind == MK_STRING) {
            vf_fail("llvm.write_volatile_register metadata must be a single MDString"); vf_wv(cb); return;
        }
    }
    else if id == IID_ptrauth_auth_with_pc_and_resign {
        let k = cint_lo(op(cb, 1));
        if !(k == 0 || k == 1) { vf_fail("ptrauth.auth.with.pc.and.resign key must be IA (0) or IB (1)"); vf_wv(cb); return; }
    }
    // no unmediated control transfers between funclets
    if ve_may_lower_to_call(id) {
        if lsi_scoped_personality(caller) {
            if !vf_colors_done {
                lsi_col_epoch++;
                lsi_col_pool.clear();
                lsi_color_eh_funclets(caller);
                vf_colors_done = true;
            }
            var in_funclet = false;
            let k = lsi_col_slot(inst_parent(cb));
            var e = lsi_col_head[k];
            while e >= 0 {
                let h = first_non_phi(lsi_col_pool[e].color);
                if h >= 0 && (iop(h) == OP_CATCHPAD || iop(h) == OP_CLEANUPPAD) { in_funclet = true; }
                e = lsi_col_pool[e].next;
            }
            var has_token = false;
            for j in cb_nbundles(cb) { if sbytes(cb_bundle_tag(cb, j)) == "funclet" { has_token = true; } }
            if in_funclet && !has_token { vf_fail("Missing funclet token on intrinsic call"); vf_wv(cb); return; }
        }
    }
}

// BasicBlock::getUniquePredecessor
fn vf_unique_pred(bv: i32) -> i32 {
    var r: i32 = -1;
    var bad = false;
    each_pred(bv) { p =>
        if r < 0 { r = p; } else if p != r { bad = true; }
    };
    return if bad { -1 } else { r };
}

fn vf_visit_matrix(id: i64, cb: i32, intr_f: i32) {
    var stride: i32 = -1;
    var rows: i32 = -1;
    var cols: i32 = -1;
    var res: i32 = -1;
    var e0: i32 = -1;
    var e1: i32 = -1;
    if id == IID_matrix_multiply {
        rows = op(cb, 2);
        let n = op(cb, 3);
        cols = op(cb, 4);
        if !((types[vals[op(cb, 0)].ty].cnt as u64) == cint_lo(rows) * cint_lo(n)) { vf_fail("First argument of a matrix operation does not match specified shape!"); return; }
        if !((types[vals[op(cb, 1)].ty].cnt as u64) == cint_lo(n) * cint_lo(cols)) { vf_fail("Second argument of a matrix operation does not match specified shape!"); return; }
        res = vals[cb].ty;
        e0 = ty_elem(vals[op(cb, 0)].ty);
        e1 = ty_elem(vals[op(cb, 1)].ty);
    } else if id == IID_matrix_transpose {
        rows = op(cb, 1);
        cols = op(cb, 2);
        res = vals[cb].ty;
        e0 = ty_elem(vals[op(cb, 0)].ty);
    } else if id == IID_matrix_column_major_load {
        if vf_is_cint(op(cb, 1)) { stride = op(cb, 1); }
        rows = op(cb, 3);
        cols = op(cb, 4);
        res = vals[cb].ty;
    } else {
        if vf_is_cint(op(cb, 2)) { stride = op(cb, 2); }
        rows = op(cb, 4);
        cols = op(cb, 5);
        res = vals[op(cb, 0)].ty;
        e0 = ty_elem(vals[op(cb, 0)].ty);
    }
    let re = ty_elem(res);
    if !(ty_is_int(re) || ty_is_fp(re)) { vf_fail("Result type must be an integer or floating-point type!"); vf_wv(intr_f); return; }
    if e0 >= 0 && re != e0 { vf_fail("Vector element type mismatch of the result and first operand vector!"); vf_wv(intr_f); return; }
    if e1 >= 0 && re != e1 { vf_fail("Vector element type mismatch of the result and second operand vector!"); vf_wv(intr_f); return; }
    if !((types[res].cnt as u64) == cint_lo(rows) * cint_lo(cols)) { vf_fail("Result of a matrix operation does not fit in the returned vector!"); return; }
    if stride >= 0 {
        if ty_bits(vals[stride].ty) > 64 { vf_fail("Stride bitwidth cannot exceed 64!"); vf_wv(intr_f); return; }
        if !(cint_lo(stride) >= cint_lo(rows)) { vf_fail("Stride must be greater or equal than the number of rows!"); vf_wv(intr_f); return; }
    }
}

fn vf_visit_gc_relocate(cb: i32) {
    let rty = vals[cb].ty as i32;
    if cb_nargs(cb) != 3 { vf_fail("wrong number of arguments"); vf_wv(cb); return; }
    if !vf_ty_is_ptr(ty_scalar(rty)) { vf_fail("gc.relocate must return a pointer or a vector of pointers"); vf_wv(cb); return; }
    let tok = op(cb, 0);
    if is_inst_op(tok, OP_LANDINGPAD) {
        let lb = inst_parent(tok);
        let ibb = vf_unique_pred(lb);
        if ibb < 0 { vf_fail("safepoints should have unique landingpads"); vf_wv(lb); return; }
        let t = block_last(ibb);
        if !(t >= 0 && is_terminator(t)) { vf_fail("safepoint block should be well formed"); vf_wv(ibb); return; }
        if !vf_is_statepoint(t) { vf_fail("gc relocate should be linked to a statepoint"); vf_wv(ibb); return; }
    } else {
        if !(vf_is_statepoint(tok) || vf_is_undef(tok)) { vf_fail("gc relocate is incorrectly tied to the statepoint"); vf_wv(cb); vf_wv(tok); return; }
    }
    // GCProjectionInst::getStatepoint: -1 for undef (or none)
    var sp: i32 = -1;
    if vf_is_undef(tok) || vals[tok].kind == VK_CTOKENNONE { sp = -1; }
    else if !is_inst_op(tok, OP_LANDINGPAD) { sp = tok; }
    else { sp = block_last(vf_unique_pred(inst_parent(tok))); }
    let base = op(cb, 1);
    if !vf_is_cint(base) { vf_fail("gc.relocate operand #2 must be integer offset"); vf_wv(cb); return; }
    let derived = op(cb, 2);
    if !vf_is_cint(derived) { vf_fail("gc.relocate operand #3 must be integer offset"); vf_wv(cb); return; }
    let bi = cint_lo(base);
    let di = cint_lo(derived);
    if sp < 0 { return; }
    let lk = vf_find_bundle(sp, "gc-live");
    if lk >= 0 {
        let n = cb_bundle_count(sp, lk) as u64;
        if !(bi < n) { vf_fail("gc.relocate: statepoint base index out of bounds"); vf_wv(cb); return; }
        if !(di < n) { vf_fail("gc.relocate: statepoint derived index out of bounds"); vf_wv(cb); return; }
    }
    // getBasePtr / getDerivedPtr
    var bp: i32 = -1;
    var dp: i32 = -1;
    if lk >= 0 {
        bp = op(sp, cb_bundle_begin(sp, lk) + (bi as! i64));
        dp = op(sp, cb_bundle_begin(sp, lk) + (di as! i64));
    } else {
        bp = op(sp, bi as! i64);
        dp = op(sp, di as! i64);
    }
    let dt = vals[dp].ty as i32;
    let bt = vals[bp].ty as i32;
    if !vf_ty_is_ptr_or_ptrvec(bt) { vf_fail("gc.relocate: relocated value must be a pointer"); vf_wv(cb); return; }
    if !vf_ty_is_ptr_or_ptrvec(dt) { vf_fail("gc.relocate: relocated value must be a pointer"); vf_wv(cb); return; }
    if ty_is_vector(rty) != ty_is_vector(dt) { vf_fail("gc.relocate: vector relocates to vector and pointer to pointer"); vf_wv(cb); return; }
    if types[ty_scalar(rty)].n != types[ty_scalar(dt)].n { vf_fail("gc.relocate: relocating a pointer shouldn't change its address space"); vf_wv(cb); return; }
    let f = inst_func(cb);
    let gcn = if globs[glob_of(f)].gc >= 0 { sbytes(globs[glob_of(f)].gc) } else { "" };
    // getGCStrategy: the builtin strategies; an unknown name is a fatal error
    var as1 = false;
    if gcn == "statepoint-example" || gcn == "coreclr" { as1 = true; }
    else if !(gcn == "erlang" || gcn == "ocaml" || gcn == "shadow-stack") { fatal(str("unsupported GC: ", gcn)); }
    if as1 {
        if types[ty_scalar(rty)].n != 1 { vf_fail("gc.relocate: must return gc pointer"); vf_wv(cb); return; }
        if types[ty_scalar(bt)].n != 1 { vf_fail("gc.relocate: relocated value must be a gc pointer"); vf_wv(cb); return; }
        if types[ty_scalar(dt)].n != 1 { vf_fail("gc.relocate: relocated value must be a gc pointer"); vf_wv(cb); return; }
    }
}

// verifyStatepoint
fn vf_verify_statepoint(cb: i32) {
    let me = call_memory_effects(cb);
    // !doesNotAccessMemory && !onlyReadsMemory && !onlyAccessesArgMemory
    if me_none(me) || me_only_reads(me) || me_without(me, LOC_ARG) == 0 {
        vf_fail("gc.statepoint must read and write all memory to preserve reordering restrictions required by safepoint semantics"); vf_wv(cb); return;
    }
    if cint_sext(op(cb, 1)) < 0 { vf_fail("gc.statepoint number of patchable bytes must be positive"); vf_wv(cb); return; }
    let tet = vf_param_elem_type(cb, 2);
    if tet < 0 { vf_fail("gc.statepoint callee argument must have elementtype attribute"); vf_wv(cb); return; }
    if ty_kind(tet) != TK_FUNC { vf_fail("gc.statepoint callee elementtype must be function type"); vf_wv(cb); return; }
    let ncall = ((cint_lo(op(cb, 3)) & 0xFFFFFFFF) as! i32) as i64;
    if ncall < 0 { vf_fail("gc.statepoint number of arguments to underlying call must be positive"); vf_wv(cb); return; }
    let np = ty_fn_nparams(tet);
    if ty_fn_vararg(tet) {
        if ncall < np { vf_fail("gc.statepoint mismatch in number of vararg call args"); vf_wv(cb); return; }
        if ty_fn_ret(tet) != T_VOID { vf_fail("gc.statepoint doesn't support wrapping non-void vararg functions yet"); vf_wv(cb); return; }
    } else {
        if ncall != np { vf_fail("gc.statepoint mismatch in number of call args"); vf_wv(cb); return; }
    }
    let flags = cint_lo(op(cb, 4));
    if (flags & ~(3 as u64)) != 0 { vf_fail("unknown flag used in gc.statepoint flags argument"); vf_wv(cb); return; }
    for i in np {
        if vals[op(cb, 5 + i)].ty != ty_fn_param(tet, i) { vf_fail("gc.statepoint call argument does not match wrapped function type"); vf_wv(cb); return; }
        if ty_fn_vararg(tet) {
            if aset_has(alist_param(insts[inst_of(cb)].attrs, 5 + i), AK_StructRet) { vf_fail("Attribute 'sret' cannot be used for vararg call arguments!"); vf_wv(cb); return; }
        }
    }
    let end_call = 4 + ncall;
    let ntv = op(cb, end_call + 1);
    if !vf_is_cint(ntv) { vf_fail("gc.statepoint number of transition arguments must be constant integer"); vf_wv(cb); return; }
    let ntrans = ((cint_lo(ntv) & 0xFFFFFFFF) as! i32) as i64;
    if ntrans != 0 { vf_fail("gc.statepoint w/inline transition bundle is deprecated"); vf_wv(cb); return; }
    let end_trans = end_call + 1 + ntrans;
    let ndv = op(cb, end_trans + 1);
    if !vf_is_cint(ndv) { vf_fail("gc.statepoint number of deoptimization arguments must be constant integer"); vf_wv(cb); return; }
    let ndeopt = ((cint_lo(ndv) & 0xFFFFFFFF) as! i32) as i64;
    if ndeopt != 0 { vf_fail("gc.statepoint w/inline deopt operands is deprecated"); vf_wv(cb); return; }
    if 7 + ncall != cb_nargs(cb) { vf_fail("gc.statepoint too many arguments"); vf_wv(cb); return; }
    var u = vals[cb].first_use;
    while u >= 0 {
        let uv = uses[u].user;
        u = uses[u].next;
        if !vf_is_call(uv) { vf_fail("illegal use of statepoint token"); vf_wv(cb); vf_wv(uv); return; }
        let uid = vf_typed_iid(uv);
        if !(uid == IID_experimental_gc_relocate || uid == IID_experimental_gc_result) {
            vf_fail("gc.result or gc.relocate are the only value uses of a gc.statepoint"); vf_wv(cb); vf_wv(uv); return;
        }
        if uid == IID_experimental_gc_result {
            if op(uv, 0) != cb { vf_fail("gc.result connected to wrong gc.statepoint"); vf_wv(cb); vf_wv(uv); return; }
        }
        // (LLVM tests isa<GCRelocateInst>(Call) here, which is never true for a statepoint)
    }
}

// visitVPIntrinsic
fn vf_visit_vp_intrinsic(id: i64, cb: i32) {
    let rty = vals[cb].ty as i32;
    let is_cast = id == IID_vp_trunc || id == IID_vp_zext || id == IID_vp_sext || id == IID_vp_fptrunc || id == IID_vp_fpext ||
        id == IID_vp_fptoui || id == IID_vp_fptosi || id == IID_vp_uitofp || id == IID_vp_sitofp || id == IID_vp_ptrtoint ||
        id == IID_vp_inttoptr;
    if is_cast {
        let vt = vals[op(cb, 0)].ty as i32;
        if !vf_same_ec(rty, vt) { vf_fail("VP cast intrinsic first argument and result vector lengths must be equal"); vf_wv(cb); return; }
        let rb = vf_scalar_bits(rty);
        let vb = vf_scalar_bits(vt);
        if id == IID_vp_trunc && !(rb < vb) { vf_fail("llvm.vp.trunc intrinsic the bit size of first argument must be larger than the bit size of the return type"); vf_wv(cb); return; }
        if (id == IID_vp_zext || id == IID_vp_sext) && !(rb > vb) { vf_fail("llvm.vp.zext or llvm.vp.sext intrinsic the bit size of first argument must be smaller than the bit size of the return type"); vf_wv(cb); return; }
        if id == IID_vp_fptrunc && !(rb < vb) { vf_fail("llvm.vp.fptrunc intrinsic the bit size of first argument must be larger than the bit size of the return type"); vf_wv(cb); return; }
        if id == IID_vp_fpext && !(rb > vb) { vf_fail("llvm.vp.fpext intrinsic the bit size of first argument must be smaller than the bit size of the return type"); vf_wv(cb); return; }
    }
    if id == IID_vp_fcmp {
        let ok, s = vf_md_arg_str(op(cb, 2));
        if !(ok && vf_is_fp_pred_str(s)) { vf_fail("invalid predicate for VP FP comparison intrinsic"); vf_wv(cb); return; }
    } else if id == IID_vp_icmp {
        let ok, s = vf_md_arg_str(op(cb, 2));
        if !(ok && vf_is_int_pred_str(s)) { vf_fail("invalid predicate for VP integer comparison intrinsic"); vf_wv(cb); return; }
    } else if id == IID_vp_is_fpclass {
        if (cint_lo(op(cb, 1)) & ~(1023 as u64)) != 0 { vf_fail("unsupported bits for llvm.vp.is.fpclass test mask"); return; }
    } else if id == IID_experimental_vp_splice {
        let ix = cint_sext(op(cb, 2));
        var kmin = types[rty].cnt as i64;
        let f = inst_func(cb);
        let a = aset_find(alist_fn(globs[glob_of(f)].attrs), AK_VScaleRange);
        if a >= 0 { kmin *= (attrs[a].i1 >> 32) as! i64; }
        let ok = (ix < 0 && -ix <= kmin) || (ix >= 0 && ix < kmin);
        if !ok {
            vf_fail("The splice index exceeds the range [-VL, VL-1] where VL is the known minimum number of elements in the vector. For scalable vectors the minimum number of elements is determined from vscale_range."); vf_wv(cb); return;
        }
    }
}

// visitConstrainedFPIntrinsic
fn vf_visit_constrained_fp(id: i64, cb: i32) {
    let nm = intr_name(id)["llvm.experimental.constrained.".len..];
    let has_rounding = !vf_constrained_no_rounding(nm);
    let is_cmp = id == IID_experimental_constrained_fcmp || id == IID_experimental_constrained_fcmps;
    let na = cb_nargs(cb);
    // getNonMetadataArgCount() + 1 + HasRoundingMD (+ 1 for compares) == arg_size() always holds
    var nonmd = na - 1;
    if has_rounding { nonmd -= 1; }
    if is_cmp { nonmd -= 1; }
    var nops_ = nonmd + 1 + (if has_rounding { 1 } else { 0 });
    if is_cmp { nops_ += 1; }
    if na != nops_ { vf_fail("invalid arguments for constrained FP intrinsic"); vf_wv(cb); return; }
    let rty = vals[cb].ty as i32;
    if is_cmp {
        let ok, s = vf_md_arg_str(op(cb, 2));
        if !(ok && vf_is_fp_pred_str(s)) { vf_fail("invalid predicate for constrained FP comparison intrinsic"); vf_wv(cb); return; }
    } else if id == IID_experimental_constrained_fptosi || id == IID_experimental_constrained_fptoui {
        let ot = vals[op(cb, 0)].ty as i32;
        if !vf_ty_is_fp_or_fpvec(ot) { vf_fail("Intrinsic first argument must be floating point"); vf_wv(cb); return; }
        let src_vec = ty_is_vector(ot) && types[ot].cnt != 0;
        if src_vec != ty_is_vector(rty) { vf_fail("Intrinsic first argument and result disagree on vector use"); vf_wv(cb); return; }
        if !vf_ty_is_int_or_intvec(rty) { vf_fail("Intrinsic result must be an integer"); vf_wv(cb); return; }
        if ty_is_vector(rty) && !vf_same_ec(ot, rty) { vf_fail("Intrinsic first argument and result vector lengths must be equal"); vf_wv(cb); return; }
    } else if id == IID_experimental_constrained_sitofp || id == IID_experimental_constrained_uitofp {
        let ot = vals[op(cb, 0)].ty as i32;
        if !vf_ty_is_int_or_intvec(ot) { vf_fail("Intrinsic first argument must be integer"); vf_wv(cb); return; }
        let src_vec = ty_is_vector(ot) && types[ot].cnt != 0;
        if src_vec != ty_is_vector(rty) { vf_fail("Intrinsic first argument and result disagree on vector use"); vf_wv(cb); return; }
        if !vf_ty_is_fp_or_fpvec(rty) { vf_fail("Intrinsic result must be a floating point"); vf_wv(cb); return; }
        if ty_is_vector(rty) && !vf_same_ec(ot, rty) { vf_fail("Intrinsic first argument and result vector lengths must be equal"); vf_wv(cb); return; }
    } else if id == IID_experimental_constrained_fptrunc || id == IID_experimental_constrained_fpext {
        let ot = vals[op(cb, 0)].ty as i32;
        if !vf_ty_is_fp_or_fpvec(ot) { vf_fail("Intrinsic first argument must be FP or FP vector"); vf_wv(cb); return; }
        if !vf_ty_is_fp_or_fpvec(rty) { vf_fail("Intrinsic result must be FP or FP vector"); vf_wv(cb); return; }
        if ty_is_vector(ot) != ty_is_vector(rty) { vf_fail("Intrinsic first argument and result disagree on vector use"); vf_wv(cb); return; }
        if ty_is_vector(ot) && !vf_same_ec(ot, rty) { vf_fail("Intrinsic first argument and result vector lengths must be equal"); vf_wv(cb); return; }
        if id == IID_experimental_constrained_fptrunc {
            if !(vf_scalar_bits(ot) > vf_scalar_bits(rty)) { vf_fail("Intrinsic first argument's type must be larger than result type"); vf_wv(cb); return; }
        } else {
            if !(vf_scalar_bits(ot) < vf_scalar_bits(rty)) { vf_fail("Intrinsic first argument's type must be smaller than result type"); vf_wv(cb); return; }
        }
    }
    // getExceptionBehavior: the last argument; getRoundingMode: the one before it
    let eok, es = vf_md_arg_str(op(cb, na - 1));
    if !(eok && (es == "fpexcept.ignore" || es == "fpexcept.maytrap" || es == "fpexcept.strict")) { vf_fail("invalid exception behavior argument"); vf_wv(cb); return; }
    if has_rounding {
        let rok, rs = vf_md_arg_str(op(cb, na - 2));
        if !(rok && vf_rounding_mode(rs) >= 0) { vf_fail("invalid rounding mode argument"); vf_wv(cb); return; }
    }
}

// verifyFrameRecoverIndices (after all functions)
fn vf_verify_frame_recover_indices() {
    for f, i in vf_fe_fn {
        if vf_fe_rec[i] > vf_fe_esc[i] {
            vf_fail("all indices passed to llvm.localrecover must be less than the number of arguments passed to llvm.localescape in the parent function");
            vf_wv(f);
            return;
        }
    }
}

// verifyDeoptimizeCallingConvs
fn vf_verify_deoptimize_ccs() {
    var first: i32 = -1;
    var f = modules[cur_module].first_func;
    while f >= 0 {
        if func_iid(f) == IID_experimental_deoptimize {
            if first < 0 { first = f; }
            else if globs[glob_of(first)].cc != globs[glob_of(f)].cc {
                vf_fail("All llvm.experimental.deoptimize declarations must have the same calling convention"); vf_wv(first); vf_wv(f); return;
            }
        }
        f = globs[glob_of(f)].next;
    }
}

// verifyNoAliasScopeDecl (without the -verify-noalias-scope-decl-dom domination check, off by default)
fn vf_verify_noalias_scope_decl() {
    for ii in vf_noalias_decls {
        let mv = op(ii, 0);
        if vals[mv].kind != VK_MDVAL { vf_fail("llvm.experimental.noalias.scope.decl must have a MetadataAsValue argument"); vf_wv(ii); return; }
        let m = vals[mv].sub;
        if !(m >= 0 && md_is_node(m)) { vf_fail("!id.scope.list must point to an MDNode"); vf_wv(ii); return; }
        if mds[m].nops != 1 { vf_fail("!id.scope.list must point to a list with a single scope"); vf_wv(ii); return; }
        if !vf_visit_alias_scope_list(m) { return; }
    }
}
