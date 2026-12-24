// SelectionDAGBuilder: IR -> SelectionDAG for one basic block at a time. Port of the -O0 subset of
// llvm/lib/CodeGen/SelectionDAG/SelectionDAGBuilder.cpp (visit, getValue/getValueImpl, getRoot/getControlRoot/
// updateRoot, CopyValueToVirtualRegister/CopyToExportRegsIfNeeded, RegsForValue::getCopyToRegs/getCopyFromRegs with
// getCopyToParts/getCopyFromParts for the promoted (i1) and expanded (i128) scalar cases, visitRet, visitBr/
// visitSwitchCase (the plain CaseBlock path), visitBinary/visitShift/visitICmp/visitFCmp, visitLoad/visitStore,
// visitAlloca (static allocas), visitGetElementPtr, casts, select) and of the per-block driver in
// SelectionDAGISel.cpp (SelectAllBasicBlocks: blocks in reverse post order, LowerArguments for the entry block).
//
// Not yet: PHIs (HandlePHINodesInSuccessorBlocks), switch lowering, FindMergedConditions (and/or branch
// conditions are lowered as one CaseBlock), calls (LowerCallTo, jai_cg_lower), intrinsics, debug info, vectors,
// aggregates beyond ComputeValueVTs. They fail loudly.

Sd_Builder :: struct {
    dag: Sel_Dag;
    cur_eh_pad: Value_Id = NONE;          // the landing pad of the invoke being lowered (lowerInvokable's EHPadBB)
    has_tail_call: bool;                  // HasTailCall: the block ended with a tail call
    fli: *Sd_Fli;
    node_map: Table(Value_Id, SDValue);   // NodeMap
    pending_loads: [..] SDValue;
    pending_exports: [..] SDValue;
    sdnode_order: u32 = 1;                // SDNodeOrder (LowestSDNodeOrder = 1)
    switch_cases: [..] Sd_Case_Block;     // SL->SwitchCases: lowered by FinishBasicBlock after the block's DAG
    jt_cases: [..] Sd_Jt_Case;            // SL->JTCases (JumpTableHeader + JumpTable)
    bt_cases: [..] Sd_Bt_Block;           // SL->BitTestCases
    cur_inst: Value_Id = NONE;
}

// SelectionDAG::clear + SelectionDAGBuilder::clear: a fresh DAG for the next block
sdb_clear :: (b: *Sd_Builder) {
    sd_reset(*b.dag);   // keeps the previous block's DAG memory (sd_core.jai)
    sd_init(*b.dag);
    sd_table_clear(*b.node_map);
    b.pending_loads.count = 0;
    b.pending_exports.count = 0;
    b.has_tail_call = false;
    b.cur_inst = NONE;
    b.sdnode_order = 1;   // SDNodeOrder = LowestSDNodeOrder
}

sdb_cur_loc :: inline (b: *Sd_Builder) { b.dag.cur_order = b.sdnode_order; }

// ---------------------------------------------------------------- roots

// updateRoot(Pending)
sdb_update_root :: (b: *Sd_Builder, pending: *[..] SDValue) -> SDValue {
    dag := *b.dag;
    root := dag.root;
    if pending.count == 0 return root;
    if sd_vopc(dag, root) != ISD.EntryToken {
        found := false;
        for pending.* if sd_op(dag, it.node, 0) == root { found = true; break; }
        if !found array_add(pending, root);
    }
    if pending.count == 1 root = pending.*[0];
    else { sdb_cur_loc(b); root = sd_get_token_factor(dag, pending.*); }
    dag.root = root;
    pending.count = 0;
    return root;
}
sdb_get_memory_root :: (b: *Sd_Builder) -> SDValue { return sdb_update_root(b, *b.pending_loads); }
sdb_get_root :: (b: *Sd_Builder) -> SDValue { return sdb_get_memory_root(b); }
sdb_get_control_root :: (b: *Sd_Builder) -> SDValue { return sdb_update_root(b, *b.pending_exports); }

// ---------------------------------------------------------------- values

sdb_set_value :: (b: *Sd_Builder, v: Value_Id, n: SDValue) { table_set(*b.node_map, v, n); }

// getValue
sdb_get_value :: (b: *Sd_Builder, v: Value_Id) -> SDValue {
    found, n := table_find(*b.node_map, v);
    if found return n;
    r := sdb_get_copy_from_regs(b, v, vtype(v));
    if !sd_is_null(r) return r;
    val := sdb_get_value_impl(b, v);
    table_set(*b.node_map, v, val);
    return val;
}

// getCopyFromRegs(V, Ty): the value lives in a vreg (exported from another block)
sdb_get_copy_from_regs :: (b: *Sd_Builder, v: Value_Id, t: Type_Id) -> SDValue {
    found, reg := table_find(*b.fli.value_map, v);
    if !found return SD_NULL;
    sdb_cur_loc(b);
    return sdb_regs_copy_from(b, reg, t, b.dag.entry);
}

// RegsForValue::getCopyFromRegs + getCopyFromParts (scalar subset)
sdb_regs_copy_from :: (b: *Sd_Builder, first_reg: u32, t: Type_Id, chain_in: SDValue) -> SDValue {
    dag := *b.dag;
    vts: [..] MVT; vts.allocator = temp;
    sd_compute_value_vts(t, *vts);
    values: [..] SDValue; values.allocator = temp;
    chain := chain_in;
    reg := first_reg;
    for vt: vts {
        rvt := sd_register_type(vt);
        nregs := sd_num_registers(vt);
        parts: [..] SDValue; parts.allocator = temp;
        for 1..nregs {
            p := sd_get_copy_from_reg(dag, chain, reg, rvt);
            chain = .{ p.node, 1 };
            part := p;
            // If the source register was virtual and if we know something about it, add an assert node.
            if mreg_is_virtual(reg) && mvt_is_integer(rvt) && !mvt_is_vector(rvt) {
                ok, loi := fli_get_live_out_reg_info(b.fli, reg);
                reg_size := cast(u32) mvt_size_in_bits(rvt);
                if ok && loi.known.bits == reg_size {
                    num_sign_bits := loi.num_sign_bits;
                    num_zero_bits := kb_count_min_leading_zeros(loi.known);
                    if num_zero_bits == reg_size {
                        // The current value is a zero. Explicitly express that as it would be easier for
                        // optimizations to kick in.
                        part = sd_get_constant(dag, 0, rvt);
                    } else if num_zero_bits {
                        part = sd_get_node(dag, ISD.AssertZext, rvt, p, sd_get_value_type(dag, evt_get_integer_vt(reg_size - num_zero_bits)));
                    } else if num_sign_bits > 1 {
                        part = sd_get_node(dag, ISD.AssertSext, rvt, p, sd_get_value_type(dag, evt_get_integer_vt(reg_size - num_sign_bits + 1)));
                    }
                }
            }
            array_add(*parts, part);
            reg += 1;
        }
        array_add(*values, sdb_copy_from_parts(b, parts, rvt, vt));
    }
    return sd_get_merge_values(dag, values);
}

// getCopyFromParts: assemble a value of ValueVT from parts of PartVT
sdb_copy_from_parts :: (b: *Sd_Builder, parts: [] SDValue, part_vt: MVT, value_vt: MVT, assert_op: u32 = 0) -> SDValue {
    return sd_copy_from_parts(*b.dag, parts, part_vt, value_vt, assert_op);
}
sd_copy_from_parts :: (dag: *Sel_Dag, parts: [] SDValue, part_vt: MVT, value_vt: MVT, assert_op: u32 = 0) -> SDValue {
    if mvt_is_vector(value_vt) return sd_copy_from_parts_vector(dag, parts, part_vt, value_vt);
    if parts.count == 1 {
        v := parts[0];
        if part_vt == value_vt return v;
        if mvt_is_integer(value_vt) && mvt_size_in_bits(value_vt) < mvt_size_in_bits(part_vt) {
            // For a truncate, see if we have any information to indicate whether the truncated bits will
            // always be zero or sign-extension.
            if assert_op v = sd_get_node(dag, assert_op, part_vt, v, sd_get_value_type(dag, value_vt));
            return sd_get_node(dag, ISD.TRUNCATE, value_vt, v);
        }
        fatal("unsupported: getCopyFromParts % from %", mvt_name(value_vt), mvt_name(part_vt));
    }
    if parts.count == 2 && mvt_is_integer(value_vt) && mvt_size_in_bits(value_vt) == 2 * mvt_size_in_bits(part_vt)
        return sd_get_node(dag, ISD.BUILD_PAIR, value_vt, parts[0], parts[1]);
    if parts.count == 2 && mvt_is_integer(value_vt) && mvt_size_in_bits(value_vt) < 2 * mvt_size_in_bits(part_vt) && mvt_size_in_bits(value_vt) > mvt_size_in_bits(part_vt) {
        // the parts cover more bits than the value (i72 in two i64): assemble the round type, then truncate
        round_vt := evt_get_integer_vt(2 * mvt_size_in_bits(part_vt));
        v := sd_get_node(dag, ISD.BUILD_PAIR, round_vt, parts[0], parts[1]);
        if assert_op v = sd_get_node(dag, assert_op, round_vt, v, sd_get_value_type(dag, value_vt));
        return sd_get_node(dag, ISD.TRUNCATE, value_vt, v);
    }
    fatal("unsupported: getCopyFromParts with % parts", parts.count);
    return SD_NULL;
}

// getCopyToParts: split/extend Val into NumParts parts of PartVT
sdb_copy_to_parts :: (b: *Sd_Builder, val: SDValue, part_vt: MVT, nparts: u32, ext: u32, out: *[..] SDValue) {
    sd_copy_to_parts(*b.dag, val, part_vt, nparts, ext, out);
}
sd_copy_to_parts :: (dag: *Sel_Dag, val: SDValue, part_vt: MVT, nparts: u32, ext: u32, out: *[..] SDValue) {
    vvt := sd_vt(dag, val);
    if mvt_is_vector(vvt) { sd_copy_to_parts_vector(dag, val, part_vt, nparts, out); return; }
    if nparts == 1 {
        v := val;
        if vvt != part_vt {
            if mvt_is_integer(vvt) && mvt_size_in_bits(part_vt) > mvt_size_in_bits(vvt) v = sd_get_node(dag, ext, part_vt, v);
            else fatal("unsupported: getCopyToParts % to %", mvt_name(vvt), mvt_name(part_vt));
        }
        array_add(out, v);
        return;
    }
    if nparts == 2 && mvt_is_integer(vvt) && mvt_size_in_bits(vvt) < 2 * mvt_size_in_bits(part_vt) && mvt_size_in_bits(vvt) > mvt_size_in_bits(part_vt) {
        // "If the parts cover more bits than the value has, promote the value" (i72 -> i128)
        wide := sd_get_node(dag, ext, evt_get_integer_vt(2 * mvt_size_in_bits(part_vt)), val);
        sd_copy_to_parts(dag, wide, part_vt, nparts, ext, out);
        return;
    }
    if nparts == 2 && mvt_is_integer(vvt) && mvt_size_in_bits(vvt) == 2 * mvt_size_in_bits(part_vt) {
        // the expanded halves: EXTRACT_ELEMENT(Val, 0/1) with a pointer-typed index (getIntPtrConstant)
        lo := sd_get_node(dag, ISD.EXTRACT_ELEMENT, part_vt, val, sd_get_int_ptr_constant(dag, 0));
        hi := sd_get_node(dag, ISD.EXTRACT_ELEMENT, part_vt, val, sd_get_int_ptr_constant(dag, 1));
        array_add(out, lo, hi);
        return;
    }
    fatal("unsupported: getCopyToParts with % parts", nparts);
}

// CopyValueToVirtualRegister(V, Reg): RegsForValue::getCopyToRegs from the entry node, pushed to PendingExports
sdb_copy_value_to_virtual_register :: (b: *Sd_Builder, v: Value_Id, first_reg: u32, ext_in: u32 = ISD.ANY_EXTEND) {
    dag := *b.dag;
    op := sdb_get_value(b, v);
    sdb_cur_loc(b);
    ext := ext_in;
    found, pref := table_find(*b.fli.preferred_extend, v);
    if found ext = pref;
    vts: [..] MVT; vts.allocator = temp;
    sd_compute_value_vts(vtype(v), *vts);
    parts: [..] SDValue; parts.allocator = temp;
    for vt: vts {
        val := SDValue.{ op.node, op.res + cast(u32) it_index };
        sdb_copy_to_parts(b, val, sd_register_type(vt), sd_num_registers(vt), ext, *parts);
    }
    chains: [..] SDValue; chains.allocator = temp;
    for parts array_add(*chains, sd_get_copy_to_reg(dag, dag.entry, first_reg + cast(u32) it_index, it));
    chain: SDValue;
    if chains.count == 1 chain = chains[0];
    else chain = .{ sd_get_node_raw(dag, ISD.TokenFactor, sd_get_vt_list(dag, MVT.Other), chains), 0 };
    array_add(*b.pending_exports, chain);
}

// CopyToExportRegsIfNeeded
sdb_copy_to_export_regs_if_needed :: (b: *Sd_Builder, v: Value_Id) {
    if vtype(v) == ir.t_void return;
    found, reg := table_find(*b.fli.value_map, v);
    if found sdb_copy_value_to_virtual_register(b, v, reg);
}

// getValueImpl: constants, static allocas
sdb_get_value_impl :: (b: *Sd_Builder, v: Value_Id) -> SDValue {
    dag := *b.dag;
    sdb_cur_loc(b);
    k := vkind(v);
    if is_constant_kind(k) && sd_is_aggregate_type(vtype(v)) return sdb_get_aggregate_constant(b, v);   // sd_aggregates.jai
    if type_kind(vtype(v)) == .VECTOR && (k == .C_INT || k == .C_FP || k == .C_ZERO || k == .C_NULL || k == .C_VECTOR || k == .C_DATA)
        return sdb_get_vector_constant(b, v);   // vector constants (splats included) -> BUILD_VECTOR (sd_vector.jai)
    if k == {
      case .C_INT;
        vt := sd_value_type(vtype(v));
        bits := type_bits(vtype(v));
        if bits > 128 fatal("unsupported: integer constant wider than 128 bits");
        lo := ir.words[ir.v_aux[v]];
        hi: u64 = 0;
        if bits > 64 hi = ir.words[ir.v_aux[v] + 1];
        return sd_get_constant(dag, lo, vt, false, false, hi);
      case .C_NULL; #through;
      case .C_ZERO;
        t := vtype(v);
        if type_kind(t) == .INT || type_kind(t) == .PTR return sd_get_constant(dag, 0, sd_value_type(t));
        if type_kind(t) == .FLOAT || type_kind(t) == .DOUBLE return sd_get_constant_fp(dag, v, sd_value_type(t));
        fatal("unsupported: zero constant of this type in the SelectionDAG builder");
      case .C_UNDEF;
        return sd_get_undef(dag, sd_value_type(vtype(v)));
      case .C_POISON;
        return sd_get_poison(dag, sd_value_type(vtype(v)));
      case .C_FP;
        return sd_get_constant_fp(dag, v, sd_value_type(vtype(v)));
      case .GLOBAL_VAR; #through;
      case .FUNCTION; #through;
      case .ALIAS;
        return sd_get_global_address(dag, v, sd_value_type(vtype(v)));
      case .C_BLOCKADDR;
        return sd_get_block_address(dag, v, sd_value_type(vtype(v)));
      case .C_EXPR;
        // visit(CE->getOpcode(), *CE); the visitors fill the NodeMap
        o := cexpr(v).op;
        if o == {
            case .ADD; sdb_visit_binary(b, v, ISD.ADD);
            case .SUB; sdb_visit_binary(b, v, ISD.SUB);
            case .XOR; sdb_visit_binary(b, v, ISD.XOR);
            case .GEP; sdb_visit_gep(b, v);
            case;
                if !is_cast_op(o) fatal("unsupported: constant expression % in the SelectionDAG builder", opcode_name(o));
                sdb_visit_cast(b, v);
        }
        found, n := table_find(*b.node_map, v);
        assert(found, "visit didn't populate the NodeMap!");
        return n;
      case .INST;
        if inst_op(v) == .ALLOCA {
            found, fi := table_find(*b.fli.static_alloca_map, v);
            if found return sd_get_frame_index(dag, fi, sd_value_type(vtype(v)));
        }
        // If this is an instruction which fast-isel has deferred, select it now (getValueImpl: a vreg from
        // InitializeRegForValue; FastISel defines it later in the block, bottom-up)
        if b.fli.fast_isel {
            reg := fli_initialize_reg_for_value(b.fli, v);
            return sdb_regs_copy_from(b, reg, vtype(v), dag.entry);
        }
    }
    fatal("unsupported: SelectionDAG value of kind % (getValueImpl)", k);
    return SD_NULL;
}

// ---------------------------------------------------------------- instructions

sd_icmp_cond_code :: (pred: u8) -> u32 {
    if pred == {
        case 32; return ISD.SETEQ; case 33; return ISD.SETNE; case 34; return ISD.SETUGT; case 35; return ISD.SETUGE;
        case 36; return ISD.SETULT; case 37; return ISD.SETULE; case 38; return ISD.SETGT; case 39; return ISD.SETGE;
        case 40; return ISD.SETLT; case 41; return ISD.SETLE;
    }
    fatal("bad icmp predicate %", pred);
    return 0;
}
// getFCmpCondCode
sd_fcmp_cond_code :: (pred: u8) -> u32 {
    if pred == {
        case 0; return ISD.SETFALSE; case 1; return ISD.SETOEQ; case 2; return ISD.SETOGT; case 3; return ISD.SETOGE;
        case 4; return ISD.SETOLT; case 5; return ISD.SETOLE; case 6; return ISD.SETONE; case 7; return ISD.SETO;
        case 8; return ISD.SETUO; case 9; return ISD.SETUEQ; case 10; return ISD.SETUGT; case 11; return ISD.SETUGE;
        case 12; return ISD.SETULT; case 13; return ISD.SETULE; case 14; return ISD.SETUNE; case 15; return ISD.SETTRUE;
    }
    fatal("bad fcmp predicate %", pred);
    return 0;
}

// An instruction's row, or a constant expression's (visit(CE->getOpcode(), *CE) runs the instruction visitors on
// ConstantExprs as Users).
sdb_row :: inline (v: Value_Id) -> *Inst_Row { if vkind(v) == .C_EXPR return cexpr(v); return inst(v); }
sdb_opc :: inline (v: Value_Id) -> Opcode { return sdb_row(v).op; }

sdb_ir_flags :: (i: Value_Id) -> u32 {
    f := sdb_row(i).flags;
    r: u32 = 0;
    op := sdb_opc(i);
    if op == .ADD || op == .SUB || op == .MUL || op == .SHL {
        if f & F_NUW r |= SDF_NUW;
        if f & F_NSW r |= SDF_NSW;
    }
    if (op == .UDIV || op == .SDIV || op == .LSHR || op == .ASHR) && (f & F_EXACT) r |= SDF_EXACT;
    if op == .OR && (f & F_EXACT) r |= SDF_DISJOINT;
    fmf := (f >> FMF_SHIFT) & FMF_ALL;
    if fmf & FMF_NNAN r |= SDF_NNAN;
    if fmf & FMF_NINF r |= SDF_NINF;
    if fmf & FMF_NSZ r |= SDF_NSZ;
    if fmf & FMF_ARCP r |= SDF_ARCP;
    if fmf & FMF_CONTRACT r |= SDF_CONTRACT;
    if fmf & FMF_AFN r |= SDF_AFN;
    if fmf & FMF_REASSOC r |= SDF_REASSOC;
    return r;
}

sdb_visit_binary :: (b: *Sd_Builder, i: Value_Id, opc: u32) {
    o1 := sdb_get_value(b, op(i, 0));
    o2 := sdb_get_value(b, op(i, 1));
    sdb_cur_loc(b);
    tmp: [2] SDValue; tmp[0] = o1; tmp[1] = o2;
    sdb_set_value(b, i, sd_get_node_flags(*b.dag, opc, sd_vt(*b.dag, o1), tmp, sdb_ir_flags(i)));
}

