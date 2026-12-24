// X86 carry-flag combines: combineCarryThroughADD (the carry of an X86ISD::ADD(setb, -1) is the setb's flags; used
// by combineSetCCEFLAGS for COND_B, combineADC and combineSBB), combineADC and combineSBB.
// Ported from llvm/lib/Target/X86/X86ISelLowering.cpp (combineCarryThroughADD, combineADC, combineSBB).

// combineCarryThroughADD
xl_x86_combine_carry_through_add :: (dag: *Sel_Dag, st: *X86_Lowering, eflags: SDValue) -> SDValue {
    if sd_vopc(dag, eflags) != X86ISD.ADD || !xl_is_all_ones_constant(dag, sd_op(dag, eflags.node, 1)) return SD_NULL;
    found_and_lsb := false;
    carry := sd_op(dag, eflags.node, 0);
    while true {
        o := sd_vopc(dag, carry);
        if !(o == ISD.TRUNCATE || o == ISD.ZERO_EXTEND || (o == ISD.AND && xl_is_one_constant(dag, sd_op(dag, carry.node, 1)))) break;
        found_and_lsb |= o == ISD.AND;
        carry = sd_op(dag, carry.node, 0);
    }
    o := sd_vopc(dag, carry);
    if o == X86ISD.SETCC || o == X86ISD.SETCC_CARRY {
        carry_cc := cast(s64) dag.n_aux[sd_op(dag, carry.node, 0).node];
        carry_op1 := sd_op(dag, carry.node, 1);
        if carry_cc == X86.COND_B return carry_op1;
        if carry_cc == X86.COND_A {
            // Try to convert COND_A into COND_B in an attempt to facilitate materializing "setb reg"; not for
            // "e > c" with a constant c (CMP can't take an immediate as its first operand).
            if sd_vopc(dag, carry_op1) == X86ISD.SUB && sd_has_one_use(dag, carry_op1.node) &&
               mvt_is_integer(sd_vt(dag, carry_op1)) && sd_vopc(dag, sd_op(dag, carry_op1.node, 1)) != ISD.Constant {
                saved := dag.cur_order; dag.cur_order = dag.n_order[carry_op1.node]; defer dag.cur_order = saved;
                sub := sd_get_node_vts(dag, X86ISD.SUB, dag.n_vts[carry_op1.node], .[sd_op(dag, carry_op1.node, 1), sd_op(dag, carry_op1.node, 0)]);
                return .{sub.node, carry_op1.res};
            }
        }
        // If this is a check of the z flag of an add with 1, switch to the C flag.
        if carry_cc == X86.COND_E && sd_vopc(dag, carry_op1) == X86ISD.ADD && xl_is_one_constant(dag, sd_op(dag, carry_op1.node, 1))
            return carry_op1;
    } else if found_and_lsb {
        saved := dag.cur_order; dag.cur_order = dag.n_order[carry.node]; defer dag.cur_order = saved;   // SDLoc(Carry)
        bit_no := sd_get_constant(dag, 0, sd_vt(dag, carry));
        if o == ISD.SRL { bit_no = sd_op(dag, carry.node, 1); carry = sd_op(dag, carry.node, 0); }
        return xl_get_bt(dag, st, carry, bit_no);
    }
    return SD_NULL;
}

// combineSBB
xl_x86_combine_sbb :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag;
    lhs := sd_op(dag, n, 0); rhs := sd_op(dag, n, 1); borrow_in := sd_op(dag, n, 2);
    flags := xl_x86_combine_carry_through_add(dag, c.st, borrow_in);
    if !sd_is_null(flags) {
        vt := sd_node_vt(dag, n, 0);
        return sd_get_node_vts(dag, X86ISD.SBB, sd_get_vt_list(dag, vt, .i32), .[lhs, rhs, flags]);
    }
    // Fold SBB(SUB(X,Y),0,Carry) -> SBB(X,Y,Carry) iff the flag result is dead.
    if sd_vopc(dag, lhs) == ISD.SUB && xl_is_null_constant(dag, rhs) && !sd_has_any_use_of_value(dag, .{n, 1})
        return sd_get_node_vts(dag, X86ISD.SBB, dag.n_vts[n], .[sd_op(dag, lhs.node, 0), sd_op(dag, lhs.node, 1), borrow_in]);
    return SD_NULL;
}

// combineADC: RES, EFLAGS = X86ISD::ADC LHS, RHS, EFLAGS
xl_x86_combine_adc :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag;
    lhs := sd_op(dag, n, 0); rhs := sd_op(dag, n, 1); carry_in := sd_op(dag, n, 2);
    lhsc := sd_vopc(dag, lhs) == ISD.Constant; rhsc := sd_vopc(dag, rhs) == ISD.Constant;
    vt := sd_node_vt(dag, n, 0);
    // Canonicalize constant to RHS.
    if lhsc && !rhsc return sd_get_node_vts(dag, X86ISD.ADC, dag.n_vts[n], .[rhs, lhs, carry_in]);
    // ADC(0, 0, Carry) is "set on carry" (SETCC_CARRY & 1); only when the flags are dead.
    if lhsc && rhsc && xl_is_null_constant(dag, lhs) && xl_is_null_constant(dag, rhs) && !sd_has_any_use_of_value(dag, .{n, 1}) {
        carry_out := sd_get_constant(dag, 0, sd_node_vt(dag, n, 1));
        res1 := sd_get_node(dag, ISD.AND, vt, sd_get_node(dag, X86ISD.SETCC_CARRY, vt, xl_cc_const(dag, X86.COND_B), carry_in), sd_get_constant(dag, 1, vt));
        return xl_cmb_combine_to2(c, n, res1, carry_out);
    }
    // Fold ADC(C1,C2,Carry) -> ADC(0,C1+C2,Carry) iff the flag result is dead.
    if lhsc && rhsc && !xl_is_null_constant(dag, lhs) && !sd_has_any_use_of_value(dag, .{n, 1}) {
        bits := cast(s64) mvt_size_in_bits(sd_vt(dag, lhs));
        sum := (dag.n_aux[lhs.node] + dag.n_aux[rhs.node]) & xl_db_mask(bits);
        return sd_get_node_vts(dag, X86ISD.ADC, dag.n_vts[n], .[sd_get_constant(dag, 0, sd_vt(dag, lhs)), sd_get_constant(dag, sum, sd_vt(dag, lhs)), carry_in]);
    }
    flags := xl_x86_combine_carry_through_add(dag, c.st, carry_in);
    if !sd_is_null(flags) return sd_get_node_vts(dag, X86ISD.ADC, sd_get_vt_list(dag, vt, .i32), .[lhs, rhs, flags]);
    // Fold ADC(ADD(X,Y),0,Carry) -> ADC(X,Y,Carry) iff the flag result is dead.
    if sd_vopc(dag, lhs) == ISD.ADD && rhsc && xl_is_null_constant(dag, rhs) && !xl_need_carry_or_overflow_flag(dag, .{n, 1})
        return sd_get_node_vts(dag, X86ISD.ADC, dag.n_vts[n], .[sd_op(dag, lhs.node, 0), sd_op(dag, lhs.node, 1), carry_in]);
    return SD_NULL;
}
