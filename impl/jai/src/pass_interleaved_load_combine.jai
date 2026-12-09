// interleaved-load-combine: a port of llvm/lib/CodeGen/InterleavedLoadCombinePass.cpp (InterleavedLoadCombinePass::run,
// InterleavedLoadCombineImpl::run / findPattern / findFirstLoad / combine, Polynomial, VectorInfo). opt only: no
// x86 llc pipeline adds it. X86TargetLowering::getMaxSupportedInterleaveFactor is 4.
//
// The std::set<LoadInst *> / std::set<Instruction *> of VectorInfo are only asked for membership, size and for
// order-independent checks (all loads pass the MemorySSA test, the cost sum), so they are arrays without
// duplicates here. Remarks are not emitted.

ilc_cl: struct {
    disable := false;   // -disable-interleaved-load-combine
};
ilc_parse_cl_opt :: (name: string, value: string, has_value: bool) -> bool {
    if name != "disable-interleaved-load-combine" return false;
    if !has_value || value == "true" || value == "1" || value == "TRUE" || value == "True" ilc_cl.disable = true;
    else if value == "false" || value == "0" || value == "FALSE" || value == "False" ilc_cl.disable = false;
    else fatal("invalid boolean value '%' for option -%", value, name);
    return true;
}

// ---------------------------------------------------------------- Polynomial

ILC_LSHR :: 0; ILC_MUL :: 1; ILC_SEXT :: 2; ILC_TRUNC :: 3;
Ilc_B_Op :: struct { op: u8; c: APInt; }
Ilc_Poly :: struct {
    err: u32 = 0xFFFF_FFFF;   // ErrorMSBs ((unsigned)-1: undefined)
    v: Value_Id = NONE;
    b: [] Ilc_B_Op;           // copied on change (value semantics)
    a: APInt = .{bits = 1};   // APInt() is a 1-bit zero
}
ilc_poly_value :: (v: Value_Id) -> Ilc_Poly {
    p: Ilc_Poly;
    p.v = v;
    t := vtype(v);
    if type_kind(t) == .INT { p.err = 0; p.a = ap_from_u64(type_int_width(t), 0); }
    return p;
}
ilc_poly_const :: (a: APInt, err: u32 = 0) -> Ilc_Poly { p: Ilc_Poly; p.err = err; p.a = a; return p; }
ilc_inc_err :: (p: *Ilc_Poly, amt: u32) {
    if p.err == 0xFFFF_FFFF return;
    p.err += amt;
    if p.err > p.a.bits p.err = p.a.bits;
}
ilc_dec_err :: (p: *Ilc_Poly, amt: u32) {
    if p.err == 0xFFFF_FFFF return;
    if p.err > amt p.err -= amt; else p.err = 0;
}
ilc_is_first_order :: (p: *Ilc_Poly) -> bool { return p.v != NONE; }
ilc_push_b :: (p: *Ilc_Poly, op: u8, c: APInt) {
    if !ilc_is_first_order(p) return;
    nb := NewArray(p.b.count + 1, Ilc_B_Op,, allocator = temp);
    for p.b nb[it_index] = it;
    nb[p.b.count] = .{op, c};
    p.b = nb;
}
ilc_delete_b :: (p: *Ilc_Poly) { p.v = NONE; p.b = .[]; }
ilc_add :: (p: *Ilc_Poly, c: APInt) {
    if c.bits != p.a.bits { p.err = 0xFFFF_FFFF; return; }
    p.a = ap_add(p.a, c);
}
ilc_mul :: (p: *Ilc_Poly, c: APInt) {
    if c.bits != p.a.bits { p.err = 0xFFFF_FFFF; return; }
    if ap_is_one(c) return;
    if ap_is_zero(c) { p.err = 0; ilc_delete_b(p); }
    ilc_dec_err(p, ap_ctz(c));
    p.a = ap_mul(p.a, c);
    ilc_push_b(p, ILC_MUL, c);
}
ilc_lshr :: (p: *Ilc_Poly, c: APInt) {
    if c.bits != p.a.bits { p.err = 0xFFFF_FFFF; return; }
    if ap_is_zero(c) return;
    if c.bits > 64 && ap_active_bits(c) > 64 fatal("interleaved-load-combine: a shift amount wider than 64 bits");
    amt := ap_zext_value(c);
    if amt >= cast(u64) c.bits { ilc_mul(p, ap_from_u64(c.bits, 0)); return; }
    if cast(u64) ap_ctz(p.a) < amt p.err = p.a.bits;
    else ilc_inc_err(p, cast(u32) amt);
    ilc_push_b(p, ILC_LSHR, c);
    p.a = ap_lshr(p.a, cast(u32) amt);
}
ilc_sext_or_trunc :: (p: *Ilc_Poly, n: u32) {
    if n < p.a.bits {
        ilc_dec_err(p, p.a.bits - n);
        p.a = ap_trunc(p.a, n);
        ilc_push_b(p, ILC_TRUNC, ap_from_u64(32, n));
    }
    if n > p.a.bits {
        ilc_inc_err(p, n - p.a.bits);
        p.a = ap_sext(p.a, n);
        ilc_push_b(p, ILC_SEXT, ap_from_u64(32, n));
    }
}
ilc_is_compatible :: (p: *Ilc_Poly, o: *Ilc_Poly) -> bool {
    if p.a.bits != o.a.bits return false;
    if !ilc_is_first_order(p) && !ilc_is_first_order(o) return true;
    if p.v != o.v return false;
    if p.b.count != o.b.count return false;
    for p.b {
        x := o.b[it_index];
        if it.op != x.op || it.c.bits != x.c.bits || !ap_eq(it.c, x.c) return false;
    }
    return true;
}
// operator-(Polynomial)
ilc_sub :: (p: *Ilc_Poly, o: *Ilc_Poly) -> Ilc_Poly {
    if !ilc_is_compatible(p, o) { r: Ilc_Poly; return r; }
    return ilc_poly_const(ap_sub(p.a, o.a), max(p.err, o.err));
}
// operator+(uint64_t)
ilc_plus :: (p: Ilc_Poly, c: u64) -> Ilc_Poly { r := p; r.a = ap_add_u64(r.a, c); return r; }
// isProvenEqualTo
ilc_is_proven_equal :: (p: *Ilc_Poly, o: *Ilc_Poly) -> bool {
    r := ilc_sub(p, o);
    return r.err == 0 && !ilc_is_first_order(*r) && ap_is_zero(r.a);
}

