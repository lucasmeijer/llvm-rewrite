// LowerExpectIntrinsic: port of llvm/lib/Transforms/Scalar/LowerExpectIntrinsic.cpp (getBranchWeight,
// handleSwitchExpect, handlePhiDef, handleBrSelExpect, lowerExpectIntrinsic). misexpect:: checks (MisExpect.cpp,
// misexpect_* below) only emit diagnostics: the DiagnosticInfoMisExpect warning (-pgo-warn-misexpect) and the remark.

le_ceil :: (x: float64) -> float64 #foreign cfc_libm "ceil";

le_cl: struct {
    likely_branch_weight: u32 = 2000;    // -likely-branch-weight
    unlikely_branch_weight: u32 = 1;     // -unlikely-branch-weight
};

// true if `c` is a call of llvm.expect / llvm.expect.with.probability (CallInst with a called Function)
le_is_expect_call :: (c: Value_Id) -> bool {
    if !is_inst(c) || inst_op(c) != .CALL return false;
    id := fn_iid(call_called_function(c));
    return id == IID_EXPECT || id == IID_EXPECT_WITH_PROBABILITY;
}

le_confidence :: (ci: Value_Id) -> float64 {
    c := op(ci, 2);
    assert(vkind(c) == .C_FP, "expect with probability needs a ConstantFP");
    return fp_to_f64(type_kind(vtype(c)), const_fp_value(c));
}

// getBranchWeight
le_branch_weight :: (id: Intrinsic_Id, ci: Value_Id, branch_count: s64) -> (u32, u32) {
    if id == IID_EXPECT return le_cl.likely_branch_weight, le_cl.unlikely_branch_weight;
    true_prob := le_confidence(ci);
    false_prob := (1.0 - true_prob) / cast(float64) (branch_count - 1);
    INT32_MAX :: 2147483647.0;
    likely := cast(u32) le_ceil(true_prob * (INT32_MAX - 1) + 1.0);
    unlikely := cast(u32) le_ceil(false_prob * (INT32_MAX - 1) + 1.0);
    return likely, unlikely;
}

le_handle_switch_expect :: (si: Value_Id) -> bool {
    ci := sw_cond(si);
    if !le_is_expect_call(ci) return false;
    id := fn_iid(call_called_function(ci));
    arg := op(ci, 0);
    expected := op(ci, 1);
    if vkind(expected) != .C_INT return false;
    k := sw_find_case_value(si, expected);
    n := cast(s64) sw_num_cases(si);
    likely, unlikely := le_branch_weight(id, ci, n + 1);
    w := NewArray(n + 1, u32,, allocator = temp);
    for * w it.* = unlikely;
    index := ifx k < 0 then 0 else k + 1;
    w[index] = likely;
    misexpect_check_expect_annotations(si, w, true);
    set_op(si, 0, arg);
    prof_set_branch_weights(si, w, true);
    return true;
}

