// SelectionDAG::isGuaranteedNotToBeUndefOrPoison and SelectionDAG::canCreateUndefOrPoison (with demanded
// elements), and X86's target-node hooks for both.
// Ported from llvm/lib/CodeGen/SelectionDAG/SelectionDAG.cpp (isGuaranteedNotToBeUndefOrPoison,
// canCreateUndefOrPoison, the shift-amount range test of getValidMaximumShiftAmount),
// llvm/lib/CodeGen/SelectionDAG/TargetLowering.cpp (the default target-node hooks),
// llvm/lib/Analysis/VectorUtils.cpp (getShuffleDemandedElts) and llvm/lib/Target/X86/X86ISelLowering.cpp
// (isGuaranteedNotToBeUndefOrPoisonForTargetNode, canCreateUndefOrPoisonForTargetNode).
//
// Demanded elements are a u64 mask (vectors of up to 64 elements; wider vectors demand everything and give the
// conservative answer). Not ported: the target intrinsic cases of canCreateUndefOrPoisonForTargetNode (AVX-512
// vpermi2var, pmadd) answer "can create", which is conservative.

SD_POISON_ONLY :: 1;
SD_UNDEF_ONLY :: 2;
SD_UNDEF_OR_POISON :: 3;
sd_includes_poison :: inline (kind: s64) -> bool { return (kind & SD_POISON_ONLY) != 0; }
sd_includes_undef :: inline (kind: s64) -> bool { return (kind & SD_UNDEF_ONLY) != 0; }
SD_POISON_MAX_DEPTH :: 6;   // SelectionDAG::MaxRecursionDepth

// getDemandAllEltsMask
sd_demand_all_elts :: (dag: *Sel_Dag, v: SDValue) -> u64 {
    vt := sd_vt(dag, v);
    if !mvt_is_vector(vt) return 1;
    ne := cast(s64) mvt_vector_num_elements(vt);
    if ne >= 64 return 0xFFFF_FFFF_FFFF_FFFF;
    return ((cast(u64) 1) << cast(u64) ne) - 1;
}

sd_has_poison_generating_flags :: (dag: *Sel_Dag, n: u32) -> bool {
    return (dag.n_flags[n] & (SDF_NUW | SDF_NSW | SDF_EXACT | SDF_DISJOINT | SDF_NONNEG | SDF_NNAN | SDF_NINF | SDF_SAMESIGN | SDF_INBOUNDS)) != 0;
}

// getShuffleDemandedElts: (ok, lhs, rhs)
sd_shuffle_demanded_elts :: (width: s64, mask: [] s32, demanded: u64, allow_undef_elts: bool) -> bool, u64, u64 {
    lhs: u64 = 0; rhs: u64 = 0;
    // Early out if we don't demand any elements.
    if demanded == 0 return true, 0, 0;
    // Simple case of a shuffle with zeroinitializer.
    all_zero := true; for mask if it != 0 { all_zero = false; break; }
    if all_zero return true, 1, 0;
    for m, i: mask {
        if i >= 64 || !(demanded & ((cast(u64) 1) << cast(u64) i)) || (allow_undef_elts && m < 0) continue;
        // For undef elements, we don't know anything about the common state of the shuffle result.
        if m < 0 return false, 0, 0;
        if m < width { if m < 64 lhs |= (cast(u64) 1) << cast(u64) m; }
        else { r := m - cast(s32) width; if r < 64 rhs |= (cast(u64) 1) << cast(u64) r; }
    }
    return true, lhs, rhs;
}

// isGuaranteedNotToBeUndefOrPoison(Op, Kind)
sd_is_guaranteed_not_undef_or_poison_all :: (dag: *Sel_Dag, v: SDValue, kind: s64, depth: s64 = 0) -> bool {
    // Early out for FREEZE.
    if sd_vopc(dag, v) == ISD.FREEZE return true;
    return sd_is_guaranteed_not_undef_or_poison(dag, v, sd_demand_all_elts(dag, v), kind, depth);
}

