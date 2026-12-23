// FastISel: the "fast" instruction selector that llc uses at -O0. Port of
// llvm/lib/CodeGen/SelectionDAG/FastISel.cpp (state, local value map, getRegForValue, updateValueMap,
// fastEmitInst_*, the target-independent selectOperator) and of the FastISel part of
// llvm/lib/CodeGen/SelectionDAG/SelectionDAGISel.cpp (SelectAllBasicBlocks: bottom-up per block, falling back to
// the SelectionDAG for the rest of the block / for single calls). The X86 part is fi_x86*.jai, the tablegen'd
// fastEmit_* tables are cgt_x86_fast_isel.jai (gen/gen_x86_fast_isel.py).
//
// Insertion points are MachineInstr ids: an iterator "before instruction X" is X, MBB->end() is MI_NONE. A null
// MachineInstr* (LastLocalValue, EmitStartPt) is MI_NONE too.

Fast_Isel :: struct {
    fli: *Sd_Fli;
    xl: *X86_Lowering;
    pp: *X86_Pattern_Pred_Ctx;           // subtarget queries of the generated predicates
    mbb: Mbb;                            // FuncInfo.MBB
    insert_pt: Mi = MI_NONE;             // FuncInfo.InsertPt
    local_value_map: Table(Value_Id, Mreg);
    last_local_value: Mi = MI_NONE;      // LastLocalValue
    emit_start_pt: Mi = MI_NONE;         // EmitStartPt
    saved_insert_pt: Mi = MI_NONE;       // SavedInsertPt
    orig_num_phi_nodes_to_update: s64;   // FuncInfo.OrigNumPHINodesToUpdate
    reg_fixups: [..] struct { from: Mreg; to: Mreg; };   // FuncInfo.RegFixups (insertion order; last wins)
    // FuncInfo.RegFixups' DenseMap lookups and FuncInfo.RegsWithFixups, as dense rows by virtual register index
    // (heap, freed by fi_free_fixups at the end of the function)
    fixup_pos: [..] u32;                 // reg_fixups index + 1 of the fixup from this register (0 = none)
    regs_with_fixups: [..] bool;         // FuncInfo.RegsWithFixups
    debug_loc: Md_Id = NONE;             // MIMD
}

// ---------------------------------------------------------------- MachineInstr building

// BuildMI(*FuncInfo.MBB, FuncInfo.InsertPt, MIMD, TII.get(Opc)): the implicit defs / uses of the MCInstrDesc are
// added by MachineFunction::CreateMachineInstr
fi_build :: (fi: *Fast_Isel, opc: u32) -> Mi {
    i := isel_create_mi(opc);
    mbb_insert(fi.mbb, fi.insert_pt, i);
    return i;
}
fi_build_def :: (fi: *Fast_Isel, opc: u32, def: Mreg) -> Mi {
    i := mi_create(opc);
    mi_add_reg(i, def, MO_DEF);
    for r: mcid_implicit_defs(opc) mi_add_reg(i, r, MO_IMPLICIT_DEF);
    for r: mcid_implicit_uses(opc) mi_add_reg(i, r, MO_IMPLICIT);
    mbb_insert(fi.mbb, fi.insert_pt, i);
    return i;
}
fi_build_copy :: (fi: *Fast_Isel, dst: Mreg, src: Mreg, sub_reg: u16 = 0) -> Mi {
    i := fi_build_def(fi, X86.COPY, dst);
    mi_add_reg(i, src, 0, sub_reg);
    return i;
}

fi_create_result_reg :: (fi: *Fast_Isel, rc: u32) -> Mreg { return mri_create_vreg(rc); }

// constrainOperandRegClass
fi_constrain_operand_reg_class :: (fi: *Fast_Isel, opc: u32, op: Mreg, op_num: s64) -> Mreg {
    if mreg_is_virtual(op) {
        rc := isel_instr_op_reg_class(opc, op_num);
        if rc != NONE && isel_constrain_reg_class(op, rc, 0) == NONE {
            // If it's not legal to COPY between the register classes, something has gone very wrong before we got
            // here.
            new_op := fi_create_result_reg(fi, rc);
            fi_build_copy(fi, new_op, op);
            return new_op;
        }
    }
    return op;
}

// The "no defs" tail of every fastEmitInst_*: COPY ResultReg = the first implicit def
fi_copy_from_implicit_def :: (fi: *Fast_Isel, opc: u32, result: Mreg) {
    fi_build_copy(fi, result, mcid_implicit_defs(opc)[0]);
}

fi_emit_inst_ :: (fi: *Fast_Isel, opc: u32, rc: u32) -> Mreg {
    result := fi_create_result_reg(fi, rc);
    fi_build_def(fi, opc, result);
    return result;
}

fi_emit_inst_r :: (fi: *Fast_Isel, opc: u32, rc: u32, op0_in: Mreg) -> Mreg {
    result := fi_create_result_reg(fi, rc);
    nd := cast(s64) mcid_num_defs(opc);
    op0 := fi_constrain_operand_reg_class(fi, opc, op0_in, nd);
    if nd >= 1 { i := fi_build_def(fi, opc, result); mi_add_reg(i, op0); }
    else { i := fi_build(fi, opc); mi_add_reg(i, op0); fi_copy_from_implicit_def(fi, opc, result); }
    return result;
}

fi_emit_inst_rr :: (fi: *Fast_Isel, opc: u32, rc: u32, op0_in: Mreg, op1_in: Mreg) -> Mreg {
    result := fi_create_result_reg(fi, rc);
    nd := cast(s64) mcid_num_defs(opc);
    op0 := fi_constrain_operand_reg_class(fi, opc, op0_in, nd);
    op1 := fi_constrain_operand_reg_class(fi, opc, op1_in, nd + 1);
    if nd >= 1 { i := fi_build_def(fi, opc, result); mi_add_reg(i, op0); mi_add_reg(i, op1); }
    else { i := fi_build(fi, opc); mi_add_reg(i, op0); mi_add_reg(i, op1); fi_copy_from_implicit_def(fi, opc, result); }
    return result;
}

fi_emit_inst_rrr :: (fi: *Fast_Isel, opc: u32, rc: u32, op0_in: Mreg, op1_in: Mreg, op2_in: Mreg) -> Mreg {
    result := fi_create_result_reg(fi, rc);
    nd := cast(s64) mcid_num_defs(opc);
    op0 := fi_constrain_operand_reg_class(fi, opc, op0_in, nd);
    op1 := fi_constrain_operand_reg_class(fi, opc, op1_in, nd + 1);
    op2 := fi_constrain_operand_reg_class(fi, opc, op2_in, nd + 2);
    if nd >= 1 { i := fi_build_def(fi, opc, result); mi_add_reg(i, op0); mi_add_reg(i, op1); mi_add_reg(i, op2); }
    else { i := fi_build(fi, opc); mi_add_reg(i, op0); mi_add_reg(i, op1); mi_add_reg(i, op2); fi_copy_from_implicit_def(fi, opc, result); }
    return result;
}

// X86FastISel::fastEmitInst_rrrr
fi_emit_inst_rrrr :: (fi: *Fast_Isel, opc: u32, rc: u32, op0_in: Mreg, op1_in: Mreg, op2_in: Mreg, op3_in: Mreg) -> Mreg {
    result := fi_create_result_reg(fi, rc);
    nd := cast(s64) mcid_num_defs(opc);
    op0 := fi_constrain_operand_reg_class(fi, opc, op0_in, nd);
    op1 := fi_constrain_operand_reg_class(fi, opc, op1_in, nd + 1);
    op2 := fi_constrain_operand_reg_class(fi, opc, op2_in, nd + 2);
    op3 := fi_constrain_operand_reg_class(fi, opc, op3_in, nd + 3);
    if nd >= 1 { i := fi_build_def(fi, opc, result); mi_add_reg(i, op0); mi_add_reg(i, op1); mi_add_reg(i, op2); mi_add_reg(i, op3); }
    else { i := fi_build(fi, opc); mi_add_reg(i, op0); mi_add_reg(i, op1); mi_add_reg(i, op2); mi_add_reg(i, op3); fi_copy_from_implicit_def(fi, opc, result); }
    return result;
}

