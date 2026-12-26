// msan: port of llvm/lib/Transforms/Instrumentation/MemorySanitizer.cpp, the instruction visitors of
// MemorySanitizerVisitor (visitLoadInst ... visitInstruction, visitCallBase, visitReturnInst, visitPHINode,
// the alloca poisoning, visitAsmInstruction), the InstVisitor dispatch, the visitor constructor, runOnFunction
// and VarArgAMD64Helper (the only vararg helper ported; the other targets fail loudly in msan.goose).
import std;
import ir;
import irutil;
import calls;
import instinfo;
import gen_attrs;
import gen_iids;
import gen_tli;
import datalayout;
import constfold;
import sroa;
import tli;
import tsan;
import cfgutil;
import simplifycfg;
import inline_function;
import asan_common;
import asan;
import asan_stack;
import msan;
import msan_core;
import msan_intr;

// ---------------------------------------------------------------------------------------------
// The visitor constructor (MemorySanitizerVisitor::MemorySanitizerVisitor)

var msn_is_prologue: bool[>..<];     // per instruction id in msn_prologue_ids
var msn_prologue_ids: i32[>..<];

fn msn_visitor_init(f: i32) {
    msn_f = f;
    msn_maps_clear();
    msn_instructions.clear();
    msn_shadow_phis.clear();
    msn_checks.clear();
    msn_alloca_set.clear();
    msn_lifetime_ins.clear();
    msn_lifetime_ai.clear();
    msn_store_list.clear();
    msn_splittable = 0;
    msn_lazy_loc.clear();
    msn_lazy_cnt.clear();
    msn_va_init(f);
    let sanitize = func_has_fn_attr(f, AK_SanitizeMemory) && !msn_cl_disable_checks;
    msn_insert_checks = sanitize;
    msn_propagate = sanitize;
    msn_poison_stack = sanitize && msn_cl_poison_stack;
    msn_poison_undef = sanitize && msn_cl_poison_undef;
    msn_poison_undef_vectors = sanitize && msn_cl_poison_undef_vectors;
    cu_remove_unreachable_blocks(f);
    msn_initialize_callbacks();
    let entry = func_entry(f);
    let ip = first_non_phi(entry);
    irb_set_at(entry, ip, true);
    if ip < 0 { irb_dl = -1; }
    irb_set_prefix("");
    irb_prefixed = false;
    let none: i32[0] = [];
    msn_prologue_end = irb_intrinsic_call(IID_donothing as i64, none[..], none[..], []);
    if msn_kernel {
        msn_at(msn_prologue_end);
        msn_insert_kmsan_prologue();
    }
}

// isInPrologue(I): I is FnPrologueEnd or comes before it in its block
fn msn_mark_prologue() {
    for x in msn_prologue_ids { msn_is_prologue[x] = false; }
    msn_prologue_ids.clear();
    var i = block_first(inst_parent(msn_prologue_end));
    while i >= 0 {
        let k = i as i64;
        while msn_is_prologue.len <= k { msn_is_prologue.push(false); }
        msn_is_prologue[k] = true;
        msn_prologue_ids.push(i);
        if i == msn_prologue_end { break; }
        i = inst_next(i);
    }
}
fn msn_in_prologue(i: i32) -> bool { (i as i64) < msn_is_prologue.len && msn_is_prologue[i] }

// depth_first(Entry): pre-order, successors in order
fn msn_depth_first(entry: i32, order: i32[>..<]&) {
    var seen: bool[>..<] = [];
    var stack: i32[>..<] = [];
    var next: i64[>..<] = [];
    let ek = block_of(entry) as i64;
    while seen.len <= ek { seen.push(false); }
    seen[ek] = true;
    order.push(entry);
    stack.push(entry);
    next.push(0);
    while stack.len > 0 {
        let top = stack.len - 1;
        let bb = stack[top];
        let k = next[top];
        if k >= block_nsucc(bb) { stack.resize(top, -1); next.resize(top, 0); continue; }
        next[top] = k + 1;
        let s = block_succ(bb, k);
        let sk = block_of(s) as i64;
        while seen.len <= sk { seen.push(false); }
        if seen[sk] { continue; }
        seen[sk] = true;
        order.push(s);
        stack.push(s);
        next.push(0);
    }
}

// runOnFunction
fn msn_run_on_function() -> bool {
    msn_mark_prologue();
    var order: i32[>..<] = [];
    msn_depth_first(inst_parent(msn_prologue_end), order);
    for bb in order {
        var i = block_first(bb);
        while i >= 0 {
            if inst_get_md(i, MDK_NOSANITIZE) < 0 && !msn_in_prologue(i) { msn_instructions.push(i); }
            i = inst_next(i);
        }
    }
    var insns: i32[>..<] = [];
    for i in msn_instructions { insns.push(i); }
    for i in insns { msn_visit(i); }
    for pn in msn_shadow_phis {
        let pns = msn_get_shadow(pn);
        let pno = if msn_track != 0 { msn_get_origin(pn) } else { -1 };
        let n = phi_nincoming(pn);
        for v in n {
            let ib = phi_block(pn, v);
            phi_add_incoming(pns, msn_get_shadow(phi_value(pn, v)), ib);
            if pno >= 0 { phi_add_incoming(pno, msn_get_origin(phi_value(pn, v)), ib); }
        }
    }
    msn_va_finalize();
    if msn_cl_handle_lifetime {
        for k in msn_lifetime_ins.len {
            let ai = msn_lifetime_ai[k];
            msn_instrument_alloca(ai, msn_lifetime_ins[k]);
            let p = position(msn_alloca_set, ai);
            if p >= 0 { var q = p; while q + 1 < msn_alloca_set.len { msn_alloca_set[q] = msn_alloca_set[q + 1]; q++; } msn_alloca_set.pop(); }
        }
    }
    var allocas: i32[>..<] = [];
    for a in msn_alloca_set { allocas.push(a); }
    for a in allocas { msn_instrument_alloca(a, -1); }
    msn_materialize_checks();
    msn_materialize_stores();
    return true;
}

// ---------------------------------------------------------------------------------------------
// Loads, stores, atomics

