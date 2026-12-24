// LoopStrengthReduce, part 1: port of llvm/lib/Transforms/Scalar/LoopStrengthReduce.cpp (MemAccessTy, Immediate,
// RegUseTracker, Formula (initialMatch / DoInitialMatch, isCanonical, canonicalize, unscale, hasZeroEnd,
// countsDownToZero, getNumRegs, getType, referencesReg, hasRegsUsedByUsesOtherThan), isAddRecSExtable &
// co., getExactSDiv, ExtractImmediate(Operand), ExtractSymbol, isAddressUse, getAccessType, isExistingPhi,
// isHighCostExpansion, Cost (RateRegister, RatePrimaryRegister, RateFormula, Lose, isLess), LSRFixup, LSRUse
// (HasFormulaWithSameRegs, getNotSelectedProbability, InsertFormula, DeleteFormula, RecomputeRegs), getSetupCost,
// the isAMCompletelyFolded / isLegalUse / isAlwaysFoldable family and getScalingFactorCost) with the X86 TTI hooks
// (X86TargetTransformInfo.cpp: isLSRCostLess, canMacroFuseCmp, getNumberOfRegisters, getRegisterClassForType,
// getScalingFactorCost; X86ISelLowering.cpp: isLegalICmpImmediate, isLegalAddImmediate).
// Representation: SCEVs are scev.goose ids; a Formula's BaseRegs are a run in lsr_rp (copied before any change);
// an LSRUse's fixups and formulae are growable runs (LsrRun) in lsr_fxi / lsr_fp; its Regs set and Uniquifier are
// keyed by the use's stable id (uid), which survives DeleteUse's swap with the last use.
// x86-64 has no scalable vectors, so every Immediate is fixed: a vscale SCEV fails loudly.
import std;
import ir;
import irutil;
import instinfo;
import calls;
import flags;
import apint;
import pm;
import datalayout;
import loopinfo;
import domtree;
import scev;
import scev_create;
import scev_eval;
import tti;
import tti_x86;
import gen_x86target;
import gen_iids;
import intrinsics;
import vt;

fn lsr_np(what: const u8[:]) { fatal(str("loop-reduce: ", what, " is not ported yet")); }

// ---------------------------------------------------------------------------------------------
// Growable runs in shared pools

struct LsrRun { at: i32, n: i32, cap: i32 }
fn lrun0() -> LsrRun { LsrRun { at: 0, n: 0, cap: 0 } }

var lsr_rp: i32[>..<];        // BaseRegs runs (and other SCEV lists)

// ---------------------------------------------------------------------------------------------
// Formula

struct LF { gv: i32, boff: i64, has_base: bool, scale: i64, at: i32, n: i32, sreg: i32, unf: i64 }
fn lf_new() -> LF { LF { gv: -1, boff: 0, has_base: false, scale: 0, at: 0, n: 0, sreg: -1, unf: 0 } }
fn lf_reg(f: LF, k: i64) -> i32 { lsr_rp[f.at + k] }
// a private copy of the BaseRegs run (Formula's SmallVector is a value)
fn lf_own(f: LF&) {
    let at = lsr_rp.len as i32;
    for k in f.n { lsr_rp.push(lsr_rp[f.at + k]); }
    f.at = at;
}
fn lf_push_reg(f: LF&, s: i32) {
    lf_own(f);
    lsr_rp.push(s);
    f.n += 1;
}
fn lf_pop_reg(f: LF&) -> i32 {
    lf_own(f);
    let s = lsr_rp[f.at + f.n - 1];
    lsr_rp.pop();
    f.n -= 1;
    return s;
}
fn lf_set_reg(f: LF&, k: i64, s: i32) {
    lf_own(f);
    lsr_rp[f.at + k] = s;
}

// containsAddRecDependentOnLoop
recursive fn lsr_contains_addrec_of(s: i32, l: i32) -> bool {
    if sc_is_addrec(s) && sc_loop(s) == l { return true; }
    for k in sc_nops(s) { if lsr_contains_addrec_of(sc_op(s, k), l) { return true; } }
    return false;
}

// Formula::isCanonical
fn lf_is_canonical(f: LF, l: i32) -> bool {
    if f.sreg < 0 { return f.n <= 1; }
    if f.scale != 1 { return true; }
    if f.scale == 1 && f.n == 0 { return false; }
    if lsr_contains_addrec_of(f.sreg, l) { return true; }
    for k in f.n { if lsr_contains_addrec_of(lf_reg(f, k), l) { return false; } }
    return true;
}
// Formula::canonicalize
fn lf_canonicalize(f: LF&, l: i32) {
    if lf_is_canonical(f, l) { return; }
    if f.n == 0 {
        lf_push_reg(f, f.sreg);
        f.scale = 0;
        f.sreg = -1;
        return;
    }
    if f.sreg < 0 {
        f.sreg = lf_pop_reg(f);
        f.scale = 1;
    }
    if !lsr_contains_addrec_of(f.sreg, l) {
        for k in f.n {
            let r = lf_reg(f, k);
            if lsr_contains_addrec_of(r, l) {
                lf_set_reg(f, k, f.sreg);
                f.sreg = r;
                break;
            }
        }
    }
}
// Formula::unscale
fn lf_unscale(f: LF&) -> bool {
    if f.scale != 1 { return false; }
    f.scale = 0;
    lf_push_reg(f, f.sreg);
    f.sreg = -1;
    return true;
}
fn lf_has_zero_end(f: LF) -> bool {
    if f.unf != 0 || f.boff != 0 { return false; }
    if f.n != 1 || f.sreg >= 0 { return false; }
    return true;
}
fn lf_counts_down_to_zero(f: LF) -> bool {
    if !lf_has_zero_end(f) { return false; }
    let r = lf_reg(f, 0);
    if !sc_is_addrec(r) || !sc_is_affine(r) || !sc_is_const(sc_op(r, 1)) { return false; }
    return ap_is_neg(sc_ap(sc_op(r, 1)));
}
fn lf_num_regs(f: LF) -> i64 { (if f.sreg >= 0 { 1 } else { 0 }) + f.n as i64 }
fn lf_type(f: LF) -> i32 {
    if f.n > 0 { return sc_ty(lf_reg(f, 0)); }
    if f.sreg >= 0 { return sc_ty(f.sreg); }
    if f.gv >= 0 { return vals[f.gv].ty as i32; }
    return -1;
}
// deleteBaseReg(BaseRegs[k]): swap with the last, pop
fn lf_delete_base_reg(f: LF&, k: i64) {
    lf_own(f);
    if k != f.n - 1 { lsr_rp[f.at + k] = lsr_rp[f.at + f.n - 1]; }
    lsr_rp.pop();
    f.n -= 1;
}
fn lf_references_reg(f: LF, s: i32) -> bool {
    if s == f.sreg { return true; }
    for k in f.n { if lf_reg(f, k) == s { return true; } }
    return false;
}

