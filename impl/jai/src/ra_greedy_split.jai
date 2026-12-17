// RAGreedy's live range splitting: port of the splitting parts of llvm/lib/CodeGen/RegAllocGreedy.cpp (region
// splitting with addSplitConstraints / growRegion / calcCompactRegion / splitAroundRegion, trySplitAroundHintReg,
// tryBlockSplit, tryInstructionSplit, tryLocalSplit with calcGapWeights, trySplit), plus
//   EdgeBundles        llvm/lib/CodeGen/EdgeBundles.cpp
//   SpillPlacement     llvm/lib/CodeGen/SpillPlacement.cpp
//   InterferenceCache  llvm/lib/CodeGen/InterferenceCache.cpp (computed per query instead of cached: same answers)

NO_CAND :: cast(u32) 0xFFFF_FFFF;

// ---------------------------------------------------------------- EdgeBundles

Edge_Bundles :: struct {
    ec: Int_Eq_Classes;
    blocks: [..] [..] u32;     // bundle -> block numbers
}
ebs: Edge_Bundles;

eb_init :: () {
    iec_clear(*ebs.ec);
    n := cast(u32) mfn.numbering.count;
    iec_grow(*ebs.ec, 2 * n);
    b := mfn.first_block;
    while b != MI_NONE {
        out_e := 2 * cast(u32) mfn.blocks[b].number + 1;
        for s: mfn.blocks[b].succs iec_join(*ebs.ec, out_e, 2 * cast(u32) mfn.blocks[s].number);
        b = mfn.blocks[b].next;
    }
    iec_compress(*ebs.ec);
    for * ebs.blocks array_free(it.*);
    ebs.blocks.count = 0;
    array_resize(*ebs.blocks, ebs.ec.num_classes);
    for i: 0..cast(s64) n - 1 {
        b0 := eb_get_bundle(cast(s32) i, false);
        b1 := eb_get_bundle(cast(s32) i, true);
        array_add(*ebs.blocks[b0], cast(u32) i);
        if b1 != b0 array_add(*ebs.blocks[b1], cast(u32) i);
    }
}
eb_get_bundle :: inline (n: s32, out: bool) -> u32 { return ebs.ec.ec[2 * n + (ifx out then 1 else 0)]; }
eb_num_bundles :: inline () -> u32 { return ebs.ec.num_classes; }

// ---------------------------------------------------------------- SpillPlacement

BC_DONT_CARE :: 0; BC_PREF_REG :: 1; BC_PREF_SPILL :: 2; BC_PREF_BOTH :: 3; BC_MUST_SPILL :: 4;

Block_Constraint :: struct { number: s32; entry: u8; exit: u8; changes_value: bool; }

Sp_Link :: struct { w: u64; b: u32; }
Sp_Node :: struct {
    bias_n: u64;
    bias_p: u64;
    value: s32;
    links: [..] Sp_Link;
    sum_link_weights: u64;
}


Spill_Placement :: struct {
    nodes: [..] Sp_Node;
    active: *[..] bool;           // ActiveNodes (a candidate's LiveBundles)
    todo_dense: [..] u32;         // SparseSet<unsigned> TodoList
    todo_sparse: [..] u32;
    recent_positive: [..] u32;
    block_freqs: [..] u64;        // by block number
    threshold: u64;
}
gspl: Spill_Placement;

sp_run :: () {
    n := eb_num_bundles();
    for * gspl.nodes array_free(it.links);
    gspl.nodes.count = 0;
    array_resize(*gspl.nodes, n);
    gspl.todo_dense.count = 0;
    array_resize(*gspl.todo_sparse, n);
    array_resize(*gspl.block_freqs, mfn.numbering.count);
    // setThreshold(MBFI->getEntryFreq())
    freq := mbfi_entry_freq();
    scaled := (freq >> 13) + (ifx freq & (1 << 12) then cast(u64) 1 else 0);
    gspl.threshold = max(cast(u64) 1, scaled);
    b := mfn.first_block;
    while b != MI_NONE { gspl.block_freqs[mfn.blocks[b].number] = mbfi_get_block_freq(b); b = mfn.blocks[b].next; }
}

sp_get_block_frequency :: inline (num: s32) -> u64 { return gspl.block_freqs[num]; }

todo_contains :: (n: u32) -> bool {
    i := gspl.todo_sparse[n];
    return i < cast(u32) gspl.todo_dense.count && gspl.todo_dense[i] == n;
}
todo_insert :: (n: u32) {
    if todo_contains(n) return;
    gspl.todo_sparse[n] = cast(u32) gspl.todo_dense.count;
    array_add(*gspl.todo_dense, n);
}

sp_node_clear :: (nd: *Sp_Node, threshold: u64) {
    nd.bias_n = 0; nd.bias_p = 0; nd.value = 0; nd.sum_link_weights = threshold; nd.links.count = 0;
}
sp_node_add_link :: (nd: *Sp_Node, b: u32, w: u64) {
    nd.sum_link_weights = freq_add(nd.sum_link_weights, w);
    for * nd.links if it.b == b { it.w = freq_add(it.w, w); return; }
    array_add(*nd.links, .{w, b});
}
sp_node_add_bias :: (nd: *Sp_Node, freq: u64, dir: u8) {
    if dir == {
        case BC_PREF_REG; nd.bias_p = freq_add(nd.bias_p, freq);
        case BC_PREF_SPILL; nd.bias_n = freq_add(nd.bias_n, freq);
        case BC_MUST_SPILL; nd.bias_n = 0xFFFF_FFFF_FFFF_FFFF;
    }
}
sp_node_prefer_reg :: inline (nd: *Sp_Node) -> bool { return nd.value > 0; }
sp_node_must_spill :: inline (nd: *Sp_Node) -> bool { return nd.bias_n >= freq_add(nd.bias_p, nd.sum_link_weights); }

sp_node_update :: (nd: *Sp_Node, threshold: u64) -> bool {
    sum_n := nd.bias_n;
    sum_p := nd.bias_p;
    for l: nd.links {
        v := gspl.nodes[l.b].value;
        if v == -1 sum_n = freq_add(sum_n, l.w);
        else if v == 1 sum_p = freq_add(sum_p, l.w);
    }
    before := sp_node_prefer_reg(nd);
    if sum_n >= freq_add(sum_p, threshold) nd.value = -1;
    else if sum_p >= freq_add(sum_n, threshold) nd.value = 1;
    else nd.value = 0;
    return before != sp_node_prefer_reg(nd);
}

