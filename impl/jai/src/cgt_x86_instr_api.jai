// Accessors over the generated MCInstrDesc table (cgt_x86_instrs.jai): ports of MCInstrDesc / MCOperandInfo /
// MCInstrInfo queries (include/llvm/MC/MCInstrDesc.h, MCInstrInfo.h) and TargetInstrInfo::getRegClass.
// Opcodes are plain u32 (X86.MOV32rr, X86.COPY, ...).

x86_desc :: (opc: u32) -> *Mc_Instr_Desc { return *X86_INSTR_DESCS[opc]; }
// MCInstrInfo::getName: "MOV32rr".
x86_opcode_name :: (opc: u32) -> string { if opc >= X86.INSTRUCTION_LIST_END return "<bad opcode>"; return X86_INSTR_NAMES[opc]; }
// MCInstrDesc::getFlags() & (1 << flag): mcid_has(X86.CALL64pcrel32, MCID.Call).
mcid_has :: (opc: u32, flag: u32) -> bool { return (X86_INSTR_DESCS[opc].flags >> flag) & 1 != 0; }
mcid_num_operands :: (opc: u32) -> u32 { return X86_INSTR_DESCS[opc].num_operands; }
mcid_num_defs :: (opc: u32) -> u32 { return X86_INSTR_DESCS[opc].num_defs; }
mcid_size :: (opc: u32) -> u32 { return X86_INSTR_DESCS[opc].size; }
mcid_ts_flags :: (opc: u32) -> u64 { return X86_INSTR_DESCS[opc].ts_flags; }
mcid_sched_class :: (opc: u32) -> u32 { return X86_INSTR_DESCS[opc].sched_class; }
// MCInstrDesc::operands(): one row per declared operand (num_operands rows).
mcid_operands :: (opc: u32) -> [] Mc_Operand_Info {
    d := *X86_INSTR_DESCS[opc];
    s: [] Mc_Operand_Info = X86_OPERAND_INFOS;
    s.data += d.op_info_offset;
    s.count = d.num_operands;
    return s;
}
// MCInstrDesc::implicit_uses() / implicit_defs().
mcid_implicit_uses :: (opc: u32) -> [] u16 {
    d := *X86_INSTR_DESCS[opc];
    s: [] u16 = X86_IMPLICIT_OPS;
    s.data += d.implicit_offset;
    s.count = d.num_implicit_uses;
    return s;
}
mcid_implicit_defs :: (opc: u32) -> [] u16 {
    d := *X86_INSTR_DESCS[opc];
    s: [] u16 = X86_IMPLICIT_OPS;
    s.data += d.implicit_offset + d.num_implicit_uses;
    s.count = d.num_implicit_defs;
    return s;
}
// MCInstrDesc::hasImplicitDefOfPhysReg / hasImplicitUseOfPhysReg (exact register, no aliasing).
mcid_has_implicit_def :: (opc: u32, reg: u32) -> bool { for mcid_implicit_defs(opc) if it == reg return true; return false; }
mcid_has_implicit_use :: (opc: u32, reg: u32) -> bool { for mcid_implicit_uses(opc) if it == reg return true; return false; }

// MCInstrDesc::getOperandConstraint(op, MCOI::TIED_TO): the operand op is tied to, -1 = none.
mcid_tied_to :: (opc: u32, op: u32) -> s32 {
    if op >= mcid_num_operands(opc) return -1;
    return mcoi_tied_to(mcid_operands(opc)[op]);
}
mcoi_tied_to :: (oi: Mc_Operand_Info) -> s32 {
    if oi.constraints & (1 << MCOI.TIED_TO) return cast(s32) ((oi.constraints >> 4) & 0xF);
    return -1;
}
mcoi_early_clobber :: (oi: Mc_Operand_Info) -> bool { return oi.constraints & (1 << MCOI.EARLY_CLOBBER) != 0; }
mcoi_is_predicate :: (oi: Mc_Operand_Info) -> bool { return oi.flags & (1 << MCOI.Predicate) != 0; }
mcoi_is_optional_def :: (oi: Mc_Operand_Info) -> bool { return oi.flags & (1 << MCOI.OptionalDef) != 0; }
mcoi_is_branch_target :: (oi: Mc_Operand_Info) -> bool { return oi.flags & (1 << MCOI.BranchTarget) != 0; }
mcoi_is_lookup_reg_class_by_hw_mode :: (oi: Mc_Operand_Info) -> bool { return oi.flags & (1 << MCOI.LookupRegClassByHwMode) != 0; }
// The register class of an operand (TargetInstrInfo::getRegClass / MCInstrInfo::getOpRegClassID): -1 = none.
// hw_mode: 0 = DefaultMode (32-bit), 1 = X86_64, 2 = X86_64_X32 (the subtarget's RegInfo HwMode).
mcoi_reg_class :: (oi: Mc_Operand_Info, hw_mode: u32) -> s32 {
    if oi.reg_class < 0 return -1;
    if mcoi_is_lookup_reg_class_by_hw_mode(oi) return X86_REG_CLASS_BY_HW_MODE[hw_mode * X86_NUM_HW_RC + cast(u32) oi.reg_class];
    return oi.reg_class;
}
mcid_op_reg_class :: (opc: u32, op: u32, hw_mode: u32) -> s32 {
    if op >= mcid_num_operands(opc) return -1;
    return mcoi_reg_class(mcid_operands(opc)[op], hw_mode);
}

// A few MCInstrDesc predicates by their LLVM names.
mcid_is_variadic :: (opc: u32) -> bool { return mcid_has(opc, MCID.Variadic); }
mcid_is_pseudo :: (opc: u32) -> bool { return mcid_has(opc, MCID.Pseudo); }
mcid_is_meta :: (opc: u32) -> bool { return mcid_has(opc, MCID.Meta); }
mcid_is_call :: (opc: u32) -> bool { return mcid_has(opc, MCID.Call); }
mcid_is_return :: (opc: u32) -> bool { return mcid_has(opc, MCID.Return); }
mcid_is_terminator :: (opc: u32) -> bool { return mcid_has(opc, MCID.Terminator); }
mcid_is_branch :: (opc: u32) -> bool { return mcid_has(opc, MCID.Branch); }
mcid_is_barrier :: (opc: u32) -> bool { return mcid_has(opc, MCID.Barrier); }
mcid_may_load :: (opc: u32) -> bool { return mcid_has(opc, MCID.MayLoad); }
mcid_may_store :: (opc: u32) -> bool { return mcid_has(opc, MCID.MayStore); }
mcid_is_commutable :: (opc: u32) -> bool { return mcid_has(opc, MCID.Commutable); }
mcid_has_unmodeled_side_effects :: (opc: u32) -> bool { return mcid_has(opc, MCID.UnmodeledSideEffects); }
mcid_uses_custom_inserter :: (opc: u32) -> bool { return mcid_has(opc, MCID.UsesCustomInserter); }
mcid_has_post_isel_hook :: (opc: u32) -> bool { return mcid_has(opc, MCID.HasPostISelHook); }