fn msn_visit_load(i: i32) {
    msn_at_next(i);
    let st = msn_shadow_ty_v(i);
    let addr = op(i, 0);
    let alignment = msn_inst_align(i);
    var optr: i32 = -1;
    if msn_propagate {
        let sp, opp = msn_shadow_origin_ptr(addr, st, alignment, false);
        optr = opp;
        msn_set_shadow(i, msn_load(st, sp, alignment, "_msld"));
    } else {
        msn_set_shadow(i, msn_clean_shadow_v(i));
    }
    if msn_cl_check_access_address { msn_insert_check_shadow_of(addr, i); }
    if insts[inst_of(i)].ord != 0 { insts[inst_of(i)].ord = msn_add_acquire_ordering(insts[inst_of(i)].ord); }
    if msn_track != 0 {
        if msn_propagate { msn_set_origin(i, msn_load(T_I32, optr, max(MSN_MIN_ORIGIN_ALIGN, alignment), "")); }
        else { msn_set_origin(i, msn_clean_origin()); }
    }
}

fn msn_visit_store(i: i32) {
    msn_store_list.push(i);
    if msn_cl_check_access_address { msn_insert_check_shadow_of(op(i, 1), i); }
}

// handleCASOrRMW
fn msn_handle_cas_or_rmw(i: i32) {
    msn_at(i);
    let addr = op(i, 0);
    let val = op(i, 1);
    let sp, opp = msn_shadow_origin_ptr(addr, msn_shadow_ty_v(val), 1, true);
    if msn_cl_check_access_address { msn_insert_check_shadow_of(addr, i); }
    if iop(i) == OP_CMPXCHG { msn_insert_check_shadow_of(val, i); }
    let cs = msn_clean_shadow_v(val);
    msn_store(cs, sp, msn_abi_align(vals[cs].ty));
    msn_set_clean(i);
}

// ---------------------------------------------------------------------------------------------
// Comparisons, switch

// propagateEqualityComparison(IRB, A, B, Sa, Sb)
fn msn_propagate_equality(a0: i32, b0: i32, sa: i32, sb: i32) -> i32 {
    let a = msn_pointer_cast(a0, vals[sa].ty, "");
    let b = msn_pointer_cast(b0, vals[sb].ty, "");
    let c = msn_xor(a, b);
    let sc = msn_or(sa, sb);
    let st = vals[sc].ty;
    let zero = c_null(st);
    let minus_one = c_all_ones(st);
    let lhs = msn_icmp(MSN_NE, sc, zero, "");
    let rhs = msn_icmp(MSN_EQ, msn_and(msn_xor(sc, minus_one), c), zero, "");
    let si = msn_and(lhs, rhs);
    if is_inst(si) { set_name(si, "_msprop_icmp"); }
    return si;
}

fn msn_visit_switch(si: i32) {
    msn_at(si);
    let val = op(si, 0);
    let sval = msn_get_shadow(val);
    var left = msn_cl_switch_precision;
    var cases: i32 = -1;
    for k in (nops(si) - 2) / 2 {
        if left <= 0 { break; }
        let cmpv = op(si, 2 + 2 * k);
        let cs = msn_propagate_equality(val, cmpv, sval, msn_get_shadow(cmpv));
        cases = if cases >= 0 { msn_or(cases, cs) } else { cs };
        left -= 1;
    }
    if cases >= 0 { msn_insert_check_shadow(cases, msn_get_origin(val), si); }
}

fn msn_handle_equality_comparison(i: i32) {
    msn_at(i);
    let a = op(i, 0);
    let b = op(i, 1);
    msn_set_shadow(i, msn_propagate_equality(a, b, msn_get_shadow(a), msn_get_shadow(b)));
    msn_set_origin_for_nary_op(i);
}

fn msn_icmp_is_signed(p: i64) -> bool { p >= MSN_SGT && p <= MSN_SLE }
fn msn_icmp_unsigned(p: i64) -> i64 { if msn_icmp_is_signed(p) { p - 4 } else { p } }
fn msn_icmp_swapped(p: i64) -> i64 {
    if p == MSN_EQ || p == MSN_NE { return p; }
    if p == MSN_UGT { return MSN_ULT; }
    if p == MSN_UGE { return MSN_ULE; }
    if p == MSN_ULT { return MSN_UGT; }
    if p == MSN_ULE { return MSN_UGE; }
    if p == MSN_SGT { return MSN_SLT; }
    if p == MSN_SGE { return MSN_SLE; }
    if p == MSN_SLT { return MSN_SGT; }
    return MSN_SGE;
}

// GetMinMaxUnsigned in handleRelationalComparisonExact
fn msn_min_max(v0: i32, s: i32, signed: bool) -> i32, i32 {
    var v = v0;
    if signed {
        let w = ty_scalar_bits(vals[v].ty);
        let mn = ap_to_cint(ty_scalar(vals[v].ty), ap_smin_val(w));
        v = msn_xor(v, if ty_is_vector(vals[v].ty) { c_splat(vals[v].ty, mn) } else { mn });
    }
    let mi = msn_and(v, msn_not(s));
    let ma = msn_or(v, s);
    return mi, ma;
}

fn msn_handle_relational_exact(i: i32) {
    msn_at(i);
    var a = op(i, 0);
    var b = op(i, 1);
    let sa = msn_get_shadow(a);
    let sb = msn_get_shadow(b);
    a = msn_pointer_cast(a, vals[sa].ty, "");
    b = msn_pointer_cast(b, vals[sb].ty, "");
    let p = insts[inst_of(i)].pred as i64;
    let signed = msn_icmp_is_signed(p);
    let amin, amax = msn_min_max(a, sa, signed);
    let bmin, bmax = msn_min_max(b, sb, signed);
    let up = msn_icmp_unsigned(p);
    let s1 = msn_icmp(up, amin, bmax, "");
    let s2 = msn_icmp(up, amax, bmin, "");
    msn_set_shadow(i, msn_xor(s1, s2));
    msn_set_origin_for_nary_op(i);
}

fn msn_handle_signed_relational(i: i32) {
    var cop: i32 = -1;
    var x: i32 = -1;
    var pre: i64 = 0;
    if is_constant(op(i, 1)) { cop = op(i, 1); x = op(i, 0); pre = insts[inst_of(i)].pred as i64; }
    else if is_constant(op(i, 0)) { cop = op(i, 0); x = op(i, 1); pre = msn_icmp_swapped(insts[inst_of(i)].pred as i64); }
    else { msn_handle_shadow_or(i); return; }
    if (is_null_value(cop) && (pre == MSN_SLT || pre == MSN_SGE)) || (is_all_ones_value(cop) && (pre == MSN_SGT || pre == MSN_SLE)) {
        msn_at(i);
        msn_set_shadow(i, msn_icmp(MSN_SLT, msn_get_shadow(x), msn_clean_shadow_v(x), "_msprop_icmp_s"));
        msn_set_origin(i, msn_get_origin(x));
    } else {
        msn_handle_shadow_or(i);
    }
}

