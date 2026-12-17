// TwoAddressInstructionPass at -O1+ with LiveVariables (no LiveIntervals: llc's default pipeline runs it right after
// PHI elimination with LV available): port of llvm/lib/CodeGen/TwoAddressInstructionPass.cpp.
// tryInstructionTransform (commuting, three-address conversion, rescheduling) and the SrcRegMap/DstRegMap copy
// tracking are active. Not ported: unfolding a folded load (needs the X86 memory-fold tables; the transform is
// skipped, which only costs a copy), STATEPOINT (fails loudly elsewhere), bundles, LIS updates.
// The -O0 variant stays in ra_phi_two_addr.jai.

Ra_Two_Addr :: struct {
    mbb: Mbb;
    distance: [..] u32;           // DistanceMap by Mi; 0 = absent (distances start at 1)
    distance_touched: [..] Mi;
    processed: [..] bool;         // by Mi
    processed_touched: [..] Mi;
    src_reg_map: Table(Mreg, Mreg);
    dst_reg_map: Table(Mreg, Mreg);
}

ta_dist_get :: (t: *Ra_Two_Addr, m: Mi) -> u32 { return ifx cast(s64) m < t.distance.count then t.distance[m] else 0; }
ta_dist_set :: (t: *Ra_Two_Addr, m: Mi, d: u32) {
    while t.distance.count <= cast(s64) m array_add(*t.distance, 0);
    if t.distance[m] == 0 array_add(*t.distance_touched, m);
    t.distance[m] = d;
}
// DenseMap::insert: no overwrite
ta_dist_insert :: (t: *Ra_Two_Addr, m: Mi, d: u32) { if ta_dist_get(t, m) == 0 ta_dist_set(t, m, d); }
ta_dist_erase :: (t: *Ra_Two_Addr, m: Mi) { if cast(s64) m < t.distance.count t.distance[m] = 0; }
ta_processed :: (t: *Ra_Two_Addr, m: Mi) -> bool { return cast(s64) m < t.processed.count && t.processed[m]; }
// Processed.insert(MI).second
ta_processed_insert :: (t: *Ra_Two_Addr, m: Mi) -> bool {
    while t.processed.count <= cast(s64) m array_add(*t.processed, false);
    if t.processed[m] return false;
    t.processed[m] = true;
    array_add(*t.processed_touched, m);
    return true;
}

ta_regs_overlap :: (a: Mreg, b: Mreg) -> bool {
    if a == b return true;
    if !ra_is_physical(a) || !ra_is_physical(b) return false;
    return x86_regs_overlap(a, b);
}

ta_get_single_def :: (t: *Ra_Two_Addr, reg: Mreg) -> Mi {
    ret := MI_NONE;
    for d: ra_vreg_def_instrs(reg) {
        if ra_mi_parent(d) != t.mbb || mi(d).opcode == X86.DBG_VALUE continue;
        if ret == MI_NONE ret = d;
        else if ret != d return MI_NONE;
    }
    return ret;
}

// findRegisterDefOperandIdx(Reg, TRI) (isDead=false, Overlap=false)
ta_find_register_def_operand_idx :: (m: Mi, reg: Mreg) -> s64 {
    if ra_nops(m) for k: 0..ra_nops(m)-1 {
        o := ra_op(m, k);
        if !ra_mo_is_reg(o) || !ra_mo_is_def(o) continue;
        r := ra_mo_reg(o);
        found := r == reg;
        if !found && ra_is_physical(reg) && ra_is_physical(r) found = x86_is_sub_register(r, reg);
        if found return k;
    }
    return -1;
}

ta_get_tied_use :: (def_reg: Mreg, m: Mi) -> bool, u32 {
    idx := ta_find_register_def_operand_idx(m, def_reg);
    if idx < 0 return false, 0;
    o := ra_op(m, cast(u32) idx);
    if !ra_mo_is_reg(o) || !ra_mo_is_def(o) || !ra_mo_is_tied(o) return false, 0;
    return true, ra_mi_find_tied_operand_idx(m, cast(u32) idx);
}

ta_is_rev_copy_chain :: (t: *Ra_Two_Addr, from: Mreg, to: Mreg, max_len: s64) -> bool {
    tmp := from;
    for 0..max_len-1 {
        d := ta_get_single_def(t, tmp);
        if d == MI_NONE return false;
        if mi(d).opcode == X86.COPY tmp = ra_mo_reg(ra_op(d, 1));
        else {
            ok, tied := ta_get_tied_use(tmp, d);
            if !ok return false;
            tied_reg := ra_mo_reg(ra_op(d, tied));
            if tied_reg == tmp return false;
            tmp = tied_reg;
        }
        if tmp == to return true;
    }
    return false;
}

ta_no_use_after_last_def :: (t: *Ra_Two_Addr, reg: Mreg, dist: u32) -> bool, u32 {
    last_def: u32 = 0;
    last_use := dist;
    for o: lis_reg_operands(reg) {
        m := mfn.operands[o].parent;
        if ra_mi_parent(m) != t.mbb || mi(m).opcode == X86.DBG_VALUE continue;
        d := ta_dist_get(t, m);
        if d == 0 continue;
        if !ra_mo_is_def(o) && d < last_use last_use = d;
        if ra_mo_is_def(o) && d > last_def last_def = d;
    }
    return !(last_use > last_def && last_use < dist), last_def;
}

