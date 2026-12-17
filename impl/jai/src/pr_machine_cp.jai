// MachineCopyPropagation ("machine-cp"): forward and backward propagation of physical register COPYs after
// register allocation, and removal of redundant / dead copies.
// Ported from llvm/lib/CodeGen/MachineCopyPropagation.cpp (CopyTracker, forwardCopyPropagateBlock,
// backwardCopyPropagateBlock, eraseIfRedundant, forwardUses, propagateDefs). X86 runs it with UseCopyInstr = false
// (only COPY counts as a copy) and without spillage-copy elimination (enableSpillageCopyElimination is false), so
// eliminateSpillageCopies is not ported. Debug users (CopyDbgUsers / updateDbgUsersToReg) are not tracked: DBG_VALUEs
// don't reach the post-RA passes here.
//
// CopyTracker's DenseMap<MCRegUnit, CopyInfo> is an array indexed by register unit with a `present` flag; the only
// iteration over it (clobberNonPreservedRegs) is order-independent.

Mcp_Copy_Info :: struct {
    present: bool;
    mi: Mi = MI_NONE;
    last_seen_use_in_copy: Mi = MI_NONE;
    src_users: [..] Mi;
    def_regs: [..] Mreg;
    avail: bool;
}

Mcp :: struct {
    copies: [X86_NUM_REG_UNITS] Mcp_Copy_Info;
    num_present: s64;
    present_units: [..] u16;      // units made present since the last clear (may repeat): clear touches only these
    maybe_dead: [..] Mi;          // SmallSetVector: insertion order, unique
    reserved: [..] bool;
    const_cache: [..] s8;                 // isConstantPhysReg per register: 0 unknown, 1 yes, 2 no
    preserved_units: Table(s64, [] bool); // RegMaskToPreservedRegUnits, by reg mask index
    changed: bool;
}

mcp_unit_first :: inline (r: Mreg) -> u16 { return x86_reg_regunits(r)[0]; }

mcp_copy_dst :: inline (i: Mi) -> Mreg { return mi_op(i, 0).reg; }
mcp_copy_src :: inline (i: Mi) -> Mreg { return mi_op(i, 1).reg; }

mcp_erase_unit :: (t: *Mcp, u: u16) {
    c := *t.copies[u];
    if !c.present return;
    c.present = false; c.mi = MI_NONE; c.last_seen_use_in_copy = MI_NONE;
    c.src_users.count = 0; c.def_regs.count = 0; c.avail = false;
    t.num_present -= 1;
}
mcp_get_or_add :: (t: *Mcp, u: u16) -> *Mcp_Copy_Info {
    c := *t.copies[u];
    if !c.present {
        c.present = true; c.mi = MI_NONE; c.last_seen_use_in_copy = MI_NONE;
        c.src_users.count = 0; c.def_regs.count = 0; c.avail = false;
        t.num_present += 1;
        array_add(*t.present_units, u);
    }
    return c;
}
mcp_clear :: (t: *Mcp) {
    for t.present_units mcp_erase_unit(t, it);
    t.present_units.count = 0;
}

mcp_mark_regs_unavailable :: (t: *Mcp, r: Mreg) {
    for u: x86_reg_regunits(r) if t.copies[u].present t.copies[u].avail = false;
}

// invalidateRegister
mcp_invalidate_register :: (t: *Mcp, r: Mreg) {
    if t.num_present == 0 return;
    to_inv: [..] u16; to_inv.allocator = temp;
    add :: (to_inv: *[..] u16, m: Mi) {
        for x86_reg_regunits(mcp_copy_dst(m)) array_add_if_unique(to_inv, it);
        for x86_reg_regunits(mcp_copy_src(m)) array_add_if_unique(to_inv, it);
    }
    for u: x86_reg_regunits(r) {
        c := *t.copies[u];
        if !c.present continue;
        if c.mi != MI_NONE add(*to_inv, c.mi);
        if c.last_seen_use_in_copy != MI_NONE add(*to_inv, c.last_seen_use_in_copy);
    }
    for to_inv mcp_erase_unit(t, it);
}

