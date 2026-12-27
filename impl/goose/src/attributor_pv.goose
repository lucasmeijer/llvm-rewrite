// AAPotentialValues (PotentialLLVMValuesState; AAPotentialValuesImpl / Floating / Argument / Returned /
// CallSiteReturned) of llvm/lib/Transforms/IPO/AttributorAttributes.cpp, and the simplification side of
// llvm/lib/Transforms/IPO/Attributor.cpp (getAssumedSimplifiedValues, getAssumedSimplified, getAssumedConstant,
// translateArgumentToCallSiteContent) with the AA:: helpers getWithType, combineOptionalValuesInAAValueLatice and
// isValidAtPosition.
//
// State: aas[i].s is the validity (BooleanState); h0 the set (a SetVector of items, 3 entries each: value,
// context instruction, scope), b0 the undef flag, u0 AAPotentialValuesReturned::ReturnedArg + 1.
import std;
import ir;
import irutil;
import calls;
import instinfo;
import gen_attrs;
import gen_iids;
import vt;
import domtree;
import cycleinfo;
import tli;
import constfold;
import instsimplify;
import attributor;
import attributor_query;
import attributor_aas;
import attributor_fn;
import attributor_dead;

// ---------------------------------------------------------------------------------------------
// The state

fn pv_construct(i: i32) { let h = av_new(); aas[i].h0 = h; aas[i].b0 = false; aas[i].u0 = 0; }
fn pv_n(i: i32) -> i64 { av_len(aas[i].h0) / 3 }
fn pv_item_v(i: i32, k: i64) -> i32 { av_geti(aas[i].h0, 3 * k) }
fn pv_item_ctx(i: i32, k: i64) -> i32 { av_geti(aas[i].h0, 3 * k + 1) }
fn pv_item_s(i: i32, k: i64) -> u8 { av_get(aas[i].h0, 3 * k + 2) as u8 }
fn pv_returned_arg(i: i32) -> i32 { (aas[i].u0 as i64 - 1) as i32 }

// PotentialValuesState::unionAssumed(MemberTy) on a set h (with its validity / undef flags)
fn pv_set_union(h: i32, valid: bool, v: i32, ctx: i32, s: u8) {
    if !valid { return; }
    for k in av_len(h) / 3 {
        if av_geti(h, 3 * k) == v && av_geti(h, 3 * k + 1) == ctx && av_get(h, 3 * k + 2) == (s as i64) { return; }
    }
    av_push(h, v as i64);
    av_push(h, ctx as i64);
    av_push(h, s as i64);
}
fn pv_union_item(i: i32, v: i32, ctx: i32, s: u8) {
    pv_set_union(aas[i].h0, bs_is_valid(aas[i].s), v, ctx, s);
    if pv_n(i) > 0 { aas[i].b0 = false; }
}

// A snapshot for PotentialValuesState::operator== (a copy of the set)
struct PVS { valid: bool, undef: bool, h: i32 }
fn pv_snapshot(i: i32) -> PVS { PVS { valid: aa_is_valid(i), undef: aas[i].b0, h: av_dup(aas[i].h0) } }
fn pv_same_as(i: i32, s: PVS) -> bool {
    let valid = aa_is_valid(i);
    if valid != s.valid { return false; }
    if !valid { return true; }
    if aas[i].b0 != s.undef { return false; }
    let a = aas[i].h0;
    if av_len(a) != av_len(s.h) { return false; }
    for k in av_len(a) { if av_get(a, k) != av_get(s.h, k) { return false; } }
    return true;
}

// askForAssumedConstant<AAType>: OV_NOVAL, -1 (nullptr) or the constant
recursive fn atr_ask_for_assumed_constant(k: u8, q: i32, p: Irp, ty: i32) -> i32 {
    if !ty_is_int(ty) { return -1; }
    let o = atr_get_aa(k, p, q, DEP_NONE);
    if o < 0 { return -1; }
    var c: i32 = -1;
    if k == AAK_VALUE_CONSTANT_RANGE { c = vcr_get_assumed_constant(o, -1); } else { c = pcv_get_assumed_constant(o); }
    if c == OV_NOVAL { atr_record_dependence(o, q, DEP_OPTIONAL); return OV_NOVAL; }
    if c >= 0 { atr_record_dependence(o, q, DEP_OPTIONAL); return c; }
    return -1;
}
// askOtherAA<AAType>
recursive fn pv_ask_other_aa(k: u8, q: i32, p: Irp, ty: i32) -> i32 {
    let v = irp_assoc_value(p);
    if is_constant(v) { return v; }
    let c = atr_ask_for_assumed_constant(k, q, p, ty);
    if c == OV_NOVAL { return OV_NOVAL; }
    if c >= 0 {
        let cc = atr_get_with_type(c, ty);
        if cc >= 0 { return cc; }
    }
    return -1;
}

