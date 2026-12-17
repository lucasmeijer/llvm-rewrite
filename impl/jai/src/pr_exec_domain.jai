// ExecutionDomainFix for X86 ("x86-execution-domain-fix"): choose PackedSingle / PackedDouble / PackedInt forms of
// domain-neutral SSE instructions so values stay in one execution domain.
// Ported from llvm/lib/CodeGen/ExecutionDomainFix.cpp (DomainValue, alloc/release/resolve, setLiveReg, kill, force,
// collapse, merge, enter/leaveBasicBlock, visitInstr, visitHardInstr, visitSoftInstr, processDefs) over the
// VR128X class (X86ExecutionDomainFix), with X86InstrInfo::getExecutionDomain / setExecutionDomain and the SSE rows
// of X86ReplaceableInstrs.def (ReplaceableInstrs, ReplaceableInstrsFP; the AVX / AVX-512 tables and the blend
// customs need SSE4.1+/AVX, which this target doesn't have). Reaching definitions: pr_break_false_deps.jai's Rda.

X86_SSE_DOMAIN_SHIFT :: 27;   // X86II::SSEDomainShift

// ReplaceableInstrs (SSE rows): PackedSingle, PackedDouble, PackedInt
X86_REPLACEABLE_INSTRS :: [3] u32.[
    .[X86.MOVAPSmr, X86.MOVAPDmr, X86.MOVDQAmr], .[X86.MOVAPSrm, X86.MOVAPDrm, X86.MOVDQArm],
    .[X86.MOVAPSrr, X86.MOVAPDrr, X86.MOVDQArr], .[X86.MOVUPSmr, X86.MOVUPDmr, X86.MOVDQUmr],
    .[X86.MOVUPSrm, X86.MOVUPDrm, X86.MOVDQUrm], .[X86.MOVLPSmr, X86.MOVLPDmr, X86.MOVPQI2QImr],
    .[X86.MOVSDmr, X86.MOVSDmr, X86.MOVPQI2QImr], .[X86.MOVSSmr, X86.MOVSSmr, X86.MOVPDI2DImr],
    .[X86.MOVSDrm, X86.MOVSDrm, X86.MOVQI2PQIrm], .[X86.MOVSDrm_alt, X86.MOVSDrm_alt, X86.MOVQI2PQIrm],
    .[X86.MOVSSrm, X86.MOVSSrm, X86.MOVDI2PDIrm], .[X86.MOVSSrm_alt, X86.MOVSSrm_alt, X86.MOVDI2PDIrm],
    .[X86.MOVNTPSmr, X86.MOVNTPDmr, X86.MOVNTDQmr], .[X86.ANDNPSrm, X86.ANDNPDrm, X86.PANDNrm],
    .[X86.ANDNPSrr, X86.ANDNPDrr, X86.PANDNrr], .[X86.ANDPSrm, X86.ANDPDrm, X86.PANDrm],
    .[X86.ANDPSrr, X86.ANDPDrr, X86.PANDrr], .[X86.ORPSrm, X86.ORPDrm, X86.PORrm],
    .[X86.ORPSrr, X86.ORPDrr, X86.PORrr], .[X86.XORPSrm, X86.XORPDrm, X86.PXORrm],
    .[X86.XORPSrr, X86.XORPDrr, X86.PXORrr], .[X86.UNPCKLPDrm, X86.UNPCKLPDrm, X86.PUNPCKLQDQrm],
    .[X86.MOVLHPSrr, X86.UNPCKLPDrr, X86.PUNPCKLQDQrr], .[X86.UNPCKHPDrm, X86.UNPCKHPDrm, X86.PUNPCKHQDQrm],
    .[X86.UNPCKHPDrr, X86.UNPCKHPDrr, X86.PUNPCKHQDQrr], .[X86.UNPCKLPSrm, X86.UNPCKLPSrm, X86.PUNPCKLDQrm],
    .[X86.UNPCKLPSrr, X86.UNPCKLPSrr, X86.PUNPCKLDQrr], .[X86.UNPCKHPSrm, X86.UNPCKHPSrm, X86.PUNPCKHDQrm],
    .[X86.UNPCKHPSrr, X86.UNPCKHPSrr, X86.PUNPCKHDQrr], .[X86.EXTRACTPSmri, X86.EXTRACTPSmri, X86.PEXTRDmri],
    .[X86.EXTRACTPSrri, X86.EXTRACTPSrri, X86.PEXTRDrri],
];
// ReplaceableInstrsFP (SSE rows; no PackedInt form)
X86_REPLACEABLE_INSTRS_FP :: [2] u32.[
    .[X86.MOVLPSrm, X86.MOVLPDrm], .[X86.MOVHPSrm, X86.MOVHPDrm], .[X86.MOVHPSmr, X86.MOVHPDmr],
];

