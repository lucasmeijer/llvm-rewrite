// X86TargetLowering::PerformDAGCombine (the target combines DAGCombiner::combine calls when its generic visit*
// returned nothing) and more of DAGCombiner's generic visit* folds.
// Ported from llvm/lib/Target/X86/X86ISelLowering.cpp (combineMul, combineMulSpecial, combineUIntToFP) and
// llvm/lib/CodeGen/SelectionDAG/DAGCombiner.cpp (visitADD / visitADDLikeCommutative, visitSUB: the folds listed
// at each procedure). Scalar integers only unless stated; a fold that is not ported just doesn't fire.

// X86TargetLowering::PerformDAGCombine (the ported cases)
xl_x86_perform_dag_combine :: (c: *Xl_Combiner, n: u32) -> SDValue {
    opc := sd_opc(c.dag, n);
    if opc == {
        case ISD.MUL; return xl_x86_combine_mul(c, n);
        case ISD.STORE; return xl_x86_combine_store(c, n);   // (xl_combine_x86_store.jai)
        case ISD.BITCAST; return xl_combine_bitcast_x86(c, n);   // (combineBitcast, xl_vector.jai)
        case X86ISD.CMP; return xl_x86_combine_cmp(c, n);   // (xl_combine_x86_cmp.jai)
        case ISD.UINT_TO_FP; return xl_x86_combine_uint_to_fp(c, n);
        case ISD.SINT_TO_FP; return xl_x86_combine_sint_to_fp(c, n);
        case ISD.ADD; return xl_x86_combine_add(c, n);
        case ISD.SIGN_EXTEND; #through; case ISD.ZERO_EXTEND; return xl_x86_promote_ext_before_add(c, n);
        case ISD.XOR; return xl_x86_combine_xor(c, n);
        case X86ISD.BRCOND; return xl_x86_combine_brcond(c, n);
        case X86ISD.SETCC; return xl_x86_combine_x86_setcc(c, n);
        case X86ISD.CMOV; return xl_x86_combine_cmov(c, n);
        case X86ISD.ADC; return xl_x86_combine_adc(c, n);   // (xl_combine_x86_carry.jai)
        case X86ISD.SBB; return xl_x86_combine_sbb(c, n);   // (xl_combine_x86_carry.jai)
        case ISD.AND; return xl_x86_combine_and(c, n);
        case ISD.SUB; return xl_x86_combine_sub(c, n);
        case ISD.SRA; return xl_x86_combine_sra(c, n);   // (xl_visit_shifts.jai)
        case ISD.EXTRACT_VECTOR_ELT; return xl_x86_combine_extract_vector_elt(c, n);   // (xl_demanded_elts.jai)
        case;
            // combineShuffle for the target shuffle nodes (xl_shuffle_combine.jai)
            if xl_is_target_shuffle(opc) return xl_x86_combine_target_shuffle_node(c, n);
    }
    return SD_NULL;
}

// DCI.isBeforeLegalize()
xl_cmb_is_before_legalize :: (c: *Xl_Combiner) -> bool { return c.level == .BeforeLegalizeTypes; }

// combineUIntToFP (the f16 vector cases are not ported)
xl_x86_combine_uint_to_fp :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag;
    op0 := sd_op(dag, n, 0);
    vt := sd_node_vt(dag, n, 0);
    in_vt := sd_vt(dag, op0);
    if mvt_is_vector(in_vt) && mvt_scalar_type(vt) == .f16 return SD_NULL;
    // UINT_TO_FP(vXi1 / vXi8 / vXi16) -> SINT_TO_FP(ZEXT(to vXi32))
    if mvt_is_vector(in_vt) && mvt_size_in_bits(mvt_scalar_type(in_vt)) < 32 {
        dst_vt := mvt_get_vector_vt(.i32, mvt_vector_num_elements(in_vt));
        p := sd_get_node(dag, ISD.ZERO_EXTEND, dst_vt, op0);
        return sd_get_node(dag, ISD.SINT_TO_FP, vt, p);
    }
    // Since UINT_TO_FP is legal (it's marked custom), dag combiner won't optimize it to a SINT_TO_FP when the sign
    // bit is known zero. Perform the optimization here.
    if (dag.n_flags[n] & SDF_NONNEG) || sd_sign_bit_is_zero(dag, op0)
        return sd_get_node(dag, ISD.SINT_TO_FP, vt, op0);
    return SD_NULL;
}

// combineSIntToFP (combineVectorCompareAndMaskUnaryOp, the f16 cases and the 32-bit x87 FILD form: not ported)
xl_x86_combine_sint_to_fp :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag;
    op0 := sd_op(dag, n, 0);
    vt := sd_node_vt(dag, n, 0);
    in_vt := sd_vt(dag, op0);
    if mvt_is_vector(in_vt) && mvt_scalar_type(vt) == .f16 return SD_NULL;
    // SINT_TO_FP(vXi1 / vXi8 / vXi16) -> SINT_TO_FP(SEXT(to vXi32))
    if mvt_is_vector(in_vt) && mvt_size_in_bits(mvt_scalar_type(in_vt)) < 32 {
        dst_vt := mvt_get_vector_vt(.i32, mvt_vector_num_elements(in_vt));
        p := sd_get_node(dag, ISD.SIGN_EXTEND, dst_vt, op0);
        return sd_get_node(dag, ISD.SINT_TO_FP, vt, p);
    }
    // Without AVX512DQ we only support i64 to float scalar conversion. If the upper bits are all the sign bit,
    // truncate the input to i32 and convert from that.
    bw := mvt_size_in_bits(mvt_scalar_type(in_vt));
    if bw > 32 && !xs_has(c.st, X86F_FeatureDQI) {
        num_sign_bits := cast(s64) sd_compute_num_sign_bits(dag, op0);
        if num_sign_bits >= bw - 31 {
            trunc_vt: MVT = .i32;
            if mvt_is_vector(in_vt) trunc_vt = mvt_get_vector_vt(.i32, mvt_vector_num_elements(in_vt));
            if xl_cmb_is_before_legalize(c) || trunc_vt != .v2i32
                return sd_get_node(dag, ISD.SINT_TO_FP, vt, sd_get_node(dag, ISD.TRUNCATE, trunc_vt, op0));
            // (v2i64 after legalization: the CVTSI2P shuffle form is not ported)
        }
    }
    return SD_NULL;
}

// combineMul (scalar i32 / i64): a multiply by a constant becomes LEAs (X86ISD::MUL_IMM by 3/5/9) and shifts after
// legalization
xl_x86_combine_mul :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag;
    vt := sd_node_vt(dag, n, 0);
    // (combineMulToPMADDWD / PMULDQ / PMADD52 and reduceVMULWidth: vectors, not ported)
    if vt != .i64 && vt != .i32 return SD_NULL;
    n0 := sd_op(dag, n, 0);
    known1 := sd_compute_known_bits(dag, sd_op(dag, n, 1));
    if !kb_is_constant(known1) return SD_NULL;
    bits := known1.bits;
    cval := known1.one;
    if cval == 0 return sd_get_constant(dag, 0, vt);
    if cval == kb_mask(bits) return sd_get_node(dag, ISD.SUB, vt, sd_get_constant(dag, 0, vt), n0);   // getNegative
    is_pow2 :: (x: u64) -> bool { return x != 0 && (x & (x - 1)) == 0; }
    log2 :: (x: u64) -> u64 { r: u64 = 0; y := x; while y > 1 { y >>= 1; r += 1; } return r; }
    if is_pow2(cval) return SD_NULL;
    // An imul is usually smaller than the alternative sequence.
    if mfn.ir_func != NONE && fn_has_fn_attr(mfn.ir_func, .MinSize) return SD_NULL;
    if xl_cmb_is_before_legalize(c) return SD_NULL;   // (|| DCI.isCalledByLegalizer(): never here)
    sign_mul_amt := kb_sext_val(cval, bits);
    abs_mul_amt: u64 = ifx sign_mul_amt < 0 then cast,no_check(u64) (-sign_mul_amt) else cast(u64) sign_mul_amt;
    neg :: (dag: *Sel_Dag, v: SDValue, vt: MVT) -> SDValue { return sd_get_node(dag, ISD.SUB, vt, sd_get_constant(dag, 0, vt), v); }
    mul_imm :: (dag: *Sel_Dag, v: SDValue, k: u64, vt: MVT) -> SDValue { return sd_get_node(dag, X86ISD.MUL_IMM, vt, v, sd_get_constant(dag, k, vt)); }
    shl :: (dag: *Sel_Dag, v: SDValue, k: u64, vt: MVT) -> SDValue { return sd_get_node(dag, ISD.SHL, vt, v, sd_get_constant(dag, k, .i8)); }
    new_mul := SD_NULL;
    if abs_mul_amt == 3 || abs_mul_amt == 5 || abs_mul_amt == 9 {
        new_mul = mul_imm(dag, n0, abs_mul_amt, vt);
        if sign_mul_amt < 0 new_mul = neg(dag, new_mul, vt);
        return new_mul;
    }
    mul_amt1: u64 = 0; mul_amt2: u64 = 0;
    if abs_mul_amt % 9 == 0 { mul_amt1 = 9; mul_amt2 = abs_mul_amt / 9; }
    else if abs_mul_amt % 5 == 0 { mul_amt1 = 5; mul_amt2 = abs_mul_amt / 5; }
    else if abs_mul_amt % 3 == 0 { mul_amt1 = 3; mul_amt2 = abs_mul_amt / 3; }
    // For negative multiply amounts, only allow MulAmt2 to be a power of 2.
    if mul_amt2 && (is_pow2(mul_amt2) || (sign_mul_amt >= 0 && (mul_amt2 == 3 || mul_amt2 == 5 || mul_amt2 == 9))) {
        lone_add_use := false;
        if sign_mul_amt >= 0 && sd_has_one_use(dag, n) {
            u := sd_users(dag, n)[0];
            lone_add_use = sd_opc(dag, u) == ISD.ADD;
        }
        if is_pow2(mul_amt2) && !lone_add_use {
            // If second multiplifer is pow2, issue it first. We want the multiply by 3, 5, or 9 to be folded into the
            // addressing mode unless the lone use is an add.
            t := mul_amt1; mul_amt1 = mul_amt2; mul_amt2 = t;
        }
        if is_pow2(mul_amt1) new_mul = shl(dag, n0, log2(mul_amt1), vt);
        else new_mul = mul_imm(dag, n0, mul_amt1, vt);
        if is_pow2(mul_amt2) new_mul = shl(dag, new_mul, log2(mul_amt2), vt);
        else new_mul = mul_imm(dag, new_mul, mul_amt2, vt);
        // Negate the result.
        if sign_mul_amt < 0 new_mul = neg(dag, new_mul, vt);
    } else {
        // (!Subtarget.slowLEA(): false for x86-64 generic)
        new_mul = xl_x86_combine_mul_special(dag, cval, n, vt);
    }
    if sd_is_null(new_mul) {
        if is_pow2(abs_mul_amt - 1) {
            // (mul x, 2^N + 1) => (add (shl x, N), x)
            new_mul = sd_get_node(dag, ISD.ADD, vt, n0, shl(dag, n0, log2(abs_mul_amt - 1), vt));
            if sign_mul_amt < 0 new_mul = neg(dag, new_mul, vt);
        } else if is_pow2(abs_mul_amt + 1) {
            // (mul x, 2^N - 1) => (sub (shl x, N), x)
            new_mul = shl(dag, n0, log2(abs_mul_amt + 1), vt);
            // To negate, reverse the operands of the subtract.
            if sign_mul_amt < 0 new_mul = sd_get_node(dag, ISD.SUB, vt, n0, new_mul);
            else new_mul = sd_get_node(dag, ISD.SUB, vt, new_mul, n0);
        } else if sign_mul_amt >= 0 && is_pow2(abs_mul_amt - 2) {
            // (mul x, 2^N + 2) => (add (shl x, N), (add x, x))
            new_mul = shl(dag, n0, log2(abs_mul_amt - 2), vt);
            new_mul = sd_get_node(dag, ISD.ADD, vt, new_mul, sd_get_node(dag, ISD.ADD, vt, n0, n0));
        } else if sign_mul_amt >= 0 && is_pow2(abs_mul_amt + 2) {
            // (mul x, 2^N - 2) => (sub (shl x, N), (add x, x))
            new_mul = shl(dag, n0, log2(abs_mul_amt + 2), vt);
            new_mul = sd_get_node(dag, ISD.SUB, vt, new_mul, sd_get_node(dag, ISD.ADD, vt, n0, n0));
        }
        // (the vector shift-pair cases: not ported)
    }
    return new_mul;
}

