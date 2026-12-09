// select-optimize: a port of llvm/lib/CodeGen/SelectOptimize.cpp (SelectOptimizePass::run / SelectOptimizeImpl:
// optimizeSelects, optimizeSelectsBase / InnerLoops, collectSelectGroups, findProfitableSIGroupsBase / InnerLoops,
// isConvertToBranchProfitableBase, hasExpensiveColdOperand, getExclBackwardsSlice, isSelectHighlyPredictable,
// checkLoopHeuristics, computeLoopCosts, getMispredictionCost, getPredictedPathCost, convertProfitableSIGroups,
// getTrueOrFalseValue). opt only: llc's TargetPassConfig adds it only with -disable-select-optimize=false.
//
// x86 answers: TargetLowering::isSelectSupported is the base `true`; TTI::enableSelectOptimize and
// shouldTreatInstructionLikeSelect are TargetTransformInfoImplBase's; isPredictableSelectExpensive is
// SchedModel.isOutOfOrder() (X86ISelLowering.cpp) and MispredictPenalty comes from the tune CPU's scheduling model
// (gen_x86_sched.jai). Remarks are not emitted (no -pass-remarks support for this pass); the statistics are not kept.

so_cl: struct {
    cold_operand_threshold: u64 = 20;          // -cold-operand-threshold
    cold_operand_max_cost_multiplier: u64 = 1; // -cold-operand-max-cost-multiplier
    gain_gradient_threshold: u64 = 25;         // -select-opti-loop-gradient-gain-threshold
    gain_cycle_threshold: u64 = 4;             // -select-opti-loop-cycle-gain-threshold
    gain_relative_threshold: u64 = 8;          // -select-opti-loop-relative-gain-threshold
    mispredict_default_rate: u64 = 25;         // -mispredict-default-rate
    disable_loop_level_heuristics := false;    // -disable-loop-level-heuristics
};
so_parse_cl_opt :: (name: string, value: string, has_value: bool) -> bool {
    uint_opt :: (p: *u64) #expand {
        if !has_value fatal("option -% needs a value", name);
        v, ok, rest := string_to_int(value);
        if !ok || rest.count || v < 0 || v > 0xFFFF_FFFF fatal("invalid unsigned value '%' for option -%", value, name);
        p.* = cast(u64) v;
    }
    if name == {
        case "cold-operand-threshold"; uint_opt(*so_cl.cold_operand_threshold);
        case "cold-operand-max-cost-multiplier"; uint_opt(*so_cl.cold_operand_max_cost_multiplier);
        case "select-opti-loop-gradient-gain-threshold"; uint_opt(*so_cl.gain_gradient_threshold);
        case "select-opti-loop-cycle-gain-threshold"; uint_opt(*so_cl.gain_cycle_threshold);
        case "select-opti-loop-relative-gain-threshold"; uint_opt(*so_cl.gain_relative_threshold);
        case "mispredict-default-rate"; uint_opt(*so_cl.mispredict_default_rate);
        case "disable-loop-level-heuristics";
            if !has_value || value == "true" || value == "1" || value == "TRUE" || value == "True" so_cl.disable_loop_level_heuristics = true;
            else if value == "false" || value == "0" || value == "FALSE" || value == "False" so_cl.disable_loop_level_heuristics = false;
            else fatal("invalid boolean value '%' for option -%", value, name);
        case; return false;
    }
    return true;
}

// SelectLike: a select, or a BinaryOperator (add/sub/or) with an auxiliary operand at cond_idx
So_Select_Like :: struct {
    i: Value_Id;
    inverted: bool;
    cond_idx: u32;
}
So_Group :: struct {
    cond: Value_Id;
    selects: [..] So_Select_Like;
}
So_Cost_Info :: struct { pred: Scaled64; non_pred: Scaled64; }

So_State :: struct {
    f: Value_Id;
    t: *Tti;
    li: *Loop_Info;
    bfi: *Bfi;
    psi: *Psi;
}
so: So_State;

so_true_value :: (s: So_Select_Like, honor_inverts := true) -> Value_Id {
    if s.inverted && honor_inverts return so_false_value(s, false);
    if inst_op(s.i) == .SELECT return op(s.i, 1);
    return NONE;   // Or(zext) etc.: the true value does not exist yet
}
so_false_value :: (s: So_Select_Like, honor_inverts := true) -> Value_Id {
    if s.inverted && honor_inverts return so_true_value(s, false);
    if inst_op(s.i) == .SELECT return op(s.i, 2);
    return op(s.i, 1 - s.cond_idx);
}