sdb_visit_shift :: (b: *Sd_Builder, i: Value_Id, opc: u32) {
    dag := *b.dag;
    o1 := sdb_get_value(b, op(i, 0));
    o2 := sdb_get_value(b, op(i, 1));
    sdb_cur_loc(b);
    // X86TargetLowering::getScalarShiftAmountTy = i8
    if !mvt_is_vector(sd_vt(dag, o1)) {   // getShiftAmountTy: vector shifts use the LHS type
        shift_ty := MVT.i8;
        if mvt_size_in_bits(shift_ty) < sd_log2_ceil(mvt_size_in_bits(sd_vt(dag, o1))) shift_ty = .i32;
        if sd_vt(dag, o2) != shift_ty o2 = sd_get_zext_or_trunc(dag, o2, shift_ty);
    }
    tmp: [2] SDValue; tmp[0] = o1; tmp[1] = o2;
    sdb_set_value(b, i, sd_get_node_flags(dag, opc, sd_vt(dag, o1), tmp, sdb_ir_flags(i)));
}
sd_log2_ceil :: (x: u32) -> u32 { r: u32 = 0; while (cast(u64) 1 << r) < x r += 1; return r; }

sdb_visit_icmp :: (b: *Sd_Builder, i: Value_Id) {
    o1 := sdb_get_value(b, op(i, 0));
    o2 := sdb_get_value(b, op(i, 1));
    sdb_cur_loc(b);
    cc := sd_icmp_cond_code(sdb_row(i).pred);
    flags: u32 = 0;
    if sdb_row(i).flags & F_EXACT flags |= SDF_SAMESIGN;
    sdb_set_value(b, i, sd_get_setcc(*b.dag, sd_value_type(vtype(i)), o1, o2, cc, flags));
}
sdb_visit_fcmp :: (b: *Sd_Builder, i: Value_Id) {
    o1 := sdb_get_value(b, op(i, 0));
    o2 := sdb_get_value(b, op(i, 1));
    sdb_cur_loc(b);
    cc := sd_fcmp_cond_code(sdb_row(i).pred);
    sdb_set_value(b, i, sd_get_setcc(*b.dag, sd_value_type(vtype(i)), o1, o2, cc, sdb_ir_flags(i)));
}

sdb_visit_cast :: (b: *Sd_Builder, i: Value_Id) {
    dag := *b.dag;
    n := sdb_get_value(b, op(i, 0));
    sdb_cur_loc(b);
    dvt := sd_value_type(vtype(i));
    opc: u32;
    if sdb_opc(i) == {
        case .TRUNC; opc = ISD.TRUNCATE;
        case .ZEXT;
            flags: u32 = 0;
            if sdb_row(i).flags & F_EXACT flags = SDF_NONNEG;
            tmp: [1] SDValue; tmp[0] = n;
            sdb_set_value(b, i, sd_get_node_flags(dag, ISD.ZERO_EXTEND, dvt, tmp, flags));
            return;
        case .SEXT; opc = ISD.SIGN_EXTEND;
        case .FPTRUNC;
            sdb_set_value(b, i, sd_get_node(dag, ISD.FP_ROUND, dvt, n, sd_get_int_ptr_constant(dag, 0, true)));
            return;
        case .FPEXT; opc = ISD.FP_EXTEND;
        case .FPTOUI; opc = ISD.FP_TO_UINT;
        case .FPTOSI; opc = ISD.FP_TO_SINT;
        case .UITOFP;
            // visitUIToFP: the nneg flag and the fast-math flags
            flags := sdb_ir_flags(i);
            if sdb_row(i).flags & F_EXACT flags |= SDF_NONNEG;
            tmp: [1] SDValue; tmp[0] = n;
            sdb_set_value(b, i, sd_get_node_flags(dag, ISD.UINT_TO_FP, dvt, tmp, flags));
            return;
        case .SITOFP; opc = ISD.SINT_TO_FP;
        case .PTRTOINT; #through;
        case .PTRTOADDR; #through;
        case .INTTOPTR;
            sdb_set_value(b, i, sd_get_zext_or_trunc(dag, n, dvt));
            return;
        case .BITCAST;
            if dvt == sd_vt(dag, n) { sdb_set_value(b, i, n); return; }
            opc = ISD.BITCAST;
        case;
            fatal("unsupported cast % in the SelectionDAG builder", opcode_name(sdb_opc(i)));
    }
    sdb_set_value(b, i, sd_get_node(dag, opc, dvt, n));
}

// getMemBasePlusOffset(Base, Offset)
sdb_base_plus_offset :: (b: *Sd_Builder, base: SDValue, offset: s64, flags: u32 = 0) -> SDValue {
    dag := *b.dag;
    vt := sd_vt(dag, base);
    tmp: [2] SDValue; tmp[0] = base; tmp[1] = sd_get_constant(dag, cast,no_check(u64) offset, vt);
    return sd_get_node_flags(dag, ISD.ADD, vt, tmp, flags);
}

// visitGetElementPtr (scalar indices)
sdb_visit_gep :: (b: *Sd_Builder, i: Value_Id) {
    if type_kind(vtype(i)) == .VECTOR { sdb_visit_gep_vector(b, i); return; }   // vector GEPs (sd_vector.jai)
    dag := *b.dag;
    n := sdb_get_value(b, op(i, 0));
    sdb_cur_loc(b);
    ptr_vt := sd_vt(dag, n);
    ty := sdb_row(i).ty2;
    for k: 1..cast(s64) nops(i) - 1 {
        idx := op(i, cast(u32) k);
        if k > 1 && type_kind(ty) == .STRUCT {
            field := const_int_zext(idx);
            if field {
                off := dl_struct_offset(ty, cast(u32) field);
                n = sdb_base_plus_offset(b, n, cast(s64) off);
            }
            ty = ir.type_list[ir.types[ty].sub + cast(u32) field];
            continue;
        }
        elt_ty := ty;
        if k > 1 elt_ty = ir.type_list[ir.types[ty].sub];   // array element (vectors unsupported)
        if k > 1 && type_kind(ty) != .ARRAY fatal("unsupported: GEP through % in the SelectionDAG builder", type_kind(ty));
        esize := dl_type_alloc_size(elt_ty);
        ty = elt_ty;
        if vkind(idx) == .C_INT {
            c := const_int_sext(idx);
            if c == 0 continue;
            n = sdb_base_plus_offset(b, n, c * cast(s64) esize);
            continue;
        }
        idxn := sdb_get_value(b, idx);
        sdb_cur_loc(b);
        idxn = sd_get_sext_or_trunc(dag, idxn, ptr_vt);
        if esize != 1 {
            if (esize & (esize - 1)) == 0 {
                amt: u64 = 0; while (cast(u64) 1 << amt) < esize amt += 1;
                idxn = sd_get_node(dag, ISD.SHL, ptr_vt, idxn, sd_get_constant(dag, amt, .i8));
            } else {
                idxn = sd_get_node(dag, ISD.MUL, ptr_vt, idxn, sd_get_constant(dag, esize, ptr_vt));
            }
        }
        n = sd_get_node(dag, ISD.ADD, ptr_vt, n, idxn);
    }
    sdb_set_value(b, i, n);
}

sdb_mmo :: (b: *Sd_Builder, ptr: Value_Id, ty: Type_Id, align: u64, flags: u32) -> u32 {
    m: Sd_Mem_Operand;
    m.ptr = ptr;
    m.flags = flags;
    m.size = dl_type_store_size(ty);
    m.align = align;
    m.aa_tbaa = get_metadata(b.cur_inst, md_fixed("tbaa"));   // I.getAAMetadata() (tbaa part)
    return sd_new_mmo(*b.dag, m);
}

// SelectionDAGISel's BatchAA (AAResultsWrapperPass) for the function being selected. Unlike ms_codegen_aa it doesn't
// invalidate the function's IR analyses: isel holds the function's BranchProbabilityInfo.
sdb_cg_aa: Aa_Results;
sdb_cg_aa_serial: s64 = -1;
sdb_codegen_aa :: () -> *Aa_Results {
    if sdb_cg_aa_serial != mfn_serial() {
        sdb_cg_aa = aa_results_for(mfn.ir_func);
        sdb_cg_aa_serial = mfn_serial();
    }
    return *sdb_cg_aa;
}

sdb_visit_load :: (b: *Sd_Builder, i: Value_Id) {
    dag := *b.dag;
    if inst(i).ord1 != 0 { sdb_visit_atomic_load(b, i); return; }
    ptr := sdb_get_value(b, op(i, 0));
    sdb_cur_loc(b);
    volatile := (inst(i).flags & F_VOLATILE) != 0;
    root: SDValue;
    constant_memory := false;
    if volatile root = sdb_get_root(b);
    else if llc_opts.opt_level != 0 && aa_mod_ref_mask(aa_query_new(sdb_codegen_aa()), mloc_get(i)) == MR_NO {
        // Do not serialize (non-volatile) loads of constant memory with anything: BatchAA->pointsToConstantMemory
        // (no AA at -O0; jai_codegen, SelectionDAGBuilder.cpp visitLoad)
        root = dag.entry;
        constant_memory = true;
    } else root = dag.root;   // Do not serialize non-volatile loads against each other.
    // TargetLoweringBase::getLoadMemOperandFlags
    flags: u32 = SD_MMO_LOAD;
    if volatile flags |= SD_MMO_VOLATILE;
    if get_metadata(i, md_fixed("nontemporal")) != NONE flags |= SD_MMO_NONTEMPORAL;
    if get_metadata(i, md_fixed("invariant.load")) != NONE flags |= SD_MMO_INVARIANT;
    if llc_opts.opt_level != 0 {
        q: Simplify_Query; q.cxt = i; q.dt = null;
        if is_dereferenceable_and_aligned_pointer_ty(op(i, 0), vtype(i), inst(i).align, q) flags |= SD_MMO_DEREFERENCEABLE;
        else if get_metadata(i, md_fixed("dereferenceable")) != NONE flags |= SD_MMO_DEREFERENCEABLE;
    } else if get_metadata(i, md_fixed("dereferenceable")) != NONE flags |= SD_MMO_DEREFERENCEABLE;
    if constant_memory flags |= SD_MMO_INVARIANT;
    if sd_is_aggregate_type(vtype(i)) { sdb_visit_load_aggregate(b, i, flags, constant_memory); return; }   // sd_aggregates.jai
    vt := sd_value_type(vtype(i));
    mmo := sdb_mmo(b, op(i, 0), vtype(i), inst(i).align, flags);
    dag.mmos[mmo].ranges = get_metadata(i, md_fixed("range"));
    l := sd_get_load(dag, vt, root, ptr, mmo);
    chain := SDValue.{ l.node, 1 };
    if volatile dag.root = chain;
    else if !constant_memory array_add(*b.pending_loads, chain);
    sdb_set_value(b, i, l);
}

sdb_visit_store :: (b: *Sd_Builder, i: Value_Id) {
    dag := *b.dag;
    if inst(i).ord1 != 0 { sdb_visit_atomic_store(b, i); return; }
    src := sdb_get_value(b, op(i, 0));
    ptr := sdb_get_value(b, op(i, 1));
    root := sdb_get_root(b);
    sdb_cur_loc(b);
    // TargetLoweringBase::getStoreMemOperandFlags
    flags: u32 = SD_MMO_STORE;
    if inst(i).flags & F_VOLATILE flags |= SD_MMO_VOLATILE;
    if get_metadata(i, md_fixed("nontemporal")) != NONE flags |= SD_MMO_NONTEMPORAL;
    if sd_is_aggregate_type(vtype(op(i, 0))) { sdb_visit_store_aggregate(b, i, flags); return; }   // sd_aggregates.jai
    mmo := sdb_mmo(b, op(i, 1), vtype(op(i, 0)), inst(i).align, flags);
    st := sd_get_store(dag, root, src, ptr, mmo);
    dag.root = st;
}

sdb_visit_select :: (b: *Sd_Builder, i: Value_Id) {
    if sd_is_aggregate_type(vtype(i)) { sdb_visit_select_aggregate(b, i); return; }   // sd_aggregates.jai
    c := sdb_get_value(b, op(i, 0));
    t := sdb_get_value(b, op(i, 1));
    f := sdb_get_value(b, op(i, 2));
    sdb_cur_loc(b);
    tmp: [3] SDValue; tmp[0] = c; tmp[1] = t; tmp[2] = f;
    opc: u32 = ISD.SELECT;
    if is_vector_type(vtype(op(i, 0))) opc = ISD.VSELECT;   // visitSelect: a vector condition is a VSELECT
    sdb_set_value(b, i, sd_get_node_flags(*b.dag, opc, sd_vt(*b.dag, t), tmp, sdb_ir_flags(i)));
}

// visitUncondBr: at -O0 the branch is always emitted, else only when the successor is not the next block
sdb_visit_br :: (b: *Sd_Builder, i: Value_Id) {
    dag := *b.dag;
    succ := fli_get_mbb(b.fli, op(i, 0));
    fli_add_successor_unknown(b.fli, b.fli.mbb, succ);   // BrMBB->addSuccessor(Succ0MBB)
    if succ == fli_next_block(b.fli, b.fli.mbb) && llc_opts.opt_level != 0 return;
    chain := sdb_get_control_root(b);
    sdb_cur_loc(b);
    br := sd_get_node(dag, ISD.BR, .Other, chain, sd_get_basic_block(dag, succ));
    sdb_set_value(b, i, br);
    dag.root = br;
}

// visitIndirectBr: machine-CFG edges to the unique successors, then BRIND of the address
sdb_visit_indirect_br :: (b: *Sd_Builder, i: Value_Id) {
    dag := *b.dag;
    ibr_mbb := b.fli.mbb;
    done: [..] Value_Id; done.allocator = temp;
    for k: 0..cast(s64) num_successors(i) - 1 {
        bb := get_successor(i, cast(u32) k);
        if array_find(done, bb) continue;
        array_add(*done, bb);
        fli_add_successor(b.fli, ibr_mbb, fli_get_mbb(b.fli, bb));
    }
    addr := sdb_get_value(b, op(i, 0));
    chain := sdb_get_control_root(b);
    sdb_cur_loc(b);
    dag.root = sd_get_node(dag, ISD.BRIND, .Other, chain, addr);
}

// SwitchCG::CaseBlock
Sd_Case_Block :: struct {
    cc: u32;
    lhs: Value_Id;            // CmpLHS
    rhs: Value_Id;            // CmpRHS
    mhs: Value_Id = NONE;     // CmpMHS (ranges: Low <= MHS <= High)
    true_bb: u32;
    false_bb: u32;
    this_bb: u32;
    order: u32;               // SDLoc IROrder
    true_prob: u32 = BP_UNKNOWN;
    false_prob: u32 = BP_UNKNOWN;
}

// visitCondBr: and/or trees of conditions become a sequence of branches (FindMergedConditions); otherwise
// CaseBlock(SETEQ, Cond, true) -> visitSwitchCase
sdb_visit_condbr :: (b: *Sd_Builder, i: Value_Id) {
    br_mbb := b.fli.mbb;
    succ0 := fli_get_mbb(b.fli, op(i, 1));
    succ1 := fli_get_mbb(b.fli, op(i, 2));
    cond_val := op(i, 0);
    // If this is a series of conditions that are or'd or and'd together, emit this as a sequence of branches
    // instead of setcc's with and/or operations (X86 isJumpExpensive() is false).
    is_unpredictable := get_metadata(i, md_fixed("unpredictable")) != NONE;
    if vkind(cond_val) == .INST && has_one_use(cond_val) && !is_unpredictable {
        opcode, bop0, bop1 := sd_match_logical_and_or(cond_val);
        if opcode != 0 && !sdb_should_keep_jump_conditions_together(b, i, opcode, bop0, bop1) {
            sdb_find_merged_conditions(b, cond_val, succ0, succ1, br_mbb, br_mbb, opcode,
                                       fli_edge_probability(b.fli, br_mbb, succ0), fli_edge_probability(b.fli, br_mbb, succ1), false);
            // If the compares in later blocks need to use values not currently exported from this block,
            // export them now. This block should always be the first entry.
            assert(b.switch_cases[0].this_bb == br_mbb, "Unexpected lowering!");
            if sdb_should_emit_as_branches(b) {
                for k: 1..b.switch_cases.count - 1 {
                    sdb_export_from_current_block(b, b.switch_cases[k].lhs);
                    sdb_export_from_current_block(b, b.switch_cases[k].rhs);
                }
                // Emit the branch for this block.
                first := b.switch_cases[0];
                sdb_visit_switch_case(b, *first, br_mbb);
                array_ordered_remove_by_index(*b.switch_cases, 0);
                return;
            }
            // Okay, we decided not to do this, remove any inserted MBB's and clear SwitchCases.
            for k: 1..b.switch_cases.count - 1 fli_erase_mbb(b.fli, b.switch_cases[k].this_bb);
            b.switch_cases.count = 0;
        }
    }
    cb: Sd_Case_Block;
    cb.cc = ISD.SETEQ;
    cb.lhs = cond_val;
    cb.rhs = const_int(ir.t_i1, 1);
    cb.true_bb = succ0;
    cb.false_bb = succ1;
    cb.this_bb = br_mbb;
    cb.order = b.sdnode_order;
    sdb_visit_switch_case(b, *cb, br_mbb);
}

// m_LogicalAnd / m_LogicalOr on an i1 value: `and`/`or`, or `select a, b, false` / `select a, true, b`.
// Returns (Instruction::And = 1 / Or = 2 / 0, operand 0, operand 1).
SD_LOGICAL_AND :: 1;
SD_LOGICAL_OR :: 2;
sd_match_logical_and_or :: (v: Value_Id) -> (s32, Value_Id, Value_Id) {
    if vkind(v) != .INST || vtype(v) != ir.t_i1 return 0, NONE, NONE;
    o := inst_op(v);
    if o == .AND return SD_LOGICAL_AND, op(v, 0), op(v, 1);
    if o == .OR return SD_LOGICAL_OR, op(v, 0), op(v, 1);
    if o == .SELECT && vtype(op(v, 0)) == ir.t_i1 {
        t := op(v, 1); f := op(v, 2);
        is_c :: (x: Value_Id, val: u64) -> bool { return vkind(x) == .C_INT && vtype(x) == ir.t_i1 && const_int_zext(x) == val; }
        if is_c(f, 0) return SD_LOGICAL_AND, op(v, 0), t;
        if is_c(t, 1) return SD_LOGICAL_OR, op(v, 0), f;
    }
    return 0, NONE, NONE;
}

// m_OneUse(m_Not(m_Value(X))): xor X, -1 (either operand order)
sd_match_not :: (v: Value_Id) -> Value_Id {
    if vkind(v) != .INST || inst_op(v) != .XOR || !has_one_use(v) return NONE;
    all_ones :: (x: Value_Id) -> bool {
        if vkind(x) != .C_INT return false;
        bits := type_bits(vtype(x));
        if bits > 64 return false;
        return sd_trunc_to_bits(const_int_zext(x), cast(u32) bits) == sd_trunc_to_bits(0xFFFF_FFFF_FFFF_FFFF, cast(u32) bits);
    }
    if all_ones(op(v, 1)) return op(v, 0);
    if all_ones(op(v, 0)) return op(v, 1);
    return NONE;
}

sd_in_block :: (v: Value_Id, bb: Value_Id) -> bool { return vkind(v) != .INST || inst_block(v) == bb; }

// isExportableFromCurrentBlock
sdb_is_exportable_from_current_block :: (b: *Sd_Builder, v: Value_Id, from_bb: Value_Id) -> bool {
    if vkind(v) == .INST {
        if inst_block(v) == from_bb return true;
        return table_find_pointer(*b.fli.value_map, v) != null;   // isExportedInst
    }
    if vkind(v) == .ARGUMENT {
        if from_bb == fn_entry(b.fli.fn) return true;
        return table_find_pointer(*b.fli.value_map, v) != null;
    }
    return true;
}

