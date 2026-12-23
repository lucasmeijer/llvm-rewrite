// X86InstrInfo hooks used by the -O0 machine passes and the post-RA pseudo expansion:
//   llvm/lib/Target/X86/X86InstrInfo.cpp: copyPhysReg (+ CopyToFromAsymmetricReg), getLoadStoreRegOpcode,
//     storeRegToStackSlot, loadRegFromStackSlot, expandPostRAPseudo (the baseline-subtarget cases)
//   llvm/lib/CodeGen/ExpandPostRAPseudos.cpp (ExpandPostRA::run, LowerSubregToReg) + TargetInstrInfo::lowerCopy
//   llvm/lib/Target/X86/X86ExpandPseudo.cpp (X86ExpandPseudoImpl::expandMI: RET, EH_RETURN64)
// Subtarget: x86-64 with SSE2, no AVX / AVX-512 / APX / AMX (the target-features of tests/e2e). Opcodes for features
// we don't have fail loudly.

ra_is_hreg :: (r: u32) -> bool { return r == X86.AH || r == X86.BH || r == X86.CH || r == X86.DH; }

// X86InstrInfo::copyPhysReg (baseline subtarget). `before` = MI_NONE appends.
x86_copy_phys_reg :: (b: Mbb, before: Mi, dst: u32, src: u32, kill_src: bool) -> Mi {
    opc: u32 = 0;
    both :: (rc: u32, a: u32, b: u32) -> bool { return x86_rc_contains(rc, a) && x86_rc_contains(rc, b); }
    if both(X86.GR64RegClassID, dst, src) opc = X86.MOV64rr;
    else if both(X86.GR32RegClassID, dst, src) opc = X86.MOV32rr;
    else if both(X86.GR16RegClassID, dst, src) opc = X86.MOV16rr;
    else if both(X86.GR8RegClassID, dst, src) {
        if ra_is_hreg(dst) || ra_is_hreg(src) opc = X86.MOV8rr_NOREX;
        else opc = X86.MOV8rr;
    } else if both(X86.VR64RegClassID, dst, src) opc = X86.MMX_MOVQ64rr;
    else if both(X86.VR128XRegClassID, dst, src) {
        if both(X86.VR128RegClassID, dst, src) opc = X86.MOVAPSrr;
        else ra_fatal("unsupported: copy of an AVX-512 register");
    } else if both(X86.VR256XRegClassID, dst, src) || both(X86.VR512RegClassID, dst, src) || both(X86.VK16RegClassID, dst, src) {
        ra_fatal("unsupported: copy of an AVX / AVX-512 register");
    }
    if !opc {
        // CopyToFromAsymmetricReg (no AVX, no mask registers)
        if x86_rc_contains(X86.GR64RegClassID, dst) {
            if x86_rc_contains(X86.VR128XRegClassID, src) opc = X86.MOVPQIto64rr;
            else if x86_rc_contains(X86.VR64RegClassID, src) opc = X86.MMX_MOVD64from64rr;
        } else if x86_rc_contains(X86.GR64RegClassID, src) {
            if x86_rc_contains(X86.VR128XRegClassID, dst) opc = X86.MOV64toPQIrr;
            else if x86_rc_contains(X86.VR64RegClassID, dst) opc = X86.MMX_MOVD64to64rr;
        }
        if !opc {
            if x86_rc_contains(X86.GR32RegClassID, dst) && x86_rc_contains(X86.VR128XRegClassID, src) opc = X86.MOVPDI2DIrr;
            else if x86_rc_contains(X86.VR128XRegClassID, dst) && x86_rc_contains(X86.GR32RegClassID, src) opc = X86.MOVDI2PDIrr;
        }
    }
    if opc {
        i := ra_build_mi(b, before, opc);
        ra_add_reg(i, dst, RA_DEFINE);
        ra_add_reg(i, src, ifx kill_src then RA_KILL else 0);
        ra_add_implicit_defs_uses(i);
        return i;
    }
    if src == X86.EFLAGS || dst == X86.EFLAGS ra_fatal("Unable to copy EFLAGS physical register!");
    ra_fatal(tprint("Cannot emit physreg copy instruction (% -> %)", x86_reg_name(src), x86_reg_name(dst)));
    return MI_NONE;
}