fi_emit_inst_ri :: (fi: *Fast_Isel, opc: u32, rc: u32, op0_in: Mreg, imm: u64) -> Mreg {
    result := fi_create_result_reg(fi, rc);
    nd := cast(s64) mcid_num_defs(opc);
    op0 := fi_constrain_operand_reg_class(fi, opc, op0_in, nd);
    if nd >= 1 { i := fi_build_def(fi, opc, result); mi_add_reg(i, op0); mi_add_imm(i, cast,no_check(s64) imm); }
    else { i := fi_build(fi, opc); mi_add_reg(i, op0); mi_add_imm(i, cast,no_check(s64) imm); fi_copy_from_implicit_def(fi, opc, result); }
    return result;
}

fi_emit_inst_rii :: (fi: *Fast_Isel, opc: u32, rc: u32, op0_in: Mreg, imm1: u64, imm2: u64) -> Mreg {
    result := fi_create_result_reg(fi, rc);
    nd := cast(s64) mcid_num_defs(opc);
    op0 := fi_constrain_operand_reg_class(fi, opc, op0_in, nd);
    if nd >= 1 { i := fi_build_def(fi, opc, result); mi_add_reg(i, op0); mi_add_imm(i, cast,no_check(s64) imm1); mi_add_imm(i, cast,no_check(s64) imm2); }
    else { i := fi_build(fi, opc); mi_add_reg(i, op0); mi_add_imm(i, cast,no_check(s64) imm1); mi_add_imm(i, cast,no_check(s64) imm2); fi_copy_from_implicit_def(fi, opc, result); }
    return result;
}

fi_emit_inst_rri :: (fi: *Fast_Isel, opc: u32, rc: u32, op0_in: Mreg, op1_in: Mreg, imm: u64) -> Mreg {
    result := fi_create_result_reg(fi, rc);
    nd := cast(s64) mcid_num_defs(opc);
    op0 := fi_constrain_operand_reg_class(fi, opc, op0_in, nd);
    op1 := fi_constrain_operand_reg_class(fi, opc, op1_in, nd + 1);
    if nd >= 1 { i := fi_build_def(fi, opc, result); mi_add_reg(i, op0); mi_add_reg(i, op1); mi_add_imm(i, cast,no_check(s64) imm); }
    else { i := fi_build(fi, opc); mi_add_reg(i, op0); mi_add_reg(i, op1); mi_add_imm(i, cast,no_check(s64) imm); fi_copy_from_implicit_def(fi, opc, result); }
    return result;
}

fi_emit_inst_f :: (fi: *Fast_Isel, opc: u32, rc: u32, fp: Value_Id) -> Mreg {
    result := fi_create_result_reg(fi, rc);
    nd := cast(s64) mcid_num_defs(opc);
    if nd >= 1 { i := fi_build_def(fi, opc, result); mi_add_fpimm(i, fp); }
    else { i := fi_build(fi, opc); mi_add_fpimm(i, fp); fi_copy_from_implicit_def(fi, opc, result); }
    return result;
}

fi_emit_inst_i :: (fi: *Fast_Isel, opc: u32, rc: u32, imm: u64) -> Mreg {
    result := fi_create_result_reg(fi, rc);
    nd := cast(s64) mcid_num_defs(opc);
    if nd >= 1 { i := fi_build_def(fi, opc, result); mi_add_imm(i, cast,no_check(s64) imm); }
    else { i := fi_build(fi, opc); mi_add_imm(i, cast,no_check(s64) imm); fi_copy_from_implicit_def(fi, opc, result); }
    return result;
}

// fastEmitInst_extractsubreg
fi_emit_inst_extractsubreg :: (fi: *Fast_Isel, ret_vt: MVT, op0: Mreg, idx: u32) -> Mreg {
    result := fi_create_result_reg(fi, sd_reg_class_for(fi.xl, ret_vt));
    assert(mreg_is_virtual(op0), "Cannot yet extract from physregs");
    rc := mri_reg_class(op0);
    sc := x86_rc_sub_class_with_sub_reg(rc, idx);
    if sc >= 0 isel_constrain_reg_class(op0, cast(u32) sc, 0);
    fi_build_copy(fi, result, op0, cast(u16) idx);
    return result;
}

// ---------------------------------------------------------------- types

// TLI.getValueType(DL, Ty, /*AllowUnknown=*/true) restricted to simple VTs: .Other when unknown or not simple
fi_value_type :: (t: Type_Id) -> MVT {
    k := type_kind(t);
    if k == {
        case .INT;
            vt := evt_get_integer_vt(type_bits(t));
            if mvt_is_extended(vt) return .Other;
            return vt;
        case .PTR; return .i64;
        case .HALF; return .f16;
        case .BFLOAT; return .bf16;
        case .FLOAT; return .f32;
        case .DOUBLE; return .f64;
        case .X86_FP80; return .f80;
        case .FP128; return .f128;
        case .VECTOR;
            ek := type_kind(type_elem(t));
            elt := ifx ek == .PTR then MVT.i64 else fi_value_type(type_elem(t));
            if elt == .Other return .Other;
            vt := mvt_get_vector_vt(elt, cast(u32) type_count(t));
            if vt == .INVALID_SIMPLE_VALUE_TYPE return .Other;
            return vt;
    }
    return .Other;
}
fi_is_type_legal :: (fi: *Fast_Isel, vt: MVT) -> bool { return vt != .Other && xl_is_type_legal(fi.xl, vt); }

fi_is_instruction :: inline (v: Value_Id) -> bool { return vkind(v) == .INST; }

// ---------------------------------------------------------------- block state

// startNewBlock
fi_start_new_block :: (fi: *Fast_Isel) {
    assert(fi.local_value_map.count == 0, "local values should be cleared after finishing a BB");
    // Instructions are appended to FuncInfo.MBB. If the basic block already contains labels or copies, use the
    // last instruction as the last local value.
    fi.emit_start_pt = mbb(fi.mbb).last;   // MI_NONE when empty
    fi.last_local_value = fi.emit_start_pt;
}

fi_finish_basic_block :: (fi: *Fast_Isel) { fi_flush_local_value_map(fi); }

// MBB->getFirstNonPHI()
fi_first_non_phi :: (b: Mbb) -> Mi {
    i := mbb(b).first;
    while i != MI_NONE && (mi(i).opcode == X86.PHI || mi(i).opcode == X86.G_PHI) i = mi(i).next;
    return i;
}

// findLocalRegDef: the defined register if MI defines exactly one register and uses no other vregs
fi_find_local_reg_def :: (i: Mi) -> Mreg {
    reg_def: Mreg = 0;
    for k: 0..mi_num_operands(i) - 1 {
        o := mi_op(i, k);
        if o.kind != .REGISTER continue;
        if o.flags & MO_DEF {
            if reg_def return 0;
            reg_def = o.reg;
        } else if mreg_is_virtual(o.reg) {
            return 0;   // This is another use of a vreg. Don't delete it.
        }
    }
    return reg_def;
}

fi_is_reg_used_by_phi_nodes :: (fi: *Fast_Isel, def_reg: Mreg) -> bool {
    for fi.fli.phi_nodes_to_update if it.reg == def_reg return true;
    return false;
}

// MRI.use_nodbg_empty
fi_use_nodbg_empty :: (reg: Mreg) -> bool {
    o := mri_reg_list_head(reg);
    while o != MI_NONE {
        op := *mfn.operands[o];
        if !(op.flags & MO_DEF) && !(op.flags & MO_DEBUG) return false;
        o = op.reg_next;
    }
    return true;
}

