// SelectionDAGISel::SelectAllBasicBlocks (the SelectionDAG path; no FastISel) and FinishBasicBlock for one
// function. Ported from llvm/lib/CodeGen/SelectionDAG/SelectionDAGISel.cpp. The caller (the llc driver) has
// done mf_reset for f; FunctionLoweringInfo::set (fli_set, jai_cg_sdag) creates the MBBs, frame objects and PHIs.
isel_select_all_basic_blocks :: (f: Value_Id, ctx: *X86_Pattern_Pred_Ctx, opt_level: s32) {
    xl := *tti_get(f).xl;
    fli: Sd_Fli;
    fli_set(*fli, f, xl);
    // FuncInfo->BPI (UseMBPI && maintainPGOProfile: OptLevel != None): the Branch Probability Analysis that llc runs
    // right before instruction selection, on the IR after CodeGenPrepare and its friends.
    if opt_level != 0 {
        none: Preserved;
        fam_invalidate(f, none);
        fli.bpi = get_bpi(f);
    }
    sd_eh_function_begin(*fli);   // EH pads, the function's EH tables (sd_eh.jai)
    b: Sd_Builder;
    sdb_function_begin(*b, *fli, xl);
    for bb: sd_function_rpo(f) {
        // The block's scratch memory (ptemp) is released after it is selected: a big function kept every block's
        // DAG-building and legalization scratch until its end (426 MB for one 8000-alloca function at -O0).
        block_ptemp_mark := ptemp_get_mark();
        defer ptemp_set_mark(block_ptemp_mark);
        // Setup an EH landing-pad block (PrepareEHLandingPad), then SelectBasicBlock: build the DAG of the block
        // (LowerArguments for the entry block).
        if opt_level != 0 {
            // LiveOutRegInfo of the block's PHIs: computed when every predecessor was visited, else invalid
            all_preds_visited := true;
            preds: [..] Value_Id; preds.allocator = temp;
            block_predecessors(bb, *preds);
            for p: preds if !table_contains(*fli.visited_bbs, p) { all_preds_visited = false; break; }
            for phi: block_insts(bb) {
                if inst_op(phi) != .PHI break;
                if all_preds_visited fli_compute_phi_live_out_reg_info(*fli, phi);
                else fli_invalidate_phi_live_out_reg_info(*fli, phi);
            }
            table_set(*fli.visited_bbs, bb, true);
        }
        if mfn.blocks[fli_get_mbb(*fli, bb)].is_eh_pad sd_eh_prepare_landing_pad(*fli, bb);
        sdb_build_block_dag(*b, bb);
        mbb := cast(Mbb) fli.mbb;
        // CodeGenAndEmitDAG: combine / legalize types / legalize / combine, then select, schedule, emit.
        xl_legalize_and_combine(*b.dag, xl);
        if opt_level != 0 sd_compute_live_out_vreg_info(*b.dag, *fli);
        if llc_opts.jai_dump_sdag { sb: String_Builder; append(*sb, "Legalized selection DAG:\n"); sd_dump(*sb, *b.dag); write_string(builder_to_string(*sb), to_standard_error = true); }
        st: Isel_State;
        isel_init_function(*st, *b.dag, ctx, opt_level);
        isel_select_schedule_emit(*st, mbb, MI_NONE);
        isel_finish_basic_block(*b, *fli, xl, ctx, opt_level, mbb);
        fli.phi_nodes_to_update.count = 0;
    }
    sdb_function_end(*b);   // the DAG's memory is reused by the next function
    isel_function_end();
}

// The end of runOnMachineFunction's selection part: live-in copies, MFI.hasCalls (shared with fi_driver.jai)
isel_function_end :: () {
    // runOnMachineFunction: copy the live-in argument registers into their vregs at the top of the entry block.
    mri_emit_live_in_copies(mfn.first_block);
    // runOnMachineFunction: determine if there are any calls in this machine function (a tail call is a return
    // too and doesn't count). Inline asm is not lowered, so the stack-aligning-inline-asm / hasInlineAsm part is moot.
    cb := mfn.first_block;
    while cb != MI_NONE {
        i := mbb(cb).first;
        while i != MI_NONE {
            opc := mi(i).opcode;
            if mcid_is_call(opc) && !mcid_has(opc, MCID.Return) mfn.frame.has_calls = true;
            i = mi(i).next;
        }
        cb = mbb(cb).next;
    }
}