// getLoadStoreRegOpcode (no AVX / AVX-512 / BWI / EGPR / AMX / FP16)
ra_load_store_reg_opcode :: (reg: u32, rc: u32, aligned: bool, load: bool) -> u32 {
    sub :: (rc: u32, cls: u32) -> bool { return x86_rc_has_sub_class_eq(cls, rc); }
    size := x86_rc_spill_size(rc);
    if size == {
        case 1;
            if ra_is_hreg(reg) || sub(rc, X86.GR8_ABCD_HRegClassID) return ra_sel(load, X86.MOV8rm_NOREX, X86.MOV8mr_NOREX);
            return ra_sel(load, X86.MOV8rm, X86.MOV8mr);
        case 2;
            if sub(rc, X86.GR16RegClassID) return ra_sel(load, X86.MOV16rm, X86.MOV16mr);
        case 4;
            if sub(rc, X86.GR32RegClassID) return ra_sel(load, X86.MOV32rm, X86.MOV32mr);
            if sub(rc, X86.FR32XRegClassID) return ra_sel(load, X86.MOVSSrm_alt, X86.MOVSSmr);
            if sub(rc, X86.RFP32RegClassID) return ra_sel(load, X86.LD_Fp32m, X86.ST_Fp32m);
            if sub(rc, X86.FR16RegClassID) || sub(rc, X86.FR16XRegClassID) return ra_sel(load, X86.MOVSHPrm, X86.MOVSHPmr);   // getLoadStoreOpcodeForFP16 (no FP16)
        case 8;
            if sub(rc, X86.GR64RegClassID) return ra_sel(load, X86.MOV64rm, X86.MOV64mr);
            if sub(rc, X86.FR64XRegClassID) return ra_sel(load, X86.MOVSDrm_alt, X86.MOVSDmr);
            if sub(rc, X86.VR64RegClassID) return ra_sel(load, X86.MMX_MOVQ64rm, X86.MMX_MOVQ64mr);
            if sub(rc, X86.RFP64RegClassID) return ra_sel(load, X86.LD_Fp64m, X86.ST_Fp64m);
        case 10;
            if sub(rc, X86.RFP80RegClassID) return ra_sel(load, X86.LD_Fp80m, X86.ST_FpP80m);
        case 16;
            if sub(rc, X86.VR128XRegClassID) {
                if aligned return ra_sel(load, X86.MOVAPSrm, X86.MOVAPSmr);
                return ra_sel(load, X86.MOVUPSrm, X86.MOVUPSmr);
            }
    }
    ra_fatal(tprint("unsupported: spill of register class %", x86_rc_name(rc)));
    return 0;
}

// addFrameReference(MIB, FI): FI, scale 1, no index, displacement 0, no segment + a fixed-stack memory operand
ra_add_frame_reference :: (i: Mi, fi: s32) {
    mi_add_fi(i, fi);
    ra_add_imm(i, 1);
    ra_add_reg(i, 0, 0);
    ra_add_imm(i, 0);
    ra_add_reg(i, 0, 0);
    opc := ra_mi_opcode(i);
    mmo: Mach_Mem_Operand;
    if mcid_has(opc, MCID.MayLoad) mmo.flags |= MMO_LOAD;
    if mcid_has(opc, MCID.MayStore) mmo.flags |= MMO_STORE;
    mmo.ptr_kind = .FIXED_STACK;
    mmo.ptr_fi = fi;
    o := mfi_object(fi);
    mmo.mem_ty = llt_scalar(cast(u32) (o.size * 8));
    mmo.base_align_log2 = o.align_log2;
    mi_add_mem_operand(i, mmo);
}

ra_spill_is_aligned :: (rc: u32, fi: s32) -> bool {
    alignment := max(x86_rc_spill_size(rc), 16);
    // getStackAlign() (16) >= Alignment, or canRealignStack && !isFixedObjectIndex
    return RA_STACK_ALIGN >= alignment || !mfi_is_fixed(fi);
}

