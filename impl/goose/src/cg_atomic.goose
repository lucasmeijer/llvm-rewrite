// AtomicExpand for X86: the decisions of llvm/lib/CodeGen/AtomicExpandPass.cpp (AtomicExpandImpl::run and
// processAtomicInstr, atomicSizeSupported, isIdempotentRMW) with the X86TargetLowering hooks
// (llvm/lib/Target/X86/X86ISelLowering.cpp: setMaxAtomicSizeInBitsSupported, needsCmpXchgNb,
// shouldExpandAtomicLoadInIR / StoreInIR / RMWInIR, lowerIdempotentRMWIntoFencedLoad's early exits; the
// TargetLowering defaults of shouldCastAtomic*InIR, shouldInsertFencesForAtomic,
// shouldInsertTrailingSeqCstFenceForAtomicStore and shouldExpandAtomicCmpXchgInIR).
// Expansions: X86's CmpArithIntrinsic (getCmpArithCC, emitCmpArithAtomicRMWIntrinsic), CastToInteger for loads,
// stores and xchg, pointer cmpxchg (convertCmpXchgToIntegerType), lowerIdempotentRMWIntoFencedLoad, cmpxchg loops
// for RMW operations (insertRMWCmpXchgLoop, buildAtomicRMWValue) and the 128-bit load / store expansions, with
// X86's shouldExpandLogicAtomicRMWInIR and emitBitTestAtomicRMWIntrinsic, the sized __atomic_load_N /
// __atomic_store_N libcalls. Not ported (fail loudly): the other libcalls (generic ones with allocas, RMW and
// cmpxchg libcalls).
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
import build_libcalls;
import flags;
import bfi;
import instsimplify;
import scev_expander;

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
let RMW_FADD: i64 = 11;
let RMW_FSUB: i64 = 12;
let RMW_FMAX: i64 = 13;
let RMW_FMIN: i64 = 14;
let RMW_FMAXIMUM: i64 = 15;
let RMW_FMINIMUM: i64 = 16;
let RMW_UINC_WRAP: i64 = 17;
let RMW_UDEC_WRAP: i64 = 18;
let RMW_USUB_COND: i64 = 19;
let RMW_USUB_SAT: i64 = 20;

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

