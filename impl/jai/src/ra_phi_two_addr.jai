// The -O0 passes before register allocation:
//   PHI elimination: port of llvm/lib/CodeGen/PHIElimination.cpp (+ PHIEliminationUtils.cpp findPHICopyInsertPoint)
//     as llc -O0 runs it: no LiveVariables / LiveIntervals, so no critical-edge splitting and no kill bookkeeping.
//   Two-address instruction pass: port of llvm/lib/CodeGen/TwoAddressInstructionPass.cpp at CodeGenOptLevel::None
//     (tryInstructionTransform and the copy-tracking maps are inactive): eliminateRegSequence, collectTiedOperands,
//     processTiedPairs, INSERT_SUBREG -> COPY.

// ---------------------------------------------------------------- PHI elimination
Ra_Lowered_Phi :: struct { phi: Mi; incoming: Mreg; }

Ra_Phi_Elim :: struct {
    imp_defs: [..] Mi;              // SmallPtrSet in insertion order
    lowered: [..] Ra_Lowered_Phi;   // LoweredPHIs (MachineInstrExpressionTrait: equal = identical ignoring vreg defs)
}

ra_is_implicitly_defined :: (vreg: Mreg) -> bool {
    for d: ra_vreg_def_instrs(vreg) if !ra_mi_is_implicit_def(d) return false;
    return true;
}

ra_all_phi_operands_undefined :: (phi: Mi) -> bool {
    i: u32 = 1;
    while i < ra_nops(phi) {
        mo := ra_op(phi, i);
        if !ra_is_implicitly_defined(ra_mo_reg(mo)) && !ra_mo_is_undef(mo) return false;
        i += 2;
    }
    return true;
}

// MachineInstrExpressionTrait::isEqual: isIdenticalTo(IgnoreVRegDefs)
ra_phi_identical :: (a: Mi, b: Mi) -> bool {
    if ra_nops(a) != ra_nops(b) return false;
    for k: 1..ra_nops(a)-1 if !ra_mo_identical(ra_op(a, k), ra_op(b, k)) return false;
    return true;
}

// findPHICopyInsertPoint (PHIEliminationUtils.cpp); returns the instruction to insert before (MI_NONE = append)
ra_find_phi_copy_insert_point :: (mbb: Mbb, succ: Mbb, src: Mreg) -> Mi {
    if ra_mbb_first(mbb) == MI_NONE return MI_NONE;
    // usually before the first terminator; for the edge into a landing pad the copy goes before the call (the
    // invoke), and no INLINEASM_BR exists here
    if !ra_mbb_is_eh_pad(succ) return ra_mbb_first_terminator(mbb);
    defs := ra_vreg_def_instrs(src);
    insert := ra_mbb_first(mbb);
    i := ra_mbb_last(mbb);
    while i != MI_NONE {
        is_def := false;
        for defs if it == i { is_def = true; break; }
        if is_def { insert = ra_mi_next(i); break; }
        if mcid_is_call(ra_mi_opcode(i)) { insert = i; break; }
        i = ra_mi_prev(i);
    }
    // SkipPHIsAndLabels: after any PHIs and labels
    while insert != MI_NONE && (ra_mi_opcode(insert) == X86.PHI || ra_mi_is_label(insert)) insert = ra_mi_next(insert);
    return insert;
}

ra_lower_phi_node :: (pe: *Ra_Phi_Elim, mbb: Mbb, after_phis: Mi, all_edges_critical: bool) {
    phi := ra_mbb_first(mbb);
    ra_mi_remove_from_parent(phi);   // MBB.remove(): unlinked, not deleted yet
    num_srcs := (ra_nops(phi) - 1) / 2;
    dest := ra_mo_reg(ra_op(phi, 0));
    incoming: Mreg = 0;
    eliminate_now := true;
    reused := false;
    if ra_all_phi_operands_undefined(phi) {
        c := ra_build_mi(mbb, after_phis, X86.IMPLICIT_DEF);
        ra_add_reg(c, dest, RA_DEFINE);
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
        // createPHIDestinationCopy
        c := ra_build_mi(mbb, after_phis, X86.COPY);
        ra_add_reg(c, dest, RA_DEFINE);
        ra_add_reg(c, incoming, 0);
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
        // isUnspillableTerminator: false for X86
        insert_pos := ra_find_phi_copy_insert_point(op_block, mbb, src);
        if !reused && incoming {
            if src_undef {
                c := ra_build_mi(op_block, insert_pos, X86.IMPLICIT_DEF);
                ra_add_reg(c, incoming, RA_DEFINE);
                d := ra_vreg_unique_def_any(src);
                if d != MI_NONE && ra_mi_is_implicit_def(d) {
                    found := false;
                    for pe.imp_defs if it == d found = true;
                    if !found array_add(*pe.imp_defs, d);
                }
            } else {
                // createPHISourceCopy
                c := ra_build_mi(op_block, insert_pos, X86.COPY);
                ra_add_reg(c, incoming, RA_DEFINE);
                ra_add_reg(c, src, 0, src_sub);
            }
        }
    }
    if eliminate_now ra_mi_delete(phi);
}