// AAPotentialValuesImpl::addValue into the set h of AA i (valid: the set's validity)
recursive fn pv_add_value_to(i: i32, h: i32, valid: bool, v: i32, ctx0: i32, s0: u8, anchor: i32) {
    var ctx = ctx0;
    var s = s0;
    var vp = irp_value(v);
    if ctx >= 0 && irp_is_call(ctx) {
        for k in cb_nargs(ctx) {
            if cb_arg(ctx, k) != v { continue; }
            vp = irp_cs_argument(ctx, k);
            break;
        }
    }
    var vptr = v;
    if ty_is_int(irp_assoc_type(vp)) {
        let ty = irp_assoc_type(aas[i].pos);
        let sv = pv_ask_other_aa(AAK_VALUE_CONSTANT_RANGE, i, vp, ty);
        if sv == -1 {
            let pc = atr_get_aa(AAK_POTENTIAL_CONSTANT_VALUES, vp, i, DEP_OPTIONAL);
            if pc >= 0 && aa_is_valid(pc) {
                let n = pcv_n(pc);
                for k in n { let c = pcv_const_at(pc, k, ty); pv_set_union(h, valid, c, -1, s); }
                if pcv_undef(pc) { pv_set_union(h, valid, c_undef(ty), -1, s); }
                return;
            }
        }
        if sv == OV_NOVAL { return; }
        if sv >= 0 { vptr = sv; }
    }
    if vals[vptr].kind == VK_CINT { ctx = -1; }
    if !atr_is_valid_in_scope(vptr, anchor) { s |= AA_INTER; }
    pv_set_union(h, valid, vptr, ctx, s);
}
recursive fn pv_add(i: i32, v: i32, ctx: i32, s: u8) {
    pv_add_value_to(i, aas[i].h0, bs_is_valid(aas[i].s), v, ctx, s, irp_anchor_scope(aas[i].pos));
    if pv_n(i) > 0 { aas[i].b0 = false; }
}

// AAPotentialValuesImpl::indicatePessimisticFixpoint (the state is reset to {assoc value, AnyScope})
fn pv_impl_pessimistic(i: i32) {
    av_clear(aas[i].h0);
    aas[i].b0 = false;
    aas[i].s = bs_new(1);
    let p = aas[i].pos;
    pv_union_item(i, irp_assoc_value(p), irp_ctx_i(p), AA_ANY);
    aas[i].s = bs_optimistic(aas[i].s);
}

// recurseForValue
recursive fn pv_recurse_for_value(i: i32, p: Irp, s: u8) -> bool {
    let keys = av_new();   // (v, ctx, scope) triples
    let scopes: u8[2] = [AA_INTRA, AA_INTER];
    for cs in scopes {
        if (cs & s) == 0 { continue; }
        var uai = false;
        let m = at_mark();
        if !atr_get_assumed_simplified_values(p, i, cs, uai, true) { at_release(m); return false; }
        var j = m;
        while j < at_stk.len {
            let v = at_stk[j] as i32;
            let c = at_stk[j + 1] as i32;
            j += 2;
            var found: i64 = -1;
            for k in av_len(keys) / 3 { if av_geti(keys, 3 * k) == v && av_geti(keys, 3 * k + 1) == c { found = k; break; } }
            if found < 0 { av_push(keys, v as i64); av_push(keys, c as i64); av_push(keys, cs as i64); }
            else { av_set(keys, 3 * found + 2, av_get(keys, 3 * found + 2) + (cs as i64)); }
        }
        at_release(m);
    }
    for k in av_len(keys) / 3 { pv_add(i, av_geti(keys, 3 * k), av_geti(keys, 3 * k + 1), av_get(keys, 3 * k + 2) as u8); }
    return true;
}
// giveUpOnIntraprocedural
recursive fn pv_give_up_on_intraprocedural(i: i32) {
    let nh = av_new();
    let anchor = irp_anchor_scope(aas[i].pos);
    let n = pv_n(i);
    for k in n {
        if pv_item_s(i, k) == AA_INTRA { continue; }
        pv_add_value_to(i, nh, true, pv_item_v(i, k), pv_item_ctx(i, k), AA_INTER, anchor);
    }
    let p = aas[i].pos;
    pv_add_value_to(i, nh, true, irp_assoc_value(p), irp_ctx_i(p), AA_INTRA, anchor);
    aas[i].h0 = nh;
    aas[i].b0 = false;
    aas[i].s = bs_new(1);
}

// AAPotentialValuesImpl::getAssumedSimplifiedValues: pushes (value, ctx) pairs on at_stk
recursive fn pv_get_assumed_simplified_values(i: i32, s: u8, recurse: bool) -> bool {
    if !aa_is_valid(i) { return false; }
    var uai = false;
    let items = av_dup(aas[i].h0);
    for k in av_len(items) / 3 {
        let v = av_geti(items, 3 * k);
        let c = av_geti(items, 3 * k + 1);
        let sc = av_get(items, 3 * k + 2) as u8;
        if (sc & s) == 0 { continue; }
        if recurse && (is_phi(v) || (is_inst(v) && iop(v) == OP_SELECT)) {
            if atr_get_assumed_simplified_values(irp_inst(v), i, s, uai, true) { continue; }
        }
        at_stk.push(v as i64);
        at_stk.push(c as i64);
    }
    return true;
}
// AAPotentialValues::getSingleValue over the pairs at_stk[m..]
recursive fn pv_get_single_value(p: Irp, m: i64) -> i32 {
    let ty = irp_assoc_type(p);
    var v = OV_NOVAL;
    var j = m;
    while j < at_stk.len {
        v = atr_combine_optional_values(v, at_stk[j] as i32, ty);
        if v == -1 { break; }
        j += 2;
    }
    if v == OV_NOVAL { return c_undef(ty); }
    return v;
}