// X86TargetLowering::getJumpConditionMergingParams + SelectionDAGBuilder::shouldKeepJumpConditionsTogether
// (BPI is null at -O0, so the likely/unlikely biases never apply there).
sdb_should_keep_jump_conditions_together :: (b: *Sd_Builder, br: Value_Id, opc: s32, lhs: Value_Id, rhs: Value_Id) -> bool {
    is_icmp_eq :: (v: Value_Id) -> bool { return vkind(v) == .INST && inst_op(v) == .ICMP && inst(v).pred == 32; }
    base_cost := 2;   // -x86-br-merging-base-cost (no CCMP)
    if opc == SD_LOGICAL_AND && is_icmp_eq(lhs) && is_icmp_eq(rhs) base_cost += 1;
    if opc == SD_LOGICAL_OR && is_icmp_eq(lhs) && is_icmp_eq(rhs) return false;   // {-1, -1, -1}
    LIKELY_BIAS :: 0;     // -x86-br-merging-likely-bias
    UNLIKELY_BIAS :: -1;  // -x86-br-merging-unlikely-bias
    cost_thresh := base_cost;
    // (LikelyBias || UnlikelyBias: BPI is consulted when the function has one)
    bpi := b.fli.bpi;
    if bpi {
        // See if we are either likely to get an early out or compute both lhs/rhs of the condition.
        if_false := op(br, 1);   // I.getSuccessor(0)
        if_true := op(br, 2);    // I.getSuccessor(1)
        likely := -1;
        if bpi_is_edge_hot(bpi, inst_block(br), if_true) likely = 1;
        else if bpi_is_edge_hot(bpi, inst_block(br), if_false) likely = 0;
        if likely >= 0 {
            if opc == (ifx likely == 1 then SD_LOGICAL_AND else SD_LOGICAL_OR) {
                // Its likely we will have to compute both lhs and rhs of condition
                cost_thresh += LIKELY_BIAS;
            } else {
                if UNLIKELY_BIAS < 0 return false;
                // Its likely we will get an early out.
                cost_thresh -= UNLIKELY_BIAS;
            }
        }
    }
    if cost_thresh <= 0 return false;
    // collectInstructionDeps (MapVector: insertion order)
    MAX_RECURSION_DEPTH :: 6;   // SelectionDAG::MaxRecursionDepth
    collect :: (deps: *[..] Value_Id, v: Value_Id, necessary: [] Value_Id, depth: s64) -> bool {
        if depth >= MAX_RECURSION_DEPTH return false;
        if vkind(v) != .INST return true;
        if array_find(necessary, v) return true;
        if array_find(deps.*, v) return true;
        array_add(deps, v);
        for k: 0..cast(s64) nops(v) - 1 if !collect(deps, op(v, cast(u32) k), necessary, depth + 1) return false;
        return true;
    }
    lhs_deps: [..] Value_Id; lhs_deps.allocator = temp;
    rhs_deps: [..] Value_Id; rhs_deps.allocator = temp;
    collect(*lhs_deps, lhs, .[], 0);
    if !collect(*rhs_deps, rhs, lhs_deps, 0) return false;
    if vkind(rhs) == .INST && !array_find(lhs_deps, rhs) && !array_find(rhs_deps, rhs) array_add(*rhs_deps, rhs);
    br_cond := op(br, 0);
    should_count :: (ins: Value_Id, rhs_deps: [] Value_Id, br_cond: Value_Id) -> bool {
        u := ir.v_first_use[ins];
        while u != NONE {
            user := ir.u_user[u];
            if vkind(user) == .INST && user != br_cond && !array_find(rhs_deps, user) return false;
            u = ir.u_next[u];
        }
        return true;
    }
    for 0..MAX_RECURSION_DEPTH - 1 {
        drop := -1;
        for rhs_deps if !should_count(it, rhs_deps, br_cond) { drop = it_index; break; }
        if drop < 0 break;
        array_ordered_remove_by_index(*rhs_deps, drop);
    }
    t := tti_get(b.fli.fn);
    cost_of_including := COST_ZERO;
    for rhs_deps {
        cost_of_including = cost_of_including + tti_instruction_cost(t, it, TCK_LATENCY);
        if cost_of_including > C(cost_thresh) return false;
    }
    return true;
}

// FindMergedConditions
sdb_find_merged_conditions :: (b: *Sd_Builder, cond: Value_Id, tbb: u32, fbb: u32, cur_bb: u32, switch_bb: u32, opc: s32, tprob: u32, fprob: u32, invert_in: bool) {
    invert := invert_in;
    cur_ir := fli_mbb_ir_block(b.fli, cur_bb);
    // Skip over not part of the tree and remember to invert op and operands at next level.
    not_cond := sd_match_not(cond);
    if not_cond != NONE && sd_in_block(not_cond, cur_ir) {
        sdb_find_merged_conditions(b, not_cond, tbb, fbb, cur_bb, switch_bb, opc, tprob, fprob, !invert);
        return;
    }
    bopc: s32 = 0;
    bop0, bop1: Value_Id = NONE, NONE;
    if vkind(cond) == .INST {
        bopc, bop0, bop1 = sd_match_logical_and_or(cond);
        if invert {
            if bopc == SD_LOGICAL_AND bopc = SD_LOGICAL_OR;
            else if bopc == SD_LOGICAL_OR bopc = SD_LOGICAL_AND;
        }
    }
    // If this node is not part of the or/and tree, emit it as a branch.
    in_tree := bopc != 0 && bopc == opc && has_one_use(cond);
    if !in_tree || inst_block(cond) != cur_ir || !sd_in_block(bop0, cur_ir) || !sd_in_block(bop1, cur_ir) {
        sdb_emit_branch_for_merged_condition(b, cond, tbb, fbb, cur_bb, switch_bb, tprob, fprob, invert);
        return;
    }
    // Create TmpBB after CurBB.
    tmp_bb := fli_insert_new_mbb(b.fli, cur_ir, fli_next_block(b.fli, cur_bb));
    if opc == SD_LOGICAL_OR {
        // BB1: jmp_if_X TBB; jmp TmpBB.  TmpBB: jmp_if_Y TBB; jmp FBB
        // BB1's probabilities are A/2 and A/2+B, TmpBB's A/(1+B) and 2B/(1+B).
        new_true := tprob / 2;
        new_false := bp_add(tprob / 2, fprob);
        sdb_find_merged_conditions(b, bop0, tbb, tmp_bb, cur_bb, switch_bb, opc, new_true, new_false, invert);
        probs: [2] u32; probs[0] = tprob / 2; probs[1] = fprob;
        bp_normalize(probs);
        sdb_find_merged_conditions(b, bop1, tbb, fbb, tmp_bb, switch_bb, opc, probs[0], probs[1], invert);
    } else {
        // BB1: jmp_if_X TmpBB; jmp FBB.  TmpBB: jmp_if_Y TBB; jmp FBB
        // BB1's probabilities are A+B/2 and B/2, TmpBB's 2A/(1+A) and B/(1+A).
        new_true := bp_add(tprob, fprob / 2);
        new_false := fprob / 2;
        sdb_find_merged_conditions(b, bop0, tmp_bb, fbb, cur_bb, switch_bb, opc, new_true, new_false, invert);
        probs: [2] u32; probs[0] = tprob; probs[1] = fprob / 2;
        bp_normalize(probs);
        sdb_find_merged_conditions(b, bop1, tbb, fbb, tmp_bb, switch_bb, opc, probs[0], probs[1], invert);
    }
}

// EmitBranchForMergedCondition: a compare leaf merges into the CaseBlock; anything else is tested against true
sdb_emit_branch_for_merged_condition :: (b: *Sd_Builder, cond: Value_Id, tbb: u32, fbb: u32, cur_bb: u32, switch_bb: u32, tprob: u32, fprob: u32, invert: bool) {
    bb := fli_mbb_ir_block(b.fli, cur_bb);
    cb: Sd_Case_Block;
    cb.true_bb = tbb; cb.false_bb = fbb; cb.this_bb = cur_bb; cb.order = b.sdnode_order;
    cb.true_prob = tprob; cb.false_prob = fprob;
    if vkind(cond) == .INST && (inst_op(cond) == .ICMP || inst_op(cond) == .FCMP) {
        if cur_bb == switch_bb ||
           (sdb_is_exportable_from_current_block(b, op(cond, 0), bb) && sdb_is_exportable_from_current_block(b, op(cond, 1), bb)) {
            pred := inst(cond).pred;
            if inst_op(cond) == .ICMP {
                if invert pred = icmp_inverse(pred);
                cb.cc = sd_icmp_cond_code(pred);
            } else {
                if invert pred = pred ^ 15;   // FCmpInst::getInversePredicate
                cb.cc = sd_fcmp_cond_code(pred);
                // (hasNoNaNs / isKnownNeverNaN -> getFCmpCodeWithoutNaN: only the flag is checked; the NaN-aware code
                //  is equivalent for operands that can't be NaN)
                fmf := (inst(cond).flags >> FMF_SHIFT) & FMF_ALL;
                if fmf & FMF_NNAN cb.cc = sd_fcmp_code_without_nan(cb.cc);
            }
            cb.lhs = op(cond, 0); cb.rhs = op(cond, 1);
            array_add(*b.switch_cases, cb);
            return;
        }
    }
    cb.cc = ifx invert then cast(u32) ISD.SETNE else ISD.SETEQ;
    cb.lhs = cond;
    cb.rhs = const_int(ir.t_i1, 1);
    array_add(*b.switch_cases, cb);
}

// ISD::getFCmpCodeWithoutNaN
sd_fcmp_code_without_nan :: (cc: u32) -> u32 {
    if cc == {
        case ISD.SETOEQ; #through; case ISD.SETUEQ; return ISD.SETEQ;
        case ISD.SETONE; #through; case ISD.SETUNE; return ISD.SETNE;
        case ISD.SETOLT; #through; case ISD.SETULT; return ISD.SETLT;
        case ISD.SETOLE; #through; case ISD.SETULE; return ISD.SETLE;
        case ISD.SETOGT; #through; case ISD.SETUGT; return ISD.SETGT;
        case ISD.SETOGE; #through; case ISD.SETUGE; return ISD.SETGE;
    }
    return cc;
}

// ShouldEmitAsBranches
sdb_should_emit_as_branches :: (b: *Sd_Builder) -> bool {
    cases := b.switch_cases;
    if cases.count != 2 return true;
    // If this is two comparisons of the same values or'd or and'd together, they will get folded into a single
    // comparison, so don't emit two blocks.
    if (cases[0].lhs == cases[1].lhs && cases[0].rhs == cases[1].rhs) || (cases[0].rhs == cases[1].lhs && cases[0].lhs == cases[1].rhs)
        return false;
    // Handle: (X != null) | (Y != null) --> (X|Y) != 0 and (X == null) & (Y == null) --> (X|Y) == 0
    r := cases[0].rhs;
    if r == cases[1].rhs && cases[0].cc == cases[1].cc && sd_is_null_constant_value(r) {
        if cases[0].cc == ISD.SETEQ && cases[0].true_bb == cases[1].this_bb return false;
        if cases[0].cc == ISD.SETNE && cases[0].false_bb == cases[1].this_bb return false;
    }
    return true;
}

// isa<Constant>(V) && cast<Constant>(V)->isNullValue()
sd_is_null_constant_value :: (v: Value_Id) -> bool {
    k := vkind(v);
    if k == .C_NULL || k == .C_ZERO return true;
    if k == .C_INT {
        bits := type_bits(vtype(v));
        if bits > 64 return const_int_zext(v) == 0 && ir.words[ir.v_aux[v] + 1] == 0;
        return sd_trunc_to_bits(const_int_zext(v), cast(u32) bits) == 0;
    }
    return false;
}

// visitSwitchCase(CB, SwitchBB)
sdb_visit_switch_case :: (b: *Sd_Builder, cb: *Sd_Case_Block, switch_bb: u32) {
    dag := *b.dag;
    cond_lhs := sdb_get_value(b, cb.lhs);
    dag.cur_order = cb.order;
    if cb.cc == ISD.SETTRUE {
        fli_add_successor(b.fli, switch_bb, cb.true_bb, cb.true_prob);
        fli_normalize_succ_probs(b.fli, switch_bb);
        if cb.true_bb != fli_next_block(b.fli, switch_bb) {
            chain := sdb_get_control_root(b);
            dag.cur_order = cb.order;
            dag.root = sd_get_node(dag, ISD.BR, .Other, chain, sd_get_basic_block(dag, cb.true_bb));
        }
        return;
    }
    cond: SDValue;
    if cb.mhs == NONE {
        is_true := vkind(cb.rhs) == .C_INT && vtype(cb.rhs) == ir.t_i1 && const_int_zext(cb.rhs) == 1;
        is_false := vkind(cb.rhs) == .C_INT && vtype(cb.rhs) == ir.t_i1 && const_int_zext(cb.rhs) == 0;
        if is_true && cb.cc == ISD.SETEQ cond = cond_lhs;
        else if is_false && cb.cc == ISD.SETEQ {
            vt := sd_vt(dag, cond_lhs);
            cond = sd_get_node(dag, ISD.XOR, vt, cond_lhs, sd_get_constant(dag, 1, vt));
        } else {
            cond_rhs := sdb_get_value(b, cb.rhs);
            dag.cur_order = cb.order;
            // (getPtrExtOrTrunc to the memory VT: a no-op on x86-64)
            cond = sd_get_setcc(dag, .i1, cond_lhs, cond_rhs, cb.cc);
        }
    } else {
        assert(cb.cc == ISD.SETLE, "Can handle only LE ranges now");
        cmp_op := sdb_get_value(b, cb.mhs);
        dag.cur_order = cb.order;
        vt := sd_vt(dag, cmp_op);
        bits := mvt_size_in_bits(vt);
        low := const_int_zext(cb.lhs); high := const_int_zext(cb.rhs);
        if bits > 64 fatal("unsupported: switch on integers wider than 64 bits");
        min_signed := sd_trunc_to_bits((cast(u64) 1) << (bits - 1), bits);
        if low == min_signed {
            cond = sd_get_setcc(dag, .i1, cmp_op, sd_get_constant(dag, high, vt), ISD.SETLE);
        } else {
            sub := sd_get_node(dag, ISD.SUB, vt, cmp_op, sd_get_constant(dag, low, vt));
            cond = sd_get_setcc(dag, .i1, sub, sd_get_constant(dag, high - low, vt), ISD.SETULE);
        }
    }
    // addSuccessorWithProb(SwitchBB, CB.TrueBB); if (CB.TrueBB != CB.FalseBB) addSuccessorWithProb(SwitchBB, CB.FalseBB)
    fli_add_successor(b.fli, switch_bb, cb.true_bb, cb.true_prob);
    if cb.true_bb != cb.false_bb fli_add_successor(b.fli, switch_bb, cb.false_bb, cb.false_prob);
    fli_normalize_succ_probs(b.fli, switch_bb);
    true_bb := cb.true_bb; false_bb := cb.false_bb;
    // If the lhs block is the next block, invert the condition so that we can fall through to the lhs instead of
    // the rhs block.
    if true_bb == fli_next_block(b.fli, switch_bb) {
        t := true_bb; true_bb = false_bb; false_bb = t;
        cvt := sd_vt(dag, cond);
        cond = sd_get_node(dag, ISD.XOR, cvt, cond, sd_get_constant(dag, 1, cvt));
    }
    chain := sdb_get_control_root(b);
    dag.cur_order = cb.order;
    brcond := sd_get_node(dag, ISD.BRCOND, .Other, chain, cond, sd_get_basic_block(dag, true_bb));
    if b.cur_inst != NONE sdb_set_value(b, b.cur_inst, brcond);
    br := sd_get_node(dag, ISD.BR, .Other, brcond, sd_get_basic_block(dag, false_bb));
    dag.root = br;
}

// ExportFromCurrentBlock(V)
sdb_export_from_current_block :: (b: *Sd_Builder, v: Value_Id) {
    if vkind(v) != .INST && vkind(v) != .ARGUMENT return;
    if table_find_pointer(*b.fli.value_map, v) return;   // FuncInfo.isExportedInst(V)
    reg := fli_initialize_reg_for_value(b.fli, v);
    sdb_copy_value_to_virtual_register(b, v, reg);
}

// SwitchCG::CaseCluster: CC_Range or CC_JumpTable (no bit tests at -O0)
Sd_Case_Cluster :: struct { low: Value_Id; high: Value_Id; mbb: u32; is_jt: bool; jt_index: s64; prob: u32; is_bt: bool; bt_index: s64; }

// SwitchCG::BitTestCase / BitTestBlock
Sd_Bt_Case :: struct { mask: u64; this_bb: u32; target_bb: u32; extra_prob: u32; }
Sd_Bt_Block :: struct {
    first: u64;                 // LowBound
    range: u64;                 // CmpRange
    svalue: Value_Id;
    reg: u32;
    reg_vt: MVT;
    emitted: bool;
    contiguous_range: bool;
    parent: u32;
    default_mbb: u32;
    cases: [..] Sd_Bt_Case;
    prob: u32;
    default_prob: u32;
    fallthrough_unreachable: bool;
    order: u32;
}

// SwitchCG::JumpTableHeader + SwitchCG::JumpTable
Sd_Jt_Case :: struct {
    first, last: u64;          // JTH.First / JTH.Last (case values, zero-extended from the condition width)
    svalue: Value_Id;          // the switch condition
    header_bb: u32;
    emitted: bool;
    fallthrough_unreachable: bool;
    reg: u32;                  // JT.Reg: the index vreg (set by the header)
    jti: s32;
    mbb: u32;                  // the block that loads from the table and jumps
    default_mbb: u32;          // JT.Default: where the range check goes
    order: u32;                // JT.SL
}

