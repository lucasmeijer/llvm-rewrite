// NaryReassociate: port of llvm/lib/Transforms/Scalar/NaryReassociate.cpp (NaryReassociatePass::run, runImpl,
// doOneIteration, tryReassociate, isGEPFoldable, tryReassociateGEP, requiresSignExtension,
// tryReassociateGEPAtIndex (both), tryReassociateBinaryOp (both), tryReassociatedBinaryOp, matchTernaryOp,
// getBinarySCEV, findClosestMatchingDominator, convertToSCEVType, tryReassociateMinOrMax), with
// ScalarEvolution::getGEPExpr(GEPOperator *, IndexExprs) and RecursivelyDeleteTriviallyDeadInstructionsPermissive.
import std;
import ir;
import irutil;
import instinfo;
import calls;
import gen_iids;
import apint;
import pm;
import vt;
import datalayout;
import domtree;
import analyses;
import knownbits;
import overflow;
import local;
import salvage;
import scev;
import scev_create;
import scev_update;
import scev_expander;
import tti;
import tti_x86;
import ic_combining;
import sroa;

var nr_fn: i32 = -1;
// SeenExprs: SCEV -> candidate instructions (a stack per SCEV; -1 entries are deleted handles)
var nr_seen_k: i32[>..<];
var nr_seen_at: i64[>..<];        // head of the candidate list in nr_seen_v (linked through nr_seen_next)
var nr_seen_v: i32[>..<];
var nr_seen_next: i64[>..<];
var nr_seen_map = hm_new();

fn nr_seen_clear() { nr_seen_k.clear(); nr_seen_at.clear(); nr_seen_v.clear(); nr_seen_next.clear(); hm_clear(nr_seen_map); }
fn nr_seen_push(s: i32, v: i32) {
    let k = hm_get(nr_seen_map, s as u64, -1);
    var row: i64 = k;
    if k < 0 {
        row = nr_seen_k.len;
        nr_seen_k.push(s);
        nr_seen_at.push(-1);
        hm_put(nr_seen_map, s as u64, row);
    }
    nr_seen_v.push(v);
    nr_seen_next.push(nr_seen_at[row]);
    nr_seen_at[row] = nr_seen_v.len - 1;
}

// findClosestMatchingDominator(CandidateExpr, Dominatee)
fn nr_find_closest_matching_dominator(e: i32, dominatee: i32) -> i32 {
    let row = hm_get(nr_seen_map, e as u64, -1);
    if row < 0 { return -1; }
    while nr_seen_at[row] >= 0 {
        let it = nr_seen_at[row];
        let c = nr_seen_v[it];
        nr_seen_at[row] = nr_seen_next[it];   // pop_back_val
        if c < 0 || is_dead(c) { continue; }
        if !dt_value_dominates_inst(c, dominatee) { continue; }
        var drop: i32[>..<] = [];
        if !sc_can_reuse_instruction(e, c, drop) { continue; }
        for i in drop { drop_poison_generating_annotations(i); }
        return c;
    }
    return -1;
}

// getGEPExpr(GEPOperator *GEP, IndexExprs) with the index expressions in ss[b..]
fn nr_get_gep_expr(g: i32, b: i64) -> i32 {
    let base = sc_get_scev(op(g, 0));
    var nw = gep_flags(g);
    if nw != 0 {
        if !is_inst(g) || !sc_is_scev_expr_never_poison(g) { nw = 0; }
    }
    return sc_get_gep_expr(base, b, gep_src_ty(g), (nw & (GEP_NUSW | GEP_INBOUNDS)) != 0, (nw & GEP_NUW) != 0);
}

fn nr_known_non_negative(v: i32, cx: i32) -> bool {
    kb_cxt = cx;
    let r = kb_is_nonneg(kb_compute_all(v, 0));
    kb_cxt = -1;
    return r;
}

