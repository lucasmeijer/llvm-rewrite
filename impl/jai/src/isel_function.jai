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
        st: Isel_State;
        isel_init_function(*st, *b.dag, ctx, opt_level);
        isel_select_schedule_emit(*st, mbb, MI_NONE);
        // FinishBasicBlock: update PHI nodes in successors with the registers live out of this block.
        for fli.phi_nodes_to_update {
            assert(it.mi != NONE, "PHI MachineInstr missing (fli_set)");
            mi_add_reg(it.mi, it.reg);
            mi_add_mbb(it.mi, mbb);
        }
        fli.phi_nodes_to_update.count = 0;
    }
}
