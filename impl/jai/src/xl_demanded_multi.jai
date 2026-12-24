// SimplifyMultipleUseDemandedBits / SimplifyMultipleUseDemandedVectorElts: find an existing value that gives the
// demanded bits / elements of a multi-use node, without changing the node.
// Ported from llvm/lib/CodeGen/SelectionDAG/TargetLowering.cpp (SimplifyMultipleUseDemandedBits,
// SimplifyMultipleUseDemandedVectorElts) and llvm/lib/CodeGen/SelectionDAG/SelectionDAG.cpp (isIdentityElement for
// the integer opcodes used here).
// Demanded bits are per element (u64, elements of at most 64 bits); vectors use the splat known bits of
// sd_vector_known_bits, which is weaker than LLVM's per-element computeKnownBits (folds only fire less often).
// Not ported: SimplifyMultipleUseDemandedBitsForTargetNode (X86 target nodes return no value).

// SelectionDAG::isIdentityElement for integer ADD/MUL/SMIN/SMAX/UMIN/UMAX (OperandNo: which operand is tested)
xl_is_identity_element :: (dag: *Sel_Dag, opc: u32, v: SDValue, bits: s64) -> bool {
    c: u64; ok := false;
    if sd_vopc(dag, v) == ISD.Constant { c = dag.n_aux[v.node]; ok = true; }
    else if sd_vopc(dag, v) == ISD.BUILD_VECTOR {
        okc, undefs, elts := xl_get_target_constant_bits(dag, v, bits, false, false);
        if okc && elts.count > 0 {
            same := true;
            for elts if it != elts[0] same = false;
            if same { c = elts[0]; ok = true; }
        }
    }
    if !ok return false;
    m := xl_db_mask(bits);
    c &= m;
    sign := (cast(u64) 1) << cast(u64) (bits - 1);
    if opc == {
      case ISD.ADD;  return c == 0;
      case ISD.MUL;  return c == 1;
      case ISD.SMIN; return c == (m >> 1);       // signed max
      case ISD.SMAX; return c == sign;           // signed min
      case ISD.UMIN; return c == m;
      case ISD.UMAX; return c == 0;
    }
    return false;
}

// known bits per element of a scalar or vector value (vectors: what holds for every element)
xl_smudb_known :: (dag: *Sel_Dag, v: SDValue, bits: s64, depth: s64) -> Sd_Known {
    vt := sd_vt(dag, v);
    if mvt_is_vector(vt) {
        k := sd_vector_known_bits(dag, v, depth);
        if k.bits == cast(u32) bits return k;
        return kb_unknown(cast(u32) bits);
    }
    return xl_db_known(dag, v, bits, depth);
}

