// SelectionDAGISel::SelectAllBasicBlocks (the SelectionDAG path; no FastISel) and FinishBasicBlock for one
// function. Ported from llvm/lib/CodeGen/SelectionDAG/SelectionDAGISel.cpp. The caller (the llc driver) has
// done mf_reset for f; FunctionLoweringInfo::set (fli_set, jai_cg_sdag) creates the MBBs, frame objects and PHIs.
isel_select_all_basic_blocks :: (f: Value_Id, ctx: *X86_Pattern_Pred_Ctx, opt_level: s32) {
    xl := *tti_get(f).xl;
    fli: Sd_Fli;
    fli_set(*fli, f, xl);
    b: Sd_Builder;
    sdb_function_begin(*b, *fli, xl);
    for bb: sd_function_rpo(f) {
        // SelectBasicBlock: build the DAG of the block (LowerArguments for the entry block).
        sdb_build_block_dag(*b, bb);
        mbb := cast(Mbb) fli.mbb;
        // CodeGenAndEmitDAG: combine / legalize types / legalize / combine, then select, schedule, emit.
        xl_legalize_and_combine(*b.dag, xl);
        if llc_opts.jai_dump_sdag { sb: String_Builder; append(*sb, "Legalized selection DAG:\n"); sd_dump(*sb, *b.dag); write_string(builder_to_string(*sb), to_standard_error = true); }
        st: Isel_State;
        isel_init_function(*st, *b.dag, ctx, opt_level);
        isel_select_schedule_emit(*st, mbb, MI_NONE);
        // FinishBasicBlock: now that we know what the last MBB the IR block expanded is, update PHI nodes in
        // successors.
        for fli.phi_nodes_to_update {
            assert(it.mi != NONE, "PHI MachineInstr missing (fli_set)");
            if !mbb_is_successor(mbb, mi(it.mi).parent) continue;
            mi_add_reg(it.mi, it.reg);
            mi_add_mbb(it.mi, mbb);
        }
        // FinishBasicBlock: the jump tables (their headers were emitted with the switch block at -O0).
        for k: 0..b.jt_cases.count - 1 {
            if !b.jt_cases[k].emitted {
                // Lower header first, if it wasn't already lowered
                sdb_build_jump_table_header_dag(*b, k);
                xl_legalize_and_combine(*b.dag, xl);
                hst: Isel_State;
                isel_init_function(*hst, *b.dag, ctx, opt_level);
                isel_select_schedule_emit(*hst, cast(Mbb) b.jt_cases[k].header_bb, MI_NONE);
            }
            sdb_build_jump_table_dag(*b, k);
            jt := *b.jt_cases[k];
            jmbb := cast(Mbb) jt.mbb;
            xl_legalize_and_combine(*b.dag, xl);
            jst: Isel_State;
            isel_init_function(*jst, *b.dag, ctx, opt_level);
            isel_select_schedule_emit(*jst, jmbb, MI_NONE);
            for e: fli.phi_nodes_to_update {
                phi_mbb := mi(e.mi).parent;
                // "default" BB. We can go there only from header BB.
                if phi_mbb == cast(Mbb) jt.default_mbb { mi_add_reg(e.mi, e.reg); mi_add_mbb(e.mi, cast(Mbb) jt.header_bb); }
                // JT BB. Just iterate over successors here
                if mbb_is_successor(jmbb, phi_mbb) { mi_add_reg(e.mi, e.reg); mi_add_mbb(e.mi, jmbb); }
            }
        }
        b.jt_cases.count = 0;
        // FinishBasicBlock: the -O0 switch lowering's case blocks (SwitchCases), each its own DAG.
        for k: 0..b.switch_cases.count - 1 {
            sdb_build_switch_case_dag(*b, k);
            case_mbb := cast(Mbb) b.switch_cases[k].this_bb;
            xl_legalize_and_combine(*b.dag, xl);
            cst: Isel_State;
            isel_init_function(*cst, *b.dag, ctx, opt_level);
            isel_select_schedule_emit(*cst, case_mbb, MI_NONE);
            // PHIs in the case's successors get (reg, this case block) when this block is their predecessor.
            for e: fli.phi_nodes_to_update {
                phi_mbb := mi(e.mi).parent;
                if phi_mbb == cast(Mbb) b.switch_cases[k].true_bb || phi_mbb == cast(Mbb) b.switch_cases[k].false_bb {
                    if mbb_is_successor(case_mbb, phi_mbb) { mi_add_reg(e.mi, e.reg); mi_add_mbb(e.mi, case_mbb); }
                }
            }
        }
        b.switch_cases.count = 0;
        fli.phi_nodes_to_update.count = 0;
    }
    // runOnMachineFunction: copy the live-in argument registers into their vregs at the top of the entry block.
    mri_emit_live_in_copies(mfn.first_block);
}

// MachineRegisterInfo::EmitLiveInCopies (MachineRegisterInfo.cpp)
mri_emit_live_in_copies :: (entry: Mbb) {
    i := 0;
    while i < mfn.live_ins.count {
        li := mfn.live_ins[i];
        if li.virt {
            if mri_use_empty(li.virt) {   // no non-debug uses: drop it
                array_ordered_remove_by_index(*mfn.live_ins, i);
                continue;
            }
            m := mi_build(entry, mbb(entry).first, MI_TARGET_COPY);
            mi_add_reg(m, li.virt, MO_DEF);
            mi_add_reg(m, li.phys);
        }
        mbb_add_live_in(entry, li.phys);
        i += 1;
    }
}
