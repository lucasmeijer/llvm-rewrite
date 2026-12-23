// LiveVariables analysis: port of llvm/lib/CodeGen/LiveVariables.cpp (+ include/llvm/CodeGen/LiveVariables.h).
// Computes kill/dead flags for virtual and physical registers on SSA machine code, and per-vreg VarInfo
// (AliveBlocks as a bitset by block number, Kills) that PHI elimination and the two-address pass update.
// One function at a time: the global `lv` (lv.valid says whether the analysis is available, as LV being non-null
// does in those passes).

Lv_Var_Info :: struct {
    alive_blocks: [..] u64;   // SparseBitVector by block number
    kills: [..] Mi;
}

Live_Variables :: struct {
    var_info: [..] Lv_Var_Info;      // by vreg index
    phys_reg_def: [..] Mi;
    phys_reg_use: [..] Mi;
    phi_var_info: [..] [..] Mreg;    // by block number
    distance: [..] u32;              // DistanceMap, by Mi (only the current block's entries are read)
    reserved: [..] bool;
    allocatable: [..] bool;          // isInAllocatableClass
    num_regs: u32;
    valid: bool;
}

lv: Live_Variables;

// ---------------------------------------------------------------- AliveBlocks bitset
lv_bit_test :: (bits: *[..] u64, n: s64) -> bool {
    w := n / 64;
    return w < bits.count && (bits.*[w] >> cast(u64) (n % 64)) & 1 != 0;
}
lv_bit_set :: (bits: *[..] u64, n: s64) {
    w := n / 64;
    while bits.count <= w array_add(bits, 0);
    bits.*[w] |= (cast(u64) 1) << cast(u64) (n % 64);
}
lv_bit_reset :: (bits: *[..] u64, n: s64) {
    w := n / 64;
    if w < bits.count bits.*[w] &= ~((cast(u64) 1) << cast(u64) (n % 64));
}
lv_bits_empty :: (bits: *[..] u64) -> bool { for bits.* if it return false; return true; }

// ---------------------------------------------------------------- VarInfo
lv_get_var_info :: (reg: Mreg) -> *Lv_Var_Info {
    i := cast(s64) mreg_virt_index(reg);
    while lv.var_info.count <= i array_add(*lv.var_info, .{});
    return *lv.var_info[i];
}
lv_find_kill :: (vi: *Lv_Var_Info, b: Mbb) -> Mi {
    for vi.kills if ra_mi_parent(it) == b return it;
    return MI_NONE;
}
lv_remove_kill :: (vi: *Lv_Var_Info, m: Mi) -> bool {
    for vi.kills if it == m { array_ordered_remove_by_index(*vi.kills, it_index); return true; }
    return false;
}

lv_mark_virt_reg_alive_in_block_step :: (vi: *Lv_Var_Info, def_block: Mbb, b: Mbb, work: *[..] Mbb) {
    bn := mbb(b).number;
    for vi.kills if ra_mi_parent(it) == b { array_ordered_remove_by_index(*vi.kills, it_index); break; }
    if b == def_block return;
    if lv_bit_test(*vi.alive_blocks, bn) return;
    lv_bit_set(*vi.alive_blocks, bn);
    preds := ra_mbb_preds(b);
    i := preds.count - 1;
    while i >= 0 { array_add(work, preds[i]); i -= 1; }   // pred_rbegin..pred_rend
}
lv_mark_virt_reg_alive_in_block :: (vi: *Lv_Var_Info, def_block: Mbb, b: Mbb) {
    work: [..] Mbb; work.allocator = temp;
    lv_mark_virt_reg_alive_in_block_step(vi, def_block, b, *work);
    while work.count {
        p := pop(*work);
        lv_mark_virt_reg_alive_in_block_step(vi, def_block, p, *work);
    }
}

lv_handle_virt_reg_use :: (reg: Mreg, b: Mbb, m: Mi) {
    bn := mbb(b).number;
    vi := lv_get_var_info(reg);
    if vi.kills.count && ra_mi_parent(vi.kills[vi.kills.count - 1]) == b {
        vi.kills[vi.kills.count - 1] = m;
        return;
    }
    def_block := ra_mi_parent(mri_vreg_def(reg));
    if b == def_block return;
    if !lv_bit_test(*vi.alive_blocks, bn) array_add(*vi.kills, m);
    for p: ra_mbb_preds(b) lv_mark_virt_reg_alive_in_block(vi, def_block, p);
}

