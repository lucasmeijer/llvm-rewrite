// X86AvoidStoreForwardingBlocks ("x86-avoid-sfb"): a 16-byte load+store copy whose load is blocked by a smaller
// store into its range is split into smaller copies around the blocking stores. Runs before register allocation
// (SSA). Ported from llvm/lib/Target/X86/X86AvoidStoreForwardingBlocks.cpp; only the SSE forms (MOVUPS/MOVAPS)
// exist without AVX. Alias analysis: aa.jai's default AA (BasicAA, ScopedNoAliasAA, TBAA), as llc's codegen AA.

SFB_INSPECTION_LIMIT :: 20;   // -x86-sfb-inspection-limit

sfb_is_xmm_load :: (o: u32) -> bool { return o == X86.MOVUPSrm || o == X86.MOVAPSrm; }
sfb_is_blocked_pair :: (ld: u32, st: u32) -> bool { return sfb_is_xmm_load(ld) && (st == X86.MOVUPSmr || st == X86.MOVAPSmr); }
sfb_is_blocking_store_inst :: (o: u32) -> bool {
    return o == X86.MOV64mr || o == X86.MOV64mi32 || o == X86.MOV32mr || o == X86.MOV32mi || o == X86.MOV16mr ||
           o == X86.MOV16mi || o == X86.MOV8mr || o == X86.MOV8mi;
}

sfb_addr_offset :: (i: Mi) -> s64 {
    opc := mfn.instrs[i].opcode;
    a := x86_get_memory_operand_no(opc);
    assert(a != -1, "Expected Memory Operand");
    return a + x86_get_operand_bias(opc);
}
sfb_base :: (i: Mi) -> *Mach_Operand { return mi_op(i, sfb_addr_offset(i) + 0); }
sfb_disp :: (i: Mi) -> *Mach_Operand { return mi_op(i, sfb_addr_offset(i) + 3); }

// isRelevantAddressingMode
sfb_is_relevant_addressing_mode :: (i: Mi) -> bool {
    a := sfb_addr_offset(i);
    base := mi_op(i, a); scale := mi_op(i, a + 1); index := mi_op(i, a + 2); disp := mi_op(i, a + 3); seg := mi_op(i, a + 4);
    if !((base.kind == .REGISTER && base.reg != 0) || base.kind == .FRAME_INDEX) return false;
    if disp.kind != .IMMEDIATE return false;
    if scale.imm != 1 return false;
    if !(index.kind == .REGISTER && index.reg == 0) return false;
    if !(seg.kind == .REGISTER && seg.reg == 0) return false;
    return true;
}

// findPotentialBlockers
sfb_find_potential_blockers :: (ld: Mi, out: *[..] Mi) {
    count := 0;
    p := mfn.instrs[ld].prev;
    while p != MI_NONE {
        defer p = mfn.instrs[p].prev;
        if mcid_is_meta(mfn.instrs[p].opcode) continue;
        count += 1;
        if count >= SFB_INSPECTION_LIMIT break;
        if mcid_is_call(mfn.instrs[p].opcode) return;
        array_add(out, p);
    }
    if count < SFB_INSPECTION_LIMIT {
        limit_left := SFB_INSPECTION_LIMIT - count;
        for pb: mbb(mfn.instrs[ld].parent).preds {
            pc := 0;
            q := mbb(pb).last;
            while q != MI_NONE {
                defer q = mfn.instrs[q].prev;
                if mcid_is_meta(mfn.instrs[q].opcode) continue;
                pc += 1;
                if pc >= limit_left break;
                if mcid_is_call(mfn.instrs[q].opcode) break;
                array_add(out, q);
            }
        }
    }
}

// MachineFunction::getMachineMemOperand(MMO, Offset, Size)
sfb_mmo_at :: (m: Mach_Mem_Operand, offset: s64, size: s64) -> Mach_Mem_Operand {
    r := m;
    r.offset += offset;
    r.mem_ty = llt_scalar(cast(u32) size * 8);
    r.size_unknown = false;
    return r;
}

// buildCopy
sfb_build_copy :: (ld: Mi, nld: u32, ld_disp: s64, st: Mi, nst: u32, st_disp: s64, size: s64, offset: s64) {
    b := mfn.instrs[ld].parent;
    lmmo := mfn.mem_operands[mfn.instrs[ld].mem_ops[0]];
    smmo := mfn.mem_operands[mfn.instrs[st].mem_ops[0]];
    reg1 := mri_create_vreg(cast(u32) mcid_op_reg_class(nld, 0, 1));
    nl := mc_build_before(b, ld, nld, mfn.instrs[ld].debug_loc);
    mi_add_reg(nl, reg1, MO_DEF);
    fl_add_copy(nl, sfb_base(ld).*);
    mi_add_imm(nl, 1); mi_add_reg(nl, 0); mi_add_imm(nl, ld_disp); mi_add_reg(nl, 0);
    mi_add_mem_operand(nl, sfb_mmo_at(lmmo, offset, size));
    if sfb_base(ld).kind == .REGISTER sfb_base(nl).flags &= ~MO_KILL;
    st_inst := st;
    pv := mfn.instrs[st].prev;
    while pv != MI_NONE && mi_is_debug_instr(pv) pv = mfn.instrs[pv].prev;
    if pv == ld st_inst = ld;
    ns := mc_build_before(b, st_inst, nst, mfn.instrs[st_inst].debug_loc);
    fl_add_copy(ns, sfb_base(st).*);
    mi_add_imm(ns, 1); mi_add_reg(ns, 0); mi_add_imm(ns, st_disp); mi_add_reg(ns, 0);
    mi_add_reg(ns, reg1);
    mi_add_mem_operand(ns, sfb_mmo_at(smmo, offset, size));
    if sfb_base(st).kind == .REGISTER sfb_base(ns).flags &= ~MO_KILL;
    src_kill := (mi_op(st, 5).flags & MO_KILL) != 0;
    if src_kill mi_op(ns, 5).flags |= MO_KILL; else mi_op(ns, 5).flags &= ~MO_KILL;
}

