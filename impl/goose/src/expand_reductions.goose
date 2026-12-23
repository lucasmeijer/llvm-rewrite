// ExpandReductions: port of llvm/lib/CodeGen/ExpandReductions.cpp (expandReductions, the legacy pass llc runs and
// ExpandReductionsPass::run) with the llvm/lib/Transforms/Utils/LoopUtils.cpp helpers it uses
// (getArithmeticReductionInstruction, getMinMaxReductionRecurKind, getMinMaxReductionPredicate, createMinMaxOp,
// getOrderedReduction, getShuffleReduction with the SplitHalf shuffle) and X86TTIImpl::shouldExpandReduction.
// Not ported (fail loudly): scalable vectors (expandReductionViaLoop), branch weights on a profiled function.
import std;
import ir;
import irutil;
import instinfo;
import calls;
import analyses;
import gen_iids;
import tti;
import constfold;
import sroa;
import bfi;
import cgp_inst;

fn er_np(what: const u8[:]) { fatal(str("expand-reductions: ", what, " is not ported yet")); }

fn er_is_reduction(id: i32) -> bool {
    return id == IID_vector_reduce_fadd || id == IID_vector_reduce_fmul || id == IID_vector_reduce_add ||
        id == IID_vector_reduce_mul || id == IID_vector_reduce_and || id == IID_vector_reduce_or ||
        id == IID_vector_reduce_xor || id == IID_vector_reduce_smax || id == IID_vector_reduce_smin ||
        id == IID_vector_reduce_umax || id == IID_vector_reduce_umin || id == IID_vector_reduce_fmax ||
        id == IID_vector_reduce_fmin || id == IID_vector_reduce_fmaximum || id == IID_vector_reduce_fminimum;
}

// TTI.shouldExpandReduction: X86 keeps mul / smax / smin / umax / umin; without a target everything is expanded
fn er_should_expand(id: i32) -> bool {
    if tti_kind != TTI_X86 { return true; }
    return !(id == IID_vector_reduce_mul || id == IID_vector_reduce_smax || id == IID_vector_reduce_smin ||
             id == IID_vector_reduce_umax || id == IID_vector_reduce_umin);
}

// getArithmeticReductionInstruction
fn er_rdx_opcode(id: i32) -> i64 {
    if id == IID_vector_reduce_fadd { return OP_FADD; }
    if id == IID_vector_reduce_fmul { return OP_FMUL; }
    if id == IID_vector_reduce_add { return OP_ADD; }
    if id == IID_vector_reduce_mul { return OP_MUL; }
    if id == IID_vector_reduce_and { return OP_AND; }
    if id == IID_vector_reduce_or { return OP_OR; }
    if id == IID_vector_reduce_xor { return OP_XOR; }
    if id == IID_vector_reduce_smax || id == IID_vector_reduce_smin || id == IID_vector_reduce_umax || id == IID_vector_reduce_umin { return OP_ICMP; }
    return OP_FCMP;
}

// RecurKind for the min / max reductions: 0 none, 1 smax, 2 smin, 3 umax, 4 umin, 5 fmax, 6 fmin, 7 fmaximum,
// 8 fminimum
fn er_recur_kind(id: i32) -> i64 {
    if id == IID_vector_reduce_smax { return 1; }
    if id == IID_vector_reduce_smin { return 2; }
    if id == IID_vector_reduce_umax { return 3; }
    if id == IID_vector_reduce_umin { return 4; }
    if id == IID_vector_reduce_fmax { return 5; }
    if id == IID_vector_reduce_fmin { return 6; }
    if id == IID_vector_reduce_fmaximum { return 7; }
    if id == IID_vector_reduce_fminimum { return 8; }
    return 0;
}

// The builder's fast-math flags apply to every FPMathOperator it creates
var er_fmf: u8 = 0;
fn er_fp(v: i32) -> i32 {
    if is_inst(v) && is_fp_math_operator(v) { insts[inst_of(v)].fmf = er_fmf; }
    return v;
}
fn er_binop(o: i64, a: i32, b: i32, name: const u8[:]) -> i32 { er_fp(irb_binop(o, a, b, name, true)) }

// createMinMaxOp(Builder, RK, Left, Right)
fn er_min_max(rk: i64, l: i32, r: i32) -> i32 {
    let ty = vals[l].ty;
    if ty_is_int(ty_scalar(ty)) || rk == 7 || rk == 8 {
        var id: i32 = 0;
        if rk == 1 { id = IID_smax; } else if rk == 2 { id = IID_smin; } else if rk == 3 { id = IID_umax; }
        else if rk == 4 { id = IID_umin; } else if rk == 7 { id = IID_maximum; } else { id = IID_minimum; }
        let c = irb_intrinsic_call(id as i64, [ty as i32], [l, r], []);
        set_name(c, "rdx.minmax");
        return er_fp(c);
    }
    // FMax: FCMP_OGT (2), FMin: FCMP_OLT (4)
    let p: u8 = if rk == 5 { 2 } else { 4 };
    let cmp = create_inst(OP_FCMP, cgp_cmp_result_type(ty), [l, r]);
    insts[inst_of(cmp)].pred = p;
    irb_insert(cmp, "rdx.minmax.cmp", true);
    er_fp(cmp);
    let sel = irb_select(cmp, l, r, "rdx.minmax.select", -1);
    er_fp(sel);
    // setExplicitlyUnknownBranchWeightsIfProfiled
    let has_ec, ec = bf_entry_count(inst_func(sel));
    if has_ec { er_np("branch weights of a min / max select in a profiled function"); }
    return sel;
}