sp_activate :: (n: u32) {
    todo_insert(n);
    if gspl.active.*[n] return;
    gspl.active.*[n] = true;
    sp_node_clear(*gspl.nodes[n], gspl.threshold);
    if ebs.blocks[n].count > 100 {
        gspl.nodes[n].bias_p = 0;
        gspl.nodes[n].bias_n = mbfi_entry_freq() >> 4;
    }
}

sp_add_constraints :: (live_blocks: [] Block_Constraint) {
    for lb: live_blocks {
        freq := gspl.block_freqs[lb.number];
        if lb.entry != BC_DONT_CARE {
            ib := eb_get_bundle(lb.number, false);
            sp_activate(ib);
            sp_node_add_bias(*gspl.nodes[ib], freq, lb.entry);
        }
        if lb.exit != BC_DONT_CARE {
            ob := eb_get_bundle(lb.number, true);
            sp_activate(ob);
            sp_node_add_bias(*gspl.nodes[ob], freq, lb.exit);
        }
    }
}

sp_add_pref_spill :: (blocks: [] u32, strong: bool) {
    for b: blocks {
        freq := gspl.block_freqs[b];
        if strong freq = freq_add(freq, freq);
        ib := eb_get_bundle(cast(s32) b, false);
        ob := eb_get_bundle(cast(s32) b, true);
        sp_activate(ib);
        sp_activate(ob);
        sp_node_add_bias(*gspl.nodes[ib], freq, BC_PREF_SPILL);
        sp_node_add_bias(*gspl.nodes[ob], freq, BC_PREF_SPILL);
    }
}

sp_add_links :: (links: [] u32) {
    for number: links {
        ib := eb_get_bundle(cast(s32) number, false);
        ob := eb_get_bundle(cast(s32) number, true);
        if ib == ob continue;
        sp_activate(ib);
        sp_activate(ob);
        freq := gspl.block_freqs[number];
        sp_node_add_link(*gspl.nodes[ib], ob, freq);
        sp_node_add_link(*gspl.nodes[ob], ib, freq);
    }
}

sp_update :: (n: u32) -> bool {
    nd := *gspl.nodes[n];
    if !sp_node_update(nd, gspl.threshold) return false;
    // getDissentingNeighbors
    for l: nd.links if nd.value != gspl.nodes[l.b].value todo_insert(l.b);
    return true;
}

sp_scan_active_bundles :: () -> bool {
    gspl.recent_positive.count = 0;
    for n: 0..gspl.active.count-1 {
        if !gspl.active.*[n] continue;
        sp_update(cast(u32) n);
        if sp_node_must_spill(*gspl.nodes[n]) continue;
        if sp_node_prefer_reg(*gspl.nodes[n]) array_add(*gspl.recent_positive, cast(u32) n);
    }
    return gspl.recent_positive.count != 0;
}

sp_iterate :: () {
    gspl.recent_positive.count = 0;
    limit := cast(s64) eb_num_bundles() * 10;
    while limit > 0 && gspl.todo_dense.count {
        limit -= 1;
        n := pop(*gspl.todo_dense);
        if !sp_update(n) continue;
        if sp_node_prefer_reg(*gspl.nodes[n]) array_add(*gspl.recent_positive, n);
    }
}

sp_prepare :: (reg_bundles: *[..] bool) {
    gspl.recent_positive.count = 0;
    gspl.todo_dense.count = 0;
    gspl.active = reg_bundles;
    reg_bundles.count = 0;
    array_resize(reg_bundles, eb_num_bundles());
    for * reg_bundles.* it.* = false;
}

sp_finish :: () -> bool {
    perfect := true;
    for n: 0..gspl.active.count-1 {
        if gspl.active.*[n] && !sp_node_prefer_reg(*gspl.nodes[n]) {
            gspl.active.*[n] = false;
            perfect = false;
        }
    }
    gspl.active = null;
    return perfect;
}

// ---------------------------------------------------------------- InterferenceCache

Intf_Cursor :: struct {
    phys: Mreg;          // 0 = no interference
    first: Slot_Index = SI_INVALID;
    last: Slot_Index = SI_INVALID;
}

ic_set_phys_reg :: (c: *Intf_Cursor, phys: Mreg) { c.phys = phys; c.first = SI_INVALID; c.last = SI_INVALID; }

// InterferenceCache: per physical register, the (first, last) interference of every block, valid while the
// LiveIntervalUnions of its register units keep their tags (LLVM's Entry::valid / revalidate).
Ic_Entry :: struct {
    unit_tags: [..] u32;
    tag: u32;
    block_tag: [..] u32;
    block_first: [..] Slot_Index;
    block_last: [..] Slot_Index;
    prev_pos: Slot_Index = SI_INVALID;   // PrevPos: the iterators below are positioned for it
    valid_gen: u64;                       // lrm_tag_gen when the unit tags were last checked / taken
    vi: [..] s64;                         // per unit: LiveIntervalUnion segment iterator
    fi: [..] s64;                         // per unit: fixed (register unit) range segment iterator
}
ic_entries: [..] Ic_Entry;       // by physical register
ic_function_gen: u32 = 1;        // bumped per function (ic_init)

ic_init :: () {
    ic_function_gen += 1;
    if ic_entries.count < X86.NUM_TARGET_REGS array_resize(*ic_entries, X86.NUM_TARGET_REGS);
}

ic_move_to_block :: (c: *Intf_Cursor, num: s32) {
    if !c.phys { c.first = SI_INVALID; c.last = SI_INVALID; return; }
    e := *ic_entries[c.phys];
    units := x86_reg_regunits(c.phys);
    nb := mfn.numbering.count;
    valid := e.block_tag.count == nb && e.unit_tags.count == units.count + 1 && e.unit_tags[units.count] == ic_function_gen;
    // the per-unit tag comparison is needed only if some union changed since this entry was last validated
    if valid && e.valid_gen != lrm_tag_gen {
        for u: units if e.unit_tags[it_index] != lrm.matrix[u].tag { valid = false; break; }
    }
    e.valid_gen = lrm_tag_gen;
    if !valid {
        e.tag += 1;
        e.unit_tags.count = 0;
        for u: units array_add(*e.unit_tags, lrm.matrix[u].tag);
        array_add(*e.unit_tags, ic_function_gen);
        e.prev_pos = SI_INVALID;
        if e.block_tag.count != nb {
            array_resize(*e.block_tag, nb);
            array_resize(*e.block_first, nb);
            array_resize(*e.block_last, nb);
            for * e.block_tag it.* = 0;
        }
    }
    if e.block_tag[num] == e.tag {
        c.first = e.block_first[num];
        c.last = e.block_last[num];
        return;
    }
    ic_update(e, c.phys, num);
    c.first = e.block_first[num];
    c.last = e.block_last[num];
}

