// Accessors over the generated register tables (cgt_x86_regs.jai). Ports of the MCRegisterInfo /
// TargetRegisterInfo / MCRegisterClass / TargetRegisterClass queries LLVM answers from X86GenRegisterInfo.inc
// (include/llvm/MC/MCRegisterInfo.h, include/llvm/CodeGen/TargetRegisterInfo.h, lib/CodeGen/TargetRegisterInfo.cpp).
// Registers, classes and sub-register indices are plain u32 numbers (X86.EAX, X86.GR32RegClassID, X86.sub_8bit).

x86_reg_is_physical :: (r: u32) -> bool { return r > 0 && r < X86.NUM_TARGET_REGS; }
// MCRegisterInfo::getName: the TableGen def name ("EAX").
x86_reg_name :: (r: u32) -> string { if r >= X86.NUM_TARGET_REGS return "<bad reg>"; return X86_REG_NAMES[r]; }

x86_pool :: (off: u16, n: u16) -> [] u16 #expand {
    s: [] u16 = X86_REG_POOL;
    s.data += off;
    s.count = n;
    return s;
}
// MCRegisterInfo::subregs(r) (without r), in MCSubRegIterator order.
x86_reg_subregs :: (r: u32) -> [] u16 { d := *X86_REG_DESCS[r]; return x86_pool(d.subregs_off, d.subregs_n); }
// The sub-register index of each entry of x86_reg_subregs (MCSubRegIndexIterator).
x86_reg_subreg_indices :: (r: u32) -> [] u16 { d := *X86_REG_DESCS[r]; return x86_pool(d.subidx_off, d.subidx_n); }
// MCRegisterInfo::superregs(r) (without r), in MCSuperRegIterator order.
x86_reg_superregs :: (r: u32) -> [] u16 { d := *X86_REG_DESCS[r]; return x86_pool(d.superregs_off, d.superregs_n); }
// MCRegisterInfo::regunits(r).
x86_reg_regunits :: (r: u32) -> [] u16 { d := *X86_REG_DESCS[r]; return x86_pool(d.units_off, d.units_n); }
x86_reg_is_constant :: (r: u32) -> bool { return X86_REG_DESCS[r].constant; }
x86_reg_is_artificial :: (r: u32) -> bool { return X86_REG_DESCS[r].artificial; }

// MCRegisterInfo::regsOverlap: the registers share a register unit.
x86_regs_overlap :: (a: u32, b: u32) -> bool {
    if a == b return true;
    if !x86_reg_is_physical(a) || !x86_reg_is_physical(b) return false;
    for ua: x86_reg_regunits(a) for ub: x86_reg_regunits(b) if ua == ub return true;
    return false;
}
x86_is_sub_register :: (reg: u32, sub: u32) -> bool { for x86_reg_subregs(reg) if it == sub return true; return false; }
x86_is_super_register :: (reg: u32, sup: u32) -> bool { return x86_is_sub_register(sup, reg); }
x86_is_sub_register_eq :: (reg: u32, sub: u32) -> bool { return reg == sub || x86_is_sub_register(reg, sub); }
x86_is_super_register_eq :: (reg: u32, sup: u32) -> bool { return reg == sup || x86_is_sub_register(sup, reg); }

// The registers aliasing r (sharing a register unit), r itself first (when include_self), then ascending register
// number. NOTE: the set equals MCRegAliasIterator's; its order is not LLVM's (unit roots, then their super-registers).
// The lists are computed once (x86_reg_alias_tables_init) and returned as views: don't add to the result.
x86_reg_aliases :: inline (r: u32, include_self := true) -> [..] u16 {
    if !x86_alias_off.count x86_reg_alias_tables_init();
    out: [..] u16;
    out.allocator = temp;   // (only used if a caller grows it: then it is copied into temp)
    start := x86_alias_off[r];
    out.data = x86_alias_pool.data + start;
    out.count = x86_alias_off[r + 1] - start;
    if !include_self { out.data += 1; out.count -= 1; }
    out.allocated = out.count;
    return out;
}
x86_alias_pool: [..] u16;   // per register: r, then its aliases ascending
x86_alias_off: [..] s64;    // NUM_TARGET_REGS + 1 offsets into x86_alias_pool
x86_reg_alias_tables_init :: () {
    array_resize(*x86_alias_off, X86.NUM_TARGET_REGS + 1);
    for r: 0..X86.NUM_TARGET_REGS - 1 {
        x86_alias_off[r] = x86_alias_pool.count;
        array_add(*x86_alias_pool, cast(u16) r);
        for a: 1..X86.NUM_TARGET_REGS - 1 if a != r && x86_regs_overlap(cast(u32) r, cast(u32) a) array_add(*x86_alias_pool, cast(u16) a);
    }
    x86_alias_off[X86.NUM_TARGET_REGS] = x86_alias_pool.count;
}

