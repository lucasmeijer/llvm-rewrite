// typepromotion: a port of llvm/lib/CodeGen/TypePromotion.cpp (TypePromotionPass::run, TypePromotionImpl::run /
// TryToPromote / isSource / isSink / isSafeWrap / shouldPromote / isSupportedType / isSupportedValue /
// isLegalToPromote, IRPromoter::Mutate / ExtendSources / PromoteTree / ConvertTruncs / TruncateSinks / Cleanup /
// ReplaceAllUsersOfWith). opt only: on x86 no llc pipeline adds it.
//
// x86 answers: the integer type actions of X86TargetLowering (x86_lowering.jai), isSExtCheaperThanZExt is the base
// `false`, isLegalAddImmediate is isInt<32>, the scalar register width is 64 (32 without 64-bit mode).
//
// The SetVectors (worklist, visited, sources, sinks) are arrays with a membership table; the SmallPtrSets are only
// asked for membership and size, except InstsToRemove, which is erased in pointer order: erasing in another order
// gives the same IR (the instructions have no uses left and their debug records move the same way).

tp_cl: struct {
    disable := false;   // -disable-type-promotion
};
tp_parse_cl_opt :: (name: string, value: string, has_value: bool) -> bool {
    if name != "disable-type-promotion" return false;
    if !has_value || value == "true" || value == "1" || value == "TRUE" || value == "True" tp_cl.disable = true;
    else if value == "false" || value == "0" || value == "FALSE" || value == "False" tp_cl.disable = false;
    else fatal("invalid boolean value '%' for option -%", value, name);
    return true;
}

// SetVector<Value *>
Tp_Set_Vector :: struct {
    items: [..] Value_Id;
    member: Table(Value_Id, bool);
}
tpsv_init :: (s: *Tp_Set_Vector) { s.items.allocator = temp; s.member.allocator = temp; }
tpsv_insert :: (s: *Tp_Set_Vector, v: Value_Id) -> bool {
    if table_contains(*s.member, v) return false;
    table_set(*s.member, v, true);
    array_add(*s.items, v);
    return true;
}
tpsv_contains :: (s: *Tp_Set_Vector, v: Value_Id) -> bool { return table_contains(*s.member, v); }
tpsv_pop_back :: (s: *Tp_Set_Vector) -> Value_Id {
    v := s.items[s.items.count - 1];
    s.items.count -= 1;
    table_remove(*s.member, v);
    return v;
}

Tp_State :: struct {
    type_size: u32;
    register_bit_width: u32;
    xl: *X86_Lowering;
    all_visited: Table(Value_Id, bool);
    safe_to_promote: Table(Value_Id, bool);
    safe_wrap: Table(Value_Id, bool);
    insts_to_remove: [..] Value_Id;   // SmallPtrSet (no duplicates)
    insts_to_remove_set: Table(Value_Id, bool);
}
tp: Tp_State;

// Type::getScalarSizeInBits (getPrimitiveSizeInBits of the element: 0 for pointers, labels and void)
tp_scalar_bits :: (v: Value_Id) -> u32 {
    st := scalar_type(vtype(v));
    k := type_kind(st);
    if k == .INT return type_int_width(st);
    if k == .PTR || st == ir.t_void || k == .LABEL return 0;
    return cast(u32) type_bits(st);
}
tp_equal_type_size :: (v: Value_Id) -> bool { return tp_scalar_bits(v) == tp.type_size; }
tp_less_or_equal_type_size :: (v: Value_Id) -> bool { return tp_scalar_bits(v) <= tp.type_size; }
tp_greater_than_type_size :: (v: Value_Id) -> bool { return tp_scalar_bits(v) > tp.type_size; }
tp_less_than_type_size :: (v: Value_Id) -> bool { return tp_scalar_bits(v) < tp.type_size; }
tp_is_int_ty :: (t: Type_Id) -> bool { return type_kind(t) == .INT; }   // isa<IntegerType>

// GenerateSignBits
tp_generate_sign_bits :: (i: Value_Id) -> bool {
    o := inst_op(i);
    return o == .ASHR || o == .SDIV || o == .SREM || o == .SEXT;
}

