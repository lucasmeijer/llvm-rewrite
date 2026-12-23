// LoopStrengthReduce, part 7: debug value salvaging. Port of llvm/lib/Transforms/Scalar/LoopStrengthReduce.cpp
// (SCEVDbgValueBuilder, DVIRecoveryRec, numLLVMArgOps, updateDVIWithLocation(s), UpdateDbgValue,
// restorePreTransformState, SalvageDVI, DbgRewriteSalvageableDVIs, DbgGatherSalvagableDVI, GetInductionVariable)
// with DIExpression::isComplex / append (llvm/lib/IR/DebugInfoMetadata.cpp).
// A builder is a pair of scratch runs (dvb_expr / dvb_locs); the saved ones (the iteration count expression, the
// per-location recovery expressions) are runs in dvb_pool_e / dvb_pool_l. A DVIRecoveryRec's LocationOps are WeakVH
// handles created before the pass's SCEVExpanders (sx_end releases only the handles made after sx_begin).
import std;
import ir;
import irutil;
import apint;
import dinfo;
import mem2reg;
import salvage;
import wvh;
import loopinfo;
import scev;
import scev_create;
import scev_pred;

let LSR_MAX_SCEV_SALVAGE_EXPRESSION_SIZE: i64 = 64;
let DW_OP_LLVM_TAG_OFFSET: i64 = 0x1002;

struct DVIRec { r: i32, expr: i32, had_arglist: bool, at: i32, n: i32 }
var lsr_dvis: DVIRec[>..<];
var lsr_dvi_h: i32[>..<];      // LocationOps (WeakVH handles)
var lsr_dvi_s: i32[>..<];      // SCEVs

// the builder under construction
var dvb_expr: i64[>..<];
var dvb_locs: i32[>..<];
struct DVB { e_at: i32, e_n: i32, l_at: i32, l_n: i32 }
var dvb_pool_e: i64[>..<];
var dvb_pool_l: i32[>..<];
fn dvb_clear() { dvb_expr.clear(); dvb_locs.clear(); }
fn dvb_save() -> DVB {
    let b = DVB { e_at: dvb_pool_e.len as i32, e_n: dvb_expr.len as i32, l_at: dvb_pool_l.len as i32, l_n: dvb_locs.len as i32 };
    for x in dvb_expr { dvb_pool_e.push(x); }
    for x in dvb_locs { dvb_pool_l.push(x); }
    return b;
}
fn dvb_load(b: DVB) {
    dvb_clear();
    for k in b.e_n { dvb_expr.push(dvb_pool_e[b.e_at + k]); }
    for k in b.l_n { dvb_locs.push(dvb_pool_l[b.l_at + k]); }
}