// clobberRegUnit
mcp_clobber_reg_unit :: (t: *Mcp, u: u16) {
    c := *t.copies[u];
    if !c.present return;
    for c.def_regs mcp_mark_regs_unavailable(t, it);
    if c.mi != MI_NONE {
        dst := mcp_copy_dst(c.mi); src := mcp_copy_src(c.mi);
        mcp_mark_regs_unavailable(t, dst);
        for su: x86_reg_regunits(src) {
            sc := *t.copies[su];
            if sc.present && sc.last_seen_use_in_copy != MI_NONE {
                for d, k: sc.def_regs if d == dst {
                    array_ordered_remove_by_index(*sc.def_regs, k);
                    if sc.def_regs.count == 0 && sc.mi == MI_NONE mcp_erase_unit(t, su);
                    break;
                }
            }
        }
    }
    mcp_erase_unit(t, u);
}

mcp_clobber_register :: (t: *Mcp, r: Mreg) {
    if t.num_present == 0 return;
    for u: x86_reg_regunits(r) mcp_clobber_reg_unit(t, u);
}

mcp_find_copy_for_unit :: (t: *Mcp, u: u16, must_be_available := false) -> Mi {
    c := *t.copies[u];
    if !c.present return MI_NONE;
    if must_be_available && !c.avail return MI_NONE;
    return c.mi;
}
mcp_find_copy_def_via_unit :: (t: *Mcp, u: u16) -> Mi {
    c := *t.copies[u];
    if !c.present || c.def_regs.count != 1 return MI_NONE;
    return mcp_find_copy_for_unit(t, mcp_unit_first(c.def_regs[0]), true);
}

// trackSrcUsers
mcp_track_src_users :: (t: *Mcp, r: Mreg, m: Mi) -> bool {
    ru := mcp_unit_first(r);
    avail := mcp_find_copy_def_via_unit(t, ru);
    if avail == MI_NONE return false;
    if mcp_copy_src(avail) != r return false;
    c := *t.copies[ru];
    if !c.present return false;
    array_add_if_unique(*c.src_users, m);
    return true;
}

// trackCopy
mcp_track_copy :: (t: *Mcp, m: Mi) {
    dst := mcp_copy_dst(m); src := mcp_copy_src(m);
    for u: x86_reg_regunits(dst) {
        c := mcp_get_or_add(t, u);
        c.mi = m; c.last_seen_use_in_copy = MI_NONE; c.src_users.count = 0; c.def_regs.count = 0; c.avail = true;
    }
    for u: x86_reg_regunits(src) {
        c := mcp_get_or_add(t, u);
        array_add_if_unique(*c.def_regs, dst);
        c.last_seen_use_in_copy = m;
    }
}

mcp_range_has_clobbering_regmask :: (from: Mi, to: Mi, a: Mreg, b: Mreg, include_to: bool) -> bool {
    i := from;
    while i != MI_NONE {
        if i == to && !include_to break;
        for k: 0..mi_num_operands(i)-1 {
            if mi_op(i, k).kind == .REGISTER_MASK {
                o := mi_op_id(i, k);
                if ra_regmask_clobbers(o, a) || ra_regmask_clobbers(o, b) return true;
            }
        }
        if i == to break;
        i = mfn.instrs[i].next;
    }
    return false;
}

// findAvailBackwardCopy: the reverse range [AvailCopy, I) going backwards = the instructions after I up to AvailCopy
mcp_find_avail_backward_copy :: (t: *Mcp, at: Mi, r: Mreg) -> Mi {
    avail := mcp_find_copy_def_via_unit(t, mcp_unit_first(r));
    if avail == MI_NONE return MI_NONE;
    adst := mcp_copy_dst(avail); asrc := mcp_copy_src(avail);
    if !x86_is_sub_register_eq(asrc, r) return MI_NONE;
    // make_range(AvailCopy->getReverseIterator(), I.getReverseIterator()): AvailCopy down to (excluding) I
    i := avail;
    while i != MI_NONE && i != at {
        for k: 0..mi_num_operands(i)-1 if mi_op(i, k).kind == .REGISTER_MASK {
            o := mi_op_id(i, k);
            if ra_regmask_clobbers(o, asrc) || ra_regmask_clobbers(o, adst) return MI_NONE;
        }
        i = mfn.instrs[i].prev;
    }
    return avail;
}