// isSource
tp_is_source :: (v: Value_Id) -> bool {
    if !tp_is_int_ty(vtype(v)) return false;
    if is_argument(v) return true;
    if !is_inst(v) return false;
    o := inst_op(v);
    if o == .LOAD return true;
    if o == .CALL return call_has_ret_attr(v, .ZExt);
    if o == .TRUNC return tp_equal_type_size(v);
    return false;
}

// isSink
tp_is_sink :: (v: Value_Id) -> bool {
    if !is_inst(v) return false;
    o := inst_op(v);
    if o == .STORE return tp_less_or_equal_type_size(op(v, 0));
    if o == .RET {
        // ReturnInst::getReturnValue: null for `ret void` (getScalarSizeInBits of nothing: LLVM would crash; a
        // `ret void` is never reached here, a void value is not explored)
        if nops(v) == 0 fatal("typepromotion: internal: `ret void` as a sink");
        return tp_less_or_equal_type_size(op(v, 0));
    }
    if o == .ZEXT return tp_greater_than_type_size(v);
    if o == .SWITCH return tp_less_than_type_size(op(v, 0));
    if o == .ICMP return icmp_is_signed(inst_pred(v)) || tp_less_than_type_size(op(v, 0));
    return o == .CALL;
}

// isSafeWrap
tp_is_safe_wrap :: (i: Value_Id) -> bool {
    o := inst_op(i);
    if o != .ADD && o != .SUB return false;
    if !has_one_use(i) return false;
    ci := ir.u_user[ir.v_first_use[i]];
    if !is_inst(ci) || inst_op(ci) != .ICMP || vkind(op(i, 1)) != .C_INT return false;
    pred := inst_pred(ci);
    if icmp_is_signed(pred) || pred == ICMP_EQ || pred == ICMP_NE return false;
    icmp_const: Value_Id = NONE;
    if vkind(op(ci, 0)) == .C_INT icmp_const = op(ci, 0);
    else if vkind(op(ci, 1)) == .C_INT icmp_const = op(ci, 1);
    else return false;
    icmp_c := const_ap(icmp_const);
    overflow := const_ap(op(i, 1));
    if o == .SUB overflow = ap_neg(overflow);
    if !ap_is_non_positive(overflow) {
        if overflow.bits >= 64 return false;
        nc := ap_neg(ap_zext(ap_neg(overflow), 64));
        v := ap_sext_value(nc);
        // X86TargetLowering::isLegalAddImmediate: isInt<32>
        if !(v >= -0x8000_0000 && v <= 0x7FFF_FFFF) return false;
    }
    table_set(*tp.safe_wrap, i, true);
    if ap_is_zero(overflow) || ap_ugt(overflow, icmp_c) return true;
    table_set(*tp.safe_wrap, ci, true);
    return true;
}

// shouldPromote
tp_should_promote :: (v: Value_Id) -> bool {
    if !tp_is_int_ty(vtype(v)) || tp_is_sink(v) return false;
    if tp_is_source(v) return true;
    if !is_inst(v) return false;
    if inst_op(v) == .ICMP return false;
    return true;
}

// isPromotedResultSafe
tp_is_promoted_result_safe :: (i: Value_Id) -> bool {
    if tp_generate_sign_bits(i) return false;
    o := inst_op(i);
    // isa<OverflowingBinaryOperator>: add, sub, mul, shl
    if o != .ADD && o != .SUB && o != .MUL && o != .SHL return true;
    return (inst(i).flags & F_NUW) != 0;
}

// isSupportedType
tp_is_supported_type :: (v: Value_Id) -> bool {
    t := vtype(v);
    if t == ir.t_void || type_kind(t) == .PTR return true;
    if !tp_is_int_ty(t) || type_int_width(t) == 1 || type_int_width(t) > tp.register_bit_width return false;
    return tp_less_or_equal_type_size(v);
}