lv_handle_virt_reg_def :: (reg: Mreg, m: Mi) {
    vi := lv_get_var_info(reg);
    if lv_bits_empty(*vi.alive_blocks) array_add(*vi.kills, m);
}

lv_dist :: inline (m: Mi) -> u32 { return lv.distance[m]; }

lv_find_last_partial_def :: (reg: u32) -> Mi {
    last_dist: u32 = 0;
    last := MI_NONE;
    for sub: x86_reg_subregs(reg) {
        d := lv.phys_reg_def[sub];
        if d == MI_NONE continue;
        dist := lv_dist(d);
        if dist > last_dist { last = d; last_dist = dist; }
    }
    return last;
}

// findRegisterDefOperand(Reg, TRI, isDead=false, Overlap=false); with_tri=false = TRI nullptr
lv_find_register_def_operand :: (m: Mi, reg: u32, with_tri: bool) -> Mo {
    if ra_nops(m) for k: 0..ra_nops(m)-1 {
        o := ra_op(m, k);
        if !ra_mo_is_reg(o) || !ra_mo_is_def(o) continue;
        r := ra_mo_reg(o);
        found := r == reg;
        if !found && with_tri && ra_is_physical(reg) && ra_is_physical(r) found = x86_is_sub_register(r, reg);
        if found return o;
    }
    return MI_NONE;
}

lv_handle_phys_reg_use :: (reg: u32, m: Mi) {
    last_def := lv.phys_reg_def[reg];
    if last_def == MI_NONE && lv.phys_reg_use[reg] == MI_NONE {
        lpd := lv_find_last_partial_def(reg);
        if lpd != MI_NONE ra_add_reg(lpd, reg, MO_DEF | MO_IMPLICIT);
    } else if last_def != MI_NONE && lv.phys_reg_use[reg] == MI_NONE && lv_find_register_def_operand(last_def, reg, false) == MI_NONE {
        ra_add_reg(last_def, reg, MO_DEF | MO_IMPLICIT);
    }
    lv.phys_reg_use[reg] = m;
    for sub: x86_reg_subregs(reg) lv.phys_reg_use[sub] = m;
}

lv_find_last_ref_or_part_ref :: (reg: u32) -> Mi {
    last_def := lv.phys_reg_def[reg];
    last_use := lv.phys_reg_use[reg];
    if last_def == MI_NONE && last_use == MI_NONE return MI_NONE;
    last_ref := ifx last_use != MI_NONE then last_use else last_def;
    last_ref_dist := lv_dist(last_ref);
    last_part_def_dist: u32 = 0;
    for sub: x86_reg_subregs(reg) {
        d := lv.phys_reg_def[sub];
        if d != MI_NONE && d != last_def {
            dist := lv_dist(d);
            if dist > last_part_def_dist last_part_def_dist = dist;
        } else {
            u := lv.phys_reg_use[sub];
            if u != MI_NONE {
                dist := lv_dist(u);
                if dist > last_ref_dist { last_ref_dist = dist; last_ref = u; }
            }
        }
    }
    return last_ref;
}

