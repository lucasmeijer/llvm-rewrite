// SelectionDAGISel's table-driven matcher: SelectCodeCommon (the OPC_* interpreter over the TableGen'd X86
// MatcherTable, X86_MATCHER_TABLE in cgt_x86_isel.jai), its helpers (IsPredicateKnownToFail, UpdateChains,
// HandleMergeInputChains, MorphNode, CheckAndMask/CheckOrMask, IsLegalToFold/findNonImmUse) and
// DoInstructionSelection.
// Ported from llvm/lib/CodeGen/SelectionDAG/SelectionDAGISel.cpp (LLVM 23.1.5) and
// llvm/include/llvm/CodeGen/SelectionDAGISel.h.
//
// Numbering: the matcher table stores LLVM's raw numbers (ISD/X86ISD opcodes, X86 machine opcodes, MVTs, ISD
// CondCodes, physical registers); the DAG (sd_*) uses the same numbering (cgt_isd.jai, cgt_vt.jai), so no
// translation happens here.
//
// DAG access goes through the small `isel_*` adaptor procedures at the top of this file, so that the interpreter
// does not depend on the exact shape of Sel_Dag (sd_*.jai).
//
// LLVM's DAGUpdateListeners (MatchStateUpdater, the NodeDeleted lambdas in UpdateChains/MorphNode, ISelUpdater)
// are replaced by the DAG's append-only deletion log (isel_deleted_mark / isel_deleted_since), scanned after the
// operation that may delete nodes. Same effect, no callbacks.

// ---------------------------------------------------------------- matcher flags (SelectionDAGISel.h)

OPFL_None        : u32 : 0;
OPFL_Chain       : u32 : 1;
OPFL_GlueInput   : u32 : 2;
OPFL_GlueOutput  : u32 : 4;
OPFL_MemRefs     : u32 : 8;
OPFL_VariadicInfo : u32 : 15 << 4;

isel_num_fixed_from_variadic_info :: inline (flags: u32) -> s64 { return cast(s64) ((flags & OPFL_VariadicInfo) >> 4) - 1; }

// ---------------------------------------------------------------- state

Isel_Recorded :: struct { v: SDValue; parent: u32; }

Isel_Match_Scope :: struct {
    fail_index: s64;
    ns_off: s64;              // the saved NodeStack: isel_scratch saved_stacks[ns_off .. ns_off + ns_count - 1]
    ns_count: s64;
    num_recorded: s64;
    num_matched_mem_refs: s64;
    input_chain: SDValue;
    input_glue: SDValue;
    has_chain_nodes_matched: bool;
}

// SelectionDAGISel's per-function state (the parts the matcher uses).
// SelectCodeCommon's OpcodeOffset cache (by opcode: table index of its case). LLVM keeps it in the
// SelectionDAGISel object, computed once; it depends only on the matcher table, so it is global here.
isel_opcode_offset: [..] u32;

Isel_State :: struct {
    dag: *Sel_Dag;
    opt_level: s32;                // CodeGenOptLevel: 0 = None
    dag_size: s64;                 // DAGSize (from AssignTopologicalOrder)
    sub: *X86_Pattern_Pred_Ctx;    // subtarget + function facts for pattern predicates
}

// ---------------------------------------------------------------- table decoding

// GetVBR: decode a vbr encoding whose top bit is set
isel_get_vbr :: inline (val_in: u64, table: [] u8, idx: *s64) -> u64 {
    val := val_in & 127;
    shift: u64 = 7;
    while true {
        next := cast(u64) table[idx.*];
        idx.* += 1;
        val |= (next & 127) << shift;
        shift += 7;
        if !(next & 128) break;
    }
    return val;
}

isel_get_signed_vbr :: inline (table: [] u8, idx: *s64) -> s64 {
    val: u64 = 0;
    shift: u64 = 0;
    next: u64;
    while true {
        next = cast(u64) table[idx.*];
        idx.* += 1;
        val |= (next & 127) << shift;
        shift += 7;
        if !(next & 128) break;
    }
    if shift < 64 && (next & 0x40) val |= (cast(u64) 0xFFFF_FFFF_FFFF_FFFF) << shift;
    return cast,no_check(s64) val;
}

isel_get_simple_vt :: inline (table: [] u8, idx: *s64) -> MVT {
    vt := cast(u64) table[idx.*];
    idx.* += 1;
    if vt & 128 vt = isel_get_vbr(vt, table, idx);
    return cast(MVT) vt;
}

isel_get_hw_mode_vt :: inline (st: *Isel_State, table: [] u8, idx: *s64) -> MVT {
    i := table[idx.*];
    idx.* += 1;
    return isel_value_type_for_hw_mode(i);
}

isel_get_u8 :: inline (table: [] u8, idx: *s64) -> u32 { v := cast(u32) table[idx.*]; idx.* += 1; return v; }
isel_get_u16 :: inline (table: [] u8, idx: *s64) -> u32 {
    v := (cast(u32) table[idx.*]) | ((cast(u32) table[idx.*+1]) << 8);
    idx.* += 2;
    return v;
}

// ---------------------------------------------------------------- check helpers

isel_check_same :: (table: [] u8, idx: *s64, n: SDValue, rec: [] Isel_Recorded) -> bool {
    rec_no := isel_get_u8(table, idx);
    assert(rec_no < rec.count, "Invalid CheckSame");
    return isel_sdv_eq(n, rec[rec_no].v);
}

isel_check_child_same :: (st: *Isel_State, table: [] u8, idx: *s64, n: SDValue, rec: [] Isel_Recorded, child: u32) -> bool {
    if child >= isel_num_operands(st.dag, n.node) return false;
    return isel_check_same(table, idx, isel_operand(st.dag, n.node, child), rec);
}

isel_check_pattern_predicate :: (st: *Isel_State, opcode: u32, table: [] u8, idx: *s64) -> bool {
    two_byte := opcode == OPC.CheckPatternPredicateTwoByte;
    pred_no: u32;
    if two_byte || opcode == OPC.CheckPatternPredicate pred_no = isel_get_u8(table, idx);
    else pred_no = opcode - OPC.CheckPatternPredicate0;
    if two_byte pred_no |= isel_get_u8(table, idx) << 8;
    return x86_isel_check_pattern_predicate(st, pred_no);
}

isel_check_node_predicate :: (st: *Isel_State, opcode: u32, table: [] u8, idx: *s64, op: SDValue) -> bool {
    pred_no: u32;
    if opcode == OPC.CheckPredicate pred_no = isel_get_u8(table, idx);
    else pred_no = opcode - OPC.CheckPredicate0;
    return x86_isel_check_node_predicate(st, op, pred_no);
}

isel_check_opcode :: (st: *Isel_State, table: [] u8, idx: *s64, n: u32) -> bool {
    opc := isel_get_u16(table, idx);
    return isel_opcode(st.dag, n) == opc;
}

isel_check_type :: (st: *Isel_State, vt: MVT, n: SDValue) -> bool {
    nvt := isel_value_type(st.dag, n);
    if nvt == vt return true;
    return vt == .iPTR && nvt == isel_pointer_ty(st);
}

isel_check_child_type :: (st: *Isel_State, vt: MVT, n: SDValue, child: u32) -> bool {
    if child >= isel_num_operands(st.dag, n.node) return false;
    return isel_check_type(st, vt, isel_operand(st.dag, n.node, child));
}

isel_check_cond_code :: (st: *Isel_State, table: [] u8, idx: *s64, n: SDValue) -> bool {
    cc := isel_get_u8(table, idx);
    return isel_cond_code(st.dag, n.node) == cc;
}

isel_check_child2_cond_code :: (st: *Isel_State, table: [] u8, idx: *s64, n: SDValue) -> bool {
    if 2 >= isel_num_operands(st.dag, n.node) return false;
    return isel_check_cond_code(st, table, idx, isel_operand(st.dag, n.node, 2));
}

isel_check_value_type :: (st: *Isel_State, table: [] u8, idx: *s64, n: SDValue) -> bool {
    vt := isel_get_simple_vt(table, idx);
    nvt := isel_vtsdnode_vt(st.dag, n.node);
    if nvt == vt return true;
    return vt == .iPTR && nvt == isel_pointer_ty(st);
}

isel_check_integer :: (st: *Isel_State, table: [] u8, idx: *s64, n: SDValue) -> bool {
    val := isel_get_signed_vbr(table, idx);
    if !isel_is_constant(st.dag, n.node) return false;
    c, ok := isel_constant_try_sext(st.dag, n.node);
    return ok && c == val;
}

isel_check_child_integer :: (st: *Isel_State, table: [] u8, idx: *s64, n: SDValue, child: u32) -> bool {
    if child >= isel_num_operands(st.dag, n.node) return false;
    return isel_check_integer(st, table, idx, isel_operand(st.dag, n.node, child));
}

isel_check_and_imm :: (st: *Isel_State, table: [] u8, idx: *s64, n: SDValue) -> bool {
    val := cast(u64) isel_get_u8(table, idx);
    if val & 128 val = isel_get_vbr(val, table, idx);
    if isel_opcode(st.dag, n.node) != ISD.AND return false;
    rhs := isel_operand(st.dag, n.node, 1);
    if !isel_is_constant(st.dag, rhs.node) return false;
    return isel_check_and_mask(st, isel_operand(st.dag, n.node, 0), rhs.node, cast,no_check(s64) val);
}

isel_check_or_imm :: (st: *Isel_State, table: [] u8, idx: *s64, n: SDValue) -> bool {
    val := cast(u64) isel_get_u8(table, idx);
    if val & 128 val = isel_get_vbr(val, table, idx);
    if isel_opcode(st.dag, n.node) != ISD.OR return false;
    rhs := isel_operand(st.dag, n.node, 1);
    if !isel_is_constant(st.dag, rhs.node) return false;
    return isel_check_or_mask(st, isel_operand(st.dag, n.node, 0), rhs.node, cast,no_check(s64) val);
}

// SelectionDAGISel::CheckAndMask: the AND's RHS (rhs_node) and the pattern's desired mask
isel_check_and_mask :: (st: *Isel_State, lhs: SDValue, rhs_node: u32, desired: s64) -> bool {
    actual := isel_constant_zext(st.dag, rhs_node);
    bits := mvt_size_in_bits(isel_value_type(st.dag, lhs));
    m := isel_low_mask(bits);
    a := actual & m; d := (cast,no_check(u64) desired) & m;
    if a == d return true;
    // If the actual mask exactly matches, success!  Otherwise, the desired mask must be a subset of it.
    if (a & ~d) != 0 return false;
    // Otherwise, the DAG Combiner may have proven that the value coming in is either already zero or is not
    // demanded. Check for known zero input bits.
    needed := d & ~a;
    if isel_masked_value_is_zero(st, lhs, needed) return true;
    return false;
}