fn msn_visit_icmp(i: i32) {
    if !msn_cl_handle_icmp { msn_handle_shadow_or(i); return; }
    let p = insts[inst_of(i)].pred as i64;
    if p == MSN_EQ || p == MSN_NE { msn_handle_equality_comparison(i); return; }
    if msn_cl_handle_icmp_exact { msn_handle_relational_exact(i); return; }
    if msn_icmp_is_signed(p) { msn_handle_signed_relational(i); return; }
    if is_constant(op(i, 0)) || is_constant(op(i, 1)) { msn_handle_relational_exact(i); return; }
    msn_handle_shadow_or(i);
}

// ---------------------------------------------------------------------------------------------
// Vector element operations, casts

fn msn_visit_extract_element(i: i32) {
    msn_insert_check_shadow_of(op(i, 1), i);
    msn_at(i);
    msn_set_shadow(i, msn_extractelement(msn_shadow_op(i, 0), op(i, 1), "_msprop"));
    msn_set_origin(i, msn_origin_op(i, 0));
}
fn msn_visit_insert_element(i: i32) {
    msn_insert_check_shadow_of(op(i, 2), i);
    msn_at(i);
    let s0 = msn_shadow_op(i, 0);
    let s1 = msn_shadow_op(i, 1);
    msn_set_shadow(i, msn_insertelement(s0, s1, op(i, 2), "_msprop"));
    msn_set_origin_for_nary_op(i);
}
// a copy of an instruction's ints run (shuffle mask, extractvalue / insertvalue indices)
fn msn_aux_copy(i: i32, out: i32[>..<]&) {
    let ii = inst_of(i);
    let at = insts[ii].aux as i64;
    for k in insts[ii].naux as i64 { out.push(ints[at + k]); }
}
fn msn_visit_shuffle(i: i32) {
    msn_at(i);
    let s0 = msn_shadow_op(i, 0);
    let s1 = msn_shadow_op(i, 1);
    var mask: i32[>..<] = [];
    msn_aux_copy(i, mask);
    msn_set_shadow(i, msn_shuffle(s0, s1, mask, "_msprop"));
    msn_set_origin_for_nary_op(i);
}
fn msn_visit_ext_trunc(i: i32) {
    msn_at(i);
    msn_set_shadow(i, msn_cast(iop(i) as i64, msn_shadow_op(i, 0), vals[i].ty, "_msprop"));
    msn_set_origin(i, msn_origin_op(i, 0));
}
fn msn_visit_bitcast(i: i32) {
    let o = op(i, 0);
    if is_inst(o) && is_musttail(o) { return; }
    msn_at(i);
    msn_set_shadow(i, msn_bitcast(msn_shadow_op(i, 0), msn_shadow_ty_v(i)));
    msn_set_origin(i, msn_origin_op(i, 0));
}
fn msn_visit_ptr_int_cast(i: i32, name: const u8[:]) {
    msn_at(i);
    msn_set_shadow(i, msn_int_cast(msn_shadow_op(i, 0), msn_shadow_ty_v(i), false, name));
    msn_set_origin(i, msn_origin_op(i, 0));
}

// handleGenericVectorConvertIntrinsic(I, FixedPoint)
fn msn_handle_generic_vector_convert(i: i32, fixed_point: bool) {
    if fixed_point { msn_insert_check_shadow_of(op(i, 1), i); }
    msn_at(i);
    let s0 = msn_shadow_op(i, 0);
    msn_set_shadow(i, msn_sext(msn_icmp_ne(s0, msn_clean_shadow_v(s0)), msn_shadow_ty_v(i)));
    msn_set_origin_for_nary_op(i);
}

// ---------------------------------------------------------------------------------------------
// Binary operators

// handleBitwiseAnd(IRB, V1, V2, S1, S2)
fn msn_handle_bitwise_and(v1: i32, v2: i32, s1: i32, s2: i32) -> i32 {
    let s1s2 = msn_and(s1, s2);
    let v1s2 = msn_and(v1, s2);
    let s1v2 = msn_and(s1, v2);
    return msn_or(msn_or(s1s2, v1s2), s1v2);
}
fn msn_visit_and(i: i32) {
    msn_at(i);
    msn_set_shadow(i, msn_handle_bitwise_and(op(i, 0), op(i, 1), msn_shadow_op(i, 0), msn_shadow_op(i, 1)));
    msn_set_origin_for_nary_op(i);
}
fn msn_visit_or(i: i32) {
    msn_at(i);
    let s1 = msn_shadow_op(i, 0);
    let s2 = msn_shadow_op(i, 1);
    let v1 = op(i, 0);
    let v2 = op(i, 1);
    let nv1 = msn_not(v1);
    let nv2 = msn_not(v2);
    let s1s2 = msn_and(s1, s2);
    let s2nv1 = msn_and(nv1, s2);
    let s1nv2 = msn_and(s1, nv2);
    var s = msn_or(msn_or(s1s2, s2nv1), s1nv2);
    if msn_cl_precise_disjoint_or && (insts[inst_of(i)].flags & FL_DISJOINT) != 0 {
        let v1v2 = msn_and(v1, v2);
        let dos = msn_sext(msn_icmp_ne(v1v2, msn_clean_shadow_v(v1v2)), vals[v1v2].ty);
        s = msn_binop(OP_OR, s, dos, "_ms_disjoint");
    }
    msn_set_shadow(i, s);
    msn_set_origin_for_nary_op(i);
}