ta_is_copy_to_reg :: (m: Mi) -> bool, src: Mreg, dst: Mreg, src_phys: bool, dst_phys: bool {
    opc := mi(m).opcode;
    src, dst: Mreg;
    if opc == X86.COPY || opc == X86.SUBREG_TO_REG { dst = ra_mo_reg(ra_op(m, 0)); src = ra_mo_reg(ra_op(m, 1)); }
    else if opc == X86.INSERT_SUBREG { dst = ra_mo_reg(ra_op(m, 0)); src = ra_mo_reg(ra_op(m, 2)); }
    else return false, 0, 0, false, false;
    return true, src, dst, ra_is_physical(src), ra_is_physical(dst);
}

// isPlainlyKilled(MI, Reg) without LIS: MI->killsRegister(Reg)
ta_is_plainly_killed_reg :: (m: Mi, reg: Mreg) -> bool {
    if ra_nops(m) for k: 0..ra_nops(m)-1 {
        o := ra_op(m, k);
        if !ra_mo_is_reg(o) || ra_mo_is_def(o) || !ra_mo_is_kill(o) continue;
        if ra_mo_reg(o) == reg return true;
    }
    return false;
}
ta_is_plainly_killed :: (o: Mo) -> bool { return ra_mo_is_kill(o) || ta_is_plainly_killed_reg(mfn.operands[o].parent, ra_mo_reg(o)); }

ta_is_killed :: (m_in: Mi, reg_in: Mreg, allow_false_positives: bool) -> bool {
    def_mi := m_in;
    reg := reg_in;
    while true {
        if ra_is_physical(reg) && (allow_false_positives || ta_has_one_use(reg)) return true;
        if !ta_is_plainly_killed_reg(def_mi, reg) return false;
        if ra_is_physical(reg) return true;
        defs := lis_def_operands(reg);
        if defs.count != 1 return true;
        def_mi = mfn.operands[defs[0]].parent;
        ok, src, dst := ta_is_copy_to_reg(def_mi);
        if !ok return true;
        reg = src;
    }
    return false;
}
// MRI->hasOneUse(Reg) (debug uses included)
ta_has_one_use :: (reg: Mreg) -> bool {
    n := 0;
    o := mri_reg_list_head(reg);
    while o != MI_NONE { if !(mfn.operands[o].flags & MO_DEF) n += 1; o = mfn.operands[o].reg_next; }
    return n == 1;
}

ta_is_two_addr_use :: (m: Mi, reg: Mreg) -> bool, Mreg {
    if ra_nops(m) for k: 0..ra_nops(m)-1 {
        o := ra_op(m, k);
        if !ra_mo_is_reg(o) || ra_mo_is_def(o) || ra_mo_reg(o) != reg continue;
        ti: u32;
        if ra_mi_is_reg_tied_to_def_operand(m, k, *ti) return true, ra_mo_reg(ra_op(m, ti));
    }
    return false, 0;
}

ta_find_only_interesting_use :: (t: *Ra_Two_Addr, reg: Mreg) -> Mi, is_copy: bool, dst: Mreg, dst_phys: bool {
    use_op := MI_NONE;
    for o: ra_vreg_use_nodbg_operands(reg) {
        if ra_mo_is_undef(o) continue;
        m := mfn.operands[o].parent;
        if ra_mi_parent(m) != t.mbb return MI_NONE, false, 0, false;
        if ta_is_plainly_killed_reg(m, reg) use_op = o;
    }
    if use_op == MI_NONE return MI_NONE, false, 0, false;
    use_mi := mfn.operands[use_op].parent;
    ok, src, dst, sp, dp := ta_is_copy_to_reg(use_mi);
    if ok return use_mi, true, dst, dp;
    ok2, d2 := ta_is_two_addr_use(use_mi, reg);
    if ok2 return use_mi, false, d2, ra_is_physical(d2);
    if mi_is_commutable(use_mi) {
        s1: s64 = TII_COMMUTE_ANY_OPERAND_INDEX;
        s2: s64 = mo_index_in_parent(use_op);
        if tii_find_commuted_op_indices(use_mi, *s1, *s2) {
            o := ra_op(use_mi, cast(u32) s1);
            if ra_mo_is_reg(o) && !ra_mo_is_def(o) {
                ok3, d3 := ta_is_two_addr_use(use_mi, ra_mo_reg(o));
                if ok3 return use_mi, false, d3, ra_is_physical(d3);
            }
        }
    }
    return MI_NONE, false, 0, false;
}

ta_get_mapped_reg :: (reg_in: Mreg, map: *Table(Mreg, Mreg)) -> Mreg {
    reg := reg_in;
    while ra_is_virtual(reg) {
        found, v := table_find(map, reg);
        if !found return 0;
        reg = v;
    }
    if ra_is_physical(reg) return reg;
    return 0;
}