// pushLocation(V)
recursive fn dvb_push_location(v: i32) {
    dvb_expr.push(SV_OP_LLVM_ARG);
    var idx: i64 = -1;
    for x, k in dvb_locs { if x == v { idx = k; break; } }
    if idx < 0 { idx = dvb_locs.len; dvb_locs.push(v); }
    dvb_expr.push(idx);
}
// pushConst(C)
recursive fn dvb_push_const(c: i32) -> bool {
    let a = sc_ap(c);
    if ap_sig_bits(a) > 64 { return false; }
    dvb_expr.push(SV_OP_CONSTS);
    dvb_expr.push(ap_sext64(a));
    return true;
}
// pushArithmeticExpr(CommExpr, DwarfOp)
recursive fn dvb_push_arith(s: i32, op: i64) -> bool {
    var ok = true;
    for k in sc_nops(s) {
        if !dvb_push_scev(sc_op(s, k)) { ok = false; }
        if k >= 1 { dvb_expr.push(op); }
    }
    return ok;
}
// pushSCEV(S)
recursive fn dvb_push_scev(s: i32) -> bool {
    let k = sc_kind(s);
    if k == SC_CONST { return dvb_push_const(s); }
    if k == SC_UNKNOWN {
        let v = sc_value(s);
        if v < 0 || is_dead(v) { return false; }
        dvb_push_location(v);
        return true;
    }
    if k == SC_MUL { return dvb_push_arith(s, SV_OP_MUL); }
    if k == SC_UDIV {
        var ok = dvb_push_scev(sc_op(s, 0));
        if !dvb_push_scev(sc_op(s, 1)) { ok = false; }
        dvb_expr.push(SV_OP_DIV);
        return ok;
    }
    if k == SC_ZEXT || k == SC_TRUNC || k == SC_PTRTOINT || k == SC_PTRTOADDR || k == SC_SEXT {
        // pushCast(C, IsSigned)
        let ok = dvb_push_scev(sc_op(s, 0));
        dvb_expr.push(SV_OP_LLVM_CONVERT);
        dvb_expr.push(sc_type_bits(sc_ty(s)));
        dvb_expr.push(if k == SC_SEXT { SV_ATE_SIGNED } else { SV_ATE_UNSIGNED });
        return ok;
    }
    if k == SC_ADD { return dvb_push_arith(s, SV_OP_PLUS); }
    return false;
}
// isIdentityFunction(Op, S)
fn dvb_is_identity(op: i64, s: i32) -> bool {
    if !sc_is_const(s) { return false; }
    let a = sc_ap(s);
    if ap_sig_bits(a) > 64 { return false; }
    let i = ap_sext64(a);
    if op == SV_OP_PLUS || op == SV_OP_MINUS { return i == 0; }
    if op == SV_OP_MUL || op == SV_OP_DIV { return i == 1; }
    return false;
}
// SCEVToValueExpr(SAR, SE)
fn dvb_scev_to_value_expr(ar: i32) -> bool {
    let start = sc_op(ar, 0);
    let stride = sc_get_step_recurrence(ar);
    if !dvb_is_identity(SV_OP_MUL, stride) {
        if !dvb_push_scev(stride) { return false; }
        dvb_expr.push(SV_OP_MUL);
    }
    if !dvb_is_identity(SV_OP_PLUS, start) {
        if !dvb_push_scev(start) { return false; }
        dvb_expr.push(SV_OP_PLUS);
    }
    return true;
}
// SCEVToIterCountExpr(SAR, SE)
fn dvb_scev_to_iter_count_expr(ar: i32) -> bool {
    let start = sc_op(ar, 0);
    let stride = sc_get_step_recurrence(ar);
    if !dvb_is_identity(SV_OP_MINUS, start) {
        if !dvb_push_scev(start) { return false; }
        dvb_expr.push(SV_OP_MINUS);
    }
    if !dvb_is_identity(SV_OP_DIV, stride) {
        if !dvb_push_scev(stride) { return false; }
        dvb_expr.push(SV_OP_DIV);
    }
    return true;
}
// createIterCountExpr(S, IterationCount, SE): builds into dvb_*
fn dvb_create_iter_count_expr(s: i32, itc: DVB) -> bool {
    if !sc_is_addrec(s) { return false; }
    if !sc_is_affine(s) { return false; }
    if sc_size(s) > LSR_MAX_SCEV_SALVAGE_EXPRESSION_SIZE { return false; }
    dvb_load(itc);
    return dvb_scev_to_value_expr(s);
}
// appendToVectors(DestExpr, DestLocations) for the saved builder b
fn dvb_append_to_vectors(b: DVB, de: i64[>..<]&, dl: i32[>..<]&) {
    var map: i64[>..<] = [];
    for k in b.l_n {
        let v = dvb_pool_l[b.l_at + k];
        var idx: i64 = -1;
        for x, j in dl { if x == v { idx = j; break; } }
        if idx < 0 { idx = dl.len; dl.push(v); }
        map.push(idx);
    }
    var at: i64 = 0;
    while at < b.e_n as i64 {
        let o = dvb_pool_e[b.e_at + at];
        let sz = diexpr_op_size(o);
        if o != SV_OP_LLVM_ARG {
            for j in sz { dvb_pool_e_get_push(b, at + j, de); }
        } else {
            de.push(SV_OP_LLVM_ARG);
            de.push(map[dvb_pool_e[b.e_at + at + 1]]);
        }
        at += sz;
    }
}
fn dvb_pool_e_get_push(b: DVB, k: i64, de: i64[>..<]&) { if k < b.e_n as i64 { de.push(dvb_pool_e[b.e_at + k]); } }

