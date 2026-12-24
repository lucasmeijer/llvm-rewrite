// DAGTypeLegalizer: rewrite the DAG so every value has a legal type.
// Ports (a subset of) llvm/lib/CodeGen/SelectionDAG/LegalizeTypes.cpp (run, the promoted/expanded value maps,
// GetPromotedInteger/SExtPromotedInteger/ZExtPromotedInteger, PromoteTargetBoolean, SplitInteger, JoinIntegers) and
// LegalizeIntegerTypes.cpp (PromoteIntegerResult / PromoteIntegerOperand / ExpandIntegerResult /
// ExpandIntegerOperand for the node kinds below).
//
// Driver: DAGTypeLegalizer::run's worklist with NodeId states (ReadyToProcess / NewNode / Unanalyzed / Processed,
// kept in dag.n_id), AnalyzeNewNode / AnalyzeNewValue, ReplaceValueWith with the NodeUpdateListener (NodeDeleted /
// NodeUpdated events come from dag.events while ReplaceValueWith runs), NoteDeletion and ReplacedValues / RemapValue.
// The promoted / expanded / split / widened / scalarized values are keyed by value (node and result number) rather
// than by TableId; node rows are never reused, so a deleted node's keys can stay.

Xl_Type_Legalizer :: struct {
    dag: *Sel_Dag;
    st: *X86_Lowering;
    promoted: Table(u64, SDValue);
    expanded_lo: Table(u64, SDValue);
    expanded_hi: Table(u64, SDValue);   // (also the SplitVectors halves)
    widened: Table(u64, SDValue);       // WidenedVectors (xl_legalize_vec_types.jai)
    scalarized: Table(u64, SDValue);    // ScalarizedVectors (v1 types)
    changed: bool;
    replaced: Table(u64, SDValue);      // ReplacedValues
    worklist: [..] u32;                 // Worklist (LIFO)
}

// DAGTypeLegalizer's NodeId states
XL_TL_READY      :: 0;    // ReadyToProcess
XL_TL_NEW        :: -1;   // NewNode (a new SDNode's NodeId)
XL_TL_UNANALYZED :: -2;   // Unanalyzed
XL_TL_PROCESSED  :: -3;   // Processed

xl_vkey :: inline (v: SDValue) -> u64 { return ((cast(u64) v.node) << 32) | v.res; }

// RemapValue / RemapId: a value that was replaced becomes the value that replaced it, transitively
xl_tl_remap :: inline (tl: *Xl_Type_Legalizer, v: SDValue) -> SDValue {
    if tl.replaced.count == 0 return v;
    return xl_tl_remap_slow(tl, v);
}
xl_tl_remap_slow :: (tl: *Xl_Type_Legalizer, v_in: SDValue) -> SDValue {
    v := v_in;
    while true {
        found, r := table_find(*tl.replaced, xl_vkey(v));
        if !found break;
        assert(r != v, "Id is mapped to itself.");
        v = r;
    }
    return v;
}

// NoteDeletion(Old, New)
xl_tl_note_deletion :: (tl: *Xl_Type_Legalizer, old: u32, new: u32) {
    assert(old != new, "node replaced with self");
    for i: 0..cast(s64) sd_nvals(tl.dag, old) - 1 {
        o := SDValue.{old, cast(u32) i};
        nv := SDValue.{new, cast(u32) i};
        if o != nv table_set(*tl.replaced, xl_vkey(o), nv);
    }
}

// AnalyzeNewNode: the specified node is the root of a subtree of potentially new nodes. Correct any processed
// operands (this may change the node) and calculate the NodeId. If the node itself changes to a processed node, it
// is not remapped - the caller needs to take care of this. Returns the potentially changed node.
xl_tl_analyze_new_node :: (tl: *Xl_Type_Legalizer, n_in: u32) -> u32 {
    dag := tl.dag;
    n := n_in;
    // If this was an existing node that is already done, we're done.
    if dag.n_id[n] != XL_TL_NEW && dag.n_id[n] != XL_TL_UNANALYZED return n;
    // Okay, we know that this node is new. Recursively walk all of its operands to see if they are new also.
    new_ops: [..] SDValue; new_ops.allocator = temp;
    num_processed: s32 = 0;
    nops := cast(s64) sd_nops(dag, n);
    for i: 0..nops - 1 {
        orig := sd_op(dag, n, cast(u32) i);
        op := xl_tl_analyze_new_value(tl, orig);   // Op may morph.
        if dag.n_id[op.node] == XL_TL_PROCESSED num_processed += 1;
        if new_ops.count {
            // Some previous operand changed. Add this one to the list.
            array_add(*new_ops, op);
        } else if op != orig {
            // This is the first operand to change - add all operands so far.
            for k: 0..i - 1 array_add(*new_ops, sd_op(dag, n, cast(u32) k));
            array_add(*new_ops, op);
        }
    }
    // Some operands changed - update the node.
    if new_ops.count {
        m := sd_update_node_operands(dag, n, new_ops);
        if m != n {
            // The node morphed into a different node. Mark the original node NewNode to help basic correctness
            // checking.
            dag.n_id[n] = XL_TL_NEW;
            // It morphed into a previously analyzed node - nothing more to do.
            if dag.n_id[m] != XL_TL_NEW && dag.n_id[m] != XL_TL_UNANALYZED return m;
            // It morphed into a different new node: calculate its NodeId (its operands are the ones remapped above).
            n = m;
        }
    }
    // Calculate the NodeId.
    dag.n_id[n] = cast(s32) sd_nops(dag, n) - num_processed;
    if dag.n_id[n] == XL_TL_READY array_add(*tl.worklist, n);
    return n;
}
// AnalyzeNewValue: AnalyzeNewNode, updating the value; a processed node is remapped
xl_tl_analyze_new_value :: (tl: *Xl_Type_Legalizer, v: SDValue) -> SDValue {
    r := SDValue.{ xl_tl_analyze_new_node(tl, v.node), v.res };
    if tl.dag.n_id[r.node] == XL_TL_PROCESSED r = xl_tl_remap(tl, r);   // We were passed a processed node, or it morphed into one
    return r;
}

// IgnoreNodeResults: pretend all of this node's results are legal
xl_tl_ignore_node_results :: inline (dag: *Sel_Dag, n: u32) -> bool {
    o := dag.n_opc[n];
    return o == ISD.TargetConstant || o == ISD.Register;
}

// MVT.Other / Glue / Untyped and friends are always legal for the type legalizer.
xl_tl_type_action :: (tl: *Xl_Type_Legalizer, vt: MVT) -> s64 {
    if vt == .Other || vt == .Glue || vt == .Untyped || vt == .isVoid return TA_LEGAL;
    return xl_type_action_mvt(tl.st, vt);
}
xl_tl_is_legal :: (tl: *Xl_Type_Legalizer, vt: MVT) -> bool { return xl_tl_type_action(tl, vt) == TA_LEGAL; }
xl_tl_nvt :: (tl: *Xl_Type_Legalizer, vt: MVT) -> MVT { return xl_type_to_transform_to_mvt(tl.st, vt); }

// X86TargetLowering::getSetCCResultType for scalars (vectors: AVX-512 masks / same-width integer vectors)
xl_setcc_result_type :: (st: *X86_Lowering, vt: MVT) -> MVT {
    if !mvt_is_vector(vt) return .i8;
    if st_hasAVX512(st) xl_fatal("unsupported: AVX-512 vector setcc result type (vXi1)");
    return xl_vector_setcc_result_type(vt);
}

// GetPromotedInteger
xl_get_promoted :: (tl: *Xl_Type_Legalizer, v: SDValue) -> SDValue {
    found, p := table_find(*tl.promoted, xl_vkey(v));
    if !found xl_fatal(tprint("type legalizer: operand % of % was not promoted", v.res, isd_node_name(sd_opc(tl.dag, v.node))));
    return xl_tl_remap(tl, p);
}
// SExtPromotedInteger / ZExtPromotedInteger
xl_sext_promoted :: (tl: *Xl_Type_Legalizer, v: SDValue) -> SDValue {
    old_vt := sd_vt(tl.dag, v);
    p := xl_get_promoted(tl, v);
    return sd_get_node(tl.dag, ISD.SIGN_EXTEND_INREG, sd_vt(tl.dag, p), p, sd_get_value_type(tl.dag, old_vt));
}
xl_zext_promoted :: (tl: *Xl_Type_Legalizer, v: SDValue) -> SDValue {
    old_vt := sd_vt(tl.dag, v);
    p := xl_get_promoted(tl, v);
    return xl_get_zero_extend_in_reg(tl.dag, p, old_vt);
}
// SelectionDAG::getZeroExtendInReg: AND with the low-bits mask
xl_get_zero_extend_in_reg :: (dag: *Sel_Dag, v: SDValue, vt: MVT) -> SDValue {
    op_vt := sd_vt(dag, v);
    if op_vt == vt return v;
    bits := sd_scalar_bits(vt);   // (the element width for vectors)
    mask: u64 = ifx bits >= 64 then 0xFFFF_FFFF_FFFF_FFFF else ((cast(u64) 1) << bits) - 1;
    mask_hi: u64 = 0;   // the upper word of an i128 mask (e.g. zext-in-reg of i72 promoted to i128)
    if bits > 64 mask_hi = ifx bits >= 128 then 0xFFFF_FFFF_FFFF_FFFF else ((cast(u64) 1) << (bits - 64)) - 1;
    return sd_get_node(dag, ISD.AND, op_vt, v, sd_get_constant(dag, mask, op_vt, hi = mask_hi));
}
// TargetLowering::promoteTargetBoolean (x86 scalar booleans: ZeroOrOneBooleanContent -> ZERO_EXTEND)
xl_promote_target_boolean :: (tl: *Xl_Type_Legalizer, b: SDValue, val_vt: MVT) -> SDValue {
    bool_vt := xl_setcc_result_type(tl.st, val_vt);
    return sd_get_node(tl.dag, ISD.ZERO_EXTEND, bool_vt, b);
}