// ---------------------------------------------------------------- VectorInfo

Ilc_Elem :: struct { ofs: Ilc_Poly; li: Value_Id = NONE; }
Ilc_Vi :: struct {
    bb: Value_Id = NONE;
    pv: Value_Id = NONE;
    lis: [..] Value_Id;
    is: [..] Value_Id;
    svi: Value_Id = NONE;
    ei: [] Ilc_Elem;
    vty: Type_Id;
}
ilc_vi_new :: (vty: Type_Id) -> Ilc_Vi {
    v: Ilc_Vi;
    v.vty = vty;
    v.lis.allocator = temp; v.is.allocator = temp;
    v.ei = NewArray(cast(s64) type_count(vty), Ilc_Elem,, allocator = temp);
    return v;
}
ilc_set_add :: (s: *[..] Value_Id, v: Value_Id) { for s.* if it == v return; array_add(s, v); }
ilc_set_has :: (s: [] Value_Id, v: Value_Id) -> bool { for s if it == v return true; return false; }

// isInterleaved
ilc_is_interleaved :: (vi: *Ilc_Vi, factor: u32) -> bool {
    size := dl_type_alloc_size(type_elem(vi.vty));
    for i: 1..vi.ei.count - 1 {
        rhs := ilc_plus(vi.ei[0].ofs, cast(u64) i * factor * size);
        if !ilc_is_proven_equal(*vi.ei[i].ofs, *rhs) return false;
    }
    return true;
}

ilc_compute :: (v: Value_Id, r: *Ilc_Vi) -> bool {
    if !is_inst(v) return false;
    o := inst_op(v);
    if o == .SHUFFLEVECTOR return ilc_compute_from_svi(v, r);
    if o == .LOAD return ilc_compute_from_li(v, r);
    if o == .BITCAST return ilc_compute_from_bci(v, r);
    return false;
}