// SelectLike::getOpCostOnBranch
so_op_cost_on_branch :: (s: So_Select_Like, is_true: bool, costs: *Table(Value_Id, So_Cost_Info)) -> Scaled64 {
    v := ifx is_true then so_true_value(s) else so_false_value(s);
    if v != NONE {
        if is_inst(v) {
            found, c := table_find(costs, v);
            return ifx found then c.non_pred else sn_zero();
        }
        return sn_zero();
    }
    cost := tti_arith_cost(so.t, inst_op(s.i), vtype(s.i), TCK_LATENCY, OI_ANY, .{OK_UNIFORM_CONSTANT_VALUE, OP_POWER_OF_2});
    total := sn_get(cast(u64) cost_value(cost));
    o := op(s.i, 1 - s.cond_idx);
    if is_inst(o) {
        found, c := table_find(costs, o);
        if found total = sn_add(total, c.non_pred);
    }
    return total;
}

sn_max :: (a: Scaled64, b: Scaled64) -> Scaled64 { return ifx sn_lt(a, b) then b else a; }

// SelectOptimizePass::run
select_optimize_run :: (f: Value_Id) -> Preserved {
    t := ir.triple;
    if opts.mtriple.count t = opts.mtriple;
    if triple_parse(t).arch == .UnknownArch fatal("pass 'select-optimize' requires TargetMachine");
    tt := tti_get(f);
    if tt.kind != .X86 fatal("select-optimize: only x86 targets are supported");
    // isSelectSupported: true for every kind; TTI->enableSelectOptimize(): true
    p := psi_cached_or_null();
    if !p {   // reportFatalUsageError
        write_string("LLVM ERROR: this pass requires the profile-summary module analysis to be available\n", to_standard_error = true);
        exit(1);
    }
    so = .{};
    so.f = f; so.t = tt; so.psi = p;
    so.bfi = get_bfi(f);
    if should_optimize_for_size_fn(f, p, so.bfi) return PRESERVE_ALL;
    so.li = get_loop_info(f);
    if !so_optimize_selects(f) return PRESERVE_ALL;
    return PRESERVE_NONE;
}

so_optimize_selects :: (f: Value_Id) -> bool {
    prof: [..] So_Group; prof.allocator = temp;
    // optimizeSelectsBase
    {
        groups: [..] So_Group; groups.allocator = temp;
        for bb: fn_blocks(f) {
            l := li_loop_for(so.li, bb);
            if l != NONE && li_is_innermost(so.li, l) continue;
            so_collect_select_groups(bb, *groups);
        }
        for groups if so_is_convert_to_branch_profitable_base(*it) array_add(*prof, it);
    }
    // optimizeSelectsInnerLoops
    {
        loops: [..] Loop_Id; loops.allocator = temp;
        for so.li.top_level array_add(*loops, it);
        i := 0;
        while i < loops.count { for li_subloops(so.li, loops[i]) array_add(*loops, it); i += 1; }
        for l: loops {
            if !li_is_innermost(so.li, l) continue;
            groups: [..] So_Group; groups.allocator = temp;
            for bb: li_blocks(so.li, l) so_collect_select_groups(bb, *groups);
            so_find_profitable_groups_inner_loops(l, groups, *prof);
        }
    }
    so_convert_profitable_groups(prof);
    return prof.count != 0;
}

So_Info :: struct { cond: Value_Id; is_aux: bool; is_inverted: bool; cond_idx: u32; }

