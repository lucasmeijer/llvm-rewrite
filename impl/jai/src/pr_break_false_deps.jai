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

// MBBReachingDefs / MBBOutRegsInfos as flat, unit-indexed rows (one row of X86_NUM_REG_UNITS s32 per block number):
// LLVM's per-unit vectors hold the (negative) incoming def first and then the block's own defs in order, so a dense
// incoming row (RDA_DEFAULT = no incoming def) plus the block's own defs (a slice of one shared list, sorted by
// (unit, def) on the first query of the block) carry the same information. The buffers live on the heap and are
// reused by every function; the result survives from x86-execution-domain-fix to break-false-deps (LLVM's pass
// manager reuses the ReachingDefInfo there too: ExecutionDomainFix preserves all analyses).
Rda :: struct {
    num_blocks: s64;
    started: [..] bool;           // by block number
    incoming: [..] s32;           // num_blocks rows
    out_valid: [..] bool;         // MBBOutRegsInfos[n] non-empty
    out_regs: [..] s32;           // num_blocks rows
    local_start: [..] s32;        // the block's own defs (>= 0): locals[local_start[n] ..][0 .. local_count[n]]
    local_count: [..] s32;
    local_sorted: [..] bool;
    locals: [..] Rda_Def;
    live_regs: [X86_NUM_REG_UNITS] s32;
    cur_instr: s32;
    inst_ids: [..] s32;           // InstIds by Mi (-1 = none)
    // the function the result belongs to (NONE = no valid result); cleared by break-false-deps after its run
    valid_func: Value_Id = NONE;
}
pr_rda: Rda;   // heap buffers, shared by all functions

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
    NU :: X86_NUM_REG_UNITS;
    r.num_blocks = nb;
    array_resize(*r.started, nb, initialize = false);
    array_resize(*r.out_valid, nb, initialize = false);
    array_resize(*r.local_start, nb, initialize = false);
    array_resize(*r.local_count, nb, initialize = false);
    array_resize(*r.local_sorted, nb, initialize = false);
    if nb {
        memset(r.started.data, 0, nb * size_of(bool));
        memset(r.out_valid.data, 0, nb * size_of(bool));
        memset(r.local_count.data, 0, nb * size_of(s32));
    }
    array_resize(*r.incoming, nb * NU, initialize = false);
    array_resize(*r.out_regs, nb * NU, initialize = false);
    r.locals.count = 0;
    array_resize(*r.inst_ids, mfn.instrs.count, initialize = false);
    if r.inst_ids.count memset(r.inst_ids.data, 0xFF, r.inst_ids.count * size_of(s32));
    for step: lt_traverse() {
        if !step.primary { rda_reprocess_block(r, step.b); continue; }
        rda_enter_block(r, step.b);
        n := mbb(step.b).number;
        r.local_start[n] = cast(s32) r.locals.count;
        i := mbb(step.b).first;
        while i != MI_NONE {
            if !mi_is_debug_instr(i) rda_process_defs(r, i);
            i = mfn.instrs[i].next;
        }
        r.local_count[n] = cast(s32) (r.locals.count - r.local_start[n]);
        r.local_sorted[n] = r.local_count[n] <= 1;
        rda_leave_block(r, step.b);
    }
    r.valid_func = mfn.ir_func;
}

rda_enter_block :: (r: *Rda, b: Mbb) {
    NU :: X86_NUM_REG_UNITS;
    n := mbb(b).number;
    r.started[n] = true;
    r.cur_instr = 0;
    live := r.live_regs.data;
    if b == mfn.first_block {
        for u: 0..NU-1 live[u] = RDA_DEFAULT;
        for li: mbb(b).live_ins for u: x86_reg_regunits(li.reg) live[u] = RDA_LIVE_IN;
    } else {
        initialized := false;
        for p: mbb(b).preds {
            pn := mbb(p).number;
            if !r.out_valid[pn] continue;
            inc := r.out_regs.data + pn * NU;
            if !initialized { memcpy(live, inc, NU * size_of(s32)); initialized = true; continue; }
            for u: 0..NU-1 { a := live[u]; c := inc[u]; live[u] = ifx c > a then c else a; }
        }
        if !initialized for u: 0..NU-1 live[u] = RDA_DEFAULT;
    }
    // the incoming defs (RDA_DEFAULT = none)
    memcpy(r.incoming.data + n * NU, live, NU * size_of(s32));
}

