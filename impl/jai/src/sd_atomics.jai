// Atomics and aggregates in the SelectionDAG path.
// Builder side ported from llvm/lib/CodeGen/SelectionDAG/SelectionDAGBuilder.cpp (visitAtomicCmpXchg,
// visitAtomicRMW, visitFence, visitAtomicLoad, visitAtomicStore, visitExtractValue, visitInsertValue) and
// SelectionDAG.cpp (getAtomic, getAtomicCmpSwap, getAtomicLoad); X86 lowering from
// llvm/lib/Target/X86/X86ISelLowering.cpp (LowerATOMIC_FENCE, emitLockedStackOp, LowerCMP_SWAP, lowerAtomicArith,
// lowerAtomicArithWithLOCK, LowerATOMIC_STORE); type legalization from LegalizeIntegerTypes.cpp
// (PromoteIntRes_AtomicCmpSwap for the i1 success result).
// AtomicExpand runs earlier (IR pipeline), so only what it leaves reaches here: xchg / add / sub / and / or / xor
// RMWs, cmpxchg, native-width loads/stores and fences.

// SyncScope::ID: SingleThread = 0, System = 1 (our IR: sync 0 = system, else an index into ir.sync_scopes)
sd_sync_scope_id :: (sync: u32) -> u8 {
    if sync == 0 return 1;
    if ir.sync_scopes[sync] == "singlethread" return 0;
    fatal("unsupported: syncscope(\"%\") in the SelectionDAG builder", ir.sync_scopes[sync]);
    return 1;
}

// ---------------------------------------------------------------- SelectionDAG::getAtomic*

// getAtomic(Opcode, dl, MemVT, VTList, Ops, MMO, ExtType)
sd_get_atomic_vts :: (dag: *Sel_Dag, opc: u32, mem_vt: MVT, vts: u32, ops: [] SDValue, mmo: u32, ext: u32 = 0) -> SDValue {
    return .{ sd_get_mem_node(dag, opc, vts, ops, mem_vt, mmo, cast(u8) ext), 0 };
}
// getAtomic(Opcode, dl, MemVT, Chain, Ptr, Val, MMO)
sd_get_atomic :: (dag: *Sel_Dag, opc: u32, mem_vt: MVT, chain: SDValue, ptr: SDValue, val: SDValue, mmo: u32) -> SDValue {
    vts: u32;
    if opc == ISD.ATOMIC_STORE vts = sd_get_vt_list(dag, MVT.Other);
    else vts = sd_get_vt_list(dag, sd_vt(dag, val), MVT.Other);
    tmp: [3] SDValue; tmp[0] = chain; tmp[1] = ptr; tmp[2] = val;
    return sd_get_atomic_vts(dag, opc, mem_vt, vts, tmp, mmo);
}
// getAtomicCmpSwap
sd_get_atomic_cmp_swap :: (dag: *Sel_Dag, opc: u32, mem_vt: MVT, vts: u32, chain: SDValue, ptr: SDValue, cmp: SDValue, swp: SDValue, mmo: u32) -> SDValue {
    tmp: [4] SDValue; tmp[0] = chain; tmp[1] = ptr; tmp[2] = cmp; tmp[3] = swp;
    return sd_get_atomic_vts(dag, opc, mem_vt, vts, tmp, mmo);
}

// ---------------------------------------------------------------- builder

sdb_atomic_mmo :: (b: *Sd_Builder, i: Value_Id, ptr: Value_Id, mem_vt: MVT, flags: u32, ordering: u8, failure: u8 = 0) -> u32 {
    m: Sd_Mem_Operand;
    m.ptr = ptr;
    m.flags = flags;
    m.size = cast(u64) mvt_store_size(mem_vt);
    m.align = inst(i).align;
    m.ordering = ordering;
    m.failure_ordering = failure;
    m.sync_scope = sd_sync_scope_id(inst(i).sync);
    return sd_new_mmo(*b.dag, m);
}

