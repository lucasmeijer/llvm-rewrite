// DAGCombiner::visitTokenFactor: a two-operand TokenFactor whose one operand chains to the other is that operand;
// otherwise single-use TokenFactor operands are inlined, EntryToken and duplicate operands dropped, and operands
// that are already (chain) predecessors of other operands pruned by a breadth-first walk up the chains.
// Ported from llvm/lib/CodeGen/SelectionDAG/DAGCombiner.cpp (visitTokenFactor, getInputChainForNode,
// TokenFactorInlineLimit = 2048).

XL_TOKEN_FACTOR_INLINE_LIMIT :: 2048;

// getInputChainForNode: the node's chain operand (the first or last operand of type Other, else any), or null
xl_get_input_chain_for_node :: (dag: *Sel_Dag, n: u32) -> SDValue {
    nops := sd_nops(dag, n);
    if nops == 0 return SD_NULL;
    if sd_vt(dag, sd_op(dag, n, 0)) == .Other return sd_op(dag, n, 0);
    if sd_vt(dag, sd_op(dag, n, nops - 1)) == .Other return sd_op(dag, n, nops - 1);
    for i: 1..cast(s64) nops - 2 if sd_vt(dag, sd_op(dag, n, cast(u32) i)) == .Other return sd_op(dag, n, cast(u32) i);
    return SD_NULL;
}