lv_handle_phys_reg_kill :: (reg: u32, m: Mi) -> bool {
    last_def := lv.phys_reg_def[reg];
    last_use := lv.phys_reg_use[reg];
    if last_def == MI_NONE && last_use == MI_NONE return false;
    last_ref := ifx last_use != MI_NONE then last_use else last_def;
    last_ref_dist := lv_dist(last_ref);
    last_part_def := MI_NONE;
    last_part_def_dist: u32 = 0;
    // PartUses (SmallSet of registers) as a bit set: only membership is ever asked
    part_uses: [(X86.NUM_TARGET_REGS + 63) / 64] u64;
    has :: inline (s: *[(X86.NUM_TARGET_REGS + 63) / 64] u64, r: u32) -> bool { return (s.*[r >> 6] >> (r & 63)) & 1 != 0; }
    add :: inline (s: *[(X86.NUM_TARGET_REGS + 63) / 64] u64, r: u32) { s.*[r >> 6] |= (cast(u64) 1) << (r & 63); }
    for sub: x86_reg_subregs(reg) {
        d := lv.phys_reg_def[sub];
        if d != MI_NONE && d != last_def {
            dist := lv_dist(d);
            if dist > last_part_def_dist { last_part_def_dist = dist; last_part_def = d; }
            continue;
        }
        u := lv.phys_reg_use[sub];
        if u != MI_NONE {
            add(*part_uses, sub);
            for ss: x86_reg_subregs(sub) add(*part_uses, ss);
            dist := lv_dist(u);
            if dist > last_ref_dist { last_ref_dist = dist; last_ref = u; }
        }
    }
    if lv.phys_reg_use[reg] == MI_NONE {
        def_mi := lv.phys_reg_def[reg];
        ra_mi_add_register_dead(def_mi, reg, true);
        for sub: x86_reg_subregs(reg) {
            if !has(*part_uses, sub) continue;
            need_def := true;
            if lv.phys_reg_def[reg] == lv.phys_reg_def[sub] {
                if lv_find_register_def_operand(def_mi, sub, false) != MI_NONE need_def = false;
            }
            if need_def ra_add_reg(def_mi, sub, MO_DEF | MO_IMPLICIT);
            last_sub_ref := lv_find_last_ref_or_part_ref(sub);
            if last_sub_ref != MI_NONE ra_mi_add_register_killed(last_sub_ref, sub, true);
            else {
                ra_mi_add_register_killed(last_ref, sub, true);
                lv.phys_reg_use[sub] = last_ref;
                for ss: x86_reg_subregs(sub) lv.phys_reg_use[ss] = last_ref;
            }
            for ss: x86_reg_subregs(sub) part_uses[ss >> 6] &= ~((cast(u64) 1) << (ss & 63));
        }
    } else if last_ref == lv.phys_reg_def[reg] && last_ref != m {
        if last_part_def != MI_NONE ra_add_reg(last_part_def, reg, MO_IMPLICIT | MO_KILL);
        else {
            o := lv_find_register_def_operand(last_ref, reg, true);
            need_ec := ra_mo_is_early_clobber(o) && ra_mo_reg(o) != reg;
            ra_mi_add_register_dead(last_ref, reg, true);
            if need_ec {
                o = lv_find_register_def_operand(last_ref, reg, false);
                if o != MI_NONE ra_mo_set_flag(o, MO_EARLY_CLOBBER, true);
            }
        }
    } else ra_mi_add_register_killed(last_ref, reg, true);
    return true;
}

lv_handle_reg_mask :: (o: Mo) {
    for reg: 1..lv.num_regs-1 {
        if lv.phys_reg_def[reg] == MI_NONE && lv.phys_reg_use[reg] == MI_NONE continue;
        if !ra_regmask_clobbers(o, reg) continue;
        super := reg;
        for sr: x86_reg_superregs(reg)
            if sr < lv.num_regs && (lv.phys_reg_def[sr] != MI_NONE || lv.phys_reg_use[sr] != MI_NONE) && ra_regmask_clobbers(o, sr) super = sr;
        lv_handle_phys_reg_kill(super, MI_NONE);
    }
}

lv_handle_phys_reg_def :: (reg: u32, m: Mi, defs: *[..] u32) {
    live := *lv_scratch_live; live.count = 0;   // LLVM: SmallSet<unsigned, 32> on the stack
    has :: (s: *[..] u32, r: u32) -> bool { for s.* if it == r return true; return false; }
    if lv.phys_reg_def[reg] != MI_NONE || lv.phys_reg_use[reg] != MI_NONE {
        array_add(live, reg);
        for x86_reg_subregs(reg) array_add(live, it);
    } else {
        for sub: x86_reg_subregs(reg) {
            if has(live, sub) continue;
            if lv.phys_reg_def[sub] != MI_NONE || lv.phys_reg_use[sub] != MI_NONE {
                if !has(live, sub) array_add(live, sub);
                for ss: x86_reg_subregs(sub) if !has(live, ss) array_add(live, ss);
            }
        }
    }
    lv_handle_phys_reg_kill(reg, m);
    for sub: x86_reg_subregs(reg) {
        if !has(live, sub) continue;
        lv_handle_phys_reg_kill(sub, m);
    }
    if m != MI_NONE array_add(defs, reg);
}

