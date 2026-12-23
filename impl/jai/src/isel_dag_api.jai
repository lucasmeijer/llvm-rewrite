// The SelectionDAG operations instruction selection uses, as thin `isel_*` wrappers over sd_*.jai (jai_cg_sdag's
// Sel_Dag). The matcher, the X86 selector and the scheduler only talk to the DAG through these, so a change in
// Sel_Dag's layout is a change here only.

ISEL_NO_NODE : u32 : SD_NULL_NODE;
ISEL_NULL_SDV :: SDValue.{node = SD_NULL_NODE, res = 0};

Isel_VT_List :: u32;   // interned SDVTList id (sd_get_vt_list)

isel_is_null :: inline (v: SDValue) -> bool { return v.node == SD_NULL_NODE; }
isel_sdv_eq :: inline (a: SDValue, b: SDValue) -> bool { return a.node == b.node && a.res == b.res; }

isel_opcode :: inline (dag: *Sel_Dag, n: u32) -> u32 { return dag.n_opc[n]; }
isel_is_machine_opcode :: inline (opc: u32) -> bool { return sd_is_machine_opcode(opc); }
isel_node_id :: inline (dag: *Sel_Dag, n: u32) -> s32 { return dag.n_id[n]; }
isel_set_node_id :: inline (dag: *Sel_Dag, n: u32, id: s32) { dag.n_id[n] = id; }
isel_num_operands :: inline (dag: *Sel_Dag, n: u32) -> u32 { return cast(u32) sd_nops(dag, n); }
isel_operand :: inline (dag: *Sel_Dag, n: u32, i: u32) -> SDValue { return sd_op(dag, n, i); }
isel_num_values :: inline (dag: *Sel_Dag, n: u32) -> u32 { return cast(u32) sd_nvals(dag, n); }
isel_node_vt :: inline (dag: *Sel_Dag, n: u32, i: u32) -> MVT { return sd_node_vt(dag, n, i); }
isel_value_type :: inline (dag: *Sel_Dag, v: SDValue) -> MVT { return sd_node_vt(dag, v.node, v.res); }
isel_node_vt_list :: inline (dag: *Sel_Dag, n: u32) -> Isel_VT_List { return dag.n_vts[n]; }
isel_get_vt_list :: (dag: *Sel_Dag, vts: [] MVT) -> Isel_VT_List { return sd_get_vt_list_arr(dag, vts); }
isel_pointer_ty :: inline (st: *Isel_State) -> MVT { return .i64; }   // x86-64 only

