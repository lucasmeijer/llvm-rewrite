// Small machine passes in front of LiveVariables at -O1+ (TargetPassConfig::addOptimizedRegAlloc):
//   ProcessImplicitDefs: port of llvm/lib/CodeGen/ProcessImplicitDefs.cpp
//   UnreachableMachineBlockElim: port of the machine half of llvm/lib/CodeGen/UnreachableBlockElim.cpp
// (DetectDeadLanes and InitUndef are not ported: InitUndef does nothing on X86, DetectDeadLanes only adds
// undef/dead flags for sub-register lanes.)

// ---------------------------------------------------------------- ProcessImplicitDefs
pid_can_turn_into_implicit_def :: (m: Mi) -> bool {
    opc := mi(m).opcode;
    if opc != X86.COPY && opc != X86.SUBREG_TO_REG && opc != X86.INSERT_SUBREG && opc != X86.REG_SEQUENCE && opc != X86.PHI return false;
    if ra_nops(m) for k: 0..ra_nops(m)-1 {
        o := ra_op(m, k);
        if ra_mo_is_reg(o) && !ra_mo_is_def(o) && ra_mo_reads_reg(o) return false;
    }
    return true;
}

pid_worklist_insert :: (wl: *[..] Mi, m: Mi) { for wl.* if it == m return; array_add(wl, m); }

pid_process_implicit_def :: (m: Mi, wl: *[..] Mi) {
    reg := ra_mo_reg(ra_op(m, 0));
    if ra_is_virtual(reg) {
        for o: ra_vreg_use_nodbg_operands(reg) {
            ra_mo_set_undef(o, true);
            user := mfn.operands[o].parent;
            if !pid_can_turn_into_implicit_def(user) continue;
            ra_mi_set_opcode(user, X86.IMPLICIT_DEF);
            pid_worklist_insert(wl, user);
        }
        ra_mi_erase(m);
        return;
    }
    while ra_nops(m) > 1 ra_mi_remove_operand(m, ra_nops(m) - 1);
    search := ra_mi_next(m);
    dead := false;
    whole_block := true;
    count := 0;
    while search != MI_NONE {
        defer search = ra_mi_next(search);
        if mi_is_debug_instr(search) continue;
        count += 1;
        if count > 35 { whole_block = false; break; }
        if ra_nops(search) for k: 0..ra_nops(search)-1 {
            o := ra_op(search, k);
            if !ra_mo_is_reg(o) continue;
            sr := ra_mo_reg(o);
            if !ra_is_physical(sr) || !x86_regs_overlap(reg, sr) continue;
            if !ra_mo_is_def(o) {
                if x86_is_sub_register_eq(reg, sr) ra_mo_set_undef(o, true);
                else return;
            }
            if ra_mo_is_def(o) {
                if x86_is_sub_register_eq(sr, reg) dead = true;
                else return;
            }
        }
        if dead break;
    }
    if dead || (whole_block && ra_mbb_succ_count(ra_mi_parent(m)) == 0) ra_mi_erase(m);
}

ra_process_implicit_defs_run :: () {
    wl: [..] Mi; wl.allocator = temp;
    b := ra_mf_first_block();
    while b != MBB_NONE {
        m := ra_mbb_first(b);
        while m != MI_NONE { if mi(m).opcode == X86.IMPLICIT_DEF array_add(*wl, m); m = ra_mi_next(m); }
        while wl.count pid_process_implicit_def(pop(*wl), *wl);
        b = ra_mbb_next(b);
    }
}

// ---------------------------------------------------------------- UnreachableMachineBlockElim
// MachineBasicBlock::removePHIsIncomingValuesForPredecessor
mbb_remove_phis_incoming_values_for_predecessor :: (b: Mbb, pred: Mbb) {
    m := ra_mbb_first(b);
    while m != MI_NONE && mi(m).opcode == X86.PHI {
        i := cast(s64) ra_nops(m) - 1;
        while i >= 2 {
            if ra_mo_mbb(ra_op(m, cast(u32) i)) == pred {
                ra_mi_remove_operand(m, cast(u32) i);
                ra_mi_remove_operand(m, cast(u32) i - 1);
            }
            i -= 2;
        }
        m = ra_mi_next(m);
    }
}

ra_unreachable_mbb_elim_run :: () -> bool {
    nb := mfn.blocks.count;
    reachable: [..] bool; reachable.allocator = temp; array_resize(*reachable, nb);
    entry := ra_mf_first_block();
    stack: [..] Mbb; stack.allocator = temp;
    array_add(*stack, entry); reachable[entry] = true;
    while stack.count {
        b := pop(*stack);
        for s: ra_mbb_succs(b) if !reachable[s] { reachable[s] = true; array_add(*stack, s); }
    }
    dead: [..] Mbb; dead.allocator = temp;
    modified_phi := false;
    for b: mf_blocks() {
        if reachable[b] continue;
        array_add(*dead, b);
        while ra_mbb_succ_count(b) {
            s := ra_mbb_succs(b)[0];
            mbb_remove_phis_incoming_values_for_predecessor(s, b);
            mbb_remove_successor(b, s);
        }
    }
    for b: dead mf_erase_block(b);
    for b: mf_blocks() {
        preds := ra_mbb_preds(b);
        m := ra_mbb_first(b);
        while m != MI_NONE && mi(m).opcode == X86.PHI {
            next := ra_mi_next(m);
            defer m = next;
            i := cast(s64) ra_nops(m) - 1;
            while i >= 2 {
                pb := ra_mo_mbb(ra_op(m, cast(u32) i));
                found := false;
                for preds if it == pb found = true;
                if !found {
                    ra_mi_remove_operand(m, cast(u32) i);
                    ra_mi_remove_operand(m, cast(u32) i - 1);
                    modified_phi = true;
                }
                i -= 2;
            }
            if ra_nops(m) == 3 {
                input := ra_op(m, 1);
                in_reg := ra_mo_reg(input);
                out_reg := ra_mo_reg(ra_op(m, 0));
                modified_phi = true;
                if in_reg != out_reg {
                    in_sub := ra_mo_subreg(input);
                    if in_sub == 0 && tii_constrain_reg_class(in_reg, mri_reg_class(out_reg)) && !ra_mo_is_undef(input) {
                        mri_replace_reg_with(out_reg, in_reg);
                    } else {
                        first_non_phi := ra_mbb_first(b);
                        while first_non_phi != MI_NONE && mi(first_non_phi).opcode == X86.PHI first_non_phi = ra_mi_next(first_non_phi);
                        c := ra_build_mi(b, first_non_phi, X86.COPY);
                        ra_add_reg(c, out_reg, RA_DEFINE);
                        flags: u16 = mfn.operands[ra_op(m, 1)].flags & (MO_KILL | MO_UNDEF);
                        ra_add_reg(c, in_reg, flags, in_sub);
                    }
                    ra_mi_erase(m);
                }
            }
        }
    }
    mf_renumber_blocks();
    return dead.count != 0 || modified_phi;
}