// collectSelectGroups
so_collect_select_groups :: (bb: Value_Id, groups: *[..] So_Group) {
    info: Table(Value_Id, So_Info);
    info.allocator = temp;
    seen_cmp: [..] Value_Id; seen_cmp.allocator = temp;   // SmallSetVector<CmpInst *>

    // ProcessSelectInfo: (found, info) of the entry inserted for i (or none)
    process :: (i: Value_Id, info: *Table(Value_Id, So_Info), seen_cmp: *[..] Value_Id) -> (bool, So_Info) {
        o := inst_op(i);
        if o == .ICMP || o == .FCMP {
            dup := false; for seen_cmp.* if it == i dup = true;
            if !dup array_add(seen_cmp, i);
            return false, .{};
        }
        add :: (info: *Table(Value_Id, So_Info), i: Value_Id, e: So_Info) -> So_Info {
            found, old := table_find(info, i);
            if found return old;
            table_set(info, i, e);
            return e;
        }
        // m_OneUse(m_ZExtOrSExt(m_Value(Cond))) with an i1 Cond
        if (o == .ZEXT || o == .SEXT) && has_one_use(i) {
            c := op(i, 0);
            if so_is_i1(vtype(c)) {
                ok, x := pm_not(c);
                inverted := ok;
                if ok c = x;
                { e := add(info, i, .{c, true, inverted, 0}); return true, e; }
            }
        }
        {
            ok, x := pm_not(i);
            if ok { e := add(info, i, .{x, true, true, 0}); return true, e; }
        }
        if o == .SELECT {
            c := op(i, 0);
            ok, x := pm_not(c);
            if ok c = x;
            { e := add(info, i, .{c, false, ok, 0}); return true, e; }
        }
        // m_Shr(m_Value(Val), m_ConstantInt(Shift)) with the shift by bitwidth - 1
        if (o == .LSHR || o == .ASHR) && vkind(op(i, 1)) == .C_INT && type_kind(vtype(i)) == .INT &&
           cast(u64) type_int_width(vtype(i)) == so_const_zext_plus_one(op(i, 1)) {
            val := op(i, 0);
            for cmp: seen_cmp.* {
                pred := inst_pred(cmp);
                if val != op(cmp, 0) continue;
                rhs := op(cmp, 1);
                if (pred == ICMP_SGT && so_is_const_int_value(rhs, -1)) || (pred == ICMP_SGE && pm_zero(rhs)) ||
                   (pred == ICMP_SLT && pm_zero(rhs)) || (pred == ICMP_SLE && so_is_const_int_value(rhs, -1)) {
                    inverted := pred == ICMP_SGT || pred == ICMP_SGE;
                    { e := add(info, i, .{cmp, true, inverted, 0}); return true, e; }
                }
            }
            return false, .{};
        }
        // BinOp(Aux(X), Y): m_c_BinOp(m_Value(), m_OneUse(m_ZExtOrSExt(m_Value(X)))) with an i1 X, or
        // m_c_BinOp(m_Value(), m_OneUse(m_Shr(m_Value(X), m_ConstantInt(Shift)))) with X's width Shift + 1
        if is_binary_op(o) {
            if so_match_binop_aux(i) {
                if o != .ADD && o != .SUB && o != .OR return false, .{};
                if o == .OR && so_is_i1(vtype(i)) return false, .{};
                idx: u32 = ifx o == .SUB then cast(u32) 1 else 0;
                while idx < 2 {
                    found, ex := table_find(info, op(i, idx));
                    if found && ex.is_aux { e := add(info, i, .{ex.cond, false, ex.is_inverted, idx}); return true, e; }
                    idx += 1;
                }
            }
        }
        return false, .{};
    }

    already_processed := false;
    cur_found := false; cur: So_Info;
    i := block_first(bb);
    while i != NONE {
        ii := i;
        i = inst_next(i);
        if is_debug_or_pseudo_inst(ii) continue;
        if !already_processed { cur_found, cur = process(ii, *info, *seen_cmp); }
        else already_processed = false;
        if !cur_found || cur.is_aux continue;
        if !so_should_treat_instruction_like_select(ii) continue;
        cond := cur.cond;
        if !(type_kind(vtype(cond)) == .INT && type_int_width(vtype(cond)) == 1) continue;   // vector conditions
        g: So_Group;
        g.cond = cond;
        g.selects.allocator = temp;
        array_add(*g.selects, .{ii, cur.is_inverted, cur.cond_idx});
        // isSelectKindSupported: TLI->isSelectSupported is true for every kind
        while i != NONE {
            ni := i;
            if is_debug_or_pseudo_inst(ni) { i = inst_next(i); continue; }
            cur_found, cur = process(ni, *info, *seen_cmp);
            if !cur_found { already_processed = true; break; }
            if cond != cur.cond { already_processed = true; break; }
            if !cur.is_aux array_add(*g.selects, .{ni, cur.is_inverted, cur.cond_idx});
            i = inst_next(i);
        }
        array_add(groups, g);
    }
}