// flushLocalValueMap
fi_flush_local_value_map :: (fi: *Fast_Isel) {
    // If FastISel bails out, it could leave local value instructions behind that aren't used for anything. Detect
    // and erase those.
    if fi.last_local_value != fi.emit_start_pt {
        // walk from LastLocalValue backwards to (not including) EmitStartPt
        i := fi.last_local_value;
        while i != MI_NONE && i != fi.emit_start_pt {
            prev := mi(i).prev;
            def_reg := fi_find_local_reg_def(i);
            if def_reg && !fi_reg_has_fixups(fi, def_reg) {
                if !fi_is_reg_used_by_phi_nodes(fi, def_reg) && fi_use_nodbg_empty(def_reg) {
                    if fi.emit_start_pt == i fi.emit_start_pt = mi(i).prev;
                    mi_erase(i);
                }
            }
            i = prev;
        }
        // (the debug-location fix-up of the first local value instruction: no debug locations here)
    }
    if fi.local_value_map.count table_reset_keeping_memory(*fi.local_value_map);
    fi.last_local_value = fi.emit_start_pt;
    fi_recompute_insert_pt(fi);
    fi.saved_insert_pt = fi.insert_pt;
}

// recomputeInsertPt
fi_recompute_insert_pt :: (fi: *Fast_Isel) {
    if fi.last_local_value != MI_NONE {
        fi.mbb = mi(fi.last_local_value).parent;
        fi.insert_pt = mi(fi.last_local_value).next;
    } else {
        fi.insert_pt = fi_first_non_phi(fi.mbb);
    }
}

// removeDeadCode(I, E): erase [i, e)
fi_remove_dead_code :: (fi: *Fast_Isel, i_in: Mi, e: Mi) {
    i := i_in;
    while i != e {
        assert(i != MI_NONE, "Invalid iterator!");
        if fi.saved_insert_pt == i fi.saved_insert_pt = e;
        if fi.emit_start_pt == i fi.emit_start_pt = e;
        if fi.last_local_value == i fi.last_local_value = e;
        dead := i;
        i = mi(i).next;
        mi_erase(dead);
        fi_stats.dead += 1;
    }
    fi_recompute_insert_pt(fi);
}

// enterLocalValueArea / leaveLocalValueArea
fi_enter_local_value_area :: (fi: *Fast_Isel) -> Mi {
    old := fi.insert_pt;
    fi_recompute_insert_pt(fi);
    return old;
}
fi_leave_local_value_area :: (fi: *Fast_Isel, old_insert_pt: Mi) {
    // if (FuncInfo.InsertPt != FuncInfo.MBB->begin()) LastLocalValue = &*std::prev(FuncInfo.InsertPt);
    if fi.insert_pt != mbb(fi.mbb).first {
        fi.last_local_value = ifx fi.insert_pt == MI_NONE then mbb(fi.mbb).last else mi(fi.insert_pt).prev;
    }
    fi.insert_pt = old_insert_pt;
}

// removeDeadLocalValueCode
fi_remove_dead_local_value_code :: (fi: *Fast_Isel, saved_last_local_value: Mi) {
    cur := fi.last_local_value;
    if cur != saved_last_local_value {
        first_dead: Mi;
        if saved_last_local_value != MI_NONE first_dead = mi(saved_last_local_value).next;
        else first_dead = fi_first_non_phi(fi.mbb);
        fi.last_local_value = saved_last_local_value;
        fi_remove_dead_code(fi, first_dead, fi.insert_pt);
    }
}

Fi_Stats :: struct { selected: s64; failed: s64; failed_calls: s64; failed_arguments: s64; dead: s64; independent: s64; target: s64; dag_blocks: s64; fast_blocks: s64; }
fi_stats: Fi_Stats;

// ---------------------------------------------------------------- values

// getRegForValue
fi_get_reg_for_value :: (fi: *Fast_Isel, v: Value_Id) -> Mreg {
    vt := fi_value_type(vtype(v));
    // Don't handle non-simple values in FastISel.
    if vt == .Other return 0;
    // Ignore illegal types. We must do this before looking up the value in ValueMap because Arguments are given
    // virtual registers regardless of whether FastISel can handle them.
    if !fi_is_type_legal(fi, vt) {
        // Handle integer promotions, though, because they're common and easy.
        if vt == .i1 || vt == .i8 || vt == .i16 vt = .i8;   // getTypeToTransformTo (i1 -> i8; i8 / i16 are legal)
        else return 0;
    }
    // Look up the value to see if we already have a register for it.
    reg := fi_look_up_reg_for_value(fi, v);
    if reg return reg;
    // In bottom-up mode, just create the virtual register which will be used to hold the value. It will be
    // materialized later.
    if fi_is_instruction(v) && (inst_op(v) != .ALLOCA || !table_contains(*fi.fli.static_alloca_map, v))
        return fli_initialize_reg_for_value(fi.fli, v);
    save := fi_enter_local_value_area(fi);
    // Materialize the value in a register. Emit any instructions in the local value area.
    reg = fi_materialize_reg_for_value(fi, v, vt);
    fi_leave_local_value_area(fi, save);
    return reg;
}

// lookUpRegForValue
fi_look_up_reg_for_value :: (fi: *Fast_Isel, v: Value_Id) -> Mreg {
    found, r := table_find(*fi.fli.value_map, v);
    if found return r;
    found2, r2 := table_find(*fi.local_value_map, v);
    if found2 return r2;
    return 0;
}

// materializeRegForValue
fi_materialize_reg_for_value :: (fi: *Fast_Isel, v: Value_Id, vt: MVT) -> Mreg {
    reg: Mreg = 0;
    // Give the target-specific code a try first.
    if is_constant_kind(vkind(v)) reg = fi_x86_materialize_constant(fi, v);
    // If target-specific code couldn't or didn't want to handle the value, then give target-independent code a try.
    if !reg reg = fi_materialize_constant(fi, v, vt);
    // Don't cache constant materializations in the general ValueMap. To do so would require tracking what uses
    // they dominate.
    if reg {
        table_set(*fi.local_value_map, v, reg);
        fi.last_local_value = mri_vreg_def(reg);
    }
    return reg;
}

// materializeConstant
fi_materialize_constant :: (fi: *Fast_Isel, v: Value_Id, vt: MVT) -> Mreg {
    reg: Mreg = 0;
    k := vkind(v);
    if k == .C_INT {
        if type_bits(vtype(v)) <= 64 || fi_active_bits(v) <= 64
            reg = fi_fast_emit_i(fi, vt, vt, ISD.Constant, const_int_zext(v));
    } else if k == .INST && inst_op(v) == .ALLOCA {
        reg = fi_x86_materialize_alloca(fi, v);
    } else if k == .C_NULL {
        // Translate this as an integer zero so that it can be local-CSE'd with actual integer zeros.
        reg = fi_get_reg_for_value(fi, const_int(ir.t_i64, 0));
    } else if k == .C_FP || (k == .C_ZERO && type_is_fp(vtype(v))) {
        if fi_is_fp_zero(v) reg = fi_x86_materialize_float_zero(fi, v);
        else reg = fi_fast_emit_f(fi, vt, vt, ISD.ConstantFP, v);
        if !reg {
            // Try to emit the constant by using an integer constant with a cast.
            exact, ival := fi_fp_to_int_exact(v);
            if exact {
                int_reg := fi_get_reg_for_value(fi, const_int(ir.t_i64, cast,no_check(u64) ival));
                if int_reg reg = fi_fast_emit_r(fi, .i64, vt, ISD.SINT_TO_FP, int_reg);
            }
        }
    } else if k == .C_EXPR || k == .INST {
        // Operator: selectOperator, else (an Instruction) the target's fastSelectInstruction
        if !fi_select_operator(fi, v, sdb_opc(v)) {
            if k != .INST || !fi_x86_select_instruction(fi, v) return 0;
        }
        reg = fi_look_up_reg_for_value(fi, v);
    } else if k == .C_UNDEF || k == .C_POISON {
        reg = fi_create_result_reg(fi, sd_reg_class_for(fi.xl, vt));
        fi_build_def(fi, X86.IMPLICIT_DEF, reg);
    }
    return reg;
}

