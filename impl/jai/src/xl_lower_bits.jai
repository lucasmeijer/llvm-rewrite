// Bit-manipulation lowering for scalar integers on x86-64 without LZCNT / BMI / POPCNT / MOVBE / GFNI:
//   X86TargetLowering: LowerCTLZ, LowerCTTZ, LowerABS, LowerCTPOP (scalar special cases)   (X86ISelLowering.cpp)
//   SelectionDAGLegalize::ExpandNode / PromoteNode cases: CTPOP (TargetLowering::expandCTPOP), BSWAP i16
//   (expandBSWAP: rotate by 8), ABS i8 (expandABS), [SU]MIN/[SU]MAX (expandIntMINMAX), CTTZ/CTLZ/CTPOP promotion
//   (LegalizeDAG.cpp, TargetLowering.cpp).
// Unported cases fail loudly in the legalizer.

xl_cmov :: (dag: *Sel_Dag, vt: MVT, f: SDValue, t: SDValue, cc: s64, flags: SDValue) -> SDValue {
    return sd_get_node(dag, X86ISD.CMOV, vt, f, t, xl_cc_const(dag, cc), flags);
}

// LowerCTLZ (scalar; no BitScanPassThrough on generic x86-64)
xl_lower_ctlz :: (dag: *Sel_Dag, st: *X86_Lowering, op: SDValue) -> SDValue {
    n := op.node;
    opc := sd_opc(dag, n);
    vt := sd_node_vt(dag, n, 0);
    if mvt_is_vector(vt) xl_fatal("unsupported: vector CTLZ");
    op_vt := vt;
    bits := cast(u64) mvt_size_in_bits(vt);
    x := sd_op(dag, n, 0);
    if vt == .i8 { op_vt = .i32; x = sd_get_node(dag, ISD.ZERO_EXTEND, op_vt, x); }
    pass_thru := sd_get_undef(dag, op_vt);
    r := sd_get_node_vts(dag, X86ISD.BSR, sd_get_vt_list(dag, op_vt, .i32), .[pass_thru, x]);
    if opc == ISD.CTLZ r = xl_cmov(dag, op_vt, r, sd_get_constant(dag, bits + bits - 1, op_vt), X86.COND_E, .{ r.node, 1 });
    r = sd_get_node(dag, ISD.XOR, op_vt, r, sd_get_constant(dag, bits - 1, op_vt));
    if vt == .i8 r = sd_get_node(dag, ISD.TRUNCATE, .i8, r);
    return r;
}

// LowerCTTZ (scalar CTTZ; isKnownNeverZero is approximated by "is a non-zero constant")
xl_lower_cttz :: (dag: *Sel_Dag, st: *X86_Lowering, op: SDValue) -> SDValue {
    n := op.node;
    vt := sd_node_vt(dag, n, 0);
    if mvt_is_vector(vt) xl_fatal("unsupported: vector CTTZ");
    bits := cast(u64) mvt_size_in_bits(vt);
    n0 := sd_op(dag, n, 0);
    non_zero_src := sd_is_known_never_zero(dag, n0);
    // Check if we can safely pass a result though BSF for zero sources (Subtarget.hasBitScanPassThrough: 64-bit).
    pass_thru := sd_get_undef(dag, vt);
    if !non_zero_src && st_is64Bit(st) pass_thru = sd_get_constant(dag, bits, vt);
    // Issue a bsf (scan bits forward) which also sets EFLAGS.
    r := sd_get_node_vts(dag, X86ISD.BSF, sd_get_vt_list(dag, vt, .i32), .[pass_thru, n0]);
    // Skip CMOV if src is never zero or we're using a pass through value.
    if non_zero_src || !xl_is_undef(dag, pass_thru) return r;
    // If src is zero (i.e. bsf sets ZF), returns NumBits.
    return xl_cmov(dag, vt, r, sd_get_constant(dag, bits, vt), X86.COND_E, .{ r.node, 1 });
}

// LowerABS (i16/i32/i64: NEG + CMOV; others expand)
xl_lower_abs :: (dag: *Sel_Dag, st: *X86_Lowering, op: SDValue) -> SDValue {
    n := op.node;
    vt := sd_node_vt(dag, n, 0);
    if vt == .i16 || vt == .i32 || vt == .i64 {
        n0 := sd_op(dag, n, 0);
        neg := sd_get_node_vts(dag, X86ISD.SUB, sd_get_vt_list(dag, vt, .i32), .[sd_get_constant(dag, 0, vt), n0]);
        return xl_cmov(dag, vt, n0, neg, X86.COND_NS, .{ neg.node, 1 });
    }
    return SD_NULL;
}

