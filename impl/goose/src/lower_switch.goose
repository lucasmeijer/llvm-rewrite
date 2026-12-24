// LowerSwitch: port of llvm/lib/Transforms/Utils/LowerSwitch.cpp (LowerSwitchPass::run, LowerSwitch,
// ProcessSwitchInst, Clusterify, SwitchConvert, NewLeafBlock, FixPhis, IsInRanges).
import std;
import ir;
import irutil;
import instinfo;
import gen_iids;
import apint;
import constrange;
import knownbits;
import lvi;
import pm;
import implied;
import cfgutil;
import analyses;
import simplifycfg;
import loopsimplify;
import clone_function;

struct LwCase { lo: i32, hi: i32, bb: i32 }     // CaseRange (ConstantInt value ids)
struct LwRange { lo: AP, hi: AP }               // IntRange

fn lw_ap(c: i32) -> AP { ci_ap(c) }
fn lw_cint(w: i64, a: AP) -> i32 { c_int_ap(ty_int(w), a) }

// IsInRanges(R, Ranges)
fn lw_is_in_ranges(r: LwRange, rs: LwRange[>..<]&) -> bool {
    // lower_bound by High.slt
    var lo: i64 = 0;
    var hi = rs.len;
    while lo < hi {
        let mid = (lo + hi) / 2;
        if ap_slt(rs[mid].hi, r.hi) { lo = mid + 1; } else { hi = mid; }
    }
    return lo != rs.len && ap_sle(rs[lo].lo, r.lo);
}

// FixPhis(SuccBB, OrigBB, NewBB, NumMergedCases)
fn lw_fix_phis(succ: i32, orig: i32, nb: i32, merged: AP) {
    var pn = block_first(succ);
    while pn >= 0 && iop(pn) == OP_PHI {
        let nx = inst_next(pn);
        let e = nops(pn);
        var idx: i64 = 0;
        var local = merged;
        while idx != e && nb >= 0 {
            if op_aux(pn, idx) == orig { phi_set_block(pn, idx, nb); break; }
            idx++;
        }
        if nb >= 0 { idx++; }
        var indices: i64[>..<] = [];
        while !ap_is_zero(local) && idx < e {
            if op_aux(pn, idx) == orig {
                indices.push(idx);
                local = ap_sub(local, ap_u64(1, local.w as i64));
            }
            idx++;
        }
        var k = indices.len;
        while k > 0 {
            k--;
            phi_remove_incoming(pn, indices[k]);
            if nops(pn) == 0 { rauw(pn, c_poison(vals[pn].ty)); inst_erase_from_parent(pn); break; }
        }
        pn = nx;
    }
}

fn lw_new_icmp_at_end(bb: i32, p: i64, a: i32, b: i32, name: const u8[:]) -> i32 {
    let c = create_inst(OP_ICMP, cmp_result_ty(vals[a].ty), [a, b]);
    insts[inst_of(c)].pred = p as u8;
    block_append_inst(bb, c);
    set_name(c, name);
    return c;
}