isel_use_empty :: inline (dag: *Sel_Dag, n: u32) -> bool { return sd_use_empty(dag, n); }
isel_value_has_one_use :: inline (dag: *Sel_Dag, v: SDValue) -> bool { return sd_value_has_one_use(dag, v); }
// The distinct user nodes of n (SDNode::users(), with repeats as LLVM iterates uses)
isel_users :: (dag: *Sel_Dag, n: u32) -> [] u32 {
    // handles (HandleSDNode) are use rows owned by no node: skip them
    c := 0;
    u := dag.n_first_use[n];
    while u != SD_NULL_NODE { c += 1; u = dag.uses[u].next; }
    out: [] u32;
    if c == 0 return out;
    out.data = cast(*u32) alloc(c * size_of(u32),, temp);   // (sized once: no growth)
    u = dag.n_first_use[n];
    while u != SD_NULL_NODE { if dag.uses[u].user != SD_NULL_NODE { out.data[out.count] = dag.uses[u].user; out.count += 1; } u = dag.uses[u].next; }
    return out;
}
// More than one use of a non-chain value of n (CheckFoldableChainNode)
isel_num_non_chain_uses_exceeds_one :: (dag: *Sel_Dag, n: u32) -> bool {
    k := 0;
    u := dag.n_first_use[n];
    while u != SD_NULL_NODE {
        if sd_node_vt(dag, n, dag.uses[u].res) != .Other { k += 1; if k > 1 return true; }
        u = dag.uses[u].next;
    }
    return false;
}
// SDNode::isOnlyUserOf: every use of def is by user (and there is at least one)
isel_is_only_user_of :: (dag: *Sel_Dag, user: u32, def: u32) -> bool {
    seen := false;
    u := dag.n_first_use[def];
    while u != SD_NULL_NODE {
        if dag.uses[u].user != user return false;
        seen = true;
        u = dag.uses[u].next;
    }
    return seen;
}
// SDNode::getGluedUser: the user of the glue result
isel_glued_user :: (dag: *Sel_Dag, n: u32) -> u32 {
    nv := sd_nvals(dag, n);
    if nv == 0 || sd_node_vt(dag, n, nv - 1) != .Glue return SD_NULL_NODE;
    u := dag.n_first_use[n];
    while u != SD_NULL_NODE {
        if dag.uses[u].res == nv - 1 && dag.uses[u].user != SD_NULL_NODE return dag.uses[u].user;
        u = dag.uses[u].next;
    }
    return SD_NULL_NODE;
}
// SDValue::isOperandOf
isel_is_operand_of :: (dag: *Sel_Dag, v: SDValue, user: u32) -> bool {
    for i: 0..(cast(s64) sd_nops(dag, user)) - 1 if sd_op(dag, user, cast(u32) i) == v return true;
    return false;
}
isel_has_any_use_of_value :: (dag: *Sel_Dag, n: u32, res: u32) -> bool {
    u := dag.n_first_use[n];
    while u != SD_NULL_NODE { if dag.uses[u].res == res return true; u = dag.uses[u].next; }
    return false;
}
isel_register_of :: inline (dag: *Sel_Dag, n: u32) -> u32 { return sd_reg(dag, n); }
isel_is_virtual_reg :: inline (r: u32) -> bool { return (r & 0x8000_0000) != 0; }
// The register mask operand of a node, if any (getNodeRegMask)
isel_node_reg_mask :: (dag: *Sel_Dag, n: u32) -> [] u32 {
    for i: 0..(cast(s64) sd_nops(dag, n)) - 1 {
        op := sd_op(dag, n, cast(u32) i);
        if dag.n_opc[op.node] == ISD.RegisterMask return sd_reg_mask(dag, op.node);
    }
    return .[];
}
// SDNode::hasPredecessorHelper: is n reachable (through operands) from the worklist? (SelectionDAGNodes.h)
isel_has_predecessor_helper :: (dag: *Sel_Dag, n: u32, visited: *Table(u32, bool), worklist: *[..] u32, max_steps: s64, topological_prune: bool) -> bool {
    deferred: [..] u32;
    deferred.allocator = temp;
    if table_find_pointer(visited, n) return true;
    // Node Id's are assigned in topological order (> 0); during selection unselected successors of selected nodes
    // get negated ids, so pruning is restricted to positive ids. If we invalidated the id, reconstruct it.
    n_id := dag.n_id[n];
    if n_id < -1 n_id = -(n_id + 1);
    found := false;
    while worklist.count {
        m := pop(worklist);
        m_id := dag.n_id[m];
        if topological_prune && dag.n_opc[m] != ISD.TokenFactor && n_id > 0 && m_id > 0 && m_id < n_id {
            array_add(*deferred, m);
            continue;
        }
        for i: 0..(cast(s64) sd_nops(dag, m)) - 1 {
            op := sd_op(dag, m, cast(u32) i).node;
            if !table_find_pointer(visited, op) {
                table_set(visited, op, true);
                array_add(worklist, op);
            }
            if op == n found = true;
        }
        if found break;
        if max_steps != 0 && visited.count >= max_steps break;
    }
    // Push deferred nodes back on worklist.
    for deferred array_add(worklist, it);
    // If we bailed early, conservatively return found.
    if max_steps != 0 && visited.count >= max_steps return true;
    return found;
}

