// __builtin_setjmp / __builtin_longjmp: llvm.eh.sjlj.setjmp / llvm.eh.sjlj.longjmp for x86-64 (small code model,
// static relocation). Ported from llvm/lib/CodeGen/SelectionDAG/SelectionDAGBuilder.cpp (visitIntrinsicCall
// eh_sjlj_setjmp / eh_sjlj_longjmp) and llvm/lib/Target/X86/X86ISelLowering.cpp (lowerEH_SJLJ_SETJMP,
// lowerEH_SJLJ_LONGJMP, emitEHSjLjSetJmp, emitEHSjLjLongJmp). The CET shadow-stack fixups
// ("cf-protection-return") and the base-pointer restore fail loudly.

IID_EH_SJLJ_SETJMP :: #run iid_by_name("llvm.eh.sjlj.setjmp");
IID_EH_SJLJ_LONGJMP :: #run iid_by_name("llvm.eh.sjlj.longjmp");

sdb_visit_eh_sjlj_setjmp :: (b: *Sd_Builder, i: Value_Id) {
    dag := *b.dag;
    root := sdb_get_root(b);
    buf := sdb_get_value(b, call_arg(i, 0));
    sdb_cur_loc(b);
    n := sd_get_node_vts(dag, ISD.EH_SJLJ_SETJMP, sd_get_vt_list(dag, .i32, .Other), .[root, buf]);
    sdb_set_value(b, i, .{ n.node, 0 });
    dag.root = .{ n.node, 1 };
}
sdb_visit_eh_sjlj_longjmp :: (b: *Sd_Builder, i: Value_Id) {
    dag := *b.dag;
    root := sdb_get_root(b);
    buf := sdb_get_value(b, call_arg(i, 0));
    sdb_cur_loc(b);
    dag.root = sd_get_node(dag, ISD.EH_SJLJ_LONGJMP, .Other, root, buf);
}

xl_lower_eh_sjlj :: (dag: *Sel_Dag, op: SDValue) -> SDValue {
    n := op.node;
    if sd_opc(dag, n) == ISD.EH_SJLJ_SETJMP
        return sd_get_node_vts(dag, X86ISD.EH_SJLJ_SETJMP, sd_get_vt_list(dag, .i32, .Other), .[sd_op(dag, n, 0), sd_op(dag, n, 1)]);
    return sd_get_node(dag, X86ISD.EH_SJLJ_LONGJMP, .Other, sd_op(dag, n, 0), sd_op(dag, n, 1));
}

xl_sjlj_check_unsupported :: () {
    if module_flag("cf-protection-return") != NONE xl_fatal("unsupported: __builtin_setjmp/longjmp with cf-protection-return (shadow stack fixups)");
}

// copy the 5 address operands of `from` (starting at `first`) to `to`, adding `disp_add` to the displacement
xl_sjlj_add_address :: (to: Mi, from: Mi, first: u32, disp_add: s64, keep_kill: bool) {
    for k: 0..4 {
        o := mfn.operands[ra_op(from, first + cast(u32) k)];
        o.parent = MI_NONE;
        o.tied_to = 0;
        if o.kind == .REGISTER && !keep_kill o.flags &= ~cast(u16) MO_KILL;
        if k == 3 {
            // MachineInstrBuilder::addDisp
            if o.kind == .IMMEDIATE o.imm += disp_add;
            else if o.kind == .GLOBAL_ADDRESS || o.kind == .EXTERNAL_SYMBOL || o.kind == .CONSTANT_POOL_INDEX || o.kind == .BLOCK_ADDRESS || o.kind == .TARGET_INDEX o.imm += disp_add;
            else if disp_add != 0 xl_fatal("unsupported: addDisp on this operand kind");
        }
        mi_add_operand(to, o);
    }
}