fi_active_bits :: (v: Value_Id) -> u32 {
    bits := type_bits(vtype(v));
    nw := (bits + 63) / 64;
    w := nw;
    while w > 0 {
        x := ir.words[ir.v_aux[v] + w - 1];
        if x {
            lz: u32 = 0;
            while lz < 64 && !(x & ((cast(u64) 1) << (63 - lz))) lz += 1;
            return (w - 1) * 64 + 64 - lz;
        }
        w -= 1;
    }
    return 0;
}

type_is_fp :: (t: Type_Id) -> bool {
    k := type_kind(t);
    return k == .HALF || k == .BFLOAT || k == .FLOAT || k == .DOUBLE || k == .X86_FP80 || k == .FP128;
}

// updateValueMap
fi_update_value_map :: (fi: *Fast_Isel, i: Value_Id, reg: Mreg, num_regs: u32 = 1) {
    if !fi_is_instruction(i) {
        table_set(*fi.local_value_map, i, reg);
        return;
    }
    slot, added := find_or_add(*fi.fli.value_map, i);
    if added || slot.* == 0 {
        slot.* = reg;   // Use the new register.
    } else if reg != slot.* {
        // Arrange for uses of AssignedReg to be replaced by uses of Reg.
        for k: 0..num_regs - 1 {
            fi_set_reg_fixup(fi, slot.* + k, reg + k);
            fi_set_reg_has_fixups(fi, reg + k);
        }
        slot.* = reg;
    }
}
fi_set_reg_fixup :: (fi: *Fast_Isel, from: Mreg, to: Mreg) {
    assert(mreg_is_virtual(from));
    x := mreg_virt_index(from);
    fi_fixup_rows_grow(fi, x);
    p := fi.fixup_pos[x];
    if p { fi.reg_fixups[p - 1].to = to; return; }
    array_add(*fi.reg_fixups, .{from, to});
    fi.fixup_pos[x] = cast(u32) fi.reg_fixups.count;
}
// the register that from is to be replaced by (RegFixups.find), or 0
fi_reg_fixup_of :: inline (fi: *Fast_Isel, from: Mreg) -> Mreg {
    if !mreg_is_virtual(from) return 0;
    x := mreg_virt_index(from);
    if x >= fi.fixup_pos.count return 0;
    p := fi.fixup_pos[x];
    return ifx p then fi.reg_fixups[p - 1].to else 0;
}
fi_reg_has_fixups :: inline (fi: *Fast_Isel, r: Mreg) -> bool {
    if !mreg_is_virtual(r) return false;
    x := mreg_virt_index(r);
    return x < fi.regs_with_fixups.count && fi.regs_with_fixups[x];
}
fi_set_reg_has_fixups :: (fi: *Fast_Isel, r: Mreg) {
    assert(mreg_is_virtual(r));
    x := mreg_virt_index(r);
    fi_fixup_rows_grow(fi, x);
    fi.regs_with_fixups[x] = true;
}
fi_fixup_rows_grow :: (fi: *Fast_Isel, x: u32) {
    if x < fi.fixup_pos.count return;
    old := fi.fixup_pos.count;
    n := max(cast(s64) x + 1, old * 2, 256);
    array_resize(*fi.fixup_pos, n, initialize = false);
    array_resize(*fi.regs_with_fixups, n, initialize = false);
    memset(fi.fixup_pos.data + old, 0, (n - old) * size_of(u32));
    memset(fi.regs_with_fixups.data + old, 0, n - old);
}
fi_free_fixups :: (fi: *Fast_Isel) {
    array_free(fi.fixup_pos); array_free(fi.regs_with_fixups); array_free(fi.reg_fixups);
}

// getRegForGEPIndex
fi_get_reg_for_gep_index :: (fi: *Fast_Isel, ptr_vt: MVT, idx: Value_Id) -> Mreg {
    idxn := fi_get_reg_for_value(fi, idx);
    if !idxn return 0;   // Unhandled operand. Halt "fast" selection and bail.
    // If the index is smaller or larger than intptr_t, truncate or extend it.
    idx_vt := sd_value_type(vtype(idx));
    ib := mvt_size_in_bits(idx_vt); pb := mvt_size_in_bits(ptr_vt);
    if ib < pb idxn = fi_fast_emit_r(fi, idx_vt, ptr_vt, ISD.SIGN_EXTEND, idxn);
    else if ib > pb idxn = fi_fast_emit_r(fi, idx_vt, ptr_vt, ISD.TRUNCATE, idxn);
    return idxn;
}

// fastEmit_ri_: fastEmit_ri, else materialize the immediate and fastEmit_rr
fi_fast_emit_ri_ :: (fi: *Fast_Isel, vt: MVT, opcode_in: u32, op0: Mreg, imm_in: u64, imm_type: MVT) -> Mreg {
    opcode := opcode_in;
    imm := imm_in;
    // If this is a multiply by a power of two, emit this as a shift left.
    if opcode == ISD.MUL && fi_is_pow2(imm) { opcode = ISD.SHL; imm = fi_log2(imm); }
    else if opcode == ISD.UDIV && fi_is_pow2(imm) { opcode = ISD.SRL; imm = fi_log2(imm); }   // div x, 8 -> srl x, 3
    // Horrible hack (to be removed), check to make sure shift amounts are in-range.
    if (opcode == ISD.SHL || opcode == ISD.SRA || opcode == ISD.SRL) && imm >= mvt_size_in_bits(vt) return 0;
    // First check if immediate type is legal. If not, we can't use the ri form.
    result := fi_fast_emit_ri(fi, vt, vt, opcode, op0, imm);
    if result return result;
    material := fi_fast_emit_i(fi, imm_type, imm_type, ISD.Constant, imm);
    if !material {
        // This is a bit ugly/slow, but failing here means falling out of fast-isel, which would be very slow.
        bits := mvt_size_in_bits(vt);
        t := type_int(bits);
        v := imm;
        if bits < 64 v &= ((cast(u64) 1) << bits) - 1;
        material = fi_get_reg_for_value(fi, const_int(t, v));
        if !material return 0;
    }
    return fi_fast_emit_rr(fi, vt, vt, opcode, op0, material);
}

fi_is_pow2 :: inline (x: u64) -> bool { return x != 0 && (x & (x - 1)) == 0; }
fi_log2 :: (x: u64) -> u64 { r: u64 = 0; while (x >> (r + 1)) != 0 r += 1; return r; }

// fastEmitZExtFromI1
fi_fast_emit_zext_from_i1 :: (fi: *Fast_Isel, vt: MVT, op0: Mreg) -> Mreg { return fi_fast_emit_ri(fi, vt, vt, ISD.AND, op0, 1); }

// ---------------------------------------------------------------- selection

FI_IID_TRAP :: #run iid_by_name("llvm.trap");