// SetPromotedInteger
xl_set_promoted :: (tl: *Xl_Type_Legalizer, from: SDValue, to: SDValue) {
    r := xl_tl_analyze_new_value(tl, to);
    table_set(*tl.promoted, xl_vkey(from), r);
    tl.changed = true;
}
// SetExpandedInteger / SetSplitVector
xl_set_expanded :: (tl: *Xl_Type_Legalizer, from: SDValue, lo: SDValue, hi: SDValue) {
    l := xl_tl_analyze_new_value(tl, lo);
    h := xl_tl_analyze_new_value(tl, hi);
    table_set(*tl.expanded_lo, xl_vkey(from), l);
    table_set(*tl.expanded_hi, xl_vkey(from), h);
    tl.changed = true;
}
xl_get_expanded :: (tl: *Xl_Type_Legalizer, v: SDValue) -> SDValue, SDValue {
    f1, lo := table_find(*tl.expanded_lo, xl_vkey(v));
    f2, hi := table_find(*tl.expanded_hi, xl_vkey(v));
    if !f1 || !f2 xl_fatal(tprint("type legalizer: operand % of % was not expanded", v.res, isd_node_name(sd_opc(tl.dag, v.node))));
    return xl_tl_remap(tl, lo), xl_tl_remap(tl, hi);
}
// ReplaceValueWith: the specified value was legalized to the specified other value. Update the DAG and NodeIds
// replacing any uses of From to use To instead.
xl_replace_value :: (tl: *Xl_Type_Legalizer, from: SDValue, to_in: SDValue) {
    if from == to_in return;   // (a sub-method that updated the node in place)
    assert(from.node != to_in.node, "Potential legalization loop!");
    dag := tl.dag;
    tl.changed = true;
    // If expansion produced new nodes, make sure they are properly marked.
    to := xl_tl_analyze_new_value(tl, to_in);
    // Anything that used the old node should now use the new one. Note that this can potentially cause recursive
    // merging. (NodeUpdateListener: the DAG records its NodeDeleted / NodeUpdated events while we listen.)
    nodes_to_analyze: [..] u32; nodes_to_analyze.allocator = temp;   // SmallSetVector: insertion order, unique
    was_listening := dag.listen_events;
    dag.listen_events = true;
    events_start := dag.events.count;
    rauw :: (from: SDValue, to: SDValue) #expand {
        e0 := dag.events.count;
        sd_replace_all_uses_with(dag, from, to);
        xl_tl_listen(tl, *nodes_to_analyze, e0);
    }
    while true {
        // The old node may be present in a map like ExpandedIntegers or PromotedIntegers. Inform maps about the
        // replacement.
        if from != to table_set(*tl.replaced, xl_vkey(from), to);
        rauw(from, to);
        // Process the list of nodes that need to be reanalyzed.
        while nodes_to_analyze.count {
            n := pop(*nodes_to_analyze);
            // The node was analyzed while reanalyzing an earlier node - it is safe to skip.
            if dag.n_id[n] != XL_TL_NEW continue;
            // Analyze the node's operands and recalculate the node ID.
            m := xl_tl_analyze_new_node(tl, n);
            if m != n {
                // The node morphed into a different node. Make everyone use the new node instead.
                assert(dag.n_id[m] != XL_TL_NEW, "Analysis resulted in NewNode!");
                assert(sd_nvals(dag, n) == sd_nvals(dag, m), "Node morphing changed the number of results!");
                for i: 0..cast(s64) sd_nvals(dag, n) - 1 {
                    old_val := SDValue.{n, cast(u32) i};
                    new_val := SDValue.{m, cast(u32) i};
                    if dag.n_id[m] == XL_TL_PROCESSED new_val = xl_tl_remap(tl, new_val);
                    rauw(old_val, new_val);
                    // Re-remap after the RAUW (it may have deleted nodes via CSE, adding ReplacedValues entries).
                    o2 := xl_tl_remap(tl, old_val);
                    n2 := xl_tl_remap(tl, new_val);
                    if o2 != n2 table_set(*tl.replaced, xl_vkey(o2), n2);
                }
                // The original node continues to exist in the DAG, marked NewNode.
            }
        }
        // When recursively update nodes with new nodes, it is possible to have new uses of From due to CSE. If this
        // happens, replace the new uses of From with To.
        if !sd_has_any_use_of_value(dag, from) break;
    }
    dag.listen_events = was_listening;
    dag.events.count = events_start;
}
// NodeUpdateListener::NodeDeleted / NodeUpdated for the events since `from`
xl_tl_listen :: (tl: *Xl_Type_Legalizer, nodes_to_analyze: *[..] u32, from: s64) {
    dag := tl.dag;
    set_insert :: (s: *[..] u32, n: u32) { for s.* if it == n return; array_add(s, n); }
    set_remove :: (s: *[..] u32, n: u32) { for s.* if it == n { array_ordered_remove_by_index(s, it_index); return; } }
    for k: from..dag.events.count - 1 {
        ev := dag.events[k];
        if ev.e != SD_NULL_NODE {
            // NodeDeleted(N, E): note the replacement N -> E in ReplacedValues; the deleted node will not be analyzed.
            xl_tl_note_deletion(tl, ev.n, ev.e);
            set_remove(nodes_to_analyze, ev.n);
            // The result of a ReplacedValues mapping is not allowed to be marked NewNode.
            if dag.n_id[ev.e] == XL_TL_NEW set_insert(nodes_to_analyze, ev.e);
        } else {
            // NodeUpdated(N): an operand may now be processed already; recompute its flags.
            dag.n_id[ev.n] = XL_TL_NEW;
            set_insert(nodes_to_analyze, ev.n);
        }
    }
}

// DAGTypeLegalizer::run
xl_legalize_types :: (dag: *Sel_Dag, st: *X86_Lowering) -> bool {
    tl: Xl_Type_Legalizer;
    tl.dag = dag; tl.st = st;
    tl.worklist.allocator = temp;
    changed := false;
    // A dummy handle (not in AllNodes) references the root, preventing it from being deleted and tracking any changes
    // of the root. (LLVM's HandleSDNode also passes through the worklist once the root is processed; it legalizes
    // nothing and creates nothing, so leaving it out does not change the order of the other nodes.)
    h := sd_handle_begin(dag, dag.root);
    saved_inserter_flags := dag.inserter_flags;
    // The root of the dag may dangle to deleted nodes until the type legalizer is done. Set it to null to avoid
    // confusion.
    dag.root = SD_NULL;
    // Walk all nodes in the graph, assigning them a NodeId of 'ReadyToProcess' (and remembering them) if they are
    // leaves and assigning 'Unanalyzed' if non-leaves.
    n := dag.first;
    while n != SD_NULL_NODE {
        if sd_nops(dag, n) == 0 { dag.n_id[n] = XL_TL_READY; array_add(*tl.worklist, n); }
        else dag.n_id[n] = XL_TL_UNANALYZED;
        n = dag.n_next[n];
    }
    // Now that we have a set of nodes to process, handle them all.
    while tl.worklist.count {
        n := pop(*tl.worklist);
        assert(dag.n_id[n] == XL_TL_READY, "Node should be ready if on worklist!");
        // Preserve fast math flags (SelectionDAG::FlagInserter for the nodes created while legalizing N)
        dag.inserter_flags = dag.n_flags[n] & SDF_FAST_MATH;
        node_done := false;
        if !xl_tl_ignore_node_results(dag, n) {
            // Scan the values produced by the node, checking to see if any result types are illegal. The calls must
            // take care of *all* of the node's results.
            for r_: 0..cast(s64) sd_nvals(dag, n) - 1 {
                r := cast(u32) r_;
                vt := sd_node_vt(dag, n, r);
                a := xl_tl_type_action(*tl, vt);
                if a == TA_LEGAL continue;
                if a == {
                    case TA_PROMOTE_INTEGER; xl_promote_integer_result(*tl, n, r);
                    case TA_EXPAND_INTEGER;  xl_expand_integer_result(*tl, n, r);
                    case TA_WIDEN_VECTOR;    xl_widen_vector_result(*tl, n, r);
                    case TA_SPLIT_VECTOR;    xl_split_vector_result(*tl, n, r);
                    case TA_SCALARIZE_VECTOR; xl_scalarize_vector_result(*tl, n, r);
                    case; xl_fatal(tprint("unsupported: type legalization action % for % (%)", a, mvt_name(vt), isd_node_name(sd_opc(dag, n))));
                }
                changed = true;
                node_done = true;
                break;
            }
        }
        if !node_done {
            // Scan the operand list for the node, handling any nodes with operands that are illegal. The calls must
            // either replace all of the node's results using ReplaceValueWith and return false, or update the
            // node's operands in place and return true.
            needs_reanalyzing := false;
            for i: 0..cast(s64) sd_nops(dag, n) - 1 {
                op := sd_op(dag, n, cast(u32) i);
                if xl_tl_ignore_node_results(dag, op.node) continue;
                vt := sd_vt(dag, op);
                a := xl_tl_type_action(*tl, vt);
                if a == TA_LEGAL continue;
                if a == {
                    case TA_PROMOTE_INTEGER; needs_reanalyzing = xl_promote_integer_operand(*tl, n, cast(u32) i);
                    case TA_EXPAND_INTEGER;  needs_reanalyzing = xl_expand_integer_operand(*tl, n, cast(u32) i);
                    case TA_WIDEN_VECTOR;    needs_reanalyzing = xl_widen_vector_operand(*tl, n, cast(u32) i);
                    case TA_SPLIT_VECTOR;    needs_reanalyzing = xl_split_vector_operand(*tl, n, cast(u32) i);
                    case TA_SCALARIZE_VECTOR; needs_reanalyzing = xl_scalarize_vector_operand(*tl, n, cast(u32) i);
                    case; xl_fatal(tprint("unsupported: type legalization action % for operand of %", a, isd_node_name(sd_opc(dag, n))));
                }
                changed = true;
                break;
            }
            // The sub-method updated N in place. Check to see if any operands are new, and if so, mark them. If the
            // node needs revisiting, don't add all users to the worklist etc.
            if needs_reanalyzing {
                assert(dag.n_id[n] == XL_TL_READY, "Node ID recalculated?");
                dag.n_id[n] = XL_TL_NEW;
                // Recompute the NodeId and correct processed operands, adding the node to the worklist if ready.
                m := xl_tl_analyze_new_node(*tl, n);
                // The node didn't morph - nothing special to do, it will be revisited.
                if m == n continue;
                // The node morphed - this is equivalent to legalizing by replacing every value of N with the
                // corresponding value of M. So do that now.
                assert(sd_nvals(dag, n) == sd_nvals(dag, m), "Node morphing changed the number of results!");
                for i: 0..cast(s64) sd_nvals(dag, n) - 1 xl_replace_value(*tl, .{n, cast(u32) i}, .{m, cast(u32) i});
                assert(dag.n_id[n] == XL_TL_NEW, "Unexpected node state!");
                // The node continues to live on as part of the NewNode fungus that grows on top of the useful nodes.
                continue;
            }
        }
        // NodeDone: the node was processed, potentially creating new nodes. Mark it as processed and add its users to
        // the worklist as appropriate.
        assert(dag.n_id[n] == XL_TL_READY, "Node ID recalculated?");
        dag.n_id[n] = XL_TL_PROCESSED;
        u := dag.n_first_use[n];
        while u != SD_NULL_NODE {
            user := dag.uses[u].user;
            u = dag.uses[u].next;
            if user == SD_NULL_NODE continue;   // (the root handle)
            node_id := dag.n_id[user];
            // This node has two options: it can either be a new node or its Node ID may be a count of the number of
            // operands it has that are not ready.
            if node_id > 0 {
                dag.n_id[user] = node_id - 1;
                // If this was the last use it was waiting on, add it to the ready list.
                if node_id - 1 == XL_TL_READY array_add(*tl.worklist, user);
                continue;
            }
            // If this is an unreachable new node, then ignore it. If it ever becomes reachable by being used by a
            // newly created node then it will be handled by AnalyzeNewNode.
            if node_id == XL_TL_NEW continue;
            // Otherwise, this node is new: this is the first operand of it that became ready. Its new NodeId is the
            // number of operands it has minus 1 (as this node is now processed).
            assert(node_id == XL_TL_UNANALYZED, "Unknown node ID!");
            dag.n_id[user] = cast(s32) sd_nops(dag, user) - 1;
            // If the node only has a single operand, it is now ready.
            if sd_nops(dag, user) == 1 array_add(*tl.worklist, user);
        }
    }
    dag.inserter_flags = saved_inserter_flags;
    // If the root changed (e.g. it was a dead load) update the root.
    dag.root = sd_handle_end(dag, h);
    // Remove dead nodes. Implicit folding by the DAG.getNode operators and node morphing can cause unreachable nodes
    // to be around with their flags set to new.
    sd_remove_dead_nodes(dag);
    return changed;
}