// InterferenceCache::Entry::update: compute block `num`, and following layout blocks while they have no interference
ic_update :: (e: *Ic_Entry, phys: Mreg, num_in: s32) {
    num := num_in;
    units := x86_reg_regunits(phys);
    if e.vi.count != units.count { array_resize(*e.vi, units.count); array_resize(*e.fi, units.count); e.prev_pos = SI_INVALID; }
    b := mfn.numbering[num];
    start := sl_get_mbb_start_idx(b);
    stop := sl_get_mbb_end_idx(b);
    if e.prev_pos != start {
        if !si_is_valid(e.prev_pos) || si_lt(start, e.prev_pos) {
            for u, k: units {
                e.vi[k] = liu_find(*lrm.matrix[u], start);
                e.fi[k] = lr_find(lis_get_reg_unit(u), start);
            }
        } else {
            for u, k: units {
                e.vi[k] = liu_find(*lrm.matrix[u], start, e.vi[k]);   // advanceTo
                fr := lis_get_reg_unit(u);
                if e.fi[k] < fr.segments.count e.fi[k] = lr_advance_to(fr, e.fi[k], start);
            }
        }
        e.prev_pos = start;
    }
    rm_slots: [] Slot_Index;
    rm_bits: [] s64;
    first: Slot_Index;
    while true {
        e.block_tag[num] = e.tag;
        first = SI_INVALID;
        for u, k: units {
            un := *lrm.matrix[u];
            if e.vi[k] >= un.segs.count continue;
            si := un.segs[e.vi[k]].start;
            if si_ge(si, stop) continue;
            if !si_is_valid(first) || si_lt(si, first) first = si;
        }
        for u, k: units {
            fr := lis_get_reg_unit(u);
            if e.fi[k] >= fr.segments.count continue;
            si := fr.segments[e.fi[k]].start;
            if si_ge(si, stop) continue;
            if !si_is_valid(first) || si_lt(si, first) first = si;
        }
        rm_slots = lis_get_reg_mask_slots_in_block(num);
        rm_bits = lis_get_reg_mask_bits_in_block(num);
        limit := ifx si_is_valid(first) then first else stop;
        for i: 0..rm_slots.count-1 {
            if !si_lt(rm_slots[i], limit) break;
            if !reg_mask_preserves(mfn.reg_masks[rm_bits[i]], phys) { first = rm_slots[i]; break; }
        }
        e.prev_pos = stop;
        e.block_first[num] = first;
        e.block_last[num] = SI_INVALID;
        if si_is_valid(first) break;
        b = mfn.blocks[b].next;
        if b == MI_NONE return;
        num = mfn.blocks[b].number;
        if e.block_tag[num] == e.tag return;
        start = sl_get_mbb_start_idx(b);
        stop = sl_get_mbb_end_idx(b);
    }
    last := SI_INVALID;
    for u, k: units {
        un := *lrm.matrix[u];
        if e.vi[k] >= un.segs.count || si_ge(un.segs[e.vi[k]].start, stop) continue;
        e.vi[k] = liu_find(un, stop, e.vi[k]);   // advanceTo(Stop)
        q := e.vi[k];
        if q >= un.segs.count || si_ge(un.segs[q].start, stop) q -= 1;
        if !si_is_valid(last) || si_gt(un.segs[q].stop, last) last = un.segs[q].stop;
    }
    for u, k: units {
        fr := lis_get_reg_unit(u);
        if e.fi[k] >= fr.segments.count || si_ge(fr.segments[e.fi[k]].start, stop) continue;
        e.fi[k] = lr_advance_to(fr, e.fi[k], stop);
        q := e.fi[k];
        if q >= fr.segments.count || si_ge(fr.segments[q].start, stop) q -= 1;
        if !si_is_valid(last) || si_gt(fr.segments[q].end, last) last = fr.segments[q].end;
    }
    lim := ifx si_is_valid(last) then last else start;
    i := rm_slots.count;
    while i > 0 && si_gt(si_dead_slot(rm_slots[i-1]), lim) {
        if !reg_mask_preserves(mfn.reg_masks[rm_bits[i-1]], phys) { last = si_dead_slot(rm_slots[i-1]); break; }
        i -= 1;
    }
    e.block_last[num] = last;
}

// moveToBlock: InterferenceCache::Entry::update for one block
ic_compute_block :: (c: *Intf_Cursor, num: s32) {
    c.first = SI_INVALID;
    c.last = SI_INVALID;
    if !c.phys return;
    b := mfn.numbering[num];
    start := sl_get_mbb_start_idx(b);
    stop := sl_get_mbb_end_idx(b);
    units := x86_reg_regunits(c.phys);
    first := SI_INVALID;
    for u: units {
        un := *lrm.matrix[u];
        p := liu_find(un, start);
        if p >= un.segs.count continue;
        s := un.segs[p].start;
        if si_ge(s, stop) continue;
        if !si_is_valid(first) || si_lt(s, first) first = s;
    }
    for u: units {
        fr := lis_get_reg_unit(u);
        p := lr_find(fr, start);
        if p >= fr.segments.count continue;
        s := fr.segments[p].start;
        if si_ge(s, stop) continue;
        if !si_is_valid(first) || si_lt(s, first) first = s;
    }
    rm_slots := lis_get_reg_mask_slots_in_block(num);
    rm_bits := lis_get_reg_mask_bits_in_block(num);
    limit := ifx si_is_valid(first) then first else stop;
    for i: 0..rm_slots.count-1 {
        if !si_lt(rm_slots[i], limit) break;
        mask := mfn.reg_masks[rm_bits[i]];
        if !reg_mask_preserves(mask, c.phys) { first = rm_slots[i]; break; }
    }
    c.first = first;
    if !si_is_valid(first) return;
    last := SI_INVALID;
    for u: units {
        un := *lrm.matrix[u];
        p := liu_find(un, start);
        if p >= un.segs.count || si_ge(un.segs[p].start, stop) continue;
        q := liu_find(un, stop, p);   // advanceTo(Stop)
        if q >= un.segs.count || si_ge(un.segs[q].start, stop) q -= 1;
        e := un.segs[q].stop;
        if !si_is_valid(last) || si_gt(e, last) last = e;
    }
    for u: units {
        fr := lis_get_reg_unit(u);
        p := lr_find(fr, start);
        if p >= fr.segments.count || si_ge(fr.segments[p].start, stop) continue;
        q := lr_advance_to(fr, p, stop);
        if q >= fr.segments.count || si_ge(fr.segments[q].start, stop) q -= 1;
        e := fr.segments[q].end;
        if !si_is_valid(last) || si_gt(e, last) last = e;
    }
    lim := ifx si_is_valid(last) then last else start;
    i := rm_slots.count;
    while i > 0 && si_gt(si_dead_slot(rm_slots[i-1]), lim) {
        mask := mfn.reg_masks[rm_bits[i-1]];
        if !reg_mask_preserves(mask, c.phys) { last = si_dead_slot(rm_slots[i-1]); break; }
        i -= 1;
    }
    c.last = last;
}
ic_has_interference :: inline (c: *Intf_Cursor) -> bool { return si_is_valid(c.first); }