// X86InstrInfo::storeRegToStackSlot; `before` = MI_NONE appends
x86_store_reg_to_stack_slot :: (b: Mbb, before: Mi, src: u32, kill: bool, fi: s32, rc: u32, flags: u32 = 0) -> Mi {
    opc := ra_load_store_reg_opcode(src, rc, ra_spill_is_aligned(rc, fi), false);
    i := ra_build_mi(b, before, opc);
    ra_add_frame_reference(i, fi);
    ra_add_reg(i, src, ifx kill then RA_KILL else 0);
    ra_add_implicit_defs_uses(i);
    if flags ra_mi_set_flag(i, flags);
    return i;
}

x86_load_reg_from_stack_slot :: (b: Mbb, before: Mi, dst: u32, fi: s32, rc: u32, flags: u32 = 0) -> Mi {
    opc := ra_load_store_reg_opcode(dst, rc, ra_spill_is_aligned(rc, fi), true);
    i := ra_build_mi(b, before, opc);
    ra_add_reg(i, dst, RA_DEFINE);
    ra_add_frame_reference(i, fi);
    ra_add_implicit_defs_uses(i);
    if flags ra_mi_set_flag(i, flags);
    return i;
}

// ---------------------------------------------------------------- X86InstrInfo::expandPostRAPseudo
// Expand2AddrUndef: `mi` becomes `opc dst, undef dst, undef dst`
ra_expand_2addr_undef :: (i: Mi, opc: u32) -> bool {
    reg := ra_mo_reg(ra_op(i, 0));
    ra_mi_set_opcode(i, opc);
    ra_add_reg(i, reg, RA_UNDEF);
    ra_add_reg(i, reg, RA_UNDEF);
    return true;
}

ra_x86_expand_post_ra_pseudo :: (i: Mi) -> bool {
    opc := ra_mi_opcode(i);
    if opc == {
        case X86.MOV32r0; return ra_expand_2addr_undef(i, X86.XOR32rr);
        case X86.MOV32r1; #through;
        case X86.MOV32r_1;
            reg := ra_mo_reg(ra_op(i, 0));
            x := ra_build_mi(ra_mi_parent(i), i, X86.XOR32rr);
            ra_add_reg(x, reg, RA_DEFINE);
            ra_add_reg(x, reg, RA_UNDEF);
            ra_add_reg(x, reg, RA_UNDEF);
            ra_add_implicit_defs_uses(x);
            ra_mi_set_opcode(i, ra_sel(opc == X86.MOV32r_1, X86.DEC32r, X86.INC32r));
            ra_add_reg(i, reg, 0);
            return true;
        case X86.MOV32ImmSExti8; #through;
        case X86.MOV64ImmSExti8;
            if mfn.x86.uses_red_zone {
                ra_mi_set_opcode(i, ra_sel(opc == X86.MOV32ImmSExti8, X86.MOV32ri, X86.MOV64ri));
                return true;
            }
            ra_fatal("unsupported: MOV*ImmSExti8 without a red zone");
        case X86.SETB_C32r; return ra_expand_2addr_undef(i, X86.SBB32rr);
        case X86.SETB_C64r; return ra_expand_2addr_undef(i, X86.SBB64rr);
        case X86.MMX_SET0; return ra_expand_2addr_undef(i, X86.MMX_PXORrr);
        case X86.V_SET0; #through;
        case X86.FsFLD0SS; #through;
        case X86.FsFLD0SD; #through;
        case X86.FsFLD0SH; #through;
        case X86.FsFLD0F128; return ra_expand_2addr_undef(i, X86.XORPSrr);
        case X86.V_SETALLONES; return ra_expand_2addr_undef(i, X86.PCMPEQDrr);
        case X86.MOV32ri64;
            reg := ra_mo_reg(ra_op(i, 0));
            ra_mi_set_opcode(i, X86.MOV32ri);
            ra_mo_set_reg(ra_op(i, 0), x86_get_sub_reg(reg, X86.sub_32bit));
            ra_add_reg(i, reg, MO_DEF | MO_IMPLICIT);
            return true;
        case X86.ADD8rr_DB; ra_mi_set_opcode(i, X86.OR8rr);
        case X86.ADD16rr_DB; ra_mi_set_opcode(i, X86.OR16rr);
        case X86.ADD32rr_DB; ra_mi_set_opcode(i, X86.OR32rr);
        case X86.ADD64rr_DB; ra_mi_set_opcode(i, X86.OR64rr);
        case X86.ADD8ri_DB; ra_mi_set_opcode(i, X86.OR8ri);
        case X86.ADD16ri_DB; ra_mi_set_opcode(i, X86.OR16ri);
        case X86.ADD32ri_DB; ra_mi_set_opcode(i, X86.OR32ri);
        case X86.ADD64ri32_DB; ra_mi_set_opcode(i, X86.OR64ri32);
        case X86.RDFLAGS64; #through;
        case X86.WRFLAGS64; #through;
        case X86.XOR64_FP; #through;
        case X86.XOR32_FP; #through;
        case X86.MOVSHPrm; ra_mi_set_opcode(i, X86.MOVSSrm);   // expandMOVSHP (no AVX: xmm0-15 only)
        case X86.MOVSHPmr; ra_mi_set_opcode(i, X86.MOVSSmr);
        case X86.AVX_SET0; #through;
        case X86.AVX1_SETALLONES; #through;
        case X86.AVX2_SETALLONES;
            ra_fatal(tprint("unsupported: post-RA pseudo %", x86_opcode_name(opc)));
    }
    return false;
}