// findAvailCopy
mcp_find_avail_copy :: (t: *Mcp, dest_copy: Mi, r: Mreg) -> Mi {
    avail := mcp_find_copy_for_unit(t, mcp_unit_first(r), true);
    if avail == MI_NONE return MI_NONE;
    adst := mcp_copy_dst(avail); asrc := mcp_copy_src(avail);
    if !x86_is_sub_register_eq(adst, r) return MI_NONE;
    if mcp_range_has_clobbering_regmask(avail, dest_copy, asrc, adst, include_to = false) return MI_NONE;
    return avail;
}

// MachineInstr::clearRegisterKills(Reg, TRI)
mcp_clear_register_kills :: (i: Mi, r: Mreg) {
    for k: 0..mi_num_operands(i)-1 {
        o := mi_op(i, k);
        if o.kind != .REGISTER || (o.flags & MO_DEF) || !(o.flags & MO_KILL) continue;
        if o.reg == 0 continue;
        if x86_regs_overlap(r, o.reg) o.flags &= ~MO_KILL;
    }
}

mcp_is_never_redundant_reg :: (t: *Mcp, r: Mreg) -> bool { return t.reserved[r]; }
mcp_is_never_redundant_mi :: (i: Mi) -> bool { return (mfn.instrs[i].flags & (MIF_FRAME_SETUP | MIF_FRAME_DESTROY)) != 0; }

// isNopCopy
mcp_is_nop_copy :: (prev: Mi, src: Mreg, dst: Mreg) -> bool {
    pdst := mcp_copy_dst(prev); psrc := mcp_copy_src(prev);
    if src == psrc && dst == pdst return true;
    if !x86_is_sub_register(psrc, src) return false;
    sub := x86_get_sub_reg_index(psrc, src);
    return sub == x86_get_sub_reg_index(pdst, dst);
}

// eraseIfRedundant
mcp_erase_if_redundant :: (t: *Mcp, copy: Mi, dst: Mreg, src: Mreg) -> bool {
    if mcp_is_never_redundant_mi(copy) || mcp_is_never_redundant_reg(t, src) || mcp_is_never_redundant_reg(t, dst) return false;
    prev := mcp_find_avail_copy(t, copy, dst);
    if prev == MI_NONE return false;
    if mi_op(prev, 0).flags & MO_DEAD return false;
    if !mcp_is_nop_copy(prev, src, dst) return false;
    copy_dst := mcp_copy_dst(copy);
    i := prev;
    while i != MI_NONE && i != copy { mcp_clear_register_kills(i, copy_dst); i = mfn.instrs[i].next; }
    if !(mi_op(copy, 1).flags & MO_UNDEF) mi_op(prev, 1).flags &= ~MO_UNDEF;
    mi_erase(copy);
    t.changed = true;
    return true;
}

// MachineInstr::getRegClassConstraint (-1 = none). Inline asm operands answer none (conservative: LLVM reads the
// flag word's class).
mcp_reg_class_constraint :: (i: Mi, k: s64) -> s32 {
    opc := mfn.instrs[i].opcode;
    if opc == X86.INLINEASM || opc == X86.INLINEASM_BR return -1;
    if mi_op(i, k).kind != .REGISTER return -1;
    return mcid_op_reg_class(opc, cast(u32) k, 1);
}

// isBackwardPropagatableRegClassCopy
mcp_is_backward_propagatable_rc_copy :: (copy: Mi, use_i: Mi, use_idx: s64) -> bool {
    rc := mcp_reg_class_constraint(use_i, use_idx);
    if rc >= 0 return x86_rc_contains(cast(u32) rc, mcp_copy_dst(copy));
    return false;
}

// TargetRegisterInfo::getCrossCopyRegClass (X86: CCR goes through GR32 / GR64)
mcp_cross_copy_rc :: (rc: u32) -> u32 {
    if rc == X86.CCRRegClassID return X86.GR64RegClassID;   // is64Bit
    return rc;
}