recursive fn pv_initialize(i: i32) {
    let p = aas[i].pos;
    let pk = aas[i].pk;
    if pk == IPK_ARGUMENT {
        if atr_arg_has_pointee_in_memory_value_attr(irp_assoc_value(p)) { aa_pessimistic(i); }
        return;
    }
    if pk == IPK_RETURNED { pv_returned_initialize(i); return; }
    if atr_has_simplification_callback(p) { aa_pessimistic(i); return; }
    let stripped = atr_strip_pointer_casts(irp_assoc_value(p));
    if is_constant(stripped) && vals[stripped].kind != VK_CEXPR {
        pv_add(i, stripped, irp_ctx_i(p), AA_ANY);
        aa_optimistic(i);
    }
}
// Argument::hasPointeeInMemoryValueAttr
fn atr_arg_has_pointee_in_memory_value_attr(a: i32) -> bool {
    if !ty_is_ptr(vals[a].ty as i32) { return false; }
    let s = arg_attrs(a);
    return aset_has(s, AK_ByVal) || aset_has(s, AK_StructRet) || aset_has(s, AK_InAlloca) || aset_has(s, AK_Preallocated) || aset_has(s, AK_ByRef);
}

recursive fn pv_update(i: i32) -> bool {
    let pk = aas[i].pk;
    if pk == IPK_ARGUMENT { return pv_argument_update(i); }
    if pk == IPK_RETURNED { return pv_returned_update(i); }
    if pk == IPK_CS_RETURNED { return pv_cs_returned_update(i); }
    if pk == IPK_FUNCTION || pk == IPK_CALL_SITE { return aa_pessimistic(i); }
    let before = pv_snapshot(i);
    pv_generic_value_traversal(i, irp_assoc_value(aas[i].pos));
    return !pv_same_as(i, before);
}

// ---------------------------------------------------------------------------------------------
// AAPotentialValuesFloating: the worklist is a vector of (value, ctx, scope) triples

fn pv_work_push(w: i32, v: i32, ctx: i32, s: u8) { av_push(w, v as i64); av_push(w, ctx as i64); av_push(w, s as i64); }

// pushes the simplified values of v (or v itself) as pairs; true if there are none
recursive fn pv_cmp_get_vals(i: i32, v: i32, ctx: i32, uai: bool&) -> bool {
    let m = at_stk.len;
    if !atr_get_assumed_simplified_values(irp_value_ctx(v, aas[i].pos.ctx), i, AA_INTRA, uai, true) {
        at_stk.resize(m);
        at_stk.push(v as i64);
        at_stk.push(ctx as i64);
    }
    return at_stk.len == m;
}
fn cmp_is_true_when_equal(p: i64) -> bool {
    // CmpInst::isTrueWhenEqual: ICMP_EQ/UGE/ULE/SGE/SLE, FCMP_UEQ/UGE/ULE/OEQ/OGE/OLE/TRUE
    return p == 32 || p == 35 || p == 37 || p == 39 || p == 41 || p == 1 || p == 3 || p == 5 || p == 9 || p == 11 || p == 13 || p == 15;
}
fn cmp_is_false_when_equal(p: i64) -> bool {
    // ICMP_NE/UGT/ULT/SGT/SLT, FCMP_ONE/OGT/OLT/UNE/UGT/ULT/FALSE
    return p == 33 || p == 34 || p == 36 || p == 38 || p == 40 || p == 6 || p == 2 || p == 4 || p == 14 || p == 10 || p == 12 || p == 0;
}
recursive fn pv_handle_cmp(i: i32, cmp: i32, lhs: i32, rhs: i32, pred: i64, ctx: i32, s: u8) -> bool {
    var uai = false;
    let m = at_mark();
    if pv_cmp_get_vals(i, lhs, ctx, uai) { at_release(m); return true; }
    let m2 = at_stk.len;
    if pv_cmp_get_vals(i, rhs, ctx, uai) { at_release(m); return true; }
    let e = at_stk.len;
    let f = if is_inst(cmp) { inst_func(cmp) } else { -1 };
    if f >= 0 { dt_get(f, DT_DOM); tli_cur_fn = f; }
    let q = sq_new(if is_inst(cmp) { cmp } else { -1 });
    var j = m;
    while j < m2 {
        let lv = at_stk[j] as i32;
        j += 2;
        var k = m2;
        while k < e {
            let rv = at_stk[k] as i32;
            k += 2;
            if !pv_check_pair(i, cmp, lhs, rhs, lv, rv, pred, s, q) { at_release(m); return false; }
        }
    }
    at_release(m);
    return true;
}
recursive fn pv_check_pair(i: i32, cmp: i32, lhs: i32, rhs: i32, lv: i32, rv: i32, pred: i64, s: u8, q: SQ) -> bool {
    if is_undef_or_poison(lv) || is_undef_or_poison(rv) {
        pv_add(i, c_undef(vals[cmp].ty as i32), -1, s);
        return true;
    }
    if lv == rv && (cmp_is_true_when_equal(pred) || cmp_is_false_when_equal(pred)) {
        pv_add(i, c_int(T_I1, if cmp_is_true_when_equal(pred) { 1 } else { 0 }), -1, s);
        return true;
    }
    let tl = atr_get_with_type(lv, vals[lhs].ty as i32);
    let tr = atr_get_with_type(rv, vals[rhs].ty as i32);
    if tl >= 0 && tr >= 0 {
        let nv = simplify_cmp(pred, tl, tr, q, RECURSION_LIMIT);
        if nv >= 0 && nv != cmp {
            pv_add(i, nv, -1, s);
            return true;
        }
    }
    if pred != 32 && pred != 33 { return false; }
    let lnull = vals[lv].kind == VK_CNULL;
    let rnull = vals[rv].kind == VK_CNULL;
    if !lnull && !rnull { return false; }
    let ptr = if lnull { rv } else { lv };
    if !atr_has_assumed(AK_NonNull, i, irp_value(ptr), DEP_REQUIRED) { return false; }
    pv_add(i, c_int(T_I1, if pred == 33 { 1 } else { 0 }), -1, s);
    return true;
}

