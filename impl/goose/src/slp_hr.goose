// SLPVectorizer: HorizontalReduction matching. Port of llvm/lib/Transforms/Vectorize/SLPVectorizer.cpp's
// HorizontalReduction (lines 29003-30400): isCmpSelMinMax, isBoolLogicOp, isVectorizable, getRdxOperand, getRdxKind,
// getFirstOperandIndex, getNumberOfOperands, hasRequiredNumberOfUses, initReductionOps, addReductionOps,
// isGoodForReduction, optimizeReducedVals, matchOrderedReduction, matchAssociativeReduction (with
// generateKeySubkey and its loads subkey generator), tryToReduce, getReductionCost, createOp, createSingleOp, both
// emitReduction, emitScaleForReusedOps, emitReusedOps, and BoUpSLP's getRootNodeTypeWithNoCast, getReductionType,
// isTreeNotExtendable. tryToReduceOrdered fails loudly.
//
// The keys of generateKeySubkey are LLVM hash_codes, of which only equality matters: they are reproduced as 64-bit
// mixes of the same components (hash_value of an integer, of a pointer, hash_combine), so equal inputs give equal
// keys.
import std;
import ir;
import irutil;
import calls;
import instinfo;
import gen_iids;
import pm;
import flags;
import vt;
import laa;
import cfgutil;
import tti;
import tti_x86;
import tti_vec;
import slp_util;
import slp_keys;
import slp_pipeline;
import slp_minbw;
import slp_tree;
import slp_ops;
import slp_loads;
import slp_build;
import slp_stores;
import iv_descriptors;
import wvh;
import poison;
import vecutils;
import vector_combine;
import vplan_execute;
import constfold;
import slp_reorder;
import slp_transform;
import slp_treecost;
import slp_entrycost;
import slp_bvcost;
import slp_vec;
import datalayout;

// RecurKind: iv_descriptors.goose's RK_* (RecurrenceDescriptor's enum)
// ReductionOrdering
let RO_UNORDERED: i64 = 0;
let RO_ORDERED: i64 = 1;
let RO_NONE: i64 = 2;

fn hr_is_cmp_sel_minmax(i: i32) -> bool { is_inst_op(i, OP_SELECT) && slp_is_cmp(op(i, 0)) && rk_is_minmax(hr_rdx_kind(i)) }
fn hr_first_operand_index(i: i32) -> i64 { if hr_is_cmp_sel_minmax(i) { 1 } else { 0 } }
fn hr_number_of_operands(i: i32) -> i64 { if hr_is_cmp_sel_minmax(i) { 3 } else { 2 } }
fn hr_rdx_operand(i: i32, idx: i64) -> i32 {
    if hr_rdx_kind(i) == RK_OR && is_inst_op(i, OP_SELECT) && idx == 1 { return op(i, 2); }
    return op(i, idx);
}
// Instruction::isAssociative (Instruction.cpp 1390; IntrinsicInst::isAssociative for intrinsics)
fn hr_is_associative(i: i32) -> bool {
    let id = inst_iid(i);
    if id != 0 { return id == IID_smax || id == IID_smin || id == IID_umax || id == IID_umin; }
    let o = iop(i);
    if o == OP_ADD || o == OP_MUL || o == OP_AND || o == OP_OR || o == OP_XOR { return true; }
    let f = insts[inst_of(i)].fmf;
    if o == OP_FMUL { return (f & FMF_REASSOC) != 0; }
    if o == OP_FADD { return (f & FMF_REASSOC) != 0 && (f & FMF_NSZ) != 0; }
    return false;
}
// isVectorizable(Kind, I, TwoElementReduction)
fn hr_is_vectorizable(k: i32, i: i32, two: bool) -> i64 {
    if k == RK_NONE { return RO_NONE; }
    if rk_is_int_minmax(k) || hr_is_bool_logic_op(i) { return RO_UNORDERED; }
    if two { return RO_UNORDERED; }
    if k == RK_FMAX || k == RK_FMIN { return if (insts[inst_of(i)].fmf & FMF_NNAN) != 0 { RO_UNORDERED } else { RO_ORDERED }; }
    if k == RK_FMAXIMUM || k == RK_FMINIMUM { return RO_UNORDERED; }
    if hr_is_associative(i) { return RO_UNORDERED; }
    return if slp_is_commutative(i) { RO_ORDERED } else { RO_NONE };
}
fn hr_has_required_uses(cmpsel: bool, i: i32) -> bool {
    if cmpsel {
        if is_inst_op(i, OP_SELECT) { return slp_num_uses(i) == 2 && slp_has_one_use(op(i, 0)); }
        return slp_num_uses(i) == 2;
    }
    return slp_has_one_use(i);
}
fn hr_is_good_for_reduction(data: const i32[:]) -> bool {
    let i = data[0];
    return data.len > 1 || slp_is_constant(i) || (is_inst(i) && iop(i) != OP_LOAD && slp_valid_for_alternation(iop(i)));
}

// ---------------------------------------------------------------- the reduction being matched
var hr_rk: i64 = RO_NONE;
var hr_kind: i32 = RK_NONE;
var hr_root: i32 = -1;
var hr_limit: i64 = 4;
var hr_ops0: i32[>..<];          // ReductionOps[0]
var hr_ops1: i32[>..<];          // ReductionOps[1] (cmp + select min/max)
var hr_nops_lists: i64 = 0;
var hr_rv: i32[>..<];            // ReducedVals: groups of values (runs)
var hr_rv_at: i64[>..<];
var hr_rv_n: i64[>..<];
let SH_HR_R2O: i64 = 23;         // ReducedValsToOps: (value, 0) -> head, (value, 1) -> tail of a list in hr_r2o
let SH_HR_OPS: i64 = 24;         // the Operands set of matchAssociativeReduction
let SH_HR_VIS: i64 = 25;

fn hr_reset() {
    hr_ops0.clear(); hr_ops1.clear(); hr_nops_lists = 0;
    hr_rv.clear(); hr_rv_at.clear(); hr_rv_n.clear();
    sh_clear(SH_HR_R2O);
    hr_r2o.clear();
}
fn hr_init_reduction_ops(i: i32) { hr_ops0.clear(); hr_ops1.clear(); hr_nops_lists = if hr_is_cmp_sel_minmax(i) { 2 } else { 1 }; }
fn hr_add_reduction_ops(i: i32) {
    if hr_is_cmp_sel_minmax(i) { hr_ops0.push(op(i, 0)); hr_ops1.push(i); } else { hr_ops0.push(i); }
}
var hr_r2o: SLk[>..<];           // ReducedValsToOps' lists (x = the reduction op)
// ReducedValsToOps[V].push_back(I)
fn hr_r2o_add(v: i32, i: i32) {
    let n = hr_r2o.len as i32;
    hr_r2o.push(SLk { x: i, next: -1 });
    let t = sh_get(SH_HR_R2O, v as i64, 1, -1);
    if t < 0 { sh_set(SH_HR_R2O, v as i64, 0, n as i64); } else { hr_r2o[t].next = n; }
    sh_set(SH_HR_R2O, v as i64, 1, n as i64);
}
fn hr_r2o_head(v: i32) -> i32 { sh_get(SH_HR_R2O, v as i64, 0, -1) as i32 }
fn hr_r2o_has(v: i32) -> bool { hr_r2o_head(v) >= 0 }
fn hr_r2o_front(v: i32) -> i32 { hr_r2o[hr_r2o_head(v)].x }
fn hr_r2o_size(v: i32) -> i64 { var n: i64 = 0; var c = hr_r2o_head(v); while c >= 0 { n++; c = hr_r2o[c].next; } return n; }
fn hr_r2o_list(v: i32, out: i32[>..<]&) { out.clear(); var c = hr_r2o_head(v); while c >= 0 { out.push(hr_r2o[c].x); c = hr_r2o[c].next; } }
fn hr_mark_analyzed_roots() {
    for x in hr_ops0 { sh_add(SH_ANRR, x as i64, 0); }
    for x in hr_ops1 { sh_add(SH_ANRR, x as i64, 0); }
}
fn hr_group(g: i64) -> const i32[:] { let a = hr_rv_at[g]; return hr_rv[a..a + hr_rv_n[g]]; }
fn hr_new_group() { hr_rv_at.push(hr_rv.len); hr_rv_n.push(0); }
fn hr_group_push(v: i32) {
    let g = hr_rv_n.len - 1;
    if hr_rv_at[g] + hr_rv_n[g] != hr_rv.len {
        // move the last group to the end of the pool
        let a = hr_rv_at[g];
        let n = hr_rv_n[g];
        let na = hr_rv.len;
        for k in n { hr_rv.push(hr_rv[a + k]); }
        hr_rv_at[g] = na;
    }
    hr_rv.push(v);
    hr_rv_n[g] += 1;
}


