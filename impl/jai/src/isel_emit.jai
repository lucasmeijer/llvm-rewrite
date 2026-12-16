// InstrEmitter: turns the scheduled, selected SelectionDAG nodes into MachineInstrs with virtual registers
// (mi_*.jai tables), and ScheduleDAGSDNodes::EmitSchedule, which walks the schedule and emits each SUnit's glued
// nodes top-down.
// Ported from llvm/lib/CodeGen/SelectionDAG/InstrEmitter.cpp (CountResults, countOperands, EmitCopyFromReg,
// CreateVirtualRegisters, getVR, AddRegisterOperand, AddOperand, ConstrainForSubReg, EmitSubregNode,
// EmitCopyToRegClassNode, EmitRegSequence, EmitMachineNode, EmitSpecialNode) and ScheduleDAGSDNodes.cpp
// (EmitSchedule). Debug values (SDDbgValue) are not emitted yet; inline asm, stackmaps, patchpoints and
// statepoints stop with "unsupported".

MIN_RC_SIZE :: 4;   // InstrEmitter::MinRCSize

Isel_Emitter :: struct {
    st: *Isel_State;
    mbb: Mbb;
    insert_pos: Mi;                  // insert before this instruction (MI_NONE = at the end of mbb)
    vr_base_map: Table(u64, Mreg);   // VRBaseMap: SDValue -> register
    copy_vr_base_map: Table(u32, Mreg);   // CopyVRBaseMap: physical register copy SUnit -> its vreg
}

isel_sdv_key :: inline (v: SDValue) -> u64 { return ((cast(u64) v.node) << 32) | v.res; }

// ---------------------------------------------------------------- target register class queries

// TLI->getRegClassFor(VT) for x86-64 with the SSE2 baseline (X86ISelLowering.cpp addRegisterClass calls; AVX and
// AVX-512 classes are not selected yet). NONE when the type is not legal.
isel_rc_for_vt :: (vt: MVT) -> u32 {
    if vt == {
        case .i8;  return X86.GR8RegClassID;
        case .i16; return X86.GR16RegClassID;
        case .i32; return X86.GR32RegClassID;
        case .i64; return X86.GR64RegClassID;
        case .f16; return X86.FR16RegClassID;
        case .f32; return X86.FR32RegClassID;
        case .f64; return X86.FR64RegClassID;
        case .f80; return X86.RFP80RegClassID;
        case .f128; #through; case .v16i8; #through; case .v8i16; #through; case .v4i32; #through;
        case .v2i64; #through; case .v4f32; #through; case .v2f64; #through; case .v8f16; #through; case .v8bf16;
            return X86.VR128RegClassID;
    }
    return NONE;
}

isel_is_type_legal :: (vt: MVT) -> bool { return isel_rc_for_vt(vt) != NONE; }

// TII->getRegClass(MCID, OpNum): NONE when the operand has no register class
isel_instr_op_reg_class :: (opc: u32, op_num: s64) -> u32 {
    if op_num >= x86_desc(opc).num_operands return NONE;
    rc := mcid_op_reg_class(opc, cast(u32) op_num, 1);   // hw mode 1 = X86_64 (ptr_rc -> GR64)
    if rc < 0 return NONE;
    return cast(u32) rc;
}

// TRI->getAllocatableClass
isel_allocatable_class :: (rc: u32) -> u32 {
    if rc == NONE return NONE;
    if x86_rc_is_allocatable(rc) return rc;
    // The largest allocatable sub-class (TargetRegisterInfo::getAllocatableClass walks the sub-classes in order).
    for c: 0..(cast(u32) X86.NUM_REG_CLASSES) - 1 if x86_rc_has_sub_class_eq(rc, c) && x86_rc_is_allocatable(c) return c;
    return NONE;
}

// TRI->getCommonSubClass (NONE if none)
isel_common_sub_class :: (a: u32, b: u32) -> u32 {
    if a == NONE return b;
    if b == NONE return a;
    c := x86_rc_common_sub_class(a, b);
    if c < 0 return NONE;
    return cast(u32) c;
}

// MRI->constrainRegClass(Reg, RC, MinNumRegs): NONE when impossible (the register is left unchanged)
isel_constrain_reg_class :: (reg: Mreg, rc: u32, min_num_regs: s64) -> u32 {
    old := mri_reg_class(reg);
    if old == rc return rc;
    new := isel_common_sub_class(old, rc);
    if new == NONE || new == old return new;
    if x86_rc_regs(new).count < min_num_regs return NONE;
    mri_set_reg_class(reg, new);
    return new;
}

// ---------------------------------------------------------------- MachineInstr creation

// BuildMI(MF, DL, MCID): MachineFunction::CreateMachineInstr adds the implicit defs then implicit uses.
isel_create_mi :: (opc: u32) -> Mi {
    i := mi_create(opc);
    for r: mcid_implicit_defs(opc) mi_add_reg(i, r, MO_IMPLICIT_DEF);
    for r: mcid_implicit_uses(opc) mi_add_reg(i, r, MO_IMPLICIT);
    return i;
}

isel_insert :: (e: *Isel_Emitter, i: Mi) { mbb_insert(e.mbb, e.insert_pos, i); }

// BuildMI(*MBB, InsertPos, DL, TII->get(Opc), DestReg)
isel_build_def :: (e: *Isel_Emitter, opc: u32, dest: Mreg) -> Mi {
    i := isel_create_mi(opc);
    mi_add_reg(i, dest, MO_DEF);
    isel_insert(e, i);
    return i;
}

isel_build_copy :: (e: *Isel_Emitter, dest: Mreg, src: Mreg, sub_reg: u16 = 0) -> Mi {
    i := isel_create_mi(X86.COPY);
    mi_add_reg(i, dest, MO_DEF);
    mi_add_reg(i, src, 0, sub_reg);
    isel_insert(e, i);
    return i;
}

// ---------------------------------------------------------------- InstrEmitter helpers

// CountResults: the number of results, not counting chain and glue
isel_count_results :: (dag: *Sel_Dag, n: u32) -> u32 {
    k := isel_num_values(dag, n);
    while k && isel_node_vt(dag, n, k - 1) == .Glue k -= 1;
    if k && isel_node_vt(dag, n, k - 1) == .Other k -= 1;   // Skip over chain result.
    return k;
}