// isForwardableRegClassCopy
mcp_is_forwardable_rc_copy :: (copy: Mi, use_i: Mi, use_idx: s64) -> bool {
    copy_src := mcp_copy_src(copy);
    rc := mcp_reg_class_constraint(use_i, use_idx);
    if rc >= 0 return x86_rc_contains(cast(u32) rc, copy_src);
    if !mi_is_copy(use_i) return false;
    use_dst := mcp_copy_dst(use_i);
    found := false; cross := false;
    for c: 0..X86.NUM_REG_CLASSES-1 {
        if x86_rc_contains(cast(u32) c, copy_src) && x86_rc_contains(cast(u32) c, use_dst) {
            found = true;
            if mcp_cross_copy_rc(cast(u32) c) != cast(u32) c { cross = true; break; }
        }
    }
    if !found return false;
    if !cross return true;
    copy_dst := mcp_copy_dst(copy);
    for c: 0..X86.NUM_REG_CLASSES-1 {
        if x86_rc_contains(cast(u32) c, copy_src) && x86_rc_contains(cast(u32) c, copy_dst) && mcp_cross_copy_rc(cast(u32) c) != cast(u32) c return true;
    }
    return false;
}

// hasImplicitOverlap
mcp_has_implicit_overlap :: (i: Mi, use_k: s64) -> bool {
    r := mi_op(i, use_k).reg;
    for k: 0..mi_num_operands(i)-1 {
        if k == use_k continue;
        o := mi_op(i, k);
        if o.kind == .REGISTER && (o.flags & MO_IMPLICIT) && !(o.flags & MO_DEF) && x86_regs_overlap(r, o.reg) return true;
    }
    return false;
}

// hasOverlappingMultipleDef
mcp_has_overlapping_multiple_def :: (i: Mi, def_k: s64, d: Mreg) -> bool {
    for k: 0..mi_num_operands(i)-1 {
        if k == def_k continue;
        o := mi_op(i, k);
        if o.kind == .REGISTER && (o.flags & MO_DEF) && x86_regs_overlap(d, o.reg) return true;
    }
    return false;
}

mcp_src_users :: (t: *Mcp, r: Mreg) -> [] Mi {
    c := *t.copies[mcp_unit_first(r)];
    if !c.present return .[];
    return c.src_users;
}

// canUpdateSrcUsers
mcp_can_update_src_users :: (t: *Mcp, copy: Mi) -> bool {
    src := mcp_copy_src(copy);
    for su: mcp_src_users(t, src) {
        // hasImplicitOverlap(*SrcUser, CopySrc): CopySrc is the copy's operand, so every implicit use overlapping it counts
        for k: 0..mi_num_operands(su)-1 {
            o := mi_op(su, k);
            if o.kind == .REGISTER && (o.flags & MO_IMPLICIT) && !(o.flags & MO_DEF) && x86_regs_overlap(src, o.reg) return false;
        }
        for k: 0..mi_num_operands(su)-1 {
            o := mi_op(su, k);
            if o.kind != .REGISTER || (o.flags & MO_DEF) || o.reg != src continue;
            if o.tied_to != 0 || !(o.flags & MO_RENAMABLE) || !mcp_is_backward_propagatable_rc_copy(copy, su, k) return false;
        }
    }
    return true;
}

// MRI::isConstantPhysReg
mcp_is_constant_phys_reg :: (t: *Mcp, r: Mreg) -> bool {
    if t.const_cache[r] != 0 return t.const_cache[r] == 1;
    v := mcp_is_constant_phys_reg_uncached(t, r);
    t.const_cache[r] = ifx v then cast(s8) 1 else 2;
    return v;
}
mcp_is_constant_phys_reg_uncached :: (t: *Mcp, r: Mreg) -> bool {
    if x86_reg_is_constant(r) return true;
    for a: x86_reg_aliases(r) {
        // def_empty(*AI)
        o := ifx cast(s64) a < mfn.phys_heads.count then mfn.phys_heads[a] else MI_NONE;
        while o != MI_NONE { if mfn.operands[o].flags & MO_DEF return false; o = mfn.operands[o].reg_next; }
        // isAllocatable(*AI): in an allocatable class and not reserved
        if !t.reserved[a] && mcp_in_allocatable_class(a) return false;
    }
    return true;
}
mcp_in_allocatable_class :: (r: u32) -> bool {
    for c: 0..X86.NUM_REG_CLASSES-1 if x86_rc_is_allocatable(cast(u32) c) && x86_rc_contains(cast(u32) c, r) return true;
    return false;
}

