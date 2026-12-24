// DAGCombiner::visitSELECT (scalar conditions) and what it uses.
// Ported from llvm/lib/CodeGen/SelectionDAG/DAGCombiner.cpp (visitSELECT, foldBoolSelectToLogic, extractBooleanFlip,
// foldSelectOfConstants, foldSelectOfConstantsUsingSra, shouldConvertSelectOfConstantsToMath) and
// llvm/lib/CodeGen/SelectionDAG/SelectionDAG.cpp (simplifySelect, isBoolConstant, getFreeze with getNode's FREEZE
// fold, isGuaranteedNotToBeUndefOrPoison and canCreateUndefOrPoison for scalars); X86 hooks from
// llvm/lib/Target/X86/X86ISelLowering.cpp (convertSelectOfConstantsToMath, shouldNormalizeToSelectSequence).
// Also SimplifySelect (SimplifySelectCC is in xl_visit_ext.jai), foldSelectOfBinops (X86 isBinOp) and
// combineSelectAsExtAnd. Not ported (each marked in place): SimplifySelectOps, combineMinNumMaxNum, foldSelectToABD,
// foldSelectToUMin. VSELECT keeps only combineSelectToPseudoMinMax.

// canCreateUndefOrPoison (ConsiderFlags = true) for the opcodes isGuaranteedNotToBeUndefOrPoison asks about here
xl_can_create_undef_or_poison :: (dag: *Sel_Dag, v: SDValue) -> bool {
    n := v.node;
    // poison-generating flags
    f := dag.n_flags[n];
    if f & (SDF_NUW | SDF_NSW | SDF_EXACT | SDF_DISJOINT | SDF_NONNEG | SDF_NNAN | SDF_NINF) return true;
    opc := sd_opc(dag, n);
    if opc == {
      case ISD.AssertSext; #through; case ISD.AssertZext; #through; case ISD.AssertAlign;
        return true;
      case ISD.FREEZE; #through; case ISD.AND; #through; case ISD.XOR; #through; case ISD.ROTL; #through; case ISD.ROTR; #through;
      case ISD.BSWAP; #through; case ISD.CTTZ; #through; case ISD.CTLZ; #through; case ISD.CTPOP; #through;
      case ISD.BITREVERSE; #through; case ISD.PARITY; #through; case ISD.SIGN_EXTEND; #through; case ISD.TRUNCATE; #through;
      case ISD.SIGN_EXTEND_INREG; #through; case ISD.BITCAST; #through; case ISD.BUILD_PAIR; #through;
      case ISD.SMIN; #through; case ISD.SMAX; #through; case ISD.UMIN; #through; case ISD.UMAX; #through;
      case ISD.MULHU; #through; case ISD.MULHS; #through; case ISD.ABS; #through;
      case ISD.OR; #through; case ISD.ZERO_EXTEND; #through; case ISD.SELECT; #through; case ISD.ADD; #through;
      case ISD.SUB; #through; case ISD.MUL;
        return false;
      case ISD.SETCC;
        // Integer setcc cannot create undef or poison.
        if mvt_is_integer(sd_vt(dag, sd_op(dag, n, 0))) return false;
        return (sd_cond_code(dag, sd_op(dag, n, 2)) & 0x10) != 0;
      case ISD.SHL; #through; case ISD.SRL; #through; case ISD.SRA;
        // the shift amount must be known in range
        amt := sd_op(dag, n, 1);
        bits := mvt_size_in_bits(mvt_scalar_type(sd_vt(dag, v)));
        k := sd_compute_known_bits(dag, amt);
        return k.bits == 0 || kb_max_value(k) >= cast(u64) bits;
    }
    return true;
}