// ---------------------------------------------------------------- PromoteIntegerResult

xl_promote_integer_result :: (tl: *Xl_Type_Legalizer, n: u32, r: u32) {
    dag := tl.dag;
    opc := sd_opc(dag, n);
    vt := sd_node_vt(dag, n, r);
    nvt := xl_tl_nvt(tl, vt);
    res: SDValue;
    if opc == {
        case ISD.Constant;
            // PromoteIntRes_Constant: sign- or zero-extend per isSExtCheaperThanZExt (x86: zero-extend)
            v := sd_const_zext(dag, n);
            ext := ISD.ZERO_EXTEND;
            if ext == ISD.SIGN_EXTEND v = cast,no_check(u64) sd_const_sext(dag, n);
            res = sd_get_constant(dag, v, nvt, sd_opc(dag, n) == ISD.TargetConstant, sd_is_opaque(dag, n), hi = dag.n_aux2[n]);
        case ISD.UNDEF; res = sd_get_undef(dag, nvt);
        case ISD.POISON; res = sd_get_poison(dag, nvt);
        case ISD.INSERT_VECTOR_ELT;
            // PromoteIntRes_INSERT_VECTOR_ELT
            v0 := xl_get_promoted(tl, sd_op(dag, n, 0));
            elt := sd_get_node(dag, ISD.ANY_EXTEND, mvt_vector_element_type(nvt), sd_op(dag, n, 1));
            res = sd_get_node(dag, ISD.INSERT_VECTOR_ELT, nvt, v0, elt, sd_op(dag, n, 2));
        case ISD.VSELECT;
            // PromoteIntRes_VSELECT: select between the promoted operands (the mask is promoted as an operand)
            res = sd_get_node(dag, ISD.VSELECT, nvt, sd_op(dag, n, 0), xl_get_promoted(tl, sd_op(dag, n, 1)), xl_get_promoted(tl, sd_op(dag, n, 2)));
        case ISD.VECTOR_SHUFFLE;
            // PromoteIntRes_VECTOR_SHUFFLE: the same shuffle of the promoted operands
            v1 := xl_get_promoted(tl, sd_op(dag, n, 0));
            v2 := xl_get_promoted(tl, sd_op(dag, n, 1));
            res = sd_get_vector_shuffle(dag, nvt, v1, v2, sd_shuffle_mask(dag, n));
        case ISD.CONCAT_VECTORS;
            // PromoteIntRes_CONCAT_VECTORS (element-wise: extract, any-extend, rebuild)
            evt := mvt_vector_element_type(nvt);
            ops: [..] SDValue; ops.allocator = temp;
            for j: 0..sd_nops(dag, n) - 1 {
                o := sd_op(dag, n, j);
                ovt := sd_vt(dag, o);
                for k: 0..mvt_vector_num_elements(ovt) - 1 {
                    e := sd_get_extract_vector_elt(dag, mvt_vector_element_type(ovt), o, k);
                    array_add(*ops, sd_get_node(dag, ISD.ANY_EXTEND, evt, e));
                }
            }
            res = sd_get_build_vector(dag, nvt, ops);
        case ISD.EXTRACT_SUBVECTOR;
            // PromoteIntRes_EXTRACT_SUBVECTOR (the general path: extract the elements, any-extend, rebuild)
            in_op := sd_op(dag, n, 0);
            base := dag.n_aux[sd_op(dag, n, 1).node];
            evt := mvt_vector_element_type(nvt);
            ine := mvt_vector_element_type(sd_vt(dag, in_op));
            ops := NewArray(mvt_vector_num_elements(nvt), SDValue,, allocator = temp);
            for i: 0..ops.count - 1 {
                e := sd_get_extract_vector_elt(dag, ine, in_op, base + cast(u64) i);
                ops[i] = sd_get_node(dag, ISD.ANY_EXTEND, evt, e);
            }
            res = sd_get_build_vector(dag, nvt, ops);
        case ISD.BUILD_VECTOR;
            // PromoteIntRes_BUILD_VECTOR: any-extend every element to the promoted element type
            evt := mvt_vector_element_type(nvt);
            ops := NewArray(sd_nops(dag, n), SDValue,, allocator = temp);
            for i: 0..sd_nops(dag, n) - 1 {
                o := sd_op(dag, n, i);
                ops[i] = ifx sd_is_undef(dag, o) then sd_get_undef(dag, evt) else sd_get_any_ext_or_trunc(dag, o, evt);
            }
            res = sd_get_build_vector(dag, nvt, ops);
        case ISD.EXTRACT_VECTOR_ELT;
            // PromoteIntRes_EXTRACT_VECTOR_ELT
            res = sd_get_node(dag, ISD.EXTRACT_VECTOR_ELT, nvt, sd_op(dag, n, 0), sd_op(dag, n, 1));
        case ISD.SETCC;
            // PromoteIntRes_SETCC
            in_vt := sd_vt(dag, sd_op(dag, n, 0));
            svt := xl_setcc_result_type(tl.st, in_vt);
            if xl_tl_type_action(tl, svt) == TA_PROMOTE_INTEGER svt = nvt;
            setcc := sd_get_node_flags(dag, ISD.SETCC, svt, sd_node_ops(dag, n), dag.n_flags[n]);
            res = sd_get_sext_or_trunc(dag, setcc, nvt);
        case ISD.TRUNCATE;
            // PromoteIntRes_TRUNCATE
            in_op := sd_op(dag, n, 0);
            a := xl_tl_type_action(tl, sd_vt(dag, in_op));
            if a == TA_PROMOTE_INTEGER res = sd_get_node(dag, ISD.TRUNCATE, nvt, xl_get_promoted(tl, in_op));
            else if a == TA_EXPAND_INTEGER {
                // the truncate operates on the (still unexpanded) input: a no-op when it already has the promoted type
                res = ifx sd_vt(dag, in_op) == nvt then in_op else sd_get_node(dag, ISD.TRUNCATE, nvt, in_op);
            }
            else res = sd_get_node(dag, ISD.TRUNCATE, nvt, in_op);
        case ISD.ZERO_EXTEND; #through;
        case ISD.SIGN_EXTEND; #through;
        case ISD.ANY_EXTEND;
            // PromoteIntRes_INT_EXTEND
            in_op := sd_op(dag, n, 0);
            if xl_tl_type_action(tl, sd_vt(dag, in_op)) == TA_PROMOTE_INTEGER {
                p := xl_get_promoted(tl, in_op);
                if opc == ISD.SIGN_EXTEND p = sd_get_node(dag, ISD.SIGN_EXTEND_INREG, sd_vt(dag, p), p, sd_get_value_type(dag, sd_vt(dag, in_op)));
                else if opc == ISD.ZERO_EXTEND p = xl_get_zero_extend_in_reg(dag, p, sd_vt(dag, in_op));
                res = sd_get_any_ext_or_trunc(dag, p, nvt);
                if opc != ISD.ANY_EXTEND res = ifx mvt_size_in_bits(sd_vt(dag, p)) < mvt_size_in_bits(nvt) then sd_get_node(dag, opc, nvt, p) else res;
            } else {
                res = sd_get_node(dag, opc, nvt, in_op);
            }
        case ISD.AssertZext; #through;
        case ISD.AssertSext;
            // PromoteIntRes_AssertSext/Zext: assert on the promoted value
            p := xl_get_promoted(tl, sd_op(dag, n, 0));
            if opc == ISD.AssertSext p = xl_sext_promoted(tl, sd_op(dag, n, 0));
            res = sd_get_node(dag, opc, nvt, p, sd_op(dag, n, 1));
        case ISD.LOAD;
            // PromoteIntRes_LOAD: an extending load to the promoted type
            ext := sd_load_ext_type(dag, n);
            if ext == ISD.NON_EXTLOAD ext = ISD.EXTLOAD;
            ld := sd_get_ext_load(dag, ext, nvt, sd_op(dag, n, 0), sd_op(dag, n, 1), dag.n_mem_vt[n], dag.n_mmo[n]);
            xl_set_promoted(tl, .{n, 0}, ld);
            xl_replace_value(tl, .{n, 1}, .{ld.node, 1});
            return;
        case ISD.AND; #through;
        case ISD.OR; #through;
        case ISD.XOR; #through;
        case ISD.ADD; #through;
        case ISD.SUB; #through;
        case ISD.MUL;
            // PromoteIntRes_SimpleIntBinOp: any-extended operands
            a := xl_get_promoted(tl, sd_op(dag, n, 0));
            b := xl_get_promoted(tl, sd_op(dag, n, 1));
            res = sd_get_node_flags(dag, opc, nvt, .[a, b], dag.n_flags[n] & ~cast(u32) (SDF_NUW | SDF_NSW));
        case ISD.SMIN; #through;
        case ISD.SMAX;
            // PromoteIntRes_SExtIntBinOp
            a := xl_sext_promoted(tl, sd_op(dag, n, 0));
            b := xl_sext_promoted(tl, sd_op(dag, n, 1));
            res = sd_get_node(dag, opc, nvt, a, b);
        case ISD.UMIN; #through;
        case ISD.UMAX;
            // PromoteIntRes_UMINUMAX: zero-extended operands
            a := xl_zext_promoted(tl, sd_op(dag, n, 0));
            b := xl_zext_promoted(tl, sd_op(dag, n, 1));
            res = sd_get_node(dag, opc, nvt, a, b);
        case ISD.SDIV; #through;
        case ISD.SREM;
            a := xl_sext_promoted(tl, sd_op(dag, n, 0));
            b := xl_sext_promoted(tl, sd_op(dag, n, 1));
            res = sd_get_node(dag, opc, nvt, a, b);
        case ISD.UDIV; #through;
        case ISD.UREM;
            a := xl_zext_promoted(tl, sd_op(dag, n, 0));
            b := xl_zext_promoted(tl, sd_op(dag, n, 1));
            res = sd_get_node(dag, opc, nvt, a, b);
        case ISD.SHL;
            a := xl_get_promoted(tl, sd_op(dag, n, 0));
            res = sd_get_node(dag, opc, nvt, a, xl_promoted_shift_amount(tl, sd_op(dag, n, 1)));
        case ISD.SRA;
            a := xl_sext_promoted(tl, sd_op(dag, n, 0));
            res = sd_get_node(dag, opc, nvt, a, xl_promoted_shift_amount(tl, sd_op(dag, n, 1)));
        case ISD.SRL;
            a := xl_zext_promoted(tl, sd_op(dag, n, 0));
            res = sd_get_node(dag, opc, nvt, a, xl_promoted_shift_amount(tl, sd_op(dag, n, 1)));
        case ISD.SELECT;
            // PromoteIntRes_SELECT: the condition stays (operand promotion handles an illegal i1)
            a := xl_get_promoted(tl, sd_op(dag, n, 1));
            b := xl_get_promoted(tl, sd_op(dag, n, 2));
            res = sd_get_node(dag, ISD.SELECT, nvt, sd_op(dag, n, 0), a, b);
        case ISD.SADDO; #through;
        case ISD.UADDO; #through;
        case ISD.SSUBO; #through;
        case ISD.USUBO; #through;
        case ISD.SMULO; #through;
        case ISD.UMULO;
            // PromoteIntRes_Overflow (ResNo 1): simply change the type of the boolean result
            if r != 1 xl_fatal(tprint("unsupported: promoting the value result of % (%)", isd_node_name(opc), mvt_name(vt)));
            res = xl_promote_int_res_overflow(tl, n, nvt);
        case ISD.UADDO_CARRY; #through;
        case ISD.USUBO_CARRY;
            // PromoteIntRes_UADDSUBO_CARRY
            if r == 1 { res = xl_promote_int_res_overflow(tl, n, nvt); }
            else {
                // Sign-extend the operands so the carry computed by the wide operation equals the narrow one's.
                lhs := xl_sext_promoted(tl, sd_op(dag, n, 0));
                rhs := xl_sext_promoted(tl, sd_op(dag, n, 1));
                nn := sd_get_node_vts(dag, opc, sd_get_vt_list(dag, sd_vt(dag, lhs), sd_node_vt(dag, n, 1)), .[lhs, rhs, sd_op(dag, n, 2)]);
                // Update the users of the original carry/borrow value.
                xl_replace_value(tl, .{n, 1}, .{nn.node, 1});
                res = .{nn.node, 0};
            }
        case ISD.SADDO_CARRY; #through;
        case ISD.SSUBO_CARRY;
            // PromoteIntRes_SADDSUBO_CARRY
            if r != 1 xl_fatal(tprint("unsupported: promoting the value result of % (%)", isd_node_name(opc), mvt_name(vt)));
            res = xl_promote_int_res_overflow(tl, n, nvt);
        case ISD.BITREVERSE;
            // PromoteIntRes_BITREVERSE: bitreverse in the wider type, shifted down by the extra bits (the early
            // expandBITREVERSE of LLVM only changes the node sequence)
            a := xl_get_promoted(tl, sd_op(dag, n, 0));
            diff := mvt_size_in_bits(nvt) - mvt_size_in_bits(vt);
            res = sd_get_node(dag, ISD.SRL, nvt, sd_get_node(dag, ISD.BITREVERSE, nvt, a), sd_get_constant(dag, diff, xl_shift_amount_ty(nvt)));
        case ISD.CopyFromReg;
            xl_fatal("unsupported: CopyFromReg of an illegal type");
        case ISD.ATOMIC_CMP_SWAP_WITH_SUCCESS;
            if r != 1 xl_fatal("unsupported: promoting the value result of a cmpxchg");
            v0, ch, ok := xl_promote_atomic_cmp_swap_success(dag, tl.st, n, nvt);
            xl_replace_value(tl, .{n, 0}, v0);
            xl_replace_value(tl, .{n, 2}, ch);
            res = ok;
        case ISD.BITCAST;
            // PromoteIntRes_BITCAST (scalar cases): a promoted input of the same promoted size converts directly,
            // anything else goes through a stack slot (CreateStackStoreLoad) and is any-extended
            in_op := sd_op(dag, n, 0);
            in_vt := sd_vt(dag, in_op);
            a := xl_tl_type_action(tl, in_vt);
            if mvt_is_vector(in_vt) || mvt_is_vector(nvt) xl_fatal("unsupported: promoting a vector bitcast");
            if a == TA_PROMOTE_INTEGER && mvt_size_in_bits(xl_tl_nvt(tl, in_vt)) == mvt_size_in_bits(nvt) {
                res = sd_get_node(dag, ISD.BITCAST, nvt, xl_get_promoted(tl, in_op));
            } else if a == TA_LEGAL {
                res = sd_get_node(dag, ISD.ANY_EXTEND, nvt, xl_create_stack_store_load(dag, in_op, vt));
            } else xl_fatal(tprint("unsupported: promoting a bitcast from % (type action %)", mvt_name(in_vt), a));
        case ISD.MERGE_VALUES;
            // PromoteIntRes_MERGE_VALUES: DisintegrateMERGE_VALUES (every other result becomes its operand), then
            // the promoted operand
            for k: 0..cast(s64) sd_nvals(dag, n) - 1 if k != r xl_replace_value(tl, .{n, cast(u32) k}, sd_op(dag, n, cast(u32) k));
            res = xl_get_promoted(tl, sd_op(dag, n, r));
        case ISD.FREEZE;
            res = sd_get_node(dag, ISD.FREEZE, nvt, xl_get_promoted(tl, sd_op(dag, n, 0)));
        case ISD.SIGN_EXTEND_INREG;
            // PromoteIntRes_SIGN_EXTEND_INREG (SimplifyDemandedBits forms it from sra (shl x, c), c)
            p := xl_get_promoted(tl, sd_op(dag, n, 0));
            res = sd_get_node(dag, ISD.SIGN_EXTEND_INREG, sd_vt(dag, p), p, sd_op(dag, n, 1));
        case ISD.FP_TO_SINT; #through;
        case ISD.FP_TO_UINT;
            // PromoteIntRes_FP_TO_XINT: FP_TO_SINT to the wider type (FP_TO_UINT -> FP_TO_SINT when legal) + assert
            new_opc := opc;
            if opc == ISD.FP_TO_UINT && !xl_is_operation_legal_or_custom(tl.st, ISD.FP_TO_UINT, nvt) && xl_is_operation_legal_or_custom(tl.st, ISD.FP_TO_SINT, nvt) new_opc = ISD.FP_TO_SINT;
            r0 := sd_get_node(dag, new_opc, nvt, sd_op(dag, n, 0));
            res = sd_get_node(dag, cast(u32) ifx opc == ISD.FP_TO_UINT then ISD.AssertZext else ISD.AssertSext, nvt, r0, sd_get_value_type(dag, vt));
        case;
            xl_fatal(tprint("unsupported: promoting the result of % (%)", isd_node_name(opc), mvt_name(vt)));
    }
    xl_set_promoted(tl, .{n, r}, res);
}