// countOperands: the operands that become MI operands (no glue, deactivation symbol or chain); num_imp_uses gets
// the trailing physical register / regmask operands that become implicit uses.
isel_count_operands :: (dag: *Sel_Dag, n: u32, num_exp_uses: u32, num_imp_uses: *u32) -> u32 {
    k := isel_num_operands(dag, n);
    while k && isel_value_type(dag, isel_operand(dag, n, k - 1)) == .Glue k -= 1;
    if k && isel_opcode(dag, isel_operand(dag, n, k - 1).node) == ISD.DEACTIVATION_SYMBOL k -= 1;
    if k && isel_value_type(dag, isel_operand(dag, n, k - 1)) == .Other k -= 1;   // Ignore chain if it exists.
    // Count the number of non-chain/glue operands that are physreg operands (implicit uses).
    num_imp_uses.* = k - num_exp_uses;
    i := k;
    while i > num_exp_uses {
        defer i -= 1;
        on := isel_operand(dag, n, i - 1).node;
        o := isel_opcode(dag, on);
        if o == ISD.RegisterMask continue;
        if o == ISD.Register && !isel_is_virtual_reg(isel_register_of(dag, on)) continue;
        num_imp_uses.* = k - i;
        break;
    }
    return k;
}

isel_vr_insert :: (e: *Isel_Emitter, v: SDValue, reg: Mreg, is_clone: bool) {
    key := isel_sdv_key(v);
    if is_clone table_remove(*e.vr_base_map, key);
    assert(!table_find_pointer(*e.vr_base_map, key), "Node emitted out of order - early");
    table_set(*e.vr_base_map, key, reg);
}

// EmitCopyFromReg: a CopyFromReg (or an implicit physreg result) gets a vreg, or keeps the physreg when it is
// impossible to copy and every user wants it there.
isel_emit_copy_from_reg :: (e: *Isel_Emitter, op: SDValue, is_clone: bool, src_reg: Mreg) {
    dag := e.st.dag;
    vr_base: Mreg = 0;
    if mreg_is_virtual(src_reg) {
        // Just use the input register directly!
        isel_vr_insert(e, op, src_reg, is_clone);
        return;
    }
    // If the node is only used by a CopyToReg and the dest reg is a vreg, use the CopyToReg'd destination
    // register instead of creating a new vreg.
    match_reg := true;
    vt := isel_value_type(dag, op);
    use_rc := ifx vt == .Untyped then cast(u32) NONE else isel_rc_for_vt(vt);
    for user: isel_users(dag, op.node) {
        match := true;
        if isel_opcode(dag, user) == ISD.CopyToReg && isel_sdv_eq(isel_operand(dag, user, 2), op) {
            dest := isel_register_of(dag, isel_operand(dag, user, 1).node);
            if mreg_is_virtual(dest) { vr_base = dest; match = false; }
            else if dest != src_reg match = false;
        } else {
            for i: 0..(cast(s64) isel_num_operands(dag, user)) - 1 {
                if !isel_sdv_eq(isel_operand(dag, user, cast(u32) i), op) continue;
                if vt == .Other || vt == .Glue continue;
                match = false;
                if isel_is_machine_node(dag, user) {
                    uopc := isel_machine_opc(dag, user);
                    rc: u32 = NONE;
                    nd := x86_desc(uopc).num_defs;
                    if i + nd < x86_desc(uopc).num_operands rc = isel_allocatable_class(isel_instr_op_reg_class(uopc, i + nd));
                    if use_rc == NONE use_rc = rc;
                    else if rc != NONE {
                        com := isel_common_sub_class(use_rc, rc);
                        if com != NONE use_rc = com;
                    }
                }
            }
        }
        match_reg &= match;
        if vr_base break;
    }
    src_rc := cast(u32) x86_min_phys_reg_class(src_reg);
    dst_rc: u32;
    // Figure out the register class to create for the destreg.
    if vr_base dst_rc = mri_reg_class(vr_base);
    else if use_rc != NONE dst_rc = use_rc;
    else dst_rc = src_rc;
    // If all uses are reading from the src physical register and copying the register is either impossible or
    // very expensive, then don't create a copy.
    if match_reg && x86_rc_copy_cost(src_rc) < 0 {
        vr_base = src_reg;
    } else {
        // Create the reg, emit the copy.
        vr_base = mri_create_vreg(dst_rc);
        isel_build_copy(e, vr_base, src_reg);
    }
    isel_vr_insert(e, op, vr_base, is_clone);
}

// CreateVirtualRegisters: the def operands of a machine node
isel_create_virtual_registers :: (e: *Isel_Emitter, n: u32, mi_: Mi, opc: u32, is_clone: bool, is_cloned: bool) {
    dag := e.st.dag;
    assert(opc != X86.IMPLICIT_DEF, "IMPLICIT_DEF should have been handled as a special case elsewhere!");
    num_results := isel_count_results(dag, n);
    if mcid_has(opc, MCID.Variadic) && mcid_has(opc, MCID.VariadicOpsAreDefs) isel_fatal("unsupported: variadic defs in InstrEmitter");
    num_vregs := x86_desc(opc).num_defs;
    for ii: 0..(cast(s64) num_vregs) - 1 {
        i := cast(u32) ii;
        // If the specific node value is only used by a CopyToReg and the dest reg is a vreg in the same register
        // class, use the CopyToReg'd destination register instead of creating a new vreg.
        vr_base: Mreg = 0;
        rc := isel_allocatable_class(isel_instr_op_reg_class(opc, i));
        // Always let the value type influence the used register class. The constraints on the instruction may be
        // too lax to represent the value type correctly.
        if i < num_results && isel_is_type_legal(isel_node_vt(dag, n, i)) {
            vtrc := isel_rc_for_vt(isel_node_vt(dag, n, i));
            if rc != NONE vtrc = isel_common_sub_class(rc, vtrc);
            if vtrc != NONE rc = vtrc;
        }
        ops := mcid_operands(opc);
        if ops.count && (ops[i].flags & (1 << MCOI.OptionalDef)) {
            // Optional def must be a physical register.
            vr_base = isel_register_of(dag, isel_operand(dag, n, i - num_results).node);
            mi_add_reg(mi_, vr_base, MO_DEF);
        }
        if !vr_base && !is_clone && !is_cloned {
            for user: isel_users(dag, n) {
                if isel_opcode(dag, user) == ISD.CopyToReg {
                    src := isel_operand(dag, user, 2);
                    if src.node == n && src.res == i {
                        reg := isel_register_of(dag, isel_operand(dag, user, 1).node);
                        if mreg_is_virtual(reg) && mri_reg_class(reg) == rc {
                            vr_base = reg;
                            mi_add_reg(mi_, vr_base, MO_DEF);
                            break;
                        }
                    }
                }
            }
        }
        // Create the result registers for this node and add the result regs to the machine instruction.
        if !vr_base {
            assert(rc != NONE, "Isn't a register operand!");
            vr_base = mri_create_vreg(rc);
            mi_add_reg(mi_, vr_base, MO_DEF);
        }
        // If this def corresponds to a result of the SDNode insert the VRBase into the lookup map.
        if i < num_results isel_vr_insert(e, SDValue.{n, i}, vr_base, is_clone);
    }
}