// lookup(opcode, domain, Table): the row whose column `domain - 1` is opcode, or -1
edf_lookup :: (opc: u32, domain: u32) -> s64 {
    for row, k: X86_REPLACEABLE_INSTRS if row[domain - 1] == opc return k;
    return -1;
}
edf_lookup_fp :: (opc: u32, domain: u32) -> s64 {
    if domain > 2 return -1;
    for row, k: X86_REPLACEABLE_INSTRS_FP if row[domain - 1] == opc return k;
    return -1;
}

// getExecutionDomain: (domain, validDomains)
x86_get_execution_domain :: (i: Mi) -> u32, u32 {
    opc := mfn.instrs[i].opcode;
    domain := cast(u32) ((mcid_ts_flags(opc) >> X86_SSE_DOMAIN_SHIFT) & 3);
    valid: u32 = 0;
    if domain {
        // getExecutionDomainCustom (SSE2 cases)
        if opc == X86.MOVHLPSrr {
            if mi_op(i, 1).reg == mi_op(i, 2).reg && mi_op(i, 0).sub_reg == 0 && mi_op(i, 1).sub_reg == 0 && mi_op(i, 2).sub_reg == 0 return domain, 0x6;
        } else if opc == X86.SHUFPDrri {
            return domain, 0x6;
        } else if opc == X86.BLENDPDrmi || opc == X86.BLENDPDrri || opc == X86.BLENDPSrmi || opc == X86.BLENDPSrri ||
                  opc == X86.PBLENDWrmi || opc == X86.PBLENDWrri {
            fatal("unsupported: ExecutionDomainFix of an SSE4.1 blend");
        }
        if edf_lookup(opc, domain) >= 0 valid = 0xe;
        else if edf_lookup_fp(opc, domain) >= 0 valid = 0x6;
    }
    return domain, valid;
}

// setExecutionDomain
x86_set_execution_domain :: (i: Mi, domain: u32) {
    opc := mfn.instrs[i].opcode;
    dom := cast(u32) ((mcid_ts_flags(opc) >> X86_SSE_DOMAIN_SHIFT) & 3);
    // setExecutionDomainCustom
    if opc == X86.MOVHLPSrr || opc == X86.UNPCKHPDrr {
        if domain != dom && domain != 3 && mi_op(i, 1).reg == mi_op(i, 2).reg && mi_op(i, 0).sub_reg == 0 &&
           mi_op(i, 1).sub_reg == 0 && mi_op(i, 2).sub_reg == 0 {
            // commuteInstruction: MOVHLPSrr <-> UNPCKHPDrr with operands 1 and 2 swapped (the same register, so
            // only the kill / undef / internal-read / renamable flags move)
            mi(i).opcode = cast(u32) (ifx opc == X86.MOVHLPSrr then X86.UNPCKHPDrr else X86.MOVHLPSrr);
            o1 := *mfn.operands[mfn.instrs[i].ops_start + 1];
            o2 := *mfn.operands[mfn.instrs[i].ops_start + 2];
            swap_mask :: MO_KILL | MO_UNDEF | MO_INTERNAL_READ | MO_RENAMABLE;
            f1 := o1.flags & swap_mask; f2 := o2.flags & swap_mask;
            o1.flags = (o1.flags & ~swap_mask) | f2;
            o2.flags = (o2.flags & ~swap_mask) | f1;
            return;
        }
        if opc == X86.MOVHLPSrr return;   // "We must always return true for MOVHLPSrr"
    }
    if opc == X86.SHUFPDrri {
        if domain == 1 {
            imm := mi_op(i, 3).imm;
            new_imm: s64 = 0x44;
            if imm & 1 new_imm |= 0x0a;
            if imm & 2 new_imm |= 0xa0;
            mi_op(i, 3).imm = new_imm;
            mi(i).opcode = X86.SHUFPSrri;
        }
        return;
    }
    r := edf_lookup(opc, dom);
    if r >= 0 { mi(i).opcode = X86_REPLACEABLE_INSTRS[r][domain - 1]; return; }
    r = edf_lookup_fp(opc, dom);
    assert(r >= 0 && domain < 3, "Cannot change domain");
    mi(i).opcode = X86_REPLACEABLE_INSTRS_FP[r][domain - 1];
}