// selectInstruction
fi_select_instruction :: (fi: *Fast_Isel, i: Value_Id) -> bool {
    // Flush the local value map before starting each instruction. This improves locality and debugging, and can
    // reduce spills. Reuse of values across IR instructions is relatively uncommon.
    fi_flush_local_value_map(fi);
    saved_last_local_value := fi.last_local_value;
    o := inst_op(i);
    // Just before the terminator instruction, insert instructions to feed PHI nodes in successor blocks.
    if is_terminator(o) {
        if !fi_handle_phi_nodes_in_successor_blocks(fi, inst_block(i)) {
            // PHI node handling may have generated local value instructions, even though it failed to handle all
            // PHI nodes. We remove these instructions because SelectionDAGISel will generate them again.
            fi_remove_dead_local_value_code(fi, saved_last_local_value);
            return false;
        }
    }
    // FastISel does not handle any operand bundles except OB_funclet.
    if (o == .CALL || o == .INVOKE || o == .CALLBR) && inst(i).nidx != 0 && !fi_only_funclet_bundles(i) return false;
    fi.saved_insert_pt = fi.insert_pt;
    if o == .CALL {
        // Don't handle Intrinsic::trap if a trap function is specified.
        f := called_function(i);
        if f != NONE && call_iid(i) == FI_IID_TRAP && call_has_fn_attr_str(i, "trap-func-name") return false;
    }
    // First, try doing target-independent selection.
    if fi_select_operator(fi, i, o) {
        fi_stats.independent += 1;
        return true;
    }
    // Remove dead code.
    fi_recompute_insert_pt(fi);
    if fi.saved_insert_pt != fi.insert_pt fi_remove_dead_code(fi, fi.insert_pt, fi.saved_insert_pt);
    fi.saved_insert_pt = fi.insert_pt;
    // Next, try calling the target to attempt to handle the instruction.
    if fi_x86_select_instruction(fi, i) {
        fi_stats.target += 1;
        return true;
    }
    // Remove dead code.
    fi_recompute_insert_pt(fi);
    if fi.saved_insert_pt != fi.insert_pt fi_remove_dead_code(fi, fi.insert_pt, fi.saved_insert_pt);
    // Undo phi node updates, because they will be added again by SelectionDAG.
    if is_terminator(o) {
        // PHI node handling may have generated local value instructions. We remove them because SelectionDAGISel
        // will generate them again.
        fi_remove_dead_local_value_code(fi, saved_last_local_value);
        fi.fli.phi_nodes_to_update.count = fi.orig_num_phi_nodes_to_update;
    }
    return false;
}

fi_only_funclet_bundles :: (i: Value_Id) -> bool { return false; }   // (bundles other than funclet: not handled)

// fastEmitBranch: an unconditional branch to msucc unless it is the fall-through successor; updates the CFG
fi_fast_emit_branch :: (fi: *Fast_Isel, msucc: Mbb) {
    bb := mbb(fi.mbb).ir_block;
    block_has_multiple_instrs := block_first(bb) != block(bb).last;
    if block_has_multiple_instrs && mbb(fi.mbb).next == msucc {
        // For more accurate line information if this is the only non-debug instruction in the block then emit it,
        // otherwise we have the unconditional fall-through case, which needs no instructions.
    } else {
        // The unconditional branch case: TII.insertBranch
        j := fi_build(fi, X86.JMP_1);
        mi_add_mbb(j, msucc);
    }
    if fi.fli.bpi mbb_add_successor(fi.mbb, msucc, bpi_edge_probability(fi.fli.bpi, bb, mbb(msucc).ir_block));
    else mbb_add_successor_without_prob(fi.mbb, msucc);
}

// finishCondBranch
fi_finish_cond_branch :: (fi: *Fast_Isel, branch_bb: Value_Id, true_mbb: Mbb, false_mbb: Mbb) {
    // Add TrueMBB as successor unless it is equal to the FalseMBB: This can happen in degenerate IR and MachineIR
    // forbids to have a block twice in the successor/predecessor lists.
    if true_mbb != false_mbb {
        if fi.fli.bpi mbb_add_successor(fi.mbb, true_mbb, bpi_edge_probability(fi.fli.bpi, branch_bb, mbb(true_mbb).ir_block));
        else mbb_add_successor_without_prob(fi.mbb, true_mbb);
    }
    fi_fast_emit_branch(fi, false_mbb);
}

// selectBinaryOp
fi_select_binary_op :: (fi: *Fast_Isel, i: Value_Id, isd_opcode_in: u32) -> bool {
    isd_opcode := isd_opcode_in;
    vt := fi_value_type(vtype(i));
    if vt == .Other return false;   // Unhandled type. Halt "fast" selection and bail.
    // We only handle legal types.
    if !fi_is_type_legal(fi, vt) {
        // MVT::i1 is special. Allow AND, OR, or XOR because they don't require additional zeroing, which makes
        // them easy.
        if vt == .i1 && (isd_opcode == ISD.AND || isd_opcode == ISD.OR || isd_opcode == ISD.XOR) vt = .i8;
        else return false;
    }
    op0v := op(i, 0); op1v := op(i, 1);
    // Check if the first operand is a constant, and handle it as "ri". At -O0, we don't have anything that
    // canonicalizes operand order.
    if vkind(op0v) == .C_INT && fi_is_instruction(i) && is_commutative_op(inst_op(i)) {
        op1 := fi_get_reg_for_value(fi, op1v);
        if !op1 return false;
        result := fi_fast_emit_ri_(fi, vt, isd_opcode, op1, const_int_zext(op0v), vt);
        if !result return false;
        fi_update_value_map(fi, i, result);
        return true;
    }
    op0 := fi_get_reg_for_value(fi, op0v);
    if !op0 return false;   // Unhandled operand. Halt "fast" selection and bail.
    // Check if the second operand is a constant and handle it appropriately.
    if vkind(op1v) == .C_INT {
        imm := cast,no_check(u64) fi_const_sext64(op1v);
        // Transform "sdiv exact X, 8" -> "sra X, 3".
        o := sdb_opc(i);
        if isd_opcode == ISD.SDIV && (o == .SDIV) && (sdb_row(i).flags & F_EXACT) && fi_is_pow2(imm) {
            imm = fi_log2(imm);
            isd_opcode = ISD.SRA;
        }
        // Transform "urem x, pow2" -> "and x, pow2-1".
        if isd_opcode == ISD.UREM && fi_is_pow2(imm) {
            imm -= 1;
            isd_opcode = ISD.AND;
        }
        result := fi_fast_emit_ri_(fi, vt, isd_opcode, op0, imm, vt);
        if !result return false;
        fi_update_value_map(fi, i, result);
        return true;
    }
    op1 := fi_get_reg_for_value(fi, op1v);
    if !op1 return false;   // Unhandled operand. Halt "fast" selection and bail.
    // Now we have both operands in registers. Emit the instruction.
    result := fi_fast_emit_rr(fi, vt, vt, isd_opcode, op0, op1);
    if !result return false;
    fi_update_value_map(fi, i, result);
    return true;
}

// ConstantInt::getSExtValue (the low 64 bits sign-extended from the type width when narrower)
fi_const_sext64 :: (v: Value_Id) -> s64 {
    bits := type_bits(vtype(v));
    if bits >= 64 return cast,no_check(s64) ir.words[ir.v_aux[v]];
    return const_int_sext(v);
}

// selectGetElementPtr
fi_select_get_element_ptr :: (fi: *Fast_Isel, i: Value_Id) -> bool {
    n := fi_get_reg_for_value(fi, op(i, 0));
    if !n return false;   // Unhandled operand. Halt "fast" selection and bail.
    // FIXME: The code below does not handle vector GEPs. Halt "fast" selection and bail.
    if type_kind(vtype(i)) == .VECTOR return false;
    // Keep a running tab of the total offset to coalesce multiple N = N + Offset into a single N = N + TotalOffset.
    total_offs: u64 = 0;
    max_offs: u64 = 2048;
    vt := fi_value_type(vtype(i));
    ty := sdb_row(i).ty2;
    for k: 1..cast(s64) nops(i) - 1 {
        idx := op(i, cast(u32) k);
        if k > 1 && type_kind(ty) == .STRUCT {
            field := const_int_zext(idx);
            if field {
                // N = N + Offset
                total_offs += dl_struct_offset(ty, cast(u32) field);
                if total_offs >= max_offs {
                    n = fi_fast_emit_ri_(fi, vt, ISD.ADD, n, total_offs, vt);
                    if !n return false;
                    total_offs = 0;
                }
            }
            ty = ir.type_list[ir.types[ty].sub + cast(u32) field];
            continue;
        }
        elt_ty := ty;
        if k > 1 {
            if type_kind(ty) != .ARRAY && type_kind(ty) != .VECTOR return false;
            elt_ty = ir.type_list[ir.types[ty].sub];
        }
        ty = elt_ty;
        stride := dl_type_alloc_size(elt_ty);   // getSequentialElementStride
        // If this is a constant subscript, handle it quickly.
        if vkind(idx) == .C_INT {
            if fi_const_is_zero(idx) continue;
            // N = N + Offset
            idxn := fi_const_sext64(idx);
            total_offs += stride * cast,no_check(u64) idxn;
            if total_offs >= max_offs {
                n = fi_fast_emit_ri_(fi, vt, ISD.ADD, n, total_offs, vt);
                if !n return false;
                total_offs = 0;
            }
            continue;
        }
        if total_offs {
            n = fi_fast_emit_ri_(fi, vt, ISD.ADD, n, total_offs, vt);
            if !n return false;
            total_offs = 0;
        }
        // N = N + Idx * ElementSize;
        idxn := fi_get_reg_for_gep_index(fi, vt, idx);
        if !idxn return false;
        if stride != 1 {
            idxn = fi_fast_emit_ri_(fi, vt, ISD.MUL, idxn, stride, vt);
            if !idxn return false;
        }
        n = fi_fast_emit_rr(fi, vt, vt, ISD.ADD, n, idxn);
        if !n return false;
    }
    if total_offs {
        n = fi_fast_emit_ri_(fi, vt, ISD.ADD, n, total_offs, vt);
        if !n return false;
    }
    fi_update_value_map(fi, i, n);
    return true;
}