ta_regs_are_compatible :: (a: Mreg, b: Mreg) -> bool {
    if a == b return true;
    if !a || !b return false;
    return ta_regs_overlap(a, b);
}

ta_remove_map_reg_entry :: (o: Mo, map: *Table(Mreg, Mreg)) {
    srcs: [..] Mreg; srcs.allocator = temp;
    for v, k: map.* {
        if ra_is_virtual(v) continue;
        if ra_mo_is_reg(o) {
            if ta_regs_overlap(v, ra_mo_reg(o)) array_add(*srcs, k);
        } else if ra_regmask_clobbers(o, v) array_add(*srcs, k);
    }
    for srcs table_remove(map, it);
}

ta_remove_clobbered_src_reg_map :: (t: *Ra_Two_Addr, m: Mi) {
    if !t.src_reg_map.count return;   // nothing to remove (and the checks below have no side effects)
    if mi(m).opcode == X86.COPY {
        dst := ra_mo_reg(ra_op(m, 0));
        if !dst || ra_is_virtual(dst) return;
        src := ra_mo_reg(ra_op(m, 1));
        if ta_regs_are_compatible(dst, ta_get_mapped_reg(src, *t.src_reg_map)) return;
    }
    if ra_nops(m) for k: 0..ra_nops(m)-1 {
        o := ra_op(m, k);
        if ra_mo_is_regmask(o) { ta_remove_map_reg_entry(o, *t.src_reg_map); continue; }
        if !ra_mo_is_reg(o) || !ra_mo_is_def(o) continue;
        r := ra_mo_reg(o);
        if !r || ra_is_virtual(r) continue;
        ta_remove_map_reg_entry(o, *t.src_reg_map);
    }
}

ta_reg_overlaps_set :: (set: [] Mreg, reg: Mreg) -> bool {
    for set if ta_regs_overlap(it, reg) return true;
    return false;
}

ta_is_profitable_to_commute :: (t: *Ra_Two_Addr, reg_a: Mreg, reg_b: Mreg, reg_c: Mreg, m: Mi, dist: u32) -> bool {
    if !ta_is_plainly_killed_reg(m, reg_c) return false;
    to_a := ta_get_mapped_reg(reg_a, *t.dst_reg_map);
    if to_a {
        from_b := ta_get_mapped_reg(reg_b, *t.src_reg_map);
        from_c := ta_get_mapped_reg(reg_c, *t.src_reg_map);
        comp_b := from_b && ta_regs_are_compatible(from_b, to_a);
        comp_c := from_c && ta_regs_are_compatible(from_c, to_a);
        if (!from_b && comp_c) || (from_b && !comp_b && (!from_c || comp_c)) return true;
        if (!from_c && comp_b) || (from_c && !comp_c && (!from_b || comp_b)) return false;
    }
    ok_c, last_def_c := ta_no_use_after_last_def(t, reg_c, dist);
    if !ok_c return false;
    ok_b, last_def_b := ta_no_use_after_last_def(t, reg_b, dist);
    if !ok_b return true;
    if ta_is_rev_copy_chain(t, reg_c, reg_a, 10) return true;
    if ta_is_rev_copy_chain(t, reg_b, reg_a, 10) return false;
    has, commute := tii_has_commute_preference(m);
    if has return commute;
    return last_def_b && last_def_c && last_def_c > last_def_b;
}

ta_commute_instruction :: (t: *Ra_Two_Addr, m: Mi, dst_idx: u32, b_idx: u32, c_idx: u32) -> bool {
    reg_c := ra_mo_reg(ra_op(m, c_idx));
    if !tii_commute_instruction(m, b_idx, c_idx) return false;
    from_c := ta_get_mapped_reg(reg_c, *t.src_reg_map);
    if from_c {
        reg_a := ra_mo_reg(ra_op(m, dst_idx));
        table_set(*t.src_reg_map, reg_a, from_c);
    }
    return true;
}

ta_is_profitable_to_conv3addr :: (t: *Ra_Two_Addr, reg_a: Mreg, reg_b: Mreg) -> bool {
    from_b := ta_get_mapped_reg(reg_b, *t.src_reg_map);
    if !from_b return false;
    to_a := ta_get_mapped_reg(reg_a, *t.dst_reg_map);
    return to_a && !ta_regs_are_compatible(from_b, to_a);
}

ta_convert_inst_to_3addr :: (t: *Ra_Two_Addr, mi_p: *Mi, nmi_p: *Mi, reg_a: Mreg, reg_b: Mreg, dist: *u32) -> bool {
    m := mi_p.*;
    prev := ra_mi_prev(m);   // MachineInstrSpan: the instructions between prev and next(m) afterwards
    new_mi := tii_convert_to_three_address(m);
    if new_mi == MI_NONE return false;
    i := ifx prev == MI_NONE then ra_mbb_first(t.mbb) else ra_mi_next(prev);
    while i != MI_NONE && i != ra_mi_next(m) {
        ta_dist_insert(t, i, dist.*);
        dist.* += 1;
        i = ra_mi_next(i);
    }
    if m != new_mi {
        ra_mi_erase(m);
        dist.* -= 1;
    }
    mi_p.* = new_mi;
    nmi_p.* = ra_mi_next(new_mi);
    table_remove(*t.src_reg_map, reg_a);
    table_remove(*t.dst_reg_map, reg_b);
    return true;
}

