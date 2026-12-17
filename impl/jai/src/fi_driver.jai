// SelectionDAGISel::SelectAllBasicBlocks with FastISel (llvm/lib/CodeGen/SelectionDAG/SelectionDAGISel.cpp,
// SelectAllBasicBlocks / SelectBasicBlock / CodeGenAndEmitDAG and the FastISel parts of runOnMachineFunction):
// every block is selected bottom-up by FastISel (fi_core.jai) as far as it goes; a call FastISel fails on is
// selected alone by the SelectionDAG, any other failure hands the rest of the block (from its first instruction up
// to and including the failed one) to the SelectionDAG. Used by llc at -O0 unless -fast-isel=false.

// SelectBasicBlock(Begin, End): a DAG for the instructions [first, end) of the IR block (end = NONE: to the end of
// the block), selected, scheduled and emitted before fi.insert_pt (FuncInfo->InsertPt). Returns HadTailCall.
fi_select_basic_block_range :: (fi: *Fast_Isel, b: *Sd_Builder, xl: *X86_Lowering, ctx: *X86_Pattern_Pred_Ctx, first: Value_Id, end: Value_Id) -> bool {
    sdb_clear(b);
    fli := fi.fli;
    fli.mbb = fi.mbb;
    i := first;
    while i != end && !b.has_tail_call {
        if !table_contains(*fli.elided_arg_copy, i) sdb_visit(b, i);
        i = inst_next(i);
    }
    b.dag.root = sdb_get_control_root(b);
    had_tail_call := b.has_tail_call;
    fi_code_gen_and_emit_dag(fi, b, xl, ctx);
    return had_tail_call;
}

// CodeGenAndEmitDAG for the builder's DAG at FuncInfo->InsertPt
fi_code_gen_and_emit_dag :: (fi: *Fast_Isel, b: *Sd_Builder, xl: *X86_Lowering, ctx: *X86_Pattern_Pred_Ctx) {
    xl_legalize_and_combine(*b.dag, xl);
    if llc_opts.jai_dump_sdag { sb: String_Builder; append(*sb, "Legalized selection DAG:\n"); sd_dump(*sb, *b.dag); write_string(builder_to_string(*sb), to_standard_error = true); }
    st: Isel_State;
    isel_init_function(*st, *b.dag, ctx, 0);
    // (the builder may have moved FuncInfo.MBB on: a terminator's switch / merged-condition blocks)
    target := cast(Mbb) fi.fli.mbb;
    isel_select_schedule_emit(*st, target, ifx target == fi.mbb then fi.insert_pt else MI_NONE);
}

// isFoldedOrDeadInstruction
fi_is_folded_or_dead_instruction :: (i: Value_Id, fli: *Sd_Fli) -> bool {
    o := inst_op(i);
    return !may_write_to_memory(i) &&       // Side-effecting instructions aren't folded.
           !is_terminator(o) &&             // Terminators aren't folded.
           !is_eh_pad(i) &&                 // EH pad instructions aren't folded.
           !table_contains(*fli.value_map, i);   // Exported instrs must be computed.
}