// isGuaranteedNotToBeUndefOrPoison(Op, DemandedElts, Kind)
sd_is_guaranteed_not_undef_or_poison :: (dag: *Sel_Dag, v: SDValue, demanded: u64, kind: s64, depth: s64 = 0) -> bool {
    opc := sd_vopc(dag, v);
    // Early out for FREEZE.
    if opc == ISD.FREEZE return true;
    if depth >= SD_POISON_MAX_DEPTH return false;   // Limit search depth.
    if opc == ISD.Constant || opc == ISD.ConstantFP return true;   // isIntOrFPConstant
    n := v.node;
    rec :: (dag: *Sel_Dag, o: SDValue, d: u64, kind: s64, depth: s64) -> bool { return sd_is_guaranteed_not_undef_or_poison(dag, o, d, kind, depth); }
    rec_all :: (dag: *Sel_Dag, o: SDValue, kind: s64, depth: s64) -> bool { return sd_is_guaranteed_not_undef_or_poison_all(dag, o, kind, depth); }
    bit :: (i: s64) -> u64 { if i >= 64 return 0; return (cast(u64) 1) << cast(u64) i; }
    if opc == {
      case ISD.CONDCODE; #through;
      case ISD.VALUETYPE; #through;
      case ISD.FrameIndex; #through;
      case ISD.TargetFrameIndex; #through;
      case ISD.CopyFromReg;
        return true;
      case ISD.POISON;
        return !sd_includes_poison(kind);
      case ISD.UNDEF;
        return !sd_includes_undef(kind);
      case ISD.BITCAST;
        src := sd_op(dag, n, 0);
        svt := sd_vt(dag, src); dvt := sd_vt(dag, v);
        if !mvt_is_vector(svt) || !mvt_is_vector(dvt) return rec_all(dag, src, kind, depth + 1);
        sbits := cast(s64) mvt_size_in_bits(mvt_scalar_type(svt)); dbits := cast(s64) mvt_size_in_bits(mvt_scalar_type(dvt));
        nse := cast(s64) mvt_vector_num_elements(svt);
        if sbits == dbits return rec(dag, src, demanded, kind, depth + 1);
        if sbits < dbits {
            if dbits % sbits != 0 return rec_all(dag, src, kind, depth + 1);
            return rec(dag, src, xl_scale_bit_mask(demanded, cast(s64) mvt_vector_num_elements(dvt), nse), kind, depth + 1);
        }
        if sbits % dbits != 0 return rec_all(dag, src, kind, depth + 1);
        return rec(dag, src, xl_scale_bit_mask(demanded, cast(s64) mvt_vector_num_elements(dvt), nse), kind, depth + 1);
      case ISD.BUILD_VECTOR;
        // (BUILD_VECTOR has implicit truncation of wider scalar elements - this shouldn't affect the result.)
        for i: 0..cast(s64) sd_nops(dag, n) - 1 {
            if !(demanded & bit(i)) continue;
            if !rec_all(dag, sd_op(dag, n, cast(u32) i), kind, depth + 1) return false;
        }
        return true;
      case ISD.CONCAT_VECTORS;
        sub := cast(s64) mvt_vector_num_elements(sd_vt(dag, sd_op(dag, n, 0)));
        for i: 0..cast(s64) sd_nops(dag, n) - 1 {
            d := ifx i * sub >= 64 then cast(u64) 0 else (demanded >> cast(u64) (i * sub)) & xl_db_mask(sub);
            if d != 0 && !rec(dag, sd_op(dag, n, cast(u32) i), d, kind, depth + 1) return false;
        }
        return true;
      case ISD.EXTRACT_SUBVECTOR;
        src := sd_op(dag, n, 0);
        ok, idx := xl_bv_const_index(dag, sd_op(dag, n, 1));
        if ok && idx < 64 return rec(dag, src, demanded << idx, kind, depth + 1);
      case ISD.INSERT_SUBVECTOR;
        src := sd_op(dag, n, 0); sub := sd_op(dag, n, 1);
        ok, idx := xl_bv_const_index(dag, sd_op(dag, n, 2));
        if ok && idx < 64 {
            ns := cast(s64) mvt_vector_num_elements(sd_vt(dag, sub));
            dsub := (demanded >> idx) & xl_db_mask(ns);
            dsrc := demanded & ~(xl_db_mask(ns) << idx);
            if dsub != 0 && !rec(dag, sub, dsub, kind, depth + 1) return false;
            if dsrc != 0 && !rec(dag, src, dsrc, kind, depth + 1) return false;
            return true;
        }
      case ISD.EXTRACT_VECTOR_ELT;
        src := sd_op(dag, n, 0);
        ok, idx := xl_bv_const_index(dag, sd_op(dag, n, 1));
        if mvt_is_vector(sd_vt(dag, src)) && ok && idx < cast(u64) mvt_vector_num_elements(sd_vt(dag, src)) && idx < 64
            return rec(dag, src, bit(cast(s64) idx), kind, depth + 1);
      case ISD.INSERT_VECTOR_ELT;
        in_vec := sd_op(dag, n, 0); in_val := sd_op(dag, n, 1);
        ok, idx := xl_bv_const_index(dag, sd_op(dag, n, 2));
        if ok && idx < cast(u64) mvt_vector_num_elements(sd_vt(dag, in_vec)) && idx < 64 {
            if (demanded & bit(cast(s64) idx)) && !rec_all(dag, in_val, kind, depth + 1) return false;
            d := demanded & ~bit(cast(s64) idx);
            // peekThroughInsertVectorElt: skip inserts into elements we don't demand
            iv := in_vec;
            while sd_vopc(dag, iv) == ISD.INSERT_VECTOR_ELT {
                ok2, i2 := xl_bv_const_index(dag, sd_op(dag, iv.node, 2));
                if !ok2 || i2 >= 64 || (d & bit(cast(s64) i2)) break;
                iv = sd_op(dag, iv.node, 0);
            }
            if d != 0 && !rec(dag, iv, d, kind, depth + 1) return false;
            return true;
        }
      case ISD.SCALAR_TO_VECTOR;
        // Check upper (known undef) elements.
        if demanded > 1 && sd_includes_undef(kind) return false;
        // Check element zero.
        if (demanded & 1) && !rec_all(dag, sd_op(dag, n, 0), kind, depth + 1) return false;
        return true;
      case ISD.SPLAT_VECTOR;
        return rec_all(dag, sd_op(dag, n, 0), kind, depth + 1);
      case ISD.SELECT;
        return !sd_can_create_undef_or_poison(dag, v, demanded, kind, true, depth) &&
               rec_all(dag, sd_op(dag, n, 0), kind, depth + 1) &&
               rec(dag, sd_op(dag, n, 1), demanded, kind, depth + 1) && rec(dag, sd_op(dag, n, 2), demanded, kind, depth + 1);
      case ISD.VECTOR_SHUFFLE;
        ok, dl, dr := sd_shuffle_demanded_elts(cast(s64) mvt_vector_num_elements(sd_vt(dag, v)), sd_shuffle_mask(dag, n), demanded, false);
        if !ok return false;
        if dl != 0 && !rec(dag, sd_op(dag, n, 0), dl, kind, depth + 1) return false;
        if dr != 0 && !rec(dag, sd_op(dag, n, 1), dr, kind, depth + 1) return false;
        return true;
      case ISD.SHL; #through;
      case ISD.SRL; #through;
      case ISD.SRA;
        // Shift amount operand is checked by canCreateUndefOrPoison.
        return !sd_can_create_undef_or_poison(dag, v, demanded, kind, true, depth) && rec(dag, sd_op(dag, n, 0), demanded, kind, depth + 1);
      case ISD.BSWAP; #through; case ISD.CTPOP; #through; case ISD.BITREVERSE; #through;
      case ISD.AND; #through; case ISD.OR; #through; case ISD.XOR; #through; case ISD.ADD; #through;
      case ISD.SUB; #through; case ISD.MUL; #through; case ISD.SADDSAT; #through; case ISD.UADDSAT; #through;
      case ISD.SSUBSAT; #through; case ISD.USUBSAT; #through; case ISD.SSHLSAT; #through; case ISD.USHLSAT; #through;
      case ISD.SMIN; #through; case ISD.SMAX; #through; case ISD.UMIN; #through; case ISD.UMAX; #through;
      case ISD.ZERO_EXTEND; #through; case ISD.SIGN_EXTEND; #through; case ISD.ANY_EXTEND; #through;
      case ISD.TRUNCATE; #through; case ISD.VSELECT;
        // Elementwise: the DemandedElts mask is valid for all operands.
        if sd_can_create_undef_or_poison(dag, v, demanded, kind, true, depth) return false;
        for i: 0..cast(s64) sd_nops(dag, n) - 1 if !rec(dag, sd_op(dag, n, cast(u32) i), demanded, kind, depth + 1) return false;
        return true;
      case;
        // Allow the target to implement this method for its nodes.
        if opc >= XL_ISD_BUILTIN_OP_END || opc == ISD.INTRINSIC_WO_CHAIN || opc == ISD.INTRINSIC_W_CHAIN || opc == ISD.INTRINSIC_VOID
            return sd_x86_is_guaranteed_not_undef_or_poison_for_target_node(dag, v, demanded, kind, depth);
    }
    // If Op can't create undef/poison and none of its operands are undef/poison then Op is never undef/poison.
    if sd_can_create_undef_or_poison(dag, v, sd_demand_all_elts(dag, v), kind, true, depth) return false;
    for i: 0..cast(s64) sd_nops(dag, n) - 1 if !rec_all(dag, sd_op(dag, n, cast(u32) i), kind, depth + 1) return false;
    return true;
}