rda_leave_block :: (r: *Rda, b: Mbb) {
    NU :: X86_NUM_REG_UNITS;
    n := mbb(b).number;
    r.out_valid[n] = true;
    o := r.out_regs.data + n * NU;
    live := r.live_regs.data;
    cur := r.cur_instr;
    for u: 0..NU-1 { v := live[u]; o[u] = ifx v != RDA_DEFAULT then v - cur else v; }
}

// a block's own defs, sorted by (unit, def) on first use: a stable counting sort by unit (they were appended in
// increasing def order)
rda_block_locals :: (r: *Rda, n: s64) -> [] Rda_Def {
    loc: [] Rda_Def;
    loc.data = r.locals.data + r.local_start[n];
    loc.count = r.local_count[n];
    if !r.local_sorted[n] {
        r.local_sorted[n] = true;
        counts: [X86_NUM_REG_UNITS + 1] s32;
        for loc counts[it.unit + 1] += 1;
        for u: 1..X86_NUM_REG_UNITS counts[u] += counts[u - 1];
        sorted := NewArray(loc.count, Rda_Def,, allocator = temp);
        for loc { sorted[counts[it.unit]] = it; counts[it.unit] += 1; }
        memcpy(loc.data, sorted.data, loc.count * size_of(Rda_Def));
    }
    return loc;
}

rda_process_defs :: (r: *Rda, i: Mi) {
    cur := r.cur_instr;
    live := r.live_regs.data;
    for k: 0..mi_num_operands(i)-1 {
        o := mi_op(i, k);
        if o.kind != .REGISTER || o.reg == 0 || !(o.flags & MO_DEF) continue;
        for u: x86_reg_regunits(o.reg) {
            if live[u] != cur { live[u] = cur; array_add(*r.locals, .{u, cur}); }
        }
    }
    r.inst_ids[i] = cur;
    r.cur_instr = cur + 1;
}

rda_reprocess_block :: (r: *Rda, b: Mbb) {
    NU :: X86_NUM_REG_UNITS;
    n := mbb(b).number;
    assert(r.started[n], "reprocessing a block before its primary pass");
    num_insts: s32 = 0;
    i := mbb(b).first;
    while i != MI_NONE { if !mi_is_debug_instr(i) num_insts += 1; i = mfn.instrs[i].next; }
    incoming := r.incoming.data + n * NU;
    out := r.out_regs.data + n * NU;
    for p: mbb(b).preds {
        pn := mbb(p).number;
        if !r.out_valid[pn] continue;
        inc := r.out_regs.data + pn * NU;
        for u: 0..NU-1 {
            d := inc[u];
            if d == RDA_DEFAULT continue;
            // Defs.front() < 0: the incoming def (replaceFront), else prepend
            if incoming[u] != RDA_DEFAULT && incoming[u] >= d continue;
            incoming[u] = d;
            if out[u] < d - num_insts out[u] = d - num_insts;
        }
    }
}

// getReachingDef: per unit, the last def before the instruction (the incoming def, then the local ones); the max
// over the units (LLVM's DefRes carries over between units, which gives the same maximum)
rda_get_reaching_def :: (r: *Rda, i: Mi, reg: Mreg) -> s32 {
    inst_id := ifx i < r.inst_ids.count then r.inst_ids[i] else -1;
    assert(inst_id >= 0, "Unexpected machine instuction.");
    n := mbb(mfn.instrs[i].parent).number;
    latest: s32 = RDA_DEFAULT;
    if !r.started[n] return latest;
    incoming := r.incoming.data + n * X86_NUM_REG_UNITS;
    loc := rda_block_locals(r, n);
    for u: x86_reg_regunits(reg) {
        best: s32 = incoming[u];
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
    rda: *Rda;   // pr_rda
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
        c := rda_get_clearance(bfd.rda, i, r);
        if c <= max_clearance continue;
        max_clearance = c;
        max_reg = r;
        if max_clearance > cast(s32) pref break;
    }
    if max_reg != original ra_mo_set_reg(mi_op_id(i, op), max_reg);
    return false;
}

bfd_should_break_dependence :: (bfd: *Bfd, i: Mi, op: s64, pref: u32) -> bool {
    return cast(s32) pref > rda_get_clearance(bfd.rda, i, mi_op(i, op).reg);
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
    // ReachingDefInfo: reuse the one computed for x86-execution-domain-fix (it preserves all analyses)
    bfd.rda = *pr_rda;
    if pr_rda.valid_func != mfn.ir_func || mfn.ir_func == NONE rda_compute(bfd.rda);
    defer pr_rda.valid_func = NONE;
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