// forwardUses
mcp_forward_uses :: (t: *Mcp, m: Mi) {
    if t.num_present == 0 return;
    for k: 0..mi_num_operands(m)-1 {
        u := mi_op(m, k);
        if u.kind != .REGISTER || u.tied_to != 0 || (u.flags & (MO_UNDEF | MO_DEF | MO_IMPLICIT)) continue;
        if u.reg == 0 continue;
        if !(u.flags & MO_RENAMABLE) continue;
        use_reg := u.reg;
        copy := mcp_find_avail_copy(t, m, use_reg);
        if copy == MI_NONE continue;
        copy_dst := mcp_copy_dst(copy); copy_src := mcp_copy_src(copy);
        fwd := copy_src;
        if use_reg != copy_dst {
            sub := x86_get_sub_reg_index(copy_dst, use_reg);
            assert(sub != 0, "MI source is not a sub-register of Copy destination");
            fwd = x86_get_sub_reg(copy_src, sub);
            if fwd == 0 || x86_reg_is_artificial(fwd) continue;
        }
        if t.reserved[copy_src] && !mcp_is_constant_phys_reg(t, copy_src) continue;
        if !mcp_is_forwardable_rc_copy(copy, m, k) continue;
        if mcp_has_implicit_overlap(m, k) continue;
        if mi_is_copy(m) && mcp_modifies_register(m, copy_src) && !mcp_defines_register_exact(m, copy_src) continue;
        ra_mo_set_reg(mi_op_id(m, k), fwd);
        u = mi_op(m, k);
        src_op := mi_op(copy, 1);
        if !(src_op.flags & MO_RENAMABLE) u.flags &= ~MO_RENAMABLE;
        if src_op.flags & MO_UNDEF u.flags |= MO_UNDEF; else u.flags &= ~MO_UNDEF;
        i := copy;
        while i != MI_NONE {
            mcp_clear_register_kills(i, copy_src);
            if i == m break;
            i = mfn.instrs[i].next;
        }
        t.changed = true;
    }
}

// MachineInstr::modifiesRegister(Reg, TRI): a def overlapping Reg, or a regmask clobbering it
mcp_modifies_register :: (i: Mi, r: Mreg) -> bool {
    for k: 0..mi_num_operands(i)-1 {
        o := mi_op(i, k);
        if o.kind == .REGISTER_MASK && ra_regmask_clobbers(mi_op_id(i, k), r) return true;
        if o.kind == .REGISTER && (o.flags & MO_DEF) && o.reg != 0 && x86_regs_overlap(o.reg, r) return true;
    }
    return false;
}
// definesRegister(Reg, nullptr): an exact def of Reg
mcp_defines_register_exact :: (i: Mi, r: Mreg) -> bool {
    for k: 0..mi_num_operands(i)-1 {
        o := mi_op(i, k);
        if o.kind == .REGISTER && (o.flags & MO_DEF) && o.reg == r return true;
    }
    return false;
}

mcp_maybe_dead_insert :: (t: *Mcp, i: Mi) { array_add_if_unique(*t.maybe_dead, i); }
mcp_maybe_dead_remove :: (t: *Mcp, i: Mi) {
    for t.maybe_dead if it == i { array_ordered_remove_by_index(*t.maybe_dead, it_index); return; }
}

// readRegister (regular uses; debug uses are not tracked)
mcp_read_register :: (t: *Mcp, r: Mreg) {
    for u: x86_reg_regunits(r) {
        c := mcp_find_copy_for_unit(t, u);
        if c != MI_NONE mcp_maybe_dead_remove(t, c);
    }
}

// readSuccessorLiveIns
mcp_read_successor_live_ins :: (t: *Mcp, b: Mbb) {
    if t.maybe_dead.count == 0 return;
    for s: mbb(b).succs for li: mbb(s).live_ins {
        // MCRegUnitMaskIterator: every unit with a lane mask overlapping the live-in's
        units := x86_reg_regunits(li.reg);
        for u, ui: units {
            if (mcp_unit_lane_mask(li.reg, ui) & li.lane_mask) == 0 continue;
            c := mcp_find_copy_for_unit(t, u);
            if c != MI_NONE mcp_maybe_dead_remove(t, c);
        }
    }
}
// the lane mask of the k-th register unit of reg (all lanes for registers without sub-register lanes)
mcp_unit_lane_mask :: (r: Mreg, k: s64) -> u64 { return 0xFFFF_FFFF_FFFF_FFFF; }