// canCreateUndefOrPoison(Op, DemandedElts, Kind, ConsiderFlags)
sd_can_create_undef_or_poison :: (dag: *Sel_Dag, v: SDValue, demanded: u64, kind: s64, consider_flags: bool, depth: s64 = 0) -> bool {
    n := v.node;
    if consider_flags && sd_includes_poison(kind) && sd_has_poison_generating_flags(dag, n) return true;
    opc := sd_vopc(dag, v);
    if opc == {
      case ISD.AssertSext; #through; case ISD.AssertZext; #through; case ISD.AssertAlign; #through; case ISD.AssertNoFPClass;
        // Assertion nodes can create poison if the assertion fails.
        return sd_includes_poison(kind);
      case ISD.FREEZE; #through; case ISD.CONCAT_VECTORS; #through; case ISD.INSERT_SUBVECTOR; #through;
      case ISD.EXTRACT_SUBVECTOR; #through; case ISD.SADDSAT; #through; case ISD.UADDSAT; #through;
      case ISD.SSUBSAT; #through; case ISD.USUBSAT; #through; case ISD.MULHU; #through; case ISD.MULHS; #through;
      case ISD.AVGFLOORS; #through; case ISD.AVGFLOORU; #through; case ISD.AVGCEILS; #through; case ISD.AVGCEILU; #through;
      case ISD.ABDU; #through; case ISD.ABDS; #through; case ISD.SMIN; #through; case ISD.SMAX; #through;
      case ISD.SCMP; #through; case ISD.UMIN; #through; case ISD.UMAX; #through; case ISD.UCMP; #through;
      case ISD.AND; #through; case ISD.XOR; #through; case ISD.ROTL; #through; case ISD.ROTR; #through;
      case ISD.FSHL; #through; case ISD.FSHR; #through; case ISD.BSWAP; #through; case ISD.CTTZ; #through;
      case ISD.CTLZ; #through; case ISD.CTLS; #through; case ISD.CTPOP; #through; case ISD.BITREVERSE; #through;
      case ISD.PARITY; #through; case ISD.SIGN_EXTEND; #through; case ISD.TRUNCATE; #through;
      case ISD.SIGN_EXTEND_INREG; #through; case ISD.SIGN_EXTEND_VECTOR_INREG; #through;
      case ISD.ZERO_EXTEND_VECTOR_INREG; #through; case ISD.BITCAST; #through; case ISD.BUILD_VECTOR; #through;
      case ISD.BUILD_PAIR; #through; case ISD.SPLAT_VECTOR; #through; case ISD.FABS; #through; case ISD.FCEIL; #through;
      case ISD.FFLOOR; #through; case ISD.FTRUNC; #through; case ISD.FRINT; #through; case ISD.FNEARBYINT; #through;
      case ISD.FROUND; #through; case ISD.FROUNDEVEN;
        return false;
      case ISD.ABS;
        // ISD::ABS defines abs(INT_MIN) -> INT_MIN and never generates poison.
        return false;
      case ISD.ABS_MIN_POISON;
        // ABS_MIN_POISON may produce poison if the input is INT_MIN. (ComputeNumSignBits: all elements here)
        return sd_compute_num_sign_bits(dag, sd_op(dag, n, 0), depth + 1) <= 1;
      case ISD.ADDC; #through; case ISD.SUBC; #through; case ISD.ADDE; #through; case ISD.SUBE; #through;
      case ISD.SADDO; #through; case ISD.SSUBO; #through; case ISD.SMULO; #through; case ISD.SADDO_CARRY; #through;
      case ISD.SSUBO_CARRY; #through; case ISD.UADDO; #through; case ISD.USUBO; #through; case ISD.UMULO; #through;
      case ISD.UADDO_CARRY; #through; case ISD.USUBO_CARRY;
        // No poison on result or overflow flags.
        return false;
      case ISD.SELECT_CC; #through; case ISD.SETCC;
        // Integer setcc cannot create undef or poison.
        if mvt_is_integer(sd_vt(dag, sd_op(dag, n, 0))) return false;
        // FP compares can create poison for nan/infinity based on the (nonan) condition codes.
        cc_op: u32 = ifx opc == ISD.SETCC then cast(u32) 2 else 4;
        return (dag.n_aux[sd_op(dag, n, cc_op).node] & 0x10) != 0;
      case ISD.OR; #through; case ISD.ZERO_EXTEND; #through; case ISD.SELECT; #through; case ISD.VSELECT; #through;
      case ISD.ADD; #through; case ISD.SUB; #through; case ISD.MUL; #through; case ISD.FNEG; #through;
      case ISD.FADD; #through; case ISD.FSUB; #through; case ISD.FMUL; #through; case ISD.FDIV; #through;
      case ISD.FREM; #through; case ISD.FCOPYSIGN; #through; case ISD.FMA; #through; case ISD.FMAD; #through;
      case ISD.FMULADD; #through; case ISD.FP_EXTEND; #through; case ISD.FMINNUM; #through; case ISD.FMAXNUM; #through;
      case ISD.FMINNUM_IEEE; #through; case ISD.FMAXNUM_IEEE; #through; case ISD.FMINIMUM; #through;
      case ISD.FMAXIMUM; #through; case ISD.FMINIMUMNUM; #through; case ISD.FMAXIMUMNUM; #through;
      case ISD.FP_TO_SINT_SAT; #through; case ISD.FP_TO_UINT_SAT; #through; case ISD.TRUNCATE_SSAT_S; #through;
      case ISD.TRUNCATE_SSAT_U; #through; case ISD.TRUNCATE_USAT_U;
        // No poison except from flags (which is handled above)
        return false;
      case ISD.SHL; #through; case ISD.SRL; #through; case ISD.SRA;
        // If the max shift amount isn't in range, then the shift can create poison.
        return sd_includes_poison(kind) && !sd_has_valid_max_shift_amount(dag, v, demanded, depth + 1);
      case ISD.CTTZ_ZERO_POISON; #through; case ISD.CTLZ_ZERO_POISON;
        // If the amount is zero then the result will be poison.
        return sd_includes_poison(kind) && !sd_is_known_never_zero(dag, sd_op(dag, n, 0), depth + 1);
      case ISD.SCALAR_TO_VECTOR;
        // Check if we demand any upper (undef) elements.
        return sd_includes_undef(kind) && demanded > 1;
      case ISD.INSERT_VECTOR_ELT; #through; case ISD.EXTRACT_VECTOR_ELT;
        // Ensure that the element index is in bounds.
        if sd_includes_poison(kind) {
            vec_vt := sd_vt(dag, sd_op(dag, n, 0));
            idx := sd_op(dag, n, ifx opc == ISD.INSERT_VECTOR_ELT then cast(u32) 2 else 1);
            k := sd_compute_known_bits(dag, idx, depth + 1);
            if k.bits == 0 return true;
            return kb_max_value(k) >= cast(u64) mvt_vector_num_elements(vec_vt);
        }
        return false;
      case ISD.VECTOR_SHUFFLE;
        // Check for any demanded shuffle element that is undef.
        for sd_shuffle_mask(dag, n) if it < 0 && it_index < 64 && (demanded & ((cast(u64) 1) << cast(u64) it_index)) return true;
        return false;
      case ISD.VECTOR_COMPRESS;
        return false;
      case;
        // Allow the target to implement this method for its nodes.
        if opc >= XL_ISD_BUILTIN_OP_END || opc == ISD.INTRINSIC_WO_CHAIN || opc == ISD.INTRINSIC_W_CHAIN || opc == ISD.INTRINSIC_VOID
            return sd_x86_can_create_undef_or_poison_for_target_node(dag, v, demanded, kind, consider_flags, depth);
    }
    // Be conservative and return true.
    return true;
}

