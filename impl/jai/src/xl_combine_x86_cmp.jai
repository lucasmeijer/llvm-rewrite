// X86 combineCMP (the target DAG combine for X86ISD::CMP against zero): setcc/brcond folding through
// combineX86SubCmpForFlags, shifts compared with zero as ANDs (TEST), zero-extend and truncate look-through, and
// narrowing a truncated binop to an X86ISD flag-producing op.
// Ported from llvm/lib/Target/X86/X86ISelLowering.cpp (combineCMP, combineX86SubCmpForFlags, onlyZeroFlagUsed,
// needCarryOrOverflowFlag). Not ported: the AVX-512 (and (extract_elt (kshiftr vXi1, C), 0), 1) form.

// the condition code operand of a flags user: (ok, cc)
xl_flags_user_cc :: (dag: *Sel_Dag, user: u32) -> bool, s64 {
    o := dag.n_opc[user];
    if o == X86ISD.SETCC || o == X86ISD.SETCC_CARRY return true, cast(s64) dag.n_aux[sd_op(dag, user, 0).node];
    if o == X86ISD.BRCOND || o == X86ISD.CMOV return true, cast(s64) dag.n_aux[sd_op(dag, user, 2).node];
    return false, 0;
}

// onlyZeroFlagUsed
xl_only_zero_flag_used :: (dag: *Sel_Dag, flags: SDValue) -> bool {
    u := dag.n_first_use[flags.node];
    while u != SD_NULL_NODE {
        defer u = dag.uses[u].next;
        // Only check things that use the flags.
        if dag.uses[u].res != flags.res continue;
        user := dag.uses[u].user;
        if user == SD_NULL_NODE return false;
        ok, cc := xl_flags_user_cc(dag, user);
        if !ok return false;   // Be conservative.
        if cc != X86.COND_E && cc != X86.COND_NE return false;
    }
    return true;
}

// needCarryOrOverflowFlag
xl_need_carry_or_overflow_flag :: (dag: *Sel_Dag, flags: SDValue) -> bool {
    u := dag.n_first_use[flags.node];
    while u != SD_NULL_NODE {
        defer u = dag.uses[u].next;
        if dag.uses[u].res != flags.res continue;
        user := dag.uses[u].user;
        if user == SD_NULL_NODE return true;
        ok, cc := xl_flags_user_cc(dag, user);
        if !ok return true;   // Be conservative.
        if cc == X86.COND_A || cc == X86.COND_AE || cc == X86.COND_B || cc == X86.COND_BE || cc == X86.COND_O ||
           cc == X86.COND_NO || cc == X86.COND_G || cc == X86.COND_GE || cc == X86.COND_L || cc == X86.COND_LE return true;
    }
    return false;
}

// combineX86SubCmpForFlags: cmp(setcc(cc, X), 0) feeding only a `brcond ne` -> X with `brcond cc` (the CMP form;
// the X86ISD::SUB form is reached from combineX86AddSub, not ported)
xl_combine_x86_sub_cmp_for_flags :: (c: *Xl_Combiner, n: u32, flag: SDValue) -> SDValue {
    dag := c.dag;
    setcc := sd_op(dag, n, 0);
    if sd_vopc(dag, setcc) != X86ISD.SETCC || !sd_value_has_one_use(dag, flag) return SD_NULL;
    // Check the only user of flag is `brcond ne`.
    br: u32 = SD_NULL_NODE;
    for sd_users(dag, n) if it != SD_NULL_NODE { br = it; break; }
    if br == SD_NULL_NODE || dag.n_opc[br] != X86ISD.BRCOND return SD_NULL;
    if cast(s64) dag.n_aux[sd_op(dag, br, 2).node] != X86.COND_NE return SD_NULL;
    x := sd_op(dag, setcc.node, 1);
    ccn := sd_op(dag, setcc.node, 0);
    ops := NewArray(sd_nops(dag, br), SDValue,, allocator = temp);
    for i: 0..ops.count - 1 ops[i] = sd_op(dag, br, cast(u32) i);
    if xl_is_null_constant(dag, sd_op(dag, n, 1)) ops[2] = ccn;
    else if xl_is_one_constant(dag, sd_op(dag, n, 1)) {
        saved := dag.cur_order; dag.cur_order = dag.n_order[br]; defer dag.cur_order = saved;
        ops[2] = xl_cc_const(dag, xl_opposite_cc(cast(s64) dag.n_aux[ccn.node]));
    } else return SD_NULL;   // (llvm_unreachable: CMP against 0 or 1 only)
    saved := dag.cur_order; dag.cur_order = dag.n_order[br];
    new_br := sd_get_node_vts(dag, X86ISD.BRCOND, dag.n_vts[br], ops);
    dag.cur_order = saved;
    // Avoid self-assign error b/c CC1 can be `e/ne`.
    if new_br.node != br xl_cmb_combine_to1(c, br, new_br);
    return x;
}