// combineMulSpecial
xl_x86_combine_mul_special :: (dag: *Sel_Dag, mul_amt: u64, n: u32, vt: MVT) -> SDValue {
    n0 := sd_op(dag, n, 0);
    shl_add_or_sub :: (dag: *Sel_Dag, n0: SDValue, mult: u64, shift: u64, is_add: bool, vt: MVT) -> SDValue {
        r := sd_get_node(dag, X86ISD.MUL_IMM, vt, n0, sd_get_constant(dag, mult, vt));
        r = sd_get_node(dag, ISD.SHL, vt, r, sd_get_constant(dag, shift, .i8));
        return sd_get_node(dag, ifx is_add then cast(u32) ISD.ADD else ISD.SUB, vt, r, n0);
    }
    mul_mul_add_or_sub :: (dag: *Sel_Dag, n0: SDValue, mul1: u64, mul2: u64, is_add: bool, vt: MVT) -> SDValue {
        r := sd_get_node(dag, X86ISD.MUL_IMM, vt, n0, sd_get_constant(dag, mul1, vt));
        r = sd_get_node(dag, X86ISD.MUL_IMM, vt, r, sd_get_constant(dag, mul2, vt));
        return sd_get_node(dag, ifx is_add then cast(u32) ISD.ADD else ISD.SUB, vt, r, n0);
    }
    if mul_amt == {
        case 11; return shl_add_or_sub(dag, n0, 5, 1, true, vt);
        case 21; return shl_add_or_sub(dag, n0, 5, 2, true, vt);
        case 41; return shl_add_or_sub(dag, n0, 5, 3, true, vt);
        case 22; return sd_get_node(dag, ISD.ADD, vt, n0, shl_add_or_sub(dag, n0, 5, 2, true, vt));
        case 19; return shl_add_or_sub(dag, n0, 9, 1, true, vt);
        case 37; return shl_add_or_sub(dag, n0, 9, 2, true, vt);
        case 73; return shl_add_or_sub(dag, n0, 9, 3, true, vt);
        case 13; return shl_add_or_sub(dag, n0, 3, 2, true, vt);
        case 23; return shl_add_or_sub(dag, n0, 3, 3, false, vt);
        case 26; return mul_mul_add_or_sub(dag, n0, 5, 5, true, vt);
        case 28; return mul_mul_add_or_sub(dag, n0, 9, 3, true, vt);
        case 29; return sd_get_node(dag, ISD.ADD, vt, n0, mul_mul_add_or_sub(dag, n0, 9, 3, true, vt));
    }
    // Another trick. If this is a power 2 + 2/4/8, we can use a shift followed by a single LEA.
    rest := mul_amt & (mul_amt - 1);
    if rest != 0 && (rest & (rest - 1)) == 0 {
        scale_shift := kb_ctz(mul_amt, 64);
        if scale_shift >= 1 && scale_shift < 4 {
            shift_amt: u64 = 0; y := rest; while y > 1 { y >>= 1; shift_amt += 1; }
            shift1 := sd_get_node(dag, ISD.SHL, vt, n0, sd_get_constant(dag, shift_amt, .i8));
            shift2 := sd_get_node(dag, ISD.SHL, vt, n0, sd_get_constant(dag, scale_shift, .i8));
            return sd_get_node(dag, ISD.ADD, vt, shift1, shift2);
        }
    }
    return SD_NULL;
}

// DAGCombiner::visitADDLikeCommutative (the ported folds, scalar)
xl_visit_add_like_commutative :: (c: *Xl_Combiner, n0: SDValue, n1: SDValue, n: u32) -> SDValue {
    dag := c.dag;
    vt := sd_vt(dag, n0);
    // fold (add x, shl(0 - y, n)) -> sub(x, shl(y, n))
    if sd_vopc(dag, n1) == ISD.SHL {
        s0 := sd_op(dag, n1.node, 0);
        if sd_vopc(dag, s0) == ISD.SUB && xl_is_null_constant(dag, sd_op(dag, s0.node, 0)) {
            y := sd_op(dag, s0.node, 1);
            return sd_get_node(dag, ISD.SUB, vt, n0, sd_get_node(dag, ISD.SHL, vt, y, sd_op(dag, n1.node, 1)));
        }
    }
    // foldAddSubMasked1
    r := xl_fold_add_sub_masked1(c, true, n0, n1);
    if !sd_is_null(r) return r;
    // (add (add x, 1), y -> sub y, (xor x, -1): X86 preferIncOfAddToSubOfNot is true for scalars)
    if sd_vopc(dag, n0) == ISD.SUB && sd_value_has_one_use(dag, n0) {
        // Hoist one-use subtraction by non-opaque constant: (x - C) + y  ->  (x + y) - C
        a := sd_op(dag, n0.node, 0); b := sd_op(dag, n0.node, 1);
        if sd_vopc(dag, b) == ISD.Constant && !sd_is_opaque(dag, b.node) {
            add := sd_get_node(dag, ISD.ADD, vt, a, n1);
            return sd_get_node(dag, ISD.SUB, vt, add, b);
        }
        // Hoist one-use subtraction from non-opaque constant: (C - x) + y  ->  (y - x) + C
        if sd_vopc(dag, a) == ISD.Constant && !sd_is_opaque(dag, a.node) {
            sub := sd_get_node(dag, ISD.SUB, vt, n1, b);
            return sd_get_node(dag, ISD.ADD, vt, sub, a);
        }
    }
    // add (mul x, C), x -> mul x, C+1
    if sd_vopc(dag, n0) == ISD.MUL && sd_op(dag, n0.node, 0) == n1 && sd_vopc(dag, sd_op(dag, n0.node, 1)) == ISD.Constant &&
       !sd_is_opaque(dag, sd_op(dag, n0.node, 1).node) && sd_value_has_one_use(dag, n0) {
        new_c := sd_get_node(dag, ISD.ADD, vt, sd_op(dag, n0.node, 1), sd_get_constant(dag, 1, vt));
        return sd_get_node(dag, ISD.MUL, vt, sd_op(dag, n0.node, 0), new_c);
    }
    // If the target's bool is represented as 0/1, prefer to make this 'sub 0/1' rather than 'add 0/-1' (the zext
    // should get folded). add (sext i1 Y), X --> sub X, (zext i1 Y)
    if sd_vopc(dag, n0) == ISD.SIGN_EXTEND && mvt_size_in_bits(sd_vt(dag, sd_op(dag, n0.node, 0))) == 1 {
        zext := sd_get_node(dag, ISD.ZERO_EXTEND, vt, sd_op(dag, n0.node, 0));
        return sd_get_node(dag, ISD.SUB, vt, n1, zext);
    }
    // add X, (sextinreg Y i1) -> sub X, (and Y 1)
    if sd_vopc(dag, n1) == ISD.SIGN_EXTEND_INREG && cast(MVT) dag.n_aux[sd_op(dag, n1.node, 1).node] == .i1 {
        zext := sd_get_node(dag, ISD.AND, vt, sd_op(dag, n1.node, 0), sd_get_constant(dag, 1, vt));
        return sd_get_node(dag, ISD.SUB, vt, n0, zext);
    }
    // the UADDO_CARRY folds (xl_visit_add.jai)
    r = xl_add_like_carry_folds(c, n0, n1, n);
    if !sd_is_null(r) return r;
    return SD_NULL;
}


// foldAddSubMasked1: add N0, (and (AssertSext X, i1), 1) --> sub N0, X (and the sub form)
xl_fold_add_sub_masked1 :: (c: *Xl_Combiner, is_add: bool, n0: SDValue, n1_in: SDValue) -> SDValue {
    dag := c.dag;
    n1 := n1_in;
    if sd_vopc(dag, n1) == ISD.ZERO_EXTEND n1 = sd_op(dag, n1.node, 0);
    if sd_vopc(dag, n1) != ISD.AND || !xl_is_one_constant(dag, sd_op(dag, n1.node, 1)) return SD_NULL;
    vt := sd_vt(dag, n0);
    n10 := sd_op(dag, n1.node, 0);
    if sd_vt(dag, n10) != vt && sd_vopc(dag, n10) == ISD.TRUNCATE n10 = sd_op(dag, n10.node, 0);
    if sd_vt(dag, n10) != vt return SD_NULL;
    if sd_compute_num_sign_bits(dag, n10) != cast(u32) mvt_size_in_bits(vt) return SD_NULL;
    return sd_get_node(dag, ifx is_add then cast(u32) ISD.SUB else ISD.ADD, vt, n0, n10);
}

// DAG.FoldConstantArithmetic(Opc, VT, {A, B}) for two plain scalar integer constants (SD_NULL otherwise)
xl_fold_const_arith :: (dag: *Sel_Dag, opc: u32, vt: MVT, a: SDValue, b: SDValue) -> SDValue {
    // fold (add Sym, c) -> Sym+c
    if !mvt_is_vector(vt) && !(sd_opc(dag, a.node) == ISD.Constant && sd_opc(dag, b.node) == ISD.Constant)
        return sd_fold_symbol_offset_either(dag, opc, vt, a, b);
    if !sd_is_plain_const(dag, a) || !sd_is_plain_const(dag, b) || mvt_is_vector(vt) || !mvt_is_integer(vt) || mvt_size_in_bits(vt) > 64 return SD_NULL;
    ok, r := sd_fold_int_binop(opc, dag.n_aux[a.node], dag.n_aux[b.node], cast(u32) mvt_size_in_bits(vt));
    if !ok return SD_NULL;
    return sd_get_constant(dag, r, vt);
}