// SelectionDAGISel::CheckOrMask
isel_check_or_mask :: (st: *Isel_State, lhs: SDValue, rhs_node: u32, desired: s64) -> bool {
    actual := isel_constant_zext(st.dag, rhs_node);
    bits := mvt_size_in_bits(isel_value_type(st.dag, lhs));
    m := isel_low_mask(bits);
    a := actual & m; d := (cast,no_check(u64) desired) & m;
    if a == d return true;
    if (a & ~d) != 0 return false;
    needed := d & ~a;
    known_one := isel_known_ones(st, lhs) & m;
    if (needed & known_one) == needed return true;
    return false;
}

isel_low_mask :: inline (bits: u64) -> u64 { if bits >= 64 return 0xFFFF_FFFF_FFFF_FFFF; return ((cast(u64) 1) << bits) - 1; }

// IsPredicateKnownToFail: evaluate a predicate opcode at the start of a scope child without pushing a scope.
// Returns the new index; result.* = true when the predicate fails. Unknown opcodes leave the index on the opcode.
isel_is_predicate_known_to_fail :: (st: *Isel_State, table: [] u8, index_in: s64, n: SDValue, result: *bool, rec: [] Isel_Recorded) -> s64 {
    index := index_in;
    opcode := isel_get_u8(table, *index);
    if opcode == OPC.CheckSame { result.* = !isel_check_same(table, *index, n, rec); return index; }
    if opcode >= OPC.CheckChild0Same && opcode <= OPC.CheckChild3Same {
        result.* = !isel_check_child_same(st, table, *index, n, rec, opcode - OPC.CheckChild0Same);
        return index;
    }
    if opcode >= OPC.CheckPatternPredicate && opcode <= OPC.CheckPatternPredicateTwoByte {
        result.* = !isel_check_pattern_predicate(st, opcode, table, *index);
        return index;
    }
    if opcode >= OPC.CheckPredicate && opcode <= OPC.CheckPredicate7 {
        result.* = !isel_check_node_predicate(st, opcode, table, *index, n);
        return index;
    }
    if opcode == OPC.CheckOpcode { result.* = !isel_check_opcode(st, table, *index, n.node); return index; }
    if opcode == OPC.CheckType || opcode == OPC.CheckTypeI32 || opcode == OPC.CheckTypeI64 ||
       opcode == OPC.CheckTypeByHwMode || opcode == OPC.CheckTypeByHwMode0 {
        vt: MVT;
        if opcode == {
            case OPC.CheckTypeI32;      vt = .i32;
            case OPC.CheckTypeI64;      vt = .i64;
            case OPC.CheckTypeByHwMode; vt = isel_get_hw_mode_vt(st, table, *index);
            case OPC.CheckTypeByHwMode0; vt = isel_value_type_for_hw_mode(0);
            case;                       vt = isel_get_simple_vt(table, *index);
        }
        result.* = !isel_check_type(st, vt, n);
        return index;
    }
    if opcode == OPC.CheckTypeRes || opcode == OPC.CheckTypeResByHwMode {
        res := isel_get_u8(table, *index);
        vt := ifx opcode == OPC.CheckTypeResByHwMode then isel_get_hw_mode_vt(st, table, *index) else isel_get_simple_vt(table, *index);
        result.* = !isel_check_type(st, vt, SDValue.{n.node, res});
        return index;
    }
    if opcode >= OPC.CheckChild0Type && opcode <= OPC.CheckChild7TypeByHwMode0 {
        vt, child := isel_decode_child_type(st, opcode, table, *index);
        result.* = !isel_check_child_type(st, vt, n, child);
        return index;
    }
    if opcode == OPC.CheckCondCode { result.* = !isel_check_cond_code(st, table, *index, n); return index; }
    if opcode == OPC.CheckChild2CondCode { result.* = !isel_check_child2_cond_code(st, table, *index, n); return index; }
    if opcode == OPC.CheckValueType { result.* = !isel_check_value_type(st, table, *index, n); return index; }
    if opcode == OPC.CheckInteger { result.* = !isel_check_integer(st, table, *index, n); return index; }
    if opcode >= OPC.CheckChild0Integer && opcode <= OPC.CheckChild4Integer {
        result.* = !isel_check_child_integer(st, table, *index, n, opcode - OPC.CheckChild0Integer);
        return index;
    }
    if opcode == OPC.CheckAndImm { result.* = !isel_check_and_imm(st, table, *index, n); return index; }
    if opcode == OPC.CheckOrImm { result.* = !isel_check_or_imm(st, table, *index, n); return index; }
    result.* = false;
    return index - 1;   // Could not evaluate this predicate.
}

// The CheckChildNType* family (plain, I32, I64, ByHwMode, ByHwMode0): VT and child number.
isel_decode_child_type :: (st: *Isel_State, opcode: u32, table: [] u8, idx: *s64) -> MVT, u32 {
    if opcode >= OPC.CheckChild0TypeI32 && opcode <= OPC.CheckChild7TypeI32 return .i32, opcode - OPC.CheckChild0TypeI32;
    if opcode >= OPC.CheckChild0TypeI64 && opcode <= OPC.CheckChild7TypeI64 return .i64, opcode - OPC.CheckChild0TypeI64;
    if opcode >= OPC.CheckChild0TypeByHwMode && opcode <= OPC.CheckChild7TypeByHwMode
        return isel_get_hw_mode_vt(st, table, idx), opcode - OPC.CheckChild0TypeByHwMode;
    if opcode >= OPC.CheckChild0TypeByHwMode0 && opcode <= OPC.CheckChild7TypeByHwMode0
        return isel_value_type_for_hw_mode(0), opcode - OPC.CheckChild0TypeByHwMode0;
    return isel_get_simple_vt(table, idx), opcode - OPC.CheckChild0Type;
}

// ---------------------------------------------------------------- node-id invariant (SelectionDAGISel.cpp)

// EnforceNodeIdInvariant: all users of a node that is going to be selected have invalidated (negative) ids.
isel_enforce_node_id_invariant :: (st: *Isel_State, node: u32) {
    dag := st.dag;
    work: [..] u32;
    work.allocator = temp;
    array_add(*work, node);
    while work.count {
        n := pop(*work);
        // (the users in use-list order, walked in place: isel_users would copy them)
        r := dag.n_first_use[n];
        while r != SD_NULL_NODE {
            u := dag.uses[r].user;
            r = dag.uses[r].next;
            if u == SD_NULL_NODE continue;   // a handle
            uid := isel_node_id(dag, u);
            if uid > 0 {
                isel_invalidate_node_id(st, u);
                array_add(*work, u);
            }
        }
    }
}

isel_invalidate_node_id :: (st: *Isel_State, n: u32) {
    isel_set_node_id(st.dag, n, -(isel_node_id(st.dag, n) + 1));
}

isel_get_uninvalidated_node_id :: (st: *Isel_State, n: u32) -> s32 {
    id := isel_node_id(st.dag, n);
    if id < -1 return -(id + 1);
    return id;
}

// ReplaceUses (SelectionDAGISel.h): RAUW + EnforceNodeIdInvariant on the replacement
isel_replace_uses :: (st: *Isel_State, f: SDValue, t: SDValue) {
    isel_rauw_value(st.dag, f, t);
    isel_enforce_node_id_invariant(st, t.node);
}

// ReplaceUses(SDNode *F, SDNode *T)
isel_replace_uses_node :: (st: *Isel_State, f: u32, t: u32) {
    isel_rauw_node(st.dag, f, t);
    isel_enforce_node_id_invariant(st, t);
}

// ReplaceNode: replace all uses of F with T, then remove F
isel_replace_node :: (st: *Isel_State, f: u32, t: u32) {
    isel_rauw_node(st.dag, f, t);
    isel_enforce_node_id_invariant(st, t);
    isel_remove_dead_node(st.dag, f);
}

// ---------------------------------------------------------------- chains

// UpdateChains: after a match, rewrite uses of the matched interior chain results to the new chain.
isel_update_chains :: (st: *Isel_State, node_to_match: u32, input_chain: SDValue, chain_nodes: *[..] u32, is_morph_node_to: bool) {
    dag := st.dag;
    now_dead: [..] u32;
    now_dead.allocator = temp;
    if chain_nodes.count {
        assert(!isel_is_null(input_chain), "Matched input chains but didn't produce a chain");
        i := 0;
        while i < chain_nodes.count {
            defer i += 1;
            chain_node := chain_nodes.*[i];
            if chain_node == ISEL_NO_NODE continue;
            assert(isel_opcode(dag, chain_node) != ISD.DELETED_NODE, "Deleted node left in chain");
            if chain_node == node_to_match && is_morph_node_to continue;
            nv := isel_num_values(dag, chain_node);
            chain_val := SDValue.{chain_node, nv - 1};
            if isel_value_type(dag, chain_val) == .Glue chain_val = SDValue.{chain_node, nv - 2};
            assert(isel_value_type(dag, chain_val) == .Other, "Not a chain?");
            mark := isel_deleted_mark(dag);
            if isel_opcode(dag, chain_node) != ISD.TokenFactor isel_replace_uses(st, chain_val, input_chain);
            // DAGNodeDeletedListener: null out deleted chain nodes
            for d: isel_deleted_since(dag, mark) for * c: chain_nodes.* if c.* == d.n c.* = ISEL_NO_NODE;
            if chain_node != node_to_match && isel_use_empty(dag, chain_node) && !array_find(now_dead, chain_node)
                array_add(*now_dead, chain_node);
        }
    }
    if now_dead.count isel_remove_dead_nodes(dag, now_dead);
}