so_is_i1 :: (t: Type_Id) -> bool { return type_kind(t) == .INT && type_int_width(t) == 1; }
so_const_zext_plus_one :: (c: Value_Id) -> u64 {
    // Shift->getZExtValue() + 1 (the shift amount of a legal shift fits in 64 bits)
    a := const_ap(c);
    if ap_active_bits(a) > 64 return 0;
    return ap_zext_value(a) + 1;
}
// m_ConstantInt<-1>: a ConstantInt whose sign-extended value is -1 (and fits in 64 bits)
so_is_const_int_value :: (c: Value_Id, v: s64) -> bool {
    if vkind(c) != .C_INT return false;
    if type_int_width(vtype(c)) > 64 && !pm_all_ones(c) return false;
    return const_int_sext(c) == v;
}
// the m_c_BinOp(m_Value(), m_OneUse(aux)) patterns of collectSelectGroups
so_match_binop_aux :: (i: Value_Id) -> bool {
    // first the zext/sext pattern: commuted operand order (op1 first), X bound by the first match
    {
        x: Value_Id = NONE;
        for k: 0..1 {
            o := op(i, cast(u32) (1 - k));
            if is_inst(o) && has_one_use(o) && (inst_op(o) == .ZEXT || inst_op(o) == .SEXT) { x = op(o, 0); break; }
        }
        if x != NONE && so_is_i1(vtype(x)) return true;
    }
    {
        for k: 0..1 {
            o := op(i, cast(u32) (1 - k));
            if is_inst(o) && has_one_use(o) && (inst_op(o) == .LSHR || inst_op(o) == .ASHR) && vkind(op(o, 1)) == .C_INT {
                x := op(o, 0);
                return type_kind(vtype(x)) == .INT && cast(u64) type_int_width(vtype(x)) == so_const_zext_plus_one(op(o, 1));
            }
        }
    }
    return false;
}

// TargetTransformInfoImplBase::shouldTreatInstructionLikeSelect
so_should_treat_instruction_like_select :: (i: Value_Id) -> bool {
    if inst_op(i) != .SELECT return false;
    if is_constant_kind(vkind(op(i, 1))) && is_constant_kind(vkind(op(i, 2))) return false;
    ok := pm_logical_op(i);
    return !ok;
}

// extractBranchWeights(SelectLike): selects only
so_extract_branch_weights :: (s: So_Select_Like) -> (bool, u64, u64) {
    if inst_op(s.i) != .SELECT return false, 0, 0;
    ok, t, f := extract_branch_weights_2(s.i);
    return ok, t, f;
}

// EmitAndPrintRemark(ORE, OptimizationRemark[Missed](DEBUG_TYPE, "SelectOpti", I) << Msg)
so_remark :: (kind: Remark_Kind, i: Value_Id, msg: string) { so_remark(kind, i, .[S(msg)]); }
so_remark :: (kind: Remark_Kind, i: Value_Id, parts: [] Rem_Part) {
    if !remarks_kind_enabled(kind, "select-optimize") return;
    r := rem_at_inst(kind, "select-optimize", "SelectOpti", i);
    rem_add_parts(*r, parts);
    rem_emit(*r);
}
// Scaled64::toString() (DefaultPrecision 10)
so_sn_str :: (x: Scaled64) -> string { return sn_to_string(x.digits, x.scale, 10); }
// isConvertToBranchProfitableBase
so_is_convert_to_branch_profitable_base :: (g: *So_Group) -> bool {
    s := g.selects[0];
    bb := inst_block(s.i);
    // PSI->isColdBlock(BB, BFI)
    ok, cnt := bfi_block_profile_count(so.bfi, bb);
    if ok && psi_is_cold_count(so.psi, cnt) {
        so_remark(.MISSED, s.i, "Not converted to branch because of cold basic block. ");
        return false;
    }
    if get_metadata(s.i, md_fixed("unpredictable")) != NONE {
        so_remark(.MISSED, s.i, "Not converted to branch because of unpredictable branch. ");
        return false;
    }
    if so_is_select_highly_predictable(s) && x86_sched_is_out_of_order(*so.t.xl) {
        so_remark(.PASSED, s.i, "Converted to branch because of highly predictable branch. ");
        return true;
    }
    if so_has_expensive_cold_operand(g) {
        so_remark(.PASSED, s.i, "Converted to branch because of expensive cold operand.");
        return true;
    }
    l := li_loop_for(so.li, bb);
    if l != NONE && !li_is_innermost(so.li, l) && li_loop_latch(so.li, l) == bb && g.selects.count >= 3 {
        so_remark(.PASSED, s.i, "Converted to branch because select group in the latch block is big.");
        return true;
    }
    so_remark(.MISSED, s.i, "Not profitable to convert to branch (base heuristic).");
    return false;
}

