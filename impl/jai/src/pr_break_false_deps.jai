// BreakFalseDeps ("break-false-deps") with the ReachingDefAnalysis (register part) and LoopTraversal it uses.
// Ported from llvm/lib/CodeGen/BreakFalseDeps.cpp, llvm/lib/CodeGen/ReachingDefAnalysis.cpp (enterBasicBlock,
// leaveBasicBlock, processDefs, reprocessBasicBlock, getReachingDef, getClearance; the frame-index reaching defs are
// not needed here), llvm/lib/CodeGen/LoopTraversal.cpp and the X86InstrInfo hooks getPartialRegUpdateClearance /
// hasPartialRegUpdate, getUndefRegClearance / hasUndefRegUpdate (SSE forms; no AVX here) and
// breakPartialRegDependency.
//
// Assumption: every X86 register unit has a single root (MCRegUnitRootIterator in pickBestRegisterForUndef).

RDA_DEFAULT :: -(1 << 21);   // ReachingDefDefaultVal
RDA_LIVE_IN :: -1;           // FunctionLiveInMarker

Rda_Def :: struct { unit: u16; def: s32; }
Rda_Block :: struct {
    started: bool;
    incoming: [..] Rda_Def;   // the reaching defs from predecessors (or the function live-ins), one per unit, by unit
    local: [..] Rda_Def;      // the block's own defs (>= 0); sorted by (unit, def) when the block is left
}

// MBBReachingDefs as two flat lists per block: LLVM's per-unit vectors hold the (negative) incoming def first and
// then the block's own defs in order, so (incoming, local) carries the same information without 221 vectors per
// block.
Rda :: struct {
    blocks: [] Rda_Block;       // by block number
    out_regs: [..] [..] s32;    // MBBOutRegsInfos (empty = not processed)
    live_regs: [..] s32;
    cur_instr: s32;
    inst_ids: [] s32;           // InstIds by Mi (-1 = none)
}
Lt_Info :: struct { primary_completed: bool; incoming_processed: u32; primary_incoming: u32; incoming_completed: u32; }
Lt_Step :: struct { b: Mbb; primary: bool; done: bool; }

// LoopTraversal::traverse
lt_traverse :: () -> [..] Lt_Step {
    out: [..] Lt_Step; out.allocator = temp;
    infos := NewArray(mfn.numbering.count, Lt_Info,, allocator = temp);
    is_done :: (infos: [] Lt_Info, b: Mbb) -> bool {
        i := *infos[mbb(b).number];
        return i.primary_completed && i.incoming_completed == i.primary_incoming && i.incoming_processed == cast(u32) mbb(b).preds.count;
    }
    po: [..] Mbb; po.allocator = temp;
    mcfg_post_order(mfn.first_block, *po);
    wq: [..] Mbb; wq.allocator = temp;
    for < po {
        b := it;
        n := mbb(b).number;
        infos[n].primary_completed = true;
        infos[n].primary_incoming = infos[n].incoming_processed;
        primary := true;
        array_add(*wq, b);
        while wq.count {
            active := pop(*wq);
            done := is_done(infos, active);
            array_add(*out, .{active, primary, done});
            for s: mbb(active).succs {
                if !is_done(infos, s) {
                    sn := mbb(s).number;
                    if primary infos[sn].incoming_processed += 1;
                    if done infos[sn].incoming_completed += 1;
                    if is_done(infos, s) array_add(*wq, s);
                }
            }
            primary = false;
        }
    }
    for < po if !is_done(infos, it) array_add(*out, .{it, false, true});
    return out;
}

rda_compute :: (r: *Rda) {
    nb := mfn.numbering.count;
    r.out_regs.allocator = temp; r.live_regs.allocator = temp;
    r.blocks = NewArray(nb, Rda_Block,, allocator = temp);
    for * r.blocks { it.incoming.allocator = temp; it.local.allocator = temp; }
    array_resize(*r.out_regs, nb);
    for * r.out_regs it.allocator = temp;
    r.inst_ids = NewArray(mfn.instrs.count, s32,, allocator = temp);
    for * r.inst_ids it.* = -1;
    for step: lt_traverse() {
        if !step.primary { rda_reprocess_block(r, step.b); continue; }
        rda_enter_block(r, step.b);
        i := mbb(step.b).first;
        while i != MI_NONE {
            if !mi_is_debug_instr(i) rda_process_defs(r, i);
            i = mfn.instrs[i].next;
        }
        rda_leave_block(r, step.b);
    }
}