// buildCopies (no YMM forms without AVX)
sfb_build_copies :: (size_in: s64, ld: Mi, ld_disp_in: s64, st: Mi, st_disp_in: s64, offset_in: s64) {
    size := size_in; ld_disp := ld_disp_in; st_disp := st_disp_in; offset := offset_in;
    while size > 0 {
        n: s64; lo: u32; so: u32;
        if size >= 8 { n = 8; lo = X86.MOV64rm; so = X86.MOV64mr; }
        else if size >= 4 { n = 4; lo = X86.MOV32rm; so = X86.MOV32mr; }
        else if size >= 2 { n = 2; lo = X86.MOV16rm; so = X86.MOV16mr; }
        else { n = 1; lo = X86.MOV8rm; so = X86.MOV8mr; }
        size -= n;
        sfb_build_copy(ld, lo, ld_disp, st, so, st_disp, n, offset);
        ld_disp += n; st_disp += n; offset += n;
    }
}

// updateKillStatus
sfb_update_kill_status :: (ld: Mi, st: Mi) {
    ld_base := sfb_base(ld).*; st_base := sfb_base(st).*;
    pv := mfn.instrs[st].prev;
    while pv != MI_NONE && mi_is_debug_instr(pv) pv = mfn.instrs[pv].prev;
    if ld_base.kind == .REGISTER {
        last_load := mfn.instrs[ld].prev;
        if pv == ld last_load = mfn.instrs[last_load].prev;
        o := sfb_base(last_load);
        if ld_base.flags & MO_KILL o.flags |= MO_KILL; else o.flags &= ~MO_KILL;
    }
    if st_base.kind == .REGISTER {
        s := st;
        if pv == ld s = ld;
        o := sfb_base(mfn.instrs[s].prev);
        if st_base.flags & MO_KILL o.flags |= MO_KILL; else o.flags &= ~MO_KILL;
    }
}

Sfb_Disp_Size :: struct { disp: s64; size: s64; }   // std::map<int64_t, unsigned>, kept sorted by disp

sfb_reg_size_in_bytes :: (ld: Mi) -> s64 {
    rc := mcid_op_reg_class(mfn.instrs[ld].opcode, 0, 1);
    return cast(s64) x86_rc_reg_size_bits(cast(u32) rc) / 8;
}

// breakBlockedCopies
sfb_break_blocked_copies :: (ld: Mi, st: Mi, m: [] Sfb_Disp_Size) {
    ld_disp_imm := sfb_disp(ld).imm;
    st_disp_imm := sfb_disp(st).imm;
    offset: s64 = 0;
    ld_disp1 := ld_disp_imm; st_disp1 := st_disp_imm;
    delta := st_disp_imm - ld_disp_imm;
    for e: m {
        ld_disp2 := e.disp;
        st_disp2 := e.disp + delta;
        size2 := e.size;
        if ld_disp2 < ld_disp1 {
            ov := ld_disp1 - ld_disp2;
            ld_disp2 += ov; st_disp2 += ov; size2 -= ov;
        }
        size1 := ld_disp2 - ld_disp1;
        sfb_build_copies(size1, ld, ld_disp1, st, st_disp1, offset);
        sfb_build_copies(size2, ld, ld_disp2, st, st_disp2, offset + size1);
        ld_disp1 = ld_disp2 + size2;
        st_disp1 = st_disp2 + size2;
        offset += size1 + size2;
    }
    size3 := (ld_disp_imm + sfb_reg_size_in_bytes(ld)) - ld_disp1;
    sfb_build_copies(size3, ld, ld_disp1, st, st_disp1, offset);
}

sfb_mmo_volatile_or_atomic :: (m: Mach_Mem_Operand) -> bool { return (m.flags & MMO_VOLATILE) != 0 || m.ordering != 0; }