// LowerCTPOP, scalar. Known bits are not computed on the DAG yet: only constants are recognised (Known.isConstant);
// otherwise every bit counts as active, which picks the same path LLVM takes for unknown inputs.
xl_lower_ctpop :: (dag: *Sel_Dag, st: *X86_Lowering, op: SDValue) -> SDValue {
    n := op.node;
    vt := sd_node_vt(dag, n, 0);
    if mvt_is_vector(vt) xl_fatal("unsupported: vector CTPOP");
    x := sd_op(dag, n, 0);
    if sd_vopc(dag, x) == ISD.Constant {
        v := sd_const_zext(dag, x.node); c: u64 = 0;
        while v { c += v & 1; v >>= 1; }
        if mvt_size_in_bits(vt) > 64 xl_fatal("unsupported: CTPOP of a wide constant");
        return sd_get_constant(dag, c, vt);
    }
    active := mvt_size_in_bits(vt);
    if active <= 8 {
        // i8 CTPOP - with efficient i32 MUL, then attempt multiply-mask-multiply.
        mask11 := sd_get_constant(dag, 0x11111111, .i32);
        y := sd_get_zext_or_trunc(dag, x, .i32);
        y = sd_get_node(dag, ISD.MUL, .i32, y, sd_get_constant(dag, 0x08040201, .i32));
        y = sd_get_node(dag, ISD.SRL, .i32, y, sd_get_constant(dag, 3, xl_shift_amount_ty(.i32)));
        y = sd_get_node(dag, ISD.AND, .i32, y, mask11);
        y = sd_get_node(dag, ISD.MUL, .i32, y, mask11);
        y = sd_get_node(dag, ISD.SRL, .i32, y, sd_get_constant(dag, 28, xl_shift_amount_ty(.i32)));
        return sd_get_zext_or_trunc(dag, y, vt);
    }
    return SD_NULL;   // fallback to generic expansion
}

xl_splat_byte :: (b: u64, bits: u32) -> u64 {
    r: u64 = 0; k: u32 = 0;
    while k < bits && k < 64 { r |= b << k; k += 8; }
    return r;
}

// TargetLowering::expandCTPOP (scalar)
xl_expand_ctpop :: (dag: *Sel_Dag, st: *X86_Lowering, n: u32) -> SDValue {
    vt := sd_node_vt(dag, n, 0);
    len := mvt_size_in_bits(vt);
    if len > 64 || len % 8 != 0 return SD_NULL;
    shvt := xl_shift_amount_ty(vt);
    x := sd_op(dag, n, 0);
    m55 := sd_get_constant(dag, xl_splat_byte(0x55, len), vt);
    m33 := sd_get_constant(dag, xl_splat_byte(0x33, len), vt);
    m0f := sd_get_constant(dag, xl_splat_byte(0x0F, len), vt);
    x = sd_get_node(dag, ISD.SUB, vt, x, sd_get_node(dag, ISD.AND, vt, sd_get_node(dag, ISD.SRL, vt, x, sd_get_constant(dag, 1, shvt)), m55));
    x = sd_get_node(dag, ISD.ADD, vt, sd_get_node(dag, ISD.AND, vt, x, m33),
                    sd_get_node(dag, ISD.AND, vt, sd_get_node(dag, ISD.SRL, vt, x, sd_get_constant(dag, 2, shvt)), m33));
    x = sd_get_node(dag, ISD.AND, vt, sd_get_node(dag, ISD.ADD, vt, x, sd_get_node(dag, ISD.SRL, vt, x, sd_get_constant(dag, 4, shvt))), m0f);
    if len <= 8 return x;
    if len == 16
        return sd_get_node(dag, ISD.AND, vt, sd_get_node(dag, ISD.ADD, vt, x, sd_get_node(dag, ISD.SRL, vt, x, sd_get_constant(dag, 8, shvt))),
                           sd_get_constant(dag, 0xFF, vt));
    // MUL is legal for i32/i64
    v := sd_get_node(dag, ISD.MUL, vt, x, sd_get_constant(dag, xl_splat_byte(0x01, len), vt));
    return sd_get_node(dag, ISD.SRL, vt, v, sd_get_constant(dag, len - 8, shvt));
}