// DoInitialMatch(S, L, Good, Bad, SE): Good / Bad are pushed on lsr_good / lsr_bad
var lsr_good: i32[>..<];
var lsr_bad: i32[>..<];
recursive fn lsr_do_initial_match(s: i32, l: i32, good: bool) {
    // `good` selects nothing: both lists are global; the negation case uses marks
    if sc_properly_dominates(s, loop_header(l)) { lsr_good.push(s); return; }
    if sc_kind(s) == SC_ADD {
        for k in sc_nops(s) { lsr_do_initial_match(sc_op(s, k), l, good); }
        return;
    }
    if sc_is_addrec(s) && sc_is_affine(s) && !sc_is_zero(sc_op(s, 0)) {
        lsr_do_initial_match(sc_op(s, 0), l, good);
        let b = ss.len;
        ss.push(sc_get_zero(sc_ty(s)));
        ss.push(sc_op(s, 1));
        let ar = sc_addrec_n(b, sc_loop(s), SF_ANY);
        lsr_do_initial_match(ar, l, good);
        return;
    }
    if sc_kind(s) == SC_MUL && sc_is_all_ones(sc_op(s, 0)) {
        let b = ss.len;
        for k in 1..sc_nops(s) { ss.push(sc_op(s, k)); }
        let nm = sc_mul_n(b, SF_ANY, 0);
        let g0 = lsr_good.len;
        let b0 = lsr_bad.len;
        lsr_do_initial_match(nm, l, good);
        let neg1 = sc_get_minus_one(sc_effective_ty(sc_ty(nm)));
        for k in g0..lsr_good.len { lsr_good[k] = sc_mul(neg1, lsr_good[k]); }
        for k in b0..lsr_bad.len { lsr_bad[k] = sc_mul(neg1, lsr_bad[k]); }
        return;
    }
    lsr_bad.push(s);
}

// Formula::initialMatch(S, L, SE)
fn lf_initial_match(f: LF&, s: i32, l: i32) {
    lsr_good.clear();
    lsr_bad.clear();
    lsr_do_initial_match(s, l, true);
    if lsr_good.len > 0 {
        let b = ss.len;
        for g in lsr_good { ss.push(g); }
        let sum = sc_add_n(b, SF_ANY, 0);
        if !sc_is_zero(sum) { lf_push_reg(f, sum); }
        f.has_base = true;
    }
    if lsr_bad.len > 0 {
        let b = ss.len;
        for g in lsr_bad { ss.push(g); }
        let sum = sc_add_n(b, SF_ANY, 0);
        if !sc_is_zero(sum) { lf_push_reg(f, sum); }
        f.has_base = true;
    }
    lf_canonicalize(f, l);
}

// ---------------------------------------------------------------------------------------------
// SCEV helpers

fn lsr_int_ty(bits: i64) -> i32 { ty_int(bits) }
// ScalarEvolution::getConstant(Ty, uint64_t V, isSigned)
fn lsr_cst(t: i32, v: i64, signed: bool) -> i32 { sc_get_constant_ty(t, v as! u64, signed) }
fn lsr_is_addrec_sextable(ar: i32) -> bool {
    let w = lsr_int_ty(sc_type_bits(sc_ty(ar)) + 1);
    return sc_is_addrec(sc_get_sign_extend(ar, w, 0));
}
fn lsr_is_add_sextable(a: i32) -> bool {
    let w = lsr_int_ty(sc_type_bits(sc_ty(a)) + 1);
    return sc_kind(sc_get_sign_extend(a, w, 0)) == SC_ADD;
}
fn lsr_is_mul_sextable(m: i32) -> bool {
    let w = lsr_int_ty(sc_type_bits(sc_ty(m)) * (sc_nops(m) as i64));
    return sc_kind(sc_get_sign_extend(m, w, 0)) == SC_MUL;
}

// getExactSDiv(LHS, RHS, SE, IgnoreSignificantBits): -1 = nullptr
recursive fn lsr_exact_sdiv(lhs: i32, rhs: i32, ignore: bool) -> i32 {
    if lhs == rhs { return sc_get_one(sc_ty(lhs)); }
    let rc = sc_is_const(rhs);
    if rc {
        let ra = sc_ap(rhs);
        if ap_is_all_ones(ra) {
            if sc_is_ptr(lhs) { return -1; }
            return sc_mul(lhs, rhs);
        }
        if ap_is_one(ra) { return lhs; }
    }
    if sc_is_const(lhs) {
        if !rc { return -1; }
        let la = sc_ap(lhs);
        let ra = sc_ap(rhs);
        if !ap_is_zero(ap_srem(la, ra)) { return -1; }
        return sc_get_constant(ap_sdiv(la, ra));
    }
    if sc_is_addrec(lhs) {
        if (ignore || lsr_is_addrec_sextable(lhs)) && sc_is_affine(lhs) {
            let step = lsr_exact_sdiv(sc_op(lhs, 1), rhs, ignore);
            if step < 0 { return -1; }
            let start = lsr_exact_sdiv(sc_op(lhs, 0), rhs, ignore);
            if start < 0 { return -1; }
            let b = ss.len;
            ss.push(start); ss.push(step);
            return sc_addrec_n(b, sc_loop(lhs), SF_ANY);
        }
        return -1;
    }
    if sc_kind(lhs) == SC_ADD {
        if ignore || lsr_is_add_sextable(lhs) {
            let m = lsr_rp.len;
            for k in sc_nops(lhs) {
                let o = lsr_exact_sdiv(sc_op(lhs, k), rhs, ignore);
                if o < 0 { lsr_rp.resize(m); return -1; }
                lsr_rp.push(o);
            }
            let b = ss.len;
            for k in m..lsr_rp.len { ss.push(lsr_rp[k]); }
            lsr_rp.resize(m);
            return sc_add_n(b, SF_ANY, 0);
        }
        return -1;
    }
    if sc_kind(lhs) == SC_MUL {
        if ignore || lsr_is_mul_sextable(lhs) {
            if sc_kind(rhs) == SC_MUL && (ignore || lsr_is_mul_sextable(rhs)) {
                let lc = sc_op(lhs, 0);
                let rc2 = sc_op(rhs, 0);
                if sc_is_const(lc) && sc_is_const(rc2) && sc_nops(lhs) == sc_nops(rhs) {
                    var same = true;
                    for k in 1..sc_nops(lhs) { if sc_op(lhs, k) != sc_op(rhs, k) { same = false; break; } }
                    if same { return lsr_exact_sdiv(lc, rc2, ignore); }
                }
            }
            let m = lsr_rp.len;
            var found = false;
            for k in sc_nops(lhs) {
                var o = sc_op(lhs, k);
                if !found {
                    let q = lsr_exact_sdiv(o, rhs, ignore);
                    if q >= 0 { o = q; found = true; }
                }
                lsr_rp.push(o);
            }
            if !found { lsr_rp.resize(m); return -1; }
            let b = ss.len;
            for k in m..lsr_rp.len { ss.push(lsr_rp[k]); }
            lsr_rp.resize(m);
            return sc_mul_n(b, SF_ANY, 0);
        }
        return -1;
    }
    return -1;
}