fi_select_all_basic_blocks :: (f: Value_Id, ctx: *X86_Pattern_Pred_Ctx) {
    xl := *tti_get(f).xl;
    fli: Sd_Fli;
    fli_set(*fli, f, xl);
    fli.fast_isel = true;
    sd_eh_function_begin(*fli);
    b: Sd_Builder;
    sdb_function_begin(*b, *fli, xl);
    fi: Fast_Isel;
    fi.fli = *fli;
    fi.xl = xl;
    fi.pp = ctx;
    rpo := sd_function_rpo(f);
    entry := fn_entry(f);
    // Lower arguments up front. An RPO iteration always visits the entry block first.
    fi.mbb = cast(Mbb) fli_get_mbb(*fli, entry);
    fli.mbb = fi.mbb;
    fi.insert_pt = mbb(fi.mbb).first;   // FuncInfo->InsertPt = FuncInfo->MBB->begin()
    // See if fast isel can lower the arguments.
    fi_start_new_block(*fi);
    if !fi_lower_arguments(*fi) {
        fi_stats.failed_arguments += 1;
        // Use SelectionDAG argument lowering
        sdb_clear(*b);
        fli.mbb = fi.mbb;
        sdb_lower_arguments(*b);
        b.dag.root = sdb_get_control_root(*b);
        fi_code_gen_and_emit_dag(*fi, *b, xl, ctx);
    }
    // If we inserted any instructions at the beginning, make a note of where they are, so we can be sure to emit
    // subsequent instructions after them.
    // (setLastLocalValue sets EmitStartPt too)
    if fi.insert_pt != mbb(fi.mbb).first
        fi.last_local_value = ifx fi.insert_pt == MI_NONE then mbb(fi.mbb).last else mi(fi.insert_pt).prev;
    else
        fi.last_local_value = MI_NONE;
    fi.emit_start_pt = fi.last_local_value;

    for bb: rpo {
        block_ptemp_mark := ptemp_get_mark();
        defer ptemp_set_mark(block_ptemp_mark);
        begin := block_first_non_phi(bb);
        bi: Value_Id = NONE;   // BI = End
        fi.mbb = cast(Mbb) fli_get_mbb(*fli, bb);
        fli.mbb = fi.mbb;
        // Insert new instructions after any phi or argument setup code.
        fi.insert_pt = MI_NONE;
        // Setup an EH landing-pad block.
        if mfn.blocks[fi.mbb].is_eh_pad sd_eh_prepare_landing_pad(*fli, bb);
        if bb != entry fi_start_new_block(*fi);
        // Do FastISel on as many instructions as possible.
        while bi != begin {
            i := ifx bi == NONE then block(bb).last else inst_prev(bi);
            // If we no longer require this instruction, skip it.
            if fi_is_folded_or_dead_instruction(i, *fli) || table_contains(*fli.elided_arg_copy, i) {
                bi = i;
                continue;
            }
            // Bottom-up: reset the insert pos at the top, after any local-value instructions.
            fi_recompute_insert_pt(*fi);
            // Try to select the instruction with FastISel.
            if fi_select_instruction(*fi, i) {
                fi_stats.selected += 1;
                bi = i;
                // If fast isel succeeded, skip over all the folded instructions, and then see if there is a load
                // right before the selected instructions. Try to fold the load if so.
                before := i;
                while before != begin {
                    before = inst_prev(before);
                    if !fi_is_folded_or_dead_instruction(before, *fli) break;
                }
                if before != i && inst_op(before) == .LOAD && has_one_use(before) && fi_try_to_fold_load(*fi, before, i) {
                    // If we succeeded, don't re-select the load.
                    bi = before;
                    fi_stats.selected += 1;
                }
                continue;
            }
            // Then handle certain instructions as single-LLVM-Instruction blocks.
            if inst_op(i) == .CALL {
                // If the call has operand bundles, then it's best if they are handled together with the call
                // instead of selecting the call as its own block.
                if inst(i).nidx != 0 { fi_stats.failed += 1; break; }
                if vtype(i) != ir.t_void && type_kind(vtype(i)) != .TOKEN && has_uses(i) {
                    found, r := table_find(*fli.value_map, i);
                    if !found || !r table_set(*fli.value_map, i, fli_create_regs(*fli, vtype(i)));
                }
                fi_stats.failed_calls += 1;
                saved_insert_pt := fi.insert_pt;
                had_tail_call := fi_select_basic_block_range(*fi, *b, xl, ctx, i, bi);
                // If the call was emitted as a tail call, we're done with the block. We also need to delete any
                // previously emitted instructions.
                if had_tail_call {
                    if saved_insert_pt != MI_NONE fi_remove_dead_code(*fi, saved_insert_pt, MI_NONE);
                    bi = i;
                    break;
                }
                bi = i;
                continue;
            }
            fi_stats.failed += 1;
            break;
        }
        fi_recompute_insert_pt(*fi);
        if begin != bi {
            fi_stats.dag_blocks += 1;
            // Run SelectionDAG instruction selection on the remainder of the block not handled by FastISel.
            had_tail_call := fi_select_basic_block_range(*fi, *b, xl, ctx, begin, bi);
            // But if FastISel was run, we already selected some of the block. If we emitted a tail-call, we need to
            // delete any previously emitted instruction that follows it.
            if had_tail_call && fi.insert_pt != MI_NONE fi_remove_dead_code(*fi, fi.insert_pt, MI_NONE);
        } else fi_stats.fast_blocks += 1;
        fi_finish_basic_block(*fi);
        isel_finish_basic_block(*b, *fli, xl, ctx, 0, cast(Mbb) fli.mbb);
        fli.phi_nodes_to_update.count = 0;
        table_reset(*fli.elided_arg_copy);
    }
    sdb_function_end(*b);
    // runOnMachineFunction: replace forward-declared registers with the registers containing the desired value.
    // (before EmitLiveInCopies, which skips copies of unused registers)
    for fx: fi.reg_fixups {
        from := fx.from;
        to := fx.to;
        // If To is also scheduled to be replaced, find what its ultimate replacement is.
        while true {
            found := false;
            for fi.reg_fixups if it.from == to { to = it.to; found = true; break; }
            if !found break;
        }
        // Make sure the new register has a sufficiently constrained register class.
        if mreg_is_virtual(from) && mreg_is_virtual(to) isel_constrain_reg_class(to, mri_reg_class(from), 0);
        // Replacing one register with another won't touch the kill flags. We need to conservatively clear the kill
        // flags as a kill on the old register might dominate existing uses of the new register.
        if !mri_use_empty(to) fi_clear_kill_flags(from);
        mri_replace_reg_with(from, to);
    }
    isel_function_end();
}

