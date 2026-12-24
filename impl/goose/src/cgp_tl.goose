// The TargetLowering hooks CodeGenPrepare calls, for X86 (x86-64 ELF): ports of the X86TargetLowering overrides
// (llvm/lib/Target/X86/X86ISelLowering.cpp, X86ISelLoweringCall.cpp), the TargetLowering / TargetLoweringBase
// defaults (llvm/include/llvm/CodeGen/TargetLowering.h, llvm/lib/CodeGen/TargetLoweringBase.cpp),
// X86TargetMachine::isNoopAddrSpaceCast and llvm::attributesPermitTailCall (llvm/lib/CodeGen/Analysis.cpp).
// The action tables are x86_lower.goose's (built for the function's subtarget by tti_init_function).
import std;
import ir;
import irutil;
import instinfo;
import calls;
import gen_attrs;
import gen_x86target;
import x86_lower;
import tti;
import tti_x86;
import datalayout;

// TargetLoweringBase::isSlowDivBypassed: X86TargetLowering adds 64 -> 32 for TuningSlowDivide64 on 64-bit and
// 32 -> 8 for TuningSlowDivide32, only at -O2 and above
var cgp_tl_opt_level: i64 = 2;
fn cgp_tl_is_slow_div_bypassed() -> bool {
    if cgp_tl_opt_level < 2 { return false; }
    return xst_hasSlowDivide32() || (xst_hasSlowDivide64() && x86_is64());
}
// getBypassSlowDivWidths: the fast width for a slow one, 0 = none
fn cgp_tl_bypass_width(bits: i64) -> i64 {
    if cgp_tl_opt_level < 2 { return 0; }
    if bits == 32 && xst_hasSlowDivide32() { return 8; }
    if bits == 64 && xst_hasSlowDivide64() && x86_is64() { return 32; }
    return 0;
}

// X86TargetLowering::shouldFormOverflowOp(Opcode, VT, MathUsed)
fn cgp_tl_should_form_overflow_op(isd: i32, e: i64) -> bool {
    if evt_is_vec(e) { return false; }
    return evt_is_simple(e) || !tl_op_expand(isd, e);
}

// TargetLowering::isCtpopFast: isOperationLegal(ISD::CTPOP, VT)
fn cgp_tl_is_ctpop_fast(e: i64) -> bool { tl_op_legal(XISD_CTPOP, e) }

// X86TargetLowering::isCheapToSpeculateCttz / Ctlz (CMOV is always there on x86-64;
// X86Subtarget::hasBitScanPassThrough is is64Bit)
fn cgp_tl_cheap_cttz(ty: i32) -> bool {
    return xst_hasBMI() || x86_can_use_cmov() || x86_is64() ||
        (!ty_is_vector(ty) && ty_bits(ty_scalar(ty)) < (if x86_is64() { 64 } else { 32 }));
}
fn cgp_tl_cheap_ctlz(ty: i32) -> bool { xst_hasLZCNT() || x86_can_use_cmov() || x86_is64() }

// X86TargetLowering::isZExtFree(Type, Type)
fn cgp_tl_is_zext_free(t1: i32, t2: i32) -> bool {
    return ty_is_int(t1) && ty_bits(t1) == 32 && ty_is_int(t2) && ty_bits(t2) == 64 && x86_is64();
}
// X86TargetLowering::isTruncateFree(Type, Type)
fn cgp_tl_is_truncate_free(t1: i32, t2: i32) -> bool {
    if !ty_is_int(t1) || !ty_is_int(t2) { return false; }
    return ty_bits(t1) > ty_bits(t2);
}
// TargetLowering::isExtFree(I): FPExt via isFPExtFree (false on X86), ZExt via isZExtFree; isExtFreeImpl is false
fn cgp_tl_is_ext_free(i: i32) -> bool {
    if iop(i) == OP_ZEXT { return cgp_tl_is_zext_free(vals[op(i, 0)].ty, vals[i].ty); }
    return false;
}

// X86TargetMachine::isNoopAddrSpaceCast (TargetLoweringBase::isFreeAddrSpaceCast)
fn cgp_tl_is_free_addrspace_cast(src: i64, dst: i64) -> bool {
    if dl_ptr(src).bits != dl_ptr(dst).bits { return false; }
    return src < 256 && dst < 256;
}

// X86TargetLowering::shouldConvertPhiType
fn cgp_tl_should_convert_phi_type(from: i32, to: i32) -> bool {
    if !x86_is64() { return false; }
    return (ty_is_int(from) || ty_is_fp(from)) && (ty_is_int(to) || ty_is_fp(to));
}