rda_enter_block :: (r: *Rda, b: Mbb) {
    blk := *r.blocks[mbb(b).number];
    blk.started = true;
    r.cur_instr = 0;
    array_resize(*r.live_regs, X86_NUM_REG_UNITS, initialize = false);
    if b == mfn.first_block {
        for * r.live_regs it.* = RDA_DEFAULT;
        for li: mbb(b).live_ins for u: x86_reg_regunits(li.reg) {
            if r.live_regs[u] != RDA_LIVE_IN r.live_regs[u] = RDA_LIVE_IN;
        }
        for u: 0..X86_NUM_REG_UNITS-1 if r.live_regs[u] == RDA_LIVE_IN array_add(*blk.incoming, .{cast(u16) u, RDA_LIVE_IN});
        return;
    }
    initialized := false;
    for p: mbb(b).preds {
        inc := r.out_regs[mbb(p).number];
        if inc.count == 0 continue;
        if !initialized { for u: 0..X86_NUM_REG_UNITS-1 r.live_regs[u] = inc[u]; initialized = true; continue; }
        for u: 0..X86_NUM_REG_UNITS-1 r.live_regs[u] = max(r.live_regs[u], inc[u]);
    }
    if !initialized for * r.live_regs it.* = RDA_DEFAULT;
    for u: 0..X86_NUM_REG_UNITS-1 if r.live_regs[u] != RDA_DEFAULT array_add(*blk.incoming, .{cast(u16) u, r.live_regs[u]});
}

rda_leave_block :: (r: *Rda, b: Mbb) {
    n := mbb(b).number;
    o := *r.out_regs[n];
    array_resize(o, X86_NUM_REG_UNITS, initialize = false);
    for u: 0..X86_NUM_REG_UNITS-1 {
        v := r.live_regs[u];
        o.*[u] = ifx v != RDA_DEFAULT then v - r.cur_instr else v;
    }
    // stable counting sort of the local defs by unit (they were appended in increasing def order)
    loc := *r.blocks[n].local;
    if loc.count > 1 {
        counts: [X86_NUM_REG_UNITS + 1] s32;
        for loc.* counts[it.unit + 1] += 1;
        for u: 1..X86_NUM_REG_UNITS counts[u] += counts[u - 1];
        sorted := NewArray(loc.count, Rda_Def,, allocator = temp);
        for loc.* { sorted[counts[it.unit]] = it; counts[it.unit] += 1; }
        for sorted loc.*[it_index] = it;
    }
}

rda_process_defs :: (r: *Rda, i: Mi) {
    blk := *r.blocks[mbb(mfn.instrs[i].parent).number];
    for k: 0..mi_num_operands(i)-1 {
        o := mi_op(i, k);
        if o.kind != .REGISTER || o.reg == 0 || !(o.flags & MO_DEF) continue;
        for u: x86_reg_regunits(o.reg) {
            if r.live_regs[u] != r.cur_instr { r.live_regs[u] = r.cur_instr; array_add(*blk.local, .{u, r.cur_instr}); }
        }
    }
    r.inst_ids[i] = r.cur_instr;
    r.cur_instr += 1;
}

// the index of unit u's entry in a block's incoming list, or -(insertion point) - 1
rda_incoming_find :: (inc: [] Rda_Def, u: u16) -> s64 {
    lo := 0; hi := inc.count;
    while lo < hi { mid := (lo + hi) / 2; if inc[mid].unit < u lo = mid + 1; else hi = mid; }
    if lo < inc.count && inc[lo].unit == u return lo;
    return -lo - 1;
}