// SwitchLowering::findJumpTables: the whole range as one table if suitable; at -O1+ also the Kannan &
// Proebsting partitioning into dense ranges (MinPartitions / LastElement / PartitionsScore).
sdb_find_jump_tables :: (b: *Sd_Builder, clusters: *[..] Sd_Case_Cluster, si: Value_Id, default_mbb: u32) {
    f := b.fli.fn;
    // areJTsAllowed: "no-jump-tables", BR_JT or BRIND legal/custom (BRIND is legal on x86)
    if fn_str_attr_bool(f, "no-jump-tables") return;
    MIN_JUMP_TABLE_ENTRIES :: 4;   // -min-jump-table-entries
    SMALL_NUMBER_OF_ENTRIES :: MIN_JUMP_TABLE_ENTRIES / 2;
    n := clusters.count;
    if n < 2 || n < MIN_JUMP_TABLE_ENTRIES return;
    bits := cast(u32) type_bits(vtype(clusters.*[0].low));
    if bits > 64 return;   // wider switches keep the comparison chain (APInt values not ported)
    total_cases: [..] u64; total_cases.allocator = temp;
    for clusters.* {
        t := sd_trunc_to_bits(const_int_zext(it.high) - const_int_zext(it.low), bits) + 1;
        if it_index != 0 t += total_cases[it_index - 1];
        array_add(*total_cases, t);
    }
    range_of :: (cl: [] Sd_Case_Cluster, first: s64, last: s64, bits: u32) -> u64 {
        r := sd_trunc_to_bits(const_int_zext(cl[last].high) - const_int_zext(cl[first].low), bits);
        lim: u64 = 184_467_440_737_095_516;   // (UINT64_MAX - 1) / 100 (a literal: the expression folds as signed)
        if r > lim r = lim;
        return r + 1;
    }
    num_cases_of :: (tc: [] u64, first: s64, last: s64) -> u64 { if first == 0 return tc[last]; return tc[last] - tc[first - 1]; }
    // isSuitableForJumpTable (shouldOptimizeForSize: the function's optsize/minsize; no PSI/BFI)
    opt_for_size := fn_has_fn_attr(f, .OptimizeForSize) || fn_has_fn_attr(f, .MinSize);
    suitable :: (num_cases: u64, range: u64, opt_for_size: bool) -> bool {
        min_density: u64 = ifx opt_for_size then cast(u64) 40 else 10;
        return (opt_for_size || range <= 0xFFFF_FFFF) && num_cases * 100 >= range * min_density;
    }
    // Cheap case: the whole range may be suitable for jump table.
    if suitable(num_cases_of(total_cases, 0, n - 1), range_of(clusters.*, 0, n - 1, bits), opt_for_size) {
        ok, jt := sdb_build_jump_table(b, clusters.*, 0, n - 1, si, default_mbb);
        if ok { clusters.*[0] = jt; clusters.count = 1; return; }
    }
    // The algorithm below is not suitable for -O0.
    if llc_opts.opt_level == 0 return;
    min_partitions: [..] u32; min_partitions.allocator = temp; array_resize(*min_partitions, n);
    last_element: [..] s64; last_element.allocator = temp; array_resize(*last_element, n);
    score: [..] u32; score.allocator = temp; array_resize(*score, n);
    NO_TABLE :: 0; TABLE :: 1; FEW_CASES :: 1; SINGLE_CASE :: 2;
    min_partitions[n - 1] = 1; last_element[n - 1] = n - 1; score[n - 1] = SINGLE_CASE;
    i := n - 2;
    while i >= 0 {
        min_partitions[i] = min_partitions[i + 1] + 1;
        last_element[i] = i;
        score[i] = score[i + 1] + SINGLE_CASE;
        j := n - 1;
        while j > i {
            if suitable(num_cases_of(total_cases, i, j), range_of(clusters.*, i, j, bits), opt_for_size) {
                np: u32 = 1;
                sc: u32 = 0;
                if j != n - 1 { np += min_partitions[j + 1]; sc = score[j + 1]; }
                ne := j - i + 1;
                if ne == 1 sc += SINGLE_CASE;
                else if ne <= SMALL_NUMBER_OF_ENTRIES sc += FEW_CASES;
                else if ne >= MIN_JUMP_TABLE_ENTRIES sc += TABLE;
                if np < min_partitions[i] || (np == min_partitions[i] && sc > score[i]) {
                    min_partitions[i] = np; last_element[i] = j; score[i] = sc;
                }
            }
            j -= 1;
        }
        i -= 1;
    }
    // Iterate over the partitions, replacing some with jump tables in-place.
    out: [..] Sd_Case_Cluster; out.allocator = temp;
    first := 0;
    while first < n {
        last := last_element[first];
        if last - first + 1 >= MIN_JUMP_TABLE_ENTRIES {
            ok, jt := sdb_build_jump_table(b, clusters.*, first, last, si, default_mbb);
            if ok { array_add(*out, jt); first = last + 1; continue; }
        }
        for k: first..last array_add(*out, clusters.*[k]);
        first = last + 1;
    }
    clusters.count = 0;
    for out array_add(clusters, it);
}

// SwitchLowering::buildJumpTable(Clusters, First, Last): false when the range is suitable for bit tests
sdb_build_jump_table :: (b: *Sd_Builder, clusters: [] Sd_Case_Cluster, first: s64, last: s64, si: Value_Id, default_mbb: u32) -> (bool, Sd_Case_Cluster) {
    bits := cast(u32) type_bits(vtype(clusters[first].low));
    table: [..] u32; table.allocator = temp;
    Dest :: struct { bb: Value_Id; cmps: u32; }
    dests: [..] Dest; dests.allocator = temp;
    prob: u32 = 0;
    // JTProbs: zero for every cluster destination (a destination only reached through gaps, the default, gets the
    // default-constructed, unknown, probability)
    Jt_Prob :: struct { mbb: u32; prob: u32; }
    jt_probs: [..] Jt_Prob; jt_probs.allocator = temp;
    // (hash indexes over jt_probs / dests: linear lookups were quadratic in the number of destinations)
    jt_prob_index: Table(u32, s64); jt_prob_index.allocator = temp;
    dest_index: Table(Value_Id, s64); dest_index.allocator = temp;
    for i: first..last {
        slot, added := find_or_add(*jt_prob_index, clusters[i].mbb);
        if added { slot.* = jt_probs.count; array_add(*jt_probs, .{clusters[i].mbb, 0}); }
    }
    for i: first..last {
        cl := clusters[i];
        prob = bp_add(prob, cl.prob);
        { _, k := table_find(*jt_prob_index, cl.mbb); jt_probs[k].prob = bp_add(jt_probs[k].prob, cl.prob); }
        num_cmp: u32 = ifx cl.low == cl.high then cast(u32) 1 else 2;
        bb := mbb(cl.mbb).ir_block;
        dslot, dadded := find_or_add(*dest_index, bb);
        if dadded { dslot.* = dests.count; array_add(*dests, .{bb, num_cmp}); }
        else dests[dslot.*].cmps += num_cmp;
        if i != first {
            gap := sd_trunc_to_bits(const_int_zext(cl.low) - const_int_zext(clusters[i - 1].high), bits) - 1;
            for 1..gap array_add(*table, default_mbb);
        }
        size := sd_trunc_to_bits(const_int_zext(cl.high) - const_int_zext(cl.low), bits) + 1;
        for 1..size array_add(*table, cl.mbb);
    }
    // isSuitableForBitTests: such ranges are left to bit tests
    if sd_trunc_to_bits(const_int_zext(clusters[last].high) - const_int_zext(clusters[first].low), bits) < 64 {
        num_dests := dests.count;
        num_cmps: u32 = 0; max_entry: u32 = 0;
        for dests { num_cmps += it.cmps; if it.cmps > max_entry max_entry = it.cmps; }
        MIN_BIT_TEST_CMPS :: 2;
        if max_entry >= MIN_BIT_TEST_CMPS &&
           ((num_dests == 1 && num_cmps >= 3) || (num_dests == 2 && num_cmps >= 5) || (num_dests == 3 && num_cmps >= 6))
            return false, .{};
    }
    // The MBB that will load from and jump through the table (created here, inserted by lowerWorkItem).
    jump_mbb := fli_create_detached_mbb(b.fli, inst_block(si));
    done: Table(u32, bool); done.allocator = temp;
    for succ: table {
        _, added := find_or_add(*done, succ);
        if !added continue;
        p: u32 = BP_UNKNOWN;
        found, k := table_find(*jt_prob_index, succ);
        if found p = jt_probs[k].prob;
        fli_add_successor(b.fli, jump_mbb, succ, p);
    }
    fli_normalize_succ_probs(b.fli, jump_mbb);
    jt: Sd_Jt_Case;
    jt.jti = fli_create_jump_table(b.fli, table);
    jt.mbb = jump_mbb;
    jt.first = const_int_zext(clusters[first].low);
    jt.last = const_int_zext(clusters[last].high);
    jt.svalue = op(si, 0);
    jt.order = b.sdnode_order;
    array_add(*b.jt_cases, jt);
    c: Sd_Case_Cluster;
    c.low = clusters[first].low; c.high = clusters[last].high; c.is_jt = true; c.jt_index = b.jt_cases.count - 1;
    c.prob = prob;
    return true, c;
}

// SwitchLowering::findBitTestClusters (-O1+): partition into word-sized ranges with at most 3 destinations
sdb_find_bit_test_clusters :: (b: *Sd_Builder, clusters: *[..] Sd_Case_Cluster, si: Value_Id) {
    if llc_opts.opt_level == 0 return;   // The algorithm below is not suitable for -O0.
    // (SHL is legal on the pointer type)
    BIT_WIDTH :: 64;
    n := clusters.count;
    if n == 0 return;
    bits := cast(u32) type_bits(vtype(clusters.*[0].low));
    if bits > 64 return;
    fits :: (lo: Value_Id, hi: Value_Id, bits: u32) -> bool { return sd_trunc_to_bits(const_int_zext(hi) - const_int_zext(lo), bits) < 64; }   // rangeFitsInWord
    min_partitions: [..] u32; min_partitions.allocator = temp; array_resize(*min_partitions, n);
    last_element: [..] s64; last_element.allocator = temp; array_resize(*last_element, n);
    min_partitions[n - 1] = 1; last_element[n - 1] = n - 1;
    i := n - 2;
    while i >= 0 {
        min_partitions[i] = min_partitions[i + 1] + 1;
        last_element[i] = i;
        j := min(n - 1, i + BIT_WIDTH - 1);
        while j > i {
            defer j -= 1;
            if !fits(clusters.*[i].low, clusters.*[j].high, bits) continue;
            ranges_only := true;
            dests: [..] u32; dests.allocator = temp;
            for k: i..j {
                if clusters.*[k].is_jt || clusters.*[k].is_bt { ranges_only = false; break; }
                if !array_find(dests, clusters.*[k].mbb) array_add(*dests, clusters.*[k].mbb);
            }
            if !ranges_only || dests.count > 3 break;
            np: u32 = 1;
            if j != n - 1 np += min_partitions[j + 1];
            if np < min_partitions[i] { min_partitions[i] = np; last_element[i] = j; }
        }
        i -= 1;
    }
    out: [..] Sd_Case_Cluster; out.allocator = temp;
    first := 0;
    while first < n {
        last := last_element[first];
        ok, bt := sdb_build_bit_tests(b, clusters.*, first, last, si);
        if ok array_add(*out, bt);
        else for k: first..last array_add(*out, clusters.*[k]);
        first = last + 1;
    }
    clusters.count = 0;
    for out array_add(clusters, it);
}

// SwitchLowering::buildBitTests
sdb_build_bit_tests :: (b: *Sd_Builder, clusters: [] Sd_Case_Cluster, first: s64, last: s64, si: Value_Id) -> (bool, Sd_Case_Cluster) {
    if first == last return false, .{};
    for k: first..last if clusters[k].is_jt || clusters[k].is_bt return false, .{};
    bits := cast(u32) type_bits(vtype(clusters[first].low));
    Dest :: struct { bb: Value_Id; cmps: u32; }
    dests: [..] Dest; dests.allocator = temp;
    for k: first..last {
        cl := clusters[k];
        num_cmp: u32 = ifx cl.low == cl.high then cast(u32) 1 else 2;
        bb := mbb(cl.mbb).ir_block;
        found := false;
        for * dests if it.bb == bb { it.cmps += num_cmp; found = true; break; }
        if !found array_add(*dests, .{bb, num_cmp});
    }
    low := const_int_zext(clusters[first].low);
    high := const_int_zext(clusters[last].high);
    // isSuitableForBitTests
    if sd_trunc_to_bits(high - low, bits) >= 64 return false, .{};
    {
        num_dests := dests.count; num_cmps: u32 = 0; max_entry: u32 = 0;
        for dests { num_cmps += it.cmps; if it.cmps > max_entry max_entry = it.cmps; }
        MIN_BIT_TEST_CMPS :: 2;
        if max_entry < MIN_BIT_TEST_CMPS return false, .{};
        if !((num_dests == 1 && num_cmps >= 3) || (num_dests == 2 && num_cmps >= 5) || (num_dests == 3 && num_cmps >= 6)) return false, .{};
    }
    BIT_WIDTH :: 64;
    contiguous := true;
    for k: first + 1..last
        if const_int_zext(clusters[k].low) != sd_trunc_to_bits(const_int_zext(clusters[k - 1].high) + 1, bits) { contiguous = false; break; }
    low_s := sd_sext_bits(low, bits); high_s := sd_sext_bits(high, bits);
    low_bound, cmp_range: u64;
    if low_s > 0 && high_s < BIT_WIDTH {
        // all the case values fit in a word without subtracting minValue
        low_bound = 0; cmp_range = high; contiguous = false;
    } else {
        low_bound = low; cmp_range = sd_trunc_to_bits(high - low, bits);
    }
    Case_Bits :: struct { mask: u64; bb: u32; bits: u32; extra_prob: u32; }
    cbv: [..] Case_Bits; cbv.allocator = temp;
    total_prob: u32 = 0;
    for k: first..last {
        cl := clusters[k];
        j := 0;
        while j < cbv.count && cbv[j].bb != cl.mbb j += 1;
        if j == cbv.count array_add(*cbv, .{0, cl.mbb, 0, 0});
        lo := sd_trunc_to_bits(const_int_zext(cl.low) - low_bound, bits);
        hi := sd_trunc_to_bits(const_int_zext(cl.high) - low_bound, bits);
        all_ones: u64 = ~cast(u64) 0;
        cbv[j].mask |= (all_ones >> (63 - (hi - lo))) << lo;
        cbv[j].bits += cast(u32) (hi - lo + 1);
        cbv[j].extra_prob = bp_add(cbv[j].extra_prob, cl.prob);
        total_prob = bp_add(total_prob, cl.prob);
    }
    // Sort by probability first, number of bits second, bit mask third.
    before :: (a: Case_Bits, c: Case_Bits) -> bool {
        if a.extra_prob != c.extra_prob return a.extra_prob > c.extra_prob;
        if a.bits != c.bits return a.bits > c.bits;
        return a.mask < c.mask;
    }
    for x: 1..cbv.count - 1 {
        v := cbv[x]; y := x - 1;
        while y >= 0 && before(v, cbv[y]) { cbv[y + 1] = cbv[y]; y -= 1; }
        cbv[y + 1] = v;
    }
    btb: Sd_Bt_Block;
    btb.first = low_bound; btb.range = cmp_range; btb.svalue = op(si, 0);
    btb.reg_vt = .Other; btb.contiguous_range = contiguous; btb.prob = total_prob;
    btb.order = b.sdnode_order;
    for cbv array_add(*btb.cases, .{ mask = it.mask, this_bb = fli_create_detached_mbb(b.fli, inst_block(si)), target_bb = it.bb, extra_prob = it.extra_prob });
    array_add(*b.bt_cases, btb);
    c: Sd_Case_Cluster;
    c.low = clusters[first].low; c.high = clusters[last].high; c.is_bt = true; c.bt_index = b.bt_cases.count - 1; c.prob = total_prob;
    return true, c;
}

// visitBitTestHeader
sdb_visit_bit_test_header :: (b: *Sd_Builder, btb: *Sd_Bt_Block, switch_bb: u32) {
    dag := *b.dag;
    switch_op := sdb_get_value(b, btb.svalue);
    dag.cur_order = btb.order;
    vt := sd_vt(dag, switch_op);
    range_sub := sd_get_node(dag, ISD.SUB, vt, switch_op, sd_get_constant(dag, btb.first, vt));
    // Determine the type of the test operands.
    use_ptr := !xl_is_type_legal(dag.xl, vt);
    if !use_ptr for btb.cases {
        w := mvt_size_in_bits(vt);
        if w < 64 && (it.mask >> cast(u64) w) != 0 { use_ptr = true; break; }   // !isUIntN
    }
    sub := range_sub;
    if use_ptr { vt = xl_ptr_vt(dag); sub = sd_get_zext_or_trunc(dag, sub, vt); }
    btb.reg_vt = vt;
    btb.reg = fli_create_vreg(b.fli, vt);
    copy_to := sd_get_copy_to_reg(dag, sdb_get_control_root(b), btb.reg, sub);
    dag.cur_order = btb.order;
    m := btb.cases[0].this_bb;
    if !btb.fallthrough_unreachable fli_add_successor(b.fli, switch_bb, btb.default_mbb, btb.default_prob);
    fli_add_successor(b.fli, switch_bb, m, btb.prob);
    fli_normalize_succ_probs(b.fli, switch_bb);
    root := copy_to;
    if !btb.fallthrough_unreachable {
        rvt := sd_vt(dag, range_sub);
        cmp := sd_get_setcc(dag, xl_setcc_result_type(dag.xl, rvt), range_sub, sd_get_constant(dag, btb.range, rvt), ISD.SETUGT);
        root = sd_get_node(dag, ISD.BRCOND, .Other, root, cmp, sd_get_basic_block(dag, btb.default_mbb));
    }
    if m != fli_next_block(b.fli, switch_bb) root = sd_get_node(dag, ISD.BR, .Other, root, sd_get_basic_block(dag, m));
    dag.root = root;
}

// visitBitTestCase
sdb_visit_bit_test_case :: (b: *Sd_Builder, btb: *Sd_Bt_Block, next_mbb: u32, prob_to_next: u32, reg: u32, bt: *Sd_Bt_Case, switch_bb: u32) {
    dag := *b.dag;
    dag.cur_order = btb.order;
    vt := btb.reg_vt;
    shift_op := sd_get_copy_from_reg(dag, sdb_get_control_root(b), reg, vt);
    pop := 0; for 0..63 if (bt.mask >> cast(u64) it) & 1 pop += 1;
    ccvt := xl_setcc_result_type(dag.xl, vt);
    cmp: SDValue;
    if pop == 1 {
        tz: u64 = 0; while ((bt.mask >> tz) & 1) == 0 tz += 1;
        cmp = sd_get_setcc(dag, ccvt, shift_op, sd_get_constant(dag, tz, vt), ISD.SETEQ);
    } else if cast(u64) pop == btb.range {
        to: u64 = 0; while ((bt.mask >> to) & 1) == 1 to += 1;
        cmp = sd_get_setcc(dag, ccvt, shift_op, sd_get_constant(dag, to, vt), ISD.SETNE);
    } else {
        switch_val := sd_get_node(dag, ISD.SHL, vt, sd_get_constant(dag, 1, vt), shift_op);
        and_op := sd_get_node(dag, ISD.AND, vt, switch_val, sd_get_constant(dag, bt.mask, vt));
        cmp = sd_get_setcc(dag, ccvt, and_op, sd_get_constant(dag, 0, vt), ISD.SETNE);
    }
    // The branch probability from SwitchBB to B.TargetBB is B.ExtraProb, to NextMBB BranchProbToNext; they are
    // relative (weights), so normalize them.
    fli_add_successor(b.fli, switch_bb, bt.target_bb, bt.extra_prob);
    fli_add_successor(b.fli, switch_bb, next_mbb, prob_to_next);
    fli_normalize_succ_probs(b.fli, switch_bb);
    br := sd_get_node(dag, ISD.BRCOND, .Other, sdb_get_control_root(b), cmp, sd_get_basic_block(dag, bt.target_bb));
    if next_mbb != fli_next_block(b.fli, switch_bb) br = sd_get_node(dag, ISD.BR, .Other, br, sd_get_basic_block(dag, next_mbb));
    dag.root = br;
}

// FinishBasicBlock's bit-test part: header DAG (when not emitted with the switch block) and case DAGs
sdb_build_bit_test_header_dag :: (b: *Sd_Builder, idx: s64) {
    sdb_clear(b);
    btb := *b.bt_cases[idx];
    b.fli.mbb = btb.parent;
    sdb_visit_bit_test_header(b, btb, btb.parent);
    btb.emitted = true;
    b.dag.root = sdb_get_root(b);
}
sdb_build_bit_test_case_dag :: (b: *Sd_Builder, idx: s64, j: s64, next_mbb: u32, unhandled_prob: u32) {
    sdb_clear(b);
    btb := *b.bt_cases[idx];
    b.fli.mbb = btb.cases[j].this_bb;
    sdb_visit_bit_test_case(b, btb, next_mbb, unhandled_prob, btb.reg, *btb.cases[j], b.fli.mbb);
    b.dag.root = sdb_get_root(b);
}

// visitJumpTableHeader: index = zext/trunc(cond - First) into a vreg, range check to the default block
sdb_visit_jump_table_header :: (b: *Sd_Builder, jt: *Sd_Jt_Case, switch_bb: u32) {
    dag := *b.dag;
    switch_op := sdb_get_value(b, jt.svalue);
    dag.cur_order = jt.order;
    vt := sd_vt(dag, switch_op);
    sub := sd_get_node(dag, ISD.SUB, vt, switch_op, sd_get_constant(dag, jt.first, vt));
    pty := xl_ptr_vt(dag);   // getJumpTableRegTy
    idx := sd_get_zext_or_trunc(dag, sub, pty);
    jt.reg = fli_create_vreg(b.fli, pty);
    copy_to := sd_get_copy_to_reg(dag, sdb_get_control_root(b), jt.reg, idx);
    dag.cur_order = jt.order;
    if !jt.fallthrough_unreachable {
        bits := mvt_size_in_bits(vt);
        cmp := sd_get_setcc(dag, xl_setcc_result_type(dag.xl, vt), sub, sd_get_constant(dag, sd_trunc_to_bits(jt.last - jt.first, cast(u32) bits), vt), ISD.SETUGT);
        br := sd_get_node(dag, ISD.BRCOND, .Other, copy_to, cmp, sd_get_basic_block(dag, jt.default_mbb));
        if jt.mbb != fli_next_block(b.fli, switch_bb) br = sd_get_node(dag, ISD.BR, .Other, br, sd_get_basic_block(dag, jt.mbb));
        dag.root = br;
    } else {
        if jt.mbb != fli_next_block(b.fli, switch_bb) dag.root = sd_get_node(dag, ISD.BR, .Other, copy_to, sd_get_basic_block(dag, jt.mbb));
        else dag.root = copy_to;
    }
}