// MCRegisterInfo::getSubReg: the sub-register of reg at index idx, 0 when there is none.
x86_get_sub_reg :: (reg: u32, idx: u32) -> u32 {
    if !x86_reg_is_physical(reg) || idx == 0 return 0;
    subs := x86_reg_subregs(reg);
    for x86_reg_subreg_indices(reg) if it == idx return subs[it_index];
    return 0;
}
// MCRegisterInfo::getSubRegIndex: the index of sub in reg, 0 when sub is not a sub-register.
x86_get_sub_reg_index :: (reg: u32, sub: u32) -> u32 {
    idxs := x86_reg_subreg_indices(reg);
    for x86_reg_subregs(reg) if it == sub return idxs[it_index];
    return 0;
}
// MCRegisterInfo::getMatchingSuperReg: the super-register of reg in class rc whose sub-register idx is reg.
x86_get_matching_super_reg :: (reg: u32, idx: u32, rc: u32) -> u32 {
    for sr: x86_reg_superregs(reg) if x86_rc_contains(rc, sr) && reg == x86_get_sub_reg(sr, idx) return sr;
    return 0;
}

// TargetRegisterInfo::composeSubRegIndices (composeSubRegIndicesImpl: X86 has a single row).
x86_compose_sub_reg_indices :: (a: u32, b: u32) -> u32 {
    if !a return b;
    if !b return a;
    return X86_COMPOSE_SUB_REG_ROWS[b - 1];
}
// getSubRegIdxSize / getSubRegIdxOffset (bits; 0xFFFF_FFFF = unknown).
x86_sub_reg_idx_offset :: (idx: u32) -> u32 { return X86_SUB_REG_IDX_RANGES[idx * 2]; }
x86_sub_reg_idx_size :: (idx: u32) -> u32 { return X86_SUB_REG_IDX_RANGES[idx * 2 + 1]; }
x86_sub_reg_idx_name :: (idx: u32) -> string { return X86_SUB_REG_IDX_NAMES[idx]; }