// isSupportedValue
tp_is_supported_value :: (v: Value_Id) -> bool {
    if is_inst(v) {
        o := inst_op(v);
        if o == {
            case .GEP; #through; case .STORE; #through; case .CONDBR; #through; case .SWITCH; return true;
            case .PHI; #through; case .SELECT; #through; case .RET; #through; case .LOAD; #through; case .TRUNC;
                return tp_is_supported_type(v);
            case .BITCAST; return vtype(op(v, 0)) == vtype(v);
            case .ZEXT; return tp_is_supported_type(op(v, 0));
            case .ICMP;
                if type_kind(vtype(op(v, 0))) == .PTR return true;
                return tp_equal_type_size(op(v, 0));
            case .CALL; return tp_is_supported_type(v) && call_has_ret_attr(v, .ZExt);
        }
        return is_binary_op(o) && tp_is_supported_type(v) && !tp_generate_sign_bits(v);
    }
    k := vkind(v);
    if k == .BLOCK return true;
    if is_constant_kind(k) && k != .C_EXPR return tp_is_supported_type(v);
    if k == .ARGUMENT return tp_is_supported_type(v);
    return false;
}

// isLegalToPromote
tp_is_legal_to_promote :: (v: Value_Id) -> bool {
    if !is_inst(v) return true;
    if table_contains(*tp.safe_to_promote, v) return true;
    if tp_is_promoted_result_safe(v) || tp_is_safe_wrap(v) {
        table_set(*tp.safe_to_promote, v, true);
        return true;
    }
    return false;
}

// the operands LLVM's User::operands() visits: for a phi the incoming values (not the blocks)
tp_operands :: (i: Value_Id, out: *[..] Value_Id) {
    n := nops(i);
    for k: 0..cast(s64) n - 1 array_add(out, op(i, cast(u32) k));
}

// TryToPromote
tp_try_to_promote :: (v: Value_Id, promoted_width: u32, li: *Loop_Info) -> bool {
    tp.type_size = type_int_width(vtype(v));
    table_reset(*tp.safe_to_promote);
    table_reset(*tp.safe_wrap);
    if !tp_is_supported_value(v) || !tp_should_promote(v) || !tp_is_legal_to_promote(v) return false;

    work, sources, visited: Tp_Set_Vector;
    tpsv_init(*work); tpsv_init(*sources); tpsv_init(*visited);
    sinks: Tp_Set_Vector; tpsv_init(*sinks);
    tpsv_insert(*work, v);

    add_legal_inst :: (x: Value_Id, visited: *Tp_Set_Vector, work: *Tp_Set_Vector) -> bool {
        if tpsv_contains(visited, x) return true;
        if is_inst(x) && inst_op(x) == .GEP return false;
        if !tp_is_supported_value(x) || (tp_should_promote(x) && !tp_is_legal_to_promote(x)) return false;
        tpsv_insert(work, x);
        return true;
    }

    while work.items.count {
        x := tpsv_pop_back(*work);
        if tpsv_contains(*visited, x) continue;
        if !is_inst(x) && !tp_is_source(x) continue;
        if table_contains(*tp.all_visited, x) return false;
        table_set(*tp.all_visited, x, true);
        tpsv_insert(*visited, x);
        sink := tp_is_sink(x);
        source := tp_is_source(x);
        if sink tpsv_insert(*sinks, x);
        if source tpsv_insert(*sources, x);
        if !sink && !source && is_inst(x) {
            ops: [..] Value_Id; ops.allocator = temp;
            tp_operands(x, *ops);
            for ops if !add_legal_inst(it, *visited, *work) return false;
        }
        if source || tp_should_promote(x) {
            u := ir.v_first_use[x];
            while u != NONE {
                nx := ir.u_next[u];
                if !add_legal_inst(ir.u_user[u], *visited, *work) return false;
                u = nx;
            }
        }
    }

    to_promote := 0; non_free_args := 0; non_loop_sources := 0; loop_sinks := 0;
    blocks: Table(Value_Id, bool); blocks.allocator = temp;
    for cv: visited.items {
        if is_inst(cv) table_set(*blocks, inst_block(cv), true);
        if tpsv_contains(*sources, cv) {
            if is_argument(cv) && !arg_has_attr(cv, .ZExt) && !arg_has_attr(cv, .SExt) non_free_args += 1;
            if !is_inst(cv) || li_loop_for(li, inst_block(cv)) == NONE non_loop_sources += 1;
            continue;
        }
        if inst_op(cv) == .PHI continue;
        if li_loop_for(li, inst_block(cv)) != NONE loop_sinks += 1;
        if tpsv_contains(*sinks, cv) continue;
        to_promote += 1;
    }
    is_phi := is_inst(v) && inst_op(v) == .PHI;
    if !is_phi && !(loop_sinks != 0 && non_loop_sources != 0) &&
       (to_promote < 2 || (blocks.count == 1 && non_free_args > tp.safe_wrap.count))
        return false;

    tp_mutate(promoted_width, *visited, *sources, *sinks);
    return true;
}

