// AtomicExpand for X86: the decisions of llvm/lib/CodeGen/AtomicExpandPass.cpp (AtomicExpandImpl::run and
// processAtomicInstr, atomicSizeSupported, isIdempotentRMW) with the X86TargetLowering hooks
// (llvm/lib/Target/X86/X86ISelLowering.cpp: setMaxAtomicSizeInBitsSupported, needsCmpXchgNb,
// shouldExpandAtomicLoadInIR / StoreInIR / RMWInIR, lowerIdempotentRMWIntoFencedLoad's early exits; the
// TargetLowering defaults of shouldCastAtomic*InIR, shouldInsertFencesForAtomic,
// shouldInsertTrailingSeqCstFenceForAtomicStore and shouldExpandAtomicCmpXchgInIR).
// Every expansion itself (libcalls, integer casts, cmpxchg loops, fenced loads, X86's bit-test and cmp-arith
// intrinsics) is not ported: an instruction AtomicExpand would change fails loudly (getCmpArithCC and
// shouldExpandLogicAtomicRMWInIR are checked by a superset of their patterns).
import std;
import ir;
import irutil;
import instinfo;
import analyses;
import datalayout;
import gen_attrs;
import gen_x86target;
import tti_x86;
import cgp_inst;

fn cga_np(what: const u8[:]) { fatal(str("llc: atomic-expand (", what, ") is not implemented yet in the Goose llc")); }

// AtomicRMWInst::BinOp
let RMW_XCHG: i64 = 0;
let RMW_ADD: i64 = 1;
let RMW_SUB: i64 = 2;
let RMW_AND: i64 = 3;
let RMW_NAND: i64 = 4;
let RMW_OR: i64 = 5;
let RMW_XOR: i64 = 6;
let RMW_MAX: i64 = 7;
let RMW_MIN: i64 = 8;
let RMW_UMAX: i64 = 9;
let RMW_UMIN: i64 = 10;

// getMaxAtomicSizeInBitsSupported: 128 with CMPXCHG16B (canUseCMPXCHG16B: cx16 on 64-bit), else 64 (cmpxchg8b)
fn cga_max_atomic_bits() -> i64 {
    if xst_hasCX16() && x86_is64() { return 128; }
    return 64;
}
// atomicSizeSupported(TLI, I): alignment >= size and size <= max
fn cga_size_supported(i: i32, size: i64) -> bool {
    let a = insts[inst_of(i)].align as i64;
    let al: i64 = if a == 0 { 1 } else { (1 as i64) << ((a - 1) as u64) };
    return al >= size && size <= cga_max_atomic_bits() / 8;
}
// X86TargetLowering::needsCmpXchgNb
fn cga_needs_cmpxchg_nb(bits: i64) -> bool {
    if bits == 64 { return !x86_is64(); }
    if bits == 128 { return xst_hasCX16() && x86_is64(); }
    return false;
}
fn cga_no_implicit_float(fv: i32) -> bool { func_has_fn_attr(fv, AK_NoImplicitFloat) }

fn cg_atomic_expand_run(fv: i32) -> u32 {
    var b = func_first_block(fv);
    while b >= 0 {
        var i = block_last(b);
        while i >= 0 {
            let pv = inst_prev(i);
            cga_process(fv, i);
            i = pv;
        }
        b = block_next(b);
    }
    return PA_ALL;
}

