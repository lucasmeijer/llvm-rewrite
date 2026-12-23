// AtomicExpand for X86: the decisions of llvm/lib/CodeGen/AtomicExpandPass.cpp (AtomicExpandImpl::run and
// processAtomicInstr, atomicSizeSupported, isIdempotentRMW) with the X86TargetLowering hooks
// (llvm/lib/Target/X86/X86ISelLowering.cpp: setMaxAtomicSizeInBitsSupported, needsCmpXchgNb,
// shouldExpandAtomicLoadInIR / StoreInIR / RMWInIR, lowerIdempotentRMWIntoFencedLoad's early exits; the
// TargetLowering defaults of shouldCastAtomic*InIR, shouldInsertFencesForAtomic,
// shouldInsertTrailingSeqCstFenceForAtomicStore and shouldExpandAtomicCmpXchgInIR).
// Ported expansion: X86's CmpArithIntrinsic (getCmpArithCC, emitCmpArithAtomicRMWIntrinsic). Every other
// expansion (libcalls, integer casts, cmpxchg loops, fenced loads, the bit-test intrinsics) is not ported: an
// instruction AtomicExpand would change that way fails loudly (shouldExpandLogicAtomicRMWInIR is checked by a
// superset of its patterns).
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
import implied;
import sroa;
import apint;
import gen_iids;
import pm;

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