// HandleMergeInputChains: the token factor of the input chains of the matched chain nodes, or NONE if that would
// create a cycle.
isel_handle_merge_input_chains :: (st: *Isel_State, chain_nodes: [] u32, input_glue: SDValue) -> SDValue {
    dag := st.dag;
    if chain_nodes.count == 1 return isel_operand(dag, chain_nodes[0], 0);
    visited: Table(u32, bool);
    visited.allocator = temp;
    worklist: [..] u32;
    worklist.allocator = temp;
    input_chains: [..] SDValue;
    input_chains.allocator = temp;
    max: s64 = 8192;

    add_chains :: (dag: *Sel_Dag, v: SDValue, visited: *Table(u32, bool), input_chains: *[..] SDValue) {
        if isel_value_type(dag, v) != .Other return;
        if isel_opcode(dag, v.node) == ISD.EntryToken return;
        if table_find_pointer(visited, v.node) return;
        table_set(visited, v.node, true);
        if isel_opcode(dag, v.node) == ISD.TokenFactor {
            for i: 0..(cast(s64) isel_num_operands(dag, v.node)) - 1 add_chains(dag, isel_operand(dag, v.node, cast(u32) i), visited, input_chains);
        } else array_add(input_chains, v);
    }

    for chain_nodes { array_add(*worklist, it); table_set(*visited, it, true); }
    while worklist.count add_chains(dag, isel_operand(dag, pop(*worklist), 0), *visited, *input_chains);

    if input_chains.count == 0 return isel_entry_node(dag);

    // If one of these chains is a successor of input, we must have a node that is both the predecessor and
    // successor of the to-be-merged nodes. Fail.
    table_reset(*visited);
    for v: input_chains {
        // if the chain is glued to the input glue, it can't be merged
        if input_chains.count != 1 && isel_node_vt(dag, v.node, isel_num_values(dag, v.node) - 1) == .Glue && input_glue.node == v.node
            return ISEL_NULL_SDV;
        array_add(*worklist, v.node);
    }
    for chain_nodes if isel_has_predecessor_helper(dag, it, *visited, *worklist, max, true) return ISEL_NULL_SDV;

    if input_chains.count == 1 return input_chains[0];
    return isel_get_token_factor(dag, chain_nodes[0], input_chains);
}

// MorphNode: morph the node to the target opcode, keeping the glue/chain result positions working.
isel_morph_node :: (st: *Isel_State, node: u32, target_opc: u32, vts: Isel_VT_List, ops: [] SDValue, emit_node_info: u32) -> u32 {
    dag := st.dag;
    old_glue_res: s64 = -1;
    old_chain_res: s64 = -1;
    ntm_num_results := cast(s64) isel_num_values(dag, node);
    if isel_node_vt(dag, node, (cast(u32) ntm_num_results) - 1) == .Glue {
        old_glue_res = ntm_num_results - 1;
        if ntm_num_results != 1 && isel_node_vt(dag, node, (cast(u32) ntm_num_results) - 2) == .Other
            old_chain_res = ntm_num_results - 2;
    } else if isel_node_vt(dag, node, (cast(u32) ntm_num_results) - 1) == .Other
        old_chain_res = ntm_num_results - 1;

    // Call the underlying SelectionDAG routine to do the transmogrification. Note that this deletes operands of
    // the old node that become dead.
    res := isel_morph_node_to(dag, node, ~target_opc, vts, ops);

    // MorphNodeTo can operate in two ways: if an existing node with the specified operands exists, it can just
    // return it. Otherwise, it updates the node in place to have the requested operands.
    if res == node isel_set_node_id(dag, res, -1);

    res_num_results := cast(s64) isel_num_values(dag, res);
    // Move the glue if needed.
    if (emit_node_info & OPFL_GlueOutput) && old_glue_res != -1 && old_glue_res != res_num_results - 1
        isel_replace_uses(st, SDValue.{node, cast(u32) old_glue_res}, SDValue.{res, cast(u32) (res_num_results - 1)});
    if (emit_node_info & OPFL_GlueOutput) != 0 res_num_results -= 1;
    // Move the chain reference if needed.
    if (emit_node_info & OPFL_Chain) && old_chain_res != -1 && old_chain_res != res_num_results - 1
        isel_replace_uses(st, SDValue.{node, cast(u32) old_chain_res}, SDValue.{res, cast(u32) (res_num_results - 1)});

    // Otherwise, no replacement happened because the node already exists. Replace Uses of the old node with the
    // new one.
    if res != node isel_replace_node(st, node, res);
    else isel_enforce_node_id_invariant(st, res);
    return res;
}

// ---------------------------------------------------------------- folding legality

// findNonImmUse: is there a path from ImmedUse/Root to Def other than the immediate use?
isel_find_non_imm_use :: (st: *Isel_State, root: u32, def: u32, immed_use: u32, ignore_chains: bool) -> bool {
    dag := st.dag;
    visited: Table(u32, bool);
    visited.allocator = temp;
    worklist: [..] u32;
    worklist.allocator = temp;
    if isel_is_only_user_of(dag, immed_use, def) return false;
    table_set(*visited, immed_use, true);
    for i: 0..(cast(s64) isel_num_operands(dag, immed_use)) - 1 {
        op := isel_operand(dag, immed_use, cast(u32) i);
        n := op.node;
        if (isel_value_type(dag, op) == .Other && ignore_chains) || n == def continue;
        if table_find_pointer(*visited, n) continue;
        table_set(*visited, n, true);
        array_add(*worklist, n);
    }
    if root != immed_use {
        for i: 0..(cast(s64) isel_num_operands(dag, root)) - 1 {
            op := isel_operand(dag, root, cast(u32) i);
            n := op.node;
            if (isel_value_type(dag, op) == .Other && ignore_chains) || n == def continue;
            if table_find_pointer(*visited, n) continue;
            table_set(*visited, n, true);
            array_add(*worklist, n);
        }
    }
    return isel_has_predecessor_helper(dag, def, *visited, *worklist, 0, true);
}

// X86DAGToDAGISel::IsProfitableToFold. At -O0 nothing is folded.
isel_is_profitable_to_fold :: (st: *Isel_State, n: SDValue, u: u32, root: u32) -> bool {
    if st.opt_level == 0 return false;
    dag := st.dag;
    if !isel_value_has_one_use(dag, n) return false;
    if isel_opcode(dag, n.node) != ISD.LOAD return true;
    // Don't fold non-temporal loads if we have an instruction for them (useNonTemporalLoad).
    if isel_mem_is_non_temporal(dag, n.node) {
        size := isel_store_size(isel_mem_vt(dag, n.node));
        if isel_mem_align(dag, n.node) >= size {
            if size == 16 && st_hasSSE41(st.sub.st) return false;
            if size == 32 && st_hasAVX2(st.sub.st) return false;
            if size == 64 && st_hasAVX512(st.sub.st) return false;
        }
    }
    // If N is a load, do additional profitability checks.
    if u == root {
        uo := isel_opcode(dag, u);
        if uo == X86ISD.ADD || uo == X86ISD.ADC || uo == X86ISD.SUB || uo == X86ISD.SBB || uo == X86ISD.AND ||
           uo == X86ISD.XOR || uo == X86ISD.OR || uo == ISD.ADD || uo == ISD.UADDO_CARRY || uo == ISD.AND ||
           uo == ISD.OR || uo == ISD.XOR {
            op1 := isel_operand(dag, u, 1);
            if isel_opcode(dag, op1.node) == ISD.Constant {
                bits := mvt_size_in_bits(isel_value_type(dag, op1));
                v := sd_const_zext(dag, op1.node);
                sv := sd_sext_bits(v, bits);
                fits8 :: (x: s64) -> bool { return x >= -128 && x <= 127; }
                // If the other operand is a 8-bit immediate we should fold the immediate instead.
                if bits <= 64 {
                    if fits8(sv) return false;
                    // A 64-bit AND with an immediate that fits in 32 bits (isIntN(32): unsigned) prefers the
                    // smaller AND.
                    if uo == ISD.AND && bits == 64 && v <= 0xFFFF_FFFF return false;
                    // A zext_inreg that can be a movzx.
                    if uo == ISD.AND && (v == 0xFF || v == 0xFFFF || v == 0xFFFF_FFFF) return false;
                    neg := sd_sext_bits(sd_trunc_to_bits(0 - v, cast(u32) bits), bits);
                    // ADD/SUB can negate the immediate and use the opposite operation to fit 128 into an imm8.
                    if (uo == ISD.ADD || uo == ISD.SUB) && fits8(neg) return false;
                    if (uo == X86ISD.ADD || uo == X86ISD.SUB) && fits8(neg) && isel_x86_has_no_carry_flag_uses(st, SDValue.{u, 1}) return false;
                }
            }
            // If the other operand is a TLS address, we should fold it instead.
            if isel_opcode(dag, op1.node) == X86ISD.Wrapper && isel_opcode(dag, isel_operand(dag, op1.node, 0).node) == ISD.TargetGlobalTLSAddress return false;
            // Don't fold load if this matches the BTS/BTR/BTC patterns.
            is_one :: (dag: *Sel_Dag, v: SDValue) -> bool { return isel_opcode(dag, v.node) == ISD.Constant && sd_const_zext(dag, v.node) == 1; }
            if uo == ISD.OR || uo == ISD.XOR {
                u0 := isel_operand(dag, u, 0); u1 := isel_operand(dag, u, 1);
                if isel_opcode(dag, u0.node) == ISD.SHL && is_one(dag, isel_operand(dag, u0.node, 0)) return false;
                if isel_opcode(dag, u1.node) == ISD.SHL && is_one(dag, isel_operand(dag, u1.node, 0)) return false;
            }
            if uo == ISD.AND {
                for k: 0..1 {
                    uk := isel_operand(dag, u, cast(u32) k);
                    if isel_opcode(dag, uk.node) == ISD.ROTL {
                        c := isel_operand(dag, uk.node, 0);
                        if isel_opcode(dag, c.node) == ISD.Constant && sd_const_sext(dag, c.node) == -2 return false;
                    }
                }
            }
        } else if uo == ISD.SHL || uo == ISD.SRA || uo == ISD.SRL {
            // Don't fold a load into a shift by immediate.
            if isel_opcode(dag, isel_operand(dag, u, 1).node) == ISD.Constant return false;
        }
    }
    // Prevent folding a load if this can implemented with an insert_subreg or a move that implicitly zeroes.
    if isel_opcode(dag, root) == ISD.INSERT_SUBVECTOR {
        r2 := isel_operand(dag, root, 2);
        r0 := isel_operand(dag, root, 0);
        // (isBuildVectorAllZeros is approximated by "any BUILD_VECTOR": declining a fold is always safe)
        if isel_opcode(dag, r2.node) == ISD.Constant && sd_const_zext(dag, r2.node) == 0 &&
           (isel_opcode(dag, r0.node) == ISD.UNDEF || isel_opcode(dag, r0.node) == ISD.BUILD_VECTOR) return false;
    }
    return true;
}