recursive fn pv_handle_select(i: i32, si: i32, ctx: i32, s: u8, work: i32) -> bool {
    var uai = false;
    let c = atr_get_assumed_constant(irp_value(op(si, 0)), i, uai);
    if c == OV_NOVAL || (c >= 0 && is_undef_or_poison(c)) { return true; }
    if c >= 0 && vals[c].kind == VK_CINT {
        if cint_is_zero(c) { pv_work_push(work, op(si, 2), ctx, s); } else { pv_work_push(work, op(si, 1), ctx, s); }
    } else if si == irp_assoc_value(aas[i].pos) {
        pv_work_push(work, op(si, 1), ctx, s);
        pv_work_push(work, op(si, 2), ctx, s);
    } else {
        let sv = atr_get_assumed_simplified(irp_inst(si), i, uai, s);
        if sv == OV_NOVAL { return true; }
        if sv >= 0 { pv_add(i, sv, ctx, s); return true; }
        return false;
    }
    return true;
}

recursive fn pv_handle_load(i: i32, li: i32, ctx: i32, s: u8, work: i32) -> bool {
    var uai = false;
    let copies = av_new();
    let origins = av_new();
    if !atr_get_potentially_loaded_values(li, copies, origins, i, uai, true) { return false; }
    if atr_is_only_used_by_assume(li) {
        for k in av_len(origins) {
            let o = av_geti(origins, k);
            if o < 0 || (iop(o) == OP_CALL && call_iid(o) == IID_assume) { continue; }
            if iop(o) == OP_STORE {
                if atr_is_assumed_dead_use(vals[o].ops, i, -1, uai, false, DEP_OPTIONAL) { continue; }
                return false;
            }
            if atr_is_assumed_dead_inst(o, i, -1, uai, false, DEP_OPTIONAL, false) { continue; }
            return false;
        }
    }
    let anchor = irp_anchor_scope(aas[i].pos);
    let scope_is_local = (s & AA_INTRA) != 0;
    var all_local = scope_is_local;
    for k in av_len(copies) {
        let pc = av_geti(copies, k);
        if !atr_is_valid_in_scope(pc, anchor) { all_local = false; }
        if !atr_is_dynamically_unique(i, pc) { return false; }
    }
    for k in av_len(copies) {
        let pc = av_geti(copies, k);
        if all_local { pv_work_push(work, pc, ctx, s); } else { pv_work_push(work, pc, ctx, AA_INTER); }
    }
    if !all_local && scope_is_local { pv_add(i, li, ctx, AA_INTRA); }
    return true;
}

// the liveness AAs of the traversal: a vector of (function, liveness AA, any dead) triples
recursive fn pv_get_liveness(i: i32, f: i32, livs: i32) -> i64 {
    for k in av_len(livs) / 3 { if av_geti(livs, 3 * k) == f { return k; } }
    let lv = atr_get_aa(AAK_IS_DEAD, irp_function(f), i, DEP_NONE);
    av_push(livs, f as i64);
    av_push(livs, lv as i64);
    av_push(livs, 0);
    return av_len(livs) / 3 - 1;
}
recursive fn pv_handle_phi(i: i32, phi: i32, ctx: i32, s: u8, work: i32, livs: i32) -> bool {
    if phi == irp_assoc_value(aas[i].pos) {
        let li = pv_get_liveness(i, inst_func(phi), livs);
        let lv = av_geti(livs, 3 * li + 1);
        let f = inst_func(phi);
        let have_ci = atr_ci(f);
        var c: i32 = -1;
        let cycle_phi = atr_may_be_in_cycle(have_ci, phi, true, c);
        let n = phi_nincoming(phi);
        for u in n {
            let inc = phi_block(phi, u);
            if lv >= 0 && dead_is_edge_dead(lv, inc, inst_parent(phi)) { av_set(livs, 3 * li + 2, 1); continue; }
            let v = phi_value(phi, u);
            if v == phi { continue; }
            if cycle_phi && is_inst(v) && (c < 0 || cycle_contains(c, inst_parent(v))) { return false; }
            pv_work_push(work, v, block_terminator(inc), s);
        }
        return true;
    }
    var uai = false;
    let sv = atr_get_assumed_simplified(irp_inst(phi), i, uai, s);
    if sv == OV_NOVAL { return true; }
    if sv < 0 { return false; }
    pv_add(i, sv, phi, s);
    return true;
}
// CycleInfo of a function (the CGSCC and module passes compute it)
fn atr_ci(f: i32) -> bool { if at_cached_only { return false; } ci_get(f); return true; }
// mayBeInCycle: c receives the cycle
fn atr_may_be_in_cycle(have_ci: bool, x: i32, header_only: bool, c: i32&) -> bool {
    if !have_ci { return true; }
    let cy = ci_cycle_for(inst_parent(x));
    if cy < 0 { return false; }
    c = cy;
    if header_only { return cycle_header(cy) == inst_parent(x); }
    return true;
}

