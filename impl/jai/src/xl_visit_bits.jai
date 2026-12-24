// DAGCombiner's bit-manipulation visitors: visitBSWAP, visitBITREVERSE, visitCTLZ, visitCTLZ_ZERO_POISON, visitCTTZ,
// visitCTTZ_ZERO_POISON and visitCTPOP, with foldBitOrderCrossLogicOp and the constant folds of
// FoldConstantArithmetic (scalars up to 64 bits).
// Ported from llvm/lib/CodeGen/SelectionDAG/DAGCombiner.cpp (visitBSWAP, foldBitOrderCrossLogicOp, visitBITREVERSE,
// foldCTLZToCTLS, visitCTLZ, visitCTLZ_ZERO_POISON, visitCTTZ, visitCTTZ_ZERO_POISON, visitCTPOP).
// foldCTLZToCTLS needs a legal or custom CTLS, which x86 does not have, so it never fires here.

// FoldConstantArithmetic for the unary bit ops on a scalar Constant of up to 64 bits
xl_fold_bit_op_constant :: (dag: *Sel_Dag, opc: u32, vt: MVT, n0: SDValue) -> SDValue {
    if mvt_is_vector(vt) || sd_vopc(dag, n0) != ISD.Constant || sd_is_opaque(dag, n0.node) return SD_NULL;
    bits := cast(s64) mvt_size_in_bits(vt);
    if bits > 64 || bits == 0 return SD_NULL;
    v := dag.n_aux[n0.node] & xl_db_mask(bits);
    r: u64;
    if opc == {
      case ISD.BSWAP;
        if bits % 16 != 0 return SD_NULL;
        r = 0;
        for i: 0..(bits / 8) - 1 r |= ((v >> cast(u64) (i * 8)) & 0xFF) << cast(u64) (bits - 8 - i * 8);
      case ISD.BITREVERSE;
        r = 0;
        for i: 0..bits - 1 if v & ((cast(u64) 1) << cast(u64) i) r |= (cast(u64) 1) << cast(u64) (bits - 1 - i);
      case ISD.CTLZ; #through; case ISD.CTLZ_ZERO_POISON;
        r = cast(u64) (xl_count_leading_zeros_u64(v) - (64 - bits));
        if v == 0 r = cast(u64) bits;
      case ISD.CTTZ; #through; case ISD.CTTZ_ZERO_POISON;
        r = ifx v == 0 then cast(u64) bits else cast(u64) xl_count_trailing_zeros_u64(v);
      case ISD.CTPOP;
        r = 0; x := v; while x { r += x & 1; x >>= 1; }
      case;
        return SD_NULL;
    }
    return sd_get_constant(dag, r, vt);
}

// foldBitOrderCrossLogicOp: bswap/bitreverse (logic (bswap/bitreverse x), y) -> logic x, (bswap/bitreverse y)
xl_fold_bit_order_cross_logic_op :: (dag: *Sel_Dag, n: u32) -> SDValue {
    opc := dag.n_opc[n];
    if opc != ISD.BSWAP && opc != ISD.BITREVERSE return SD_NULL;
    n0 := sd_op(dag, n, 0);
    vt := sd_node_vt(dag, n, 0);
    lo := sd_vopc(dag, n0);
    if (lo != ISD.AND && lo != ISD.OR && lo != ISD.XOR) || !sd_value_has_one_use(dag, n0) return SD_NULL;
    a := sd_op(dag, n0.node, 0); b := sd_op(dag, n0.node, 1);
    // If both operands are bswap/bitreverse, ignore the multiuse.
    if sd_vopc(dag, a) == opc && sd_vopc(dag, b) == opc
        return sd_get_node(dag, lo, vt, sd_op(dag, a.node, 0), sd_op(dag, b.node, 0));
    // Otherwise need to ensure logic_op and bswap/bitreverse(x) have one use (m_BitwiseLogic is commutative).
    for k: 0..1 {
        x := ifx k == 0 then a else b; y := ifx k == 0 then b else a;
        if sd_vopc(dag, x) == opc && sd_value_has_one_use(dag, x) {
            new_reorder := sd_get_node(dag, opc, vt, y);
            return sd_get_node(dag, lo, vt, sd_op(dag, x.node, 0), new_reorder);
        }
    }
    return SD_NULL;
}