ra_eliminate_phi_nodes :: (pe: *Ra_Phi_Elim, mbb: Mbb) -> bool {
    first := ra_mbb_first(mbb);
    if first == MI_NONE || ra_mi_opcode(first) != X86.PHI return false;
    // LastPHIIt = prev(SkipPHIsAndLabels(begin)); the copies go after it
    last_phi := first;
    while ra_mi_next(last_phi) != MI_NONE {
        n := ra_mi_next(last_phi);
        if ra_mi_opcode(n) != X86.PHI && !ra_mi_is_label(n) break;
        last_phi = n;
    }
    all_edges_critical := ra_mbb_pred_count(mbb) >= 2;
    for p: ra_mbb_preds(mbb) if ra_mbb_succ_count(p) < 2 { all_edges_critical = false; break; }
    while true {
        f := ra_mbb_first(mbb);
        if f == MI_NONE || ra_mi_opcode(f) != X86.PHI break;
        // AfterPHIsIt = next(LastPHIIt), taken before the front PHI is unlinked (LastPHIIt is only unlinked when
        // it is the last PHI left)
        ra_lower_phi_node(pe, mbb, ra_mi_next(last_phi), all_edges_critical);
    }
    return true;
}

ra_phi_elimination_run :: () {
    pe: Ra_Phi_Elim;
    pe.imp_defs.allocator = temp;
    pe.lowered.allocator = temp;
    b := ra_mf_first_block();
    while b != MBB_NONE { ra_eliminate_phi_nodes(*pe, b); b = ra_mbb_next(b); }
    for d: pe.imp_defs if !ra_vreg_has_nodbg_uses(ra_mo_reg(ra_op(d, 0))) ra_mi_erase(d);
    for pe.lowered ra_mi_delete(it.phi);
}

// ---------------------------------------------------------------- Two-address
Ra_Tied_Pair :: struct { src: u32; dst: u32; }
Ra_Tied_Group :: struct { reg: Mreg; pairs: [..] Ra_Tied_Pair; }

// collectTiedOperands: TiedOperands is a SmallDenseMap keyed by the source register; groups are visited in the
// map's iteration order, which only matters with several distinct tied sources (rare: x86 has at most two)
ra_collect_tied_operands :: (mi: Mi, groups: *[..] Ra_Tied_Group) -> bool {
    any := false;
    if ra_nops(mi) for src_idx: 0..ra_nops(mi)-1 {
        dst_idx: u32;
        if !ra_mi_is_reg_tied_to_def_operand(mi, src_idx, *dst_idx) continue;
        any = true;
        src_mo := ra_op(mi, src_idx);
        dst_mo := ra_op(mi, dst_idx);
        src := ra_mo_reg(src_mo);
        dst := ra_mo_reg(dst_mo);
        if src == dst continue;
        if ra_mo_is_undef(src_mo) && !ra_mo_subreg(dst_mo) {
            if ra_is_virtual(dst) ra_mri_constrain_reg_class(dst, ra_vreg_class(src));
            ra_mo_set_reg(src_mo, dst);
            ra_mo_set_subreg(src_mo, 0);
            continue;
        }
        g := -1;
        for groups.* if it.reg == src { g = it_index; break; }
        if g < 0 { array_add(groups, .{reg = src}); g = groups.count - 1; groups.*[g].pairs.allocator = temp; }
        array_add(*groups.*[g].pairs, .{xx src_idx, dst_idx});
    }
    return any;
}

