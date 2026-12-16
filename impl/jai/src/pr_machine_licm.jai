// MachineLICM after register allocation ("machinelicm", PreRegAlloc = false): HoistRegionPostRA / ProcessMI /
// HoistPostRA / AddToLiveIns, plus the shared IsLICMCandidate / IsGuaranteedToExecute /
// InitializeLoadsHoistableLoops / getOrCreatePreheader. Ported from llvm/lib/CodeGen/MachineLICM.cpp; the pre-RA
// mode is jai_l5_ssa's ms_licm.jai (whose helpers ms_is_load_from_stack_slot / mbb_split_critical_edge are reused).

Plicm :: struct {
    allowed_to_hoist_loads: [] bool;   // AllowedToHoistLoads by Loop_Id
    speculation: u8;                   // 0 unknown, 1 SpeculateTrue, 2 SpeculateFalse
    changed: bool;
}

PLICM_NO_FI :: -0x8000_0000;

// InitializeLoadsHoistableLoops
plicm_init_loads_hoistable :: (p: *Plicm) {
    p.allowed_to_hoist_loads = NewArray(mloops.loops.count, bool,, allocator = temp);
    pre: [..] Loop_Id; pre.allocator = temp;
    wl: [..] Loop_Id; wl.allocator = temp;
    for mloops.top_level array_add(*wl, it);
    while wl.count {
        l := pop(*wl);
        p.allowed_to_hoist_loads[l] = true;
        array_add(*pre, l);
        for li_subloops(mloops, l) array_add(*wl, it);
    }
    for < l: pre {
        for b: mloop_blocks(l) {
            if !p.allowed_to_hoist_loads[l] continue;
            i := mbb(b).first;
            while i != MI_NONE {
                if mi_is_load_fold_barrier(i) || mi_may_store(i) || mi_is_call(i) || (mi_may_load(i) && mi_has_ordered_memory_ref(i)) {
                    x := l;
                    while x != NONE { p.allowed_to_hoist_loads[x] = false; x = mloop_parent(x); }
                    break;
                }
                i = mfn.instrs[i].next;
            }
        }
    }
}

// mayLoadFromGOTOrConstantPool
plicm_may_load_from_got_or_cp :: (i: Mi) -> bool {
    if mfn.instrs[i].mem_ops.count == 0 return true;
    for mfn.instrs[i].mem_ops {
        k := mfn.mem_operands[it].ptr_kind;
        if k == .GOT || k == .CONSTANT_POOL return true;
    }
    return false;
}

// IsGuaranteedToExecute
plicm_is_guaranteed_to_execute :: (p: *Plicm, b: Mbb, l: Loop_Id) -> bool {
    if p.speculation != 0 return p.speculation == 2;
    if b != mloop_header(l) {
        exits: [..] Mbb; exits.allocator = temp;
        mloop_exiting_blocks(l, *exits);
        for e: exits if !mdt_dominates(b, e) { p.speculation = 1; return false; }
    }
    p.speculation = 2;
    return true;
}

// IsLICMCandidate (isInvariantStore needs isCallerPreservedPhysReg, false on X86; TII->shouldHoist is true)
plicm_is_licm_candidate :: (p: *Plicm, i: Mi, l: Loop_Id) -> bool {
    dont_move_across_store := !p.allowed_to_hoist_loads[l];
    if !mi_is_safe_to_move(i, *dont_move_across_store) return false;
    if mi_may_load(i) && !plicm_may_load_from_got_or_cp(i) && !plicm_is_guaranteed_to_execute(p, mfn.instrs[i].parent, l) return false;
    if mi_is_convergent(i) return false;
    return true;
}

Plicm_Candidate :: struct { mi: Mi; def: Mreg; fi: s64; }

// applyBitsNotInRegMaskToRegUnitsMask
plicm_apply_regmask :: (clobbers: [] bool, mask_index: s64) {
    mask := mfn.reg_masks[mask_index];
    for r: 1..X86.NUM_TARGET_REGS-1 if !((mask[r / 32] >> (r % 32)) & 1) for u: x86_reg_regunits(cast(u32) r) clobbers[u] = true;
}

// InstructionStoresToFI
plicm_instruction_stores_to_fi :: (i: Mi, fi: s64) -> bool {
    if !mi_may_store(i) return false;
    if mfn.instrs[i].mem_ops.count == 0 return true;
    for mfn.instrs[i].mem_ops {
        m := mfn.mem_operands[it];
        if !(m.flags & MMO_STORE) || m.ptr_kind != .FIXED_STACK continue;
        if m.ptr_fi == fi return true;
    }
    return false;
}

// ProcessMI
plicm_process_mi :: (p: *Plicm, i: Mi, defs: [] bool, clobbers: [] bool, stored_fis: *[..] s64, cands: *[..] Plicm_Candidate, l: Loop_Id) {
    ruled_out := false;
    has_non_invariant_use := false;
    def: Mreg = 0;
    for k: 0..mi_num_operands(i)-1 {
        o := mi_op(i, k);
        if o.kind == .FRAME_INDEX {
            fi := o.index;
            if !array_find(stored_fis.*, fi) && mfi_object(fi).is_spill_slot && plicm_instruction_stores_to_fi(i, fi) array_add(stored_fis, fi);
            has_non_invariant_use = true;
            continue;
        }
        if o.kind == .REGISTER_MASK { plicm_apply_regmask(clobbers, o.index); continue; }
        if o.kind != .REGISTER || o.reg == 0 continue;
        if !(o.flags & MO_DEF) {
            if !has_non_invariant_use for u: x86_reg_regunits(o.reg) if defs[u] || clobbers[u] { has_non_invariant_use = true; break; }
            continue;
        }
        if !(o.flags & MO_DEAD) {
            if def != 0 ruled_out = true; else def = o.reg;
        }
        for u: x86_reg_regunits(o.reg) {
            if defs[u] { clobbers[u] = true; ruled_out = true; }
            else if clobbers[u] ruled_out = true;
            defs[u] = true;
        }
    }
    if def != 0 && !ruled_out {
        fi := ms_is_load_from_stack_slot(i);
        if (!has_non_invariant_use && plicm_is_licm_candidate(p, i, l)) || (fi != MS_NO_FI && mfi_object(fi).is_spill_slot)
            array_add(cands, .{i, def, ifx fi != MS_NO_FI then fi else PLICM_NO_FI});
    }
}