// visitBSWAP
xl_visit_bswap :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag; st := c.st;
    n0 := sd_op(dag, n, 0);
    vt := sd_node_vt(dag, n, 0);
    // fold (bswap c1) -> c2
    r := xl_fold_bit_op_constant(dag, ISD.BSWAP, vt, n0);
    if !sd_is_null(r) return r;
    // fold (bswap (bswap x)) -> x
    if sd_vopc(dag, n0) == ISD.BSWAP return sd_op(dag, n0.node, 0);
    // Canonicalize bswap(bitreverse(x)) -> bitreverse(bswap(x)).
    if sd_vopc(dag, n0) == ISD.BITREVERSE && sd_value_has_one_use(dag, n0) {
        bs := sd_get_node(dag, ISD.BSWAP, vt, sd_op(dag, n0.node, 0));
        return sd_get_node(dag, ISD.BITREVERSE, vt, bs);
    }
    bw := cast(s64) mvt_size_in_bits(mvt_scalar_type(vt));
    // fold (bswap shl(x,c)) -> (zext(bswap(trunc(shl(x,sub(c,bw/2)))))) iff x >= bw/2 (lower half known zero)
    if bw >= 32 && sd_vopc(dag, n0) == ISD.SHL && sd_value_has_one_use(dag, n0) {
        sh := sd_op(dag, n0.node, 1);
        half_vt := mvt_get_integer_vt(cast(u32) (bw / 2));
        if sd_vopc(dag, sh) == ISD.Constant && half_vt != .INVALID_SIMPLE_VALUE_TYPE {
            amt := cast(s64) dag.n_aux[sh.node];
            if dag.n_aux2[sh.node] == 0 && amt < bw && amt >= bw / 2 && amt % 8 == 0 && xl_is_type_legal(st, half_vt) &&
               xl_is_truncate_free_vt(vt, half_vt) && (!c.legal_operations || xl_cmb_has_operation(c, ISD.BSWAP, half_vt)) {
                res := sd_op(dag, n0.node, 0);
                if amt - bw / 2 != 0 res = sd_get_node(dag, ISD.SHL, vt, res, sd_get_constant(dag, cast(u64) (amt - bw / 2), xl_shift_amount_ty(vt)));
                res = sd_get_zext_or_trunc(dag, res, half_vt);
                res = sd_get_node(dag, ISD.BSWAP, half_vt, res);
                return sd_get_zext_or_trunc(dag, res, vt);
            }
        }
    }
    // bswap (X u<< C) --> (bswap X) u>> C; bswap (X u>> C) --> (bswap X) u<< C
    o0 := sd_vopc(dag, n0);
    if (o0 == ISD.SHL || o0 == ISD.SRL) && sd_value_has_one_use(dag, n0) {
        sh := sd_op(dag, n0.node, 1);
        if sd_vopc(dag, sh) == ISD.Constant && dag.n_aux2[sh.node] == 0 && dag.n_aux[sh.node] < cast(u64) bw && dag.n_aux[sh.node] % 8 == 0 {
            new_swap := sd_get_node(dag, ISD.BSWAP, vt, sd_op(dag, n0.node, 0));
            inverse: u32 = ifx o0 == ISD.SHL then cast(u32) ISD.SRL else ISD.SHL;
            return sd_get_node(dag, inverse, vt, new_swap, sh);
        }
    }
    r = xl_fold_bit_order_cross_logic_op(dag, n);
    if !sd_is_null(r) return r;
    // Folds that depend on computeKnownBits of the operand.
    if bw <= 64 && !mvt_is_vector(vt) {
        k := sd_compute_known_bits(dag, n0);
        if k.bits != 0 {
            // bswap(0) = 0
            if (k.zero & xl_db_mask(bw)) == xl_db_mask(bw) return sd_get_constant(dag, 0, vt);
            // If only one byte of the operand may be nonzero, bswap becomes a shift to the mirror byte.
            tz := (cast(s64) kb_count_min_trailing_zeros(k) / 8) * 8;
            lz := (cast(s64) kb_count_min_leading_zeros(k) / 8) * 8;
            if bw - (lz + tz) == 8 {
                opc: u32 = ifx lz > tz then cast(u32) ISD.SHL else ISD.SRL;
                // Skip if the target would re-expand the produced shift post-legalize.
                if !c.legal_operations || xl_cmb_has_operation(c, opc, vt) {
                    amt := ifx lz > tz then lz - tz else tz - lz;
                    flags: u32 = ifx opc == ISD.SHL then cast(u32) SDF_NUW else SDF_EXACT;
                    return sd_get_node_flags(dag, opc, vt, .[n0, sd_get_constant(dag, cast(u64) amt, xl_shift_amount_ty(vt))], flags);
                }
            }
        }
    }
    return SD_NULL;
}