// APInt(BW, 1) << V.countr_zero() for a ConstantInt element, else 1
fn msn_pow2_of_tz(c: i32, et: i32) -> i32 {
    if c >= 0 && vals[c].kind == VK_CINT {
        let w = ty_bits(et);
        let tz = ap_countr_zero(ap_from_cint(c));
        if tz >= w { return c_null(et); }
        return ap_to_cint(et, ap_shl(ap_u64(1, w), tz));
    }
    return c_int(et, 1);
}
// handleMulByConstant(I, ConstArg, OtherArg)
fn msn_handle_mul_by_constant(i: i32, carg: i32, other: i32) {
    let t = vals[carg].ty;
    var sm: i32 = -1;
    if ty_is_vector(t) {
        if types[t].kind == TK_SVEC { msn_fail("a multiplication of a scalable vector by a constant (getNumElements)"); }
        var els: i32[>..<] = [];
        for k in types[t].cnt { els.push(msn_pow2_of_tz(c_aggregate_element(carg, k), types[t].a)); }
        sm = c_aggregate(t, els);
    } else {
        sm = msn_pow2_of_tz(carg, t);
    }
    msn_at(i);
    msn_set_shadow(i, msn_binop(OP_MUL, msn_get_shadow(other), sm, "msprop_mul_cst"));
    msn_set_origin(i, msn_get_origin(other));
}
fn msn_visit_mul(i: i32) {
    let c0 = is_constant(op(i, 0));
    let c1 = is_constant(op(i, 1));
    if c0 && !c1 { msn_handle_mul_by_constant(i, op(i, 0), op(i, 1)); }
    else if c1 && !c0 { msn_handle_mul_by_constant(i, op(i, 1), op(i, 0)); }
    else { msn_handle_shadow_or(i); }
}
fn msn_handle_integer_div(i: i32) {
    msn_at(i);
    msn_insert_check_shadow_of(op(i, 1), i);
    msn_set_shadow(i, msn_shadow_op(i, 0));
    msn_set_origin(i, msn_origin_op(i, 0));
}
fn msn_handle_shift(i: i32) {
    msn_at(i);
    let s1 = msn_shadow_op(i, 0);
    let s2 = msn_shadow_op(i, 1);
    let s2c = msn_sext(msn_icmp_ne(s2, msn_clean_shadow_v(s2)), vals[s2].ty);
    let sh = irb_binop(iop(i) as i64, s1, op(i, 1), "", false);
    msn_set_shadow(i, msn_or(sh, s2c));
    msn_set_origin_for_nary_op(i);
}

// visitMemMoveInst / visitMemCpyInst / visitMemSetInst
fn msn_visit_mem_transfer(i: i32, is_move: bool) {
    msn_get_shadow(op(i, 1));
    msn_at(i);
    let n = msn_int_cast(op(i, 2), msn_intptr, false, "");
    msn_call(if is_move { msn_memmove_fn } else { msn_memcpy_fn }, [op(i, 0), op(i, 1), n]);
    inst_erase_from_parent(i);
}
fn msn_visit_mem_set(i: i32) {
    msn_at(i);
    let v = msn_int_cast(op(i, 1), T_I32, false, "");
    let n = msn_int_cast(op(i, 2), msn_intptr, false, "");
    msn_call(msn_memset_fn, [op(i, 0), v, n]);
    inst_erase_from_parent(i);
}

// ---------------------------------------------------------------------------------------------
// Calls and returns

// makeAddAcquireOrderingTable / makeAddReleaseOrderingTable (AtomicOrderingCABI)
fn msn_ordering_table(acquire: bool) -> i32 {
    var els: i32[>..<] = [];
    let a: i64[6] = [2, 2, 2, 4, 4, 5];
    let r: i64[6] = [3, 4, 4, 3, 4, 5];
    for k in 6 { els.push(c_int(T_I32, if acquire { a[k] } else { r[k] })); }
    return c_aggregate(ty_vector(T_I32, 6, false), els);
}

// visitLibAtomicLoad(CB)
fn msn_visit_lib_atomic_load(cb: i32) {
    msn_at(cb);
    let size = op(cb, 0);
    let src = op(cb, 1);
    let dst = op(cb, 2);
    let ordering = op(cb, 3);
    let no = msn_extractelement(msn_ordering_table(true), ordering, "");
    set_op(cb, 3, no);
    msn_at_next(cb);
    let ssp, sop = msn_shadow_origin_ptr(src, T_I8, 1, false);
    let dsp, dop = msn_shadow_origin_ptr(dst, T_I8, 1, true);
    irb_memcpy(dsp, 1, ssp, 1, size, false);
    if msn_track != 0 {
        let so = msn_load(T_I32, sop, MSN_MIN_ORIGIN_ALIGN, "");
        let no2 = msn_update_origin(so);
        msn_call(msn_set_origin_fn, [dst, size, no2]);
    }
}
// visitLibAtomicStore(CB)
fn msn_visit_lib_atomic_store(cb: i32) {
    msn_at(cb);
    let size = op(cb, 0);
    let dst = op(cb, 2);
    let ordering = op(cb, 3);
    let no = msn_extractelement(msn_ordering_table(false), ordering, "");
    set_op(cb, 3, no);
    let dsp, dop = msn_shadow_origin_ptr(dst, T_I8, 1, true);
    irb_memset(dsp, msn_clean_shadow(T_I8), size, 1, false);
}

fn msn_is_inline_asm_call(cb: i32) -> bool { vals[cb_callee(cb)].kind == VK_INLINEASM }

// removeFnAttrs({Memory, Speculatable}) on a call site
fn msn_call_remove_memory(c: i32) {
    let ii = inst_of(c);
    let l = insts[ii].attrs;
    let s = alist_fn(l);
    if aset_has(s, AK_Memory) || aset_has(s, AK_Speculatable) {
        cb_set_fn_attrs(c, aset_without(s, [AK_Memory, AK_Speculatable]));
    }
}