// MachineInstr::allDefsAreDead
ra_all_defs_are_dead :: (i: Mi) -> bool {
    if ra_nops(i) for k: 0..ra_nops(i)-1 {
        o := ra_op(i, k);
        if !ra_mo_is_reg(o) || !ra_mo_is_def(o) continue;
        if !ra_mo_is_dead(o) return false;
    }
    return true;
}

// TargetInstrInfo::lowerCopy
ra_lower_copy :: (i: Mi) {
    if ra_all_defs_are_dead(i) { ra_mi_set_opcode(i, X86.KILL); return; }
    dst := ra_op(i, 0); src := ra_op(i, 1);
    if ra_mo_reg(src) == ra_mo_reg(dst) || ra_mo_is_undef(src) {
        if ra_mo_is_undef(src) || ra_nops(i) > 2 { ra_mi_set_opcode(i, X86.KILL); return; }
        ra_mi_erase(i);
        return;
    }
    c := x86_copy_phys_reg(ra_mi_parent(i), i, ra_mo_reg(dst), ra_mo_reg(src), ra_mo_is_kill(src));
    if ra_nops(i) > 2 {
        // transferImplicitOperands
        dst_reg := ra_mo_reg(dst);
        for k: 2..ra_nops(i)-1 {
            o := ra_op(i, k);
            if !ra_mo_is_reg(o) || !ra_mo_is_implicit(o) continue;
            n := ra_add_copy_of_operand(c, o);
            if ra_mo_is_kill(n) && x86_regs_overlap(dst_reg, ra_mo_reg(n)) ra_mo_set_kill(n, false);
        }
    }
    ra_mi_erase(i);
}

// ExpandPostRA::LowerSubregToReg
ra_lower_subreg_to_reg :: (i: Mi) {
    dst := ra_mo_reg(ra_op(i, 0));
    ins := ra_mo_reg(ra_op(i, 1));
    sub := cast(u32) ra_mo_imm(ra_op(i, 2));
    dst_sub := x86_get_sub_reg(dst, sub);
    if ra_all_defs_are_dead(i) || dst_sub == ins {
        ra_mi_set_opcode(i, X86.KILL);
        ra_mi_remove_operand(i, 2);
        return;
    }
    c := x86_copy_phys_reg(ra_mi_parent(i), i, dst_sub, ins, ra_mo_is_kill(ra_op(i, 1)));
    ra_mi_add_register_defined(c, dst);
    ra_mi_erase(i);
}