// tryReassociateGEPAtIndex(GEP, I, LHS, RHS, IndexedType)
fn nr_try_gep_at_index_lr(g: i32, i: i64, lhs: i32, rhs0: i32, ity: i32) -> i32 {
    let b = ss.len;
    for k in 1..nops(g) { ss.push(sc_get_scev(op(g, k))); }
    let ls = sc_get_scev(lhs);
    ss[b + i] = ls;
    let gat = sc_effective_ty(vals[op(g, i)].ty);
    let lt = sc_effective_ty(vals[lhs].ty);
    if nr_known_non_negative(lhs, g) && dl_size_bits(lt) < dl_size_bits(gat) {
        let zx = sc_get_zero_extend(ss[b + i], gat, 0);
        ss[b + i] = zx;
    }
    let ce = nr_get_gep_expr(g, b);
    ss.resize(b);
    let cand = nr_find_closest_matching_dominator(ce, g);
    if cand < 0 { return -1; }
    irb_set_before(g);
    irb_set_prefix("");
    let isz = dl_alloc_size(ity);
    let ety = ic::gep_result_elem_ty(g);
    let esz = dl_alloc_size(ety);
    if esz == 0 || isz % esz != 0 { return -1; }
    let pit = ty_int(dl_ptr(ptr_as(vals[g].ty)).idx);
    var rhs = rhs0;
    if vals[rhs].ty != pit {
        let o = if ty_bits(vals[rhs].ty) < ty_bits(pit) { OP_SEXT } else { OP_TRUNC };
        rhs = irb_cast(o, rhs, pit, "", true);
    }
    if isz != esz { rhs = irb_binop(OP_MUL, rhs, c_int(pit, isz / esz), "", true); }
    let ng = irb_gep(ety, cand, [rhs], 0, "", true);
    if !is_inst(ng) { fatal("internal: NaryReassociate: the new GEP folded to a constant"); }
    if (gep_flags(g) & GEP_INBOUNDS) != 0 { insts[inst_of(ng)].flags = insts[inst_of(ng)].flags | GEP_INBOUNDS; }
    nr_take_name(ng, g);
    return ng;
}

fn nr_take_name(dst: i32, src: i32) {
    if vals[src].name < 0 { return; }
    var buf: u8[>..] = [];
    buf.append(sbytes(vals[src].name));
    set_name(src, "");
    set_name(dst, buf);
}

// m_Add(m_Value(A), m_Value(B)) / m_Mul: an instruction or a constant expression
fn nr_is_binop(v: i32, o: i64) -> bool { opcode_of(v) == o }

// tryReassociateGEPAtIndex(GEP, I, IndexedType)
fn nr_try_gep_at_index(g: i32, i: i64, ity: i32) -> i32 {
    var idx = op(g, i + 1);
    if is_inst(idx) && iop(idx) == OP_SEXT { idx = op(idx, 0); }
    else if is_inst(idx) && iop(idx) == OP_ZEXT {
        if nr_known_non_negative(op(idx, 0), g) { idx = op(idx, 0); }
    }
    if nr_is_binop(idx, OP_ADD) {
        let iw = dl_ptr(ptr_as(vals[g].ty)).idx;
        if ty_bits(vals[idx].ty) < iw && ovf_signed_add_op(op(idx, 0), op(idx, 1), idx, g) != OF_NEVER { return -1; }
        let l = op(idx, 0);
        let r = op(idx, 1);
        let n1 = nr_try_gep_at_index_lr(g, i, l, r, ity);
        if n1 >= 0 { return n1; }
        if l != r {
            let n2 = nr_try_gep_at_index_lr(g, i, r, l, ity);
            if n2 >= 0 { return n2; }
        }
    }
    return -1;
}

// tryReassociateGEP(GEP)
fn nr_try_gep(g: i32) -> i32 {
    // isGEPFoldable: getGEPCost(...) == TCC_Free
    if tti_gep_cost(gep_src_ty(g), op(g, 0), g, -1, TCK_SIZE_AND_LATENCY) == TCC_FREE { return -1; }
    // gep_type_iterator: the first index steps over the source element type; then arrays / vectors step over their
    // element type (sequential) and structs select a field
    var agg: i32 = gep_src_ty(g);
    for k in 1..nops(g) {
        var ity: i32 = -1;
        var seq = true;
        if k == 1 { ity = agg; }
        else {
            if ty_kind(agg) == TK_STRUCT {
                seq = false;
                let fi = op(g, k);
                ity = ty_field(agg, cint_lo(fi) as i64);
            } else { ity = ty_elem(agg); }
        }
        if seq {
            let ng = nr_try_gep_at_index(g, k - 1, ity);
            if ng >= 0 { return ng; }
        }
        agg = ity;
    }
    return -1;
}