recursive fn pv_handle_generic_inst(i: i32, x: i32, ctx: i32, s: u8, work: i32) -> bool {
    var some = false;
    var uai = false;
    let n = nops(x);
    let nops_v = av_new();
    for k in n {
        let o = op(x, k);
        let so = atr_get_assumed_simplified(irp_value_ctx(o, aas[i].pos.ctx), i, uai, AA_INTRA);
        if so == OV_NOVAL { return true; }
        let nv = if so >= 0 { so } else { o };
        av_push(nops_v, nv as i64);
        if nv != o { some = true; }
    }
    if !some { return false; }
    let f = inst_func(x);
    dt_get(f, DT_DOM);
    tli_cur_fn = f;
    let mark = is_ops.len;
    for k in n { is_ops.push(av_geti(nops_v, k)); }
    let nv = simplify_inst_with_ops(x, mark, n, sq_new(x), RECURSION_LIMIT);
    is_ops.resize(mark);
    if nv < 0 || nv == x { return false; }
    pv_work_push(work, nv, ctx, s);
    return true;
}

recursive fn pv_simplify_instruction(i: i32, x: i32, ctx: i32, s: u8, work: i32, livs: i32) -> bool {
    let o = iop(x);
    if o == OP_ICMP || o == OP_FCMP { return pv_handle_cmp(i, x, op(x, 0), op(x, 1), insts[inst_of(x)].pred as i64, ctx, s); }
    if o == OP_SELECT { return pv_handle_select(i, x, ctx, s, work); }
    if o == OP_PHI { return pv_handle_phi(i, x, ctx, s, work, livs); }
    if o == OP_LOAD { return pv_handle_load(i, x, ctx, s, work); }
    return pv_handle_generic_inst(i, x, ctx, s, work);
}

// genericValueTraversal
recursive fn pv_generic_value_traversal(i: i32, initial: i32) {
    let livs = av_new();
    let visited = ah_new_map();
    let work = av_new();
    let p = aas[i].pos;
    let actx = irp_ctx_i(p);
    pv_work_push(work, initial, actx, AA_ANY);
    var iteration: i64 = 0;
    while av_len(work) > 0 {
        let s = av_pop(work) as u8;
        let ctx = av_pop(work) as i32;
        let v = av_pop(work) as i32;
        let key = ((v as u64) << 33) | (((ctx + 1) as u64) << 2) | (s as u64);
        if !ah_add(visited, key) { continue; }
        iteration += 1;
        if iteration - 1 >= at_max_potential_values_iterations {
            pv_add(i, v, ctx, s);
            continue;
        }
        var nv: i32 = -1;
        if ty_is_ptr(vals[v].ty as i32) {
            nv = atr_get_with_type(atr_strip_pointer_casts(v), vals[v].ty as i32);
        } else if irp_is_call(v) {
            let callee = cb_callee(v);
            if vals[callee].kind == VK_FUNC {
                for k in func_nargs(callee) {
                    if arg_has_attr(func_arg(callee, k), AK_Returned) { nv = cb_arg(v, k); break; }
                }
            }
        }
        if nv >= 0 && nv != v { pv_work_push(work, nv, ctx, s); continue; }
        if is_inst(v) {
            if pv_simplify_instruction(i, v, ctx, s, work, livs) { continue; }
        }
        if v != initial || vals[v].kind == VK_ARG {
            if pv_recurse_for_value(i, irp_value(v), s) { continue; }
        }
        if v == initial && ctx == actx { aa_pessimistic(i); return; }
        pv_add(i, v, ctx, s);
    }
    for k in av_len(livs) / 3 { if av_get(livs, 3 * k + 2) != 0 { atr_record_dependence(av_geti(livs, 3 * k + 1), i, DEP_OPTIONAL); } }
}

// AAPotentialValuesArgument::updateImpl
recursive fn pv_argument_update(i: i32) -> bool {
    let before = pv_snapshot(i);
    let argno = irp_callee_arg_no(aas[i].pos);
    var uai = false;
    let pairs = av_new();
    let ok = atr_check_call_sites(i, true, uai) { acs => pv_collect_cs_arg(i, acs, argno, pairs, uai) };
    if !ok { return aa_pessimistic(i); }
    let f = irp_assoc_fn(aas[i].pos);
    var any_non_local = false;
    for k in av_len(pairs) / 2 {
        let v = av_geti(pairs, 2 * k);
        let c = av_geti(pairs, 2 * k + 1);
        if is_constant(v) { pv_add(i, v, c, AA_ANY); continue; }
        if !atr_is_dynamically_unique(i, v) { return aa_pessimistic(i); }
        if vals[v].kind == VK_ARG && arg_parent(v) == f { pv_add(i, v, c, AA_ANY); continue; }
        pv_add(i, v, c, AA_INTER);
        any_non_local = true;
    }
    if any_non_local { pv_give_up_on_intraprocedural(i); }
    return !pv_same_as(i, before);
}
recursive fn pv_collect_cs_arg(i: i32, acs: Acs, argno: i64, pairs: i32, uai: bool&) -> bool {
    let cp = irp_acs_argument(acs, argno);
    if irp_kind(cp) == IPK_INVALID { return false; }
    let m = at_mark();
    if !atr_get_assumed_simplified_values(cp, i, AA_INTER, uai, true) { at_release(m); return false; }
    for j in m..at_stk.len { av_push(pairs, at_stk[j]); }
    at_release(m);
    return aa_is_valid(i);
}