lv_update_phys_reg_defs :: (m: Mi, defs: *[..] u32) {
    while defs.count {
        reg := pop(defs);
        lv.phys_reg_def[reg] = m; lv.phys_reg_use[reg] = MI_NONE;
        for sub: x86_reg_subregs(reg) { lv.phys_reg_def[sub] = m; lv.phys_reg_use[sub] = MI_NONE; }
    }
}

lv_scratch_use_regs: [..] Mreg;
lv_scratch_def_regs: [..] Mreg;
lv_scratch_reg_masks: [..] u32;
lv_scratch_live: [..] u32;
lv_run_on_instr :: (m: Mi, defs: *[..] u32) {
    n := ra_nops(m);
    if mi(m).opcode == X86.PHI n = 1;
    if n == 0 { lv_update_phys_reg_defs(m, defs); return; }
    // LLVM's SmallVectors live on the stack; ours are heap buffers reused across instructions
    use_regs := *lv_scratch_use_regs; use_regs.count = 0;
    def_regs := *lv_scratch_def_regs; def_regs.count = 0;
    reg_masks := *lv_scratch_reg_masks; reg_masks.count = 0;
    for k: 0..n-1 {
        o := ra_op(m, k);
        if ra_mo_is_regmask(o) { array_add(reg_masks, k); continue; }
        if !ra_mo_is_reg(o) || !ra_mo_reg(o) continue;
        r := ra_mo_reg(o);
        if !ra_mo_is_def(o) {
            if !(ra_is_physical(r) && lv.reserved[r]) ra_mo_set_kill(o, false);
            if ra_mo_reads_reg(o) array_add(use_regs, r);
        } else {
            if ra_is_physical(r) && !lv.reserved[r] ra_mo_set_dead(o, false);
            array_add(def_regs, r);
        }
    }
    b := ra_mi_parent(m);
    for r: use_regs.* {
        if ra_is_virtual(r) lv_handle_virt_reg_use(r, b, m);
        else if !lv.reserved[r] lv_handle_phys_reg_use(r, m);
    }
    for k: reg_masks.* lv_handle_reg_mask(ra_op(m, k));
    for r: def_regs.* {
        if ra_is_virtual(r) lv_handle_virt_reg_def(r, m);
        else if !lv.reserved[r] lv_handle_phys_reg_def(r, m, defs);
    }
    lv_update_phys_reg_defs(m, defs);
}

lv_scratch_defs: [..] u32;
lv_scratch_live_outs: [..] u32;
lv_run_on_block :: (b: Mbb) {
    // Defs and LiveOuts: LLVM's stack SmallVectors; heap buffers reused across blocks here
    defs := *lv_scratch_defs; defs.count = 0;
    for li: mbb(b).live_ins lv_handle_phys_reg_def(li.reg, MI_NONE, defs);
    dist: u32 = 0;
    m := ra_mbb_first(b);
    while m != MI_NONE {
        nm := ra_mi_next(m);
        if !sl_is_debug_or_pseudo(m) {
            if lv.distance.count <= cast(s64) m  lv_grow_distance(m);
            lv.distance[m] = dist;
            dist += 1;
            lv_run_on_instr(m, defs);
        }
        m = nm;
    }
    bn := mbb(b).number;
    if lv.phi_var_info[bn].count {
        for r: lv.phi_var_info[bn] lv_mark_virt_reg_alive_in_block(lv_get_var_info(r), ra_mi_parent(mri_vreg_def(r)), b);
    }
    live_outs := *lv_scratch_live_outs; live_outs.count = 0;
    for s: ra_mbb_succs(b) {
        if ra_mbb_is_eh_pad(s) continue;
        for li: mbb(s).live_ins {
            if !lv.allocatable[li.reg] {
                dup := false;
                for live_outs.* if it == li.reg dup = true;
                if !dup array_add(live_outs, li.reg);
            }
        }
    }
    for i: 0..lv.num_regs-1 {
        if lv.phys_reg_def[i] == MI_NONE && lv.phys_reg_use[i] == MI_NONE continue;
        out := false;
        for live_outs.* if it == i out = true;
        if !out lv_handle_phys_reg_def(i, MI_NONE, defs);
    }
}
// DistanceMap entries up to instruction m (zero-filled, as the per-instruction array_add was)
lv_grow_distance :: no_inline (m: Mi) {
    old := lv.distance.count;
    array_resize(*lv.distance, max(cast(s64) m + 1, cast(s64) mfn.instrs.count), initialize = false);
    memset(lv.distance.data + old, 0, (lv.distance.count - old) * size_of(type_of(lv.distance.data.*)));
}

