// LoadStoreVectorizer: port of llvm/lib/Transforms/Vectorize/LoadStoreVectorizer.cpp (run, runOnPseudoBB,
// collectEquivalenceClasses, mergeEquivalenceClasses, gatherChains, getConstantOffset /
// getConstantOffsetComplexAddrs / getConstantOffsetSelects, checkIfSafeAddSequence, splitChainByMayAliasInstrs /
// isSafeToMove, splitChainByContiguity (gap filling), splitChainByAlignment (alloca alignment upgrade, chain
// extension), vectorizeChain, reorder, createExtraElementAfter, createMaskForExtraElements, deleteExtraElements,
// accessIsAllowedAndFast).
//
// Chains live in an arena (lsv_ci / lsv_co: instruction and OffsetFromLeader); a chain is a (start, length) run of
// it. Offsets are i64: index widths above 64 bits fail loudly. mergeEquivalenceClasses walks a DenseMap in pointer
// order; when that order could decide where new target classes go (more than one is created) we fail loudly.
import std;
import ir;
import irutil;
import instinfo;
import flags;
import datalayout;
import apint;
import knownbits;
import assume;
import constfold;
import cfold;
import vt;
import memloc;
import aa;
import domtree;
import scev;
import scev_create;
import scev_range;
import constrange;
import tti;
import tti_x86_vec;
import instsimplify;
import local;
import ic_loadstorealloca;
import vplan_interleave;
import aggressive_instcombine;
import analyses;

fn lsv_unported(what: const u8[:]) { fatal(str("LoadStoreVectorizer: ", what, " is not ported yet")); }

var lsv_fv: i32 = -1;
var lsv_to_erase: i32[>..<];        // ToErase
var lsv_extra = hm_new();            // ExtraElements (set)
var lsv_extra_order: i32[>..<];      // ExtraElements in insertion order (DenseSet iteration: deleteExtraElements)
var lsv_changed_any: bool = false;

// ---------------------------------------------------------------------------------------------
// instruction order within the block being vectorized (Instruction::comesBefore), renumbered after IR changes

var lsv_ord = hm_new();
var lsv_ord_bb: i32 = -1;
var lsv_ord_dirty: bool = true;
fn lsv_touch() { lsv_ord_dirty = true; }
fn lsv_pos(i: i32) -> i64 {
    let bb = inst_parent(i);
    if lsv_ord_dirty || bb != lsv_ord_bb {
        hm_clear(lsv_ord);
        var k: i64 = 0;
        var x = block_first(bb);
        while x >= 0 { hm_put(lsv_ord, x as u64, k); k++; x = inst_next(x); }
        lsv_ord_bb = bb;
        lsv_ord_dirty = false;
    }
    return hm_get(lsv_ord, i as u64, -1);
}
fn lsv_before(a: i32, b: i32) -> bool { lsv_pos(a) < lsv_pos(b) }

// ---------------------------------------------------------------------------------------------
// chains: (Inst, OffsetFromLeader) runs of the arena

var lsv_ci: i32[>..<];
var lsv_co: i64[>..<];
fn lsv_new_chain() -> i64 { lsv_ci.len }
fn lsv_push(i: i32, off: i64) { lsv_ci.push(i); lsv_co.push(off); }
// a copy of the run [s, s + n) at the end of the arena
fn lsv_copy_chain(s: i64, n: i64) -> i64 {
    let at = lsv_ci.len;
    for k in n { lsv_push(lsv_ci[s + k], lsv_co[s + k]); }
    return at;
}
// sortChainInBBOrder / sortChainInOffsetOrder (total orders: any sort gives the same result)
fn lsv_sort_chain(s: i64, n: i64, by_offset: bool) {
    var k: i64 = 1;
    while k < n {
        let ci = lsv_ci[s + k];
        let co = lsv_co[s + k];
        var j = k - 1;
        fn less(ai: i32, ao: i64, bi: i32, bo: i64) -> bool {
            if by_offset && ao != bo { return ao < bo; }
            return lsv_before(ai, bi);
        }
        while j >= 0 && less(ci, co, lsv_ci[s + j], lsv_co[s + j]) {
            lsv_ci[s + j + 1] = lsv_ci[s + j];
            lsv_co[s + j + 1] = lsv_co[s + j];
            j--;
        }
        lsv_ci[s + j + 1] = ci;
        lsv_co[s + j + 1] = co;
        k++;
    }
}

fn lsv_ptr(i: i32) -> i32 { if iop(i) == OP_LOAD { op(i, 0) } else { op(i, 1) } }
fn lsv_ty(i: i32) -> i32 { if iop(i) == OP_LOAD { vals[i].ty as i32 } else { vals[op(i, 0)].ty as i32 } }
fn lsv_align(i: i32) -> i64 { let a = insts[inst_of(i)].align; return if a == 0 { 1 } else { (1 as i64) << ((a - 1) as i64) }; }
fn lsv_as(i: i32) -> i64 { ptr_as(vals[lsv_ptr(i)].ty) }
fn lsv_is_invariant_load(i: i32) -> bool { iop(i) == OP_LOAD && inst_get_md(i, md_kind_id("invariant.load")) >= 0 }
fn lsv_idx_bits(as_: i64) -> i64 {
    let b = dl_ptr(as_).idx;
    if b > 64 { lsv_unported("pointer index widths over 64 bits"); }
    return b;
}
// sextOrTrunc to w bits of a 64-bit value
fn lsv_wrap(x: i64, w: i64) -> i64 {
    if w >= 64 { return x; }
    let sh = (64 - w) as u64;
    return (((x as! u64) << sh) as! i64) >> sh;
}

// ---------------------------------------------------------------------------------------------
// the IRBuilder (ConstantFolder; SetInsertPoint(I) takes I's debug location)