// SelectionDAGISel::IsLegalToFold
isel_is_legal_to_fold :: (st: *Isel_State, n: SDValue, u: u32, root_in: u32, opt_level: s32, ignore_chains_in: bool) -> bool {
    if opt_level == 0 return false;
    root := root_in;
    ignore_chains := ignore_chains_in;
    // If Root use can somehow reach N through a path that doesn't contain U then folding N would create a cycle.
    // Walk up glued users first: the glued group is selected together.
    vt := isel_node_vt(st.dag, root, isel_num_values(st.dag, root) - 1);
    while vt == .Glue {
        gu := isel_glued_user(st.dag, root);
        if gu == ISEL_NO_NODE break;
        root = gu;
        vt = isel_node_vt(st.dag, root, isel_num_values(st.dag, root) - 1);
        // If our query node has a glue result with a use, we've walked up it. If the user (which has already been
        // selected) has a chain or indirectly uses the chain, HandleMergeInputChains will not consider it.
        // Because of this, we cannot ignore chains in this predicate.
        ignore_chains = false;
    }
    return !isel_find_non_imm_use(st, root, n.node, u, ignore_chains);
}

// ---------------------------------------------------------------- SelectCodeCommon

// SelectCodeCommon's working vectors, kept across calls (by nesting depth) so their memory is reused
Isel_Scratch :: struct {
    node_stack: [..] SDValue;
    match_scopes: [..] Isel_Match_Scope;
    saved_stacks: [..] SDValue;     // the NodeStack copies of all open MatchScopes, innermost last
    recorded: [..] Isel_Recorded;
    matched_mem_refs: [..] u32;
    chain_nodes_matched: [..] u32;
    // EmitNode/MorphNodeTo's VTs and Ops, CheckPredicateWithOperands' Operands (SmallVectors in LLVM)
    emit_vts: [..] MVT;
    emit_ops: [..] SDValue;
    pred_ops: [..] SDValue;
}
isel_scratch: [..] Isel_Scratch;
isel_scratch_depth: s64;