// ExtractImmediate(S, SE): (the immediate, the rewritten S)
recursive fn lsr_extract_immediate(s: i32) -> i64, i32 {
    if sc_kind(s) == SC_ADD {
        // ExtractImmediateOperand over the operands, then recursively into the front
        let n = sc_nops(s);
        let f0 = sc_op(s, 0);
        var imm: i64 = 0;
        var newf = f0;
        if sc_is_const(f0) && !sc_is_zero(f0) && ap_sig_bits(sc_ap(f0)) <= 64 {
            imm = ap_sext64(sc_ap(f0));
            newf = sc_get_zero(sc_ty(f0));
        }
        lsr_check_no_vscale(s);
        if imm == 0 {
            let i2, nf2 = lsr_extract_immediate(f0);
            imm = i2;
            newf = nf2;
        }
        if imm != 0 {
            let b = ss.len;
            ss.push(newf);
            for k in 1..n { ss.push(sc_op(s, k)); }
            return imm, sc_add_n(b, SF_ANY, 0);
        }
        return 0, s;
    }
    if sc_is_addrec(s) {
        let i2, nf2 = lsr_extract_immediate(sc_op(s, 0));
        if i2 != 0 {
            let b = ss.len;
            ss.push(nf2);
            for k in 1..sc_nops(s) { ss.push(sc_op(s, k)); }
            return i2, sc_addrec_n(b, sc_loop(s), SF_ANY);
        }
        return 0, s;
    }
    if sc_is_const(s) && !sc_is_zero(s) && ap_sig_bits(sc_ap(s)) <= 64 {
        return ap_sext64(sc_ap(s)), sc_get_zero(sc_ty(s));
    }
    lsr_check_no_vscale(s);
    return 0, s;
}
// vscale-relative immediates (EnableVScaleImmediates) are not ported
fn lsr_check_no_vscale(s: i32) {
    if sc_kind(s) == SC_VSCALE { lsr_np("vscale immediates"); }
    if sc_kind(s) == SC_ADD || sc_kind(s) == SC_MUL {
        for k in sc_nops(s) { if sc_kind(sc_op(s, k)) == SC_VSCALE { lsr_np("vscale immediates"); } }
    }
}

// ExtractSymbol(S, SE): (the global or -1, the rewritten S)
recursive fn lsr_extract_symbol(s: i32) -> i32, i32 {
    if sc_is_unknown(s) {
        let v = sc_value(s);
        if is_global(v) { return v, sc_get_zero(vals[v].ty as i32); }
        return -1, s;
    }
    if sc_kind(s) == SC_ADD {
        let n = sc_nops(s);
        let gv, nl = lsr_extract_symbol(sc_op(s, n - 1));
        if gv >= 0 {
            let b = ss.len;
            for k in n - 1 { ss.push(sc_op(s, k)); }
            ss.push(nl);
            return gv, sc_add_n(b, SF_ANY, 0);
        }
        return -1, s;
    }
    if sc_is_addrec(s) {
        let gv, nf = lsr_extract_symbol(sc_op(s, 0));
        if gv >= 0 {
            let b = ss.len;
            ss.push(nf);
            for k in 1..sc_nops(s) { ss.push(sc_op(s, k)); }
            return gv, sc_addrec_n(b, sc_loop(s), SF_ANY);
        }
        return -1, s;
    }
    return -1, s;
}

// isAddressUse(TTI, Inst, OperandVal)
fn lsr_is_address_use(i: i32, v: i32) -> bool {
    var isa = iop(i) == OP_LOAD;
    let o = iop(i);
    if o == OP_STORE {
        if op(i, 1) == v { isa = true; }
    } else if o == OP_CALL && inst_iid(i) != 0 {
        let id = inst_iid(i);
        if id == IID_memset || id == IID_prefetch || id == IID_masked_load {
            if cb_arg(i, 0) == v { isa = true; }
        } else if id == IID_masked_store {
            if cb_arg(i, 1) == v { isa = true; }
        } else if id == IID_memmove || id == IID_memcpy {
            if cb_arg(i, 0) == v || cb_arg(i, 1) == v { isa = true; }
        } else {
            lsr_check_tgt_mem_intrinsic(id);
        }
    } else if o == OP_ATOMICRMW || o == OP_CMPXCHG {
        if op(i, 0) == v { isa = true; }
    }
    return isa;
}
// TTI.getTgtMemIntrinsic: X86 recognizes some x86 intrinsics; none of them is ported
fn lsr_check_tgt_mem_intrinsic(id: i32) {
    let nm = intr_name(id as i64);
    if starts_with(nm, "llvm.x86.") { lsr_np(str("getTgtMemIntrinsic of ", nm)); }
}

// MemAccessTy: (MemTy (T_VOID = unknown), AddrSpace (-1 = unknown))
let LSR_UNKNOWN_AS: i64 = 4294967295;
// getAccessType(TTI, Inst, OperandVal)
fn lsr_get_access_type(i: i32, v: i32) -> i32, i64 {
    var mty: i32 = T_VOID;
    var as_: i64 = LSR_UNKNOWN_AS;
    let at = inst_access_type(i);
    if at >= 0 { mty = at; }
    let o = iop(i);
    if o == OP_STORE { as_ = ptr_as(vals[op(i, 1)].ty); }
    else if o == OP_LOAD { as_ = ptr_as(vals[op(i, 0)].ty); }
    else if o == OP_ATOMICRMW || o == OP_CMPXCHG { as_ = ptr_as(vals[op(i, 0)].ty); }
    else if o == OP_CALL && inst_iid(i) != 0 {
        let id = inst_iid(i);
        if id == IID_prefetch || id == IID_memset {
            as_ = ptr_as(vals[cb_arg(i, 0)].ty);
            mty = vals[v].ty as i32;
        } else if id == IID_memmove || id == IID_memcpy {
            as_ = ptr_as(vals[v].ty);
            mty = vals[v].ty as i32;
        } else if id == IID_masked_load {
            as_ = ptr_as(vals[cb_arg(i, 0)].ty);
        } else if id == IID_masked_store {
            as_ = ptr_as(vals[cb_arg(i, 1)].ty);
        } else {
            lsr_check_tgt_mem_intrinsic(id);
        }
    }
    return mty, as_;
}
// Instruction::getAccessType: load / store / atomics' value type, masked load/store / gather / scatter's
// vector type, else nullptr
fn inst_access_type(i: i32) -> i32 {
    let o = iop(i);
    if o == OP_LOAD { return vals[i].ty as i32; }
    if o == OP_STORE { return vals[op(i, 0)].ty as i32; }
    if o == OP_ATOMICRMW { return vals[op(i, 1)].ty as i32; }
    if o == OP_CMPXCHG { return vals[op(i, 1)].ty as i32; }
    if o == OP_CALL {
        let id = inst_iid(i);
        if id == IID_masked_load || id == IID_masked_gather || id == IID_masked_expandload { return vals[i].ty as i32; }
        if id == IID_masked_store || id == IID_masked_scatter || id == IID_masked_compressstore { return vals[cb_arg(i, 0)].ty as i32; }
        if id == IID_vp_load || id == IID_vp_store || id == IID_vp_gather || id == IID_vp_scatter { lsr_np("getAccessType of a vp intrinsic"); }
    }
    return -1;
}