// ---------------------------------------------------------------- IRPromoter

Tp_Promoter :: struct {
    width: u32;
    ext_ty: Type_Id;
    visited: *Tp_Set_Vector;
    sources: *Tp_Set_Vector;
    sinks: *Tp_Set_Vector;
    new_insts: Table(Value_Id, bool);
    promoted: Table(Value_Id, bool);
    trunc_tys: Table(Value_Id, [..] Type_Id);
}

tp_insts_to_remove_add :: (i: Value_Id) {
    if table_contains(*tp.insts_to_remove_set, i) return;
    table_set(*tp.insts_to_remove_set, i, true);
    array_add(*tp.insts_to_remove, i);
}

// ReplaceAllUsersOfWith
tp_replace_all_users_of_with :: (from: Value_Id, to: Value_Id) {
    users: [..] Value_Id; users.allocator = temp;
    inst_to := ifx is_inst(to) then to else NONE;
    replaced_all := true;
    u := ir.v_first_use[from];
    while u != NONE {
        user := ir.u_user[u];
        if inst_to != NONE && is_identical_to(user, inst_to) replaced_all = false;
        else array_add(*users, user);
        u = ir.u_next[u];
    }
    for users replace_uses_of_with(it, from, to);
    if replaced_all && is_inst(from) tp_insts_to_remove_add(from);
}

tp_trunc_tys :: (p: *Tp_Promoter, i: Value_Id) -> *[..] Type_Id {
    r := table_find_pointer(*p.trunc_tys, i);
    if r return r;
    e: [..] Type_Id; e.allocator = temp;
    table_set(*p.trunc_tys, i, e);
    return table_find_pointer(*p.trunc_tys, i);
}

// Mutate
tp_mutate :: (width: u32, visited: *Tp_Set_Vector, sources: *Tp_Set_Vector, sinks: *Tp_Set_Vector) {
    p: Tp_Promoter;
    p.width = width;
    p.ext_ty = type_int(width);
    p.visited = visited; p.sources = sources; p.sinks = sinks;
    p.new_insts.allocator = temp; p.promoted.allocator = temp; p.trunc_tys.allocator = temp;

    for i: sinks.items {
        tys := tp_trunc_tys(*p, i);
        o := inst_op(i);
        if o == .CALL {
            for k: 0..cast(s64) call_num_args(i) - 1 array_add(tys, vtype(call_arg(i, cast(u32) k)));
        } else if o == .SWITCH {
            array_add(tys, vtype(op(i, 0)));
        } else {
            for k: 0..cast(s64) nops(i) - 1 array_add(tys, vtype(op(i, cast(u32) k)));
        }
    }
    for v: visited.items {
        if !is_inst(v) || inst_op(v) != .TRUNC || tpsv_contains(sources, v) continue;
        array_add(tp_trunc_tys(*p, v), vtype(v));
    }
    tp_extend_sources(*p);
    tp_promote_tree(*p);
    tp_convert_truncs(*p);
    tp_truncate_sinks(*p);
    tp_cleanup(*p);
}

// ExtendSources
tp_extend_sources :: (p: *Tp_Promoter) {
    for v: p.sources.items {
        b: Irb;
        z := new_inst(.ZEXT, p.ext_ty, 1);
        set_op(z, 0, v);
        if is_inst(v) {
            // SetInsertPoint(I) + CreateZExt + moveAfter(I): right after I, in front of the next instruction's
            // debug records, with I's location
            insert_at_position(z, inst_block(v), inst_next(v), true);
            set_metadata(z, 0, get_metadata(v, 0));
        } else {
            // the entry block's first insertion point (head bit), with that instruction's location
            entry := fn_entry(arg_parent(v));
            pt := block_first_insertion_pt(entry);
            insert_at_position(z, entry, pt, true);
            if pt != NONE set_metadata(z, 0, get_metadata(pt, 0));
        }
        table_set(*p.new_insts, z, true);
        tp_replace_all_users_of_with(v, z);
        table_set(*p.promoted, v, true);
    }
}