// isGuaranteedNotToBeUndefOrPoison (UndefOrPoison) for scalars
xl_not_undef_or_poison_scalar :: (dag: *Sel_Dag, v: SDValue, depth := 0) -> bool {
    opc := sd_vopc(dag, v);
    if opc == ISD.FREEZE return true;
    if depth >= XL_SD_MAX_RECURSION_DEPTH return false;
    if opc == ISD.Constant || opc == ISD.ConstantFP return true;
    if opc == {
      case ISD.CONDCODE; #through; case ISD.VALUETYPE; #through; case ISD.FrameIndex; #through;
      case ISD.TargetFrameIndex; #through; case ISD.CopyFromReg;
        return true;
      case ISD.POISON; #through; case ISD.UNDEF;
        return false;
      case ISD.BITCAST;
        return xl_not_undef_or_poison_scalar(dag, sd_op(dag, v.node, 0), depth + 1);
      case ISD.SELECT;
        return !xl_can_create_undef_or_poison(dag, v) && xl_not_undef_or_poison_scalar(dag, sd_op(dag, v.node, 0), depth + 1) &&
               xl_not_undef_or_poison_scalar(dag, sd_op(dag, v.node, 1), depth + 1) && xl_not_undef_or_poison_scalar(dag, sd_op(dag, v.node, 2), depth + 1);
      case ISD.SHL; #through; case ISD.SRL; #through; case ISD.SRA;
        return !xl_can_create_undef_or_poison(dag, v) && xl_not_undef_or_poison_scalar(dag, sd_op(dag, v.node, 0), depth + 1);
      case ISD.BSWAP; #through; case ISD.CTPOP; #through; case ISD.BITREVERSE; #through; case ISD.AND; #through;
      case ISD.OR; #through; case ISD.XOR; #through; case ISD.ADD; #through; case ISD.SUB; #through; case ISD.MUL; #through;
      case ISD.SMIN; #through; case ISD.SMAX; #through; case ISD.UMIN; #through; case ISD.UMAX; #through;
      case ISD.ZERO_EXTEND; #through; case ISD.SIGN_EXTEND; #through; case ISD.ANY_EXTEND; #through; case ISD.TRUNCATE;
        // If Op can't create undef/poison and none of its operands are undef/poison then Op isn't either.
        if opc == ISD.ANY_EXTEND return false;   // (canCreateUndefOrPoison: the extended bits are undef)
        if xl_can_create_undef_or_poison(dag, v) return false;
        for i: 0..cast(s64) sd_nops(dag, v.node) - 1 if !xl_not_undef_or_poison_scalar(dag, sd_op(dag, v.node, cast(u32) i), depth + 1) return false;
        return true;
    }
    // (the generic tail: target nodes and the remaining opcodes take the canCreateUndefOrPoison + operands form in
    //  LLVM; not ported, so they are not guaranteed here)
    return false;
}

// SelectionDAG::getFreeze (getNode folds FREEZE of a value that can't be undef or poison)
xl_get_freeze :: (dag: *Sel_Dag, v: SDValue) -> SDValue {
    if !mvt_is_vector(sd_vt(dag, v)) && xl_not_undef_or_poison_scalar(dag, v) return v;
    return sd_get_node(dag, ISD.FREEZE, sd_vt(dag, v), v);
}

// SelectionDAG::isBoolConstant (ZeroOrOne booleans for scalars): 1 true, 0 false, -1 not a bool constant
xl_is_bool_constant :: (dag: *Sel_Dag, v: SDValue) -> s64 {
    if sd_vopc(dag, v) != ISD.Constant return -1;
    bits := mvt_size_in_bits(mvt_scalar_type(sd_vt(dag, v)));
    cv := dag.n_aux[v.node] & kb_mask(cast(u32) min(bits, 64));
    if mvt_is_vector(sd_vt(dag, v)) return -1;
    if cv == 1 return 1;
    if cv == 0 return 0;
    return -1;
}

// SelectionDAG::simplifySelect
xl_simplify_select :: (dag: *Sel_Dag, cond: SDValue, t: SDValue, f: SDValue) -> SDValue {
    // select undef, T, F --> T (if T is a constant), otherwise F
    if sd_is_undef(dag, cond) {
        o := sd_vopc(dag, t);
        return ifx o == ISD.Constant || o == ISD.ConstantFP then t else f;
    }
    // select ?, undef, F --> F; select ?, T, undef --> T (isGuaranteedNotToBePoison: the poison-only form)
    if sd_is_undef(dag, t) return ifx xl_not_undef_or_poison_scalar(dag, f) then f else xl_get_freeze(dag, f);
    if sd_is_undef(dag, f) return ifx xl_not_undef_or_poison_scalar(dag, t) then t else xl_get_freeze(dag, t);
    // select true, T, F --> T; select false, T, F --> F
    b := xl_is_bool_constant(dag, cond);
    if b == 1 return t;
    if b == 0 return f;
    // select ?, T, T --> T
    if t == f return t;
    return SD_NULL;
}