lv_analyze_phi_nodes :: () {
    for b: mf_blocks() {
        m := ra_mbb_first(b);
        while m != MI_NONE && mi(m).opcode == X86.PHI {
            i: u32 = 1;
            while i < ra_nops(m) {
                if ra_mo_reads_reg(ra_op(m, i)) array_add(*lv.phi_var_info[mbb(ra_mo_mbb(ra_op(m, i + 1))).number], ra_mo_reg(ra_op(m, i)));
                i += 2;
            }
            m = ra_mi_next(m);
        }
    }
}

lv_clear :: () {
    // keep the per-vreg arrays' memory for the next function: an emptied VarInfo is a fresh one
    for *lv.var_info { it.alive_blocks.count = 0; it.kills.count = 0; }
    for *lv.phi_var_info array_free(it.*);
    lv.phi_var_info.count = 0;
    lv.valid = false;
}

// LiveVariables::analyze
lv_analyze :: () {
    lv_clear();
    // the reused scratch buffers live on the heap (never in temp, which is reset after every pass)
    if !lv_scratch_defs.allocator.proc {
        lv_scratch_defs.allocator = context.default_allocator;
        lv_scratch_live_outs.allocator = context.default_allocator;
        lv_scratch_use_regs.allocator = context.default_allocator;
        lv_scratch_def_regs.allocator = context.default_allocator;
        lv_scratch_reg_masks.allocator = context.default_allocator;
        lv_scratch_live.allocator = context.default_allocator;
    }
    lv.num_regs = X86.R15WH + 1;   // getNumSupportedRegs without AVX / AVX-512 / AMX / APX
    array_resize(*lv.phys_reg_def, lv.num_regs);
    array_resize(*lv.phys_reg_use, lv.num_regs);
    // std::fill of PhysRegDef / PhysRegUse with nullptr (MI_NONE is all ones): one memset each
    reset_phys :: () {
        #assert MI_NONE == 0xFFFF_FFFF;
        memset(lv.phys_reg_def.data, 0xFF, lv.phys_reg_def.count * size_of(Mi));
        memset(lv.phys_reg_use.data, 0xFF, lv.phys_reg_use.count * size_of(Mi));
    }
    reset_phys();
    lv.reserved.count = 0;
    ra_init_reserved(*lv.reserved);
    // DistanceMap: sized once for the function's instructions (entries are written before they are read)
    if lv.distance.count < mfn.instrs.count array_resize(*lv.distance, mfn.instrs.count);
    if lv.allocatable.count == 0 {
        array_resize(*lv.allocatable, X86.NUM_TARGET_REGS);
        for rc: 0..X86.NUM_REG_CLASSES-1 {
            if !x86_rc_is_allocatable(cast(u32) rc) continue;
            for r: x86_rc_regs(cast(u32) rc) lv.allocatable[r] = true;
        }
    }
    nb: s64 = 0;
    for b: mf_blocks() if mbb(b).number + 1 > nb nb = mbb(b).number + 1;
    array_resize(*lv.phi_var_info, nb);
    lv_analyze_phi_nodes();
    // depth_first_ext(Entry, Visited): preorder
    entry := ra_mf_first_block();
    visited: [..] bool; visited.allocator = temp; array_resize(*visited, nb);
    Frame :: struct { b: Mbb; i: s64; }
    stack: [..] Frame; stack.allocator = temp;
    visit :: (b: Mbb) #expand {
        lv_run_on_block(b);
        reset_phys();
    }
    visited[mbb(entry).number] = true;
    visit(entry);
    array_add(*stack, .{entry, 0});
    while stack.count {
        top := *stack[stack.count - 1];
        succs := ra_mbb_succs(top.b);
        if top.i >= succs.count { stack.count -= 1; continue; }
        s := succs[top.i];
        top.i += 1;
        if visited[mbb(s).number] continue;
        visited[mbb(s).number] = true;
        visit(s);
        array_add(*stack, .{s, 0});
    }
    for i: 0..lv.var_info.count-1 {
        reg := mreg_from_virt_index(cast(u32) i);
        vi := *lv.var_info[i];
        for k: vi.kills {
            if k == mri_vreg_def(reg) ra_mi_add_register_dead(k, reg, false);
            else ra_mi_add_register_killed(k, reg, false);
        }
    }
    lv.valid = true;
}

