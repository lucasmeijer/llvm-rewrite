// CFIInstrInserter (llvm/lib/CodeGen/CFIInstrInserter.cpp), X86's addPreEmitPass2 pass: compute each block's incoming
// and outgoing CFA (offset, register) and saved callee-saved registers from the CFI instructions along the CFG, then
// at the start of every block whose incoming state differs from the layout predecessor's outgoing state insert the
// CFI that restores it (e.g. `.cfi_def_cfa_offset 32` at a landing pad laid out after an epilogue). The unwinder
// needs this for any code after a mid-function epilogue, landing pads in particular.
// MF.needsFrameMoves() is always true here (x86-64 ELF emits unwind tables for every function); no basic-block
// sections; the remember/restore-state checks are debug-build diagnostics in LLVM and are not ported.

RA_CFI_NUM_REGS :: 128;   // DWARF register numbers of x86-64 (TRI.getNumSupportedRegs bound for the bit vectors)

Ra_Cfa_Info :: struct {
    incoming_offset: s64 = -1;
    outgoing_offset: s64 = -1;
    incoming_reg: u32;
    outgoing_reg: u32;
    incoming_csr: Ra_Cfi_Set;
    outgoing_csr: Ra_Cfi_Set;
    processed: bool;
}
// a set of DWARF registers, word-wise like LLVM's BitVector
Ra_Cfi_Set :: [RA_CFI_NUM_REGS / 64] u64;
Ra_Csr_Loc :: struct { kind: u8; reg: u32; offset: s64; }   // kind 1 = register, 2 = CFA offset

ra_cfi_instr_inserter_run :: () {
    nblocks := 0;
    b := ra_mf_first_block();
    while b != MBB_NONE { nblocks = max(nblocks, cast(s64) mbb(b).number + 1); b = ra_mbb_next(b); }
    if nblocks == 0 return;
    infos: [..] Ra_Cfa_Info; infos.allocator = temp;
    array_resize(*infos, nblocks);
    owner: [..] Mbb; owner.allocator = temp;
    array_resize(*owner, nblocks);
    csr_loc: [RA_CFI_NUM_REGS] Ra_Csr_Loc;
    // calculateCFAInfo: X86 getInitialCFAOffset = slot size (8), getInitialCFARegister = RSP (DWARF 7)
    b = ra_mf_first_block();
    while b != MBB_NONE {
        k := mbb(b).number;
        infos[k].incoming_offset = 8; infos[k].outgoing_offset = 8;
        infos[k].incoming_reg = 7; infos[k].outgoing_reg = 7;
        owner[k] = b;
        b = ra_mbb_next(b);
    }
    // updateSuccCFAInfo from the entry block (depth-first with an explicit stack, like LLVM)
    stack: [..] Mbb; stack.allocator = temp;
    array_add(*stack, ra_mf_first_block());
    while stack.count {
        cur := stack[stack.count - 1];
        stack.count -= 1;
        ci := *infos[mbb(cur).number];
        ra_cfi_calculate_outgoing(cur, ci, *csr_loc);
        for s: ra_mbb_succs(cur) {
            si := *infos[mbb(s).number];
            if !si.processed {
                si.incoming_offset = ci.outgoing_offset;
                si.incoming_reg = ci.outgoing_reg;
                si.incoming_csr = ci.outgoing_csr;
                array_add(*stack, s);
            }
        }
    }
    // insertCFIInstrs
    first := ra_mf_first_block();
    prev := *infos[mbb(first).number];
    b = ra_mbb_next(first);
    while b != MBB_NONE {
        info := *infos[mbb(b).number];
        at := ra_mbb_first(b);
        if prev.outgoing_offset != info.incoming_offset && prev.outgoing_reg != info.incoming_reg {
            ra_build_cfi(b, at, ra_cfi_def_cfa(info.incoming_reg, info.incoming_offset));
        } else if prev.outgoing_offset != info.incoming_offset {
            ra_build_cfi(b, at, ra_cfi_def_cfa_offset(info.incoming_offset));
        } else if prev.outgoing_reg != info.incoming_reg {
            ra_build_cfi(b, at, ra_cfi_def_cfa_register(info.incoming_reg));
        }
        for w: 0..RA_CFI_NUM_REGS / 64 - 1 {
            bits := prev.outgoing_csr[w] & ~info.incoming_csr[w];
            while bits {
                r := w * 64 + cast(s64) ctz64(bits);
                bits &= bits - 1;
                ra_build_cfi(b, at, ra_cfi_restore(cast(u32) r));
            }
        }
        for w: 0..RA_CFI_NUM_REGS / 64 - 1 {
          bits := info.incoming_csr[w] & ~prev.outgoing_csr[w];
          while bits {
            r := w * 64 + cast(s64) ctz64(bits);
            bits &= bits - 1;
            l := csr_loc[r];
            if l.kind == 2 ra_build_cfi(b, at, ra_cfi_offset(cast(u32) r, l.offset));
            else if l.kind == 1 { c: Mc_Cfi; c.op = .REGISTER; c.reg = cast(u32) r; c.reg2 = l.reg; ra_build_cfi(b, at, c); }
            else ra_fatal("CFIInstrInserter: no saved location for a callee-saved register");
          }
        }
        prev = info;
        b = ra_mbb_next(b);
    }
}

// calculateOutgoingCFAInfo
ra_cfi_calculate_outgoing :: (b: Mbb, info: *Ra_Cfa_Info, csr_loc: *[RA_CFI_NUM_REGS] Ra_Csr_Loc) {
    set_offset := info.incoming_offset;
    set_reg := info.incoming_reg;
    saved: Ra_Cfi_Set;
    restored: Ra_Cfi_Set;
    i := ra_mbb_first(b);
    while i != MI_NONE {
        if ra_mi_opcode(i) == X86.CFI_INSTRUCTION {
            c := mfn.frame_insts[mfn.operands[ra_op(i, 0)].index];
            loc: Ra_Csr_Loc;
            if c.op == {
                case .DEF_CFA_REGISTER; set_reg = c.reg;
                case .DEF_CFA_OFFSET; set_offset = c.offset;
                case .ADJUST_CFA_OFFSET; set_offset += c.offset;
                case .DEF_CFA; set_reg = c.reg; set_offset = c.offset;
                case .OFFSET; loc = .{2, 0, c.offset};
                case .REGISTER; loc = .{1, c.reg2, 0};
                case .REL_OFFSET; loc = .{2, 0, c.offset - set_offset};
                case .RESTORE; if c.reg < RA_CFI_NUM_REGS restored[c.reg / 64] |= (cast(u64) 1) << cast(u64) (c.reg % 64);
            }
            if loc.kind {
                if c.reg >= RA_CFI_NUM_REGS ra_fatal("CFIInstrInserter: DWARF register out of range");
                old := csr_loc.*[c.reg];
                if old.kind && (old.kind != loc.kind || old.reg != loc.reg || old.offset != loc.offset)
                    ra_fatal("Different saved locations for the same CSR");
                csr_loc.*[c.reg] = loc;
                saved[c.reg / 64] |= (cast(u64) 1) << cast(u64) (c.reg % 64);
            }
        }
        i = ra_mi_next(i);
    }
    info.processed = true;
    info.outgoing_offset = set_offset;
    info.outgoing_reg = set_reg;
    for w: 0..RA_CFI_NUM_REGS / 64 - 1 info.outgoing_csr[w] = (info.incoming_csr[w] | saved[w]) & ~restored[w];
}