// FinishBasicBlock: the header of a jump table whose cluster was not the first one (its own block)
sdb_build_jump_table_header_dag :: (b: *Sd_Builder, idx: s64) {
    sdb_clear(b);
    jt := *b.jt_cases[idx];
    b.fli.mbb = jt.header_bb;
    sdb_visit_jump_table_header(b, jt, jt.header_bb);
    jt.emitted = true;
    b.dag.root = sdb_get_root(b);
}

// visitJumpTable: BR_JT(CopyFromReg(index), JumpTable)
sdb_visit_jump_table :: (b: *Sd_Builder, jt: *Sd_Jt_Case) {
    dag := *b.dag;
    pty := xl_ptr_vt(dag);
    dag.cur_order = jt.order;
    index := sd_get_copy_from_reg(dag, sdb_get_control_root(b), jt.reg, pty);
    table := sd_get_jump_table(dag, jt.jti, pty);
    dag.root = sd_get_node(dag, ISD.BR_JT, .Other, SDValue.{index.node, 1}, table, index);
}

// FinishBasicBlock's jump-table part: the DAG of b.jt_cases[idx]'s jump block (the header was emitted with the
// switch block at -O0).
sdb_build_jump_table_dag :: (b: *Sd_Builder, idx: s64) {
    sdb_clear(b);
    jt := *b.jt_cases[idx];
    assert(jt.emitted, "the jump table header must be lowered first");
    b.fli.mbb = jt.mbb;
    sdb_visit_jump_table(b, jt);
    b.dag.root = sdb_get_root(b);
}

// visitSwitch at -O0: sortAndRangeify, then one lowerWorkItem over all clusters (no splitting, no peeling).
// The CaseBlocks after the first go to b.switch_cases, which SelectionDAGISel::FinishBasicBlock lowers in their
// own blocks (sdb_visit_switch_case).
sdb_visit_switch :: (b: *Sd_Builder, si: Value_Id) {
    dag := *b.dag;
    clusters: [..] Sd_Case_Cluster; clusters.allocator = temp;
    for k: 2..cast(s64) nops(si) - 1 {
        u := ir.v_ops[si] + cast(u32) k;
        // BPI->getEdgeProbability(SI.getParent(), I.getSuccessorIndex()), BranchProbability(1, NumCases + 1) without
        prob := bp_make(1, cast(u64) (nops(si) - 2) + 1);
        if b.fli.bpi prob = bpi_edge_probability_idx(b.fli.bpi, inst_block(si), cast(u32) (k - 1));
        array_add(*clusters, .{ low = ir.u_aux[u], high = ir.u_aux[u], mbb = fli_get_mbb(b.fli, op(si, cast(u32) k)), prob = prob });
    }
    default_mbb := fli_get_mbb(b.fli, op(si, 1));
    // sortAndRangeify
    less :: (a: Sd_Case_Cluster, c: Sd_Case_Cluster) -> bool { return const_int_sext(a.low) < const_int_sext(c.low); }
    for i: 1..clusters.count - 1 {   // insertion sort: case values are distinct
        x := clusters[i]; j := i - 1;
        while j >= 0 && less(x, clusters[j]) { clusters[j + 1] = clusters[j]; j -= 1; }
        clusters[j + 1] = x;
    }
    dst := 0;
    for src: 0..clusters.count - 1 {
        cc := clusters[src];
        bits := type_bits(vtype(cc.low));
        if dst != 0 && clusters[dst - 1].mbb == cc.mbb &&
           sd_trunc_to_bits(const_int_zext(cc.low) - const_int_zext(clusters[dst - 1].high), bits) == 1 {
            clusters[dst - 1].high = cc.low;
            clusters[dst - 1].prob = bp_add(clusters[dst - 1].prob, cc.prob);
        } else {
            clusters[dst] = cc; dst += 1;
        }
    }
    clusters.count = dst;
    // The branch probablity of the peeled case.
    peeled_case_prob: u32 = 0;
    peeled_switch_mbb := sdb_peel_dominant_case_cluster(b, si, *clusters, *peeled_case_prob);
    switch_mbb := b.fli.mbb;
    if clusters.count == 0 {
        fli_add_successor_unknown(b.fli, switch_mbb, default_mbb);
        if default_mbb != fli_next_block(b.fli, switch_mbb) {
            chain := sdb_get_control_root(b);
            sdb_cur_loc(b);
            dag.root = sd_get_node(dag, ISD.BR, .Other, chain, sd_get_basic_block(dag, default_mbb));
        }
        return;
    }
    cond := op(si, 0);
    sdb_cur_loc(b);
    sdb_find_jump_tables(b, *clusters, si, default_mbb);
    sdb_find_bit_test_clusters(b, *clusters, si);
    default_prob := fli_edge_probability(b.fli, peeled_switch_mbb, default_mbb);
    // Scale the branchprobability for DefaultMBB if the peel occurs and DefaultMBB is not replaced.
    if peeled_case_prob != 0 default_prob = sd_scale_case_probability(default_prob, peeled_case_prob);
    work: [..] Sd_Switch_Work; work.allocator = temp;
    array_add(*work, .{ mbb = peeled_switch_mbb, first = 0, last = clusters.count - 1, default_prob = default_prob });
    min_size := fn_has_fn_attr(b.fli.fn, .MinSize);
    while work.count {
        w := pop(*work);
        num := w.last - w.first + 1;
        if num > 3 && llc_opts.opt_level != 0 && !min_size {
            // For optimized builds, lower large range as a balanced binary tree.
            sdb_split_work_item(b, *work, *clusters, w, cond, switch_mbb);
            continue;
        }
        sdb_lower_work_item(b, *clusters, w, cond, switch_mbb, default_mbb, si);
    }
}

// scaleCaseProbality: CaseProb after peeling a case with the probability PeeledCaseProb
sd_scale_case_probability :: (case_prob: u32, peeled_case_prob: u32) -> u32 {
    if peeled_case_prob == cast(u32) BP_D return 0;
    switch_prob := bp_compl(peeled_case_prob);
    numerator := case_prob;
    denominator := bp_scale(switch_prob, BP_D);
    return bp_make(numerator, max(cast(u64) numerator, denominator));
}

// peelDominantCaseCluster: lower the case whose probability is >= -switch-peel-threshold (66%) first, in the
// switch block; the rest of the switch goes to a new block. Returns the block for the rest (or the switch block).
sdb_peel_dominant_case_cluster :: (b: *Sd_Builder, si: Value_Id, clusters: *[..] Sd_Case_Cluster, peeled_case_prob: *u32) -> u32 {
    switch_mbb := b.fli.mbb;
    SWITCH_PEEL_THRESHOLD :: 66;
    // Don't perform if there is only one cluster or optimizing for size.
    if !b.fli.bpi || clusters.count < 2 || llc_opts.opt_level == 0 || fn_has_fn_attr(b.fli.fn, .MinSize) return switch_mbb;
    top_case_prob := bp_make(SWITCH_PEEL_THRESHOLD, 100);
    peeled_index := 0;
    peeled := false;
    for clusters.* {
        if it.prob < top_case_prob continue;
        top_case_prob = it.prob;
        peeled_index = it_index;
        peeled = true;
    }
    if !peeled return switch_mbb;
    // Record the MBB for the peeled switch statement.
    peeled_switch_mbb := fli_insert_new_mbb(b.fli, fli_mbb_ir_block(b.fli, switch_mbb), fli_next_block(b.fli, switch_mbb));
    sdb_export_from_current_block(b, op(si, 0));
    w := Sd_Switch_Work.{ mbb = switch_mbb, first = peeled_index, last = peeled_index, default_prob = bp_compl(top_case_prob) };
    sdb_lower_work_item(b, clusters, w, op(si, 0), switch_mbb, peeled_switch_mbb, si);
    array_ordered_remove_by_index(clusters, peeled_index);
    for * clusters.* it.prob = sd_scale_case_probability(it.prob, top_case_prob);
    peeled_case_prob.* = top_case_prob;
    return peeled_switch_mbb;
}

// SwitchWorkListItem
Sd_Switch_Work :: struct { mbb: u32; first: s64; last: s64; ge: Value_Id = NONE; lt: Value_Id = NONE; default_prob: u32; }

// lowerWorkItem
sdb_lower_work_item :: (b: *Sd_Builder, clusters: *[..] Sd_Case_Cluster, w: Sd_Switch_Work, cond: Value_Id, switch_mbb: u32, default_mbb: u32, si: Value_Id) {
    dag := *b.dag;
    next_mbb := fli_next_block(b.fli, w.mbb);   // BBI: the block after W.MBB
    size := w.last - w.first + 1;
    if size == 2 && w.mbb == switch_mbb {
        // If any two of the cases has the same destination, and if one value is the same as the other, but has one
        // bit unset that the other has set, use bit manipulation to do two compares at once.
        small := clusters.*[w.first]; big := clusters.*[w.last];
        if !small.is_jt && !big.is_jt && !small.is_bt && !big.is_bt && small.low == small.high && big.low == big.high && small.mbb == big.mbb {
            common := const_int_zext(big.low) ^ const_int_zext(small.low);
            if type_bits(vtype(small.low)) <= 64 && common != 0 && (common & (common - 1)) == 0 {
                cond_lhs := sdb_get_value(b, cond);
                sdb_cur_loc(b);
                vt := sd_vt(dag, cond_lhs);
                orv := sd_get_node(dag, ISD.OR, vt, cond_lhs, sd_get_constant(dag, common, vt));
                c := sd_get_setcc(dag, .i1, orv, sd_get_constant(dag, const_int_zext(big.low) | const_int_zext(small.low), vt), ISD.SETEQ);
                // Both Small and Big will jump to Small.BB, so we sum up the probabilities.
                fli_add_successor(b.fli, switch_mbb, small.mbb, bp_add(small.prob, big.prob));
                // The default destination is the first successor in IR.
                if b.fli.bpi fli_add_successor(b.fli, switch_mbb, default_mbb, bpi_edge_probability_idx(b.fli.bpi, inst_block(si), 0));
                else fli_add_successor(b.fli, switch_mbb, default_mbb);
                chain := sdb_get_control_root(b);
                sdb_cur_loc(b);
                brc := sd_get_node(dag, ISD.BRCOND, .Other, chain, c, sd_get_basic_block(dag, small.mbb));
                dag.root = sd_get_node(dag, ISD.BR, .Other, brc, sd_get_basic_block(dag, default_mbb));
                return;
            }
        }
    }
    if llc_opts.opt_level != 0 {
        // Order cases by probability so the most likely case will be checked first (Low breaks ties).
        before :: (a: Sd_Case_Cluster, c: Sd_Case_Cluster) -> bool {
            if a.prob != c.prob return a.prob > c.prob;
            return const_int_sext(a.low) < const_int_sext(c.low);
        }
        for i: w.first + 1..w.last {
            x := clusters.*[i]; j := i - 1;
            while j >= w.first && before(x, clusters.*[j]) { clusters.*[j + 1] = clusters.*[j]; j -= 1; }
            clusters.*[j + 1] = x;
        }
        // Rearrange the case blocks so that the last one falls through if possible without changing the order of
        // probabilities.
        i := w.last;
        while i > w.first {
            i -= 1;
            if clusters.*[i].prob > clusters.*[w.last].prob break;
            if !clusters.*[i].is_jt && !clusters.*[i].is_bt && clusters.*[i].mbb == next_mbb {
                t := clusters.*[i]; clusters.*[i] = clusters.*[w.last]; clusters.*[w.last] = t;
                break;
            }
        }
    }
    // Compute total probability.
    default_prob := w.default_prob;
    unhandled_probs := default_prob;
    for ci: w.first..w.last unhandled_probs = bp_add(unhandled_probs, clusters.*[ci].prob);
    cur_mbb := w.mbb;
    for ci: w.first..w.last {
        cl := clusters.*[ci];
        fallthrough: u32;
        fallthrough_unreachable := false;
        if ci == w.last {
            // For the last cluster, fall through to the default destination.
            fallthrough = default_mbb;
            fallthrough_unreachable = inst_op(block_first_non_phi(fli_mbb_ir_block(b.fli, default_mbb))) == .UNREACHABLE;
        } else {
            fallthrough = fli_insert_new_mbb(b.fli, fli_mbb_ir_block(b.fli, cur_mbb), next_mbb);
            // Put Cond in a virtual register to make it available from the new blocks.
            sdb_export_from_current_block(b, cond);
        }
        unhandled_probs = bp_sub(unhandled_probs, cl.prob);
        if cl.is_bt {
            btb := *b.bt_cases[cl.bt_index];
            // The bit test blocks haven't been inserted yet; insert them here.
            for btb.cases fli_insert_mbb(b.fli, it.this_bb, next_mbb);
            btb.parent = cur_mbb;
            btb.default_mbb = fallthrough;
            btb.default_prob = unhandled_probs;
            // If the cases in bit test don't form a contiguous range, we evenly distribute the probability on the
            // edge to Fallthrough to two successors of CurMBB.
            if !btb.contiguous_range {
                btb.prob = bp_add(btb.prob, default_prob / 2);
                btb.default_prob = bp_sub(btb.default_prob, default_prob / 2);
            }
            if fallthrough_unreachable btb.fallthrough_unreachable = true;
            if cur_mbb == switch_mbb { sdb_visit_bit_test_header(b, btb, switch_mbb); btb.emitted = true; }
            cur_mbb = fallthrough;
            continue;
        }
        if cl.is_jt {
            jt := *b.jt_cases[cl.jt_index];
            // The jump block hasn't been inserted yet; insert it here.
            fli_insert_mbb(b.fli, jt.mbb, next_mbb);
            jump_prob := cl.prob;
            fallthrough_prob := unhandled_probs;
            // If the default statement is a target of the jump table, we evenly distribute the default probability
            // to successors of CurMBB. Also update the probability on the edge from JumpMBB to Fallthrough.
            for mbb(cast(Mbb) jt.mbb).succs if it == default_mbb {
                jump_prob = bp_add(jump_prob, default_prob / 2);
                fallthrough_prob = bp_sub(fallthrough_prob, default_prob / 2);
                mbb_set_succ_probability(cast(Mbb) jt.mbb, it_index, default_prob / 2);
                mbb_normalize_succ_probs(cast(Mbb) jt.mbb);
                break;
            }
            if fallthrough_unreachable && !fn_has_str_attr(b.fli.fn, "branch-target-enforcement") jt.fallthrough_unreachable = true;
            if !jt.fallthrough_unreachable fli_add_successor(b.fli, cur_mbb, fallthrough, fallthrough_prob);
            fli_add_successor(b.fli, cur_mbb, jt.mbb, jump_prob);
            fli_normalize_succ_probs(b.fli, cur_mbb);
            // The jump table header will be inserted in our current block, do the range check, and fall through to
            // our fallthrough block.
            jt.header_bb = cur_mbb;
            jt.default_mbb = fallthrough;
            if cur_mbb == switch_mbb { sdb_visit_jump_table_header(b, jt, switch_mbb); jt.emitted = true; }
            cur_mbb = fallthrough;
            continue;
        }
        cb: Sd_Case_Block;
        if cl.low == cl.high { cb.cc = ISD.SETEQ; cb.lhs = cond; cb.rhs = cl.low; }
        else { cb.cc = ISD.SETLE; cb.lhs = cl.low; cb.mhs = cond; cb.rhs = cl.high; }
        if fallthrough_unreachable cb.cc = ISD.SETTRUE;
        cb.true_bb = cl.mbb; cb.false_bb = fallthrough; cb.this_bb = cur_mbb; cb.order = b.sdnode_order;
        // The false probability is the sum of all unhandled cases.
        cb.true_prob = cl.prob; cb.false_prob = unhandled_probs;
        if cur_mbb == switch_mbb sdb_visit_switch_case(b, *cb, switch_mbb);
        else array_add(*b.switch_cases, cb);
        cur_mbb = fallthrough;
    }
}

// splitWorkItem + SwitchLowering::computeSplitWorkItemInfo / caseClusterRank: a balanced binary tree node
sdb_split_work_item :: (b: *Sd_Builder, work: *[..] Sd_Switch_Work, clusters: *[..] Sd_Case_Cluster, w: Sd_Switch_Work, cond: Value_Id, switch_mbb: u32) {
    cl := clusters.*;
    last_left := w.first;
    first_right := w.last;
    left_prob := bp_add(cl[last_left].prob, w.default_prob / 2);
    right_prob := bp_add(cl[first_right].prob, w.default_prob / 2);
    // Move LastLeft and FirstRight towards each other to balance the probability on both sides; on ties, alternate.
    k := 0;
    while last_left + 1 < first_right {
        if left_prob < right_prob || (left_prob == right_prob && (k & 1) != 0) { last_left += 1; left_prob = bp_add(left_prob, cl[last_left].prob); }
        else { first_right -= 1; right_prob = bp_add(right_prob, cl[first_right].prob); }
        k += 1;
    }
    rank :: (cl: [] Sd_Case_Cluster, c: Sd_Case_Cluster, first: s64, last: s64) -> s64 {
        r := 0;
        for x: first..last {
            if cl[x].prob != c.prob { if cl[x].prob > c.prob r += 1; }
            else if const_int_sext(cl[x].low) < const_int_sext(c.low) r += 1;
        }
        return r;
    }
    while true {
        num_left := last_left - w.first + 1;
        num_right := w.last - first_right + 1;
        if min(num_left, num_right) < 3 && max(num_left, num_right) > 3 {
            if num_left < num_right {
                c := cl[first_right];
                if rank(cl, c, w.first, last_left) <= rank(cl, c, first_right, w.last) { last_left += 1; first_right += 1; continue; }
            } else {
                c := cl[last_left];
                if rank(cl, c, first_right, w.last) <= rank(cl, c, w.first, last_left) { last_left -= 1; first_right -= 1; continue; }
            }
        }
        break;
    }
    pivot := cl[first_right].low;
    next := fli_next_block(b.fli, w.mbb);   // new blocks go right after W.MBB
    bits := cast(u32) type_bits(vtype(pivot));
    if bits > 64 fatal("unsupported: switch binary trees on integers wider than 64 bits");
    // Branch to the LHS if Value < Pivot; a single cluster squeezed between the lower bound and Pivot - 1 is the
    // destination itself.
    left_mbb: u32;
    fl := cl[w.first];
    if last_left == w.first && !fl.is_jt && !fl.is_bt && fl.low == w.ge && sd_trunc_to_bits(const_int_zext(fl.high) + 1, bits) == const_int_zext(pivot) {
        left_mbb = fl.mbb;
    } else {
        left_mbb = fli_insert_new_mbb(b.fli, fli_mbb_ir_block(b.fli, w.mbb), next);
        array_add(work, .{ mbb = left_mbb, first = w.first, last = last_left, ge = w.ge, lt = pivot, default_prob = w.default_prob / 2 });
        sdb_export_from_current_block(b, cond);
    }
    // Similarly, branch to the RHS if Value >= Pivot.
    right_mbb: u32;
    fr := cl[first_right];
    if first_right == w.last && !fr.is_jt && !fr.is_bt && w.lt != NONE && sd_trunc_to_bits(const_int_zext(fr.high) + 1, bits) == const_int_zext(w.lt) {
        right_mbb = fr.mbb;
    } else {
        right_mbb = fli_insert_new_mbb(b.fli, fli_mbb_ir_block(b.fli, w.mbb), next);
        array_add(work, .{ mbb = right_mbb, first = first_right, last = w.last, ge = pivot, lt = w.lt, default_prob = w.default_prob / 2 });
        sdb_export_from_current_block(b, cond);
    }
    cb: Sd_Case_Block;
    cb.cc = ISD.SETLT; cb.lhs = cond; cb.rhs = pivot;
    cb.true_bb = left_mbb; cb.false_bb = right_mbb; cb.this_bb = w.mbb; cb.order = b.sdnode_order;
    cb.true_prob = left_prob; cb.false_prob = right_prob;
    if w.mbb == switch_mbb sdb_visit_switch_case(b, *cb, switch_mbb);
    else array_add(*b.switch_cases, cb);
}