// ---------------------------------------------------------------- matching
// matchOrderedReduction(R, Root, MatchLHS)
fn hr_match_ordered(root: i32, match_lhs: bool) -> bool {
    hr_reset();
    hr_kind = hr_rdx_kind(root);
    if hr_kind != RK_FADD { return false; }
    if hr_is_vectorizable(hr_kind, root, false) != RO_ORDERED { return false; }
    if hr_is_cmp_sel_minmax(root) || hr_is_bool_logic_op(root) { return false; }
    let ty: i32 = vals[root].ty;
    if !slp_is_valid_element_type(ty) || ty_kind(ty) == TK_PTR { return false; }
    hr_rk = RO_ORDERED;
    hr_root = root;
    let bb = inst_parent(root);
    let first = hr_first_operand_index(root);
    let chain_idx = if match_lhs { first } else { first + 1 };
    let leaf_idx = if match_lhs { first + 1 } else { first };
    hr_init_reduction_ops(root);
    hr_new_group();
    sh_clear(SH_HR_VIS);
    var tn = root;
    var depth: i64 = 0;
    var complete = false;
    let rmd = flag_int("slp-recursion-max-depth", 12);
    while tn >= 0 {
        if depth > rmd { break; }
        depth++;
        if hr_rv_n[0] >= 1024 { break; }
        if !sh_add(SH_HR_VIS, tn as i64, 0) { break; }
        if hr_rdx_kind(tn) != hr_kind { break; }
        if inst_parent(tn) != bb { break; }
        hr_add_reduction_ops(tn);
        let leaf = hr_rdx_operand(tn, leaf_idx);
        let chain = hr_rdx_operand(tn, chain_idx);
        hr_r2o_add(leaf, tn);
        hr_r2o_add(chain, tn);
        hr_group_push(leaf);
        if !is_inst(chain) || hr_rdx_kind(chain) != hr_kind || !hr_has_required_uses(false, chain) {
            hr_group_push(chain);
            complete = true;
            break;
        }
        tn = chain;
    }
    if !complete || hr_rv_n[0] < hr_limit {
        hr_mark_analyzed_roots();
        hr_reset();
        return false;
    }
    // the leaves were collected outer-to-inner: reverse to the accumulation order
    let at = hr_rv_at[0];
    let n = hr_rv_n[0];
    for k in n / 2 { let t = hr_rv[at + k]; hr_rv[at + k] = hr_rv[at + n - 1 - k]; hr_rv[at + n - 1 - k] = t; }
    return true;
}
// matchAssociativeReduction(R, Root, SE, DT, DL, TTI, TLI)
fn hr_match_associative(root: i32) -> bool {
    hr_reset();
    hr_kind = hr_rdx_kind(root);
    hr_rk = hr_is_vectorizable(hr_kind, root, false);
    if hr_rk == RO_NONE { return false; }
    let ty: i32 = vals[root].ty;
    if !slp_is_valid_element_type(ty) || ty_kind(ty) == TK_PTR { return false; }
    if is_inst_op(root, OP_SELECT) && !slp_has_one_use(op(root, 0)) { hr_rk = RO_ORDERED; }
    hr_root = root;
    let bb = inst_parent(root);
    let cmpsel = hr_is_cmp_sel_minmax(root);
    let rmd = flag_int("slp-recursion-max-depth", 12);
    var wl_i: i32[>..<] = [];
    var wl_l: i64[>..<] = [];
    wl_i.push(root); wl_l.push(0);
    sh_clear(SH_HR_OPS);
    var por_i: i32[>..<] = [];
    var por_l: i64[>..<] = [];
    hr_init_reduction_ops(root);
    hr_lm_key.clear(); hr_lm_ptr.clear(); hr_lm_li.clear(); hr_lk_used.clear();
    var cands: i32[>..<] = [];
    var adjusted = false;
    sh_clear(SH_HR_VIS);
    while wl_i.len > 0 {
        let tn = wl_i.pop();
        let level = wl_l.pop();
        if !sh_add(SH_HR_VIS, tn as i64, 0) { continue; }
        var prv: i32[>..<] = [];
        var pro: i32[>..<] = [];
        // CheckOperands(TreeN, PossibleRedVals, PossibleReductionOps, Level)
        var i = hr_number_of_operands(tn);
        let fo = hr_first_operand_index(tn);
        while i > fo {
            i--;
            let ev = hr_rdx_operand(tn, i);
            hr_r2o_add(ev, tn);
            let ei = is_inst(ev);
            var is_rv = !ei || level > rmd || hr_rdx_kind(ev) != hr_kind || cmpsel != hr_is_cmp_sel_minmax(ev);
            var crk = if is_rv { RO_NONE } else { hr_is_vectorizable(hr_kind, ev, false) };
            if !is_rv && crk == RO_UNORDERED && hr_rk == RO_UNORDERED && !hr_has_required_uses(cmpsel, ev) {
                is_rv = true;
                crk = RO_NONE;
                if prv.len < hr_limit && !sh_has(SH_HR_OPS, ev as i64, 0) { por_i.push(ev); por_l.push(level); }
            }
            var all_const_ops = false;
            if ei && sh_has(SH_ANRR, ev as i64, 0) {
                all_const_ops = true;
                for k in nops(ev) { if !is_constant(op(ev, k)) { all_const_ops = false; break; } }
            }
            if crk == RO_NONE || (ei && sh_has(SH_HR_OPS, ev as i64, 0)) || all_const_ops {
                prv.push(ev);
                if ei && !hr_is_cmp_sel_minmax(ev) { for k in nops(ev) { sh_add(SH_HR_OPS, op(ev, k) as i64, 0); } }
                continue;
            }
            if crk == RO_ORDERED { hr_rk = RO_ORDERED; }
            pro.push(ev);
        }
        hr_add_reduction_ops(tn);
        for x in prv { cands.push(x); }
        var k = pro.len;
        while k > 0 { k--; let x = pro[k]; wl_i.push(x); wl_l.push(if inst_parent(x) == bb { 0 } else { level + 1 }); }
        if wl_i.len == 0 && cands.len < hr_limit && por_i.len > 0 && hr_rk == RO_UNORDERED {
            hr_rk = RO_ORDERED;
            adjusted = true;
            var kept: i32[>..<] = [];
            for v in cands {
                var drop_ = false;
                if is_inst(v) { for x in por_i { if x == v { drop_ = true; break; } } }
                if !drop_ { kept.push(v); }
            }
            cands.clear();
            for v in kept { cands.push(v); }
            for j in por_i.len { wl_i.push(por_i[j]); wl_l.push(por_l[j]); }
            por_i.clear(); por_l.clear();
        }
    }
    if cands.len > 1024 && adjusted && ty_is_int(ty_scalar(vals[cands[0]].ty)) { return false; }
    // PossibleReducedVals: MapVector<Key, MapVector<SubKey, MapVector<Value *, count>>>
    var k1: u64[>..<] = [];
    var k2_k1: i64[>..<] = [];
    var k2: u64[>..<] = [];
    var v_k2: i64[>..<] = [];
    var vv: i32[>..<] = [];
    var vc: i64[>..<] = [];
    for v in cands {
        if hr_rk == RO_ORDERED && !is_inst(v) { continue; }
        let key, sub = hr_key_subkey(v, false);
        var a: i64 = -1;
        for j in k1.len { if k1[j] == key { a = j; break; } }
        if a < 0 { a = k1.len; k1.push(key); }
        var b: i64 = -1;
        for j in k2.len { if k2_k1[j] == a && k2[j] == sub { b = j; break; } }
        if b < 0 { b = k2.len; k2.push(sub); k2_k1.push(a); }
        var c: i64 = -1;
        for j in vv.len { if v_k2[j] == b && vv[j] == v { c = j; break; } }
        if c < 0 { c = vv.len; vv.push(v); v_k2.push(b); vc.push(0); }
        vc[c] += 1;
    }
    for a in k1.len {
        // PossibleRedValsVect: one list per subkey, values repeated by their counts (stable by count)
        var lists_at: i64[>..<] = [];
        var lists_n: i64[>..<] = [];
        var pool: i32[>..<] = [];
        for b in k2.len {
            if k2_k1[b] != a { continue; }
            var ids: i64[>..<] = [];
            for c in vv.len { if v_k2[c] == b { ids.push(c); } }
            for x in 1..ids.len {
                var j = x;
                while j > 0 && vc[ids[j]] < vc[ids[j - 1]] { let t = ids[j]; ids[j] = ids[j - 1]; ids[j - 1] = t; j--; }
            }
            lists_at.push(pool.len);
            let st = pool.len;
            for c in ids { for r in vc[c] { pool.push(vv[c]); } }
            lists_n.push(pool.len - st);
        }
        var ord: i64[>..<] = [];
        for x in lists_at.len { ord.push(x); }
        for x in 1..ord.len {
            var j = x;
            while j > 0 && lists_n[ord[j]] > lists_n[ord[j - 1]] { let t = ord[j]; ord[j] = ord[j - 1]; ord[j - 1] = t; j--; }
        }
        var first = true;
        for li in ord {
            let data = pool[lists_at[li]..lists_at[li] + lists_n[li]];
            if first {
                first = false;
                hr_new_group();
            } else if !hr_is_good_for_reduction(data) {
                let ld = is_inst_op(data[0], OP_LOAD);
                let lastg = hr_group(hr_rv_n.len - 1);
                let lld = lastg.len > 0 && is_inst_op(lastg[0], OP_LOAD);
                if !ld || !lld || get_underlying_object(op(data[0], 0), 10) != get_underlying_object(op(lastg[0], 0), 10) { hr_new_group(); }
            }
            var r = data.len;
            while r > 0 { r--; hr_group_push(data[r]); }
        }
    }
    hr_optimize_reduced_vals();
    // stable_sort(ReducedVals) by size, larger first
    var gord: i64[>..<] = [];
    for g in hr_rv_n.len { gord.push(g); }
    for x in 1..gord.len {
        var j = x;
        while j > 0 && hr_rv_n[gord[j]] > hr_rv_n[gord[j - 1]] { let t = gord[j]; gord[j] = gord[j - 1]; gord[j - 1] = t; j--; }
    }
    var na: i64[>..<] = [];
    var nn: i64[>..<] = [];
    for g in gord { na.push(hr_rv_at[g]); nn.push(hr_rv_n[g]); }
    hr_rv_at.clear(); hr_rv_n.clear();
    for g in na.len { hr_rv_at.push(na[g]); hr_rv_n.push(nn[g]); }
    return true;
}
// optimizeReducedVals(R, DT, DL, TTI, TLI)
fn hr_optimize_reduced_vals() {
    var zext_idx: i64 = -1;
    var sel_idx: i64 = -1;
    for g in hr_rv_n.len {
        let f = hr_group(g)[0];
        if !is_inst(f) { continue; }
        if iop(f) == OP_ZEXT && zext_idx < 0 { zext_idx = g; }
        if iop(f) == OP_SELECT && sel_idx < 0 { sel_idx = g; }
    }
    if zext_idx >= 0 && sel_idx >= 0 {
        let z = hr_group(zext_idx)[0];
        if ty_is_int(vals[op(z, 0)].ty) && ty_bits(vals[op(z, 0)].ty) == 1 && vals[z].ty as i32 == vals[hr_group(sel_idx)[0]].ty as i32 {
            // ReducedVals[ZExtIdx].append(ReducedVals[SelectIdx]); erase SelectIdx
            var tmp: i32[>..<] = [];
            for v in hr_group(zext_idx) { tmp.push(v); }
            for v in hr_group(sel_idx) { tmp.push(v); }
            let at = hr_rv.len;
            for v in tmp { hr_rv.push(v); }
            hr_rv_at[zext_idx] = at;
            hr_rv_n[zext_idx] = tmp.len;
            hr_rv_at.remove_at(sel_idx);
            hr_rv_n.remove_at(sel_idx);
        }
    }
    if hr_rv_n.len == 2 && (hr_rv_n[0] == 1 || hr_rv_n[1] == 1) {
        var ops: i32[>..<] = [];
        for v in hr_group(0) { ops.push(v); }
        for v in hr_group(1) { ops.push(v); }
        let s = slp_build_instructions_state(ops, true, true);
        if sis_valid(s) && s.copy && sis_opcode(s) == OP_SHL {
            if hr_rv_n[1] == 1 && hr_rv_n[0] != 1 {
                let ta = hr_rv_at[0]; let tn = hr_rv_n[0];
                hr_rv_at[0] = hr_rv_at[1]; hr_rv_n[0] = hr_rv_n[1];
                hr_rv_at[1] = ta; hr_rv_n[1] = tn;
            }
            var back: i32[>..<] = [];
            for v in hr_group(1) { back.push(v); }
            fn shl_c(v: i32) -> i64 { if is_inst_op(v, OP_SHL) && is_cint(op(v, 1)) { return cint_lo(op(v, 1)) as i64; } return -1; }
            for x in 1..back.len {
                var j = x;
                while j > 0 {
                    let c1 = shl_c(back[j]);
                    let c2 = shl_c(back[j - 1]);
                    let less = c1 >= 0 && (c2 < 0 || c1 < c2);
                    if !less { break; }
                    let t = back[j]; back[j] = back[j - 1]; back[j - 1] = t;
                    j--;
                }
            }
            var tmp: i32[>..<] = [];
            for v in hr_group(0) { tmp.push(v); }
            for v in back { tmp.push(v); }
            let at = hr_rv.len;
            for v in tmp { hr_rv.push(v); }
            hr_rv_at[0] = at;
            hr_rv_n[0] = tmp.len;
            hr_rv_at.pop();
            hr_rv_n.pop();
        }
    }
}

