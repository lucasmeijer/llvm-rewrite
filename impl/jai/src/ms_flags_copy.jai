// X86FlagsCopyLowering ("x86-flags-copy-lowering", runs at every optimization level): rewrites copies of EFLAGS
// (`%v:gr64 = COPY $eflags` ... `$eflags = COPY %v`) into SETcc of the needed conditions at the original flags
// def and TEST8rr + rewritten condition codes at every use.
// Ported from llvm/lib/Target/X86/X86FlagsCopyLowering.cpp. No APX: the NF-variant rewrite is not used.

Ms_Fcl :: struct {
    cond_regs: [X86.LAST_VALID_COND + 1] Mreg;
}

mbb_remove_live_in :: (b: Mbb, reg: Mreg) {
    li := *mfn.blocks[b].live_ins;
    for li.* if it.reg == reg { array_ordered_remove_by_index(li, it_index); return; }
}

ms_fcl_find_flags_def :: (i: Mi) -> bool { return mi_find_register_def_operand_idx(i, X86.EFLAGS) >= 0; }

x86_is_adc_sbb_rcl_rcr :: (o: u32) -> bool {
    n := x86_opcode_name(o);
    if begins_with(n, "ADC") || begins_with(n, "SBB") || begins_with(n, "RCL") || begins_with(n, "RCR") {
        // X86::isADC etc. cover the integer forms ADC8rr .. ADC64mi32 (not ADCX / ADOX)
        return n.count > 3 && n[3] >= #char "0" && n[3] <= #char "9";
    }
    return o == X86.SETB_C32r || o == X86.SETB_C64r;
}

ms_flags_copy_lowering_run :: () -> bool {
    if mfn.first_block == MI_NONE return false;
    any := false;
    o := mri_reg_list_head(X86.EFLAGS);
    while o != MI_NONE {
        op := *mfn.operands[o];
        if !(op.flags & MO_DEF) break;
        if mi_opc(op.parent) == X86.COPY { any = true; break; }
        o = op.reg_next;
    }
    if !any return false;
    mdt_compute();
    copies: [..] Mi; copies.allocator = temp;
    for b: ms_rpo() {
        i := mfn.blocks[b].first;
        while i != MI_NONE {
            if mi_opc(i) == X86.COPY && mi_op(i, 0).reg == X86.EFLAGS array_add_if_unique(*copies, i);
            i = mfn.instrs[i].next;
        }
    }
    for copy_i: copies ms_fcl_lower_copy(copy_i);
    return true;
}

ms_fcl_has_clobber :: (from: Mi, to: Mi, copy_i: Mi) -> bool {
    // [from, to): any instruction other than the copy that defs EFLAGS
    i := from;
    while i != to && i != MI_NONE {
        if i != copy_i && ms_fcl_find_flags_def(i) return true;
        i = mfn.instrs[i].next;
    }
    return false;
}