// PromoteIntRes_Overflow: change the type of the boolean result (getSetCCResultType of the value type), the carry
// operand of the *_CARRY forms as a promoted target boolean; returns the new boolean in the promoted type NVT
xl_promote_int_res_overflow :: (tl: *Xl_Type_Legalizer, n: u32, nvt: MVT) -> SDValue {
    dag := tl.dag;
    vt := sd_node_vt(dag, n, 0);
    svt := xl_setcc_result_type(tl.st, vt);
    ops: [3] SDValue;
    nops := sd_nops(dag, n);
    assert(nops <= 3);
    ops[0] = sd_op(dag, n, 0); ops[1] = sd_op(dag, n, 1);
    if nops == 3 ops[2] = xl_promote_target_boolean(tl, sd_op(dag, n, 2), vt);
    nn := sd_get_node_vts(dag, sd_opc(dag, n), sd_get_vt_list(dag, vt, svt), array_view(ops, 0, nops));
    // Modified the sum result - switch anything that used the old sum to use the new one.
    xl_replace_value(tl, .{n, 0}, .{nn.node, 0});
    // Convert to the expected type (getBoolExtOrTrunc; ZeroOrOne booleans).
    b := SDValue.{nn.node, 1};
    if mvt_size_in_bits(nvt) < mvt_size_in_bits(svt) return sd_get_node(dag, ISD.TRUNCATE, nvt, b);
    if mvt_size_in_bits(nvt) > mvt_size_in_bits(svt) return sd_get_node(dag, ISD.ZERO_EXTEND, nvt, b);
    return b;
}

// The shift amount of a promoted shift: ZExtPromotedInteger when the amount itself was promoted.
xl_promoted_shift_amount :: (tl: *Xl_Type_Legalizer, amt: SDValue) -> SDValue {
    if xl_tl_type_action(tl, sd_vt(tl.dag, amt)) == TA_PROMOTE_INTEGER return xl_zext_promoted(tl, amt);
    return amt;
}

// ---------------------------------------------------------------- PromoteIntegerOperand

