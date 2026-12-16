// MachineSSAUpdater: port of llvm/lib/CodeGen/MachineSSAUpdater.cpp with the SSAUpdaterImpl algorithm
// (llvm/include/llvm/Transforms/Utils/SSAUpdaterImpl.h) specialised for machine blocks / virtual registers
// (the IR version is ssa_updater.jai). BBInfo rows live in a temp array, referenced by index (-1 = null).

Mc_Ssa_Updater :: struct {
    rc: u32;                                // RegAttrs (the register class of the value)
    avail: Table(Mbb, Mreg);                // AvailableVals
    inserted_phis: *[..] Mi;
}

mcssa_init :: (s: *Mc_Ssa_Updater, v: Mreg) {
    s.avail.allocator = temp;
    table_reset(*s.avail);
    s.rc = mri_reg_class(v);
}
mcssa_has_value :: (s: *Mc_Ssa_Updater, b: Mbb) -> bool { return table_contains(*s.avail, b); }
mcssa_add_available :: (s: *Mc_Ssa_Updater, b: Mbb, v: Mreg) { table_set(*s.avail, b, v); }
mcssa_lookup :: (s: *Mc_Ssa_Updater, b: Mbb) -> Mreg { found, v := table_find(*s.avail, b); return ifx found then v else 0; }

// InsertNewDef(Opcode, BB, I, RegAttrs)
mcssa_insert_new_def :: (s: *Mc_Ssa_Updater, opc: u32, b: Mbb, before: Mi) -> Mi {
    nv := mri_create_vreg(s.rc);
    i := ms_build(b, before, opc);
    mi_add_reg(i, nv, MO_DEF);
    return i;
}

// MachineBasicBlock::getFirstNonPHI
mbb_first_non_phi :: (b: Mbb) -> Mi {
    i := mfn.blocks[b].first;
    while i != MI_NONE && mi_is_phi(i) i = mfn.instrs[i].next;
    return i;
}

Mc_Ssa_Info :: struct {
    bb: Mbb;
    avail: Mreg;
    def: s64;
    num: s64;
    idom: s64 = -1;
    preds: [..] s64;
    phi_tag: Mi = MI_NONE;
}

Mc_Ssa_Impl :: struct {
    s: *Mc_Ssa_Updater;
    infos: [..] Mc_Ssa_Info;
    map: Table(Mbb, s64);
}

mcssai_new :: (m: *Mc_Ssa_Impl, bb: Mbb, v: Mreg) -> s64 {
    x: Mc_Ssa_Info;
    x.bb = bb; x.avail = v;
    id := m.infos.count;
    x.def = ifx v != 0 then id else -1;
    x.preds.allocator = temp;
    array_add(*m.infos, x);
    return id;
}

// GetPoisonVal: an IMPLICIT_DEF at the first non-PHI of the block
mcssa_poison :: (s: *Mc_Ssa_Updater, bb: Mbb) -> Mreg {
    d := mcssa_insert_new_def(s, X86.IMPLICIT_DEF, bb, mbb_first_non_phi(bb));
    return mi_op(d, 0).reg;
}

mcssa_value_is_new_phi :: (v: Mreg) -> Mi {
    d := mri_get_vreg_def(v);
    if d != MI_NONE && mi_is_phi(d) && mi_num_operands(d) <= 1 return d;
    return MI_NONE;
}