// alias(Op1, Op2)
sfb_alias :: (aar: *Aa_Results, a: Mach_Mem_Operand, b: Mach_Mem_Operand) -> bool {
    if a.ptr_kind != .IR_VALUE || b.ptr_kind != .IR_VALUE || a.ptr_value == NONE || b.ptr_value == NONE return true;
    mmo_bytes :: (m: Mach_Mem_Operand) -> s64 { return cast(s64) (m.mem_ty.bits / 8) * cast(s64) max(m.mem_ty.elems, 1); }
    min_off := min(a.offset, b.offset);
    oa := mmo_bytes(a) + a.offset - min_off;
    ob := mmo_bytes(b) + b.offset - min_off;
    ta: AA_Tags; ta.tbaa = a.tbaa; ta.tbaa_struct = a.tbaa_struct; ta.scope = a.scope; ta.noalias = a.noalias;
    tb: AA_Tags; tb.tbaa = b.tbaa; tb.tbaa_struct = b.tbaa_struct; tb.scope = b.scope; tb.noalias = b.noalias;
    r := aa_alias(aa_query_new(aar), mloc(a.ptr_value, cast(u64) oa, ta), mloc(b.ptr_value, cast(u64) ob, tb));
    return r.kind != AR_NO;
}

pr_avoid_sfb_run :: () {
    if mfn.first_block == MI_NONE return;
    aar_v: Aa_Results;
    have_aar := false;
    pairs: [..] [2] Mi; pairs.allocator = temp;
    b := mfn.first_block;
    while b != MI_NONE {
        i := mbb(b).first;
        while i != MI_NONE {
            defer i = mfn.instrs[i].next;
            if !sfb_is_xmm_load(mfn.instrs[i].opcode) continue;
            def := mi_op(i, 0).reg;
            if !mri_has_one_non_dbg_use(def) continue;
            for st: ra_vreg_use_nodbg_instrs(def) {
                if mfn.instrs[st].parent == b && sfb_is_blocked_pair(mfn.instrs[i].opcode, mfn.instrs[st].opcode) &&
                   sfb_is_relevant_addressing_mode(i) && sfb_is_relevant_addressing_mode(st) &&
                   mfn.instrs[i].mem_ops.count == 1 && mfn.instrs[st].mem_ops.count == 1 {
                    lm := mfn.mem_operands[mfn.instrs[i].mem_ops[0]];
                    sm := mfn.mem_operands[mfn.instrs[st].mem_ops[0]];
                    if sfb_mmo_volatile_or_atomic(lm) || sfb_mmo_volatile_or_atomic(sm) continue;
                    if !have_aar { aar_v = aa_results_for(mfn.ir_func); have_aar = true; }
                    if !sfb_alias(*aar_v, lm, sm) array_add(*pairs, .[i, st]);
                }
            }
        }
        b = mbb(b).next;
    }
    removal: [..] Mi; removal.allocator = temp;
    for pr: pairs {
        ld := pr[0];
        ld_disp := sfb_disp(ld).imm;
        m: [..] Sfb_Disp_Size; m.allocator = temp;
        blockers: [..] Mi; blockers.allocator = temp;
        sfb_find_potential_blockers(ld, *blockers);
        for pb: blockers {
            if !sfb_is_blocking_store_inst(mfn.instrs[pb].opcode) || !sfb_is_relevant_addressing_mode(pb) || mfn.instrs[pb].mem_ops.count != 1 continue;
            pb_disp := sfb_disp(pb).imm;
            pmm := mfn.mem_operands[mfn.instrs[pb].mem_ops[0]];
            pb_size := cast(s64) (pmm.mem_ty.bits / 8);
            // hasSameBaseOpValue
            lb := sfb_base(ld); pbb := sfb_base(pb);
            same := false;
            if (lb.kind == .REGISTER) == (pbb.kind == .REGISTER) {
                if lb.kind == .REGISTER same = lb.reg == pbb.reg; else same = lb.index == pbb.index;
            }
            ld_size := sfb_reg_size_in_bytes(ld);
            if same && pb_disp >= ld_disp && pb_disp <= ld_disp + (ld_size - pb_size) {
                // updateBlockingStoresDispSizeMap
                found := false;
                for * m if it.disp == pb_disp { found = true; if it.size > pb_size it.size = pb_size; break; }
                if !found {
                    k := 0;
                    while k < m.count && m[k].disp < pb_disp k += 1;
                    array_insert_at(*m, .{pb_disp, pb_size}, k);
                }
            }
        }
        if m.count == 0 continue;
        st := pr[1];
        // removeRedundantBlockingStores
        if m.count > 1 {
            stack: [..] Sfb_Disp_Size; stack.allocator = temp;
            for cur: m {
                while stack.count {
                    prev := stack[stack.count - 1];
                    if cur.disp + cur.size > prev.disp + prev.size break;
                    stack.count -= 1;
                }
                array_add(*stack, cur);
            }
            // re-inserted into the map: sorted by disp, unique
            m.count = 0;
            for s: stack {
                dup := false;
                for m if it.disp == s.disp { dup = true; break; }
                if dup continue;
                k := 0;
                while k < m.count && m[k].disp < s.disp k += 1;
                array_insert_at(*m, s, k);
            }
        }
        sfb_break_blocked_copies(ld, st, m);
        sfb_update_kill_status(ld, st);
        array_add(*removal, ld);
        array_add(*removal, st);
    }
    for removal mi_erase(it);
}