// computeFromBCI
ilc_compute_from_bci :: (bci: Value_Id, r: *Ilc_Vi) -> bool {
    o := op(bci, 0);
    if !is_inst(o) return false;
    vty := vtype(o);
    if type_kind(vty) != .VECTOR return false;
    n := type_count(r.vty); on := type_count(vty);
    if n % on != 0 return false;
    factor := n / on;
    new_size := dl_type_alloc_size(type_elem(r.vty));
    old_size := dl_type_alloc_size(type_elem(vty));
    if new_size * factor != old_size return false;
    old := ilc_vi_new(vty);
    if !ilc_compute(o, *old) return false;
    i: u64 = 0;
    while i < n {
        for j: 0..factor - 1 {
            src := old.ei[i / factor];
            r.ei[i + j] = .{ilc_plus(src.ofs, j * new_size), ifx j == 0 then src.li else NONE};
        }
        i += factor;
    }
    r.bb = old.bb; r.pv = old.pv;
    for old.lis ilc_set_add(*r.lis, it);
    for old.is ilc_set_add(*r.is, it);
    ilc_set_add(*r.is, bci);
    r.svi = NONE;
    return true;
}

// computeFromSVI
ilc_compute_from_svi :: (svi: Value_Id, r: *Ilc_Vi) -> bool {
    arg_ty := vtype(op(svi, 0));
    lhs := ilc_vi_new(arg_ty);
    if !ilc_compute(op(svi, 0), *lhs) lhs.bb = NONE;
    rhs := ilc_vi_new(arg_ty);
    if !ilc_compute(op(svi, 1), *rhs) rhs.bb = NONE;
    if lhs.bb == NONE && rhs.bb == NONE return false;
    else if lhs.bb == NONE { r.bb = rhs.bb; r.pv = rhs.pv; }
    else if rhs.bb == NONE { r.bb = lhs.bb; r.pv = lhs.pv; }
    else if lhs.bb == rhs.bb && lhs.pv == rhs.pv { r.bb = lhs.bb; r.pv = lhs.pv; }
    else return false;
    if lhs.bb != NONE { for lhs.lis ilc_set_add(*r.lis, it); for lhs.is ilc_set_add(*r.is, it); }
    if rhs.bb != NONE { for rhs.lis ilc_set_add(*r.lis, it); for rhs.is ilc_set_add(*r.is, it); }
    ilc_set_add(*r.is, svi);
    r.svi = svi;
    n := cast(u32) type_count(arg_ty);
    for m, j: shuffle_mask(svi) {
        if m == 0xFFFF_FFFF r.ei[j] = .{};
        else if m < n { if lhs.bb != NONE r.ei[j] = lhs.ei[m]; else r.ei[j] = .{}; }
        else { if rhs.bb != NONE r.ei[j] = rhs.ei[m - n]; else r.ei[j] = .{}; }
    }
    return true;
}

// computeFromLI
ilc_compute_from_li :: (li: Value_Id, r: *Ilc_Vi) -> bool {
    if (inst(li).flags & F_VOLATILE) != 0 return false;
    if inst_is_atomic(li) return false;
    if !dl_type_size_equals_store_size(type_elem(r.vty)) return false;
    offset: Ilc_Poly;
    base := ilc_poly_from_pointer(op(li, 0), *offset);
    r.bb = inst_block(li);
    r.pv = base;
    ilc_set_add(*r.lis, li);
    ilc_set_add(*r.is, li);
    esize := dl_type_alloc_size(type_elem(r.vty));
    for i: 0..r.ei.count - 1 {
        // DL.getIndexedOffsetInType(VTy, {0, i}): i elements of the vector
        ofs := cast(s64) (cast(u64) i * esize);
        r.ei[i] = .{ilc_plus(offset, cast,no_check(u64) ofs), ifx i == 0 then li else NONE};
    }
    return true;
}

// computePolynomialBinOp / computePolynomial
ilc_poly_of :: (v: Value_Id) -> Ilc_Poly {
    if !(is_inst(v) && is_binary_op(inst_op(v))) return ilc_poly_value(v);
    lhs := op(v, 0); rhs := op(v, 1);
    c := rhs;
    if vkind(c) != .C_INT {
        c = NONE;
        if is_commutative_op(inst_op(v)) && vkind(lhs) == .C_INT { c = lhs; lhs = rhs; }
    }
    o := inst_op(v);
    if o == .ADD && c != NONE {
        r := ilc_poly_of(lhs);
        ilc_add(*r, const_ap(c));
        return r;
    }
    if o == .LSHR && c != NONE {
        r := ilc_poly_of(lhs);
        ilc_lshr(*r, const_ap(c));
        return r;
    }
    return ilc_poly_value(v);
}