// numLLVMArgOps(Expr)
fn dvi_num_llvm_arg_ops(e: const i64[:]) -> i64 {
    var n: i64 = 0;
    var at: i64 = 0;
    while at < e.len { if e[at] == SV_OP_LLVM_ARG { n++; } at += diexpr_op_size(e[at]); }
    return n;
}
// DIExpression::isComplex
fn dvi_expr_is_complex(e: i32) -> bool {
    let n = diexpr_nelems(e);
    if n == 0 { return false; }
    var at: i64 = 0;
    while at < n {
        let o = diexpr_elem(e, at);
        if o != DW_OP_LLVM_TAG_OFFSET && o != SV_OP_LLVM_FRAGMENT && o != SV_OP_LLVM_ARG { return true; }
        at += diexpr_op_size(o);
    }
    return false;
}
// DIExpression::append(Expr, Ops) (then foldConstantMath)
fn dvi_expr_append(e: i32, add: const i64[:]) -> i32 {
    var out: i64[>..<] = [];
    var pending = true;
    let n = diexpr_nelems(e);
    var at: i64 = 0;
    while at < n {
        let o = diexpr_elem(e, at);
        if pending && (o == SV_OP_STACK_VALUE || o == SV_OP_LLVM_FRAGMENT) { for x in add { out.push(x); } pending = false; }
        let sz = diexpr_op_size(o);
        for j in sz { if at + j < n { out.push(diexpr_elem(e, at + j)); } }
        at += sz;
    }
    if pending { for x in add { out.push(x); } }
    return sv_fold_constant_math(sv_expr_get(out));
}
// DbgVariableRecord::isKillLocation
fn dvi_is_kill_location(r: i32) -> bool {
    let l = dbgrecs[r].loc;
    let arglist = l >= 0 && mds[l].kind == MK_DIARGLIST;
    if !arglist && (l < 0 || mds[l].kind != MK_VALUE) { return true; }
    var ops: i32[>..<] = [];
    dbg_location_ops(r, ops);
    let nloc = if arglist { mds[l].nops as i64 } else { 1 };
    if nloc == 0 && !dvi_expr_is_complex(dbgrecs[r].expr) { return true; }
    for v in ops { if is_undef_or_poison(v) { return true; } }
    return false;
}
// SCEVExprContains(S, SCEVUnknown of an UndefValue) / containsErasedValue
recursive fn dvi_scev_contains(s: i32, erased: bool, seen: HMap&) -> bool {
    if hm_has(seen, s as u64) { return false; }
    hm_put(seen, s as u64, 1);
    if sc_kind(s) == SC_UNKNOWN {
        let v = sc_value(s);
        if erased { return v < 0 || is_dead(v); }
        return v >= 0 && !is_dead(v) && is_undef_or_poison(v);
    }
    for k in sc_nops(s) { if dvi_scev_contains(sc_op(s, k), erased, seen) { return true; } }
    return false;
}
fn dvi_contains_undefs(s: i32) -> bool { var seen = hm_new(); return dvi_scev_contains(s, false, seen); }
fn dvi_contains_erased(s: i32) -> bool { var seen = hm_new(); return dvi_scev_contains(s, true, seen); }