isel_rauw_value :: (dag: *Sel_Dag, f: SDValue, t: SDValue) { sd_replace_all_uses_with(dag, f, t); }
isel_rauw_node :: (dag: *Sel_Dag, f: u32, t: u32) { sd_rauw_node(dag, f, t); }
isel_remove_dead_node :: (dag: *Sel_Dag, n: u32) { sd_remove_dead_node(dag, n); }
isel_remove_dead_nodes :: (dag: *Sel_Dag, ns: [] u32) {
    h := sd_handle_begin(dag, dag.root);
    dead: [..] u32; dead.allocator = temp;
    array_copy(*dead, ns);
    sd_remove_dead_nodes_list(dag, *dead);
    dag.root = sd_handle_end(dag, h);
}
isel_morph_node_to :: (dag: *Sel_Dag, n: u32, opc: u32, vts: Isel_VT_List, ops: [] SDValue) -> u32 { return sd_morph_node_to(dag, n, opc, vts, ops); }
isel_select_node_to :: (dag: *Sel_Dag, n: u32, machine_opc: u32, vts: Isel_VT_List, ops: [] SDValue) -> u32 { return sd_select_node_to(dag, n, machine_opc, vts, ops); }
// getMachineNode with SDLoc(at)
isel_get_machine_node :: (dag: *Sel_Dag, machine_opc: u32, at: u32, vts: Isel_VT_List, ops: [] SDValue) -> u32 {
    dag.cur_order = dag.n_order[at];
    return sd_get_machine_node(dag, machine_opc, vts, ops);
}
isel_entry_node :: (dag: *Sel_Dag) -> SDValue { return sd_get_entry_node(dag); }
isel_root :: (dag: *Sel_Dag) -> SDValue { return dag.root; }
isel_set_root :: (dag: *Sel_Dag, v: SDValue) { sd_set_root(dag, v); }
isel_get_token_factor :: (dag: *Sel_Dag, at: u32, ops: [] SDValue) -> SDValue {
    dag.cur_order = dag.n_order[at];
    return sd_get_token_factor(dag, ops);
}
isel_get_signed_target_constant :: (dag: *Sel_Dag, val: s64, at: u32, vt: MVT) -> SDValue {
    dag.cur_order = dag.n_order[at];
    return sd_get_target_constant(dag, val, vt);
}
isel_get_target_constant_from :: (dag: *Sel_Dag, c: SDValue, at: u32) -> SDValue {
    dag.cur_order = dag.n_order[at];
    return sd_get_constant(dag, dag.n_aux[c.node], isel_value_type(dag, c), is_target = true, hi = dag.n_aux2[c.node]);
}
isel_get_target_constant_fp_from :: (dag: *Sel_Dag, c: SDValue, at: u32) -> SDValue {
    dag.cur_order = dag.n_order[at];
    return sd_get_constant_fp(dag, sd_const_fp_value(dag, c.node), isel_value_type(dag, c), is_target = true);
}
isel_get_register :: (dag: *Sel_Dag, reg: u32, vt: MVT) -> SDValue { return sd_get_register(dag, reg, vt); }
isel_get_copy_to_reg_glued :: (dag: *Sel_Dag, chain: SDValue, at: u32, reg: u32, v: SDValue, glue: SDValue) -> SDValue {
    dag.cur_order = dag.n_order[at];
    return sd_get_copy_to_reg_glued(dag, chain, reg, v, glue);
}

isel_is_constant :: inline (dag: *Sel_Dag, n: u32) -> bool {
    o := dag.n_opc[n];
    return o == ISD.Constant || o == ISD.TargetConstant;
}
// ConstantSDNode::getZExtValue (n_aux holds the zero-extended value)
isel_constant_zext :: inline (dag: *Sel_Dag, n: u32) -> u64 { return dag.n_aux[n]; }
// APInt::trySExtValue of a ConstantSDNode
isel_constant_try_sext :: (dag: *Sel_Dag, n: u32) -> s64, bool {
    bits := mvt_size_in_bits(sd_node_vt(dag, n, 0));
    if bits > 64 return 0, false;
    return isel_sign_extend64(cast,no_check(s64) dag.n_aux[n], bits), true;
}
isel_cond_code :: inline (dag: *Sel_Dag, n: u32) -> u32 { return cast(u32) dag.n_aux[n]; }
isel_vtsdnode_vt :: inline (dag: *Sel_Dag, n: u32) -> MVT { return cast(MVT) dag.n_aux[n]; }
// FIXME: computeKnownBits is not available to isel yet: CheckAndMask/CheckOrMask only accept exact masks.
isel_masked_value_is_zero :: (st: *Isel_State, v: SDValue, mask: u64) -> bool { return sd_masked_value_is_zero(st.dag, v, mask); }
isel_known_ones :: (st: *Isel_State, v: SDValue) -> u64 { return sd_compute_known_bits(st.dag, v).one; }
// ISD::isConstantSplatVectorAllOnes / AllZeros (BUILD_VECTOR through bitcasts; SPLAT_VECTOR is not formed on x86)
isel_is_constant_splat_vector_all_ones :: (dag: *Sel_Dag, n: u32) -> bool {
    if dag.n_opc[n] == ISD.SPLAT_VECTOR isel_fatal("unsupported: SPLAT_VECTOR in instruction selection");
    return xl_is_build_vector_all_ones(dag, .{n, 0});
}
isel_is_constant_splat_vector_all_zeros :: (dag: *Sel_Dag, n: u32) -> bool {
    if dag.n_opc[n] == ISD.SPLAT_VECTOR isel_fatal("unsupported: SPLAT_VECTOR in instruction selection");
    return xl_is_build_vector_all_zeros(dag, .{n, 0});
}

