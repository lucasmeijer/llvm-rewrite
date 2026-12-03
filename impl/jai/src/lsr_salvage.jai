// LoopStrengthReduce, part 6: debug-value salvaging with SCEV. Port of llvm/lib/Transforms/Scalar/
// LoopStrengthReduce.cpp lines 6520-7185: SCEVDbgValueBuilder, DVIRecoveryRec, numLLVMArgOps,
// updateDVIWithLocation(s), UpdateDbgValue, getValueOrPoison, restorePreTransformState, SalvageDVI,
// DbgRewriteSalvageableDVIs, DbgGatherSalvagableDVI and GetInductionVariable.
//
// Before LSR runs, every #dbg_value / #dbg_assign in the loop whose location operands all have SCEVs without undef
// is remembered (its expression, whether it had a DIArgList, WeakVHs of the operands, their SCEVs). After LSR, each
// remembered record that became a kill location is rewritten in terms of an induction variable: an operand that
// survived stays, one that was erased (or became undef) is recovered from its SCEV, either as a constant offset
// from the IV or as start + stride * (IV - IVStart) / IVStride.

LSR_MAX_SCEV_SALVAGE_EXPRESSION_SIZE :: 64;   // MaxSCEVSalvageExpressionSize

// SCEVDbgValueBuilder
Lsr_Dbg_Builder :: struct {
    expr: [..] u64;
    locs: [..] Value_Id;
}
ldb_init :: (b: *Lsr_Dbg_Builder) { b.expr.allocator = temp; b.locs.allocator = temp; }
ldb_clone :: (b: *Lsr_Dbg_Builder, base: *Lsr_Dbg_Builder) {
    b.expr.count = 0; b.locs.count = 0;
    for base.expr array_add(*b.expr, it);
    for base.locs array_add(*b.locs, it);
}
// pushLocation: DW_OP_LLVM_arg with the value's index among the location ops (added when new)
ldb_push_location :: (b: *Lsr_Dbg_Builder, v: Value_Id) {
    array_add(*b.expr, DW_OP_LLVM_ARG);
    idx := -1;
    for b.locs if it == v { idx = it_index; break; }
    if idx < 0 { idx = b.locs.count; array_add(*b.locs, v); }
    array_add(*b.expr, cast(u64) idx);
}
// pushConst
ldb_push_const :: (b: *Lsr_Dbg_Builder, s: Scev_Id) -> bool {
    a := const_ap(sc_value(s));
    if ap_significant_bits(a) > 64 return false;
    array_add(*b.expr, DW_OP_CONSTS);
    array_add(*b.expr, cast,no_check(u64) ap_sext_value(a));
    return true;
}
// pushArithmeticExpr: the operands, the operator after each one but the first (failures don't stop the walk)
ldb_push_arithmetic :: (b: *Lsr_Dbg_Builder, s: Scev_Id, dwarf_op: u64) -> bool {
    ok := true;
    n := sc_nops(s);
    for k: 0..cast(s64) n - 1 {
        ok &= ldb_push_scev(b, sc_op(s, cast(u32) k));
        if k >= 1 array_add(*b.expr, dwarf_op);
    }
    return ok;
}
// pushCast
ldb_push_cast :: (b: *Lsr_Dbg_Builder, s: Scev_Id, is_signed: bool) -> bool {
    ok := ldb_push_scev(b, sc_op(s, 0));
    array_add(*b.expr, DW_OP_LLVM_CONVERT);
    array_add(*b.expr, cast(u64) type_int_width(sc_type(s)));
    array_add(*b.expr, cast(u64) ifx is_signed then DW_ATE_SIGNED_ else DW_ATE_UNSIGNED_);
    return ok;
}
// pushSCEV
ldb_push_scev :: (b: *Lsr_Dbg_Builder, s: Scev_Id) -> bool {
    k := sc_kind(s);
    if k == {
        case .CONSTANT; return ldb_push_const(b, s);
        case .UNKNOWN;
            v := sc_value(s);
            if v == NONE return false;
            ldb_push_location(b, v);
            return true;
        case .MUL; return ldb_push_arithmetic(b, s, DW_OP_MUL);
        case .UDIV;
            ok := ldb_push_scev(b, sc_op(s, 0));
            ok &= ldb_push_scev(b, sc_op(s, 1));
            array_add(*b.expr, DW_OP_DIV);
            return ok;
        case .TRUNC; #through;
        case .ZEXT; #through;
        case .PTRTOINT; #through;
        case .PTRTOADDR; return ldb_push_cast(b, s, false);
        case .SEXT; return ldb_push_cast(b, s, true);
        case .ADD; return ldb_push_arithmetic(b, s, DW_OP_PLUS);
    }
    return false;   // add recurrences (nested loops), min/max, vscale
}
// isIdentityFunction
ldb_is_identity :: (op: u64, s: Scev_Id) -> bool {
    if sc_kind(s) != .CONSTANT return false;
    a := const_ap(sc_value(s));
    if ap_significant_bits(a) > 64 return false;
    i := ap_sext_value(a);
    if op == DW_OP_PLUS || op == DW_OP_MINUS return i == 0;
    if op == DW_OP_MUL || op == DW_OP_DIV return i == 1;
    return false;
}
// SCEVToValueExpr: (stack: iteration count) * stride + start
ldb_scev_to_value_expr :: (b: *Lsr_Dbg_Builder, ar: Scev_Id) -> bool {
    start := sc_start(ar);
    stride := sc_step_recurrence(ar);
    if !ldb_is_identity(DW_OP_MUL, stride) {
        if !ldb_push_scev(b, stride) return false;
        array_add(*b.expr, DW_OP_MUL);
    }
    if !ldb_is_identity(DW_OP_PLUS, start) {
        if !ldb_push_scev(b, start) return false;
        array_add(*b.expr, DW_OP_PLUS);
    }
    return true;
}
// createOffsetExpr
ldb_create_offset_expr :: (b: *Lsr_Dbg_Builder, offset: s64, v: Value_Id) {
    ldb_push_location(b, v);
    diexpr_append_offset(*b.expr, offset);
}
// createIterCountExpr
ldb_create_iter_count_expr :: (b: *Lsr_Dbg_Builder, s: Scev_Id, iter: *Lsr_Dbg_Builder) -> bool {
    if sc_kind(s) != .ADDREC return false;
    if !sc_is_affine(s) return false;
    if sc_size(s) > LSR_MAX_SCEV_SALVAGE_EXPRESSION_SIZE return false;
    ldb_clone(b, iter);
    return ldb_scev_to_value_expr(b, s);
}
// SCEVToIterCountExpr: (IV - start) / stride
ldb_scev_to_iter_count_expr :: (b: *Lsr_Dbg_Builder, ar: Scev_Id) -> bool {
    start := sc_start(ar);
    stride := sc_step_recurrence(ar);
    if !ldb_is_identity(DW_OP_MINUS, start) {
        if !ldb_push_scev(b, start) return false;
        array_add(*b.expr, DW_OP_MINUS);
    }
    if !ldb_is_identity(DW_OP_DIV, stride) {
        if !ldb_push_scev(b, stride) return false;
        array_add(*b.expr, DW_OP_DIV);
    }
    return true;
}
// appendToVectors: this builder's expression with its DW_OP_LLVM_arg indices renumbered into dest_locs
ldb_append_to_vectors :: (b: *Lsr_Dbg_Builder, dest_expr: *[..] u64, dest_locs: *[..] Value_Id) {
    map: [..] u64; map.allocator = temp;
    for op: b.locs {
        idx := -1;
        for dest_locs.* if it == op { idx = it_index; break; }
        if idx < 0 { idx = dest_locs.count; array_add(dest_locs, op); }
        array_add(*map, cast(u64) idx);
    }
    i := 0;
    while i < b.expr.count {
        o := b.expr[i];
        sz := expr_op_size(o);
        if o != DW_OP_LLVM_ARG {
            for k: 0..sz - 1 array_add(dest_expr, b.expr[i + k]);
        } else {
            array_add(dest_expr, DW_OP_LLVM_ARG);
            array_add(dest_expr, map[b.expr[i + 1]]);
        }
        i += sz;
    }
}