// ---- register classes
x86_rc_name :: (rc: u32) -> string { return X86_REG_CLASSES[rc].name; }
// MCRegisterClass::getRegisters (the default allocation order).
x86_rc_regs :: (rc: u32) -> [] u16 {
    c := *X86_REG_CLASSES[rc];
    s: [] u16 = X86_RC_REGS;
    s.data += c.regs_off;
    s.count = c.regs_n;
    return s;
}
x86_rc_num_regs :: (rc: u32) -> u32 { return X86_REG_CLASSES[rc].regs_n; }
// (a bit per (class, register), built on first use: the classes' member lists are up to ~250 long)
x86_rc_contains :: inline (rc: u32, reg: u32) -> bool {
    if reg >= X86.NUM_TARGET_REGS return false;
    if !x86_rc_member_bits.count x86_rc_member_bits_init();
    bit := cast(s64) rc * X86.NUM_TARGET_REGS + reg;
    return (x86_rc_member_bits[bit >> 6] >> cast(u64) (bit & 63)) & 1 != 0;
}
x86_rc_member_bits: [..] u64;
x86_rc_member_bits_init :: () {
    nrc := X86_REG_CLASSES.count;
    array_resize(*x86_rc_member_bits, (nrc * X86.NUM_TARGET_REGS + 63) / 64);
    for rc: 0..nrc - 1 for x86_rc_regs(cast(u32) rc) {
        bit := cast(s64) rc * X86.NUM_TARGET_REGS + it;
        x86_rc_member_bits[bit >> 6] |= (cast(u64) 1) << cast(u64) (bit & 63);
    }
}
// TargetRegisterInfo::getRegSizeInBits / getSpillSize / getSpillAlign (bytes for the spill queries).
x86_rc_reg_size_bits :: (rc: u32) -> u32 { return X86_REG_CLASSES[rc].reg_size_bits; }
x86_rc_spill_size :: (rc: u32) -> u32 { return X86_REG_CLASSES[rc].spill_size_bits / 8; }
x86_rc_spill_align :: (rc: u32) -> u32 { return X86_REG_CLASSES[rc].spill_align_bits / 8; }
x86_rc_copy_cost :: (rc: u32) -> s32 { return X86_REG_CLASSES[rc].copy_cost; }
x86_rc_is_allocatable :: (rc: u32) -> bool { return X86_REG_CLASSES[rc].allocatable; }
// TargetRegisterClass::hasSubClassEq(b): b is a or a sub-class of a.
x86_rc_has_sub_class_eq :: (a: u32, b: u32) -> bool {
    return (X86_RC_SUB_CLASS_MASKS[X86_REG_CLASSES[a].sub_class_mask_off + b / 32] >> (b % 32)) & 1 != 0;
}
x86_rc_has_sub_class :: (a: u32, b: u32) -> bool { return a != b && x86_rc_has_sub_class_eq(a, b); }
x86_rc_has_super_class_eq :: (a: u32, b: u32) -> bool { return x86_rc_has_sub_class_eq(b, a); }
// TargetRegisterClass::superclasses() (sorted by id).
x86_rc_super_classes :: (rc: u32) -> [] u16 {
    c := *X86_REG_CLASSES[rc];
    s: [] u16 = X86_RC_SUPER_CLASSES;
    s.data += c.super_classes_off;
    s.count = c.super_classes_n;
    return s;
}
// TargetRegisterInfo::isTypeLegalForClass (legalclasstypes, MVT.Other-terminated).
x86_rc_is_type_legal :: (rc: u32, vt: MVT) -> bool {
    i := X86_REG_CLASSES[rc].vts_off;
    while X86_RC_VT_LISTS[i] != .Other { if X86_RC_VT_LISTS[i] == vt return true; i += 1; }
    return false;
}
// The first legal type of the class (*legalclasstypes_begin).
x86_rc_first_vt :: (rc: u32) -> MVT { return X86_RC_VT_LISTS[X86_REG_CLASSES[rc].vts_off]; }
// getSubClassWithSubReg(rc, idx): -1 = nullptr.
x86_rc_sub_class_with_sub_reg :: (rc: u32, idx: u32) -> s32 {
    if !idx return cast(s32) rc;
    return cast(s32) X86_RC_SUB_CLASS_WITH_SUB_REG[rc * (X86.NUM_TARGET_SUBREGS - 1) + idx - 1] - 1;
}
// getSubRegisterClass(rc, idx): -1 = nullptr.
x86_rc_sub_register_class :: (rc: u32, idx: u32) -> s32 {
    if !idx return cast(s32) rc;
    return cast(s32) X86_RC_SUB_REGISTER_CLASS[rc * (X86.NUM_TARGET_SUBREGS - 1) + idx - 1] - 1;
}
// getMinimalPhysRegClass(Reg) (X86GenRegisterInfo): -1 = nullptr.
x86_min_phys_reg_class :: (reg: u32) -> s32 {
    c := X86_MINIMAL_PHYS_REG_CLASS[reg];
    return ifx c == 0xFFFF then -1 else cast(s32) c;
}
// TargetRegisterInfo::getCommonSubClass(a, b) (firstCommonClass over the sub-class masks): -1 = none.
x86_rc_common_sub_class :: (a: u32, b: u32) -> s32 {
    if a == b return cast(s32) a;
    ma := X86_REG_CLASSES[a].sub_class_mask_off;
    mb := X86_REG_CLASSES[b].sub_class_mask_off;
    for w: 0..X86_RC_WORDS - 1 {
        common := X86_RC_SUB_CLASS_MASKS[ma + w] & X86_RC_SUB_CLASS_MASKS[mb + w];
        if common {
            k: u32 = 0;
            while !((common >> k) & 1) k += 1;
            return cast(s32) (w * 32 + k);
        }
    }
    return -1;
}

// A register mask bit test (MachineOperand::clobbersPhysReg: a clear bit = clobbered).
reg_mask_preserves :: (mask: [] u32, reg: u32) -> bool { return (mask[reg / 32] >> (reg % 32)) & 1 != 0; }