xl_promote_integer_operand :: (tl: *Xl_Type_Legalizer, n: u32, op_no: u32) -> bool {
    dag := tl.dag;
    opc := sd_opc(dag, n);
    res: SDValue;
    ops := sd_node_ops(dag, n);
    if opc == {
        case ISD.BRCOND;
            // PromoteIntOp_BRCOND
            new_ops := SDValue.[ops[0], xl_promote_target_boolean(tl, ops[1], .Other), ops[2]];
            nn := sd_update_node_operands(dag, n, new_ops);
            tl.changed = true;
            // (UpdateNodeOperands: N itself when updated in place, else the existing equal node)
            if nn == n return true;
            xl_replace_value(tl, .{n, 0}, .{nn, 0});
            return false;
        case ISD.STORE;
            // PromoteIntOp_STORE: truncating store of the promoted value
            assert(op_no == 1);
            val := xl_get_promoted(tl, ops[1]);
            st := sd_get_trunc_store(dag, ops[0], val, ops[2], dag.n_mem_vt[n], dag.n_mmo[n]);
            xl_replace_value(tl, .{n, 0}, st);
            return false;
        case ISD.ZERO_EXTEND;
            p := xl_get_promoted(tl, ops[0]);
            p = sd_get_any_ext_or_trunc(dag, p, sd_node_vt(dag, n, 0));
            res = xl_get_zero_extend_in_reg(dag, p, sd_vt(dag, ops[0]));
        case ISD.SIGN_EXTEND;
            p := xl_get_promoted(tl, ops[0]);
            p = sd_get_any_ext_or_trunc(dag, p, sd_node_vt(dag, n, 0));
            res = sd_get_node(dag, ISD.SIGN_EXTEND_INREG, sd_node_vt(dag, n, 0), p, sd_get_value_type(dag, sd_vt(dag, ops[0])));
        case ISD.ANY_EXTEND;
            res = sd_get_any_ext_or_trunc(dag, xl_get_promoted(tl, ops[0]), sd_node_vt(dag, n, 0));
        case ISD.TRUNCATE;
            res = sd_get_node(dag, ISD.TRUNCATE, sd_node_vt(dag, n, 0), xl_get_promoted(tl, ops[0]));
        case ISD.SELECT;
            // PromoteIntOp_SELECT: the i1 condition becomes a promoted target boolean
            assert(op_no == 0);
            // (OpVT = the scalar type of the selected values for SELECT: a vector SELECT keeps a scalar condition)
            sel_vt := sd_vt(dag, ops[1]);
            if mvt_is_vector(sel_vt) sel_vt = mvt_vector_element_type(sel_vt);
            cond := xl_promote_target_boolean(tl, ops[0], sel_vt);
            res = sd_get_node(dag, ISD.SELECT, sd_node_vt(dag, n, 0), cond, ops[1], ops[2]);
        case ISD.SETCC;
            // PromoteIntOp_SETCC: PromoteSetCCOperands (signed predicates sign-extend, the rest zero-extend)
            cc := sd_cond_code(dag, ops[2]);
            a, b: SDValue;
            if sd_cc_is_signed(cc) { a = xl_sext_promoted(tl, ops[0]); b = xl_sext_promoted(tl, ops[1]); }
            else { a = xl_zext_promoted(tl, ops[0]); b = xl_zext_promoted(tl, ops[1]); }
            res = sd_get_node_flags(dag, ISD.SETCC, sd_node_vt(dag, n, 0), .[a, b, ops[2]], dag.n_flags[n]);
        case ISD.SHL; #through;
        case ISD.SRA; #through;
        case ISD.SRL;
            assert(op_no == 1);
            res = sd_get_node(dag, opc, sd_node_vt(dag, n, 0), ops[0], xl_zext_promoted(tl, ops[1]));
        case ISD.CopyToReg;
            xl_fatal("unsupported: CopyToReg of an illegal type");
        case ISD.EXTRACT_VECTOR_ELT;
            // PromoteIntOp_EXTRACT_VECTOR_ELT
            v0 := xl_get_promoted(tl, ops[0]);
            v1 := sd_get_zext_or_trunc(dag, ops[1], .i64);
            ext := sd_get_node(dag, ISD.EXTRACT_VECTOR_ELT, mvt_vector_element_type(sd_vt(dag, v0)), v0, v1);
            res = sd_get_any_ext_or_trunc(dag, ext, sd_node_vt(dag, n, 0));
        case ISD.VSELECT;
            // PromoteIntOp_SELECT for a vector condition: PromoteTargetBoolean (vectors: sign-extend)
            assert(op_no == 0);
            cvt := xl_setcc_result_type(tl.st, sd_vt(dag, ops[1]));
            cond := sd_get_node(dag, ISD.SIGN_EXTEND, cvt, ops[0]);
            res = sd_get_node(dag, ISD.VSELECT, sd_node_vt(dag, n, 0), cond, ops[1], ops[2]);
        case ISD.SINT_TO_FP;
            res = sd_get_node(dag, opc, sd_node_vt(dag, n, 0), xl_sext_promoted(tl, ops[0]));
        case ISD.UINT_TO_FP;
            res = sd_get_node(dag, opc, sd_node_vt(dag, n, 0), xl_zext_promoted(tl, ops[0]));
        case ISD.CTTZ_ELTS; #through;
        case ISD.CTTZ_ELTS_ZERO_POISON;
            // PromoteIntOp_UnaryBooleanVectorOp: vector booleans are 0 / -1 on x86 (sign-extend)
            res = sd_get_node(dag, opc, sd_node_vt(dag, n, 0), xl_sext_promoted(tl, ops[0]));
        case;
            xl_fatal(tprint("unsupported: promoting operand % of %", op_no, isd_node_name(opc)));
    }
    // If the result is N, the sub-method updated N in place. Tell the legalizer core about this.
    if res.node == n return true;
    // Update the DAG with the new node.
    xl_replace_value(tl, .{n, 0}, res);
    return false;
}

// ---------------------------------------------------------------- ExpandIntegerResult / ExpandIntegerOperand