// TargetLowering::SimplifyMultipleUseDemandedBits
xl_smudb :: (c: *Xl_Combiner, op: SDValue, demanded_bits: u64, demanded_elts: u64, depth: s64) -> SDValue {
    dag := c.dag;
    vt := sd_vt(dag, op);
    // Limit search depth.
    if depth >= XL_SD_MAX_RECURSION_DEPTH return SD_NULL;
    // Ignore UNDEFs.
    if sd_is_undef(dag, op) return SD_NULL;
    bits := xl_scalar_value_bits(dag, op);
    if bits == 0 || bits > 64 return SD_NULL;
    ne := ifx mvt_is_vector(vt) then xl_num_elts(dag, op) else 1;
    if ne > 64 return SD_NULL;
    demanded_bits &= xl_db_mask(bits);
    // Not demanding any bits/elts from Op.
    if demanded_bits == 0 || demanded_elts == 0 return sd_get_undef(dag, vt);
    n := op.node;
    opc := sd_vopc(dag, op);
    if opc == {
      case ISD.BITCAST;
        src := xl_peek_bitcasts(dag, sd_op(dag, n, 0));
        svt := sd_vt(dag, src);
        if svt == vt return src;
        nseb := xl_scalar_value_bits(dag, src);
        if nseb == bits {
            r := xl_smudb(c, src, demanded_bits, demanded_elts, depth + 1);
            if !sd_is_null(r) return xl_bitcast(dag, vt, r);
        }
        if mvt_is_vector(svt) && nseb > 0 && bits % nseb == 0 {
            scale := bits / nseb;
            nse := xl_num_elts(dag, src);
            if nse <= 64 {
                dsb: u64 = 0;
                for i: 0..scale - 1 dsb |= (demanded_bits >> cast(u64) (i * nseb)) & xl_db_mask(nseb);
                dse := xl_scale_bit_mask(demanded_elts, ne, nse);
                r := xl_smudb(c, src, dsb, dse, depth + 1);
                if !sd_is_null(r) return xl_bitcast(dag, vt, r);
            }
        }
        if nseb <= 64 && nseb % bits == 0 {
            scale := nseb / bits;
            nse := ifx mvt_is_vector(svt) then xl_num_elts(dag, src) else 1;
            if nse <= 64 {
                dsb: u64 = 0; dse: u64 = 0;
                for i: 0..ne - 1 if demanded_elts & xl_bit(i) {
                    dsb |= demanded_bits << cast(u64) ((i % scale) * bits);
                    dse |= xl_bit(i / scale);
                }
                r := xl_smudb(c, src, dsb, dse, depth + 1);
                if !sd_is_null(r) return xl_bitcast(dag, vt, r);
            }
        }
      case ISD.AND;
        lk := xl_smudb_known(dag, sd_op(dag, n, 0), bits, depth + 1);
        rk := xl_smudb_known(dag, sd_op(dag, n, 1), bits, depth + 1);
        // If all of the demanded bits are known 1 on one side, return the other.
        if (demanded_bits & ~(lk.zero | rk.one)) == 0 return sd_op(dag, n, 0);
        if (demanded_bits & ~(rk.zero | lk.one)) == 0 return sd_op(dag, n, 1);
      case ISD.OR;
        lk := xl_smudb_known(dag, sd_op(dag, n, 0), bits, depth + 1);
        rk := xl_smudb_known(dag, sd_op(dag, n, 1), bits, depth + 1);
        // If all of the demanded bits are known zero on one side, return the other.
        if (demanded_bits & ~(lk.one | rk.zero)) == 0 return sd_op(dag, n, 0);
        if (demanded_bits & ~(rk.one | lk.zero)) == 0 return sd_op(dag, n, 1);
      case ISD.XOR;
        lk := xl_smudb_known(dag, sd_op(dag, n, 0), bits, depth + 1);
        rk := xl_smudb_known(dag, sd_op(dag, n, 1), bits, depth + 1);
        if (demanded_bits & ~rk.zero) == 0 return sd_op(dag, n, 0);
        if (demanded_bits & ~lk.zero) == 0 return sd_op(dag, n, 1);
      case ISD.ADD; #through; case ISD.MUL; #through; case ISD.SMIN; #through; case ISD.SMAX; #through;
      case ISD.UMIN; #through; case ISD.UMAX;
        if xl_is_identity_element(dag, opc, sd_op(dag, n, 1), bits) return sd_op(dag, n, 0);
        // (OperandNo 0: the commutative opcodes here allow the identity on the LHS as well)
        if xl_is_identity_element(dag, opc, sd_op(dag, n, 0), bits) return sd_op(dag, n, 1);
      case ISD.SHL;
        if !mvt_is_vector(vt) {
            okm, msh := xl_db_valid_max_shift_amount(dag, op, depth + 1);
            if okm {
                op0 := sd_op(dag, n, 0);
                nsb := cast(s64) sd_compute_num_sign_bits(dag, op0, depth + 1);
                upper := bits - xl_db_ctz(demanded_bits, bits);
                if nsb > msh && nsb - msh >= upper return op0;
            }
        }
      case ISD.SRL;
        if !mvt_is_vector(vt) {
            okm, msh := xl_db_valid_max_shift_amount(dag, op, depth + 1);
            if okm && xl_db_clz(demanded_bits, bits) >= msh {
                op0 := sd_op(dag, n, 0);
                nsb := cast(s64) sd_compute_num_sign_bits(dag, op0, depth + 1);
                if xl_db_ctz(demanded_bits, bits) >= bits - nsb return op0;
            }
        }
      case ISD.SETCC;
        // (the sign-bit bypass needs ZeroOrNegativeOne booleans: vector setcc results)
        op0 := sd_op(dag, n, 0); op1 := sd_op(dag, n, 1);
        if mvt_is_vector(vt) && demanded_bits == (cast(u64) 1) << cast(u64) (bits - 1) && xl_scalar_value_bits(dag, op0) == bits {
            cc := sd_cond_code(dag, sd_op(dag, n, 2));
            if cc == ISD.SETLT && mvt_is_integer(sd_vt(dag, op1)) && (xl_is_null_constant(dag, op1) || xl_is_build_vector_all_zeros(dag, op1)) return op0;
        }
      case ISD.SIGN_EXTEND_INREG;
        op0 := sd_op(dag, n, 0);
        ex_bits := cast(s64) mvt_size_in_bits(mvt_scalar_type(xl_db_vt_operand(dag, sd_op(dag, n, 1))));
        // If none of the extended bits are demanded, eliminate the sextinreg (shouldRemoveRedundantExtend: true).
        if xl_db_active_bits(demanded_bits) <= ex_bits return op0;
        // If the input is already sign extended, just drop the extension.
        if !mvt_is_vector(vt) && cast(s64) sd_compute_num_sign_bits(dag, op0, depth + 1) >= bits - ex_bits + 1 return op0;
      case ISD.ANY_EXTEND_VECTOR_INREG; #through; case ISD.SIGN_EXTEND_VECTOR_INREG; #through; case ISD.ZERO_EXTEND_VECTOR_INREG;
        // If we only want the lowest element and none of extended bits, then we can return the bitcasted source.
        src := sd_op(dag, n, 0);
        if demanded_elts == 1 && xl_value_bits(dag, op) == xl_value_bits(dag, src) && xl_db_active_bits(demanded_bits) <= xl_scalar_value_bits(dag, src)
            return xl_bitcast(dag, vt, src);
      case ISD.INSERT_VECTOR_ELT;
        // If we don't demand the inserted element, return the base vector.
        vec := sd_op(dag, n, 0);
        ci := sd_op(dag, n, 2);
        if sd_vopc(dag, ci) == ISD.Constant && dag.n_aux2[ci.node] == 0 && dag.n_aux[ci.node] < cast(u64) xl_num_elts(dag, vec) &&
           !(demanded_elts & xl_bit(cast(s64) dag.n_aux[ci.node])) return vec;
      case ISD.INSERT_SUBVECTOR;
        vec := sd_op(dag, n, 0); sub := sd_op(dag, n, 1);
        idx := cast(s64) xl_imm_operand(dag, n, 2);
        nsub := xl_num_elts(dag, sub);
        // If we don't demand the inserted subvector, return the base vector.
        if ((demanded_elts >> cast(u64) idx) & xl_low_bits(nsub)) == 0 return vec;
      case ISD.VECTOR_SHUFFLE;
        mask := sd_shuffle_mask(dag, n);
        all_undef := true; id_l := true; id_r := true;
        for i: 0..ne - 1 {
            m := cast(s64) mask[i];
            if m < 0 || !(demanded_elts & xl_bit(i)) continue;
            all_undef = false;
            id_l &= m == i;
            id_r &= m - ne == i;
        }
        if all_undef return sd_get_undef(dag, vt);
        if id_l return sd_op(dag, n, 0);
        if id_r return sd_op(dag, n, 1);
    }
    // (SimplifyMultipleUseDemandedBitsForTargetNode: not ported)
    return SD_NULL;
}

// TargetLowering::SimplifyMultipleUseDemandedVectorElts: all bits of the demanded elements
xl_smudve :: (c: *Xl_Combiner, op: SDValue, demanded_elts: u64, depth: s64) -> SDValue {
    bits := xl_scalar_value_bits(c.dag, op);
    if bits > 64 return SD_NULL;
    return xl_smudb(c, op, xl_db_mask(bits), demanded_elts, depth);
}