// TargetLowering::expandIntMINMAX: (A cc B) ? A : B
xl_expand_int_minmax :: (dag: *Sel_Dag, st: *X86_Lowering, n: u32) -> SDValue {
    opc := sd_opc(dag, n);
    vt := sd_node_vt(dag, n, 0);
    if mvt_is_vector(vt) return xl_expand_vector_int_minmax(dag, st, n);   // xl_vecreduce.jai
    a := sd_op(dag, n, 0); b := sd_op(dag, n, 1);
    cc: u32;
    if opc == {
        case ISD.SMAX; cc = ISD.SETGT; case ISD.SMIN; cc = ISD.SETLT;
        case ISD.UMAX; cc = ISD.SETUGT; case ISD.UMIN; cc = ISD.SETULT;
    }
    // (expandIntMINMAX's USUBSAT / existing-SETCC / umin(x,1) special cases need legal USUBSAT or a matching
    // SETCC user: neither applies to scalar x86 at -O0)
    c := sd_get_setcc(dag, xl_setcc_result_type(st, vt), a, b, cc);
    return sd_get_node(dag, ISD.SELECT, vt, c, a, b);
}

// TargetLowering::expandABS (scalar, no legal SMAX/UMIN/SUB tricks beyond the default)
xl_expand_abs :: (dag: *Sel_Dag, st: *X86_Lowering, n: u32) -> SDValue {
    vt := sd_node_vt(dag, n, 0);
    x := sd_op(dag, n, 0);
    // If expanding ABS_MIN_POISON, fall back to ABS if the target supports it.
    if sd_opc(dag, n) == ISD.ABS_MIN_POISON && xl_is_operation_legal_or_custom(st, ISD.ABS, vt) return sd_get_node(dag, ISD.ABS, vt, x);
    if mvt_is_vector(vt) xl_fatal("unsupported: vector ABS expansion");
    // (SMAX / UMIN are not legal for x86 scalars)
    x = sd_get_node(dag, ISD.FREEZE, vt, x);
    // abs(x) -> Y = sra (X, size(X)-1); sub (xor (X, Y), Y)
    shift := sd_get_node(dag, ISD.SRA, vt, x, sd_get_constant(dag, mvt_size_in_bits(vt) - 1, xl_shift_amount_ty(vt)));
    xr := sd_get_node(dag, ISD.XOR, vt, x, shift);
    return sd_get_node(dag, ISD.SUB, vt, xr, shift);
}

// TargetLowering::expandBITREVERSE (power-of-two sizes >= 8: BSWAP, then swap nibbles, pairs, bits)
xl_expand_bitreverse :: (dag: *Sel_Dag, st: *X86_Lowering, n: u32) -> SDValue {
    vt := sd_node_vt(dag, n, 0);
    sz := mvt_size_in_bits(vt);
    if mvt_is_vector(vt) || sz > 64 || sz < 8 || (sz & (sz - 1)) != 0 xl_fatal(tprint("unsupported: BITREVERSE of %", mvt_name(vt)));
    shvt := xl_shift_amount_ty(vt);
    x := sd_op(dag, n, 0);
    t := ifx sz > 8 then sd_get_node(dag, ISD.BSWAP, vt, x) else x;
    swap :: (dag: *Sel_Dag, vt: MVT, shvt: MVT, t: SDValue, amt: u64, mask: u64) -> SDValue {
        m := sd_get_constant(dag, mask, vt);
        a := sd_get_node(dag, ISD.AND, vt, sd_get_node(dag, ISD.SRL, vt, t, sd_get_constant(dag, amt, shvt)), m);
        b := sd_get_node(dag, ISD.SHL, vt, sd_get_node(dag, ISD.AND, vt, t, m), sd_get_constant(dag, amt, shvt));
        return sd_get_node(dag, ISD.OR, vt, a, b);
    }
    t = swap(dag, vt, shvt, t, 4, xl_splat_byte(0x0F, sz));
    t = swap(dag, vt, shvt, t, 2, xl_splat_byte(0x33, sz));
    t = swap(dag, vt, shvt, t, 1, xl_splat_byte(0x55, sz));
    return t;
}