// combineCMP
xl_x86_combine_cmp :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag; st := c.st;
    // Only handle test patterns.
    if !xl_is_null_constant(dag, sd_op(dag, n, 1)) return SD_NULL;
    saved := dag.cur_order; dag.cur_order = dag.n_order[n]; defer dag.cur_order = saved;   // SDLoc(N)
    op := sd_op(dag, n, 0);
    vt := sd_vt(dag, op);
    r := xl_combine_x86_sub_cmp_for_flags(c, n, .{n, 0});
    if !sd_is_null(r) return r;

    // If we have a constant logical shift that's only used in a comparison against zero turn it into an
    // equivalent AND. This allows turning it into a TEST instruction later.
    oo := sd_vopc(dag, op);
    if (oo == ISD.SRL || oo == ISD.SHL) && sd_value_has_one_use(dag, op) && sd_vopc(dag, sd_op(dag, op.node, 1)) == ISD.Constant &&
       xl_only_zero_flag_used(dag, .{n, 0}) {
        bit_width := cast(s64) mvt_size_in_bits(vt);
        sh := dag.n_aux[sd_op(dag, op.node, 1).node];
        if sh < cast(u64) bit_width && dag.n_aux2[sd_op(dag, op.node, 1).node] == 0 && bit_width <= 64 {   // Avoid undefined shifts.
            mask_bits := bit_width - cast(s64) sh;
            mask := ifx oo == ISD.SRL then xl_db_mask(bit_width) & ~xl_db_mask(bit_width - mask_bits) else xl_db_mask(mask_bits);
            // Mask.isSignedIntN(32)
            sm := cast,no_check(s64) (ifx bit_width < 64 && (mask & ((cast(u64) 1) << cast(u64) (bit_width - 1))) then mask | ~xl_db_mask(bit_width) else mask);
            if sm >= -0x8000_0000 && sm <= 0x7FFF_FFFF {
                a := sd_get_node(dag, ISD.AND, vt, sd_op(dag, op.node, 0), sd_get_constant(dag, mask, vt));
                return sd_get_node(dag, X86ISD.CMP, .i32, a, sd_get_constant(dag, 0, vt));
            }
        }
    }
    // ((and (extract_elt (kshiftr vXi1, C), 0), 1): AVX-512 mask vectors, not ported)

    // Peek through any zero-extend if we're only testing for a zero result.
    if oo == ISD.ZERO_EXTEND && xl_only_zero_flag_used(dag, .{n, 0}) {
        src := sd_op(dag, op.node, 0);
        svt := sd_vt(dag, src);
        if mvt_size_in_bits(mvt_scalar_type(svt)) >= 8 && xl_is_type_legal(st, svt)
            return sd_get_node(dag, X86ISD.CMP, .i32, src, sd_get_constant(dag, 0, svt));
    }
    // Look for a truncate.
    if oo != ISD.TRUNCATE return SD_NULL;
    trunc := op;
    op = sd_op(dag, op.node, 0);
    op_vt := sd_vt(dag, op);
    // See if we can compare with zero against the truncation source, which should help using the Z flag from many
    // ops. Only do this for i32 truncated op to prevent partial-reg compares of promoted ops.
    upper := xl_db_mask(cast(s64) mvt_size_in_bits(op_vt)) & ~xl_db_mask(cast(s64) mvt_size_in_bits(vt));
    if op_vt == .i32 && sd_masked_value_is_zero(dag, op, upper) && xl_only_zero_flag_used(dag, .{n, 0})
        return sd_get_node(dag, X86ISD.CMP, .i32, op, sd_get_constant(dag, 0, op_vt));
    // After this the truncate and arithmetic op must have a single use.
    if !sd_value_has_one_use(dag, trunc) || !sd_value_has_one_use(dag, op) return SD_NULL;
    new_opc: u32;
    o := sd_vopc(dag, op);
    if o == ISD.AND {
        // Skip and with constant. We have special handling for and with immediate during isel to generate test
        // instructions.
        if sd_vopc(dag, sd_op(dag, op.node, 1)) == ISD.Constant return SD_NULL;
        new_opc = X86ISD.AND;
    } else if o == ISD.OR new_opc = X86ISD.OR;
    else if o == ISD.XOR new_opc = X86ISD.XOR;
    else if o == ISD.ADD {
        // If the carry or overflow flag is used, we can't truncate.
        if xl_need_carry_or_overflow_flag(dag, .{n, 0}) return SD_NULL;
        new_opc = X86ISD.ADD;
    } else if o == ISD.SUB {
        if xl_need_carry_or_overflow_flag(dag, .{n, 0}) return SD_NULL;
        new_opc = X86ISD.SUB;
    } else return SD_NULL;
    // We found an op we can narrow. Truncate its inputs.
    op0 := sd_get_node(dag, ISD.TRUNCATE, vt, sd_op(dag, op.node, 0));
    op1 := sd_get_node(dag, ISD.TRUNCATE, vt, sd_op(dag, op.node, 1));
    // Use a X86 specific opcode to avoid DAG combine messing with it.
    nop := sd_get_node_vts(dag, new_opc, sd_get_vt_list(dag, vt, .i32), .[op0, op1]);
    // For AND, keep a CMP so that we can match the test pattern.
    if new_opc == X86ISD.AND return sd_get_node(dag, X86ISD.CMP, .i32, nop, sd_get_constant(dag, 0, vt));
    // Return the flags.
    return .{nop.node, 1};
}