fi_const_is_zero :: (v: Value_Id) -> bool {
    bits := type_bits(vtype(v));
    nw := (bits + 63) / 64;
    for w: 0..cast(s64) nw - 1 if ir.words[ir.v_aux[v] + cast(u32) w] != 0 return false;
    return true;
}

FI_IID_LIFETIME_START :: #run iid_by_name("llvm.lifetime.start");
FI_IID_LIFETIME_END :: #run iid_by_name("llvm.lifetime.end");
FI_IID_DONOTHING :: #run iid_by_name("llvm.donothing");
FI_IID_SIDEEFFECT :: #run iid_by_name("llvm.sideeffect");
FI_IID_ASSUME :: #run iid_by_name("llvm.assume");
FI_IID_NOALIAS_SCOPE_DECL :: #run iid_by_name("llvm.experimental.noalias.scope.decl");
FI_IID_EXPECT :: #run iid_by_name("llvm.expect");
FI_IID_EXPECT_PROB :: #run iid_by_name("llvm.expect.with.probability");
FI_IID_LAUNDER :: #run iid_by_name("llvm.launder.invariant.group");
FI_IID_STRIP :: #run iid_by_name("llvm.strip.invariant.group");
FI_IID_ALLOW_RUNTIME :: #run iid_by_name("llvm.allow.runtime.check");
FI_IID_ALLOW_UBSAN :: #run iid_by_name("llvm.allow.ubsan.check");

// selectCall
fi_select_call :: (fi: *Fast_Isel, i: Value_Id) -> bool {
    callee := callee_operand(i);
    // Handle simple inline asms: only with an empty constraint string (not handled here: fall back)
    if vkind(callee) == .INLINE_ASM return false;
    // Handle intrinsic function calls.
    iid := call_iid(i);
    if iid != NOT_INTRINSIC return fi_select_intrinsic_call(fi, i, iid);
    return fi_lower_call(fi, i);
}

// selectIntrinsicCall
fi_select_intrinsic_call :: (fi: *Fast_Isel, i: Value_Id, iid: Intrinsic_Id) -> bool {
    if iid == {
      // At -O0 we don't care about the lifetime intrinsics.
      case FI_IID_LIFETIME_START; #through;
      case FI_IID_LIFETIME_END; #through;
      case FI_IID_DONOTHING; #through;
      case FI_IID_SIDEEFFECT; #through;
      case FI_IID_ASSUME; #through;
      case FI_IID_NOALIAS_SCOPE_DECL;
        return true;
      case FI_IID_ALLOW_RUNTIME; #through;
      case FI_IID_ALLOW_UBSAN;
        r := fi_get_reg_for_value(fi, const_int(vtype(i), 1));
        if !r return false;
        fi_update_value_map(fi, i, r);
        return true;
      case FI_IID_LAUNDER; #through;
      case FI_IID_STRIP; #through;
      case FI_IID_EXPECT; #through;
      case FI_IID_EXPECT_PROB;
        r := fi_get_reg_for_value(fi, op(i, 0));
        if !r return false;
        fi_update_value_map(fi, i, r);
        return true;
    }
    return fi_x86_lower_intrinsic_call(fi, i, iid);
}

// selectCast
fi_select_cast :: (fi: *Fast_Isel, i: Value_Id, opcode: u32) -> bool {
    src_vt := fi_value_type(vtype(op(i, 0)));
    dst_vt := fi_value_type(vtype(i));
    if src_vt == .Other || dst_vt == .Other return false;
    // Check if the destination type is legal.
    if !fi_is_type_legal(fi, dst_vt) return false;
    // Check if the source operand is legal.
    if !fi_is_type_legal(fi, src_vt) return false;
    input := fi_get_reg_for_value(fi, op(i, 0));
    if !input return false;
    result := fi_fast_emit_r(fi, src_vt, dst_vt, opcode, input);
    if !result return false;
    fi_update_value_map(fi, i, result);
    return true;
}

// selectBitCast
fi_select_bit_cast :: (fi: *Fast_Isel, i: Value_Id) -> bool {
    src_vt := fi_value_type(vtype(op(i, 0)));
    dst_vt := fi_value_type(vtype(i));
    if src_vt == .Other || dst_vt == .Other || !fi_is_type_legal(fi, src_vt) || !fi_is_type_legal(fi, dst_vt) return false;
    op0 := fi_get_reg_for_value(fi, op(i, 0));
    if !op0 return false;
    // If the bitcast doesn't change the type, just use the operand value.
    if src_vt == dst_vt { fi_update_value_map(fi, i, op0); return true; }
    // Otherwise, select a BITCAST opcode.
    result := fi_fast_emit_r(fi, src_vt, dst_vt, ISD.BITCAST, op0);
    if !result return false;
    fi_update_value_map(fi, i, result);
    return true;
}

// selectFreeze
fi_select_freeze :: (fi: *Fast_Isel, i: Value_Id) -> bool {
    reg := fi_get_reg_for_value(fi, op(i, 0));
    if !reg return false;
    ty := fi_value_type(vtype(op(i, 0)));
    if ty == .Other || !fi_is_type_legal(fi, ty) return false;
    result := fi_create_result_reg(fi, sd_reg_class_for(fi.xl, ty));
    fi_build_copy(fi, result, reg);
    fi_update_value_map(fi, i, result);
    return true;
}

// selectFNeg (target-independent part: X86 has no ISD::FNEG fastEmit_r pattern for scalars; the integer xor path)
fi_select_fneg :: (fi: *Fast_Isel, i: Value_Id, in_v: Value_Id) -> bool {
    op_reg := fi_get_reg_for_value(fi, in_v);
    if !op_reg return false;
    vt := fi_value_type(vtype(i));
    if vt == .Other return false;
    // If the target has ISD::FNEG, use it.
    result := fi_fast_emit_r(fi, vt, vt, ISD.FNEG, op_reg);
    if result { fi_update_value_map(fi, i, result); return true; }
    // Bitcast the value to integer, twiddle the sign bit with xor, and then bitcast it back to floating-point.
    if mvt_size_in_bits(vt) > 64 return false;
    int_vt := evt_get_integer_vt(mvt_size_in_bits(vt));
    if !fi_is_type_legal(fi, int_vt) return false;
    int_reg := fi_fast_emit_r(fi, vt, int_vt, ISD.BITCAST, op_reg);
    if !int_reg return false;
    int_result := fi_fast_emit_ri_(fi, int_vt, ISD.XOR, int_reg, (cast(u64) 1) << (mvt_size_in_bits(vt) - 1), int_vt);
    if !int_result return false;
    result = fi_fast_emit_r(fi, int_vt, vt, ISD.BITCAST, int_result);
    if !result return false;
    fi_update_value_map(fi, i, result);
    return true;
}