ra_expand_post_ra_pseudos_run :: () {
    b := ra_mf_first_block();
    while b != MBB_NONE {
        i := ra_mbb_first(b);
        while i != MI_NONE {
            nxt := ra_mi_next(i);
            opc := ra_mi_opcode(i);
            if mcid_has(opc, MCID.Pseudo) {
                if !ra_x86_expand_post_ra_pseudo(i) {
                    if opc == {
                        case X86.SUBREG_TO_REG; ra_lower_subreg_to_reg(i);
                        case X86.COPY; ra_lower_copy(i);
                        case X86.INSERT_SUBREG; #through;
                        case X86.EXTRACT_SUBREG; ra_fatal("Sub-register pseudos should have been eliminated.");
                    }
                }
            }
            i = nxt;
        }
        b = ra_mbb_next(b);
    }
}

// ---------------------------------------------------------------- X86ExpandPseudo
ra_x86_expand_pseudo_run :: () {
    entry := ra_mf_first_block();
    i := ra_mbb_first(entry);
    while i != MI_NONE {
        if ra_mi_opcode(i) == X86.VASTART_SAVE_XMM_REGS { ra_expand_vastart_save_xmm_regs(entry, i); break; }
        i = ra_mi_next(i);
    }
    b := entry;
    while b != MBB_NONE {
        i = ra_mbb_first(b);
        while i != MI_NONE {
            nxt := ra_mi_next(i);
            opc := ra_mi_opcode(i);
            if opc == {
                case X86.RET;
                    adj := ra_mo_imm(ra_op(i, 0));
                    r: Mi;
                    if adj == 0 r = ra_build_mi(b, i, X86.RET64);
                    else if adj < 0x10000 { r = ra_build_mi(b, i, X86.RETI64); ra_add_imm(r, adj); }
                    else ra_fatal("shouldn't need to do this for x86_64 targets!");
                    for k: 1..ra_nops(i)-1 ra_add_copy_of_operand(r, ra_op(i, k));
                    ra_mi_erase(i);
                case X86.EH_RETURN64;
                    m := ra_build_mi(b, i, X86.MOV64rr);
                    ra_add_reg(m, X86.RSP, RA_DEFINE);
                    ra_add_reg(m, ra_mo_reg(ra_op(i, 0)), 0);
                case X86.TCRETURNdi64; #through;
                case X86.TCRETURNdi64cc; #through;
                case X86.TCRETURNri64; #through;
                case X86.TCRETURNmi64;
                    ra_expand_tcreturn(b, i, opc);
                case X86.TCRETURNri64_ImpCall; #through;
                case X86.IRET; #through;
                case X86.LCMPXCHG16B_SAVE_RBX; #through;
                case X86.MWAITX_SAVE_RBX; #through;
                case X86.CALL64pcrel32_RVMARKER; #through;
                case X86.CALL64r_RVMARKER; #through;
                case X86.CALL64m_RVMARKER; #through;
                case X86.CALL64r_ImpCall;
                    ra_fatal(tprint("unsupported: X86ExpandPseudo of %", x86_opcode_name(opc)));
            }
            i = nxt;
        }
        b = ra_mbb_next(b);
    }
}