// hasExpensiveColdOperand
so_has_expensive_cold_operand :: (g: *So_Group) -> bool {
    cold_operand := false;
    ok, tw, fw := so_extract_branch_weights(g.selects[0]);
    total: u64;
    if ok {
        mn := min(tw, fw);
        total = tw + fw;
        cold_operand = total * so_cl.cold_operand_threshold > 100 * mn;
    } else if so.psi && so.psi.has_summary {
        so_remark(.MISSED, g.selects[0].i, "Profile data available but missing branch-weights metadata for select instruction. ");
    }
    if !cold_operand return false;
    for s: g.selects {
        cold_i: Value_Id = NONE;
        hot: u64;
        if tw < fw { cold_i = so_true_value(s); hot = fw; }
        else { cold_i = so_false_value(s); hot = tw; }
        if cold_i != NONE && is_inst(cold_i) {
            slice: [..] Value_Id; slice.allocator = temp;
            so_get_excl_backwards_slice(cold_i, *slice, s.i, false);
            slice_cost: Cost = COST_ZERO;
            k := slice.count - 1;
            while k >= 0 { slice_cost = cost_add(slice_cost, tti_instruction_cost(so.t, slice[k], TCK_LATENCY)); k -= 1; }
            // divideNearest(SliceCost * HotWeight, TotalWeight)
            adj := slice_cost;
            if cost_valid(adj) adj = (adj * cast(s64) hot + cast(s64) (total / 2)) / cast(s64) total;
            if adj >= C(cast(s64) so_cl.cold_operand_max_cost_multiplier) * TCC_EXPENSIVE return true;
        }
    }
    return false;
}

// isSafeToSinkLoad
so_is_safe_to_sink_load :: (load_i: Value_Id, si: Value_Id) -> bool {
    if inst_block(load_i) != inst_block(si) return false;
    x := load_i;
    while x != si {
        if may_write_to_memory(x) return false;
        x = inst_next(x);
    }
    return true;
}

// getExclBackwardsSlice: `slice` is the std::stack (top = last element)
so_get_excl_backwards_slice :: (i: Value_Id, slice: *[..] Value_Id, si: Value_Id, for_sinking: bool) {
    visited: Table(Value_Id, bool); visited.allocator = temp;
    work: [..] Value_Id; work.allocator = temp;
    array_add(*work, i);
    head := 0;
    freq_i := bfi_get_block_freq(so.bfi, inst_block(i));
    while head < work.count {
        ii := work[head]; head += 1;
        if table_contains(*visited, ii) continue;
        table_set(*visited, ii, true);
        if !has_one_use(ii) continue;
        o := inst_op(ii);
        if for_sinking && (is_terminator(o) || may_have_side_effects(ii) || o == .SELECT || o == .PHI) continue;
        if for_sinking && may_read_from_memory(ii) && !so_is_safe_to_sink_load(ii, si) continue;
        if bfi_get_block_freq(so.bfi, inst_block(ii)) < freq_i continue;
        array_add(slice, ii);
        for k: 0..cast(s64) nops(ii) - 1 {
            x := op(ii, cast(u32) k);
            if x != NONE && is_inst(x) array_add(*work, x);
        }
    }
}

// isSelectHighlyPredictable
so_is_select_highly_predictable :: (s: So_Select_Like) -> bool {
    ok, tw, fw := so_extract_branch_weights(s);
    if ok {
        mx := max(tw, fw);
        sum := tw + fw;
        if sum != 0 {
            p := bprob_get(mx, sum);
            if p > tti_predictable_branch_threshold_prob(so.t) return true;
        }
    }
    return false;
}

// findProfitableSIGroupsInnerLoops
so_find_profitable_groups_inner_loops :: (l: Loop_Id, groups: [..] So_Group, prof: *[..] So_Group) {
    costs: Table(Value_Id, So_Cost_Info); costs.allocator = temp;
    loop_cost: [2] So_Cost_Info;
    if !so_compute_loop_costs(l, groups, *costs, *loop_cost) || !so_check_loop_heuristics(l, *loop_cost) return;
    for g: groups {
        select_cost := sn_zero(); branch_cost := sn_zero();
        for s: g.selects {
            _, c := table_find(*costs, s.i);
            select_cost = sn_max(select_cost, c.pred);
            branch_cost = sn_max(branch_cost, c.non_pred);
        }
        if sn_lt(branch_cost, select_cost) {
            so_remark(.PASSED, g.selects[0].i, .[S("Profitable to convert to branch (loop analysis). BranchCost="), S(so_sn_str(branch_cost)), S(", SelectCost="), S(so_sn_str(select_cost)), S(". ")]);
            array_add(prof, g);
        } else {
            so_remark(.MISSED, g.selects[0].i, .[S("Select is more profitable (loop analysis). BranchCost="), S(so_sn_str(branch_cost)), S(", SelectCost="), S(so_sn_str(select_cost)), S(". ")]);
        }
    }
}