// TargetLoweringBase::getAtomicMemOperandFlags
sdb_atomic_mem_flags :: (i: Value_Id) -> u32 {
    f: u32 = SD_MMO_LOAD | SD_MMO_STORE;
    if inst(i).flags & F_VOLATILE f |= SD_MMO_VOLATILE;
    return f;
}

sdb_visit_atomic_cmp_xchg :: (b: *Sd_Builder, i: Value_Id) {
    dag := *b.dag;
    sdb_cur_loc(b);
    in_chain := sdb_get_root(b);
    cmp := sdb_get_value(b, op(i, 1));
    mem_vt := sd_vt(dag, cmp);
    vts := sd_get_vt_list(dag, mem_vt, MVT.i1, MVT.Other);
    mmo := sdb_atomic_mmo(b, i, op(i, 0), mem_vt, sdb_atomic_mem_flags(i), inst(i).ord1, inst(i).ord2);
    ptr := sdb_get_value(b, op(i, 0));
    swp := sdb_get_value(b, op(i, 2));
    sdb_cur_loc(b);
    l := sd_get_atomic_cmp_swap(dag, ISD.ATOMIC_CMP_SWAP_WITH_SUCCESS, mem_vt, vts, in_chain, ptr, cmp, swp, mmo);
    sdb_set_value(b, i, l);
    dag.root = .{ l.node, 2 };
}

sdb_visit_atomic_rmw :: (b: *Sd_Builder, i: Value_Id) {
    dag := *b.dag;
    // AtomicRMWInst::BinOp in our IR's order (parser.jai RMW_OPS)
    RMW_ISD :: u32.[ISD.ATOMIC_SWAP, ISD.ATOMIC_LOAD_ADD, ISD.ATOMIC_LOAD_SUB, ISD.ATOMIC_LOAD_AND, ISD.ATOMIC_LOAD_NAND,
        ISD.ATOMIC_LOAD_OR, ISD.ATOMIC_LOAD_XOR, ISD.ATOMIC_LOAD_MAX, ISD.ATOMIC_LOAD_MIN, ISD.ATOMIC_LOAD_UMAX,
        ISD.ATOMIC_LOAD_UMIN, ISD.ATOMIC_LOAD_FADD, ISD.ATOMIC_LOAD_FSUB, ISD.ATOMIC_LOAD_FMAX, ISD.ATOMIC_LOAD_FMIN,
        ISD.ATOMIC_LOAD_FMAXIMUM, ISD.ATOMIC_LOAD_FMINIMUM, ISD.ATOMIC_LOAD_FMAXIMUMNUM, ISD.ATOMIC_LOAD_FMINIMUMNUM,
        ISD.ATOMIC_LOAD_UINC_WRAP, ISD.ATOMIC_LOAD_UDEC_WRAP, ISD.ATOMIC_LOAD_USUB_COND, ISD.ATOMIC_LOAD_USUB_SAT];
    nt := RMW_ISD[inst(i).ord2];
    sdb_cur_loc(b);
    in_chain := sdb_get_root(b);
    val := sdb_get_value(b, op(i, 1));
    mem_vt := sd_vt(dag, val);
    mmo := sdb_atomic_mmo(b, i, op(i, 0), mem_vt, sdb_atomic_mem_flags(i), inst(i).ord1);
    ptr := sdb_get_value(b, op(i, 0));
    sdb_cur_loc(b);
    l := sd_get_atomic(dag, nt, mem_vt, in_chain, ptr, val, mmo);
    sdb_set_value(b, i, l);
    dag.root = .{ l.node, 1 };
}

sdb_visit_fence :: (b: *Sd_Builder, i: Value_Id) {
    dag := *b.dag;
    sdb_cur_loc(b);
    ops: [3] SDValue;
    ops[0] = sdb_get_root(b);
    // getFenceOperandTy = the pointer type (i64)
    ops[1] = sd_get_target_constant(dag, inst(i).ord1, .i64);
    ops[2] = sd_get_target_constant(dag, sd_sync_scope_id(inst(i).sync), .i64);
    n := sd_get_node_flags(dag, ISD.ATOMIC_FENCE, .Other, ops, 0);
    sdb_set_value(b, i, n);
    dag.root = n;
}