// forwardCopyPropagateBlock
mcp_forward_block :: (t: *Mcp, b: Mbb) {
    i := mbb(b).first;
    while i != MI_NONE {
        m := i;
        i = mfn.instrs[m].next;
        if mi_is_copy(m) {
            dst := mcp_copy_dst(m); src := mcp_copy_src(m);
            if !x86_regs_overlap(dst, src) {
                if mcp_erase_if_redundant(t, m, dst, src) || mcp_erase_if_redundant(t, m, src, dst) continue;
            }
        }
        for k: 0..mi_num_operands(m)-1 {
            o := mi_op(m, k);
            if o.kind == .REGISTER && (o.flags & MO_EARLY_CLOBBER) {
                r := o.reg;
                if o.tied_to != 0 mcp_read_register(t, r);
                mcp_clobber_register(t, r);
            }
        }
        mcp_forward_uses(t, m);
        is_copy := mi_is_copy(m);
        if is_copy {
            dst := mcp_copy_dst(m); src := mcp_copy_src(m);
            if !x86_regs_overlap(dst, src) {
                if !mcp_is_never_redundant_mi(m) && !mcp_is_never_redundant_reg(t, dst) mcp_maybe_dead_insert(t, m);
            }
        }
        defs: [..] Mreg; defs.allocator = temp;
        regmask: Mo = MI_NONE;
        for k: 0..mi_num_operands(m)-1 {
            o := mi_op(m, k);
            if o.kind == .REGISTER_MASK regmask = mi_op_id(m, k);
            if o.kind != .REGISTER continue;
            r := o.reg;
            if r == 0 continue;
            if (o.flags & MO_DEF) && !(o.flags & MO_EARLY_CLOBBER) {
                if !mcp_is_constant_phys_reg(t, r) { array_add(*defs, r); continue; }
            } else if ra_mo_reads_reg(mi_op_id(m, k)) {
                if !(o.flags & MO_DEBUG) mcp_read_register(t, r);
            }
        }
        if regmask != MI_NONE {
            k := 0;
            while k < t.maybe_dead.count {
                md := t.maybe_dead[k];
                r := mcp_copy_dst(md);
                if !ra_regmask_clobbers(regmask, r) { k += 1; continue; }
                refed := false;
                for u: x86_reg_regunits(r) {
                    if !mcp_unit_preserved(t, regmask, u) mcp_clobber_reg_unit(t, u);
                    else if md == mcp_find_copy_for_unit(t, u) refed = true;
                }
                array_ordered_remove_by_index(*t.maybe_dead, k);
                if refed continue;
                mi_erase(md);
                t.changed = true;
            }
        }
        for defs mcp_clobber_register(t, it);
        if is_copy {
            dst := mcp_copy_dst(m); src := mcp_copy_src(m);
            if !x86_regs_overlap(dst, src) mcp_track_copy(t, m);
        }
    }
    // MRI tracks liveness after register allocation (TracksLiveness)
    mcp_read_successor_live_ins(t, b);
    for md: t.maybe_dead { mi_erase(md); t.changed = true; }
    t.maybe_dead.count = 0;
    mcp_clear(t);
}

// getPreservedRegUnits(RegMask).test(Unit): some register containing the unit is preserved by the mask
mcp_unit_preserved :: (t: *Mcp, regmask: Mo, u: u16) -> bool {
    idx := mfn.operands[regmask].index;
    found, units := table_find(*t.preserved_units, idx);
    if !found {
        units = NewArray(X86_NUM_REG_UNITS, bool,, allocator = temp);
        for r: 1..X86.NUM_TARGET_REGS-1 {
            if ra_regmask_clobbers(regmask, cast(u32) r) continue;
            for x86_reg_regunits(cast(u32) r) units[it] = true;
        }
        table_set(*t.preserved_units, idx, units);
    }
    return units[u];
}