ta_scan_uses :: (t: *Ra_Two_Addr, dst_reg: Mreg) {
    pairs: [..] Mreg; pairs.allocator = temp;
    reg := dst_reg;
    while true {
        use_mi, is_copy, new_reg, is_dst_phys := ta_find_only_interesting_use(t, reg);
        if use_mi == MI_NONE break;
        if is_copy && !ta_processed_insert(t, use_mi) break;
        if ta_dist_get(t, use_mi) != 0 break;
        if is_dst_phys { array_add(*pairs, new_reg); break; }
        table_set(*t.src_reg_map, new_reg, reg);
        array_add(*pairs, new_reg);
        reg = new_reg;
    }
    if pairs.count {
        to_reg := pop(*pairs);
        while pairs.count {
            from_reg := pop(*pairs);
            if !table_find_pointer(*t.dst_reg_map, from_reg) table_add(*t.dst_reg_map, from_reg, to_reg);
            to_reg = from_reg;
        }
        if !table_find_pointer(*t.dst_reg_map, dst_reg) table_add(*t.dst_reg_map, dst_reg, to_reg);
    }
}

ta_process_copy :: (t: *Ra_Two_Addr, m: Mi) {
    if ta_processed(t, m) return;
    ok, src, dst, sp, dp := ta_is_copy_to_reg(m);
    if !ok return;
    if dp && !sp {
        if !table_find_pointer(*t.dst_reg_map, src) table_add(*t.dst_reg_map, src, dst);
    } else if !dp && sp {
        if !table_find_pointer(*t.src_reg_map, dst) table_add(*t.src_reg_map, dst, src);
        ta_scan_uses(t, dst);
    }
    ta_processed_insert(t, m);
}

ta_mi_is_copy_like :: (m: Mi) -> bool { o := mi(m).opcode; return o == X86.COPY || o == X86.SUBREG_TO_REG; }

ta_reschedule_mi_below_kill :: (t: *Ra_Two_Addr, mi_p: *Mi, nmi_p: *Mi, reg: Mreg) -> bool {
    m := mi_p.*;
    if ta_dist_get(t, m) == 0 return false;
    kill_mi := lv_find_kill(lv_get_var_info(reg), t.mbb);
    if kill_mi == MI_NONE || m == kill_mi || ta_mi_is_copy_like(kill_mi) return false;
    if mi_has_unmodeled_side_effects(kill_mi) || mi_is_call(kill_mi) || mi_is_branch(kill_mi) || mi_is_terminator(kill_mi) return false;
    tw, d := ta_is_two_addr_use(kill_mi, reg);
    if tw return false;
    seen_store := true;
    if !mi_is_safe_to_move(m, *seen_store) return false;
    if (ifx mi_may_load(m) then 2 else 1) > 1 return false;   // getInstrLatency without itineraries
    uses: [..] Mreg; uses.allocator = temp;
    kills: [..] Mreg; kills.allocator = temp;
    defs: [..] Mreg; defs.allocator = temp;
    if ra_nops(m) for k: 0..ra_nops(m)-1 {
        o := ra_op(m, k);
        if !ra_mo_is_reg(o) continue;
        r := ra_mo_reg(o);
        if !r continue;
        if ra_mo_is_def(o) array_add(*defs, r);
        else {
            array_add(*uses, r);
            if r != reg && ta_is_plainly_killed(o) array_add(*kills, r);
        }
    }
    begin := m;
    after_mi := ra_mi_next(begin);
    end := after_mi;
    while end != MI_NONE {
        while end != MI_NONE && mi_is_debug_instr(end) end = ra_mi_next(end);
        if end == MI_NONE break;
        if mi(end).opcode == X86.COPY && ta_reg_overlaps_set(defs, ra_mo_reg(ra_op(end, 1)))
            array_add(*defs, ra_mo_reg(ra_op(end, 0)));
        else break;
        end = ra_mi_next(end);
    }
    num_visited := 0;
    kill_pos := ra_mi_next(kill_mi);
    o_mi := end;
    while o_mi != kill_pos {
        defer o_mi = ra_mi_next(o_mi);
        if sl_is_debug_or_pseudo(o_mi) continue;
        if num_visited > 10 return false;
        num_visited += 1;
        if mi_has_unmodeled_side_effects(o_mi) || mi_is_call(o_mi) || mi_is_branch(o_mi) || mi_is_terminator(o_mi) return false;
        if ra_nops(o_mi) for k: 0..ra_nops(o_mi)-1 {
            o := ra_op(o_mi, k);
            if !ra_mo_is_reg(o) continue;
            r := ra_mo_reg(o);
            if !r continue;
            if ra_mo_is_def(o) {
                if ta_reg_overlaps_set(uses, r) return false;
                if !ra_mo_is_dead(o) && ta_reg_overlaps_set(defs, r) return false;
            } else {
                if ta_reg_overlaps_set(defs, r) return false;
                is_kill := ta_is_plainly_killed(o);
                if r != reg && ((is_kill && ta_reg_overlaps_set(uses, r)) || ta_reg_overlaps_set(kills, r)) return false;
                if r == reg && !is_kill return false;
            }
        }
    }
    while ra_mi_prev(begin) != MI_NONE && mi_is_debug_instr(ra_mi_prev(begin)) begin = ra_mi_prev(begin);
    nmi_p.* = end;
    // MBB->splice(KillPos, MBB, Begin, End)
    i := begin;
    while i != end {
        nx := ra_mi_next(i);
        mi_splice_before(i, kill_pos);
        i = nx;
    }
    ta_dist_erase(t, m);
    lv_remove_virtual_register_killed(reg, kill_mi);
    lv_add_virtual_register_killed(reg, m);
    return true;
}