rda_reprocess_block :: (r: *Rda, b: Mbb) {
    n := mbb(b).number;
    blk := *r.blocks[n];
    num_insts: s32 = 0;
    i := mbb(b).first;
    while i != MI_NONE { if !mi_is_debug_instr(i) num_insts += 1; i = mfn.instrs[i].next; }
    for p: mbb(b).preds {
        inc := r.out_regs[mbb(p).number];
        if inc.count == 0 continue;
        for u: 0..X86_NUM_REG_UNITS-1 {
            d := inc[u];
            if d == RDA_DEFAULT continue;
            k := rda_incoming_find(blk.incoming, cast(u16) u);
            if k >= 0 {
                // Defs.front() < 0: the incoming def
                if blk.incoming[k].def >= d continue;
                blk.incoming[k].def = d;
            } else {
                array_insert_at(*blk.incoming, .{cast(u16) u, d}, -k - 1);
            }
            if r.out_regs[n][u] < d - num_insts r.out_regs[n][u] = d - num_insts;
        }
    }
}

// getReachingDef: per unit, the last def before the instruction (the incoming def, then the local ones); the max
// over the units (LLVM's DefRes carries over between units, which gives the same maximum)
rda_get_reaching_def :: (r: *Rda, i: Mi, reg: Mreg) -> s32 {
    inst_id := ifx i < r.inst_ids.count then r.inst_ids[i] else -1;
    assert(inst_id >= 0, "Unexpected machine instuction.");
    blk := *r.blocks[mbb(mfn.instrs[i].parent).number];
    latest: s32 = RDA_DEFAULT;
    if !blk.started return latest;
    loc := blk.local;
    for u: x86_reg_regunits(reg) {
        best: s32 = RDA_DEFAULT;
        k := rda_incoming_find(blk.incoming, u);
        if k >= 0 best = blk.incoming[k].def;
        // the last local entry (u, def) with def < inst_id: lower bound of (u, inst_id), minus one
        lo := 0; hi := loc.count;
        while lo < hi {
            mid := (lo + hi) / 2;
            e := loc[mid];
            if e.unit < u || (e.unit == u && e.def < inst_id) lo = mid + 1; else hi = mid;
        }
        if lo > 0 && loc[lo - 1].unit == u best = loc[lo - 1].def;
        latest = max(latest, best);
    }
    return latest;
}
rda_get_clearance :: (r: *Rda, i: Mi, reg: Mreg) -> s32 {
    return r.inst_ids[i] - rda_get_reaching_def(r, i, reg);
}

// ---------------------------------------------------------------- X86 hooks

BFD_PARTIAL_REG_UPDATE_CLEARANCE :: 64;   // -partial-reg-update-clearance
BFD_UNDEF_REG_CLEARANCE :: 128;           // -undef-reg-clearance

// hasPartialRegUpdate (SSE forms; the AVX-512 FP16 ones need hasBLSFalseDeps / AVX-512)
x86_has_partial_reg_update :: (opc: u32) -> bool {
    if opc == {
        case X86.CVTSI2SSrr; #through; case X86.CVTSI2SSrm; #through; case X86.CVTSI642SSrr; #through;
        case X86.CVTSI642SSrm; #through; case X86.CVTSI2SDrr; #through; case X86.CVTSI2SDrm; #through;
        case X86.CVTSI642SDrr; #through; case X86.CVTSI642SDrm; #through;
        case X86.CVTSD2SSrr; #through; case X86.CVTSD2SSrm; #through; case X86.CVTSS2SDrr; #through;
        case X86.CVTSS2SDrm; #through; case X86.MOVHPDrm; #through; case X86.MOVHPSrm; #through;
        case X86.MOVLPDrm; #through; case X86.MOVLPSrm; #through; case X86.RCPSSr; #through; case X86.RCPSSm; #through;
        case X86.RCPSSr_Int; #through; case X86.RCPSSm_Int; #through; case X86.ROUNDSDri; #through;
        case X86.ROUNDSDmi; #through; case X86.ROUNDSSri; #through; case X86.ROUNDSSmi; #through;
        case X86.RSQRTSSr; #through; case X86.RSQRTSSm; #through; case X86.RSQRTSSr_Int; #through;
        case X86.RSQRTSSm_Int; #through; case X86.SQRTSSr; #through; case X86.SQRTSSm; #through;
        case X86.SQRTSSr_Int; #through; case X86.SQRTSSm_Int; #through; case X86.SQRTSDr; #through;
        case X86.SQRTSDm; #through; case X86.SQRTSDr_Int; #through; case X86.SQRTSDm_Int;
            return true;
    }
    return false;
}