sdb_visit_atomic_load :: (b: *Sd_Builder, i: Value_Id) {
    dag := *b.dag;
    sdb_cur_loc(b);
    in_chain := sdb_get_root(b);
    vt := sd_value_type(vtype(i));
    mem_vt := vt;   // getMemValueType: pointers are i64 as well
    if inst(i).align < cast(u64) mvt_store_size(mem_vt) fatal("Cannot generate unaligned atomic load");
    // getLoadMemOperandFlags (as sdb_visit_load at -O0)
    flags: u32 = SD_MMO_LOAD;
    if inst(i).flags & F_VOLATILE flags |= SD_MMO_VOLATILE;
    if get_metadata(i, md_fixed("nontemporal")) != NONE flags |= SD_MMO_NONTEMPORAL;
    if get_metadata(i, md_fixed("invariant.load")) != NONE flags |= SD_MMO_INVARIANT;
    if get_metadata(i, md_fixed("dereferenceable")) != NONE flags |= SD_MMO_DEREFERENCEABLE;
    mmo := sdb_atomic_mmo(b, i, op(i, 0), mem_vt, flags, inst(i).ord1);
    dag.mmos[mmo].ranges = get_metadata(i, md_fixed("range"));
    ptr := sdb_get_value(b, op(i, 0));
    sdb_cur_loc(b);
    // getAtomicLoad(NON_EXTLOAD, dl, MemVT, MemVT, Chain, Ptr, MMO)
    tmp: [2] SDValue; tmp[0] = in_chain; tmp[1] = ptr;
    l := sd_get_atomic_vts(dag, ISD.ATOMIC_LOAD, mem_vt, sd_get_vt_list(dag, mem_vt, MVT.Other), tmp, mmo, ISD.NON_EXTLOAD);
    sdb_set_value(b, i, l);
    dag.root = .{ l.node, 1 };
}

sdb_visit_atomic_store :: (b: *Sd_Builder, i: Value_Id) {
    dag := *b.dag;
    sdb_cur_loc(b);
    in_chain := sdb_get_root(b);
    mem_vt := sd_value_type(vtype(op(i, 0)));
    if inst(i).align < cast(u64) mvt_store_size(mem_vt) fatal("Cannot generate unaligned atomic store");
    flags: u32 = SD_MMO_STORE;
    if inst(i).flags & F_VOLATILE flags |= SD_MMO_VOLATILE;
    if get_metadata(i, md_fixed("nontemporal")) != NONE flags |= SD_MMO_NONTEMPORAL;
    mmo := sdb_atomic_mmo(b, i, op(i, 1), mem_vt, flags, inst(i).ord1);
    val := sdb_get_value(b, op(i, 0));
    ptr := sdb_get_value(b, op(i, 1));
    sdb_cur_loc(b);
    out_chain := sd_get_atomic(dag, ISD.ATOMIC_STORE, mem_vt, in_chain, val, ptr, mmo);
    sdb_set_value(b, i, out_chain);
    dag.root = out_chain;
}

// ComputeLinearIndex (Analysis.cpp)
sd_compute_linear_index :: (t: Type_Id, indices: [] u32, cur: u32) -> u32 {
    if indices.count == 0 && indices.data != null return cur;
    k := type_kind(t);
    row := *ir.types[t];
    if k == .STRUCT {
        c := cur;
        for e: 0..cast(s64) row.nsub - 1 {
            et := ir.type_list[row.sub + cast(u32) e];
            if indices.data != null && indices[0] == cast(u32) e {
                rest := indices; rest.data += 1; rest.count -= 1;
                return sd_compute_linear_index(et, rest, c);
            }
            nil: [] u32;
            c = sd_compute_linear_index(et, nil, c);
        }
        return c;
    }
    if k == .ARRAY {
        et := ir.type_list[row.sub];
        nil: [] u32;
        elt_offsets := sd_compute_linear_index(et, nil, 0);
        if indices.data != null {
            rest := indices; rest.data += 1; rest.count -= 1;
            return sd_compute_linear_index(et, rest, cur + indices[0] * elt_offsets);
        }
        return cur + elt_offsets * cast(u32) row.a;
    }
    return cur + 1;
}