fn cga_process(fv: i32, i0: i32) {
    var i = i0;
    let o = iop(i);
    if o == OP_LOAD {
        if insts[inst_of(i)].ord == 0 { return; }
        if !cga_size_supported(i, dl_store_size(vals[i].ty as i32)) { cga_load_store_libcall(i, true); return; }
        // shouldCastAtomicLoadInIR: CastToInteger for floating point
        if ty_is_fp(vals[i].ty as i32) { i = cga_convert_load(i); }
        cga_try_expand_load(fv, i);
        return;
    }
    if o == OP_STORE {
        if insts[inst_of(i)].ord == 0 { return; }
        if !cga_size_supported(i, dl_store_size(vals[op(i, 0)].ty as i32)) { cga_load_store_libcall(i, false); return; }
        if ty_is_fp(vals[op(i, 0)].ty as i32) { i = cga_convert_store(i); }
        // tryExpandAtomicStore with shouldExpandAtomicStoreInIR
        let bits = cga_prim_bits(vals[op(i, 0)].ty as i32);
        if !cga_no_implicit_float(fv) && !x86_use_soft_float() {
            if bits == 128 && x86_is64() && x86_avx() { return; }
        }
        if cga_needs_cmpxchg_nb(bits) { cga_expand_store_to_xchg(fv, i); }
        return;
    }
    if o == OP_ATOMICRMW {
        if !cga_size_supported(i, dl_store_size(vals[op(i, 1)].ty as i32)) { cga_rmw_libcall(i); return; }
        let rop = insts[inst_of(i)].pred as i64;
        let vt = vals[op(i, 1)].ty as i32;
        // shouldCastAtomicRMWIInIR: xchg of a floating-point or pointer value
        if rop == RMW_XCHG && (ty_is_fp(vt) || ty_kind(vt) == TK_PTR) { i = cga_convert_xchg(i); }
        // (isIdempotentRMW && simplifyIdempotentRMW) || tryExpandAtomicRMW
        if cga_is_idempotent(i) {
            let l = cga_lower_idempotent(i);
            if l >= 0 { cga_try_expand_load(fv, l); return; }
        }
        cga_try_expand_rmw(fv, i);
        return;
    }
    if o == OP_CMPXCHG {
        if !cga_size_supported(i, dl_store_size(vals[op(i, 1)].ty as i32)) { cga_cas_libcall(i); return; }
        if ty_kind(vals[op(i, 1)].ty) == TK_PTR { i = cga_convert_cmpxchg(i); }
        // shouldExpandAtomicCmpXchgInIR: None; no fences, no trailing fence; getMinCmpXchgSizeInBits is 0
        return;
    }
}
// isIdempotentRMW(RMWI)
fn cga_is_idempotent(ai: i32) -> bool {
    if inst_is_volatile(ai) { return false; }
    let c = op(ai, 1);
    if !is_cint(c) || ty_is_vector(vals[c].ty) { return false; }
    let ap = ci_ap(c);
    let rop = insts[inst_of(ai)].pred as i64;
    if rop == RMW_ADD || rop == RMW_SUB || rop == RMW_OR || rop == RMW_XOR { return ap_is_zero(ap); }
    if rop == RMW_AND { return ap_is_all_ones(ap); }
    if rop == RMW_MIN { return ap_is_max_signed(ap); }
    if rop == RMW_MAX { return ap_is_min_signed(ap); }
    if rop == RMW_UMIN { return ap_is_all_ones(ap); }
    if rop == RMW_UMAX { return ap_is_zero(ap); }
    return false;
}
// tryExpandAtomicLoad(LI) with X86TargetLowering::shouldExpandAtomicLoadInIR
fn cga_try_expand_load(fv: i32, li: i32) {
    let bits = cga_prim_bits(vals[li].ty as i32);
    if !cga_no_implicit_float(fv) && !x86_use_soft_float() {
        if bits == 128 && x86_is64() && x86_avx() { return; }
    }
    if cga_needs_cmpxchg_nb(bits) { cga_expand_load_to_cmpxchg(li); }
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

// ---------------------------------------------------------------------------------------------
// Expansions: ReplacementIRBuilder (IRBuilder<InstSimplifyFolder, IRBuilderCallbackInserter> at an instruction,
// copying !mmra / !pcsections to everything it creates), convertAtomicLoad/Store/XchgToIntegerType,
// convertCmpXchgToIntegerType, expandAtomicLoadToCmpXchg, expandAtomicStoreToXChg, createCmpXchgInstFun,
// insertRMWCmpXchgLoop, expandAtomicRMWToCmpXchg, buildAtomicRMWValue (LowerAtomic.cpp), copyMetadataForAtomic,
// and X86TargetLowering::lowerIdempotentRMWIntoFencedLoad.

var cab_mmra: i32 = -1;
var cab_pcs: i32 = -1;
// ReplacementIRBuilder Builder(I, DL)
fn cab_begin(i: i32) {
    irb_set_prefix("");
    irb_set_before(i);
    cab_mmra = inst_get_md(i, MDK_MMRA);
    cab_pcs = inst_get_md(i, MDK_PCSECTIONS);
}
// addMD(I): !mmra where an instruction can have one (fences and memory accesses), !pcsections always
fn cab_md(i: i32) -> i32 {
    if !is_inst(i) { return i; }
    let o = iop(i);
    if o == OP_FENCE || inst_may_read_or_write_memory(i) { inst_set_md(i, MDK_MMRA, cab_mmra); }
    inst_set_md(i, MDK_PCSECTIONS, cab_pcs);
    return i;
}
fn cab_insert(iv: i32, name: const u8[:]) -> i32 { return cab_md(irb_insert(iv, name, name.len > 0)); }
fn cab_binop(o: i64, a: i32, b: i32, name: const u8[:]) -> i32 {
    let f = sxf_binop(o, a, b);
    if f >= 0 { return f; }
    return cab_insert(create_inst(o, vals[a].ty as i32, [a, b]), name);
}
fn cab_cast(o: i64, v: i32, ty: i32, name: const u8[:]) -> i32 {
    if vals[v].ty as i32 == ty { return v; }
    let f = sxf_cast(o, v, ty);
    if f >= 0 { return f; }
    return cab_insert(create_inst(o, ty, [v]), name);
}
fn cab_icmp(p: i64, a: i32, b: i32) -> i32 {
    let f = sxf_cmp(p, a, b);
    if f >= 0 { return f; }
    let c = create_inst(OP_ICMP, T_I1, [a, b]);
    insts[inst_of(c)].pred = p as u8;
    return cab_insert(c, "");
}
fn cab_select(c: i32, t: i32, f0: i32, name: const u8[:]) -> i32 {
    let f = sxf_select(c, t, f0);
    if f >= 0 { return f; }
    return cab_insert(create_inst(OP_SELECT, vals[t].ty as i32, [c, t, f0]), name);
}
fn cab_binary_intrinsic(id: i64, a: i32, b: i32, name: const u8[:]) -> i32 {
    let q = sxf_begin();
    let f = simplify_binary_intrinsic(id as i32, vals[a].ty as i32, a, b, 0, q);
    sxf_end();
    if f >= 0 { return f; }
    let c = irb_intrinsic_call(id, [vals[a].ty as i32], [a, b], []);
    if name.len > 0 { set_name(c, name); }
    return cab_md(c);
}
fn cab_load(t: i32, p: i32, al: i64, vol: bool, ord: u8, ss: i32) -> i32 {
    let l = irb_load(t, p, al, vol, "", false);
    insts[inst_of(l)].ord = ord;
    insts[inst_of(l)].ss = ss;
    return cab_md(l);
}
fn cab_store(v: i32, p: i32, al: i64, vol: bool, ord: u8, ss: i32) -> i32 {
    let s = irb_store(v, p, al, vol);
    insts[inst_of(s)].ord = ord;
    insts[inst_of(s)].ss = ss;
    return cab_md(s);
}
fn cab_cmpxchg(p: i32, c: i32, n: i32, al: i64, so: u8, fo: u8, ss: i32) -> i32 {
    let ct = vals[c].ty as i32;
    let at = ints.len as i32;
    ints.push(ct);
    ints.push(T_I1);
    let rt = ty_struct_run(at, 2, false);
    let x = create_inst(OP_CMPXCHG, rt, [p, c, n]);
    let ii = inst_of(x);
    insts[ii].ord = so;
    insts[ii].ord2 = fo;
    insts[ii].ss = ss;
    sr_set_inst_align(x, al);
    return cab_insert(x, "");
}
fn cab_atomicrmw(rop: i64, p: i32, v: i32, al: i64, ord: u8, ss: i32) -> i32 {
    let x = create_inst(OP_ATOMICRMW, vals[v].ty as i32, [p, v]);
    let ii = inst_of(x);
    insts[ii].pred = rop as u8;
    insts[ii].ord = ord;
    insts[ii].ss = ss;
    sr_set_inst_align(x, al);
    return cab_insert(x, "");
}
fn cab_extractvalue(agg: i32, k: i32, name: const u8[:]) -> i32 { return cab_md(irb_extractvalue(agg, [k], name)); }
fn cab_insertvalue(agg: i32, v: i32, k: i32) -> i32 { return cab_md(irb_insertvalue(agg, v, [k], "")); }

fn cga_align(i: i32) -> i64 { let a = insts[inst_of(i)].align as i64; return if a == 0 { 1 } else { (1 as i64) << ((a - 1) as u64) }; }
fn cga_vol(i: i32) -> bool { (insts[inst_of(i)].bits & 1) != 0 }
// Type::getPrimitiveSizeInBits (0 for pointers and aggregates)
fn cga_prim_bits(t: i32) -> i64 {
    if ty_kind(t) == TK_PTR || ty_is_struct(t) || ty_is_array(t) { return 0; }
    // a vector: the element's primitive size times the count (0 for a vector of pointers)
    if ty_is_vector(t) {
        let e = ty_scalar(t);
        if ty_kind(e) == TK_PTR { return 0; }
        return dl_size_bits(e) * ty_count(t);
    }
    return dl_size_bits(t);
}
// AtomicCmpXchgInst::getStrongestFailureOrdering
fn cga_strongest_failure(o: u8) -> u8 {
    if o == 5 || o == 2 { return 2; }
    if o == 6 || o == 4 { return 4; }
    return 7;
}
// getCorrespondingIntegerType(T, DL): the store size of getMemValueType
fn cga_int_type(t: i32) -> i32 { ty_int(dl_store_size(t) * 8) }
// copyMetadataForAtomic(Dest, Source)
fn cga_copy_md_for_atomic(d: i32, s: i32) {
    let kinds: i32[8] = [MDK_DBG, MDK_TBAA, MDK_TBAA_STRUCT, MDK_ALIAS_SCOPE, MDK_NOALIAS, MDK_NOALIAS_ADDRSPACE, MDK_LLVM_ACCESS_GROUP, MDK_MMRA];
    let ii = inst_of(s);
    let at = insts[ii].md;
    for k in insts[ii].nmd {
        let kind = md_att[at + 2 * k];
        let node = md_att[at + 2 * k + 1];
        var keep = false;
        for x in kinds { if x == kind { keep = true; } }
        if !keep && (kind == md_kind_id("amdgpu.no.remote.memory") || kind == md_kind_id("amdgpu.no.fine.grained.memory")) { keep = true; }
        if keep { inst_set_md(d, kind, node); }
    }
}
// setExplicitlyUnknownBranchWeightsIfProfiled(I, "atomic-expand")
fn cga_unknown_weights(i: i32) {
    if flag_bool("profcheck-disable-metadata-fixes", false) { return; }
    let has, c = bf_entry_count(block_func(inst_parent(i)));
    if !has || c == 0 { return; }
    let ops: i32[2] = [md_string("unknown"), md_string("atomic-expand")];
    inst_set_md(i, MDK_PROF, md_get(MK_TUPLE, -1, ops[..], false));
}

// convertAtomicLoadToIntegerType(LI)
fn cga_convert_load(li: i32) -> i32 {
    let t = vals[li].ty as i32;
    let nt = cga_int_type(t);
    cab_begin(li);
    let nl = cab_load(nt, op(li, 0), cga_align(li), cga_vol(li), insts[inst_of(li)].ord, insts[inst_of(li)].ss);
    let nv = if ty_kind(ty_scalar(t)) == TK_PTR { cab_cast(OP_INTTOPTR, nl, t, "") } else { cab_cast(OP_BITCAST, nl, t, "") };
    rauw(li, nv);
    inst_erase_from_parent(li);
    cga_changed = true;
    return nl;
}
// convertAtomicStoreToIntegerType(SI)
fn cga_convert_store(si: i32) -> i32 {
    cab_begin(si);
    let v = op(si, 0);
    let nt = cga_int_type(vals[v].ty as i32);
    let nv = if ty_kind(ty_scalar(vals[v].ty as i32)) == TK_PTR { cab_cast(OP_PTRTOINT, v, nt, "") } else { cab_cast(OP_BITCAST, v, nt, "") };
    let ns = cab_store(nv, op(si, 1), cga_align(si), cga_vol(si), insts[inst_of(si)].ord, insts[inst_of(si)].ss);
    inst_erase_from_parent(si);
    cga_changed = true;
    return ns;
}
// convertAtomicXchgToIntegerType(RMWI)
fn cga_convert_xchg(ai: i32) -> i32 {
    let t = vals[ai].ty as i32;
    let nt = cga_int_type(t);
    cab_begin(ai);
    let v = op(ai, 1);
    let nv = if ty_kind(vals[v].ty) == TK_PTR { cab_cast(OP_PTRTOINT, v, nt, "") } else { cab_cast(OP_BITCAST, v, nt, "") };
    let nr = cab_atomicrmw(RMW_XCHG, op(ai, 0), nv, cga_align(ai), insts[inst_of(ai)].ord, insts[inst_of(ai)].ss);
    if cga_vol(ai) { insts[inst_of(nr)].bits |= 1; }
    cga_copy_md_for_atomic(nr, ai);
    let rv = if ty_kind(t) == TK_PTR { cab_cast(OP_INTTOPTR, nr, t, "") } else { cab_cast(OP_BITCAST, nr, t, "") };
    rauw(ai, rv);
    inst_erase_from_parent(ai);
    cga_changed = true;
    return nr;
}
// convertCmpXchgToIntegerType(CI)
fn cga_convert_cmpxchg(ci: i32) -> i32 {
    let ct = vals[op(ci, 1)].ty as i32;
    let nt = cga_int_type(ct);
    cab_begin(ci);
    let ncmp = cab_cast(OP_PTRTOINT, op(ci, 1), nt, "");
    let nnew = cab_cast(OP_PTRTOINT, op(ci, 2), nt, "");
    let x = insts[inst_of(ci)];
    let nci = cab_cmpxchg(op(ci, 0), ncmp, nnew, cga_align(ci), x.ord, x.ord2, x.ss);
    insts[inst_of(nci)].bits = x.bits & 3;   // volatile, weak
    var oldv = cab_extractvalue(nci, 0, "");
    let succ = cab_extractvalue(nci, 1, "");
    oldv = cab_cast(OP_INTTOPTR, oldv, ct, "");
    var res = c_poison(vals[ci].ty as i32);
    res = cab_insertvalue(res, oldv, 0);
    res = cab_insertvalue(res, succ, 1);
    rauw(ci, res);
    inst_erase_from_parent(ci);
    cga_changed = true;
    return nci;
}
// expandAtomicLoadToCmpXchg(LI)
fn cga_expand_load_to_cmpxchg(li: i32) {
    cab_begin(li);
    var ord = insts[inst_of(li)].ord;
    if ord == 1 { ord = 2; }
    let t = vals[li].ty as i32;
    let need_bc = ty_is_fp(t) || ty_is_vector(t);
    let ct = if need_bc { ty_int(cga_prim_bits(t)) } else { t };
    let dummy = c_null(ct);
    let pair = cab_cmpxchg(op(li, 0), dummy, dummy, cga_align(li), ord, cga_strongest_failure(ord), insts[inst_of(li)].ss);
    if cga_vol(li) { insts[inst_of(pair)].bits |= 1; }
    var loaded = cab_extractvalue(pair, 0, "loaded");
    if need_bc { loaded = cab_cast(OP_BITCAST, loaded, t, ""); }
    rauw(li, loaded);
    inst_erase_from_parent(li);
    cga_changed = true;
}
// expandAtomicStoreToXChg(SI)
fn cga_expand_store_to_xchg(fv: i32, si: i32) {
    cab_begin(si);
    var ord = insts[inst_of(si)].ord;
    if ord == 1 { ord = 2; }
    let ai = cab_atomicrmw(RMW_XCHG, op(si, 1), op(si, 0), cga_align(si), ord, insts[inst_of(si)].ss);
    if cga_vol(si) { insts[inst_of(ai)].bits |= 1; }
    inst_erase_from_parent(si);
    cga_changed = true;
    cga_try_expand_rmw(fv, ai);
}
// X86TargetLowering::lowerIdempotentRMWIntoFencedLoad(AI): the load, or -1
fn cga_lower_idempotent(ai: i32) -> i32 {
    let native: i64 = if x86_is64() { 64 } else { 32 };
    let t = vals[ai].ty as i32;
    if cga_prim_bits(t) > native { return -1; }
    let c = op(ai, 1);
    let rop = insts[inst_of(ai)].pred as i64;
    if is_cint(c) && rop == RMW_OR && ap_is_zero(ci_ap(c)) && vals[ai].first_use < 0 { return -1; }
    // IRBuilder<ConstantFolder, IRBuilderCallbackInserter> copying !pcsections
    irb_set_prefix("");
    irb_set_before(ai);
    let pcs = inst_get_md(ai, MDK_PCSECTIONS);
    let ss = insts[inst_of(ai)].ss;
    let ord = cga_strongest_failure(insts[inst_of(ai)].ord);
    let fence = create_inst(OP_FENCE, T_VOID, []);
    insts[inst_of(fence)].ord = 7;
    insts[inst_of(fence)].ss = ss;
    irb_insert(fence, "", false);
    if pcs >= 0 { inst_set_md(fence, MDK_PCSECTIONS, pcs); }
    let l = irb_load(t, op(ai, 0), cga_align(ai), false, "", false);
    if pcs >= 0 { inst_set_md(l, MDK_PCSECTIONS, pcs); }
    insts[inst_of(l)].ord = ord;
    insts[inst_of(l)].ss = ss;
    rauw(ai, l);
    inst_erase_from_parent(ai);
    cga_changed = true;
    return l;
}
// buildAtomicRMWValue(Op, Builder, Loaded, Val)
fn cga_build_rmw_value(rop: i64, loaded: i32, v: i32) -> i32 {
    let t = vals[loaded].ty as i32;
    if rop == RMW_XCHG { return v; }
    if rop == RMW_ADD { return cab_binop(OP_ADD, loaded, v, "new"); }
    if rop == RMW_SUB { return cab_binop(OP_SUB, loaded, v, "new"); }
    if rop == RMW_AND { return cab_binop(OP_AND, loaded, v, "new"); }
    if rop == RMW_NAND {
        let a = cab_binop(OP_AND, loaded, v, "");
        let m1 = c_all_ones_cga(vals[a].ty as i32);
        return cab_binop(OP_XOR, a, m1, "new");
    }
    if rop == RMW_OR { return cab_binop(OP_OR, loaded, v, "new"); }
    if rop == RMW_XOR { return cab_binop(OP_XOR, loaded, v, "new"); }
    if rop == RMW_MAX { return cab_select(cab_icmp(P_SGT, loaded, v), loaded, v, "new"); }
    if rop == RMW_MIN { return cab_select(cab_icmp(P_SLE, loaded, v), loaded, v, "new"); }
    if rop == RMW_UMAX { return cab_select(cab_icmp(P_UGT, loaded, v), loaded, v, "new"); }
    if rop == RMW_UMIN { return cab_select(cab_icmp(P_ULE, loaded, v), loaded, v, "new"); }
    if rop == RMW_FADD { return cab_binop(OP_FADD, loaded, v, "new"); }
    if rop == RMW_FSUB { return cab_binop(OP_FSUB, loaded, v, "new"); }
    if rop == RMW_FMAX { return cab_binary_intrinsic(IID_maxnum, loaded, v, ""); }
    if rop == RMW_FMIN { return cab_binary_intrinsic(IID_minnum, loaded, v, ""); }
    if rop == RMW_FMAXIMUM { return cab_binary_intrinsic(IID_maximum, loaded, v, ""); }
    if rop == RMW_FMINIMUM { return cab_binary_intrinsic(IID_minimum, loaded, v, ""); }
    if rop == RMW_UINC_WRAP {
        let inc = cab_binop(OP_ADD, loaded, c_int(t, 1), "");
        let cmp = cab_icmp(P_UGE, loaded, v);
        return cab_select(cmp, c_int(t, 0), inc, "new");
    }
    if rop == RMW_UDEC_WRAP {
        let dec = cab_binop(OP_SUB, loaded, c_int(t, 1), "");
        let eq0 = cab_icmp(P_EQ, loaded, c_int(t, 0));
        let gt = cab_icmp(P_UGT, loaded, v);
        let orv = cab_binop(OP_OR, eq0, gt, "");
        return cab_select(orv, v, dec, "new");
    }
    if rop == RMW_USUB_COND {
        let cmp = cab_icmp(P_UGE, loaded, v);
        let sub = cab_binop(OP_SUB, loaded, v, "");
        return cab_select(cmp, sub, loaded, "new");
    }
    if rop == RMW_USUB_SAT { return cab_binary_intrinsic(IID_usub_sat, loaded, v, "new"); }
    cga_np("buildAtomicRMWValue of an unknown operation");
    return v;
}
fn c_all_ones_cga(t: i32) -> i32 { c_int(t, -1) }
// insertRMWCmpXchgLoop + createCmpXchgInstFun, for expandAtomicRMWToCmpXchg(AI)
fn cga_expand_rmw_to_cmpxchg(ai: i32) { cga_expand_rmw_to_cmpxchg_impl(ai, false); }
// expandAtomicRMWToCmpXchg(AI, CreateCmpXchg): createCmpXchgInstFun, or (libcall_cas) the cmpxchg of
// expandAtomicRMWToLibcall's fallback, expanded to a __atomic_compare_exchange call right away
fn cga_expand_rmw_to_cmpxchg_impl(ai: i32, libcall_cas: bool) {
    let fv = block_func(inst_parent(ai));
    if func_has_fn_attr(fv, AK_StrictFP) { cga_np("an atomicrmw cmpxchg loop in a strictfp function"); }
    cab_begin(ai);
    let rt = vals[ai].ty as i32;
    let addr = op(ai, 0);
    let al = cga_align(ai);
    let x = insts[inst_of(ai)];
    let vol = (x.bits & 1) != 0;
    let bb = inst_parent(ai);
    let exitb = split_block(bb, ai, "atomicrmw.end");
    let loopb = create_block_before(fv, exitb, "atomicrmw.start");
    inst_erase_from_parent(block_terminator(bb));
    irb_set_end(bb);
    let init = cab_load(rt, addr, al, false, 0, -1);
    if vol { insts[inst_of(init)].bits |= 1; }
    cab_insert(create_inst(OP_BR, T_VOID, [loopb]), "");
    irb_set_end(loopb);
    let pn = new_inst(OP_PHI, rt, 2);
    vals[pn].nops = 0;
    cab_insert(pn, "loaded");
    phi_add_incoming(pn, init, bb);
    // X86: shouldIssueAtomicLoadForAtomicEmulationLoop is false
    let nv0 = cga_build_rmw_value(x.pred as i64, pn, op(ai, 1));
    let mo: u8 = if x.ord == 1 { 2 } else { x.ord };
    // createCmpXchgInstFun
    var nv = nv0;
    var lv = pn;
    let need_bc = !libcall_cas && (ty_is_fp(vals[nv].ty as i32) || ty_is_vector(vals[nv].ty as i32));
    if need_bc {
        let it = ty_int(cga_prim_bits(vals[nv].ty as i32));
        nv = cab_cast(OP_BITCAST, nv, it, "");
        lv = cab_cast(OP_BITCAST, lv, it, "");
    }
    let pair = cab_cmpxchg(addr, lv, nv, al, mo, cga_strongest_failure(mo), x.ss);
    if vol { insts[inst_of(pair)].bits |= 1; }
    cga_copy_md_for_atomic(pair, ai);
    let succ = cab_extractvalue(pair, 1, "success");
    var nl = cab_extractvalue(pair, 0, "newloaded");
    if need_bc { nl = cab_cast(OP_BITCAST, nl, rt, ""); }
    if libcall_cas {
        // expandAtomicCASToLibcall(Pair, ...) with its own IRBuilder at the cmpxchg
        let sb = irb_bb; let sp = irb_pos; let sh = irb_head; let sd = irb_dl;
        cga_cas_libcall(pair);
        irb_bb = sb; irb_pos = sp; irb_head = sh; irb_dl = sd;
    }
    phi_add_incoming(pn, nl, loopb);
    let br = cab_insert(create_inst(OP_CONDBR, T_VOID, [succ, exitb, loopb]), "");
    cga_unknown_weights(br);
    rauw(ai, nl);
    inst_erase_from_parent(ai);
    cga_changed = true;
}

// shouldExpandLogicAtomicRMWInIR's FindSingleBitChange: (value, kind) with kind 0 undef, 1 constant, 2 not-constant,
// 3 shift, 4 not-shift
fn cga_single_bit_change(v: i32) -> i32, i64 {
    if is_cint(v) && !ty_is_vector(vals[v].ty) {
        let a = ci_ap(v);
        if ap_is_pow2_u64(ap_zext64(a)) { return v, 1; }
        if ap_is_pow2_u64(ap_zext64(ap_not(a))) { return v, 2; }
        return v, 0;
    }
    if !is_inst(v) { return -1, 0; }
    var i = v;
    var nt = false;
    if iop(i) == OP_XOR && cga_is_all_ones(op(i, 1)) { nt = true; i = op(i, 0); }
    else if iop(i) == OP_SUB && cga_is_all_ones(op(i, 0)) { nt = true; i = op(i, 1); }
    if nt && !is_inst(i) { return -1, 0; }
    if iop(i) == OP_SHL {
        let sv = op(i, 0);
        if !is_cint(sv) { return -1, 0; }
        if !(ap_active_bits(ci_ap(sv)) <= 64 && ap_zext64(ci_ap(sv)) == 1) { return -1, 0; }
        let k: i64 = if nt { 4 } else { 3 };
        var bitv = op(i, 1);
        let mask = (cga_prim_bits(vals[i].ty as i32) - 1) as u64;
        if is_inst(bitv) && iop(bitv) == OP_AND {
            if cgp_specific_int_cga(op(bitv, 1), mask) { bitv = op(bitv, 0); }
            else if cgp_specific_int_cga(op(bitv, 0), mask) { bitv = op(bitv, 1); }
        }
        return bitv, k;
    }
    return -1, 0;
}
fn ap_is_pow2_u64(x: u64) -> bool { x != 0 && (x & (x - 1)) == 0 }
fn cgp_specific_int_cga(x: i32, v: u64) -> bool { is_cint(x) && ap_active_bits(ci_ap(x)) <= 64 && ap_zext64(ci_ap(x)) == v }
// X86TargetLowering::shouldExpandLogicAtomicRMWInIR: 0 None, 1 CmpXChg, 2 BitTestIntrinsic
fn cga_logic_kind(ai: i32) -> i64 {
    if vals[ai].first_use < 0 { return 0; }
    let rop = insts[inst_of(ai)].pred as i64;
    if rop == RMW_XOR && is_cint(op(ai, 1)) && ap_is_min_signed(ci_ap(op(ai, 1))) { return 0; }
    let i = cga_user_back(ai);
    let bv, bk = cga_single_bit_change(op(ai, 1));
    if bk == 0 || !cga_one_use(ai) || iop(i) != OP_AND || cga_prim_bits(vals[ai].ty as i32) == 8 || inst_parent(ai) != inst_parent(i) { return 1; }
    let oi: i64 = if op(i, 0) == ai { 1 } else { 0 };
    if ai == op(i, oi) { return 1; }
    if bk == 1 || bk == 2 {
        let c1 = op(ai, 1);
        let c2 = op(i, oi);
        if !is_cint(c2) || !ap_is_pow2_u64(ap_zext64(ci_ap(c2))) { return 1; }
        if rop == RMW_AND { return if ap_eq(ap_not(ci_ap(c1)), ci_ap(c2)) { 2 } else { 1 }; }
        return if c1 == c2 { 2 } else { 1 };
    }
    let tv, tk = cga_single_bit_change(op(i, oi));
    if tk != 3 && tk != 4 { return 1; }
    if bv != tv { return 1; }
    if rop == RMW_AND { return if bk == 4 && tk == 3 { 2 } else { 1 }; }
    return if bk == 3 && tk == 3 { 2 } else { 1 };
}
// tryExpandAtomicRMW(AI) with X86TargetLowering::shouldExpandAtomicRMWInIR
fn cga_try_expand_rmw(fv: i32, ai: i32) {
    let native: i64 = if x86_is64() { 64 } else { 32 };
    let bits = cga_prim_bits(vals[ai].ty as i32);
    let rop = insts[inst_of(ai)].pred as i64;
    if bits > native {
        if cga_needs_cmpxchg_nb(dl_size_bits(vals[ai].ty as i32)) { cga_expand_rmw_to_cmpxchg(ai); }
        return;
    }
    if rop == RMW_XCHG { return; }
    if rop == RMW_ADD || rop == RMW_SUB || rop == RMW_OR || rop == RMW_AND || rop == RMW_XOR {
        // shouldExpandCmpArithRMWInIR (and / or / xor: shouldExpandLogicAtomicRMWInIR after it)
        let cc = cga_cmp_arith_cc(ai);
        if cc >= 0 { cga_emit_cmp_arith_intrinsic(ai, cc); return; }
        if rop == RMW_ADD || rop == RMW_SUB { return; }
        let k = cga_logic_kind(ai);
        if k == 0 { return; }
        if k == 2 { cga_emit_bit_test_intrinsic(ai); return; }
        cga_expand_rmw_to_cmpxchg(ai);
        return;
    }
    cga_expand_rmw_to_cmpxchg(ai);
}

// X86TargetLowering::emitBitTestAtomicRMWIntrinsic(AI)
fn cga_emit_bit_test_intrinsic(ai: i32) {
    irb_set_prefix("");
    irb_set_before(ai);
    let pcs = inst_get_md(ai, MDK_PCSECTIONS);
    let rop = insts[inst_of(ai)].pred as i64;
    let idc: i64 = if rop == RMW_OR { IID_x86_atomic_bts } else if rop == RMW_XOR { IID_x86_atomic_btc } else { IID_x86_atomic_btr };
    let idi: i64 = if rop == RMW_OR { IID_x86_atomic_bts_rm } else if rop == RMW_XOR { IID_x86_atomic_btc_rm } else { IID_x86_atomic_btr_rm };
    let i = cga_user_back(ai);
    let addr = op(ai, 0);
    let aty = vals[ai].ty as i32;
    var result: i32 = -1;
    let bv, bk = cga_single_bit_change(op(ai, 1));
    if bk == 1 || bk == 2 {
        let c = op(i, if op(i, 0) == ai { 1 } else { 0 });
        let imm = lsr_ctz_cga(ap_zext64(ci_ap(c)));
        let i8c = c_int(T_I8, imm);
        result = irb_intrinsic_call(idc, [aty], [addr, i8c], []);
        if pcs >= 0 { inst_set_md(result, MDK_PCSECTIONS, pcs); }
    } else {
        let sbits = cga_prim_bits(vals[bv].ty as i32);
        let mask = c_int(vals[bv].ty as i32, sbits - 1);
        let bitpos = irb_binop(OP_AND, bv, mask, "", false);
        if pcs >= 0 && is_inst(bitpos) { inst_set_md(bitpos, MDK_PCSECTIONS, pcs); }
        result = irb_intrinsic_call(idi, [aty], [addr, bitpos], []);
        if pcs >= 0 { inst_set_md(result, MDK_PCSECTIONS, pcs); }
        // CreateZExtOrTrunc(Result, AI->getType())
        if vals[result].ty as i32 != aty {
            let o = if ty_bits(vals[result].ty) < ty_bits(aty) { OP_ZEXT } else { OP_TRUNC };
            result = irb_cast(o, result, aty, "", false);
            if pcs >= 0 && is_inst(result) { inst_set_md(result, MDK_PCSECTIONS, pcs); }
        }
        // a user of I other than an equality compare with zero needs the bit at its position
        var u = vals[i].first_use;
        while u >= 0 {
            let us = uses[u].user;
            u = uses[u].next;
            if iop(us) == OP_ICMP {
                let p = insts[inst_of(us)].pred as i64;
                if p == P_EQ || p == P_NE {
                    let c0 = op(us, 0);
                    let c1 = op(us, 1);
                    let c = if is_cint(c0) { c0 } else if is_cint(c1) { c1 } else { -1 };
                    if c >= 0 && ap_is_zero(ci_ap(c)) { continue; }
                }
            }
            result = irb_binop(OP_SHL, result, bitpos, "", false);
            if pcs >= 0 && is_inst(result) { inst_set_md(result, MDK_PCSECTIONS, pcs); }
            break;
        }
    }
    rauw(i, result);
    inst_erase_from_parent(i);
    inst_erase_from_parent(ai);
    cga_changed = true;
}
fn lsr_ctz_cga(x: u64) -> i64 { if x == 0 { return 64; } var n: i64 = 0; var y = x; while (y & 1) == 0 { n++; y = y >> 1; } return n; }

// expandAtomicLoadToLibcall / expandAtomicStoreToLibcall (handleUnsupportedAtomicSize when it fails)
fn cga_load_store_libcall(i: i32, is_load: bool) {
    let x = insts[inst_of(i)];
    let size = dl_store_size(if is_load { vals[i].ty as i32 } else { vals[op(i, 0)].ty as i32 });
    let ok = if is_load { cga_op_to_libcall(i, CGA_LC_LOAD, size, cga_align(i), op(i, 0), -1, -1, x.ord, 0) }
             else { cga_op_to_libcall(i, CGA_LC_STORE, size, cga_align(i), op(i, 1), op(i, 0), -1, x.ord, 0) };
    if !ok { cga_np(if is_load { "an unsupported atomic load size" } else { "an unsupported atomic store size" }); }
}
// expandAtomicCASToLibcall
fn cga_cas_libcall(ci: i32) {
    let x = insts[inst_of(ci)];
    let size = dl_store_size(vals[op(ci, 1)].ty as i32);
    if !cga_op_to_libcall(ci, CGA_LC_CAS, size, cga_align(ci), op(ci, 0), op(ci, 2), op(ci, 1), x.ord, x.ord2) {
        cga_np("an unsupported cmpxchg size");
    }
}
// expandAtomicRMWToLibcall: a sized or generic libcall (GetRMWLibcall), else a cmpxchg loop whose cmpxchg becomes a
// libcall
fn cga_rmw_libcall(ai: i32) {
    let x = insts[inst_of(ai)];
    let rop = x.pred as i64;
    let kind = cga_rmw_libcall_kind(rop);
    let size = dl_store_size(vals[op(ai, 1)].ty as i32);
    if kind >= 0 && cga_op_to_libcall(ai, kind, size, cga_align(ai), op(ai, 0), op(ai, 1), -1, x.ord, 0) { return; }
    cga_expand_rmw_to_cmpxchg_impl(ai, true);
}

// the libcall families (RTLIB::ATOMIC_*): index 0 is the generic (unsized) call
let CGA_LC_LOAD = 0;
let CGA_LC_STORE = 1;
let CGA_LC_CAS = 2;
let CGA_LC_XCHG = 3;
let CGA_LC_ADD = 4;
let CGA_LC_SUB = 5;
let CGA_LC_AND = 6;
let CGA_LC_OR = 7;
let CGA_LC_XOR = 8;
let CGA_LC_NAND = 9;
fn cga_libcall_base(kind: i64) -> const u8[:] {
    return match kind {
        0 => "__atomic_load", 1 => "__atomic_store", 2 => "__atomic_compare_exchange", 3 => "__atomic_exchange",
        4 => "__atomic_fetch_add", 5 => "__atomic_fetch_sub", 6 => "__atomic_fetch_and", 7 => "__atomic_fetch_or",
        8 => "__atomic_fetch_xor", _ => "__atomic_fetch_nand",
    };
}
// GetRMWLibcall(Op): -1 = {} (min / max / fp / wrap / cond operations)
fn cga_rmw_libcall_kind(rop: i64) -> i64 {
    if rop == RMW_XCHG { return CGA_LC_XCHG; }
    if rop == RMW_ADD { return CGA_LC_ADD; }
    if rop == RMW_SUB { return CGA_LC_SUB; }
    if rop == RMW_AND { return CGA_LC_AND; }
    if rop == RMW_OR { return CGA_LC_OR; }
    if rop == RMW_XOR { return CGA_LC_XOR; }
    if rop == RMW_NAND { return CGA_LC_NAND; }
    return -1;
}

// AllocaBuilder(&F->getEntryBlock().front()).CreateAlloca(Ty) + setAlignment(AllocaAlignment)
fn cga_entry_alloca(front: i32, t: i32, al: i64) -> i32 {
    let sb = irb_bb; let sp = irb_pos; let sh = irb_head; let sd = irb_dl;
    irb_set_before(front);
    let a = create_inst(OP_ALLOCA, ty_ptr(dl_alloca_addr_space), [c_int(T_I32, 1)]);
    insts[inst_of(a)].ty2 = t;
    sr_set_inst_align(a, al);
    irb_insert(a, "", false);
    irb_bb = sb; irb_pos = sp; irb_head = sh; irb_dl = sd;
    return a;
}

// expandAtomicOpToLibcall(I, Size, Alignment, PointerOperand, ValueOperand, CASExpected, Ordering, Ordering2,
// Libcalls); -1 for a null operand
fn cga_op_to_libcall(i: i32, kind: i64, size: i64, al: i64, p0: i32, valop: i32, casexp: i32, ord: u8, ord2: u8) -> bool {
    let fv = inst_func(i);
    // AllocaBuilder(&F->getEntryBlock().front()): a fixed insertion point
    let front = block_first(func_entry(fv));
    let largest: i64 = if cgp_dl_largest_legal_int_bits() >= 64 { 16 } else { 8 };
    let sized = al >= size && (size == 1 || size == 2 || size == 4 || size == 8 || size == 16) && size <= largest;
    if x86_is_windows() && size == 16 { cga_np("16-byte atomic libcalls on Windows (<2 x i64>)"); }
    let sit = ty_int(size * 8);
    let aal = dl_align(sit, false);
    let has_result = vals[i].ty as i32 != T_VOID;
    // the generic forms exist for load / store / cmpxchg / xchg only
    if !sized && kind >= CGA_LC_ADD { return false; }
    // IRBuilder<> Builder(I)
    irb_set_prefix("");
    irb_set_before(i);
    let ordv = c_int(T_I32, cga_to_cabi(ord));
    var args: i32[>..<] = [];
    if !sized { args.push(c_int(ty_int(dl_ptr(0).bits), size)); }
    let ptr = if ptr_as_cga(vals[p0].ty as i32) != 0 { irb_cast(OP_ADDRSPACECAST, p0, T_PTR, "", false) } else { p0 };
    args.push(ptr);
    var a_cas: i32 = -1;
    var a_val: i32 = -1;
    var a_res: i32 = -1;
    if casexp >= 0 {
        a_cas = cga_entry_alloca(front, vals[casexp].ty as i32, aal);
        irb_lifetime(true, a_cas);
        irb_store(casexp, a_cas, aal, false);
        args.push(a_cas);
    }
    if valop >= 0 {
        if sized {
            args.push(cga_bit_preserving_cast_chain(valop, sit));
        } else {
            a_val = cga_entry_alloca(front, vals[valop].ty as i32, aal);
            irb_lifetime(true, a_val);
            irb_store(valop, a_val, aal, false);
            args.push(a_val);
        }
    }
    if casexp < 0 && has_result && !sized {
        a_res = cga_entry_alloca(front, vals[i].ty as i32, aal);
        irb_lifetime(true, a_res);
        args.push(a_res);
    }
    args.push(ordv);
    if casexp >= 0 { args.push(c_int(T_I32, cga_to_cabi(ord2))); }
    var rt = T_VOID;
    var al_attrs: i32 = 0;
    if casexp >= 0 {
        rt = T_I1;
        // Attr.addRetAttribute(Ctx, Attribute::ZExt)
        let ze: i32[1] = [attr_enum(AK_ZExt)];
        let sets: i32[2] = [0, aset_get(ze[..])];
        al_attrs = alist_get(sets[..]);
    } else if has_result && sized {
        rt = sit;
    }
    let fat = ints.len as i32;
    ints.push(rt);
    for a in args { ints.push(vals[a].ty as i32); }
    let fty = ty_func_run(fat, (args.len + 1) as i64, false);
    var nm: u8[>..] = [];
    nm.append(cga_libcall_base(kind));
    if sized { nm.push('_'); format(nm, size); }
    let f = module_get_or_insert_function(nm, fty, al_attrs);
    var cops: i32[>..<] = [];
    for a in args { cops.push(a); }
    cops.push(f);
    let call = create_inst(OP_CALL, rt, cops);
    insts[inst_of(call)].ty2 = fty;
    insts[inst_of(call)].attrs = al_attrs;
    irb_insert(call, "", false);
    if valop >= 0 && !sized { irb_lifetime(false, a_val); }
    if casexp >= 0 {
        let t = vals[i].ty as i32;
        let eo = irb_load(vals[casexp].ty as i32, a_cas, aal, false, "", false);
        irb_lifetime(false, a_cas);
        var v = irb_insertvalue(c_poison(t), eo, [0], "");
        v = irb_insertvalue(v, call, [1], "");
        rauw(i, v);
    } else if has_result {
        let t = vals[i].ty as i32;
        var v = call;
        if sized {
            if ty_is_vector(t) && ty_kind(ty_scalar(t)) == TK_PTR && !ty_is_vector(vals[call].ty) {
                let bc = irb_cast(OP_BITCAST, call, cga_intptr_type(t), "", false);
                v = irb_cast(OP_INTTOPTR, bc, t, "", false);
            } else {
                v = cga_bit_or_pointer_cast(call, t);
            }
        } else {
            v = irb_load(t, a_res, aal, false, "", false);
            irb_lifetime(false, a_res);
        }
        rauw(i, v);
    }
    inst_erase_from_parent(i);
    cga_changed = true;
    return true;
}
fn ptr_as_cga(t: i32) -> i64 { if ty_kind(t) == TK_PTR { types[t].n as i64 } else { 0 } }
// toCABI(AtomicOrdering)
fn cga_to_cabi(o: u8) -> i64 {
    if o == 4 { return 2; }
    if o == 5 { return 3; }
    if o == 6 { return 4; }
    if o == 7 { return 5; }
    return 0;
}
// DataLayout::getIntPtrType(Ty) for a pointer or vector of pointers
fn cga_intptr_type(t: i32) -> i32 {
    let it = ty_int(dl_ptr(ptr_as_cga(ty_scalar(t))).bits);
    if ty_is_vector(t) { return ty_vector(it, ty_count(t), ty_kind(t) == TK_SVEC); }
    return it;
}
fn cga_is_ptr_or_ptr_vec(t: i32) -> bool { ty_kind(ty_scalar(t)) == TK_PTR }
fn cga_is_int_or_int_vec(t: i32) -> bool { ty_is_int(ty_scalar(t)) }
// IRBuilderBase::CreateBitOrPointerCast
fn cga_bit_or_pointer_cast(v: i32, t: i32) -> i32 {
    let vt = vals[v].ty as i32;
    if vt == t { return v; }
    if cga_is_ptr_or_ptr_vec(vt) && cga_is_int_or_int_vec(t) { return irb_cast(OP_PTRTOINT, v, t, "", false); }
    if cga_is_int_or_int_vec(vt) && cga_is_ptr_or_ptr_vec(t) { return irb_cast(OP_INTTOPTR, v, t, "", false); }
    return irb_cast(OP_BITCAST, v, t, "", false);
}
// IRBuilderBase::CreateBitPreservingCastChain(DL, V, NewTy) for fixed-size types
fn cga_bit_preserving_cast_chain(v: i32, nt: i32) -> i32 {
    let ot = vals[v].ty as i32;
    if ot == nt { return v; }
    if cga_is_int_or_int_vec(ot) && cga_is_ptr_or_ptr_vec(nt) {
        let it = cga_intptr_type(nt);
        let b = if vals[v].ty as i32 == it { v } else { irb_cast(OP_BITCAST, v, it, "", false) };
        return irb_cast(OP_INTTOPTR, b, nt, "", false);
    }
    if cga_is_ptr_or_ptr_vec(ot) && cga_is_int_or_int_vec(nt) {
        let pi = irb_cast(OP_PTRTOINT, v, cga_intptr_type(ot), "", false);
        return if vals[pi].ty as i32 == nt { pi } else { irb_cast(OP_BITCAST, pi, nt, "", false) };
    }
    if cga_is_ptr_or_ptr_vec(ot) && cga_is_ptr_or_ptr_vec(nt) && ptr_as_cga(ty_scalar(ot)) != ptr_as_cga(ty_scalar(nt)) {
        let pi = irb_cast(OP_PTRTOINT, v, cga_intptr_type(ot), "", false);
        let it = cga_intptr_type(nt);
        let b = if vals[pi].ty as i32 == it { pi } else { irb_cast(OP_BITCAST, pi, it, "", false) };
        return irb_cast(OP_INTTOPTR, b, nt, "", false);
    }
    return irb_cast(OP_BITCAST, v, nt, "", false);
}
