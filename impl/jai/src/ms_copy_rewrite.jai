// PeepholeOptimizer's copy rewriting: ValueTracker, findNextSource / getNewSource / insertPHI, the Rewriters
// (COPY, INSERT_SUBREG, EXTRACT_SUBREG, REG_SEQUENCE, uncoalescable bitcasts), optimizeCoalescableCopy and
// optimizeUncoalescableCopy. Ported from llvm/lib/CodeGen/PeepholeOptimizer.cpp.
// X86 has no RegSequenceLike / InsertSubregLike / ExtractSubregLike instructions; REG_SEQUENCE inputs are
// decoded generically (TargetInstrInfo::getRegSequenceInputs).

Ms_Rsp :: struct { reg: Mreg; sub: u32; }        // RegSubRegPair

Ms_Vt_Result :: struct {
    srcs: [..] Ms_Rsp;
    inst: Mi = MI_NONE;
}
ms_vtr_valid :: (r: *Ms_Vt_Result) -> bool { return r.srcs.count != 0; }
ms_vtr_one :: (reg: Mreg, sub: u32) -> Ms_Vt_Result { r: Ms_Vt_Result; r.srcs.allocator = temp; array_add(*r.srcs, .{reg, sub}); return r; }

Ms_Value_Tracker :: struct {
    def: Mi = MI_NONE;
    def_idx: s64;
    def_sub_reg: u32;
    reg: Mreg;
}

ms_vt_init :: (reg: Mreg, def_sub: u32) -> Ms_Value_Tracker {
    vt: Ms_Value_Tracker;
    vt.def_sub_reg = def_sub;
    vt.reg = reg;
    if !mreg_is_physical(reg) {
        vt.def = mri_get_vreg_def(reg);
        h := mri_reg_list_head(reg);
        vt.def_idx = ifx h != MI_NONE then mo_index_in_parent(h) else 0;
    }
    return vt;
}

// TargetRegisterInfo::isSubRegValidForRegClass
ms_is_sub_reg_valid_for_rc :: (rc: u32, idx: u32) -> bool {
    if idx == 0 return true;
    return x86_rc_sub_class_with_sub_reg(rc, idx) == cast(s32) rc;
}

ms_vt_from_copy :: (vt: *Ms_Value_Tracker) -> Ms_Vt_Result {
    d := vt.def;
    src := mi_op(d, 1);
    if src.flags & MO_UNDEF return .{};
    reg := src.reg;
    sub := cast(u32) src.sub_reg;
    if vt.def_sub_reg {
        sub = x86_compose_sub_reg_indices(sub, vt.def_sub_reg);
        if mreg_is_virtual(reg) {
            if !ms_is_sub_reg_valid_for_rc(mri_reg_class(reg), sub) return .{};
        } else {
            if !x86_get_sub_reg(reg, sub) return .{};
        }
    }
    return ms_vtr_one(reg, sub);
}

ms_vt_from_bitcast :: (vt: *Ms_Value_Tracker) -> Ms_Vt_Result {
    d := vt.def;
    if mi_may_raise_fp_exception(d) || mi_has_unmodeled_side_effects(d) return .{};
    if mcid_num_defs(mi_opc(d)) != 1 return .{};
    n := mi_num_operands(d);
    src_idx := n;
    k := vt.def_idx + 1;
    while k < n {
        op := mi_op(d, k);
        k += 1;
        if op.kind != .REGISTER || !op.reg continue;
        if (op.flags & MO_IMPLICIT) && (op.flags & MO_DEAD) continue;
        if src_idx != n return .{};
        src_idx = k - 1;
    }
    if src_idx >= n return .{};
    for u: ra_vreg_use_nodbg_instrs(mi_op(d, vt.def_idx).reg) if mi_opc(u) == X86.SUBREG_TO_REG return .{};
    src := mi_op(d, src_idx);
    if src.flags & MO_UNDEF return .{};
    return ms_vtr_one(src.reg, src.sub_reg);
}

