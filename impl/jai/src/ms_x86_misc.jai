// Small X86 SSA machine passes: X86FixupSetCC ("x86-fixup-setcc").
// Ported from llvm/lib/Target/X86/X86FixupSetCC.cpp.

// BuildMI(MBB, I, DL, MCID): a new instruction with the description's implicit defs and uses, inserted before
// `before` (MI_NONE = block end)
ms_build :: (b: Mbb, before: Mi, opc: u32, dl: Md_Id = NONE) -> Mi {
    i := isel_create_mi(opc);
    mfn.instrs[i].debug_loc = dl;
    mbb_insert(b, before, i);
    return i;
}

// MachineInstr::definesRegister(Reg, TRI = nullptr): an explicit or implicit def of exactly Reg
mi_defines_register :: (i: Mi, reg: Mreg) -> bool {
    for k: 0..mi_num_operands(i)-1 {
        op := mi_op(i, k);
        if op.kind == .REGISTER && (op.flags & MO_DEF) && op.reg == reg return true;
    }
    return false;
}

ms_fixup_setcc_run :: () -> bool {
    changed := false;
    to_erase: [..] Mi; to_erase.allocator = temp;
    b := mfn.first_block;
    while b != MI_NONE {
        flags_def := MI_NONE;
        i := mfn.blocks[b].first;
        while i != MI_NONE {
            defer i = mfn.instrs[i].next;
            if mi_defines_register(i, X86.EFLAGS) flags_def = i;
            if mi_opc(i) != X86.SETCCr && mi_opc(i) != X86.SETZUCCr continue;
            zext := MI_NONE;
            reg0 := mi_op(i, 0).reg;
            o := mri_reg_list_head(reg0);
            while o != MI_NONE {
                u := *mfn.operands[o];
                if !(u.flags & MO_DEF) && mi_opc(u.parent) == X86.MOVZX32rr8 zext = u.parent;
                o = u.reg_next;
            }
            if zext == MI_NONE || flags_def == MI_NONE continue;
            // no ZU (APX): insert a MOV32r0 before the flags def, which must not read EFLAGS
            if mi_reads_register(flags_def, X86.EFLAGS) continue;
            if !mri_constrain_reg_class(mi_op(zext, 0).reg, X86.GR32RegClassID) continue;
            changed = true;
            zero := mri_create_vreg(X86.GR32RegClassID);
            z := ms_build(b, flags_def, X86.MOV32r0, mfn.instrs[i].debug_loc);
            mi_add_reg(z, zero, MO_DEF);
            ins := ms_build(mfn.instrs[zext].parent, zext, X86.INSERT_SUBREG, mfn.instrs[zext].debug_loc);
            mi_add_reg(ins, mi_op(zext, 0).reg, MO_DEF);
            mi_add_reg(ins, zero);
            mi_add_reg(ins, reg0);
            mi_add_imm(ins, X86.sub_8bit);
            array_add(*to_erase, zext);
        }
        b = mfn.blocks[b].next;
    }
    for to_erase mi_erase(it);
    return changed;
}

// ---------------------------------------------------------------- LiveRangeShrink ("lrshrink")
// Ported from llvm/lib/CodeGen/LiveRangeShrink.cpp.

Ms_Iom :: struct { order: [..] s64; }   // InstOrderMap by Mi; -1 = not in the map
ms_iom_find :: (m: *Ms_Iom, i: Mi) -> s64 { if i == MI_NONE || i >= cast(u32) m.order.count return -1; return m.order[i]; }
// DenseMap::operator[] inserts a zero when absent
ms_iom_get :: (m: *Ms_Iom, i: Mi) -> s64 {
    if i >= cast(u32) m.order.count { old := m.order.count; array_resize(*m.order, mfn.instrs.count + 16); for k: old..m.order.count-1 m.order[k] = -1; }
    if m.order[i] < 0 m.order[i] = 0;
    return m.order[i];
}
ms_iom_set :: (m: *Ms_Iom, i: Mi, v: s64) { ms_iom_get(m, i); m.order[i] = v; }

ms_lrs_is_code_motion_barrier :: (i: Mi) -> bool { return mi_has_unmodeled_side_effects(i) && mi_opc(i) != X86.PSEUDO_PROBE; }

ms_lrs_build_inst_order_map :: (m: *Ms_Iom, start: Mi) {
    for * m.order it.* = -1;
    k := 0;
    i := start;
    while i != MI_NONE {
        if ms_lrs_is_code_motion_barrier(i) break;
        ms_iom_set(m, i, k); k += 1;
        i = mfn.instrs[i].next;
    }
}

ms_lrs_find_dominated :: (new: Mi, old: Mi, m: *Ms_Iom) -> Mi {
    on := ms_iom_find(m, new);
    if on < 0 return old;
    if old == MI_NONE return new;
    oo := ms_iom_find(m, old);
    if oo != on return ifx oo < on then new else old;
    i := mfn.instrs[old].next;
    while i != MI_NONE && ms_iom_find(m, i) == on { if i == new return new; i = mfn.instrs[i].next; }
    return old;
}