// ---------------------------------------------------------------- tryToReduce (up to the trees)
fn hr_any_gathered_in_ignore_list() -> bool {
    for x in hr_ops0 { if slp_is_gathered(x) { return true; } }
    for x in hr_ops1 { if slp_is_gathered(x) { return true; } }
    return false;
}
// ---------------------------------------------------------------- tryToReduce: the IRBuilder<TargetFolder> of the
// HorizontalReduction (its own insert point, debug location and FastMathFlags; BoUpSLP's builder is vcb_* too, so
// the state is swapped around vectorizeTree)
var hrb_fmf: u8 = 0;
fn hrb_fp(v: i32) -> i32 { if is_inst(v) && is_fp_math_operator(v) { insts[inst_of(v)].fmf = hrb_fmf; } return v; }
let SH_HR_TRK: i64 = 57;         // TrackedVals: value -> WeakTrackingVH
let SH_HR_VV: i64 = 58;          // VectorizedVals: value -> 1 + count
let SH_HR_REQ: i64 = 59;         // RequiredExtract
let SH_HR_EXT: i64 = 60;         // LocalExternallyUsedValues
let SH_HR_SEEN: i64 = 61;        // the Visited sets of tryToReduce
let SH_HR_IGN: i64 = 62;         // IgnoreList
fn hr_tracked(v: i32) -> i32 { wvh_get(sh_get(SH_HR_TRK, v as i64, 0, -1) as i32) }
fn hr_tracked_has(v: i32) -> bool { sh_has(SH_HR_TRK, v as i64, 0) }
fn hr_vv_lookup(v: i32) -> i64 { let c = sh_get(SH_HR_VV, v as i64, 0, 0); if c > 0 { c - 1 } else { 0 } }
fn hr_vv_try_emplace(v: i32, n: i64) { if !sh_has(SH_HR_VV, v as i64, 0) { sh_set(SH_HR_VV, v as i64, 0, n + 1); } }
fn hr_vv_inc(v: i32) { sh_set(SH_HR_VV, v as i64, 0, hr_vv_lookup(v) + 2); }
// VectorValuesAndScales
var hr_vvas_h: i32[>..<];
var hr_vvas_scale: i64[>..<];
var hr_vvas_signed: bool[>..<];
var hr_vvas_intree: bool[>..<];
fn hr_vvas_vals(out: i32[>..<]&) { out.clear(); for h in hr_vvas_h { out.push(wvh_get(h)); } }

