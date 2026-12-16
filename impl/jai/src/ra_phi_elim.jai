// PHI elimination with LiveVariables (llc -O1+): port of llvm/lib/CodeGen/PHIElimination.cpp (the LV paths of
// LowerPHINode, analyzePHINodes / VRegPHIUseCount, the ImpDefs cleanup). SplitPHIEdges splits with ms_split_edge.jai's
// mbb_split_critical_edge (which updates LiveVariables) and mc_loops.jai's MachineLoopInfo.
// Shares findPHICopyInsertPoint & co. with the -O0 variant in ra_phi_two_addr.jai.

Ra_Phi_Elim_Lv :: struct {
    using base: Ra_Phi_Elim;
    phi_use_count: Table(u64, s32);   // VRegPHIUseCount: (block number << 32 | vreg) -> count
}

pe_use_key :: (bn: s32, reg: Mreg) -> u64 { hi: u64 = cast(u64) cast(u32) bn; return (hi << 32) | cast(u64) reg; }
pe_use_count :: (pe: *Ra_Phi_Elim_Lv, bn: s32, reg: Mreg) -> s32 {
    found, v := table_find(*pe.phi_use_count, pe_use_key(bn, reg));
    return ifx found then v else 0;
}

pe_analyze_phi_nodes :: (pe: *Ra_Phi_Elim_Lv) {
    for b: mf_blocks() {
        m := ra_mbb_first(b);
        while m != MI_NONE && mi(m).opcode == X86.PHI {
            i: u32 = 1;
            while i < ra_nops(m) {
                if !ra_mo_is_undef(ra_op(m, i)) {
                    k := pe_use_key(mbb(ra_mo_mbb(ra_op(m, i + 1))).number, ra_mo_reg(ra_op(m, i)));
                    p := table_find_pointer(*pe.phi_use_count, k);
                    if p p.* += 1; else table_add(*pe.phi_use_count, k, 1);
                }
                i += 2;
            }
            m = ra_mi_next(m);
        }
    }
}

// MachineBasicBlock::SkipPHIsAndLabels(begin)
pe_skip_phis_and_labels :: (b: Mbb) -> Mi {
    i := ra_mbb_first(b);
    while i != MI_NONE && (mi(i).opcode == X86.PHI || ra_mi_is_label(i)) i = ra_mi_next(i);
    return i;
}