// updateDVIWithLocation / updateDVIWithLocations / UpdateDbgValue
fn dvi_update_dbg_value(d: DVIRec, locs: const i32[:], ne: const i64[:]) {
    let r = d.r;
    let nargs = dvi_num_llvm_arg_ops(ne);
    if nargs == 0 {
        dbg_set_loc(r, md_value(locs[0]));
        dbgrecs[r].expr = sv_expr_get(ne);
    } else if nargs == 1 && ne[0] == SV_OP_LLVM_ARG {
        dbg_set_loc(r, md_value(locs[0]));
        dbgrecs[r].expr = sv_expr_get(ne[2..]);
    } else {
        var mv: i32[>..<] = [];
        for v in locs { mv.push(md_value(v)); }
        dbg_set_loc(r, md_get(MK_DIARGLIST, -1, mv, false));
        dbgrecs[r].expr = sv_expr_get(ne);
    }
    let se = dbgrecs[r].expr;
    if !dvi_expr_is_complex(d.expr) && dvi_expr_is_complex(se) {
        dbgrecs[r].expr = dvi_expr_append(se, [SV_OP_STACK_VALUE]);
    }
}
// getValueOrPoison(VH, C)
fn dvi_value_or_poison(h: i32) -> i32 { let v = wvh_get(h); if v >= 0 && !is_dead(v) { v } else { c_poison(T_I8) } }
// restorePreTransformState(DVIRec)
fn dvi_restore(d: DVIRec) {
    dbgrecs[d.r].expr = d.expr;
    if !d.had_arglist {
        dbg_set_loc(d.r, md_value(dvi_value_or_poison(lsr_dvi_h[d.at])));
    } else {
        var mv: i32[>..<] = [];
        for k in d.n { mv.push(md_value(dvi_value_or_poison(lsr_dvi_h[d.at + k]))); }
        dbg_set_loc(d.r, md_get(MK_DIARGLIST, -1, mv, false));
    }
}
// SalvageDVI(L, SE, LSRInductionVar, DVIRec, SCEVInductionVar, IterCountExpr)
fn dvi_salvage(iv: i32, d: DVIRec, sciv: i32, itc: DVB) -> bool {
    if !dvi_is_kill_location(d.r) { return false; }
    dvi_restore(d);
    var map: i64[>..<] = [];
    var newlocs: i32[>..<] = [];
    newlocs.push(iv);
    var rec: DVB[>..<] = [];
    var has_rec: bool[>..<] = [];
    for i in d.n {
        map.push(-1);
        rec.push(DVB { e_at: 0, e_n: 0, l_at: 0, l_n: 0 });
        has_rec.push(false);
    }
    for i in d.n {
        let v = wvh_get(lsr_dvi_h[d.at + i]);
        if v >= 0 && !is_dead(v) && !is_undef_value_dvi(v) {
            newlocs.push(v);
            map[i] = newlocs.len - 1;
            continue;
        }
        let s = lsr_dvi_s[d.at + i];
        if dvi_contains_erased(s) || dvi_contains_undefs(s) { return false; }
        let ok, off = sc_compute_constant_difference(s, sciv);
        if ok {
            if ap_sig_bits(off) > 64 { return false; }
            // createOffsetExpr(Offset, LSRInductionVar)
            dvb_clear();
            dvb_push_location(iv);
            sv_append_offset(dvb_expr, ap_sext64(off));
        } else if !dvb_create_iter_count_expr(s, itc) {
            return false;
        }
        rec[i] = dvb_save();
        has_rec[i] = true;
    }
    var ne: i64[>..<] = [];
    if diexpr_nelems(d.expr) == 0 {
        dvb_append_to_vectors(rec[0], ne, newlocs);
    }
    let n = diexpr_nelems(d.expr);
    var at: i64 = 0;
    while at < n {
        let o = diexpr_elem(d.expr, at);
        let sz = diexpr_op_size(o);
        if o != SV_OP_LLVM_ARG {
            for j in sz { if at + j < n { ne.push(diexpr_elem(d.expr, at + j)); } }
            at += sz;
            continue;
        }
        let ai = diexpr_elem(d.expr, at + 1);
        if !has_rec[ai] {
            ne.push(SV_OP_LLVM_ARG);
            ne.push(map[ai]);
        } else {
            dvb_append_to_vectors(rec[ai], ne, newlocs);
        }
        at += sz;
    }
    dvi_update_dbg_value(d, newlocs, ne);
    return true;
}
fn is_undef_value_dvi(v: i32) -> bool { vals[v].kind == VK_UNDEF || vals[v].kind == VK_POISON }