// isExistingPhi(AR, SE)
fn lsr_is_existing_phi(ar: i32) -> bool {
    var p = block_first(loop_header(sc_loop(ar)));
    while p >= 0 && iop(p) == OP_PHI {
        let t = vals[p].ty as i32;
        if sc_is_scevable(t) && sc_effective_ty(t) == sc_effective_ty(sc_ty(ar)) && sc_get_scev(p) == ar { return true; }
        p = inst_next(p);
    }
    return false;
}

// isHighCostExpansion(S, Processed, SE): Processed is an HMap
recursive fn lsr_is_high_cost_expansion(s: i32, processed: HMap&) -> bool {
    let k = sc_kind(s);
    if k == SC_UNKNOWN || k == SC_CONST || k == SC_VSCALE { return false; }
    if k == SC_TRUNC || k == SC_ZEXT || k == SC_SEXT { return lsr_is_high_cost_expansion(sc_op(s, 0), processed); }
    if hm_has(processed, s as u64) { return false; }
    hm_put(processed, s as u64, 1);
    if k == SC_ADD {
        for j in sc_nops(s) { if lsr_is_high_cost_expansion(sc_op(s, j), processed) { return true; } }
        return false;
    }
    if k == SC_MUL && sc_nops(s) == 2 {
        let o0 = sc_op(s, 0);
        let o1 = sc_op(s, 1);
        if sc_is_const(o0) { return lsr_is_high_cost_expansion(o1, processed); }
        if sc_is_unknown(o1) {
            let uv = sc_value(o1);
            var u = vals[uv].first_use;
            while u >= 0 {
                let ui = uses[u].user;
                if is_inst(ui) && iop(ui) == OP_MUL && sc_is_scevable(vals[ui].ty as i32) { return sc_get_scev(ui) == s; }
                u = uses[u].next;
            }
        }
    }
    if sc_is_addrec(s) {
        if lsr_is_existing_phi(s) { return false; }
    }
    return true;
}

// ---------------------------------------------------------------------------------------------
// LSRFixup / LSRUse

// LSRUse::KindType
let LU_BASIC: i32 = 0;
let LU_SPECIAL: i32 = 1;
let LU_ADDRESS: i32 = 2;
let LU_ICMPZERO: i32 = 3;

// LSRFixup: PostIncLoops is a SmallPtrSet<const Loop *, 2> (at most 4 here)
struct LFX { user: i32, oper: i32, pil: i32, npil: i32, off: i64 }
var lsr_pil: i32[>..<];       // PostIncLoops runs

struct LU { uid: i32, kind: i32, mty: i32, mas: i64, fx: LsrRun, minoff: i64, maxoff: i64, all_out: bool, all_uncond: bool,
            rigid: bool, fs: LsrRun, regs: LsrRun }

var lsr_uses: LU[>..<];
var lsr_next_uid: i32 = 0;
var lsr_fx: LFX[>..<];        // fixups (pool)
var lsr_fxi: i32[>..<];       // per-use fixup index runs
var lsr_fp: LF[>..<];         // per-use formula runs
var lsr_ur: i32[>..<];        // per-use Regs runs (insertion order; membership in lsr_ureg)
var lsr_ureg = hm_new();      // (uid, scev) -> 1
var lsr_uniq = hm_new();      // hash(uid, sorted regs) -> chain head in lsr_uq
struct LUq { uid: i32, at: i32, n: i32, next: i32 }
var lsr_uq: LUq[>..<];
var lsr_uqr: i32[>..<];

// growable runs: index pools
fn lrun_push_i32(r: LsrRun&, pool: i32[>..<]&, x: i32) {
    if r.n == r.cap {
        let ncap = if r.cap == 0 { 4 } else { r.cap * 2 };
        let at = pool.len as i32;
        for k in r.n { pool.push(pool[r.at + k]); }
        for k in ncap - r.n { pool.push(0); }
        r.at = at;
        r.cap = ncap;
    }
    pool[r.at + r.n] = x;
    r.n += 1;
}
fn lrun_push_lf(r: LsrRun&, f: LF) {
    if r.n == r.cap {
        let ncap = if r.cap == 0 { 4 } else { r.cap * 2 };
        let at = lsr_fp.len as i32;
        for k in r.n { lsr_fp.push(lsr_fp[r.at + k]); }
        for k in ncap - r.n { lsr_fp.push(lf_new()); }
        r.at = at;
        r.cap = ncap;
    }
    lsr_fp[r.at + r.n] = f;
    r.n += 1;
}

fn lu_nf(u: i64) -> i64 { lsr_uses[u].fs.n as i64 }
fn lu_f(u: i64, k: i64) -> LF { lsr_fp[lsr_uses[u].fs.at + k] }
fn lu_set_f(u: i64, k: i64, f: LF) { lsr_fp[lsr_uses[u].fs.at + k] = f; }
fn lu_nfx(u: i64) -> i64 { lsr_uses[u].fx.n as i64 }
fn lu_fxi(u: i64, k: i64) -> i32 { lsr_fxi[lsr_uses[u].fx.at + k] }

fn lu_new(kind: i32, mty: i32, mas: i64) -> i64 {
    let uid = lsr_next_uid;
    lsr_next_uid += 1;
    lsr_uses.push(LU { uid: uid, kind: kind, mty: mty, mas: mas, fx: lrun0(), minoff: 9223372036854775807,
                       maxoff: -9223372036854775807 - 1, all_out: true, all_uncond: true, rigid: false, fs: lrun0(),
                       regs: lrun0() });
    return lsr_uses.len - 1;
}
// LSRUse::pushFixup
fn lu_push_fixup(u: i64, fx: LFX) {
    let id = lsr_fx.len as i32;
    lsr_fx.push(fx);
    var r = lsr_uses[u].fx;
    lrun_push_i32(r, lsr_fxi, id);
    lsr_uses[u].fx = r;
    if fx.off > lsr_uses[u].maxoff { lsr_uses[u].maxoff = fx.off; }
    if fx.off < lsr_uses[u].minoff { lsr_uses[u].minoff = fx.off; }
}
// getNewFixup: a fresh fixup appended (offset 0, no PostIncLoops); returns its id
fn lu_new_fixup(u: i64) -> i32 {
    let id = lsr_fx.len as i32;
    lsr_fx.push(LFX { user: -1, oper: -1, pil: 0, npil: 0, off: 0 });
    var r = lsr_uses[u].fx;
    lrun_push_i32(r, lsr_fxi, id);
    lsr_uses[u].fx = r;
    return id;
}