// FinishBasicBlock (SelectionDAGISel.cpp): the PHI inputs of the block's successors, then the bit test, jump table
// and -O0 switch case blocks that the block's switch lowering left (each its own DAG). Shared with FastISel's driver
// (fi_driver.jai).
isel_finish_basic_block :: (b: *Sd_Builder, fli: *Sd_Fli, xl: *X86_Lowering, ctx: *X86_Pattern_Pred_Ctx, opt_level: s32, mbb: Mbb) {
    // FinishBasicBlock: now that we know what the last MBB the IR block expanded is, update PHI nodes in
    // successors.
    for fli.phi_nodes_to_update {
        assert(it.mi != NONE, "PHI MachineInstr missing (fli_set)");
        if !mbb_is_successor(mbb, mi(it.mi).parent) continue;
        mi_add_reg(it.mi, it.reg);
        mi_add_mbb(it.mi, mbb);
    }
    // FinishBasicBlock: the bit test blocks.
    for k: 0..b.bt_cases.count - 1 {
        if !b.bt_cases[k].emitted {
            sdb_build_bit_test_header_dag(b, k);
            xl_legalize_and_combine(*b.dag, xl);
    if opt_level != 0 sd_compute_live_out_vreg_info(*b.dag, fli);
            hst: Isel_State;
            isel_init_function(*hst, *b.dag, ctx, opt_level);
            isel_select_schedule_emit(*hst, cast(Mbb) b.bt_cases[k].parent, MI_NONE);
        }
        btb := *b.bt_cases[k];
        ej := btb.cases.count;
        j := 0;
        unhandled_prob := btb.prob;
        while j < ej {
            unhandled_prob = bp_sub(unhandled_prob, btb.cases[j].extra_prob);
            next_mbb: u32;
            last_skipped := (btb.contiguous_range || btb.fallthrough_unreachable) && j + 2 == ej;
            if last_skipped next_mbb = btb.cases[j + 1].target_bb;   // fall through to the final test's target
            else if j + 1 == ej next_mbb = btb.default_mbb;
            else next_mbb = btb.cases[j + 1].this_bb;
            sdb_build_bit_test_case_dag(b, k, j, next_mbb, unhandled_prob);
            xl_legalize_and_combine(*b.dag, xl);
    if opt_level != 0 sd_compute_live_out_vreg_info(*b.dag, fli);
            cst: Isel_State;
            isel_init_function(*cst, *b.dag, ctx, opt_level);
            isel_select_schedule_emit(*cst, cast(Mbb) btb.cases[j].this_bb, MI_NONE);
            if last_skipped { btb.cases.count -= 1; break; }   // the final bit test is not used
            j += 1;
        }
        for e: fli.phi_nodes_to_update {
            phi_mbb := mi(e.mi).parent;
            // "default" BB: from the header and, unless skipped, from the last case
            if phi_mbb == cast(Mbb) btb.default_mbb {
                mi_add_reg(e.mi, e.reg); mi_add_mbb(e.mi, cast(Mbb) btb.parent);
                if !btb.contiguous_range { mi_add_reg(e.mi, e.reg); mi_add_mbb(e.mi, cast(Mbb) btb.cases[btb.cases.count - 1].this_bb); }
            }
            for bt: btb.cases if mbb_is_successor(cast(Mbb) bt.this_bb, phi_mbb) { mi_add_reg(e.mi, e.reg); mi_add_mbb(e.mi, cast(Mbb) bt.this_bb); }
        }
    }
    b.bt_cases.count = 0;
    // FinishBasicBlock: the jump tables (their headers were emitted with the switch block at -O0).
    for k: 0..b.jt_cases.count - 1 {
        if !b.jt_cases[k].emitted {
            // Lower header first, if it wasn't already lowered
            sdb_build_jump_table_header_dag(b, k);
            xl_legalize_and_combine(*b.dag, xl);
    if opt_level != 0 sd_compute_live_out_vreg_info(*b.dag, fli);
            hst: Isel_State;
            isel_init_function(*hst, *b.dag, ctx, opt_level);
            isel_select_schedule_emit(*hst, cast(Mbb) b.jt_cases[k].header_bb, MI_NONE);
        }
        sdb_build_jump_table_dag(b, k);
        jt := *b.jt_cases[k];
        jmbb := cast(Mbb) jt.mbb;
        xl_legalize_and_combine(*b.dag, xl);
    if opt_level != 0 sd_compute_live_out_vreg_info(*b.dag, fli);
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
        sdb_build_switch_case_dag(b, k);
        case_mbb := cast(Mbb) b.switch_cases[k].this_bb;
        xl_legalize_and_combine(*b.dag, xl);
    if opt_level != 0 sd_compute_live_out_vreg_info(*b.dag, fli);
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
