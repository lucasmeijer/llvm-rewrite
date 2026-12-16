// SelectionDAGISel's per-block driver (CodeGenAndEmitDAG) and the per-function state setup.
// Ported from llvm/lib/CodeGen/SelectionDAG/SelectionDAGISel.cpp (CodeGenAndEmitDAG, CreateScheduler).
//
// CodeGenAndEmitDAG at -O0: combine(BeforeLegalizeTypes) -> LegalizeTypes -> combine(AfterLegalizeTypes) ->
// LegalizeVectorOps -> LegalizeDAG -> combine(AfterLegalizeDAG) (all jai_cg_lower's xl_legalize_and_combine)
// -> DoInstructionSelection -> createSourceListDAGScheduler (OptLevel None) -> EmitSchedule.

// Fill the per-function selector state (SelectionDAGISel::runOnMachineFunction / X86DAGToDAGISel setup).
isel_init_function :: (st: *Isel_State, dag: *Sel_Dag, ctx: *X86_Pattern_Pred_Ctx, opt_level: s32) {
    st.dag = dag;
    st.sub = ctx;
    st.opt_level = opt_level;
}

// CodeGenAndEmitDAG for the DAG of one block, already built and legalized (the caller runs
// xl_legalize_and_combine first): select, schedule and emit the MachineInstrs into mbb before insert_pos
// (MI_NONE = at the end). Returns the insertion point after the emitted code (FuncInfo->InsertPt).
isel_select_schedule_emit :: (st: *Isel_State, mbb: Mbb, insert_pos: Mi) -> Mi {
    // Third, instruction select all of the operations to machine code, adding the code to the MachineBasicBlock.
    if time_passes tp_begin("isel: Instruction Selection");
    isel_do_instruction_selection(st);
    // Schedule machine code.
    if time_passes { tp_end(); tp_begin("isel: Instruction Scheduling"); }
    sched := isel_schedule(st, mbb_is_successor(mbb, mbb));
    // Emit machine code to BB. This can change 'BB' to the last block being inserted into.
    if time_passes { tp_end(); tp_begin("isel: Instruction Creation"); }
    r := isel_emit_schedule(sched, mbb, insert_pos);
    if time_passes tp_end();
    return r;
}

// ---------------------------------------------------------------- self test