// PromoteTree
tp_promote_tree :: (p: *Tp_Promoter) {
    for v: p.visited.items {
        if tpsv_contains(p.sources, v) continue;
        if tpsv_contains(p.sinks, v) continue;
        i := v;
        n := nops(i);
        for k: 0..cast(s64) n - 1 {
            o := op(i, cast(u32) k);
            if o == NONE continue;
            ot := vtype(o);
            if ot == p.ext_ty || !tp_is_int_ty(ot) continue;
            if vkind(o) == .C_INT {
                nc: APInt;
                c := const_ap(o);
                if table_contains(*tp.safe_wrap, i) {
                    if inst_op(i) == .ICMP nc = ap_neg(ap_zext(ap_neg(c), p.width));
                    else if inst_op(i) == .ADD && k == 1 nc = ap_neg(ap_zext(ap_neg(c), p.width));
                    else nc = ap_zext(c, p.width);
                } else nc = ap_zext(c, p.width);
                set_op(i, cast(u32) k, const_int_ap(type_int(nc.bits), nc));
            } else if vkind(o) == .C_UNDEF || vkind(o) == .C_POISON {
                set_op(i, cast(u32) k, const_int(p.ext_ty, 0));
            }
        }
        if inst_op(i) == .SWITCH {
            for k: 0..switch_num_cases(i) - 1 {
                c := switch_case_value_at(i, k);
                nc := ap_zext(const_ap(c), p.width);
                switch_set_case_value(i, k, const_int_ap(type_int(nc.bits), nc));
            }
        }
        if inst_op(i) != .ICMP && inst_op(i) != .SWITCH {
            ir.v_type[i] = p.ext_ty;   // mutateType
            table_set(*p.promoted, i, true);
        }
    }
}

// TruncateSinks' InsertTrunc: the trunc goes in front of `sink`
tp_insert_trunc :: (p: *Tp_Promoter, v: Value_Id, trunc_ty: Type_Id, sink: Value_Id) -> Value_Id {
    if !is_inst(v) || !tp_is_int_ty(vtype(v)) return NONE;
    if (!table_contains(*p.promoted, v) && !table_contains(*p.new_insts, v)) || tpsv_contains(p.sources, v) return NONE;
    if vtype(v) == trunc_ty {
        // CreateTrunc folds to V itself, which is then moved in front of the sink
        inst_move_before_dbg(v, sink);
        table_set(*p.new_insts, v, true);
        return v;
    }
    t := new_inst(.TRUNC, trunc_ty, 1);
    set_op(t, 0, v);
    // SetInsertPoint(V) + CreateTrunc (V's location) + moveBefore(Sink)
    insert_at_position(t, inst_block(sink), sink, false);
    set_metadata(t, 0, get_metadata(v, 0));
    table_set(*p.new_insts, t, true);
    return t;
}

tp_truncate_sinks :: (p: *Tp_Promoter) {
    for i: p.sinks.items {
        tys := tp_trunc_tys(p, i);
        o := inst_op(i);
        if o == .CALL {
            for k: 0..cast(s64) call_num_args(i) - 1 {
                a := call_arg(i, cast(u32) k);
                t := tp_insert_trunc(p, a, tys.*[k], i);
                if t != NONE set_op(i, cast(u32) k, t);
            }
            continue;
        }
        if o == .SWITCH {
            t := tp_insert_trunc(p, op(i, 0), tys.*[0], i);
            if t != NONE set_op(i, 0, t);
            continue;
        }
        if o == .ZEXT && type_scalar_size_bits(vtype(i)) >= p.width continue;
        for k: 0..cast(s64) nops(i) - 1 {
            t := tp_insert_trunc(p, op(i, cast(u32) k), tys.*[k], i);
            if t != NONE set_op(i, cast(u32) k, t);
        }
    }
}

// Cleanup
tp_cleanup :: (p: *Tp_Promoter) {
    for v: p.visited.items {
        if !is_inst(v) || inst_op(v) != .ZEXT continue;
        if vtype(v) != p.ext_ty continue;
        src := op(v, 0);
        if vtype(src) == vtype(v) {
            tp_replace_all_users_of_with(v, src);
            continue;
        }
        if table_contains(*p.new_insts, src) && is_inst(src) && inst_op(src) == .TRUNC {
            tp_replace_all_users_of_with(v, op(src, 0));
        }
    }
    for tp.insts_to_remove drop_all_references(it);
}