var lsb_pos: i32 = -1;
var lsb_dl: i32 = -1;
fn lsb_set(i: i32) { lsb_pos = i; lsb_dl = inst_get_md(i, 0); }
fn lsb_insert(iv: i32, name: const u8[:]) -> i32 {
    inst_insert_before(iv, lsb_pos);
    if name.len > 0 && vals[iv].ty != T_VOID { set_name(iv, name); }
    if lsb_dl >= 0 { inst_set_md(iv, 0, lsb_dl); }
    lsv_touch();
    return iv;
}
fn lsb_align_code(al: i64) -> u8 { if al <= 0 { 0 } else { (log2_exact(al) + 1) as u8 } }
fn lsb_load(ty: i32, p: i32, al: i64, name: const u8[:]) -> i32 {
    let l = create_inst(OP_LOAD, ty, [p]);
    insts[inst_of(l)].align = lsb_align_code(al);
    return lsb_insert(l, name);
}
fn lsb_store(v: i32, p: i32, al: i64) -> i32 {
    let s = create_inst(OP_STORE, T_VOID, [v, p]);
    insts[inst_of(s)].align = lsb_align_code(al);
    return lsb_insert(s, "");
}
// CreatePtrAdd(Ptr, Offset, Name): a GEP of i8
fn lsb_ptr_add(p: i32, off: i32, name: const u8[:]) -> i32 {
    if is_constant(p) && is_constant(off) { return ce_gep(T_I8, p, [off], 0, -1); }
    let g = create_inst(OP_GEP, vals[p].ty as i32, [p, off]);
    insts[inst_of(g)].ty2 = T_I8;
    return lsb_insert(g, name);
}
fn lsb_extract(vec: i32, idx: i64, name: const u8[:]) -> i32 {
    let ci = c_int(T_I64, idx);
    if is_constant(vec) { let f = ce_extractelement(vec, ci); if f >= 0 { return f; } }
    return lsb_insert(create_inst(OP_EXTRACTELEMENT, ty_elem(vals[vec].ty), [vec, ci]), name);
}
fn lsb_insert_elt(vec: i32, v: i32, idx: i64) -> i32 {
    let ci = c_int(T_I64, idx);
    if is_constant(vec) && is_constant(v) { let f = ce_insertelement(vec, v, ci); if f >= 0 { return f; } }
    return lsb_insert(create_inst(OP_INSERTELEMENT, vals[vec].ty as i32, [vec, v, ci]), "");
}
// CreateShuffleVector(V, Mask, Name): the second operand poison
fn lsb_shuffle(v: i32, mask: const i32[:], name: const u8[:]) -> i32 {
    let t = vals[v].ty as i32;
    let p = c_poison(t);
    if is_constant(v) { let f = ce_shufflevector(v, p, mask); if f >= 0 { return f; } }
    let rt = ty_vector(ty_elem(t), mask.len, false);
    let s = create_inst(OP_SHUFFLEVECTOR, rt, [v, p]);
    let at = ints.len as i32;
    for m in mask { ints.push(m); }
    insts[inst_of(s)].aux = at;
    insts[inst_of(s)].naux = mask.len as i32;
    return lsb_insert(s, name);
}
fn lsb_cast(o: i64, v: i32, ty: i32) -> i32 {
    if is_constant(v) { let r = ce_cast(o, v, ty); if r >= 0 { return r; } }
    return lsb_insert(create_inst(o, ty, [v]), "");
}
// CreateBitOrPointerCast(V, DestTy)
fn lsb_bit_or_pointer_cast(v: i32, dst: i32) -> i32 {
    let src = vals[v].ty as i32;
    if src == dst { return v; }
    let se = ty_scalar(src);
    let de = ty_scalar(dst);
    if ty_kind(se) == TK_PTR && ty_is_int(de) { return lsb_cast(OP_PTRTOINT, v, dst); }
    if ty_is_int(se) && ty_kind(de) == TK_PTR { return lsb_cast(OP_INTTOPTR, v, dst); }
    return lsb_cast(OP_BITCAST, v, dst);
}
// CreateMaskedLoad / CreateMaskedStore: llvm.masked.load(ptr, mask, passthru) / llvm.masked.store(v, ptr, mask)
// with the alignment as a parameter attribute
fn lsb_masked(id: i64, ov: const i32[:], args: const i32[:], ptr_arg: i64, al: i64) -> i32 {
    let f = au_get_declaration(id, ov);
    let fty = globs[glob_of(f)].vty;
    var opsv: i32[>..<] = [];
    for a in args { opsv.push(a); }
    opsv.push(f);
    let ci = create_inst(OP_CALL, ty_fn_ret(fty), opsv);
    insts[inst_of(ci)].ty2 = fty;
    ic::ic_call_add_param_attr(ci, ptr_arg, attr_int(AK_Alignment, al as u64));
    return lsb_insert(ci, "");
}

// ---------------------------------------------------------------------------------------------
// TTI queries (X86, else the TargetTransformInfoImplBase values)

fn lsv_vec_reg_bits() -> i64 { if tti_kind == TTI_X86 { x86_load_store_vec_reg_bit_width() } else { 128 } }
fn lsv_legal_masked(t: i32, is_load: bool) -> bool {
    if tti_kind != TTI_X86 { return false; }
    return if is_load { x86_is_legal_masked_load(t) } else { x86_is_legal_masked_store(t) };
}
// allowsMisalignedMemoryAccesses(Ctx, BitWidth, AS, Alignment, &Fast) of the integer EVT: X86 allows every
// misaligned access; Fast = isMemoryAccessFast
fn lsv_allows_misaligned(bits: i64, al: i64) -> bool, i64 {
    if tti_kind != TTI_X86 { return false, 0; }
    // isMemoryAccessFast(VT, Alignment): bit-aligned, or 128 / 256 bits without the slow-unaligned tuning
    if (8 * al) % bits == 0 { return true, 1; }
    var fast = true;
    if bits == 128 { fast = !ai_x86_feature("slow-unaligned-mem-16"); }
    if bits == 256 { fast = !ai_x86_feature("slow-unaligned-mem-32"); }
    return true, if fast { 1 } else { 0 };
}
// accessIsAllowedAndFast(SizeBytes, AS, Alignment, VecElemBits)
fn lsv_access_is_allowed_and_fast(size: i64, al: i64, elem_bits: i64) -> bool {
    if al % size == 0 { return true; }
    let ok, vspeed = lsv_allows_misaligned(size * 8, al);
    if !ok { return false; }
    let ok2, espeed = lsv_allows_misaligned(elem_bits, al);
    return vspeed >= espeed;
}

// ---------------------------------------------------------------------------------------------
// constant offsets between pointers