ta_is_def_too_close :: (t: *Ra_Two_Addr, reg: Mreg, dist: u32, m: Mi) -> bool {
    for d: ra_vreg_def_instrs(reg) {
        if ra_mi_parent(d) != t.mbb || ta_mi_is_copy_like(d) continue;
        if d == m return true;
        dd := ta_dist_get(t, d);
        if dd == 0 return true;
        lat: u32 = ifx mi_may_load(d) then cast(u32) 2 else 1;
        if lat > dist - dd return true;
    }
    return false;
}

ta_reschedule_kill_above_mi :: (t: *Ra_Two_Addr, mi_p: *Mi, nmi_p: *Mi, reg: Mreg) -> bool {
    m := mi_p.*;
    md := ta_dist_get(t, m);
    if md == 0 return false;
    kill_mi := lv_find_kill(lv_get_var_info(reg), t.mbb);
    if kill_mi == MI_NONE || m == kill_mi return false;
    if ta_mi_is_copy_like(kill_mi) {
        if !mi_may_load(m) return false;
        ok, cs, cd, csp, cdp := ta_is_copy_to_reg(kill_mi);
        if !ok return false;
        if cs != reg || csp || !cdp return false;
    }
    tw, d := ta_is_two_addr_use(kill_mi, reg);
    if tw return false;
    seen_store := true;
    if !mi_is_safe_to_move(kill_mi, *seen_store) return false;
    uses: [..] Mreg; uses.allocator = temp;
    kills: [..] Mreg; kills.allocator = temp;
    defs: [..] Mreg; defs.allocator = temp;
    live_defs: [..] Mreg; live_defs.allocator = temp;
    if ra_nops(kill_mi) for k: 0..ra_nops(kill_mi)-1 {
        o := ra_op(kill_mi, k);
        if !ra_mo_is_reg(o) continue;
        r := ra_mo_reg(o);
        if !ra_mo_is_def(o) {
            if !r continue;
            if ta_is_def_too_close(t, r, md, m) return false;
            is_kill := ta_is_plainly_killed(o);
            if r == reg && !is_kill return false;
            array_add(*uses, r);
            if is_kill && r != reg array_add(*kills, r);
        } else if ra_is_physical(r) {
            array_add(*defs, r);
            if !ra_mo_is_dead(o) array_add(*live_defs, r);
        }
    }
    num_visited := 0;
    o_mi := m;
    while o_mi != kill_mi {
        defer o_mi = ra_mi_next(o_mi);
        if sl_is_debug_or_pseudo(o_mi) continue;
        if num_visited > 10 return false;
        num_visited += 1;
        if mi_has_unmodeled_side_effects(o_mi) || mi_is_call(o_mi) || mi_is_branch(o_mi) || mi_is_terminator(o_mi) return false;
        other_defs: [..] Mreg; other_defs.allocator = temp;
        if ra_nops(o_mi) for k: 0..ra_nops(o_mi)-1 {
            o := ra_op(o_mi, k);
            if !ra_mo_is_reg(o) continue;
            r := ra_mo_reg(o);
            if !r continue;
            if !ra_mo_is_def(o) {
                if ta_reg_overlaps_set(defs, r) return false;
                if ta_reg_overlaps_set(kills, r) return false;
                if o_mi != m && r == reg && !ta_is_plainly_killed(o) return false;
            } else array_add(*other_defs, r);
        }
        for r: other_defs {
            if ta_reg_overlaps_set(uses, r) return false;
            if ra_is_physical(r) && ta_reg_overlaps_set(live_defs, r) return false;
            j := 0;
            while j < defs.count { if defs[j] == r array_ordered_remove_by_index(*defs, j); else j += 1; }
        }
    }
    insert_pos := m;
    while ra_mi_prev(insert_pos) != MI_NONE && mi_is_debug_instr(ra_mi_prev(insert_pos)) insert_pos = ra_mi_prev(insert_pos);
    from := kill_mi;
    to := ra_mi_next(from);
    while ra_mi_prev(from) != MI_NONE && mi_is_debug_instr(ra_mi_prev(from)) from = ra_mi_prev(from);
    i := from;
    while i != to {
        nx := ra_mi_next(i);
        mi_splice_before(i, insert_pos);
        i = nx;
    }
    nmi_p.* = ra_mi_prev(insert_pos);
    ta_dist_erase(t, m);
    lv_remove_virtual_register_killed(reg, kill_mi);
    lv_add_virtual_register_killed(reg, m);
    return true;
}