ms_fcl_lower_copy :: (copy_i: Mi) {
    b := mfn.instrs[copy_i].parent;
    vop := mi_op(copy_i, 1);
    copy_def := mri_get_vreg_def(vop.reg);
    if copy_def == MI_NONE || mi_opc(copy_def) != X86.COPY
        ra_fatal("Cannot lower EFLAGS copy unless it is defined in turn by a copy!");
    defer {
        mi_erase(copy_i);
        r := mi_op(copy_def, 0).reg;
        if mri_reg_list_head(r) == MI_NONE || ms_reg_use_empty(r) mi_erase(copy_def);
    }
    if mi_op(copy_i, 0).flags & MO_DEAD return;

    test_mbb := mfn.instrs[copy_def].parent;
    test_pos := copy_def;
    test_loc := mfn.instrs[copy_def].debug_loc;

    clobber_path :: (begin_mbb: Mbb, end_mbb: Mbb, copy_i: Mi) -> bool {
        visited: [..] Mbb; visited.allocator = temp;
        work: [..] Mbb; work.allocator = temp;
        array_add(*visited, begin_mbb);
        array_add(*work, end_mbb);
        while work.count {
            m := work[work.count - 1];
            work.count -= 1;
            for p: mfn.blocks[m].preds {
                if array_find(visited, p) continue;
                array_add(*visited, p);
                if ms_fcl_has_clobber(mfn.blocks[p].first, MI_NONE, copy_i) return true;
                array_add(*work, p);
            }
        }
        return false;
    }
    while mbb_is_live_in(test_mbb, X86.EFLAGS) && mfn.blocks[test_mbb].preds.count &&
          !ms_fcl_has_clobber(mfn.blocks[test_mbb].first, test_pos, copy_i) {
        preds := mfn.blocks[test_mbb].preds;
        hoist := preds[0];
        for k: 1..preds.count-1 hoist = mdt_find_nca(hoist, preds[k]);
        if clobber_path(hoist, test_mbb, copy_i) break;
        if ms_fcl_has_clobber(mbb_first_terminator(hoist), MI_NONE, copy_i) break;
        test_mbb = hoist;
        test_pos = mbb_first_terminator(test_mbb);
        test_loc = NONE;
    }

    jmps: [..] Mi; jmps.allocator = temp;
    st: Ms_Fcl;
    ms_fcl_collect_conds_in_regs(*st, test_mbb, test_pos);

    blocks: [..] Mbb; blocks.allocator = temp;
    visited_blocks: [..] Mbb; visited_blocks.allocator = temp;
    array_add(*blocks, b);
    while blocks.count {
        use_mbb := blocks[blocks.count - 1];
        blocks.count -= 1;
        flags_killed := false;
        ii := ifx use_mbb == b && !array_find(visited_blocks, use_mbb) then mfn.instrs[copy_i].next else mfn.blocks[use_mbb].first;
        while ii != MI_NONE {
            i := ii;
            ii = mfn.instrs[ii].next;
            if i == copy_i || i == copy_def break;
            fk := mi_find_register_use_operand_idx(i, X86.EFLAGS);
            flags_killed = mi_modifies_register(i, X86.EFLAGS);
            if fk < 0 && flags_killed break;
            else if fk < 0 continue;
            if mi_op(i, fk).flags & MO_KILL flags_killed = true;
            if x86_get_cond_from_branch(i) != X86.COND_INVALID {
                j := i;
                while j != MI_NONE && x86_get_cond_from_branch(j) != X86.COND_INVALID { array_add(*jmps, j); j = mfn.instrs[j].next; }
                break;
            }
            opc := mi_opc(i);
            if opc == X86.COPY {
                mri_replace_reg_with(mi_op(i, 0).reg, mi_op(copy_def, 0).reg);
                mi_erase(i);
            } else if x86_is_setcc(opc) || x86_is_setzucc(opc) {
                ms_fcl_rewrite_setcc(*st, test_mbb, test_pos, test_loc, i);
            } else if x86_is_adc_sbb_rcl_rcr(opc) {
                ms_fcl_rewrite_arithmetic(*st, test_mbb, test_pos, test_loc, i);
            } else {
                ms_fcl_rewrite_mi(*st, test_mbb, test_pos, test_loc, i);
            }
            if flags_killed break;
        }
        if flags_killed continue;
        for s: mfn.blocks[use_mbb].succs {
            if !mbb_is_live_in(s, X86.EFLAGS) || array_find(visited_blocks, s) continue;
            array_add(*visited_blocks, s);
            if s == test_mbb || !mdt_dominates(test_mbb, s)
                ra_fatal("Cannot lower EFLAGS copy when original copy def does not dominate all uses.");
            array_add(*blocks, s);
            mbb_remove_live_in(s, X86.EFLAGS);
        }
    }
    last_jmp_mbb := MI_NONE;
    for j: jmps {
        if mfn.instrs[j].parent == last_jmp_mbb ms_fcl_split_block(mfn.instrs[j].parent, j);
        else last_jmp_mbb = mfn.instrs[j].parent;
        ms_fcl_rewrite_mi(*st, test_mbb, test_pos, test_loc, j);
    }
}