// getVR: the virtual register of an already emitted value (IMPLICIT_DEF gets a fresh one at each use)
isel_get_vr :: (e: *Isel_Emitter, op: SDValue) -> Mreg {
    dag := e.st.dag;
    if isel_is_machine_node(dag, op.node) && isel_machine_opc(dag, op.node) == X86.IMPLICIT_DEF {
        // Add an IMPLICIT_DEF instruction before every use.
        rc := isel_rc_for_vt(isel_value_type(dag, op));
        vreg := mri_create_vreg(rc);
        isel_build_def(e, X86.IMPLICIT_DEF, vreg);
        return vreg;
    }
    found, r := table_find(*e.vr_base_map, isel_sdv_key(op));
    assert(found, "Node emitted out of order - late");
    return r;
}

// The index the next explicit operand gets (before the implicit operands at the end)
isel_mi_explicit_insert_index :: (i: Mi) -> s64 {
    idx := mi_num_operands(i);
    while idx > 0 {
        o := mi_op(i, idx - 1);
        if !(o.kind == .REGISTER && (o.flags & MO_IMPLICIT)) break;
        idx -= 1;
    }
    return idx;
}

// AddRegisterOperand
isel_add_register_operand :: (e: *Isel_Emitter, mi_: Mi, op: SDValue, ii_op_num: s64, ii: u32, is_debug: bool, is_clone: bool, is_cloned: bool) {
    dag := e.st.dag;
    assert(isel_value_type(dag, op) != .Other && isel_value_type(dag, op) != .Glue, "Chain and glue operands should occur at end of operand list!");
    vreg := isel_get_vr(e, op);
    mopc := mi(mi_).opcode;
    is_opt_def := ii_op_num < x86_desc(mopc).num_operands && (mcid_operands(mopc)[ii_op_num].flags & (1 << MCOI.OptionalDef)) != 0;
    // If the instruction requires a register in a different class, create a new virtual register and copy the
    // value into it, but first attempt to shrink VReg's register class within reason.
    if ii != NONE {
        op_rc := isel_instr_op_reg_class(ii, ii_op_num);
        if op_rc != NONE {
            min_num_regs: s64 = MIN_RC_SIZE;
            // Don't apply any RC size limit for IMPLICIT_DEF. Each use has a unique virtual register.
            if isel_is_machine_node(dag, op.node) && isel_machine_opc(dag, op.node) == X86.IMPLICIT_DEF min_num_regs = 0;
            if isel_constrain_reg_class(vreg, op_rc, min_num_regs) == NONE {
                op_rc = isel_allocatable_class(op_rc);
                assert(op_rc != NONE, "Constraints cannot be fulfilled for allocation");
                nv := mri_create_vreg(op_rc);
                isel_build_copy(e, nv, vreg);
                vreg = nv;
            }
        }
    }
    // If this value has only one use, that use is a kill. This is a conservative approximation. InstrEmitter does
    // trivial coalescing with CopyFromReg nodes, so don't emit kill flags for them.
    // Avoid kill flags on Schedule cloned nodes, since there will be multiple uses.
    // Tied operands are never killed, so we need to check that. And that means we need to determine the index of
    // the operand.
    is_kill := isel_value_has_one_use(dag, op) && isel_opcode(dag, op.node) != ISD.CopyFromReg && !is_debug && !(is_clone || is_cloned);
    if is_kill {
        idx := isel_mi_explicit_insert_index(mi_);
        if mcid_tied_to(mopc, cast(u32) idx) != -1 is_kill = false;
    }
    flags: u16 = 0;
    if is_opt_def flags |= MO_DEF;
    if is_kill flags |= MO_KILL;
    if is_debug flags |= MO_DEBUG;
    mi_add_reg(mi_, vreg, flags);
}