// getShuffleReduction(Builder, Src, Op, SplitHalf, RK)
fn er_shuffle_reduction(src: i32, o: i64, rk: i64) -> i32 {
    let vf = ty_count(vals[src].ty);
    var tmp = src;
    var mask: i32[>..<] = [];
    for k in vf { mask.push(-1); }
    var i = vf;
    while i != 1 {
        for j in i / 2 { mask[j] = (i / 2 + j) as i32; }
        for j in i / 2..vf { mask[j] = -1; }
        let shuf = irb_shuffle(tmp, -1, mask, "rdx.shuf", true);
        if o != OP_ICMP && o != OP_FCMP { tmp = er_binop(o, tmp, shuf, "bin.rdx"); }
        else { tmp = er_min_max(rk, tmp, shuf); }
        i = i >> 1;
    }
    return irb_extractelement(tmp, c_int(T_I32, 0), "");
}

// getOrderedReduction(Builder, Acc, Src, Op, RK)
fn er_ordered_reduction(acc: i32, src: i32, o: i64, rk: i64) -> i32 {
    let vf = ty_count(vals[src].ty);
    var r = acc;
    for k in vf {
        let e = irb_extractelement(src, c_int(T_I32, k), "");
        if o != OP_ICMP && o != OP_FCMP { r = er_binop(o, r, e, "bin.rdx"); }
        else { r = er_min_max(rk, r, e); }
    }
    return r;
}

fn er_pow2(n: i64) -> bool { n > 0 && (n & (n - 1)) == 0 }

fn expand_reductions_run(fv: i32) -> u32 {
    var wl: i32[>..<] = [];
    each_inst(fv) { i =>
        let id = inst_iid(i);
        if id != 0 && er_is_reduction(id) && er_should_expand(id) { wl.push(i); }
    };
    var changed = false;
    for ii in wl {
        let fmf: u8 = if is_fp_math_operator(ii) { insts[inst_of(ii)].fmf } else { 0 };
        let id = inst_iid(ii);
        let rk = er_recur_kind(id);
        irb_set_prefix("");
        irb_set_before(ii);
        er_fmf = fmf;
        var rdx: i32 = -1;
        if id == IID_vector_reduce_fadd || id == IID_vector_reduce_fmul {
            let acc = cb_arg(ii, 0);
            let vec = cb_arg(ii, 1);
            let o = er_rdx_opcode(id);
            if types[vals[vec].ty].kind == TK_SVEC { er_np("scalable vectors (expandReductionViaLoop)"); }
            // FastMathFlags::allowReassoc
            if (fmf & FMF_REASSOC) == 0 { rdx = er_ordered_reduction(acc, vec, o, rk); }
            else {
                if !er_pow2(ty_count(vals[vec].ty)) { continue; }
                rdx = er_shuffle_reduction(vec, o, rk);
                rdx = er_binop(o, acc, rdx, "bin.rdx");
            }
        } else if id == IID_vector_reduce_and || id == IID_vector_reduce_or {
            let vec = cb_arg(ii, 0);
            let n = ty_count(vals[vec].ty);
            if !er_pow2(n) { continue; }
            let et = ty_scalar(vals[vec].ty);
            if ty_is_int(et) && ty_bits(et) == 1 {
                rdx = irb_cast(OP_BITCAST, vec, ty_int(n), "", false);
                if id == IID_vector_reduce_and { rdx = cgp_irb_icmp(P_EQ, rdx, c_all_ones(vals[rdx].ty)); }
                else { rdx = cgp_irb_icmp(P_NE, rdx, c_null(vals[rdx].ty)); }
            } else {
                rdx = er_shuffle_reduction(vec, er_rdx_opcode(id), rk);
            }
        } else if id == IID_vector_reduce_add || id == IID_vector_reduce_mul || id == IID_vector_reduce_xor ||
                  id == IID_vector_reduce_smax || id == IID_vector_reduce_smin || id == IID_vector_reduce_umax ||
                  id == IID_vector_reduce_umin {
            let vec = cb_arg(ii, 0);
            if types[vals[vec].ty].kind == TK_SVEC { er_np("scalable vectors (expandReductionViaLoop)"); }
            if !er_pow2(ty_count(vals[vec].ty)) { continue; }
            rdx = er_shuffle_reduction(vec, er_rdx_opcode(id), rk);
        } else if id == IID_vector_reduce_fmax || id == IID_vector_reduce_fmin {
            let vec = cb_arg(ii, 0);
            if !er_pow2(ty_count(vals[vec].ty)) || (fmf & FMF_NNAN) == 0 { continue; }
            rdx = er_shuffle_reduction(vec, er_rdx_opcode(id), rk);
        } else {
            let vec = cb_arg(ii, 0);
            if !er_pow2(ty_count(vals[vec].ty)) { continue; }
            rdx = er_shuffle_reduction(vec, er_rdx_opcode(id), rk);
        }
        rauw(ii, rdx);
        inst_erase_from_parent(ii);
        changed = true;
    }
    er_fmf = 0;
    if !changed { return PA_ALL; }
    return ((1 as u32) << A_DOMTREE) | ((1 as u32) << A_LOOPS);
}