ms_vt_from_reg_sequence :: (vt: *Ms_Value_Tracker) -> Ms_Vt_Result {
    d := vt.def;
    // getRegSequenceInputs: (reg, subreg, subidx) triples
    k := 1;
    while k + 1 < mi_num_operands(d) {
        op := mi_op(d, k);
        sub_idx := cast(u32) mi_op(d, k + 1).imm;
        k += 2;
        if op.flags & MO_UNDEF continue;
        if sub_idx == vt.def_sub_reg return ms_vtr_one(op.reg, op.sub_reg);
    }
    k = 1;
    while k + 1 < mi_num_operands(d) {
        op := mi_op(d, k);
        sub_idx := cast(u32) mi_op(d, k + 1).imm;
        k += 2;
        if op.flags & MO_UNDEF continue;
        dm := ra_sub_reg_lane_mask(vt.def_sub_reg); tm := ra_sub_reg_lane_mask(sub_idx);
        if (dm & tm) != dm continue;
        // reverseComposeSubRegIndices(sub_idx, def_sub): the index R with compose(sub_idx, R) == def_sub
        rev: u32 = 0;
        for r: 1..X86.NUM_TARGET_SUBREGS-1 if x86_compose_sub_reg_indices(sub_idx, cast(u32) r) == vt.def_sub_reg { rev = cast(u32) r; break; }
        if !rev continue;
        composed := x86_compose_sub_reg_indices(op.sub_reg, rev);
        if !ms_is_sub_reg_valid_for_rc(mri_reg_class(op.reg), composed) return .{};
        return ms_vtr_one(op.reg, composed);
    }
    return .{};
}

ms_vt_from_insert_subreg :: (vt: *Ms_Value_Tracker) -> Ms_Vt_Result {
    d := vt.def;
    base := mi_op(d, 1); ins := mi_op(d, 2); sub_idx := cast(u32) mi_op(d, 3).imm;
    if ins.flags & MO_UNDEF return .{};
    if sub_idx == vt.def_sub_reg return ms_vtr_one(ins.reg, ins.sub_reg);
    if mri_reg_class(mi_op(d, vt.def_idx).reg) != mri_reg_class(base.reg) || base.sub_reg return .{};
    if ra_sub_reg_lane_mask(vt.def_sub_reg) & ra_sub_reg_lane_mask(sub_idx) return .{};
    return ms_vtr_one(base.reg, vt.def_sub_reg);
}

ms_vt_from_extract_subreg :: (vt: *Ms_Value_Tracker) -> Ms_Vt_Result {
    d := vt.def;
    if vt.def_sub_reg return .{};
    src := mi_op(d, 1);
    if src.flags & MO_UNDEF return .{};
    if src.sub_reg return .{};
    return ms_vtr_one(src.reg, cast(u32) mi_op(d, 2).imm);
}

ms_vt_from_subreg_to_reg :: (vt: *Ms_Value_Tracker) -> Ms_Vt_Result {
    d := vt.def;
    if vt.def_sub_reg != cast(u32) mi_op(d, 2).imm return .{};
    if mi_op(d, 1).sub_reg return .{};
    return ms_vtr_one(mi_op(d, 1).reg, cast(u32) mi_op(d, 2).imm);
}

ms_vt_from_phi :: (vt: *Ms_Value_Tracker) -> Ms_Vt_Result {
    d := vt.def;
    r: Ms_Vt_Result; r.srcs.allocator = temp;
    k := 1;
    while k < mi_num_operands(d) {
        op := mi_op(d, k);
        if op.flags & MO_UNDEF return .{};
        array_add(*r.srcs, .{op.reg, op.sub_reg});
        k += 2;
    }
    return r;
}

ms_vt_next_source :: (vt: *Ms_Value_Tracker) -> Ms_Vt_Result {
    if vt.def == MI_NONE return .{};
    d := vt.def;
    o := mi_opc(d);
    res: Ms_Vt_Result;
    if o == X86.COPY res = ms_vt_from_copy(vt);
    else if mcid_has(o, MCID.Bitcast) res = ms_vt_from_bitcast(vt);
    else if o == X86.REG_SEQUENCE res = ms_vt_from_reg_sequence(vt);
    else if o == X86.INSERT_SUBREG res = ms_vt_from_insert_subreg(vt);
    else if o == X86.EXTRACT_SUBREG res = ms_vt_from_extract_subreg(vt);
    else if o == X86.SUBREG_TO_REG res = ms_vt_from_subreg_to_reg(vt);
    else if o == X86.PHI res = ms_vt_from_phi(vt);
    if ms_vtr_valid(*res) {
        one := res.srcs.count == 1;
        if one vt.reg = res.srcs[0].reg;
        res.inst = d;
        if !mreg_is_physical(vt.reg) && one {
            h := mri_reg_list_head(vt.reg);
            if h != MI_NONE && (mfn.operands[h].flags & MO_DEF) {
                vt.def = mfn.operands[h].parent;
                vt.def_idx = mo_index_in_parent(h);
                vt.def_sub_reg = res.srcs[0].sub;
            } else vt.def = MI_NONE;
            return res;
        }
    }
    vt.def = MI_NONE;
    return res;
}