// DAGCombiner::visitSUB (scalar; the folds up to "fold (A - (-B * C))", foldAddSubMasked1, the one-use constant
// hoists; the select/umin, abs, avg, usubsat, remainder-idiom and sign-bit folds are not ported)
xl_visit_sub :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag;
    n0 := sd_op(dag, n, 0); n1 := sd_op(dag, n, 1);
    vt := sd_vt(dag, n0);
    if mvt_is_vector(vt) || !mvt_is_integer(vt) || mvt_size_in_bits(vt) > 64 return SD_NULL;
    bits := cast(u32) mvt_size_in_bits(vt);
    m := kb_mask(bits);
    // fold (sub x, x) -> 0 (tryFoldToZero)
    if n0 == n1 return sd_get_constant(dag, 0, vt);
    // fold (sub c1, c2) -> c3
    r := xl_fold_const_arith(dag, ISD.SUB, vt, n0, n1);
    if !sd_is_null(r) return r;
    // (foldBinOpIntoSelect: not ported)
    // fold (sub x, c) -> (add x, -c)
    if sd_is_plain_const(dag, n1) return sd_get_node(dag, ISD.ADD, vt, n0, sd_get_constant(dag, (0 - dag.n_aux[n1.node]) & m, vt));
    if xl_is_null_constant(dag, n0) {
        // -(X >>u 31) -> (X >>s 31), -(X >>s 31) -> (X >>u 31)
        o1 := sd_vopc(dag, n1);
        if o1 == ISD.SRA || o1 == ISD.SRL {
            amt := sd_op(dag, n1.node, 1);
            if sd_is_constant(dag, amt) && dag.n_aux[amt.node] == cast(u64) (bits - 1) {
                new_sh: u32 = ifx o1 == ISD.SRA then cast(u32) ISD.SRL else ISD.SRA;
                if !c.legal_operations || xl_is_operation_legal(c.st, new_sh, vt)
                    return sd_get_node(dag, new_sh, vt, sd_op(dag, n1.node, 0), amt);
            }
        }
        // 0 - X --> 0 if the sub is NUW.
        if dag.n_flags[n] & SDF_NUW return n0;
        if sd_masked_value_is_zero(dag, n1, m & ~((cast(u64) 1) << (bits - 1))) {
            if dag.n_flags[n] & SDF_NSW return n0;
            return n1;
        }
        // (0 - abs(x), the expanded-abs min/max forms: not ported)
        // sub 0, (and x, 1)  -->  SIGN_EXTEND_INREG x, i1 (when SIGN_EXTEND_INREG i1 is Legal: it is Expand on x86)
    }
    // Canonicalize (sub -1, x) -> ~x, i.e. (xor x, -1)
    if sd_vopc(dag, n0) == ISD.Constant && (dag.n_aux[n0.node] & m) == m return sd_get_node(dag, ISD.XOR, vt, n1, n0);
    o0 := sd_vopc(dag, n0); o1 := sd_vopc(dag, n1);
    // fold (A - (0-B)) -> A+B
    if o1 == ISD.SUB && xl_is_null_constant(dag, sd_op(dag, n1.node, 0)) return sd_get_node(dag, ISD.ADD, vt, n0, sd_op(dag, n1.node, 1));
    // fold A-(A-B) -> B
    if o1 == ISD.SUB && n0 == sd_op(dag, n1.node, 0) return sd_op(dag, n1.node, 1);
    // fold (A+B)-A -> B
    if o0 == ISD.ADD && sd_op(dag, n0.node, 0) == n1 return sd_op(dag, n0.node, 1);
    // fold (A+B)-B -> A
    if o0 == ISD.ADD && sd_op(dag, n0.node, 1) == n1 return sd_op(dag, n0.node, 0);
    // fold (A+C1)-C2 -> A+(C1-C2)
    if o0 == ISD.ADD {
        nc := xl_fold_const_arith(dag, ISD.SUB, vt, sd_op(dag, n0.node, 1), n1);
        if !sd_is_null(nc) return sd_get_node(dag, ISD.ADD, vt, sd_op(dag, n0.node, 0), nc);
    }
    // fold C2-(A+C1) -> (C2-C1)-A
    if o1 == ISD.ADD {
        nc := xl_fold_const_arith(dag, ISD.SUB, vt, n0, sd_op(dag, n1.node, 1));
        if !sd_is_null(nc) return sd_get_node(dag, ISD.SUB, vt, nc, sd_op(dag, n1.node, 0));
    }
    // fold (A-C1)-C2 -> A-(C1+C2)
    if o0 == ISD.SUB {
        nc := xl_fold_const_arith(dag, ISD.ADD, vt, sd_op(dag, n0.node, 1), n1);
        if !sd_is_null(nc) return sd_get_node(dag, ISD.SUB, vt, sd_op(dag, n0.node, 0), nc);
    }
    // fold (c1-A)-c2 -> (c1-c2)-A
    if o0 == ISD.SUB {
        nc := xl_fold_const_arith(dag, ISD.SUB, vt, sd_op(dag, n0.node, 0), n1);
        if !sd_is_null(nc) return sd_get_node(dag, ISD.SUB, vt, nc, sd_op(dag, n0.node, 1));
    }
    if o0 == ISD.ADD {
        a := sd_op(dag, n0.node, 0); bc := sd_op(dag, n0.node, 1);
        // fold ((A+(B+C))-B) -> A+C
        if sd_vopc(dag, bc) == ISD.ADD && sd_op(dag, bc.node, 0) == n1 return sd_get_node(dag, ISD.ADD, vt, a, sd_op(dag, bc.node, 1));
        if sd_vopc(dag, bc) == ISD.ADD && sd_op(dag, bc.node, 1) == n1 return sd_get_node(dag, ISD.ADD, vt, a, sd_op(dag, bc.node, 0));
        // fold ((A+(B-C))-B) -> A-C
        if sd_vopc(dag, bc) == ISD.SUB && sd_op(dag, bc.node, 0) == n1 return sd_get_node(dag, ISD.SUB, vt, a, sd_op(dag, bc.node, 1));
        // (m_Add is commutative: the swapped operand order)
        a2 := bc; bc2 := sd_op(dag, n0.node, 0);
        if sd_vopc(dag, bc2) == ISD.ADD && sd_op(dag, bc2.node, 0) == n1 return sd_get_node(dag, ISD.ADD, vt, a2, sd_op(dag, bc2.node, 1));
        if sd_vopc(dag, bc2) == ISD.ADD && sd_op(dag, bc2.node, 1) == n1 return sd_get_node(dag, ISD.ADD, vt, a2, sd_op(dag, bc2.node, 0));
        if sd_vopc(dag, bc2) == ISD.SUB && sd_op(dag, bc2.node, 0) == n1 return sd_get_node(dag, ISD.SUB, vt, a2, sd_op(dag, bc2.node, 1));
    }
    // fold ((A-(B-C))-C) -> A-B
    if o0 == ISD.SUB {
        bc := sd_op(dag, n0.node, 1);
        if sd_vopc(dag, bc) == ISD.SUB && sd_op(dag, bc.node, 1) == n1 return sd_get_node(dag, ISD.SUB, vt, sd_op(dag, n0.node, 0), sd_op(dag, bc.node, 0));
    }
    // fold (A-(B-C)) -> A+(C-B)
    if o1 == ISD.SUB && sd_value_has_one_use(dag, n1)
        return sd_get_node(dag, ISD.ADD, vt, n0, sd_get_node(dag, ISD.SUB, vt, sd_op(dag, n1.node, 1), sd_op(dag, n1.node, 0)));
    // A - (A & B)  ->  A & (~B)
    if o1 == ISD.AND {
        b: SDValue = SD_NULL;
        if sd_op(dag, n1.node, 0) == n0 b = sd_op(dag, n1.node, 1);
        else if sd_op(dag, n1.node, 1) == n0 b = sd_op(dag, n1.node, 0);
        if !sd_is_null(b) && (sd_value_has_one_use(dag, n1) || sd_is_plain_const(dag, b))
            return sd_get_node(dag, ISD.AND, vt, n0, sd_get_not(dag, b, vt));
    }
    // fold (A - (-B * C)) -> (A + (B * C))
    if o1 == ISD.MUL && sd_value_has_one_use(dag, n1) {
        for k: 0..1 {
            ng := sd_op(dag, n1.node, cast(u32) k);
            if sd_vopc(dag, ng) == ISD.SUB && xl_is_null_constant(dag, sd_op(dag, ng.node, 0))
                return sd_get_node(dag, ISD.ADD, vt, n0, sd_get_node(dag, ISD.MUL, vt, sd_op(dag, ng.node, 1), sd_op(dag, n1.node, cast(u32) (1 - k))));
        }
    }
    // If either operand of a sub is undef, the result is undef
    if xl_is_undef(dag, n0) return n0;
    if xl_is_undef(dag, n1) return n1;
    // (foldAddSubBoolOfMaskedVal, foldAddSubOfSignBit, foldSubToAvg: not ported)
    r = xl_fold_add_sub_masked1(c, false, n0, n1);
    if !sd_is_null(r) return r;
    // (foldSubToUSubSat, foldRemainderIdiom: not ported)
    // (A - B) - 1  ->  add (xor B, -1), A
    if o0 == ISD.SUB && sd_value_has_one_use(dag, n0) && xl_is_one_constant(dag, n1)
        return sd_get_node(dag, ISD.ADD, vt, sd_op(dag, n0.node, 0), sd_get_not(dag, sd_op(dag, n0.node, 1), vt));
    // sub y, (xor x, -1) -> add (add x, y), 1 (X86 preferIncOfAddToSubOfNot: scalars)
    if o1 == ISD.XOR && sd_value_has_one_use(dag, n1) {
        x1 := sd_op(dag, n1.node, 1);
        if sd_vopc(dag, x1) == ISD.Constant && (dag.n_aux[x1.node] & m) == m {
            add := sd_get_node(dag, ISD.ADD, vt, n0, sd_op(dag, n1.node, 0));
            return sd_get_node(dag, ISD.ADD, vt, add, sd_get_constant(dag, 1, vt));
        }
    }
    // (the constant hoists need reassociationCanBreakAddressingModePattern: not ported)
    // If the relocation model supports it, consider symbol offsets.
    // fold (sub Sym+c1, Sym+c2) -> c1-c2
    if !c.legal_operations && sd_is_foldable_global_address(dag, n0) && o1 == ISD.GlobalAddress && dag.n_aux[n0.node] == dag.n_aux[n1.node]
        return sd_get_constant(dag, (dag.n_aux2[n0.node] - dag.n_aux2[n1.node]) & m, vt);
    // sub X, (sextinreg Y i1) -> add X, (and Y 1)
    if o1 == ISD.SIGN_EXTEND_INREG && cast(MVT) dag.n_aux[sd_op(dag, n1.node, 1).node] == .i1 {
        zext := sd_get_node(dag, ISD.AND, vt, sd_op(dag, n1.node, 0), sd_get_constant(dag, 1, vt));
        return sd_get_node(dag, ISD.ADD, vt, n0, zext);
    }
    // (the vscale and step_vector canonicalizations: no such nodes)
    // Prefer an add for more folding potential: sub N0, (lshr N10, width-1) --> add N0, (ashr N10, width-1)
    if !c.legal_operations && o1 == ISD.SRL && sd_value_has_one_use(dag, n1) {
        sh := sd_op(dag, n1.node, 1);
        if sd_vopc(dag, sh) == ISD.Constant && dag.n_aux[sh.node] == cast(u64) (bits - 1)
            return sd_get_node(dag, ISD.ADD, vt, n0, sd_get_node(dag, ISD.SRA, vt, sd_op(dag, n1.node, 0), sh));
    }
    // N0 - (X << BW-1) --> N0 + (X << BW-1)
    if o1 == ISD.SHL {
        sh := sd_op(dag, n1.node, 1);
        if sd_vopc(dag, sh) == ISD.Constant && dag.n_aux[sh.node] == cast(u64) (bits - 1) return sd_get_node(dag, ISD.ADD, vt, n1, n0);
    }
    // (the usubo_carry / uaddo_carry forms: not ported)
    if sd_vopc(dag, n0) == ISD.Constant {
        c0 := dag.n_aux[n0.node] & m;
        // sub nuw C, x --> xor x, C when C is a mask (2^k - 1)
        if (dag.n_flags[n] & SDF_NUW) && c0 != 0 && (c0 & (c0 + 1)) == 0 return sd_get_node(dag, ISD.XOR, vt, n1, n0);
        // If there's no chance of borrowing from adjacent bits, then sub is xor: sub C0, X --> xor X, C0
        if !sd_is_opaque(dag, n0.node) {
            k := sd_compute_known_bits(dag, n1);
            maybe_ones := ifx k.bits == 0 then m else ~k.zero & m;
            if ((c0 - maybe_ones) & m) == (c0 ^ maybe_ones) return sd_get_node(dag, ISD.XOR, vt, n1, n0);
        }
    }
    // (the ABDS/ABDU min/max folds: ABD is not legal for X86 scalars)
    return SD_NULL;
}

// combineAddOrSubToADCOrSBB(IsSub, DL, VT, X, Y): X +/- Y where Y is a (zext) X86ISD::SETCC becomes ADC/SBB (or a
// SETCC_CARRY). (The AND-to-BT form of Y, LowerAndToBT, is not ported.)
xl_x86_add_sub_to_adc_sbb_impl :: (c: *Xl_Combiner, is_sub: bool, vt: MVT, x: SDValue, y_in: SDValue, zero_second_op_only := false) -> SDValue {
    dag := c.dag;
    if !xl_is_type_legal(c.st, vt) return SD_NULL;
    y := y_in;
    // Look through a one-use zext.
    if sd_vopc(dag, y) == ISD.ZERO_EXTEND && sd_value_has_one_use(dag, y) y = sd_op(dag, y.node, 0);
    if sd_vopc(dag, y) != X86ISD.SETCC || !sd_value_has_one_use(dag, y) return SD_NULL;
    cc := cast(s64) dag.n_aux[sd_op(dag, y.node, 0).node];
    eflags := sd_op(dag, y.node, 1);
    vts := sd_get_vt_list(dag, vt, .i32);
    adc_sbb :: (dag: *Sel_Dag, opc: u32, vts: u32, a: SDValue, b: SDValue, f: SDValue) -> SDValue {
        return sd_get_node_vts(dag, opc, vts, .[a, b, f]);
    }
    carry :: (dag: *Sel_Dag, vt: MVT, f: SDValue) -> SDValue {
        return sd_get_node(dag, X86ISD.SETCC_CARRY, vt, xl_cc_const(dag, X86.COND_B), f);
    }
    swap_sub :: (dag: *Sel_Dag, e: SDValue) -> SDValue {
        ns := sd_get_node_vts(dag, X86ISD.SUB, dag.n_vts[e.node], .[sd_op(dag, e.node, 1), sd_op(dag, e.node, 0)]);
        return .{ns.node, e.res};
    }
    is_x86_sub_nonconst_rhs :: (dag: *Sel_Dag, e: SDValue) -> bool {
        return sd_vopc(dag, e) == X86ISD.SUB && mvt_is_integer(sd_vt(dag, e)) && sd_vopc(dag, sd_op(dag, e.node, 1)) != ISD.Constant;
    }
    const_x := sd_vopc(dag, x) == ISD.Constant;
    x_all_ones := const_x && (dag.n_aux[x.node] & kb_mask(cast(u32) mvt_size_in_bits(vt))) == kb_mask(cast(u32) mvt_size_in_bits(vt));
    x_zero := const_x && xl_is_null_constant(dag, x);
    if const_x && !zero_second_op_only {
        // -1 + SETAE --> CF ? -1 : 0 --> SBB %eax, %eax;  0 - SETB --> the same
        if (!is_sub && cc == X86.COND_AE && x_all_ones) || (is_sub && cc == X86.COND_B && x_zero) return carry(dag, vt, eflags);
        if (!is_sub && cc == X86.COND_BE && x_all_ones) || (is_sub && cc == X86.COND_A && x_zero) {
            if is_x86_sub_nonconst_rhs(dag, eflags) && sd_has_one_use(dag, eflags.node)
                return carry(dag, vt, swap_sub(dag, eflags));
        }
    }
    if cc == X86.COND_B {
        // X + SETB Z --> adc X, 0;  X - SETB Z --> sbb X, 0
        return adc_sbb(dag, ifx is_sub then cast(u32) X86ISD.SBB else X86ISD.ADC, vts, x, sd_get_constant(dag, 0, vt), eflags);
    }
    if zero_second_op_only return SD_NULL;
    if cc == X86.COND_A {
        // If EFLAGS is from a CMP that compares the same operands as the earlier SUB producing X, use the carry flag.
        if sd_vopc(dag, eflags) == X86ISD.CMP && mvt_is_integer(sd_vt(dag, eflags)) && x == sd_op(dag, eflags.node, 0)
            return adc_sbb(dag, ifx is_sub then cast(u32) X86ISD.SBB else X86ISD.ADC, vts, x, sd_get_constant(dag, 0, vt), eflags);
        if is_x86_sub_nonconst_rhs(dag, eflags) {
            if sd_has_one_use(dag, eflags.node)
                return adc_sbb(dag, ifx is_sub then cast(u32) X86ISD.SBB else X86ISD.ADC, vts, x, sd_get_constant(dag, 0, vt), swap_sub(dag, eflags));
            if is_sub && x == SDValue.{eflags.node, 0}
                return adc_sbb(dag, X86ISD.SBB, vts, sd_op(dag, eflags.node, 0), sd_op(dag, eflags.node, 1), swap_sub(dag, eflags));
        }
    }
    if cc == X86.COND_AE {
        // X + SETAE --> sbb X, -1;  X - SETAE --> adc X, -1
        return adc_sbb(dag, ifx is_sub then cast(u32) X86ISD.ADC else X86ISD.SBB, vts, x, sd_get_all_ones_constant(dag, vt), eflags);
    }
    if cc == X86.COND_BE {
        if is_x86_sub_nonconst_rhs(dag, eflags) && sd_has_one_use(dag, eflags.node)
            return adc_sbb(dag, ifx is_sub then cast(u32) X86ISD.ADC else X86ISD.SBB, vts, x, sd_get_all_ones_constant(dag, vt), swap_sub(dag, eflags));
    }
    if cc != X86.COND_E && cc != X86.COND_NE return SD_NULL;
    if sd_vopc(dag, eflags) != X86ISD.CMP || !sd_has_one_use(dag, eflags.node) || !xl_is_null_constant(dag, sd_op(dag, eflags.node, 1)) ||
       !mvt_is_integer(sd_vt(dag, sd_op(dag, eflags.node, 0))) return SD_NULL;
    z := sd_op(dag, eflags.node, 0);
    zvt := sd_vt(dag, z);
    sub_vts := sd_get_vt_list(dag, zvt, .i32);
    if const_x {
        // 0 - (Z != 0) / -1 + (Z == 0) --> sbb %eax, %eax, (neg Z)
        if (is_sub && cc == X86.COND_NE && x_zero) || (!is_sub && cc == X86.COND_E && x_all_ones) {
            ng := sd_get_node_vts(dag, X86ISD.SUB, sub_vts, .[sd_get_constant(dag, 0, zvt), z]);
            return carry(dag, vt, .{ng.node, 1});
        }
        // 0 - (Z == 0) / -1 + (Z != 0) --> sbb %eax, %eax, (cmp Z, 1)
        if (is_sub && cc == X86.COND_E && x_zero) || (!is_sub && cc == X86.COND_NE && x_all_ones) {
            c1 := sd_get_node_vts(dag, X86ISD.SUB, sub_vts, .[z, sd_get_constant(dag, 1, zvt)]);
            return carry(dag, vt, .{c1.node, 1});
        }
    }
    // (cmp Z, 1) sets the carry flag if Z is 0.
    cmp1 := sd_get_node_vts(dag, X86ISD.SUB, sub_vts, .[z, sd_get_constant(dag, 1, zvt)]);
    if cc == X86.COND_NE
        return adc_sbb(dag, ifx is_sub then cast(u32) X86ISD.ADC else X86ISD.SBB, vts, x, sd_get_all_ones_constant(dag, vt), .{cmp1.node, 1});
    return adc_sbb(dag, ifx is_sub then cast(u32) X86ISD.SBB else X86ISD.ADC, vts, x, sd_get_constant(dag, 0, vt), .{cmp1.node, 1});
}