edf_alias_map: [..] [..] s32;   // register -> indices in VR128X (heap, shared by all functions)

Edf_Dv :: struct { refs: u32; avail: u32; next: s32 = -1; instrs: [..] Mi; }

Edf :: struct {
    dvs: [..] Edf_Dv;
    free: [..] s32;
    live: [..] s32;              // LiveRegs (empty = not in a block), -1 = none
    out: [] [..] s32;            // MBBOutRegsInfos by block number
    rc_regs: [] u16;             // VR128X
    alias_map: [] [..] s32;      // register -> indices in rc_regs
    rda: *Rda;                   // pr_rda
}

edf_retain :: (e: *Edf, dv: s32) -> s32 { e.dvs[dv].refs += 1; return dv; }
edf_alloc :: (e: *Edf, domain: s32 = -1) -> s32 {
    dv: s32;
    if e.free.count dv = pop(*e.free);
    else { d: Edf_Dv; d.instrs.allocator = temp; array_add(*e.dvs, d); dv = cast(s32) (e.dvs.count - 1); }
    if domain >= 0 e.dvs[dv].avail |= cast(u32) 1 << cast(u32) domain;
    return dv;
}
edf_clear_dv :: (e: *Edf, dv: s32) { d := *e.dvs[dv]; d.avail = 0; d.next = -1; d.instrs.count = 0; }
edf_first_domain :: (e: *Edf, dv: s32) -> u32 { return bit_scan_forward_u32(e.dvs[dv].avail); }
edf_collapsed :: (e: *Edf, dv: s32) -> bool { return e.dvs[dv].instrs.count == 0; }
bit_scan_forward_u32 :: (x: u32) -> u32 { n: u32 = 0; while n < 32 && !((x >> n) & 1) n += 1; return n; }

edf_release :: (e: *Edf, dv_in: s32) {
    dv := dv_in;
    while dv >= 0 {
        e.dvs[dv].refs -= 1;
        if e.dvs[dv].refs return;
        if e.dvs[dv].avail && !edf_collapsed(e, dv) edf_collapse(e, dv, edf_first_domain(e, dv));
        nx := e.dvs[dv].next;
        edf_clear_dv(e, dv);
        array_add(*e.free, dv);
        dv = nx;
    }
}

edf_resolve :: (e: *Edf, ref: *s32) -> s32 {
    dv := ref.*;
    if dv < 0 || e.dvs[dv].next < 0 return dv;
    while e.dvs[dv].next >= 0 dv = e.dvs[dv].next;
    edf_retain(e, dv);
    edf_release(e, ref.*);
    ref.* = dv;
    return dv;
}