// ---------------------------------------------------------------- queries / updates used by other passes
lv_is_live_in :: (vi: *Lv_Var_Info, b: Mbb, reg: Mreg) -> bool {
    if lv_bit_test(*vi.alive_blocks, mbb(b).number) return true;
    d := mri_vreg_def(reg);
    if d != MI_NONE && ra_mi_parent(d) == b return false;
    return lv_find_kill(vi, b) != MI_NONE;
}

lv_is_live_out :: (reg: Mreg, b: Mbb) -> bool {
    vi := lv_get_var_info(reg);
    for s: ra_mbb_succs(b) {
        if lv_bit_test(*vi.alive_blocks, mbb(s).number) return true;
        for k: vi.kills if ra_mi_parent(k) == s return true;
    }
    return false;
}

lv_replace_kill_instruction :: (reg: Mreg, old: Mi, new: Mi) {
    vi := lv_get_var_info(reg);
    for *vi.kills if it.* == old it.* = new;
}

// removeVirtualRegisterKilled / addVirtualRegisterKilled / removeVirtualRegisterDead / addVirtualRegisterDead
lv_remove_virtual_register_killed :: (reg: Mreg, m: Mi) -> bool {
    if !lv_remove_kill(lv_get_var_info(reg), m) return false;
    removed := false;
    if ra_nops(m) for k: 0..ra_nops(m)-1 {
        o := ra_op(m, k);
        if ra_mo_is_reg(o) && !ra_mo_is_def(o) && ra_mo_is_kill(o) && ra_mo_reg(o) == reg {
            ra_mo_set_kill(o, false);
            removed = true;
            break;
        }
    }
    return true;
}
lv_add_virtual_register_killed :: (reg: Mreg, m: Mi, add_if_not_found := false) {
    if ra_mi_add_register_killed(m, reg, add_if_not_found) array_add(*lv_get_var_info(reg).kills, m);
}
lv_remove_virtual_register_dead :: (reg: Mreg, m: Mi) -> bool {
    if !lv_remove_kill(lv_get_var_info(reg), m) return false;
    if ra_nops(m) for k: 0..ra_nops(m)-1 {
        o := ra_op(m, k);
        if ra_mo_is_reg(o) && ra_mo_is_def(o) && ra_mo_reg(o) == reg { ra_mo_set_dead(o, false); break; }
    }
    return true;
}
lv_add_virtual_register_dead :: (reg: Mreg, m: Mi, add_if_not_found := false) {
    if ra_mi_add_register_dead(m, reg, add_if_not_found) array_add(*lv_get_var_info(reg).kills, m);
}

lv_remove_virtual_registers_killed :: (m: Mi) {
    if ra_nops(m) for k: 0..ra_nops(m)-1 {
        o := ra_op(m, k);
        if ra_mo_is_reg(o) && !ra_mo_is_def(o) && ra_mo_is_kill(o) {
            ra_mo_set_kill(o, false);
            r := ra_mo_reg(o);
            if ra_is_virtual(r) lv_remove_kill(lv_get_var_info(r), m);
        }
    }
}

// MachineInstr::clearRegisterDeads (virtual register)
mi_clear_register_deads :: (m: Mi, reg: Mreg) {
    if ra_nops(m) for k: 0..ra_nops(m)-1 {
        o := ra_op(m, k);
        if ra_mo_is_reg(o) && ra_mo_is_def(o) && ra_mo_reg(o) == reg ra_mo_set_dead(o, false);
    }
}