// combineAddOrSubToADCOrSBB(N): both operand orders (the commuted subtract is negated)
xl_x86_add_sub_to_adc_sbb :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag;
    is_sub := sd_opc(dag, n) == ISD.SUB;
    x := sd_op(dag, n, 0); y := sd_op(dag, n, 1);
    vt := sd_node_vt(dag, n, 0);
    if mvt_is_vector(vt) return SD_NULL;
    r := xl_x86_add_sub_to_adc_sbb_impl(c, is_sub, vt, x, y);
    if !sd_is_null(r) return .{r.node, 0};
    r = xl_x86_add_sub_to_adc_sbb_impl(c, is_sub, vt, y, x);
    if !sd_is_null(r) {
        v := SDValue.{r.node, 0};
        if is_sub v = sd_get_node(dag, ISD.SUB, vt, sd_get_constant(dag, 0, vt), v);
        return v;
    }
    return SD_NULL;
}

// combineAdd (scalar part): hidden-LEA canonicalization, ADD(ADC(Y,0,W),X) -> ADC(X,Y,W), then ADC/SBB formation
xl_x86_combine_add :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag;
    vt := sd_node_vt(dag, n, 0);
    if mvt_is_vector(vt) return SD_NULL;
    op0 := sd_op(dag, n, 0); op1 := sd_op(dag, n, 1);
    // (pushAddIntoCmovOfConsts: not ported)
    // Canonicalize hidden LEA pattern: (add (sub (shl x, c), y), z) -> (sub (add (shl x, c), z), y) iff c < 4
    if vt == .i32 || vt == .i64 {
        for k: 0..1 {
            s := ifx k == 0 then op0 else op1;
            z := ifx k == 0 then op1 else op0;
            if sd_vopc(dag, s) != ISD.SUB || !sd_value_has_one_use(dag, s) continue;
            sh := sd_op(dag, s.node, 0);
            if sd_vopc(dag, sh) != ISD.SHL || !sd_value_has_one_use(dag, sh) continue;
            amt := sd_op(dag, sh.node, 1);
            if !sd_is_constant(dag, amt) || dag.n_aux[amt.node] >= 4 continue;
            yv := sd_op(dag, s.node, 1);
            if sd_vopc(dag, yv) == ISD.Constant continue;   // m_AllOf(m_Value(Y), m_Unless(m_ConstInt()))
            return sd_get_node(dag, ISD.SUB, vt, sd_get_node(dag, ISD.ADD, vt, sh, z), yv);
        }
    }
    // Fold ADD(ADC(Y,0,W),X) -> ADC(X,Y,W)
    if sd_vopc(dag, op0) == X86ISD.ADC && sd_has_one_use(dag, op0.node) && xl_is_null_constant(dag, sd_op(dag, op0.node, 1)) {
        return .{sd_get_node_vts(dag, X86ISD.ADC, dag.n_vts[op0.node], .[op1, sd_op(dag, op0.node, 0), sd_op(dag, op0.node, 2)]).node, 0};
    }
    return xl_x86_add_sub_to_adc_sbb(c, n);
}

// combineSub (scalar part): SUB(X,ADC(Y,0,W)) -> SBB(X,Y,W), then ADC/SBB formation
xl_x86_combine_sub :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag;
    vt := sd_node_vt(dag, n, 0);
    if mvt_is_vector(vt) return SD_NULL;
    op0 := sd_op(dag, n, 0); op1 := sd_op(dag, n, 1);
    // X86 can't encode an immediate LHS of a sub: sub(C1, xor(X, C2)) -> add(xor(X, ~C2), C1+1)
    non_opaque :: (dag: *Sel_Dag, v: SDValue) -> bool { return sd_vopc(dag, v) == ISD.Constant && !sd_is_opaque(dag, v.node); }
    if sd_vopc(dag, op1) == ISD.XOR && non_opaque(dag, op0) && !xl_is_null_constant(dag, op0) && non_opaque(dag, sd_op(dag, op1.node, 1)) && sd_has_one_use(dag, op1.node) {
        saved := dag.cur_order; dag.cur_order = dag.n_order[op1.node];
        new_xor := sd_get_node(dag, ISD.XOR, vt, sd_op(dag, op1.node, 0), sd_get_not(dag, sd_op(dag, op1.node, 1), vt));
        dag.cur_order = saved;
        new_add := sd_get_node(dag, ISD.ADD, vt, op0, sd_get_constant(dag, 1, vt));
        return sd_get_node(dag, ISD.ADD, vt, new_xor, new_add);
    }
    // (combineSubABS, combineToHorizontalAddSub: not ported)
    // Fold SUB(X,ADC(Y,0,W)) -> SBB(X,Y,W)
    if sd_vopc(dag, op1) == X86ISD.ADC && sd_has_one_use(dag, op1.node) && xl_is_null_constant(dag, sd_op(dag, op1.node, 1)) {
        return .{sd_get_node_vts(dag, X86ISD.SBB, dag.n_vts[op1.node], .[op0, sd_op(dag, op1.node, 0), sd_op(dag, op1.node, 2)]).node, 0};
    }
    // Fold SUB(X,SBB(Y,Z,W)) -> SUB(ADC(X,Z,W),Y)
    if sd_vopc(dag, op1) == X86ISD.SBB && sd_has_one_use(dag, op1.node) && !(xl_is_zero_node(dag, op0) && xl_is_zero_node(dag, sd_op(dag, op1.node, 1))) {
        saved := dag.cur_order; dag.cur_order = dag.n_order[op1.node];
        adc := sd_get_node_vts(dag, X86ISD.ADC, dag.n_vts[op1.node], .[op0, sd_op(dag, op1.node, 1), sd_op(dag, op1.node, 2)]);
        dag.cur_order = saved;
        return sd_get_node(dag, ISD.SUB, vt, .{adc.node, 0}, sd_op(dag, op1.node, 0));
    }
    r := xl_x86_combine_xor_sub_ctlz(c, n);
    if !sd_is_null(r) return r;
    // (combineSubSetcc after the ADC/SBB formation: not ported)
    return xl_x86_add_sub_to_adc_sbb(c, n);
}

// DAGCombiner::visitSIGN_EXTEND_INREG (the subset: undef, constant folding in getNode, and "the input is already
// sign extended, just drop the extension")
xl_visit_sign_extend_inreg :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag;
    n0 := sd_op(dag, n, 0);
    vt := sd_node_vt(dag, n, 0);
    ext_vt := cast(MVT) dag.n_aux[sd_op(dag, n, 1).node];
    vt_bits := cast(u32) mvt_size_in_bits(mvt_scalar_type(vt));
    ext_bits := cast(u32) mvt_size_in_bits(mvt_scalar_type(ext_vt));
    if xl_is_undef(dag, n0) return sd_get_constant(dag, 0, vt);
    // If the input is already sign extended, just drop the extension.
    if sd_compute_num_sign_bits(dag, n0) >= vt_bits - ext_bits + 1 return n0;
    // fold (sext_in_reg x) -> (zext_in_reg x) if the sign bit is known zero.
    if !mvt_is_vector(vt) && vt_bits <= 64 && sd_masked_value_is_zero(dag, n0, (cast(u64) 1) << (ext_bits - 1))
        return sd_get_node(dag, ISD.AND, vt, n0, sd_get_constant(dag, kb_mask(ext_bits), vt));
    // fold operands of sext_in_reg based on knowledge that the top bits are not demanded. (xl_demanded_bits.jai)
    if xl_cmb_simplify_demanded_bits(c, .{n, 0}) return .{n, 0};
    return SD_NULL;
}

// IsNOT (the not(xor X, -1) form, through bitcasts; the extract_subvector / pcmpgt / concat forms are not ported)
xl_x86_is_not :: (dag: *Sel_Dag, v_in: SDValue) -> SDValue {
    v := v_in;
    while sd_vopc(dag, v) == ISD.BITCAST v = sd_op(dag, v.node, 0);
    if sd_vopc(dag, v) == ISD.XOR {
        o1 := sd_op(dag, v.node, 1);
        if xl_is_build_vector_all_ones(dag, o1) || xl_is_all_ones_constant(dag, o1) return sd_op(dag, v.node, 0);
    }
    return SD_NULL;
}

// combineAnd (the ported parts): the i64 -> i32 AND when the upper halves are known zero, and
// combineAndNotIntoANDNP: (and (xor X, -1), Y) -> (andnp X, Y) for 128-bit vectors
xl_x86_combine_and :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag;
    vt := sd_node_vt(dag, n, 0);
    n0 := sd_op(dag, n, 0); n1 := sd_op(dag, n, 1);
    // Use a 32-bit and+zext if upper bits known zero.
    if vt == .i64 && !sd_is_constant(dag, n1) {
        hi_mask: u64 = 0xFFFF_FFFF_0000_0000;
        if sd_masked_value_is_zero(dag, n1, hi_mask) || sd_masked_value_is_zero(dag, n0, hi_mask) {
            lhs := sd_get_node(dag, ISD.TRUNCATE, .i32, n0);
            rhs := sd_get_node(dag, ISD.TRUNCATE, .i32, n1);
            return sd_get_node(dag, ISD.ZERO_EXTEND, .i64, sd_get_node(dag, ISD.AND, .i32, lhs, rhs));
        }
    }
    if mvt_is_vector(vt) && mvt_size_in_bits(vt) == 128 && mvt_is_integer(mvt_vector_element_type(vt)) {
        r := xl_reassociate_vector_logic(c, n);
        if !sd_is_null(r) return r;
        // (the parts of SimplifyDemandedBits / visitAND's MaskedValueIsZero this needs, on the splat known bits:)
        // (and x, C) -> x when every bit C clears is already zero in x
        for k: 0..1 {
            x := sd_op(dag, n, cast(u32) k); cm := sd_op(dag, n, cast(u32) (1 - k));
            kc := sd_vector_known_bits(dag, cm);
            if kc.bits == 0 || !kb_is_constant(kc) continue;
            kx := sd_vector_known_bits(dag, x);
            if kx.bits == kc.bits && ((kx.zero | kc.one) & kb_mask(kc.bits)) == kb_mask(kc.bits) return x;
            // (and (and y, C1), C2) -> (and y, C2) when C1 keeps every bit C2 keeps
            if sd_vopc(dag, x) == ISD.AND && sd_value_has_one_use(dag, x) {
                for j: 0..1 {
                    y := sd_op(dag, x.node, cast(u32) j);
                    k1 := sd_vector_known_bits(dag, sd_op(dag, x.node, cast(u32) (1 - j)));
                    if k1.bits == kc.bits && kb_is_constant(k1) && ((k1.one | ~kc.one) & kb_mask(kc.bits)) == kb_mask(kc.bits)
                        return sd_get_node(dag, ISD.AND, vt, y, cm);
                }
            }
        }
        x, y: SDValue;
        nt := xl_x86_is_not(dag, n0);
        if !sd_is_null(nt) { x = nt; y = n1; }
        else {
            nt = xl_x86_is_not(dag, n1);
            if sd_is_null(nt) return SD_NULL;
            x = nt; y = n0;
        }
        return sd_get_node(dag, X86ISD.ANDNP, vt, xl_bitcast(dag, vt, x), xl_bitcast(dag, vt, y));
    }
    return SD_NULL;
}

// ---------------------------------------------------------------- FP combines

// TargetLowering::NegatibleCost
XL_NEG_CHEAPER :: 0;
XL_NEG_NEUTRAL :: 1;
XL_NEG_EXPENSIVE :: 2;

// a scalar f32 / f64 ConstantFP: its negated IR constant (NONE when not a plain f32/f64 constant)
xl_negated_fp_constant :: (dag: *Sel_Dag, v: SDValue) -> Value_Id {
    if sd_vopc(dag, v) != ISD.ConstantFP return NONE;
    vt := sd_vt(dag, v);
    if vt != .f32 && vt != .f64 return NONE;
    cv := sd_const_fp_value(dag, v.node);
    if vkind(cv) != .C_FP return NONE;
    w := const_fp_value(cv);
    if w.count != 1 return NONE;
    sign: u64 = ifx vt == .f64 then cast(u64) 0x8000_0000_0000_0000 else 0x8000_0000;
    return const_fp_words(vtype(cv), .[w[0] ^ sign]);
}
xl_fp_constant_bits :: (dag: *Sel_Dag, v: SDValue) -> (bool, u64) {
    if sd_vopc(dag, v) != ISD.ConstantFP return false, 0;
    vt := sd_vt(dag, v);
    if vt != .f32 && vt != .f64 return false, 0;
    cv := sd_const_fp_value(dag, v.node);
    if vkind(cv) == .C_ZERO return true, 0;
    if vkind(cv) != .C_FP return false, 0;
    w := const_fp_value(cv);
    if w.count != 1 return false, 0;
    return true, w[0];
}