le_handle_phi_def :: (expect: Value_Id) {
    arg := op(expect, 0);
    expected := op(expect, 1);
    if vkind(expected) != .C_INT return;
    expected_phi_value := const_ap(expected);
    expected_is_likely := true;
    id := fn_iid(call_called_function(expect));
    if id == IID_EXPECT_WITH_PROBABILITY expected_is_likely = le_confidence(expect) > 0.5;

    v := arg;
    operations: [..] Value_Id; operations.allocator = temp;
    while !is_phi(v) {
        if is_inst(v) && (inst_op(v) == .ZEXT || inst_op(v) == .SEXT) {
            array_add(*operations, v);
            v = op(v, 0);
            continue;
        }
        if !is_inst(v) || inst_op(v) != .XOR return;
        c := op(v, 1);
        if vkind(c) != .C_INT return;
        array_add(*operations, v);
        v = op(v, 0);
    }
    apply_operations :: (operations: [] Value_Id, value: APInt) -> APInt {
        r := value;
        k := operations.count;
        while k > 0 {
            k -= 1;
            o := operations[k];
            if inst_op(o) == {
                case .XOR; r = ap_xor(r, const_ap(op(o, 1)));
                case .ZEXT; r = ap_zext(r, type_int_width(vtype(o)));
                case .SEXT; r = ap_sext(r, type_int_width(vtype(o)));
                case; assert(false, "Unexpected operation");
            }
        }
        return r;
    }
    phi_def := v;
    get_dom_conditional :: (phi_def: Value_Id, i: u32) -> Value_Id {
        bb := phi_block(phi_def, i);
        t := block_terminator(bb);
        if t != NONE && inst_op(t) == .CONDBR return t;
        bb = block_single_predecessor(bb);
        if bb == NONE return NONE;
        t = block_terminator(bb);
        if t != NONE && inst_op(t) == .CONDBR return t;
        return NONE;
    }
    n := phi_num_incoming(phi_def);
    for i: 0..cast(s64) n - 1 {
        phi_opnd := phi_value(phi_def, cast(u32) i);
        if vkind(phi_opnd) != .C_INT continue;
        current := apply_operations(operations, const_ap(phi_opnd));
        if expected_is_likely == ap_eq(expected_phi_value, current) continue;
        bi := get_dom_conditional(phi_def, cast(u32) i);
        if bi == NONE continue;
        opnd_incoming_bb := phi_block(phi_def, cast(u32) i);
        is_opnd_coming_from_successor :: (succ: Value_Id) -> bool #expand {
            if opnd_incoming_bb == succ return true;
            if opnd_incoming_bb == inst_block(bi) && succ == inst_block(phi_def) return true;
            return false;
        }
        likely, unlikely := le_branch_weight(id, expect, 2);
        if !expected_is_likely { t := likely; likely = unlikely; unlikely = t; }
        if is_opnd_coming_from_successor(get_successor(bi, 1)) prof_set_branch_weights(bi, .[likely, unlikely], true);
        else if is_opnd_coming_from_successor(get_successor(bi, 0)) prof_set_branch_weights(bi, .[unlikely, likely], true);
    }
}

// handleBrSelExpect (CondBrInst or SelectInst: the condition is operand 0 of both)
le_handle_br_sel_expect :: (bsi: Value_Id) -> bool {
    ci: Value_Id;
    cond := op(bsi, 0);
    cmpi: Value_Id = ifx is_inst(cond) && inst_op(cond) == .ICMP then cond else NONE;
    predicate: u8;
    cmp_const: Value_Id = NONE;
    if cmpi == NONE {
        ci = cond;
        predicate = ICMP_NE;
    } else {
        predicate = inst_pred(cmpi);
        if predicate != ICMP_NE && predicate != ICMP_EQ return false;
        cmp_const = op(cmpi, 1);
        if vkind(cmp_const) != .C_INT return false;
        ci = op(cmpi, 0);
    }
    if !is_inst(ci) || inst_op(ci) != .CALL return false;
    value_compared_to: u64 = 0;
    if cmp_const != NONE {
        if type_bits(scalar_type(vtype(cmp_const))) > 64 return false;
        value_compared_to = const_int_zext(cmp_const);
    }
    if !le_is_expect_call(ci) return false;
    id := fn_iid(call_called_function(ci));
    arg := op(ci, 0);
    expected := op(ci, 1);
    if vkind(expected) != .C_INT return false;
    likely, unlikely := le_branch_weight(id, ci, 2);
    w: [2] u32;
    if (const_int_zext(expected) == value_compared_to) == (predicate == ICMP_EQ) { w[0] = likely; w[1] = unlikely; }
    else { w[0] = unlikely; w[1] = likely; }
    if cmpi != NONE set_op(cmpi, 0, arg);
    else set_op(bsi, 0, arg);
    misexpect_check_frontend_instrumentation(bsi, w);
    prof_set_branch_weights(bsi, w, true);
    return true;
}

lower_expect_run :: (f: Value_Id) -> Preserved {
    changed := false;
    for bb: fn_blocks(f) {
        t := block_terminator(bb);
        if t != NONE && inst_op(t) == .CONDBR le_handle_br_sel_expect(t);
        else if t != NONE && inst_op(t) == .SWITCH le_handle_switch_expect(t);
        // remove llvm.expect intrinsics, iterating backwards so that selects are handled first
        it := block_last(bb);
        while it != NONE {
            prev := inst_prev(it);
            defer it = prev;
            if inst_op(it) != .CALL {
                if inst_op(it) == .SELECT le_handle_br_sel_expect(it);
                continue;
            }
            if le_is_expect_call(it) {
                le_handle_phi_def(it);
                rauw_with_metadata(it, op(it, 0));
                erase_inst_with_metadata(it);
                changed = true;
            }
        }
    }
    if !changed return PRESERVE_ALL;
    return PRESERVE_NONE;
}