// visitCallBase(CB)
fn msn_visit_call_base(cb: i32) {
    if msn_is_inline_asm_call(cb) {
        if msn_cl_handle_asm_conservative { msn_visit_asm(cb); } else { msn_visit_instruction(cb); }
        return;
    }
    let fnv = called_function(cb);
    if fnv >= 0 && !call_is_nobuiltin(cb) {
        let lf = tli_get_libfunc(fnv);
        if lf == LF_atomic_load {
            if iop(cb) != OP_CALL { write_stderr("MSAN -- cannot instrument invoke of libatomic load.Ignoring!\n"); }
            else { msn_visit_lib_atomic_load(cb); return; }
        } else if lf == LF_atomic_store {
            msn_visit_lib_atomic_store(cb);
            return;
        }
    }
    if iop(cb) == OP_CALL {
        msn_call_remove_memory(cb);
        if fnv >= 0 {
            let s = fn_aset(fnv, 0);
            if aset_has(s, AK_Memory) || aset_has(s, AK_Speculatable) { fn_set_aset(fnv, 0, aset_without(s, [AK_Memory, AK_Speculatable])); }
        }
        tsn_maybe_mark_nobuiltin(cb);
    }
    msn_at(cb);
    var may_check = msn_eager;
    if fnv >= 0 { may_check = may_check && !starts_with(val_name(fnv), "__sanitizer_unaligned_"); }
    var arg_offset: i64 = 0;
    for k in cb_nargs(cb) {
        let a = op(cb, k);
        let at = vals[a].ty;
        if !msn_is_sized(at) { continue; }
        if dl_ty_scalable(at) { msn_insert_check_shadow_of(a, cb); continue; }
        var size: i64 = 0;
        let byval = cb_param_attr(cb, k, AK_ByVal) >= 0;
        let noundef = cb_param_attr(cb, k, AK_NoUndef) >= 0;
        if may_check && !byval && noundef {
            msn_insert_check_shadow_of(a, cb);
            size = dl_alloc_size(at);
        } else {
            let ash = msn_get_shadow(a);
            let base = msn_shadow_ptr_for_arg(arg_offset);
            if byval {
                size = dl_alloc_size(cb_param_byval_type(cb, k));
                if arg_offset + size > MSN_PARAM_TLS_SIZE { break; }
                let pa = msn_param_align(cb, k);
                let al = if pa > 0 { min(pa, MSN_SHADOW_TLS_ALIGN) } else { 0 };
                let asp, aop = msn_shadow_origin_ptr(a, T_I8, al, false);
                if !msn_propagate {
                    irb_memset(base, c_int(T_I8, 0), c_int(T_I64, size), al, false);
                } else {
                    irb_memcpy(base, al, asp, al, c_int(T_I64, size), false);
                    if msn_track != 0 {
                        let aob = msn_origin_ptr_for_arg(arg_offset);
                        let osz = align_to(size, MSN_MIN_ORIGIN_ALIGN);
                        irb_memcpy(aob, MSN_MIN_ORIGIN_ALIGN, aop, MSN_MIN_ORIGIN_ALIGN, c_int(T_I64, osz), false);
                    }
                }
            } else {
                size = dl_alloc_size(at);
                if arg_offset + size > MSN_PARAM_TLS_SIZE { break; }
                msn_store(ash, base, MSN_SHADOW_TLS_ALIGN);
                let cst = is_constant(ash) && is_null_value(ash);
                if msn_track != 0 && !cst {
                    let o = msn_get_origin(a);
                    msn_store(o, msn_origin_ptr_for_arg(arg_offset), msn_abi_align(vals[o].ty));
                }
            }
        }
        arg_offset += align_to(size, MSN_SHADOW_TLS_ALIGN);
    }
    let ft = insts[inst_of(cb)].ty2;
    if ty_fn_vararg(ft) { msn_va_visit_call_base(cb); }
    if !msn_is_sized(vals[cb].ty) { return; }
    if is_musttail(cb) { return; }
    if may_check && cb_ret_attr(cb, AK_NoUndef) >= 0 { msn_set_clean(cb); return; }
    msn_at(cb);
    let base = msn_shadow_ptr_for_retval();
    msn_store(msn_clean_shadow_v(cb), base, MSN_SHADOW_TLS_ALIGN);
    var next: i32 = -1;
    if iop(cb) == OP_CALL {
        next = inst_next(cb);
    } else if iop(cb) == OP_INVOKE {
        let nd = invoke_normal_dest(cb);
        if single_pred(nd) < 0 { msn_set_clean(cb); return; }
        next = scv_first_insertion_pt(nd);
    } else {
        msn_fail("the return value of a callbr (cast<InvokeInst> in visitCallBase)");
    }
    msn_at(next);
    let rs = msn_load(msn_shadow_ty_v(cb), msn_shadow_ptr_for_retval(), MSN_SHADOW_TLS_ALIGN, "_msret");
    msn_set_shadow(cb, rs);
    if msn_track != 0 { msn_set_origin(cb, msn_load(T_I32, msn_origin_ptr_for_retval(), msn_abi_align(T_I32), "")); }
}

// isAMustTailRetVal(RetVal)
fn msn_is_musttail_ret_val(v0: i32) -> bool {
    var v = v0;
    if is_inst(v) && iop(v) == OP_BITCAST { v = op(v, 0); }
    return is_inst(v) && is_musttail(v);
}

// visitReturnInst
fn msn_visit_return(i: i32) {
    msn_at(i);
    if nops(i) == 0 { return; }
    let rv = op(i, 0);
    if msn_is_musttail_ret_val(rv) { return; }
    let sptr = msn_shadow_ptr_for_retval();
    let has_noundef = aset_has(fn_aset(msn_f, 1), AK_NoUndef);
    let store_shadow = !(msn_eager && has_noundef);
    let eager = (msn_eager && has_noundef) || val_name(msn_f) == "main";
    var shadow = msn_get_shadow(rv);
    var store_origin = true;
    if eager {
        msn_insert_check_shadow_of(rv, i);
        shadow = msn_clean_shadow_v(rv);
        store_origin = false;
    }
    if store_shadow {
        msn_store(shadow, sptr, MSN_SHADOW_TLS_ALIGN);
        if msn_track != 0 && store_origin {
            let o = msn_get_origin(rv);
            msn_store(o, msn_origin_ptr_for_retval(), msn_abi_align(vals[o].ty));
        }
    }
}

// visitPHINode
fn msn_visit_phi(i: i32) {
    msn_at(i);
    if !msn_propagate { msn_set_clean(i); return; }
    msn_shadow_phis.push(i);
    let n = phi_nincoming(i);
    msn_set_shadow(i, irb_phi(msn_shadow_ty_v(i), n, "_msphi_s"));
    if msn_track != 0 { msn_set_origin(i, irb_phi(T_I32, n, "_msphi_o")); }
}

// ---------------------------------------------------------------------------------------------
// Allocas

// getLocalVarIdptr / getLocalVarDescription (createPrivateConstGlobalForString)
fn msn_local_var_idptr() -> i32 { san_new_gvar(msn_m, T_I32, false, LK_PRIVATE, c_int(T_I32, 0), "") }
fn msn_local_var_description(ai: i32) -> i32 {
    let s = val_name(ai);
    var els: i32[>..<] = [];
    for b in s { els.push(c_int(T_I8, b as i64)); }
    els.push(c_int(T_I8, 0));
    let aty = ty_array(T_I8, els.len);
    return san_new_gvar(msn_m, aty, true, LK_PRIVATE, c_aggregate(aty, els), "");
}