// TargetLowering::getNegatedExpression, split into the cost query (no nodes built) and xl_neg_build (which makes
// the same choices). The subset: FNEG, ConstantFP (f32/f64, single use), FADD/FSUB with nsz, FMUL/FDIV,
// FP_EXTEND, FSIN, FP_ROUND, BUILD_VECTOR of constants. (SPLAT_VECTOR, FMA, SELECT: not ported.)
// X86's isFNEG (FNEG, a shuffle with an undef second input or an insert into undef of an fneg, FSUB -0.0, X;
// the XOR/FXOR sign-mask forms are not ported). build = false only answers.
xl_x86_is_fneg :: (dag: *Sel_Dag, v: SDValue, depth: s64, build: bool) -> (bool, SDValue) {
    if sd_vopc(dag, v) == ISD.FNEG return true, ifx build then sd_op(dag, v.node, 0) else SD_NULL;
    if depth > SD_MAX_RECURSION_DEPTH return false, SD_NULL;
    scalar_size := mvt_size_in_bits(mvt_scalar_type(sd_vt(dag, v)));
    op := v;
    while sd_vopc(dag, op) == ISD.BITCAST op = sd_op(dag, op.node, 0);
    vt := sd_vt(dag, op);
    if mvt_size_in_bits(mvt_scalar_type(vt)) != scalar_size return false, SD_NULL;
    o := sd_vopc(dag, op);
    if o == ISD.VECTOR_SHUFFLE {
        if !xl_is_undef(dag, sd_op(dag, op.node, 1)) return false, SD_NULL;
        ok, ng := xl_x86_is_fneg(dag, sd_op(dag, op.node, 0), depth + 1, build);
        if !ok return false, SD_NULL;
        if !build return true, SD_NULL;
        if sd_vt(dag, ng) != vt return false, SD_NULL;
        return true, sd_get_vector_shuffle(dag, vt, ng, sd_get_undef(dag, vt), sd_shuffle_mask(dag, op.node));
    }
    if o == ISD.INSERT_VECTOR_ELT {
        if !xl_is_undef(dag, sd_op(dag, op.node, 0)) return false, SD_NULL;
        ok, ng := xl_x86_is_fneg(dag, sd_op(dag, op.node, 1), depth + 1, build);
        if !ok return false, SD_NULL;
        if !build return true, SD_NULL;
        return true, sd_get_node(dag, ISD.INSERT_VECTOR_ELT, vt, sd_op(dag, op.node, 0), ng, sd_op(dag, op.node, 2));
    }
    if o == ISD.FSUB && !mvt_is_vector(vt) {
        // FSUB with a constant sign mask (-0.0) as the first operand
        ok, b := xl_fp_constant_bits(dag, sd_op(dag, op.node, 0));
        sign: u64 = ifx vt == .f64 then cast(u64) 0x8000_0000_0000_0000 else 0x8000_0000;
        if ok && b == sign return true, ifx build then sd_op(dag, op.node, 1) else SD_NULL;
    }
    return false, SD_NULL;
}

xl_neg_cost :: (c: *Xl_Combiner, op: SDValue, depth: s64) -> (bool, s32) {
    dag := c.dag;
    opc := sd_vopc(dag, op);
    // fneg patterns are removable even if they have multiple uses.
    { ok, _ := xl_x86_is_fneg(dag, op, depth, false); if ok return true, XL_NEG_CHEAPER; }
    if depth > SD_MAX_RECURSION_DEPTH return false, XL_NEG_EXPENSIVE;
    // Don't allow anything with multiple uses unless we know it is free.
    if !sd_value_has_one_use(dag, op) return false, XL_NEG_EXPENSIVE;   // (ConstantFP with an existing negation: not modelled)
    nsz := (dag.n_flags[op.node] & SDF_NSZ) != 0;
    if opc == {
      case ISD.ConstantFP;
        if xl_negated_fp_constant(dag, op) == NONE return false, XL_NEG_EXPENSIVE;
        if c.legal_operations {
            // isFPImmLegal: only +0.0 (the negation of -0.0)
            ok, b := xl_fp_constant_bits(dag, op);
            sign: u64 = ifx sd_vt(dag, op) == .f64 then cast(u64) 0x8000_0000_0000_0000 else 0x8000_0000;
            if !ok || b != sign return false, XL_NEG_EXPENSIVE;
        }
        return true, XL_NEG_NEUTRAL;
      case ISD.FADD;
        if !nsz return false, XL_NEG_EXPENSIVE;
        okx, cx := xl_neg_cost(c, sd_op(dag, op.node, 0), depth + 1);
        oky, cy := xl_neg_cost(c, sd_op(dag, op.node, 1), depth + 1);
        if okx && cx <= cy return true, cx;
        if oky return true, cy;
      case ISD.FSUB;
        if !nsz return false, XL_NEG_EXPENSIVE;
        ok, b := xl_fp_constant_bits(dag, sd_op(dag, op.node, 0));
        if ok && (b << 1) == 0 return true, XL_NEG_CHEAPER;
        return true, XL_NEG_NEUTRAL;
      case ISD.FMUL; #through; case ISD.FDIV;
        okx, cx := xl_neg_cost(c, sd_op(dag, op.node, 0), depth + 1);
        oky, cy := xl_neg_cost(c, sd_op(dag, op.node, 1), depth + 1);
        if !okx cx = XL_NEG_EXPENSIVE;
        if !oky cy = XL_NEG_EXPENSIVE;
        if okx && cx <= cy return true, cx;
        // Ignore X * 2.0 because that is expected to be canonicalized to X + X.
        ok2, b2 := xl_fp_constant_bits(dag, sd_op(dag, op.node, 1));
        if ok2 && opc == ISD.FMUL && xl_fp_bits_is(b2, sd_vt(dag, op), 2.0) return false, XL_NEG_EXPENSIVE;
        if oky return true, cy;
      case ISD.FP_EXTEND; #through; case ISD.FSIN; #through; case ISD.FP_ROUND;
        ok, cost := xl_neg_cost(c, sd_op(dag, op.node, 0), depth + 1);
        return ok, cost;
      case ISD.BUILD_VECTOR;
        // Only permit BUILD_VECTOR of constants. With legal operations, IsOpLegal: ConstantFP is legal for x86
        // vector types but BUILD_VECTOR is Custom, so every negated element must be an isFPImmLegal immediate
        // (+0.0, i.e. the element is -0.0).
        evt := mvt_scalar_type(sd_vt(dag, op));
        sign: u64 = ifx evt == .f64 then cast(u64) 0x8000_0000_0000_0000 else 0x8000_0000;
        for i: 0..cast(s64) sd_nops(dag, op.node) - 1 {
            e := sd_op(dag, op.node, cast(u32) i);
            if sd_is_undef(dag, e) continue;
            ok, b := xl_fp_constant_bits(dag, e);
            if !ok return false, XL_NEG_EXPENSIVE;
            if c.legal_operations && b != sign return false, XL_NEG_EXPENSIVE;
        }
        return true, XL_NEG_NEUTRAL;
    }
    return false, XL_NEG_EXPENSIVE;
}

xl_fp_bits_is :: (b: u64, vt: MVT, x: float64) -> bool {
    if vt == .f64 { y := x; return b == (cast(*u64) *y).*; }
    f: float32 = cast(float32) x;
    return b == cast(u64) (cast(*u32) *f).*;
}

xl_neg_build :: (c: *Xl_Combiner, op: SDValue, depth: s64) -> SDValue {
    dag := c.dag;
    opc := sd_vopc(dag, op);
    vt := sd_vt(dag, op);
    flags := dag.n_flags[op.node];
    { ok, arg := xl_x86_is_fneg(dag, op, depth, true); if ok return xl_bitcast(dag, vt, arg); }
    if opc == {
      case ISD.ConstantFP;
        return sd_get_constant_fp(dag, xl_negated_fp_constant(dag, op), vt);
      case ISD.FADD;
        x := sd_op(dag, op.node, 0); y := sd_op(dag, op.node, 1);
        okx, cx := xl_neg_cost(c, x, depth + 1);
        oky, cy := xl_neg_cost(c, y, depth + 1);
        // fold (fneg (fadd X, Y)) -> (fsub (fneg X), Y), else (fsub (fneg Y), X)
        if okx && cx <= cy return sd_get_node_flags(dag, ISD.FSUB, vt, .[xl_neg_build(c, x, depth + 1), y], flags);
        return sd_get_node_flags(dag, ISD.FSUB, vt, .[xl_neg_build(c, y, depth + 1), x], flags);
      case ISD.FSUB;
        x := sd_op(dag, op.node, 0); y := sd_op(dag, op.node, 1);
        ok, b := xl_fp_constant_bits(dag, x);
        if ok && (b << 1) == 0 return y;   // fold (fneg (fsub 0, Y)) -> Y
        return sd_get_node_flags(dag, ISD.FSUB, vt, .[y, x], flags);   // fold (fneg (fsub X, Y)) -> (fsub Y, X)
      case ISD.FMUL; #through; case ISD.FDIV;
        x := sd_op(dag, op.node, 0); y := sd_op(dag, op.node, 1);
        okx, cx := xl_neg_cost(c, x, depth + 1);
        oky, cy := xl_neg_cost(c, y, depth + 1);
        if !okx cx = XL_NEG_EXPENSIVE;
        if !oky cy = XL_NEG_EXPENSIVE;
        if okx && cx <= cy return sd_get_node_flags(dag, opc, vt, .[xl_neg_build(c, x, depth + 1), y], flags);
        return sd_get_node_flags(dag, opc, vt, .[x, xl_neg_build(c, y, depth + 1)], flags);
      case ISD.FP_EXTEND; #through; case ISD.FSIN;
        return sd_get_node(dag, opc, vt, xl_neg_build(c, sd_op(dag, op.node, 0), depth + 1));
      case ISD.FP_ROUND;
        return sd_get_node(dag, ISD.FP_ROUND, vt, xl_neg_build(c, sd_op(dag, op.node, 0), depth + 1), sd_op(dag, op.node, 1));
      case ISD.BUILD_VECTOR;
        evt := mvt_scalar_type(vt);
        sign: u64 = ifx evt == .f64 then cast(u64) 0x8000_0000_0000_0000 else 0x8000_0000;
        ops := NewArray(sd_nops(dag, op.node), SDValue,, allocator = temp);
        for i: 0..ops.count - 1 {
            e := sd_op(dag, op.node, cast(u32) i);
            if sd_is_undef(dag, e) { ops[i] = e; continue; }
            _, b := xl_fp_constant_bits(dag, e);
            ops[i] = sd_get_constant_fp(dag, const_fp_words(xl_type_for_mvt(evt), .[b ^ sign]), evt);
        }
        return sd_get_build_vector(dag, vt, ops);
    }
    assert(false, "xl_neg_build: not negatible");
    return SD_NULL;
}

// getNegatedExpression (any cost) / getCheaperNegatedExpression
xl_negated :: (c: *Xl_Combiner, op: SDValue) -> SDValue {
    ok, _ := xl_neg_cost(c, op, 0);
    if !ok return SD_NULL;
    return xl_neg_build(c, op, 0);
}
xl_cheaper_negated :: (c: *Xl_Combiner, op: SDValue) -> SDValue {
    ok, cost := xl_neg_cost(c, op, 0);
    if !ok || cost != XL_NEG_CHEAPER return SD_NULL;
    return xl_neg_build(c, op, 0);
}

xl_is_fp_const :: (dag: *Sel_Dag, v: SDValue) -> bool { return sd_vopc(dag, v) == ISD.ConstantFP; }
// isConstantFPBuildVectorOrConstantFP: a ConstantFP or a BUILD_VECTOR of ConstantFPs and undefs
xl_is_fp_const_or_bv :: (dag: *Sel_Dag, v: SDValue) -> bool {
    if sd_vopc(dag, v) == ISD.ConstantFP return true;
    if sd_vopc(dag, v) != ISD.BUILD_VECTOR return false;
    for i: 0..cast(s64) sd_nops(dag, v.node) - 1 {
        e := sd_op(dag, v.node, cast(u32) i);
        if !sd_is_undef(dag, e) && sd_vopc(dag, e) != ISD.ConstantFP return false;
    }
    return true;
}
// isConstOrConstSplatFP(V, AllowUndefs = true): the bits of a scalar f32/f64 constant or of a splat BUILD_VECTOR of one
xl_fp_splat_constant_bits :: (dag: *Sel_Dag, v: SDValue) -> (bool, u64) {
    if sd_vopc(dag, v) == ISD.ConstantFP { ok, b := xl_fp_constant_bits(dag, v); return ok, b; }
    if sd_vopc(dag, v) != ISD.BUILD_VECTOR return false, 0;
    found := false; bits: u64 = 0;
    for i: 0..cast(s64) sd_nops(dag, v.node) - 1 {
        e := sd_op(dag, v.node, cast(u32) i);
        if sd_is_undef(dag, e) continue;
        ok, b := xl_fp_constant_bits(dag, e);
        if !ok return false, 0;
        if found && b != bits return false, 0;
        found = true; bits = b;
    }
    return found, bits;
}