// selectExtractValue
fi_select_extract_value :: (fi: *Fast_Isel, i: Value_Id) -> bool {
    if vkind(i) != .INST return false;
    // Make sure we only try to handle extracts with a legal result. But also allow i1 because it's easy.
    vt := fi_value_type(vtype(i));
    if vt == .Other return false;
    if !fi_is_type_legal(fi, vt) && vt != .i1 return false;
    op0 := op(i, 0);
    agg_ty := vtype(op0);
    // Get the base result register.
    result: Mreg;
    found, r := table_find(*fi.fli.value_map, op0);
    if found result = r;
    else if fi_is_instruction(op0) result = fli_initialize_reg_for_value(fi.fli, op0);
    else return false;   // fast-isel can't handle aggregate constants at the moment
    // Get the actual result register, which is an offset from the base register.
    vt_index := fi_compute_linear_index(agg_ty, i);
    vts: [..] MVT; vts.allocator = temp;
    sd_compute_value_vts(agg_ty, *vts);
    for k: 0..cast(s64) vt_index - 1 result += sd_num_registers(vts[k]);
    fi_update_value_map(fi, i, result);
    return true;
}

// ComputeLinearIndex(AggTy, EVI->getIndices())
fi_compute_linear_index :: (agg_ty: Type_Id, evi: Value_Id) -> u32 {
    ty := agg_ty;
    cur: u32 = 0;
    for k: 0..cast(s64) inst(evi).nidx - 1 {
        idx := ir.u32_pool[inst(evi).idx + cast(u32) k];
        if type_kind(ty) == .STRUCT {
            row := *ir.types[ty];
            for f: 0..cast(s64) idx - 1 cur += fi_num_leaf_values(ir.type_list[row.sub + cast(u32) f]);
            ty = ir.type_list[row.sub + idx];
        } else {
            elt := ir.type_list[ir.types[ty].sub];
            cur += idx * fi_num_leaf_values(elt);
            ty = elt;
        }
    }
    return cur;
}
fi_num_leaf_values :: (t: Type_Id) -> u32 {
    k := type_kind(t);
    if k == .STRUCT {
        row := *ir.types[t];
        n: u32 = 0;
        for f: 0..cast(s64) row.nsub - 1 n += fi_num_leaf_values(ir.type_list[row.sub + cast(u32) f]);
        return n;
    }
    if k == .ARRAY return cast(u32) ir.types[t].a * fi_num_leaf_values(ir.type_list[ir.types[t].sub]);
    if k == .VOID return 0;
    return 1;
}

// selectOperator
fi_select_operator :: (fi: *Fast_Isel, i: Value_Id, o: Opcode) -> bool {
    if o == {
      case .ADD; return fi_select_binary_op(fi, i, ISD.ADD);
      case .FADD; return fi_select_binary_op(fi, i, ISD.FADD);
      case .SUB; return fi_select_binary_op(fi, i, ISD.SUB);
      case .FSUB; return fi_select_binary_op(fi, i, ISD.FSUB);
      case .MUL; return fi_select_binary_op(fi, i, ISD.MUL);
      case .FMUL; return fi_select_binary_op(fi, i, ISD.FMUL);
      case .SDIV; return fi_select_binary_op(fi, i, ISD.SDIV);
      case .UDIV; return fi_select_binary_op(fi, i, ISD.UDIV);
      case .FDIV; return fi_select_binary_op(fi, i, ISD.FDIV);
      case .SREM; return fi_select_binary_op(fi, i, ISD.SREM);
      case .UREM; return fi_select_binary_op(fi, i, ISD.UREM);
      case .FREM; return fi_select_binary_op(fi, i, ISD.FREM);
      case .SHL; return fi_select_binary_op(fi, i, ISD.SHL);
      case .LSHR; return fi_select_binary_op(fi, i, ISD.SRL);
      case .ASHR; return fi_select_binary_op(fi, i, ISD.SRA);
      case .AND; return fi_select_binary_op(fi, i, ISD.AND);
      case .OR; return fi_select_binary_op(fi, i, ISD.OR);
      case .XOR; return fi_select_binary_op(fi, i, ISD.XOR);
      case .FNEG; return fi_select_fneg(fi, i, op(i, 0));
      case .GEP; return fi_select_get_element_ptr(fi, i);
      case .BR;
        fi_fast_emit_branch(fi, fli_get_mbb(fi.fli, op(i, 0)));
        return true;
      case .UNREACHABLE;
        // shouldLowerToTrap(TrapUnreachable = false on x86-64 ELF, NoTrapAfterNoreturn): no code
        return true;
      case .ALLOCA;
        // FunctionLowering has the static-sized case covered.
        if table_contains(*fi.fli.static_alloca_map, i) return true;
        return false;   // Dynamic-sized alloca is not handled yet.
      case .CALL; return fi_select_call(fi, i);
      case .BITCAST; return fi_select_bit_cast(fi, i);
      case .FPTOSI; return fi_select_cast(fi, i, ISD.FP_TO_SINT);
      case .ZEXT; return fi_select_cast(fi, i, ISD.ZERO_EXTEND);
      case .SEXT; return fi_select_cast(fi, i, ISD.SIGN_EXTEND);
      case .TRUNC; return fi_select_cast(fi, i, ISD.TRUNCATE);
      case .SITOFP; return fi_select_cast(fi, i, ISD.SINT_TO_FP);
      case .INTTOPTR; #through;
      case .PTRTOINT; #through;
      case .PTRTOADDR;
        src_vt := fi_value_type(vtype(op(i, 0)));
        dst_vt := fi_value_type(vtype(i));
        if src_vt == .Other || dst_vt == .Other return false;
        if mvt_size_in_bits(dst_vt) > mvt_size_in_bits(src_vt) return fi_select_cast(fi, i, ISD.ZERO_EXTEND);
        if mvt_size_in_bits(dst_vt) < mvt_size_in_bits(src_vt) return fi_select_cast(fi, i, ISD.TRUNCATE);
        reg := fi_get_reg_for_value(fi, op(i, 0));
        if !reg return false;
        fi_update_value_map(fi, i, reg);
        return true;
      case .EXTRACTVALUE; return fi_select_extract_value(fi, i);
      case .FREEZE; return fi_select_freeze(fi, i);
      case .PHI; fatal("FastISel shouldn't visit PHI nodes!");
    }
    // Unhandled instruction. Halt "fast" selection and bail.
    return false;
}

// handlePHINodesInSuccessorBlocks
fi_handle_phi_nodes_in_successor_blocks :: (fi: *Fast_Isel, bb: Value_Id) -> bool {
    fli := fi.fli;
    fi.orig_num_phi_nodes_to_update = fli.phi_nodes_to_update.count;
    t := block_terminator(bb);
    handled: [8] Mbb; nhandled := 0;
    handled_tab: Table(Mbb, bool); handled_tab.allocator = temp;
    // Check successor nodes' PHI nodes that expect a constant to be available from this block.
    for si: 0..cast(s64) num_successors(t) - 1 {
        succ := get_successor(t, cast(u32) si);
        first := block_first(succ);
        if first == NONE || inst_op(first) != .PHI continue;
        succ_mbb := fli_get_mbb(fli, succ);
        // If this terminator has multiple identical successors (common for switches), only handle each succ once.
        seen := false;
        if nhandled < handled.count {
            for k: 0..nhandled - 1 if handled[k] == succ_mbb { seen = true; break; }
            if !seen { handled[nhandled] = succ_mbb; nhandled += 1; }
        } else {
            for k: 0..handled.count - 1 if handled[k] == succ_mbb { seen = true; break; }
            if !seen { _, added := find_or_add(*handled_tab, succ_mbb); seen = !added; }
        }
        if seen continue;
        mbbi := mbb(succ_mbb).first;
        // At this point we know that there is a 1-1 correspondence between LLVM PHI nodes and Machine PHI nodes,
        // but the incoming operands have not been emitted yet.
        for pn: block_insts(succ) {
            if inst_op(pn) != .PHI break;
            // Ignore dead phi's.
            if !has_uses(pn) continue;
            // Only handle legal types.
            vt := fi_value_type(vtype(pn));
            if vt == .Other || !fi_is_type_legal(fi, vt) {
                // Handle integer promotions, though, because they're common and easy.
                if !(vt == .i1 || vt == .i8 || vt == .i16) {
                    fli.phi_nodes_to_update.count = fi.orig_num_phi_nodes_to_update;
                    return false;
                }
            }
            phi_op := sd_phi_incoming_for_block(pn, bb);
            reg := fi_get_reg_for_value(fi, phi_op);
            if !reg {
                fli.phi_nodes_to_update.count = fi.orig_num_phi_nodes_to_update;
                return false;
            }
            array_add(*fli.phi_nodes_to_update, .{ pn, 0, reg, mbbi });
            mbbi = mi(mbbi).next;
        }
    }
    return true;
}