xl_visit_token_factor :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag;
    nops := cast(s64) sd_nops(dag, n);
    // If N has two operands, where one has an input chain equal to the other, the 'other' chain is redundant.
    if nops == 2 {
        op0 := sd_op(dag, n, 0); op1 := sd_op(dag, n, 1);
        if xl_get_input_chain_for_node(dag, op0.node) == op1 return op0;
        if xl_get_input_chain_for_node(dag, op1.node) == op0 return op1;
    }
    // Don't simplify the token factor if the node itself has too many operands.
    if nops > XL_TOKEN_FACTOR_INLINE_LIMIT return SD_NULL;
    // If the sole user is a token factor, we should make sure we have a chance to merge them together.
    if sd_has_one_use(dag, n) {
        for u: sd_users(dag, n) if u != SD_NULL_NODE && dag.n_opc[u] == ISD.TokenFactor xl_cmb_add(c, u);
    }
    tfs: [..] u32; tfs.allocator = temp;       // List of token factors to visit.
    ops: [..] SDValue; ops.allocator = temp;   // Ops for replacing token factor.
    seen_ops: Table(u32, bool); seen_ops.allocator = temp;
    changed := false;
    array_add(*tfs, n);
    i := 0;
    while i < tfs.count {
        defer i += 1;
        // Limit number of nodes to inline, to avoid quadratic compile times. Add the outstanding Token Factors to
        // Ops, otherwise we might drop Ops from the resulting Token Factors.
        if ops.count > XL_TOKEN_FACTOR_INLINE_LIMIT {
            for j: i..tfs.count - 1 array_add(*ops, SDValue.{tfs[j], 0});
            tfs.count = i;   // Drop unprocessed Token Factors from TFs, so we do not add them to the worklist later.
            break;
        }
        tf := tfs[i];
        for k: 0..cast(s64) sd_nops(dag, tf) - 1 {
            op := sd_op(dag, tf, cast(u32) k);
            o := dag.n_opc[op.node];
            if o == ISD.EntryToken {
                // Entry tokens don't need to be added to the list. They are redundant.
                changed = true;
                continue;
            }
            if o == ISD.TokenFactor && sd_value_has_one_use(dag, op) && !array_find(tfs, op.node) {
                // Queue up for processing.
                array_add(*tfs, op.node);
                changed = true;
                continue;
            }
            // Only add if it isn't already in the list.
            if !table_find_pointer(*seen_ops, op.node) { table_set(*seen_ops, op.node, true); array_add(*ops, op); }
            else changed = true;
        }
    }
    // Re-visit inlined Token Factors, to clean them up in case they have been removed. Skip the first Token Factor,
    // as this is the current node.
    for t: 1..tfs.count - 1 xl_cmb_add(c, tfs[t]);

    // Remove Nodes that are chained to another node in the list. Do so by walking up chains breath-first stopping
    // when we've seen another operand. In general we must climb to the EntryNode, but we can exit early if we find
    // all remaining work is associated with just one operand as no further pruning is possible.
    Work :: struct { node: u32; op_number: s64; }
    worklist: [..] Work; worklist.allocator = temp;
    op_work_count: [..] s64; op_work_count.allocator = temp;
    seen_chains: Table(u32, bool); seen_chains.allocator = temp;
    did_prune_ops := false;
    num_left_to_consider := 0;
    for ops {
        array_add(*worklist, .{it.node, num_left_to_consider});
        num_left_to_consider += 1;
        array_add(*op_work_count, 1);
    }
    add_to_worklist :: (cur_idx: s64, op: u32, op_number: s64) #expand {
        // If this is an Op, we can remove the op from the list. Remark any search associated with it as from the
        // current OpNumber.
        if table_find_pointer(*`seen_ops, op) {
            `changed = true;
            `did_prune_ops = true;
            orig := 0;
            while orig < `ops.count && `ops[orig].node != op orig += 1;
            assert(orig != `ops.count, "expected to find TokenFactor Operand");
            // Re-mark worklist from OrigOpNumber to OpNumber
            for w: cur_idx + 1..`worklist.count - 1 if `worklist[w].op_number == orig `worklist[w].op_number = op_number;
            `op_work_count[op_number] += `op_work_count[orig];
            `op_work_count[orig] = 0;
            `num_left_to_consider -= 1;
        }
        // Add if it's a new chain
        if !table_find_pointer(*`seen_chains, op) {
            table_set(*`seen_chains, op, true);
            `op_work_count[op_number] += 1;
            array_add(*`worklist, .{op, op_number});
        }
    }
    w := 0;
    while w < worklist.count && w < 1024 {
        defer w += 1;
        // We need at least be consider at least 2 Ops to prune.
        if num_left_to_consider <= 1 break;
        cur := worklist[w].node;
        cur_op := worklist[w].op_number;
        assert(op_work_count[cur_op] > 0, "Node should not appear in worklist");
        co := dag.n_opc[cur];
        if co == ISD.EntryToken {
            // Hitting EntryToken is the only way for the search to terminate without hitting another operand's
            // search. Prevent us from marking this operand considered.
            num_left_to_consider += 1;
        } else if co == ISD.TokenFactor {
            for k: 0..cast(s64) sd_nops(dag, cur) - 1 add_to_worklist(w, sd_op(dag, cur, cast(u32) k).node, cur_op);
        } else if co == ISD.LIFETIME_START || co == ISD.LIFETIME_END || co == ISD.CopyFromReg || co == ISD.CopyToReg {
            add_to_worklist(w, sd_op(dag, cur, 0).node, cur_op);
        } else if dag.n_mmo[cur] != NONE && !sd_is_machine_opcode(co) {
            // a MemSDNode: its chain is operand 0
            add_to_worklist(w, sd_op(dag, cur, 0).node, cur_op);
        }
        op_work_count[cur_op] -= 1;
        if op_work_count[cur_op] == 0 num_left_to_consider -= 1;
    }
    // If we've changed things around then replace token factor.
    if !changed return SD_NULL;
    // The entry token is the only possible outcome.
    if ops.count == 0 return dag.entry;
    saved := dag.cur_order; dag.cur_order = dag.n_order[n]; defer dag.cur_order = saved;   // SDLoc(N)
    if did_prune_ops {
        pruned: [..] SDValue; pruned.allocator = temp;
        for ops if !table_find_pointer(*seen_chains, it.node) array_add(*pruned, it);
        return sd_get_token_factor(dag, pruned);
    }
    return sd_get_token_factor(dag, ops);
}