edf_set_live_reg :: (e: *Edf, rx: s64, dv: s32) {
    if e.live[rx] == dv return;
    if e.live[rx] >= 0 edf_release(e, e.live[rx]);
    e.live[rx] = edf_retain(e, dv);
}
edf_kill :: (e: *Edf, rx: s64) {
    if e.live[rx] < 0 return;
    edf_release(e, e.live[rx]);
    e.live[rx] = -1;
}
edf_force :: (e: *Edf, rx: s64, domain: u32) {
    dv := e.live[rx];
    if dv >= 0 {
        if edf_collapsed(e, dv) e.dvs[dv].avail |= cast(u32) 1 << domain;
        else if e.dvs[dv].avail & (cast(u32) 1 << domain) edf_collapse(e, dv, domain);
        else {
            edf_collapse(e, dv, edf_first_domain(e, dv));
            e.dvs[e.live[rx]].avail |= cast(u32) 1 << domain;
        }
    } else edf_set_live_reg(e, rx, edf_alloc(e, cast(s32) domain));
}
edf_collapse :: (e: *Edf, dv: s32, domain: u32) {
    while e.dvs[dv].instrs.count { i := pop(*e.dvs[dv].instrs); x86_set_execution_domain(i, domain); }
    e.dvs[dv].avail = cast(u32) 1 << domain;
    if e.live.count && e.dvs[dv].refs > 1
        for rx: 0..e.rc_regs.count-1 if e.live[rx] == dv edf_set_live_reg(e, rx, edf_alloc(e, cast(s32) domain));
}
edf_merge :: (e: *Edf, a: s32, b: s32) -> bool {
    if a == b return true;
    common := e.dvs[a].avail & e.dvs[b].avail;
    if !common return false;
    e.dvs[a].avail = common;
    for e.dvs[b].instrs array_add(*e.dvs[a].instrs, it);
    edf_clear_dv(e, b);
    e.dvs[b].next = edf_retain(e, a);
    for rx: 0..e.rc_regs.count-1 if e.live[rx] == b edf_set_live_reg(e, rx, a);
    return true;
}

edf_enter_block :: (e: *Edf, b: Mbb) {
    if e.live.count == 0 { array_resize(*e.live, e.rc_regs.count, initialize = false); for * e.live it.* = -1; }
    if mbb(b).preds.count == 0 return;
    for p: mbb(b).preds {
        inc := *e.out[mbb(p).number];
        if inc.count == 0 continue;
        for rx: 0..e.rc_regs.count-1 {
            pdv := edf_resolve(e, *inc.*[rx]);
            if pdv < 0 continue;
            if e.live[rx] < 0 { edf_set_live_reg(e, rx, pdv); continue; }
            if edf_collapsed(e, e.live[rx]) {
                d := edf_first_domain(e, e.live[rx]);
                if !edf_collapsed(e, pdv) && (e.dvs[pdv].avail & (cast(u32) 1 << d)) edf_collapse(e, pdv, d);
                continue;
            }
            if !edf_collapsed(e, pdv) edf_merge(e, e.live[rx], pdv);
            else edf_force(e, rx, edf_first_domain(e, pdv));
        }
    }
}
edf_leave_block :: (e: *Edf, b: Mbb) {
    n := mbb(b).number;
    for e.out[n] if it >= 0 edf_release(e, it);
    // MBBOutRegsInfos[n] = LiveRegs (one copy, not one append per register)
    array_resize(*e.out[n], e.live.count, initialize = false);
    memcpy(e.out[n].data, e.live.data, e.live.count * size_of(s32));
    e.live.count = 0;
}

edf_visit_hard_instr :: (e: *Edf, i: Mi, domain: u32) {
    opc := mfn.instrs[i].opcode;
    nd := cast(s64) mcid_num_defs(opc); no := cast(s64) mcid_num_operands(opc);
    for k: nd..no-1 {
        if k >= mi_num_operands(i) break;
        o := mi_op(i, k);
        if o.kind != .REGISTER continue;
        for rx: e.alias_map[o.reg] edf_force(e, rx, domain);
    }
    for k: 0..nd-1 {
        o := mi_op(i, k);
        if o.kind != .REGISTER continue;
        for rx: e.alias_map[o.reg] { edf_kill(e, rx); edf_force(e, rx, domain); }
    }
}