// X86ExpandPseudo::expandMI for TCRETURNdi64 / TCRETURNri64 / TCRETURNmi64: the tail jump (stack adjustment only for
// guaranteed TCO, which is not supported, so the offset is always 0 here)
ra_expand_tcreturn :: (b: Mbb, i: Mi, opc: u32) {
    is_mem := opc == X86.TCRETURNmi64;
    jump_target := ra_op(i, 0);
    stack_adj := ra_mo_imm(ra_op(i, cast(u32) ifx is_mem then 5 else 1));
    offset := stack_adj - mfn.x86.tc_return_addr_delta;
    if offset != 0 ra_fatal("unsupported: tail call with a stack adjustment (guaranteed TCO)");
    nm: Mi;
    if opc == X86.TCRETURNdi64 || opc == X86.TCRETURNdi64cc {
        nm = mc_build_before(b, i, ifx opc == X86.TCRETURNdi64cc then cast(u32) X86.TAILJMPd64_CC else X86.TAILJMPd64, mfn.instrs[i].debug_loc);
        ra_add_copy_of_operand(nm, jump_target);   // global address or external symbol, offset and target flags
        if opc == X86.TCRETURNdi64cc ra_add_imm(nm, ra_mo_imm(ra_op(i, 2)));   // the condition code
    } else if is_mem {
        nm = mc_build_before(b, i, X86.TAILJMPm64, mfn.instrs[i].debug_loc);
        for k: 0..4 ra_add_copy_of_operand(nm, ra_op(i, cast(u32) k));
    } else {
        ra_mo_set_kill(jump_target, true);
        nm = mc_build_before(b, i, X86.TAILJMPr64, mfn.instrs[i].debug_loc);
        ra_add_copy_of_operand(nm, jump_target);
    }
    // MachineInstr::copyImplicitOps: implicit register operands and register masks beyond the declared operands
    for k: mcid_num_operands(opc)..ra_nops(i) - 1 {
        o := ra_op(i, k);
        if (ra_mo_is_reg(o) && ra_mo_is_implicit(o)) || ra_mo_is_regmask(o) ra_add_copy_of_operand(nm, o);
    }
    ra_mi_erase(i);
}

// ---------------------------------------------------------------- LivePhysRegs
// llvm/lib/CodeGen/LivePhysRegs.cpp over a SparseSet (erase moves the last element into the hole, so the iteration
// order matches LLVM's and with it the order of the live-ins addLiveIns adds)
Ra_Live_Phys :: struct {
    dense: [..] u16;
    sparse: [..] u32;    // reg -> index in dense; valid only when it is < dense.count and dense[index] == reg
}
// SparseSet::setUniverse: like LLVM's SparseSet, membership is validated through the dense array, so the sparse
// array needs no initial fill (it is never read without that check)
ra_lpr_init :: (l: *Ra_Live_Phys) {
    l.dense.allocator = temp; l.sparse.allocator = temp;
    array_reserve(*l.sparse, X86.NUM_TARGET_REGS);
    l.sparse.count = X86.NUM_TARGET_REGS;
}
ra_lpr_contains :: inline (l: *Ra_Live_Phys, r: u32) -> bool {
    p := l.sparse[r];
    return p < cast(u32) l.dense.count && l.dense[p] == cast(u16) r;
}
ra_lpr_insert :: (l: *Ra_Live_Phys, r: u32) {
    if ra_lpr_contains(l, r) return;
    l.sparse[r] = cast(u32) l.dense.count;
    array_add(*l.dense, cast(u16) r);
}
ra_lpr_erase :: (l: *Ra_Live_Phys, r: u32) {
    if !ra_lpr_contains(l, r) return;
    p := l.sparse[r];
    last := l.dense[l.dense.count - 1];
    l.dense[p] = last;
    l.sparse[last] = p;
    l.dense.count -= 1;
}
// addReg: subregs_inclusive
ra_lpr_add_reg :: (l: *Ra_Live_Phys, r: u32) {
    ra_lpr_insert(l, r);
    for x86_reg_subregs(r) ra_lpr_insert(l, it);
}
// removeReg: MCRegAliasIterator(Reg, TRI, IncludeSelf = true) — LLVM's cached alias list is ascending with Reg
// itself last; the erase order decides the SparseSet's dense order (and so the order addLiveIns adds live-ins)
ra_lpr_remove_reg :: (l: *Ra_Live_Phys, r: u32) {
    for x86_reg_aliases(r, include_self = false) ra_lpr_erase(l, it);
    ra_lpr_erase(l, r);
}
// addLiveIns(MBB): addPristines + addBlockLiveIns
ra_lpr_add_live_ins :: (l: *Ra_Live_Phys, b: Mbb) {
    if mfn.frame.csi_valid && l.dense.count == 0 {
        for ra_callee_saved_regs() if it ra_lpr_add_reg(l, it);
        for mfn.frame.csi ra_lpr_remove_reg(l, it.reg);
    } else if mfn.frame.csi_valid {
        ra_fatal("unsupported: LivePhysRegs::addPristines on a non-empty set");
    }
    for mfn.blocks[b].live_ins {
        if it.lane_mask != 0xFFFF_FFFF_FFFF_FFFF ra_fatal("unsupported: partial live-in lane masks");
        ra_lpr_add_reg(l, it.reg);
    }
}
// stepForward; `clobbers` persists across calls like the caller's SmallVector in LLVM
ra_lpr_step_forward :: (l: *Ra_Live_Phys, i: Mi, clobbers: *[..] Mo) {
    if ra_nops(i) for k: 0..ra_nops(i)-1 {
        o := ra_op(i, k);
        if ra_mo_is_reg(o) {
            if ra_mo_flag(o, MO_DEBUG) continue;
            r := ra_mo_reg(o);
            if !ra_is_physical(r) continue;
            if ra_mo_is_def(o) array_add(clobbers, o);
            else if ra_mo_is_kill(o) ra_lpr_remove_reg(l, r);
        } else if ra_mo_is_regmask(o) {
            array_add(clobbers, o);
        }
    }
    for o: clobbers.* {
        if ra_mo_is_reg(o) {
            if ra_mo_is_dead(o) continue;
            ra_lpr_add_reg(l, ra_mo_reg(o));
        }
        // a regmask entry pairs with register 0, which no mask clobbers: addReg(0) is a no-op for us
    }
}
// llvm::addLiveIns(MBB, LiveRegs)
ra_add_live_ins_from :: (b: Mbb, l: *Ra_Live_Phys, reserved: [] bool) {
    for r: l.dense {
        if reserved[r] continue;
        skip := false;
        for s: x86_reg_superregs(r) if ra_lpr_contains(l, s) && !reserved[s] { skip = true; break; }
        if skip continue;
        mbb_add_live_in(b, r);
    }
}