// checkNoWrapFlags(I, Signed): disjoint ors, or the add's nsw / nuw
fn lsv_no_wrap(i: i32, signed: bool) -> bool {
    let f = insts[inst_of(i)].flags;
    if iop(i) == OP_OR { return (f & FL_DISJOINT) != 0; }
    if iop(i) != OP_ADD && iop(i) != OP_SUB && iop(i) != OP_MUL && iop(i) != OP_SHL {
        fatal("internal: LoadStoreVectorizer: checkNoWrapFlags of a non-binary operator");
    }
    return (signed && (f & FL_NSW) != 0) || (!signed && (f & FL_NUW) != 0);
}
// isAddLike: an add or a disjoint or
fn lsv_is_add_like(v: i32) -> bool {
    if !is_inst(v) { return false; }
    if iop(v) == OP_ADD { return true; }
    return iop(v) == OP_OR && (insts[inst_of(v)].flags & FL_DISJOINT) != 0;
}
fn lsv_cint(v: i32) -> bool { vals[v].kind == VK_CINT }
fn lsv_sext(v: i32) -> i64 { let a = ci_ap(v); if a.w as i64 > 64 { lsv_unported("constants wider than 64 bits"); } return ap_sext64(a); }
// checkIfSafeAddSequence(IdxDiff, AddOpA, MatchingOpIdxA, AddOpB, MatchingOpIdxB, Signed)
fn lsv_safe_add_sequence(diff: i64, a: i32, ma: i64, b: i32, mb: i64, signed: bool) -> bool {
    if op(a, ma) != op(b, mb) { return false; }
    let oa = op(a, if ma == 1 { 0 } else { 1 });
    let ob = op(b, if mb == 1 { 0 } else { 1 });
    let ia = is_inst(oa);
    let ib = is_inst(ob);
    if ib && lsv_is_add_like(ob) && lsv_no_wrap(ob, signed) && lsv_cint(op(ob, 1)) {
        if op(ob, 0) == oa && diff == lsv_sext(op(ob, 1)) { return true; }
    }
    if ia && lsv_is_add_like(oa) && lsv_no_wrap(oa, signed) && lsv_cint(op(oa, 1)) {
        if op(oa, 0) == ob && diff == -lsv_sext(op(oa, 1)) { return true; }
    }
    if ia && ib && lsv_is_add_like(oa) && lsv_is_add_like(ob) && lsv_no_wrap(oa, signed) && lsv_no_wrap(ob, signed) &&
       lsv_cint(op(oa, 1)) && lsv_cint(op(ob, 1)) {
        if op(oa, 0) == op(ob, 0) && diff == lsv_sext(op(ob, 1)) - lsv_sext(op(oa, 1)) { return true; }
    }
    return false;
}
// the stride of a GEP's last index (gep_type_iterator::getSequentialElementStride)
fn lsv_last_index_stride(g: i32) -> i64 {
    var cur = gep_src_ty(g);
    let n = nops(g);
    if n == 2 { return dl_alloc_size(cur); }
    for k in 2..(n - 1) {
        let ix = op(g, k);
        if ty_is_struct(cur) { cur = ty_field(cur, cint_lo(ix) as i64); }
        else { cur = ty_elem(cur); }
    }
    if ty_is_struct(cur) { fatal("internal: LoadStoreVectorizer: a struct index is not sequential"); }
    return dl_alloc_size(ty_elem(cur));
}
// getConstantOffsetComplexAddrs(PtrA, PtrB, ContextInst, Depth): the result in the width of the index operands
recursive fn lsv_offset_complex(pa: i32, pb: i32, cx: i32, depth: i64) -> bool, i64, i64 {
    if !is_inst_op(pa, OP_GEP) || !is_inst_op(pb, OP_GEP) { return lsv_offset_selects(pa, pb, cx, depth); }
    if nops(pa) != nops(pb) || op(pa, 0) != op(pb, 0) || gep_src_ty(pa) != gep_src_ty(pb) { return false, 0, 0; }
    let n = nops(pa);
    for k in 1..(n - 1) { if op(pa, k) != op(pb, k) { return false, 0, 0; } }
    var oa = op(pa, n - 1);
    var ob = op(pb, n - 1);
    if !is_inst(oa) || !is_inst(ob) || iop(oa) != iop(ob) || vals[oa].ty != vals[ob].ty { return false, 0, 0; }
    let stride = lsv_last_index_stride(pa);
    if iop(oa) != OP_SEXT && iop(oa) != OP_ZEXT { return false, 0, 0; }
    let signed = iop(oa) == OP_SEXT;
    let va = op(oa, 0);
    ob = op(ob, 0);
    if !is_inst(ob) || vals[va].ty != vals[ob].ty { return false, 0, 0; }
    let w = ty_bits(vals[va].ty);
    if w > 64 { lsv_unported("index operands wider than 64 bits"); }
    let d = sc_minus(sc_get_scev(ob), sc_get_scev(va));
    if sc_is_cnc(d) { return false, 0, 0; }
    let rng = sc_get_signed_range(d);
    if !rg_is_single(rng) { return false, 0, 0; }
    let diff = ap_sext64(rg_single_elt(rng));
    var safe = false;
    if lsv_is_add_like(ob) && lsv_cint(op(ob, 1)) && diff <= lsv_sext(op(ob, 1)) && lsv_no_wrap(ob, signed) { safe = true; }
    oa = va;
    if !safe && is_inst(oa) && lsv_is_add_like(oa) && lsv_is_add_like(ob) && lsv_no_wrap(oa, signed) && lsv_no_wrap(ob, signed) {
        for ma in 2 { for mb in 2 { if !safe { safe = lsv_safe_add_sequence(diff, oa, ma, ob, mb, signed); } } }
    }
    let mask: u64 = if w == 64 { 0xFFFFFFFFFFFFFFFF } else { ((1 as u64) << (w as u64)) - 1 };
    let adiff: u64 = (if diff < 0 { (-diff) as! u64 } else { diff as u64 }) & mask;
    if !safe {
        // the known zero bits of the operand that is added to
        kb_cxt = cx;
        let sv = sq_no_ac;
        sq_no_ac = false;
        let known = kb_compute_all(if diff >= 0 { va } else { ob }, 0);
        sq_no_ac = sv;
        var allowed = ap_lo64(known.z) & mask;
        if signed { allowed = allowed & ~((1 as u64) << ((w - 1) as u64)); }
        safe = allowed >= adiff;
    }
    if !safe && !signed {
        let cv = if diff >= 0 { va } else { ob };
        let cr = sc_get_unsigned_range(sc_get_scev(cv));
        let lim = mask - adiff;
        safe = (ap_lo64(rg_umax(cr)) & mask) <= lim;
    }
    if safe { return true, lsv_wrap(diff * stride, w), w; }
    return false, 0, 0;
}
// getConstantOffsetSelects(PtrA, PtrB, ContextInst, Depth)
recursive fn lsv_offset_selects(pa: i32, pb: i32, cx: i32, depth0: i64) -> bool, i64, i64 {
    if depth0 == 3 { return false, 0, 0; }
    let depth = depth0 + 1;
    if is_inst_op(pa, OP_SELECT) && is_inst_op(pb, OP_SELECT) {
        if op(pa, 0) != op(pb, 0) { return false, 0, 0; }
        let okt, t = lsv_constant_offset(op(pa, 1), op(pb, 1), cx, depth);
        if !okt { return false, 0, 0; }
        let okf, f = lsv_constant_offset(op(pa, 2), op(pb, 2), cx, depth);
        if okf && f == t { return true, t, lsv_idx_bits(ptr_as(vals[pa].ty)); }
    }
    return false, 0, 0;
}
// getConstantOffset(PtrA, PtrB, ContextInst, Depth): the offset of PtrB from PtrA in the index width of PtrA
recursive fn lsv_constant_offset(pa0: i32, pb0: i32, cx: i32, depth: i64) -> bool, i64 {
    let orig = lsv_idx_bits(ptr_as(vals[pa0].ty));
    let pa = strip_and_accumulate_offsets(pa0, false, false, false);
    let off_a = vt_off;
    let pb = strip_and_accumulate_offsets(pb0, false, false, false);
    let off_b = vt_off;
    let nw = dl_store_size(vals[pa].ty as i32) * 8;
    if nw != dl_store_size(vals[pb].ty as i32) * 8 { return false, 0; }
    let oa = lsv_wrap(off_a, nw);
    let ob = lsv_wrap(off_b, nw);
    if pa == pb { return true, lsv_wrap(ob - oa, orig); }
    let d = sc_minus(sc_get_scev(pb), sc_get_scev(pa));
    if !sc_is_cnc(d) {
        let rng = sc_get_signed_range(d);
        if rg_is_single(rng) {
            if rg_w(rng) > 64 { lsv_unported("pointer differences wider than 64 bits"); }
            let dist = lsv_wrap(ap_sext64(rg_single_elt(rng)), nw);
            return true, lsv_wrap(ob - oa + dist, orig);
        }
    }
    let ok, diff, w = lsv_offset_complex(pa, pb, cx, depth);
    if ok { return true, lsv_wrap(ob - oa + diff, orig); }
    return false, 0;
}