IC_MAX_CURSORS :: 32;

// ---------------------------------------------------------------- GlobalSplitCandidate

Global_Split_Candidate :: struct {
    phys: Mreg;
    intv_idx: u32;
    intf: Intf_Cursor;
    live_bundles: [..] bool;
    active_blocks: [..] u32;
}

Greedy_Split_State :: struct {
    global_cand: [..] Global_Split_Candidate;
    bundle_cand: [..] u32;
    split_constraints: [..] Block_Constraint;
}
gss: Greedy_Split_State;

gsc_reset :: (c: *Global_Split_Candidate, phys: Mreg) {
    c.phys = phys;
    c.intv_idx = 0;
    ic_set_phys_reg(*c.intf, phys);
    c.live_bundles.count = 0;
    c.active_blocks.count = 0;
}

gsc_get_bundles :: (c: *Global_Split_Candidate, b: *[..] u32, cand: u32) -> u32 {
    count: u32 = 0;
    for i: 0..c.live_bundles.count-1 {
        if !c.live_bundles[i] continue;
        if b.*[i] == NO_CAND { b.*[i] = cand; count += 1; }
    }
    return count;
}

gsc_copy :: (dst: *Global_Split_Candidate, src: *Global_Split_Candidate) {
    dst.phys = src.phys;
    dst.intv_idx = src.intv_idx;
    dst.intf = src.intf;
    array_copy(*dst.live_bundles, src.live_bundles);
    array_copy(*dst.active_blocks, src.active_blocks);
}

split_init :: () {
    ipa_reset(*gsa.ipa);
    ic_init();
    eb_init();
    sp_run();
    if gss.global_cand.count < 32 array_resize(*gss.global_cand, 32);
}

// RegisterClassInfo::isProperSubClass
rci_is_proper_sub_class :: (rc: u32) -> bool {
    super := x86_largest_legal_super_class(rc);
    return super != rc && rci_get_num_allocatable_regs(super) > rci_get_num_allocatable_regs(rc);
}

// ---------------------------------------------------------------- region splitting

ga_add_split_constraints :: (intf: *Intf_Cursor, cost: *u64) -> bool {
    ub := gsa.use_blocks;
    gss.split_constraints.count = 0;
    array_resize(*gss.split_constraints, ub.count);
    static_cost: u64 = 0;
    for * bi: ub {
        bc := *gss.split_constraints[it_index];
        bc.number = mfn.blocks[bi.mbb].number;
        ic_move_to_block(intf, bc.number);
        bc.entry = ifx bi.live_in then cast(u8) BC_PREF_REG else BC_DONT_CARE;
        bc.exit = ifx bi.live_out && mfn.instrs[sl_get_instruction_from_index(bi.last_instr)].opcode != X86.IMPLICIT_DEF
                  then cast(u8) BC_PREF_REG else BC_DONT_CARE;
        bc.changes_value = si_is_valid(bi.first_def);
        if !ic_has_interference(intf) continue;
        ins := 0;
        if bi.live_in {
            if si_le(intf.first, sl_get_mbb_start_idx(bi.mbb)) { bc.entry = BC_MUST_SPILL; ins += 1; }
            else if si_lt(intf.first, bi.first_instr) { bc.entry = BC_PREF_SPILL; ins += 1; }
            else if si_lt(intf.first, bi.last_instr) ins += 1;
            if (bc.entry == BC_MUST_SPILL || bc.entry == BC_PREF_SPILL) &&
               si_is_earlier_instr(bi.first_instr, sa_get_first_split_point(bc.number))
                return false;
        }
        if bi.live_out {
            if si_ge(intf.last, sa_get_last_split_point_num(bc.number)) { bc.exit = BC_MUST_SPILL; ins += 1; }
            else if si_gt(intf.last, bi.last_instr) { bc.exit = BC_PREF_SPILL; ins += 1; }
            else if si_gt(intf.last, bi.first_instr) ins += 1;
        }
        while ins > 0 { static_cost = freq_add(static_cost, sp_get_block_frequency(bc.number)); ins -= 1; }
    }
    cost.* = static_cost;
    sp_add_constraints(gss.split_constraints);
    return sp_scan_active_bundles();
}

ga_add_through_constraints :: (intf: *Intf_Cursor, blocks: [] u32) -> bool {
    GROUP :: 8;
    bcs: [GROUP] Block_Constraint;
    tbs: [GROUP] u32;
    b := 0; t := 0;
    for number: blocks {
        ic_move_to_block(intf, cast(s32) number);
        if !ic_has_interference(intf) {
            tbs[t] = number;
            t += 1;
            if t == GROUP { sp_add_links(array_view(tbs, 0, t)); t = 0; }
            continue;
        }
        bcs[b].number = cast(s32) number;
        mbb := mfn.numbering[number];
        first_nd := mfn.blocks[mbb].first;
        while first_nd != MI_NONE && mi_is_debug_instr(first_nd) first_nd = mfn.instrs[first_nd].next;
        if first_nd != MI_NONE && si_is_earlier_instr(sl_get_instruction_index(first_nd), sa_get_first_split_point(cast(s32) number))
            return false;
        bcs[b].entry = ifx si_le(intf.first, sl_get_mbb_start_idx(mbb)) then cast(u8) BC_MUST_SPILL else BC_PREF_SPILL;
        bcs[b].exit = ifx si_ge(intf.last, sa_get_last_split_point_num(cast(s32) number)) then cast(u8) BC_MUST_SPILL else BC_PREF_SPILL;
        b += 1;
        if b == GROUP { sp_add_constraints(array_view(bcs, 0, b)); b = 0; }
    }
    sp_add_constraints(array_view(bcs, 0, b));
    sp_add_links(array_view(tbs, 0, t));
    return true;
}