sdb_inst_indices :: (i: Value_Id) -> [] u32 {
    r: [] u32;
    r.data = ir.u32_pool.data + inst(i).idx;
    r.count = inst(i).nidx;
    if r.count == 0 r.data = ir.u32_pool.data;   // non-null: "Indices == IndicesEnd"
    return r;
}

sdb_visit_extract_value :: (b: *Sd_Builder, i: Value_Id) {
    dag := *b.dag;
    op0 := op(i, 0);
    out_of_undef := vkind(op0) == .C_UNDEF || vkind(op0) == .C_POISON;
    linear := sd_compute_linear_index(vtype(op0), sdb_inst_indices(i), 0);
    vts: [..] MVT; vts.allocator = temp;
    sd_compute_value_vts(vtype(i), *vts);
    if vts.count == 0 { sdb_set_value(b, i, sd_get_undef(dag, .Other)); return; }
    agg := sdb_get_value(b, op0);
    sdb_cur_loc(b);
    vals: [..] SDValue; vals.allocator = temp;
    for k: 0..vts.count - 1 {
        r := agg.res + linear + cast(u32) k;
        if out_of_undef array_add(*vals, sd_get_undef(dag, sd_node_vt(dag, agg.node, r)));
        else array_add(*vals, SDValue.{ agg.node, r });
    }
    if vals.count == 1 { sdb_set_value(b, i, vals[0]); return; }
    sdb_set_value(b, i, sd_get_node_vts(dag, ISD.MERGE_VALUES, sd_get_vt_list_arr(dag, vts), vals));
}

sdb_visit_insert_value :: (b: *Sd_Builder, i: Value_Id) {
    dag := *b.dag;
    op0 := op(i, 0); op1 := op(i, 1);
    agg_vts: [..] MVT; agg_vts.allocator = temp;
    sd_compute_value_vts(vtype(op0), *agg_vts);
    val_vts: [..] MVT; val_vts.allocator = temp;
    sd_compute_value_vts(vtype(op1), *val_vts);
    linear := sd_compute_linear_index(vtype(op0), sdb_inst_indices(i), 0);
    if agg_vts.count == 0 { sdb_set_value(b, i, sd_get_undef(dag, .Other)); return; }
    into_undef := vkind(op0) == .C_UNDEF || vkind(op0) == .C_POISON;
    from_undef := vkind(op1) == .C_UNDEF || vkind(op1) == .C_POISON;
    agg := sdb_get_value(b, op0);
    val := sdb_get_value(b, op1);
    sdb_cur_loc(b);
    vals: [..] SDValue; vals.allocator = temp;
    k: u32 = 0;
    while k < linear {
        if into_undef array_add(*vals, sd_get_undef(dag, agg_vts[k])); else array_add(*vals, SDValue.{ agg.node, agg.res + k });
        k += 1;
    }
    for j: 0..val_vts.count - 1 {
        if from_undef array_add(*vals, sd_get_undef(dag, val_vts[j])); else array_add(*vals, SDValue.{ val.node, val.res + cast(u32) j });
        k += 1;
    }
    while k < cast(u32) agg_vts.count {
        if into_undef array_add(*vals, sd_get_undef(dag, agg_vts[k])); else array_add(*vals, SDValue.{ agg.node, agg.res + k });
        k += 1;
    }
    if vals.count == 1 { sdb_set_value(b, i, vals[0]); return; }
    sdb_set_value(b, i, sd_get_node_vts(dag, ISD.MERGE_VALUES, sd_get_vt_list_arr(dag, agg_vts), vals));
}

// ---------------------------------------------------------------- X86 lowering

sd_is_min_signed_constant :: (dag: *Sel_Dag, v: SDValue) -> bool {
    o := sd_vopc(dag, v);
    if o != ISD.Constant && o != ISD.TargetConstant return false;
    bits := mvt_size_in_bits(sd_vt(dag, v));
    if bits > 64 return false;
    mask: u64 = ifx bits >= 64 then 0xFFFF_FFFF_FFFF_FFFF else ((cast(u64) 1) << bits) - 1;
    return (sd_const_zext(dag, v.node) & mask) == (cast(u64) 1) << (bits - 1);
}