// RewriteMapTy
Ms_Rewrite_Entry :: struct { key: Ms_Rsp; res: Ms_Vt_Result; }
ms_rm_find :: (m: *[..] Ms_Rewrite_Entry, key: Ms_Rsp) -> *Ms_Vt_Result {
    for * m.* if it.key.reg == key.reg && it.key.sub == key.sub return *it.res;
    return null;
}

// shareSameRegisterFile (TargetRegisterInfo::shouldRewriteCopySrc; X86 does not override it)
ms_should_rewrite_copy_src :: (def_rc_in: u32, def_sub_in: u32, src_rc_in: u32, src_sub_in: u32) -> bool {
    def_rc := def_rc_in; def_sub := def_sub_in; src_rc := src_rc_in; src_sub := src_sub_in;
    if def_rc == src_rc return true;
    if src_sub && def_sub {
        rc := trc_get_common_super_reg_class(src_rc, src_sub, def_rc, def_sub);
        return rc >= 0;
    }
    if !src_sub { t := def_sub; def_sub = src_sub; src_sub = t; t2 := def_rc; def_rc = src_rc; src_rc = t2; }
    if src_sub return trc_get_matching_super_reg_class(src_rc, def_rc, src_sub) >= 0;
    return x86_rc_common_sub_class(def_rc, src_rc) >= 0;
}

MS_REWRITE_PHI_LIMIT :: 10;

ms_find_next_source :: (def_rc: u32, def_sub: u32, start: Ms_Rsp, rm: *[..] Ms_Rewrite_Entry) -> bool {
    reg := start.reg;
    cur := start;
    to_look: [..] Ms_Rsp; to_look.allocator = temp;
    array_add(*to_look, cur);
    phi_count := 0;
    while to_look.count {
        cur = to_look[to_look.count - 1];
        to_look.count -= 1;
        if mreg_is_physical(cur.reg) return false;
        vt := ms_vt_init(cur.reg, cur.sub);
        while true {
            res := ms_vt_next_source(*vt);
            if !ms_vtr_valid(*res) return false;
            existing := ms_rm_find(rm, cur);
            if existing {
                if existing.srcs.count > 1 return false;
                break;
            }
            array_add(rm, .{cur, res});
            if res.srcs.count > 1 {
                phi_count += 1;
                if phi_count >= MS_REWRITE_PHI_LIMIT return false;
                for res.srcs array_add(*to_look, it);
                break;
            }
            cur = res.srcs[0];
            if mreg_is_physical(cur.reg) return false;
            if !ms_should_rewrite_copy_src(def_rc, def_sub, mri_reg_class(cur.reg), cur.sub) continue;
            if phi_count > 0 && cur.sub != 0 continue;
            break;
        }
    }
    return cur.reg != reg;
}

ms_insert_phi :: (srcs: [] Ms_Rsp, orig_phi: Mi) -> Mi {
    nv := mri_create_vreg(mri_reg_class(srcs[0].reg));
    p := ms_build(mfn.instrs[orig_phi].parent, orig_phi, X86.PHI, mfn.instrs[orig_phi].debug_loc);
    mi_add_reg(p, nv, MO_DEF);
    k := 2;
    for srcs {
        mi_add_reg(p, it.reg, 0, cast(u16) it.sub);
        mi_add_mbb(p, cast(Mbb) mi_op(orig_phi, k).index);
        mri_clear_kill_flags(it.reg);
        k += 2;
    }
    return p;
}