// foldBoolSelectToLogic
xl_fold_bool_select_to_logic :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag;
    cond := sd_op(dag, n, 0); t := sd_op(dag, n, 1); f := sd_op(dag, n, 2);
    vt := sd_node_vt(dag, n, 0);
    if vt != sd_vt(dag, cond) || mvt_size_in_bits(mvt_scalar_type(vt)) != 1 return SD_NULL;
    one :: (dag: *Sel_Dag, v: SDValue) -> bool { return xl_is_one_constant(dag, v) || sd_is_undef(dag, v); }   // (AllowUndefs)
    zero :: (dag: *Sel_Dag, v: SDValue) -> bool { return xl_is_null_constant(dag, v) || sd_is_undef(dag, v); }
    // select Cond, Cond, F --> or Cond, freeze(F); select Cond, 1, F --> or Cond, freeze(F)
    if cond == t || one(dag, t) return sd_get_node(dag, ISD.OR, vt, cond, xl_get_freeze(dag, f));
    // select Cond, T, Cond --> and Cond, freeze(T); select Cond, T, 0 --> and Cond, freeze(T)
    if cond == f || zero(dag, f) return sd_get_node(dag, ISD.AND, vt, cond, xl_get_freeze(dag, t));
    // select Cond, T, 1 --> or (not Cond), freeze(T)
    if one(dag, f) {
        not_cond := sd_get_node(dag, ISD.XOR, vt, cond, sd_get_all_ones_constant(dag, vt));
        return sd_get_node(dag, ISD.OR, vt, not_cond, xl_get_freeze(dag, t));
    }
    // select Cond, 0, F --> and (not Cond), freeze(F)
    if zero(dag, t) {
        not_cond := sd_get_node(dag, ISD.XOR, vt, cond, sd_get_all_ones_constant(dag, vt));
        return sd_get_node(dag, ISD.AND, vt, not_cond, xl_get_freeze(dag, f));
    }
    return SD_NULL;
}

// extractBooleanFlip (Force = false)
xl_extract_boolean_flip :: (dag: *Sel_Dag, v: SDValue) -> SDValue {
    if sd_vopc(dag, v) != ISD.XOR return SD_NULL;
    if xl_is_bool_constant(dag, sd_op(dag, v.node, 1)) == 1 return sd_op(dag, v.node, 0);
    return SD_NULL;
}

// foldSelectOfConstantsUsingSra
xl_fold_select_of_constants_using_sra :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag;
    cond := sd_op(dag, n, 0); c1 := sd_op(dag, n, 1); c2 := sd_op(dag, n, 2);
    if sd_vopc(dag, c1) != ISD.Constant || sd_vopc(dag, c2) != ISD.Constant return SD_NULL;
    vt := sd_node_vt(dag, n, 0);
    if sd_vopc(dag, cond) != ISD.SETCC || !sd_value_has_one_use(dag, cond) || vt != sd_vt(dag, sd_op(dag, cond.node, 0)) return SD_NULL;
    x := sd_op(dag, cond.node, 0); cc_c := sd_op(dag, cond.node, 1);
    cc := sd_cond_code(dag, sd_op(dag, cond.node, 2));
    bits := cast(u64) mvt_size_in_bits(vt);
    if cc == ISD.SETGT && xl_is_all_ones_constant(dag, cc_c) && xl_is_all_ones_constant(dag, c2) {
        // i32 X > -1 ? C1 : -1 --> (X >>s 31) | C1
        sra := sd_get_node(dag, ISD.SRA, vt, x, sd_get_constant(dag, bits - 1, vt));
        return sd_get_node(dag, ISD.OR, vt, sra, c1);
    }
    if cc == ISD.SETLT && xl_is_null_constant(dag, cc_c) && xl_is_null_constant(dag, c2) {
        // i8 X < 0 ? C1 : 0 --> (X >>s 7) & C1
        sra := sd_get_node(dag, ISD.SRA, vt, x, sd_get_constant(dag, bits - 1, vt));
        return sd_get_node(dag, ISD.AND, vt, sra, c1);
    }
    return SD_NULL;
}