ga_grow_region :: (cand: *Global_Split_Candidate) -> bool {
    todo: [..] bool; todo.allocator = temp;
    array_copy(*todo, gsa.through_blocks);
    added_to := 0;
    budget: u64 = 10000;
    while true {
        new_bundles: [..] u32; new_bundles.allocator = temp;
        array_copy(*new_bundles, gspl.recent_positive);
        if ga_debug { print("\n  JAIDBG recent:"); for new_bundles print(" %", it); }
        for bundle: new_bundles {
            blocks := ebs.blocks[bundle];
            if cast(u64) blocks.count >= budget return false;
            budget -= cast(u64) blocks.count;
            for block: blocks {
                if !todo[block] continue;
                todo[block] = false;
                array_add(*cand.active_blocks, block);
            }
        }
        if cand.active_blocks.count == added_to break;
        new_blocks := array_view(cand.active_blocks, added_to, cand.active_blocks.count - added_to);
        if ga_debug { print(" new:"); for new_blocks print(" %", it); }
        if cand.phys {
            if !ga_add_through_constraints(*cand.intf, new_blocks) return false;
        } else {
            pref_spill := true;
            if gsa.looks_like_loop_iv && new_blocks.count >= 2 {
                l := mloop_for(mfn.numbering[new_blocks[0]]);
                if l != NONE && mfn.blocks[mloop_header(l)].number == cast(s32) new_blocks[0] {
                    all := true;
                    for k: 1..new_blocks.count-1 if mloop_for(mfn.numbering[new_blocks[k]]) != l { all = false; break; }
                    if all pref_spill = false;
                }
            }
            if pref_spill sp_add_pref_spill(new_blocks, true);
        }
        added_to = cand.active_blocks.count;
        sp_iterate();
    }
    return true;
}

ga_calc_compact_region :: (cand: *Global_Split_Candidate) -> bool {
    if !gsa.num_through_blocks return false;
    gsc_reset(cand, 0);
    sp_prepare(*cand.live_bundles);
    cost: u64;
    if !ga_add_split_constraints(*cand.intf, *cost) return false;
    if !ga_grow_region(cand) return false;
    sp_finish();
    for cand.live_bundles if it return true;
    return false;
}

ga_calc_block_split_cost :: () -> u64 {
    cost: u64 = 0;
    for * bi: gsa.use_blocks {
        number := mfn.blocks[bi.mbb].number;
        cost = freq_add(cost, sp_get_block_frequency(number));
        if bi.live_in && bi.live_out && si_is_valid(bi.first_def) cost = freq_add(cost, sp_get_block_frequency(number));
    }
    return cost;
}

ga_calc_global_split_cost :: (cand: *Global_Split_Candidate) -> u64 {
    global_cost: u64 = 0;
    lb := cand.live_bundles;
    for * bi: gsa.use_blocks {
        bc := *gss.split_constraints[it_index];
        reg_in := lb[eb_get_bundle(bc.number, false)];
        reg_out := lb[eb_get_bundle(bc.number, true)];
        ins := 0;
        ic_move_to_block(*cand.intf, bc.number);
        if bi.live_in && reg_in != (bc.entry == BC_PREF_REG) ins += 1;
        if bi.live_out && reg_out != (bc.exit == BC_PREF_REG) ins += 1;
        while ins > 0 { global_cost = freq_add(global_cost, sp_get_block_frequency(bc.number)); ins -= 1; }
    }
    for number: cand.active_blocks {
        reg_in := lb[eb_get_bundle(cast(s32) number, false)];
        reg_out := lb[eb_get_bundle(cast(s32) number, true)];
        if !reg_in && !reg_out continue;
        if reg_in && reg_out {
            ic_move_to_block(*cand.intf, cast(s32) number);
            if ic_has_interference(*cand.intf) {
                global_cost = freq_add(global_cost, sp_get_block_frequency(cast(s32) number));
                global_cost = freq_add(global_cost, sp_get_block_frequency(cast(s32) number));
            }
            continue;
        }
        global_cost = freq_add(global_cost, sp_get_block_frequency(cast(s32) number));
    }
    return global_cost;
}