// the sorted key of F's registers (BaseRegs + ScaledReg) on lsr_key
var lsr_key: i32[>..<];
fn lsr_formula_key(f: LF) {
    lsr_key.clear();
    for k in f.n { lsr_key.push(lf_reg(f, k)); }
    if f.sreg >= 0 { lsr_key.push(f.sreg); }
    sort(lsr_key) { a, b => a < b };
}
fn lsr_key_hash(uid: i32) -> u64 {
    var h: u64 = (uid as u64) * 0x9E3779B97F4A7C15 + 0x51;
    for x in lsr_key { h = (h ^ ((x as i64) as u64)) * 0x100000001B3; }
    return h;
}
fn lsr_uniq_find(uid: i32) -> bool {
    let h = lsr_key_hash(uid);
    var e = hm_get(lsr_uniq, h, -1) as i32;
    while e >= 0 {
        let q = lsr_uq[e];
        if q.uid == uid && q.n as i64 == lsr_key.len {
            var same = true;
            for k in q.n { if lsr_uqr[q.at + k] != lsr_key[k] { same = false; break; } }
            if same { return true; }
        }
        e = q.next;
    }
    return false;
}
fn lsr_uniq_insert(uid: i32) -> bool {
    if lsr_uniq_find(uid) { return false; }
    let h = lsr_key_hash(uid);
    let at = lsr_uqr.len as i32;
    for x in lsr_key { lsr_uqr.push(x); }
    let head = hm_get(lsr_uniq, h, -1) as i32;
    lsr_uq.push(LUq { uid: uid, at: at, n: lsr_key.len as i32, next: head });
    hm_put(lsr_uniq, h, (lsr_uq.len - 1) as i64);
    return true;
}

// LSRUse::HasFormulaWithSameRegs
fn lu_has_formula_with_same_regs(u: i64, f: LF) -> bool {
    lsr_formula_key(f);
    return lsr_uniq_find(lsr_uses[u].uid);
}
// LSRUse::getNotSelectedProbability (a float in LLVM)
fn lu_not_selected_probability(u: i64, reg: i32) -> f32 {
    var fnum: i64 = 0;
    for k in lu_nf(u) { if lf_references_reg(lu_f(u, k), reg) { fnum++; } }
    return ((lu_nf(u) - fnum) as f32) / (lu_nf(u) as f32);
}
fn lu_reg_insert(u: i64, s: i32) {
    let key = hk2(lsr_uses[u].uid, s);
    if hm_has(lsr_ureg, key) { return; }
    hm_put(lsr_ureg, key, 1);
    var r = lsr_uses[u].regs;
    lrun_push_i32(r, lsr_ur, s);
    lsr_uses[u].regs = r;
}
fn lu_reg_has(u: i64, s: i32) -> bool { hm_has(lsr_ureg, hk2(lsr_uses[u].uid, s)) }
// LSRUse::InsertFormula(F, L)
fn lu_insert_formula(u: i64, f: LF, l: i32) -> bool {
    if lu_nf(u) > 0 && lsr_uses[u].rigid { return false; }
    lsr_formula_key(f);
    if !lsr_uniq_insert(lsr_uses[u].uid) { return false; }
    var r = lsr_uses[u].fs;
    lrun_push_lf(r, f);
    lsr_uses[u].fs = r;
    for k in f.n { lu_reg_insert(u, lf_reg(f, k)); }
    if f.sreg >= 0 { lu_reg_insert(u, f.sreg); }
    return true;
}
// LSRUse::DeleteFormula(Formulae[k])
fn lu_delete_formula(u: i64, k: i64) {
    let n = lu_nf(u);
    if k != n - 1 { lu_set_f(u, k, lu_f(u, n - 1)); }
    lsr_uses[u].fs.n -= 1;
}
// LSRUse::RecomputeRegs(LUIdx, RegUses)
fn lu_recompute_regs(u: i64) {
    let old = lsr_uses[u].regs;
    let uid = lsr_uses[u].uid;
    var olds: i32[>..<] = [];
    for k in old.n { olds.push(lsr_ur[old.at + k]); hm_del(lsr_ureg, hk2(uid, lsr_ur[old.at + k])); }
    lsr_uses[u].regs = lrun0();
    for k in lu_nf(u) {
        let f = lu_f(u, k);
        if f.sreg >= 0 { lu_reg_insert(u, f.sreg); }
        for j in f.n { lu_reg_insert(u, lf_reg(f, j)); }
    }
    for s in olds { if !lu_reg_has(u, s) { ru_drop_register(s, u); } }
}

// ---------------------------------------------------------------------------------------------
// RegUseTracker: RegUsesMap (SCEV -> UsedByIndices bit vector) and RegSequence (insertion order)

struct RUE { words: LsrRun, size: i32 }   // bit vector of `size` bits in lsr_ruw
var lsr_ru_seq: i32[>..<];
var lsr_ru_map = hm_new();              // scev -> index in lsr_ru
var lsr_ru: RUE[>..<];
var lsr_ruw: i32[>..<];                 // 32-bit words