// X86ExpandPseudoImpl::expandVastartSaveXmmRegs
ra_expand_vastart_save_xmm_regs :: (entry: Mbb, pseudo: Mi) {
    count_reg := ra_mo_reg(ra_op(pseudo, 0));
    live: Ra_Live_Phys; ra_lpr_init(*live);
    clobbers: [..] Mo; clobbers.allocator = temp;
    ra_lpr_add_live_ins(*live, entry);
    i := ra_mbb_first(entry);
    while i != pseudo { ra_lpr_step_forward(*live, i, *clobbers); i = ra_mi_next(i); }
    llvm_blk := mfn.blocks[entry].ir_block;
    after_entry := ra_mbb_next(entry);
    guarded := mbb_create(llvm_blk);
    mf_insert_block(after_entry, guarded);
    tail := mbb_create(llvm_blk);
    mf_insert_block(after_entry, tail);
    // splice everything after the pseudo into the tail block
    i = ra_mi_next(pseudo);
    while i != MI_NONE { n := ra_mi_next(i); mi_move_before(i, tail, MI_NONE); i = n; }
    // transferSuccessorsAndUpdatePHIs (no PHIs after register allocation)
    while mfn.blocks[entry].succs.count {
        s := mfn.blocks[entry].succs[0];
        mbb_add_successor_from(tail, s, entry);
        mbb_remove_successor(entry, s);
    }
    mbb_normalize_succ_probs(tail);
    frame_offset := ra_mo_imm(ra_op(pseudo, 4));
    var_args_regs_offset := ra_mo_imm(ra_op(pseudo, 6));
    reg_idx: s64 = 0;
    opnd := 7;
    while opnd < cast(s64) ra_nops(pseudo) - 1 {
        m := ra_build_mi(guarded, MI_NONE, X86.MOVAPSmr);
        for k: 0..4 {
            if k == 3 ra_add_imm(m, frame_offset + var_args_regs_offset + reg_idx * 16);
            else ra_add_copy_of_operand(m, ra_op(pseudo, cast(u32) (k + 1)));
        }
        ra_add_reg(m, ra_mo_reg(ra_op(pseudo, cast(u32) opnd)), 0);
        opnd += 1; reg_idx += 1;
    }
    mbb_add_successor(entry, guarded);
    mbb_add_successor(guarded, tail);
    // not Win64: test the count register and skip the saves when it is zero
    t := ra_build_mi(entry, MI_NONE, X86.TEST8rr);
    ra_add_reg(t, count_reg, 0);
    ra_add_reg(t, count_reg, 0);
    ra_add_implicit_defs_uses(t);
    j := ra_build_mi(entry, MI_NONE, X86.JCC_1);
    mi_add_mbb(j, tail);
    ra_add_imm(j, X86.COND_E);
    ra_add_implicit_defs_uses(j);
    mbb_add_successor(entry, tail);
    reserved: [..] bool; reserved.allocator = temp;
    ra_init_reserved(*reserved);
    ra_add_live_ins_from(guarded, *live, reserved);
    ra_add_live_ins_from(tail, *live, reserved);
    ra_mi_erase(pseudo);
}