xl_expand_integer_result :: (tl: *Xl_Type_Legalizer, n: u32, r: u32) {
    dag := tl.dag;
    opc := sd_opc(dag, n);
    vt := sd_node_vt(dag, n, r);
    nvt := xl_tl_nvt(tl, vt);
    nbits := mvt_size_in_bits(nvt);
    lo, hi: SDValue;
    if opc == {
        case ISD.Constant;
            // ExpandIntRes_Constant
            if nbits != 64 xl_fatal("unsupported: expanding a constant wider than 128 bits");
            is_target := opc == ISD.TargetConstant;
            lo = sd_get_constant(dag, dag.n_aux[n], nvt, is_target, sd_is_opaque(dag, n));
            hi = sd_get_constant(dag, dag.n_aux2[n], nvt, is_target, sd_is_opaque(dag, n));
        case ISD.UNDEF;
            lo = sd_get_undef(dag, nvt); hi = lo;
        case ISD.AND; #through;
        case ISD.OR; #through;
        case ISD.XOR;
            // ExpandIntRes_Logical
            ll, lh := xl_get_expanded(tl, sd_op(dag, n, 0));
            rl, rh := xl_get_expanded(tl, sd_op(dag, n, 1));
            lo = sd_get_node(dag, opc, nvt, ll, rl);
            hi = sd_get_node(dag, opc, nvt, lh, rh);
        case ISD.ADD; #through;
        case ISD.SUB;
            // ExpandIntRes_ADDSUB: UADDO/USUBO + UADDO_CARRY/USUBO_CARRY (legal or custom on x86)
            ll, lh := xl_get_expanded(tl, sd_op(dag, n, 0));
            rl, rh := xl_get_expanded(tl, sd_op(dag, n, 1));
            vts := sd_get_vt_list(dag, nvt, xl_setcc_result_type(tl.st, nvt));
            if opc == ISD.ADD {
                lo = sd_get_node_vts(dag, ISD.UADDO, vts, .[ll, rl]);
                hi = sd_get_node_vts(dag, ISD.UADDO_CARRY, vts, .[lh, rh, .{lo.node, 1}]);
            } else {
                lo = sd_get_node_vts(dag, ISD.USUBO, vts, .[ll, rl]);
                hi = sd_get_node_vts(dag, ISD.USUBO_CARRY, vts, .[lh, rh, .{lo.node, 1}]);
            }
            hi.res = 0;
        case ISD.UADDO; #through;
        case ISD.USUBO;
            // ExpandIntRes_UADDSUBO with the carry op (UADDO_CARRY / USUBO_CARRY are Custom for the expanded type)
            if r != 0 xl_fatal(tprint("unsupported: expanding result % of %", r, isd_node_name(opc)));
            carry_op: u32 = ifx opc == ISD.UADDO then cast(u32) ISD.UADDO_CARRY else ISD.USUBO_CARRY;
            if !xl_is_operation_legal_or_custom(tl.st, carry_op, nvt) xl_fatal(tprint("unsupported: expanding % without %", isd_node_name(opc), isd_node_name(carry_op)));
            ll, lh := xl_get_expanded(tl, sd_op(dag, n, 0));
            rl, rh := xl_get_expanded(tl, sd_op(dag, n, 1));
            vts := sd_get_vt_list(dag, nvt, sd_node_vt(dag, n, 1));
            lo = sd_get_node_vts(dag, opc, vts, .[ll, rl]);
            hi = sd_get_node_vts(dag, carry_op, vts, .[lh, rh, .{lo.node, 1}]);
            // Legalized the flag result - switch anything that used the old flag to use the new one.
            xl_replace_value(tl, .{n, 1}, .{hi.node, 1});
            lo.res = 0; hi.res = 0;
        case ISD.ZERO_EXTEND; #through;
        case ISD.ANY_EXTEND; #through;
        case ISD.SIGN_EXTEND;
            // ExpandIntRes_{ZERO,ANY,SIGN}_EXTEND (operand narrower than the half type)
            in_op := sd_op(dag, n, 0);
            in_bits := mvt_size_in_bits(sd_vt(dag, in_op));
            if in_bits > nbits {
                // For example, extension of an i48 to an i64: the operand promotes to the result type; split the
                // promoted value and fix up the excess bits of the high half.
                if xl_tl_type_action(tl, sd_vt(dag, in_op)) != TA_PROMOTE_INTEGER xl_fatal("unsupported: extend from a type wider than the half that is not promoted");
                p := xl_get_promoted(tl, in_op);
                if sd_vt(dag, p) != vt xl_fatal("unsupported: extend operand over-promoted");
                lo, hi = xl_split_integer(tl, p);
                excess := in_bits - nbits;
                if opc == ISD.ZERO_EXTEND {
                    mask: u64 = ifx excess >= 64 then ~cast(u64) 0 else ((cast(u64) 1) << cast(u64) excess) - 1;
                    hi = sd_get_node(dag, ISD.AND, nvt, hi, sd_get_constant(dag, mask, nvt));
                } else if opc == ISD.SIGN_EXTEND {
                    evt := mvt_get_integer_vt(cast(u32) excess);
                    if evt == .INVALID_SIMPLE_VALUE_TYPE xl_fatal(tprint("unsupported: sign_extend_inreg from extended type i%", excess));
                    hi = sd_get_node(dag, ISD.SIGN_EXTEND_INREG, nvt, hi, sd_get_value_type(dag, evt));
                }
                xl_set_expanded(tl, .{n, r}, lo, hi);
                return;
            }
            lo = sd_get_node(dag, opc, nvt, in_op);
            if lo.node == in_op.node && sd_vt(dag, in_op) == nvt lo = in_op;
            if opc == ISD.ZERO_EXTEND hi = sd_get_constant(dag, 0, nvt);
            else if opc == ISD.ANY_EXTEND hi = sd_get_undef(dag, nvt);
            else hi = sd_get_node(dag, ISD.SRA, nvt, lo, sd_get_constant(dag, nbits - 1, xl_shift_amount_ty(nvt)));
        case ISD.TRUNCATE;
            ll, lh := xl_get_expanded(tl, sd_op(dag, n, 0));
            xl_fatal("unsupported: truncate to an expanded type");
        case ISD.LOAD;
            // ExpandIntRes_LOAD (unindexed)
            chain := sd_op(dag, n, 0); ptr := sd_op(dag, n, 1);
            m := dag.mmos[dag.n_mmo[n]];
            ext := sd_load_ext_type(dag, n);
            mem_vt := dag.n_mem_vt[n];
            if ext != ISD.NON_EXTLOAD {
                if mvt_size_in_bits(mem_vt) <= nbits {
                    lo = sd_get_ext_load(dag, ext, nvt, chain, ptr, mem_vt, dag.n_mmo[n]);
                    ch := SDValue.{lo.node, 1};
                    if ext == ISD.SEXTLOAD hi = sd_get_node(dag, ISD.SRA, nvt, lo, sd_get_constant(dag, nbits - 1, xl_shift_amount_ty(nvt)));
                    else if ext == ISD.ZEXTLOAD hi = sd_get_constant(dag, 0, nvt);
                    else hi = sd_get_undef(dag, nvt);
                    xl_replace_value(tl, .{n, 1}, ch);
                } else {
                    // little endian: the low half is a normal load, the high half an extending load of the excess bits
                    mlo := m; mlo.size = nbits / 8;
                    lo = sd_get_load(dag, nvt, chain, ptr, sd_new_mmo(dag, mlo));
                    excess := mvt_size_in_bits(mem_vt) - nbits;
                    ptr_hi := sd_get_node(dag, ISD.ADD, sd_vt(dag, ptr), ptr, sd_get_constant(dag, nbits / 8, sd_vt(dag, ptr)));
                    mhi := m; mhi.size = (excess + 7) / 8; mhi.offset += nbits / 8;
                    hi = sd_get_ext_load(dag, ext, nvt, chain, ptr_hi, evt_get_integer_vt(excess), sd_new_mmo(dag, mhi));
                    ch := sd_get_token_factor(dag, .[SDValue.{lo.node, 1}, SDValue.{hi.node, 1}]);
                    xl_replace_value(tl, .{n, 1}, ch);
                }
                xl_set_expanded(tl, .{n, r}, lo, hi);
                return;
            }
            mlo := m; mlo.size = nbits / 8;
            lo = sd_get_load(dag, nvt, chain, ptr, sd_new_mmo(dag, mlo));
            ptr_hi := sd_get_node(dag, ISD.ADD, sd_vt(dag, ptr), ptr, sd_get_constant(dag, nbits / 8, sd_vt(dag, ptr)));
            mhi := m; mhi.size = nbits / 8; mhi.offset += nbits / 8;
            if mhi.align > nbits / 8 mhi.align = nbits / 8;
            hi = sd_get_load(dag, nvt, chain, ptr_hi, sd_new_mmo(dag, mhi));
            ch := sd_get_token_factor(dag, .[SDValue.{lo.node, 1}, SDValue.{hi.node, 1}]);
            xl_replace_value(tl, .{n, 1}, ch);
        case ISD.BUILD_PAIR;
            lo = sd_op(dag, n, 0); hi = sd_op(dag, n, 1);
        case ISD.SELECT;
            // ExpandIntRes_SELECT
            ll, lh := xl_get_expanded(tl, sd_op(dag, n, 1));
            rl, rh := xl_get_expanded(tl, sd_op(dag, n, 2));
            c := sd_op(dag, n, 0);
            lo = sd_get_node(dag, ISD.SELECT, nvt, c, ll, rl);
            hi = sd_get_node(dag, ISD.SELECT, nvt, c, lh, rh);
        case ISD.MUL;
            // ExpandIntRes_MUL with a legal UMUL_LOHI on the half type:
            // lo:hi = umul_lohi(ll, rl); hi += ll*rh + lh*rl
            ll, lh := xl_get_expanded(tl, sd_op(dag, n, 0));
            rl, rh := xl_get_expanded(tl, sd_op(dag, n, 1));
            if !xl_is_operation_legal_or_custom(tl.st, ISD.UMUL_LOHI, nvt) xl_fatal("unsupported: i128 multiply without UMUL_LOHI");
            m := sd_get_node_vts(dag, ISD.UMUL_LOHI, sd_get_vt_list(dag, nvt, nvt), .[ll, rl]);
            lo = .{m.node, 0};
            hi = .{m.node, 1};
            hi = sd_get_node(dag, ISD.ADD, nvt, hi, sd_get_node(dag, ISD.MUL, nvt, ll, rh));
            hi = sd_get_node(dag, ISD.ADD, nvt, hi, sd_get_node(dag, ISD.MUL, nvt, lh, rl));
        case ISD.SHL; #through;
        case ISD.SRL; #through;
        case ISD.SRA;
            lo, hi = xl_expand_shift(tl, n, nvt);
        case ISD.FP_TO_SINT; #through;
        case ISD.FP_TO_UINT;
            // ExpandIntRes_FP_TO_XINT: a libcall (RTLIB::getFPTOSINT / getFPTOUINT)
            src := sd_op(dag, n, 0);
            name := xl_fp_int_libcall_name(opc == ISD.FP_TO_SINT, true, sd_vt(dag, src), vt);
            res, _ := xl_make_lib_call(dag, name, vt, .[src], true);
            lo, hi = xl_split_integer(tl, res);
        case ISD.SMIN; #through;
        case ISD.SMAX; #through;
        case ISD.UMIN; #through;
        case ISD.UMAX;
            // ExpandIntRes_MINMAX, the generic tail: select(setcc(a, b, pred), a, b), split (the ComputeNumSignBits
            // and constant-RHS special cases are not ported; ge/le preference for constants is code shape only)
            a := sd_op(dag, n, 0); b := sd_op(dag, n, 1);
            pred: u32;
            if opc == {
                case ISD.SMAX; pred = ISD.SETGT;
                case ISD.SMIN; pred = ISD.SETLT;
                case ISD.UMAX; pred = ISD.SETUGT;
                case;          pred = ISD.SETULT;
            }
            c := sd_get_setcc(dag, xl_setcc_result_type(tl.st, vt), a, b, pred);
            sel := sd_get_node(dag, ISD.SELECT, vt, c, a, b);
            lo, hi = xl_split_integer(tl, sel);
        case ISD.SDIV; #through;
        case ISD.UDIV; #through;
        case ISD.SREM; #through;
        case ISD.UREM;
            // ExpandIntRes_SDIV/UDIV/SREM/UREM: [SU]DIVREM is not Custom for scalars on x86-64 SysV, so a libcall.
            // (ExpandIntRes_UDIV/UREM's expandDIVREMByConstant is not ported: the libcall computes the same value.)
            is_signed := opc == ISD.SDIV || opc == ISD.SREM;
            divrem: u32 = ifx is_signed then cast(u32) ISD.SDIVREM else cast(u32) ISD.UDIVREM;
            if xl_operation_action(tl.st, divrem, vt) == LA_CUSTOM xl_fatal("unsupported: custom [SU]DIVREM expansion");
            name := xl_divrem_libcall_name(opc, vt);
            res, _ := xl_make_lib_call(dag, name, vt, .[sd_op(dag, n, 0), sd_op(dag, n, 1)], is_signed);
            lo, hi = xl_split_integer(tl, res);
        case ISD.SIGN_EXTEND_INREG;
            // ExpandIntRes_SIGN_EXTEND_INREG (inner type no wider than the half)
            ll, lh := xl_get_expanded(tl, sd_op(dag, n, 0));
            evt := cast(MVT) dag.n_aux[sd_op(dag, n, 1).node];
            if mvt_size_in_bits(evt) > nbits {
                // e.g. i72 in an i128: leave the low part alone, sign_extend_inreg the high part
                lo = ll;
                excess := mvt_size_in_bits(evt) - nbits;
                hi = sd_get_node(dag, ISD.SIGN_EXTEND_INREG, nvt, lh, sd_get_value_type(dag, evt_get_integer_vt(excess)));
                xl_set_expanded(tl, .{n, r}, lo, hi);
                return;
            }
            lo = ll;
            if evt != nvt lo = sd_get_node(dag, ISD.SIGN_EXTEND_INREG, nvt, ll, sd_op(dag, n, 1));
            hi = sd_get_node(dag, ISD.SRA, nvt, lo, sd_get_constant(dag, nbits - 1, xl_shift_amount_ty(nvt)));
        case;
            xl_fatal(tprint("unsupported: expanding the result of % (%)", isd_node_name(opc), mvt_name(vt)));
    }
    xl_set_expanded(tl, .{n, r}, lo, hi);
}