ga_split_around_region :: (lre: *Live_Range_Edit, used_cands: [] u32) {
    num_global_intvs := cast(u32) lre_size(lre);
    reg := gsa.cur_li.reg;
    single_instrs := rci_is_proper_sub_class(mri_reg_class(reg));
    for * bi: gsa.use_blocks {
        number := mfn.blocks[bi.mbb].number;
        intv_in: u32 = 0; intv_out: u32 = 0;
        intf_in := SI_INVALID; intf_out := SI_INVALID;
        if bi.live_in {
            cand_in := gss.bundle_cand[eb_get_bundle(number, false)];
            if cand_in != NO_CAND {
                cand := *gss.global_cand[cand_in];
                intv_in = cand.intv_idx;
                ic_move_to_block(*cand.intf, number);
                intf_in = cand.intf.first;
            }
        }
        if bi.live_out {
            cand_out := gss.bundle_cand[eb_get_bundle(number, true)];
            if cand_out != NO_CAND {
                cand := *gss.global_cand[cand_out];
                intv_out = cand.intv_idx;
                ic_move_to_block(*cand.intf, number);
                intf_out = cand.intf.last;
            }
        }
        if !intv_in && !intv_out {
            if sa_should_split_single_block(bi, single_instrs) se_split_single_block(bi);
            continue;
        }
        if intv_in && intv_out se_split_live_through_block(number, intv_in, intf_in, intv_out, intf_out);
        else if intv_in se_split_reg_in_block(bi, intv_in, intf_in);
        else se_split_reg_out_block(bi, intv_out, intf_out);
    }
    todo: [..] bool; todo.allocator = temp;
    array_copy(*todo, gsa.through_blocks);
    for used: used_cands {
        blocks := gss.global_cand[used].active_blocks;
        for number: blocks {
            if !todo[number] continue;
            todo[number] = false;
            intv_in: u32 = 0; intv_out: u32 = 0;
            intf_in := SI_INVALID; intf_out := SI_INVALID;
            cand_in := gss.bundle_cand[eb_get_bundle(cast(s32) number, false)];
            if cand_in != NO_CAND {
                cand := *gss.global_cand[cand_in];
                intv_in = cand.intv_idx;
                ic_move_to_block(*cand.intf, cast(s32) number);
                intf_in = cand.intf.first;
            }
            cand_out := gss.bundle_cand[eb_get_bundle(cast(s32) number, true)];
            if cand_out != NO_CAND {
                cand := *gss.global_cand[cand_out];
                intv_out = cand.intv_idx;
                ic_move_to_block(*cand.intf, cast(s32) number);
                intf_out = cand.intf.last;
            }
            if !intv_in && !intv_out continue;
            se_split_live_through_block(cast(s32) number, intv_in, intf_in, intv_out, intf_out);
        }
    }
    intv_map: [..] u32; intv_map.allocator = temp;
    se_finish(*intv_map);
    orig_blocks := sa_get_num_live_blocks();
    for i: 0..lre_size(lre)-1 {
        r := lre_get(lre, i);
        if ga_get_or_init_stage(r) != .NEW continue;
        if intv_map[i] == 0 { ga_set_stage(r, .SPILL); continue; }
        if intv_map[i] < num_global_intvs {
            if sa_count_live_blocks(lis_get_interval(r)) >= orig_blocks ga_set_stage(r, .SPLIT2);
            continue;
        }
    }
}

ga_calculate_region_split_cost_around_reg :: (phys: Mreg, best_cost: *u64, num_cands: *u32, best_cand: *u32) {
    if num_cands.* == IC_MAX_CURSORS {
        worst_count: s64 = 0x7FFF_FFFF;
        worst: u32 = 0;
        for ci: 0..num_cands.*-1 {
            if ci == best_cand.* || !gss.global_cand[ci].phys continue;
            count := 0;
            for gss.global_cand[ci].live_bundles if it count += 1;
            if count < worst_count { worst = ci; worst_count = count; }
        }
        num_cands.* -= 1;
        gsc_copy(*gss.global_cand[worst], *gss.global_cand[num_cands.*]);
        if best_cand.* == num_cands.* best_cand.* = worst;
    }
    if gss.global_cand.count <= num_cands.* array_resize(*gss.global_cand, num_cands.* + 1);
    cand := *gss.global_cand[num_cands.*];
    gsc_reset(cand, phys);
    sp_prepare(*cand.live_bundles);
    cost: u64;
    if !ga_add_split_constraints(*cand.intf, *cost) { if ga_debug print("  % no positive bundles\n", x86_reg_name(phys)); return; }
    if ga_debug print("  % static = % best = %\n", x86_reg_name(phys), cost, best_cost.*);
    if cost >= best_cost.* return;
    if !ga_grow_region(cand) return;
    sp_finish();
    any := false;
    for cand.live_bundles if it { any = true; break; }
    if !any return;
    cost = freq_add(cost, ga_calc_global_split_cost(cand));
    if ga_debug {
        print("  % total = % bundles", x86_reg_name(phys), cost);
        for cand.live_bundles if it print(" EB#%", it_index);
        print(" active=%\n", cand.active_blocks.count);
    }
    if cost < best_cost.* {
        best_cand.* = num_cands.*;
        best_cost.* = cost;
    }
    num_cands.* += 1;
}

ga_calculate_region_split_cost :: (order: *Allocation_Order, best_cost: *u64, num_cands: *u32) -> u32 {
    best_cand := NO_CAND;
    for ao_items(order) ga_calculate_region_split_cost_around_reg(it.reg, best_cost, num_cands, *best_cand);
    return best_cand;
}

ga_do_region_split :: (r: Mreg, best_cand: u32, has_compact: bool, new_vregs: *[..] Mreg) -> Mreg {
    used: [..] u32; used.allocator = temp;
    lre := lre_create(r, new_vregs, .GREEDY);
    lre_begin(*lre);
    defer lre_end(*lre);
    se_reset(*lre, SM_SPEED);
    gss.bundle_cand.count = 0;
    array_resize(*gss.bundle_cand, eb_num_bundles());
    for * gss.bundle_cand it.* = NO_CAND;
    if best_cand != NO_CAND {
        cand := *gss.global_cand[best_cand];
        if gsc_get_bundles(cand, *gss.bundle_cand, best_cand) {
            array_add(*used, best_cand);
            cand.intv_idx = se_open_intv();
        }
    }
    if has_compact {
        cand := *gss.global_cand[0];
        if gsc_get_bundles(cand, *gss.bundle_cand, 0) {
            array_add(*used, 0);
            cand.intv_idx = se_open_intv();
        }
    }
    ga_split_around_region(*lre, used);
    return 0;
}

// TargetRegisterInfo::shouldRegionSplitForVirtReg
ga_should_region_split :: (li: *Live_Interval) -> bool {
    m := ra_vreg_unique_def(li.reg);
    if m != MI_NONE && tii_is_trivially_rematerializable(m) && li.segments.count > 5000 return false;
    return true;
}

tii_is_trivially_rematerializable :: (m: Mi) -> bool {
    if !tii_is_rematerializable(m) return false;
    for k: 0..mi_num_operands(m)-1 {
        op := mi_op(m, k);
        if op.kind == .REGISTER && !(op.flags & MO_DEF) && mreg_is_virtual(op.reg) return false;
    }
    return true;
}

ga_try_region_split :: (r: Mreg, order: *Allocation_Order, new_vregs: *[..] Mreg) -> Mreg {
    li := lis_get_interval(r);
    if !ga_should_region_split(li) return 0;
    num_cands: u32 = 0;
    spill_cost := ga_calc_block_split_cost();
    best_cost: u64;
    has_compact := ga_calc_compact_region(*gss.global_cand[0]);
    if has_compact {
        num_cands = 1;
        best_cost = 0xFFFF_FFFF_FFFF_FFFF;
    } else {
        best_cost = spill_cost;
    }
    best_cand := ga_calculate_region_split_cost(order, *best_cost, *num_cands);
    if !has_compact && best_cand == NO_CAND return 0;
    return ga_do_region_split(r, best_cand, has_compact, new_vregs);
}