// visitRet. The outgoing values are lowered by TargetLowering::LowerReturn (jai_cg_lower); until that is wired
// this builds the parts (getCopyToParts with the signext/zeroext extension) and hands them to sd_stub_lower_return.
sdb_visit_ret_stub :: (b: *Sd_Builder, i: Value_Id) {
    dag := *b.dag;
    chain := sdb_get_control_root(b);
    out_vals: [..] SDValue; out_vals.allocator = temp;
    if nops(i) > 0 {
        rv := sdb_get_value(b, op(i, 0));
        sdb_cur_loc(b);
        vts: [..] MVT; vts.allocator = temp;
        sd_compute_value_vts(vtype(op(i, 0)), *vts);
        f := b.fli.fn;
        ret_attrs := attr_list_ret(glob(f).attrs);
        ext: u32 = ISD.ANY_EXTEND;
        if attr_set_has(ret_attrs, .SExt) ext = ISD.SIGN_EXTEND;
        else if attr_set_has(ret_attrs, .ZExt) ext = ISD.ZERO_EXTEND;
        for vt: vts {
            v := vt;
            // X86TargetLowering::getTypeForExtReturn: at least i8
            if ext != ISD.ANY_EXTEND && mvt_is_integer(v) && mvt_size_in_bits(v) < 8 v = .i8;
            val := SDValue.{ rv.node, rv.res + cast(u32) it_index };
            sdb_copy_to_parts(b, val, sd_register_type(v), sd_num_registers(v), ext, *out_vals);
        }
    }
    sdb_cur_loc(b);
    chain = sd_stub_lower_return(dag, chain, out_vals);
    dag.root = chain;
}

// STUB (jai_cg_sdag) for X86TargetLowering::LowerReturn (jai_cg_lower): CopyToReg of each part into the
// SysV return registers (glued) and X86ISD::RET_GLUE. Physical register numbers come from cgt_x86_enums.jai.
sd_stub_lower_return :: (dag: *Sel_Dag, chain_in: SDValue, vals: [] SDValue) -> SDValue {
    chain := chain_in;
    glue := SD_NULL;
    ops: [..] SDValue; ops.allocator = temp;
    array_add(*ops, chain, sd_get_target_constant(dag, 0, .i32));
    gpr := u32.[X86.EAX, X86.EDX];
    gpr64 := u32.[X86.RAX, X86.RDX];
    ngpr := 0;
    for vals {
        vt := sd_vt(dag, it);
        reg: u32;
        v := it;
        if mvt_is_integer(vt) {
            if ngpr >= 2 fatal("unsupported: more than two integer return registers");
            if vt == .i64 reg = gpr64[ngpr];
            else { reg = gpr[ngpr]; if vt != .i32 v = sd_get_node(dag, ISD.ANY_EXTEND, .i32, v); }
            ngpr += 1;
        } else {
            fatal("unsupported: floating-point return values (LowerReturn stub)");
        }
        c := sd_get_copy_to_reg_glued(dag, chain, reg, v, glue);
        chain = c; glue = .{ c.node, 1 };
        array_add(*ops, sd_get_register(dag, reg, sd_vt(dag, v)));
    }
    ops[0] = chain;
    if !sd_is_null(glue) array_add(*ops, glue);
    return .{ sd_get_node_raw(dag, X86ISD.RET_GLUE, sd_get_vt_list(dag, .Other), ops), 0 };
}

// HandlePHINodesInSuccessorBlocks: copy the PHI inputs of every successor into vregs before the terminator
sdb_handle_phi_nodes_in_successor_blocks :: (b: *Sd_Builder, bb: Value_Id) {
    t := block_terminator(bb);
    handled: Table(Value_Id, bool); handled.allocator = temp;   // SuccsHandled
    constants_out: Table(Value_Id, u32); constants_out.allocator = temp;
    for si: 0..cast(s64) num_successors(t) - 1 {
        succ := get_successor(t, cast(u32) si);
        first := block_first(succ);
        if first == NONE || inst_op(first) != .PHI continue;
        _, added := find_or_add(*handled, succ);
        if !added continue;
        mbbi := fli_first_instr(b.fli, fli_get_mbb(b.fli, succ));
        for pn: block_insts(succ) {
            if inst_op(pn) != .PHI break;
            if !has_uses(pn) continue;
            in_v := sd_phi_incoming_for_block(pn, bb);
            reg: u32;
            if is_constant_kind(vkind(in_v)) {
                found, r := table_find(*constants_out, in_v);
                if !found {
                    r = fli_create_regs(b.fli, vtype(pn));
                    table_set(*constants_out, in_v, r);
                    ext: u32 = ISD.ANY_EXTEND;
                    if vkind(in_v) == .C_INT ext = ISD.ZERO_EXTEND;   // TLI.signExtendConstant is false on X86
                    sdb_copy_value_to_virtual_register(b, in_v, r, ext);
                }
                reg = r;
            } else {
                found, r := table_find(*b.fli.value_map, in_v);
                if !found {
                    assert(vkind(in_v) == .INST && inst_op(in_v) == .ALLOCA, "Didn't codegen value into a register!??");
                    r = fli_create_regs(b.fli, vtype(pn));
                    sdb_copy_value_to_virtual_register(b, in_v, r);
                }
                reg = r;
            }
            vts: [..] MVT; vts.allocator = temp;
            sd_compute_value_vts(vtype(pn), *vts);
            part: u32 = 0;
            for vt: vts {
                for 1..sd_num_registers(vt) {
                    array_add(*b.fli.phi_nodes_to_update, .{ pn, part, reg, mbbi });
                    mbbi = fli_next_instr(b.fli, mbbi);
                    part += 1; reg += 1;
                }
            }
        }
    }
}
sd_phi_incoming_for_block :: (pn: Value_Id, bb: Value_Id) -> Value_Id {
    // PHIs with many incoming blocks get a (phi, block) -> first operand index (each predecessor asks once: a
    // linear search each was quadratic, e.g. a switch's join block with thousands of predecessors)
    if nops(pn) > 32 {
        found, k := table_find(*sd_phi_index, (cast(u64) pn << 32) | cast(u64) bb);
        if !found {
            if !table_contains(*sd_phi_indexed, pn) {
                table_set(*sd_phi_indexed, pn, true);
                for j: 0..cast(s64) nops(pn) - 1 {
                    slot, added := find_or_add(*sd_phi_index, (cast(u64) pn << 32) | cast(u64) ir.u_aux[ir.v_ops[pn] + cast(u32) j]);
                    if added slot.* = cast(u32) j;
                }
                found, k = table_find(*sd_phi_index, (cast(u64) pn << 32) | cast(u64) bb);
            }
        }
        if found return op(pn, k);
        fatal("PHI has no incoming value for its predecessor");
    }
    for k: 0..cast(s64) nops(pn) - 1 {
        if ir.u_aux[ir.v_ops[pn] + cast(u32) k] == bb return op(pn, cast(u32) k);
    }
    fatal("PHI has no incoming value for its predecessor");
    return NONE;
}

// visit(I)
sdb_visit :: (b: *Sd_Builder, i: Value_Id) {
    if is_terminator(inst_op(i)) sdb_handle_phi_nodes_in_successor_blocks(b, inst_block(i));
    b.sdnode_order += 1;
    b.cur_inst = i;
    o := inst_op(i);
    if o == {
        case .RET; sdb_visit_ret(b, i);
        case .BR; sdb_visit_br(b, i);
        case .CONDBR; sdb_visit_condbr(b, i);
        case .SWITCH; sdb_visit_switch(b, i);
        case .INDIRECTBR; sdb_visit_indirect_br(b, i);
        case .UNREACHABLE; // no TrapUnreachable on x86-64 ELF
        case .ADD; sdb_visit_binary(b, i, ISD.ADD);
        case .SUB; sdb_visit_binary(b, i, ISD.SUB);
        case .MUL; sdb_visit_binary(b, i, ISD.MUL);
        case .UDIV; sdb_visit_binary(b, i, ISD.UDIV);
        case .SDIV; sdb_visit_binary(b, i, ISD.SDIV);
        case .UREM; sdb_visit_binary(b, i, ISD.UREM);
        case .SREM; sdb_visit_binary(b, i, ISD.SREM);
        case .AND; sdb_visit_binary(b, i, ISD.AND);
        case .OR; sdb_visit_binary(b, i, ISD.OR);
        case .XOR; sdb_visit_binary(b, i, ISD.XOR);
        case .FADD; sdb_visit_binary(b, i, ISD.FADD);
        case .FSUB; sdb_visit_binary(b, i, ISD.FSUB);
        case .FMUL; sdb_visit_binary(b, i, ISD.FMUL);
        case .FDIV; sdb_visit_binary(b, i, ISD.FDIV);
        case .FREM; sdb_visit_binary(b, i, ISD.FREM);
        case .FNEG;   // visitFNeg
            o1 := sdb_get_value(b, op(i, 0));
            sdb_cur_loc(b);
            tmp: [1] SDValue; tmp[0] = o1;
            sdb_set_value(b, i, sd_get_node_flags(*b.dag, ISD.FNEG, sd_vt(*b.dag, o1), tmp, sdb_ir_flags(i)));
        case .SHL; sdb_visit_shift(b, i, ISD.SHL);
        case .LSHR; sdb_visit_shift(b, i, ISD.SRL);
        case .ASHR; sdb_visit_shift(b, i, ISD.SRA);
        case .ICMP; sdb_visit_icmp(b, i);
        case .FCMP; sdb_visit_fcmp(b, i);
        case .ALLOCA;
            if !table_find_pointer(*b.fli.static_alloca_map, i) sdb_visit_dynamic_alloca(b, i);   // sd_intrinsics.jai
        case .LOAD; sdb_visit_load(b, i);
        case .STORE; sdb_visit_store(b, i);
        case .GEP; sdb_visit_gep(b, i);
        case .SELECT; sdb_visit_select(b, i);
        case .CALL; sdb_visit_call(b, i);
        case .INVOKE; sdb_visit_invoke(b, i);              // sd_eh.jai
        case .LANDINGPAD; sdb_visit_landing_pad(b, i);
        case .RESUME; fatal("unsupported: resume in the SelectionDAG builder (DwarfEHPrepare lowers it)");
        case .EXTRACTVALUE; sdb_visit_extract_value(b, i);   // sd_aggregates.jai
        case .ATOMICRMW; sdb_visit_atomic_rmw(b, i);
        case .CMPXCHG; sdb_visit_atomic_cmp_xchg(b, i);
        case .FENCE; sdb_visit_fence(b, i);
        case .INSERTVALUE; sdb_visit_insert_value(b, i);
        case .EXTRACTELEMENT; sdb_visit_extract_element(b, i);
        case .INSERTELEMENT; sdb_visit_insert_element(b, i);
        case .SHUFFLEVECTOR; sdb_visit_shuffle_vector(b, i);
        case .FREEZE; sdb_set_value(b, i, sdb_get_value(b, op(i, 0)));   // scalar freeze: the value itself (pre-isel)
        case;
            if is_cast_op(o) sdb_visit_cast(b, i);
            else fatal("unsupported: % in the SelectionDAG builder", opcode_name(o));
    }
    if !is_terminator(o) && !b.has_tail_call sdb_copy_to_export_regs_if_needed(b, i);
    b.cur_inst = NONE;
}

// SD_USE_XL: the real LowerArguments / LowerReturn path through jai_cg_lower's X86 lowering (xl_lower.jai).
// Flip to true once xl_lower.jai is on main; until then the marked stubs below are used.
SD_USE_XL :: true;

#if SD_USE_XL {
// TargetLowering::getABIAlignmentForCallingConv = DataLayout::getABITypeAlign
sd_arg_flags_for :: (ty: Type_Id, attrs: u32) -> Isd_Arg_Flags {
    f: Isd_Arg_Flags;
    if type_kind(ty) == .PTR { f.bits |= ARGF_POINTER; f.pointer_addr_space = cast(u32) ir.types[ty].a; }
    if attr_set_has(attrs, .ZExt) f.bits |= ARGF_ZEXT;
    if attr_set_has(attrs, .SExt) f.bits |= ARGF_SEXT;
    if attr_set_has(attrs, .InReg) f.bits |= ARGF_INREG;
    if attr_set_has(attrs, .StructRet) f.bits |= ARGF_SRET;
    if attr_set_has(attrs, .ByRef) || attr_set_has(attrs, .InAlloca) || attr_set_has(attrs, .Preallocated)
        fatal("unsupported: byref/inalloca/preallocated arguments in the SelectionDAG builder");
    if attr_set_has(attrs, .Nest) f.bits |= ARGF_NEST;
    if attr_set_has(attrs, .Returned) f.bits |= ARGF_RETURNED;
    a := cast(s64) dl_alignment(ty, true);
    isd_arg_flags_set_orig_align(*f, a);
    mem_align := a;
    stack_align := attr_set_find(attrs, .StackAlignment);
    if attr_set_has(attrs, .ByVal) {
        f.bits |= ARGF_BYVAL;
        mem_ty := attr_set_find(attrs, .ByVal).ty;           // Arg.getPointeeInMemoryValueType()
        f.byval_size = cast(u32) dl_type_alloc_size(mem_ty);
        param_align := attr_set_find(attrs, .Alignment);
        if stack_align mem_align = cast(s64) stack_align.ival;
        else if param_align mem_align = cast(s64) param_align.ival;
        else mem_align = max(cast(s64) dl_alignment(mem_ty, true), 8);   // X86 getByValTypeAlignment (64-bit)
    } else if stack_align mem_align = cast(s64) stack_align.ival;
    isd_arg_flags_set_mem_align(*f, mem_align);
    return f;
}

// SelectionDAGISel::LowerArguments (SelectionDAGBuilder.cpp): Ins, LowerFormalArguments, getCopyFromParts per argument
sdb_lower_arguments :: (b: *Sd_Builder) {
    dag := *b.dag;
    f := b.fli.fn;
    cc := glob(f).cc;
    is_var_arg := (ir.types[glob(f).value_type].flags & TYF_VARARG) != 0;
    if fn_has_fn_attr(f, .Naked) return;
    ins: [..] Isd_Input_Arg; ins.allocator = temp;
    if !b.fli.can_lower_return {
        // put in an sret pointer parameter before all the other parameters
        in: Isd_Input_Arg;
        in.flags.bits |= ARGF_SRET;
        in.vt = .i64; in.arg_vt = .i64; in.orig_ty = fn_ret_type(f); in.used = true;
        in.orig_arg_index = 0xFFFF_FFFF;   // NoArgIndex
        array_add(*ins, in);
    }
    nargs := cast(s64) glob(f).nargs;
    // Look for stores of arguments to static allocas: ask the target for the memory location of those arguments
    candidates := sd_find_argument_copy_elision_candidates(b.fli);
    for a: 0..nargs - 1 {
        arg := fn_arg(f, cast(u32) a);
        attrs := attr_list_param(glob(f).attrs, cast(u32) a);
        vts: [..] MVT; vts.allocator = temp;
        sd_compute_value_vts(vtype(arg), *vts);
        used := has_uses(arg);
        for vt: vts {
            flags := sd_arg_flags_for(vtype(arg), attrs);
            if table_contains(*candidates, arg) flags.bits |= ARGF_COPY_ELISION_CANDIDATE;
            rvt := xl_get_register_type_for_calling_conv(dag, cc, vt);
            nregs := xl_get_num_registers_for_calling_conv(dag, cc, vt);
            for i: 0..cast(s64) nregs - 1 {
                in: Isd_Input_Arg;
                in.flags = flags; in.vt = rvt; in.arg_vt = vt; in.orig_ty = vtype(arg); in.used = used;
                in.orig_arg_index = cast(u32) a; in.part_offset = cast(u32) (i * (mvt_size_in_bits(rvt) + 7) / 8);
                if nregs > 1 && i == 0 in.flags.bits |= ARGF_SPLIT;
                else if i > 0 {
                    isd_arg_flags_set_orig_align(*in.flags, 1);
                    if i == nregs - 1 in.flags.bits |= ARGF_SPLIT_END;
                }
                if sd_needs_consecutive_registers(vtype(arg)) in.flags.bits |= ARGF_IN_CONSECUTIVE_REGS;
                array_add(*ins, in);
            }
        }
        if vts.count && sd_needs_consecutive_registers(vtype(arg)) ins[ins.count - 1].flags.bits |= ARGF_IN_CONSECUTIVE_REGS_LAST;
    }
    in_vals: [..] SDValue; in_vals.allocator = temp;
    sdb_cur_loc(b);
    new_root := xl_lower_formal_arguments(dag, dag.root, cc, is_var_arg, ins, *in_vals);
    assert(in_vals.count == ins.count, "LowerFormalArguments didn't emit the correct number of values!");
    dag.root = new_root;
    chains: [..] SDValue; chains.allocator = temp;
    i := 0;
    if !b.fli.can_lower_return {
        // a vreg for the sret pointer, with a copy from the hidden sret argument into it
        arg_value := in_vals[0];
        sret_reg := fli_create_vreg(b.fli, .i64);
        b.fli.demote_register = sret_reg;
        new_root = sd_get_copy_to_reg(dag, new_root, sret_reg, arg_value);
        dag.root = new_root;
        i += 1;   // past the hidden sret argument
    }
    for a: 0..nargs - 1 {
        arg := fn_arg(f, cast(u32) a);
        attrs := attr_list_param(glob(f).attrs, cast(u32) a);
        vts: [..] MVT; vts.allocator = temp;
        sd_compute_value_vts(vtype(arg), *vts);
        if vts.count == 0 continue;
        has := has_uses(arg);
        // Elide the copying store if the target loaded this argument from a suitable fixed stack object.
        if isd_arg_flags_is_copy_elision_candidate(ins[i].flags) {
            nparts_all := 0;
            for vt: vts nparts_all += cast(s64) xl_get_num_registers_for_calling_conv(dag, cc, vt);
            vals: [] SDValue; vals.data = in_vals.data + i; vals.count = nparts_all;
            sd_try_to_elide_argument_copy(b, *chains, *candidates, arg, vals, *has);
        }
        arg_values: [..] SDValue; arg_values.allocator = temp;
        for vt: vts {
            pvt := xl_get_register_type_for_calling_conv(dag, cc, vt);
            nparts := cast(s64) xl_get_num_registers_for_calling_conv(dag, cc, vt);
            if has {
                assert_op: u32 = 0;
                if attr_set_has(attrs, .SExt) assert_op = ISD.AssertSext;
                else if attr_set_has(attrs, .ZExt) assert_op = ISD.AssertZext;
                parts: [] SDValue; parts.data = in_vals.data + i; parts.count = nparts;
                array_add(*arg_values, sdb_copy_from_parts(b, parts, pvt, vt, assert_op));
            }
            i += nparts;
        }
        if arg_values.count == 0 continue;   // (setUnusedArgValue: only for debug info)
        res := sd_get_merge_values(dag, arg_values);
        sdb_set_value(b, arg, res);
        if sd_vopc(dag, res) == ISD.AssertZext res = sd_op(dag, res.node, 0);
        if sd_vopc(dag, res) == ISD.CopyFromReg {
            reg := sd_reg(dag, sd_op(dag, res.node, 1).node);
            if reg & SD_VREG_FLAG { table_set(*b.fli.value_map, arg, reg); continue; }
        }
        // isOnlyUsedInEntryBlock(&Arg, EnableFastISel): with FastISel every used argument is exported
        if (b.fli.fast_isel && has_uses(arg)) || sd_arg_used_outside_entry(arg) {
            fli_initialize_reg_for_value(b.fli, arg);
            sdb_copy_to_export_regs_if_needed(b, arg);
        }
    }
    if chains.count {
        array_add(*chains, new_root);
        dag.root = sd_get_token_factor(dag, chains);
    }
    // Finally, if the target has anything special to do, allow it to do so (EmitFunctionEntryCode: nothing on X86)
}