// NewLeafBlock(Leaf, Val, LowerBound, UpperBound, OrigBlock, Default)
fn lw_new_leaf_block(leaf: LwCase, v: i32, lb: i32, ub: i32, orig: i32, dflt: i32) -> i32 {
    let fv = block_func(orig);
    let nl = create_block_after(fv, orig, "LeafBlock");
    var comp: i32 = -1;
    if leaf.lo == leaf.hi {
        comp = lw_new_icmp_at_end(nl, P_EQ, v, leaf.lo, "SwitchLeaf");
    } else if leaf.lo == lb {
        comp = lw_new_icmp_at_end(nl, P_SLE, v, leaf.hi, "SwitchLeaf");
    } else if leaf.hi == ub {
        comp = lw_new_icmp_at_end(nl, P_SGE, v, leaf.lo, "SwitchLeaf");
    } else if ap_is_zero(lw_ap(leaf.lo)) {
        comp = lw_new_icmp_at_end(nl, P_ULE, v, leaf.hi, "SwitchLeaf");
    } else {
        let w = ty_bits(vals[v].ty);
        let neg = lw_cint(w, ap_neg(lw_ap(leaf.lo)));
        let add = create_inst(OP_ADD, vals[v].ty, [v, neg]);
        block_append_inst(nl, add);
        var nm: u8[>..] = [];
        nm.append(val_name(v));
        nm.append(".off");
        set_name(add, nm);
        let upper = lw_cint(w, ap_add(ap_neg(lw_ap(leaf.lo)), lw_ap(leaf.hi)));
        comp = lw_new_icmp_at_end(nl, P_ULE, add, upper, "SwitchLeaf");
    }
    let succ = leaf.bb;
    block_append_inst(nl, create_inst(OP_CONDBR, T_VOID, [comp, succ, dflt]));
    var pn = block_first(dflt);
    while pn >= 0 && iop(pn) == OP_PHI {
        phi_add_incoming(pn, phi_value_for_block(pn, orig), nl);
        pn = inst_next(pn);
    }
    pn = block_first(succ);
    while pn >= 0 && iop(pn) == OP_PHI {
        let nx = inst_next(pn);
        let range = ap_sub(lw_ap(leaf.hi), lw_ap(leaf.lo));
        var j = ap_zero(range.w as i64);
        var erased = false;
        while ap_ult(j, range) {
            phi_remove_incoming_block(pn, orig, true);
            if is_dead(pn) { erased = true; break; }
            j = ap_add(j, ap_u64(1, j.w as i64));
        }
        if !erased {
            let bi = phi_block_index(pn, orig);
            if bi < 0 { fatal("internal: LowerSwitch: switch didn't go to this successor"); }
            phi_set_block(pn, bi, nl);
        }
        pn = nx;
    }
    return nl;
}

// SwitchConvert(Begin, End, LowerBound, UpperBound, Val, Predecessor, OrigBlock, Default, UnreachableRanges)
recursive fn lw_switch_convert(cs: LwCase[>..<]&, b: i64, e: i64, lb: i32, ub: i32, v: i32, pred: i32, orig: i32,
                               dflt: i32, ur: LwRange[>..<]&) -> i32 {
    let size = e - b;
    if size == 1 {
        if cs[b].lo == lb && cs[b].hi == ub {
            lw_fix_phis(cs[b].bb, orig, pred, ap_sub(lw_ap(ub), lw_ap(lb)));
            return cs[b].bb;
        }
        return lw_new_leaf_block(cs[b], v, lb, ub, orig, dflt);
    }
    let mid = size / 2;
    let pivot = cs[b + mid];
    let w = ty_bits(vals[pivot.lo].ty);
    let nlb = pivot.lo;
    var nub = lw_cint(w, ap_sub(lw_ap(nlb), ap_u64(1, w)));
    if ur.len > 0 {
        let glo = ap_add(lw_ap(cs[b + mid - 1].hi), ap_u64(1, w));
        let ghi = ap_sub(lw_ap(nlb), ap_u64(1, w));
        let gap = LwRange { lo: glo, hi: ghi };
        if ap_sge(ghi, glo) && lw_is_in_ranges(gap, ur) { nub = cs[b + mid - 1].hi; }
    }
    // BasicBlock::Create("NodeBlock") without a parent: the halves get it as their Predecessor; it joins the function
    // (after OrigBlock) and gets its name, and the Pivot compare its own, only after both halves are built.
    let fv = block_func(orig);
    let nn = create_block_after(fv, func_last_block(fv), "");
    let lbr = lw_switch_convert(cs, b, b + mid, lb, nub, v, nn, orig, dflt, ur);
    let rbr = lw_switch_convert(cs, b + mid, e, nlb, ub, v, nn, orig, dflt, ur);
    let after = block_next(orig);
    if after != nn {
        if after >= 0 { block_move_before(nn, after); } else { fatal("internal: LowerSwitch: OrigBlock is the last block"); }
    }
    set_name(nn, "NodeBlock");
    let comp = lw_new_icmp_at_end(nn, P_SLT, v, pivot.lo, "Pivot");
    block_append_inst(nn, create_inst(OP_CONDBR, T_VOID, [comp, lbr, rbr]));
    return nn;
}