// DAGCombiner::visitFADD (scalars; the subset: constant to the RHS, N0 + -0.0, the fneg folds, fmul by -2.0)
xl_visit_fadd :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag;
    vt := sd_node_vt(dag, n, 0);
    n0 := sd_op(dag, n, 0); n1 := sd_op(dag, n, 1);
    flags := dag.n_flags[n];
    // canonicalize constant to RHS
    if xl_is_fp_const(dag, n0) && !xl_is_fp_const(dag, n1) return sd_get_node_flags(dag, ISD.FADD, vt, .[n1, n0], flags);
    // N0 + -0.0 --> N0 (also +0.0 with nsz)
    ok, b := xl_fp_constant_bits(dag, n1);
    sign: u64 = ifx vt == .f64 then cast(u64) 0x8000_0000_0000_0000 else 0x8000_0000;
    if ok && (b == sign || (b == 0 && (flags & SDF_NSZ))) return n0;
    can_fsub := !c.legal_operations || xl_is_operation_legal_or_custom(c.st, ISD.FSUB, vt);
    // fold (fadd A, (fneg B)) -> (fsub A, B)
    if can_fsub { ng := xl_cheaper_negated(c, n1); if !sd_is_null(ng) return sd_get_node_flags(dag, ISD.FSUB, vt, .[n0, ng], flags); }
    // fold (fadd (fneg A), B) -> (fsub B, A)
    if can_fsub { ng := xl_cheaper_negated(c, n0); if !sd_is_null(ng) return sd_get_node_flags(dag, ISD.FSUB, vt, .[n1, ng], flags); }
    // fadd (fmul B, -2.0), A --> fsub A, (fadd B, B)
    is_fmul_neg_two :: (dag: *Sel_Dag, v: SDValue, vt: MVT) -> bool {
        if sd_vopc(dag, v) != ISD.FMUL || !sd_value_has_one_use(dag, v) return false;
        ok, b := xl_fp_constant_bits(dag, sd_op(dag, v.node, 1));
        return ok && xl_fp_bits_is(b, vt, -2.0);
    }
    if is_fmul_neg_two(dag, n0, vt) {
        bb := sd_op(dag, n0.node, 0);
        return sd_get_node_flags(dag, ISD.FSUB, vt, .[n1, sd_get_node_flags(dag, ISD.FADD, vt, .[bb, bb], flags)], flags);
    }
    if is_fmul_neg_two(dag, n1, vt) {
        bb := sd_op(dag, n1.node, 0);
        return sd_get_node_flags(dag, ISD.FSUB, vt, .[n0, sd_get_node_flags(dag, ISD.FADD, vt, .[bb, bb], flags)], flags);
    }
    return SD_NULL;
}

// DAGCombiner::visitFSUB (scalars; (fsub A, 0), (fsub -0.0, X), (fsub A, (fneg B)))
xl_visit_fsub :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag;
    vt := sd_node_vt(dag, n, 0);
    n0 := sd_op(dag, n, 0); n1 := sd_op(dag, n, 1);
    flags := dag.n_flags[n];
    sign: u64 = ifx vt == .f64 then cast(u64) 0x8000_0000_0000_0000 else 0x8000_0000;
    // (fsub A, 0) -> A
    ok1, b1 := xl_fp_constant_bits(dag, n1);
    if ok1 && (b1 == 0 || (b1 == sign && (flags & SDF_NSZ))) return n0;
    // (fsub -0.0, N1) -> -N1 (IEEE denormals)
    ok0, b0 := xl_fp_constant_bits(dag, n0);
    if ok0 && (b0 == sign || (b0 == 0 && (flags & SDF_NSZ))) {
        ng := xl_negated(c, n1);
        if !sd_is_null(ng) return ng;
        if !c.legal_operations || xl_is_operation_legal(c.st, ISD.FNEG, vt) return sd_get_node_flags(dag, ISD.FNEG, vt, .[n1], flags);
    }
    // fold (fsub A, (fneg B)) -> (fadd A, B)
    ng := xl_negated(c, n1);
    if !sd_is_null(ng) return sd_get_node_flags(dag, ISD.FADD, vt, .[n0, ng], flags);
    return SD_NULL;
}

// DAGCombiner::visitFMUL (scalars; constant to the RHS, X*2.0 -> X+X, X*-1.0 -> -0.0-X, -X * -Y -> X*Y)
xl_visit_fmul :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag;
    vt := sd_node_vt(dag, n, 0);
    n0 := sd_op(dag, n, 0); n1 := sd_op(dag, n, 1);
    flags := dag.n_flags[n];
    // canonicalize constant to RHS (isConstantFPBuildVectorOrConstantFP)
    if xl_is_fp_const_or_bv(dag, n0) && !xl_is_fp_const_or_bv(dag, n1) return sd_get_node_flags(dag, ISD.FMUL, vt, .[n1, n0], flags);
    // (SimplifyVBinOp, foldBinOpIntoSelect and the reassoc folds: not ported)
    ok, b := xl_fp_splat_constant_bits(dag, n1);   // isConstOrConstSplatFP(N1, AllowUndefs)
    evt := mvt_scalar_type(vt);
    // fold (fmul X, 2.0) -> (fadd X, X)
    if ok && xl_fp_bits_is(b, evt, 2.0) return sd_get_node_flags(dag, ISD.FADD, vt, .[n0, n0], flags);
    // fold (fmul X, -1.0) -> (fsub -0.0, X)
    if ok && xl_fp_bits_is(b, evt, -1.0) {
        if !c.legal_operations || xl_is_operation_legal(c.st, ISD.FSUB, vt) {
            mz := sd_get_constant_fp(dag, const_fp_words(xl_type_for_mvt(evt), .[ifx evt == .f64 then cast(u64) 0x8000_0000_0000_0000 else 0x8000_0000]), evt);
            if mvt_is_vector(vt) mz = sd_get_splat_build_vector(dag, vt, mz);
            return sd_get_node_flags(dag, ISD.FSUB, vt, .[mz, n0], flags);
        }
    }
    // -N0 * -N1 --> N0 * N1
    ok0, c0 := xl_neg_cost(c, n0, 0);
    if ok0 {
        ok1, c1 := xl_neg_cost(c, n1, 0);
        if ok1 && (c0 == XL_NEG_CHEAPER || c1 == XL_NEG_CHEAPER)
            return sd_get_node_flags(dag, ISD.FMUL, vt, .[xl_neg_build(c, n0, 0), xl_neg_build(c, n1, 0)], flags);
    }
    return SD_NULL;
}

// DAGCombiner::visitFNEG (constant folding is in getNode; then getNegatedExpression)
xl_visit_fneg :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag;
    vt := sd_node_vt(dag, n, 0);
    ng := xl_negated(c, sd_op(dag, n, 0));
    if !sd_is_null(ng) return ng;
    return SD_NULL;
}

// ---------------------------------------------------------------- X86 EFLAGS combines

// checkBoolTestSetCCCombine: (CMP (SETCC cc' flags), 0/1) tested with E/NE is cc' (or its opposite) on flags.
// Returns (flags, new cc) or SD_NULL. (The RDRAND/RDSEED CMOV case is not ported.)
xl_x86_check_bool_test_setcc :: (dag: *Sel_Dag, cmp: SDValue, cc_in: s64) -> (SDValue, s64) {
    cc := cc_in;
    // This combine only operates on CMP-like nodes.
    o := sd_vopc(dag, cmp);
    if !(o == X86ISD.CMP || (o == X86ISD.SUB && !isel_has_any_use_of_value(dag, cmp.node, 0))) return SD_NULL, cc;
    // Quit if not used as a boolean value.
    if cc != X86.COND_E && cc != X86.COND_NE return SD_NULL, cc;
    op1 := sd_op(dag, cmp.node, 0); op2 := sd_op(dag, cmp.node, 1);
    setcc: SDValue; cv: u64;
    need_opposite := cc == X86.COND_E;
    check_against_true := false;
    if sd_vopc(dag, op1) == ISD.Constant { setcc = op2; cv = dag.n_aux[op1.node]; }
    else if sd_vopc(dag, op2) == ISD.Constant { setcc = op1; cv = dag.n_aux[op2.node]; }
    else return SD_NULL, cc;
    if cv == 1 { need_opposite = !need_opposite; check_against_true = true; }
    else if cv != 0 return SD_NULL, cc;
    truncated_to_bool_with_and := false;
    // Skip (zext $x), (trunc $x), or (and $x, 1) node.
    while true {
        so := sd_vopc(dag, setcc);
        if so == ISD.AND {
            idx := -1;
            if xl_is_one_constant(dag, sd_op(dag, setcc.node, 0)) idx = 1;
            if xl_is_one_constant(dag, sd_op(dag, setcc.node, 1)) idx = 0;
            if idx < 0 break;
            setcc = sd_op(dag, setcc.node, cast(u32) idx);
            truncated_to_bool_with_and = true;
        } else if so == ISD.ZERO_EXTEND || so == ISD.TRUNCATE {
            setcc = sd_op(dag, setcc.node, 0);
        } else break;
    }
    so := sd_vopc(dag, setcc);
    if so == X86ISD.SETCC_CARRY && check_against_true && !truncated_to_bool_with_and return SD_NULL, cc_in;
    if so == X86ISD.SETCC || so == X86ISD.SETCC_CARRY {
        ncc := cast(s64) dag.n_aux[sd_op(dag, setcc.node, 0).node];
        if need_opposite ncc = xl_opposite_cc(ncc);
        return sd_op(dag, setcc.node, 1), ncc;
    }
    if so == X86ISD.CMOV {
        fv := sd_op(dag, setcc.node, 0); tv := sd_op(dag, setcc.node, 1);
        if sd_vopc(dag, tv) != ISD.Constant || sd_vopc(dag, fv) != ISD.Constant return SD_NULL, cc_in;
        f := dag.n_aux[fv.node]; t := dag.n_aux[tv.node];
        fval_is_false := true;
        if f != 0 {
            if f != 1 return SD_NULL, cc_in;
            need_opposite = !need_opposite;
            fval_is_false = false;
        }
        if fval_is_false && t != 1 return SD_NULL, cc_in;
        if !fval_is_false && t != 0 return SD_NULL, cc_in;
        ncc := cast(s64) dag.n_aux[sd_op(dag, setcc.node, 2).node];
        if need_opposite ncc = xl_opposite_cc(ncc);
        return sd_op(dag, setcc.node, 3), ncc;
    }
    return SD_NULL, cc_in;
}

// combineSetCCEFLAGS (the ported part: combineCarryThroughADD for COND_B (xl_combine_x86_carry.jai) and
// checkBoolTestSetCCCombine)
xl_x86_combine_setcc_eflags :: (dag: *Sel_Dag, st: *X86_Lowering, eflags: SDValue, cc: s64) -> (SDValue, s64) {
    if cc == X86.COND_B {
        f := xl_x86_combine_carry_through_add(dag, st, eflags);
        if !sd_is_null(f) return f, cc;
    }
    r, ncc := xl_x86_check_bool_test_setcc(dag, eflags, cc);
    return r, ncc;
}

// combineBrCond
xl_x86_combine_brcond :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag;
    cc := cast(s64) dag.n_aux[sd_op(dag, n, 2).node];
    flags, ncc := xl_x86_combine_setcc_eflags(dag, c.st, sd_op(dag, n, 3), cc);
    if sd_is_null(flags) return SD_NULL;
    return sd_get_node_vts(dag, X86ISD.BRCOND, dag.n_vts[n], .[sd_op(dag, n, 0), sd_op(dag, n, 1), xl_cc_const(dag, ncc), flags]);
}

// combineX86SetCC
xl_x86_combine_x86_setcc :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag;
    cc := cast(s64) dag.n_aux[sd_op(dag, n, 0).node];
    flags, ncc := xl_x86_combine_setcc_eflags(dag, c.st, sd_op(dag, n, 1), cc);
    if sd_is_null(flags) return SD_NULL;
    return sd_get_node(dag, X86ISD.SETCC, .i8, xl_cc_const(dag, ncc), flags);
}

