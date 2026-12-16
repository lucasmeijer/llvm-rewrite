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
        case ISD.UINT_TO_FP; return xl_x86_combine_uint_to_fp(c, n);
    }
    return SD_NULL;
}

// DCI.isBeforeLegalize()
xl_cmb_is_before_legalize :: (c: *Xl_Combiner) -> bool { return c.level == .BeforeLegalizeTypes; }

// combineUIntToFP (the scalar part): Since UINT_TO_FP is legal (it's marked custom), dag combiner won't optimize
// it to a SINT_TO_FP when the sign bit is known zero. Perform the optimization here.
xl_x86_combine_uint_to_fp :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag;
    op0 := sd_op(dag, n, 0);
    vt := sd_node_vt(dag, n, 0);
    if mvt_is_vector(vt) || mvt_is_vector(sd_vt(dag, op0)) return SD_NULL;   // (the vector cases: not ported)
    if (dag.n_flags[n] & SDF_NONNEG) || sd_sign_bit_is_zero(dag, op0)
        return sd_get_node(dag, ISD.SINT_TO_FP, vt, op0);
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
    // (the UADDO_CARRY folds: not ported)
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

// DAGCombiner::visitADD (the ported folds: visitADDLike's commutative part)
xl_visit_add :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag;
    n0 := sd_op(dag, n, 0); n1 := sd_op(dag, n, 1);
    vt := sd_node_vt(dag, n, 0);
    if mvt_is_vector(vt) || !mvt_is_integer(vt) || mvt_size_in_bits(vt) > 64 return SD_NULL;
    r := xl_visit_add_like_commutative(c, n0, n1, n);
    if !sd_is_null(r) return r;
    return xl_visit_add_like_commutative(c, n1, n0, n);
}

// DAG.FoldConstantArithmetic(Opc, VT, {A, B}) for two plain scalar integer constants (SD_NULL otherwise)
xl_fold_const_arith :: (dag: *Sel_Dag, opc: u32, vt: MVT, a: SDValue, b: SDValue) -> SDValue {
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
    return SD_NULL;
}
