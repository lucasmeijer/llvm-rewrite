// RegisterCoalescer: port of llvm/lib/CodeGen/RegisterCoalescer.cpp (+ RegisterCoalescer.h), and the
// TargetRegisterInfo class queries it needs (getMatchingSuperRegClass, getCommonSuperRegClass from
// TargetRegisterInfo.cpp, SuperRegClassIterator).

// ---------------------------------------------------------------- TargetRegisterInfo helpers
// SuperRegClassIterator(RC, TRI, IncludeSelf): (sub-register index, offset of its class mask in X86_RC_SUB_CLASS_MASKS)
Rc_Super_Entry :: struct { sub_reg: u32; mask_off: u32; }
trc_super_reg_classes :: (rc: u32, include_self: bool) -> [..] Rc_Super_Entry {
    out: [..] Rc_Super_Entry; out.allocator = temp;
    mask_off := cast(u32) X86_REG_CLASSES[rc].sub_class_mask_off;
    idx := cast(u32) X86_REG_CLASSES[rc].super_reg_idx_off;
    if include_self array_add(*out, .{0, mask_off});
    while true {
        mask_off += X86_RC_WORDS;
        s := cast(u32) X86_RC_SUPER_REG_IDX_SEQS[idx];
        idx += 1;
        if !s break;
        array_add(*out, .{s, mask_off});
    }
    return out;
}
// firstCommonClass(A, B): -1 = nullptr
trc_first_common_class :: (a_off: u32, b_off: u32) -> s32 {
    for w: 0..X86_RC_WORDS-1 {
        common := X86_RC_SUB_CLASS_MASKS[a_off + cast(u32) w] & X86_RC_SUB_CLASS_MASKS[b_off + cast(u32) w];
        if common {
            k: u32 = 0;
            while !((common >> k) & 1) k += 1;
            return cast(s32) (w * 32 + k);
        }
    }
    return -1;
}
// getMatchingSuperRegClass(A, B, Idx): -1 = nullptr
trc_get_matching_super_reg_class :: (a: u32, b: u32, idx: u32) -> s32 {
    for e: trc_super_reg_classes(b, false)
        if e.sub_reg == idx return trc_first_common_class(e.mask_off, X86_REG_CLASSES[a].sub_class_mask_off);
    return -1;
}
// getCommonSuperRegClass(RCA, SubA, RCB, SubB, PreA, PreB): -1 = nullptr
trc_get_common_super_reg_class :: (rca_in: u32, suba_in: u32, rcb_in: u32, subb_in: u32) -> s32, pre_a: u32, pre_b: u32 {
    rca := rca_in; suba := suba_in; rcb := rcb_in; subb := subb_in;
    best: s32 = -1;
    pre_a, pre_b: u32;
    swapped := false;
    if x86_rc_reg_size_bits(rca) < x86_rc_reg_size_bits(rcb) {
        t := rca; rca = rcb; rcb = t;
        t = suba; suba = subb; subb = t;
        swapped = true;
    }
    min_size := x86_rc_reg_size_bits(rca);
    best_pa, best_pb: u32;
    for ia: trc_super_reg_classes(rca, true) {
        final_a := x86_compose_sub_reg_indices(ia.sub_reg, suba);
        for ib: trc_super_reg_classes(rcb, true) {
            rc := trc_first_common_class(ia.mask_off, ib.mask_off);
            if rc < 0 || x86_rc_reg_size_bits(cast(u32) rc) < min_size continue;
            final_b := x86_compose_sub_reg_indices(ib.sub_reg, subb);
            if final_a != final_b continue;
            if best >= 0 && x86_rc_reg_size_bits(cast(u32) rc) >= x86_rc_reg_size_bits(cast(u32) best) continue;
            best = rc;
            best_pa = ia.sub_reg; best_pb = ib.sub_reg;
            if x86_rc_reg_size_bits(cast(u32) best) == min_size break ia;
        }
    }
    if swapped return best, best_pb, best_pa;
    return best, best_pa, best_pb;
}

// ---------------------------------------------------------------- CoalescerPair
Coalescer_Pair :: struct {
    dst_reg: Mreg;
    src_reg: Mreg;
    dst_idx: u32;
    src_idx: u32;
    partial: bool;
    cross_class: bool;
    flipped: bool;
    new_rc: s32 = -1;    // -1 = nullptr (isPhys)
}

// CoalescerPair(VirtReg, PhysReg, TRI)
cp_set_regs :: (cp: *Coalescer_Pair, vreg: Mreg, phys: Mreg) {
    cp.* = .{};
    cp.dst_reg = phys;
    cp.src_reg = vreg;
}
cp_is_phys :: inline (cp: *Coalescer_Pair) -> bool { return cp.new_rc < 0; }

// isMoveInstr
rc_is_move_instr :: (m: Mi) -> bool, src: Mreg, dst: Mreg, src_sub: u32, dst_sub: u32 {
    opc := mi(m).opcode;
    if opc == X86.COPY {
        return true, ra_mo_reg(ra_op(m, 1)), ra_mo_reg(ra_op(m, 0)), ra_mo_subreg(ra_op(m, 1)), ra_mo_subreg(ra_op(m, 0));
    }
    if opc == X86.SUBREG_TO_REG {
        dsub := x86_compose_sub_reg_indices(ra_mo_subreg(ra_op(m, 0)), cast(u32) ra_mo_imm(ra_op(m, 2)));
        return true, ra_mo_reg(ra_op(m, 1)), ra_mo_reg(ra_op(m, 0)), ra_mo_subreg(ra_op(m, 1)), dsub;
    }
    return false, 0, 0, 0, 0;
}