// AAPotentialValuesReturned
recursive fn pv_returned_initialize(i: i32) {
    let f = irp_assoc_fn(aas[i].pos);
    if f < 0 || func_is_decl(f) || ty_kind(ty_fn_ret(globs[glob_of(f)].vty)) == TK_VOID { aa_pessimistic(i); return; }
    for k in func_nargs(f) {
        let a = func_arg(f, k);
        if arg_has_attr(a, AK_Returned) {
            pv_add_value_to(i, aas[i].h0, bs_is_valid(aas[i].s), a, -1, AA_ANY, f);
            aas[i].u0 = (a + 1) as u64;
            break;
        }
    }
    if !atr_is_ipo_amendable(f) || atr_has_simplification_callback(aas[i].pos) {
        if pv_returned_arg(i) < 0 { aa_pessimistic(i); } else { aa_optimistic(i); }
    }
}
recursive fn pv_returned_handle(i: i32, v: i32, ctx: i32, add_values: bool, anchor: i32, uai: bool&) -> bool {
    let scopes: u8[2] = [AA_INTER, AA_INTRA];
    for s in scopes {
        let m = at_mark();
        if !atr_get_assumed_simplified_values(irp_value(v), i, s, uai, true) { at_release(m); return false; }
        if !add_values { at_release(m); continue; }
        var all_inter_are_intra = false;
        if s == AA_INTER {
            all_inter_are_intra = true;
            var j = m;
            while j < at_stk.len { if !atr_is_valid_in_scope(at_stk[j] as i32, anchor) { all_inter_are_intra = false; break; } j += 2; }
        }
        let pairs = av_new();
        for j in m..at_stk.len { av_push(pairs, at_stk[j]); }
        at_release(m);
        for k in av_len(pairs) / 2 {
            let pvv = av_geti(pairs, 2 * k);
            let pc = av_geti(pairs, 2 * k + 1);
            pv_add_value_to(i, aas[i].h0, bs_is_valid(aas[i].s), pvv, if pc >= 0 { pc } else { ctx }, if all_inter_are_intra { AA_ANY } else { s }, anchor);
        }
        if pv_n(i) > 0 { aas[i].b0 = false; }
        if all_inter_are_intra { break; }
    }
    return true;
}
recursive fn pv_returned_update(i: i32) -> bool {
    let before = pv_snapshot(i);
    var uai = false;
    let anchor = irp_anchor_scope(aas[i].pos);
    let ra = pv_returned_arg(i);
    if ra >= 0 {
        pv_returned_handle(i, ra, -1, true, anchor, uai);
    } else {
        let rops: i64[1] = [OP_RET];
        let ok = atr_check_insts(i, rops, uai, true, false) { ri => pv_returned_handle_ret(i, ri, anchor, uai) };
        if !ok { return aa_pessimistic(i); }
    }
    return !pv_same_as(i, before);
}
recursive fn pv_returned_handle_ret(i: i32, ri: i32, anchor: i32, uai: bool&) -> bool {
    var add = true;
    let rv = op(ri, 0);
    if is_phi(rv) || (is_inst(rv) && iop(rv) == OP_SELECT) {
        pv_add_value_to(i, aas[i].h0, bs_is_valid(aas[i].s), rv, ri, AA_ANY, anchor);
        aas[i].b0 = false;
        add = false;
    }
    return pv_returned_handle(i, rv, ri, add, anchor, uai);
}

// AAPotentialValuesCallSiteReturned::updateImpl
recursive fn pv_cs_returned_update(i: i32) -> bool {
    let before = pv_snapshot(i);
    let callee = irp_assoc_fn(aas[i].pos);
    if callee < 0 { return aa_pessimistic(i); }
    var uai = false;
    let cb = irp_ctx_i(aas[i].pos);
    if insts[inst_of(cb)].pred == 2 && !atr_is_assumed_dead_irp(irp_inst(cb), i, -1, uai, false, DEP_OPTIONAL) { return aa_pessimistic(i); }
    let caller = inst_func(cb);
    if !pv_cs_add_scope(i, callee, cb, caller, AA_INTRA, uai) { return aa_pessimistic(i); }
    if !pv_cs_add_scope(i, callee, cb, caller, AA_INTER, uai) { return aa_pessimistic(i); }
    return !pv_same_as(i, before);
}
recursive fn pv_cs_add_scope(i: i32, callee: i32, cb: i32, caller: i32, s: u8, uai: bool&) -> bool {
    let m = at_mark();
    if !atr_get_assumed_simplified_values(irp_returned(callee), i, s, uai, true) { at_release(m); return false; }
    let pairs = av_new();
    for j in m..at_stk.len { av_push(pairs, at_stk[j]); }
    at_release(m);
    for k in av_len(pairs) / 2 {
        var v = av_geti(pairs, 2 * k);
        let cv = atr_translate_argument_to_call_site_content(v, cb, i, uai);
        if cv == OV_NOVAL { continue; }
        if cv >= 0 { v = cv; }
        if cv >= 0 && atr_is_dynamically_unique(i, v) {
            if pv_recurse_for_value(i, irp_value(v), s) { continue; }
        }
        if s == AA_INTRA && !atr_is_valid_in_scope(v, caller) {
            pv_give_up_on_intraprocedural(i);
            return true;
        }
        pv_add(i, v, cb, s);
    }
    return true;
}