ta_try_instruction_commute :: (t: *Ra_Two_Addr, m: Mi, dst_op: u32, base_op_in: u32, base_killed_in: bool, dist: u32) -> bool {
    if !mi_is_commutable(m) return false;
    made := false;
    base_op := base_op_in;
    base_killed := base_killed_in;
    dst_reg := ra_mo_reg(ra_op(m, dst_op));
    base_reg := ra_mo_reg(ra_op(m, base_op));
    ops_num := mcid_num_operands(mi(m).opcode);
    other := mcid_num_defs(mi(m).opcode);
    while other < ops_num {
        defer other += 1;
        if other == base_op || !ra_mo_is_reg(ra_op(m, other)) continue;
        s1: s64 = base_op; s2: s64 = other;
        if !tii_find_commuted_op_indices(m, *s1, *s2) continue;
        other_reg := ra_mo_reg(ra_op(m, other));
        other_killed := ta_is_killed(m, other_reg, false);
        do_commute := !base_killed && other_killed;
        if !do_commute && ta_is_profitable_to_commute(t, dst_reg, base_reg, other_reg, m, dist) do_commute = true;
        if do_commute && ta_commute_instruction(t, m, dst_op, base_op, other) {
            made = true;
            base_reg = other_reg;
            base_killed = other_killed;
            ops_num = mcid_num_operands(mi(m).opcode);
        }
    }
    return made;
}

ta_try_instruction_transform :: (t: *Ra_Two_Addr, mi_p: *Mi, nmi_p: *Mi, src_idx: u32, dst_idx: u32, dist: *u32, should_only_commute: bool) -> bool {
    m := mi_p.*;
    reg_a := ra_mo_reg(ra_op(m, dst_idx));
    reg_b := ra_mo_reg(ra_op(m, src_idx));
    reg_b_killed := ta_is_killed(m, reg_b, true);
    if ra_is_virtual(reg_a) ta_scan_uses(t, reg_a);
    commuted := ta_try_instruction_commute(t, m, dst_idx, src_idx, reg_b_killed, dist.*);
    conv3 := mcid_has(mi(m).opcode, MCID.ConvertibleTo3Addr);
    if commuted && !conv3 return false;
    if should_only_commute return false;
    if !commuted && ta_reschedule_mi_below_kill(t, mi_p, nmi_p, reg_b) return true;
    if commuted {
        reg_b = ra_mo_reg(ra_op(m, src_idx));
        reg_b_killed = ta_is_killed(m, reg_b, true);
    }
    if conv3 {
        if !reg_b_killed || ta_is_profitable_to_conv3addr(t, reg_a, reg_b) {
            if ta_convert_inst_to_3addr(t, mi_p, nmi_p, reg_a, reg_b, dist) return true;
        }
    }
    if commuted return false;
    if ta_reschedule_kill_above_mi(t, mi_p, nmi_p, reg_b) return true;
    if mi_may_load(m) && !reg_b_killed {
        new_opc, load_reg_index := tii_get_opcode_after_memory_unfold(mi(m).opcode, true, false);
        if new_opc != 0 && mcid_num_defs(new_opc) == 1 {
            rc := mcid_op_reg_class(new_opc, load_reg_index, 0);
            reg := mri_create_vreg(cast(u32) rc);   // getAllocatableClass: the X86 load classes are allocatable
            new_mis: [..] Mi; new_mis.allocator = temp;
            if !tii_unfold_memory_operand_load(m, reg, *new_mis) return false;
            ra_mi_add_register_killed(new_mis[1], reg, false);
            b := ra_mi_parent(m);
            mbb_insert(b, m, new_mis[0]);
            mbb_insert(b, m, new_mis[1]);
            ta_dist_insert(t, new_mis[0], dist.*);
            dist.* += 1;
            ta_dist_insert(t, new_mis[1], dist.*);
            new_dst_idx := ta_find_register_def_operand_idx(new_mis[1], reg_a);   // TRI = nullptr: exact
            new_src_idx := ta_find_register_use_operand_idx(new_mis[1], reg_b);
            new_mi := new_mis[1];
            m2 := m;
            ta_try_instruction_transform(t, *new_mi, *m2, cast(u32) new_src_idx, cast(u32) new_dst_idx, dist, true);
            if ra_mo_is_kill(ra_op(new_mis[1], cast(u32) new_src_idx)) {
                if ra_nops(m) for k: 0..ra_nops(m)-1 {
                    o := ra_op(m, k);
                    if !ra_mo_is_reg(o) || !ra_is_virtual(ra_mo_reg(o)) continue;
                    r := ra_mo_reg(o);
                    if !ra_mo_is_def(o) {
                        if ra_mo_is_kill(o) {
                            if mi_kills_reg_exact(new_mis[0], r) lv_replace_kill_instruction(r, m, new_mis[0]);
                            else lv_replace_kill_instruction(r, m, new_mis[1]);
                        }
                    } else if lv_remove_virtual_register_dead(r, m) {
                        if ta_register_def_is_dead(new_mis[1], r) lv_add_virtual_register_dead(r, new_mis[1]);
                        else lv_add_virtual_register_dead(r, new_mis[0]);
                    }
                }
                lv_add_virtual_register_killed(reg, new_mis[1]);
                ra_mi_erase(m);
                ta_dist_erase(t, m);
                mi_p.* = new_mis[1];
            } else {
                ra_mi_erase(new_mis[0]);
                ra_mi_erase(new_mis[1]);
                ta_dist_erase(t, new_mis[0]);
                ta_dist_erase(t, new_mis[1]);
                dist.* -= 1;
            }
        }
    }
    return false;
}