// MachineBasicBlock::SkipPHIsLabelsAndDebug
ms_skip_phis_labels_and_debug :: (i_in: Mi) -> Mi {
    i := i_in;
    while i != MI_NONE && (mi_is_phi(i) || mi_is_label(i) || mi_is_debug_instr(i)) i = mfn.instrs[i].next;
    return i;
}

// TargetInstrInfo::isCopyInstr (X86 isCopyInstrImpl: MoveReg instructions)
ms_is_copy_instr :: (i: Mi) -> bool {
    if mi_is_copy(i) return true;
    if mcid_has(mi_opc(i), MCID.MoveReg) return !((mi_op(i, 0).flags & MO_UNDEF) && mi_op(i, 0).sub_reg);
    return false;
}

mri_has_one_def :: (r: Mreg) -> bool {
    h := mri_reg_list_head(r);
    if h == MI_NONE || !(mfn.operands[h].flags & MO_DEF) return false;
    n := mfn.operands[h].reg_next;
    return n == MI_NONE || !(mfn.operands[n].flags & MO_DEF);
}

ms_live_range_shrink_run :: () -> bool {
    iom: Ms_Iom; iom.order.allocator = temp;
    Use_Info :: struct { order: s64; i: Mi; }
    use_map: Table(Mreg, Use_Info); use_map.allocator = temp;
    b := mfn.first_block;
    while b != MI_NONE {
        defer b = mfn.blocks[b].next;
        if mfn.blocks[b].first == MI_NONE continue;
        next := mfn.blocks[b].first;
        if mfn.blocks[b].is_eh_pad {
            next = ms_skip_phis_labels_and_debug(next);
            if next == MI_NONE continue;
        }
        ms_lrs_build_inst_order_map(*iom, next);
        next = ms_skip_phis_labels_and_debug(next);
        table_reset(*use_map);
        saw_store := false;
        while next != MI_NONE {
            i := next;
            next = ms_skip_phis_labels_and_debug(mfn.instrs[next].next);
            current := ms_iom_get(*iom, i);
            barrier: s64 = 0;
            barrier_mi := MI_NONE;
            for k: 0..mi_num_operands(i)-1 {
                op := mi_op(i, k);
                if op.kind != .REGISTER || (op.flags & MO_DEBUG) continue;
                if !(op.flags & MO_DEF) table_set(*use_map, op.reg, .{current, i});
                else if op.flags & MO_DEAD {
                    found, u := table_find(*use_map, op.reg);
                    if found && barrier < u.order { barrier = u.order; barrier_mi = u.i; }
                }
            }
            if !mi_is_safe_to_move(i, *saw_store) {
                if ms_lrs_is_code_motion_barrier(i) && next != MI_NONE {
                    ms_lrs_build_inst_order_map(*iom, next);
                    saw_store = false;
                }
                continue;
            }
            def_k := -1;
            insert := MI_NONE;
            eligible := 0;
            for k: 0..mi_num_operands(i)-1 {
                op := mi_op(i, k);
                if op.kind != .REGISTER || (op.flags & MO_DEAD) || (op.flags & MO_DEBUG) continue;
                r := op.reg;
                if !mreg_is_virtual(r) {
                    if !r || mri_is_constant_phys_reg(r) continue;
                    insert = MI_NONE;
                    break;
                }
                if op.flags & MO_DEF {
                    if def_k >= 0 { insert = MI_NONE; break; }
                    def_k = k;
                } else if mri_has_one_non_dbg_use(r) && mri_has_one_def(r) && def_k >= 0 &&
                          mri_reg_class(mi_op(i, def_k).reg) == mri_reg_class(r) {
                    d := mri_vreg_def(r);
                    if !ms_is_copy_instr(d) eligible += 1;
                    insert = ms_lrs_find_dominated(d, insert, *iom);
                } else {
                    insert = MI_NONE;
                    break;
                }
            }
            x := insert;
            while x != MI_NONE && ms_iom_get(*iom, x) == barrier {
                if x == barrier_mi { insert = MI_NONE; break; }
                x = mfn.instrs[x].next;
            }
            if def_k >= 0 && insert != MI_NONE && eligible > 1 && barrier <= ms_iom_get(*iom, insert) {
                pos := mfn.instrs[insert].next;
                while pos != MI_NONE && (mi_is_phi(pos) || mi_is_debug_or_pseudo_instr(pos)) pos = mfn.instrs[pos].next;
                if pos == i continue;
                new_order := ms_iom_get(*iom, pos);
                ms_iom_set(*iom, i, new_order);
                // (DBG_VALUEs of the def that follow MI move with it: debug values are not lowered here)
                mi_move_before(i, b, pos);
            }
        }
    }
    return false;
}