// findArgumentCopyElisionCandidates: arguments whose only job in the entry block is to be stored (whole) into a
// static alloca that nothing else touched before. Argument -> (alloca, store).
Sd_Arg_Copy :: struct { alloca: Value_Id; store: Value_Id; }
sd_find_argument_copy_elision_candidates :: (fli: *Sd_Fli) -> Table(Value_Id, Sd_Arg_Copy) {
    candidates: Table(Value_Id, Sd_Arg_Copy);
    candidates.allocator = temp;
    SA_UNKNOWN :: 0; SA_CLOBBERED :: 1; SA_ELIDABLE :: 2;
    infos: Table(Value_Id, u8);
    infos.allocator = temp;
    f := fli.fn;
    nargs := cast(s64) glob(f).nargs;
    // GetInfoIfStaticAlloca: the (inserted) state of a static alloca of the map, null for anything else
    info_of :: (fli: *Sd_Fli, infos: *Table(Value_Id, u8), v_in: Value_Id) -> *u8 {
        if v_in == NONE return null;
        v := strip_pointer_casts(v_in);
        if !is_inst(v) || inst_op(v) != .ALLOCA || !is_static_alloca(v) || !table_contains(*fli.static_alloca_map, v) return null;
        p := table_find_pointer(infos, v);
        if p return p;
        table_set(infos, v, SA_UNKNOWN);
        return table_find_pointer(infos, v);
    }
    for I: block_insts(fn_entry(f)) {
        if inst_op(I) != .STORE {
            if is_cast_op(inst_op(I)) continue;
            if is_debug_or_pseudo_inst(I) continue;
            for k: 0..cast(s64) nops(I) - 1 {
                info := info_of(fli, *infos, op(I, cast(u32) k));
                if info info.* = SA_CLOBBERED;
            }
            continue;
        }
        val := op(I, 0);
        { info := info_of(fli, *infos, val); if info info.* = SA_CLOBBERED; }
        dst := strip_pointer_casts(op(I, 1));
        info := info_of(fli, *infos, dst);
        if !info continue;
        if info.* != SA_UNKNOWN continue;
        v := strip_pointer_casts(val);
        is_arg := vkind(v) == .ARGUMENT;
        ok_size, alloca_size := alloca_allocation_size(dst);
        if !is_arg || arg_has_attr(v, .ByVal) || arg_has_attr(v, .InAlloca) || arg_has_attr(v, .Preallocated) ||
           dl_type_alloc_size(vtype(v)) == 0 || !ok_size || dl_type_store_size(vtype(v)) != alloca_size ||
           dl_type_size_bits(vtype(v)) != dl_type_store_size(vtype(v)) * 8 || table_contains(*candidates, v) {
            info.* = SA_CLOBBERED;
            continue;
        }
        info.* = SA_ELIDABLE;
        table_set(*candidates, v, .{dst, I});
        if candidates.count == nargs break;
    }
    return candidates;
}

// tryToElideArgumentCopy: the argument was loaded from a fixed stack object of the alloca's size and at least its
// alignment: use that object as the alloca (the store disappears).
sd_try_to_elide_argument_copy :: (b: *Sd_Builder, chains: *[..] SDValue, candidates: *Table(Value_Id, Sd_Arg_Copy), arg: Value_Id, arg_vals: [] SDValue, arg_has_uses: *bool) {
  #if SD_USE_MIR {
    dag := *b.dag;
    ld := arg_vals[0];
    if sd_vopc(dag, ld) != ISD.LOAD return;
    base := sd_op(dag, ld.node, 1);
    if sd_vopc(dag, base) != ISD.FrameIndex return;
    found, c := table_find(candidates, arg);
    assert(found);
    fixed_index := sd_frame_index(dag, base.node);
    old_index := table_find_pointer(*b.fli.static_alloca_map, c.alloca);
    if mfi_object(fixed_index).size != mfi_object(old_index.*).size return;
    required_align_log2 := sd_log2(inst(c.alloca).align);
    if mfi_object(fixed_index).align_log2 < required_align_log2 return;
    mfi_remove_stack_object(old_index.*);
    mfi_object(fixed_index).is_immutable = false;
    mfi_object(fixed_index).is_aliased = true;
    old_index.* = fixed_index;
    for arg_vals array_add(chains, SDValue.{it.node, 1});
    table_set(*b.fli.elided_arg_copy, c.store, true);
    // Check for uses of the argument again so that the value isn't exported if the store was its only user.
    u := ir.v_first_use[arg];
    while u != NONE {
        if ir.u_user[u] != c.store { arg_has_uses.* = true; return; }
        u = ir.u_next[u];
    }
    arg_has_uses.* = false;
  }
}

// visitRet through TargetLowering::LowerReturn
sdb_visit_ret :: (b: *Sd_Builder, i: Value_Id) {
    dag := *b.dag;
    chain := sdb_get_control_root(b);
    f := b.fli.fn;
    cc := glob(f).cc;
    outs: [..] Isd_Output_Arg; outs.allocator = temp;
    out_vals: [..] SDValue; out_vals.allocator = temp;
    if !b.fli.can_lower_return {
        // store the return value through the hidden sret pointer; Outs stay empty so LowerReturn returns the
        // pointer in RAX (X86 SRetReturnReg)
        ptr_vt := MVT.i64;
        ret_ptr := sd_get_copy_from_reg(dag, dag.entry, b.fli.demote_register, ptr_vt);
        rv := sdb_get_value(b, op(i, 0));
        sdb_cur_loc(b);
        rt := vtype(op(i, 0));
        vts: [..] MVT; vts.allocator = temp;
        offs: [..] u64; offs.allocator = temp;
        sd_compute_value_vts_offsets(rt, 0, *vts, *offs);
        base_align := dl_alignment(rt, false);   // getPrefTypeAlign
        chains: [..] SDValue; chains.allocator = temp;
        for vt, k: vts {
            p := ret_ptr;
            if offs[k] p = sd_get_node(dag, ISD.ADD, ptr_vt, ret_ptr, sd_get_constant(dag, offs[k], ptr_vt));
            m: Sd_Mem_Operand;   // MachinePointerInfo::getUnknownStack
            m.flags = SD_MMO_STORE; m.size = (mvt_size_in_bits(vt) + 7) / 8;
            m.align = base_align; while m.align > 1 && offs[k] % m.align != 0 m.align /= 2;   // commonAlignment
            array_add(*chains, sd_get_store(dag, chain, SDValue.{rv.node, rv.res + cast(u32) k}, p, sd_new_mmo(dag, m)));
        }
        chain = sd_get_token_factor(dag, chains);
    } else if nops(i) > 0 {
        rt := vtype(op(i, 0));
        vts: [..] MVT; vts.allocator = temp;
        sd_compute_value_vts(rt, *vts);
        if vts.count {
            rv := sdb_get_value(b, op(i, 0));
            sdb_cur_loc(b);
            ret_attrs := attr_list_ret(glob(f).attrs);
            ext: u32 = ISD.ANY_EXTEND;
            if attr_set_has(ret_attrs, .SExt) ext = ISD.SIGN_EXTEND;
            else if attr_set_has(ret_attrs, .ZExt) ext = ISD.ZERO_EXTEND;
            for vt0: vts {
                vt := vt0;
                // X86TargetLowering::getTypeForExtReturn: i1/i8/i16 widen to the register type of i8
                if ext != ISD.ANY_EXTEND && mvt_is_integer(vt) && mvt_size_in_bits(vt) < 8 vt = .i8;
                nparts := xl_get_num_registers_for_calling_conv(dag, cc, vt);
                pvt := xl_get_register_type_for_calling_conv(dag, cc, vt);
                parts: [..] SDValue; parts.allocator = temp;
                sdb_copy_to_parts(b, .{ rv.node, rv.res + cast(u32) it_index }, pvt, nparts, ext, *parts);
                flags: Isd_Arg_Flags;
                if attr_set_has(ret_attrs, .InReg) flags.bits |= ARGF_INREG;
                if type_kind(rt) == .PTR { flags.bits |= ARGF_POINTER; flags.pointer_addr_space = cast(u32) ir.types[rt].a; }
                if ext == ISD.SIGN_EXTEND flags.bits |= ARGF_SEXT;
                else if ext == ISD.ZERO_EXTEND flags.bits |= ARGF_ZEXT;
                else if attr_set_has(ret_attrs, .NoExt) flags.bits |= ARGF_NOEXT;
                for parts {
                    o: Isd_Output_Arg;
                    o.flags = flags; o.vt = sd_vt(dag, it); o.arg_vt = vt; o.orig_ty = rt; o.is_fixed = true;
                    array_add(*outs, o);
                    array_add(*out_vals, it);
                }
            }
        }
    }
    is_var_arg := (ir.types[glob(f).value_type].flags & TYF_VARARG) != 0;
    sdb_cur_loc(b);
    chain = xl_lower_return(dag, chain, cc, is_var_arg, outs, out_vals);
    dag.root = chain;
}

// GetReturnInfo (TargetLoweringBase.cpp): the return value parts as OutputArgs
sd_get_return_info :: (dag: *Sel_Dag, cc: u32, ret_ty: Type_Id, sext: bool, zext: bool, inreg: bool, noext: bool, outs: *[..] Isd_Output_Arg) {
    vts: [..] MVT; vts.allocator = temp;
    sd_compute_value_vts(ret_ty, *vts);
    for vt0: vts {
        vt := vt0;
        ext: u32 = ISD.ANY_EXTEND;
        if sext ext = ISD.SIGN_EXTEND; else if zext ext = ISD.ZERO_EXTEND;
        if ext != ISD.ANY_EXTEND && mvt_is_integer(vt) && mvt_size_in_bits(vt) < 8 vt = .i8;   // getTypeForExtReturn
        nparts := xl_get_num_registers_for_calling_conv(dag, cc, vt);
        pvt := xl_get_register_type_for_calling_conv(dag, cc, vt);
        flags: Isd_Arg_Flags;
        if inreg flags.bits |= ARGF_INREG;
        if ext == ISD.SIGN_EXTEND flags.bits |= ARGF_SEXT;
        else if ext == ISD.ZERO_EXTEND flags.bits |= ARGF_ZEXT;
        else if noext flags.bits |= ARGF_NOEXT;
        for 1..nparts {
            o: Isd_Output_Arg;
            o.flags = flags; o.vt = pvt; o.arg_vt = vt; o.orig_ty = ret_ty; o.is_fixed = true;
            array_add(outs, o);
        }
    }
}

// X86TargetLowering::functionArgumentNeedsConsecutiveRegisters (x86-64): i128 goes in two consecutive GPRs or
// entirely on the stack (CC_X86_64_I128), never split between r9 and the stack.
sd_needs_consecutive_registers :: (t: Type_Id) -> bool { return t != NONE && type_kind(t) == .INT && type_bits(t) == 128; }

// TargetLowering::ArgListEntry
Sd_Arg_List_Entry :: struct {
    node: SDValue;
    ty: Type_Id;
    is_sext, is_zext, is_noext, is_inreg, is_sret, is_nest, is_byval, is_preallocated, is_inalloca, is_returned: bool;
    is_swift_self, is_swift_async, is_swift_error: bool;
    alignment: u64;        // 0 = none
    indirect_type: Type_Id = NONE;   // the byval type
}

// SelectionDAGBuilder::visitCall + LowerCallTo + lowerInvokable (no EH pad)
SDB_IID_VASTART :: #run iid_by_name("llvm.va_start");
SDB_IID_VAEND :: #run iid_by_name("llvm.va_end");
SDB_IID_VACOPY :: #run iid_by_name("llvm.va_copy");
sdb_visit_call :: (b: *Sd_Builder, i: Value_Id) {
    dag := *b.dag;
    f := called_function(i);
    if call_iid(i) != NOT_INTRINSIC && is_declaration(f) { sdb_visit_intrinsic_call(b, i, call_iid(i)); return; }   // sd_intrinsics.jai
    callee_v := callee_operand(i);
    if vkind(callee_v) == .INLINE_ASM { sdb_visit_inline_asm(b, i); return; }   // sd_inline_asm.jai
    // Check for well-known libc/libm calls (sd_libcalls.jai).
    if sdb_lower_lib_call(b, i) return;
    if inst(i).nidx != 0 fatal("unsupported: operand bundles on calls in the SelectionDAG builder");
    callee := sdb_get_value(b, callee_v);
    sdb_cur_loc(b);
    fty := inst(i).ty2;
    args: [..] Sd_Arg_List_Entry; args.allocator = temp;
    sret_inst_arg := false;
    nargs := call_arg_count(i);
    for a: 0..cast(s64) nargs - 1 {
        v := op(i, cast(u32) a);
        vts: [..] MVT; vts.allocator = temp;
        sd_compute_value_vts(vtype(v), *vts);
        if vts.count == 0 continue;
        e: Sd_Arg_List_Entry;
        e.node = sdb_get_value(b, v);
        e.ty = vtype(v);
        k := cast(u32) a;
        // ArgListEntry::setAttributes (CallBase::paramHasAttr: the call site's attributes, then the callee's): the
        // two attribute sets are looked up once per argument
        set1 := attr_list_param(inst(i).attrs, k);
        set2: u32 = 0;
        callee_fn := call_called_function(i);
        if callee_fn != NONE set2 = attr_list_param(glob(callee_fn).attrs, k);
        if set1 || set2 {
            pa :: (s1: u32, s2: u32, kind: Attr_Kind) -> *Attr {
                r := attr_set_find(s1, kind);
                if r return r;
                return attr_set_find(s2, kind);
            }
            e.is_sext = pa(set1, set2, .SExt) != null;
            e.is_zext = pa(set1, set2, .ZExt) != null;
            e.is_noext = pa(set1, set2, .NoExt) != null;
            e.is_inreg = pa(set1, set2, .InReg) != null;
            e.is_sret = pa(set1, set2, .StructRet) != null;
            e.is_nest = pa(set1, set2, .Nest) != null;
            e.is_byval = pa(set1, set2, .ByVal) != null;
            e.is_preallocated = pa(set1, set2, .Preallocated) != null;
            e.is_inalloca = pa(set1, set2, .InAlloca) != null;
            e.is_returned = pa(set1, set2, .Returned) != null;
            e.is_swift_self = pa(set1, set2, .SwiftSelf) != null;
            e.is_swift_async = pa(set1, set2, .SwiftAsync) != null;
            e.is_swift_error = pa(set1, set2, .SwiftError) != null;
            if e.is_preallocated || e.is_inalloca fatal("unsupported: inalloca/preallocated call arguments");
            // ArgListEntry::setAttributes: Alignment = getParamStackAlign, else (byval) getParamAlign
            sa := pa(set1, set2, .StackAlignment);
            if sa e.alignment = sa.ival;
            if e.is_byval {
                e.indirect_type = call_param_byval_type(i, k);
                if !e.alignment { pal := pa(set1, set2, .Alignment); if pal e.alignment = pal.ival; }
            }
        }
        array_add(*args, e);
        // an explicit sret argument that is an Instruction may point to function-local memory: no tail call
        if e.is_sret && is_inst(v) sret_inst_arg = true;
    }
    cli: Call_Lowering_Info;
    sdb_cur_loc(b);
    eh_begin_label := "";
    if b.cur_eh_pad != NONE eh_begin_label = sdb_lower_start_eh(b);   // lowerInvokable (sd_eh.jai)
    cli.chain = sdb_get_root(b);
    cli.ret_ty = vtype(i);
    cli.callee = callee;
    cli.cc = inst(i).cc;
    cli.is_var_arg = (ir.types[fty].flags & TYF_VARARG) != 0;
    tail := (inst(i).flags >> TAIL_SHIFT) & 3;   // 1 = tail, 2 = musttail (CallInst::isTailCall covers both)
    cli.is_must_tail = tail == 2;
    cli.is_tail_call = tail != 0 && sdb_can_tail_call(b, i) && !sret_inst_arg;
    nx := inst_next(i);
    cli.does_not_return = call_does_not_return(i) || (nx != NONE && inst_op(nx) == .UNREACHABLE);
    cli.is_indirect = called_function(i) == NONE;
    cli.cb = i;
    ret_sext := call_has_ret_attr(i, .SExt);
    ret_zext := call_has_ret_attr(i, .ZExt);
    nfixed := cast(s64) ir.types[fty].nsub - 1;   // FTy->getNumParams()
    res, chain := sd_target_lower_call_to(b, *cli, args, nfixed, ret_sext, ret_zext, call_has_ret_attr(i, .InReg), has_uses(i));
    // lowerInvokable: a tail call returns a null chain
    if sd_is_null(chain) {
        // a null chain means a tail call was emitted and the DAG root is already updated: no continuation from
        // this block, so nothing relies on exported vregs
        b.has_tail_call = true;
        b.pending_exports.count = 0;
    } else dag.root = chain;
    if b.cur_eh_pad != NONE sdb_lower_end_eh(b, eh_begin_label);
    if !sd_is_null(res) sdb_set_value(b, i, res);   // (lowerRangeToAssertZExt: !range only at -O1+ inputs)
}

// SelectionDAGBuilder::canTailCall (the target-independent constraints; X86 LowerCall checks the rest)
sdb_can_tail_call :: (b: *Sd_Builder, i: Value_Id) -> bool {
    must := ((inst(i).flags >> TAIL_SHIFT) & 3) == 2;
    caller := inst_fn(i);
    if !must && fn_str_attr_bool(caller, "disable-tail-calls") return false;
    // no tail calls inside a function with a swifterror argument
    for a: 0..cast(s64) glob(caller).nargs - 1 if attr_set_has(attr_list_param(glob(caller).attrs, cast(u32) a), .SwiftError) return false;
    return sp_is_in_tail_call_position(i);   // isInTailCallPosition (pass_stack_protector.jai)
}

// SelectionDAGBuilder::visitVAStart / visitVAEnd / visitVACopy
sdb_visit_va_start :: (b: *Sd_Builder, i: Value_Id) {
    dag := *b.dag;
    sdb_cur_loc(b);
    root := sdb_get_root(b);
    p := sdb_get_value(b, op(i, 0));
    dag.root = sd_get_node(dag, ISD.VASTART, .Other, root, p, sd_get_src_value(dag, op(i, 0)));
}
sdb_visit_va_end :: (b: *Sd_Builder, i: Value_Id) {
    dag := *b.dag;
    sdb_cur_loc(b);
    root := sdb_get_root(b);
    p := sdb_get_value(b, op(i, 0));
    dag.root = sd_get_node(dag, ISD.VAEND, .Other, root, p, sd_get_src_value(dag, op(i, 0)));
}
sdb_visit_va_copy :: (b: *Sd_Builder, i: Value_Id) {
    dag := *b.dag;
    sdb_cur_loc(b);
    root := sdb_get_root(b);
    d := sdb_get_value(b, op(i, 0));
    s := sdb_get_value(b, op(i, 1));
    dag.root = sd_get_node(dag, ISD.VACOPY, .Other, root, d, s, sd_get_src_value(dag, op(i, 0)), sd_get_src_value(dag, op(i, 1)));
}