// -jai-fast-isel-stats: FastISel's statistics (as llc -stats), printed at exit by mi_llc
fi_print_stats :: () {
    s := fi_stats;
    print_to_builder_stderr :: (fmt: string, args: ..Any) { write_string(tprint(fmt, ..args), to_standard_error = true); }
    print_to_builder_stderr("% isel - Number of instructions fast isel selected\n", s.selected);
    print_to_builder_stderr("% isel - Number of instructions fast isel failed on (non-call)\n", s.failed);
    print_to_builder_stderr("% isel - Number of calls selected by the SelectionDAG alone\n", s.failed_calls);
    print_to_builder_stderr("% isel - Number of entry blocks where fast isel failed to lower arguments\n", s.failed_arguments);
    print_to_builder_stderr("% isel - Number of insts selected by target-independent selector\n", s.independent);
    print_to_builder_stderr("% isel - Number of insts selected by target-specific selector\n", s.target);
    print_to_builder_stderr("% isel - Number of dead insts removed on failure\n", s.dead);
    print_to_builder_stderr("% isel - Number of blocks selected using DAG\n", s.dag_blocks);
    print_to_builder_stderr("% isel - Number of blocks selected entirely by fast isel\n", s.fast_blocks);
}

// MRI.clearKillFlags
fi_clear_kill_flags :: (reg: Mreg) {
    o := mri_reg_list_head(reg);
    while o != MI_NONE {
        if !(mfn.operands[o].flags & MO_DEF) mfn.operands[o].flags &= ~MO_KILL;
        o = mfn.operands[o].reg_next;
    }
}

// FastISel::lowerArguments
fi_lower_arguments :: (fi: *Fast_Isel) -> bool {
    // Fallback to SDISel argument lowering code to deal with sret pointer parameter.
    if !fi.fli.can_lower_return return false;
    if !fi_x86_fast_lower_arguments(fi) return false;
    // Enter arguments into ValueMap for uses in non-entry BBs.
    f := fi.fli.fn;
    for a: 0..cast(s64) glob(f).nargs - 1 {
        arg := fn_arg(f, cast(u32) a);
        found, r := table_find(*fi.local_value_map, arg);
        assert(found, "Missed an argument?");
        table_set(*fi.fli.value_map, arg, r);
    }
    return true;
}

// dontUseFastISelFor: functions with swiftasync arguments
fi_dont_use_fast_isel_for :: (f: Value_Id) -> bool {
    for a: 0..cast(s64) glob(f).nargs - 1 if attr_set_has(attr_list_param(glob(f).attrs, cast(u32) a), .SwiftAsync) return true;
    return false;
}