// tryToFoldLoad
fi_try_to_fold_load :: (fi: *Fast_Isel, li: Value_Id, fold_inst: Value_Id) -> bool {
    assert(has_one_use(li), "tryToFoldLoad expected a LoadInst with a single use");
    // We know that the load has a single use, but don't know what it is. If it isn't one of the folded
    // instructions, then we can't succeed here. Handle this by scanning the single-use users of the load until
    // we get to FoldInst.
    max_users := 6;   // Don't scan down huge single-use chains of instrs.
    the_user := first_user(li);
    while the_user != fold_inst && vkind(the_user) == .INST && inst_block(the_user) == inst_block(fold_inst) {
        max_users -= 1;
        if max_users == 0 break;
        // If there are multiple or no uses of this instruction, then bail out.
        if !has_one_use(the_user) return false;
        the_user = first_user(the_user);
    }
    // If we didn't find the fold instruction, then we failed to collapse the sequence.
    if the_user != fold_inst return false;
    // Don't try to fold ordered loads. Target has to deal with alignment constraints and synchronization.
    if inst(li).ord1 > 1 || (inst(li).flags & F_VOLATILE) return false;   // !isUnordered (atomic ordering above unordered, or volatile)
    // Figure out which vreg this is going into. If there is no assigned vreg yet then there actually was no
    // reference to it. Perhaps the load is referenced by a dead instruction.
    load_reg := fi_get_reg_for_value(fi, li);
    if !load_reg return false;
    // We can't fold if this vreg has no uses or more than one use. Multiple uses may mean that the instruction
    // got lowered to multiple MIs, or the use of the loaded value ended up being multiple operands of the result.
    o := mri_reg_list_head(load_reg);
    if o == MI_NONE || mfn.operands[o].reg_next != MI_NONE return false;   // MRI.hasOneUse (any operand)
    if mfn.operands[o].flags & MO_DEF return false;
    // If the register has fixups, there may be additional uses through a different alias of the register.
    if fi_reg_has_fixups(fi, load_reg) return false;
    user := mfn.operands[o].parent;
    // Set the insertion point properly. Folding the load can cause generation of other random instructions (like
    // sign extends) for addressing modes; make sure they get inserted in a logical place before the new
    // instruction.
    fi.insert_pt = user;
    fi.mbb = mi(user).parent;
    // Ask the target to try folding the load.
    return fi_x86_try_to_fold_load_into_mi(fi, user, mo_index_in_parent(o), li);
}

// canFoldAddIntoGEP
fi_can_fold_add_into_gep :: (fi: *Fast_Isel, gep: Value_Id, add: Value_Id) -> bool {
    // Must be an add.
    if !(vkind(add) == .INST || vkind(add) == .C_EXPR) || sdb_opc(add) != .ADD return false;
    // Type size needs to match.
    if dl_type_size_bits(vtype(gep)) != dl_type_size_bits(vtype(add)) return false;
    // Must be in the same basic block.
    if vkind(add) == .INST && fli_get_mbb(fi.fli, inst_block(add)) != fi.mbb return false;
    // Must have a constant operand.
    return vkind(op(add, 1)) == .C_INT;
}

// createMachineMemOperandFor (loads and stores)
fi_create_mmo_for :: (fi: *Fast_Isel, i: Value_Id) -> Mach_Mem_Operand {
    m: Mach_Mem_Operand;
    ptr: Value_Id; val_ty: Type_Id;
    flags: u16;
    if inst_op(i) == .LOAD { flags = MMO_LOAD; ptr = op(i, 0); val_ty = vtype(i); }
    else { flags = MMO_STORE; ptr = op(i, 1); val_ty = vtype(op(i, 0)); }
    align := inst(i).align;
    if !align align = dl_abi_align(val_ty);   // Ensure that codegen never sees alignment 0.
    if inst(i).flags & F_VOLATILE flags |= MMO_VOLATILE;
    if get_metadata(i, md_fixed("nontemporal")) != NONE flags |= MMO_NON_TEMPORAL;
    if get_metadata(i, md_fixed("dereferenceable")) != NONE flags |= MMO_DEREFERENCEABLE;
    if get_metadata(i, md_fixed("invariant.load")) != NONE flags |= MMO_INVARIANT;
    m.flags = flags;
    m.ptr_kind = .IR_VALUE; m.ptr_value = ptr;
    m.mem_ty = llt_scalar(cast(u32) dl_type_store_size(val_ty) * 8);
    m.base_align_log2 = log2_of_align(align);
    m.tbaa = get_metadata(i, md_fixed("tbaa"));
    m.ranges = get_metadata(i, md_fixed("range"));
    return m;
}

// optimizeCmpPredicate: if both operands are the same, fold the predicate (FCMP_FALSE / FCMP_TRUE for the
// integer ones too)
fi_optimize_cmp_predicate :: (ci: Value_Id) -> u8 {
    p := inst(ci).pred;
    if op(ci, 0) != op(ci, 1) return p;
    if p == {
      case FCMP_FALSE; return FCMP_FALSE;
      case FCMP_OEQ; return FCMP_ORD;
      case FCMP_OGT; return FCMP_FALSE;
      case FCMP_OGE; return FCMP_ORD;
      case FCMP_OLT; return FCMP_FALSE;
      case FCMP_OLE; return FCMP_ORD;
      case FCMP_ONE; return FCMP_FALSE;
      case FCMP_ORD; return FCMP_ORD;
      case FCMP_UNO; return FCMP_UNO;
      case FCMP_UEQ; return FCMP_TRUE;
      case FCMP_UGT; return FCMP_UNO;
      case FCMP_UGE; return FCMP_TRUE;
      case FCMP_ULT; return FCMP_UNO;
      case FCMP_ULE; return FCMP_TRUE;
      case FCMP_UNE; return FCMP_UNO;
      case FCMP_TRUE; return FCMP_TRUE;
      case ICMP_EQ; return FCMP_TRUE;
      case ICMP_NE; return FCMP_FALSE;
      case ICMP_UGT; return FCMP_FALSE;
      case ICMP_UGE; return FCMP_TRUE;
      case ICMP_ULT; return FCMP_FALSE;
      case ICMP_ULE; return FCMP_TRUE;
      case ICMP_SGT; return FCMP_FALSE;
      case ICMP_SGE; return FCMP_TRUE;
      case ICMP_SLT; return FCMP_FALSE;
      case ICMP_SLE; return FCMP_TRUE;
    }
    return p;
}

// ConstantFP::isNullValue (positive zero)
fi_fp_bits_are_zero :: (v: Value_Id) -> bool { return apf_is_pos_zero(apf_from_const(v)); }

// APFloat::convertToInteger(SIntVal (64-bit signed), rmTowardZero, &isExact): (isExact, value)
fi_fp_to_int_exact :: (v: Value_Id) -> bool, s64 {
    if vkind(v) == .C_ZERO return true, 0;
    a := apf_from_const(v);
    words, st, exact := fp_to_integer_rm(a.k, apf_words(*a), 64, true, RM_TOWARD_ZERO);
    if !exact return false, 0;
    return true, cast,no_check(s64) words[0];
}