// checkLoopHeuristics
so_check_loop_heuristics :: (l: Loop_Id, lc: *[2] So_Cost_Info) -> bool {
    if so_cl.disable_loop_level_heuristics return true;
    at := block_first_non_phi(li_header(so.li, l));
    if sn_lt(lc.*[0].pred, lc.*[0].non_pred) || !sn_lt(lc.*[1].non_pred, lc.*[1].pred) {
        so_remark(.MISSED, at, "No select conversion in the loop due to no reduction of loop's critical path. ");
        return false;
    }
    gain0 := sn_sub(lc.*[0].pred, lc.*[0].non_pred);
    gain1 := sn_sub(lc.*[1].pred, lc.*[1].non_pred);
    if sn_lt(gain1, sn_get(so_cl.gain_cycle_threshold)) || sn_lt(sn_mul(gain1, sn_get(so_cl.gain_relative_threshold)), lc.*[1].pred) {
        if remarks_missed_enabled("select-optimize") {
            relative := sn_div(sn_mul(sn_get(100), gain1), lc.*[1].pred);
            so_remark(.MISSED, at, .[S("No select conversion in the loop due to small reduction of loop's critical path. Gain="), S(so_sn_str(gain1)), S(", RelativeGain="), S(so_sn_str(relative)), S("%. ")]);
        }
        return false;
    }
    if sn_lt(gain0, gain1) {
        gradient := sn_div(sn_mul(sn_get(100), sn_sub(gain1, gain0)), sn_sub(lc.*[1].pred, lc.*[0].pred));
        if sn_lt(gradient, sn_get(so_cl.gain_gradient_threshold)) {
            so_remark(.MISSED, at, .[S("No select conversion in the loop due to small gradient gain. GradientGain="), S(so_sn_str(gradient)), S("%. ")]);
            return false;
        }
    } else if sn_lt(gain1, gain0) {
        so_remark(.MISSED, at, "No select conversion in the loop due to negative gradient gain. ");
        return false;
    }
    return true;
}

// computeLoopCosts
so_compute_loop_costs :: (l: Loop_Id, groups: [..] So_Group, costs: *Table(Value_Id, So_Cost_Info), lc: *[2] So_Cost_Info) -> bool {
    // getSImap / getSGmap (try_emplace: the first entry wins)
    si_map: Table(Value_Id, So_Select_Like); si_map.allocator = temp;
    sg_map: Table(Value_Id, s64); sg_map.allocator = temp;
    for g, gi: groups for s: g.selects {
        if !table_contains(*si_map, s.i) table_set(*si_map, s.i, s);
        if !table_contains(*sg_map, s.i) table_set(*sg_map, s.i, gi);
    }
    for iter: 0..1 {
        max_cost := *lc.*[iter];
        for bb: li_blocks(so.li, l) {
            i := block_first(bb);
            while i != NONE {
                defer i = inst_next(i);
                if is_debug_or_pseudo_inst(i) continue;
                ipred := sn_zero(); inonpred := sn_zero();
                for k: 0..cast(s64) nops(i) - 1 {
                    u := op(i, cast(u32) k);
                    if u == NONE || !is_inst(u) continue;
                    found, c := table_find(costs, u);
                    if found {
                        ipred = sn_max(ipred, c.pred);
                        inonpred = sn_max(inonpred, c.non_pred);
                    }
                }
                lat := tti_instruction_cost(so.t, i, TCK_LATENCY);
                if !cost_valid(lat) {
                    so_remark(.MISSED, i, "Invalid instruction cost preventing analysis and optimization of the inner-most loop containing this instruction. ");
                    return false;
                }
                ipred = sn_add(ipred, sn_get(cast(u64) cost_value(lat)));
                inonpred = sn_add(inonpred, sn_get(cast(u64) cost_value(lat)));
                found, s := table_find(*si_map, i);
                if found {
                    _, gi := table_find(*sg_map, i);
                    g := *groups[gi];
                    true_cost := so_op_cost_on_branch(s, true, costs);
                    false_cost := so_op_cost_on_branch(s, false, costs);
                    path := so_get_predicted_path_cost(true_cost, false_cost, s);
                    cond_cost := sn_zero();
                    if is_inst(g.cond) {
                        fc, c := table_find(costs, g.cond);
                        if fc cond_cost = c.non_pred;
                    }
                    inonpred = sn_add(path, so_get_misprediction_cost(s, cond_cost));
                }
                table_set(costs, i, .{ipred, inonpred});
                max_cost.pred = sn_max(max_cost.pred, ipred);
                max_cost.non_pred = sn_max(max_cost.non_pred, inonpred);
            }
        }
    }
    return true;
}