ga_try_split_around_hint_reg :: (hint: Mreg, r: Mreg, new_vregs: *[..] Mreg, order: *Allocation_Order) -> bool {
    if fn_has_fn_attr(mfn.ir_func, .OptimizeForSize) || fn_has_fn_attr(mfn.ir_func, .MinSize) return false;
    if ga_get_stage(r) >= .SPLIT2 return false;
    li := lis_get_interval(r);
    cost: u64 = 0;
    o := mri_reg_list_head(r);
    while o != MI_NONE {
        op := mfn.operands[o];
        nxt := op.reg_next;
        defer o = nxt;
        if op.flags & MO_DEBUG continue;
        instr := op.parent;
        if mfn.instrs[instr].opcode != X86.COPY || (op.flags & MO_IMPLICIT) continue;
        is_def := (op.flags & MO_DEF) != 0;
        other := mfn.operands[mfn.instrs[instr].ops_start + cast(u32) (ifx is_def then 1 else 0)];
        other_reg := other.reg;
        if other_reg == r continue;
        sub := cast(u32) op.sub_reg;
        other_sub := cast(u32) other.sub_reg;
        if sub && other_sub && sub != other_sub continue;
        if ra_mo_reads_reg(o) {
            idx := si_reg_slot(sl_get_instruction_index(instr));
            // with a sub-register LLVM checks the subranges (none without sub-register liveness: no check)
            if !sub && lr_live_at(li, idx) continue;
        }
        other_phys := ifx mreg_is_physical(other_reg) then other_reg else vrm_get_phys(other_reg);
        this_hint := ifx sub then x86_get_sub_reg(hint, sub) else hint;
        if other_phys == this_hint cost = freq_add(cost, mbfi_get_block_freq(mfn.instrs[instr].parent));
    }
    cost = bp_scale(bp_make(75, 100), cost);
    if cost == 0 return false;
    num_cands: u32 = 0;
    best_cand := NO_CAND;
    sa_analyze(li);
    ga_calculate_region_split_cost_around_reg(hint, *cost, *num_cands, *best_cand);
    if best_cand == NO_CAND return false;
    ga_do_region_split(r, best_cand, false, new_vregs);
    return true;
}

// ---------------------------------------------------------------- per-block splitting

ga_try_block_split :: (r: Mreg, order: *Allocation_Order, new_vregs: *[..] Mreg) -> Mreg {
    single_instrs := rci_is_proper_sub_class(mri_reg_class(r));
    lre := lre_create(r, new_vregs, .GREEDY);
    lre_begin(*lre);
    defer lre_end(*lre);
    se_reset(*lre, SM_SPEED);
    for * bi: gsa.use_blocks if sa_should_split_single_block(bi, single_instrs) se_split_single_block(bi);
    if lre_size(*lre) == 0 return 0;
    intv_map: [..] u32; intv_map.allocator = temp;
    se_finish(*intv_map);
    for i: 0..lre_size(*lre)-1 {
        nr := lre_get(*lre, i);
        if ga_get_or_init_stage(nr) == .NEW && intv_map[i] == 0 ga_set_stage(nr, .SPILL);
    }
    return 0;
}

// ---------------------------------------------------------------- per-instruction splitting

ga_num_allocatable_regs_for_constraints :: (m: Mi, reg: Mreg, super_rc: u32) -> u32 {
    cur: s32 = cast(s32) super_rc;
    for k: 0..mi_num_operands(m)-1 {
        if cur < 0 break;
        op := mi_op(m, k);
        if op.kind != .REGISTER || op.reg != reg continue;
        cur = mi_reg_class_constraint_effect(m, cast(u32) k, cast(u32) cur, op.sub_reg);
    }
    if cur < 0 return 0;
    return rci_get_num_allocatable_regs(cast(u32) cur);
}

ga_try_instruction_split :: (r: Mreg, order: *Allocation_Order, new_vregs: *[..] Mreg) -> Mreg {
    cur_rc := mri_reg_class(r);
    if !rci_is_proper_sub_class(cur_rc) return 0;   // no subranges on X86
    lre := lre_create(r, new_vregs, .GREEDY);
    lre_begin(*lre);
    defer lre_end(*lre);
    se_reset(*lre, SM_SIZE);
    uses := gsa.use_slots;
    if uses.count <= 1 return 0;
    super_rc := x86_largest_legal_super_class(cur_rc);
    super_num := rci_get_num_allocatable_regs(super_rc);
    for use: uses {
        m := sl_get_instruction_from_index(use);
        if m != MI_NONE {
            is_full_copy := tii_is_copy_instr(m) && mi_op(m, 0).sub_reg == 0 && mi_op(m, 1).sub_reg == 0;
            if is_full_copy || super_num == ga_num_allocatable_regs_for_constraints(m, r, super_rc) continue;
        }
        se_open_intv();
        seg_start := se_enter_intv_before(use);
        seg_stop := se_leave_intv_after(use);
        se_use_intv(seg_start, seg_stop);
    }
    if lre_size(*lre) == 0 return 0;
    intv_map: [..] u32; intv_map.allocator = temp;
    se_finish(*intv_map);
    ga_set_stage_range(lre_regs(*lre), .SPILL);
    return 0;
}

// ---------------------------------------------------------------- local splitting