// llc -jai-isel-selftest: builds small legal DAGs by hand, selects them with the real X86 matcher table,
// schedules and emits them, and prints the MachineInstrs (opcode names and operands).
isel_selftest :: () {
    sb: String_Builder;
    xl := New(X86_Lowering);
    xl.triple = "x86_64-unknown-linux-gnu";
    ctx: X86_Pattern_Pred_Ctx;
    ctx.st = xl;

    for k: 0..4 {
        name := string.["add_i32", "shl_sub_i64", "sdivrem_i32", "store_load_fi", "setcc_slt"][k];
        mf_reset(NONE, name, 0);
        bb := mbb_create();
        mf_push_block(bb);
        dag: Sel_Dag;
        sd_init(*dag);
        rc32 := cast(u32) X86.GR32RegClassID;
        rc64 := cast(u32) X86.GR64RegClassID;
        if k == {
          case 0;   // vreg2 = add vreg0, vreg1 (i32)
            v0 := mri_create_vreg(rc32); v1 := mri_create_vreg(rc32); v2 := mri_create_vreg(rc32);
            a := sd_get_copy_from_reg(*dag, dag.entry, v0, .i32);
            b := sd_get_copy_from_reg(*dag, dag.entry, v1, .i32);
            s := sd_get_node(*dag, ISD.ADD, .i32, a, b);
            dag.root = sd_get_copy_to_reg(*dag, dag.entry, v2, s);
          case 1;   // vreg1 = shl vreg0, 3 (i64); vreg2 = sub vreg0, 42
            v0 := mri_create_vreg(rc64); v1 := mri_create_vreg(rc64); v2 := mri_create_vreg(rc64);
            a := sd_get_copy_from_reg(*dag, dag.entry, v0, .i64);
            sh := sd_get_node(*dag, ISD.SHL, .i64, a, sd_get_constant(*dag, 3, .i8));
            su := sd_get_node(*dag, ISD.SUB, .i64, a, sd_get_constant(*dag, 42, .i64));
            c1 := sd_get_copy_to_reg(*dag, dag.entry, v1, sh);
            c2 := sd_get_copy_to_reg(*dag, dag.entry, v2, su);
            dag.root = sd_get_token_factor(*dag, .[c1, c2]);
          case 2;   // vreg2 = sdivrem(vreg0, vreg1).0 (i32): CDQ/IDIV through EAX/EDX
            v0 := mri_create_vreg(rc32); v1 := mri_create_vreg(rc32); v2 := mri_create_vreg(rc32);
            a := sd_get_copy_from_reg(*dag, dag.entry, v0, .i32);
            b := sd_get_copy_from_reg(*dag, dag.entry, v1, .i32);
            dr := sd_get_node_vts(*dag, ISD.SDIVREM, sd_get_vt_list(*dag, .i32, .i32), .[a, b]);
            dag.root = sd_get_copy_to_reg(*dag, dag.entry, v2, dr);
          case 3;   // store i32 vreg0 -> fi#0; vreg1 = load i32 fi#0 + 4
            v0 := mri_create_vreg(rc32); v1 := mri_create_vreg(rc32);
            a := sd_get_copy_from_reg(*dag, dag.entry, v0, .i32);
            fi := sd_get_frame_index(*dag, 0, .i64);
            m: Sd_Mem_Operand;
            m.size = 4; m.align = 4; m.flags = SD_MMO_STORE;
            stv := sd_get_store(*dag, dag.entry, a, fi, sd_new_mmo(*dag, m));
            m.flags = SD_MMO_LOAD;
            addr := sd_get_node(*dag, ISD.ADD, .i64, fi, sd_get_constant(*dag, 4, .i64));
            ld := sd_get_load(*dag, .i32, stv, addr, sd_new_mmo(*dag, m));
            dag.root = sd_get_copy_to_reg(*dag, SDValue.{ld.node, 1}, v1, ld);
          case 4;   // vreg2 = zext(setcc slt vreg0, vreg1) as X86ISD.SETCC(COND_L, X86ISD.CMP)
            v0 := mri_create_vreg(rc32); v1 := mri_create_vreg(rc32); v2 := mri_create_vreg(cast(u32) X86.GR8RegClassID);
            a := sd_get_copy_from_reg(*dag, dag.entry, v0, .i32);
            b := sd_get_copy_from_reg(*dag, dag.entry, v1, .i32);
            cmp := sd_get_node(*dag, X86ISD.CMP, .i32, a, b);
            cc := sd_get_constant(*dag, X86.COND_L, .i8, is_target = true);
            setcc := sd_get_node(*dag, X86ISD.SETCC, .i8, cc, cmp);
            dag.root = sd_get_copy_to_reg(*dag, dag.entry, v2, setcc);
        }
        st: Isel_State;
        isel_init_function(*st, *dag, *ctx, 0);
        isel_select_schedule_emit(*st, bb, MI_NONE);
        print_to_builder(*sb, "== %\n", name);
        i := mbb(bb).first;
        while i != MI_NONE {
            isel_debug_print_mi(*sb, i);
            i = mi(i).next;
        }
    }
    write_string(builder_to_string(*sb));
}

// A plain listing of a MachineInstr for tests and debugging (the MIR printer is mi_print.jai).
isel_debug_print_mi :: (sb: *String_Builder, i: Mi) {
    print_to_builder(sb, "  %", x86_opcode_name(mi(i).opcode));
    for k: 0..mi_num_operands(i) - 1 {
        o := mi_op(i, k);
        append(sb, ifx k == 0 then " " else ", ");
        if o.kind == {
          case .REGISTER;
            if o.flags & MO_IMPLICIT append(sb, "implicit ");
            if o.flags & MO_DEF append(sb, "def ");
            if o.flags & MO_DEAD append(sb, "dead ");
            if o.flags & MO_KILL append(sb, "killed ");
            if o.reg == 0 append(sb, "$noreg");
            else if mreg_is_virtual(o.reg) print_to_builder(sb, "%%", "%", mreg_virt_index(o.reg));
            else print_to_builder(sb, "$%", to_lower_copy(x86_reg_name(o.reg)));
            if o.sub_reg print_to_builder(sb, ":%", x86_sub_reg_idx_name(o.sub_reg));
          case .IMMEDIATE; print_to_builder(sb, "%", o.imm);
          case .FRAME_INDEX; print_to_builder(sb, "%%.%", "%", "stack", o.index);
          case .GLOBAL_ADDRESS; print_to_builder(sb, "@g%", o.value);
          case .MBB; print_to_builder(sb, "%%bb.%", "%", o.index);
          case .REGISTER_MASK; append(sb, "<regmask>");
          case; print_to_builder(sb, "<%>", o.kind);
        }
    }
    append(sb, "\n");
}