// X86TargetLowering::getPreferredSwitchConditionType: i32 below 32 bits, else getRegisterType
fn cgp_tl_preferred_switch_cond_bits(e: i64) -> i64 {
    if evt_bits(e) < 32 { return 32; }
    return mvt_bits(xl_register_type_evt(e)) as i64;
}

// PredictableSelectIsExpensive = Subtarget.getSchedModel().isOutOfOrder()
// X86TargetLowering: PredictableSelectIsExpensive = Subtarget.getSchedModel().isOutOfOrder() (MicroOpBufferSize > 1
// of the tuning CPU's model)
fn cgp_tl_predictable_select_expensive() -> bool { x86_tune_sched >= 0 && X86SM_MICRO_OP_BUFFER_SIZE[x86_tune_sched] > 1 }

// canGuaranteeTCO / mayTailCallThisCC (X86ISelLoweringCall.cpp), CallingConv numbers
fn cgp_tl_may_tail_call_this_cc(cc: i64) -> bool {
    // C, Win64, X86_64_SysV, PreserveNone, X86_ThisCall, X86_StdCall, X86_VectorCall, X86_FastCall, Swift
    if cc == 0 || cc == 79 || cc == 78 || cc == 21 || cc == 70 || cc == 64 || cc == 80 || cc == 65 || cc == 16 { return true; }
    // Fast, GHC, X86_RegCall, HiPE, Tail, SwiftTail
    return cc == 8 || cc == 10 || cc == 92 || cc == 11 || cc == 18 || cc == 20;
}
// X86TargetLowering::mayBeEmittedAsTailCall
fn cgp_tl_may_be_emitted_as_tail_call(ci: i32) -> bool {
    let p = insts[inst_of(ci)].pred;
    if !(p == 1 || p == 2) { return false; }
    return cgp_tl_may_tail_call_this_cc(insts[inst_of(ci)].cc as i64);
}

// attributesPermitTailCall(F, I, Ret, TLI)
fn cgp_ret_attrs_filtered(s: i32, drop_ext: bool, out: i32[>..<]&) {
    out.clear();
    for k in aset_n(s) {
        let a = aset_attr(s, k);
        let kd = attrs[a].kind as i64;
        if kd == AK_Alignment || kd == AK_Dereferenceable || kd == AK_DereferenceableOrNull || kd == AK_NoAlias ||
           kd == AK_NonNull || kd == AK_NoUndef || kd == AK_Range || kd == AK_NoFPClass { continue; }
        if drop_ext && (kd == AK_ZExt || kd == AK_SExt) { continue; }
        out.push(a);
    }
}
fn cgp_has_kind(xs: const i32[:], kd: i64) -> bool {
    for a in xs { if attrs[a].kind as i64 == kd { return true; } }
    return false;
}
fn cgp_attributes_permit_tail_call(fv: i32, ci: i32) -> bool {
    var caller: i32[>..<] = [];
    var callee: i32[>..<] = [];
    cgp_ret_attrs_filtered(alist_ret(func_attrs(fv)), false, caller);
    cgp_ret_attrs_filtered(alist_ret(insts[inst_of(ci)].attrs), false, callee);
    var drop_caller_ext = false;
    if cgp_has_kind(caller, AK_ZExt) {
        if !cgp_has_kind(callee, AK_ZExt) { return false; }
        drop_caller_ext = true;
    } else if cgp_has_kind(caller, AK_SExt) {
        if !cgp_has_kind(callee, AK_SExt) { return false; }
        drop_caller_ext = true;
    }
    // removing ZExt / SExt from both (only the one present in the caller; with use_empty, both from the callee)
    var c2: i32[>..<] = [];
    var e2: i32[>..<] = [];
    let zext_case = cgp_has_kind(caller, AK_ZExt);
    for a in caller {
        let kd = attrs[a].kind as i64;
        if drop_caller_ext && ((zext_case && kd == AK_ZExt) || (!zext_case && kd == AK_SExt)) { continue; }
        c2.push(a);
    }
    let unused = vals[ci].first_use < 0;
    for a in callee {
        let kd = attrs[a].kind as i64;
        if drop_caller_ext && ((zext_case && kd == AK_ZExt) || (!zext_case && kd == AK_SExt)) { continue; }
        if unused && (kd == AK_ZExt || kd == AK_SExt) { continue; }
        e2.push(a);
    }
    // AttrBuilder equality: the same set of attributes
    if c2.len != e2.len { return false; }
    for a in c2 {
        var found = false;
        for b in e2 { if a == b { found = true; break; } }
        if !found { return false; }
    }
    return true;
}