// foldSelectOfConstants (scalar integer results)
xl_fold_select_of_constants :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag; st := c.st;
    cond := sd_op(dag, n, 0); n1 := sd_op(dag, n, 1); n2 := sd_op(dag, n, 2);
    vt := sd_node_vt(dag, n, 0);
    cvt := sd_vt(dag, cond);
    if !mvt_is_integer(vt) || mvt_is_vector(vt) || mvt_size_in_bits(vt) > 64 return SD_NULL;
    if sd_vopc(dag, n1) != ISD.Constant || sd_vopc(dag, n2) != ISD.Constant return SD_NULL;
    bits := cast(u32) mvt_size_in_bits(vt);
    m := kb_mask(bits);
    c1 := dag.n_aux[n1.node] & m; c2 := dag.n_aux[n2.node] & m;
    if cvt != .i1 || c.legal_operations {
        // (X86 booleans are ZeroOrOne for both integer and FP compares)
        if mvt_is_integer(cvt) {
            // fold (select Cond, 0, 1) -> (xor Cond, 1)
            if c1 == 0 && c2 == 1 {
                not_cond := sd_get_node(dag, ISD.XOR, cvt, cond, sd_get_constant(dag, 1, cvt));
                if mvt_size_in_bits(vt) == mvt_size_in_bits(cvt) return not_cond;
                return sd_get_zext_or_trunc(dag, not_cond, vt);
            }
            // fold (select Cond, 1, 0) -> Cond
            if c1 == 1 && c2 == 0 && cvt == vt return cond;
        }
        return SD_NULL;
    }
    // select Cond, 1, 0 --> zext (Cond)
    if c1 == 1 && c2 == 0 return sd_get_zext_or_trunc(dag, cond, vt);
    // select Cond, -1, 0 --> sext (Cond)
    if c1 == m && c2 == 0 return sd_get_sext_or_trunc(dag, cond, vt);
    // select Cond, 0, 1 --> zext (!Cond)
    if c1 == 0 && c2 == 1 return sd_get_zext_or_trunc(dag, sd_get_not(dag, cond, .i1), vt);
    // select Cond, 0, -1 --> sext (!Cond)
    if c1 == 0 && c2 == m return sd_get_sext_or_trunc(dag, sd_get_not(dag, cond, .i1), vt);
    // shouldConvertSelectOfConstantsToMath (X86 convertSelectOfConstantsToMath: true for scalars)
    {
        to_math := true;
        if sd_vopc(dag, cond) == ISD.SETCC && sd_has_one_use(dag, cond.node) && xl_is_operation_legal_or_custom(st, ISD.SELECT_CC, vt) {
            cc := sd_cond_code(dag, sd_op(dag, cond.node, 2));
            to_math = (cc == ISD.SETLT && xl_is_null_constant(dag, sd_op(dag, cond.node, 1))) || (cc == ISD.SETGT && xl_is_all_ones_constant(dag, sd_op(dag, cond.node, 1)));
        }
        if !to_math return SD_NULL;
    }
    // select Cond, C1, C1-1 --> add (zext Cond), C1-1
    if ((c1 - 1) & m) == c2 return sd_get_node(dag, ISD.ADD, vt, sd_get_zext_or_trunc(dag, cond, vt), n2);
    // select Cond, C1, C1+1 --> add (sext Cond), C1+1
    if ((c1 + 1) & m) == c2 return sd_get_node(dag, ISD.ADD, vt, sd_get_sext_or_trunc(dag, cond, vt), n2);
    // select Cond, Pow2, 0 --> (zext Cond) << log2(Pow2)
    if c1 != 0 && (c1 & (c1 - 1)) == 0 && c2 == 0 {
        lg: u64 = 0; while (c1 >> lg) > 1 lg += 1;
        return sd_get_node(dag, ISD.SHL, vt, sd_get_zext_or_trunc(dag, cond, vt), sd_get_constant(dag, lg, xl_shift_amount_ty(vt)));
    }
    // select Cond, -1, C --> or (sext Cond), C
    if c1 == m return sd_get_node(dag, ISD.OR, vt, sd_get_sext_or_trunc(dag, cond, vt), n2);
    // select Cond, C, -1 --> or (sext (not Cond)), C
    if c2 == m return sd_get_node(dag, ISD.OR, vt, sd_get_sext_or_trunc(dag, sd_get_not(dag, cond, .i1), vt), n1);
    return xl_fold_select_of_constants_using_sra(c, n);
}