// getMinMaxReductionIntrinsicOp(RK)
fn hr_minmax_intrinsic(k: i32) -> i64 {
    if k == RK_SMAX { return IID_smax; }
    if k == RK_SMIN { return IID_smin; }
    if k == RK_UMAX { return IID_umax; }
    if k == RK_UMIN { return IID_umin; }
    if k == RK_FMAX { return IID_maxnum; }
    if k == RK_FMIN { return IID_minnum; }
    if k == RK_FMAXIMUM { return IID_maximum; }
    if k == RK_FMINIMUM { return IID_minimum; }
    if k == RK_FMAXIMUMNUM { return IID_maximumnum; }
    if k == RK_FMINIMUMNUM { return IID_minimumnum; }
    fatal("internal: SLP: unexpected min/max recurrence kind");
    return 0;
}
// getMinMaxReductionPredicate(RK)
fn hr_minmax_predicate(k: i32) -> i64 {
    if k == RK_SMAX { return P_SGT; }
    if k == RK_SMIN { return P_SLT; }
    if k == RK_UMAX { return P_UGT; }
    return P_ULT;
}
fn hr_select_named(c: i32, t: i32, f: i32, name: const u8[:]) -> i32 {
    let s = slp_create_select_unknown_profile(c, t, f);
    if is_inst_op(s, OP_SELECT) && name.len > 0 { set_name(s, name); }
    return hrb_fp(s);
}
// createOp(Builder, Kind, LHS, RHS, Name, UseSelect)
fn hr_create_op_raw(k: i32, l: i32, r: i32, name: const u8[:], use_select: bool) -> i32 {
    let ty: i32 = vals[l].ty;
    if k == RK_OR {
        if use_select && ty == cmp_result_ty(ty) { return hr_select_named(l, c_all_ones(cmp_result_ty(ty)), r, name); }
        return hrb_fp(vcb_binop(OP_OR, l, r, name, 0));
    }
    if k == RK_AND {
        if use_select && ty == cmp_result_ty(ty) { return hr_select_named(l, r, c_null(cmp_result_ty(ty)), name); }
        return hrb_fp(vcb_binop(OP_AND, l, r, name, 0));
    }
    if k == RK_ADD || k == RK_MUL || k == RK_XOR || k == RK_FADD || k == RK_FMUL {
        return hrb_fp(vcb_binop(rk_opcode(k), l, r, name, 0));
    }
    if rk_is_int_minmax(k) && use_select {
        let c = vcb_cmp(hr_minmax_predicate(k), l, r, name);
        return hr_select_named(c, l, r, name);
    }
    if rk_is_minmax(k) { return hrb_fp(vcb_intrinsic(hr_minmax_intrinsic(k), [ty], [l, r], hrb_fmf, "")); }
    fatal("internal: SLP: Unknown reduction operation.");
    return -1;
}
// createOp(Builder, RdxKind, LHS, RHS, Name, ReductionOps): the IR flags of ReductionOps, without nuw/nsw
fn hr_create_op(l: i32, r: i32, name: const u8[:]) -> i32 {
    var use_select = hr_nops_lists == 2;
    if hr_nops_lists == 1 { for x in hr_ops0 { if is_inst_op(x, OP_SELECT) { use_select = true; break; } } }
    let o = hr_create_op_raw(hr_kind, l, r, name, use_select);
    if rk_is_int_minmax(hr_kind) && is_inst_op(o, OP_SELECT) {
        vu_propagate_ir_flags(op(o, 0), hr_ops0, -1, false);
        vu_propagate_ir_flags(o, hr_ops1, -1, false);
        return o;
    }
    vu_propagate_ir_flags(o, hr_ops0, -1, false);
    return o;
}
// emitReduction(VectorizedValue, Builder, TTI, DestTy, Start)
fn hr_emit_reduction1(vec: i32, dest: i32, start: i32) -> i32 {
    let fty: i32 = vals[vec].ty;
    let i1 = ty_int(1);
    if start < 0 && ty_elem(fty) == i1 && hr_kind == RK_ADD && ty_scalar(dest) != ty_elem(fty) {
        let v = vcb_cast(OP_BITCAST, vec, ty_int(ty_count(fty)), "");
        return hrb_fp(vcb_unary_intrinsic(IID_ctpop, v, hrb_fmf, ""));
    }
    let elt = ty_elem(fty);
    if start >= 0 {
        return hrb_fp(vcb_intrinsic(IID_vector_reduce_fadd, [fty], [start, vec], hrb_fmf, ""));
    }
    // createSimpleReduction(Builder, Src, RdxKind)
    let k = hr_kind;
    if k == RK_FADD || k == RK_FMULADD || k == RK_FSUB || k == RK_FADD_CHAIN_WITH_SUBS {
        let iden = if (hrb_fmf & FMF_NSZ) != 0 { c_null(elt) } else { binop_identity(OP_FADD, elt, false) };
        return hrb_fp(vcb_intrinsic(IID_vector_reduce_fadd, [fty], [iden, vec], hrb_fmf, ""));
    }
    if k == RK_FMUL {
        let iden = binop_identity(OP_FMUL, elt, false);
        return hrb_fp(vcb_intrinsic(IID_vector_reduce_fmul, [fty], [iden, vec], hrb_fmf, ""));
    }
    return hrb_fp(vcb_unary_intrinsic(vxb_reduction_intrinsic(k) as i64, vec, hrb_fmf, ""));
}
// emitScaleForReusedOps(VectorizedValue, Builder, Cnt)
fn hr_emit_scale_for_reused_ops(v: i32, cnt: i64) -> i32 {
    if cnt == 1 { return v; }
    let ty: i32 = vals[v].ty;
    let k = hr_kind;
    if k == RK_ADD {
        if slp_dbg_on { errs("SLP: Add (to-mul) "); errs_int(cnt); errs("of "); slp_dv(v); errs(". (HorRdx)\n"); slp_dbg_flush(); }
        return vcb_binop(OP_MUL, v, c_int_splat_ty(ty, cnt), "", 0);
    }
    if k == RK_XOR {
        if slp_dbg_on { errs("SLP: Xor "); errs_int(cnt); errs("of "); slp_dv(v); errs(". (HorRdx)\n"); slp_dbg_flush(); }
        if cnt % 2 == 0 { return c_null(ty); }
        return v;
    }
    if k == RK_FADD {
        if slp_dbg_on { errs("SLP: FAdd (to-fmul) "); errs_int(cnt); errs("of "); slp_dv(v); errs(". (HorRdx)\n"); slp_dbg_flush(); }
        return hrb_fp(vcb_binop(OP_FMUL, v, c_fp_splat_ty(ty, cnt), "", 0));
    }
    if k == RK_AND || k == RK_OR || k == RK_SMAX || k == RK_SMIN || k == RK_UMAX || k == RK_UMIN ||
       k == RK_FMAX || k == RK_FMIN || k == RK_FMAXIMUM || k == RK_FMINIMUM {
        return v;
    }
    fatal("internal: SLP: Unexpected reduction kind for repeated scalar.");
    return -1;
}
// ConstantInt::get(Ty, Cnt) / ConstantFP::get(Ty, Cnt): splats for vector types
fn c_int_splat_ty(ty: i32, n: i64) -> i32 {
    if ty_is_vector(ty) { return c_splat(ty, c_int(ty_elem(ty), n)); }
    return c_int(ty, n);
}
fn c_fp_splat_ty(ty: i32, n: i64) -> i32 {
    if ty_is_vector(ty) { return c_splat(ty, c_fp_from_f64(ty_elem(ty), n as f64)); }
    return c_fp_from_f64(ty, n as f64);
}
// emitReusedOps(VectorizedValue, Builder, R, SameValuesCounter, TrackedToOrig)
fn hr_emit_reused_ops(vec0: i32, svc_v: const i32[:], svc_n: const i64[:], t2o: const i32[:]) -> i32 {
    var vec = vec0;
    var vl: i32[>..<] = [];
    for x in te_scalars(0) { vl.push(x); }
    let vty: i32 = vals[vec].ty;
    let sty: i32 = vals[vl[0]].ty;
    if ty_elem(vty) != sty {
        vec = sv_int_cast(vec, slp_widened_type(sty, ty_count(vty)), slp_te[0].mbw_s);
    }
    fn count_of(v: i32) -> i64 { for j in svc_v.len { if svc_v[j] == v { return svc_n[j]; } } return 0; }
    let k = hr_kind;
    if k == RK_ADD {
        var elts: i32[>..<] = [];
        for idx in vl.len { elts.push(c_int(vals[vl[idx]].ty, count_of(t2o[idx]))); }
        let sc = c_aggregate(slp_widened_type(sty, vl.len), elts);
        return vcb_binop(OP_MUL, vec, sc, "", 0);
    }
    if k == RK_AND || k == RK_OR { return vec; }
    if rk_is_minmax(k) && k != RK_FMAXIMUMNUM && k != RK_FMINIMUMNUM { return vec; }
    if k == RK_XOR {
        var mask: i32[>..<] = [];
        let n = ty_count(vals[vec].ty);
        for j in n { mask.push(j as i32); }
        var need = false;
        for idx in vl.len { if count_of(t2o[idx]) % 2 == 0 { mask[idx] = vl.len as i32; need = true; } }
        if need { vec = vcb_shuffle(vec, c_null(vals[vec].ty), mask, ""); }
        return vec;
    }
    if k == RK_FADD {
        var elts: i32[>..<] = [];
        for idx in vl.len { elts.push(c_fp_from_f64(vals[vl[idx]].ty, count_of(t2o[idx]) as f64)); }
        let sc = c_aggregate(slp_widened_type(sty, vl.len), elts);
        return hrb_fp(vcb_binop(OP_FMUL, vec, sc, "", 0));
    }
    fatal("internal: SLP: Unexpected reduction kind for reused scalars.");
    return -1;
}
// createSingleOp(Builder, TTI, Vec, Scale, IsSigned, DestTy, ReducedInTree, Start)
fn hr_create_single_op(vec: i32, scale: i64, signed: bool, dest: i32, in_tree: bool) -> i32 { hr_create_single_op_start(vec, scale, signed, dest, in_tree, -1) }
fn hr_create_single_op_start(vec: i32, scale: i64, signed: bool, dest: i32, in_tree: bool, start: i32) -> i32 {
    var rdx: i32 = -1;
    if in_tree {
        rdx = vec;
    } else if ty_kind(dest) == TK_FVEC && slp_revec {
        // REVEC: the subvectors of Vec reduced with the reduction op (rdx.op)
        let dn = ty_count(dest);
        let vf = slp_num_elements(vals[vec].ty) / dn;
        rdx = start;
        for i in vf {
            let subv = sv_create_extract_vector(vec, dn, i * dn);
            if rdx < 0 { rdx = subv; } else { rdx = hr_create_op(rdx, subv, "rdx.op"); }
        }
    } else {
        rdx = hr_emit_reduction1(vec, dest, start);
    }
    if vals[rdx].ty != dest { rdx = sv_int_cast(rdx, dest, signed); }
    if scale > 1 { rdx = hr_emit_scale_for_reused_ops(rdx, scale); }
    return rdx;
}
// emitReduction(Builder, TTI, DestTy): VectorValuesAndScales combined, then one reduction
fn hr_emit_reduction(dest: i32) -> i32 {
    var red: i32 = -1;
    fn single(vec: i32, scale: i64, signed: bool, in_tree: bool) {
        let r = hr_create_single_op(vec, scale, signed, dest, in_tree);
        red = if red >= 0 { hr_create_op(red, r, "op.rdx") } else { r };
    }
    if hr_vvas_h.len == 1 {
        single(wvh_get(hr_vvas_h[0]), hr_vvas_scale[0], hr_vvas_signed[0], hr_vvas_intree[0]);
        return red;
    }
    var vec_res: i32 = -1;
    var vec_res_signed = false;
    let i1 = ty_int(1);
    let dsty = ty_scalar(dest);
    for k in hr_vvas_h.len {
        var vec = wvh_get(hr_vvas_h[k]);
        let cnt = hr_vvas_scale[k];
        let signed = hr_vvas_signed[k];
        if hr_vvas_intree[k] { single(vec, cnt, signed, true); continue; }
        let sty = ty_scalar(vals[vec].ty);
        if cnt > 1 {
            let rk = hr_kind;
            if rk == RK_ADD {
                if sty == i1 && sty != dest {
                    let vf = ty_count(vals[vec].ty);
                    var mask: i32[>..<] = [];
                    for i in cnt { for j in vf { mask.push(j as i32); } }
                    vec = vcb_shuffle1(vec, mask, "");
                } else {
                    if sty != dsty { vec = sv_int_cast(vec, slp_widened_type(dest, ty_count(vals[vec].ty)), signed); }
                    if slp_dbg_on { errs("SLP: Add (to-mul) "); errs_int(cnt); errs("of "); slp_dv(vec); errs(". (HorRdx)\n"); slp_dbg_flush(); }
                    vec = vcb_binop(OP_MUL, vec, c_splat(vals[vec].ty, c_int(dsty, cnt)), "", 0);
                }
            } else if rk == RK_XOR {
                if slp_dbg_on { errs("SLP: Xor "); errs_int(cnt); errs("of "); slp_dv(vec); errs(". (HorRdx)\n"); slp_dbg_flush(); }
                if cnt % 2 == 0 { vec = c_null(vals[vec].ty); }
            } else if rk == RK_FADD {
                if slp_dbg_on { errs("SLP: FAdd (to-fmul) "); errs_int(cnt); errs("of "); slp_dv(vec); errs(". (HorRdx)\n"); slp_dbg_flush(); }
                vec = hrb_fp(vcb_binop(OP_FMUL, vec, c_splat(vals[vec].ty, c_fp_from_f64(sty, cnt as f64)), "", 0));
            } else if !(rk == RK_AND || rk == RK_OR || rk == RK_SMAX || rk == RK_SMIN || rk == RK_UMAX || rk == RK_UMIN ||
                        rk == RK_FMAX || rk == RK_FMIN || rk == RK_FMAXIMUM || rk == RK_FMINIMUM) {
                fatal("internal: SLP: Unexpected reduction kind for repeated scalar.");
            }
        }
        if vec_res < 0 {
            vec_res = vec;
            vec_res_signed = signed;
            continue;
        }
        if sty == i1 && sty != dest && ty_scalar(vals[vec_res].ty) == i1 {
            var rvf = ty_count(vals[vec_res].ty);
            var vvf = ty_count(vals[vec].ty);
            var mask: i32[>..<] = [];
            for j in rvf + vvf { mask.push(j as i32); }
            if rvf < vvf { let t = vec_res; vec_res = vec; vec = t; let u = rvf; rvf = vvf; vvf = u; }
            if rvf != vvf {
                var rm: i32[>..<] = [];
                for j in rvf { rm.push(if j < vvf { j as i32 } else { -1 }); }
                vec = vcb_shuffle1(vec, rm, "");
            }
            vec_res = vcb_shuffle(vec_res, vec, mask, "rdx.op");
            continue;
        }
        if ty_scalar(vals[vec_res].ty) != dsty {
            vec_res = sv_int_cast(vec_res, slp_widened_type(dsty, ty_count(vals[vec_res].ty)), vec_res_signed);
        }
        if sty != dsty { vec = sv_int_cast(vec, slp_widened_type(dsty, ty_count(vals[vec].ty)), signed); }
        var rvf = ty_count(vals[vec_res].ty);
        var vvf = ty_count(vals[vec].ty);
        if rvf < vvf { let t = vec_res; vec_res = vec; vec = t; let u = rvf; rvf = vvf; vvf = u; }
        // extract + op + insert
        var o = vec_res;
        if rvf != vvf {
            var em: i32[>..<] = [];
            for j in vvf { em.push(j as i32); }
            o = vcb_shuffle1(vec_res, em, "");
        }
        o = hr_create_op(o, vec, "rdx.op");
        if rvf != vvf {
            o = sv_create_insert_vector_plain(vec_res, o, 0);
        }
        vec_res = o;
    }
    single(vec_res, 1, false, false);
    return red;
}

// isReducedCmpBitcastRoot()
fn slp_is_reduced_cmp_bitcast_root() -> bool { te_has_state(0) && slp_te[0].cop == CO_RCMP_BITCAST && slp_te[0].state == TE_VECTORIZE }
// getRootNodeTypeWithNoCast(): (type, signed) or type -1
fn slp_root_node_type_with_no_cast() -> i32, bool {
    if slp_te[0].state != TE_VECTORIZE || te_is_alt_shuffle(0) || !ty_is_int(vals[te_scalar(0, 0)].ty) { return -1, false; }
    if slp_te[0].mbw > 0 { return ty_int(slp_te[0].mbw as i64), slp_te[0].mbw_s; }
    let o = te_opcode(0);
    if o == OP_ZEXT || o == OP_SEXT { return vals[op(te_main(0), 0)].ty, o == OP_SEXT; }
    return -1, false;
}
// getReductionType()
fn slp_reduction_type() -> i32 {
    let s0ty: i32 = vals[te_scalar(0, 0)].ty;
    if slp_reduction_bw == 0 || !ty_is_int(s0ty) || slp_reduction_bw >= dl_size_bits(s0ty) {
        return slp_widened_type(s0ty, te_vector_factor(0));
    }
    return slp_widened_type(ty_int(slp_reduction_bw), te_vector_factor(0));
}
// isTreeNotExtendable()
fn slp_is_tree_not_extendable() -> bool {
    if slp_base_graph_size != slp_te.len {
        if te_is_non_pow2_vec(0) && slp_base_graph_size <= 3 {
            var c: i64 = 0;
            for t in slp_base_graph_size..slp_te.len {
                let x = t as i32;
                if te_is_gather(x) && te_has_state(x) && te_opcode(x) == OP_LOAD && !slp_all_same_block(te_scalars(x)) { c++; }
            }
            if c == 1 { return true; }
        }
        return false;
    }
    var res = false;
    for t in slp_te.len {
        let e = t as i32;
        if slp_te[e].state == TE_SPLIT { return false; }
        if !te_is_gather(e) { continue; }
        var all_ee_ld = true;
        for v in te_scalars(e) { if !is_inst_op(v, OP_EXTRACTELEMENT) && !is_inst_op(v, OP_LOAD) { all_ee_ld = false; break; } }
        var ee_same = false;
        if is_inst_op(te_scalar(e, 0), OP_EXTRACTELEMENT) { ee_same = sis_valid(slp_get_same_opcode(te_scalars(e)[1..])); }
        if (te_has_state(e) && te_opcode(e) != OP_LOAD) || (!te_has_state(e) && all_ee_ld) || ee_same { return false; }
        if slp_is_splat(te_scalars(e)) || slp_all_constant(te_scalars(e)) { continue; }
        res = true;
    }
    return res;
}