// DVIRecoveryRec
Lsr_Dvi_Rec :: struct {
    r: u32;
    expr: Md_Id;
    had_arg_list: bool;
    loc_ops: [..] Value_Id;   // WeakVH: does not follow RAUW, null once the value is deleted (ids are never reused)
    scevs: [..] Scev_Id;
}

// numLLVMArgOps
lsr_num_llvm_arg_ops :: (e: [] u64) -> s64 {
    n := 0;
    i := 0;
    while i < e.count { if e[i] == DW_OP_LLVM_ARG n += 1; i += expr_op_size(e[i]); }
    return n;
}
// DIExpression::isComplex (a valid expression)
lsr_diexpr_is_complex :: (m: Md_Id) -> bool {
    e := diexpr_elts(m);
    i := 0;
    while i < e.count {
        o := e[i];
        if o != DW_OP_LLVM_TAG_OFFSET_ && o != DW_OP_LLVM_FRAGMENT && o != DW_OP_LLVM_ARG return true;
        i += expr_op_size(o);
    }
    return false;
}
DW_OP_LLVM_TAG_OFFSET_ :: 0x1002;

// updateDVIWithLocation: setRawLocation(ValueAsMetadata), setExpression
lsr_update_dvi_with_location :: (r: u32, loc: Value_Id, ops: [] u64) {
    dbgr_set_raw_location(r, md_value(loc));
    dbgr(r).expr = diexpr_get(ops);
}
// UpdateDbgValue
lsr_update_dbg_value :: (rec: *Lsr_Dvi_Rec, new_locs: [] Value_Id, new_expr: [] u64) {
    r := rec.r;
    n_args := lsr_num_llvm_arg_ops(new_expr);
    if n_args == 0 {
        lsr_update_dvi_with_location(r, new_locs[0], new_expr);
    } else if n_args == 1 && new_expr[0] == DW_OP_LLVM_ARG {
        assert(new_expr[1] == 0, "Lone LLVM_arg in a DIExpression should refer to location-op 0.");
        lsr_update_dvi_with_location(r, new_locs[0], array_view(new_expr, 2));
    } else {
        mds: [..] Md_Id; mds.allocator = temp;
        for new_locs array_add(*mds, md_value(it));
        dbgr_set_raw_location(r, di_arg_list_get(mds));
        dbgr(r).expr = diexpr_get(new_expr);
    }
    // an empty expression that became complex gets the stack terminator
    if !lsr_diexpr_is_complex(rec.expr) && lsr_diexpr_is_complex(dbgr(r).expr)
        dbgr(r).expr = diexpr_append(dbgr(r).expr, .[DW_OP_STACK_VALUE]);
}
// getValueOrPoison: an erased operand comes back as `i8 poison`
lsr_value_or_poison :: (v: Value_Id) -> Value_Id {
    if v != NONE && vkind(v) != .DEAD return v;
    return const_poison(type_int(8));
}
// restorePreTransformState
lsr_restore_pre_transform_state :: (rec: *Lsr_Dvi_Rec) {
    r := rec.r;
    dbgr(r).expr = rec.expr;
    if !rec.had_arg_list {
        assert(rec.loc_ops.count == 1, "Unexpected number of location ops.");
        dbgr_set_raw_location(r, md_value(lsr_value_or_poison(rec.loc_ops[0])));
    } else {
        mds: [..] Md_Id; mds.allocator = temp;
        for rec.loc_ops array_add(*mds, md_value(lsr_value_or_poison(it)));
        dbgr_set_raw_location(r, di_arg_list_get(mds));
    }
}
// ScalarEvolution::containsErasedValue: a SCEVUnknown whose value was deleted
sc_contains_erased_value :: (s: Scev_Id) -> bool {
    visited: Table(Scev_Id, bool); visited.allocator = temp;
    work: [..] Scev_Id; work.allocator = temp;
    array_add(*work, s);
    while work.count {
        x := pop(*work);
        if table_contains(*visited, x) continue;
        table_set(*visited, x, true);
        k := sc_kind(x);
        if k == .UNKNOWN { if sc_value(x) == NONE return true; continue; }
        if k == .CONSTANT || k == .VSCALE || k == .CNC continue;
        for i: 0..cast(s64) sc_nops(x) - 1 array_add(*work, sc_op(x, cast(u32) i));
    }
    return false;
}
// SalvageDVI
lsr_salvage_dvi :: (rec: *Lsr_Dvi_Rec, iv: Value_Id, scev_iv: Scev_Id, iter: *Lsr_Dbg_Builder) -> bool {
    r := rec.r;
    if dbgr(r).owner == NONE return false;   // the record died with its block
    if !dbgr_is_kill_location(r) return false;
    lsr_restore_pre_transform_state(rec);
    n := rec.loc_ops.count;
    index_map := NewArray(n, s64,, temp);
    for * index_map it.* = -1;
    recovery := NewArray(n, *Lsr_Dbg_Builder,, temp);
    new_locs: [..] Value_Id; new_locs.allocator = temp;
    array_add(*new_locs, iv);
    for i: 0..n - 1 {
        v := rec.loc_ops[i];
        if v != NONE && vkind(v) != .DEAD && vkind(v) != .C_UNDEF && vkind(v) != .C_POISON {
            array_add(*new_locs, v);
            index_map[i] = new_locs.count - 1;
            continue;
        }
        if sc_contains_erased_value(rec.scevs[i]) || sc_contains_undefs(rec.scevs[i]) return false;
        b := New(Lsr_Dbg_Builder,, temp);
        ldb_init(b);
        recovery[i] = b;
        ok, off := sc_compute_constant_difference(rec.scevs[i], scev_iv);
        if ok {
            if ap_significant_bits(off) <= 64 ldb_create_offset_expr(b, ap_sext_value(off), iv);
            else return false;
        } else if !ldb_create_iter_count_expr(b, rec.scevs[i], iter) return false;
    }
    new_expr: [..] u64; new_expr.allocator = temp;
    e := diexpr_elts(rec.expr);
    if e.count == 0 {
        assert(recovery.count == 1 && recovery[0] != null, "Expected only a single recovery expression for an empty DIExpression.");
        ldb_append_to_vectors(recovery[0], *new_expr, *new_locs);
    }
    i := 0;
    while i < e.count {
        o := e[i];
        sz := expr_op_size(o);
        if o != DW_OP_LLVM_ARG {
            for k: 0..sz - 1 array_add(*new_expr, e[i + k]);
        } else {
            idx := e[i + 1];
            b := recovery[idx];
            if !b {
                assert(index_map[idx] != -1, "Expected a positive index for the location-op position.");
                array_add(*new_expr, DW_OP_LLVM_ARG);
                array_add(*new_expr, cast(u64) index_map[idx]);
            } else ldb_append_to_vectors(b, *new_expr, *new_locs);
        }
        i += sz;
    }
    lsr_update_dbg_value(rec, new_locs, new_expr);
    return true;
}
// DbgRewriteSalvageableDVIs
lsr_dbg_rewrite_salvageable_dvis :: (iv: Value_Id, recs: [] Lsr_Dvi_Rec) {
    if recs.count == 0 return;
    scev_iv := sc_get_scev(iv);
    if sc_kind(scev_iv) != .ADDREC return;
    if !sc_is_affine(scev_iv) return;
    if sc_size(scev_iv) > LSR_MAX_SCEV_SALVAGE_EXPRESSION_SIZE return;
    iter: Lsr_Dbg_Builder; ldb_init(*iter);
    ldb_push_location(*iter, iv);
    if !ldb_scev_to_iter_count_expr(*iter, scev_iv) return;
    for * recs lsr_salvage_dvi(it, iv, scev_iv, *iter);
}
// DbgGatherSalvagableDVI
lsr_gather_salvageable_dvi :: (l: Loop_Id, li: *Loop_Info, out: *[..] Lsr_Dvi_Rec) {
    for bb: li.loops[l].blocks for i: block_insts(bb) {
        r := inst(i).records;
        while r != 0 {
            rec := ir.dbg_records[r - 1];
            if (rec.kind == .VALUE || rec.kind == .ASSIGN) && !dbgr_is_kill_location(r) {
                vals: [..] Value_Id; vals.allocator = temp;
                dbgr_values_of_loc(rec.loc, *vals);
                ok := true;
                for vals {
                    if it == NONE || !sc_is_scevable(vtype(it)) { ok = false; break; }
                    if sc_contains_undefs(sc_get_scev(it)) { ok = false; break; }
                }
                if ok {
                    d: Lsr_Dvi_Rec;
                    d.r = r;
                    d.expr = rec.expr;
                    d.had_arg_list = rec.loc != NONE && is_di(rec.loc, .ARG_LIST);
                    d.loc_ops.allocator = temp; d.scevs.allocator = temp;
                    for vals { array_add(*d.scevs, sc_get_scev(it)); array_add(*d.loc_ops, it); }
                    array_add(out, d);
                }
            }
            r = rec.next;
        }
    }
}
// GetInductionVariable: the first IV the expander inserted, else the first suitable header phi
lsr_get_induction_variable :: (li: *Loop_Info, l: Loop_Id) -> Value_Id {
    is_suitable :: (p: Value_Id) -> bool {
        if !sc_is_scevable(vtype(p)) return false;
        s := sc_get_scev(p);
        if sc_kind(s) == .ADDREC return sc_is_affine(s) && !sc_contains_undefs(s);
        return false;
    }
    for iv: lsr.scalar_evolution_ivs {
        if iv == NONE || vkind(iv) == .DEAD continue;
        assert(is_phi(iv), "LSR: an inserted IV that is not a phi");
        if is_suitable(iv) return iv;
    }
    for p: block_insts(li_header(li, l)) {
        if !is_phi(p) break;
        if is_suitable(p) return p;
    }
    return NONE;
}