ms_get_new_source :: (def: Ms_Rsp, rm: *[..] Ms_Rewrite_Entry, handle_multiple := true) -> Ms_Rsp {
    look := def;
    while true {
        res := ms_rm_find(rm, look);
        if !res return look;
        if res.srcs.count == 1 { look = res.srcs[0]; continue; }
        if !handle_multiple break;
        new_srcs: [..] Ms_Rsp; new_srcs.allocator = temp;
        for res.srcs array_add(*new_srcs, ms_get_new_source(it, rm, handle_multiple));
        p := ms_insert_phi(new_srcs, res.inst);
        return .{mi_op(p, 0).reg, mi_op(p, 0).sub_reg};
    }
    return .{0, 0};
}

// ---------------------------------------------------------------- rewriters
Ms_Rewriter_Kind :: enum u8 { COPY; UNCOALESCABLE; INSERT_SUBREG; EXTRACT_SUBREG; REG_SEQUENCE; }
Ms_Rewriter :: struct { kind: Ms_Rewriter_Kind; mi: Mi; cur: s64; num_defs: s64; }

ms_rw_next :: (rw: *Ms_Rewriter, src: *Ms_Rsp, dst: *Ms_Rsp) -> bool {
    i := rw.mi;
    if rw.kind == {
        case .COPY;
            rw.cur += 1;
            if rw.cur > 1 return false;
            src.* = .{mi_op(i, rw.cur).reg, mi_op(i, rw.cur).sub_reg};
            dst.* = .{mi_op(i, 0).reg, mi_op(i, 0).sub_reg};
            return true;
        case .UNCOALESCABLE;
            if rw.cur == rw.num_defs return false;
            while mi_op(i, rw.cur).flags & MO_DEAD { rw.cur += 1; if rw.cur == rw.num_defs return false; }
            src.* = .{0, 0};
            dst.* = .{mi_op(i, rw.cur).reg, mi_op(i, rw.cur).sub_reg};
            rw.cur += 1;
            return true;
        case .INSERT_SUBREG;
            if rw.cur == 2 return false;
            rw.cur = 2;
            src.* = .{mi_op(i, 2).reg, mi_op(i, 2).sub_reg};
            if mi_op(i, 0).sub_reg return false;
            dst.* = .{mi_op(i, 0).reg, cast(u32) mi_op(i, 3).imm};
            return true;
        case .EXTRACT_SUBREG;
            if rw.cur == 1 return false;
            rw.cur = 1;
            if mi_op(i, 1).sub_reg return false;
            src.* = .{mi_op(i, 1).reg, cast(u32) mi_op(i, 2).imm};
            dst.* = .{mi_op(i, 0).reg, mi_op(i, 0).sub_reg};
            return true;
        case .REG_SEQUENCE;
            rw.cur += 2;
            if rw.cur >= mi_num_operands(i) return false;
            src.* = .{mi_op(i, rw.cur).reg, mi_op(i, rw.cur).sub_reg};
            dst.* = .{mi_op(i, 0).reg, cast(u32) mi_op(i, rw.cur + 1).imm};
            return true;
    }
    return false;
}

ms_rw_rewrite :: (rw: *Ms_Rewriter, reg: Mreg, sub: u32) -> bool {
    i := rw.mi;
    if rw.kind == {
        case .COPY; #through;
        case .REG_SEQUENCE;
            mo_set_reg(mi_op_id(i, rw.cur), reg); mi_op(i, rw.cur).sub_reg = cast(u16) sub;
            return true;
        case .UNCOALESCABLE; return false;
        case .INSERT_SUBREG;
            if rw.cur != 2 return false;
            mo_set_reg(mi_op_id(i, 2), reg); mi_op(i, 2).sub_reg = cast(u16) sub;
            return true;
        case .EXTRACT_SUBREG;
            if rw.cur != 1 return false;
            mo_set_reg(mi_op_id(i, 1), reg);
            if !sub {
                rw.cur = -1;
                mi_remove_operand(i, 2);
                mfn.instrs[i].opcode = X86.COPY;
                return true;
            }
            mi_op(i, 2).imm = sub;
            return true;
    }
    return false;
}