isel_select_code_common :: (st: *Isel_State, node_to_match_in: u32, table: [] u8, operand_lists: [] u8) {
    dag := st.dag;
    node_to_match := node_to_match_in;

    // If we're selecting a node that doesn't need selection (target-independent leaves and glue), mark it
    // selected and return.
    opc0 := isel_opcode(dag, node_to_match);
    if opc0 == {
      case ISD.EntryToken; #through; case ISD.BasicBlock; #through; case ISD.Register; #through;
      case ISD.RegisterMask; #through; case ISD.HANDLENODE; #through; case ISD.MDNODE_SDNODE; #through;
      case ISD.TargetConstant; #through; case ISD.TargetConstantFP; #through; case ISD.TargetConstantPool; #through;
      case ISD.TargetFrameIndex; #through; case ISD.TargetExternalSymbol; #through; case ISD.MCSymbol; #through;
      case ISD.TargetBlockAddress; #through; case ISD.TargetJumpTable; #through; case ISD.TargetGlobalTLSAddress; #through;
      case ISD.TargetGlobalAddress; #through; case ISD.TokenFactor; #through; case ISD.CopyFromReg; #through;
      case ISD.CopyToReg; #through; case ISD.EH_LABEL; #through; case ISD.ANNOTATION_LABEL; #through;
      case ISD.LIFETIME_START; #through; case ISD.LIFETIME_END; #through; case ISD.PSEUDO_PROBE; #through;
      case ISD.DEACTIVATION_SYMBOL;
        isel_set_node_id(dag, node_to_match, -1);   // Mark selected.
        return;
      case ISD.AssertSext; #through; case ISD.AssertZext; #through; case ISD.AssertNoFPClass; #through;
      case ISD.AssertAlign;
        isel_replace_uses(st, SDValue.{node_to_match, 0}, isel_operand(dag, node_to_match, 0));
        isel_remove_dead_node(dag, node_to_match);
        return;
      case ISD.INLINEASM;
        isel_select_inlineasm(st, node_to_match); return;
      case ISD.INLINEASM_BR;
        isel_fatal("unsupported: asm goto (INLINEASM_BR) in instruction selection"); return;
      case ISD.READ_REGISTER;  isel_fatal("unsupported: llvm.read_register"); return;
      case ISD.WRITE_REGISTER; isel_fatal("unsupported: llvm.write_register"); return;
      case ISD.POISON; #through; case ISD.UNDEF;
        isel_select_undef(st, node_to_match); return;
      case ISD.FAKE_USE;    isel_select_fake_use(st, node_to_match); return;
      case ISD.RELOC_NONE;  isel_fatal("unsupported: RELOC_NONE"); return;
      case ISD.FREEZE;      isel_select_freeze(st, node_to_match); return;
      case ISD.ARITH_FENCE; isel_select_unary_pseudo(st, node_to_match, X86.ARITH_FENCE); return;
      case ISD.MEMBARRIER;  isel_select_membarrier(st, node_to_match); return;
      case ISD.STACKMAP; #through; case ISD.PATCHPOINT;
        isel_fatal("unsupported: stackmap/patchpoint"); return;
      case ISD.JUMP_TABLE_DEBUG_INFO; isel_select_jump_table_debug_info(st, node_to_match); return;
      case ISD.CONVERGENCECTRL_ANCHOR; #through; case ISD.CONVERGENCECTRL_ENTRY; #through; case ISD.CONVERGENCECTRL_LOOP;
        isel_fatal("unsupported: convergence control tokens"); return;
    }

    assert(!isel_is_machine_opcode(opc0), "Node already selected!");

    // Set up the node stack with NodeToMatch as the only node on the stack.
    if isel_scratch.count <= isel_scratch_depth array_add(*isel_scratch);
    scratch_depth := isel_scratch_depth;
    isel_scratch_depth += 1;
    sc := *isel_scratch[scratch_depth];
    node_stack := sc.node_stack; node_stack.count = 0;
    match_scopes := sc.match_scopes; match_scopes.count = 0;
    saved_stacks := sc.saved_stacks; saved_stacks.count = 0;
    recorded := sc.recorded; recorded.count = 0;               // RecordedNodes: (value, parent)
    matched_mem_refs := sc.matched_mem_refs; matched_mem_refs.count = 0;
    chain_nodes_matched := sc.chain_nodes_matched; chain_nodes_matched.count = 0;
    emit_vts := sc.emit_vts; emit_ops := sc.emit_ops; pred_ops := sc.pred_ops;
    defer {
        // hand the (possibly grown) buffers back for the next call
        isel_scratch_depth -= 1;
        sc := *isel_scratch[scratch_depth];
        sc.node_stack = node_stack; sc.match_scopes = match_scopes; sc.saved_stacks = saved_stacks;
        sc.recorded = recorded; sc.matched_mem_refs = matched_mem_refs; sc.chain_nodes_matched = chain_nodes_matched;
        sc.emit_vts = emit_vts; sc.emit_ops = emit_ops; sc.pred_ops = pred_ops;
    }
    n := SDValue.{node_to_match, 0};
    array_add(*node_stack, n);

    input_chain := ISEL_NULL_SDV;
    input_glue := ISEL_NULL_SDV;
    deactivation_symbol := ISEL_NULL_SDV;

    // Determine where to start the interpreter. Normally we start at opcode #0, but if the state machine starts
    // with an OPC_SwitchOpcode, then we accelerate the first lookup (which is guaranteed to be hot) with the
    // OpcodeOffset table.
    idx: s64 = 0;
    cur_opc := isel_opcode(dag, n.node);
    if isel_opcode_offset.count {
        if cur_opc < isel_opcode_offset.count idx = isel_opcode_offset[cur_opc];
    } else if table[0] == OPC.SwitchOpcode {
        // Already computed the OpcodeOffset table, just index into it.
        i: s64 = 1;
        while true {
            case_size := cast(u64) table[i]; i += 1;
            if case_size & 128 case_size = isel_get_vbr(case_size, table, *i);
            if case_size == 0 break;
            opc := isel_get_u16(table, *i);
            if opc >= isel_opcode_offset.count {
                old := isel_opcode_offset.count;
                array_resize(*isel_opcode_offset, (opc + 1) * 2);
                for k: old..isel_opcode_offset.count - 1 isel_opcode_offset[k] = 0;
            }
            isel_opcode_offset[opc] = cast(u32) i;
            i += cast(s64) case_size;
        }
        if cur_opc < isel_opcode_offset.count idx = isel_opcode_offset[cur_opc];
    }
    if isel_trace print("isel: select node % opcode % (%) starts at %\n", node_to_match, cur_opc, isd_node_name(cur_opc), idx);

    while true {
        assert(idx < table.count, "Invalid index");
        opcode := cast(u32) table[idx];
        if isel_trace print("isel: idx % opc % n=%:%\n", idx, opcode, n.node, n.res);
        idx += 1;
        ok := true;      // false = this check failed: backtrack ("break" in SelectionDAGISel.cpp)

        if opcode == {
          case OPC.Scope;
            // Okay, the semantics of this operation are that we should push a scope then evaluate the first child.
            // However, pushing a scope only to have the first check fail (which then pops it) is inefficient. If
            // we can determine immediately that the first check (or first several) will immediately fail, don't
            // even bother pushing a scope for them.
            fail_index: s64;
            while true {
                num_to_skip := cast(u64) table[idx]; idx += 1;
                if num_to_skip & 128 num_to_skip = isel_get_vbr(num_to_skip, table, *idx);
                // Found the end of the scope with no match.
                if num_to_skip == 0 { fail_index = 0; break; }
                fail_index = idx + cast(s64) num_to_skip;
                // If we can't evaluate this predicate without pushing a scope (e.g. if it is a 'MoveParent') or
                // if the predicate succeeds on this node, we push the scope and evaluate the full predicate chain.
                result: bool;
                if isel_trace print("isel:   scope child at % (opc %)\n", idx, table[idx]);
                idx = isel_is_predicate_known_to_fail(st, table, idx, n, *result, recorded);
                if !result break;
                // Otherwise, we know that this case of the Scope is guaranteed to fail, move to the next case.
                idx = fail_index;
            }
            // If the whole scope failed to match, bail.
            if fail_index == 0 {
                ok = false;
            } else {
                // Push a MatchScope which indicates where to go if the first child fails to match.
                ns := array_add(*match_scopes);
                ns.fail_index = fail_index;
                ns.ns_off = saved_stacks.count;
                ns.ns_count = node_stack.count;
                isel_append_values(*saved_stacks, node_stack);
                ns.num_recorded = recorded.count;
                ns.num_matched_mem_refs = matched_mem_refs.count;
                ns.input_chain = input_chain;
                ns.input_glue = input_glue;
                ns.has_chain_nodes_matched = chain_nodes_matched.count != 0;
                continue;
            }
          case OPC.RecordNode;
            // Remember this node, it may end up being an operand in the pattern.
            parent := ISEL_NO_NODE;
            if node_stack.count > 1 parent = node_stack[node_stack.count - 2].node;
            array_add(*recorded, .{n, parent});
            continue;
          case OPC.RecordChild0; #through;
          case OPC.RecordChild1; #through;
          case OPC.RecordChild2; #through;
          case OPC.RecordChild3; #through;
          case OPC.RecordChild4; #through;
          case OPC.RecordChild5; #through;
          case OPC.RecordChild6; #through;
          case OPC.RecordChild7;
            child := opcode - OPC.RecordChild0;
            if child >= isel_num_operands(dag, n.node) ok = false;   // Match fails if out of range child #.
            else { array_add(*recorded, .{isel_operand(dag, n.node, child), n.node}); continue; }
          case OPC.RecordMemRef;
            if isel_is_mem_node(dag, n.node) isel_append_memoperands(dag, n.node, *matched_mem_refs);
            continue;
          case OPC.CaptureGlueInput;
            // If the current node has an input glue, capture it in InputGlue.
            nops := isel_num_operands(dag, n.node);
            if nops != 0 {
                last := isel_operand(dag, n.node, nops - 1);
                if isel_value_type(dag, last) == .Glue input_glue = last;
            }
            continue;
          case OPC.CaptureDeactivationSymbol;
            nops := isel_num_operands(dag, n.node);
            if nops != 0 {
                last := isel_operand(dag, n.node, nops - 1);
                if isel_opcode(dag, last.node) == ISD.DEACTIVATION_SYMBOL deactivation_symbol = last;
            }
            continue;
          case OPC.MoveChild; #through;
          case OPC.MoveChild0; #through;
          case OPC.MoveChild1; #through;
          case OPC.MoveChild2; #through;
          case OPC.MoveChild3; #through;
          case OPC.MoveChild4; #through;
          case OPC.MoveChild5; #through;
          case OPC.MoveChild6; #through;
          case OPC.MoveChild7;
            child := ifx opcode == OPC.MoveChild then isel_get_u8(table, *idx) else opcode - OPC.MoveChild0;
            if child >= isel_num_operands(dag, n.node) ok = false;
            else { n = isel_operand(dag, n.node, child); array_add(*node_stack, n); continue; }
          case OPC.MoveSibling; #through;
          case OPC.MoveSibling0; #through;
          case OPC.MoveSibling1; #through;
          case OPC.MoveSibling2; #through;
          case OPC.MoveSibling3; #through;
          case OPC.MoveSibling4; #through;
          case OPC.MoveSibling5; #through;
          case OPC.MoveSibling6; #through;
          case OPC.MoveSibling7;
            // Pop the current node off the NodeStack.
            pop(*node_stack);
            assert(node_stack.count > 0, "Node stack imbalance!");
            n = node_stack[node_stack.count - 1];
            sib := ifx opcode == OPC.MoveSibling then isel_get_u8(table, *idx) else opcode - OPC.MoveSibling0;
            if sib >= isel_num_operands(dag, n.node) ok = false;
            else { n = isel_operand(dag, n.node, sib); array_add(*node_stack, n); continue; }
          case OPC.MoveParent;
            // Pop the current node off the NodeStack.
            pop(*node_stack);
            assert(node_stack.count > 0, "Node stack imbalance!");
            n = node_stack[node_stack.count - 1];
            continue;
          case OPC.CheckSame;
            if isel_check_same(table, *idx, n, recorded) continue;
            ok = false;
          case OPC.CheckChild0Same; #through;
          case OPC.CheckChild1Same; #through;
          case OPC.CheckChild2Same; #through;
          case OPC.CheckChild3Same;
            if isel_check_child_same(st, table, *idx, n, recorded, opcode - OPC.CheckChild0Same) continue;
            ok = false;
          case OPC.CheckPatternPredicate; #through;
          case OPC.CheckPatternPredicate0; #through;
          case OPC.CheckPatternPredicate1; #through;
          case OPC.CheckPatternPredicate2; #through;
          case OPC.CheckPatternPredicate3; #through;
          case OPC.CheckPatternPredicate4; #through;
          case OPC.CheckPatternPredicate5; #through;
          case OPC.CheckPatternPredicate6; #through;
          case OPC.CheckPatternPredicate7; #through;
          case OPC.CheckPatternPredicateTwoByte;
            if isel_check_pattern_predicate(st, opcode, table, *idx) continue;
            ok = false;
          case OPC.CheckPredicate; #through;
          case OPC.CheckPredicate0; #through;
          case OPC.CheckPredicate1; #through;
          case OPC.CheckPredicate2; #through;
          case OPC.CheckPredicate3; #through;
          case OPC.CheckPredicate4; #through;
          case OPC.CheckPredicate5; #through;
          case OPC.CheckPredicate6; #through;
          case OPC.CheckPredicate7;
            if isel_check_node_predicate(st, opcode, table, *idx, n) continue;
            ok = false;
          case OPC.CheckPredicateWithOperands;
            op_num := isel_get_u8(table, *idx);
            operands := *pred_ops;
            operands.count = 0;
            for i: 0..(cast(s64) op_num) - 1 array_add(operands, recorded[isel_get_u8(table, *idx)].v);
            pred_no := isel_get_u8(table, *idx);
            if x86_isel_check_node_predicate_with_operands(st, n, pred_no, operands.*) continue;
            ok = false;
          case OPC.CheckComplexPat; #through;
          case OPC.CheckComplexPat0; #through;
          case OPC.CheckComplexPat1; #through;
          case OPC.CheckComplexPat2; #through;
          case OPC.CheckComplexPat3; #through;
          case OPC.CheckComplexPat4; #through;
          case OPC.CheckComplexPat5; #through;
          case OPC.CheckComplexPat6; #through;
          case OPC.CheckComplexPat7;
            cp_num := ifx opcode == OPC.CheckComplexPat then isel_get_u8(table, *idx) else opcode - OPC.CheckComplexPat0;
            rec_no := isel_get_u8(table, *idx);
            assert(rec_no < recorded.count, "Invalid CheckComplexPat");
            // ComplexPatternFuncMutatesDAG() is true for X86: track deleted nodes (MatchStateUpdater).
            mark := isel_deleted_mark(dag);
            // (a copy: the complex pattern appends its results to `recorded`, which can move it; Jai may pass the
            // struct argument by reference)
            rec := recorded[rec_no];
            matched := x86_isel_check_complex_pattern(st, node_to_match, rec.parent, rec.v, cp_num, *recorded);
            for d: isel_deleted_since(dag, mark) {
                if d.e == ISEL_NO_NODE || isel_is_machine_opcode(isel_opcode(dag, d.e)) continue;
                if d.n == node_to_match node_to_match = d.e;
                for * r: recorded if r.v.node == d.n r.v.node = d.e;
                for * j: saved_stacks if j.node == d.n j.node = d.e;
            }
            if matched continue;
            ok = false;
          case OPC.CheckOpcode;
            if isel_check_opcode(st, table, *idx, n.node) continue;
            ok = false;
          case OPC.CheckType; #through;
          case OPC.CheckTypeI32; #through;
          case OPC.CheckTypeI64; #through;
          case OPC.CheckTypeByHwMode; #through;
          case OPC.CheckTypeByHwMode0;
            vt: MVT;
            if opcode == {
                case OPC.CheckTypeI32;       vt = .i32;
                case OPC.CheckTypeI64;       vt = .i64;
                case OPC.CheckTypeByHwMode;  vt = isel_get_hw_mode_vt(st, table, *idx);
                case OPC.CheckTypeByHwMode0; vt = isel_value_type_for_hw_mode(0);
                case;                        vt = isel_get_simple_vt(table, *idx);
            }
            if isel_check_type(st, vt, n) continue;
            ok = false;
          case OPC.CheckTypeRes; #through;
          case OPC.CheckTypeResByHwMode;
            res := isel_get_u8(table, *idx);
            vt := ifx opcode == OPC.CheckTypeResByHwMode then isel_get_hw_mode_vt(st, table, *idx) else isel_get_simple_vt(table, *idx);
            if isel_check_type(st, vt, SDValue.{n.node, res}) continue;
            ok = false;
          case OPC.SwitchOpcode;
            cur := isel_opcode(dag, n.node);
            case_size: u64;
            while true {
                // Get the size of this case.
                case_size = cast(u64) table[idx]; idx += 1;
                if case_size & 128 case_size = isel_get_vbr(case_size, table, *idx);
                if case_size == 0 break;
                opc := isel_get_u16(table, *idx);
                // If the opcode matches, then we will execute this case.
                if cur == opc break;
                // Otherwise, skip over this case.
                idx += cast(s64) case_size;
            }
            // If no cases matched, bail out.
            if case_size == 0 ok = false;
            else continue;
          case OPC.SwitchType;
            cur_vt := isel_value_type(dag, n);
            case_size: u64;
            while true {
                case_size = cast(u64) table[idx]; idx += 1;
                if case_size & 128 case_size = isel_get_vbr(case_size, table, *idx);
                if case_size == 0 break;
                case_vt := isel_get_simple_vt(table, *idx);
                if case_vt == .iPTR case_vt = isel_pointer_ty(st);
                if cur_vt == case_vt break;
                idx += cast(s64) case_size;
            }
            if case_size == 0 ok = false;
            else continue;
          case OPC.CheckChild0Type; #through;
          case OPC.CheckChild1Type; #through;
          case OPC.CheckChild2Type; #through;
          case OPC.CheckChild3Type; #through;
          case OPC.CheckChild4Type; #through;
          case OPC.CheckChild5Type; #through;
          case OPC.CheckChild6Type; #through;
          case OPC.CheckChild7Type; #through;
          case OPC.CheckChild0TypeI32; #through;
          case OPC.CheckChild1TypeI32; #through;
          case OPC.CheckChild2TypeI32; #through;
          case OPC.CheckChild3TypeI32; #through;
          case OPC.CheckChild4TypeI32; #through;
          case OPC.CheckChild5TypeI32; #through;
          case OPC.CheckChild6TypeI32; #through;
          case OPC.CheckChild7TypeI32; #through;
          case OPC.CheckChild0TypeI64; #through;
          case OPC.CheckChild1TypeI64; #through;
          case OPC.CheckChild2TypeI64; #through;
          case OPC.CheckChild3TypeI64; #through;
          case OPC.CheckChild4TypeI64; #through;
          case OPC.CheckChild5TypeI64; #through;
          case OPC.CheckChild6TypeI64; #through;
          case OPC.CheckChild7TypeI64; #through;
          case OPC.CheckChild0TypeByHwMode; #through;
          case OPC.CheckChild1TypeByHwMode; #through;
          case OPC.CheckChild2TypeByHwMode; #through;
          case OPC.CheckChild3TypeByHwMode; #through;
          case OPC.CheckChild4TypeByHwMode; #through;
          case OPC.CheckChild5TypeByHwMode; #through;
          case OPC.CheckChild6TypeByHwMode; #through;
          case OPC.CheckChild7TypeByHwMode; #through;
          case OPC.CheckChild0TypeByHwMode0; #through;
          case OPC.CheckChild1TypeByHwMode0; #through;
          case OPC.CheckChild2TypeByHwMode0; #through;
          case OPC.CheckChild3TypeByHwMode0; #through;
          case OPC.CheckChild4TypeByHwMode0; #through;
          case OPC.CheckChild5TypeByHwMode0; #through;
          case OPC.CheckChild6TypeByHwMode0; #through;
          case OPC.CheckChild7TypeByHwMode0;
            vt, child := isel_decode_child_type(st, opcode, table, *idx);
            if isel_check_child_type(st, vt, n, child) continue;
            ok = false;
          case OPC.CheckCondCode;
            if isel_check_cond_code(st, table, *idx, n) continue;
            ok = false;
          case OPC.CheckChild2CondCode;
            if isel_check_child2_cond_code(st, table, *idx, n) continue;
            ok = false;
          case OPC.CheckValueType;
            if isel_check_value_type(st, table, *idx, n) continue;
            ok = false;
          case OPC.CheckInteger;
            if isel_check_integer(st, table, *idx, n) continue;
            ok = false;
          case OPC.CheckChild0Integer; #through;
          case OPC.CheckChild1Integer; #through;
          case OPC.CheckChild2Integer; #through;
          case OPC.CheckChild3Integer; #through;
          case OPC.CheckChild4Integer;
            if isel_check_child_integer(st, table, *idx, n, opcode - OPC.CheckChild0Integer) continue;
            ok = false;
          case OPC.CheckAndImm;
            if isel_check_and_imm(st, table, *idx, n) continue;
            ok = false;
          case OPC.CheckOrImm;
            if isel_check_or_imm(st, table, *idx, n) continue;
            ok = false;
          case OPC.CheckImmAllOnesV;
            if isel_is_constant_splat_vector_all_ones(dag, n.node) continue;
            ok = false;
          case OPC.CheckImmAllZerosV;
            if isel_is_constant_splat_vector_all_zeros(dag, n.node) continue;
            ok = false;
          case OPC.CheckFoldableChainNode;
            assert(node_stack.count != 1, "No parent node");
            // Verify that all intermediate nodes between the root and this one have a single use (ignoring
            // chains, which are handled in UpdateChains).
            has_multiple_uses := false;
            for i: 1..node_stack.count - 2 {
                if isel_num_non_chain_uses_exceeds_one(dag, node_stack[i].node) { has_multiple_uses = true; break; }
            }
            if has_multiple_uses ok = false;
            else {
                // Check to see that the target thinks this is profitable to fold and that we can fold it without
                // inducing cycles in the graph.
                parent := node_stack[node_stack.count - 2].node;
                if !isel_is_profitable_to_fold(st, n, parent, node_to_match) ||
                   !isel_is_legal_to_fold(st, n, parent, node_to_match, st.opt_level, true) ok = false;
                else continue;
            }
          case OPC.EmitInteger; #through;
          case OPC.EmitIntegerI8; #through;
          case OPC.EmitIntegerI16; #through;
          case OPC.EmitIntegerI32; #through;
          case OPC.EmitIntegerI64; #through;
          case OPC.EmitIntegerByHwMode; #through;
          case OPC.EmitIntegerByHwMode0;
            vt: MVT;
            if opcode == {
                case OPC.EmitIntegerI8;  vt = .i8;
                case OPC.EmitIntegerI16; vt = .i16;
                case OPC.EmitIntegerI32; vt = .i32;
                case OPC.EmitIntegerI64; vt = .i64;
                case OPC.EmitIntegerByHwMode;  vt = isel_get_hw_mode_vt(st, table, *idx);
                case OPC.EmitIntegerByHwMode0; vt = isel_value_type_for_hw_mode(0);
                case; vt = isel_get_simple_vt(table, *idx);
            }
            val := isel_get_signed_vbr(table, *idx);
            val = isel_sign_extend64(val, mvt_size_in_bits(vt));
            array_add(*recorded, .{isel_get_signed_target_constant(dag, val, node_to_match, vt), ISEL_NO_NODE});
            continue;
          case OPC.EmitRegister; #through;
          case OPC.EmitRegisterI32; #through;
          case OPC.EmitRegisterI64; #through;
          case OPC.EmitRegisterByHwMode;
            vt: MVT;
            if opcode == {
                case OPC.EmitRegisterI32; vt = .i32;
                case OPC.EmitRegisterI64; vt = .i64;
                case OPC.EmitRegisterByHwMode; vt = isel_get_hw_mode_vt(st, table, *idx);
                case; vt = isel_get_simple_vt(table, *idx);
            }
            reg := isel_get_u8(table, *idx);
            array_add(*recorded, .{isel_get_register(dag, reg, vt), ISEL_NO_NODE});
            continue;
          case OPC.EmitRegister2; #through;
          case OPC.EmitRegisterByHwMode2;
            // For targets w/ more than 256 register names, the register enum values are stored in two bytes in
            // the matcher table (just like opcodes).
            vt := ifx opcode == OPC.EmitRegisterByHwMode2 then isel_get_hw_mode_vt(st, table, *idx) else isel_get_simple_vt(table, *idx);
            reg := isel_get_u16(table, *idx);
            array_add(*recorded, .{isel_get_register(dag, reg, vt), ISEL_NO_NODE});
            continue;
          case OPC.EmitConvertToTarget; #through;
          case OPC.EmitConvertToTarget0; #through;
          case OPC.EmitConvertToTarget1; #through;
          case OPC.EmitConvertToTarget2; #through;
          case OPC.EmitConvertToTarget3; #through;
          case OPC.EmitConvertToTarget4; #through;
          case OPC.EmitConvertToTarget5; #through;
          case OPC.EmitConvertToTarget6; #through;
          case OPC.EmitConvertToTarget7;
            // Convert from IMM/FPIMM to target version.
            rec_no := ifx opcode == OPC.EmitConvertToTarget then isel_get_u8(table, *idx) else opcode - OPC.EmitConvertToTarget0;
            assert(rec_no < recorded.count, "Invalid EmitConvertToTarget");
            imm := recorded[rec_no].v;
            o := isel_opcode(dag, imm.node);
            if o == ISD.Constant imm = isel_get_target_constant_from(dag, imm, node_to_match);
            else if o == ISD.ConstantFP imm = isel_get_target_constant_fp_from(dag, imm, node_to_match);
            array_add(*recorded, .{imm, recorded[rec_no].parent});
            continue;
          case OPC.EmitMergeInputChains1_0; #through;
          case OPC.EmitMergeInputChains1_1; #through;
          case OPC.EmitMergeInputChains1_2;
            // OPC_EmitMergeInputChains, 1, N: the common single-chain case
            assert(isel_is_null(input_chain), "EmitMergeInputChains should be the first chain producing node");
            assert(chain_nodes_matched.count == 0, "Should only have one EmitMergeInputChains per match");
            rec_no := opcode - OPC.EmitMergeInputChains1_0;
            assert(rec_no < recorded.count, "Invalid EmitMergeInputChains");
            array_add(*chain_nodes_matched, recorded[rec_no].v.node);
            // If the chained node is not the root, we can't fold it if it has multiple uses.
            if chain_nodes_matched[chain_nodes_matched.count - 1] != node_to_match && !isel_value_has_one_use(dag, recorded[rec_no].v) {
                chain_nodes_matched.count = 0;
                ok = false;
            } else {
                // Merge the input chains if they are not intra-pattern references.
                input_chain = isel_handle_merge_input_chains(st, chain_nodes_matched, input_glue);
                if isel_is_null(input_chain) ok = false;   // Failed to merge.
                else continue;
            }
          case OPC.EmitMergeInputChains;
            assert(isel_is_null(input_chain), "EmitMergeInputChains should be the first chain producing node");
            // This node gets a list of nodes we matched in the input that have chains. We want to token factor all
            // of the input chains to these nodes together.
            num_chains := isel_get_u8(table, *idx);
            assert(num_chains != 0, "Can't TF zero chains");
            assert(chain_nodes_matched.count == 0, "Should only have one EmitMergeInputChains per match");
            // Read all of the chained nodes.
            for i: 0..(cast(s64) num_chains) - 1 {
                rec_no := isel_get_u8(table, *idx);
                assert(rec_no < recorded.count, "Invalid EmitMergeInputChains");
                array_add(*chain_nodes_matched, recorded[rec_no].v.node);
                // If the chained node is not the root, we can't fold it if it has multiple uses.
                if chain_nodes_matched[chain_nodes_matched.count - 1] != node_to_match && !isel_value_has_one_use(dag, recorded[rec_no].v) {
                    chain_nodes_matched.count = 0;
                    break;
                }
            }
            // If the inner loop broke out, the match fails.
            if chain_nodes_matched.count == 0 ok = false;
            else {
                input_chain = isel_handle_merge_input_chains(st, chain_nodes_matched, input_glue);
                if isel_is_null(input_chain) ok = false;
                else continue;
            }
          case OPC.EmitCopyToReg; #through;
          case OPC.EmitCopyToReg0; #through;
          case OPC.EmitCopyToReg1; #through;
          case OPC.EmitCopyToReg2; #through;
          case OPC.EmitCopyToReg3; #through;
          case OPC.EmitCopyToReg4; #through;
          case OPC.EmitCopyToReg5; #through;
          case OPC.EmitCopyToReg6; #through;
          case OPC.EmitCopyToReg7; #through;
          case OPC.EmitCopyToRegTwoByte;
            rec_no := ifx opcode >= OPC.EmitCopyToReg0 && opcode <= OPC.EmitCopyToReg7 then opcode - OPC.EmitCopyToReg0 else isel_get_u8(table, *idx);
            assert(rec_no < recorded.count, "Invalid EmitCopyToReg");
            dest := isel_get_u8(table, *idx);
            if opcode == OPC.EmitCopyToRegTwoByte dest |= isel_get_u8(table, *idx) << 8;
            if isel_is_null(input_chain) input_chain = isel_entry_node(dag);
            input_chain = isel_get_copy_to_reg_glued(dag, input_chain, node_to_match, dest, recorded[rec_no].v, input_glue);
            input_glue = SDValue.{input_chain.node, 1};
            continue;
          case OPC.EmitNodeXForm;
            xform := isel_get_u8(table, *idx);
            rec_no := isel_get_u8(table, *idx);
            assert(rec_no < recorded.count, "Invalid EmitNodeXForm");
            res := x86_isel_run_sdnode_xform(st, recorded[rec_no].v, xform);
            array_add(*recorded, .{res, ISEL_NO_NODE});
            continue;
          case OPC.Coverage;
            // This is emitted right before MorphNode/EmitNode. So it should be safe to assume that this node has
            // been selected.
            idx += 4;
            continue;
          case OPC.EmitNode; #through;
          case OPC.EmitNodeByHwMode; #through;
          case OPC.EmitNode0; #through;
          case OPC.EmitNode1; #through;
          case OPC.EmitNode2; #through;
          case OPC.EmitNode1None; #through;
          case OPC.EmitNode2None; #through;
          case OPC.EmitNode0Chain; #through;
          case OPC.EmitNode1Chain; #through;
          case OPC.EmitNode2Chain; #through;
          case OPC.MorphNodeTo; #through;
          case OPC.MorphNodeToByHwMode; #through;
          case OPC.MorphNodeTo0; #through;
          case OPC.MorphNodeTo1; #through;
          case OPC.MorphNodeTo2; #through;
          case OPC.MorphNodeTo1None; #through;
          case OPC.MorphNodeTo2None; #through;
          case OPC.MorphNodeTo0Chain; #through;
          case OPC.MorphNodeTo1Chain; #through;
          case OPC.MorphNodeTo2Chain; #through;
          case OPC.MorphNodeTo1GlueInput; #through;
          case OPC.MorphNodeTo2GlueInput; #through;
          case OPC.MorphNodeTo1GlueOutput; #through;
          case OPC.MorphNodeTo2GlueOutput;
            target_opc := isel_get_u16(table, *idx);
            emit_node_info: u32;
            if opcode >= OPC.EmitNode1None && opcode <= OPC.EmitNode2Chain {
                emit_node_info = ifx opcode >= OPC.EmitNode0Chain && opcode <= OPC.EmitNode2Chain then cast(u32) OPFL_Chain else OPFL_None;
            } else if opcode >= OPC.MorphNodeTo1None && opcode <= OPC.MorphNodeTo2GlueOutput {
                if opcode >= OPC.MorphNodeTo0Chain && opcode <= OPC.MorphNodeTo2Chain emit_node_info = OPFL_Chain;
                else if opcode >= OPC.MorphNodeTo1GlueInput && opcode <= OPC.MorphNodeTo2GlueInput emit_node_info = OPFL_GlueInput;
                else if opcode >= OPC.MorphNodeTo1GlueOutput && opcode <= OPC.MorphNodeTo2GlueOutput emit_node_info = OPFL_GlueOutput;
                else emit_node_info = OPFL_None;
            } else emit_node_info = isel_get_u8(table, *idx);

            // Get the result VT list.
            num_vts: u32;
            if opcode >= OPC.MorphNodeTo0 && opcode <= OPC.MorphNodeTo2 num_vts = opcode - OPC.MorphNodeTo0;
            else if opcode >= OPC.MorphNodeTo1None && opcode <= OPC.MorphNodeTo2None num_vts = opcode - OPC.MorphNodeTo1None + 1;
            else if opcode >= OPC.MorphNodeTo0Chain && opcode <= OPC.MorphNodeTo2Chain num_vts = opcode - OPC.MorphNodeTo0Chain;
            else if opcode >= OPC.MorphNodeTo1GlueInput && opcode <= OPC.MorphNodeTo2GlueInput num_vts = opcode - OPC.MorphNodeTo1GlueInput + 1;
            else if opcode >= OPC.MorphNodeTo1GlueOutput && opcode <= OPC.MorphNodeTo2GlueOutput num_vts = opcode - OPC.MorphNodeTo1GlueOutput + 1;
            else if opcode >= OPC.EmitNode0 && opcode <= OPC.EmitNode2 num_vts = opcode - OPC.EmitNode0;
            else if opcode >= OPC.EmitNode1None && opcode <= OPC.EmitNode2None num_vts = opcode - OPC.EmitNode1None + 1;
            else if opcode >= OPC.EmitNode0Chain && opcode <= OPC.EmitNode2Chain num_vts = opcode - OPC.EmitNode0Chain;
            else num_vts = isel_get_u8(table, *idx);

            vts := *emit_vts;
            vts.count = 0;
            by_hw := opcode == OPC.EmitNodeByHwMode || opcode == OPC.MorphNodeToByHwMode;
            for i: 0..(cast(s64) num_vts) - 1 {
                vt := ifx by_hw then isel_get_hw_mode_vt(st, table, *idx) else isel_get_simple_vt(table, *idx);
                if vt == .iPTR vt = isel_pointer_ty(st);
                array_add(vts, vt);
            }
            if emit_node_info & OPFL_Chain array_add(vts, .Other);
            if emit_node_info & OPFL_GlueOutput array_add(vts, .Glue);
            vt_list := isel_get_vt_list(dag, vts.*);

            // Get the operand list.
            num_ops := isel_get_u8(table, *idx);
            ops := *emit_ops;
            ops.count = 0;
            if num_ops != 0 {
                oi := cast(u64) table[idx]; idx += 1;
                if oi & 128 oi = isel_get_vbr(oi, table, *idx);
                operand_index := cast(s64) oi;
                for i: 0..(cast(s64) num_ops) - 1 {
                    rec_no := cast(u64) operand_lists[operand_index]; operand_index += 1;
                    if rec_no & 128 rec_no = isel_get_vbr(rec_no, operand_lists, *operand_index);
                    assert(rec_no < cast(u64) recorded.count, "Invalid EmitNode");
                    array_add(ops, recorded[rec_no].v);
                }
            }

            // If there are variadic operands to add, handle them now.
            if emit_node_info & OPFL_VariadicInfo {
                // Determine the start index to copy from.
                first := isel_num_fixed_from_variadic_info(emit_node_info);
                if emit_node_info & OPFL_Chain first += 1;
                nops := cast(s64) isel_num_operands(dag, node_to_match);
                assert(nops >= first, "Invalid variadic node");
                // Copy all of the variadic operands, not including a potential glue input.
                for i: first..nops - 1 {
                    v := isel_operand(dag, node_to_match, cast(u32) i);
                    if isel_value_type(dag, v) == .Glue break;
                    array_add(ops, v);
                }
            }

            // If this has chain/glue inputs, add them.
            if emit_node_info & OPFL_Chain array_add(ops, input_chain);
            if !isel_is_null(deactivation_symbol) array_add(ops, deactivation_symbol);
            if (emit_node_info & OPFL_GlueInput) && !isel_is_null(input_glue) array_add(ops, input_glue);

            // Check whether any matched node could raise an FP exception. Since all such nodes must have a chain,
            // it suffices to check ChainNodesMatched. We need to perform this check before potentially modifying
            // one of the nodes via MorphNode.
            may_raise_fp_exception := false;
            for c: chain_nodes_matched
                if isel_may_raise_fp_exception(dag, c) && !isel_has_no_fp_except(dag, c) { may_raise_fp_exception = true; break; }

            // Create the node.
            res: u32;
            is_morph_node_to := opcode == OPC.MorphNodeTo || opcode == OPC.MorphNodeToByHwMode ||
                                (opcode >= OPC.MorphNodeTo0 && opcode <= OPC.MorphNodeTo2GlueOutput);
            if !is_morph_node_to {
                // If this is a normal EmitNode command, just create the new node and add the results to the
                // RecordedNodes list.
                res = isel_get_machine_node(dag, target_opc, node_to_match, vt_list, ops.*);
                // Add all the non-glue/non-chain results to the RecordedNodes list.
                for vt, i: vts.* {
                    if vt == .Other || vt == .Glue break;
                    array_add(*recorded, .{SDValue.{res, cast(u32) i}, ISEL_NO_NODE});
                }
            } else {
                assert(isel_opcode(dag, node_to_match) != ISD.DELETED_NODE, "NodeToMatch was removed partway through selection");
                mark := isel_deleted_mark(dag);
                res = isel_morph_node(st, node_to_match, target_opc, vt_list, ops.*, emit_node_info);
                // DAGNodeDeletedListener: drop deleted nodes from ChainNodesMatched.
                for d: isel_deleted_since(dag, mark) {
                    assert(d.e == ISEL_NO_NODE || !array_find(chain_nodes_matched, d.n), "Chain node replaced during MorphNode");
                    k := 0;
                    while k < chain_nodes_matched.count {
                        if chain_nodes_matched[k] == d.n array_ordered_remove_by_index(*chain_nodes_matched, k);
                        else k += 1;
                    }
                }
            }

            // Set the NoFPExcept flag when no original matched node could raise an FP exception, but the new node
            // potentially can.
            if !may_raise_fp_exception && isel_may_raise_fp_exception(dag, res) isel_set_no_fp_except(dag, res);

            // If the node had chain/glue results, update our notion of the current chain and glue.
            if emit_node_info & OPFL_GlueOutput {
                input_glue = SDValue.{res, (cast(u32) vts.count) - 1};
                if emit_node_info & OPFL_Chain input_chain = SDValue.{res, (cast(u32) vts.count) - 2};
            } else if emit_node_info & OPFL_Chain
                input_chain = SDValue.{res, (cast(u32) vts.count) - 1};

            // If the OPFL_MemRefs glue is set on this node, slap all of the accumulated memrefs onto it.
            if emit_node_info & OPFL_MemRefs {
                // Only attach load or store memory operands if the instruction does a load or store.
                may_load := mcid_has(target_opc, MCID.MayLoad);
                may_store := mcid_has(target_opc, MCID.MayStore);
                filtered: [..] u32;
                filtered.allocator = temp;
                for mmo: matched_mem_refs {
                    if isel_mmo_is_load(dag, mmo) { if may_load array_add(*filtered, mmo); }
                    else if isel_mmo_is_store(dag, mmo) { if may_store array_add(*filtered, mmo); }
                    else array_add(*filtered, mmo);
                }
                isel_set_node_mem_refs(dag, res, filtered);
            }

            // If this was a MorphNodeTo then we're completely done!
            if is_morph_node_to {
                // Update chain uses.
                isel_update_chains(st, res, input_chain, *chain_nodes_matched, true);
                return;
            }
            continue;
          case OPC.CompleteMatch;
            // The match has been completed, and any new nodes (if any) have been created. Patch up references to
            // the matched dag to use the newly created nodes.
            num_results := isel_get_u8(table, *idx);
            for i: 0..(cast(s64) num_results) - 1 {
                slot := cast(u64) table[idx]; idx += 1;
                if slot & 128 slot = isel_get_vbr(slot, table, *idx);
                assert(slot < cast(u64) recorded.count, "Invalid CompleteMatch");
                res := recorded[slot].v;
                isel_replace_uses(st, SDValue.{node_to_match, cast(u32) i}, res);
            }
            // Update chain uses.
            isel_update_chains(st, node_to_match, input_chain, *chain_nodes_matched, false);
            // If the root node defines glue, we need to update it to the glue result.
            nv := isel_num_values(dag, node_to_match);
            if isel_node_vt(dag, node_to_match, nv - 1) == .Glue && !isel_is_null(input_glue)
                isel_replace_uses(st, SDValue.{node_to_match, nv - 1}, input_glue);
            assert(isel_use_empty(dag, node_to_match), "Didn't replace all uses of the node?");
            isel_remove_dead_node(dag, node_to_match);
            return;
          case;
            isel_fatal(tprint("SelectCodeCommon: invalid matcher opcode % at index %", opcode, idx - 1));
        }

        assert(!ok);
        // If the code reached this point, then the match failed. See if there is another child to try in the
        // current 'Scope', otherwise pop it until we find a case to check.
        while true {
            if match_scopes.count == 0 {
                isel_cannot_yet_select(st, node_to_match);
                return;
            }
            // Restore the interpreter state back to the point where the scope was formed.
            last := *match_scopes[match_scopes.count - 1];
            recorded.count = last.num_recorded;
            // (node_stack held ns_count entries when the scope was pushed, so its capacity suffices; stacks are short)
            node_stack.count = last.ns_count;
            for k: 0..last.ns_count - 1 node_stack.data[k] = saved_stacks.data[last.ns_off + k];
            n = node_stack[node_stack.count - 1];
            if last.num_matched_mem_refs != matched_mem_refs.count matched_mem_refs.count = last.num_matched_mem_refs;
            idx = last.fail_index;
            input_chain = last.input_chain;
            input_glue = last.input_glue;
            if !last.has_chain_nodes_matched chain_nodes_matched.count = 0;
            // Check to see what the offset is at the new MatcherIndex. If it is zero we have reached the end of
            // this scope, otherwise we have another child in the current scope to try.
            num_to_skip := cast(u64) table[idx]; idx += 1;
            if num_to_skip & 128 num_to_skip = isel_get_vbr(num_to_skip, table, *idx);
            // If we have another child in this scope to match, update FailIndex and try it.
            if num_to_skip != 0 {
                last.fail_index = idx + cast(s64) num_to_skip;
                break;
            }
            // End of this scope, pop it and try the next child in the containing scope.
            saved_stacks.count = last.ns_off;
            pop(*match_scopes);
        }
    }
}