// Clusterify(Cases, SI)
fn lw_clusterify(cs: LwCase[>..<]&, si: i32) -> i64 {
    var nsimple: i64 = 0;
    let dflt = op(si, 1);
    let nc = (nops(si) - 2) / 2;
    for k in nc {
        let cv = op(si, 2 + 2 * k);
        let cb = op(si, 3 + 2 * k);
        if cb == dflt { continue; }
        cs.push(LwCase { lo: cv, hi: cv, bb: cb });
        nsimple++;
    }
    // llvm::sort(Cases, CaseCmp): the values are distinct, so any sort gives this order
    for i in 1..cs.len {
        var j = i;
        while j > 0 && ap_slt(lw_ap(cs[j].lo), lw_ap(cs[j - 1].hi)) {
            let t = cs[j]; cs[j] = cs[j - 1]; cs[j - 1] = t;
            j--;
        }
    }
    if cs.len >= 2 {
        var i: i64 = 0;
        for j in 1..cs.len {
            let nv = lw_ap(cs[j].lo);
            let cv = lw_ap(cs[i].hi);
            if ap_eq(nv, ap_add(cv, ap_u64(1, cv.w as i64))) && cs[i].bb == cs[j].bb {
                cs[i].hi = cs[j].hi;
            } else {
                i++;
                if i != j { cs[i] = cs[j]; }
            }
        }
        cs.resize(i + 1);
    }
    return nsimple;
}

fn lw_br_at_end(bb: i32, to: i32) { block_append_inst(bb, create_inst(OP_BR, T_VOID, [to])); }
fn lw_pred_empty(bb: i32) -> bool { pred_count(bb) == 0 }

// SwitchInst::defaultDestUnreachable: the default's getFirstNonPHIOrDbg() (which skips llvm.pseudoprobe calls) is
// `unreachable`
fn lw_default_unreachable(si: i32) -> bool {
    let d = op(si, 1);
    var i = block_first(d);
    while i >= 0 && (iop(i) == OP_PHI || inst_iid(i) == IID_pseudoprobe) { i = inst_next(i); }
    return i >= 0 && iop(i) == OP_UNREACHABLE;
}