// AddOperand: add the operand for SDValue op to the instruction
isel_add_operand :: (e: *Isel_Emitter, mi_: Mi, op: SDValue, ii_op_num: s64, ii: u32, is_debug: bool, is_clone: bool, is_cloned: bool) {
    dag := e.st.dag;
    on := op.node;
    o := isel_opcode(dag, on);
    if isel_is_machine_opcode(o) {
        isel_add_register_operand(e, mi_, op, ii_op_num, ii, is_debug, is_clone, is_cloned);
        return;
    }
    if o == {
      case ISD.Constant; #through; case ISD.TargetConstant;
        if mvt_size_in_bits(isel_value_type(dag, op)) <= 64 || isel_constant_fits_s64(dag, on) {
            mi_add_imm(mi_, sd_const_sext(dag, on));
        } else {
            isel_fatal("unsupported: wide constant (CImm) machine operand");
        }
      case ISD.ConstantFP; #through; case ISD.TargetConstantFP;
        mi_add_fpimm(mi_, sd_const_fp_value(dag, on));
      case ISD.Register;
        vreg := isel_register_of(dag, on);
        // Turn additional physreg operands into implicit uses on non-variadic instructions. This is used by call
        // and return instructions passing arguments in registers.
        op_vt := isel_value_type(dag, op);
        iirc := ifx ii != NONE then isel_allocatable_class(isel_instr_op_reg_class(ii, ii_op_num)) else cast(u32) NONE;
        op_rc := ifx isel_is_type_legal(op_vt) then isel_rc_for_vt(op_vt) else cast(u32) NONE;
        // If we have a register class constraint, make sure the register satisfies it (copy into a new vreg).
        if op_rc != NONE && iirc != NONE && op_rc != iirc && mreg_is_virtual(vreg) {
            nv := mri_create_vreg(iirc);
            isel_build_copy(e, nv, vreg);
            vreg = nv;
        }
        imp := ii != NONE && (ii_op_num >= x86_desc(ii).num_operands && !mcid_has(ii, MCID.Variadic));
        mi_add_reg(mi_, vreg, ifx imp then MO_IMPLICIT else cast(u16) 0);
      case ISD.RegisterMask;
        mi_add_regmask(mi_, mf_add_reg_mask(sd_reg_mask(dag, on)));
      case ISD.GlobalAddress; #through; case ISD.TargetGlobalAddress; #through;
      case ISD.GlobalTLSAddress; #through; case ISD.TargetGlobalTLSAddress;
        mi_add_global(mi_, sd_global(dag, on), sd_global_offset(dag, on), sd_target_flags(dag, on));
      case ISD.BasicBlock;
        mi_add_mbb(mi_, cast(Mbb) dag.n_aux[on]);
      case ISD.FrameIndex; #through; case ISD.TargetFrameIndex;
        mi_add_fi(mi_, sd_frame_index(dag, on));
      case ISD.JumpTable; #through; case ISD.TargetJumpTable;
        mi_add_jti(mi_, cast(s32) dag.n_aux[on], sd_target_flags(dag, on));
      case ISD.ConstantPool; #through; case ISD.TargetConstantPool;
        idx := mf_constant_pool_index(sd_cp_value(dag, on), sd_cp_align_log2(dag, on));
        mi_add_cpi(mi_, idx, sd_cp_offset(dag, on), sd_target_flags(dag, on));
      case ISD.ExternalSymbol; #through; case ISD.TargetExternalSymbol;
        mi_add_es(mi_, sd_symbol(dag, on), 0, sd_target_flags(dag, on));
      case ISD.MCSymbol;
        mi_add_mcsym(mi_, sd_symbol(dag, on));
      case ISD.BlockAddress; #through; case ISD.TargetBlockAddress;
        mi_add_block_address(mi_, cast(Value_Id) dag.n_aux[on], cast,no_check(s64) dag.n_aux2[on], sd_target_flags(dag, on));
      case ISD.TargetIndex;
        isel_fatal("unsupported: TargetIndex operand");
      case;
        isel_add_register_operand(e, mi_, op, ii_op_num, ii, is_debug, is_clone, is_cloned);
    }
}

isel_constant_fits_s64 :: (dag: *Sel_Dag, n: u32) -> bool {
    // getSignificantBits() <= 64: the high word is the sign extension of the low word
    lo := dag.n_aux[n];
    hi := dag.n_aux2[n];
    if (lo >> 63) != 0 return hi == 0xFFFF_FFFF_FFFF_FFFF;
    return hi == 0;
}

// ConstrainForSubReg: make sure vreg's class supports sub-register index sub_idx (or copy it to one that does)
isel_constrain_for_sub_reg :: (e: *Isel_Emitter, vreg: Mreg, sub_idx: u32, vt: MVT) -> Mreg {
    vrc := mri_reg_class(vreg);
    rc := x86_rc_sub_class_with_sub_reg(vrc, sub_idx);
    rcu: u32 = NONE;
    if rc >= 0 rcu = cast(u32) rc;
    // RC is a sub-class of VRC that supports SubIdx. Try to constrain VReg to that class.
    if rcu != NONE && rcu != vrc rcu = isel_constrain_reg_class(vreg, rcu, MIN_RC_SIZE);
    // VReg has been adjusted. It can be used with SubIdx operands now.
    if rcu != NONE return vreg;
    // VReg couldn't be reasonably constrained. Emit a COPY to a new virtual register instead.
    rc2 := x86_rc_sub_class_with_sub_reg(isel_rc_for_vt(vt), sub_idx);
    assert(rc2 >= 0, "No legal register class for VT supports that SubIdx");
    nr := mri_create_vreg(cast(u32) rc2);
    isel_build_copy(e, nr, vreg);
    return nr;
}