// appends all of b to a (one capacity check, one copy)
isel_append_values :: inline (a: *[..] $T, b: [] T) {
    old := a.count;
    if old + b.count > a.allocated array_reserve(a, max(old + b.count, a.allocated * 2, 16));
    a.count = old + b.count;
    for k: 0..b.count - 1 a.data[old + k] = b.data[k];   // (short: a NodeStack)
}

isel_trace := false;   // set by llc -jai-isel-trace (debugging aid)

// CannotYetSelect
isel_cannot_yet_select :: (st: *Isel_State, n: u32) {
    { dag := st.dag; d := tprint("unsupported: cannot select: % (instruction selection)", isd_node_name(isel_opcode(dag, n))); for k: 0..cast(s64) sd_nops(dag, n) - 1 { o := sd_op(dag, n, cast(u32) k); d = tprint("% [op% %:%]", d, k, isd_node_name(isel_opcode(dag, o.node)), mvt_name(sd_vt(dag, o))); } isel_fatal(d); }
}

isel_sign_extend64 :: (x: s64, bits: u64) -> s64 {
    if bits >= 64 || bits == 0 return x;
    sh := 64 - bits;
    return (cast,no_check(s64) ((cast,no_check(u64) x) << sh)) >> sh;
}

isel_fatal :: (msg: string) {
    fatal("%", msg);
}