ra_process_tied_pairs :: (mi: Mi, pairs: [] Ra_Tied_Pair) {
    is_early_clobber := false;
    for pairs if ra_mo_is_early_clobber(ra_op(mi, it.dst)) is_early_clobber = true;
    all_uses_copied := true;
    last_copied: Mreg = 0;
    reg_b: Mreg = 0;
    sub_b: u32 = 0;
    for tp: pairs {
        reg_a := ra_mo_reg(ra_op(mi, tp.dst));
        reg_b = ra_mo_reg(ra_op(mi, tp.src));
        sub_b = ra_mo_subreg(ra_op(mi, tp.src));
        if reg_a == reg_b { all_uses_copied = false; continue; }
        last_copied = reg_a;
        if !ra_is_virtual(reg_b) ra_fatal("cannot make instruction into two-address form");
        c := ra_build_mi(ra_mi_parent(mi), mi, X86.COPY);
        ra_add_reg(c, reg_a, RA_DEFINE);
        ra_add_reg(c, reg_b, 0, sub_b);
        rc := ra_vreg_class(reg_b);
        constrain := true;
        if sub_b && ra_is_virtual(reg_a) constrain = false;   // RC = nullptr
        mo := ra_op(mi, tp.src);
        if ra_mo_is_kill(mo) ra_mo_set_kill(mo, false);
        if ra_is_virtual(reg_a) && ra_is_virtual(reg_b) && constrain ra_mri_constrain_reg_class(reg_a, rc);
        ra_mo_set_reg(mo, reg_a);
        ra_mo_set_subreg(mo, 0);
    }
    if all_uses_copied {
        if ra_nops(mi) for k: 0..ra_nops(mi)-1 {
            mo := ra_op(mi, k);
            if !ra_mo_is_reg(mo) || ra_mo_is_def(mo) continue;
            if ra_mo_reg(mo) == reg_b && ra_mo_subreg(mo) == sub_b && !is_early_clobber {
                if ra_mo_is_kill(mo) ra_mo_set_kill(mo, false);
                ra_mo_set_reg(mo, last_copied);
                ra_mo_set_subreg(mo, 0);
            }
        }
    }
}

// eliminateRegSequence without LiveIntervals; returns the instruction the walk continues from (the first copy, or
// the original instruction turned into IMPLICIT_DEF)
ra_eliminate_reg_sequence :: (mi: Mi) -> Mi {
    dst := ra_mo_reg(ra_op(mi, 0));
    used_lanes: u64 = 0;
    for u: ra_vreg_use_nodbg_operands(dst) {
        s := ra_mo_subreg(u);
        if s used_lanes |= ra_sub_reg_lane_mask(s);
    }
    first_copy := MI_NONE;
    e := ra_nops(mi);
    i: u32 = 1;
    while i < e {
        defer i += 2;
        use_mo := ra_op(mi, i);
        src := ra_mo_reg(use_mo);
        sub := cast(u32) ra_mo_imm(ra_op(mi, i + 1));
        if ra_mo_is_undef(use_mo) {
            if (used_lanes & ra_sub_reg_lane_mask(sub)) == 0 continue;
        }
        is_kill := ra_mo_is_kill(use_mo);
        if is_kill {
            j := i + 2;
            while j < e {
                if ra_mo_reg(ra_op(mi, j)) == src {
                    ra_mo_set_kill(ra_op(mi, j), true);
                    ra_mo_set_kill(ra_op(mi, i), false);
                    break;
                }
                j += 2;
            }
        }
        c := ra_build_mi(ra_mi_parent(mi), mi, X86.COPY);
        ra_add_reg(c, dst, RA_DEFINE | (ifx first_copy == MI_NONE then RA_UNDEF else 0), sub);
        ra_add_copy_of_operand(c, ra_op(mi, i));
        if first_copy == MI_NONE first_copy = c;
    }
    if first_copy == MI_NONE {
        ra_mi_set_opcode(mi, X86.IMPLICIT_DEF);
        while ra_nops(mi) > 1 ra_mi_remove_operand(mi, ra_nops(mi) - 1);
        return mi;
    }
    ra_mi_erase(mi);
    return first_copy;
}

ra_two_address_run :: () {
    groups: [..] Ra_Tied_Group; groups.allocator = temp;
    b := ra_mf_first_block();
    while b != MBB_NONE {
        mi := ra_mbb_first(b);
        while mi != MI_NONE {
            nmi := ra_mi_next(mi);
            if ra_mi_is_debug_instr(mi) { mi = nmi; continue; }
            if ra_mi_opcode(mi) == X86.REG_SEQUENCE mi = ra_eliminate_reg_sequence(mi);
            // processCopy: only feeds the -O1+ heuristics
            groups.count = 0;
            if !ra_collect_tied_operands(mi, *groups) { mi = nmi; continue; }
            // tryInstructionTransform returns false at -O0; STATEPOINT is unsupported
            for g: groups ra_process_tied_pairs(mi, g.pairs);
            if ra_mi_opcode(mi) == X86.INSERT_SUBREG {
                sub := cast(u32) ra_mo_imm(ra_op(mi, 3));
                ra_mi_remove_operand(mi, 3);
                ra_mo_set_subreg(ra_op(mi, 0), sub);
                ra_mo_set_undef(ra_op(mi, 0), ra_mo_is_undef(ra_op(mi, 1)));
                ra_mi_remove_operand(mi, 1);
                ra_mi_set_opcode(mi, X86.COPY);
            }
            mi = nmi;
        }
        b = ra_mbb_next(b);
    }
}