// getReductionCost(TTI, ReducedVals, SameValuesCounter, IsCmpSelMinMax, FMF, R, DT, DL, TLI)
fn hr_reduction_cost(rvals: const i32[:], svc_v: const i32[:], svc_n: const i64[:], cmpsel: bool, fmf: u8) -> i64 {
    let kind = TCK_RECIP_THROUGHPUT;
    let sty: i32 = vals[rvals[0]].ty;
    let w = rvals.len;
    let vecty = slp_reduction_type();
    var vcost: i64 = 0;
    var scost: i64 = 0;
    let all_consts = slp_all_constant(rvals);
    fn svc_lookup(v: i32) -> i64 { for j in svc_v.len { if svc_v[j] == v { return svc_n[j]; } } return 0; }
    fn get_reduction_op(v: i32) -> i32 {
        if hr_r2o_has(v) { return hr_r2o_front(v); }
        var u = vals[v].first_use;
        while u >= 0 { let usr = uses[u].user; if hr_rdx_kind(usr) == hr_kind { return usr; } u = uses[u].next; }
        return v;
    }
    let rk = hr_kind;
    let is_minmax_kind = rk == RK_FMAX || rk == RK_FMIN || rk == RK_FMAXIMUM || rk == RK_FMINIMUM ||
                         rk == RK_SMAX || rk == RK_SMIN || rk == RK_UMAX || rk == RK_UMIN;
    let mm_id = if is_minmax_kind { hr_minmax_intrinsic(rk) } else { 0 };
    let rdx_opcode = if is_minmax_kind { 0 } else { rk_opcode(rk) };
    fn gen_cost(rdx_op: i32) -> i64 {
        if is_minmax_kind { return tv_intrinsic_types(mm_id as i32, sty, [sty, sty], fmf, kind); }
        return tv_arith(rdx_opcode, sty, kind, slp_tti_oi(op(rdx_op, 0)), slp_tti_oi(op(rdx_op, 1)));
    }
    // EvaluateScalarCost(GenCostFn)
    fn evaluate_scalar_cost() -> i64 {
        var cost: i64 = 0;
        var cnt = rvals.len;
        for rv in rvals {
            if !is_inst(rv) { continue; }
            let rdx_op = get_reduction_op(rv);
            if cnt == 1 {
                let svc = svc_lookup(rv);
                cost = tc_add(cost, tc_mul(gen_cost(rdx_op), if svc > 0 { svc - 1 } else { 0 }));
                break;
            }
            cnt--;
            if slp_has_n_uses_or_more(rv, if cmpsel { 3 } else { 2 }) {
                let svc = svc_lookup(rv);
                cost = tc_add(cost, tc_mul(gen_cost(rdx_op), if svc > 0 { svc } else { 1 }));
                continue;
            }
            var sc: i64 = 0;
            var u = vals[rv].first_use;
            while u >= 0 {
                let ro = uses[u].user;
                u = uses[u].next;
                if hr_has_required_uses(cmpsel, ro) {
                    if hr_kind == RK_FADD {
                        let ro_s = slp_get_same_opcode([ro]);
                        var fma = slp_can_convert_to_fma([ro], ro_s);
                        if tc_valid(fma) {
                            if slp_dbg_on { errs("FMA cost: "); slp_errs_cost(fma); errs("\n"); slp_dbg_flush(); }
                            if is_inst(rv) {
                                let fmul_cost = tv_inst_cost(rv, kind);
                                if slp_dbg_on { errs("Minus FMul cost: "); slp_errs_cost(fmul_cost); errs("\n"); slp_dbg_flush(); }
                                fma = tc_sub(fma, fmul_cost);
                            }
                            sc = tc_add(sc, fma);
                            continue;
                        }
                    }
                    sc = tc_add(sc, tv_inst_cost(ro, kind));
                    continue;
                }
                sc = TTI_INVALID;
                break;
            }
            if tc_valid(sc) { cost = tc_add(cost, sc); } else { cost = tc_add(cost, gen_cost(rdx_op)); }
        }
        return cost;
    }
    let requires_op = !all_consts && hr_vvas_h.len == 0;
    if rk == RK_ADD || rk == RK_MUL || rk == RK_OR || rk == RK_AND || rk == RK_XOR || rk == RK_FADD || rk == RK_FMUL {
        if !all_consts {
            let red_ty = ty_elem(vecty);
            var rtype, signed = slp_root_node_type_with_no_cast();
            if rtype < 0 { rtype = red_ty; signed = true; }
            if requires_op {
                if ty_kind(sty) == TK_FVEC {
                    // REVEC: one subvector extract per reduced value and one op fewer than the values
                    let sn = ty_count(sty);
                    for i in rvals.len { vcost = tc_add(vcost, slp_shuffle_cost(SK_EXTRACTSUBVECTOR, vecty, [], i * sn, sty)); }
                    for i in rvals.len - 1 {
                        let cxt = get_reduction_op(rvals[i]);
                        var c: i64 = 0;
                        if tti_kind != TTI_X86 { c = base_arith_cost(rdx_opcode, sty, kind, -1, -1); }
                        else {
                            let m = mk_mark();
                            let im = ica_mark();
                            c = x86_arith_cost(rdx_opcode, sty, kind, slp_tti_oi(rvals[i]), slp_tti_oi(rvals[i + 1]), -1, -1, 0, cxt);
                            mk_release(m);
                            ica_release(im);
                        }
                        vcost = tc_add(vcost, c);
                    }
                } else if rtype == red_ty {
                    vcost = tv_arith_reduction(rdx_opcode, vecty, (fmf & FMF_REASSOC) == 0, kind);
                } else {
                    vcost = tv_extended_reduction(rdx_opcode, !signed, red_ty, slp_widened_type(rtype, w), fmf, (fmf & FMF_REASSOC) == 0, kind);
                }
            } else {
                let rvecty = slp_widened_type(rtype, w);
                var fma_cost = TTI_INVALID;
                if rk == RK_FADD {
                    var ops: i32[>..<] = [];
                    var ffm: u8 = FMF_FAST;
                    for rv in rvals {
                        if !slp_has_one_use(rv) { ops.clear(); break; }
                        if is_fp_math_operator(rv) { ffm = ffm & insts[inst_of(rv)].fmf; }
                        ops.push(uses[vals[rv].first_use].user);
                    }
                    if ops.len > 0 {
                        let ops_s = slp_get_same_opcode(ops);
                        fma_cost = slp_can_convert_to_fma(ops, ops_s);
                        if tc_valid(fma_cost) {
                            fma_cost = tv_intrinsic_types(IID_fmuladd as i32, rvecty, [rvecty, rvecty, rvecty], ffm, kind);
                            if slp_dbg_on { errs("Vector FMA cost: "); slp_errs_cost(fma_cost); errs("\n"); slp_dbg_flush(); }
                            let fmul_cost = tv_arith0(OP_FMUL, rvecty, kind);
                            if slp_dbg_on { errs("Minus vector FMul cost: "); slp_errs_cost(fmul_cost); errs("\n"); slp_dbg_flush(); }
                            fma_cost = tc_sub(fma_cost, fmul_cost);
                        }
                    }
                }
                if tc_valid(fma_cost) { vcost = tc_add(vcost, fma_cost); } else { vcost = tc_add(vcost, tv_arith0(rdx_opcode, rvecty, kind)); }
                if rtype != red_ty {
                    var o = OP_TRUNC;
                    if ty_scalar_bits(red_ty) > ty_scalar_bits(rtype) { o = if signed { OP_SEXT } else { OP_ZEXT }; }
                    vcost = tc_add(vcost, tv_cast(o, vecty, rvecty, 0, kind, -1));
                }
            }
        }
        scost = evaluate_scalar_cost();
    } else if is_minmax_kind {
        if !all_consts {
            if requires_op {
                vcost = tv_minmax_reduction(mm_id as i32, vecty, fmf, kind);
            } else {
                let red_ty = ty_elem(vecty);
                var rtype, signed = slp_root_node_type_with_no_cast();
                if rtype < 0 { rtype = red_ty; signed = true; }
                let rvecty = slp_widened_type(rtype, w);
                vcost = tc_add(vcost, tv_intrinsic_types(mm_id as i32, rvecty, [rvecty, rvecty], fmf, kind));
                if rtype != red_ty {
                    var o = OP_TRUNC;
                    if ty_scalar_bits(red_ty) > ty_scalar_bits(rtype) { o = if signed { OP_SEXT } else { OP_ZEXT }; }
                    vcost = tc_add(vcost, tv_cast(o, vecty, rvecty, 0, kind, -1));
                }
            }
        }
        scost = evaluate_scalar_cost();
    } else {
        fatal("internal: SLP: Expected arithmetic or min/max reduction operation");
    }
    let res = tc_sub(vcost, scost);
    if slp_dbg_on { errs("SLP: Adding cost "); slp_errs_cost(res); errs(" for reduction of "); slp_short_bundle_name(rvals, -1); errs(" (It is a splitting reduction)\n"); slp_dbg_flush(); }
    return res;
}