// visitSELECT
xl_visit_select :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag; st := c.st;
    n0 := sd_op(dag, n, 0); n1 := sd_op(dag, n, 1); n2 := sd_op(dag, n, 2);
    vt := sd_node_vt(dag, n, 0);
    vt0 := sd_vt(dag, n0);
    flags := dag.n_flags[n];
    v := xl_simplify_select(dag, n0, n1, n2);
    if !sd_is_null(v) return v;
    v = xl_fold_bool_select_to_logic(c, n);
    if !sd_is_null(v) return v;
    // select (not Cond), N1, N2 -> select Cond, N2, N1
    fl := xl_extract_boolean_flip(dag, n0);
    if !sd_is_null(fl) return sd_get_node_flags(dag, ISD.SELECT, vt, .[fl, n2, n1], flags);
    v = xl_fold_select_of_constants(c, n);
    if !sd_is_null(v) return v;
    // (SimplifySelectOps: not ported)
    if vt0 == .i1 {
        // X86 shouldNormalizeToSelectSequence: true unless CCMP and a scalar integer
        normalize := !(xs_has(st, X86F_FeatureCCMP) && mvt_is_scalar_integer(vt));
        vt1 := sd_vt(dag, n1);
        // select (and Cond0, Cond1), X, Y -> select Cond0, (select Cond1, X, Y), Y
        if sd_vopc(dag, n0) == ISD.AND && sd_has_one_use(dag, n0.node) {
            cond0 := sd_op(dag, n0.node, 0); cond1 := sd_op(dag, n0.node, 1);
            inner := sd_get_node_flags(dag, ISD.SELECT, vt1, .[cond1, n1, n2], flags);
            if normalize || !sd_use_empty(dag, inner.node) return sd_get_node_flags(dag, ISD.SELECT, vt1, .[cond0, inner, n2], flags);
            if sd_use_empty(dag, inner.node) xl_cmb_delete_unused(c, inner.node);
        }
        // select (or Cond0, Cond1), X, Y -> select Cond0, X, (select Cond1, X, Y)
        if sd_vopc(dag, n0) == ISD.OR && sd_has_one_use(dag, n0.node) {
            cond0 := sd_op(dag, n0.node, 0); cond1 := sd_op(dag, n0.node, 1);
            inner := sd_get_node_flags(dag, ISD.SELECT, vt1, .[cond1, n1, n2], flags);
            if normalize || !sd_use_empty(dag, inner.node) return sd_get_node_flags(dag, ISD.SELECT, vt1, .[cond0, n1, inner], flags);
            if sd_use_empty(dag, inner.node) xl_cmb_delete_unused(c, inner.node);
        }
        // select Cond0, (select Cond1, X, Y), Y -> select (and Cond0, Cond1), X, Y
        if sd_vopc(dag, n1) == ISD.SELECT && sd_has_one_use(dag, n1.node) {
            n1_0 := sd_op(dag, n1.node, 0); n1_1 := sd_op(dag, n1.node, 1); n1_2 := sd_op(dag, n1.node, 2);
            if n1_2 == n2 && vt0 == sd_vt(dag, n1_0) {
                if !normalize {
                    a := sd_get_node(dag, ISD.AND, vt0, n0, n1_0);
                    return sd_get_node_flags(dag, ISD.SELECT, vt1, .[a, n1_1, n2], flags);
                }
                // Otherwise see if we can optimize the "and" to a better pattern. (xl_visit_and.jai)
                combined := xl_visit_and_like(c, n0, n1_0, n);
                if !sd_is_null(combined) return sd_get_node_flags(dag, ISD.SELECT, vt1, .[combined, n1_1, n2], flags);
            }
        }
        // select Cond0, X, (select Cond1, X, Y) -> select (or Cond0, Cond1), X, Y
        if sd_vopc(dag, n2) == ISD.SELECT && sd_has_one_use(dag, n2.node) {
            n2_0 := sd_op(dag, n2.node, 0); n2_1 := sd_op(dag, n2.node, 1); n2_2 := sd_op(dag, n2.node, 2);
            if n2_1 == n1 && vt0 == sd_vt(dag, n2_0) {
                if !normalize {
                    o := sd_get_node(dag, ISD.OR, vt0, n0, n2_0);
                    return sd_get_node_flags(dag, ISD.SELECT, vt1, .[o, n1, n2_2], flags);
                }
                // Otherwise see if we can optimize to a better pattern. (xl_visit_logic.jai)
                combined := xl_visit_or_like(c, n0, n2_0, n);
                if !sd_is_null(combined) return sd_get_node_flags(dag, ISD.SELECT, vt1, .[combined, n1, n2_2], flags);
            }
        }
        // (the usubo -> abdu folds: ABDU is not legal for X86 scalars, and they need LegalOperations or legality)
    }
    // Fold selects based on a setcc into other things, such as min/max/abs.
    if sd_vopc(dag, n0) == ISD.SETCC {
        cond0 := sd_op(dag, n0.node, 0); cond1 := sd_op(dag, n0.node, 1);
        cc := sd_cond_code(dag, sd_op(dag, n0.node, 2));
        // (combineMinNumMaxNum: not ported)
        // Use 'unsigned add with overflow' to optimize an unsigned saturating add.
        if !c.legal_operations && xl_is_operation_legal_or_custom(st, ISD.UADDO, vt) && cc == ISD.SETUGT && sd_has_one_use(dag, n0.node) &&
           xl_is_all_ones_constant(dag, n1) && sd_vopc(dag, n2) == ISD.ADD && cond0 == sd_op(dag, n2.node, 0) {
            ca := sd_op(dag, n2.node, 1);
            if sd_vopc(dag, ca) == ISD.Constant && sd_vopc(dag, cond1) == ISD.Constant && mvt_size_in_bits(vt) <= 64 {
                m := kb_mask(cast(u32) mvt_size_in_bits(vt));
                if (dag.n_aux[ca.node] & m) == (~dag.n_aux[cond1.node] & m) {
                    uao := sd_get_node_vts(dag, ISD.UADDO, sd_get_vt_list(dag, vt, vt0), .[cond0, ca]);
                    return sd_get_node(dag, ISD.SELECT, vt, .{uao.node, 1}, n1, .{uao.node, 0});
                }
            }
        }
        if xl_is_operation_legal(st, ISD.SELECT_CC, vt) || (!c.legal_operations && xl_is_operation_legal_or_custom(st, ISD.SELECT_CC, vt))
            return sd_get_node_flags(dag, ISD.SELECT_CC, vt, .[cond0, cond1, n1, n2, sd_op(dag, n0.node, 2)], dag.n_flags[n0.node]);
        // (foldSelectToABD: not ported)
        r := xl_simplify_select(c, n0, n1, n2);
        if !sd_is_null(r) return r;
        // (foldSelectToUMin: not ported)
    }
    if !mvt_is_vector(vt) {
        r := xl_fold_select_of_binops(c, n);
        if !sd_is_null(r) return r;
    }
    r := xl_combine_select_as_ext_and(c, n0, n1, n2);
    if !sd_is_null(r) return r;
    return xl_combine_select_to_pseudo_min_max(c, n);
}