// computePolynomialFromPointer: the base pointer; `result` is changed only where LLVM assigns it
ilc_poly_from_pointer :: (ptr: Value_Id, result: *Ilc_Poly) -> Value_Id {
    pt := vtype(ptr);
    if type_kind(pt) != .PTR { result.* = .{}; return NONE; }
    pbits := dl_index_size_bits(ptr_addrspace(pt));
    if is_inst(ptr) && is_cast_op(inst_op(ptr)) {
        if inst_op(ptr) == .BITCAST return ilc_poly_from_pointer(op(ptr, 0), result);
        return ptr;   // Polynomial(PointerBits, 0) is a discarded temporary
    }
    if is_inst(ptr) && inst_op(ptr) == .GEP {
        ok, off := gep_accumulate_constant_offset(ptr, ap_from_u64(pbits, 0));
        if ok {
            result.* = ilc_poly_const(off);
            return op(ptr, 0);
        }
        e := nops(ptr);
        idx: u32 = 1;
        indices: [..] Value_Id; indices.allocator = temp;
        while idx < e {
            x := op(ptr, idx);
            if vkind(x) != .C_INT break;
            array_add(*indices, x);
            idx += 1;
        }
        if idx + 1 != e { result.* = .{}; return NONE; }
        result.* = ilc_poly_of(op(ptr, idx));
        base_off := dl_indexed_offset_in_type(inst(ptr).ty2, indices);
        result_size := dl_type_alloc_size(gep_result_element_type(ptr));
        ilc_sext_or_trunc(result, pbits);
        ilc_mul(result, ap_from_u64(pbits, result_size));
        ilc_add(result, ap_from_u64(pbits, cast,no_check(u64) base_off));
        return op(ptr, 0);
    }
    return ptr;   // all other values: the base pointer, the polynomial is left as it was
}

// ---------------------------------------------------------------- the pass

Ilc_State :: struct {
    f: Value_Id;
    dt: *Dom_Tree;
    mssa: *Memory_SSA;
    t: *Tti;
}
ilc: Ilc_State;

// findPattern: indices of the factor candidates (C0 first), or an empty array
ilc_find_pattern :: (cands: *[..] Ilc_Vi, factor: u32) -> [..] s64 {
    out: [..] s64; out.allocator = temp;
    for c0, c0i: cands.* {
        size := dl_type_alloc_size(type_elem(c0.vty));
        res := NewArray(factor, s64,, allocator = temp);
        for * res it.* = -1;
        for c, ci: cands.* {
            if c.vty != c0.vty || c.bb != c0.bb || c.pv != c0.pv continue;
            for i: 1..factor - 1 {
                rhs := ilc_plus(c0.ei[0].ofs, cast(u64) i * size);
                if ilc_is_proven_equal(*c.ei[0].ofs, *rhs) res[i] = ci;
            }
            all := true;
            for i: 1..factor - 1 if res[i] < 0 { all = false; break; }
            if all { res[0] = c0i; break; }
        }
        if res[0] >= 0 {
            for res array_add(*out, it);
            return out;
        }
    }
    return out;
}