// ---------------------------------------------------------------- finalize-isel
// FinalizeISel.cpp runImpl: AdjustsStack for call-frame pseudos, and the custom inserters of pseudos with
// usesCustomInserter (X86TargetLowering::EmitInstrWithCustomInserter, owned by the lowering layer xl_*).
// TargetLoweringBase::finalizeLowering (freezeReservedRegs) has nothing to record in our tables.
ra_finalize_isel_run :: () {
    b := ra_mf_first_block();
    while b != MBB_NONE {
        i := ra_mbb_first(b);
        while i != MI_NONE {
            nxt := ra_mi_next(i);
            opc := ra_mi_opcode(i);
            if ra_is_frame_instr(i) mfn.frame.adjusts_stack = true;
            if opc == X86.INLINEASM_BR ra_fatal("unsupported: asm goto in finalize-isel");
            if mcid_has(opc, MCID.UsesCustomInserter) {
                nb := ra_emit_instr_with_custom_inserter(i, b);
                if nb != b { b = nb; nxt = ra_mbb_first(nb); }
            }
            i = nxt;
        }
        b = ra_mbb_next(b);
    }
}

// Hook for X86TargetLowering::EmitInstrWithCustomInserter (jai_cg_lower): replace the body with the call once
// xl_* has it. Returns the block in which expansion continues.
ra_emit_instr_with_custom_inserter :: (i: Mi, b: Mbb) -> Mbb {
    return xl_emit_instr_with_custom_inserter(i, b);   // xl_custom_inserter.jai
}

// ---------------------------------------------------------------- the -O0 machine pipeline after isel
// TargetPassConfig::addMachinePasses at -O0 for X86 (llc -O0 -debug-pass=Structure), the passes that change
// MIR for our inputs: finalize-isel (custom inserters: owned by X86ISelLowering, run by the isel layer),
// phi-node-elimination, twoaddressinstruction, regallocfast, prolog-epilog, postrapseudos, x86-pseudo.
// The other passes in that list are no-ops on our inputs (AMX, FP stackifier on code without x87, KCFI, ...);
// the FP stackifier is required for x86_fp80 and is not ported yet.
ra_run_o0_machine_passes :: (stop_after: string = "", run_finalize_isel := false) -> bool {
    ra_used_phys_reg_mask.count = 0;
    if run_finalize_isel ra_finalize_isel_run();
    if stop_after == "finalize-isel" return false;
    ra_phi_elimination_run();
    if stop_after == "phi-node-elimination" return false;
    ra_two_address_run();
    if stop_after == "twoaddressinstruction" return false;
    ra_regalloc_fast_run();
    if stop_after == "regallocfast" return false;
    ra_fp_stackifier_run();
    if stop_after == "x86-fp-stackifier" return false;
    ra_pei_run();
    if stop_after == "prologepilog" || stop_after == "prolog-epilog" return false;
    ra_expand_post_ra_pseudos_run();
    if stop_after == "postrapseudos" return false;
    ra_x86_expand_pseudo_run();
    if stop_after == "x86-pseudo" || stop_after == "x86-expand-pseudo" return false;
    return true;
}