// ---------------------------------------------------------------------------------------------
// equivalence classes (MapVector<EqClassKey, SmallVector<Instruction *>>: keys in insertion order)

var lsv_k_uo: i32[>..<];       // getUnderlyingObject of the pointer (a select's condition)
var lsv_k_as: i64[>..<];
var lsv_k_bits: i64[>..<];
var lsv_k_ld: bool[>..<];
var lsv_k_dead: bool[>..<];    // erased by mergeEquivalenceClasses
var lsv_k_list: i32[>..<];     // the key's instruction list: a run of lsv_l_*
var lsv_l_head: i64[>..<];     // per key: a growable list as (start, len) in lsv_l_pool, copied when it grows
var lsv_l_len: i64[>..<];
var lsv_l_pool: i32[>..<];
fn lsv_class_find(uo: i32, as_: i64, bits: i64, ld: bool) -> i64 {
    for k in lsv_k_uo.len {
        if !lsv_k_dead[k] && lsv_k_uo[k] == uo && lsv_k_as[k] == as_ && lsv_k_bits[k] == bits && lsv_k_ld[k] == ld { return k; }
    }
    return -1;
}
fn lsv_class_add_key(uo: i32, as_: i64, bits: i64, ld: bool) -> i64 {
    lsv_k_uo.push(uo); lsv_k_as.push(as_); lsv_k_bits.push(bits); lsv_k_ld.push(ld); lsv_k_dead.push(false);
    lsv_l_head.push(lsv_l_pool.len); lsv_l_len.push(0);
    return lsv_k_uo.len - 1;
}
fn lsv_class_append(k: i64, i: i32) {
    // move the list to the end of the pool unless it is already there
    if lsv_l_head[k] + lsv_l_len[k] != lsv_l_pool.len {
        let at = lsv_l_pool.len;
        for j in lsv_l_len[k] { lsv_l_pool.push(lsv_l_pool[lsv_l_head[k] + j]); }
        lsv_l_head[k] = at;
    }
    lsv_l_pool.push(i);
    lsv_l_len[k] = lsv_l_len[k] + 1;
}
fn lsv_classes_clear() {
    lsv_k_uo.clear(); lsv_k_as.clear(); lsv_k_bits.clear(); lsv_k_ld.clear(); lsv_k_dead.clear();
    lsv_l_head.clear(); lsv_l_len.clear(); lsv_l_pool.clear();
}

// VectorType::isValidElementType
fn lsv_valid_elem_ty(t: i32) -> bool { ty_is_int(t) || ty_is_fp(t) || ty_kind(t) == TK_PTR || ty_kind(t) == TK_BYTE }

// collectEquivalenceClasses(Begin, End): the loads / stores of [b, e) by (underlying object, address space,
// element size, load or store)
fn lsv_collect_equivalence_classes(b: i32, e: i32) {
    lsv_classes_clear();
    var i = b;
    while i >= 0 && i != e {
        let o = iop(i);
        let ni = inst_next(i);
        if o != OP_LOAD && o != OP_STORE { i = ni; continue; }
        if insts[inst_of(i)].ord != 0 || (insts[inst_of(i)].bits & 1) != 0 { i = ni; continue; }
        // TTI.isLegalToVectorizeLoad / Store: true
        let ty = lsv_ty(i);
        if !lsv_valid_elem_ty(ty_scalar(ty)) { i = ni; continue; }
        let tsz = dl_size_bits(ty);
        if tsz % 8 != 0 { i = ni; continue; }
        if ty_is_vector(ty) && ty_kind(ty_scalar(ty)) == TK_PTR { i = ni; continue; }
        let p = lsv_ptr(i);
        let as_ = ptr_as(vals[p].ty);
        let vreg = lsv_vec_reg_bits();
        fn pow2(x: i64) -> bool { x > 0 && (x & (x - 1)) == 0 }
        if (!ty_is_vector(ty) && !pow2(dl_size_bits(ty))) || (ty_is_vector(ty) && !pow2(dl_size_bits(ty_scalar(ty)))) { i = ni; continue; }
        // (TTI.getLoadVectorFactor returns VF, which is nonzero here)
        if tsz > vreg / 2 { i = ni; continue; }
        var uo = get_underlying_object(p, 10);
        if is_inst_op(uo, OP_SELECT) { uo = op(uo, 0); }
        let bits = dl_size_bits(ty_scalar(ty));
        var k = lsv_class_find(uo, as_, bits, o == OP_LOAD);
        if k < 0 { k = lsv_class_add_key(uo, as_, bits, o == OP_LOAD); }
        lsv_class_append(k, i);
        i = ni;
    }
    lsv_merge_equivalence_classes();
}