xl_expand_integer_operand :: (tl: *Xl_Type_Legalizer, n: u32, op_no: u32) -> bool {
    dag := tl.dag;
    opc := sd_opc(dag, n);
    ops := sd_node_ops(dag, n);
    res: SDValue;
    if opc == {
        case ISD.STORE;
            // ExpandIntOp_STORE
            if sd_is_trunc_store(dag, n) {
                lo, hi := xl_get_expanded(tl, ops[1]);
                nvt := sd_vt(dag, lo);
                nbits := mvt_size_in_bits(nvt);
                mem_vt := dag.n_mem_vt[n];
                if mvt_size_in_bits(mem_vt) <= nbits {
                    res = sd_get_trunc_store(dag, ops[0], lo, ops[2], mem_vt, dag.n_mmo[n]);
                } else {
                    m := dag.mmos[dag.n_mmo[n]];
                    mlo := m; mlo.size = nbits / 8;
                    s0 := sd_get_store(dag, ops[0], lo, ops[2], sd_new_mmo(dag, mlo));
                    excess := mvt_size_in_bits(mem_vt) - nbits;
                    ptr_hi := sd_get_node(dag, ISD.ADD, sd_vt(dag, ops[2]), ops[2], sd_get_constant(dag, nbits / 8, sd_vt(dag, ops[2])));
                    mhi := m; mhi.size = (excess + 7) / 8; mhi.offset += nbits / 8;
                    s1 := sd_get_trunc_store(dag, ops[0], hi, ptr_hi, evt_get_integer_vt(excess), sd_new_mmo(dag, mhi));
                    res = sd_get_token_factor(dag, .[s0, s1]);
                }
                xl_replace_value(tl, .{n, 0}, res);
                return false;
            }
            lo, hi := xl_get_expanded(tl, ops[1]);
            nvt := sd_vt(dag, lo);
            nbytes := mvt_size_in_bits(nvt) / 8;
            ptr := ops[2];
            m := dag.mmos[dag.n_mmo[n]];
            mlo := m; mlo.size = nbytes;
            s0 := sd_get_store(dag, ops[0], lo, ptr, sd_new_mmo(dag, mlo));
            ptr_hi := sd_get_node(dag, ISD.ADD, sd_vt(dag, ptr), ptr, sd_get_constant(dag, nbytes, sd_vt(dag, ptr)));
            mhi := m; mhi.size = nbytes; mhi.offset += nbytes;
            if mhi.align > nbytes mhi.align = nbytes;
            s1 := sd_get_store(dag, ops[0], hi, ptr_hi, sd_new_mmo(dag, mhi));
            res = sd_get_token_factor(dag, .[s0, s1]);
        case ISD.TRUNCATE;
            // ExpandIntOp_TRUNCATE
            lo, hi := xl_get_expanded(tl, ops[0]);
            res = sd_get_any_ext_or_trunc(dag, lo, sd_node_vt(dag, n, 0));
        case ISD.EXTRACT_ELEMENT;
            // ExpandIntOp_EXTRACT_ELEMENT
            lo, hi := xl_get_expanded(tl, ops[0]);
            res = ifx sd_const_zext(dag, ops[1].node) != 0 then hi else lo;
        case ISD.SETCCCARRY;
            // ExpandIntOp_SETCCCARRY: a USUBO_CARRY for the low part and a SETCCCARRY for the high
            ll, lh := xl_get_expanded(tl, ops[0]);
            rl, rh := xl_get_expanded(tl, ops[1]);
            low_cmp := sd_get_node_vts(dag, ISD.USUBO_CARRY, sd_get_vt_list(dag, sd_vt(dag, ll), sd_vt(dag, ops[2])), .[ll, rl, ops[2]]);
            res = sd_get_node(dag, ISD.SETCCCARRY, sd_node_vt(dag, n, 0), lh, rh, .{low_cmp.node, 1}, ops[3]);
        case ISD.SETCC;
            // ExpandIntOp_SETCC via IntegerExpandSetCCOperands
            res = xl_expand_setcc(tl, ops[0], ops[1], sd_cond_code(dag, ops[2]), sd_node_vt(dag, n, 0));
        case ISD.SHL; #through;
        case ISD.SRA; #through;
        case ISD.SRL;
            // an expanded shift amount: only its low half matters
            lo, hi := xl_get_expanded(tl, ops[1]);
            res = sd_get_node(dag, opc, sd_node_vt(dag, n, 0), ops[0], sd_get_zext_or_trunc(dag, lo, xl_shift_amount_ty(sd_node_vt(dag, n, 0))));
        case ISD.SINT_TO_FP; #through;
        case ISD.UINT_TO_FP;
            // ExpandIntOp_XINT_TO_FP: a libcall (RTLIB::getSINTTOFP / getUINTTOFP)
            dst_vt := sd_node_vt(dag, n, 0);
            name := xl_fp_int_libcall_name(opc == ISD.SINT_TO_FP, false, dst_vt, sd_vt(dag, ops[0]));
            r, _ := xl_make_lib_call(dag, name, dst_vt, .[ops[0]], opc == ISD.SINT_TO_FP);
            res = r;
        case ISD.CopyToReg;
            xl_fatal("unsupported: CopyToReg of an expanded type");
        case;
            xl_fatal(tprint("unsupported: expanding operand % of %", op_no, isd_node_name(opc)));
    }
    // If the result is N, the sub-method updated N in place. Tell the legalizer core about this.
    if res.node == n return true;
    // Update the DAG with the new node.
    xl_replace_value(tl, .{n, 0}, res);
    return false;
}

// RTLIB::getFPTOSINT/getFPTOUINT (to_int) and getSINTTOFP/getUINTTOFP for i128 (x86-64 Linux names)
xl_fp_int_libcall_name :: (signed: bool, to_int: bool, fvt: MVT, ivt: MVT) -> string {
    if ivt != .i128 xl_fatal(tprint("unsupported: fp/int libcall for %", mvt_name(ivt)));
    f: string;
    if fvt == {
        case .f32; f = "sf"; case .f64; f = "df"; case .f80; f = "xf"; case .f128; f = "tf";
        case; xl_fatal(tprint("unsupported: fp/int libcall for %", mvt_name(fvt)));
    }
    if to_int return tprint("__fix%1%2ti", ifx signed then "" else "uns", f);
    return tprint("__float%1ti%2", ifx signed then "" else "un", f);
}

// RTLIB::getSDIV/getUDIV/getSREM/getUREM for the integer types the type legalizer expands (x86-64 Linux names)
xl_divrem_libcall_name :: (opc: u32, vt: MVT) -> string {
    if vt != .i128 xl_fatal(tprint("unsupported: % libcall for %", isd_node_name(opc), mvt_name(vt)));
    if opc == {
        case ISD.SDIV; return "__divti3";
        case ISD.UDIV; return "__udivti3";
        case ISD.SREM; return "__modti3";
        case ISD.UREM; return "__umodti3";
    }
    return "";
}

// DAGTypeLegalizer::SplitInteger: lo = trunc(v), hi = trunc(srl(v, half)).
xl_split_integer :: (tl: *Xl_Type_Legalizer, v: SDValue) -> SDValue, SDValue {
    dag := tl.dag;
    vt := sd_vt(dag, v);
    half := xl_tl_nvt(tl, vt);
    hbits := mvt_size_in_bits(half);
    sat := xl_shift_amount_ty(vt);
    if mvt_size_in_bits(vt) > 256 sat = .i16;   // ReqShiftAmountInBits > 8
    lo := sd_get_node(dag, ISD.TRUNCATE, half, v);
    hi := sd_get_node(dag, ISD.TRUNCATE, half, sd_get_node(dag, ISD.SRL, vt, v, sd_get_constant(dag, cast(u64) hbits, sat)));
    return lo, hi;
}

// TargetLowering::makeLibCall (no softening): a C call of the external symbol `name` with the operands' types,
// chained to the entry node. Returns (result, chain).
xl_make_lib_call :: (dag: *Sel_Dag, name: string, ret_vt: MVT, ops: [] SDValue, is_signed: bool, in_chain := SD_NULL, ret_used := true) -> SDValue, SDValue {
    args: [..] Sd_Arg_List_Entry; args.allocator = temp;
    for ops {
        e: Sd_Arg_List_Entry;
        e.node = it;
        e.ty = xl_mvt_ir_type(sd_vt(dag, it));
        // shouldSignExtendTypeInLibCall: the default (X86 doesn't override it) = IsSigned
        e.is_sext = is_signed;
        e.is_zext = !is_signed;
        array_add(*args, e);
    }
    cli: Call_Lowering_Info;
    cli.chain = ifx sd_is_null(in_chain) then dag.entry else in_chain;
    cli.ret_ty = xl_mvt_ir_type(ret_vt);
    cli.callee = sd_get_external_symbol(dag, name, xl_ptr_vt(dag));
    cli.cc = CallingConv.C;   // getLibcallImplCallingConv
    cli.is_indirect = false;
    cli.cb = NONE;
    res, chain := sd_lower_call_to(dag, *cli, args, args.count, is_signed, !is_signed, false, ret_used);
    if !sd_is_null(res) && sd_opc(dag, res.node) == ISD.MERGE_VALUES && sd_nops(dag, res.node) == 1 res = sd_op(dag, res.node, 0);
    return res, chain;
}

// EVT::getTypeForEVT for the scalar types libcalls use
xl_mvt_ir_type :: (vt: MVT) -> Type_Id {
    if vt == {
        case .i1; return type_int(1);
        case .i8; return type_int(8);
        case .i16; return type_int(16);
        case .i32; return type_int(32);
        case .i64; return type_int(64);
        case .i128; return type_int(128);
        case .f16; return type_simple(.HALF);
        case .f32; return type_simple(.FLOAT);
        case .f64; return type_simple(.DOUBLE);
        case .f80; return type_simple(.X86_FP80);
        case .f128; return type_simple(.FP128);
        case .isVoid; return ir.t_void;
    }
    xl_fatal(tprint("unsupported: libcall type %", mvt_name(vt)));
    return NONE;
}

// X86TargetLowering::getScalarShiftAmountTy: i8
xl_shift_amount_ty :: (vt: MVT) -> MVT { return .i8; }