// tryReassociatedBinaryOp(LHSExpr, RHS, I)
fn nr_try_reassociated_binop(lhs_e: i32, rhs: i32, i: i32) -> i32 {
    let lhs = nr_find_closest_matching_dominator(lhs_e, i);
    if lhs < 0 { return -1; }
    let ni = create_inst(iop(i), vals[i].ty, [lhs, rhs]);
    inst_insert_before(ni, i);
    let dl = inst_get_md(i, 0);
    if dl >= 0 { inst_set_md(ni, 0, dl); }
    nr_take_name(ni, i);
    return ni;
}
fn nr_binary_scev(i: i32, l: i32, r: i32) -> i32 { if iop(i) == OP_ADD { sc_add(l, r) } else { sc_mul(l, r) } }

// tryReassociateBinaryOp(LHS, RHS, I)
fn nr_try_binop_lr(lhs: i32, rhs: i32, i: i32) -> i32 {
    if has_one_use_nr(lhs) && nr_is_binop(lhs, iop(i)) {
        let a = op(lhs, 0);
        let b = op(lhs, 1);
        let ae = sc_get_scev(a);
        let be = sc_get_scev(b);
        let re = sc_get_scev(rhs);
        if be != re {
            let n = nr_try_reassociated_binop(nr_binary_scev(i, ae, re), b, i);
            if n >= 0 { return n; }
        }
        if ae != re {
            let n = nr_try_reassociated_binop(nr_binary_scev(i, be, re), a, i);
            if n >= 0 { return n; }
        }
    }
    return -1;
}
fn has_one_use_nr(v: i32) -> bool { let u = vals[v].first_use; u >= 0 && uses[u].next < 0 }

// tryReassociateBinaryOp(I)
fn nr_try_binop(i: i32) -> i32 {
    let l = op(i, 0);
    let r = op(i, 1);
    if sc_is_zero(sc_get_scev(i)) { return -1; }
    let n1 = nr_try_binop_lr(l, r, i);
    if n1 >= 0 { return n1; }
    return nr_try_binop_lr(r, l, i);
}

fn nr_minmax_kind(id: i64) -> i64 {
    if id == IID_smax { return SC_SMAX; }
    if id == IID_umax { return SC_UMAX; }
    if id == IID_smin { return SC_SMIN; }
    return SC_UMIN;
}

// tryReassociateMinOrMax(I)
fn nr_try_min_max(i: i32) -> i32 {
    let id = inst_iid(i) as i64;
    var lhs = cb_arg(i, 0);
    var rhs = cb_arg(i, 1);
    if inst_iid(rhs) as i64 == id { let t = lhs; lhs = rhs; rhs = t; }
    if inst_iid(lhs) as i64 != id { return -1; }
    let a = cb_arg(lhs, 0);
    let b = cb_arg(lhs, 1);
    var nuses: i64 = 0;
    var u = vals[lhs].first_use;
    var bad = false;
    while u >= 0 {
        nuses++;
        let us = uses[u].user;
        if us != i {
            let fu = vals[us].first_use;
            var one_user = fu >= 0;
            var x = fu;
            while x >= 0 { if uses[x].user != uses[fu].user { one_user = false; } x = uses[x].next; }
            if !(one_user && uses[fu].user == i) { bad = true; }
        }
        u = uses[u].next;
    }
    if nuses >= 3 || bad { return -1; }
    let kind = nr_minmax_kind(id);
    fn try_combination(i: i32, kind: i64, ae: i32, c: i32, be: i32) -> i32 {
        let bse = ss.len;
        ss.push(be); ss.push(ae);
        let r1 = sc_minmax_n(kind, bse);
        ss.resize(bse);
        let r1mm = nr_find_closest_matching_dominator(r1, i);
        if r1mm < 0 { return -1; }
        let b2 = ss.len;
        ss.push(sc_get_unknown(c)); ss.push(sc_get_unknown(r1mm));
        let r2 = sc_minmax_n(kind, b2);
        ss.resize(b2);
        sx_begin("nary-reassociate", true);
        let nm = sx_expand_code_for_at(r2, vals[i].ty, i);
        sx_end();
        var name: u8[>..] = [];
        name.append(val_name(i));
        name.append(".nary");
        if !is_constant(nm) { set_name(nm, name); }
        return nm;
    }
    let ae = sc_get_scev(a);
    let be = sc_get_scev(b);
    let re = sc_get_scev(rhs);
    if be != re {
        let n = try_combination(i, kind, ae, b, re);
        if n >= 0 { return n; }
    }
    if ae != re {
        let n = try_combination(i, kind, re, a, be);
        if n >= 0 { return n; }
    }
    return -1;
}