ms_is_coalescable_copy :: (i: Mi) -> bool {
    o := mi_opc(i);
    return o == X86.COPY || o == X86.REG_SEQUENCE || o == X86.INSERT_SUBREG || o == X86.EXTRACT_SUBREG;
}
ms_is_uncoalescable_copy :: (i: Mi) -> bool { return mcid_has(mi_opc(i), MCID.Bitcast); }

ms_optimize_coalescable_copy_impl :: (rw: *Ms_Rewriter) -> bool {
    changed := false;
    dst, track: Ms_Rsp;
    while ms_rw_next(rw, *track, *dst) {
        if mreg_is_physical(dst.reg) continue;
        def_rc := mri_reg_class(dst.reg);
        rm: [..] Ms_Rewrite_Entry; rm.allocator = temp;
        if !ms_find_next_source(def_rc, dst.sub, track, *rm) continue;
        ns := ms_get_new_source(track, *rm, false);
        if !ns.reg continue;
        if ns.sub {
            with_sub := x86_rc_sub_class_with_sub_reg(mri_reg_class(ns.reg), ns.sub);
            if with_sub < 0 || !mri_constrain_reg_class(ns.reg, cast(u32) with_sub) continue;
            changed = true;
        }
        if ms_rw_rewrite(rw, ns.reg, ns.sub) {
            mri_clear_kill_flags(ns.reg);
            changed = true;
        }
    }
    return changed;
}

ms_optimize_coalescable_copy :: (i: Mi) -> bool {
    if mreg_is_physical(mi_op(i, 0).reg) return false;
    rw: Ms_Rewriter; rw.mi = i;
    if mi_opc(i) == {
        case X86.COPY; rw.kind = .COPY;
        case X86.INSERT_SUBREG; rw.kind = .INSERT_SUBREG;
        case X86.EXTRACT_SUBREG; rw.kind = .EXTRACT_SUBREG;
        case X86.REG_SEQUENCE; rw.kind = .REG_SEQUENCE; rw.cur = -1;
        case;
            if !mcid_has(mi_opc(i), MCID.Bitcast) return false;
            rw.kind = .UNCOALESCABLE; rw.num_defs = mcid_num_defs(mi_opc(i));
    }
    return ms_optimize_coalescable_copy_impl(*rw);
}

// rewriteSource
ms_rewrite_source :: (copy_like: Mi, def: Ms_Rsp, rm: *[..] Ms_Rewrite_Entry) -> Mi {
    ns := ms_get_new_source(def, rm);
    nv := mri_create_vreg(mri_reg_class(def.reg));
    if ns.sub {
        with_sub := x86_rc_sub_class_with_sub_reg(mri_reg_class(ns.reg), ns.sub);
        if with_sub < 0 || !mri_constrain_reg_class(ns.reg, cast(u32) with_sub) ra_fatal("replacement register cannot support subregister");
    }
    c := ms_build(mfn.instrs[copy_like].parent, copy_like, X86.COPY, mfn.instrs[copy_like].debug_loc);
    mi_add_reg(c, nv, MO_DEF);
    mi_add_reg(c, ns.reg, 0, cast(u16) ns.sub);
    if def.sub { mi_op(c, 0).sub_reg = cast(u16) def.sub; mi_op(c, 0).flags |= MO_UNDEF; }
    mri_replace_reg_with(def.reg, nv);
    mri_clear_kill_flags(nv);
    mri_clear_kill_flags(ns.reg);
    return c;
}

// optimizeUncoalescableCopy: returns the new copies through `out` (they join LocalMIs)
ms_optimize_uncoalescable_copy :: (i: Mi, out: *[..] Mi) -> bool {
    rw: Ms_Rewriter; rw.kind = .UNCOALESCABLE; rw.mi = i; rw.num_defs = mcid_num_defs(mi_opc(i));
    rm: [..] Ms_Rewrite_Entry; rm.allocator = temp;
    src, def: Ms_Rsp;
    pairs: [..] Ms_Rsp; pairs.allocator = temp;
    while ms_rw_next(*rw, *src, *def) {
        if mreg_is_physical(def.reg) return false;
        if !ms_find_next_source(mri_reg_class(def.reg), def.sub, def, *rm) return false;
        array_add(*pairs, def);
    }
    for pairs array_add(out, ms_rewrite_source(i, it, *rm));
    mi_erase(i);
    return true;
}