fn ru_bit(e: RUE, k: i64) -> bool {
    if k >= e.size as i64 { return false; }
    return (((lsr_ruw[e.words.at + k / 32] as! u32) >> ((k % 32) as u32)) & 1) != 0;
}
fn ru_resize(ix: i64, n: i64) {
    var e = lsr_ru[ix];
    let need = (n + 31) / 32;
    while (e.words.n as i64) < need { lrun_push_i32(e.words, lsr_ruw, 0); }
    // clear bits past the new size when shrinking
    if n < e.size as i64 {
        for k in n..(e.size as i64) {
            let w = e.words.at + k / 32;
            lsr_ruw[w] = lsr_ruw[w] & ((((1 as u32) << ((k % 32) as u32)) as! i32) ^ -1);
        }
    }
    e.size = n as i32;
    lsr_ru[ix] = e;
}
fn ru_set(ix: i64, k: i64, v: bool) {
    let e = lsr_ru[ix];
    let w = e.words.at + k / 32;
    let m = ((1 as u32) << ((k % 32) as u32)) as! i32;
    if v { lsr_ruw[w] = lsr_ruw[w] | m; } else { lsr_ruw[w] = lsr_ruw[w] & (m ^ -1); }
}
// countRegister
fn ru_count_register(reg: i32, u: i64) {
    var ix: i64 = -1;
    if hm_has(lsr_ru_map, reg as u64) { ix = hm_get(lsr_ru_map, reg as u64, -1); }
    else {
        ix = lsr_ru.len;
        lsr_ru.push(RUE { words: lrun0(), size: 0 });
        hm_put(lsr_ru_map, reg as u64, ix);
        lsr_ru_seq.push(reg);
    }
    let sz = lsr_ru[ix].size as i64;
    ru_resize(ix, if sz > u + 1 { sz } else { u + 1 });
    ru_set(ix, u, true);
}
// dropRegister
fn ru_drop_register(reg: i32, u: i64) {
    let ix = hm_get(lsr_ru_map, reg as u64, -1);
    ru_set(ix, u, false);
}
// swapAndDropUse(LUIdx, LastLUIdx)
fn ru_swap_and_drop_use(u: i64, last: i64) {
    for ix in lsr_ru.len {
        let e = lsr_ru[ix];
        let sz = e.size as i64;
        if u < sz { ru_set(ix, u, if last < sz { ru_bit(e, last) } else { false }); }
        ru_resize(ix, if sz < last { sz } else { last });
    }
}
// isRegUsedByUsesOtherThan
fn ru_is_reg_used_by_uses_other_than(reg: i32, u: i64) -> bool {
    if !hm_has(lsr_ru_map, reg as u64) { return false; }
    let e = lsr_ru[hm_get(lsr_ru_map, reg as u64, -1)];
    var first: i64 = -1;
    for k in e.size as i64 { if ru_bit(e, k) { first = k; break; } }
    if first == -1 { return false; }
    if first != u { return true; }
    for k in first + 1..(e.size as i64) { if ru_bit(e, k) { return true; } }
    return false;
}
// getUsedByIndices(Reg)[k]
fn ru_used_by(reg: i32, k: i64) -> bool { ru_bit(lsr_ru[hm_get(lsr_ru_map, reg as u64, -1)], k) }
fn ru_used_by_count(reg: i32) -> i64 {
    let e = lsr_ru[hm_get(lsr_ru_map, reg as u64, -1)];
    var n: i64 = 0;
    for k in e.size as i64 { if ru_bit(e, k) { n++; } }
    return n;
}
fn ru_used_by_size(reg: i32) -> i64 { lsr_ru[hm_get(lsr_ru_map, reg as u64, -1)].size as i64 }
fn ru_clear() {
    hm_clear(lsr_ru_map);
    lsr_ru.clear();
    lsr_ruw.clear();
    lsr_ru_seq.clear();
}

// Formula::hasRegsUsedByUsesOtherThan
fn lf_has_regs_used_by_uses_other_than(f: LF, u: i64) -> bool {
    if f.sreg >= 0 && ru_is_reg_used_by_uses_other_than(f.sreg, u) { return true; }
    for k in f.n { if ru_is_reg_used_by_uses_other_than(lf_reg(f, k), u) { return true; } }
    return false;
}

// ---------------------------------------------------------------------------------------------
// Target hooks (X86)

// TTI.isLegalAddressingMode(Ty, BaseGV, BaseOffset, HasBaseReg, Scale, AddrSpace)
fn lsr_tti_legal_am(mty: i32, gv: i32, off: i64, has_base: bool, scale: i64, as_: i64) -> bool {
    return tti_legal_addressing_mode(mty, gv, off, has_base, scale, as_);
}
fn lsr_tti_legal_icmp_imm(v: i64) -> bool {
    if tti_kind != TTI_X86 { return v == 0; }
    return v >= -2147483648 && v <= 2147483647;
}
fn lsr_tti_legal_add_imm(v: i64) -> bool {
    if tti_kind != TTI_X86 { return v == 0; }
    return v >= -2147483648 && v <= 2147483647;
}
// X86TTIImpl::getNumberOfRegisters(getRegisterClassForType(false, Ty))
fn lsr_tti_num_regs(t: i32) -> i64 {
    if tti_kind != TTI_X86 { return 8; }
    let fp = t >= 0 && ty_is_fp(t);
    if !x86_is64() { return 8; }
    if !fp && xst_hasEGPR() { return 32; }
    if fp && x86_avx512() { return 32; }
    return 16;
}
fn lsr_tti_can_macro_fuse_cmp() -> bool {
    if tti_kind != TTI_X86 { return false; }
    return xst_hasMacroFusion() || xst_hasBranchFusion();
}

// ---------------------------------------------------------------------------------------------
// isAMCompletelyFolded / isLegalUse / getScalingFactorCost / isAlwaysFoldable