// hasUndefRegUpdate (the non-VEX forms)
x86_has_undef_reg_update :: (opc: u32, op_num: s64) -> bool {
    if opc == {
        case X86.MMX_PUNPCKHBWrr; #through; case X86.MMX_PUNPCKHWDrr; #through; case X86.MMX_PUNPCKHDQrr; #through;
        case X86.MMX_PUNPCKLBWrr; #through; case X86.MMX_PUNPCKLWDrr; #through; case X86.MMX_PUNPCKLDQrr; #through;
        case X86.MOVHLPSrr; #through; case X86.PACKSSWBrr; #through; case X86.PACKUSWBrr; #through;
        case X86.PACKSSDWrr; #through; case X86.PACKUSDWrr; #through; case X86.PUNPCKHBWrr; #through;
        case X86.PUNPCKLBWrr; #through; case X86.PUNPCKHWDrr; #through; case X86.PUNPCKLWDrr; #through;
        case X86.PUNPCKHDQrr; #through; case X86.PUNPCKLDQrr; #through; case X86.PUNPCKHQDQrr; #through;
        case X86.PUNPCKLQDQrr; #through; case X86.SHUFPDrri; #through; case X86.SHUFPSrri;
            return op_num == 2;
    }
    return false;
}

// MachineInstr::readsRegister(Reg, TRI): a use (not undef... readsReg) overlapping Reg
bfd_reads_register :: (i: Mi, reg: Mreg) -> bool {
    for k: 0..mi_num_operands(i)-1 {
        o := mi_op(i, k);
        if o.kind != .REGISTER || (o.flags & MO_DEF) || o.reg == 0 continue;
        if x86_regs_overlap(o.reg, reg) return true;
    }
    return false;
}

// getPartialRegUpdateClearance
x86_partial_reg_update_clearance :: (i: Mi, op_num: s64) -> u32 {
    if op_num != 0 return 0;
    if !x86_has_partial_reg_update(mfn.instrs[i].opcode) return 0;
    if bfd_reads_register(i, mi_op(i, 0).reg) return 0;
    return BFD_PARTIAL_REG_UPDATE_CLEARANCE;
}

// getUndefRegClearance
x86_undef_reg_clearance :: (i: Mi, op_num: s64) -> u32 {
    o := mi_op(i, op_num);
    if mreg_is_physical(o.reg) && x86_has_undef_reg_update(mfn.instrs[i].opcode, op_num) return BFD_UNDEF_REG_CLEARANCE;
    return 0;
}

// MachineInstr::killsRegister(Reg, TRI): a killed use of Reg or a super-register
bfd_kills_register :: (i: Mi, reg: Mreg) -> bool {
    for k: 0..mi_num_operands(i)-1 {
        o := mi_op(i, k);
        if o.kind != .REGISTER || (o.flags & MO_DEF) || !(o.flags & MO_KILL) || o.reg == 0 continue;
        if x86_is_sub_register_eq(o.reg, reg) return true;
    }
    return false;
}

// breakPartialRegDependency (no AVX: XORPSrr for VR128, XOR32rr for GR32 / GR64)
x86_break_partial_reg_dependency :: (i: Mi, op_num: s64) {
    reg := mi_op(i, op_num).reg;
    if bfd_kills_register(i, reg) return;
    b := mfn.instrs[i].parent;
    dl := mfn.instrs[i].debug_loc;
    if x86_rc_contains(X86.VR128RegClassID, reg) {
        x := mc_build_before(b, i, X86.XORPSrr, dl);
        mi_add_reg(x, reg, MO_DEF);
        mi_add_reg(x, reg, MO_UNDEF);
        mi_add_reg(x, reg, MO_UNDEF);
        ra_mi_add_register_killed(i, reg, true);
    } else if x86_rc_contains(X86.GR64RegClassID, reg) {
        xr := x86_get_sub_reg(reg, X86.sub_32bit);
        x := mc_build_before(b, i, X86.XOR32rr, dl);
        mi_add_reg(x, xr, MO_DEF);
        mi_add_reg(x, xr, MO_UNDEF);
        mi_add_reg(x, xr, MO_UNDEF);
        mi_add_reg(x, reg, MO_IMPLICIT_DEF);
        ra_mi_add_register_killed(i, reg, true);
    } else if x86_rc_contains(X86.GR32RegClassID, reg) {
        x := mc_build_before(b, i, X86.XOR32rr, dl);
        mi_add_reg(x, reg, MO_DEF);
        mi_add_reg(x, reg, MO_UNDEF);
        mi_add_reg(x, reg, MO_UNDEF);
        ra_mi_add_register_killed(i, reg, true);
    }
}