// combine
ilc_combine :: (il: [] Ilc_Vi) -> bool {
    insertion_point := il[0].ei[0].li;
    if insertion_point == NONE return false;
    lis: [..] Value_Id; lis.allocator = temp;
    is: [..] Value_Id; is.allocator = temp;
    svis: [..] Value_Id; svis.allocator = temp;
    factor := cast(u32) il.count;
    for * vi: il {
        for vi.lis ilc_set_add(*lis, it);
        for vi.is ilc_set_add(*is, it);
        ilc_set_add(*svis, vi.svi);
    }
    if lis.count < 2 return false;
    cost: Cost = COST_ZERO;
    for i: is {
        cost = cost_add(cost, tti_instruction_cost(ilc.t, i, TCK_SIZE_AND_LATENCY));
        if ilc_set_has(svis, i) continue;
        u := ir.v_first_use[i];
        while u != NONE {
            user := ir.u_user[u];
            if !is_inst(user) || !ilc_set_has(is, user) return false;
            u = ir.u_next[u];
        }
    }
    if !cost_valid(cost) return false;
    // findFirstLoad
    first: Value_Id = NONE;
    for i: block_insts(inst_block(lis[0])) if ilc_set_has(lis, i) { first = i; break; }
    fma := mssa_access_of(ilc.mssa, first);
    for li: lis {
        def := ma_defining(ilc.mssa, mssa_access_of(ilc.mssa, li));
        if !mssa_dominates(ilc.mssa, def, fma) return false;
    }
    for * vi: il if !dt_dominates_inst(ilc.dt, insertion_point, vi.svi) return false;

    ety := type_elem(vtype(il[0].svi));
    eps := cast(u32) type_count(vtype(il[0].svi));
    ilty := type_vector(cast(u64) (factor * eps), ety, false);
    indices := NewArray(factor, u32,, allocator = temp);
    for * indices it.* = cast(u32) it_index;
    icost := tti_interleaved_memory_op_cost(ilc.t, .LOAD, ilty, factor, indices, inst(insertion_point).align,
                                            ptr_addrspace(vtype(op(insertion_point, 0))), TCK_SIZE_AND_LATENCY, false, false);
    if icost >= cost return false;

    b: Irb; irb_set_before(*b, insertion_point);
    wide := irb_load(*b, ilty, op(insertion_point, 0), inst(insertion_point).align, name = "interleaved.wide.load");
    u: Mssa_Updater; u.mssa = ilc.mssa;
    mu := mssau_create_memory_access_before(*u, wide, -1, mssa_access_of(ilc.mssa, insertion_point));
    mssau_insert_use(*u, mu, true);
    for * vi, k: il {
        mask := NewArray(eps, u32,, allocator = temp);
        for j: 0..eps - 1 mask[j] = cast(u32) k + j * factor;
        irb_set_before(*b, vi.svi);
        s := irb_shuffle(*b, wide, NONE, mask, "interleaved.shuffle");
        rauw_with_metadata(vi.svi, s);
    }
    return true;
}

// InterleavedLoadCombineImpl::run (InterleavedLoadCombinePass::run)
interleaved_load_combine_run :: (f: Value_Id) -> Preserved {
    t := ir.triple;
    if opts.mtriple.count t = opts.mtriple;
    if triple_parse(t).arch == .UnknownArch fatal("pass 'interleaved-load-combine' requires TargetMachine");
    tt := tti_get(f);
    if tt.kind != .X86 fatal("interleaved-load-combine: only x86 targets are supported");
    ilc = .{};
    ilc.f = f; ilc.t = tt;
    ilc.dt = get_domtree(f);
    ilc.mssa = get_memoryssa(f);
    changed := false;
    max_factor: u32 = 4;   // X86TargetLowering::getMaxSupportedInterleaveFactor
    factor := max_factor;
    while factor >= 2 {
        defer factor -= 1;
        cands: [..] Ilc_Vi; cands.allocator = temp;
        for bb: fn_blocks(f) for i: block_insts(bb) {
            if inst_op(i) != .SHUFFLEVECTOR continue;
            if type_kind(vtype(i)) == .SVECTOR continue;
            vi := ilc_vi_new(vtype(i));
            if !ilc_compute_from_svi(i, *vi) continue;
            if !ilc_is_interleaved(*vi, factor) continue;
            array_add(*cands, vi);
        }
        while true {
            res := ilc_find_pattern(*cands, factor);
            if res.count == 0 break;
            il: [..] Ilc_Vi; il.allocator = temp;
            for res array_add(*il, cands[it]);
            // remove the found candidates from the list (in any order of their indices)
            keep: [..] Ilc_Vi; keep.allocator = temp;
            for c, ci: cands { taken := false; for res if it == ci taken = true; if !taken array_add(*keep, c); }
            if ilc_combine(il) {
                changed = true;
                cands = keep;
            } else {
                // Candidates.splice(Candidates.begin(), InterleavedLoad, next(begin), end): all but the first go back
                // to the front
                nc: [..] Ilc_Vi; nc.allocator = temp;
                for k: 1..il.count - 1 array_add(*nc, il[k]);
                for keep array_add(*nc, it);
                cands = nc;
            }
        }
    }
    if !changed return PRESERVE_ALL;
    return PRESERVE_NONE;
}