fn lsr_am_folded(kind: i32, mty: i32, mas: i64, gv: i32, off0: i64, has_base: bool, scale: i64) -> bool {
    var off = off0;
    if kind == LU_ADDRESS { return lsr_tti_legal_am(mty, gv, off, has_base, scale, mas); }
    if kind == LU_ICMPZERO {
        if gv >= 0 { return false; }
        if scale != 0 && has_base && off != 0 { return false; }
        if scale != 0 && scale != -1 { return false; }
        if off != 0 {
            if scale == 0 { off = (0 - (off as! u64)) as! i64; }
            return lsr_tti_legal_icmp_imm(off);
        }
        return true;
    }
    if kind == LU_BASIC { return gv < 0 && scale == 0 && off == 0; }
    return gv < 0 && (scale == 0 || scale == -1) && off == 0;
}
fn lsr_add_ovf(a: i64, b: i64) -> i64, bool {
    let r = ((a as! u64) + (b as! u64)) as! i64;
    return r, (r > a) != (b > 0);
}
// isAMCompletelyFolded(TTI, MinOffset, MaxOffset, Kind, AccessTy, BaseGV, BaseOffset, HasBaseReg, Scale)
fn lsr_am_folded_range(minoff: i64, maxoff: i64, kind: i32, mty: i32, mas: i64, gv: i32, base: i64, has_base: bool, scale: i64) -> bool {
    let mn, o1 = lsr_add_ovf(base, minoff);
    if o1 { return false; }
    let mx, o2 = lsr_add_ovf(base, maxoff);
    if o2 { return false; }
    return lsr_am_folded(kind, mty, mas, gv, mn, has_base, scale) && lsr_am_folded(kind, mty, mas, gv, mx, has_base, scale);
}
fn lsr_am_folded_f(minoff: i64, maxoff: i64, kind: i32, mty: i32, mas: i64, f: LF) -> bool {
    return lsr_am_folded_range(minoff, maxoff, kind, mty, mas, f.gv, f.boff, f.has_base, f.scale);
}
// isLegalUse
fn lsr_is_legal_use(minoff: i64, maxoff: i64, kind: i32, mty: i32, mas: i64, gv: i32, base: i64, has_base: bool, scale: i64) -> bool {
    return lsr_am_folded_range(minoff, maxoff, kind, mty, mas, gv, base, has_base, scale) ||
        (scale == 1 && lsr_am_folded_range(minoff, maxoff, kind, mty, mas, gv, base, true, 0));
}
fn lsr_is_legal_use_f(u: i64, f: LF) -> bool {
    let x = lsr_uses[u];
    return lsr_is_legal_use(x.minoff, x.maxoff, x.kind, x.mty, x.mas, f.gv, f.boff, f.has_base, f.scale);
}
// isLegalAddImmediate(TTI, Offset)
fn lsr_is_legal_add_immediate(off: i64) -> bool { lsr_tti_legal_add_imm(off) }
// isAMCompletelyFolded(TTI, LU, F) (LSRWithInstrQueries is false on X86)
fn lsr_am_folded_lu(u: i64, f: LF) -> bool {
    let x = lsr_uses[u];
    return lsr_am_folded_range(x.minoff, x.maxoff, x.kind, x.mty, x.mas, f.gv, f.boff, f.has_base, f.scale);
}
// X86TTIImpl::getScalingFactorCost: Scale != 0 when legal (else invalid)
fn lsr_tti_scaling_factor_cost(mty: i32, gv: i32, off: i64, has_base: bool, scale: i64, as_: i64) -> i64 {
    if tti_kind != TTI_X86 {
        if lsr_tti_legal_am(mty, gv, off, has_base, scale, as_) { return 0; }
        lsr_np("getScalingFactorCost without a target");
    }
    if lsr_tti_legal_am(mty, gv, off, has_base, scale, as_) { return if scale != 0 { 1 } else { 0 }; }
    lsr_np("an invalid scaling factor cost");
    return 0;
}
// getScalingFactorCost(TTI, LU, F, L)
fn lsr_scaling_factor_cost(u: i64, f: LF) -> i64 {
    if f.scale == 0 { return 0; }
    let x = lsr_uses[u];
    if !lsr_am_folded_f(x.minoff, x.maxoff, x.kind, x.mty, x.mas, f) { return if f.scale != 1 { 1 } else { 0 }; }
    if x.kind == LU_ADDRESS {
        let fmin = f.boff + x.minoff;
        let fmax = f.boff + x.maxoff;
        let a = lsr_tti_scaling_factor_cost(x.mty, f.gv, fmin, f.has_base, f.scale, x.mas);
        let b = lsr_tti_scaling_factor_cost(x.mty, f.gv, fmax, f.has_base, f.scale, x.mas);
        return if a > b { a } else { b };
    }
    return 0;
}
// isAlwaysFoldable(TTI, Kind, AccessTy, BaseGV, BaseOffset, HasBaseReg)
fn lsr_is_always_foldable(kind: i32, mty: i32, mas: i64, gv: i32, off: i64, has_base0: bool) -> bool {
    if off == 0 && gv < 0 { return true; }
    var scale: i64 = if kind == LU_ICMPZERO { -1 } else { 1 };
    var has_base = has_base0;
    if !has_base && scale == 1 { scale = 0; has_base = true; }
    return lsr_am_folded(kind, mty, mas, gv, off, has_base, scale);
}
// isAlwaysFoldable(TTI, SE, MinOffset, MaxOffset, Kind, AccessTy, S, HasBaseReg)
fn lsr_is_always_foldable_s(minoff: i64, maxoff: i64, kind: i32, mty: i32, mas: i64, s: i32, has_base: bool) -> bool {
    if sc_is_zero(s) { return true; }
    let off, s1 = lsr_extract_immediate(s);
    let gv, s2 = lsr_extract_symbol(s1);
    if !sc_is_zero(s2) { return false; }
    if off == 0 && gv < 0 { return true; }
    let scale: i64 = if kind == LU_ICMPZERO { -1 } else { 1 };
    return lsr_am_folded_range(minoff, maxoff, kind, mty, mas, gv, off, has_base, scale);
}

// ---------------------------------------------------------------------------------------------
// Cost

struct LsrCost { insns: u32, nregs: u32, addrec: u32, ivmuls: u32, baseadds: u32, imm: u32, setup: u32, scale: u32 }
fn lc_new() -> LsrCost { LsrCost { insns: 0, nregs: 0, addrec: 0, ivmuls: 0, baseadds: 0, imm: 0, setup: 0, scale: 0 } }
fn lc_lose(c: LsrCost&) {
    c.insns = 0xFFFFFFFF; c.nregs = 0xFFFFFFFF; c.addrec = 0xFFFFFFFF; c.ivmuls = 0xFFFFFFFF;
    c.baseadds = 0xFFFFFFFF; c.imm = 0xFFFFFFFF; c.setup = 0xFFFFFFFF; c.scale = 0xFFFFFFFF;
}
fn lc_is_loser(c: LsrCost) -> bool { c.nregs == 0xFFFFFFFF }
// Cost::isLess: -lsr-insns-cost given explicitly compares Insns first; else TTI.isLSRCostLess (X86: Insns first,
// then NumRegs, AddRecCost, NumIVMuls, NumBaseAdds, ScaleCost, ImmCost, SetupCost)
fn lc_is_less(a: LsrCost, b: LsrCost) -> bool {
    if flag_given("lsr-insns-cost") && flag_bool("lsr-insns-cost", true) && a.insns != b.insns { return a.insns < b.insns; }
    // TargetTransformInfoImplBase::isLSRCostLess (no target): the same tuple without Insns
    if tti_kind == TTI_X86 && a.insns != b.insns { return a.insns < b.insns; }
    if a.nregs != b.nregs { return a.nregs < b.nregs; }
    if a.addrec != b.addrec { return a.addrec < b.addrec; }
    if a.ivmuls != b.ivmuls { return a.ivmuls < b.ivmuls; }
    if a.baseadds != b.baseadds { return a.baseadds < b.baseadds; }
    if a.scale != b.scale { return a.scale < b.scale; }
    if a.imm != b.imm { return a.imm < b.imm; }
    return a.setup < b.setup;
}

// getSetupCost(Reg, Depth, TTI)
recursive fn lsr_setup_cost(reg: i32, depth: i64) -> i64 {
    if sc_is_unknown(reg) { return 1; }
    if sc_is_const(reg) {
        if x86_int_imm_cost(sc_ap(reg), sc_ty(reg), TCK_RECIP_THROUGHPUT) == TCC_FREE { return 0; }
        return 1;
    }
    if depth == 0 { return 0; }
    if sc_is_addrec(reg) { return lsr_setup_cost(sc_op(reg, 0), depth - 1); }
    let k = sc_kind(reg);
    // SCEVIntegralCastExpr: trunc / zext / sext (ptrtoint and ptrtoaddr are SCEVCastExprs only: they cost 0)
    if k == SC_TRUNC || k == SC_ZEXT || k == SC_SEXT {
        return lsr_setup_cost(sc_op(reg, 0), depth - 1);
    }
    if sc_is_nary_kind(k) {
        var t: i64 = 0;
        for j in sc_nops(reg) { t += lsr_setup_cost(sc_op(reg, j), depth - 1); }
        return t;
    }
    if k == SC_UDIV { return lsr_setup_cost(sc_op(reg, 0), depth - 1) + lsr_setup_cost(sc_op(reg, 1), depth - 1); }
    return 0;
}