// mergeEquivalenceClasses: classes whose underlying objects are one-level indirections of each other (by the
// reduced key: address space, element size, load or store) merge into the ultimate target's class
fn lsv_merge_equivalence_classes() {
    let n0 = lsv_k_uo.len;
    if n0 < 2 { return; }
    // RedKeyToUOMap (MapVector of reduced keys; the UObjects of each in insertion order)
    var rk: i64[>..<] = [];   // per key: its reduced-key group (first key of the group)
    var any = false;
    for k in n0 {
        var g: i64 = -1;
        for j in k { if rk[j] == j && lsv_k_as[j] == lsv_k_as[k] && lsv_k_bits[j] == lsv_k_bits[k] && lsv_k_ld[j] == lsv_k_ld[k] { g = j; } }
        if g < 0 { rk.push(k); } else { rk.push(g); any = true; }
    }
    if !any { return; }
    var created: i64 = 0;
    for g in n0 {
        if rk[g] != g { continue; }
        var uos: i32[>..<] = [];
        for k in n0 { if rk[k] == g { var dup = false; for u in uos { if u == lsv_k_uo[k] { dup = true; } } if !dup { uos.push(lsv_k_uo[k]); } } }
        if uos.len < 2 { continue; }
        // GetUltimateTargets: one-level indirections, followed to the end
        var ind_from: i32[>..<] = [];
        var ind_to: i32[>..<] = [];
        for u in uos {
            let t = get_underlying_object(u, 1);
            if t != u { ind_from.push(u); ind_to.push(t); }
        }
        for u in uos {
            var t = u;
            var again = true;
            while again {
                again = false;
                for x in ind_from.len { if ind_from[x] == t { t = ind_to[x]; again = true; break; } }
            }
            if t == u { continue; }
            let kf = lsv_class_find(u, lsv_k_as[g], lsv_k_bits[g], lsv_k_ld[g]);
            var kt = lsv_class_find(t, lsv_k_as[g], lsv_k_bits[g], lsv_k_ld[g]);
            if kt < 0 { kt = lsv_class_add_key(t, lsv_k_as[g], lsv_k_bits[g], lsv_k_ld[g]); created++; }
            if created > 1 { lsv_unported("mergeEquivalenceClasses creating several target classes (DenseMap order)"); }
            // std::merge in block order
            var merged: i32[>..<] = [];
            var a: i64 = 0;
            var b: i64 = 0;
            let fa = lsv_l_head[kf];
            let fb = lsv_l_head[kt];
            let na = lsv_l_len[kf];
            let nb = lsv_l_len[kt];
            while a < na && b < nb {
                let x = lsv_l_pool[fa + a];
                let y = lsv_l_pool[fb + b];
                if lsv_before(y, x) { merged.push(y); b++; } else { merged.push(x); a++; }
            }
            while a < na { merged.push(lsv_l_pool[fa + a]); a++; }
            while b < nb { merged.push(lsv_l_pool[fb + b]); b++; }
            lsv_l_head[kt] = lsv_l_pool.len;
            lsv_l_len[kt] = merged.len;
            for m in merged { lsv_l_pool.push(m); }
            lsv_k_dead[kf] = true;
        }
    }
}

// ---------------------------------------------------------------------------------------------
// gatherChains(Instrs): chains of accesses at constant offsets from their leader; up to 64 most recently used
// chains are tried; the result in MRU order (chains of one element dropped)

var lsv_g_start: i64[>..<];   // the chains being gathered (MRU order: index 0 = front), as arena runs
var lsv_g_len: i64[>..<];
fn lsv_gather_chains(list_at: i64, n: i64, out_s: i64[>..<]&, out_n: i64[>..<]&) {
    out_s.clear();
    out_n.clear();
    if n == 0 { return; }
    // each chain is kept as a linked growth: elements appended by copying the run to the arena end
    var mru: i64[>..<] = [];   // indices into lsv_g_*
    lsv_g_start.clear();
    lsv_g_len.clear();
    for t in n {
        let i = lsv_l_pool[list_at + t];
        var found: i64 = -1;
        var off: i64 = 0;
        var j: i64 = 0;
        while j < 64 && j < mru.len {
            let c = mru[j];
            let leader = lsv_ci[lsv_g_start[c]];
            let cx = if lsv_before(leader, i) { i } else { leader };
            let ok, o = lsv_constant_offset(lsv_ptr(leader), lsv_ptr(i), cx, 0);
            if ok { found = j; off = o; break; }
            j++;
        }
        if found >= 0 {
            let c = mru[found];
            if lsv_g_start[c] + lsv_g_len[c] != lsv_ci.len { lsv_g_start[c] = lsv_copy_chain(lsv_g_start[c], lsv_g_len[c]); }
            lsv_push(i, off);
            lsv_g_len[c] = lsv_g_len[c] + 1;
            // move to the front
            var k = found;
            while k > 0 { mru[k] = mru[k - 1]; k--; }
            mru[0] = c;
        } else {
            let at = lsv_new_chain();
            lsv_push(i, 0);
            lsv_g_start.push(at);
            lsv_g_len.push(1);
            mru.push(0);
            var k = mru.len - 1;
            while k > 0 { mru[k] = mru[k - 1]; k--; }
            mru[0] = lsv_g_start.len - 1;
        }
    }
    for c in mru { if lsv_g_len[c] > 1 { out_s.push(lsv_g_start[c]); out_n.push(lsv_g_len[c]); } }
}

// ---------------------------------------------------------------------------------------------
// splitChainByMayAliasInstrs

// isSafeToMove<IsLoadChain>(ChainElem, ChainBegin, ChainOffsets): nothing between them (loads: walking up from
// ChainElem to ChainBegin; stores: down) writes (loads) or touches (stores) ChainElem's memory
fn lsv_is_safe_to_move(elem: i32, begin: i32, is_load: bool, cs: i64, cn: i64) -> bool {
    if elem == begin { return true; }
    if lsv_is_invariant_load(elem) { return true; }
    fn chain_offset(x: i32) -> bool, i64 {
        for k in cn { if lsv_ci[cs + k] == x { return true, lsv_co[cs + k]; } }
        return false, 0;
    }
    let ok0, eoff = chain_offset(elem);
    let esz = dl_store_size(lsv_ty(elem));
    let loc = ml_get(elem);
    var it = if is_load { inst_prev(elem) } else { inst_next(elem) };
    let stop = if is_load { inst_prev(begin) } else { inst_next(begin) };
    while it >= 0 && it != stop {
        let i = it;
        it = if is_load { inst_prev(i) } else { inst_next(i) };
        if !inst_may_read_or_write_memory(i) { continue; }
        if is_load && iop(i) == OP_LOAD { continue; }
        if !is_load && lsv_is_invariant_load(i) { continue; }
        let ok, ioff = chain_offset(i);
        if ok {
            let isz = dl_store_size(lsv_ty(i));
            if ioff == eoff || (ioff <= eoff && ioff + isz > eoff) || (eoff <= ioff && eoff + esz > ioff) { return false; }
            continue;
        }
        let mr = aa_inst_loc_mr_simple(i, loc);
        if (is_load && mr_is_mod(mr)) || (!is_load && mr != MR_NO) { return false; }
    }
    return true;
}
// the chains of a split, as arena runs
fn lsv_split_by_may_alias(cs: i64, cn: i64, out_s: i64[>..<]&, out_n: i64[>..<]&) {
    out_s.clear(); out_n.clear();
    if cn == 0 { return; }
    lsv_sort_chain(cs, cn, false);
    let is_load = iop(lsv_ci[cs]) == OP_LOAD;
    // loads walk the chain forward, stores backward
    fn at(k: i64) -> i64 { if is_load { cs + k } else { cs + cn - 1 - k } }
    var ns = lsv_new_chain();
    lsv_push(lsv_ci[at(0)], lsv_co[at(0)]);
    var nn: i64 = 1;
    for k in 1..cn {
        let e = at(k);
        if lsv_is_safe_to_move(lsv_ci[e], lsv_ci[ns], is_load, cs, cn) {
            if ns + nn != lsv_ci.len { ns = lsv_copy_chain(ns, nn); }
            lsv_push(lsv_ci[e], lsv_co[e]);
            nn++;
        } else {
            if nn > 1 { out_s.push(ns); out_n.push(nn); }
            ns = lsv_new_chain();
            lsv_push(lsv_ci[e], lsv_co[e]);
            nn = 1;
        }
    }
    if nn > 1 { out_s.push(ns); out_n.push(nn); }
}