// SimplifySelect: SimplifySelectCC on a SELECT of a SETCC (xl_visit_ext.jai), a SELECT_CC result split back into a
// SETCC and a SELECT
xl_simplify_select :: (c: *Xl_Combiner, n0: SDValue, n1: SDValue, n2: SDValue) -> SDValue {
    dag := c.dag;
    scc := xl_simplify_select_cc(c, sd_op(dag, n0.node, 0), sd_op(dag, n0.node, 1), n1, n2, sd_cond_code(dag, sd_op(dag, n0.node, 2)), false);
    if sd_is_null(scc) return SD_NULL;
    // Check to see if we got a select_cc back (to turn into setcc/select). Otherwise, just return whatever node we got.
    if sd_vopc(dag, scc) == ISD.SELECT_CC {
        flags := dag.n_flags[n0.node];
        saved := dag.cur_order; dag.cur_order = dag.n_order[n0.node];
        setcc := sd_get_node_flags(dag, ISD.SETCC, sd_vt(dag, n0), .[sd_op(dag, scc.node, 0), sd_op(dag, scc.node, 1), sd_op(dag, scc.node, 4)], flags);
        dag.cur_order = dag.n_order[scc.node];
        xl_cmb_add(c, setcc.node);
        r := sd_get_node_flags(dag, ISD.SELECT, sd_vt(dag, scc), .[setcc, sd_op(dag, scc.node, 2), sd_op(dag, scc.node, 3)], flags);
        dag.cur_order = saved;
        return r;
    }
    return scc;
}

