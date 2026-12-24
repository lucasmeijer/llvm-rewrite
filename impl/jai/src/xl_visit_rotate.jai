// DAGCombiner::visitRotate (ROTL / ROTR): zero and multiple-of-width amounts, out-of-range constant amounts taken
// modulo the width, i16 rotate by 8 as bswap, SimplifyDemandedBits, distributeTruncateThroughAnd on the amount,
// and rotate-of-rotate by constants.
// Ported from llvm/lib/CodeGen/SelectionDAG/DAGCombiner.cpp (visitRotate). Vector amounts: only the scalar
// constant / splat forms are handled (as matchUnaryPredicate on a splat); SimplifyDemandedBits runs for scalars.

xl_visit_rotate :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag;
    opc := dag.n_opc[n];
    n0 := sd_op(dag, n, 0); n1 := sd_op(dag, n, 1);
    vt := sd_node_vt(dag, n, 0);
    bitsize := cast(u64) mvt_size_in_bits(mvt_scalar_type(vt));
    // the scalar constant or splat amount: (ok, value)
    amt_const :: (dag: *Sel_Dag, v: SDValue) -> bool, u64 {
        s := v;
        if sd_vopc(dag, s) == ISD.BUILD_VECTOR { s = sd_build_vector_splat_value(dag, v.node, null); if sd_is_null(s) return false, 0; }
        if sd_vopc(dag, s) != ISD.Constant || dag.n_aux2[s.node] != 0 return false, 0;
        return true, dag.n_aux[s.node];
    }
    ok1, c1 := amt_const(dag, n1);
    // fold (rot x, 0) -> x
    if ok1 && c1 == 0 return n0;
    // fold (rot x, c) -> x iff (c % BitSize) == 0
    if bitsize > 1 && (bitsize & (bitsize - 1)) == 0 && !mvt_is_vector(sd_vt(dag, n1)) {
        if sd_masked_value_is_zero(dag, n1, bitsize - 1) return n0;
    }
    amt_vt := sd_vt(dag, n1);
    // fold (rot x, c) -> (rot x, c % BitSize)
    if ok1 && c1 >= bitsize {
        amt := c1 % bitsize;
        a := ifx mvt_is_vector(amt_vt) then sd_get_splat_build_vector(dag, amt_vt, sd_get_constant(dag, amt, mvt_scalar_type(amt_vt)))
             else sd_get_constant(dag, amt, amt_vt);
        return sd_get_node(dag, opc, vt, n0, a);
    }
    // rot i16 X, 8 --> bswap X
    if ok1 && c1 == 8 && bitsize == 16 && xl_cmb_has_operation(c, ISD.BSWAP, vt) return sd_get_node(dag, ISD.BSWAP, vt, n0);
    // Simplify the operands using demanded-bits information.
    if !mvt_is_vector(vt) && xl_cmb_simplify_demanded_bits(c, .{n, 0}) return .{n, 0};
    // fold (rot* x, (trunc (and y, c))) -> (rot* x, (and (trunc y), (trunc c))).
    if sd_vopc(dag, n1) == ISD.TRUNCATE && sd_vopc(dag, sd_op(dag, n1.node, 0)) == ISD.AND {
        new_op1 := xl_distribute_truncate_through_and(c, n1.node);
        if !sd_is_null(new_op1) return sd_get_node(dag, opc, vt, n0, new_op1);
    }
    // fold (rot* (rot* x, c2), c1) -> (rot* x, ((c1 % bitsize) +- (c2 % bitsize) + bitsize) % bitsize)
    next := sd_vopc(dag, n0);
    if next == ISD.ROTL || next == ISD.ROTR {
        ok2, c2 := amt_const(dag, sd_op(dag, n0.node, 1));
        if ok1 && ok2 && amt_vt == sd_vt(dag, sd_op(dag, n0.node, 1)) && bitsize != 0 {
            norm1 := c1 % bitsize; norm2 := c2 % bitsize;
            same_side := opc == next;
            combined := ifx same_side then norm1 + norm2 else norm1 - norm2;   // (wrapping in the amount type, then + bitsize)
            amt_bits := cast(s64) mvt_size_in_bits(mvt_scalar_type(amt_vt));
            combined = ((combined & xl_db_mask(amt_bits)) + bitsize) & xl_db_mask(amt_bits);
            combined %= bitsize;
            a := ifx mvt_is_vector(amt_vt) then sd_get_splat_build_vector(dag, amt_vt, sd_get_constant(dag, combined, mvt_scalar_type(amt_vt)))
                 else sd_get_constant(dag, combined, amt_vt);
            return sd_get_node(dag, opc, vt, sd_op(dag, n0.node, 0), a);
        }
    }
    return SD_NULL;
}
