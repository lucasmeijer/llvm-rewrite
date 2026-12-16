// MachineLateInstrsCleanup ("machine-latecleanup"): removes redundant re-definitions of a register with an
// identical instruction (e.g. a constant materialized again after PEI) when the earlier definition still reaches.
// Ported from llvm/lib/CodeGen/MachineLateInstrsCleanup.cpp. The per-block Reg2MIMap / Reg2MIVecMap are small arrays
// of (register, instruction) pairs; their iteration order never reaches the output.

Mlc_Def :: struct { reg: Mreg; mi: Mi; }
Mlc_Kill :: struct { reg: Mreg; mis: [..] Mi; }

Mlc :: struct {
    defs: [] [..] Mlc_Def;     // RegDefs by block number
    kills: [] [..] Mlc_Kill;   // RegKills by block number
}

lc_def_lookup :: (l: [] Mlc_Def, r: Mreg) -> Mi { for l if it.reg == r return it.mi; return MI_NONE; }
lc_def_set :: (l: *[..] Mlc_Def, r: Mreg, m: Mi) {
    for * l.* if it.reg == r { it.mi = m; return; }
    array_add(l, .{r, m});
}
lc_has_identical :: (l: [] Mlc_Def, r: Mreg, m: Mi) -> bool {
    d := lc_def_lookup(l, r);
    return d != MI_NONE && mi_is_identical_to(d, m);
}
lc_kills_of :: (l: *[..] Mlc_Kill, r: Mreg) -> *Mlc_Kill {
    for * l.* if it.reg == r return it;
    k: Mlc_Kill; k.reg = r; k.mis.allocator = temp;
    array_add(l, k);
    return *l.*[l.count - 1];
}
lc_kills_erase :: (l: *[..] Mlc_Kill, r: Mreg) { for l.* if it.reg == r { array_ordered_remove_by_index(l, it_index); return; } }

// clearKillsForDef
lc_clear_kills_for_def :: (lc: *Mlc, r: Mreg, b: Mbb, visited: [] bool, to_remove: Mi) {
    n := mbb(b).number;
    visited[n] = true;
    for k: lc.kills[n] if k.reg == r { for km: k.mis mcp_clear_register_kills(km, r); break; }
    d := lc_def_lookup(lc.defs[n], r);
    if mfn.instrs[d].parent == b return;
    if !mbb_is_live_in(b, r) mbb_add_live_in(b, r);
    for p: mbb(b).preds if !visited[mbb(p).number] lc_clear_kills_for_def(lc, r, p, visited, to_remove);
}

// isCandidate
lc_is_candidate :: (i: Mi, defed: *Mreg, frame_reg: Mreg) -> bool {
    defed.* = 0;
    saw_store := true;
    if !mi_is_safe_to_move(i, *saw_store) || mi_is_implicit_def(i) || mi_is_inline_asm(i) return false;
    for k: 0..mi_num_operands(i)-1 {
        o := mi_op(i, k);
        if o.kind == .REGISTER {
            if o.flags & MO_DEF {
                if k == 0 && !(o.flags & MO_IMPLICIT) && !(o.flags & MO_DEAD) defed.* = o.reg;
                else return false;
            } else if o.reg != 0 && o.reg != frame_reg return false;
        } else if !(o.kind == .IMMEDIATE || o.kind == .CIMMEDIATE || o.kind == .FP_IMMEDIATE || o.kind == .CONSTANT_POOL_INDEX ||
                    o.kind == .GLOBAL_ADDRESS || o.kind == .EXTERNAL_SYMBOL) return false;
    }
    return defed.* != 0;
}

lc_process_block :: (lc: *Mlc, b: Mbb) -> bool {
    changed := false;
    n := mbb(b).number;
    defs := *lc.defs[n];
    kills := *lc.kills[n];
    bb := mbb(b);
    if bb.preds.count && !bb.is_eh_pad && !bb.is_inline_asm_br_indirect_target {
        first := bb.preds[0];
        for d: lc.defs[mbb(first).number] {
            all := true;
            for p, pi: bb.preds { if pi == 0 continue; if !lc_has_identical(lc.defs[mbb(p).number], d.reg, d.mi) { all = false; break; } }
            if all lc_def_set(defs, d.reg, d.mi);
        }
    }
    frame_reg: Mreg = ifx ra_tfl_has_fp() then cast(Mreg) X86.RBP else X86.RSP;
    i := bb.first;
    while i != MI_NONE {
        m := i;
        i = mfn.instrs[m].next;
        if mcp_modifies_register(m, frame_reg) { defs.count = 0; kills.count = 0; continue; }
        defed: Mreg;
        cand := lc_is_candidate(m, *defed, frame_reg);
        if cand && lc_has_identical(defs.*, defed, m) {
            // removeRedundantDef
            visited := NewArray(mfn.numbering.count, bool,, allocator = temp);
            lc_clear_kills_for_def(lc, defed, b, visited, m);
            mi_erase(m);
            changed = true;
            continue;
        }
        k := 0;
        while k < defs.count {
            r := defs.*[k].reg;
            if mcp_modifies_register(m, r) {
                lc_kills_erase(kills, r);
                array_ordered_remove_by_index(defs, k);
                continue;
            }
            for j: 0..mi_num_operands(m)-1 {
                o := mi_op(m, j);
                if o.kind == .REGISTER && !(o.flags & MO_DEF) && o.reg != 0 && (o.flags & MO_KILL) && x86_regs_overlap(o.reg, r) {
                    array_add(*lc_kills_of(kills, r).mis, m);
                    break;
                }
            }
            k += 1;
        }
        if cand lc_def_set(defs, defed, m);
    }
    return changed;
}

pr_machine_late_cleanup_run :: () {
    if mfn.first_block == MI_NONE return;
    lc := New(Mlc,, temp);
    nb := mfn.numbering.count;
    lc.defs = NewArray(nb, [..] Mlc_Def,, allocator = temp);
    lc.kills = NewArray(nb, [..] Mlc_Kill,, allocator = temp);
    for * lc.defs it.allocator = temp;
    for * lc.kills it.allocator = temp;
    po: [..] Mbb; po.allocator = temp;
    mcfg_post_order(mfn.first_block, *po);
    for < po lc_process_block(lc, it);
}