// DbgRewriteSalvageableDVIs(L, SE, LSRInductionVar, DVIToUpdate)
fn dvi_rewrite_salvageable(iv: i32) {
    if lsr_dvis.len == 0 { return; }
    let sciv = sc_get_scev(iv);
    if !sc_is_addrec(sciv) { return; }
    if !sc_is_affine(sciv) { return; }
    if sc_size(sciv) > LSR_MAX_SCEV_SALVAGE_EXPRESSION_SIZE { return; }
    dvb_pool_e.clear();
    dvb_pool_l.clear();
    dvb_clear();
    dvb_push_location(iv);
    if !dvb_scev_to_iter_count_expr(sciv) { return; }
    let itc = dvb_save();
    for d in lsr_dvis { dvi_salvage(iv, d, sciv, itc); }
}

// DbgGatherSalvagableDVI(L, SE, SalvageableDVISCEVs)
fn dvi_gather(l: i32) {
    lsr_dvis.clear();
    lsr_dvi_h.clear();
    lsr_dvi_s.clear();
    if dbgrecs.len == 0 { return; }
    var ops: i32[>..<] = [];
    for k in loop_nblocks(l) {
        var i = block_first(loop_block(l, k));
        while i >= 0 {
            var r = inst_first_dbg(i);
            while r >= 0 {
                let dk = dbgrecs[r].kind as i64;
                let cur = r;
                r = dbgrecs[r].next;
                if dk != DR_VALUE && dk != DR_ASSIGN { continue; }
                if dvi_is_kill_location(cur) { continue; }
                ops.clear();
                dbg_location_ops(cur, ops);
                var ok = true;
                for v in ops {
                    if v < 0 { ok = false; break; }
                    if !sc_is_scevable(vals[v].ty as i32) { ok = false; break; }
                    let s = sc_get_scev(v);
                    if dvi_contains_undefs(s) { ok = false; break; }
                }
                if !ok { continue; }
                let l0 = dbgrecs[cur].loc;
                let at = lsr_dvi_h.len as i32;
                for v in ops {
                    lsr_dvi_s.push(sc_get_scev(v));
                    lsr_dvi_h.push(wvh_new(v, WVH_WEAK));
                }
                lsr_dvis.push(DVIRec { r: cur, expr: dbgrecs[cur].expr, had_arglist: mds[l0].kind == MK_DIARGLIST, at: at,
                                       n: ops.len as i32 });
            }
            i = inst_next(i);
        }
    }
}

// GetInductionVariable(L, SE, LSR): ScalarEvolutionIVs first, then the header phis
fn dvi_is_suitable_iv(p: i32) -> bool {
    if !sc_is_scevable(vals[p].ty as i32) { return false; }
    let s = sc_get_scev(p);
    if sc_is_addrec(s) { return sc_is_affine(s) && !dvi_contains_undefs(s); }
    return false;
}
fn dvi_get_induction_variable(l: i32, ivs: const i32[:]) -> i32 {
    for p in ivs {
        if p < 0 || is_dead(p) { continue; }
        if dvi_is_suitable_iv(p) { return p; }
    }
    var p = block_first(loop_header(l));
    while p >= 0 && iop(p) == OP_PHI {
        if dvi_is_suitable_iv(p) { return p; }
        p = inst_next(p);
    }
    return -1;
}