// instrumentAlloca(I, InsPoint) with poisonAllocaUserspace / poisonAllocaKmsan
fn msn_instrument_alloca(ai: i32, ins_point0: i32) {
    let ins_point = if ins_point0 < 0 { ai } else { ins_point0 };
    msn_at_next(ins_point);
    let len = tys_allocation_size(msn_intptr, ai);
    if msn_kernel {
        let descr = msn_local_var_description(ai);
        if msn_poison_stack { msn_call(msn_poison_alloca_fn, [ai, len, descr]); }
        else { msn_call(msn_unpoison_alloca_fn, [ai, len]); }
        return;
    }
    if msn_poison_stack && msn_cl_poison_stack_with_call {
        msn_call(msn_poison_stack_fn, [ai, len]);
    } else {
        let sb, ob = msn_shadow_origin_ptr(ai, T_I8, 1, true);
        let pv = c_int(T_I8, if msn_poison_stack { msn_cl_poison_stack_pattern } else { 0 });
        irb_memset(sb, pv, len, msn_inst_align(ai), false);
    }
    if msn_poison_stack && msn_track != 0 {
        let idptr = msn_local_var_idptr();
        if msn_cl_print_stack_names {
            let descr = msn_local_var_description(ai);
            msn_call(msn_set_alloca_origin_descr_fn, [ai, len, idptr, descr]);
        } else {
            msn_call(msn_set_alloca_origin_no_descr_fn, [ai, len, idptr]);
        }
    }
}

fn msn_visit_alloca(i: i32) {
    msn_set_clean(i);
    if position(msn_alloca_set, i) < 0 { msn_alloca_set.push(i); }
}

// ---------------------------------------------------------------------------------------------
// Select, aggregates, asm, the strict fallback

// handleSelectLikeInst(I, B, C, D)
fn msn_handle_select_like(i: i32, b0: i32, c0: i32, d0: i32) {
    msn_at(i);
    var b = b0;
    var c = c0;
    var d = d0;
    var sb = msn_get_shadow(b);
    let sc = msn_get_shadow(c);
    let sd = msn_get_shadow(d);
    let ob = if msn_track != 0 { msn_get_origin(b) } else { -1 };
    let oc = if msn_track != 0 { msn_get_origin(c) } else { -1 };
    let od = if msn_track != 0 { msn_get_origin(d) } else { -1 };
    let sa0 = msn_select(b, sc, sd, "");
    var sa1: i32 = -1;
    let t = vals[i].ty;
    if ty_is_aggregate(t) { sa1 = msn_poisoned_shadow(msn_shadow_ty(t)); }
    else if msn_is_scalable_non_vector(t) { sa1 = msn_clean_shadow(t); }
    else {
        c = msn_app_to_shadow_cast(c);
        d = msn_app_to_shadow_cast(d);
        sa1 = msn_or(msn_or(msn_xor(c, d), sc), sd);
    }
    msn_set_shadow(i, msn_select(sb, sa1, sa0, "_msprop_select"));
    if msn_track != 0 {
        if ty_is_vector(vals[b].ty) {
            b = msn_to_bool(b, "");
            sb = msn_to_bool(sb, "");
        }
        msn_set_origin(i, msn_select(sb, ob, msn_select(b, oc, od, ""), ""));
    }
}

fn msn_visit_extractvalue(i: i32) {
    msn_at(i);
    let as_ = msn_shadow_op(i, 0);
    var idxs: i32[>..<] = [];
    msn_aux_copy(i, idxs);
    msn_set_shadow(i, msn_extractvalue(as_, idxs));
    msn_set_origin_for_nary_op(i);
}
fn msn_visit_insertvalue(i: i32) {
    msn_at(i);
    let as_ = msn_shadow_op(i, 0);
    let is_ = msn_shadow_op(i, 1);
    var idxs: i32[>..<] = [];
    msn_aux_copy(i, idxs);
    msn_set_shadow(i, msn_insertvalue(as_, is_, idxs));
    msn_set_origin_for_nary_op(i);
}

// instrumentAsmArgument(Operand, ElemTy, I, IRB, DL, isOutput)
fn msn_instrument_asm_argument(operand: i32, elem_ty: i32, i: i32, is_output: bool) {
    msn_insert_check_shadow_of(operand, i);
    if types[vals[operand].ty as i32].kind != TK_PTR || !is_output { return; }
    if elem_ty < 0 { fatal("internal: msan: an asm output pointer without elementtype"); }
    if !msn_is_sized(elem_ty) { return; }
    let size, sc = msn_store_size(elem_ty);
    let sv = msn_type_size(msn_intptr, size, sc);
    if msn_kernel {
        msn_call(msn_asm_store_fn, [operand, sv]);
    } else {
        let sp, opp = msn_shadow_origin_ptr_user(operand, 1);
        if !sc && size <= 32 { msn_store(msn_clean_shadow(elem_ty), sp, 1); }
        else { irb_memset(sp, c_int(T_I8, 0), sv, 1, false); }
    }
}
// getNumOutputArgs(IA, CB)
fn msn_num_output_args(cb: i32) -> i64 {
    var nret: i64 = 0;
    let rt = vals[cb].ty;
    if rt != T_VOID { nret = if types[rt].kind == TK_STRUCT { types[rt].cnt } else { 1 }; }
    let cons = sbytes(asms[vals[cb_callee(cb)].sub].cons);
    var nout: i64 = 0;
    var start = true;
    for ch in cons {
        if start && ch == '=' { nout++; }
        start = ch == ',';
    }
    return nout - nret;
}
// CallBase::getParamElementType(ArgNo)
fn msn_param_element_type(cb: i32, k: i64) -> i32 {
    let a = aset_find(cb_param_set(cb, k), AK_ElementType);
    if a < 0 { return -1; }
    return attrs[a].ty;
}
// visitAsmInstruction(I)
fn msn_visit_asm(cb: i32) {
    msn_at(cb);
    let outs = msn_num_output_args(cb);
    let n = nops(cb) - 1;
    for k in outs..n { msn_instrument_asm_argument(op(cb, k), msn_param_element_type(cb, k), cb, false); }
    for k in outs { msn_instrument_asm_argument(op(cb, k), msn_param_element_type(cb, k), cb, true); }
    msn_set_clean(cb);
}

// visitInstruction(I): strict checking of every sized operand
fn msn_visit_instruction(i: i32) {
    for k in nops(i) {
        let o = op(i, k);
        if msn_is_sized(vals[o].ty) { msn_insert_check_shadow_of(o, i); }
    }
    msn_set_clean(i);
}

// ---------------------------------------------------------------------------------------------
// VarArgAMD64Helper

let MSN_AMD64_GP_END: i64 = 48;
let MSN_AMD64_FP_END_SSE: i64 = 176;
let MSN_VA_LIST_TAG_SIZE: i64 = 24;

var msn_va_fp_end: i64 = 176;
var msn_va_starts: i32[>..<];