// getMispredictionCost
so_get_misprediction_cost :: (s: So_Select_Like, cond_cost: Scaled64) -> Scaled64 {
    penalty := x86_sched_mispredict_penalty(*so.t.xl);
    rate: u64 = so_cl.mispredict_default_rate;
    if so_is_select_highly_predictable(s) rate = 0;
    c := sn_mul(sn_max(sn_get(penalty), cond_cost), sn_get(rate));
    return sn_div(c, sn_get(100));
}

// getPredictedPathCost
so_get_predicted_path_cost :: (true_cost: Scaled64, false_cost: Scaled64, s: So_Select_Like) -> Scaled64 {
    ok, tw, fw := so_extract_branch_weights(s);
    if ok {
        sum := tw + fw;
        if sum != 0 {
            p := sn_add(sn_mul(true_cost, sn_get(tw)), sn_mul(false_cost, sn_get(fw)));
            return sn_div(p, sn_get(sum));
        }
    }
    p := sn_max(sn_add(sn_mul(true_cost, sn_get(3)), false_cost), sn_add(sn_mul(false_cost, sn_get(3)), true_cost));
    return sn_div(p, sn_get(4));
}

// getTrueOrFalseValue
So_Ins :: struct { pn: Value_Id; tv: Value_Id; fv: Value_Id; }
so_get_true_or_false_value :: (s: So_Select_Like, is_true: bool, ins: *[..] So_Ins, b: Value_Id) -> Value_Id {
    v := ifx is_true then so_true_value(s) else so_false_value(s);
    if v != NONE {
        if is_inst(v) for ins.* if it.pn == v return ifx is_true then it.tv else it.fv;
        return v;
    }
    bo := s.i;
    cbo := ic_clone_inst(bo);
    aux := op(cbo, s.cond_idx);
    ao := inst_op(aux);
    if ao == .ZEXT || ao == .LSHR set_op(cbo, s.cond_idx, const_int(vtype(cbo), 1));
    else set_op(cbo, s.cond_idx, const_all_ones_of(vtype(cbo)));
    other := 1 - s.cond_idx;
    ov := op(cbo, other);
    if is_inst(ov) for ins.* if it.pn == ov { set_op(cbo, other, ifx is_true then it.tv else it.fv); break; }
    insert_at_position(cbo, b, block_terminator(b), false);
    return cbo;
}

// Instruction::moveBeforePreserving(It) with It's head bit set: i keeps its own debug records, the records at the
// position stay with the instruction there
so_move_before_preserving_head :: (i: Value_Id, pos: Value_Id) {
    inst_unlink(i);
    inst_insert_before(i, pos);
}