// ---------------------------------------------------------------- the pass

Bfd :: struct {
    rda: Rda;
    undef_reads: [..] struct { i: Mi; op: s64; };
    alloc_order: [..] [] u16;   // RegisterClassInfo (Rev = true)
    min_size: bool;
}

bfd_alloc_order :: (bfd: *Bfd, rc: u32) -> [] u16 {
    if bfd.alloc_order.count == 0 {
        array_resize(*bfd.alloc_order, X86.NUM_REG_CLASSES);
        reserved: [..] bool; reserved.allocator = temp;
        ra_init_reserved(*reserved);
        csr_alias := NewArray(X86.NUM_TARGET_REGS, bool,, allocator = temp);
        for r: ra_callee_saved_regs() for a: x86_reg_aliases(r) csr_alias[a] = true;
        for c: 0..X86.NUM_REG_CLASSES-1 {
            raw := x86_rc_raw_allocation_order(cast(u32) c, true, rev = true);
            order: [..] u16; order.allocator = temp;
            tail: [..] u16; tail.allocator = temp;
            k := raw.count - 1;
            while k >= 0 {   // reverse_conditionally(RawOrder, Reverse)
                r := raw[k]; k -= 1;
                if reserved[r] continue;
                if csr_alias[r] array_add(*tail, r); else array_add(*order, r);
            }
            for tail array_add(*order, it);
            bfd.alloc_order[c] = order;
        }
    }
    return bfd.alloc_order[rc];
}

// pickBestRegisterForUndef: true when the undef operand now has a true dependency
bfd_pick_best_register_for_undef :: (bfd: *Bfd, i: Mi, op: s64, pref: u32) -> bool {
    if mi_op(i, op).tied_to != 0 return false;   // isRegTiedToDefOperand
    if !(mi_op(i, op).flags & MO_RENAMABLE) return false;
    original := mi_op(i, op).reg;
    rc := mcid_op_reg_class(mfn.instrs[i].opcode, cast(u32) op, 1);
    assert(rc >= 0, "Not a valid register class");
    for k: 0..mi_num_operands(i)-1 {
        o := mi_op(i, k);
        if o.kind != .REGISTER || (o.flags & MO_DEF) continue;   // all_uses
        if (o.flags & MO_UNDEF) || !x86_rc_contains(cast(u32) rc, o.reg) continue;
        ra_mo_set_reg(mi_op_id(i, op), o.reg);
        return true;
    }
    max_clearance: s32 = 0;
    max_reg := original;
    for r: bfd_alloc_order(bfd, cast(u32) rc) {
        c := rda_get_clearance(*bfd.rda, i, r);
        if c <= max_clearance continue;
        max_clearance = c;
        max_reg = r;
        if max_clearance > cast(s32) pref break;
    }
    if max_reg != original ra_mo_set_reg(mi_op_id(i, op), max_reg);
    return false;
}

bfd_should_break_dependence :: (bfd: *Bfd, i: Mi, op: s64, pref: u32) -> bool {
    return cast(s32) pref > rda_get_clearance(*bfd.rda, i, mi_op(i, op).reg);
}

bfd_process_defs :: (bfd: *Bfd, i: Mi) {
    opc := mfn.instrs[i].opcode;
    nd := cast(s64) mcid_num_defs(opc);
    nops := cast(s64) mcid_num_operands(opc);
    for k: nd..nops-1 {
        if k >= mi_num_operands(i) break;
        o := mi_op(i, k);
        if o.kind != .REGISTER || o.reg == 0 || (o.flags & MO_DEF) || !(o.flags & MO_UNDEF) continue;
        pref := x86_undef_reg_clearance(i, k);
        if pref {
            had_true := bfd_pick_best_register_for_undef(bfd, i, k, pref);
            if !had_true && bfd_should_break_dependence(bfd, i, k, pref) array_add(*bfd.undef_reads, .{i, k});
        }
    }
    if bfd.min_size return;
    e := ifx mcid_is_variadic(opc) then mi_num_operands(i) else nd;
    for k: 0..e-1 {
        o := mi_op(i, k);
        if o.kind != .REGISTER || o.reg == 0 || !(o.flags & MO_DEF) continue;
        pref := x86_partial_reg_update_clearance(i, k);
        if pref && bfd_should_break_dependence(bfd, i, k, pref) x86_break_partial_reg_dependency(i, k);
    }
}