// ProcessSwitchInst(SI, DeleteList, AC, LVI)
fn lw_process_switch(si: i32, del: i32[>..<]&) {
    let orig = inst_parent(si);
    let fv = block_func(orig);
    var v = op(si, 0);
    var dflt = op(si, 1);
    if (orig != func_entry(fv) && lw_pred_empty(orig)) || single_pred(orig) == orig {
        lw_del_insert(del, orig);
        return;
    }
    var cs: LwCase[>..<] = [];
    let nsimple = lw_clusterify(cs, si);
    let w = ty_bits(vals[v].ty);
    let uzero = ap_zero(w + 1);
    let umax = ap_ones(w);
    if cs.len == 0 {
        lw_br_at_end(orig, dflt);
        lw_fix_phis(dflt, orig, orig, umax);
        inst_erase_from_parent(si);
        return;
    }
    var lb: i32 = -1;
    var ub: i32 = -1;
    var dflt_unreach = false;
    if lw_default_unreachable(si) {
        lb = cs[0].lo;
        ub = cs[cs.len - 1].hi;
        dflt_unreach = true;
    } else {
        kb_cxt = si;
        let known = kb_compute_all(v, 0);
        kb_cxt = -1;
        let kr = rg_from_kb(known, false);
        let lr = lvi_get_constant_range(v, si, false);
        let vr = rg_intersect(kr, lr);
        let low = lw_ap(cs[0].lo);
        let high = lw_ap(cs[cs.len - 1].hi);
        let smin_v = rg_smin(vr);
        let smax_v = rg_smax(vr);
        let mn = if ap_slt(smin_v, low) { smin_v } else { low };
        let mx = if ap_sgt(smax_v, high) { smax_v } else { high };
        lb = lw_cint(w, mn);
        ub = lw_cint(w, mx);
        dflt_unreach = ap_eq(ap_add(mn, ap_u64((nsimple - 1) as u64, w)), mx);
    }
    var ur: LwRange[>..<] = [];
    if dflt_unreach {
        var pop_bb: i32[>..<] = [];
        var pop_n: AP[>..<] = [];
        var maxpop = uzero;
        var popsucc: i32 = -1;
        let smaxv = ap_sub(ap_one_bit(w, w - 1), ap_u64(1, w));   // APInt::getSignedMaxValue
        let sminv = ap_one_bit(w, w - 1);
        ur.push(LwRange { lo: sminv, hi: smaxv });
        for c in cs {
            let low = lw_ap(c.lo);
            let high = lw_ap(c.hi);
            let last = ur.len - 1;
            if ap_eq(ur[last].lo, low) { ur.pop(); }
            else { ur[last].hi = ap_sub(low, ap_u64(1, w)); }
            if !ap_eq(high, smaxv) { ur.push(LwRange { lo: ap_add(high, ap_u64(1, w)), hi: smaxv }); }
            let n = ap_add(ap_sub(ap_sext(high, w + 1), ap_sext(low, w + 1)), ap_u64(1, w + 1));
            var pi: i64 = -1;
            for k in pop_bb.len { if pop_bb[k] == c.bb { pi = k; } }
            if pi < 0 { pop_bb.push(c.bb); pop_n.push(uzero); pi = pop_bb.len - 1; }
            pop_n[pi] = ap_add(pop_n[pi], n);
            if ap_ugt(pop_n[pi], maxpop) { maxpop = pop_n[pi]; popsucc = c.bb; }
        }
        let nc = (nops(si) - 2) / 2;
        let ndefault = nc + 1 - nsimple;
        for k in ndefault { block_remove_predecessor(dflt, orig, false); }
        dflt = popsucc;
        var kept: LwCase[>..<] = [];
        for c in cs { if c.bb != popsucc { kept.push(c); } }
        cs.clear();
        for c in kept { cs.push(c); }
        if cs.len == 0 {
            lw_br_at_end(orig, dflt);
            inst_erase_from_parent(si);
            if !ap_is_zero(maxpop) {
                var i = uzero;
                let lim = ap_sub(maxpop, ap_u64(1, w + 1));
                while ap_ult(i, lim) {
                    block_remove_predecessor(popsucc, orig, false);
                    i = ap_add(i, ap_u64(1, w + 1));
                }
            }
            return;
        }
        v = op(si, 0);   // removePredecessor may have replaced the condition
    }
    let sb = lw_switch_convert(cs, 0, cs.len, lb, ub, v, orig, orig, dflt, ur);
    if sb != dflt { lw_fix_phis(dflt, orig, -1, umax); }
    lw_br_at_end(orig, sb);
    let old_default = op(si, 1);
    inst_erase_from_parent(si);
    if lw_pred_empty(old_default) { lw_del_insert(del, old_default); }
}

fn lw_del_insert(del: i32[>..<]&, bb: i32) { for x in del { if x == bb { return; } } del.push(bb); }

// LowerSwitchPass::run
fn lower_switch_run(fv: i32) -> u32 {
    lvi_get(fv);
    var changed = false;
    var del: i32[>..<] = [];
    var cur = func_first_block(fv);
    while cur >= 0 {
        let nx = block_next(cur);
        var skip = false;
        for x in del { if x == cur { skip = true; } }
        if !skip {
            let t = block_terminator(cur);
            if t >= 0 && iop(t) == OP_SWITCH {
                changed = true;
                lw_process_switch(t, del);
            }
        }
        cur = nx;
    }
    // for (BasicBlock *BB : DeleteList) iterates a SmallPtrSet: with several blocks the order is the pointers'.
    // Deleting dead blocks is order-independent unless one of them is a successor of another.
    for a in del {
        for b in del {
            if a == b { continue; }
            let t = block_terminator(a);
            if t >= 0 { for k in term_nsucc(t) { if term_succ(t, k) == b { fatal("LowerSwitch: deleting dead blocks that branch to each other (SmallPtrSet order) is not ported yet"); } } }
        }
    }
    for bb in del { cu_delete_dead_block(bb); }
    if !changed { return PA_ALL; }
    return PA_NONE;
}