// SSAUpdaterImpl::GetValue
mcssai_get_value :: (s: *Mc_Ssa_Updater, bb: Mbb) -> Mreg {
    m: Mc_Ssa_Impl;
    m.s = s;
    m.infos.allocator = temp; m.map.allocator = temp;
    roots: [..] s64; roots.allocator = temp;
    wl: [..] s64; wl.allocator = temp;
    info := mcssai_new(*m, bb, 0);
    table_set(*m.map, bb, info);
    array_add(*wl, info);
    while wl.count {
        info = pop(*wl);
        for p: mfn.blocks[m.infos[info].bb].preds {
            found, pi := table_find(*m.map, p);
            if found { array_add(*m.infos[info].preds, pi); continue; }
            pv := mcssa_lookup(s, p);
            pi = mcssai_new(*m, p, pv);
            table_set(*m.map, p, pi);
            array_add(*m.infos[info].preds, pi);
            if pv != 0 { array_add(*roots, pi); continue; }
            array_add(*wl, pi);
        }
    }
    block_list: [..] s64; block_list.allocator = temp;
    pseudo := mcssai_new(*m, MI_NONE, 0);
    blk_num: s64 = 1;
    while roots.count {
        info = pop(*roots);
        m.infos[info].idom = pseudo;
        m.infos[info].num = -1;
        array_add(*wl, info);
    }
    while wl.count {
        info = wl[wl.count - 1];
        if m.infos[info].num == -2 {
            m.infos[info].num = blk_num; blk_num += 1;
            if m.infos[info].avail == 0 array_add(*block_list, info);
            wl.count -= 1;
            continue;
        }
        m.infos[info].num = -2;
        for sb: mfn.blocks[m.infos[info].bb].succs {
            found, si := table_find(*m.map, sb);
            if !found || m.infos[si].num != 0 continue;
            m.infos[si].num = -1;
            array_add(*wl, si);
        }
    }
    m.infos[pseudo].num = blk_num;
    if block_list.count == 0 {
        v := mcssa_poison(s, bb);
        table_set(*s.avail, bb, v);
        return v;
    }
    intersect :: (m: *Mc_Ssa_Impl, a_in: s64, b_in: s64) -> s64 {
        a := a_in; b := b_in;
        while a != b {
            while m.infos[a].num < m.infos[b].num { a = m.infos[a].idom; if a < 0 return b; }
            while m.infos[b].num < m.infos[a].num { b = m.infos[b].idom; if b < 0 return a; }
        }
        return a;
    }
    while true {
        changed := false;
        for < bi: block_list {
            new_idom: s64 = -1;
            for p: m.infos[bi].preds {
                if m.infos[p].num == 0 {
                    v := mcssa_poison(s, m.infos[p].bb);
                    m.infos[p].avail = v;
                    table_set(*s.avail, m.infos[p].bb, v);
                    m.infos[p].def = p;
                    m.infos[p].num = m.infos[pseudo].num;
                    m.infos[pseudo].num += 1;
                }
                if new_idom < 0 new_idom = p;
                else new_idom = intersect(*m, new_idom, p);
            }
            if new_idom >= 0 && new_idom != m.infos[bi].idom { m.infos[bi].idom = new_idom; changed = true; }
        }
        if !changed break;
    }
    def_in_frontier :: (m: *Mc_Ssa_Impl, p_in: s64, idom: s64) -> bool {
        p := p_in;
        while p != idom { if m.infos[p].def == p return true; p = m.infos[p].idom; }
        return false;
    }
    while true {
        changed := false;
        for < bi: block_list {
            if m.infos[bi].def == bi continue;
            nd := m.infos[m.infos[bi].idom].def;
            for p: m.infos[bi].preds if def_in_frontier(*m, p, m.infos[bi].idom) { nd = bi; break; }
            if nd != m.infos[bi].def { m.infos[bi].def = nd; changed = true; }
        }
        if !changed break;
    }
    // FindAvailableVals
    for bi: block_list {
        x := *m.infos[bi];
        if x.def != bi continue;
        if x.preds.count {
            singular := m.infos[m.infos[x.preds[0]].def].avail;
            ok := singular != 0;
            if ok for k: 1..x.preds.count-1 {
                pv := m.infos[m.infos[x.preds[k]].def].avail;
                if pv == 0 || pv != singular { ok = false; break; }
            }
            if ok {
                table_set(*s.avail, x.bb, singular);
                x.avail = singular;
                x.def = m.infos[x.preds[0]].def;
                continue;
            }
        }
        mcssai_find_existing_phi(*m, x.bb);
        x = *m.infos[bi];
        if x.avail != 0 continue;
        // CreateEmptyPHI
        loc := mfn.blocks[x.bb].first;
        phi := mcssa_insert_new_def(s, X86.PHI, x.bb, loc);
        x.avail = mi_op(phi, 0).reg;
        table_set(*s.avail, x.bb, x.avail);
    }
    for < bi: block_list {
        x := *m.infos[bi];
        if x.def != bi { table_set(*s.avail, x.bb, m.infos[x.def].avail); continue; }
        phi := mcssa_value_is_new_phi(x.avail);
        if phi == MI_NONE continue;
        for p: x.preds {
            pi := p;
            pred := m.infos[p].bb;
            if m.infos[pi].def != pi pi = m.infos[pi].def;
            mi_add_reg(phi, m.infos[pi].avail);
            mi_add_mbb(phi, pred);
        }
        if s.inserted_phis array_add(s.inserted_phis, phi);
    }
    found, r := table_find(*m.map, bb);
    return m.infos[m.infos[r].def].avail;
}

MCSSA_PHI_SEARCH_LIMIT :: 80;

mcssai_find_existing_phi :: (m: *Mc_Ssa_Impl, bb: Mbb) {
    tagged: [..] s64; tagged.allocator = temp;
    count := 0;
    p := mfn.blocks[bb].first;
    while p != MI_NONE && mi_is_phi(p) {
        count += 1;
        if count > MCSSA_PHI_SEARCH_LIMIT break;
        if mcssai_check_phi_matches(m, p, *tagged) {
            for t: tagged {
                phi := m.infos[t].phi_tag;
                pb := mfn.instrs[phi].parent;
                v := mi_op(phi, 0).reg;
                table_set(*m.s.avail, pb, v);
                found, bi := table_find(*m.map, pb);
                m.infos[bi].avail = v;
            }
            break;
        }
        p = mfn.instrs[p].next;
    }
}