// X86TargetLowering::isBinOp (with isCommutativeBinOp)
xl_x86_is_bin_op :: (opc: u32) -> bool {
    if opc == {
      case X86ISD.ANDNP; #through; case X86ISD.PCMPGT; #through; case X86ISD.FANDN; #through; case X86ISD.VPSHA; #through;
      case X86ISD.VPSHL; #through; case X86ISD.VSHLV; #through; case X86ISD.VSRLV; #through; case X86ISD.VSRAV; #through;
      case X86ISD.PCMPEQ; #through; case X86ISD.PMULDQ; #through; case X86ISD.PMULUDQ; #through; case X86ISD.FMAXC; #through;
      case X86ISD.FMINC; #through; case X86ISD.FAND; #through; case X86ISD.FOR; #through; case X86ISD.FXOR;
        return true;
    }
    return xl_is_bin_op(opc);
}

// foldSelectOfBinops: select(cc, binop(x, y), binop(z, y)) -> binop(select(cc, x, z), y) and the shared-LHS form
xl_fold_select_of_binops :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag;
    n0 := sd_op(dag, n, 0); n1 := sd_op(dag, n, 1); n2 := sd_op(dag, n, 2);
    bin_opc := sd_vopc(dag, n1);
    if !xl_x86_is_bin_op(bin_opc) || sd_vopc(dag, n2) != bin_opc || n1.res != n2.res return SD_NULL;
    // The use checks are intentionally on SDNode because we may be dealing with opcodes that produce more than one SDValue.
    if !sd_has_one_use(dag, n0.node) || !sd_has_one_use(dag, n1.node) || !sd_has_one_use(dag, n2.node) return SD_NULL;
    // Binops may include opcodes that return multiple values, so all values must be created/propagated.
    op_vts := dag.n_vts[n1.node];
    flags := dag.n_flags[n1.node] & dag.n_flags[n2.node];
    // Fold select(cond, binop(x, y), binop(z, y)) --> binop(select(cond, x, z), y)
    if sd_op(dag, n1.node, 1) == sd_op(dag, n2.node, 1) {
        n10 := sd_op(dag, n1.node, 0); n20 := sd_op(dag, n2.node, 0);
        new_sel := xl_get_select(dag, sd_vt(dag, n10), n0, n10, n20);
        nb := sd_get_node_vts(dag, bin_opc, op_vts, .[new_sel, sd_op(dag, n1.node, 1)], flags);
        return .{nb.node, n1.res};
    }
    // Fold select(cond, binop(x, y), binop(x, z)) --> binop(x, select(cond, y, z))
    if sd_op(dag, n1.node, 0) == sd_op(dag, n2.node, 0) {
        n11 := sd_op(dag, n1.node, 1); n21 := sd_op(dag, n2.node, 1);
        // Second op VT might be different (e.g. shift amount type)
        if sd_vt(dag, n11) == sd_vt(dag, n21) {
            new_sel := xl_get_select(dag, sd_vt(dag, n11), n0, n11, n21);
            nb := sd_get_node_vts(dag, bin_opc, op_vts, .[sd_op(dag, n1.node, 0), new_sel], flags);
            return .{nb.node, n1.res};
        }
    }
    return SD_NULL;
}

// combineSelectAsExtAnd: (select c, (X & 1), 0) -> (and (zext c), X)
xl_combine_select_as_ext_and :: (c: *Xl_Combiner, cond: SDValue, t: SDValue, f: SDValue) -> SDValue {
    dag := c.dag;
    if !xl_is_null_constant(dag, f) return SD_NULL;
    cond_vt := sd_vt(dag, cond);
    // (getBooleanContents: ZeroOrOne for scalars, ZeroOrNegativeOne for vectors)
    if mvt_is_vector(cond_vt) return SD_NULL;
    if sd_vopc(dag, t) != ISD.AND || !xl_is_one_constant(dag, sd_op(dag, t.node, 1)) return SD_NULL;
    op_vt := sd_vt(dag, t);
    // getBoolExtOrTrunc with ZeroOrOne booleans: zext or trunc
    cond_mask := ifx op_vt == cond_vt then cond else sd_get_zext_or_trunc(dag, cond, op_vt);
    return sd_get_node(dag, ISD.AND, op_vt, cond_mask, sd_op(dag, t.node, 0));
}