// getValidMaximumShiftAmount(V, DemandedElts) != nullopt: every demanded shift amount is known below the width
sd_has_valid_max_shift_amount :: (dag: *Sel_Dag, v: SDValue, demanded: u64, depth: s64) -> bool {
    vt := sd_vt(dag, v);
    if !mvt_is_vector(vt) { ok, _ := xl_db_valid_max_shift_amount(dag, v, depth); return ok; }
    bits := cast(u64) mvt_size_in_bits(mvt_scalar_type(vt));
    amt := sd_op(dag, v.node, 1);
    if sd_vopc(dag, amt) == ISD.BUILD_VECTOR {
        any := false;
        for i: 0..cast(s64) sd_nops(dag, amt.node) - 1 {
            if i < 64 && !(demanded & ((cast(u64) 1) << cast(u64) i)) continue;
            e := sd_op(dag, amt.node, cast(u32) i);
            if sd_vopc(dag, e) != ISD.Constant return false;
            if dag.n_aux[e.node] >= bits return false;
            any = true;
        }
        if any return true;
    }
    // (computeKnownBits of a non-constant vector amount: the conservative answer)
    k := sd_compute_known_bits(dag, amt, depth);
    return k.bits != 0 && kb_max_value(k) < bits;
}

// X86TargetLowering::isGuaranteedNotToBeUndefOrPoisonForTargetNode
sd_x86_is_guaranteed_not_undef_or_poison_for_target_node :: (dag: *Sel_Dag, v: SDValue, demanded: u64, kind: s64, depth: s64) -> bool {
    opc := sd_vopc(dag, v);
    n := v.node;
    if opc == {
      case X86ISD.Wrapper; #through; case X86ISD.WrapperRIP; #through;   // (X86ISD::GlobalBaseReg: 32-bit PIC only, not in our opcode table)
      // SETCC/SETCC_CARRY always produces a well-defined result based on EFLAGS/carry flag.
      case X86ISD.SETCC; #through; case X86ISD.SETCC_CARRY;
        return true;
      case X86ISD.PACKSS; #through; case X86ISD.PACKUS;
        // getPackDemandedElts: per 128-bit lane, the low half of the result elements come from operand 0
        vt := sd_vt(dag, v);
        ne := cast(s64) mvt_vector_num_elements(vt);
        lanes := cast(s64) mvt_size_in_bits(vt) / 128;
        per_lane := ne / lanes;
        half := per_lane / 2;
        dl: u64 = 0; dr: u64 = 0;
        for l: 0..lanes - 1 for e: 0..per_lane - 1 {
            i := l * per_lane + e;
            if i >= 64 || !(demanded & ((cast(u64) 1) << cast(u64) i)) continue;
            src := l * half + (e % half);
            if src < 64 { if e < half dl |= (cast(u64) 1) << cast(u64) src; else dr |= (cast(u64) 1) << cast(u64) src; }
        }
        return (dl == 0 || sd_is_guaranteed_not_undef_or_poison(dag, sd_op(dag, n, 0), dl, kind, depth + 1)) &&
               (dr == 0 || sd_is_guaranteed_not_undef_or_poison(dag, sd_op(dag, n, 1), dr, kind, depth + 1));
      case X86ISD.INSERTPS; #through; case X86ISD.BLENDI; #through; case X86ISD.PSHUFB; #through;
      case X86ISD.VZEXT_MOVL; #through; case X86ISD.PSHUFD; #through; case X86ISD.PSHUFHW; #through;
      case X86ISD.PSHUFLW; #through; case X86ISD.SHUFP; #through; case X86ISD.UNPCKL; #through;
      case X86ISD.UNPCKH; #through; case X86ISD.VPERMILPV; #through; case X86ISD.VPERMILPI; #through;
      case X86ISD.VPERMI; #through; case X86ISD.VPERMV; #through; case X86ISD.VPERMV3;
        ok, mask, ops := xl_get_target_shuffle_mask(dag, v, true);
        if ok {
            ne := cast(s64) mvt_vector_num_elements(sd_vt(dag, v));
            dsrc := NewArray(ops.count, u64,, allocator = temp);
            for m, i: mask {
                if i >= 64 || !(demanded & ((cast(u64) 1) << cast(u64) i)) || m == XL_SM_ZERO continue;
                if m == XL_SM_UNDEF return false;
                k := cast(s64) m / ne; e := cast(s64) m % ne;
                if e < 64 dsrc[k] |= (cast(u64) 1) << cast(u64) e;
            }
            for o, k: ops if dsrc[k] != 0 && !sd_is_guaranteed_not_undef_or_poison(dag, o, dsrc[k], kind, depth + 1) return false;
            return true;
        }
      case X86ISD.VBROADCAST;
        src := sd_op(dag, n, 0);
        if mvt_is_vector(sd_vt(dag, src)) return sd_is_guaranteed_not_undef_or_poison(dag, src, 1, kind, depth + 1);
        return sd_is_guaranteed_not_undef_or_poison_all(dag, src, kind, depth + 1);
    }
    // TargetLowering::isGuaranteedNotToBeUndefOrPoisonForTargetNode
    if sd_x86_can_create_undef_or_poison_for_target_node(dag, v, demanded, kind, true, depth) return false;
    for i: 0..cast(s64) sd_nops(dag, n) - 1 if !sd_is_guaranteed_not_undef_or_poison_all(dag, sd_op(dag, n, cast(u32) i), kind, depth + 1) return false;
    return true;
}

