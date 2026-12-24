// DAGCombiner::visitFREEZE: drop freezes of values that are never undef/poison, make all users of a frozen value
// use the freeze, and push a freeze through an operation that cannot create poison onto its maybe-poison operands.
// Ported from llvm/lib/CodeGen/SelectionDAG/DAGCombiner.cpp (visitFREEZE). The analyses are in sd_poison.jai.

xl_visit_freeze :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag;
    n0 := sd_op(dag, n, 0);
    if sd_is_guaranteed_not_undef_or_poison_all(dag, n0, SD_UNDEF_OR_POISON) return n0;

    // If we have frozen and unfrozen users of N0, update so everything uses N.
    if !sd_is_undef(dag, n0) && !sd_value_has_one_use(dag, n0) {
        frozen := SDValue.{n, 0};
        mark := dag.deleted_log.count;
        // Unfreeze all (possibly nested) uses of N to avoid double deleting N from the CSE map.
        while !sd_use_empty(dag, n) sd_replace_all_uses_with(dag, frozen, n0);
        sd_replace_all_uses_with(dag, n0, frozen);
        // That also updated the use in N, creating a cycle: undo it by mutating the freeze.
        sd_update_node_operands(dag, n, .[n0]);
        for k: mark..dag.deleted_log.count - 1 xl_cmb_remove(c, dag.deleted_log[k].n);
        // Revisit the node.
        xl_cmb_add(c, n);
        return frozen;
    }

    // We currently avoid folding freeze over SRA/SRL (freeze (assert ext) blocking shift simplifications).
    o0 := sd_vopc(dag, n0);
    if o0 == ISD.SRA || o0 == ISD.SRL return SD_NULL;

    // Fold freeze(op(x, ...)) -> op(freeze(x), ...) when op propagates but doesn't produce poison and all but one
    // operand are guaranteed non-poison (or op is a BUILD_VECTOR or similar). (Poison-generating flags are stripped,
    // so they are ignored here.)
    if sd_can_create_undef_or_poison(dag, n0, sd_demand_all_elts(dag, n0), SD_UNDEF_OR_POISON, false) ||
       sd_nvals(dag, n0.node) != 1 || !sd_value_has_one_use(dag, n0) return SD_NULL;
    allow_multiple := o0 == ISD.SELECT_CC || o0 == ISD.SETCC || o0 == ISD.BUILD_VECTOR || o0 == ISD.INSERT_SUBVECTOR ||
                      o0 == ISD.BUILD_PAIR || o0 == ISD.VECTOR_SHUFFLE || o0 == ISD.CONCAT_VECTORS || o0 == ISD.FMUL;
    // Avoid turning a BUILD_VECTOR that can be recognized as "all zeros", "all ones" or "constant" into something that
    // depends on FrozenUndef: pick undef values that keep those properties.
    if o0 == ISD.BUILD_VECTOR {
        saved := dag.cur_order; dag.cur_order = dag.n_order[n0.node]; defer dag.cur_order = saved;   // SDLoc(N0)
        vt := sd_vt(dag, n0);
        if xl_is_build_vector_all_ones(dag, n0) && mvt_is_integer(vt) return sd_get_constant(dag, 0xFFFF_FFFF_FFFF_FFFF, vt);
        if xl_bv_is_constant_int(dag, n0) {
            ops := NewArray(sd_nops(dag, n0.node), SDValue,, allocator = temp);
            for i: 0..ops.count - 1 {
                o := sd_op(dag, n0.node, cast(u32) i);
                ops[i] = ifx sd_is_undef(dag, o) then sd_get_constant(dag, 0, sd_vt(dag, o)) else o;
            }
            return sd_get_build_vector(dag, vt, ops);
        }
    }
    maybe: [..] SDValue; maybe.allocator = temp;
    maybe_nums: [..] u32; maybe_nums.allocator = temp;
    for i: 0..cast(s64) sd_nops(dag, n0.node) - 1 {
        op := sd_op(dag, n0.node, cast(u32) i);
        if sd_is_guaranteed_not_undef_or_poison_all(dag, op, SD_UNDEF_OR_POISON) continue;
        had := maybe.count > 0;
        is_new := true; for maybe if it == op { is_new = false; break; }
        if is_new { array_add(*maybe, op); array_add(*maybe_nums, cast(u32) i); }
        if !had continue;
        // Multiple maybe-poison ops when not allowed - bail out.
        if is_new && !allow_multiple return SD_NULL;
    }
    // (Not finding any maybe-poison operands is fine: the op may create poison only through its flags.)
    for op_no: maybe_nums {
        // N0 can mutate during iteration: refetch the maybe-poison operands via the operand numbers.
        mp := sd_op(dag, sd_op(dag, n, 0).node, op_no);
        // Don't replace every single UNDEF everywhere with frozen UNDEF, though.
        if sd_is_undef(dag, mp) continue;
        // First, freeze each offending operand; then change all other uses of the unfrozen operand to use it.
        saved := dag.cur_order; dag.cur_order = dag.n_order[mp.node];
        frozen_mp := sd_get_node(dag, ISD.FREEZE, sd_vt(dag, mp), mp);
        dag.cur_order = saved;
        mark := dag.deleted_log.count;
        sd_replace_all_uses_with(dag, mp, frozen_mp);
        if sd_vopc(dag, frozen_mp) == ISD.FREEZE && sd_op(dag, frozen_mp.node, 0) == frozen_mp {
            // That also updated the use in the freeze we just created: undo the cycle by mutating the freeze.
            sd_update_node_operands(dag, frozen_mp.node, .[mp]);
        }
        for k: mark..dag.deleted_log.count - 1 xl_cmb_remove(c, dag.deleted_log[k].n);
        // This node has been merged with another.
        if dag.n_opc[n] == ISD.DELETED_NODE return .{n, 0};
    }
    // The whole node may have been updated: re-fetch the operand we're freezing.
    n0 = sd_op(dag, n, 0);
    // Finally, recreate the node from its (now frozen) operands, freezing undef operands.
    ops := NewArray(sd_nops(dag, n0.node), SDValue,, allocator = temp);
    for i: 0..ops.count - 1 {
        op := sd_op(dag, n0.node, cast(u32) i);
        if sd_is_undef(dag, op) op = sd_get_node(dag, ISD.FREEZE, sd_vt(dag, op), op);
        ops[i] = op;
    }
    saved := dag.cur_order; dag.cur_order = dag.n_order[n0.node]; defer dag.cur_order = saved;   // SDLoc(N0)
    if sd_vopc(dag, n0) == ISD.VECTOR_SHUFFLE
        return sd_get_vector_shuffle(dag, sd_vt(dag, n0), ops[0], ops[1], sd_shuffle_mask(dag, n0.node));
    // This strips poison generating flags; contract, reassoc, afn and arcp are preserved.
    safe := dag.n_flags[n0.node] & (SDF_CONTRACT | SDF_REASSOC | SDF_AFN | SDF_ARCP);
    r := sd_get_node_vts(dag, sd_vopc(dag, n0), dag.n_vts[n0.node], ops, safe);
    return .{r.node, n0.res};
}