// visitBITREVERSE
xl_visit_bitreverse :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag; st := c.st;
    n0 := sd_op(dag, n, 0);
    vt := sd_node_vt(dag, n, 0);
    // fold (bitreverse c1) -> c2
    r := xl_fold_bit_op_constant(dag, ISD.BITREVERSE, vt, n0);
    if !sd_is_null(r) return r;
    // fold (bitreverse (bitreverse x)) -> x
    if sd_vopc(dag, n0) == ISD.BITREVERSE return sd_op(dag, n0.node, 0);
    // fold (bitreverse (lshr (bitreverse x), y)) -> (shl x, y)
    if (!c.legal_operations || xl_is_operation_legal(st, ISD.SHL, vt)) && sd_vopc(dag, n0) == ISD.SRL && sd_vopc(dag, sd_op(dag, n0.node, 0)) == ISD.BITREVERSE
        return sd_get_node(dag, ISD.SHL, vt, sd_op(dag, sd_op(dag, n0.node, 0).node, 0), sd_op(dag, n0.node, 1));
    // fold (bitreverse (shl (bitreverse x), y)) -> (lshr x, y)
    if (!c.legal_operations || xl_is_operation_legal(st, ISD.SRL, vt)) && sd_vopc(dag, n0) == ISD.SHL && sd_vopc(dag, sd_op(dag, n0.node, 0)) == ISD.BITREVERSE
        return sd_get_node(dag, ISD.SRL, vt, sd_op(dag, sd_op(dag, n0.node, 0).node, 0), sd_op(dag, n0.node, 1));
    // (bitreverse(clmul(bitreverse(x), bitreverse(y))) -> clmulr(x, y): needs CLMULR, not on SSE-class x86)
    return SD_NULL;
}

// visitCTLZ / visitCTLZ_ZERO_POISON / visitCTTZ / visitCTTZ_ZERO_POISON
xl_visit_count_zeros :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag; st := c.st;
    opc := dag.n_opc[n];
    n0 := sd_op(dag, n, 0);
    vt := sd_node_vt(dag, n, 0);
    // fold (ctlz/cttz c1) -> c2
    r := xl_fold_bit_op_constant(dag, opc, vt, n0);
    if !sd_is_null(r) return r;
    // If the value is known never to be zero, switch to the poison version.
    if opc == ISD.CTLZ || opc == ISD.CTTZ {
        zp: u32 = ifx opc == ISD.CTLZ then cast(u32) ISD.CTLZ_ZERO_POISON else ISD.CTTZ_ZERO_POISON;
        if (!c.legal_operations || xl_is_operation_legal(st, zp, vt)) && sd_is_known_never_zero(dag, n0)
            return sd_get_node(dag, zp, vt, n0);
    }
    // (foldCTLZToCTLS: needs CTLS, never legal on x86)
    return SD_NULL;
}

// visitCTPOP
xl_visit_ctpop :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag; st := c.st;
    n0 := sd_op(dag, n, 0);
    vt := sd_node_vt(dag, n, 0);
    num_bits := cast(s64) mvt_size_in_bits(mvt_scalar_type(vt));
    // fold (ctpop c1) -> c2
    r := xl_fold_bit_op_constant(dag, ISD.CTPOP, vt, n0);
    if !sd_is_null(r) return r;
    // If the source is being shifted, but doesn't affect any active bits, then we can call CTPOP on the shift source
    // directly.
    o0 := sd_vopc(dag, n0);
    if (o0 == ISD.SRL || o0 == ISD.SHL) && num_bits <= 64 {
        amt := sd_op(dag, n0.node, 1);
        if sd_vopc(dag, amt) == ISD.BUILD_VECTOR { s := sd_build_vector_splat_value(dag, amt.node, null); if !sd_is_null(s) amt = s; }   // isConstOrConstSplat
        if sd_vopc(dag, amt) == ISD.Constant && dag.n_aux2[amt.node] == 0 && dag.n_aux[amt.node] < cast(u64) num_bits {
            a := dag.n_aux[amt.node];
            k := sd_compute_known_bits(dag, sd_op(dag, n0.node, 0));
            if k.bits != 0 && ((o0 == ISD.SRL && a <= cast(u64) kb_count_min_trailing_zeros(k)) || (o0 == ISD.SHL && a <= cast(u64) kb_count_min_leading_zeros(k)))
                return sd_get_node(dag, ISD.CTPOP, vt, sd_op(dag, n0.node, 0));
        }
    }
    // If the upper bits are known to be zero, then see if its profitable to only count the lower bits.
    if mvt_is_scalar_integer(vt) && num_bits > 8 && (num_bits & 1) == 0 && num_bits <= 64 {
        half_vt := mvt_get_integer_vt(cast(u32) (num_bits / 2));
        if half_vt != .INVALID_SIMPLE_VALUE_TYPE && xl_cmb_has_operation(c, ISD.CTPOP, half_vt) && xl_is_type_desirable_for_op(st, ISD.CTPOP, half_vt) &&
           xl_is_truncate_free_vt(vt, half_vt) && xl_is_zext_free_vt(half_vt, vt) {
            upper := xl_db_mask(num_bits) & ~xl_db_mask(num_bits / 2);
            if sd_masked_value_is_zero(dag, n0, upper) {
                pop := sd_get_node(dag, ISD.CTPOP, half_vt, sd_get_zext_or_trunc(dag, n0, half_vt));
                return sd_get_zext_or_trunc(dag, pop, vt);
            }
        }
    }
    return SD_NULL;
}