// combineCMov (the rest is in xl_x86_combine_cmov_rest)
xl_x86_combine_cmov :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag;
    vt := sd_node_vt(dag, n, 0);
    false_op := sd_op(dag, n, 0); true_op := sd_op(dag, n, 1);
    cc := cast(s64) dag.n_aux[sd_op(dag, n, 2).node];
    if true_op == false_op return true_op;
    flags, ncc := xl_x86_combine_setcc_eflags(dag, c.st, sd_op(dag, n, 3), cc);
    if !sd_is_null(flags) {
        // We can't always do this as FCMOV only supports a subset of X86 cond (hasFPCMov: B, BE, E, P, A, AE, NE, NP).
        fvt := sd_vt(dag, false_op);
        has_fp_cmov := ncc == X86.COND_B || ncc == X86.COND_BE || ncc == X86.COND_E || ncc == X86.COND_P ||
                       ncc == X86.COND_A || ncc == X86.COND_AE || ncc == X86.COND_NE || ncc == X86.COND_NP;
        if !(fvt == .f80 || (fvt == .f64 && !st_hasSSE2(c.st)) || (fvt == .f32 && !xs_has(c.st, X86F_FeatureSSE1))) || has_fp_cmov
            return sd_get_node_vts(dag, X86ISD.CMOV, dag.n_vts[n], .[false_op, true_op, xl_cc_const(dag, ncc), flags]);
    }
    // If this is a select between two integer constants, try to do some optimizations. Note that the operands are
    // ordered the opposite of SELECT operands.
    cond := sd_op(dag, n, 3);
    if sd_is_plain_const(dag, true_op) && sd_is_plain_const(dag, false_op) && mvt_is_integer(vt) && mvt_size_in_bits(vt) <= 64 {
        bits := cast(u32) mvt_size_in_bits(vt);
        tc := dag.n_aux[true_op.node] & kb_mask(bits);
        fc := dag.n_aux[false_op.node] & kb_mask(bits);
        // Canonicalize the TrueC/FalseC values so that TrueC (the true value) is larger than FalseC.
        if tc < fc {
            cc = xl_opposite_cc(cc);
            t := tc; tc = fc; fc = t;
            to := true_op; true_op = false_op; false_op = to;
        }
        setcc :: (dag: *Sel_Dag, cc: s64, cond: SDValue, vt: MVT) -> SDValue {
            sc := sd_get_node(dag, X86ISD.SETCC, .i8, xl_cc_const(dag, cc), cond);
            return sd_get_node(dag, ISD.ZERO_EXTEND, vt, sc);
        }
        // Optimize C ? 8 : 0 -> zext(setcc(C)) << 3. Likewise for any pow2/0.
        if fc == 0 && tc != 0 && (tc & (tc - 1)) == 0 {
            sh: u64 = 0; while ((cast(u64) 1) << sh) != tc sh += 1;
            return sd_get_node(dag, ISD.SHL, vt, setcc(dag, cc, cond, vt), sd_get_constant(dag, sh, .i8));
        }
        // Optimize Cond ? cst+1 : cst -> zext(setcc(C)+cst.
        if ((fc + 1) & kb_mask(bits)) == tc
            return sd_get_node(dag, ISD.ADD, vt, setcc(dag, cc, cond, vt), false_op);
        // Optimize cases that will turn into an LEA instruction (i32 / i64, multipliers 1, 2, 3, 4, 5, 8, 9).
        if vt == .i32 || vt == .i64 {
            diff := (tc - fc) & kb_mask(bits);
            if diff == 1 || diff == 2 || diff == 3 || diff == 4 || diff == 5 || diff == 8 || diff == 9 {
                r := setcc(dag, cc, cond, vt);
                // Scale the condition by the difference.
                if diff != 1 r = sd_get_node(dag, ISD.MUL, vt, r, sd_get_constant(dag, diff, vt));
                // Add the base if non-zero.
                if fc != 0 r = sd_get_node(dag, ISD.ADD, vt, r, false_op);
                return r;
            }
        }
    }
    return xl_x86_combine_cmov_rest(c, n, vt, false_op, true_op, cc, cond);
}

// combineCMov, after the constant/constant cases (which may have swapped the operands and inverted cc)
xl_x86_combine_cmov_rest :: (c: *Xl_Combiner, n: u32, vt: MVT, false_op_in: SDValue, true_op_in: SDValue, cc_in: s64, cond: SDValue) -> SDValue {
    dag := c.dag;
    false_op := false_op_in; true_op := true_op_in; cc := cc_in;
    is_const :: (dag: *Sel_Dag, v: SDValue) -> bool { o := sd_vopc(dag, v); return o == ISD.Constant || o == ISD.TargetConstant; }   // isa<ConstantSDNode>
    // Handle these cases:
    //   (select (x != c), e, c) -> select (x != c), e, x),
    //   (select (x == c), c, e) -> select (x == c), x, e)
    // where the c is an integer constant, and the "select" is the combination of CMOV and CMP. A conditional move
    // from a constant needs two instructions, from a register only one. Postponed as late as possible (after
    // operation legalization).
    if c.legal_operations {
        cond_opc := sd_vopc(dag, cond);
        if (cond_opc == X86ISD.CMP || cond_opc == X86ISD.SUB) && is_const(dag, sd_op(dag, cond.node, 1)) && !is_const(dag, sd_op(dag, cond.node, 0)) {
            cmp_against := sd_op(dag, cond.node, 1).node;
            if cc == X86.COND_NE && cmp_against == false_op.node && is_const(dag, false_op) {
                cc = xl_opposite_cc(cc);
                true_op, false_op = false_op, true_op;
            }
            if cc == X86.COND_E && cmp_against == true_op.node && is_const(dag, true_op)
                return sd_get_node_vts(dag, X86ISD.CMOV, dag.n_vts[n], .[false_op, sd_op(dag, cond.node, 0), xl_cc_const(dag, cc), cond]);
        }
    }

    // Transform (cmov 1 T (uge T 2)) to (adc T 0 (sub T 1)).
    if cc == X86.COND_AE && xl_is_one_constant(dag, false_op) && sd_vopc(dag, cond) == X86ISD.SUB && sd_has_one_use(dag, cond.node) {
        cond0 := sd_op(dag, cond.node, 0);
        if sd_vopc(dag, cond0) == ISD.TRUNCATE cond0 = sd_op(dag, cond0.node, 0);
        sub1 := sd_op(dag, cond.node, 1);
        if cond0 == true_op && is_const(dag, sub1) && dag.n_aux[sub1.node] == 2 {
            cond_vt := sd_node_vt(dag, cond.node, 0);
            // Subtract 1 and generate a carry.
            new_sub := sd_get_node_vts(dag, X86ISD.SUB, dag.n_vts[cond.node], .[sd_op(dag, cond.node, 0), sd_get_constant(dag, 1, cond_vt)]);
            eflags := SDValue.{new_sub.node, 1};
            return sd_get_node_vts(dag, X86ISD.ADC, sd_get_vt_list(dag, vt, .i32), .[true_op, sd_get_constant(dag, 0, vt), eflags]);
        }
    }

    // Fold and/or of setcc's to double CMOV:
    //   (CMOV F, T, ((cc1 | cc2) != 0)) -> (CMOV (CMOV F, T, cc1), T, cc2)
    //   (CMOV F, T, ((cc1 & cc2) != 0)) -> (CMOV (CMOV T, F, !cc1), F, !cc2)
    // cmovcc1 + cmovcc2 instead of setcc1 + setcc2 + and/or + cmovne.
    if cc == X86.COND_NE {
        ok, cc0, cc1, flags, is_and := xl_x86_check_bool_test_and_or_setcc(dag, cond);
        if ok {
            if is_and {
                false_op, true_op = true_op, false_op;
                cc0 = xl_opposite_cc(cc0);
                cc1 = xl_opposite_cc(cc1);
            }
            lcmov := sd_get_node(dag, X86ISD.CMOV, vt, false_op, true_op, xl_cc_const(dag, cc0), flags);
            return sd_get_node(dag, X86ISD.CMOV, vt, lcmov, true_op, xl_cc_const(dag, cc1), flags);
        }
    }

    // Fold (CMOV C1, (ADD (CTTZ X), C2), (X != 0)) -> (ADD (CMOV C1-C2, (CTTZ X), (X != 0)), C2)
    // Or   (CMOV (ADD (CTTZ X), C2), C1, (X == 0)) -> (ADD (CMOV (CTTZ X), C1-C2, (X == 0)), C2)
    // Or   (CMOV (BSR ?, X), Y, (X == 0)) -> (BSR Y, X)
    if (cc == X86.COND_NE || cc == X86.COND_E) && sd_vopc(dag, cond) == X86ISD.CMP && xl_is_null_constant(dag, sd_op(dag, cond.node, 1)) {
        add := true_op;
        cst := false_op;
        // Canonicalize the condition code for easier matching and output.
        if cc == X86.COND_E add, cst = cst, add;
        // (hasBitScanPassThrough: 64-bit)
        if st_is64Bit(c.st) && sd_vopc(dag, add) == X86ISD.BSR && add.res == 0 && sd_value_has_one_use(dag, add) &&
           sd_op(dag, add.node, 1) == sd_op(dag, cond.node, 0)
            return sd_get_node_vts(dag, X86ISD.BSR, dag.n_vts[add.node], .[cst, sd_op(dag, add.node, 1)]);
        // We might have replaced the constant in the cmov with the LHS of the compare. If so change it to the RHS.
        if cst == sd_op(dag, cond.node, 0) cst = sd_op(dag, cond.node, 1);
        // Ok, now make sure that Add is (add (cttz X), C2) and Const is a constant.
        if is_const(dag, cst) && sd_vopc(dag, add) == ISD.ADD && sd_value_has_one_use(dag, add) && is_const(dag, sd_op(dag, add.node, 1)) {
            a0 := sd_op(dag, add.node, 0);
            if (sd_vopc(dag, a0) == ISD.CTTZ_ZERO_POISON || sd_vopc(dag, a0) == ISD.CTTZ) && sd_op(dag, a0.node, 0) == sd_op(dag, cond.node, 0) {
                // This should constant fold.
                diff := sd_get_node(dag, ISD.SUB, vt, cst, sd_op(dag, add.node, 1));
                cmov := sd_get_node(dag, X86ISD.CMOV, vt, diff, a0, xl_cc_const(dag, X86.COND_NE), cond);
                return sd_get_node(dag, ISD.ADD, vt, cmov, sd_op(dag, add.node, 1));
            }
        }
    }
    return SD_NULL;
}

// checkBoolTestAndOrSetCCCombine: (ok, CC0, CC1, Flags, isAnd)
xl_x86_check_bool_test_and_or_setcc :: (dag: *Sel_Dag, cond_in: SDValue) -> bool, s64, s64, SDValue, bool {
    cond := cond_in;
    if sd_vopc(dag, cond) == X86ISD.CMP {
        if !xl_is_null_constant(dag, sd_op(dag, cond.node, 1)) return false, 0, 0, SD_NULL, false;
        cond = sd_op(dag, cond.node, 0);
    }
    is_and := false;
    opc := sd_vopc(dag, cond);
    if opc == ISD.AND || opc == X86ISD.AND is_and = true;
    else if opc != ISD.OR && opc != X86ISD.OR return false, 0, 0, SD_NULL, false;
    setcc0 := sd_op(dag, cond.node, 0);
    setcc1 := sd_op(dag, cond.node, 1);
    // Make sure we have SETCC nodes, using the same flags value.
    if sd_vopc(dag, setcc0) != X86ISD.SETCC || sd_vopc(dag, setcc1) != X86ISD.SETCC || sd_op(dag, setcc0.node, 1) != sd_op(dag, setcc1.node, 1)
        return false, 0, 0, SD_NULL, false;
    cc0 := cast(s64) dag.n_aux[sd_op(dag, setcc0.node, 0).node];
    cc1 := cast(s64) dag.n_aux[sd_op(dag, setcc1.node, 0).node];
    return true, cc0, cc1, sd_op(dag, setcc0.node, 1), is_and;
}

// combineXorSubCTLZ: xor(ctlz_zero_poison(x), size-1) / sub(size-1, ctlz_zero_poison(x)) -> bsr(x)
xl_x86_combine_xor_sub_ctlz :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag; st := c.st;
    if xs_has(st, X86FLD_HasFastLZCNT) return SD_NULL;
    vt := sd_node_vt(dag, n, 0);
    if vt != .i8 && vt != .i16 && vt != .i32 && vt != .i64 return SD_NULL;
    n0 := sd_op(dag, n, 0); n1 := sd_op(dag, n, 1);
    if sd_vopc(dag, n0) != ISD.CTLZ_ZERO_POISON && sd_vopc(dag, n1) != ISD.CTLZ_ZERO_POISON return SD_NULL;
    op_ctlz: SDValue; op_size_tm1: SDValue;
    if sd_vopc(dag, n1) == ISD.CTLZ_ZERO_POISON { op_ctlz = n1; op_size_tm1 = n0; }
    else if sd_opc(dag, n) == ISD.SUB return SD_NULL;
    else { op_ctlz = n0; op_size_tm1 = n1; }
    if !sd_value_has_one_use(dag, op_ctlz) return SD_NULL;
    if sd_vopc(dag, op_size_tm1) != ISD.Constant return SD_NULL;
    if dag.n_aux[op_size_tm1.node] != cast(u64) (mvt_size_in_bits(sd_vt(dag, op_ctlz)) - 1) return SD_NULL;
    saved := dag.cur_order; dag.cur_order = dag.n_order[n]; defer dag.cur_order = saved;
    op_vt := vt;
    op := sd_op(dag, op_ctlz.node, 0);
    if vt == .i8 {
        // Zero extend to i32 since there is not an i8 bsr.
        op_vt = .i32;
        op = sd_get_node(dag, ISD.ZERO_EXTEND, op_vt, op);
    }
    bsr := sd_get_node_vts(dag, X86ISD.BSR, sd_get_vt_list(dag, op_vt, .i32), .[sd_get_undef(dag, op_vt), op]);
    r := SDValue.{bsr.node, 0};
    if vt == .i8 r = sd_get_node(dag, ISD.TRUNCATE, .i8, r);
    return r;
}