// MachineRegisterInfo::use_empty (debug uses count)
ms_reg_use_empty :: (r: Mreg) -> bool {
    o := mri_reg_list_head(r);
    while o != MI_NONE { if !(mfn.operands[o].flags & MO_DEF) return false; o = mfn.operands[o].reg_next; }
    return true;
}

ms_fcl_collect_conds_in_regs :: (st: *Ms_Fcl, b: Mbb, test_pos: Mi) {
    i := ifx test_pos == MI_NONE then mfn.blocks[b].last else mfn.instrs[test_pos].prev;
    while i != MI_NONE {
        cond := x86_get_cond_from_setcc(i);
        if cond != X86.COND_INVALID && !mi_may_store(i) && mi_op(i, 0).kind == .REGISTER && mreg_is_virtual(mi_op(i, 0).reg)
            st.cond_regs[cond] = mi_op(i, 0).reg;
        if ms_fcl_find_flags_def(i) break;
        i = mfn.instrs[i].prev;
    }
}

ms_fcl_promote_cond_to_reg :: (b: Mbb, pos: Mi, dl: Md_Id, cond: u32) -> Mreg {
    r := mri_create_vreg(X86.GR8RegClassID);
    s := ms_build(b, pos, X86.SETCCr, dl);
    mi_add_reg(s, r, MO_DEF);
    mi_add_imm(s, cond);
    return r;
}

ms_fcl_rewrite_setcc :: (st: *Ms_Fcl, b: Mbb, pos: Mi, dl: Md_Id, i: Mi) {
    cond := x86_get_cond_from_setcc(i);
    if !st.cond_regs[cond] st.cond_regs[cond] = ms_fcl_promote_cond_to_reg(b, pos, dl, cond);
    cr := st.cond_regs[cond];
    if !mi_may_store(i) {
        old := mi_op(i, 0).reg;
        mri_clear_kill_flags(old);
        mri_replace_reg_with(old, cr);
        mi_erase(i);
        return;
    }
    s := ms_build(mfn.instrs[i].parent, i, X86.MOV8mr, mfn.instrs[i].debug_loc);
    for k: 0..4 { o := mfn.operands[mi_op_id(i, k)]; o.tied_to = 0; mi_add_operand(s, o); }
    mi_add_reg(s, cr);
    for mfn.instrs[i].mem_ops array_add(*mfn.instrs[s].mem_ops, it);
    mi_erase(i);
}

ms_fcl_rewrite_arithmetic :: (st: *Ms_Fcl, b: Mbb, pos: Mi, dl: Md_Id, i: Mi) {
    cond: u32 = X86.COND_B;
    if !st.cond_regs[cond] st.cond_regs[cond] = ms_fcl_promote_cond_to_reg(b, pos, dl, cond);
    tmp := mri_create_vreg(X86.GR8RegClassID);
    a := ms_build(mfn.instrs[i].parent, i, X86.ADD8ri, mfn.instrs[i].debug_loc);
    mi_add_reg(a, tmp, MO_DEF | MO_DEAD);
    mi_add_reg(a, st.cond_regs[cond]);
    mi_add_imm(a, 255);
    mi_op(i, mi_find_register_use_operand_idx(i, X86.EFLAGS)).flags |= MO_KILL;
}

// getImplicitCondFromMI / getOpcodeWithCC (x87 CMOVcc_Fp*)
ms_fcl_implicit_cond :: (o: u32) -> u32 {
    n := x86_opcode_name(o);
    if !begins_with(n, "CMOV") || find_index_from_left(n, "_Fp") < 0 return X86.COND_INVALID;
    c := slice(n, 4, find_index_from_left(n, "_Fp") - 4);
    if c == {
        case "B"; return X86.COND_B;   case "E"; return X86.COND_E;   case "P"; return X86.COND_P;
        case "BE"; return X86.COND_BE; case "NB"; return X86.COND_AE; case "NE"; return X86.COND_NE;
        case "NP"; return X86.COND_NP; case "NBE"; return X86.COND_A;
    }
    return X86.COND_INVALID;
}
ms_fcl_opcode_with_cc :: (o: u32, cc: u32) -> u32 {
    n := x86_opcode_name(o);
    suffix := slice(n, find_index_from_left(n, "_Fp"), n.count - find_index_from_left(n, "_Fp"));
    want := tprint("CMOV%1%2", ifx cc == X86.COND_E then "E" else "NE", suffix);
    return ra_lookup_opcode(want);
}