// tryReassociate(I, OrigSCEV): (new instruction or -1, OrigSCEV or -1)
fn nr_try_reassociate(i: i32) -> i32, i32 {
    if !sc_is_scevable(vals[i].ty) { return -1, -1; }
    let o = iop(i);
    if o == OP_ADD || o == OP_MUL { let s = sc_get_scev(i); return nr_try_binop(i), s; }
    if o == OP_GEP { let s = sc_get_scev(i); return nr_try_gep(i), s; }
    let id = inst_iid(i) as i64;
    if id == IID_smax || id == IID_smin || id == IID_umax || id == IID_umin {
        let s = sc_get_scev(i);
        let r = nr_try_min_max(i);
        return if r >= 0 && is_inst(r) { r } else { -1 }, s;
    }
    return -1, -1;
}

// RecursivelyDeleteTriviallyDeadInstructionsPermissive(DeadInsts, TLI, nullptr, SE->forgetValue)
fn nr_delete_dead(dead: i32[>..<]&) {
    var wl: i32[>..<] = [];
    for d in dead { if d >= 0 && !is_dead(d) && is_inst(d) && is_instruction_trivially_dead(d) { wl.push(d); } else { wl.push(-1); } }
    while wl.len > 0 {
        let i = wl.pop();
        if i < 0 || is_dead(i) { continue; }
        salvage_debug_info(i);
        sc_forget_value(i);
        for k in nops(i) {
            let ov = op(i, k);
            set_op(i, k, -1);
            if ov < 0 || !has_use_list(ov) || vals[ov].first_use >= 0 { continue; }
            if is_inst(ov) && is_instruction_trivially_dead(ov) { wl.push(ov); }
        }
        inst_erase_from_parent(i);
    }
}

// doOneIteration(F)
fn nr_do_one_iteration(fv: i32) -> bool {
    var changed = false;
    nr_seen_clear();
    var dead: i32[>..<] = [];
    // depth_first(DT): preorder of the dominator tree
    var stk: i32[>..<] = [];
    var nxt: i32[>..<] = [];
    let root = func_entry(fv);
    stk.push(root); nxt.push(dt_first_child(fv, DT_DOM, root));
    var visit = true;
    while stk.len > 0 {
        if visit {
            let bb = stk[stk.len - 1];
            var i = block_first(bb);
            while i >= 0 {
                let r, os = nr_try_reassociate(i);
                if r >= 0 {
                    changed = true;
                    rauw(i, r);
                    dead.push(i);
                    let ns = sc_get_scev(r);
                    nr_seen_push(ns, r);
                    if ns != os { nr_seen_push(os, r); }
                } else if os >= 0 {
                    nr_seen_push(os, i);
                }
                i = inst_next(i);
            }
        }
        let t = stk.len - 1;
        let c = nxt[t];
        if c >= 0 {
            nxt[t] = dt_next_sibling(DT_DOM, c);
            stk.push(c); nxt.push(dt_first_child(fv, DT_DOM, c));
            visit = true;
        } else {
            stk.pop(); nxt.pop();
            visit = false;
        }
    }
    nr_delete_dead(dead);
    return changed;
}

// NaryReassociatePass::run(F, AM)
fn nary_reassociate_run(fv: i32) -> u32 {
    nr_fn = fv;
    dt_get(fv, DT_DOM);
    scev_get(fv);
    tli_cur_fn = fv;
    local_have_tli = true;
    tti_init_function(fv, globs[glob_of(fv)].module);
    var changed = false;
    while true {
        let c = nr_do_one_iteration(fv);
        if c { changed = true; }
        if !c { break; }
    }
    if !changed { return PA_ALL; }
    return PA_CFG | ((1 as u32) << A_SCEV);
}