// TargetLowering::expandCMP (scalar; ZeroOrOne booleans): sext/trunc(sub(a > b, a < b))
xl_expand_cmp :: (dag: *Sel_Dag, st: *X86_Lowering, n: u32) -> SDValue {
    opc := sd_opc(dag, n);
    a := sd_op(dag, n, 0); b := sd_op(dag, n, 1);
    vt := sd_vt(dag, a);
    res_vt := sd_node_vt(dag, n, 0);
    if mvt_is_vector(vt) xl_fatal("unsupported: vector SCMP/UCMP");
    bool_vt := xl_setcc_result_type(st, vt);
    lt := sd_get_setcc(dag, bool_vt, a, b, ifx opc == ISD.UCMP then cast(u32) ISD.SETULT else ISD.SETLT);
    gt := sd_get_setcc(dag, bool_vt, a, b, ifx opc == ISD.UCMP then cast(u32) ISD.SETUGT else ISD.SETGT);
    return sd_get_sext_or_trunc(dag, sd_get_node(dag, ISD.SUB, bool_vt, gt, lt), res_vt);
}

// LowerFunnelShift, scalar: i8 with a variable amount through an i32 double-width shift; i16 -> X86ISD::FSHL/FSHR
// with the amount taken modulo 16; i32/i64 stay (SHLD/SHRD) unless SHLD is slow (then expand)
xl_lower_funnel_shift :: (dag: *Sel_Dag, st: *X86_Lowering, op: SDValue) -> SDValue {
    n := op.node;
    vt := sd_node_vt(dag, n, 0);
    if mvt_is_vector(vt) xl_fatal("unsupported: vector funnel shifts");
    is_fshr := sd_opc(dag, n) == ISD.FSHR;
    op0 := sd_op(dag, n, 0); op1 := sd_op(dag, n, 1); amt := sd_op(dag, n, 2);
    bits := cast(u64) mvt_size_in_bits(vt);
    opt_size := fn_has_fn_attr(mfn.ir_func, .OptimizeForSize) || fn_has_fn_attr(mfn.ir_func, .MinSize);
    expand := !opt_size && st_isSHLDSlow(st);
    avt := sd_vt(dag, amt);
    if (vt == .i8 || (expand && vt == .i16)) && sd_vopc(dag, amt) != ISD.Constant {
        mask := sd_get_constant(dag, bits - 1, avt);
        hi := sd_get_constant(dag, bits, avt);
        a := sd_get_any_ext_or_trunc(dag, op0, .i32);
        b := sd_get_zext_or_trunc(dag, op1, .i32);
        amt = sd_get_node(dag, ISD.AND, avt, amt, mask);
        r := sd_get_node(dag, ISD.OR, .i32, sd_get_node(dag, ISD.SHL, .i32, a, hi), b);
        if is_fshr r = sd_get_node(dag, ISD.SRL, .i32, r, amt);
        else r = sd_get_node(dag, ISD.SRL, .i32, sd_get_node(dag, ISD.SHL, .i32, r, amt), hi);
        return sd_get_zext_or_trunc(dag, r, vt);
    }
    if vt == .i8 || expand return SD_NULL;
    if vt == .i16 {
        amt = sd_get_node(dag, ISD.AND, avt, amt, sd_get_constant(dag, 15, avt));
        return sd_get_node(dag, ifx is_fshr then cast(u32) X86ISD.FSHR else X86ISD.FSHL, vt, op0, op1, amt);
    }
    return op;
}