edf_visit_soft_instr :: (e: *Edf, i: Mi, mask: u32) {
    available := mask;
    used: [..] s32; used.allocator = temp;
    opc := mfn.instrs[i].opcode;
    nd := cast(s64) mcid_num_defs(opc); no := cast(s64) mcid_num_operands(opc);
    if e.live.count for k: nd..no-1 {
        if k >= mi_num_operands(i) break;
        o := mi_op(i, k);
        if o.kind != .REGISTER continue;
        for rx: e.alias_map[o.reg] {
            dv := e.live[rx];
            if dv < 0 continue;
            common := e.dvs[dv].avail & available;
            if edf_collapsed(e, dv) { if common available = common; }
            else if common array_add(*used, rx);
            else edf_kill(e, rx);
        }
    }
    if available != 0 && (available & (available - 1)) == 0 {
        domain := bit_scan_forward_u32(available);
        x86_set_execution_domain(i, domain);
        edf_visit_hard_instr(e, i, domain);
        return;
    }
    regs: [..] s32; regs.allocator = temp;
    for rx: used {
        lr := e.live[rx];
        if !(e.dvs[lr].avail & available) { edf_kill(e, rx); continue; }
        def := rda_get_reaching_def(e.rda, i, e.rc_regs[rx]);
        // partition_point: the first position whose reaching def is > Def
        pos := 0;
        while pos < regs.count && rda_get_reaching_def(e.rda, i, e.rc_regs[regs[pos]]) <= def pos += 1;
        array_insert_at(*regs, rx, pos);
    }
    dv: s32 = -1;
    while regs.count {
        if dv < 0 {
            dv = e.live[pop(*regs)];
            e.dvs[dv].avail &= available;
            continue;
        }
        latest := e.live[pop(*regs)];
        if latest == dv || e.dvs[latest].next >= 0 continue;
        if edf_merge(e, dv, latest) continue;
        for u: used if e.live[u] == latest edf_kill(e, u);
    }
    if dv < 0 { dv = edf_alloc(e); e.dvs[dv].avail = available; }
    array_add(*e.dvs[dv].instrs, i);
    for k: 0..mi_num_operands(i)-1 {
        o := mi_op(i, k);
        if o.kind != .REGISTER continue;
        for rx: e.alias_map[o.reg] {
            if e.live[rx] < 0 || ((o.flags & MO_DEF) && e.live[rx] != dv) { edf_kill(e, rx); edf_set_live_reg(e, rx, dv); }
        }
    }
}

edf_process_defs :: (e: *Edf, i: Mi, kill: bool) {
    opc := mfn.instrs[i].opcode;
    n := ifx mcid_is_variadic(opc) then mi_num_operands(i) else cast(s64) mcid_num_defs(opc);
    for k: 0..n-1 {
        o := mi_op(i, k);
        if o.kind != .REGISTER || !(o.flags & MO_DEF) continue;
        for rx: e.alias_map[o.reg] if kill edf_kill(e, rx);
    }
}

pr_execution_domain_fix_run :: () {
    pr_rda.valid_func = NONE;
    if mfn.first_block == MI_NONE return;
    e := New(Edf,, temp);
    e.dvs.allocator = temp; e.free.allocator = temp; e.live.allocator = temp;
    e.rc_regs = x86_rc_regs(X86.VR128XRegClassID);
    // MRI.isPhysRegUsed for any register of the class
    // MRI.isPhysRegUsed for any register of the class (the XMM aliases cover every VR128X register)
    any := false;
    for r: e.rc_regs {
        if mri_reg_list_head(r) != MI_NONE || (r < ra_used_phys_reg_mask.count && ra_used_phys_reg_mask[r]) { any = true; break; }
    }
    if !any for r: e.rc_regs {
        for a: x86_reg_aliases(r) if mri_reg_list_head(a) != MI_NONE { any = true; break; }
        if any break;
    }
    if !any return;
    e.rda = *pr_rda;
    rda_compute(e.rda);
    // AliasMap: computed once (heap), like the pass object's member in LLVM
    if edf_alias_map.count == 0 {
        array_resize(*edf_alias_map, X86.NUM_TARGET_REGS);
        for r, k: e.rc_regs for a: x86_reg_aliases(r) array_add(*edf_alias_map[a], cast(s32) k);
    }
    e.alias_map = edf_alias_map;
    e.out = NewArray(mfn.numbering.count, [..] s32,, allocator = temp);
    for * e.out it.allocator = temp;
    for step: lt_traverse() {
        edf_enter_block(e, step.b);
        i := mbb(step.b).first;
        while i != MI_NONE {
            if !mi_is_debug_instr(i) {
                kill := false;
                if step.primary {
                    dom, valid := x86_get_execution_domain(i);
                    if dom {
                        if valid edf_visit_soft_instr(e, i, valid);
                        else edf_visit_hard_instr(e, i, dom);
                    }
                    kill = dom == 0;
                }
                edf_process_defs(e, i, kill);
            }
            i = mfn.instrs[i].next;
        }
        edf_leave_block(e, step.b);
    }
    for o: e.out for o if it >= 0 edf_release(e, it);
}