ms_fcl_rewrite_mi :: (st: *Ms_Fcl, b: Mbb, pos: Mi, dl: Md_Id, i: Mi) {
    implicit_cc := false;
    cc := x86_get_cond_from_mi(i);
    if cc == X86.COND_INVALID { cc = ms_fcl_implicit_cond(mi_opc(i)); implicit_cc = true; }
    if cc == X86.COND_INVALID ra_fatal(tprint("unsupported: EFLAGS copy used by %", x86_opcode_name(mi_opc(i))));
    inv := x86_get_opposite_branch_condition(cc);
    if !st.cond_regs[cc] && !st.cond_regs[inv] st.cond_regs[cc] = ms_fcl_promote_cond_to_reg(b, pos, dl, cc);
    cr: Mreg; inverted := false;
    if st.cond_regs[cc] cr = st.cond_regs[cc];
    else { cr = st.cond_regs[inv]; inverted = true; }
    t := ms_build(mfn.instrs[i].parent, i, X86.TEST8rr, mfn.instrs[i].debug_loc);
    mi_add_reg(t, cr);
    mi_add_reg(t, cr);
    new_cc: u32 = ifx inverted then cast(u32) X86.COND_E else X86.COND_NE;
    if implicit_cc mfn.instrs[i].opcode = ms_fcl_opcode_with_cc(mi_opc(i), new_cc);
    else mi_op(i, cast(s64) mcid_num_operands(mi_opc(i)) - 1).imm = new_cc;
    mi_op(i, mi_find_register_use_operand_idx(i, X86.EFLAGS)).flags |= MO_KILL;
}

// splitBlock (X86FlagsCopyLowering.cpp): split before the second conditional jump
ms_fcl_split_block :: (b: Mbb, split_i: Mi) {
    prev := mfn.instrs[split_i].prev;
    unsplit := cast(Mbb) mi_op(prev, 0).index;
    is_edge_split := false;
    j := split_i;
    while j != MI_NONE {
        for k: 0..mi_num_operands(j)-1 if mi_op(j, k).kind == .MBB && cast(Mbb) mi_op(j, k).index == unsplit is_edge_split = true;
        j = mfn.instrs[j].next;
    }
    if mbb_get_fall_through(b) == unsplit is_edge_split = true;
    nb := mbb_create(NONE);
    mf_insert_block(mfn.blocks[b].next, nb);
    // splice [split_i, end) into nb
    j = split_i;
    while j != MI_NONE { n := mfn.instrs[j].next; mi_move_before(j, nb, MI_NONE); j = n; }
    bb := *mfn.blocks[b];
    for s, k: bb.succs {
        if !is_edge_split && s == unsplit continue;
        prob := ifx bb.succ_probs.count then bb.succ_probs[k] else MBB_PROB_UNKNOWN;
        mbb_add_successor(nb, s, prob);
    }
    if !is_edge_split mbb_normalize_succ_probs(nb);
    moved: [..] Mbb; moved.allocator = temp;
    for mfn.blocks[nb].succs array_add(*moved, it);
    for s: moved if s != unsplit mbb_replace_successor(b, s, nb);
    for s: moved {
        p := mfn.blocks[s].first;
        while p != MI_NONE && mi_is_phi(p) {
            k := 1;
            while k < mi_num_operands(p) {
                mb := mi_op(p, k + 1);
                if cast(Mbb) mb.index != b { k += 2; continue; }
                if !is_edge_split || s != unsplit { mb.index = nb; k += 2; continue; }
                v := mfn.operands[mi_op_id(p, k)];
                v.tied_to = 0;
                mi_add_operand(p, v);
                mi_add_mbb(p, nb);
                break;
            }
            p = mfn.instrs[p].next;
        }
    }
}