// TargetLowering::expandFunnelShift (scalar, power-of-two widths)
xl_expand_funnel_shift :: (dag: *Sel_Dag, st: *X86_Lowering, n: u32) -> SDValue {
    vt := sd_node_vt(dag, n, 0);
    is_fshl := sd_opc(dag, n) == ISD.FSHL;
    x := sd_op(dag, n, 0); y := sd_op(dag, n, 1); z := sd_op(dag, n, 2);
    bw := cast(u64) mvt_size_in_bits(vt);
    shvt := sd_vt(dag, z);
    sh_x, sh_y: SDValue;
    if sd_vopc(dag, z) == ISD.Constant && (sd_const_zext(dag, z.node) % bw) != 0 {
        // fshl: X << C | Y >> (BW - C);  fshr: X << (BW - C) | Y >> C
        c := sd_const_zext(dag, z.node) % bw;
        inv := bw - c;
        sh_x = sd_get_node(dag, ISD.SHL, vt, x, sd_get_constant(dag, ifx is_fshl then c else inv, shvt));
        sh_y = sd_get_node(dag, ISD.SRL, vt, y, sd_get_constant(dag, ifx is_fshl then inv else c, shvt));
    } else {
        if (bw & (bw - 1)) != 0 xl_fatal("unsupported: funnel shift of a non-power-of-two width");
        mask := sd_get_constant(dag, bw - 1, shvt);
        sh_amt := sd_get_node(dag, ISD.AND, shvt, z, mask);
        inv := sd_get_node(dag, ISD.AND, shvt, sd_get_not(dag, z, shvt), mask);
        one := sd_get_constant(dag, 1, shvt);
        if is_fshl {
            sh_x = sd_get_node(dag, ISD.SHL, vt, x, sh_amt);
            sh_y = sd_get_node(dag, ISD.SRL, vt, sd_get_node(dag, ISD.SRL, vt, y, one), inv);
        } else {
            sh_x = sd_get_node(dag, ISD.SHL, vt, sd_get_node(dag, ISD.SHL, vt, x, one), inv);
            sh_y = sd_get_node(dag, ISD.SRL, vt, y, sh_amt);
        }
    }
    tmp: [2] SDValue; tmp[0] = sh_x; tmp[1] = sh_y;
    return sd_get_node_flags(dag, ISD.OR, vt, tmp, SDF_DISJOINT);
}

// LowerADDSAT_SUBSAT, scalar SSUBSAT (the only scalar Custom one): ssubo, then saturate by the sign of the result
xl_lower_ssubsat :: (dag: *Sel_Dag, st: *X86_Lowering, op: SDValue) -> SDValue {
    n := op.node;
    vt := sd_node_vt(dag, n, 0);
    if mvt_is_vector(vt) xl_fatal("unsupported: vector saturating arithmetic");
    bits := mvt_size_in_bits(vt);
    bool_vt := xl_setcc_result_type(st, vt);
    r := sd_get_node_vts(dag, ISD.SSUBO, sd_get_vt_list(dag, vt, bool_vt), .[sd_op(dag, n, 0), sd_op(dag, n, 1)]);
    sum := SDValue.{ r.node, 0 }; ovf := SDValue.{ r.node, 1 };
    min := sd_get_constant(dag, (cast(u64) 1) << (bits - 1), vt);
    max := sd_get_constant(dag, ((cast(u64) 1) << (bits - 1)) - 1, vt);
    neg := sd_get_setcc(dag, bool_vt, sum, sd_get_constant(dag, 0, vt), ISD.SETLT);
    sat := sd_get_node(dag, ISD.SELECT, vt, neg, max, min);
    return sd_get_node(dag, ISD.SELECT, vt, ovf, sat, sum);
}

// TargetLowering::expandAddSubSat (scalar, no legal min/max): the overflow op, then select the saturated value
xl_expand_add_sub_sat :: (dag: *Sel_Dag, st: *X86_Lowering, n: u32) -> SDValue {
    opc := sd_opc(dag, n);
    vt := sd_node_vt(dag, n, 0);
    if mvt_is_vector(vt) xl_fatal("unsupported: vector saturating arithmetic");
    bits := mvt_size_in_bits(vt);
    ov: u32;
    if opc == {
        case ISD.SADDSAT; ov = ISD.SADDO; case ISD.UADDSAT; ov = ISD.UADDO;
        case ISD.SSUBSAT; ov = ISD.SSUBO; case ISD.USUBSAT; ov = ISD.USUBO;
    }
    bool_vt := xl_setcc_result_type(st, vt);
    r := sd_get_node_vts(dag, ov, sd_get_vt_list(dag, vt, bool_vt), .[sd_op(dag, n, 0), sd_op(dag, n, 1)]);
    sum := SDValue.{ r.node, 0 }; ovf := SDValue.{ r.node, 1 };
    if opc == ISD.UADDSAT return sd_get_node(dag, ISD.SELECT, vt, ovf, sd_get_all_ones_constant(dag, vt), sum);
    if opc == ISD.USUBSAT return sd_get_node(dag, ISD.SELECT, vt, ovf, sd_get_constant(dag, 0, vt), sum);
    sat_min := sd_get_constant(dag, (cast(u64) 1) << (bits - 1), vt);
    shift := sd_get_node(dag, ISD.SRA, vt, sum, sd_get_constant(dag, bits - 1, xl_shift_amount_ty(vt)));
    return sd_get_node(dag, ISD.SELECT, vt, ovf, sd_get_node(dag, ISD.XOR, vt, shift, sat_min), sum);
}