recursive fn pv_manifest(i: i32) -> bool {
    let p = aas[i].pos;
    if aas[i].pk == IPK_RETURNED { return pv_returned_manifest(i); }
    let scopes: u8[2] = [AA_INTER, AA_INTRA];
    for s in scopes {
        let m = at_mark();
        if !pv_get_assumed_simplified_values(i, s, false) { at_release(m); continue; }
        let old = irp_assoc_value(p);
        if is_undef_or_poison(old) { at_release(m); continue; }
        let nv = pv_get_single_value(p, m);
        at_release(m);
        if nv < 0 || nv == old { continue; }
        let ctx = irp_ctx_i(p);
        if ctx >= 0 && !atr_is_valid_at_position(nv, ctx) { continue; }
        if atr_change_after_manifest(p, nv, true) { return true; }
    }
    return false;
}
recursive fn pv_returned_manifest(i: i32) -> bool {
    if pv_returned_arg(i) >= 0 { return false; }
    let p = aas[i].pos;
    let m = at_mark();
    if !pv_get_assumed_simplified_values(i, AA_INTRA, true) { at_release(m); return false; }
    let nv = pv_get_single_value(p, m);
    at_release(m);
    if nv < 0 { return false; }
    var changed = false;
    if vals[nv].kind == VK_ARG { if atr_manifest_attr1(irp_argument(nv), attr_enum(AK_Returned), false) { changed = true; } }
    var uai = false;
    let rops: i64[1] = [OP_RET];
    atr_check_insts(i, rops, uai, true, false) { ri =>
        let ro = op(ri, 0);
        if !(is_undef_or_poison(ro) || ro == nv) {
            if atr_is_valid_at_position(nv, ri) { if atr_change_use_after_manifest(vals[ri].ops, nv) { changed = true; } }
        }
        true
    };
    return changed;
}

// ---------------------------------------------------------------------------------------------
// The Attributor's simplification interface

// Attributor::getAssumedSimplifiedValues: pushes (value, ctx) pairs on at_stk (from the caller's mark)
recursive fn atr_get_assumed_simplified_values(p0: Irp, q: i32, s: u8, uai: bool&, recurse: bool) -> bool {
    let seen = ah_new_map();
    let work = av_new();
    atr_av_push_irp(work, p0);
    while av_len(work) > 0 {
        let p = atr_av_pop_irp(work);
        let nv = at_stk.len;
        let cbh = ah_get(at_simpl_cbs, atr_irp_key(p), -1) as i32;
        if cbh >= 0 && av_len(cbh) > 0 {
            for k in av_len(cbh) {
                let r = atr_run_simplification_cb(av_get(cbh, k), q, uai);
                if r == OV_NOVAL { continue; }
                if r < 0 { return false; }
                if (s & AA_INTER) != 0 || atr_is_valid_in_scope(r, irp_anchor_scope(p)) { at_stk.push(r as i64); at_stk.push(-1); }
                else { return false; }
            }
        } else {
            let pv = atr_get_aa(AAK_POTENTIAL_VALUES, p, q, DEP_OPTIONAL);
            if pv >= 0 && pv_get_assumed_simplified_values(pv, s, false) {
                if !aa_is_fix(pv) { uai = true; }
            } else if irp_kind(p) != IPK_RETURNED {
                at_stk.push(irp_assoc_value(p) as i64);
                at_stk.push(irp_ctx_i(p) as i64);
            } else {
                return false;
            }
        }
        if !recurse { break; }
        var k = nv;
        var e = at_stk.len;
        while k < e {
            let v = at_stk[k] as i32;
            if !is_phi(v) && !(is_inst(v) && iop(v) == OP_SELECT) { k += 2; continue; }
            if !ah_add(seen, v as u64) { k += 2; continue; }
            at_stk[k] = at_stk[e - 2];
            at_stk[k + 1] = at_stk[e - 1];
            at_stk.resize(e - 2);
            e -= 2;
            atr_av_push_irp(work, irp_value(v));
        }
    }
    return true;
}
fn atr_av_push_irp(h: i32, p: Irp) { av_push(h, p.enc as i64); av_push(h, p.v as i64); av_push(h, p.ctx as i64); }
fn atr_av_pop_irp(h: i32) -> Irp { let c = av_pop(h) as i32; let v = av_pop(h) as i32; let e = av_pop(h) as u8; return Irp { enc: e, v: v, ctx: c }; }

// Attributor::getAssumedSimplified: -1 is nullptr, OV_NOVAL std::nullopt
recursive fn atr_get_assumed_simplified(p: Irp, q: i32, uai: bool&, s: u8) -> i32 {
    let cbh = ah_get(at_simpl_cbs, atr_irp_key(p), -1) as i32;
    if cbh >= 0 && av_len(cbh) > 0 { return atr_run_simplification_cb(av_get(cbh, 0), q, uai); }
    let m = at_mark();
    if !atr_get_assumed_simplified_values(p, q, s, uai, true) { at_release(m); return irp_assoc_value(p); }
    if at_stk.len == m { at_release(m); return OV_NOVAL; }
    if q >= 0 {
        let v = pv_get_single_value(p, m);
        if v >= 0 { at_release(m); return v; }
    }
    at_release(m);
    let pk = irp_kind(p);
    if pk == IPK_RETURNED || pk == IPK_CS_RETURNED { return -1; }
    return irp_assoc_value(p);
}