// ---------------------------------------------------------------- simple Select_* (SelectionDAGISel.cpp)

// Select_UNDEF: IMPLICIT_DEF of the node's type
isel_select_undef :: (st: *Isel_State, n: u32) {
    isel_select_node_to(st.dag, n, X86.IMPLICIT_DEF, isel_node_vt_list(st.dag, n), .[]);
}

// Select_FAKE_USE: FAKE_USE chain, value
isel_select_fake_use :: (st: *Isel_State, n: u32) {
    isel_select_node_to(st.dag, n, X86.FAKE_USE, isel_node_vt_list(st.dag, n), .[isel_operand(st.dag, n, 1), isel_operand(st.dag, n, 0)]);
}

// Select_INLINEASM with SelectInlineAsmMemoryOperands: memory operands become the target's address operands
// (X86DAGToDAGISel::SelectInlineAsmMemoryOperand: selectAddr's five operands)
isel_select_inlineasm :: (st: *Isel_State, n: u32) {
    dag := st.dag;
    in_ops := sd_node_ops(dag, n);
    ops: [..] SDValue; ops.allocator = temp;
    for k: 0..3 array_add(*ops, in_ops[k]);   // chain, asm string, !srcloc, extra info
    e := in_ops.count;
    if sd_vt(dag, in_ops[e - 1]) == .Glue e -= 1;
    i := IA_OP_FIRST_OPERAND;
    while i != e {
        flags := cast(u32) sd_const_zext(dag, in_ops[i].node);
        kind := ia_flag_kind(flags);
        if kind != IA_KIND_MEM && kind != IA_KIND_FUNC {
            nv := cast(s64) ia_flag_num_operands(flags);
            for k: 0..nv array_add(*ops, in_ops[i + k]);
            i += nv + 1;
            continue;
        }
        assert(ia_flag_num_operands(flags) == 1, "Memory operand with multiple values?");
        tied, to := ia_flag_tied_to_def(flags);
        if tied isel_fatal("unsupported: inline asm memory operand tied to a definition");
        cid := ia_flag_mem_constraint(flags);
        sel: [5] Isel_Recorded;
        if !x86_select_addr(st, ISEL_NO_NODE, in_ops[i + 1], sel, 0) isel_fatal("Could not match memory address.  Inline asm failure!");
        f := ia_flag_set_mem_constraint(ia_flag(ifx kind == IA_KIND_MEM then cast(u32) IA_KIND_MEM else IA_KIND_FUNC, 5), cid);
        array_add(*ops, sd_get_target_constant(dag, f, .i32));
        for sel array_add(*ops, it.v);
        i += 2;
    }
    if e != in_ops.count array_add(*ops, in_ops[in_ops.count - 1]);
    nw := sd_get_node_vts(dag, ISD.INLINEASM, sd_get_vt_list(dag, .Other, .Glue), ops);
    isel_set_node_id(dag, nw.node, -1);
    isel_replace_uses_node(st, n, nw.node);
    isel_remove_dead_node(dag, n);
}