cp_set_registers :: (cp: *Coalescer_Pair, m: Mi) -> bool {
    cp.src_reg = 0; cp.dst_reg = 0;
    cp.src_idx = 0; cp.dst_idx = 0;
    cp.new_rc = -1;
    cp.flipped = false; cp.cross_class = false;
    ok, src, dst, src_sub, dst_sub := rc_is_move_instr(m);
    if !ok return false;
    cp.partial = src_sub != 0 || dst_sub != 0;
    if ra_is_physical(src) {
        if ra_is_physical(dst) return false;
        t := src; src = dst; dst = t;
        u := src_sub; src_sub = dst_sub; dst_sub = u;
        cp.flipped = true;
    }
    src_rc := mri_reg_class(src);
    if ra_is_physical(dst) {
        if dst_sub {
            dst = x86_get_sub_reg(dst, dst_sub);
            if !dst return false;
            dst_sub = 0;
        }
        if src_sub {
            dst = x86_get_matching_super_reg(dst, src_sub, src_rc);
            if !dst return false;
        } else if !x86_rc_contains(src_rc, dst) {
            return false;
        }
    } else {
        dst_rc := mri_reg_class(dst);
        if src_sub && dst_sub {
            if src == dst && src_sub != dst_sub return false;
            rc, pa, pb := trc_get_common_super_reg_class(src_rc, src_sub, dst_rc, dst_sub);
            cp.new_rc = rc; cp.src_idx = pa; cp.dst_idx = pb;
            if rc < 0 return false;
        } else if dst_sub {
            cp.src_idx = dst_sub;
            cp.new_rc = trc_get_matching_super_reg_class(dst_rc, src_rc, dst_sub);
        } else if src_sub {
            cp.dst_idx = src_sub;
            cp.new_rc = trc_get_matching_super_reg_class(src_rc, dst_rc, src_sub);
        } else {
            cp.new_rc = x86_rc_common_sub_class(dst_rc, src_rc);
        }
        if cp.new_rc < 0 return false;
        if cp.dst_idx && !cp.src_idx {
            t := src; src = dst; dst = t;
            u := cp.src_idx; cp.src_idx = cp.dst_idx; cp.dst_idx = u;
            cp.flipped = !cp.flipped;
        }
        cp.cross_class = cast(u32) cp.new_rc != dst_rc || cast(u32) cp.new_rc != src_rc;
    }
    cp.src_reg = src;
    cp.dst_reg = dst;
    return true;
}

cp_flip :: (cp: *Coalescer_Pair) -> bool {
    if ra_is_physical(cp.dst_reg) return false;
    t := cp.src_reg; cp.src_reg = cp.dst_reg; cp.dst_reg = t;
    u := cp.src_idx; cp.src_idx = cp.dst_idx; cp.dst_idx = u;
    cp.flipped = !cp.flipped;
    return true;
}

cp_is_coalescable :: (cp: *Coalescer_Pair, m: Mi) -> bool {
    if m == MI_NONE return false;
    ok, src, dst, src_sub, dst_sub := rc_is_move_instr(m);
    if !ok return false;
    if dst == cp.src_reg {
        t := src; src = dst; dst = t;
        u := src_sub; src_sub = dst_sub; dst_sub = u;
    } else if src != cp.src_reg {
        return false;
    }
    if ra_is_physical(cp.dst_reg) {
        if !ra_is_physical(dst) return false;
        if dst_sub dst = x86_get_sub_reg(dst, dst_sub);
        if !src_sub return cp.dst_reg == dst;
        return x86_get_sub_reg(cp.dst_reg, src_sub) == dst;
    }
    if cp.dst_reg != dst return false;
    return x86_compose_sub_reg_indices(cp.src_idx, src_sub) == x86_compose_sub_reg_indices(cp.dst_idx, dst_sub);
}

// LiveRange::overlaps(Other, CoalescerPair, SlotIndexes)
lr_overlaps_cp :: (lr: *Live_Range, other: *Live_Range, cp: *Coalescer_Pair) -> bool {
    if lr_empty(other) return false;
    a := lr; b := other;
    i := lr_find(a, lr_begin_index(other));
    ie := a.segments.count;
    if i == ie return false;
    j := lr_find(b, a.segments[i].start);
    je := b.segments.count;
    if j == je return false;
    while true {
        if si_lt(b.segments[j].start, a.segments[i].end) {
            def := si_max(a.segments[i].start, b.segments[j].start);
            if si_is_block(def) || !cp_is_coalescable(cp, sl_get_instruction_from_index(def)) return true;
        }
        if si_gt(b.segments[j].end, a.segments[i].end) {
            t := i; i = j; j = t;
            t = ie; ie = je; je = t;
            tr := a; a = b; b = tr;
        }
        while true {
            j += 1;
            if j == je return false;
            if !si_le(b.segments[j].end, a.segments[i].start) break;
        }
    }
    return false;
}