// EmitSubregNode: EXTRACT_SUBREG, INSERT_SUBREG, SUBREG_TO_REG
isel_emit_subreg_node :: (e: *Isel_Emitter, n: u32, is_clone: bool, is_cloned: bool) {
    dag := e.st.dag;
    vr_base: Mreg = 0;
    opc := isel_machine_opc(dag, n);
    // If the node is only used by a CopyToReg and the dest reg is a vreg, use the CopyToReg'd destination register
    // instead of creating a new vreg.
    for user: isel_users(dag, n) {
        if isel_opcode(dag, user) == ISD.CopyToReg && isel_operand(dag, user, 2).node == n {
            dest := isel_register_of(dag, isel_operand(dag, user, 1).node);
            if mreg_is_virtual(dest) { vr_base = dest; break; }
        }
    }
    if opc == X86.EXTRACT_SUBREG {
        // EXTRACT_SUBREG is lowered as %dst = COPY %src:sub. There are no constraints on the %dst register,
        // COPY can target all legal register classes.
        sub_idx := cast(u32) isel_constant_zext(dag, isel_operand(dag, n, 1).node);
        trc := isel_rc_for_vt(isel_node_vt(dag, n, 0));
        reg: Mreg;
        op0 := isel_operand(dag, n, 0);
        is_reg_node := isel_opcode(dag, op0.node) == ISD.Register;
        if is_reg_node && !mreg_is_virtual(isel_register_of(dag, op0.node)) {
            reg = isel_register_of(dag, op0.node);
        } else {
            reg = ifx is_reg_node then isel_register_of(dag, op0.node) else isel_get_vr(e, op0);
        }
        // FIXME: the isCoalescableExtInstr shortcut (X86's MOVSX/MOVZX sub-register extraction) is not ported;
        // it only removes a copy.
        if mreg_is_virtual(reg) reg = isel_constrain_for_sub_reg(e, reg, sub_idx, isel_value_type(dag, op0));
        // Create the destreg if it is missing.
        if !vr_base vr_base = mri_create_vreg(trc);
        // Create the extract_subreg machine instruction.
        if mreg_is_virtual(reg) isel_build_copy(e, vr_base, reg, cast(u16) sub_idx);
        else isel_build_copy(e, vr_base, x86_get_sub_reg(reg, sub_idx));
    } else if opc == X86.INSERT_SUBREG || opc == X86.SUBREG_TO_REG {
        reg := ISEL_NULL_SDV;
        sub_reg: SDValue;
        sub_idx: u32;
        if opc == X86.INSERT_SUBREG {
            reg = isel_operand(dag, n, 0);
            sub_reg = isel_operand(dag, n, 1);
            sub_idx = cast(u32) isel_constant_zext(dag, isel_operand(dag, n, 2).node);
        } else {
            sub_reg = isel_operand(dag, n, 0);
            sub_idx = cast(u32) isel_constant_zext(dag, isel_operand(dag, n, 1).node);
        }
        // Figure out the register class to create for the destreg. It should be the largest legal register class
        // supporting SubIdx sub-registers.
        src := x86_rc_sub_class_with_sub_reg(isel_rc_for_vt(isel_node_vt(dag, n, 0)), sub_idx);
        assert(src >= 0, "No register class supports VT and SubIdx for INSERT_SUBREG");
        if vr_base == 0 || !x86_rc_has_sub_class_eq(cast(u32) src, mri_reg_class(vr_base)) vr_base = mri_create_vreg(cast(u32) src);
        // Create the insert_subreg or subreg_to_reg machine instruction.
        i := isel_create_mi(opc);
        mi_add_reg(i, vr_base, MO_DEF);
        // If creating a subreg_to_reg, then the first input operand is an implicit value immediate, otherwise
        // it's a register.
        if !isel_is_null(reg) isel_add_operand(e, i, reg, 0, NONE, false, is_clone, is_cloned);
        isel_add_operand(e, i, sub_reg, 0, NONE, false, is_clone, is_cloned);
        mi_add_imm(i, sub_idx);
        isel_insert(e, i);
    } else isel_fatal("Node is not insert_subreg, extract_subreg, or subreg_to_reg");
    isel_vr_insert(e, SDValue.{n, 0}, vr_base, false);
}

// EmitCopyToRegClassNode: COPY_TO_REGCLASS is just a normal copy, except that the destination register is
// constrained to be in a particular register class.
isel_emit_copy_to_reg_class_node :: (e: *Isel_Emitter, n: u32) {
    dag := e.st.dag;
    dst_rc_idx := cast(u32) isel_constant_zext(dag, isel_operand(dag, n, 1).node);
    dst_rc := isel_allocatable_class(dst_rc_idx);
    nv := mri_create_vreg(dst_rc);
    i := isel_create_mi(X86.COPY);
    mi_add_reg(i, nv, MO_DEF);
    isel_add_operand(e, i, isel_operand(dag, n, 0), 1, X86.COPY, false, false, false);
    isel_insert(e, i);
    isel_vr_insert(e, SDValue.{n, 0}, nv, false);
}

// EmitRegSequence
isel_emit_reg_sequence :: (e: *Isel_Emitter, n: u32, is_clone: bool, is_cloned: bool) {
    dag := e.st.dag;
    rc := cast(u32) isel_constant_zext(dag, isel_operand(dag, n, 0).node);
    nv := mri_create_vreg(isel_allocatable_class(rc));
    i := isel_create_mi(X86.REG_SEQUENCE);
    mi_add_reg(i, nv, MO_DEF);
    num_ops := isel_num_operands(dag, n);
    // If the input pattern has a chain, then the root of the corresponding output pattern will get a chain as
    // well. This can happen to be a REG_SEQUENCE (which is not "guarded" by countOperands/CountResults).
    if num_ops && isel_value_type(dag, isel_operand(dag, n, num_ops - 1)) == .Other num_ops -= 1;
    assert((num_ops & 1) == 1, "REG_SEQUENCE must have an odd number of operands!");
    for k: 1..num_ops - 1 {
        op := isel_operand(dag, n, k);
        if (k & 1) == 0 {
            prev := isel_operand(dag, n, k - 1);
            is_phys := isel_opcode(dag, prev.node) == ISD.Register && !isel_is_virtual_reg(isel_register_of(dag, prev.node));
            if !is_phys {
                // FIXME: getMatchingSuperRegClass(RC, TRC, SubIdx) is not ported; the class stays RC.
                isel_fatal("unsupported: REG_SEQUENCE of virtual registers");
            }
        }
        isel_add_operand(e, i, op, k + 1, X86.REG_SEQUENCE, false, is_clone, is_cloned);
    }
    isel_insert(e, i);
    isel_vr_insert(e, SDValue.{n, 0}, nv, false);
}

isel_mi_flags_from_node :: (dag: *Sel_Dag, n: u32) -> u32 {
    f := dag.n_flags[n];
    r: u32 = 0;
    if f & SDF_NSZ r |= MIF_FM_NSZ;
    if f & SDF_ARCP r |= MIF_FM_ARCP;
    if f & SDF_NNAN r |= MIF_FM_NO_NANS;
    if f & SDF_NINF r |= MIF_FM_NO_INFS;
    if f & SDF_CONTRACT r |= MIF_FM_CONTRACT;
    if f & SDF_AFN r |= MIF_FM_AFN;
    if f & SDF_REASSOC r |= MIF_FM_REASSOC;
    if f & SDF_NUW r |= MIF_NO_UWRAP;
    if f & SDF_NSW r |= MIF_NO_SWRAP;
    if f & SDF_EXACT r |= MIF_IS_EXACT;
    if f & SDF_NOFPEXCEPT r |= MIF_NO_FP_EXCEPT;
    if f & SDF_DISJOINT r |= MIF_DISJOINT;
    if f & SDF_SAMESIGN r |= MIF_SAME_SIGN;
    return r;
}