// findRegisterUseOperandIdx(Reg, TRI=nullptr)
ta_find_register_use_operand_idx :: (m: Mi, reg: Mreg) -> s64 {
    if ra_nops(m) for k: 0..ra_nops(m)-1 {
        o := ra_op(m, k);
        if ra_mo_is_reg(o) && !ra_mo_is_def(o) && ra_mo_reg(o) == reg return k;
    }
    return -1;
}
// registerDefIsDead(Reg, TRI=nullptr)
ta_register_def_is_dead :: (m: Mi, reg: Mreg) -> bool {
    if ra_nops(m) for k: 0..ra_nops(m)-1 {
        o := ra_op(m, k);
        if ra_mo_is_reg(o) && ra_mo_is_def(o) && ra_mo_reg(o) == reg return ra_mo_is_dead(o);
    }
    return false;
}

ta_process_tied_pairs :: (t: *Ra_Two_Addr, m: Mi, pairs: [] Ra_Tied_Pair, dist: *u32) {
    is_early_clobber := false;
    for pairs if ra_mo_is_early_clobber(ra_op(m, it.dst)) is_early_clobber = true;
    removed_kill := false;
    all_uses_copied := true;
    last_copied: Mreg = 0;
    reg_b: Mreg = 0;
    sub_b: u32 = 0;
    for tp: pairs {
        reg_a := ra_mo_reg(ra_op(m, tp.dst));
        reg_b = ra_mo_reg(ra_op(m, tp.src));
        sub_b = ra_mo_subreg(ra_op(m, tp.src));
        if reg_a == reg_b { all_uses_copied = false; continue; }
        last_copied = reg_a;
        if !ra_is_virtual(reg_b) ra_fatal("cannot make instruction into two-address form");
        c := ra_build_mi(ra_mi_parent(m), m, X86.COPY);
        ra_add_reg(c, reg_a, RA_DEFINE);
        ra_add_reg(c, reg_b, 0, sub_b);
        rc := ra_vreg_class(reg_b);
        constrain := true;
        if sub_b && ra_is_virtual(reg_a) constrain = false;
        ta_dist_insert(t, c, dist.*);
        dist.* += 1;
        ta_dist_set(t, m, dist.*);
        o := ra_op(m, tp.src);
        if ta_is_plainly_killed(o) { ra_mo_set_kill(o, false); removed_kill = true; }
        if ra_is_virtual(reg_a) && ra_is_virtual(reg_b) && constrain ra_mri_constrain_reg_class(reg_a, rc);
        ra_mo_set_reg(o, reg_a);
        ra_mo_set_subreg(o, 0);
    }
    if all_uses_copied {
        remaining: u64 = 0;
        if ra_nops(m) for k: 0..ra_nops(m)-1 {
            o := ra_op(m, k);
            if !ra_mo_is_reg(o) || ra_mo_is_def(o) continue;
            if ra_mo_reg(o) == reg_b {
                if ra_mo_subreg(o) == sub_b && !is_early_clobber {
                    if ta_is_plainly_killed(o) { ra_mo_set_kill(o, false); removed_kill = true; }
                    ra_mo_set_reg(o, last_copied);
                    ra_mo_set_subreg(o, 0);
                } else {
                    remaining |= ra_sub_reg_lane_mask(ra_mo_subreg(o));
                }
            }
        }
        if removed_kill && remaining == 0 && lv_remove_kill(lv_get_var_info(reg_b), m) {
            lv_add_virtual_register_killed(reg_b, ra_mi_prev(m));
        }
        if removed_kill && remaining == 0 table_set(*t.src_reg_map, last_copied, reg_b);
    } else if removed_kill {
        if ra_nops(m) for k: 0..ra_nops(m)-1 {
            o := ra_op(m, k);
            if ra_mo_is_reg(o) && !ra_mo_is_def(o) && ra_mo_reg(o) == reg_b { ra_mo_set_kill(o, true); break; }
        }
    }
}