// The Cost's loop and the (X86: AMK_None) preferred addressing mode
var lsr_l: i32 = -1;

// The register sets RateFormula works on: Regs is lsr_regs_hm (mode 0) or the run lsr_sv[lsr_regs_mark..] (mode 1,
// SolveRecurse's per-level copies); VisitedRegs is lsr_visited; LoserRegs is lsr_losers.
var lsr_regs_mode: i64 = 0;
var lsr_regs_hm = hm_new();
var lsr_sv: i32[>..<];
var lsr_regs_mark: i64 = 0;
var lsr_visited = hm_new();
var lsr_losers = hm_new();
fn lsr_regs_has(s: i32) -> bool {
    if lsr_regs_mode == 0 { return hm_has(lsr_regs_hm, s as u64); }
    for k in lsr_regs_mark..lsr_sv.len { if lsr_sv[k] == s { return true; } }
    return false;
}
fn lsr_regs_insert(s: i32) -> bool {
    if lsr_regs_has(s) { return false; }
    if lsr_regs_mode == 0 { hm_put(lsr_regs_hm, s as u64, 1); } else { lsr_sv.push(s); }
    return true;
}

// Cost::RateRegister(F, Reg, Regs, LU, HardwareLoopProfitable)
recursive fn lc_rate_register(c: LsrCost&, f: LF, reg: i32, u: i64, hwloop: bool) {
    if sc_is_addrec(reg) {
        if sc_loop(reg) != lsr_l {
            // AMK_PostIndexed is not X86's preferred mode
            if lsr_is_existing_phi(reg) { return; }
            if !loop_contains_loop(sc_loop(reg), lsr_l) { lc_lose(c); return; }
            c.nregs += 1;
            return;
        }
        // isIndexedLoadLegal / isIndexedStoreLegal(MIM_PostInc) are false on X86
        var loop_cost: u32 = 1;
        if lsr_uses[u].kind == LU_ICMPZERO && lf_counts_down_to_zero(f) && hwloop { loop_cost = 0; }
        c.addrec += loop_cost;
        let step = sc_op(reg, 1);
        if !sc_is_affine(reg) || !sc_is_const(step) {
            if sc_kind(step) == SC_MUL && sc_nops(step) == 2 && sc_kind(sc_op(step, 1)) == SC_VSCALE { lsr_np("vscale steps"); }
            if !lsr_regs_has(step) {
                lc_rate_register(c, f, step, u, hwloop);
                if lc_is_loser(c) { return; }
            }
        }
    }
    c.nregs += 1;
    c.setup = (c.setup as i64 + lsr_setup_cost(reg, flag_int("lsr-setupcost-depth-limit", 7))) as u32;
    if c.setup > 65536 { c.setup = 65536; }
    if sc_kind(reg) == SC_MUL && sc_has_computable_loop_evolution(reg, lsr_l) { c.ivmuls += 1; }
}
// Cost::RatePrimaryRegister
fn lc_rate_primary_register(c: LsrCost&, f: LF, reg: i32, u: i64, hwloop: bool, use_losers: bool) {
    if use_losers && hm_has(lsr_losers, reg as u64) { lc_lose(c); return; }
    if lsr_regs_insert(reg) {
        lc_rate_register(c, f, reg, u, hwloop);
        if use_losers && lc_is_loser(c) { hm_put(lsr_losers, reg as u64, 1); }
    }
}
// Cost::RateFormula(F, Regs, VisitedRegs, LU, HardwareLoopProfitable, LoserRegs)
fn lc_rate_formula(c: LsrCost&, f: LF, u: i64, hwloop: bool, use_losers: bool) {
    if lc_is_loser(c) { return; }
    let prev_addrec = c.addrec;
    let prev_nregs = c.nregs;
    let prev_baseadds = c.baseadds;
    if f.sreg >= 0 {
        if hm_has(lsr_visited, f.sreg as u64) { lc_lose(c); return; }
        lc_rate_primary_register(c, f, f.sreg, u, hwloop, use_losers);
        if lc_is_loser(c) { return; }
    }
    for k in f.n {
        let br = lf_reg(f, k);
        if hm_has(lsr_visited, br as u64) { lc_lose(c); return; }
        lc_rate_primary_register(c, f, br, u, hwloop, use_losers);
        if lc_is_loser(c) { return; }
    }
    let nparts = lf_num_regs(f);
    if nparts > 1 {
        let folded: i64 = if f.scale != 0 && lsr_am_folded_lu(u, f) { 1 } else { 0 };
        c.baseadds = (c.baseadds as i64 + nparts - (1 + folded)) as u32;
    }
    if f.unf != 0 { c.baseadds += 1; }
    c.scale = (c.scale as i64 + lsr_scaling_factor_cost(u, f)) as u32;
    let x = lsr_uses[u];
    for j in lu_nfx(u) {
        let fx = lsr_fx[lu_fxi(u, j)];
        let off = ((fx.off as! u64) + (f.boff as! u64)) as! i64;
        if f.gv >= 0 { c.imm += 64; }
        else if off != 0 { c.imm = (c.imm as i64 + ap_sig_bits(ap_u64(off as! u64, 64))) as u32; }
        if x.kind == LU_ADDRESS && off != 0 && !lsr_am_folded(LU_ADDRESS, x.mty, x.mas, f.gv, off, f.has_base, f.scale) {
            c.baseadds += 1;
        }
    }
    // -lsr-insns-cost (default on)
    if !flag_bool("lsr-insns-cost", true) { return; }
    let ttiregs = (lsr_tti_num_regs(lf_type(f)) - 1) as u32;
    if c.nregs > ttiregs {
        if prev_nregs > ttiregs { c.insns += c.nregs - prev_nregs; }
        else { c.insns += c.nregs - ttiregs; }
    }
    if x.kind == LU_ICMPZERO && !lf_has_zero_end(f) && !lsr_tti_can_macro_fuse_cmp() { c.insns += 1; }
    c.insns += c.addrec - prev_addrec;
    if x.kind != LU_ICMPZERO { c.insns += c.baseadds - prev_baseadds; }
}

// LSRFixup::isUseFullyOutsideLoop(L)
fn lfx_is_use_fully_outside_loop(fx: LFX, l: i32) -> bool {
    if iop(fx.user) == OP_PHI {
        for k in nops(fx.user) {
            if op(fx.user, k) == fx.oper && loop_contains(l, phi_block(fx.user, k)) { return false; }
        }
        return true;
    }
    return !loop_contains(l, inst_parent(fx.user));
}