// ---------------------------------------------------------------- MisExpect.cpp

misexpect_cl: struct {
    warn: bool;            // -pgo-warn-misexpect
    tolerance: u32;        // -misexpect-tolerance
};

// getInstCondition
misexpect_inst_condition :: (i: Value_Id) -> Value_Id {
    o := inst_op(i);
    if o == .CONDBR || o == .SWITCH {
        c := op(i, 0);
        if is_inst(c) return c;
    }
    return i;
}
// emitMisexpectDiagnostic
misexpect_emit_diagnostic :: (i: Value_Id, prof_count: u64, total_count: u64) {
    // formatv("{0:P} ({1} / {2})"): the percentage with two decimals
    pct := cast(float64) prof_count / cast(float64) total_count * 100.0;
    per := tconcat(tprint("%", formatFloat(pct, trailing_width = 2, zero_removal = .NO)), "% (", tprint("% / %)", prof_count, total_count));
    cond := misexpect_inst_condition(i);
    if misexpect_cl.warn {
        // DiagnosticInfoMisExpect: "<location>: <PerString>" (a warning)
        r := rem_new(.FAILURE, "", "");
        r.not_streamed = true;
        rem_set_debug_loc(*r, get_metadata(cond, MDK_DBG));
        rem_add(*r, per);
        rem_emit(*r);
    }
    if remarks_passed_enabled("misexpect") {
        r := rem_at_inst(.PASSED, "misexpect", "misexpect", cond);
        rem_add(*r, tprint("Potential performance regression from use of the llvm.expect intrinsic: Annotation was correct on % of profiled executions.", per));
        rem_fix_hotness_fresh(*r, inst_fn(i));   // OptimizationRemarkEmitter ORE(I->getParent()->getParent())
        rem_emit(*r);
    }
}
// verifyMisExpect
misexpect_verify :: (i: Value_Id, real: [] u64, expected: [] u32) {
    likely: u64 = 0;
    unlikely: u64 = 0xFFFF_FFFF;
    max_index := 0;
    for v: expected {
        if likely < v { likely = v; max_index = it_index; }
        if unlikely > v unlikely = v;
    }
    profiled := real[max_index];
    real_total: u64 = 0;
    for real real_total += it;
    num_unlikely := cast(u64) real.count - 1;
    total_branch := likely + unlikely * num_unlikely;
    likely_prob := bp_get(likely, total_branch);
    scaled := bp_scale(likely_prob, real_total);
    tolerance := min(misexpect_cl.tolerance, 99);
    if tolerance > 0 scaled = cast(u64) (cast(float64) scaled * (1.0 - cast(float64) tolerance / 100.0));
    if profiled < scaled misexpect_emit_diagnostic(i, profiled, real_total);
}
// checkBackendInstrumentation(I, RealWeights): the existing weights must come from llvm.expect ("expected")
misexpect_check_backend_instrumentation :: (i: Value_Id, real: [] u32) {
    if !prof_has_branch_weight_origin(prof_md(i)) return;
    ok, ew := prof_extract_branch_weights(i);
    if !ok return;
    expected := NewArray(ew.count, u32,, temp);
    for ew expected[it_index] = cast,trunc(u32) it;
    r := NewArray(real.count, u64,, temp);
    for real r[it_index] = it;
    misexpect_verify(i, r, expected);
}
// checkFrontendInstrumentation(I, ExpectedWeights): the existing weights are the profile
misexpect_check_frontend_instrumentation :: (i: Value_Id, expected: [] u32) {
    ok, rw := prof_extract_branch_weights(i);
    if !ok return;
    r := NewArray(rw.count, u64,, temp);
    for rw r[it_index] = cast(u64) cast,trunc(u32) it;   // extractFromBranchWeightMD32
    misexpect_verify(i, r, expected);
}
// checkExpectAnnotations
misexpect_check_expect_annotations :: (i: Value_Id, existing: [] u32, is_frontend: bool) {
    if is_frontend misexpect_check_frontend_instrumentation(i, existing);
    else misexpect_check_backend_instrumentation(i, existing);
}