isel_is_mem_node :: (dag: *Sel_Dag, n: u32) -> bool { return sd_is_mem_opcode(dag.n_opc[n]); }
isel_append_memoperands :: (dag: *Sel_Dag, n: u32, out: *[..] u32) { array_add(out, dag.n_mmo[n]); }
isel_mmo_is_load :: (dag: *Sel_Dag, mmo: u32) -> bool { return (dag.mmos[mmo].flags & SD_MMO_LOAD) != 0; }
isel_mmo_is_store :: (dag: *Sel_Dag, mmo: u32) -> bool { return (dag.mmos[mmo].flags & SD_MMO_STORE) != 0; }
isel_set_node_mem_refs :: (dag: *Sel_Dag, n: u32, mmos: [] u32) { sd_set_node_mem_refs(dag, n, mmos); }

// SelectionDAGISel::mayRaiseFPException: strict FP nodes, or machine nodes whose MCID says so
isel_may_raise_fp_exception :: (dag: *Sel_Dag, n: u32) -> bool {
    o := dag.n_opc[n];
    if sd_is_machine_opcode(o) return mcid_has(~o, MCID.MayRaiseFPException);
    return isel_is_strict_fp_opcode(o);
}
isel_has_no_fp_except :: (dag: *Sel_Dag, n: u32) -> bool { return (dag.n_flags[n] & SDF_NOFPEXCEPT) != 0; }
isel_set_no_fp_except :: (dag: *Sel_Dag, n: u32) { dag.n_flags[n] |= SDF_NOFPEXCEPT; }
// SDNode::isStrictFPOpcode (the STRICT_* opcodes are contiguous in ISDOpcodes.h only partly: list them)
isel_is_strict_fp_opcode :: (opc: u32) -> bool {
    if opc == ISD.STRICT_FSETCC || opc == ISD.STRICT_FSETCCS return true;
    if opc >= ISD.STRICT_FADD && opc <= ISD.STRICT_FP_EXTEND return true;
    return false;
}

// Deletion log (replaces DAGUpdateListener::NodeDeleted)
isel_deleted_mark :: inline (dag: *Sel_Dag) -> s64 { return dag.deleted_log.count; }
isel_deleted_since :: inline (dag: *Sel_Dag, mark: s64) -> [] type_of(dag.deleted_log[0]) {
    r := dag.deleted_log;
    r.data += mark;
    r.count -= mark;
    return r;
}

isel_assign_topological_order :: (dag: *Sel_Dag) -> s64 { return sd_assign_topological_order(dag); }
isel_all_nodes_first :: inline (dag: *Sel_Dag) -> u32 { return dag.first; }
isel_all_nodes_next :: inline (dag: *Sel_Dag, n: u32) -> u32 { return dag.n_next[n]; }
// the node before `pos` in AllNodes (pos == SD_NULL_NODE means the end of the list)
isel_all_nodes_prev :: inline (dag: *Sel_Dag, pos: u32) -> u32 {
    if pos == SD_NULL_NODE return dag.last;
    return dag.n_prev[pos];
}
isel_get_isel_position :: inline (dag: *Sel_Dag) -> u32 { return dag.isel_pos; }
isel_set_isel_position :: inline (dag: *Sel_Dag, n: u32) { dag.isel_pos = n; }
isel_make_handle :: (dag: *Sel_Dag, v: SDValue) -> u32 { return sd_make_handle(dag, v); }
isel_handle_value :: (dag: *Sel_Dag, h: u32) -> SDValue { return sd_handle_value(dag, h); }
isel_remove_handle :: (dag: *Sel_Dag, h: u32) { sd_remove_handle(dag, h); }