// processUndefReads
bfd_process_undef_reads :: (bfd: *Bfd, b: Mbb) {
    if bfd.undef_reads.count == 0 return;
    if bfd.min_size return;
    live_regs := NewArray(X86.NUM_TARGET_REGS, bool,, allocator = temp);
    lpr_init_live_outs_no_pristines(live_regs, b);
    top := bfd.undef_reads[bfd.undef_reads.count - 1];
    i := mbb(b).last;
    while i != MI_NONE {
        lpr_step_backward(live_regs, i);
        if top.i == i {
            if !live_regs[mi_op(top.i, top.op).reg] x86_break_partial_reg_dependency(top.i, top.op);
            bfd.undef_reads.count -= 1;
            if bfd.undef_reads.count == 0 return;
            top = bfd.undef_reads[bfd.undef_reads.count - 1];
        }
        i = mfn.instrs[i].prev;
    }
}

// LivePhysRegs over a per-register bool set (contains = the register's own bit, as LivePhysRegs stores registers
// and their sub-registers): addLiveOutsNoPristines and stepBackward
lpr_add_reg :: (live: [] bool, r: Mreg) { live[r] = true; for x86_reg_subregs(r) live[it] = true; }
lpr_remove_reg :: (live: [] bool, r: Mreg) { for a: x86_reg_aliases(r) live[a] = false; }
lpr_init_live_outs_no_pristines :: (live: [] bool, b: Mbb) {
    for s: mbb(b).succs for li: mbb(s).live_ins lpr_add_reg(live, li.reg);
    // addLiveOutsNoPristines: a return block also gets the callee-saved registers that were saved/restored
    // (CSI with isRestored()) and the registers the return uses are implicit uses of the return itself
    if mbb(b).succs.count == 0 && mbb_is_return_block(b) && mfn.frame.csi_valid {
        for mfn.frame.csi if it.restored lpr_add_reg(live, it.reg);
    }
}
lpr_step_backward :: (live: [] bool, i: Mi) {
    // remove defs (and regmask clobbers), then add uses
    for k: 0..mi_num_operands(i)-1 {
        o := mi_op(i, k);
        if o.kind == .REGISTER && (o.flags & MO_DEF) && o.reg != 0 lpr_remove_reg(live, o.reg);
        if o.kind == .REGISTER_MASK {
            mo := mi_op_id(i, k);
            for r: 1..X86.NUM_TARGET_REGS-1 if live[r] && ra_regmask_clobbers(mo, cast(u32) r) live[r] = false;
        }
    }
    for k: 0..mi_num_operands(i)-1 {
        o := mi_op(i, k);
        if o.kind == .REGISTER && !(o.flags & MO_DEF) && o.reg != 0 && ra_mo_reads_reg(mi_op_id(i, k)) lpr_add_reg(live, o.reg);
    }
}

pr_break_false_deps_run :: () {
    bfd := New(Bfd,, temp);
    bfd.undef_reads.allocator = temp;
    bfd.alloc_order.allocator = temp;
    bfd.min_size = fn_has_fn_attr(mfn.ir_func, .MinSize);
    rda_compute(*bfd.rda);
    reachable := NewArray(mfn.blocks.count, bool,, allocator = temp);
    po: [..] Mbb; po.allocator = temp;
    mcfg_post_order(mfn.first_block, *po);   // depth_first_ext marks the same set
    for po reachable[it] = true;
    b := mfn.first_block;
    while b != MI_NONE {
        if reachable[b] {
            bfd.undef_reads.count = 0;
            i := mbb(b).first;
            while i != MI_NONE {
                n := mfn.instrs[i].next;
                if !mi_is_debug_instr(i) bfd_process_defs(bfd, i);
                i = n;
            }
            bfd_process_undef_reads(bfd, b);
        }
        b = mbb(b).next;
    }
}