// MachineInstr::setPhysRegsDeadExcept: implicit physreg defs not in used_regs are dead; used_regs that are not
// defined get an implicit def (LLVM adds them so the uses stay correct).
isel_set_phys_regs_dead_except :: (i: Mi, used_regs: [] Mreg) {
    has_reg_mask := false;
    for k: 0..mi_num_operands(i) - 1 {
        o := mi_op(i, k);
        if o.kind == .REGISTER_MASK { has_reg_mask = true; continue; }
        if o.kind != .REGISTER || !(o.flags & MO_DEF) continue;
        if mreg_is_virtual(o.reg) || o.reg == 0 continue;
        // If there are no uses, including partial uses, the def is dead.
        dead := true;
        for u: used_regs if x86_regs_overlap(u, o.reg) { dead = false; break; }
        if dead o.flags |= MO_DEAD;
    }
    // This is a call with a register mask operand. Mask clobbers are always dead, so add defs for the non-dead
    // defines.
    if has_reg_mask {
        for u: used_regs {
            already := false;
            for k: 0..mi_num_operands(i) - 1 {
                o := mi_op(i, k);
                if o.kind == .REGISTER && (o.flags & MO_DEF) && o.reg == u { already = true; break; }
            }
            if !already mi_add_reg(i, u, MO_IMPLICIT_DEF);
        }
    }
}

// EmitMachineNode
isel_emit_machine_node :: (e: *Isel_Emitter, n: u32, is_clone: bool, is_cloned: bool) {
    dag := e.st.dag;
    opc := isel_machine_opc(dag, n);
    // Handle subreg insert/extract specially
    if opc == X86.EXTRACT_SUBREG || opc == X86.INSERT_SUBREG || opc == X86.SUBREG_TO_REG {
        isel_emit_subreg_node(e, n, is_clone, is_cloned);
        return;
    }
    // Handle COPY_TO_REGCLASS specially.
    if opc == X86.COPY_TO_REGCLASS { isel_emit_copy_to_reg_class_node(e, n); return; }
    // Handle REG_SEQUENCE specially.
    if opc == X86.REG_SEQUENCE { isel_emit_reg_sequence(e, n, is_clone, is_cloned); return; }
    if opc == X86.IMPLICIT_DEF return;   // We want a unique VR for each IMPLICIT_DEF use.
    if opc == X86.STACKMAP || opc == X86.PATCHPOINT || opc == X86.STATEPOINT isel_fatal("unsupported: stackmap/patchpoint/statepoint");

    desc := x86_desc(opc);
    num_results := isel_count_results(dag, n);
    num_defs := cast(u32) desc.num_defs;
    num_imp_uses: u32 = 0;
    node_operands := isel_count_operands(dag, n, (cast(u32) desc.num_operands) - num_defs, *num_imp_uses);
    has_vreg_variadic_defs := mcid_has(opc, MCID.Variadic) && mcid_has(opc, MCID.VariadicOpsAreDefs);
    has_phys_reg_outs := num_results > num_defs && mcid_implicit_defs(opc).count != 0 && !has_vreg_variadic_defs;

    // Create the new machine instruction.
    i := isel_create_mi(opc);
    // Transfer IR flags from the SDNode to the MachineInstr
    if dag.n_flags[n] & SDF_UNPREDICTABLE mi(i).flags |= MIF_UNPREDICTABLE;
    // Add result register values for things that are defined by this instruction.
    if num_results {
        isel_create_virtual_registers(e, n, i, opc, is_clone, is_cloned);
        mi(i).flags |= isel_mi_flags_from_node(dag, n) & ~MIF_UNPREDICTABLE;
    }
    // Emit all of the actual operands of this instruction, adding them to the instruction as appropriate.
    has_opt_p_refs := num_defs > num_results;
    assert(!has_opt_p_refs || !has_phys_reg_outs, "Unable to cope with optional defs and phys regs defs!");
    num_skip := ifx has_opt_p_refs then num_defs - num_results else 0;
    for k: num_skip..(cast(s64) node_operands) - 1
        isel_add_operand(e, i, isel_operand(dag, n, cast(u32) k), k - num_skip + num_defs, opc, false, is_clone, is_cloned);
    // Transfer all of the memory reference descriptions of this instruction.
    isel_copy_mem_refs(dag, n, i);
    // Insert the instruction into position in the block. This needs to happen before any custom inserter hook is
    // called so that the hook has a valid insertion point.
    isel_insert(e, i);

    // The MachineInstr may also define physregs instead of virtregs. These physreg values can reach other
    // instructions in different ways:
    // 1. When there is a use of a Node value beyond the explicitly defined virtual registers, we emit a
    //    CopyFromReg for one of the implicitly defined physregs. This only happens when HasPhysRegOuts is true.
    // 2. A CopyFromReg reading a physreg may be glued to this instruction.
    // 3. A glued instruction may implicitly use a physreg.
    // 4. A glued instruction may use a RegisterSDNode operand.
    // Collect all the used physreg defs, and make sure that any unused physreg defs are marked as dead.
    used_regs: [..] Mreg;
    used_regs.allocator = temp;
    // Additional results must be physical register defs.
    if has_phys_reg_outs {
        imp_defs := mcid_implicit_defs(opc);
        for k: num_defs..num_results - 1 {
            reg := cast(Mreg) imp_defs[k - num_defs];
            if !isel_has_any_use_of_value(dag, n, k) continue;
            // This implicitly defined physreg has a use.
            array_add(*used_regs, reg);
            isel_emit_copy_from_reg(e, SDValue.{n, k}, is_clone, reg);
        }
    }
    // Scan the glue chain for any used physregs.
    if isel_node_vt(dag, n, isel_num_values(dag, n) - 1) == .Glue {
        f := isel_glued_user(dag, n);
        while f != ISEL_NO_NODE {
            defer f = isel_glued_user(dag, f);
            fo := isel_opcode(dag, f);
            if fo == ISD.CopyFromReg {
                reg := isel_register_of(dag, isel_operand(dag, f, 1).node);
                if !mreg_is_virtual(reg) array_add(*used_regs, reg);
                continue;
            } else if fo == ISD.CopyToReg {
                // Skip CopyToReg nodes that are internal to the glue chain.
                continue;
            }
            // Collect declared implicit uses.
            for r: mcid_implicit_uses(isel_machine_opc(dag, f)) array_add(*used_regs, cast(Mreg) r);
            // In addition to declared implicit uses, we must also check for direct RegisterSDNode operands.
            for k: 0..(cast(s64) isel_num_operands(dag, f)) - 1 {
                on := isel_operand(dag, f, cast(u32) k).node;
                if isel_opcode(dag, on) == ISD.Register {
                    reg := isel_register_of(dag, on);
                    if !mreg_is_virtual(reg) && reg != 0 array_add(*used_regs, reg);
                }
            }
        }
    }
    // Finally mark unused registers as dead.
    if used_regs.count || mcid_implicit_defs(opc).count || mcid_has(opc, MCID.HasOptionalDef)
        isel_set_phys_regs_dead_except(i, used_regs);
    if mcid_has(opc, MCID.HasPostISelHook) isel_fatal("unsupported: post-isel hook (AdjustInstrPostInstrSelection)");
}