// CreateVarArgHelper + the VarArgAMD64Helper constructor
fn msn_va_init(f: i32) {
    if msn_tt.arch != TA_x86_64 { msn_fail("the vararg helper of a target other than x86-64"); }
    msn_va_starts.clear();
    msn_va_fp_end = MSN_AMD64_FP_END_SSE;
    let a = aset_find_str(alist_fn(func_attrs(f)), "target-features");
    if a >= 0 && attrs[a].sval >= 0 && asn_contains(sbytes(attrs[a].sval), "-sse") { msn_va_fp_end = MSN_AMD64_GP_END; }
}

fn msn_va_shadow_ptr(off: i64) -> i32 { msn_ptr_add(msn_va_arg_tls, c_int(msn_intptr, off), "_msarg_va_s") }
fn msn_va_origin_ptr(off: i64) -> i32 { msn_ptr_add(msn_va_arg_origin_tls, c_int(msn_intptr, off), "_msarg_va_o") }

// CleanUnusedTLS(IRB, ShadowBase, BaseOffset)
fn msn_va_clean_unused_tls(base: i32, base_offset: i64) {
    if base_offset >= MSN_PARAM_TLS_SIZE { return; }
    irb_memset(base, c_int(T_I8, 0), c_int(T_I32, MSN_PARAM_TLS_SIZE - base_offset), 8, false);
}
// unpoisonVAListTagForInst(I)
fn msn_va_unpoison_tag(i: i32) {
    msn_at(i);
    let sp, opp = msn_shadow_origin_ptr(op(i, 0), T_I8, 8, true);
    irb_memset(sp, c_int(T_I8, 0), c_int(T_I64, MSN_VA_LIST_TAG_SIZE), 8, false);
}
let MSN_CC_WIN64: i32 = 79;
fn msn_va_visit_va_start(i: i32) {
    if globs[glob_of(msn_f)].cc == MSN_CC_WIN64 { return; }
    msn_va_starts.push(i);
    msn_va_unpoison_tag(i);
}
fn msn_va_visit_va_copy(i: i32) {
    if globs[glob_of(msn_f)].cc == MSN_CC_WIN64 { return; }
    msn_va_unpoison_tag(i);
}

// classifyArgument: 0 general purpose, 1 floating point, 2 memory
fn msn_amd64_classify(t: i32) -> i64 {
    let k = types[t].kind;
    if k == TK_X86_FP80 { return 2; }
    if ty_is_fp(ty_scalar(t)) { return 1; }
    if k == TK_INT && ty_bits(t) <= 64 { return 0; }
    if k == TK_PTR { return 0; }
    return 2;
}

// VarArgAMD64Helper::visitCallBase(CB, IRB): IRB is before CB
fn msn_va_visit_call_base(cb: i32) {
    var gp: i64 = 0;
    var fp: i64 = MSN_AMD64_GP_END;
    var overflow = msn_va_fp_end;
    let nparams = ty_fn_nparams(insts[inst_of(cb)].ty2);
    for k in cb_nargs(cb) {
        let a = op(cb, k);
        let fixed = k < nparams;
        if cb_param_attr(cb, k, AK_ByVal) >= 0 {
            if fixed { continue; }
            let asz = dl_alloc_size(cb_param_byval_type(cb, k));
            let aligned = align_to(asz, 8);
            let base_off = overflow;
            let sbase = msn_va_shadow_ptr(overflow);
            var obase: i32 = -1;
            if msn_track != 0 { obase = msn_va_origin_ptr(overflow); }
            overflow += aligned;
            if overflow > MSN_PARAM_TLS_SIZE { msn_va_clean_unused_tls(sbase, base_off); continue; }
            let sp, opp = msn_shadow_origin_ptr(a, T_I8, MSN_SHADOW_TLS_ALIGN, false);
            irb_memcpy(sbase, MSN_SHADOW_TLS_ALIGN, sp, MSN_SHADOW_TLS_ALIGN, c_int(T_I64, asz), false);
            if msn_track != 0 { irb_memcpy(obase, MSN_SHADOW_TLS_ALIGN, opp, MSN_SHADOW_TLS_ALIGN, c_int(T_I64, asz), false); }
            continue;
        }
        var ak = msn_amd64_classify(vals[a].ty);
        if ak == 0 && gp >= MSN_AMD64_GP_END { ak = 2; }
        if ak == 1 && fp >= msn_va_fp_end { ak = 2; }
        var sbase: i32 = -1;
        var obase: i32 = -1;
        if ak == 0 {
            sbase = msn_va_shadow_ptr(gp);
            if msn_track != 0 { obase = msn_va_origin_ptr(gp); }
            gp += 8;
        } else if ak == 1 {
            sbase = msn_va_shadow_ptr(fp);
            if msn_track != 0 { obase = msn_va_origin_ptr(fp); }
            fp += 16;
        } else {
            if fixed { continue; }
            let asz = dl_alloc_size(vals[a].ty);
            let aligned = align_to(asz, 8);
            let base_off = overflow;
            sbase = msn_va_shadow_ptr(overflow);
            if msn_track != 0 { obase = msn_va_origin_ptr(overflow); }
            overflow += aligned;
            if overflow > MSN_PARAM_TLS_SIZE { msn_va_clean_unused_tls(sbase, base_off); continue; }
        }
        if fixed { continue; }
        let shadow = msn_get_shadow(a);
        msn_store(shadow, sbase, MSN_SHADOW_TLS_ALIGN);
        if msn_track != 0 {
            let origin = msn_get_origin(a);
            let ss, sc = msn_store_size(vals[shadow].ty);
            msn_paint_origin(origin, obase, ss, sc, max(MSN_SHADOW_TLS_ALIGN, MSN_MIN_ORIGIN_ALIGN));
        }
    }
    let osz = c_int(T_I64, overflow - msn_va_fp_end);
    msn_store(osz, msn_va_arg_overflow_size_tls, msn_abi_align(T_I64));
}