// Select_FREEZE: a COPY (TargetOpcode::COPY) of its operand
isel_select_freeze :: (st: *Isel_State, n: u32) {
    // TODO: We don't have FREEZE pseudo-instruction in MachineInstr-level now. If FREEZE instruction is added
    // later, the code below must be changed as well.
    isel_select_node_to(st.dag, n, X86.COPY, isel_node_vt_list(st.dag, n), .[isel_operand(st.dag, n, 0)]);
}

isel_select_unary_pseudo :: (st: *Isel_State, n: u32, opc: u32) {
    isel_select_node_to(st.dag, n, opc, isel_node_vt_list(st.dag, n), .[isel_operand(st.dag, n, 0)]);
}

// Select_MEMBARRIER: MEMBARRIER chain
isel_select_membarrier :: (st: *Isel_State, n: u32) {
    isel_select_node_to(st.dag, n, X86.MEMBARRIER, isel_node_vt_list(st.dag, n), .[isel_operand(st.dag, n, 0)]);
}

// Select_JUMP_TABLE_DEBUG_INFO
isel_select_jump_table_debug_info :: (st: *Isel_State, n: u32) {
    c := isel_constant_zext(st.dag, isel_operand(st.dag, n, 1).node);
    tc := isel_get_signed_target_constant(st.dag, cast,no_check(s64) c, n, .i64);   // isOpaque=true in LLVM
    isel_select_node_to(st.dag, n, X86.JUMP_TABLE_DEBUG_INFO, isel_get_vt_list(st.dag, .[MVT.Glue]), .[tc]);
}

// ---------------------------------------------------------------- DoInstructionSelection

isel_do_instruction_selection :: (st: *Isel_State) {
    dag := st.dag;
    x86_isel_preprocess_dag(st);

    // Select target instructions for the DAG.
    // Number all nodes with a topological order and set DAGSize.
    st.dag_size = isel_assign_topological_order(dag);

    // Create a dummy node (which is not added to allnodes), that adds a reference to the root node, preventing
    // it from being deleted, and tracking any changes of the root.
    dummy := isel_make_handle(dag, isel_root(dag));
    // ISelPosition: one past the root in all_nodes; the DAG advances it when the node there is deleted.
    isel_set_isel_position(dag, isel_all_nodes_next(dag, isel_root(dag).node));

    // The AllNodes list is now topological-sorted. Visit the nodes in reverse order (from the root back to the
    // entry token), so that each node is selected after all of its uses.
    while isel_get_isel_position(dag) != isel_all_nodes_first(dag) {
        node := isel_all_nodes_prev(dag, isel_get_isel_position(dag));
        isel_set_isel_position(dag, node);
        // Skip dead nodes. DAGCombiner is expected to eliminate all dead nodes, but sometimes it gets left with
        // dead nodes, so this is not optional.
        if isel_use_empty(dag, node) continue;
        // FIXME: strict FP opcodes (mutateStrictFPToFP when the action is Expand) are not supported yet.
        if isel_is_strict_fp_opcode(isel_opcode(dag, node)) isel_fatal("unsupported: strict FP nodes in instruction selection");
        x86_isel_select(st, node);
    }
    isel_set_isel_position(dag, ISEL_NO_NODE);
    isel_set_root(dag, isel_handle_value(dag, dummy));
    isel_remove_handle(dag, dummy);

    x86_isel_postprocess_dag(st);
}