ga_calc_gap_weights :: (phys: Mreg, gap_weight: *[..] float32) {
    bi := *gsa.use_blocks[0];
    uses := gsa.use_slots;
    num_gaps := uses.count - 1;
    start_idx := ifx bi.live_in then si_base_index(bi.first_instr) else bi.first_instr;
    stop_idx := ifx bi.live_out then si_boundary_index(bi.last_instr) else bi.last_instr;
    gap_weight.count = 0;
    array_resize(gap_weight, num_gaps);
    for * gap_weight.* it.* = 0;
    parent := gsa.cur_li;
    for u: x86_reg_regunits(phys) {
        if !liu_query_check_interference(lrm_query(parent, u)) continue;
        un := *lrm.matrix[u];
        p := liu_find(un, start_idx);
        gap := 0;
        while p < un.segs.count && si_lt(un.segs[p].start, stop_idx) {
            defer p += 1;
            while si_lt(si_boundary_index(uses[gap + 1]), un.segs[p].start) {
                gap += 1;
                if gap == num_gaps break;
            }
            if gap == num_gaps break;
            weight := lis_get_interval(un.segs[p].vreg).weight;
            while gap != num_gaps {
                gap_weight.*[gap] = max(gap_weight.*[gap], weight);
                if si_ge(si_base_index(uses[gap + 1]), un.segs[p].stop) break;
                gap += 1;
            }
            if gap == num_gaps break;
        }
    }
    for u: x86_reg_regunits(phys) {
        lr := lis_get_reg_unit(u);
        i := lr_find(lr, start_idx);
        gap := 0;
        while i < lr.segments.count && si_lt(lr.segments[i].start, stop_idx) {
            defer i += 1;
            while si_lt(si_boundary_index(uses[gap + 1]), lr.segments[i].start) {
                gap += 1;
                if gap == num_gaps break;
            }
            if gap == num_gaps break;
            while gap != num_gaps {
                gap_weight.*[gap] = HUGE_VALF;
                if si_ge(si_base_index(uses[gap + 1]), lr.segments[i].end) break;
                gap += 1;
            }
            if gap == num_gaps break;
        }
    }
}

ga_try_local_split :: (r: Mreg, order: *Allocation_Order, new_vregs: *[..] Mreg) -> Mreg {
    if gsa.use_blocks.count != 1 return 0;
    bi := gsa.use_blocks[0];
    uses := gsa.use_slots;
    if uses.count <= 2 return 0;
    num_gaps := cast(u32) uses.count - 1;
    reg_mask_gaps: [..] u32; reg_mask_gaps.allocator = temp;
    if lrm_check_reg_mask_interference(r, 0) {
        rms := lis_get_reg_mask_slots_in_block(mfn.blocks[bi.mbb].number);
        ri := 0;
        first_reg := si_reg_slot(uses[0]);
        while ri < rms.count && si_lt(rms[ri], first_reg) ri += 1;
        re := rms.count;
        i: u32 = 0;
        while i != num_gaps && ri != re {
            defer i += 1;
            if si_is_earlier_instr(uses[i + 1], rms[ri]) continue;
            if si_is_same_instr(uses[i + 1], rms[ri]) && i + 1 == num_gaps break;
            array_add(*reg_mask_gaps, i);
            while ri != re && si_is_earlier_instr(rms[ri], uses[i + 1]) ri += 1;
        }
    }
    progress_required := ga_get_stage(r) >= .SPLIT2;
    best_before := num_gaps;
    best_after: u32 = 0;
    best_diff: float32 = 0;
    block_freq := cast(float32) sp_get_block_frequency(mfn.blocks[bi.mbb].number) * (1.0 / cast(float32) mbfi_entry_freq());
    gap_weight: [..] float32; gap_weight.allocator = temp;
    for item: ao_items(order) {
        phys := item.reg;
        ga_calc_gap_weights(phys, *gap_weight);
        if lrm_check_reg_mask_interference(r, phys) for g: reg_mask_gaps gap_weight[g] = HUGE_VALF;
        split_before: u32 = 0;
        split_after: u32 = 1;
        max_gap := gap_weight[0];
        while true {
            live_before := split_before != 0 || bi.live_in;
            live_after := split_after != num_gaps || bi.live_out;
            if !live_before && !live_after break;
            shrink := true;
            new_gaps := (cast(u32) live_before) + split_after - split_before + (cast(u32) live_after);
            legal := !progress_required || new_gaps < num_gaps;
            if legal && max_gap < HUGE_VALF {
                size := cast(u32) si_distance(uses[split_before], uses[split_after]) + ((cast(u32) live_before) + (cast(u32) live_after)) * SI_INSTR_DIST;
                est_weight := (block_freq * cast(float32) (new_gaps + 1)) / cast(float32) (size + 25 * SI_INSTR_DIST);
                if est_weight * RA_HYSTERESIS >= max_gap {
                    shrink = false;
                    diff := est_weight - max_gap;
                    if diff > best_diff {
                        best_diff = RA_HYSTERESIS * diff;
                        best_before = split_before;
                        best_after = split_after;
                    }
                }
            }
            if shrink {
                split_before += 1;
                if split_before < split_after {
                    if gap_weight[split_before - 1] >= max_gap {
                        max_gap = gap_weight[split_before];
                        for k: split_before + 1..split_after - 1 max_gap = max(max_gap, gap_weight[k]);
                    }
                    continue;
                }
                max_gap = 0;
            }
            if split_after >= num_gaps break;
            max_gap = max(max_gap, gap_weight[split_after]);
            split_after += 1;
        }
    }
    if best_before == num_gaps return 0;
    lre := lre_create(r, new_vregs, .GREEDY);
    lre_begin(*lre);
    defer lre_end(*lre);
    se_reset(*lre);
    se_open_intv();
    seg_start := se_enter_intv_before(uses[best_before]);
    seg_stop := se_leave_intv_after(uses[best_after]);
    se_use_intv(seg_start, seg_stop);
    intv_map: [..] u32; intv_map.allocator = temp;
    se_finish(*intv_map);
    live_before := best_before != 0 || bi.live_in;
    live_after := best_after != num_gaps || bi.live_out;
    new_gaps := (cast(u32) live_before) + best_after - best_before + (cast(u32) live_after);
    if new_gaps >= num_gaps {
        for i: 0..intv_map.count-1 if intv_map[i] == 1 ga_set_stage(lre_get(*lre, i), .SPLIT2);
    }
    return 0;
}

// ---------------------------------------------------------------- trySplit

ga_try_split :: (r: Mreg, order: *Allocation_Order, new_vregs: *[..] Mreg, fixed: *[..] Mreg) -> Mreg {
    if ga_get_stage(r) >= .SPILL return 0;
    li := lis_get_interval(r);
    if lis_interval_is_in_one_mbb(li) != MI_NONE {
        sa_analyze(li);
        phys := ga_try_local_split(r, order, new_vregs);
        if phys || new_vregs.count return phys;
        return ga_try_instruction_split(r, order, new_vregs);
    }
    sa_analyze(li);
    if ga_get_stage(r) < .SPLIT2 {
        phys := ga_try_region_split(r, order, new_vregs);
        if phys || new_vregs.count return phys;
    }
    return ga_try_block_split(r, order, new_vregs);
}