// emitLockedStackOp: lock orl $0, -64(%rsp) (x86-64 has the 128-byte red zone unless noredzone)
xl_emit_locked_stack_op :: (dag: *Sel_Dag, chain: SDValue) -> SDValue {
    sp_offset: s64 = ifx fn_has_fn_attr(mfn.ir_func, .NoRedZone) then 0 else -64;
    zero := sd_get_target_constant(dag, 0, .i32);
    ops: [7] SDValue;
    ops[0] = sd_get_register(dag, X86.RSP, .i64);
    ops[1] = sd_get_target_constant(dag, 1, .i8);
    ops[2] = sd_get_register(dag, 0, .i64);
    ops[3] = sd_get_target_constant(dag, sp_offset, .i32);
    ops[4] = sd_get_register(dag, 0, .i16);
    ops[5] = zero;
    ops[6] = chain;
    n := sd_get_machine_node(dag, X86.OR32mi8Locked, sd_get_vt_list(dag, .i32, .Other), ops);
    return .{ n, 1 };
}

// LowerATOMIC_FENCE
xl_lower_atomic_fence :: (dag: *Sel_Dag, op: SDValue) -> SDValue {
    n := op.node;
    ordering := sd_const_zext(dag, sd_op(dag, n, 1).node);
    ssid := sd_const_zext(dag, sd_op(dag, n, 2).node);
    // seq_cst system fence: the x86-64 generic tuning has TuningAvoidMFENCE, so a locked stack op
    if ordering == 7 && ssid == 1 return xl_emit_locked_stack_op(dag, sd_op(dag, n, 0));
    return sd_get_node(dag, ISD.MEMBARRIER, .Other, sd_op(dag, n, 0));
}

// LowerCMP_SWAP
xl_lower_cmp_swap :: (dag: *Sel_Dag, op: SDValue) -> SDValue {
    n := op.node;
    t := sd_node_vt(dag, n, 0);
    reg: u32; size: u64;
    if t == {
        case .i8;  reg = X86.AL;  size = 1;
        case .i16; reg = X86.AX;  size = 2;
        case .i32; reg = X86.EAX; size = 4;
        case .i64; reg = X86.RAX; size = 8;
        case; xl_fatal(tprint("unsupported: cmpxchg of %", mvt_name(t)));
    }
    cp_in := sd_get_copy_to_reg_glued(dag, sd_op(dag, n, 0), reg, sd_op(dag, n, 2), SD_NULL);
    ops: [5] SDValue;
    ops[0] = .{ cp_in.node, 0 };
    ops[1] = sd_op(dag, n, 1);
    ops[2] = sd_op(dag, n, 3);
    ops[3] = sd_get_target_constant(dag, cast(s64) size, .i8);
    ops[4] = .{ cp_in.node, 1 };
    result := sd_get_atomic_vts(dag, X86ISD.LCMPXCHG_DAG, t, sd_get_vt_list(dag, .Other, .Glue), ops, dag.n_mmo[n]);
    cp_out := sd_get_copy_from_reg(dag, .{ result.node, 0 }, reg, t, .{ result.node, 1 });
    eflags := sd_get_copy_from_reg(dag, .{ cp_out.node, 1 }, X86.EFLAGS, .i32, .{ cp_out.node, 2 });
    success := xl_get_setcc(dag, X86.COND_E, eflags);
    return sd_get_node_vts(dag, ISD.MERGE_VALUES, dag.n_vts[n], .[cp_out, success, SDValue.{ eflags.node, 1 }]);
}