pe_lower_phi_node :: (pe: *Ra_Phi_Elim_Lv, b: Mbb, after_phis: Mi, all_edges_critical: bool) {
    phi := ra_mbb_first(b);
    ra_mi_remove_from_parent(phi);
    num_srcs := (ra_nops(phi) - 1) / 2;
    dest := ra_mo_reg(ra_op(phi, 0));
    is_dead := ra_mo_is_dead(ra_op(phi, 0));
    incoming: Mreg = 0;
    eliminate_now := true;
    reused := false;
    phi_copy := MI_NONE;
    if ra_all_phi_operands_undefined(phi) {
        phi_copy = ra_build_mi(b, after_phis, X86.IMPLICIT_DEF);
        ra_add_reg(phi_copy, dest, RA_DEFINE);
    } else {
        entry := -1;
        if all_edges_critical {
            for pe.lowered if ra_phi_identical(it.phi, phi) { entry = it_index; break; }
            if entry < 0 { array_add(*pe.lowered, .{phi, 0}); entry = pe.lowered.count - 1; }
        }
        if entry >= 0 && pe.lowered[entry].incoming {
            incoming = pe.lowered[entry].incoming;
            reused = true;
        } else {
            incoming = ra_mri_create_vreg(ra_vreg_class(dest));
            if entry >= 0 { eliminate_now = false; pe.lowered[entry].incoming = incoming; }
        }
        phi_copy = ra_build_mi(b, after_phis, X86.COPY);
        ra_add_reg(phi_copy, dest, RA_DEFINE);
        ra_add_reg(phi_copy, incoming, 0);
    }
    // LV updates for the destination copy
    if incoming {
        vi := lv_get_var_info(incoming);
        old_kill := MI_NONE;
        is_after_old_kill := false;
        if reused {
            old_kill = lv_find_kill(vi, b);
            if old_kill != MI_NONE {
                i := pe_skip_phis_and_labels(b);
                while i != MI_NONE {
                    if i == phi_copy break;
                    if i == old_kill { is_after_old_kill = true; break; }
                    i = ra_mi_next(i);
                }
            }
        }
        if is_after_old_kill lv_remove_virtual_register_killed(incoming, old_kill);
        if old_kill == MI_NONE || is_after_old_kill lv_add_virtual_register_killed(incoming, phi_copy);
    }
    lv_remove_virtual_registers_killed(phi);
    if is_dead {
        lv_add_virtual_register_dead(dest, phi_copy);
        lv_remove_virtual_register_dead(dest, phi);
    }
    {
        i: u32 = 1;
        while i < ra_nops(phi) {
            if !ra_mo_is_undef(ra_op(phi, i)) {
                k := pe_use_key(mbb(ra_mo_mbb(ra_op(phi, i + 1))).number, ra_mo_reg(ra_op(phi, i)));
                p := table_find_pointer(*pe.phi_use_count, k);
                if p p.* -= 1; else table_add(*pe.phi_use_count, k, -1);
            }
            i += 2;
        }
    }
    inserted_into: [..] Mbb; inserted_into.allocator = temp;
    i := cast(s64) num_srcs - 1;
    while i >= 0 {
        defer i -= 1;
        src_mo := ra_op(phi, xx (i * 2 + 1));
        src := ra_mo_reg(src_mo);
        src_sub := ra_mo_subreg(src_mo);
        src_undef := ra_mo_is_undef(src_mo) || ra_is_implicitly_defined(src);
        op_block := ra_mo_mbb(ra_op(phi, xx (i * 2 + 2)));
        dup := false;
        for inserted_into if it == op_block dup = true;
        if dup continue;
        array_add(*inserted_into, op_block);
        insert_pos := ra_find_phi_copy_insert_point(op_block, b, src);
        new_src_instr := MI_NONE;
        if !reused && incoming {
            if src_undef {
                new_src_instr = ra_build_mi(op_block, insert_pos, X86.IMPLICIT_DEF);
                ra_add_reg(new_src_instr, incoming, RA_DEFINE);
                d := ra_vreg_unique_def_any(src);
                if d != MI_NONE && ra_mi_is_implicit_def(d) {
                    found := false;
                    for pe.imp_defs if it == d found = true;
                    if !found array_add(*pe.imp_defs, d);
                }
            } else {
                new_src_instr = ra_build_mi(op_block, insert_pos, X86.COPY);
                ra_add_reg(new_src_instr, incoming, RA_DEFINE);
                ra_add_reg(new_src_instr, src, 0, src_sub);
            }
        }
        bn := mbb(op_block).number;
        if !src_undef && pe_use_count(pe, bn, src) == 0 && !lv_is_live_out(src, op_block) {
            kill_inst := MI_NONE;   // opBlock.end()
            term := insert_pos;
            while term != MI_NONE {
                if mi_reads_register_exact(term, src) kill_inst = term;
                term = ra_mi_next(term);
            }
            if kill_inst == MI_NONE {
                if reused || !incoming {
                    kill_inst = insert_pos;
                    // walk back from InsertPos (end() when MI_NONE)
                    k := ifx insert_pos == MI_NONE then ra_mbb_last(op_block) else ra_mi_prev(insert_pos);
                    while k != MI_NONE {
                        kill_inst = k;
                        if !mi_is_debug_instr(k) && mi_reads_register_exact(k, src) break;
                        k = ra_mi_prev(k);
                    }
                } else {
                    kill_inst = new_src_instr;
                }
            }
            lv_add_virtual_register_killed(src, kill_inst);
            lv_bit_reset(*lv_get_var_info(src).alive_blocks, bn);
        } else if src_undef && pe_use_count(pe, bn, src) == 0 && !lv_is_live_out(src, op_block) {
            if mri_vreg_def(src) != MI_NONE lv_recompute_for_single_def_virt_reg(src);
        }
    }
    if eliminate_now ra_mi_delete(phi);
}