// IntegerExpandSetCCOperands, as a value (ExpandIntOp_SETCC: the operands are always folded into one boolean here):
// eq/ne via xor/or (and against -1), sign-bit tests on the high half, else SETCCCARRY (Custom on x86 for the
// expanded type) of the high halves with the USUBO borrow of the low halves. SimplifySetCC on the half compares is
// the subset in const_cmp; the select fallback (no SETCCCARRY) doesn't fold the halves' compares.
xl_expand_setcc :: (tl: *Xl_Type_Legalizer, a: SDValue, b: SDValue, cc_in: u32, res_vt: MVT) -> SDValue {
    dag := tl.dag;
    cc := cc_in;
    al, ah := xl_get_expanded(tl, a);
    bl, bh := xl_get_expanded(tl, b);
    nvt := sd_vt(dag, al);
    if cc == ISD.SETEQ || cc == ISD.SETNE {
        if bl == bh && xl_is_all_ones_constant(dag, bl) {
            // Equality comparison to -1.
            return sd_get_setcc(dag, res_vt, sd_get_node(dag, ISD.AND, nvt, al, ah), bl, cc);
        }
        x := sd_get_node(dag, ISD.OR, nvt, sd_get_node(dag, ISD.XOR, nvt, al, bl), sd_get_node(dag, ISD.XOR, nvt, ah, bh));
        return sd_get_setcc(dag, res_vt, x, sd_get_constant(dag, 0, nvt), cc);
    }
    // If this is a comparison of the sign bit, just look at the top part: X > -1, x < 0
    if sd_vopc(dag, b) == ISD.Constant {
        if (cc == ISD.SETLT && xl_is_null_constant(dag, b)) || (cc == ISD.SETGT && xl_is_all_ones_constant(dag, b))
            return sd_get_setcc(dag, res_vt, ah, bh, cc);
    }
    ucc := cc;
    if cc == {
        case ISD.SETLT; ucc = ISD.SETULT; case ISD.SETGT; ucc = ISD.SETUGT;
        case ISD.SETLE; ucc = ISD.SETULE; case ISD.SETGE; ucc = ISD.SETUGE;
    }
    // LoCmp / HiCmp as SimplifySetCC would fold them to constants (the subset: two constants, and compares against
    // the unsigned / signed bounds that are always true or false): -1 = not constant, else 0 / 1
    const_cmp :: (dag: *Sel_Dag, x: SDValue, y: SDValue, cc: u32) -> s64 {
        if sd_vopc(dag, y) != ISD.Constant return -1;
        bits := cast(s64) mvt_size_in_bits(sd_vt(dag, y));
        if bits > 64 return -1;
        m := xl_db_mask(bits);
        yv := dag.n_aux[y.node] & m;
        smin := (cast(u64) 1) << cast(u64) (bits - 1); smax := smin - 1;
        if sd_vopc(dag, x) == ISD.Constant {
            xv := dag.n_aux[x.node] & m;
            sx := xv ^ smin; sy := yv ^ smin;   // (signed order as unsigned order of the flipped sign bits)
            r: bool;
            if cc == {
                case ISD.SETULT; r = xv < yv;  case ISD.SETULE; r = xv <= yv;
                case ISD.SETUGT; r = xv > yv;  case ISD.SETUGE; r = xv >= yv;
                case ISD.SETLT;  r = sx < sy;  case ISD.SETLE;  r = sx <= sy;
                case ISD.SETGT;  r = sx > sy;  case ISD.SETGE;  r = sx >= sy;
                case; return -1;
            }
            return ifx r then 1 else 0;
        }
        if cc == {
            case ISD.SETULT; if yv == 0 return 0;     case ISD.SETUGE; if yv == 0 return 1;
            case ISD.SETUGT; if yv == m return 0;     case ISD.SETULE; if yv == m return 1;
            case ISD.SETLT;  if yv == smin return 0;  case ISD.SETGE;  if yv == smin return 1;
            case ISD.SETGT;  if yv == smax return 0;  case ISD.SETLE;  if yv == smax return 1;
        }
        return -1;
    }
    lo_c := const_cmp(dag, al, bl, ucc);
    hi_c := const_cmp(dag, ah, bh, cc);
    eq_allowed := cc == ISD.SETLE || cc == ISD.SETGE || cc == ISD.SETULE || cc == ISD.SETUGE;   // isTrueWhenEqual
    if (eq_allowed && hi_c == 0) || (!eq_allowed && (hi_c == 1 || lo_c == 0)) {
        // For LE / GE, if high part is known false, ignore the low part. For LT / GT: if low part is known false,
        // return the high part; if high part is known true, ignore the low part.
        if hi_c >= 0 return sd_get_constant(dag, cast(u64) hi_c, res_vt);
        return sd_get_setcc(dag, res_vt, ah, bh, cc);
    }
    if ah == bh {
        // Comparing the low bits is enough.
        if lo_c >= 0 return sd_get_constant(dag, cast(u64) lo_c, res_vt);
        return sd_get_setcc(dag, res_vt, al, bl, ucc);
    }
    // Lower with SETCCCARRY if the target supports it.
    hi_vt := sd_vt(dag, ah);
    expand_vt := xl_type_to_transform_to_mvt(tl.st, hi_vt);   // getTypeToExpandTo
    while xl_tl_type_action(tl, expand_vt) == TA_EXPAND_INTEGER expand_vt = xl_type_to_transform_to_mvt(tl.st, expand_vt);
    if xl_is_operation_legal_or_custom(tl.st, ISD.SETCCCARRY, expand_vt) && res_vt == xl_setcc_result_type(tl.st, hi_vt) {
        // SETCCCARRY can detect < and >= directly. For > and <=, flip operands and condition code.
        flip := false;
        if cc == {
            case ISD.SETGT;  cc = ISD.SETLT;  flip = true;
            case ISD.SETUGT; cc = ISD.SETULT; flip = true;
            case ISD.SETLE;  cc = ISD.SETGE;  flip = true;
            case ISD.SETULE; cc = ISD.SETUGE; flip = true;
        }
        if flip { t := al; al = bl; bl = t; t = ah; ah = bh; bh = t; }
        // Perform a wide subtraction, feeding the carry from the low part into SETCCCARRY.
        lo_vt := sd_vt(dag, al);
        low_cmp := sd_get_node_vts(dag, ISD.USUBO, sd_get_vt_list(dag, lo_vt, xl_setcc_result_type(tl.st, lo_vt)), .[al, bl]);
        return sd_get_node(dag, ISD.SETCCCARRY, xl_setcc_result_type(tl.st, hi_vt), ah, bh, .{low_cmp.node, 1}, sd_get_cond_code(dag, cc));
    }
    lo_cmp := sd_get_setcc(dag, res_vt, al, bl, ucc);
    hi_cmp := sd_get_setcc(dag, res_vt, ah, bh, cc);
    hi_eq := sd_get_setcc(dag, res_vt, ah, bh, ISD.SETEQ);
    return sd_get_node(dag, ISD.SELECT, res_vt, hi_eq, lo_cmp, hi_cmp);
}

// ExpandIntRes_Shift: ExpandShiftByConstant for constant amounts, else the expandShiftParts shape written without
// FSHL/FSHR (the funnel shift as (x << s) | ((y >> 1) >> (s ^ (n-1)))).
xl_expand_shift :: (tl: *Xl_Type_Legalizer, n: u32, nvt: MVT) -> SDValue, SDValue {
    dag := tl.dag;
    opc := sd_opc(dag, n);
    in_l, in_h := xl_get_expanded(tl, sd_op(dag, n, 0));
    amt := sd_op(dag, n, 1);
    if xl_tl_type_action(tl, sd_vt(dag, amt)) == TA_EXPAND_INTEGER { lo_a, hi_a := xl_get_expanded(tl, amt); amt = lo_a; }
    else if xl_tl_type_action(tl, sd_vt(dag, amt)) == TA_PROMOTE_INTEGER amt = xl_zext_promoted(tl, amt);
    sat := xl_shift_amount_ty(nvt);
    nbits := mvt_size_in_bits(nvt);
    k :: (dag: *Sel_Dag, v: u64, vt: MVT) -> SDValue { return sd_get_constant(dag, v, vt); }
    zero := k(dag, 0, nvt);
    if sd_vopc(dag, amt) == ISD.Constant {
        a := sd_const_zext(dag, amt.node);
        vbits := cast(u64) nbits * 2;
        if opc == ISD.SHL {
            if a >= vbits return zero, zero;
            if a > nbits return zero, sd_get_node(dag, ISD.SHL, nvt, in_l, k(dag, a - nbits, sat));
            if a == nbits return zero, in_l;
            if a == 0 return in_l, in_h;
            return sd_get_node(dag, ISD.SHL, nvt, in_l, k(dag, a, sat)),
                   sd_get_node(dag, ISD.OR, nvt, sd_get_node(dag, ISD.SHL, nvt, in_h, k(dag, a, sat)), sd_get_node(dag, ISD.SRL, nvt, in_l, k(dag, nbits - a, sat)));
        }
        if opc == ISD.SRL {
            if a >= vbits return zero, zero;
            if a > nbits return sd_get_node(dag, ISD.SRL, nvt, in_h, k(dag, a - nbits, sat)), zero;
            if a == nbits return in_h, zero;
            if a == 0 return in_l, in_h;
            return sd_get_node(dag, ISD.OR, nvt, sd_get_node(dag, ISD.SRL, nvt, in_l, k(dag, a, sat)), sd_get_node(dag, ISD.SHL, nvt, in_h, k(dag, nbits - a, sat))),
                   sd_get_node(dag, ISD.SRL, nvt, in_h, k(dag, a, sat));
        }
        sign := sd_get_node(dag, ISD.SRA, nvt, in_h, k(dag, nbits - 1, sat));
        if a >= vbits return sign, sign;
        if a > nbits return sd_get_node(dag, ISD.SRA, nvt, in_h, k(dag, a - nbits, sat)), sign;
        if a == nbits return in_h, sign;
        if a == 0 return in_l, in_h;
        return sd_get_node(dag, ISD.OR, nvt, sd_get_node(dag, ISD.SRL, nvt, in_l, k(dag, a, sat)), sd_get_node(dag, ISD.SHL, nvt, in_h, k(dag, nbits - a, sat))),
               sd_get_node(dag, ISD.SRA, nvt, in_h, k(dag, a, sat));
    }
    s := sd_get_zext_or_trunc(dag, amt, sat);
    safe := sd_get_node(dag, ISD.AND, sat, s, k(dag, nbits - 1, sat));
    inv := sd_get_node(dag, ISD.XOR, sat, safe, k(dag, nbits - 1, sat));
    one := k(dag, 1, sat);
    big := sd_get_setcc(dag, .i8, sd_get_node(dag, ISD.AND, sat, s, k(dag, nbits, sat)), k(dag, 0, sat), ISD.SETNE);
    if opc == ISD.SHL {
        funnel := sd_get_node(dag, ISD.OR, nvt, sd_get_node(dag, ISD.SHL, nvt, in_h, safe),
                              sd_get_node(dag, ISD.SRL, nvt, sd_get_node(dag, ISD.SRL, nvt, in_l, one), inv));
        lo_sh := sd_get_node(dag, ISD.SHL, nvt, in_l, safe);
        return sd_get_node(dag, ISD.SELECT, nvt, big, zero, lo_sh), sd_get_node(dag, ISD.SELECT, nvt, big, lo_sh, funnel);
    }
    funnel := sd_get_node(dag, ISD.OR, nvt, sd_get_node(dag, ISD.SRL, nvt, in_l, safe),
                          sd_get_node(dag, ISD.SHL, nvt, sd_get_node(dag, ISD.SHL, nvt, in_h, one), inv));
    hi_sh := sd_get_node(dag, opc, nvt, in_h, safe);
    fill := ifx opc == ISD.SRA then sd_get_node(dag, ISD.SRA, nvt, in_h, k(dag, nbits - 1, sat)) else zero;
    return sd_get_node(dag, ISD.SELECT, nvt, big, hi_sh, funnel), sd_get_node(dag, ISD.SELECT, nvt, big, fill, hi_sh);
}

// DAGTypeLegalizer::CreateStackStoreLoad: store Op to a stack temporary aligned for both types, load it as DestVT
xl_create_stack_store_load :: (dag: *Sel_Dag, op: SDValue, dest_vt: MVT) -> SDValue {
    // getReducedAlign(VT, UseABI=false): the preferred alignment of the type (power of two of the store size, f80 16)
    pref :: (vt: MVT) -> u64 {
        if vt == .f80 return 16;
        sz := cast(u64) mvt_store_size(vt);
        a: u64 = 1; while a < sz a *= 2;
        return min(a, 16);
    }
    al := max(pref(dest_vt), pref(sd_vt(dag, op)));
    size := cast(s64) mvt_store_size(sd_vt(dag, op));
    #if SD_USE_MIR fi := mfi_create_stack_object(size, cast(u8) xl_log2(cast(s64) al), false); else fi: s32 = 0;
    ptr := sd_get_frame_index(dag, fi, .i64);
    ms: Sd_Mem_Operand; ms.flags = SD_MMO_STORE; ms.size = cast(u64) size; ms.align = al;
    st := sd_get_store(dag, dag.entry, op, ptr, sd_new_mmo(dag, ms));
    ml: Sd_Mem_Operand; ml.flags = SD_MMO_LOAD; ml.size = cast(u64) mvt_store_size(dest_vt); ml.align = al;
    return sd_get_load(dag, dest_vt, st, ptr, sd_new_mmo(dag, ml));
}