// convertProfitableSIGroups
so_convert_profitable_groups :: (prof: [..] So_Group) {
    for * g, gi: prof {
        true_slices: [..] [..] Value_Id; true_slices.allocator = temp;
        false_slices: [..] [..] Value_Id; false_slices.allocator = temp;
        max_true, max_false := 0, 0;
        select_with_profile: Value_Id = NONE;
        select_with_profile_inverted := false;
        for s: g.selects {
            if inst_op(s.i) != .SELECT continue;
            ti := so_true_value(s);
            if ti != NONE && is_inst(ti) {
                sl: [..] Value_Id; sl.allocator = temp;
                so_get_excl_backwards_slice(ti, *sl, s.i, true);
                max_true = max(max_true, sl.count);
                array_add(*true_slices, sl);
            }
            fi := so_false_value(s);
            if fi != NONE && is_inst(fi) {
                sl: [..] Value_Id; sl.allocator = temp;
                so_get_excl_backwards_slice(fi, *sl, s.i, true);
                max_false = max(max_false, sl.count);
                array_add(*false_slices, sl);
            }
            sc := op(s.i, 0);
            has_prof := prof_md(s.i) != NONE;
            if has_prof && g.cond == sc select_with_profile = s.i;
            else if has_prof {
                ok, x := pm_not(sc);
                if ok { g.cond = x; select_with_profile = s.i; select_with_profile_inverted = true; }
            }
        }
        interleave :: (slices: [..] [..] Value_Id, n: s64) -> [..] Value_Id {
            out: [..] Value_Id; out.allocator = temp;
            for 0..n - 1 for * s: slices {
                if s.count { array_add(*out, s.*[s.count - 1]); s.count -= 1; }
            }
            return out;
        }
        true_il := interleave(true_slices, max_true);
        false_il := interleave(false_slices, max_false);

        first := g.selects[0];
        last := g.selects[g.selects.count - 1];
        start := inst_block(first.i);
        end_block := split_basic_block(start, inst_next(last.i), "select.end", head = true);
        bfi_set_block_freq(so.bfi, end_block, bfi_get_block_freq(so.bfi, start));
        erase_inst_with_metadata(block_terminator(start));

        // the auxiliary / debug / pseudo instructions in between move to the end block
        sink: [..] Value_Id; sink.allocator = temp;
        {
            d := first.i;
            n := 0;
            while d != last.i {
                if n < g.selects.count && d == g.selects[n].i n += 1;
                else array_add(*sink, d);
                d = inst_next(d);
            }
        }
        insertion_point := block_first_insertion_pt(end_block);
        for sink so_move_before_preserving_head(it, insertion_point);
        // TransferDbgRecords for the instructions after the first select: each record is inserted at the head of
        // the end block's first insertion point
        {
            x := inst_next(first.i);
            while x != NONE {
                r := records_take(x);
                while r != 0 {
                    nx := dbgr(r).next;
                    dbgr(r).next = 0;
                    records_prepend(block_first_insertion_pt(end_block), r);
                    r = nx;
                }
                x = inst_next(x);
            }
        }

        true_block, false_block: Value_Id = NONE;
        has_select_like :: (g: *So_Group, is_true: bool) -> bool {
            for g.selects if (ifx is_true then so_true_value(it) else so_false_value(it)) == NONE return true;
            return false;
        }
        f := block_fn(start);
        last_dl := get_metadata(last.i, 0);
        if true_il.count || has_select_like(g, true) {
            true_block = create_block(f, "select.true.sink", end_block);
            tbr := create_br(end_block);
            block_append_inst(true_block, tbr);
            set_metadata(tbr, 0, last_dl);
            for true_il inst_move_before_dbg(it, tbr);
        }
        if false_il.count || has_select_like(g, false) {
            false_block = create_block(f, "select.false.sink", end_block);
            fbr := create_br(end_block);
            block_append_inst(false_block, fbr);
            set_metadata(fbr, 0, last_dl);
            for false_il inst_move_before_dbg(it, fbr);
        }
        if true_block == false_block {
            false_block = create_block(f, "select.false", end_block);
            fbr := create_br(end_block);
            block_append_inst(false_block, fbr);
            set_metadata(fbr, 0, get_metadata(first.i, 0));
        }
        tt, ft: Value_Id;
        if true_block == NONE { tt = end_block; ft = false_block; true_block = start; }
        else if false_block == NONE { tt = true_block; ft = end_block; false_block = start; }
        else { tt = true_block; ft = false_block; }

        ib: Irb; irb_set_before(*ib, first.i);
        ib.dbg = get_metadata(first.i, 0);
        fr := new_inst(.FREEZE, vtype(g.cond), 1);
        set_op(fr, 0, g.cond);
        cond_fr := irb_insert(*ib, fr, tconcat(vname(g.cond), ".frozen"));

        ins: [..] So_Ins; ins.allocator = temp;
        ipt := block_first(end_block);
        for s: g.selects {
            pn := create_phi(vtype(s.i), 2);
            insert_at_position(pn, end_block, ipt, true);
            take_name(pn, s.i);
            if so_is_i1(vtype(pn)) {
                for * sg: prof if sg.cond == s.i sg.cond = pn;
            }
            rauw_with_metadata(s.i, pn);
            tv := so_get_true_or_false_value(s, true, *ins, true_block);
            fv := so_get_true_or_false_value(s, false, *ins, false_block);
            array_add(*ins, .{pn, tv, fv});
            phi_add_incoming(pn, tv, true_block);
            phi_add_incoming(pn, fv, false_block);
            set_metadata(pn, 0, get_metadata(s.i, 0));
        }
        br := create_cond_br(cond_fr, tt, ft);
        // CreateCondBr(..., MDSrc = SI): prof, unpredictable, make.implicit and dbg
        copy_metadata_kinds(br, first.i, .[md_fixed("prof"), md_fixed("unpredictable"), md_fixed("make.implicit")]);
        set_metadata(br, 0, get_metadata(first.i, 0));
        irb_insert(*ib, br);
        if select_with_profile != NONE {
            copy_metadata_kinds(br, select_with_profile, .[md_fixed("prof")]);
            if select_with_profile_inverted swap_prof_metadata(br);
        } else {
            set_explicitly_unknown_branch_weights_if_profiled(br, "select-optimize");
        }
        for s: g.selects erase_inst_with_metadata(s.i);
    }
}