// getChainElemTy(C): an integer of the pointer size if an element is a pointer, else the first integer element
// type, else the first element's
fn lsv_chain_elem_ty(cs: i64, cn: i64) -> i32 {
    for k in cn {
        if ty_kind(ty_scalar(lsv_ty(lsv_ci[cs + k]))) == TK_PTR { return ty_int(dl_size_bits(ty_scalar(lsv_ty(lsv_ci[cs])))); }
    }
    for k in cn { let t = ty_scalar(lsv_ty(lsv_ci[cs + k])); if ty_is_int(t) { return t; } }
    return ty_scalar(lsv_ty(lsv_ci[cs]));
}

// createExtraElementAfter(Prev, Ty, Offset, Prefix, Alignment): a load (or a store of poison) at Prev's address
// plus Offset, right after Prev
fn lsv_create_extra_element_after(prev: i32, prev_off: i64, ty: i32, off: i64, prefix: const u8[:], al: i64) -> i32 {
    let nx = inst_next(prev);
    lsb_set(nx);
    let iw = lsv_idx_bits(lsv_as(prev));
    let offc = c_int(ty_int(iw), off);
    var ne: i32 = -1;
    if iop(prev) == OP_LOAD {
        let g = lsb_ptr_add(op(prev, 0), offc, str(prefix, "GEP"));
        ne = lsb_load(ty, g, al, prefix);
    } else {
        let g = lsb_ptr_add(op(prev, 1), offc, str(prefix, "GEP"));
        ne = lsb_store(c_poison(ty), g, al);
    }
    ic::inst_copy_metadata(ne, prev);
    hm_put(lsv_extra, ne as u64, 1);
    lsv_extra_order.push(ne);
    lsv_push(ne, prev_off + off);
    return ne;
}
fn lsv_is_extra(i: i32) -> bool { hm_has(lsv_extra, i as u64) }

// splitChainByContiguity: runs of contiguous (or overlapping by whole elements) accesses; with legal masked
// accesses a gap of one or two elements (at a chain position 1 mod 4) is filled with extra elements
fn lsv_split_by_contiguity(cs: i64, cn: i64, out_s: i64[>..<]&, out_n: i64[>..<]&) {
    out_s.clear(); out_n.clear();
    if cn == 0 { return; }
    lsv_sort_chain(cs, cn, true);
    let c0 = lsv_ci[cs];
    let is_load = iop(c0) == OP_LOAD;
    let et = ty_scalar(lsv_ty(c0));
    let maxbits = lsv_vec_reg_bits();
    let opt_align = maxbits / 8;
    let maxn = maxbits / dl_size_bits(et);
    let try_fill = lsv_legal_masked(ty_vector(et, maxn, false), is_load);
    // the best aligned element
    var best_al = lsv_align(c0);
    var best_off = lsv_co[cs];
    for k in cn { let a = lsv_align(lsv_ci[cs + k]); if a > best_al { best_al = a; best_off = lsv_co[cs + k]; } }
    fn derive_align(noff: i64) -> i64 {
        // commonAlignment(BestAlignedElemAlign, |NewOffset - BestOffset|)
        var d = noff - best_off;
        if d < 0 { d = -d; }
        if d == 0 { return best_al; }
        var a = best_al;
        while (d as! u64) % (a as! u64) != 0 { a = a / 2; }
        return a;
    }
    let iw = lsv_idx_bits(lsv_as(c0));
    let ebits = dl_size_bits(lsv_chain_elem_ty(cs, cn));
    // Ret.back(): a run being built at the arena end
    var rs = lsv_new_chain();
    lsv_push(lsv_ci[cs], lsv_co[cs]);
    var rn: i64 = 1;
    var runs_s: i64[>..<] = [];
    var runs_n: i64[>..<] = [];
    var prev_i = lsv_ci[cs];
    var prev_off = lsv_co[cs];
    for k in 1..cn {
        let ii = lsv_ci[cs + k];
        let ioff = lsv_co[cs + k];
        let psz = dl_store_size(lsv_ty(prev_i));
        let prev_end = lsv_wrap(prev_off + psz, iw);
        let sz = dl_store_size(lsv_ty(ii));
        let end = lsv_wrap(ioff + sz, iw);
        var contiguous = false;
        if ioff <= prev_end {
            let overlap = prev_end - ioff;
            if (8 * overlap) % ebits == 0 { contiguous = true; }
        }
        var filled = false;
        if !contiguous && try_fill && psz == sz {
            let gap = ioff - prev_end;
            if rs + rn != lsv_ci.len { rs = lsv_copy_chain(rs, rn); }
            if gap == psz {
                lsv_create_extra_element_after(prev_i, prev_off, lsv_ty(prev_i), psz, "GapFill", derive_align(prev_end));
                rn++;
                filled = true;
            }
            if gap == 2 * psz && rn % 4 == 1 {
                let e1 = lsv_create_extra_element_after(prev_i, prev_off, lsv_ty(prev_i), psz, "GapFill", derive_align(prev_end));
                rn++;
                lsv_create_extra_element_after(e1, prev_off + psz, lsv_ty(prev_i), psz, "GapFill", derive_align(prev_end + psz));
                rn++;
                filled = true;
            }
        }
        if contiguous || filled {
            if rs + rn != lsv_ci.len { rs = lsv_copy_chain(rs, rn); }
            lsv_push(ii, ioff);
            rn++;
        } else {
            runs_s.push(rs); runs_n.push(rn);
            rs = lsv_new_chain();
            lsv_push(ii, ioff);
            rn = 1;
        }
        if end >= prev_end { prev_i = ii; prev_off = ioff; }
    }
    runs_s.push(rs); runs_n.push(rn);
    for k in runs_s.len { if runs_n[k] > 1 { out_s.push(runs_s[k]); out_n.push(runs_n[k]); } }
}