// MIB.setMemRefs(MachineSDNode::memoperands()): the DAG's Sd_Mem_Operand rows become Mach_Mem_Operands. The
// memory type is a scalar of the access size (Sd_Mem_Operand keeps no MVT: MIR prints s128 where llc prints
// <4 x s32>); pseudo source values other than fixed stack slots come from Sd_Mem_Operand.psv (set for constant
// pool loads so far).
isel_copy_mem_refs :: (dag: *Sel_Dag, n: u32, i: Mi) {
    cnt := dag.n_nmmo[n];
    if cnt == 0 || dag.n_mmo[n] == NONE return;
    start := dag.n_mmo[n];
    for k: 0..cast(s64) cnt-1 {
        s := dag.mmos[dag.memref_pool[start + cast(u32) k]];
        m: Mach_Mem_Operand;
        m.flags = cast(u16) (s.flags & 0x3FF);
        if s.ptr != NONE { m.ptr_kind = .IR_VALUE; m.ptr_value = s.ptr; }
        else if s.fi != -0x8000_0000 { m.ptr_kind = .FIXED_STACK; m.ptr_fi = s.fi; }
        else m.ptr_kind = s.psv;
        m.offset = s.offset;
        if s.size == 0xFFFF_FFFF_FFFF_FFFF || s.size == 0 m.size_unknown = true;
        else m.mem_ty = llt_scalar(cast(u32) s.size * 8);
        m.base_align_log2 = log2_of_align(max(s.align, 1));
        m.tbaa = s.aa_tbaa;
        m.ranges = s.ranges;
        m.ordering = s.ordering;
        m.failure_ordering = s.failure_ordering;
        m.sync_scope = s.sync_scope;
        mi_add_mem_operand(i, m);
    }
}

// EmitSpecialNode's ISD::INLINEASM case: the INLINEASM MachineInstr (asm string, extra info, then each operand
// group's flag word followed by its registers / immediates / address operands; tied uses tied to their defs)
isel_emit_inlineasm :: (e: *Isel_Emitter, n: u32, is_clone: bool, is_cloned: bool) {
    dag := e.st.dag;
    num_ops := cast(s64) isel_num_operands(dag, n);
    if isel_value_type(dag, isel_operand(dag, n, cast(u32) num_ops - 1)) == .Glue num_ops -= 1;
    i := isel_create_mi(X86.INLINEASM);
    mi_add_es(i, sd_symbol(dag, isel_operand(dag, n, 1).node));
    mi_add_imm(i, sd_const_sext(dag, isel_operand(dag, n, 3).node));
    group_idx: [..] u32; group_idx.allocator = temp;
    ec_regs: [..] Mreg; ec_regs.allocator = temp;
    k := IA_OP_FIRST_OPERAND;
    while k != num_ops {
        flags := cast(u32) sd_const_zext(dag, isel_operand(dag, n, cast(u32) k).node);
        nv := cast(s64) ia_flag_num_operands(flags);
        array_add(*group_idx, mi(i).num_ops);
        mi_add_imm(i, flags);
        k += 1;
        kind := ia_flag_kind(flags);
        if kind == {
          case IA_KIND_REG_DEF;
            for 1..nv {
                r := isel_register_of(dag, isel_operand(dag, n, cast(u32) k).node);
                // physical register defs are implicit to help fast regalloc (like calls)
                mi_add_reg(i, r, MO_DEF | (ifx mreg_is_virtual(r) then cast(u16) 0 else MO_IMPLICIT));
                k += 1;
            }
          case IA_KIND_REG_DEF_EARLY_CLOBBER; #through;
          case IA_KIND_CLOBBER;
            for 1..nv {
                r := isel_register_of(dag, isel_operand(dag, n, cast(u32) k).node);
                mi_add_reg(i, r, MO_DEF | MO_EARLY_CLOBBER | (ifx mreg_is_virtual(r) then cast(u16) 0 else MO_IMPLICIT));
                array_add(*ec_regs, r);
                k += 1;
            }
          case IA_KIND_REG_USE; #through;
          case IA_KIND_IMM; #through;
          case IA_KIND_MEM;
            for 1..nv {
                isel_add_operand(e, i, isel_operand(dag, n, cast(u32) k), 0, NONE, false, is_clone, is_cloned);
                k += 1;
            }
            if kind == IA_KIND_REG_USE {
                tied, def_group := ia_flag_tied_to_def(flags);
                if tied {
                    def_idx := group_idx[def_group] + 1;
                    use_idx := group_idx[group_idx.count - 1] + 1;
                    for j: 0..nv - 1 mi_tie_operands(i, def_idx + j, use_idx + j);
                }
            }
          case;
            isel_fatal("unsupported: inline asm operand kind (function address)");
        }
    }
    // An early-clobber operand register that is also an input loses the early-clobber flag.
    for r: ec_regs {
        reads := false;
        for o: 0..cast(s64) mi(i).num_ops - 1 {
            op := mi_op(i, o);
            if op.kind == .REGISTER && !(op.flags & MO_DEF) && op.reg != 0 && x86_regs_overlap_any(op.reg, r) reads = true;
        }
        if !reads continue;
        for o: 0..cast(s64) mi(i).num_ops - 1 {
            op := mi_op(i, o);
            if op.kind == .REGISTER && (op.flags & MO_DEF) && op.reg == r { op.flags &= ~MO_EARLY_CLOBBER; break; }
        }
    }
    md := cast(Md_Id) dag.n_aux[isel_operand(dag, n, 2).node];
    if md != NONE mi_add_metadata(i, md);
    isel_insert(e, i);
}
x86_regs_overlap_any :: (a: Mreg, b: Mreg) -> bool {
    if a == b return true;
    if mreg_is_virtual(a) || mreg_is_virtual(b) return false;
    return x86_regs_overlap(a, b);
}