// tryToReduce(V, DL, TTI, TLI, AC, DT): the vectorized value, -1 = nullptr
fn hr_try_to_reduce() -> i32 {
    let rvmax: i64 = if hr_rk == RO_ORDERED && ty_is_int(ty_scalar(vals[hr_root].ty)) { 48 } else { 128 };
    var nred: i64 = 0;
    var all_ok = true;
    for g in hr_rv_n.len {
        let gv = hr_group(g);
        if hr_is_good_for_reduction(gv) { nred += gv.len; }
        if !(gv.len < 2 || !slp_all_constant(gv) || !slp_is_splat(gv)) { all_ok = false; }
    }
    if nred < hr_limit && all_ok {
        hr_mark_analyzed_roots();
        return -1;
    }
    let wmark = wvh_mark();
    let saved_ip = sip_save();
    let saved_cf = vcb_cf;
    vcb_cf = true;
    vcb_tf = true;
    sip_set_inst(hr_root);
    hrb_fmf = 0;
    hr_vvas_h.clear(); hr_vvas_scale.clear(); hr_vvas_signed.clear(); hr_vvas_intree.clear();
    let r = hr_try_to_reduce_body(rvmax);
    hrb_fmf = 0;
    vcb_cf = saved_cf;
    vcb_tf = false;
    sip_restore(saved_ip);
    hr_vvas_h.clear(); hr_vvas_scale.clear(); hr_vvas_signed.clear(); hr_vvas_intree.clear();
    wvh_release(wmark);
    return r;
}
fn hr_try_to_reduce_body(rvmax: i64) -> i32 {
    var any_bool_logic = false;
    if hr_nops_lists == 2 { for x in hr_ops1 { if hr_is_bool_logic_op(x) { any_bool_logic = true; break; } } }
    else { for x in hr_ops0 { if hr_is_bool_logic_op(x) { any_bool_logic = true; break; } } }
    // GetNewVectorizedTree(VectorizedTree, Res)
    fn get_new_vectorized_tree(vt0: i32, res0: i32) -> i32 {
        var vt = vt0;
        var res = res0;
        if vt < 0 { return res; }
        vcb_dl = inst_get_md(hr_ops0[0], 0);
        if any_bool_logic {
            let it = hr_r2o_has(vt);
            let it1 = hr_r2o_has(res);
            var keep = (!it && !it1) || is_guaranteed_not_to_be_poison(vt, -1, 0);
            if !keep && it {
                var l: i32[>..<] = [];
                hr_r2o_list(vt, l);
                for i in l { if hr_is_bool_logic_op(i) && hr_rdx_operand(i, 0) == vt { keep = true; break; } }
            }
            if !keep {
                var swap = is_guaranteed_not_to_be_poison(res, -1, 0);
                if !swap && it1 {
                    var l: i32[>..<] = [];
                    hr_r2o_list(res, l);
                    for i in l { if hr_is_bool_logic_op(i) && hr_rdx_operand(i, 0) == res { swap = true; break; } }
                }
                if swap { let t = vt; vt = res; res = t; } else { vt = vcb_freeze(vt, ""); }
            }
        }
        return hr_create_op(vt, res, "op.rdx");
    }
    // IgnoreList (cleared for ordered reductions)
    var ignore: i32[>..<] = [];
    sh_clear(SH_HR_IGN);
    for x in hr_ops0 { if sh_add(SH_HR_IGN, x as i64, 0) { ignore.push(x); } }
    for x in hr_ops1 { if sh_add(SH_HR_IGN, x as i64, 0) { ignore.push(x); } }
    var rdx_fmf: u8 = FMF_FAST;
    for x in ignore { if is_fp_math_operator(x) { rdx_fmf = rdx_fmf & insts[inst_of(x)].fmf; } }
    if hr_rk == RO_ORDERED { ignore.clear(); }
    let cmpsel = hr_is_cmp_sel_minmax(hr_root);
    // TrackedVals
    sh_clear(SH_HR_TRK);
    for g in hr_rv_n.len {
        for v in hr_group(g) { if !sh_has(SH_HR_TRK, v as i64, 0) { sh_set(SH_HR_TRK, v as i64, 0, wvh_new(v, WVH_WEAK_TRACKING) as i64); } }
    }
    sh_clear(SH_HR_VV);
    sh_clear(SH_HR_REQ);
    let vt_h = wvh_new(-1, WVH_WEAK_TRACKING);   // VectorizedTree
    var check_reused = false;
    // the grouping into LocalReducedVals / States
    var lrv: i32[>..<] = [];
    var lrv_at: i64[>..<] = [];
    var lrv_n: i64[>..<] = [];
    var st_main: i32[>..<] = [];
    var st_alt: i32[>..<] = [];
    var st_copy: bool[>..<] = [];
    let two_groups = hr_rv_n.len == 2;
    let two_small = two_groups && hr_rv_n[0] == hr_rv_n[1] && hr_rv_n[0] < hr_limit;
    fn push_group(xs: const i32[:], s: SIS) {
        lrv_at.push(lrv.len);
        for x in xs { lrv.push(x); }
        lrv_n.push(xs.len);
        st_main.push(s.main); st_alt.push(s.alt); st_copy.push(s.copy);
    }
    fn set_back(xs: const i32[:], s: SIS) {
        let g = lrv_n.len - 1;
        lrv_at[g] = lrv.len;
        for x in xs { lrv.push(x); }
        lrv_n[g] = xs.len;
        st_main[g] = s.main; st_alt[g] = s.alt; st_copy[g] = s.copy;
    }
    fn back_group() -> const i32[:] { let g = lrv_n.len - 1; return lrv[lrv_at[g]..lrv_at[g] + lrv_n[g]]; }
    for g in hr_rv_n.len {
        var rvg: i32[>..<] = [];
        for x in hr_group(g) { rvg.push(x); }
        let nb = st_main.len;
        if is_undef_or_poison(rvg[0]) && (nb == 0 || st_main[nb - 1] < 0 || iop(st_main[nb - 1]) == OP_LOAD) {
            push_group(rvg, sis_invalid());
            continue;
        }
        if lrv_n.len > 0 && is_undef_or_poison(back_group()[0]) && is_inst_op(rvg[0], OP_LOAD) {
            push_group(rvg, slp_get_same_opcode(rvg));
            continue;
        }
        if !two_small {
            var ops: i32[>..<] = [];
            if lrv_n.len > 0 { for x in back_group() { ops.push(x); } }
            for x in rvg { ops.push(x); }
            var s = slp_build_instructions_state(ops, true, false);
            if sis_valid(s) {
                if lrv_n.len == 0 { push_group(ops, s); continue; }
                set_back(ops, s);
                continue;
            }
            if two_groups {
                let m, a = slp_main_alt_no_state(ops);
                s = SIS { main: m, alt: a, copy: false };
                if m >= 0 && a >= 0 {
                    let ok, r1, n1, r2, n2, rr, nr = slp_can_build_split_node(ops, s);
                    if ok {
                        if lrv_n.len == 0 { push_group(ops, s); continue; }
                        set_back(ops, s);
                        continue;
                    }
                }
            }
        }
        push_group(rvg, slp_get_same_opcode(rvg));
    }
    let ngroups = lrv_n.len;
    fn lgroup(g: i64) -> const i32[:] { return lrv[lrv_at[g]..lrv_at[g] + lrv_n[g]]; }
    var gi: i64 = 0;
    while gi < ngroups {
        let i = gi;
        let s = SIS { main: st_main[i], alt: st_alt[i], copy: st_copy[i] };
        var cands: i32[>..<] = [];
        var t2o: i32[>..<] = [];        // TrackedToOrig
        var excluded: i32[>..<] = [];
        for rv0 in lgroup(i) {
            let rv = hr_tracked(rv0);
            let inst = is_inst(rv);
            if inst && slp_is_deleted(rv) { continue; }
            if inst && slp_is_vector_like_inst_with_const_ops(rv) &&
               (!sis_valid(s) || (sis_matching(s, rv) < 0 && !sis_is_copyable_element(s, rv))) {
                excluded.push(rv);
                continue;
            }
            if sis_valid(s) && !inst && !is_undef_or_poison(rv) && !sis_is_copyable_element(s, rv) { continue; }
            cands.push(rv);
            t2o.push(rv0);
        }
        var shuffled_extracts = false;
        if sis_valid(s) && sis_opcode(s) == OP_EXTRACTELEMENT && !sis_is_alt_shuffle(s) && i + 1 < ngroups {
            var common: i32[>..<] = [];
            for x in cands { common.push(x); }
            for x0 in lgroup(i + 1) {
                let x = hr_tracked(x0);
                if !is_inst_op(x, OP_EXTRACTELEMENT) { continue; }
                common.push(x);
                t2o.push(x0);
            }
            var m: i32[>..<] = [];
            if slp_is_fixed_vector_shuffle(common, m) >= 0 {
                gi++;
                cands.clear();
                for x in common { cands.push(x); }
                shuffled_extracts = true;
            }
        }
        let cur = gi;    // I after a possible ++I
        gi++;
        // Emit code for constant values.
        if cands.len > 1 && slp_all_constant(cands) {
            if hr_rk == RO_ORDERED { continue; }
            var res = cands[0];
            hr_vv_inc(t2o[0]);
            for j in 1..cands.len {
                res = hr_create_op(res, cands[j], "const.rdx");
                hr_vv_inc(t2o[j]);
                if is_inst(res) { sh_add(SH_ANRR, res as i64, 0); }
            }
            wvh_set(vt_h, get_new_vectorized_tree(wvh_get(vt_h), res));
            continue;
        }
        var nrv = cands.len;
        if nrv < hr_limit && (nrv < 2 || !slp_is_splat(cands)) { continue; }
        let identity_ok = hr_rk == RO_UNORDERED && hr_kind != RK_MUL && hr_kind != RK_FMUL && hr_kind != RK_FMULADD &&
            (!slp_revec || !ty_is_vector(vals[cands[0]].ty));
        // SameValuesCounter: MapVector<orig value, count>
        var svc_v: i32[>..<] = [];
        var svc_n: i64[>..<] = [];
        fn svc_add(v: i32) {
            for j in svc_v.len { if svc_v[j] == v { svc_n[j] += 1; return; } }
            svc_v.push(v); svc_n.push(1);
        }
        fn svc_at(v: i32) -> i64 {
            for j in svc_v.len { if svc_v[j] == v { return svc_n[j]; } }
            fatal("internal: SLP: Unable to find given key.");
            return 0;
        }
        if identity_ok { for x in t2o[..cands.len] { svc_add(x); } }
        var same_scale = false;
        let opt_reused = identity_ok && svc_v.len != cands.len;
        var extern_vals: i32[>..<] = [];     // ExternallyUsedValues
        for x in excluded { extern_vals.push(x); }
        if opt_reused {
            same_scale = hr_kind == RK_ADD || hr_kind == RK_FADD || hr_kind == RK_XOR;
            if same_scale { for j in 1..svc_v.len { if svc_n[j] != svc_n[0] { same_scale = false; break; } } }
            cands.clear();
            t2o.clear();
            for x in svc_v { cands.push(hr_tracked(x)); t2o.push(x); }
            nrv = cands.len;
            if nrv == 1 {
                let ov = t2o[0];
                let cnt = svc_at(ov);
                let red_val = hr_emit_scale_for_reused_ops(cands[0], cnt);
                wvh_set(vt_h, get_new_vectorized_tree(wvh_get(vt_h), red_val));
                hr_vv_try_emplace(ov, cnt);
                extern_vals.push(ov);
                continue;
            }
        }
        let elt = slp_vector_element_size(cands[0]);
        var maxelts = slp_bit_floor(slp_max_vreg / elt);
        if maxelts < rvmax { maxelts = rvmax; }
        if maxelts > 4 * rvmax { maxelts = 4 * rvmax; }
        let sty: i32 = vals[cands[0]].ty;
        fn vector_factor(w0: i64) -> i64 {
            var w = slp_floor_full_vector_number_of_elements(sty, w0);
            var tp = slp_widened_type(sty, w);
            var np = slp_number_of_parts(tp, sty, 0x7FFFFFFFFFFFFFFF);
            var nregs = tv_number_of_registers(tv_register_class_for_type(true, tp));
            while np > nregs {
                w = slp_bit_floor(w - 1);
                tp = slp_widened_type(sty, w);
                np = slp_number_of_parts(tp, sty, 0x7FFFFFFFFFFFFFFF);
                nregs = tv_number_of_registers(tv_register_class_for_type(true, tp));
            }
            if np > nregs / 2 { w = slp_bit_floor(w); }
            return w;
        }
        var width = nrv;
        if !slp_allowed_non_pow2_vf(width) { width = vector_factor(width); }
        if maxelts < width { width = maxelts; }
        var start: i64 = 0;
        var pos = start;
        var prev_width = width;
        var check_local = false;
        fn any_gathered_ignore_now() -> bool {
            for x in ignore { if slp_is_gathered(x) { return true; } }
            return false;
        }
        fn adjust(ignore_vl: bool) -> bool {
            let gathered = !ignore_vl && (hr_rk == RO_ORDERED || any_gathered_ignore_now());
            if !check_local && prev_width == width { check_local = check_local || gathered; }
            pos++;
            if pos < nrv - width + 1 { return gathered; }
            pos = start;
            width--;
            if width > 1 { width = vector_factor(width); }
            return gathered;
        }
        var any_vectorized = false;
        var ign_p: i64[>..<] = [];
        var ign_w: i64[>..<] = [];
        fn ignored(p: i64, w: i64) -> bool { for j in ign_p.len { if ign_p[j] == p && ign_w[j] == w { return true; } } return false; }
        while pos < nrv - width + 1 && width >= hr_limit {
            if check_local && prev_width != width && start == 0 { check_reused = true; break; }
            prev_width = width;
            var vl: i32[>..<] = [];
            for x in cands[pos..pos + width] { vl.push(x); }
            if ignored(pos, width) ||
               (!slp_is_pow2(width) && (ignored(pos, slp_bit_floor(width)) || ignored(pos + (width - slp_bit_floor(width)), slp_bit_floor(width)))) ||
               slp_are_analyzed_reduction_vals(vl) {
                adjust(true);
                continue;
            }
            var any_del = false;
            for x in vl { if is_inst(x) && slp_is_deleted(x) { any_del = true; break; } }
            if any_del { break; }
            if hr_rk == RO_ORDERED { slp_build_tree(vl, false, ignore[..0]); } else { slp_build_tree(vl, true, ignore); }
            if slp_is_tree_tiny_and_not_fully_vectorizable(hr_rk == RO_UNORDERED) {
                if !adjust(hr_rk == RO_ORDERED && cands.len >= 64) { slp_analyzed_reduction_vals(vl); }
                continue;
            }
            slp_reorder_top_to_bottom();
            let ign_reorder = (rdx_fmf & FMF_REASSOC) != 0 || ty_is_int(ty_scalar(vals[vl[0]].ty)) || hr_limit > 2 || hr_rk == RO_ORDERED;
            slp_reorder_bottom_to_top(ign_reorder);
            // LocalExternallyUsedValues
            var local_ext: i32[>..<] = [];
            sh_clear(SH_HR_EXT);
            fn ext_add(v: i32) { if sh_add(SH_HR_EXT, v as i64, 0) { local_ext.push(v); } }
            for x in extern_vals { ext_add(x); }
            ext_add(hr_root);
            for c in ngroups {
                if c == cur || (shuffled_extracts && c == cur - 1) { continue; }
                for v in lgroup(c) { if is_inst(v) { ext_add(hr_tracked(v)); } }
            }
            if !identity_ok {
                for c in nrv {
                    if c >= pos && c < pos + width { continue; }
                    svc_add(t2o[c]);
                }
            }
            var mm: i32[>..<] = [];
            for x in ignore { if rk_is_int_minmax(hr_rdx_kind(x)) { mm.push(x); } }
            sh_clear(SH_UILMM);
            for v in mm { sh_add(SH_UILMM, v as i64, 0); }
            slp_transform_nodes();
            slp_compute_minimum_value_sizes();
            let tree_cost = slp_calculate_tree_cost_and_trim(vl, -1);
            // Gather externally used values.
            sh_clear(SH_HR_SEEN);
            for c in nrv {
                if c >= pos && c < pos + width { continue; }
                var rv = cands[c];
                if hr_tracked_has(rv) { rv = hr_tracked(rv); }
                if !sh_add(SH_HR_SEEN, rv as i64, 0) { continue; }
                if !slp_contains(vl, rv) && slp_is_vectorized(rv) { ext_add(rv); continue; }
                let ov = t2o[c];
                let nops_ = hr_vv_lookup(ov) + svc_at(ov);
                if nops_ != hr_r2o_size(ov) { ext_add(rv); }
            }
            if !identity_ok { svc_v.clear(); svc_n.clear(); }
            for x in vl { if sh_has(SH_HR_REQ, x as i64, 0) { ext_add(x); } }
            slp_eu_clear();
            sh_clear(SH_EXTRA);
            for x in local_ext { sh_add(SH_EXTRA, x as i64, 0); }
            slp_build_external_uses();
            // Estimate cost.
            var rdx_cost: i64 = 0;
            if !(hr_rk == RO_ORDERED || slp_is_reduced_bitcast_root() || slp_is_reduced_cmp_bitcast_root()) {
                rdx_cost = hr_reduction_cost(vl, svc_v, svc_n, cmpsel, rdx_fmf);
            }
            let insert_pt = if cmpsel { op(hr_root, 0) } else { hr_root };
            let cost = slp_get_tree_cost(tree_cost, vl, rdx_cost, insert_pt);
            if slp_dbg_on { errs("SLP: Found cost = "); slp_errs_cost(cost); errs(" for reduction\n"); slp_dbg_flush(); }
            if !tc_valid(cost) { break; }
            if cost >= -slp_threshold() {
                if !adjust(false) {
                    slp_analyzed_reduction_vals(vl);
                    let offset = if pos == start { pos } else { pos - 1 };
                    if width > hr_limit && slp_is_tree_not_extendable() {
                        var vf = slp_floor_full_vector_number_of_elements(vals[vl[0]].ty, width - 1);
                        while vf >= hr_limit {
                            if !(slp_is_pow2(vf) && slp_base_graph_size != slp_te.len) {
                                for idx in width - vf {
                                    if !ignored(offset + idx, vf) { ign_p.push(offset + idx); ign_w.push(vf); }
                                }
                            }
                            vf = slp_floor_full_vector_number_of_elements(vals[vl[0]].ty, vf - 1);
                        }
                    }
                }
                continue;
            }
            if slp_dbg_on { errs("SLP: Vectorizing horizontal reduction at cost:"); slp_errs_cost(cost); errs(". (HorRdx)\n"); slp_dbg_flush(); }
            hrb_fmf = rdx_fmf;
            // Vectorize a tree (BoUpSLP's builder).
            let hr_ip = sip_save();
            var vvas_vals: i32[>..<] = [];
            hr_vvas_vals(vvas_vals);
            var vroot = slp_vectorize_tree_rdx(insert_pt, vvas_vals);
            vcb_tf = true;
            slp_changed = true;
            sip_restore(hr_ip);
            if hr_rk == RO_ORDERED {
                for x in vl { hr_vv_inc(x); }
                pos += width;
                start = pos;
                width = nrv - pos;
                if width > 1 { width = vector_factor(nrv - pos); }
                any_vectorized = true;
                wvh_set(vt_h, hr_root);
                continue;
            }
            sip_set_inst(insert_pt);
            if any_bool_logic && !is_guaranteed_not_to_be_poison(vroot, -1, 0) { vroot = vcb_freeze(vroot, ""); }
            if opt_reused && !same_scale {
                // the reuse counters at the lanes of the root node
                var rt2o: i32[>..<] = [];
                for k in te_nscalars(0) { rt2o.push(-1); }
                for idx in width { rt2o[te_find_lane(0, cands[pos + idx])] = t2o[pos + idx]; }
                vroot = hr_emit_reused_ops(vroot, svc_v, svc_n, rt2o);
            }
            let s0ty: i32 = vals[vl[0]].ty;
            let red_sty = ty_scalar(vals[vroot].ty);
            hr_vvas_h.push(wvh_new(vroot, WVH_WEAK_TRACKING));
            hr_vvas_scale.push(if opt_reused && same_scale { svc_n[0] } else { 1 });
            hr_vvas_signed.push(if red_sty != ty_scalar(s0ty) { slp_te[0].mbw_s } else { true });
            hr_vvas_intree.push(slp_is_reduced_bitcast_root() || slp_is_reduced_cmp_bitcast_root());
            for idx in vl.len {
                let ov = t2o[pos + idx];
                if identity_ok { hr_vv_try_emplace(ov, svc_at(ov)); continue; }
                hr_vv_inc(ov);
                if !slp_is_vectorized(vl[idx]) { sh_add(SH_HR_REQ, vl[idx] as i64, 0); }
            }
            pos += width;
            start = pos;
            width = nrv - pos;
            if width > 1 { width = vector_factor(nrv - pos); }
            any_vectorized = true;
        }
        if opt_reused && !any_vectorized {
            for j in svc_v.len {
                let rv = hr_tracked(svc_v[j]);
                let red_val = hr_emit_scale_for_reused_ops(rv, svc_n[j]);
                wvh_set(vt_h, get_new_vectorized_tree(wvh_get(vt_h), red_val));
                hr_vv_try_emplace(svc_v[j], svc_n[j]);
            }
            continue;
        }
    }
    if hr_rk == RO_ORDERED { return wvh_get(vt_h); }
    if hr_vvas_h.len > 0 {
        let red = hr_emit_reduction(vals[hr_root].ty);
        wvh_set(vt_h, get_new_vectorized_tree(wvh_get(vt_h), red));
    }
    if wvh_get(vt_h) < 0 {
        if !check_reused { hr_mark_analyzed_roots(); }
        return -1;
    }
    let vtree = wvh_get(vt_h);
    // FixBoolLogicalOps(LHS, RHS, RedOp1, RedOp2, InitStep)
    fn fix_bool_logical_ops(lhs0: i32, rhs0: i32, red1: i32, red2: i32, init: bool) -> i32, i32 {
        var lhs = lhs0;
        var rhs = rhs0;
        if !any_bool_logic { return lhs, rhs; }
        if hr_is_bool_logic_op(red1) && ((!init && lhs == vtree) || hr_rdx_operand(red1, 0) == lhs || is_guaranteed_not_to_be_poison(lhs, -1, 0)) {
            return lhs, rhs;
        }
        var need_freeze = lhs != vtree;
        if hr_is_bool_logic_op(red2) && ((!init && rhs == vtree) || hr_rdx_operand(red2, 0) == rhs || is_guaranteed_not_to_be_poison(rhs, -1, 0)) {
            var second = false;
            if (init || rhs != vtree) && hr_rdx_operand(red2, 0) == rhs {
                if hr_is_bool_logic_op(red1) && hr_rdx_operand(red1, 1) == red2 { second = true; }
                if !second {
                    for x in hr_ops0 { if is_inst(x) && hr_is_bool_logic_op(x) && hr_rdx_operand(x, 1) == red2 { second = true; break; } }
                }
                if !second {
                    for x in hr_ops1 { if is_inst(x) && hr_is_bool_logic_op(x) && hr_rdx_operand(x, 1) == red2 { second = true; break; } }
                }
            }
            if second {
                need_freeze = false;
            } else {
                return rhs, lhs;
            }
        }
        if need_freeze { lhs = vcb_freeze(lhs, ""); }
        return lhs, rhs;
    }
    // ExtraReductions
    var er_i: i32[>..<] = [];
    var er_v: i32[>..<] = [];
    er_i.push(hr_root);
    er_v.push(vtree);
    sh_clear(SH_HR_SEEN);
    for c in ngroups {
        for rv in lgroup(c) {
            if !sh_add(SH_HR_SEEN, rv as i64, 0) { continue; }
            let nops_ = hr_vv_lookup(rv);
            var l: i32[>..<] = [];
            hr_r2o_list(rv, l);
            if !hr_r2o_has(rv) { fatal("internal: SLP: ReducedValsToOps.at: no entry"); }
            let keep = if nops_ > l.len { 0 } else { l.len - nops_ };
            for k in keep { er_i.push(l[k]); er_v.push(rv); }
        }
    }
    var init_step = true;
    while er_i.len > 1 {
        // FinalGen(InstVals, InitStep)
        let sz = er_i.len;
        var ni: i32[>..<] = [];
        var nv: i32[>..<] = [];
        for k in sz / 2 + sz % 2 { ni.push(-1); nv.push(-1); }
        var j: i64 = 0;
        while j < (sz / 2) * 2 {
            let red_op = er_i[j + 1];
            vcb_dl = inst_get_md(red_op, 0);
            let rv1 = er_v[j];
            var s1 = rv1;
            if hr_tracked_has(rv1) { s1 = hr_tracked(rv1); }
            let rv2 = er_v[j + 1];
            var s2 = rv2;
            if hr_tracked_has(rv2) { s2 = hr_tracked(rv2); }
            let a, b = fix_bool_logical_ops(s1, s2, er_i[j], red_op, init_step);
            let extra = hr_create_op(a, b, "op.rdx");
            ni[j / 2] = er_i[j];
            nv[j / 2] = extra;
            j += 2;
        }
        if sz % 2 == 1 { ni[sz / 2] = er_i[sz - 1]; nv[sz / 2] = er_v[sz - 1]; }
        er_i.clear(); er_v.clear();
        for x in ni { er_i.push(x); }
        for x in nv { er_v.push(x); }
        init_step = false;
    }
    let result = er_v[0];
    rauw(hr_root, result);
    var vvas_vals: i32[>..<] = [];
    for lst in hr_nops_lists {
        var rdx_ops: i32[>..<] = [];
        if lst == 0 { for x in hr_ops0 { rdx_ops.push(x); } } else { for x in hr_ops1 { rdx_ops.push(x); } }
        for x in rdx_ops {
            if vals[x].first_use >= 0 { rauw(x, c_poison(vals[x].ty)); }
        }
        hr_vvas_vals(vvas_vals);
        slp_remove_instructions_and_operands_vvas(rdx_ops, vvas_vals);
    }
    return result;
}