// propagateDefs
mcp_propagate_defs :: (t: *Mcp, m: Mi) {
    if t.num_present == 0 return;
    for k: 0..mi_num_operands(m)-1 {
        d := mi_op(m, k);
        if d.kind != .REGISTER || !(d.flags & MO_DEF) continue;
        if d.tied_to != 0 || (d.flags & (MO_UNDEF | MO_IMPLICIT)) continue;
        if d.reg == 0 continue;
        if !(d.flags & MO_RENAMABLE) continue;
        copy := mcp_find_avail_backward_copy(t, m, d.reg);
        if copy == MI_NONE continue;
        dst := mcp_copy_dst(copy); src := mcp_copy_src(copy);
        if d.reg != src continue;
        if !mcp_is_backward_propagatable_rc_copy(copy, m, k) continue;
        if mcp_has_implicit_overlap(m, k) continue;
        if mcp_has_overlapping_multiple_def(m, k, dst) continue;
        if !mcp_can_update_src_users(t, copy) continue;
        dst_renamable := (mi_op(copy, 0).flags & MO_RENAMABLE) != 0;
        set_renamable :: (o: *Mach_Operand, on: bool) { if on o.flags |= MO_RENAMABLE; else o.flags &= ~MO_RENAMABLE; }
        ra_mo_set_reg(mi_op_id(m, k), dst);
        set_renamable(mi_op(m, k), dst_renamable);
        for su: mcp_src_users(t, src) {
            for j: 0..mi_num_operands(su)-1 {
                o := mi_op(su, j);
                if o.kind != .REGISTER || (o.flags & MO_DEF) || o.reg != src continue;
                ra_mo_set_reg(mi_op_id(su, j), dst);
                set_renamable(mi_op(su, j), dst_renamable);
            }
        }
        mcp_maybe_dead_insert(t, copy);
        t.changed = true;
    }
}

// MachineInstr::getNumImplicitOperands
mcp_num_implicit_operands :: (i: Mi) -> s64 {
    n := 0;
    for k: 0..mi_num_operands(i)-1 { o := mi_op(i, k); if o.kind == .REGISTER && (o.flags & MO_IMPLICIT) n += 1; }
    return n;
}

// backwardCopyPropagateBlock
mcp_backward_block :: (t: *Mcp, b: Mbb) {
    i := mbb(b).last;
    while i != MI_NONE {
        m := i;
        i = mfn.instrs[m].prev;
        if mi_is_copy(m) && mcp_num_implicit_operands(m) == 0 {
            dst := mcp_copy_dst(m); src := mcp_copy_src(m);
            if !x86_regs_overlap(dst, src) {
                // isBackwardPropagatableCopy
                ok := dst != 0 && src != 0 && !mcp_is_never_redundant_mi(m) && !mcp_is_never_redundant_reg(t, dst) &&
                      !mcp_is_never_redundant_reg(t, src) &&
                      (mi_op(m, 1).flags & MO_RENAMABLE) != 0 && (mi_op(m, 1).flags & MO_KILL) != 0;
                if ok {
                    mcp_invalidate_register(t, src);
                    mcp_invalidate_register(t, dst);
                    mcp_track_copy(t, m);
                    continue;
                }
            }
        }
        for k: 0..mi_num_operands(m)-1 {
            o := mi_op(m, k);
            if o.kind == .REGISTER && (o.flags & MO_EARLY_CLOBBER) && o.reg != 0 mcp_invalidate_register(t, o.reg);
        }
        mcp_propagate_defs(t, m);
        for k: 0..mi_num_operands(m)-1 {
            o := mi_op(m, k);
            if o.kind != .REGISTER || o.reg == 0 continue;
            r := o.reg;
            if o.flags & MO_DEF mcp_invalidate_register(t, r);
            if ra_mo_reads_reg(mi_op_id(m, k)) {
                if o.flags & MO_DEBUG {
                } else if !mcp_track_src_users(t, r, m) mcp_invalidate_register(t, r);
            }
        }
    }
    for c: t.maybe_dead { mi_erase(c); }
    t.maybe_dead.count = 0;
    mcp_clear(t);
}

pr_machine_cp_run :: () {
    t := New(Mcp,, temp);
    for * t.copies { it.src_users.allocator = temp; it.def_regs.allocator = temp; }
    t.maybe_dead.allocator = temp;
    t.present_units.allocator = temp;
    t.reserved.allocator = temp;
    ra_init_reserved(*t.reserved);
    t.const_cache.allocator = temp;
    array_resize(*t.const_cache, X86.NUM_TARGET_REGS);
    t.preserved_units.allocator = temp;
    b := mfn.first_block;
    while b != MI_NONE {
        mcp_backward_block(t, b);
        mcp_forward_block(t, b);
        b = mbb(b).next;
    }
}