// ConvertTruncs
tp_convert_truncs :: (p: *Tp_Promoter) {
    for v: p.visited.items {
        if !is_inst(v) || inst_op(v) != .TRUNC || tpsv_contains(p.sources, v) continue;
        b: Irb; irb_set_before(*b, v);
        src_ty := vtype(op(v, 0));
        dest_ty := tp_trunc_tys(p, v).*[0];
        num_bits := type_int_width(dest_ty);
        mask_v: u64 = ifx num_bits >= 64 then 0xFFFF_FFFF_FFFF_FFFF else ((cast(u64) 1) << num_bits) - 1;
        mask := const_int(src_ty, mask_v);
        masked := irb_binop(*b, .AND, op(v, 0), mask);
        if type_int_width(src_ty) > type_int_width(p.ext_ty) masked = irb_cast(*b, .TRUNC, masked, p.ext_ty);
        if is_inst(masked) table_set(*p.new_insts, masked, true);
        tp_replace_all_users_of_with(v, masked);
    }
}

// TypePromotionImpl::run (TypePromotionPass::run)
type_promotion_run :: (f: Value_Id) -> Preserved {
    t := ir.triple;
    if opts.mtriple.count t = opts.mtriple;
    if triple_parse(t).arch == .UnknownArch fatal("pass 'typepromotion' requires TargetMachine");
    tt := tti_get(f);
    if tt.kind != .X86 fatal("typepromotion: only x86 targets are supported");
    li := get_loop_info(f);
    if tp_cl.disable return PRESERVE_ALL;
    tp = .{};
    tp.all_visited.allocator = temp; tp.safe_to_promote.allocator = temp; tp.safe_wrap.allocator = temp;
    tp.insts_to_remove.allocator = temp; tp.insts_to_remove_set.allocator = temp;
    tp.xl = *tt.xl;
    tp.register_bit_width = cast(u32) tti_register_bit_width(tt, RGK_SCALAR);
    changed := false;

    // GetPromoteWidth
    get_promote_width :: (i: Value_Id) -> u32 {
        ty := vtype(i);
        if !tp_is_int_ty(ty) return 0;
        _, src := x86_value_type(tp.xl, ty, true);
        if evt_is_simple(src) && xl_is_type_legal(tp.xl, src) return 0;
        if xl_type_action(tp.xl, src) != TA_PROMOTE_INTEGER return 0;
        promoted := xl_type_to_transform_to(tp.xl, src);
        // isSExtCheaperThanZExt: false (TargetLoweringBase; X86 does not override it)
        if cast(u64) tp.register_bit_width < cast(u64) evt_bits(promoted) return 0;
        return cast(u32) evt_bits(promoted);
    }

    for bb: fn_blocks(f) {
        i := block_first(bb);
        while i != NONE {
            defer i = inst_next(i);
            if table_contains(*tp.all_visited, i) continue;
            o := inst_op(i);
            if o == .ZEXT && is_inst(op(i, 0)) && inst_op(op(i, 0)) == .PHI && tp_is_int_ty(vtype(i)) && li_loop_for(li, bb) != NONE {
                w := type_int_width(vtype(i));
                if tp.register_bit_width < w continue;
                if tp_try_to_promote(op(i, 0), w, li) changed = true;
            } else if o == .ICMP {
                if icmp_is_signed(inst_pred(i)) continue;
                for k: 0..cast(s64) nops(i) - 1 {
                    x := op(i, cast(u32) k);
                    if !is_inst(x) continue;
                    w := get_promote_width(x);
                    if w {
                        if tp_try_to_promote(x, w, li) changed = true;
                        break;
                    }
                }
            }
        }
        if tp.insts_to_remove.count {
            for tp.insts_to_remove erase_inst_with_metadata(it);
            tp.insts_to_remove.count = 0;
            table_reset(*tp.insts_to_remove_set);
        }
    }
    if !changed return PRESERVE_ALL;
    pa := preserved_cfg();
    preserve(*pa, .LOOPS);
    return pa;
}