// eliminateRegSequence with LiveVariables
ta_eliminate_reg_sequence :: (m: Mi) -> Mi {
    dst := ra_mo_reg(ra_op(m, 0));
    used_lanes: u64 = 0;
    for u: ra_vreg_use_nodbg_operands(dst) {
        s := ra_mo_subreg(u);
        if s used_lanes |= ra_sub_reg_lane_mask(s);
    }
    first_copy := MI_NONE;
    e := ra_nops(m);
    i: u32 = 1;
    while i < e {
        defer i += 2;
        use_mo := ra_op(m, i);
        src := ra_mo_reg(use_mo);
        sub := cast(u32) ra_mo_imm(ra_op(m, i + 1));
        if ra_mo_is_undef(use_mo) {
            if (used_lanes & ra_sub_reg_lane_mask(sub)) == 0 continue;
        }
        is_kill := ra_mo_is_kill(use_mo);
        if is_kill {
            j := i + 2;
            while j < e {
                if ra_mo_reg(ra_op(m, j)) == src {
                    ra_mo_set_kill(ra_op(m, j), true);
                    ra_mo_set_kill(ra_op(m, i), false);
                    is_kill = false;
                    break;
                }
                j += 2;
            }
        }
        c := ra_build_mi(ra_mi_parent(m), m, X86.COPY);
        ra_add_reg(c, dst, RA_DEFINE | (ifx first_copy == MI_NONE then RA_UNDEF else 0), sub);
        ra_add_copy_of_operand(c, ra_op(m, i));
        if first_copy == MI_NONE first_copy = c;
        if is_kill && !ra_is_physical(src) lv_replace_kill_instruction(src, m, c);
    }
    if first_copy == MI_NONE {
        ra_mi_set_opcode(m, X86.IMPLICIT_DEF);
        while ra_nops(m) > 1 ra_mi_remove_operand(m, ra_nops(m) - 1);
        return m;
    }
    ra_mi_erase(m);
    return first_copy;
}

ra_two_address_lv_run :: () {
    t: Ra_Two_Addr;
    t.distance.allocator = temp; t.distance_touched.allocator = temp;
    t.processed.allocator = temp; t.processed_touched.allocator = temp;
    // sized once for the function's instructions (the setters still grow for instructions created on the way)
    array_resize(*t.distance, mfn.instrs.count);
    array_resize(*t.processed, mfn.instrs.count);
    groups: [..] Ra_Tied_Group; groups.allocator = temp;
    b := ra_mf_first_block();
    while b != MBB_NONE {
        t.mbb = b;
        dist: u32 = 0;
        for t.distance_touched if cast(s64) it < t.distance.count t.distance[it] = 0;
        t.distance_touched.count = 0;
        for t.processed_touched t.processed[it] = false;
        t.processed_touched.count = 0;
        // DenseMap::clear: keep the buckets unless the map grew large (it then shrinks)
        ta_map_clear :: (m: *Table(Mreg, Mreg)) {
            if m.allocated > 64 table_reset(m);
            else if m.count || m.slots_filled table_reset_keeping_memory(m);
        }
        ta_map_clear(*t.src_reg_map);
        ta_map_clear(*t.dst_reg_map);
        m := ra_mbb_first(b);
        while m != MI_NONE {
            nmi := ra_mi_next(m);
            if mi_is_debug_instr(m) { m = nmi; continue; }
            if mi(m).opcode == X86.REG_SEQUENCE m = ta_eliminate_reg_sequence(m);
            dist += 1;
            ta_dist_insert(*t, m, dist);
            ta_process_copy(*t, m);
            groups.count = 0;
            if !ra_collect_tied_operands(m, *groups) {
                ta_remove_clobbered_src_reg_map(*t, m);
                m = nmi;
                continue;
            }
            if groups.count == 1 && groups[0].pairs.count == 1 {
                src_idx := groups[0].pairs[0].src;
                dst_idx := groups[0].pairs[0].dst;
                if ra_mo_reg(ra_op(m, src_idx)) != ra_mo_reg(ra_op(m, dst_idx)) &&
                   ta_try_instruction_transform(*t, *m, *nmi, src_idx, dst_idx, *dist, false) {
                    ta_remove_clobbered_src_reg_map(*t, m);
                    m = nmi;
                    continue;
                }
            }
            for g: groups ta_process_tied_pairs(*t, m, g.pairs, *dist);
            if mi(m).opcode == X86.INSERT_SUBREG {
                sub := cast(u32) ra_mo_imm(ra_op(m, 3));
                ra_mi_remove_operand(m, 3);
                ra_mo_set_subreg(ra_op(m, 0), sub);
                ra_mo_set_undef(ra_op(m, 0), ra_mo_is_undef(ra_op(m, 1)));
                ra_mi_remove_operand(m, 1);
                ra_mi_set_opcode(m, X86.COPY);
            }
            ta_remove_clobbered_src_reg_map(*t, m);
            m = nmi;
        }
        b = ra_mbb_next(b);
    }
    deinit(*t.src_reg_map);
    deinit(*t.dst_reg_map);
}