lv_recompute_for_single_def_virt_reg :: (reg: Mreg) {
    vi := lv_get_var_info(reg);
    vi.alive_blocks.count = 0;
    vi.kills.count = 0;
    def_mi := ra_vreg_unique_def(reg);
    def_bb := ra_mi_parent(def_mi);
    live_to_end: [..] Mbb; live_to_end.allocator = temp;
    use_blocks: [..] u64; use_blocks.allocator = temp;
    num_real_uses := 0;
    for u: ra_vreg_use_nodbg_operands(reg) {
        ra_mo_set_kill(u, false);
        if !ra_mo_reads_reg(u) continue;
        num_real_uses += 1;
        use_mi := mfn.operands[u].parent;
        use_bb := ra_mi_parent(use_mi);
        lv_bit_set(*use_blocks, mbb(use_bb).number);
        if mi(use_mi).opcode == X86.PHI {
            idx := cast(u32) mo_index_in_parent(u);
            array_add(*live_to_end, ra_mo_mbb(ra_op(use_mi, idx + 1)));
        } else if use_bb == def_bb {
        } else {
            for ra_mbb_preds(use_bb) array_add(*live_to_end, it);
        }
    }
    if num_real_uses == 0 {
        array_add(*vi.kills, def_mi);
        ra_mi_add_register_dead(def_mi, reg, false);
        return;
    }
    mi_clear_register_deads(def_mi, reg);
    live_to_end_of_def := false;
    while live_to_end.count {
        bb := pop(*live_to_end);
        if bb == def_bb { live_to_end_of_def = true; continue; }
        if lv_bit_test(*vi.alive_blocks, mbb(bb).number) continue;
        lv_bit_set(*vi.alive_blocks, mbb(bb).number);
        for ra_mbb_preds(bb) array_add(*live_to_end, it);
    }
    for w: 0..use_blocks.count-1 for bit: 0..63 {
        if !((use_blocks[w] >> cast(u64) bit) & 1) continue;
        num := w * 64 + bit;
        if lv_bit_test(*vi.alive_blocks, num) continue;
        use_bb := lis_block_numbered(num);
        if use_bb == def_bb && live_to_end_of_def continue;
        m := ra_mbb_last(use_bb);
        while m != MI_NONE {
            defer m = ra_mi_prev(m);
            if sl_is_debug_or_pseudo(m) continue;
            if mi(m).opcode == X86.PHI break;
            if mi_reads_vreg(m, reg) {
                ra_mi_add_register_killed(m, reg, false);
                array_add(*vi.kills, m);
                break;
            }
        }
    }
}

// MF->getBlockNumbered
lis_block_numbered :: (n: s64) -> Mbb {
    if n < mfn.numbering.count return mfn.numbering[n];
    for b: mf_blocks() if mbb(b).number == n return b;
    return MBB_NONE;
}

// addNewBlock(BB, DomBB, SuccBB): after critical edge splitting
lv_add_new_block :: (bb: Mbb, dom_bb: Mbb, succ_bb: Mbb) {
    num_new := mbb(bb).number;
    // Defs / Kills (sets of vregs): flags by vreg index, 1 = in Defs, 2 = in Kills
    flags := NewArray(ra_num_vregs(), u8,, allocator = temp);
    LV_DEF :: cast(u8) 1; LV_KILL :: cast(u8) 2;
    m := ra_mbb_first(succ_bb);
    while m != MI_NONE && mi(m).opcode == X86.PHI {
        flags[mreg_virt_index(ra_mo_reg(ra_op(m, 0)))] |= LV_DEF;
        i: u32 = 1;
        while i < ra_nops(m) {
            if ra_mo_mbb(ra_op(m, i + 1)) == bb lv_bit_set(*lv_get_var_info(ra_mo_reg(ra_op(m, i))).alive_blocks, num_new);
            i += 2;
        }
        m = ra_mi_next(m);
    }
    while m != MI_NONE {
        if ra_nops(m) for k: 0..ra_nops(m)-1 {
            o := ra_op(m, k);
            if !ra_mo_is_reg(o) || !ra_is_virtual(ra_mo_reg(o)) continue;
            r := mreg_virt_index(ra_mo_reg(o));
            if ra_mo_is_def(o) flags[r] |= LV_DEF;
            else if ra_mo_is_kill(o) flags[r] |= LV_KILL;
        }
        m = ra_mi_next(m);
    }
    sn := mbb(succ_bb).number;
    for i: 0..ra_num_vregs()-1 {
        if flags[i] & LV_DEF continue;
        reg := mreg_from_virt_index(cast(u32) i);
        vi := lv_get_var_info(reg);
        if (flags[i] & LV_KILL) || lv_bit_test(*vi.alive_blocks, sn) lv_bit_set(*vi.alive_blocks, num_new);
    }
}