// splitChainByAlignment: from each start, the longest prefix that fits a vector register and whose (possibly
// upgraded alloca) alignment allows a fast access, extended to a power of two with masked accesses when that is
// legal
fn lsv_split_by_alignment(cs: i64, cn: i64, out_s: i64[>..<]&, out_n: i64[>..<]&) {
    out_s.clear(); out_n.clear();
    if cn == 0 { return; }
    lsv_sort_chain(cs, cn, true);
    let c0 = lsv_ci[cs];
    let is_load = iop(c0) == OP_LOAD;
    let as_ = lsv_as(c0);
    let vreg_bytes = lsv_vec_reg_bits() / 8;
    var may_extra = false;
    for k in cn { if lsv_is_extra(lsv_ci[cs + k]) { may_extra = true; } }
    var cb: i64 = 0;
    while cb < cn {
        var cand_end: i64[>..<] = [];
        var cand_sz: i64[>..<] = [];
        var sz = dl_store_size(lsv_ty(lsv_ci[cs + cb]));
        var prev_end = lsv_co[cs + cb] + sz;
        for ce in (cb + 1)..cn {
            let end = lsv_co[cs + ce] + dl_store_size(lsv_ty(lsv_ci[cs + ce]));
            let added = if prev_end <= end { end - prev_end } else { 0 };
            sz += added;
            if sz > vreg_bytes { break; }
            cand_end.push(ce);
            cand_sz.push(sz);
            if end > prev_end { prev_end = end; }
        }
        var ci = cand_end.len - 1;
        var took = false;
        while ci >= 0 {
            let ce = cand_end[ci];
            var size = cand_sz[ci];
            ci--;
            let vet = lsv_chain_elem_ty(cs, cn);
            let vebits = dl_size_bits(vet);
            var nelems = 8 * size / vebits;
            let vf = 8 * vreg_bytes / vebits;
            // TTI.getLoadVectorFactor / getStoreVectorFactor: VF
            let target_vf = vf;
            if target_vf != vf && target_vf < nelems { continue; }
            let p = lsv_ptr(lsv_ci[cs + cb]);
            let is_alloca = as_ == dl_alloca_as() && is_inst_op(strip_ptr_casts(p), OP_ALLOCA);
            var al = lsv_align(lsv_ci[cs + cb]);
            if is_alloca && al % size != 0 && lsv_access_is_allowed_and_fast(size, 4, vebits) {
                let sv = sq_no_ac;
                sq_no_ac = true;
                let na = ic::lsa_get_or_enforce_known_alignment(p, 4, lsv_ci[cs + cb]);
                sq_no_ac = sv;
                lsv_touch();
                if na >= al { al = na; }
            }
            var ext_s: i64 = -1;
            var ext_n: i64 = 0;
            if !lsv_access_is_allowed_and_fast(size, al, vebits) {
                var ok = false;
                fn pow2(x: i64) -> bool { x > 0 && (x & (x - 1)) == 0 }
                if nelems < target_vf && !pow2(nelems) && vebits >= 8 {
                    let vebytes = vebits / 8;
                    var nn: i64 = 1;
                    while nn < nelems { nn *= 2; }
                    let nsize = vebytes * nn;
                    let legal = lsv_legal_masked(ty_vector(vet, nn, false), is_load);
                    if legal && lsv_access_is_allowed_and_fast(nsize, al, vebits) {
                        ext_s = lsv_new_chain();
                        let lead = lsv_ci[cs + cb];
                        let lead_off = lsv_co[cs + cb];
                        for x in (nn - nelems) {
                            lsv_create_extra_element_after(lead, lead_off, vet, size + x * vebytes, "Extend", 1);
                            ext_n++;
                        }
                        size = nsize;
                        nelems = nn;
                        ok = true;
                    }
                }
                if !ok { continue; }
            }
            // TTI.isLegalToVectorizeLoadChain / StoreChain: true
            if may_extra {
                var has_extra = false;
                for x in cb..(ce + 1) { if lsv_is_extra(lsv_ci[cs + x]) { has_extra = true; } }
                if has_extra && !lsv_legal_masked(ty_vector(vet, nelems, false), is_load) { continue; }
            }
            let ns = lsv_new_chain();
            for x in cb..(ce + 1) { lsv_push(lsv_ci[cs + x], lsv_co[cs + x]); }
            for x in ext_n { lsv_push(lsv_ci[ext_s + x], lsv_co[ext_s + x]); }
            out_s.push(ns);
            out_n.push(ce - cb + 1 + ext_n);
            cb = ce;
            took = true;
            break;
        }
        cb++;
    }
}

// ---------------------------------------------------------------------------------------------
// vectorizeChain

// reorder(I): the (transitive, same-block, non-phi) operands of I that follow it move right before it, in block order
fn lsv_reorder(iv: i32) {
    let bb = inst_parent(iv);
    var mv = hm_new();
    var wl: i32[>..<] = [iv];
    while wl.len > 0 {
        let w = wl.pop();
        for k in nops(w) {
            let m = op(w, k);
            if !is_inst(m) || iop(m) == OP_PHI { continue; }
            if inst_parent(m) != bb { continue; }
            if !lsv_before(m, iv) && !hm_has(mv, m as u64) { hm_put(mv, m as u64, 1); wl.push(m); }
        }
    }
    if mv.n == 0 { return; }
    var x = inst_next(iv);
    while x >= 0 {
        let n = inst_next(x);
        if hm_has(mv, x as u64) { inst_move_before(x, iv); }
        x = n;
    }
    lsv_touch();
}

// createMaskForExtraElements(C, VecTy)
fn lsv_mask_for_extra(cs: i64, cn: i64, nelem: i64, ebits: i64) -> i32 {
    var m: i32[>..<] = [];
    for k in nelem { m.push(c_false()); }
    for k in cn {
        let e = lsv_ci[cs + k];
        if lsv_is_extra(e) { continue; }
        let idx = 8 * (lsv_co[cs + k] - lsv_co[cs]) / ebits;
        let t = lsv_ty(e);
        if ty_is_vector(t) { for j in ty_count(t) { m[idx + j] = c_true(); } } else { m[idx] = c_true(); }
    }
    return ic::c_vector_get(ty_vector(T_I1, nelem, false), m);
}