mcssai_check_phi_matches :: (m: *Mc_Ssa_Impl, phi_in: Mi, tagged: *[..] s64) -> bool {
    cleanup :: (m: *Mc_Ssa_Impl, tagged: *[..] s64) { for tagged.* m.infos[it].phi_tag = MI_NONE; tagged.count = 0; }
    wl: [..] Mi; wl.allocator = temp;
    array_add(*wl, phi_in);
    found, pb := table_find(*m.map, mfn.instrs[phi_in].parent);
    m.infos[pb].phi_tag = phi_in;
    array_add(tagged, pb);
    while wl.count {
        phi := pop(*wl);
        k := 1;
        while k < mi_num_operands(phi) {
            inc := mi_op(phi, k).reg;
            ib := cast(Mbb) mi_op(phi, k + 1).index;
            k += 2;
            f2, pi := table_find(*m.map, ib);
            if !f2 ra_fatal("internal: MachineSSAUpdater: incoming block not in the block map");
            if m.infos[pi].def != pi pi = m.infos[pi].def;
            if m.infos[pi].avail != 0 {
                if inc == m.infos[pi].avail continue;
                cleanup(m, tagged); return false;
            }
            d := mri_get_vreg_def(inc);
            if d == MI_NONE || !mi_is_phi(d) || mfn.instrs[d].parent != m.infos[pi].bb { cleanup(m, tagged); return false; }
            if m.infos[pi].phi_tag != MI_NONE {
                if d == m.infos[pi].phi_tag continue;
                cleanup(m, tagged); return false;
            }
            m.infos[pi].phi_tag = d;
            array_add(tagged, pi);
            array_add(*wl, d);
        }
    }
    return true;
}

// GetValueAtEndOfBlockInternal
mcssa_value_at_end :: (s: *Mc_Ssa_Updater, bb: Mbb, existing_only := false) -> Mreg {
    v := mcssa_lookup(s, bb);
    if v != 0 || existing_only return v;
    return mcssai_get_value(s, bb);
}

// MachineInstr::isConstantValuePHI
mi_constant_value_phi :: (i: Mi) -> Mreg {
    if !mi_is_phi(i) return 0;
    r := mi_op(i, 1).reg;
    k := 3;
    while k < mi_num_operands(i) { if mi_op(i, k).reg != r return 0; k += 2; }
    return r;
}

// GetValueInMiddleOfBlock(BB, ExistingValueOnly)
mcssa_value_in_middle :: (s: *Mc_Ssa_Updater, bb: Mbb, existing_only := false) -> Mreg {
    if !mcssa_has_value(s, bb) return mcssa_value_at_end(s, bb, existing_only);
    if !mfn.blocks[bb].preds.count {
        if existing_only return 0;
        d := mcssa_insert_new_def(s, X86.IMPLICIT_DEF, bb, mbb_first_terminator(bb));
        return mi_op(d, 0).reg;
    }
    Pv :: struct { b: Mbb; v: Mreg; }
    pvs: [..] Pv; pvs.allocator = temp;
    singular: Mreg = 0;
    for p, k: mfn.blocks[bb].preds {
        v := mcssa_value_at_end(s, p, existing_only);
        array_add(*pvs, .{p, v});
        if k == 0 singular = v;
        else if v != singular singular = 0;
    }
    if singular return singular;
    // LookForIdenticalPHI
    x := mfn.blocks[bb].first;
    if x != MI_NONE && mi_is_phi(x) {
        lookup :: (pvs: [] Pv, b: Mbb) -> Mreg { r: Mreg = 0; for pvs if it.b == b r = it.v; return r; }
        while x != MI_NONE && mi_is_phi(x) {
            same := true;
            k := 1;
            while k < mi_num_operands(x) {
                if lookup(pvs, cast(Mbb) mi_op(x, k + 1).index) != mi_op(x, k).reg { same = false; break; }
                k += 2;
            }
            if same return mi_op(x, 0).reg;
            x = mfn.instrs[x].next;
        }
    }
    if existing_only return 0;
    phi := mcssa_insert_new_def(s, X86.PHI, bb, mfn.blocks[bb].first);
    for pvs { mi_add_reg(phi, it.v); mi_add_mbb(phi, it.b); }
    cv := mi_constant_value_phi(phi);
    if cv { mi_erase(phi); return cv; }
    if s.inserted_phis array_add(s.inserted_phis, phi);
    return mi_op(phi, 0).reg;
}

// RewriteUse(U)
mcssa_rewrite_use :: (s: *Mc_Ssa_Updater, o: Mo) {
    use_mi := mfn.operands[o].parent;
    nv: Mreg;
    if mi_is_phi(use_mi) {
        k := mo_index_in_parent(o);
        nv = mcssa_value_at_end(s, cast(Mbb) mi_op(use_mi, k + 1).index);
    } else {
        nv = mcssa_value_in_middle(s, mfn.instrs[use_mi].parent);
    }
    if nv && s.rc != NONE && !mri_constrain_reg_class(nv, s.rc) {
        ub := mfn.instrs[use_mi].parent;
        c := mcssa_insert_new_def(s, X86.COPY, ub, mbb_first_non_phi(ub));
        mi_add_reg(c, nv);
        nv = mi_op(c, 0).reg;
    }
    mo_set_reg(o, nv);
}