var cga_changed: bool = false;
fn cg_atomic_expand_run(fv: i32) -> u32 {
    cga_changed = false;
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
    return if cga_changed { PA_NONE } else { PA_ALL };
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
            // shouldExpandCmpArithRMWInIR (and / or / xor: shouldExpandLogicAtomicRMWInIR checks it first too)
            let cc = cga_cmp_arith_cc(i);
            if cc >= 0 { cga_emit_cmp_arith_intrinsic(i, cc); return; }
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

// ---------------------------------------------------------------------------------------------
// X86ISelLowering.cpp: getCmpArithCC (matchAddCC / matchSubCC / matchOrCC / matchAndCC / matchXorCC,
// matchSignedNewValueCC) and emitCmpArithAtomicRMWIntrinsic. X86::CondCode: E = 4, NE = 5, S = 8, NS = 9.

fn cga_is_zero_int(v: i32) -> bool { is_cint(v) && ap_is_zero(ci_ap(v)) }
fn cga_is_all_ones(v: i32) -> bool { is_cint(v) && ap_is_all_ones(ci_ap(v)) }
fn cga_icmp_pred(i: i32) -> i64 { insts[inst_of(i)].pred as i64 }
// m_Neg(m_Specific(x))
fn cga_is_neg_of(v: i32, x: i32) -> bool { is_inst(v) && iop(v) == OP_SUB && cga_is_zero_int(op(v, 0)) && op(v, 1) == x }
fn cga_one_use(v: i32) -> bool { let u = vals[v].first_use; u >= 0 && uses[u].next < 0 }
fn cga_user_back(v: i32) -> i32 { uses[vals[v].first_use].user }
// matchSignedNewValueCC(I)
fn cga_signed_new_value_cc(i: i32) -> i64 {
    let u = cga_user_back(i);
    if iop(u) == OP_ICMP && cga_icmp_pred(u) == P_SLT && cga_is_zero_int(op(u, 1)) { return 8; }
    if iop(u) == OP_ICMP && cga_icmp_pred(u) == P_SGT && cga_is_all_ones(op(u, 1)) { return 9; }
    return -1;
}
// m_c_ICmp(Pred, L, m_Value()) with L a predicate on one operand: the matched predicate (swapped for the commuted
// order), -1 if no match
fn cga_c_icmp_neg(i: i32, x: i32) -> i64 {
    if iop(i) != OP_ICMP { return -1; }
    if cga_is_neg_of(op(i, 0), x) { return cga_icmp_pred(i); }
    if cga_is_neg_of(op(i, 1), x) { return pred_swapped(cga_icmp_pred(i)); }
    return -1;
}
fn cga_c_icmp_specific(i: i32, x: i32) -> i64 {
    if iop(i) != OP_ICMP { return -1; }
    if op(i, 0) == x { return cga_icmp_pred(i); }
    if op(i, 1) == x { return pred_swapped(cga_icmp_pred(i)); }
    return -1;
}
fn cga_eq_ne_cc(p: i64) -> i64 { if p == P_EQ { 4 } else if p == P_NE { 5 } else { -1 } }
// m_OneUse(m_c_<op>(m_Specific(x), m_Value()))
fn cga_one_use_c_binop(i: i32, o: i64, x: i32) -> bool { iop(i) == o && cga_one_use(i) && (op(i, 0) == x || op(i, 1) == x) }
// the user of an or / and result: m_ICmp(Pred, m_Value(), m_ZeroInt()) / m_SpecificICmp(SGT, m_Value(), m_AllOnes())
fn cga_logic_user_cc(i: i32) -> i64 {
    let u = cga_user_back(i);
    if iop(u) == OP_ICMP && cga_is_zero_int(op(u, 1)) {
        let p = cga_icmp_pred(u);
        if p == P_EQ { return 4; }
        if p == P_NE { return 5; }
        if p == P_SLT { return 8; }
    }
    if iop(u) == OP_ICMP && cga_icmp_pred(u) == P_SGT && cga_is_all_ones(op(u, 1)) { return 9; }
    return -1;
}
// getCmpArithCC(AI): -1 = COND_INVALID
fn cga_cmp_arith_cc(ai: i32) -> i64 {
    if !cga_one_use(ai) { return -1; }
    let i = cga_user_back(ai);
    let x = op(ai, 1);
    let rop = insts[inst_of(ai)].pred as i64;
    if rop == RMW_ADD {
        let p = cga_c_icmp_neg(i, x);
        if p >= 0 && cga_eq_ne_cc(p) >= 0 { return cga_eq_ne_cc(p); }
        if cga_one_use_c_binop(i, OP_ADD, x) { return cga_signed_new_value_cc(i); }
        return -1;
    }
    if rop == RMW_SUB {
        let p = cga_c_icmp_specific(i, x);
        if p >= 0 && cga_eq_ne_cc(p) >= 0 { return cga_eq_ne_cc(p); }
        if iop(i) == OP_SUB && cga_one_use(i) && op(i, 1) == x { return cga_signed_new_value_cc(i); }
        return -1;
    }
    if rop == RMW_OR {
        if !cga_one_use_c_binop(i, OP_OR, x) { return -1; }
        return cga_logic_user_cc(i);
    }
    if rop == RMW_AND {
        if cga_one_use_c_binop(i, OP_AND, x) { return cga_logic_user_cc(i); }
        if !is_cint(x) { return -1; }
        let c = ci_ap(x);
        let negc = ap_neg(c);
        if !ap_is_pow2(negc) { return -1; }
        // m_c_ICmp(Pred, m_Specific(AI), m_APInt(K))
        if iop(i) != OP_ICMP { return -1; }
        var p: i64 = -1;
        var k: i32 = -1;
        if op(i, 0) == ai && is_cint(op(i, 1)) { p = cga_icmp_pred(i); k = op(i, 1); }
        else if op(i, 1) == ai && is_cint(op(i, 0)) { p = pred_swapped(cga_icmp_pred(i)); k = op(i, 0); }
        if k < 0 { return -1; }
        let kv = ci_ap(k);
        if p == P_ULT && ap_eq(kv, negc) { return 4; }
        if p == P_UGT && ap_eq(kv, ap_not(c)) { return 5; }
        return -1;
    }
    if rop == RMW_XOR {
        let p = cga_c_icmp_specific(i, x);
        if p >= 0 && cga_eq_ne_cc(p) >= 0 { return cga_eq_ne_cc(p); }
        if cga_one_use_c_binop(i, OP_XOR, x) { return cga_signed_new_value_cc(i); }
        return -1;
    }
    return -1;
}

// X86TargetLowering::emitCmpArithAtomicRMWIntrinsic(AI)
fn cga_emit_cmp_arith_intrinsic(ai: i32, cc: i64) {
    irb_set_before(ai);
    irb_set_prefix("");
    var temp: i32 = -1;
    var ici = cga_user_back(ai);
    if iop(ici) != OP_ICMP {
        temp = ici;
        ici = cga_user_back(temp);
    }
    let rop = insts[inst_of(ai)].pred as i64;
    let id: i64 = if rop == RMW_ADD { IID_x86_atomic_add_cc } else if rop == RMW_SUB { IID_x86_atomic_sub_cc }
                  else if rop == RMW_OR { IID_x86_atomic_or_cc } else if rop == RMW_AND { IID_x86_atomic_and_cc }
                  else { IID_x86_atomic_xor_cc };
    let pcs = inst_get_md(ai, MDK_PCSECTIONS);
    let addr = op(ai, 0);
    let ccv = c_int(T_I32, cc);
    let aty = vals[ai].ty as i32;
    let val = op(ai, 1);
    let call = irb_intrinsic_call(id, [aty], [addr, val, ccv], []);
    if pcs >= 0 { inst_set_md(call, MDK_PCSECTIONS, pcs); }
    let res = irb_cast(OP_TRUNC, call, T_I1, "", false);
    if pcs >= 0 && is_inst(res) { inst_set_md(res, MDK_PCSECTIONS, pcs); }
    rauw(ici, res);
    inst_erase_from_parent(ici);
    if temp >= 0 { inst_erase_from_parent(temp); }
    inst_erase_from_parent(ai);
    cga_changed = true;
}