// emitEHSjLjSetJmp
xl_emit_eh_sjlj_setjmp :: (i: Mi, this_mbb: Mbb) -> Mbb {
    xl_sjlj_check_unsupported();
    if ra_tfl_has_base_pointer() xl_fatal("unsupported: __builtin_setjmp in a function with a base pointer");
    dst := ra_mo_reg(ra_op(i, 0));
    rc := mfn.vregs[dst & 0x7FFF_FFFF].rc;
    main_dst := mri_create_vreg(rc);
    restore_dst := mri_create_vreg(rc);
    mem_slot: u32 = 1;
    llvm_bb := mfn.blocks[this_mbb].ir_block;
    main_mbb := mbb_create(llvm_bb);
    sink_mbb := mbb_create(llvm_bb);
    restore_mbb := mbb_create(llvm_bb);
    it := ra_mbb_next(this_mbb);
    mf_insert_block(it, main_mbb);
    mf_insert_block(it, sink_mbb);
    mf_push_block(restore_mbb);
    mfn.blocks[restore_mbb].machine_block_address_taken = true;

    // Transfer the remainder of BB and its successor edges to sinkMBB.
    r := ra_mi_next(i);
    while r != MI_NONE { nr := ra_mi_next(r); mi_move_before(r, sink_mbb, MI_NONE); r = nr; }
    xl_transfer_successors_and_update_phis(sink_mbb, this_mbb);

    // thisMBB: buf[1] = restoreMBB (small code model, not PIC: an immediate label)
    st := ra_build_mi(this_mbb, i, X86.MOV64mi32);
    xl_sjlj_add_address(st, i, mem_slot, 8, true);
    mi_add_mbb(st, restore_mbb);
    for m: mfn.instrs[i].mem_ops array_add(*mfn.instrs[st].mem_ops, m);
    // EH_SjLj_Setup restoreMBB, clobbering everything
    su := ra_build_mi(this_mbb, i, X86.EH_SjLj_Setup);
    mi_add_mbb(su, restore_mbb);
    mi_add_regmask(su, mf_add_reg_mask(x86_reg_mask_by_index(xl_reg_mask_index("CSR_NoRegs"))));
    mbb_add_successor(this_mbb, main_mbb);
    mbb_add_successor(this_mbb, restore_mbb);

    // mainMBB: v_main = 0
    z := ra_build_mi(main_mbb, MI_NONE, X86.MOV32r0);
    ra_add_reg(z, main_dst, MO_DEF);
    ra_add_implicit_defs_uses(z);
    mbb_add_successor(main_mbb, sink_mbb);

    // sinkMBB: v = phi(main, restore)
    phi := ra_build_mi(sink_mbb, ra_mbb_first(sink_mbb), X86.PHI);
    ra_add_reg(phi, dst, MO_DEF);
    ra_add_reg(phi, main_dst, 0);
    mi_add_mbb(phi, main_mbb);
    ra_add_reg(phi, restore_dst, 0);
    mi_add_mbb(phi, restore_mbb);

    // restoreMBB: v_restore = 1; jmp sinkMBB
    one := ra_build_mi(restore_mbb, MI_NONE, X86.MOV32ri);
    ra_add_reg(one, restore_dst, MO_DEF);
    ra_add_imm(one, 1);
    j := ra_build_mi(restore_mbb, MI_NONE, X86.JMP_1);
    mi_add_mbb(j, sink_mbb);
    mbb_add_successor(restore_mbb, sink_mbb);

    ra_mi_erase(i);
    return sink_mbb;
}

// emitEHSjLjLongJmp
xl_emit_eh_sjlj_longjmp :: (i_in: Mi, this_mbb: Mbb) -> Mbb {
    i := i_in;
    xl_sjlj_check_unsupported();
    tmp := mri_create_vreg(X86.GR64RegClassID);
    // Deviation from the SelectionDAG port: a frame-index buffer would be addressed off RBP *after* the first load
    // has replaced RBP (llc -O0 -fast-isel=false miscompiles gcc-torture pr64242 that way; llc's default FastISel
    // materializes the address in a register first). Take the address into a register with LEA, as FastISel does.
    if mfn.operands[ra_op(i, 0)].kind == .FRAME_INDEX {
        addr := mri_create_vreg(X86.GR64RegClassID);
        lea := ra_build_mi(this_mbb, i, X86.LEA64r);
        ra_add_reg(lea, addr, MO_DEF);
        xl_sjlj_add_address(lea, i, 0, 0, false);
        nb := ra_build_mi(this_mbb, i, X86.EH_SjLj_LongJmp64);
        ra_add_reg(nb, addr, 0);
        ra_add_imm(nb, 1);
        ra_add_reg(nb, 0, 0);
        ra_add_imm(nb, 0);
        ra_add_reg(nb, 0, 0);
        for m: mfn.instrs[i].mem_ops array_add(*mfn.instrs[nb].mem_ops, m);
        ra_mi_erase(i);
        i = nb;
    }
    // Reload FP
    fp := ra_build_mi(this_mbb, i, X86.MOV64rm);
    ra_add_reg(fp, X86.RBP, MO_DEF);
    xl_sjlj_add_address(fp, i, 0, 0, false);
    for m: mfn.instrs[i].mem_ops array_add(*mfn.instrs[fp].mem_ops, m);
    mfn.instrs[fp].flags |= MIF_FRAME_DESTROY;
    // Reload IP
    ip := ra_build_mi(this_mbb, i, X86.MOV64rm);
    ra_add_reg(ip, tmp, MO_DEF);
    xl_sjlj_add_address(ip, i, 0, 8, false);
    for m: mfn.instrs[i].mem_ops array_add(*mfn.instrs[ip].mem_ops, m);
    // Reload SP
    sp := ra_build_mi(this_mbb, i, X86.MOV64rm);
    ra_add_reg(sp, X86.RSP, MO_DEF);
    xl_sjlj_add_address(sp, i, 0, 16, true);
    for m: mfn.instrs[i].mem_ops array_add(*mfn.instrs[sp].mem_ops, m);
    mfn.instrs[sp].flags |= MIF_FRAME_DESTROY;
    // Jump
    jm := ra_build_mi(this_mbb, i, X86.JMP64r);
    ra_add_reg(jm, tmp, 0);
    ra_mi_erase(i);
    return this_mbb;
}