fn lsv_vectorize_chain(cs: i64, cn: i64) -> bool {
    if cn < 2 { return false; }
    var has_extra = false;
    for k in cn { if lsv_is_extra(lsv_ci[cs + k]) { has_extra = true; } }
    if cn == 2 && has_extra { return false; }
    lsv_sort_chain(cs, cn, true);
    let c0 = lsv_ci[cs];
    let vet = lsv_chain_elem_ty(cs, cn);
    let ebits = dl_size_bits(vet);
    let is_load = iop(c0) == OP_LOAD;
    let as_ = lsv_as(c0);
    var bytes = dl_store_size(lsv_ty(c0));
    var prev_end = lsv_co[cs] + bytes;
    var chain_bytes = bytes;
    for k in 1..cn {
        let sz = dl_store_size(lsv_ty(lsv_ci[cs + k]));
        let end = lsv_co[cs + k] + sz;
        bytes = if prev_end <= end { end - prev_end } else { 0 };
        chain_bytes += bytes;
        if end > prev_end { prev_end = end; }
    }
    let nelem = 8 * chain_bytes / ebits;
    var vty = ty_vector(vet, nelem, false);
    var al = lsv_align(c0);
    if as_ == dl_alloca_as() {
        let sv = sq_no_ac;
        sq_no_ac = true;
        let ka = ic::lsa_get_or_enforce_known_alignment(lsv_ptr(c0), 0, c0);
        sq_no_ac = sv;
        if ka > al { al = ka; }
    }
    let ptr = lsv_ptr(c0);
    var vi: i32 = -1;
    if is_load {
        var first = c0;
        for k in cn { if lsv_before(lsv_ci[cs + k], first) { first = lsv_ci[cs + k]; } }
        lsb_set(first);
        if has_extra {
            let mask = lsv_mask_for_extra(cs, cn, nelem, ebits);
            let pz = c_poison(vty);
            let pty = vals[ptr].ty as i32;
            vi = lsb_masked(IID_masked_load, [vty, pty], [ptr, mask, pz], 0, al);
        } else {
            if nelem == 1 { vty = vet; }
            vi = lsb_load(vty, ptr, al, "");
        }
        for k in cn {
            let i = lsv_ci[cs + k];
            let t = lsv_ty(i);
            let idx = 8 * (lsv_co[cs + k] - lsv_co[cs]) / ebits;
            let nm = str(val_name(i), "");
            var v: i32 = -1;
            if !ty_is_vector(vty) {
                v = vi;
            } else if ty_is_vector(t) {
                var mask: i32[>..<] = [];
                for j in ty_count(t) { mask.push((idx + j) as i32); }
                v = lsb_shuffle(vi, mask, nm);
            } else {
                v = lsb_extract(vi, idx, nm);
            }
            if vals[v].ty != vals[i].ty { v = lsb_bit_or_pointer_cast(v, vals[i].ty as i32); }
            rauw(i, v);
        }
        lsv_reorder(vi);
    } else {
        var last = c0;
        for k in cn { if lsv_before(last, lsv_ci[cs + k]) { last = lsv_ci[cs + k]; } }
        lsb_set(last);
        var vec = c_poison(vty);
        for k in cn {
            let i = lsv_ci[cs + k];
            var idx = 8 * (lsv_co[cs + k] - lsv_co[cs]) / ebits;
            let t = lsv_ty(i);
            let sv = op(i, 0);
            if ty_is_vector(t) {
                for j in ty_count(t) {
                    var x = lsb_extract(sv, j, "");
                    if vals[x].ty as i32 != vet { x = lsb_bit_or_pointer_cast(x, vet); }
                    vec = lsb_insert_elt(vec, x, idx);
                    idx++;
                }
            } else {
                var x = sv;
                if vals[x].ty as i32 != vet { x = lsb_bit_or_pointer_cast(x, vet); }
                vec = lsb_insert_elt(vec, x, idx);
            }
        }
        if has_extra {
            let mask = lsv_mask_for_extra(cs, cn, nelem, ebits);
            let pty = vals[ptr].ty as i32;
            vi = lsb_masked(IID_masked_store, [vty, pty], [vec, ptr, mask], 1, al);
        } else {
            vi = lsb_store(vec, ptr, al);
        }
    }
    var vl: i32[>..<] = [];
    for k in cn { vl.push(lsv_ci[cs + k]); }
    vig_propagate_metadata(vi, vl);
    for k in cn { lsv_to_erase.push(lsv_ci[cs + k]); }
    return true;
}

// deleteExtraElements
fn lsv_delete_extra_elements() {
    for e in lsv_extra_order {
        if is_dead(e) { continue; }
        if iop(e) == OP_LOAD {
            var d: i32[>..<] = [e];
            recursively_delete_trivially_dead(d);
        } else {
            let p = op(e, 1);
            inst_erase_from_parent(e);
            var d: i32[>..<] = [p];
            if is_inst(p) { recursively_delete_trivially_dead(d); }
        }
    }
    hm_clear(lsv_extra);
    lsv_extra_order.clear();
    lsv_touch();
}

// runOnChain: split by may-alias instructions, then contiguity, then alignment
fn lsv_run_on_chain(cs: i64, cn: i64) -> bool {
    var changed = false;
    var a_s: i64[>..<] = [];
    var a_n: i64[>..<] = [];
    lsv_split_by_may_alias(cs, cn, a_s, a_n);
    for x in a_s.len {
        var b_s: i64[>..<] = [];
        var b_n: i64[>..<] = [];
        lsv_split_by_contiguity(a_s[x], a_n[x], b_s, b_n);
        for y in b_s.len {
            var c_s: i64[>..<] = [];
            var c_n: i64[>..<] = [];
            lsv_split_by_alignment(b_s[y], b_n[y], c_s, c_n);
            for z in c_s.len { if lsv_vectorize_chain(c_s[z], c_n[z]) { changed = true; } }
        }
    }
    return changed;
}

// runOnPseudoBB(Begin, End)
fn lsv_run_on_pseudo_bb(b: i32, e: i32) -> bool {
    lsv_ci.clear(); lsv_co.clear();
    lsv_collect_equivalence_classes(b, e);
    var changed = false;
    // the class lists are fixed for the pseudo-BB (MapVector order)
    let nk = lsv_k_uo.len;
    for k in nk {
        if lsv_k_dead[k] { continue; }
        var gs: i64[>..<] = [];
        var gn: i64[>..<] = [];
        lsv_gather_chains(lsv_l_head[k], lsv_l_len[k], gs, gn);
        for c in gs.len { if lsv_run_on_chain(gs[c], gn[c]) { changed = true; } }
    }
    return changed;
}

// LoadStoreVectorizerPass::run / Vectorizer::run
fn lsv_run(fv: i32) -> bool {
    if func_has_fn_attr(fv, AK_NoImplicitFloat) { return false; }
    lsv_fv = fv;
    // AAManager, DominatorTree, ScalarEvolution, TargetIRAnalysis, AssumptionAnalysis
    tli_cur_fn = fv;
    aa_begin(fv);
    dt_get(fv, DT_DOM);
    dt_update_dfs_numbers(fv, DT_DOM);
    scev_get(fv);
    tti_init_function(fv, globs[glob_of(fv)].module);
    lsv_touch();
    var changed = false;
    var po: i32[>..<] = [];
    bpi_post_order(fv, po);
    for bb in po {
        var bars: i32[>..<] = [block_first(bb)];
        var x = block_first(bb);
        while x >= 0 { if !guaranteed_to_transfer(x) { bars.push(x); } x = inst_next(x); }
        bars.push(-1);
        for k in (bars.len - 1) {
            if bars[k] == bars[k + 1] { continue; }
            lsv_touch();
            if lsv_run_on_pseudo_bb(bars[k], bars[k + 1]) { changed = true; }
        }
        for i in lsv_to_erase {
            if lsv_is_extra(i) || is_dead(i) { continue; }
            let p = lsv_ptr(i);
            if vals[i].first_use < 0 { inst_erase_from_parent(i); }
            if is_inst(p) && !is_dead(p) { var d: i32[>..<] = [p]; recursively_delete_trivially_dead(d); }
        }
        lsv_to_erase.clear();
        lsv_delete_extra_elements();
    }
    return changed;
}