// VarArgAMD64Helper::finalizeInstrumentation
fn msn_va_finalize() {
    var tls_copy: i32 = -1;
    var tls_origin_copy: i32 = -1;
    var ovf: i32 = -1;
    if msn_va_starts.len > 0 {
        msn_at(msn_prologue_end);
        ovf = msn_load(T_I64, msn_va_arg_overflow_size_tls, msn_abi_align(T_I64), "");
        let copy_size = irb_binop(OP_ADD, c_int(msn_intptr, msn_va_fp_end), ovf, "", false);
        tls_copy = asn_create_alloca(T_I8, copy_size, "");
        asn_set_align(tls_copy, MSN_SHADOW_TLS_ALIGN as u64);
        irb_memset(tls_copy, c_int(T_I8, 0), copy_size, MSN_SHADOW_TLS_ALIGN, false);
        let tls_size = c_int(msn_intptr, MSN_PARAM_TLS_SIZE);
        let src_size = irb_intrinsic_call(IID_umin as i64, [vals[copy_size].ty as i32], [copy_size, tls_size], []);
        irb_memcpy(tls_copy, MSN_SHADOW_TLS_ALIGN, msn_va_arg_tls, MSN_SHADOW_TLS_ALIGN, src_size, false);
        if msn_track != 0 {
            tls_origin_copy = asn_create_alloca(T_I8, copy_size, "");
            asn_set_align(tls_origin_copy, MSN_SHADOW_TLS_ALIGN as u64);
            irb_memcpy(tls_origin_copy, MSN_SHADOW_TLS_ALIGN, msn_va_arg_origin_tls, MSN_SHADOW_TLS_ALIGN, src_size, false);
        }
    }
    for oi in msn_va_starts {
        msn_at_next(oi);
        let tag = op(oi, 0);
        let rsapp = msn_ptr_add(tag, c_int(msn_intptr, 16), "");
        let rsap = msn_load(msn_ptr_ty, rsapp, msn_abi_align(msn_ptr_ty), "");
        let rss, rso = msn_shadow_origin_ptr(rsap, T_I8, 16, true);
        irb_memcpy(rss, 16, tls_copy, 16, c_int(T_I64, msn_va_fp_end), false);
        if msn_track != 0 { irb_memcpy(rso, 16, tls_origin_copy, 16, c_int(T_I64, msn_va_fp_end), false); }
        let oapp = msn_ptr_add(tag, c_int(msn_intptr, 8), "");
        let oap = msn_load(msn_ptr_ty, oapp, msn_abi_align(msn_ptr_ty), "");
        let oas, oao = msn_shadow_origin_ptr(oap, T_I8, 16, true);
        var src = msn_const_gep1_32(T_I8, tls_copy, msn_va_fp_end);
        irb_memcpy(oas, 16, src, 16, ovf, false);
        if msn_track != 0 {
            src = msn_const_gep1_32(T_I8, tls_origin_copy, msn_va_fp_end);
            irb_memcpy(oao, 16, src, 16, ovf, false);
        }
    }
}

// ---------------------------------------------------------------------------------------------
// InstVisitor<MemorySanitizerVisitor>::visit(I)

fn msn_visit(i: i32) {
    let o = iop(i) as i64;
    if o == OP_LOAD { msn_visit_load(i); return; }
    if o == OP_STORE { msn_visit_store(i); return; }
    if o == OP_ATOMICRMW || o == OP_CMPXCHG {
        msn_handle_cas_or_rmw(i);
        insts[inst_of(i)].ord = msn_add_release_ordering(insts[inst_of(i)].ord);
        return;
    }
    if o == OP_SWITCH { msn_visit_switch(i); return; }
    if o == OP_EXTRACTELEMENT { msn_visit_extract_element(i); return; }
    if o == OP_INSERTELEMENT { msn_visit_insert_element(i); return; }
    if o == OP_SHUFFLEVECTOR { msn_visit_shuffle(i); return; }
    if o == OP_SEXT || o == OP_ZEXT || o == OP_TRUNC { msn_visit_ext_trunc(i); return; }
    if o == OP_BITCAST { msn_visit_bitcast(i); return; }
    if o == OP_PTRTOINT { msn_visit_ptr_int_cast(i, "_msprop_ptrtoint"); return; }
    if o == OP_INTTOPTR { msn_visit_ptr_int_cast(i, "_msprop_inttoptr"); return; }
    if o == OP_FPTOSI || o == OP_FPTOUI || o == OP_SITOFP || o == OP_UITOFP { msn_handle_generic_vector_convert(i, false); return; }
    if o == OP_FPEXT || o == OP_FPTRUNC || o == OP_FNEG { msn_handle_shadow_or(i); return; }
    if o == OP_AND { msn_visit_and(i); return; }
    if o == OP_OR { msn_visit_or(i); return; }
    if o == OP_MUL { msn_visit_mul(i); return; }
    if o == OP_FADD || o == OP_FSUB || o == OP_FMUL || o == OP_ADD || o == OP_SUB || o == OP_XOR || o == OP_FDIV || o == OP_FREM {
        msn_handle_shadow_or(i);
        return;
    }
    if o == OP_UDIV || o == OP_SDIV || o == OP_UREM || o == OP_SREM { msn_handle_integer_div(i); return; }
    if o == OP_ICMP { msn_visit_icmp(i); return; }
    if o == OP_FCMP { msn_handle_shadow_or(i); return; }
    if o == OP_SHL || o == OP_ASHR || o == OP_LSHR { msn_handle_shift(i); return; }
    if o == OP_RET { msn_visit_return(i); return; }
    if o == OP_PHI { msn_visit_phi(i); return; }
    if o == OP_ALLOCA { msn_visit_alloca(i); return; }
    if o == OP_SELECT { msn_handle_select_like(i, op(i, 0), op(i, 1), op(i, 2)); return; }
    if o == OP_LANDINGPAD || o == OP_CATCHSWITCH || o == OP_CATCHPAD || o == OP_CLEANUPPAD || o == OP_FREEZE { msn_set_clean(i); return; }
    if o == OP_GEP { msn_handle_shadow_or(i); return; }
    if o == OP_EXTRACTVALUE { msn_visit_extractvalue(i); return; }
    if o == OP_INSERTVALUE { msn_visit_insertvalue(i); return; }
    if o == OP_RESUME || o == OP_CLEANUPRET || o == OP_CATCHRET { return; }
    if o == OP_CALL || o == OP_INVOKE || o == OP_CALLBR {
        let fnv = called_function(i);
        let id = if fnv >= 0 { func_iid(fnv) } else { 0 };
        // InstVisitor::delegateCallInst: only a CallInst of a function with an intrinsic ID is an IntrinsicInst
        // here (an unknown "llvm." name is not_intrinsic and goes to visitCallInst -> visitCallBase)
        if o != OP_CALL || fnv < 0 || id == 0 { msn_visit_call_base(i); return; }
        if id == IID_memcpy || id == IID_memcpy_inline { msn_visit_mem_transfer(i, false); return; }
        if id == IID_memmove { msn_visit_mem_transfer(i, true); return; }
        if id == IID_memset || id == IID_memset_inline { msn_visit_mem_set(i); return; }
        if id == IID_va_start { msn_va_visit_va_start(i); return; }
        if id == IID_va_copy { msn_va_visit_va_copy(i); return; }
        msn_visit_intrinsic(i);
        return;
    }
    msn_visit_instruction(i);
}