// EmitSpecialNode: target-independent nodes that survive selection
isel_emit_special_node :: (e: *Isel_Emitter, n: u32, is_clone: bool, is_cloned: bool) {
    dag := e.st.dag;
    o := isel_opcode(dag, n);
    if o == {
      case ISD.EntryToken; #through; case ISD.MERGE_VALUES; #through; case ISD.TokenFactor; #through;
      case ISD.DEACTIVATION_SYMBOL;
        // Noop
      case ISD.CopyToReg;
        dest := isel_register_of(dag, isel_operand(dag, n, 1).node);
        src_val := isel_operand(dag, n, 2);
        if mreg_is_virtual(dest) && isel_is_machine_node(dag, src_val.node) && isel_machine_opc(dag, src_val.node) == X86.IMPLICIT_DEF {
            // Instead building a COPY to that vreg destination, build an IMPLICIT_DEF instruction instead.
            isel_build_def(e, X86.IMPLICIT_DEF, dest);
            return;
        }
        src: Mreg;
        if isel_opcode(dag, src_val.node) == ISD.Register src = isel_register_of(dag, src_val.node);
        else src = isel_get_vr(e, src_val);
        if src == dest return;   // Coalesced away the copy? Ignore.
        isel_build_copy(e, dest, src);
      case ISD.CopyFromReg;
        src := isel_register_of(dag, isel_operand(dag, n, 1).node);
        isel_emit_copy_from_reg(e, SDValue.{n, 0}, is_clone, src);
      case ISD.EH_LABEL;
        i := isel_create_mi(MI_TARGET_EH_LABEL);
        mi_add_mcsym(i, sd_eh_label_symbol(dag, n));
        isel_insert(e, i);
      case ISD.ANNOTATION_LABEL;
        isel_fatal("unsupported: ANNOTATION_LABEL in InstrEmitter");
      case ISD.LIFETIME_START; #through; case ISD.LIFETIME_END;
        tar := cast(u32) (ifx o == ISD.LIFETIME_START then X86.LIFETIME_START else X86.LIFETIME_END);
        i := isel_create_mi(tar);
        mi_add_fi(i, sd_frame_index(dag, isel_operand(dag, n, 1).node));
        isel_insert(e, i);
      case ISD.PSEUDO_PROBE;
        isel_fatal("unsupported: pseudo probes");
      case ISD.INLINEASM;
        isel_emit_inlineasm(e, n, is_clone, is_cloned);
      case ISD.INLINEASM_BR;
        isel_fatal("unsupported: asm goto (INLINEASM_BR) in InstrEmitter");
      case;
        isel_fatal(tprint("This target-independent node should have been selected: %", isd_node_name(o)));
    }
}

// EmitNode
isel_emit_node :: (e: *Isel_Emitter, n: u32, is_clone: bool, is_cloned: bool) {
    if isel_is_machine_node(e.st.dag, n) isel_emit_machine_node(e, n, is_clone, is_cloned);
    else isel_emit_special_node(e, n, is_clone, is_cloned);
}

// ScheduleDAGSDNodes::EmitSchedule: emit every SUnit (its glued nodes top-down) at the insertion point.
// Returns the new insertion point (unchanged: we insert before it).
isel_emit_schedule :: (s: *Isel_Sched, mbb: Mbb, insert_pos: Mi) -> Mi {
    e: Isel_Emitter;
    e.st = s.st;
    e.mbb = mbb;
    e.insert_pos = insert_pos;
    e.vr_base_map.allocator = temp;
    dag := s.st.dag;
    glued: [..] u32;
    glued.allocator = temp;
    for su: s.sequence {
        n := s.sunits[su].node;
        if n == ISEL_NO_NODE { isel_emit_phys_reg_copy(*e, s, su); continue; }
        // For pre-regalloc scheduling, create instructions corresponding to the SDNode and any glued SDNodes and
        // append them to the block.
        glued.count = 0;
        g := isel_glued_node(dag, n);
        while g != ISEL_NO_NODE { array_add(*glued, g); g = isel_glued_node(dag, g); }
        is_clone := s.sunits[su].orig != su;
        is_cloned := s.sunits[su].is_cloned;
        while glued.count {
            isel_emit_node(*e, pop(*glued), is_clone, is_cloned);
        }
        isel_emit_node(*e, n, is_clone, is_cloned);
    }
    return e.insert_pos;
}

isel_fatal_u8 :: (msg: string) -> u8 { isel_fatal(msg); return 0; }

// ScheduleDAGSDNodes::EmitPhysRegCopy: a copy SUnit of InsertCopiesAndMoveSuccs
isel_emit_phys_reg_copy :: (e: *Isel_Emitter, s: *Isel_Sched, su: u32) {
    e.copy_vr_base_map.allocator = temp;
    for pred: s.sunits[su].preds {
        if pred.is_chain || pred.is_artificial continue;   // ignore chain preds
        if s.sunits[pred.su].copy_dst_rc >= 0 {
            // Copy to physical register.
            found, vr := table_find(*e.copy_vr_base_map, pred.su);
            assert(found, "Node emitted out of order - late");
            // Find the destination physical register.
            reg: u32 = 0;
            for succ: s.sunits[su].succs {
                if succ.is_chain || succ.is_artificial continue;
                if succ.reg { reg = succ.reg; break; }
            }
            i := isel_create_mi(MI_TARGET_COPY);
            mi_add_reg(i, reg, MO_DEF);
            mi_add_reg(i, vr);
            isel_insert(e, i);
        } else {
            // Copy from physical register.
            assert(pred.reg != 0, "Unknown physical register!");
            vr := mri_create_vreg(cast(u32) s.sunits[su].copy_dst_rc);
            table_set(*e.copy_vr_base_map, su, vr);
            i := isel_create_mi(MI_TARGET_COPY);
            mi_add_reg(i, vr, MO_DEF);
            mi_add_reg(i, pred.reg);
            isel_insert(e, i);
        }
        break;
    }
}