// lowerAtomicArith (+ lowerAtomicArithWithLOCK)
xl_lower_atomic_arith :: (dag: *Sel_Dag, op: SDValue) -> SDValue {
    n := op.node;
    chain := sd_op(dag, n, 0);
    lhs := sd_op(dag, n, 1);
    rhs := sd_op(dag, n, 2);
    opc := sd_opc(dag, n);
    vt := sd_node_vt(dag, n, 0);
    mmo := dag.n_mmo[n];
    if isel_has_any_use_of_value(dag, n, 0) {
        if opc == ISD.ATOMIC_LOAD_SUB || (opc == ISD.ATOMIC_LOAD_XOR && sd_is_min_signed_constant(dag, rhs)) {
            neg := sd_get_node(dag, ISD.SUB, vt, sd_get_constant(dag, 0, vt), rhs);   // getNegative
            return sd_get_atomic(dag, ISD.ATOMIC_LOAD_ADD, dag.n_mem_vt[n], chain, lhs, neg, mmo);
        }
        if opc != ISD.ATOMIC_LOAD_ADD xl_fatal("Used AtomicRMW ops other than Add should have been expanded!");
        return op;
    }
    if opc == ISD.ATOMIC_LOAD_OR && xl_is_null_constant(dag, rhs) && !(dag.mmos[mmo].flags & SD_MMO_VOLATILE) {
        new_chain: SDValue;
        if dag.mmos[mmo].ordering == 7 && dag.mmos[mmo].sync_scope == 1 new_chain = xl_emit_locked_stack_op(dag, chain);
        else new_chain = sd_get_node(dag, ISD.MEMBARRIER, .Other, chain);
        return sd_get_node_vts(dag, ISD.MERGE_VALUES, dag.n_vts[n], .[sd_get_undef(dag, vt), new_chain]);
    }
    new_opc: u32;
    if opc == {
        case ISD.ATOMIC_LOAD_ADD; new_opc = X86ISD.LADD;
        case ISD.ATOMIC_LOAD_SUB; new_opc = X86ISD.LSUB;
        case ISD.ATOMIC_LOAD_OR;  new_opc = X86ISD.LOR;
        case ISD.ATOMIC_LOAD_XOR; new_opc = X86ISD.LXOR;
        case ISD.ATOMIC_LOAD_AND; new_opc = X86ISD.LAND;
    }
    lock_op := sd_get_atomic_vts(dag, new_opc, vt, sd_get_vt_list(dag, .i32, .Other), .[chain, lhs, rhs], mmo);
    return sd_get_node_vts(dag, ISD.MERGE_VALUES, dag.n_vts[n], .[sd_get_undef(dag, vt), SDValue.{ lock_op.node, 1 }]);
}

// LowerATOMIC_STORE (legal types only: i8..i64 on x86-64)
xl_lower_atomic_store :: (dag: *Sel_Dag, op: SDValue) -> SDValue {
    n := op.node;
    mmo := dag.n_mmo[n];
    if dag.mmos[mmo].ordering != 7 return op;   // not seq_cst, legal type: keep it
    swap := sd_get_atomic(dag, ISD.ATOMIC_SWAP, dag.n_mem_vt[n], sd_op(dag, n, 0), sd_op(dag, n, 2), sd_op(dag, n, 1), mmo);
    return .{ swap.node, 1 };
}

// PromoteIntRes_AtomicCmpSwap, ResNo == 1 (the i1 success flag); returns the promoted value
xl_promote_atomic_cmp_swap_success :: (dag: *Sel_Dag, st: *X86_Lowering, n: u32, nvt: MVT) -> SDValue, SDValue, SDValue {
    svt := xl_setcc_result_type(st, sd_vt(dag, sd_op(dag, n, 2)));
    if xl_type_to_transform_to_mvt(st, svt) != svt svt = nvt;
    vts := sd_get_vt_list(dag, sd_node_vt(dag, n, 0), svt, .Other);
    res := sd_get_atomic_cmp_swap(dag, ISD.ATOMIC_CMP_SWAP_WITH_SUCCESS, dag.n_mem_vt[n], vts, sd_op(dag, n, 0),
        sd_op(dag, n, 1), sd_op(dag, n, 2), sd_op(dag, n, 3), dag.n_mmo[n]);
    return .{ res.node, 0 }, .{ res.node, 2 }, sd_get_sext_or_trunc(dag, .{ res.node, 1 }, nvt);
}