// Attributor::getAssumedConstant
recursive fn atr_get_assumed_constant(p: Irp, q: i32, uai: bool&) -> i32 {
    let cbh = ah_get(at_simpl_cbs, atr_irp_key(p), -1) as i32;
    if cbh >= 0 && av_len(cbh) > 0 {
        let r = atr_run_simplification_cb(av_get(cbh, 0), q, uai);
        if r == OV_NOVAL { return OV_NOVAL; }
        if r >= 0 && is_constant(r) { return r; }
        return -1;
    }
    let v = irp_assoc_value(p);
    if is_constant(v) { return v; }
    let m = at_mark();
    if atr_get_assumed_simplified_values(p, q, AA_INTER, uai, true) {
        if at_stk.len == m { at_release(m); return OV_NOVAL; }
        let c = pv_get_single_value(p, m);
        at_release(m);
        if c >= 0 && is_constant(c) { return c; }
        return -1;
    }
    at_release(m);
    return -1;
}

// Attributor::translateArgumentToCallSiteContent
recursive fn atr_translate_argument_to_call_site_content(v: i32, cb: i32, q: i32, uai: bool&) -> i32 {
    if v == OV_NOVAL || v < 0 || is_constant(v) { return v; }
    if vals[v].kind == VK_ARG {
        if cb_callee(cb) == arg_parent(v) && cb_nargs(cb) > arg_no(v) && !atr_arg_has_pointee_in_memory_value_attr(v) {
            return atr_get_assumed_simplified(irp_cs_argument(cb, arg_no(v)), q, uai, AA_INTRA);
        }
    }
    return -1;
}

// AA::isValidAtPosition
fn atr_is_valid_at_position(v: i32, ctx: i32) -> bool {
    if is_constant(v) || v == ctx { return true; }
    var scope: i32 = -1;
    if ctx >= 0 { scope = inst_func(ctx); }
    if vals[v].kind == VK_ARG { return arg_parent(v) == scope; }
    if is_inst(v) && inst_func(v) == scope {
        if atr_dt(scope) { return dt_value_dominates_inst(v, ctx); }
        if ctx >= 0 && inst_parent(v) == inst_parent(ctx) {
            var x = v;
            while x >= 0 { if x == ctx { return true; } x = inst_next(x); }
        }
    }
    return false;
}
// Type::getPrimitiveSizeInBits (0 for pointers and aggregates)
fn atr_prim_bits(t: i32) -> i64 {
    if ty_is_vector(t) { return ty_count(t) * atr_scalar_prim_bits(ty_elem(t)); }
    return atr_scalar_prim_bits(t);
}
fn atr_scalar_prim_bits(t: i32) -> i64 {
    if ty_is_int(t) { return ty_bits(t); }
    let k = ty_kind(t);
    if k == TK_HALF || k == TK_BFLOAT { return 16; }
    if k == TK_FLOAT { return 32; }
    if k == TK_DOUBLE { return 64; }
    if k == TK_X86_FP80 { return 80; }
    if k == TK_FP128 || k == TK_PPC_FP128 { return 128; }
    return 0;
}
// AA::getWithType
recursive fn atr_get_with_type(v: i32, ty: i32) -> i32 {
    if vals[v].ty as i32 == ty { return v; }
    if vals[v].kind == VK_POISON { return c_poison(ty); }
    if vals[v].kind == VK_UNDEF { return c_undef(ty); }
    if is_constant(v) {
        if is_null_value(v) && !ty_is_ptr_or_ptr_vector(ty) { return c_null(ty); }
        let vt0 = vals[v].ty as i32;
        if ty_is_ptr(vt0) && ty_is_ptr(ty) {
            if ptr_as(vt0) != ptr_as(ty) { return ce_cast(OP_ADDRSPACECAST, v, ty); }
            return ce_cast(OP_BITCAST, v, ty);
        }
        if atr_prim_bits(vt0) >= atr_prim_bits(ty) {
            if ty_is_int(vt0) && ty_is_int(ty) { return cf_cast(OP_TRUNC, v, ty); }
            if ty_is_fp(vt0) && ty_is_fp(ty) { return cf_cast(OP_FPTRUNC, v, ty); }
        }
    }
    return -1;
}
// AA::combineOptionalValuesInAAValueLatice
recursive fn atr_combine_optional_values(a: i32, b: i32, ty: i32) -> i32 {
    if a == b { return a; }
    if b == OV_NOVAL { return a; }
    if b < 0 { return -1; }
    if a == OV_NOVAL { if ty >= 0 { return atr_get_with_type(b, ty); } return -1; }
    if a < 0 { return -1; }
    var t = ty;
    if t < 0 { t = vals[a].ty as i32; }
    if is_undef_or_poison(a) { return atr_get_with_type(b, t); }
    if is_undef_or_poison(b) { return a; }
    if a == atr_get_with_type(b, t) { return a; }
    return -1;
}