fn cga_process(fv: i32, i: i32) {
    let o = iop(i);
    let ii = inst_of(i);
    if o == OP_LOAD {
        if insts[ii].ord == 0 { return; }
        let t = vals[i].ty;
        let bits = dl_size_bits(t);
        if !cga_size_supported(i, dl_store_size(t)) { cga_np("an atomic load libcall"); }
        if ty_is_fp(t) { cga_np("an atomic load of a floating-point type (CastToInteger)"); }
        // shouldExpandAtomicLoadInIR
        if !cga_no_implicit_float(fv) && !x86_use_soft_float() {
            if bits == 128 && x86_is64() && x86_avx() { return; }
        }
        if cga_needs_cmpxchg_nb(bits) { cga_np("an atomic load as cmpxchg"); }
        return;
    }
    if o == OP_STORE {
        if insts[ii].ord == 0 { return; }
        let t = vals[op(i, 0)].ty;
        let bits = dl_size_bits(t);
        if !cga_size_supported(i, dl_store_size(t)) { cga_np("an atomic store libcall"); }
        if ty_is_fp(t) { cga_np("an atomic store of a floating-point type (CastToInteger)"); }
        if !cga_no_implicit_float(fv) && !x86_use_soft_float() {
            if bits == 128 && x86_is64() && x86_avx() { return; }
        }
        if cga_needs_cmpxchg_nb(bits) { cga_np("an atomic store as xchg"); }
        return;
    }
    if o == OP_ATOMICRMW {
        let t = vals[i].ty;
        let bits = dl_size_bits(t);
        if !cga_size_supported(i, dl_store_size(t)) { cga_np("an atomicrmw libcall"); }
        let rop = insts[ii].pred as i64;
        let vt = vals[op(i, 1)].ty;
        if rop == RMW_XCHG && (ty_is_fp(vt) || ty_kind(vt) == TK_PTR) { cga_np("an atomicrmw xchg of a floating-point or pointer value (CastToInteger)"); }
        // isIdempotentRMW && lowerIdempotentRMWIntoFencedLoad
        let native: i64 = if x86_is64() { 64 } else { 32 };
        let c = op(i, 1);
        if (insts[ii].bits & 1) == 0 && is_cint(c) {
            let ap = ci_ap(c);
            var idem = false;
            if rop == RMW_ADD || rop == RMW_SUB || rop == RMW_OR || rop == RMW_XOR { idem = ap_is_zero(ap); }
            else if rop == RMW_AND { idem = ap_is_all_ones(ap); }
            else if rop == RMW_MIN { idem = ap_is_max_signed(ap); }
            else if rop == RMW_MAX { idem = ap_is_min_signed(ap); }
            else if rop == RMW_UMIN { idem = ap_is_all_ones(ap); }
            else if rop == RMW_UMAX { idem = ap_is_zero(ap); }
            if idem {
                if bits <= native && !(rop == RMW_OR && ap_is_zero(ap) && vals[i].first_use < 0) {
                    cga_np("an idempotent atomicrmw (lowerIdempotentRMWIntoFencedLoad)");
                }
            }
        }
        // shouldExpandAtomicRMWInIR
        if bits > native {
            if cga_needs_cmpxchg_nb(bits) { cga_np("a wide atomicrmw as a cmpxchg loop"); }
            return;
        }
        if rop == RMW_XCHG { return; }
        if rop == RMW_ADD || rop == RMW_SUB || rop == RMW_OR || rop == RMW_AND || rop == RMW_XOR {
            // getCmpArithCC: a single use that is a compare or a single-use binop feeding one
            if cgp_one_use(i) {
                let u = uses[vals[i].first_use].user;
                if iop(u) == OP_ICMP || iop(u) == OP_ADD || iop(u) == OP_SUB || iop(u) == OP_OR || iop(u) == OP_AND || iop(u) == OP_XOR {
                    cga_np("an atomicrmw whose result feeds a compare (CmpArithIntrinsic)");
                }
            }
            if rop == RMW_ADD || rop == RMW_SUB { return; }
            // shouldExpandLogicAtomicRMWInIR
            if vals[i].first_use < 0 { return; }
            if rop == RMW_XOR && is_cint(c) && ap_is_min_signed(ci_ap(c)) { return; }
            cga_np("an atomicrmw and / or / xor whose result is used (cmpxchg loop or bit test)");
        }
        cga_np("an atomicrmw nand / min / max / floating-point operation (cmpxchg loop)");
    }
    if o == OP_CMPXCHG {
        let t = vals[op(i, 1)].ty;
        if !cga_size_supported(i, dl_store_size(t)) { cga_np("a cmpxchg libcall"); }
        if ty_kind(t) == TK_PTR { cga_np("a cmpxchg of pointers (convertCmpXchgToIntegerType)"); }
        // shouldExpandAtomicCmpXchgInIR: None; no fences, no trailing fence
        return;
    }
}