// combineXor (the ported part: combineXorSubCTLZ, foldXor1SetCC (xor (X86setcc cc, flags), 1) --> X86setcc !cc,
// the xor(trunc/zext(xor(x, c1)), c2) fold;
// foldVectorXorShiftIntoCmp, combineMaskBitOp, combineBitOpWith*, convertIntLogicToFPLogic before it and the rest
// after it are not ported)
xl_x86_combine_xor :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag;
    r := xl_x86_combine_xor_sub_ctlz(c, n);
    if !sd_is_null(r) return r;
    // (DCI.isBeforeLegalizeOps() returns here in LLVM)
    if !c.legal_operations return SD_NULL;
    lhs := sd_op(dag, n, 0);
    if xl_is_one_constant(dag, sd_op(dag, n, 1)) && sd_vopc(dag, lhs) == X86ISD.SETCC {
        // foldXor1SetCC
        ncc := xl_opposite_cc(cast(s64) dag.n_aux[sd_op(dag, lhs.node, 0).node]);
        return sd_get_node(dag, X86ISD.SETCC, sd_node_vt(dag, n, 0), xl_cc_const(dag, ncc), sd_op(dag, lhs.node, 1));
    }
    // (combineOrXorWithSETCC, foldXorTruncShiftIntoCmp: not ported; the GF2P8AFFINEQB and vXi1 folds need AVX-512 /
    // GFNI)
    // Fold xor(zext(xor(x,c1)),c2) -> xor(zext(x),xor(zext(c1),c2))
    // Fold xor(truncate(xor(x,c1)),c2) -> xor(truncate(x),xor(truncate(c1),c2))
    n0 := lhs; n1 := sd_op(dag, n, 1);
    vt := sd_node_vt(dag, n, 0);
    o0 := sd_vopc(dag, n0);
    if (o0 == ISD.TRUNCATE || o0 == ISD.ZERO_EXTEND) && sd_vopc(dag, sd_op(dag, n0.node, 0)) == dag.n_opc[n] {
        src := sd_op(dag, n0.node, 0);
        c001 := sd_op(dag, src.node, 1);
        if sd_vopc(dag, n1) == ISD.Constant && !sd_is_opaque(dag, n1.node) && sd_vopc(dag, c001) == ISD.Constant && !sd_is_opaque(dag, c001.node) {
            saved := dag.cur_order; dag.cur_order = dag.n_order[n]; defer dag.cur_order = saved;   // SDLoc(N)
            l := sd_get_zext_or_trunc(dag, sd_op(dag, src.node, 0), vt);
            r := sd_get_zext_or_trunc(dag, c001, vt);
            return sd_get_node(dag, ISD.XOR, vt, l, sd_get_node(dag, ISD.XOR, vt, r, n1));
        }
    }
    // (combineBMILogicOp: BMI; combineFneg: not ported here)
    return SD_NULL;
}

// DAGCombiner::reassociateOps for vector AND / OR / XOR with constant BUILD_VECTORs:
// (op (op x, c1), c2) -> (op x, (op c1, c2)) when the constants fold (same type, integer elements; constant
// operands through bitcasts are not folded)
xl_fold_const_build_vectors :: (dag: *Sel_Dag, opc: u32, vt: MVT, a: SDValue, b: SDValue) -> SDValue {
    if sd_vopc(dag, a) != ISD.BUILD_VECTOR || sd_vopc(dag, b) != ISD.BUILD_VECTOR || sd_vt(dag, a) != vt || sd_vt(dag, b) != vt return SD_NULL;
    evt := mvt_vector_element_type(vt);
    if !mvt_is_integer(evt) || mvt_size_in_bits(evt) > 64 return SD_NULL;
    ne := sd_nops(dag, a.node);
    elts := NewArray(ne, SDValue,, allocator = temp);
    for i: 0..cast(s64) ne - 1 {
        x := sd_op(dag, a.node, cast(u32) i); y := sd_op(dag, b.node, cast(u32) i);
        if !sd_is_plain_const(dag, x) || !sd_is_plain_const(dag, y) return SD_NULL;
        ok, r := sd_fold_int_binop(opc, dag.n_aux[x.node], dag.n_aux[y.node], cast(u32) mvt_size_in_bits(evt));
        if !ok return SD_NULL;
        elts[i] = sd_get_constant(dag, r, sd_vt(dag, x));
    }
    return sd_get_build_vector(dag, vt, elts);
}

xl_reassociate_vector_logic :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag;
    opc := sd_opc(dag, n);
    vt := sd_node_vt(dag, n, 0);
    if !mvt_is_vector(vt) return SD_NULL;
    n0 := sd_op(dag, n, 0); n1 := sd_op(dag, n, 1);
    for k: 0..1 {
        inner := ifx k == 0 then n0 else n1;
        c2 := ifx k == 0 then n1 else n0;
        // (and (and x, y), y) -> (and x, y), likewise for OR (idempotent)
        if sd_vopc(dag, inner) == opc && (opc == ISD.AND || opc == ISD.OR) && (sd_op(dag, inner.node, 0) == c2 || sd_op(dag, inner.node, 1) == c2)
            return inner;
        if sd_vopc(dag, inner) != opc || !sd_value_has_one_use(dag, inner) || sd_vopc(dag, c2) != ISD.BUILD_VECTOR continue;
        for j: 0..1 {
            c1 := sd_op(dag, inner.node, cast(u32) j);
            x := sd_op(dag, inner.node, cast(u32) (1 - j));
            folded := xl_fold_const_build_vectors(dag, opc, vt, c1, c2);
            if !sd_is_null(folded) return sd_get_node(dag, opc, vt, x, folded);
        }
    }
    return SD_NULL;
}

// promoteExtBeforeAdd (combineSext / combineZext): sext(add_nsw(x, C)) --> add(sext(x), C_sext) and
// zext(add_nuw(x, C)) --> add(zext(x), C_zext) when a user of the extension is an ADD or SHL (LEA / addressing
// potential). (willNotOverflowAdd beyond the nsw/nuw flags is not ported.)
xl_x86_promote_ext_before_add :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag;
    opc := sd_opc(dag, n);
    if opc != ISD.SIGN_EXTEND && opc != ISD.ZERO_EXTEND return SD_NULL;
    vt := sd_node_vt(dag, n, 0);
    if vt != .i64 return SD_NULL;
    add := sd_op(dag, n, 0);
    if sd_vopc(dag, add) != ISD.ADD return SD_NULL;
    sext := opc == ISD.SIGN_EXTEND;
    nsw := (dag.n_flags[add.node] & SDF_NSW) != 0;
    nuw := (dag.n_flags[add.node] & SDF_NUW) != 0;
    if (sext && !nsw) || (!sext && !nuw) return SD_NULL;
    add_op1 := sd_op(dag, add.node, 1);
    if sd_vopc(dag, add_op1) != ISD.Constant return SD_NULL;
    has_lea_potential := false;
    for sd_users(dag, n) { o := sd_opc(dag, it); if o == ISD.ADD || o == ISD.SHL { has_lea_potential = true; break; } }
    if !has_lea_potential return SD_NULL;
    add_c: u64 = ifx sext then cast,no_check(u64) sd_const_sext(dag, add_op1.node) else dag.n_aux[add_op1.node];
    new_ext := sd_get_node(dag, opc, vt, sd_op(dag, add.node, 0));
    new_const := sd_get_constant(dag, add_c, vt);
    flags: u32 = 0;
    if nsw flags |= SDF_NSW;
    if nuw flags |= SDF_NUW;
    return sd_get_node_flags(dag, ISD.ADD, vt, .[new_ext, new_const], flags);
}

// reassociationCanBreakAddressingModePattern (approximation: only the (add (add x, c1), c2) form matters; it is
// treated as breaking when c1+c2 no longer fits a 32-bit displacement while c1 does)
xl_reassoc_can_break_addressing :: (dag: *Sel_Dag, n0: SDValue, n1: SDValue) -> bool {
    if sd_vopc(dag, n0) != ISD.ADD return false;
    c1 := sd_op(dag, n0.node, 1);
    if !sd_is_plain_const(dag, c1) || !sd_is_plain_const(dag, n1) return false;
    a := sd_const_sext(dag, c1.node); b := sd_const_sext(dag, n1.node);
    fits :: (x: s64) -> bool { return x >= -0x8000_0000 && x <= 0x7FFF_FFFF; }
    return fits(a) && !fits(a + b);
}

// DAGCombiner::reassociateOpsCommutative / reassociateOps (scalar integers; TLI.isReassocProfitable = one use)
xl_reassociate_ops_commutative :: (c: *Xl_Combiner, opc: u32, n0: SDValue, n1: SDValue, flags: u32) -> SDValue {
    dag := c.dag;
    vt := sd_vt(dag, n0);
    if sd_vopc(dag, n0) != opc return SD_NULL;
    n00 := sd_op(dag, n0.node, 0); n01 := sd_op(dag, n0.node, 1);
    // isConstantIntBuildVectorOrConstantInt: a GlobalAddress that supports offset folding counts as a constant
    if sd_vopc(dag, n01) == ISD.Constant || sd_is_foldable_global_address(dag, n01) {
        new_flags: u32 = 0;
        if opc == ISD.ADD && (dag.n_flags[n0.node] & SDF_NUW) && (flags & SDF_NUW) new_flags |= SDF_NUW;
        if sd_vopc(dag, n1) == ISD.Constant || sd_is_foldable_global_address(dag, n1) {
            // Reassociate: (op (op x, c1), c2) -> (op x, (op c1, c2))
            k := xl_fold_const_arith(dag, opc, vt, n01, n1);
            if !sd_is_null(k) {
                if (flags & SDF_DISJOINT) && (dag.n_flags[n0.node] & SDF_DISJOINT) new_flags |= SDF_DISJOINT;
                return sd_get_node_flags(dag, opc, vt, .[n00, k], new_flags);
            }
            return SD_NULL;
        }
        if sd_value_has_one_use(dag, n0) {
            // Reassociate: (op (op x, c1), y) -> (op (op x, y), c1) iff (op x, c1) has one use
            inner := sd_get_node_flags(dag, opc, vt, .[n00, n1], new_flags);
            return sd_get_node_flags(dag, opc, vt, .[inner, n01], new_flags);
        }
    }
    // Check for repeated operand logic simplifications.
    if opc == ISD.AND || opc == ISD.OR { if n1 == n00 || n1 == n01 return n0; }
    if opc == ISD.XOR {
        if n1 == n00 return n01;
        if n1 == n01 return n00;
    }
    if sd_value_has_one_use(dag, n0) {
        vl := sd_get_vt_list(dag, vt);
        if n1 != n01 {
            // Reassociate if (op N00, N1) already exist
            ne := sd_get_node_if_exists(dag, opc, vl, .[n00, n1]);
            if ne != SD_NULL_NODE && sd_get_node_if_exists(dag, opc, vl, .[SDValue.{ne, 0}, n01]) == SD_NULL_NODE
                return sd_get_node(dag, opc, vt, .{ne, 0}, n01);
        }
        if n1 != n00 {
            // Reassociate if (op N01, N1) already exist
            ne := sd_get_node_if_exists(dag, opc, vl, .[n01, n1]);
            if ne != SD_NULL_NODE && sd_get_node_if_exists(dag, opc, vl, .[SDValue.{ne, 0}, n00]) == SD_NULL_NODE
                return sd_get_node(dag, opc, vt, .{ne, 0}, n00);
        }
    }
    return SD_NULL;
}
xl_reassociate_ops :: (c: *Xl_Combiner, opc: u32, n0: SDValue, n1: SDValue, flags: u32) -> SDValue {
    // Floating-point reassociation is not allowed without loose FP math (integers only here).
    r := xl_reassociate_ops_commutative(c, opc, n0, n1, flags);
    if !sd_is_null(r) return r;
    return xl_reassociate_ops_commutative(c, opc, n1, n0, flags);
}

// DAGCombiner::combineSelectToPseudoMinMax / combineSelectCCToPseudoMinMax: x olt y ? x : y -> pseudo_fmin and
// x ogt y ? x : y -> pseudo_fmax (the last fold of visitSELECT / visitVSELECT; the earlier select folds are not
// ported). isKnownNeverLogicalZero: only non-zero FP constants.
xl_combine_select_to_pseudo_min_max :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag;
    cond := sd_op(dag, n, 0);
    lhs := sd_op(dag, n, 1); rhs := sd_op(dag, n, 2);
    vt := sd_vt(dag, lhs);
    if !mvt_is_floating_point(mvt_scalar_type(vt)) return SD_NULL;
    if sd_vopc(dag, cond) != ISD.SETCC return SD_NULL;
    cc := sd_cond_code(dag, sd_op(dag, cond.node, 2));
    op0 := sd_op(dag, cond.node, 0); op1 := sd_op(dag, cond.node, 1);
    // Check for x CC y ? x : y.
    if lhs != op0 || rhs != op1 {
        if lhs != op1 || rhs != op0 return SD_NULL;
        // Convert x CC y ? y : x to x inv(CC) y ? x : y.
        cc = xl_setcc_inverse(cc, vt);
        t := lhs; lhs = rhs; rhs = t;
    }
    // Convert x CC y ? x : y to y swap(inv(CC)) x ? y : x to convert an unordered into an ordered comparison.
    if ((cc >> 3) & 3) == 1 {
        cc = sd_cc_swapped(xl_setcc_inverse(cc, vt));
        t := lhs; lhs = rhs; rhs = t;
    }
    never_zero :: (dag: *Sel_Dag, v: SDValue) -> bool {
        ok, b := xl_fp_constant_bits(dag, v);
        return ok && (b << 1) != 0;
    }
    nsz := (dag.n_flags[n] & SDF_NSZ) != 0;
    opcode: u32 = 0;
    if cc == {
      case ISD.SETOLE;
        // Converting this to a min would handle comparisons between positive and negative zero incorrectly.
        if nsz || never_zero(dag, lhs) || never_zero(dag, rhs) opcode = ISD.PSEUDO_FMIN;
      case ISD.SETLE;
        t := lhs; lhs = rhs; rhs = t;
        opcode = ISD.PSEUDO_FMIN;
      case ISD.SETOLT; #through; case ISD.SETLT;
        opcode = ISD.PSEUDO_FMIN;
      case ISD.SETOGE;
        if nsz || never_zero(dag, lhs) || never_zero(dag, rhs) opcode = ISD.PSEUDO_FMAX;
      case ISD.SETGE;
        t := lhs; lhs = rhs; rhs = t;
        opcode = ISD.PSEUDO_FMAX;
      case ISD.SETOGT; #through; case ISD.SETGT;
        opcode = ISD.PSEUDO_FMAX;
    }
    if opcode == 0 return SD_NULL;
    if !xl_is_operation_legal_or_custom(c.st, opcode, vt) return SD_NULL;
    return sd_get_node_flags(dag, opcode, vt, .[lhs, rhs], dag.n_flags[n]);
}