// TargetLowering::LowerCallTo
sd_target_lower_call_to :: (b: *Sd_Builder, cli: *Call_Lowering_Info, args: [] Sd_Arg_List_Entry, nfixed: s64, ret_sext: bool, ret_zext: bool, ret_inreg: bool, ret_used: bool) -> (SDValue, SDValue) {
    res, chain := sd_lower_call_to(*b.dag, cli, args, nfixed, ret_sext, ret_zext, ret_inreg, ret_used);
    return res, chain;
}
// (the DAG-only body, also used by makeLibCall in the legalizers)
sd_lower_call_to :: (dag: *Sel_Dag, cli: *Call_Lowering_Info, args_in: [] Sd_Arg_List_Entry, nfixed_in: s64, ret_sext: bool, ret_zext: bool, ret_inreg: bool, ret_used: bool) -> (SDValue, SDValue) {
    ret_vts: [..] MVT; ret_vts.allocator = temp;
    sd_compute_value_vts(cli.ret_ty, *ret_vts);
    outs_ret: [..] Isd_Output_Arg; outs_ret.allocator = temp;
    sd_get_return_info(dag, cli.cc, cli.ret_ty, ret_sext, ret_zext, ret_inreg, false, *outs_ret);
    can_lower_return := xl_can_lower_return(dag, cli.cc, cli.is_var_arg, outs_ret);
    demote_fi: s32;
    demote_slot: SDValue;
    ret_offs: [..] u64; ret_offs.allocator = temp;
    args := args_in;
    nfixed := nfixed_in;
    cli.ins.count = 0;
    if !can_lower_return {
        // sret demotion: a stack slot for the result, passed as a hidden first sret argument
        ret_vts.count = 0;
        sd_compute_value_vts_offsets(cli.ret_ty, 0, *ret_vts, *ret_offs);
        ty_size := dl_type_alloc_size(cli.ret_ty);
        al := dl_alignment(cli.ret_ty, false);   // getPrefTypeAlign
        #if SD_USE_MIR demote_fi = mfi_create_stack_object(cast(s64) ty_size, sd_log2(al), false);
        demote_slot = sd_get_frame_index(dag, demote_fi, .i64);
        e: Sd_Arg_List_Entry;
        e.node = demote_slot; e.ty = ir.t_ptr; e.is_sret = true; e.alignment = al; e.indirect_type = cli.ret_ty;
        new_args: [..] Sd_Arg_List_Entry; new_args.allocator = temp;
        array_add(*new_args, e);
        for args_in array_add(*new_args, it);
        args = new_args;
        nfixed += 1;
        cli.ret_ty = ir.t_void;
        // sret demotion isn't compatible with tail calls: the sret argument points into the caller's frame
        cli.is_tail_call = false;
    }
    if can_lower_return for vt: ret_vts {
        rvt := xl_get_register_type_for_calling_conv(dag, cli.cc, vt);
        n := xl_get_num_registers_for_calling_conv(dag, cli.cc, vt);
        for 1..n {
            r: Isd_Input_Arg;
            r.vt = rvt; r.arg_vt = vt; r.orig_ty = cli.ret_ty; r.used = ret_used;
            if type_kind(cli.ret_ty) == .PTR { r.flags.bits |= ARGF_POINTER; r.flags.pointer_addr_space = cast(u32) ir.types[cli.ret_ty].a; }
            if ret_sext r.flags.bits |= ARGF_SEXT;
            if ret_zext r.flags.bits |= ARGF_ZEXT;
            if ret_inreg r.flags.bits |= ARGF_INREG;
            array_add(*cli.ins, r);
        }
    }
    cli.outs.count = 0; cli.out_vals.count = 0;
    for arg, ai: args {
        vts: [..] MVT; vts.allocator = temp;
        sd_compute_value_vts(arg.ty, *vts);
        for vt, value: vts {
            op := SDValue.{ arg.node.node, arg.node.res + cast(u32) value };
            flags: Isd_Arg_Flags;
            orig_align := cast(s64) dl_alignment(arg.ty, true);   // getABIAlignmentForCallingConv
            isd_arg_flags_set_orig_align(*flags, orig_align);
            if ai >= nfixed flags.bits |= ARGF_VARARG;
            if type_kind(arg.ty) == .PTR { flags.bits |= ARGF_POINTER; flags.pointer_addr_space = cast(u32) ir.types[arg.ty].a; }
            if arg.is_zext flags.bits |= ARGF_ZEXT;
            if arg.is_sext flags.bits |= ARGF_SEXT;
            if arg.is_noext flags.bits |= ARGF_NOEXT;
            if arg.is_inreg flags.bits |= ARGF_INREG;
            if arg.is_sret flags.bits |= ARGF_SRET;
            if arg.is_swift_self flags.bits |= ARGF_SWIFT_SELF;
            if arg.is_swift_async flags.bits |= ARGF_SWIFT_ASYNC;
            if arg.is_swift_error flags.bits |= ARGF_SWIFT_ERROR;
            if arg.is_byval flags.bits |= ARGF_BYVAL;
            mem_align := orig_align;
            if arg.is_byval {
                flags.byval_size = cast(u32) dl_type_alloc_size(arg.indirect_type);
                if arg.alignment mem_align = cast(s64) arg.alignment;
                else mem_align = max(cast(s64) dl_alignment(arg.indirect_type, true), 8);   // X86 getByValTypeAlignment
            } else if arg.alignment mem_align = cast(s64) arg.alignment;
            isd_arg_flags_set_mem_align(*flags, mem_align);
            if arg.is_nest flags.bits |= ARGF_NEST;
            if sd_needs_consecutive_registers(ifx arg.is_byval then arg.indirect_type else arg.ty) flags.bits |= ARGF_IN_CONSECUTIVE_REGS;
            pvt := xl_get_register_type_for_calling_conv(dag, cli.cc, vt);
            nparts := xl_get_num_registers_for_calling_conv(dag, cli.cc, vt);
            ext: u32 = ISD.ANY_EXTEND;
            if arg.is_sext ext = ISD.SIGN_EXTEND; else if arg.is_zext ext = ISD.ZERO_EXTEND;
            if arg.is_returned && !mvt_is_vector(sd_vt(dag, op)) {
                if nparts * mvt_size_in_bits(pvt) == mvt_size_in_bits(vt) || (ext != ISD.ANY_EXTEND && ret_sext == arg.is_sext && ret_zext == arg.is_zext)
                    flags.bits |= ARGF_RETURNED;
            }
            parts: [..] SDValue; parts.allocator = temp;
            sd_copy_to_parts(dag, op, pvt, nparts, ext, *parts);
            for part, j: parts {
                o: Isd_Output_Arg;
                o.flags = flags; o.vt = sd_vt(dag, part); o.arg_vt = vt; o.orig_ty = arg.ty;
                o.is_fixed = ai < nfixed; o.orig_arg_index = cast(u32) ai;
                o.part_offset = cast(u32) (j * (mvt_size_in_bits(o.vt) + 7) / 8);
                if nparts > 1 && j == 0 o.flags.bits |= ARGF_SPLIT;
                else if j != 0 {
                    isd_arg_flags_set_orig_align(*o.flags, 1);
                    if j == nparts - 1 o.flags.bits |= ARGF_SPLIT_END;
                }
                array_add(*cli.outs, o);
                array_add(*cli.out_vals, part);
            }
            if value == vts.count - 1 && cli.outs.count && isd_arg_flags_is_in_consecutive_regs(flags)
                cli.outs[cli.outs.count - 1].flags.bits |= ARGF_IN_CONSECUTIVE_REGS_LAST;
        }
    }
    in_vals: [..] SDValue; in_vals.allocator = temp;
    cli.chain = xl_lower_call(dag, cli, *in_vals);
    if cli.is_tail_call { dag.root = cli.chain; return SD_NULL, SD_NULL; }
    assert(in_vals.count == cli.ins.count, "LowerCall didn't emit the correct number of values!");
    if !can_lower_return {
        // the result is loaded from the hidden sret slot
        loads: [..] SDValue; loads.allocator = temp;
        lchains: [..] SDValue; lchains.allocator = temp;
        hidden_align: u64 = 1;
        #if SD_USE_MIR hidden_align = (cast(u64) 1) << mfi_object(demote_fi).align_log2;
        for vt, k: ret_vts {
            p := demote_slot;
            if ret_offs[k] p = sd_get_node(dag, ISD.ADD, .i64, demote_slot, sd_get_constant(dag, ret_offs[k], .i64));
            m: Sd_Mem_Operand;   // MachinePointerInfo::getFixedStack(MF, DemoteStackIdx, Offsets[i]), base align
            m.fi = demote_fi; m.offset = cast(s64) ret_offs[k]; m.flags = SD_MMO_LOAD; m.size = (mvt_size_in_bits(vt) + 7) / 8; m.align = hidden_align;
            l := sd_get_load(dag, vt, cli.chain, p, sd_new_mmo(dag, m));
            array_add(*loads, l);
            array_add(*lchains, SDValue.{l.node, 1});
        }
        cli.chain = sd_get_token_factor(dag, lchains);
        if loads.count == 0 return SD_NULL, cli.chain;
        return sd_get_node_vts(dag, ISD.MERGE_VALUES, sd_get_vt_list_arr(dag, ret_vts), loads), cli.chain;
    }
    assert_op: u32 = 0;
    if ret_sext assert_op = ISD.AssertSext; else if ret_zext assert_op = ISD.AssertZext;
    ret_values: [..] SDValue; ret_values.allocator = temp;
    cur := 0;
    for vt: ret_vts {
        rvt := xl_get_register_type_for_calling_conv(dag, cli.cc, vt);
        n := cast(s64) xl_get_num_registers_for_calling_conv(dag, cli.cc, vt);
        parts: [] SDValue; parts.data = in_vals.data + cur; parts.count = n;
        array_add(*ret_values, sd_copy_from_parts(dag, parts, rvt, vt, assert_op));
        cur += n;
    }
    if ret_values.count == 0 return SD_NULL, cli.chain;
    vtl := sd_get_vt_list_arr(dag, ret_vts);
    return sd_get_node_vts(dag, ISD.MERGE_VALUES, vtl, ret_values), cli.chain;
}

} else {

sdb_visit_call :: (b: *Sd_Builder, i: Value_Id) {
    fatal("unsupported: calls in the SelectionDAG builder (needs jai_cg_lower's LowerCall: SD_USE_XL)");
}

// STUB (jai_cg_sdag) for SelectionDAGISel::LowerArguments -> X86TargetLowering::LowerFormalArguments (jai_cg_lower):
// each integer/pointer argument becomes CopyFromReg of a fresh vreg (what X86 produces for register arguments,
// minus the AssertZext/AssertSext and stack arguments).
sdb_lower_arguments :: (b: *Sd_Builder) {
    dag := *b.dag;
    f := b.fli.fn;
    for a: 0..cast(s64) glob(f).nargs - 1 {
        arg := fn_arg(f, cast(u32) a);
        vt := sd_value_type(vtype(arg));
        if !mvt_is_integer(vt) || mvt_size_in_bits(vt) > 64 fatal("unsupported: argument of type % (LowerFormalArguments stub)", mvt_name(vt));
        rvt := sd_register_type(vt);
        reg := fli_create_vreg(b.fli, rvt);
        v := sd_get_copy_from_reg(dag, dag.entry, reg, rvt);
        if rvt != vt v = sd_get_node(dag, ISD.TRUNCATE, vt, v);
        sdb_set_value(b, arg, v);
        if sd_vopc(dag, v) == ISD.CopyFromReg { table_set(*b.fli.value_map, arg, reg); continue; }
        if sd_arg_used_outside_entry(arg) {
            fli_initialize_reg_for_value(b.fli, arg);
            sdb_copy_to_export_regs_if_needed(b, arg);
        }
    }
    // the stub's CopyFromRegs hang off the entry node; LowerArguments makes the returned chain the root
    dag.root = sdb_get_control_root(b);
}
// STUB visitRet (see sd_stub_lower_return)
sdb_visit_ret :: (b: *Sd_Builder, i: Value_Id) { sdb_visit_ret_stub(b, i); }

}   // #if SD_USE_XL

sd_arg_used_outside_entry :: (arg: Value_Id) -> bool {
    entry := fn_entry(arg_parent(arg));
    u := ir.v_first_use[arg];
    while u != NONE {
        user := ir.u_user[u];
        if vkind(user) != .INST || inst_block(user) != entry return true;
        u = ir.u_next[u];
    }
    return false;
}

// ---------------------------------------------------------------- driver (-jai-dump-sdag)

// Entry points for SelectionDAGISel::SelectAllBasicBlocks (jai_cg_isel):
//   fli: Sd_Fli; fli_set(*fli, f, xl);  b: Sd_Builder; sdb_function_begin(*b, *fli, xl);
//   for bb: sd_function_rpo(f) { sdb_build_block_dag(*b, bb); <CodeGenAndEmitDAG on b.dag>; <FinishBasicBlock with
//   fli.phi_nodes_to_update>; fli.phi_nodes_to_update.count = 0; }
sdb_function_begin :: (b: *Sd_Builder, fli: *Sd_Fli, xl: *X86_Lowering) {
    b.fli = fli;
    b.dag = sdb_spare_dag;   // the previous function's DAG memory (sdb_function_end)
    sdb_spare_dag = .{};
    b.dag.xl = xl;
}
// The end of a function's instruction selection: the DAG's memory is kept for the next function, the
// builder's own containers are released.
sdb_spare_dag: Sel_Dag;
sd_phi_index: Table(u64, u32);       // sd_phi_incoming_for_block, per function
sd_phi_indexed: Table(Value_Id, bool);
sdb_function_end :: (b: *Sd_Builder) {
    table_reset(*sd_phi_index); table_reset(*sd_phi_indexed);
    sd_reset(*b.dag);
    sdb_spare_dag = b.dag;
    b.dag = .{};
    table_reset(*b.node_map);
    array_reset(*b.pending_loads); array_reset(*b.pending_exports);
    array_reset(*b.switch_cases); array_reset(*b.jt_cases); array_reset(*b.bt_cases);
}
// SelectAllBasicBlocks' per-block part up to CodeGenAndEmitDAG: a fresh DAG, LowerArguments for the entry block,
// SelectBasicBlock (visit every non-PHI instruction), root = getControlRoot()
sdb_build_block_dag :: (b: *Sd_Builder, bb: Value_Id) {
    sdb_clear(b);
    b.fli.mbb = fli_get_mbb(b.fli, bb);
    if bb == fn_entry(b.fli.fn) sdb_lower_arguments(b);
    for i: block_insts(bb) {
        if inst_op(i) == .PHI continue;
        if b.has_tail_call break;   // a tail call ends the block (the ret is not emitted)
        if table_contains(*b.fli.elided_arg_copy, i) continue;   // SelectBasicBlock skips ElidedArgCopyInstrs
        sdb_visit(b, i);
    }
    b.dag.root = sdb_get_control_root(b);
}

// FinishBasicBlock's switch part: the DAG for b.switch_cases[idx] in its own MBB (visitSwitchCase; root =
// getRoot()). The caller runs CodeGenAndEmitDAG, adds the PHI inputs of the case's successors, and clears
// b.switch_cases when all are done.
sdb_build_switch_case_dag :: (b: *Sd_Builder, idx: s64) {
    sdb_clear(b);
    cb := b.switch_cases[idx];
    b.fli.mbb = cb.this_bb;
    sdb_visit_switch_case(b, *cb, cb.this_bb);
    b.dag.root = sdb_get_root(b);
}

// Builds the initial DAG of every block of every defined function (SelectAllBasicBlocks order) and prints it as
// llc -debug-only=isel does ("Initial selection DAG: %bb.N 'f:bb'").
sd_dump_initial_dags :: (sb: *String_Builder) {
    for f: ir.m_functions {
        if is_declaration(f) continue;
        xl := *tti_get(f).xl;
        sd_debug_mf_reset(f, cast(s32) it_index);
        fli: Sd_Fli;
        fli_set(*fli, f, xl);
        b: Sd_Builder;
        sdb_function_begin(*b, *fli, xl);
        for bb: sd_function_rpo(f) {
            sdb_build_block_dag(*b, bb);
            print_to_builder(sb, "Initial selection DAG: %1bb.%2 '%3:%4'\n", "%", fli.mbb, vname(f), vname(bb));
            sd_dump(sb, *b.dag);
            sd_assign_topological_order(*b.dag);
            sd_remove_dead_nodes(*b.dag);
            for k: 0..b.switch_cases.count - 1 {
                sdb_build_switch_case_dag(*b, k);
                print_to_builder(sb, "Initial selection DAG: %1bb.%2 '%3:%4' (switch case)\n", "%", fli.mbb, vname(f), vname(bb));
                sd_dump(sb, *b.dag);
            }
            b.switch_cases.count = 0;
            fli.phi_nodes_to_update.count = 0;
        }
    }
}

// -jai-sdag-selftest: exercises CSE, folding, RAUW with CSE merging, MorphNodeTo, deletion and topological order
sd_selftest :: (sb: *String_Builder) {
    dag: Sel_Dag;
    sd_init(*dag);
    a := sd_get_copy_from_reg(*dag, dag.entry, SD_VREG_FLAG | 0, .i32);
    b := sd_get_copy_from_reg(*dag, dag.entry, SD_VREG_FLAG | 1, .i32);
    c5 := sd_get_constant(*dag, 5, .i32);
    x1 := sd_get_node(*dag, ISD.ADD, .i32, c5, a);       // canonicalized to add a, 5
    x2 := sd_get_node(*dag, ISD.ADD, .i32, a, c5);
    assert(x1 == x2, "CSE / canonicalization");
    assert(sd_op(*dag, x1.node, 1) == c5);
    k := sd_get_node(*dag, ISD.MUL, .i32, sd_get_constant(*dag, 6, .i32), sd_get_constant(*dag, 7, .i32));
    assert(sd_is_constant(*dag, k) && sd_const_zext(*dag, k.node) == 42, "constant folding");
    y := sd_get_node(*dag, ISD.ADD, .i32, b, c5);
    m1 := sd_get_node(*dag, ISD.MUL, .i32, x1, x1);
    m2 := sd_get_node(*dag, ISD.MUL, .i32, y, y);
    s := sd_get_node(*dag, ISD.SUB, .i32, m1, m2);
    ret := sd_get_copy_to_reg(*dag, dag.entry, SD_VREG_FLAG | 2, s);
    dag.root = ret;
    // RAUW b -> a: y becomes add a, 5 == x1 (merged, deleted), then m2 == m1 (merged)
    before := dag.deleted_log.count;
    sd_replace_all_uses_with(*dag, b, a);
    assert(sd_op(*dag, s.node, 0) == sd_op(*dag, s.node, 1), "RAUW merged users");
    assert(dag.deleted_log.count == before + 2, "deleted log");
    sd_remove_dead_nodes(*dag);
    n := sd_assign_topological_order(*dag);
    assert(n == dag.num_nodes);
    assert(dag.first == dag.entry.node, "entry first");
    // every operand precedes its user
    it := dag.first;
    while it != SD_NULL_NODE {
        for i: 0..cast(s64) sd_nops(*dag, it) - 1 assert(dag.n_id[sd_op(*dag, it, cast(u32) i).node] < dag.n_id[it], "topological order");
        it = dag.n_next[it];
    }
    // MorphNodeTo / SelectNodeTo into a machine node
    mn := sd_select_node_to(*dag, s.node, 1234, sd_get_vt_list(*dag, .i32), .[sd_op(*dag, s.node, 0), sd_op(*dag, s.node, 1)]);
    assert(mn == s.node && sd_is_machine_opcode(dag.n_opc[mn]) && sd_machine_opcode(*dag, mn) == 1234, "SelectNodeTo");
    // value RAUW on a multi-result node: replace a load's chain, keep its value uses
    p := sd_get_copy_from_reg(*dag, dag.entry, SD_VREG_FLAG | 3, .i64);
    mmo := sd_mmo_unknown(*dag, .i32);
    ld := sd_get_load(*dag, .i32, dag.entry, p, mmo);
    use_v := sd_get_node(*dag, ISD.ADD, .i32, ld, ld);
    st := sd_get_store(*dag, .{ ld.node, 1 }, use_v, p, sd_mmo_unknown(*dag, .i32, SD_MMO_STORE));
    sd_replace_all_uses_with(*dag, .{ ld.node, 1 }, dag.entry);
    assert(sd_op(*dag, st.node, 0) == dag.entry && sd_op(*dag, use_v.node, 0) == ld, "multi-result RAUW");
    sd_dump(sb, *dag);
    append(sb, "sdag selftest: ok\n");
}