// getOrCreatePreheader
plicm_get_or_create_preheader :: (p: *Plicm, l: Loop_Id) -> Mbb {
    pre := mloop_preheader(l);
    if pre != MI_NONE return pre;
    pred := mloop_predecessor(l);
    if pred != MI_NONE {
        nb := mbb_split_critical_edge(pred, mloop_header(l));
        if nb != MI_NONE p.changed = true;
        return nb;
    }
    return MI_NONE;
}

// AddToLiveIns
plicm_add_to_live_ins :: (r: Mreg, l: Loop_Id) {
    for b: mloop_blocks(l) {
        if !mbb_is_live_in(b, r) mbb_add_live_in(b, r);
        i := mbb(b).first;
        while i != MI_NONE {
            for k: 0..mi_num_operands(i)-1 {
                o := mi_op(i, k);
                if o.kind == .REGISTER && !(o.flags & MO_DEF) && o.reg != 0 && x86_regs_overlap(r, o.reg) o.flags &= ~MO_KILL;
            }
            i = mfn.instrs[i].next;
        }
    }
}

// HoistRegionPostRA (the loop is looked up again by its header after a preheader split recomputed the loops)
plicm_hoist_region_post_ra :: (p: *Plicm, header: Mbb) {
    l := plicm_outer_loop_of_header(header);
    pre := plicm_get_or_create_preheader(p, l);
    if pre == MI_NONE return;
    if mloop_preheader(l) == MI_NONE {
        // the split created the preheader: recompute the dominator tree and loops (Loop_Ids change)
        mdt_compute(); mloop_compute();
        l = plicm_outer_loop_of_header(header);
        old := p.allowed_to_hoist_loads;
        plicm_init_loads_hoistable(p);
    }
    nu := X86_NUM_REG_UNITS;
    defs := NewArray(nu, bool,, allocator = temp);
    clobbers := NewArray(nu, bool,, allocator = temp);
    cands: [..] Plicm_Candidate; cands.allocator = temp;
    stored_fis: [..] s64; stored_fis.allocator = temp;
    for b: mloop_blocks(l) {
        ml := mloop_for(b);
        if ml != NONE && mbb(mloop_header(ml)).is_eh_pad continue;
        for li: mbb(b).live_ins for u: x86_reg_regunits(li.reg) defs[u] = true;
        // getBeginClobberMask: only EH funclet entries
        if mbb(b).is_eh_pad {
            for u: x86_reg_regunits(X86.RAX) clobbers[u] = true;   // getExceptionPointerRegister
            for u: x86_reg_regunits(X86.RDX) clobbers[u] = true;   // getExceptionSelectorRegister
        }
        p.speculation = 0;
        i := mbb(b).first;
        while i != MI_NONE { plicm_process_mi(p, i, defs, clobbers, *stored_fis, *cands, l); i = mfn.instrs[i].next; }
    }
    term_rus := NewArray(nu, bool,, allocator = temp);
    ti := mbb_first_terminator(pre);
    if ti != MI_NONE for k: 0..mi_num_operands(ti)-1 {
        o := mi_op(ti, k);
        if o.kind == .REGISTER && o.reg != 0 for u: x86_reg_regunits(o.reg) term_rus[u] = true;
    }
    for c: cands {
        if c.fi != PLICM_NO_FI && array_find(stored_fis, c.fi) continue;
        safe := true;
        for u: x86_reg_regunits(c.def) if clobbers[u] || term_rus[u] { safe = false; break; }
        if !safe continue;
        for k: 0..mi_num_operands(c.mi)-1 {
            o := mi_op(c.mi, k);
            if o.kind != .REGISTER || (o.flags & MO_DEF) || o.reg == 0 continue;
            for u: x86_reg_regunits(o.reg) if defs[u] || clobbers[u] { safe = false; break; }
            if !safe break;
        }
        if !safe continue;
        // HoistPostRA
        mi_move_before(c.mi, pre, mbb_first_terminator(pre));
        mi(c.mi).debug_loc = NONE;
        plicm_add_to_live_ins(c.def, l);
        p.changed = true;
    }
}

// the outermost loop whose header is `h` (the top-level loop of the worklist)
plicm_outer_loop_of_header :: (h: Mbb) -> Loop_Id {
    l := mloop_for(h);
    while l != NONE && mloop_header(l) != h l = mloop_parent(l);
    while l != NONE && mloop_parent(l) != NONE && mloop_header(mloop_parent(l)) == h l = mloop_parent(l);
    return l;
}

pr_machine_licm_run :: () {
    if mfn.first_block == MI_NONE return;
    mdt_compute();
    mloop_compute();
    if mloops.top_level.count == 0 return;
    p := New(Plicm,, temp);
    plicm_init_loads_hoistable(p);   // HoistConstLoads
    headers: [..] Mbb; headers.allocator = temp;
    for mloops.top_level array_add(*headers, mloop_header(it));
    while headers.count {
        h := pop(*headers);
        plicm_hoist_region_post_ra(p, h);
    }
}