// X86TargetLowering::canCreateUndefOrPoisonForTargetNode
sd_x86_can_create_undef_or_poison_for_target_node :: (dag: *Sel_Dag, v: SDValue, demanded: u64, kind: s64, consider_flags: bool, depth: s64) -> bool {
    if sd_vopc(dag, v) == {
      // SSE bit logic; vector insert/extracts use modulo indices; multiplies are inbounds or saturate; shifts handle
      // out of bounds amounts; blends; packs; target shuffles; comparisons; signbit extraction; GFNI.
      case X86ISD.FAND; #through; case X86ISD.FOR; #through; case X86ISD.FXOR; #through; case X86ISD.FANDN; #through;
      case X86ISD.ANDNP; #through; case X86ISD.VPTERNLOG; #through; case X86ISD.PINSRB; #through;
      case X86ISD.PINSRW; #through; case X86ISD.PEXTRB; #through; case X86ISD.PEXTRW; #through;
      case X86ISD.VPMADDUBSW; #through; case X86ISD.VPMADDWD; #through; case X86ISD.VSHLI; #through;
      case X86ISD.VSRLI; #through; case X86ISD.VSRAI; #through; case X86ISD.BLENDI; #through;
      case X86ISD.BLENDV; #through; case X86ISD.PACKSS; #through; case X86ISD.PACKUS; #through;
      case X86ISD.INSERTPS; #through; case X86ISD.PSHUFB; #through; case X86ISD.VZEXT_MOVL; #through;
      case X86ISD.PSHUFD; #through; case X86ISD.PSHUFHW; #through; case X86ISD.PSHUFLW; #through;
      case X86ISD.SHUFP; #through; case X86ISD.UNPCKL; #through; case X86ISD.UNPCKH; #through;
      case X86ISD.VPERMILPV; #through; case X86ISD.VPERMILPI; #through; case X86ISD.VPERMI; #through;
      case X86ISD.VPERMV; #through; case X86ISD.VPERMV3; #through; case X86ISD.VBROADCAST; #through;
      case X86ISD.CMPP; #through; case X86ISD.PCMPEQ; #through; case X86ISD.PCMPGT; #through;
      case X86ISD.MOVMSK; #through; case X86ISD.GF2P8AFFINEINVQB; #through; case X86ISD.GF2P8AFFINEQB; #through;
      case X86ISD.GF2P8MULB;
        return false;
    }
    // (the INTRINSIC_WO_CHAIN pmadd / vpermi2var cases: not ported, conservative)
    // TargetLowering::canCreateUndefOrPoisonForTargetNode: be conservative and return true.
    return true;
}