pe_eliminate_phi_nodes :: (pe: *Ra_Phi_Elim_Lv, b: Mbb) -> bool {
    first := ra_mbb_first(b);
    if first == MI_NONE || mi(first).opcode != X86.PHI return false;
    last_phi := first;
    while ra_mi_next(last_phi) != MI_NONE {
        n := ra_mi_next(last_phi);
        if mi(n).opcode != X86.PHI && !ra_mi_is_label(n) break;
        last_phi = n;
    }
    all_edges_critical := ra_mbb_pred_count(b) >= 2;
    for p: ra_mbb_preds(b) if ra_mbb_succ_count(p) < 2 { all_edges_critical = false; break; }
    while true {
        f := ra_mbb_first(b);
        if f == MI_NONE || mi(f).opcode != X86.PHI break;
        pe_lower_phi_node(pe, b, ra_mi_next(last_phi), all_edges_critical);
    }
    return true;
}

ra_phi_elimination_lv_run :: () {
    pe: Ra_Phi_Elim_Lv;
    pe.imp_defs.allocator = temp;
    pe.lowered.allocator = temp;
    // SplitPHIEdges (with LiveVariables; MachineLoopInfo is available in llc's pipeline at this point)
    if !mi_llc.phi_no_split {
        mdt_compute();
        // llc -run-pass from MIR has no MachineLoopInfo (getAnalysisIfAvailable): MLI == nullptr
        use_loops := mi_llc.run_pass.count == 0;
        if use_loops mloop_compute();
        b := ra_mf_first_block();
        while b != MBB_NONE { pe_split_phi_edges(b, use_loops); b = ra_mbb_next(b); }
    }
    pe_analyze_phi_nodes(*pe);
    b := ra_mf_first_block();
    while b != MBB_NONE { pe_eliminate_phi_nodes(*pe, b); b = ra_mbb_next(b); }
    for d: pe.imp_defs if !ra_vreg_has_nodbg_uses(ra_mo_reg(ra_op(d, 0))) ra_mi_erase(d);
    for pe.lowered ra_mi_delete(it.phi);
    deinit(*pe.phi_use_count);
}

// MachineInstr::readsRegister(Reg, TRI=nullptr): a use operand of exactly Reg
mi_reads_register_exact :: (m: Mi, reg: Mreg) -> bool {
    if ra_nops(m) for k: 0..ra_nops(m)-1 {
        o := ra_op(m, k);
        if ra_mo_is_reg(o) && !ra_mo_is_def(o) && ra_mo_reg(o) == reg return true;
    }
    return false;
}
// SplitPHIEdges (PHIElimination.cpp) with LiveVariables and MachineLoopInfo (mc_loops.jai), using
// mbb_split_critical_edge (ms_split_edge.jai: does the LiveVariables update)
pe_loop_contains_loop :: (outer: Loop_Id, inner: Loop_Id) -> bool {
    l := inner;
    while l != NONE { if l == outer return true; l = mloop_parent(l); }
    return false;
}

pe_split_phi_edges :: (b: Mbb, use_loops: bool) -> bool {
    first := ra_mbb_first(b);
    if first == MI_NONE || mi(first).opcode != X86.PHI || ra_mbb_is_eh_pad(b) return false;
    cur_loop := ifx use_loops then mloop_for(b) else NONE;
    is_loop_header := cur_loop != NONE && b == mloop_header(cur_loop);
    changed := false;
    m := first;
    while m != MI_NONE && mi(m).opcode == X86.PHI {
        i: u32 = 1;
        while i < ra_nops(m) {
            defer i += 2;
            reg := ra_mo_reg(ra_op(m, i));
            pre := ra_mo_mbb(ra_op(m, i + 1));
            if ra_mbb_succ_count(pre) == 1 continue;
            if pre == b continue;
            pre_loop := ifx use_loops then mloop_for(pre) else NONE;
            if is_loop_header && pre_loop == cur_loop continue;
            should_split := lv_is_live_out(reg, pre);
            if !should_split continue;
            should_split = should_split && !lv_is_live_in(lv_get_var_info(reg), b, reg);
            if !should_split && cur_loop != pre_loop {
                should_split = pre_loop != NONE && !pe_loop_contains_loop(pre_loop, cur_loop);
            }
            if !should_split continue;
            nb := mbb_split_critical_edge(pre, b);
            if nb == MI_NONE continue;
            changed = true;
        }
        m = ra_mi_next(m);
    }
    return changed;
}