// ExpandNode cases owned by this file (SD_NULL = not handled here)
xl_expand_node_bits :: (dag: *Sel_Dag, st: *X86_Lowering, n: u32) -> SDValue {
    opc := sd_opc(dag, n);
    vt := sd_node_vt(dag, n, 0);
    if mvt_is_vector(vt) && (opc == ISD.BITREVERSE || opc == ISD.BSWAP) return xl_expand_vector_bits(dag, st, n);   // xl_vector_i8i16.jai
    if opc == ISD.CTTZ_ELTS || opc == ISD.CTTZ_ELTS_ZERO_POISON return xl_expand_cttz_elts(dag, st, n);   // xl_vecreduce.jai
    if opc >= ISD.VECREDUCE_ADD && opc <= ISD.VECREDUCE_UMIN return xl_expand_vecreduce(dag, st, n);
    if opc == {
      case ISD.CTPOP; return xl_expand_ctpop(dag, st, n);
      case ISD.BITREVERSE; return xl_expand_bitreverse(dag, st, n);
      case ISD.SCMP; #through; case ISD.UCMP; return xl_expand_cmp(dag, st, n);
      case ISD.FSHL; #through; case ISD.FSHR; return xl_expand_funnel_shift(dag, st, n);
      case ISD.SADDSAT; #through; case ISD.UADDSAT; #through; case ISD.SSUBSAT; #through; case ISD.USUBSAT;
        return xl_expand_add_sub_sat(dag, st, n);
      case ISD.BSWAP;
        if vt == .i16 return sd_get_node(dag, ISD.ROTL, vt, sd_op(dag, n, 0), sd_get_constant(dag, 8, xl_shift_amount_ty(vt)));
      case ISD.SMIN; #through; case ISD.SMAX; #through; case ISD.UMIN; #through; case ISD.UMAX;
        return xl_expand_int_minmax(dag, st, n);
      case ISD.ABS; #through;
      case ISD.ABS_MIN_POISON;
        return xl_expand_abs(dag, st, n);
    }
    return SD_NULL;
}

// PromoteNode cases owned by this file: CTTZ/CTTZ_ZERO_POISON/CTLZ/CTPOP to i32 (setOperationPromotedToType)
xl_promote_node_bits :: (dag: *Sel_Dag, st: *X86_Lowering, n: u32) -> SDValue {
    opc := sd_opc(dag, n);
    ovt := sd_node_vt(dag, n, 0);
    if opc != ISD.CTTZ && opc != ISD.CTTZ_ZERO_POISON && opc != ISD.CTLZ && opc != ISD.CTLZ_ZERO_POISON && opc != ISD.CTPOP return SD_NULL;
    nvt := MVT.i32;
    x: SDValue;
    if opc == ISD.CTTZ || opc == ISD.CTTZ_ZERO_POISON x = sd_get_node(dag, ISD.ANY_EXTEND, nvt, sd_op(dag, n, 0));
    else x = sd_get_node(dag, ISD.ZERO_EXTEND, nvt, sd_op(dag, n, 0));
    new_opc := opc;
    if opc == ISD.CTTZ {
        // The count is the same in the promoted type except if the original value was zero: set the bit just off
        // the top of the original type.
        x = sd_get_node(dag, ISD.OR, nvt, x, sd_get_constant(dag, (cast(u64) 1) << mvt_size_in_bits(ovt), nvt));
        new_opc = ISD.CTTZ_ZERO_POISON;
    }
    r := sd_get_node(dag, new_opc, nvt, x);
    if new_opc == ISD.CTLZ || new_opc == ISD.CTLZ_ZERO_POISON
        r = sd_get_node(dag, ISD.SUB, nvt, r, sd_get_constant(dag, mvt_size_in_bits(nvt) - mvt_size_in_bits(ovt), nvt));
    return sd_get_node(dag, ISD.TRUNCATE, ovt, r);
}