// tryToReduceOrdered(V, DL, TTI, TLI, AC, DT): the reduced value, -1 = nullptr
fn hr_try_to_reduce_ordered() -> i32 {
    let wmark = wvh_mark();
    let saved_ip = sip_save();
    let saved_cf = vcb_cf;
    vcb_cf = true;
    vcb_tf = true;
    sip_set_inst(hr_root);
    hrb_fmf = 0;
    hr_vvas_h.clear(); hr_vvas_scale.clear(); hr_vvas_signed.clear(); hr_vvas_intree.clear();
    let r = hr_try_to_reduce_ordered_body();
    hrb_fmf = 0;
    vcb_cf = saved_cf;
    vcb_tf = false;
    sip_restore(saved_ip);
    wvh_release(wmark);
    return r;
}
fn hr_try_to_reduce_ordered_body() -> i32 {
    let rvmax: i64 = 128;
    sh_clear(SH_HR_TRK);
    for g in hr_rv_n.len {
        for v in hr_group(g) { if !sh_has(SH_HR_TRK, v as i64, 0) { sh_set(SH_HR_TRK, v as i64, 0, wvh_new(v, WVH_WEAK_TRACKING) as i64); } }
    }
    var cands: i32[>..<] = [];
    for x in hr_group(hr_rv_n.len - 1) { cands.push(x); }
    var rdx_fmf: u8 = FMF_FAST;
    for rv in cands {
        var l: i32[>..<] = [];
        hr_r2o_list(rv, l);
        for o in l { if is_fp_math_operator(o) { rdx_fmf = rdx_fmf & insts[inst_of(o)].fmf; } }
    }
    rdx_fmf = rdx_fmf & ~FMF_REASSOC;
    let elt = slp_vector_element_size(cands[0]);
    var maxelts = slp_bit_floor(slp_max_vreg / elt);
    if maxelts < rvmax { maxelts = rvmax; }
    if maxelts > 4 * rvmax { maxelts = 4 * rvmax; }
    let sty: i32 = vals[cands[0]].ty;
    fn vector_factor(w0: i64) -> i64 {
        var w = slp_floor_full_vector_number_of_elements(sty, w0);
        var tp = slp_widened_type(sty, w);
        var np = slp_number_of_parts(tp, sty, 0x7FFFFFFFFFFFFFFF);
        var nregs = tv_number_of_registers(tv_register_class_for_type(true, tp));
        while np > nregs {
            w = slp_bit_floor(w - 1);
            tp = slp_widened_type(sty, w);
            np = slp_number_of_parts(tp, sty, 0x7FFFFFFFFFFFFFFF);
            nregs = tv_number_of_registers(tv_register_class_for_type(true, tp));
        }
        if np > nregs / 2 { w = slp_bit_floor(w); }
        return w;
    }
    var ignore: i32[>..<] = [];
    sh_clear(SH_HR_IGN);
    for x in hr_ops0 { if sh_add(SH_HR_IGN, x as i64, 0) { ignore.push(x); } }
    for x in hr_ops1 { if sh_add(SH_HR_IGN, x as i64, 0) { ignore.push(x); } }
    var success_start: i64 = 0;
    var success_width: i64 = 0;
    var success_root: i32 = -1;
    let none_v: i32[1] = [0];
    let none_n: i64[1] = [0];
    fn try_window(start: i64, width: i64) -> bool {
        var vl: i32[>..<] = [];
        for x in cands[start..start + width] { vl.push(x); }
        if slp_are_analyzed_reduction_vals(vl) { return false; }
        for x in vl { if is_inst(x) && slp_is_deleted(x) { return false; } }
        slp_build_tree(vl, true, ignore);
        if slp_is_tree_tiny_and_not_fully_vectorizable(true) {
            slp_analyzed_reduction_vals(vl);
            return false;
        }
        slp_reorder_bottom_to_top(false);
        var local_ext: i32[>..<] = [];
        sh_clear(SH_HR_EXT);
        fn ext_add(v: i32) { if sh_add(SH_HR_EXT, v as i64, 0) { local_ext.push(v); } }
        ext_add(hr_root);
        for c in cands.len {
            if c >= start && c < start + width { continue; }
            if is_inst(cands[c]) { ext_add(cands[c]); }
        }
        sh_clear(SH_UILMM);
        slp_transform_nodes();
        slp_compute_minimum_value_sizes();
        let tree_cost = slp_calculate_tree_cost_and_trim(vl, hr_root);
        slp_eu_clear();
        sh_clear(SH_EXTRA);
        for x in local_ext { sh_add(SH_EXTRA, x as i64, 0); }
        slp_build_external_uses();
        let rdx_cost = hr_reduction_cost(vl, none_v[..0], none_n[..0], false, rdx_fmf);
        let cost = slp_get_tree_cost(tree_cost, vl, rdx_cost, hr_root);
        if slp_dbg_on { errs("SLP: Found cost = "); slp_errs_cost(cost); errs(" for ordered reduction\n"); slp_dbg_flush(); }
        if !tc_valid(cost) || cost > -slp_threshold() {
            slp_analyzed_reduction_vals(vl);
            return false;
        }
        if slp_dbg_on { errs("SLP: Vectorizing ordered reduction at cost:"); slp_errs_cost(cost); errs(". (HorRdx)\n"); slp_dbg_flush(); }
        hrb_fmf = rdx_fmf;
        let hr_ip = sip_save();
        success_root = slp_vectorize_tree_rdx(hr_root, none_v[..0]);
        vcb_tf = true;
        slp_changed = true;
        sip_restore(hr_ip);
        success_start = start;
        success_width = width;
        return true;
    }
    let n = cands.len;
    var width = n;
    if !slp_vectorize_non_pow2() || !slp_is_pow2(width + 1) { width = vector_factor(width); }
    if maxelts < width { width = maxelts; }
    while width >= hr_limit {
        if try_window(0, width) { break; }
        let back = n - width;
        if back != 0 && try_window(back, width) { break; }
        width--;
        if width > 1 { width = vector_factor(width); }
    }
    if success_root < 0 {
        hr_mark_analyzed_roots();
        return -1;
    }
    let dest: i32 = vals[hr_root].ty;
    let vt_h = wvh_new(-1, WVH_WEAK_TRACKING);
    for rv in cands[..success_start] {
        vcb_dl = inst_get_md(hr_r2o_front(rv), 0);
        if wvh_get(vt_h) < 0 { wvh_set(vt_h, hr_tracked(rv)); }
        else { wvh_set(vt_h, hr_create_op(wvh_get(vt_h), hr_tracked(rv), "op.rdx")); }
    }
    vcb_dl = inst_get_md(hr_root, 0);
    wvh_set(vt_h, hr_create_single_op_start(success_root, 1, false, dest, false, wvh_get(vt_h)));
    for rv in cands[(success_start + success_width)..cands.len] {
        vcb_dl = inst_get_md(hr_r2o_front(rv), 0);
        wvh_set(vt_h, hr_create_op(wvh_get(vt_h), hr_tracked(rv), "op.rdx"));
    }
    let result = wvh_get(vt_h);
    rauw(hr_root, result);
    for lst in hr_nops_lists {
        var rdx_ops: i32[>..<] = [];
        if lst == 0 { for x in hr_ops0 { rdx_ops.push(x); } } else { for x in hr_ops1 { rdx_ops.push(x); } }
        for x in rdx_ops {
            if vals[x].first_use >= 0 { rauw(x, c_poison(vals[x].ty)); }
        }
        slp_remove_instructions_and_operands(rdx_ops);
    }
    return result;
}
// TryToReduce(Inst) of vectorizeHorReduction: the reduced value or -1
fn slp_try_to_reduce_inst(inst: i32) -> i32 {
    if sh_has(SH_ANRR, inst as i64, 0) { return -1; }
    if !slp_is_reduction_candidate(inst) { return -1; }
    hr_limit = if slp_vectorize_non_pow2() { 3 } else { 4 };
    var res: i32 = -1;
    if hr_match_associative(inst) {
        let red = hr_try_to_reduce();
        if red >= 0 { if red != inst { return red; } res = red; }
    }
    if iop(inst) == OP_FADD {
        if hr_match_ordered(inst, true) {
            let red = hr_try_to_reduce_ordered();
            if red >= 0 { if red != inst { return red; } res = red; }
        }
        if hr_match_ordered(inst, false) {
            let red = hr_try_to_reduce_ordered();
            if red >= 0 { return red; }
        }
    }
    return res;
}
