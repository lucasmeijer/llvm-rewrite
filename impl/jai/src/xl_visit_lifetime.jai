// DAGCombiner::visitLIFETIME_END: a simple store that lies entirely within the object, found on the single-use
// chain right before its lifetime ends (through TokenFactors and non-aliasing lifetime markers), is dead.
// Ported from llvm/lib/CodeGen/SelectionDAG/DAGCombiner.cpp (visitLIFETIME_END, the LifetimeSDNode case of mayAlias)
// and llvm/lib/CodeGen/SelectionDAG/SelectionDAGAddressAnalysis.cpp (BaseIndexOffset::contains).

// MachineFrameInfo::getObjectSize
xl_mfi_object_size :: (fi: s32) -> s64 {
    #if SD_USE_MIR return mfi_object(fi).size; else { xl_no_mf(); return 0; }
}

// DAGCombiner::mayAlias of two lifetime markers: the base is the frame index with offset 0 and the object's size;
// the same frame index aliases (same base and offset), different static-alloca objects never overlap
// (computeAliasing's two-frame-index rule; lifetime markers only exist for static allocas, never fixed objects).
xl_lifetimes_may_alias :: (dag: *Sel_Dag, a: u32, b: u32) -> bool {
    fa := sd_op(dag, a, 1); fb := sd_op(dag, b, 1);
    if fa == fb return true;
    if !xl_is_fi_node(dag, fa.node) || !xl_is_fi_node(dag, fb.node) return true;
    ia := sd_frame_index(dag, fa.node); ib := sd_frame_index(dag, fb.node);
    if ia != ib && (ia >= 0 || ib >= 0) return false;   // (!MFI.isFixedObjectIndex(A) || !MFI.isFixedObjectIndex(B))
    return true;
}

xl_visit_lifetime_end :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag;
    fi_node := sd_op(dag, n, 1);
    if !xl_is_fi_node(dag, fi_node.node) return SD_NULL;
    lifetime_end_base := xl_bio_match(dag, n);   // BaseIndexOffset(N->getOperand(1), SDValue(), 0, false)
    obj_bits := xl_mfi_object_size(sd_frame_index(dag, fi_node.node)) * 8;
    // We walk up the chains to find stores.
    chains: [..] SDValue; chains.allocator = temp;
    array_add(*chains, sd_op(dag, n, 0));
    while chains.count {
        chain := pop(*chains);
        if !sd_value_has_one_use(dag, chain) continue;
        o := sd_vopc(dag, chain);
        if o == ISD.TokenFactor {
            k := cast(s64) sd_nops(dag, chain.node);
            while k > 0 { k -= 1; array_add(*chains, sd_op(dag, chain.node, cast(u32) k)); }
        } else if o == ISD.LIFETIME_START || o == ISD.LIFETIME_END {
            // We can forward past any lifetime start/end that can be proven not to alias the node.
            if !xl_lifetimes_may_alias(dag, chain.node, n) array_add(*chains, sd_op(dag, chain.node, 0));
        } else if o == ISD.STORE {
            st := chain.node;
            if !xl_mmo_is_simple(dag, st) || sd_indexed_mode(dag, st) != ISD.UNINDEXED continue;
            store_bits := cast(s64) mvt_store_size(dag.n_mem_vt[st]) * 8;
            store_base := xl_bio_match(dag, st);
            // If we store purely within object bounds just before its lifetime ends, we can remove the store
            // (BaseIndexOffset::contains).
            ok, offset := xl_bio_equal_base_index(dag, lifetime_end_base, store_base);
            if ok && offset >= 0 && 8 * offset + store_bits <= obj_bits {
                xl_cmb_combine_to1(c, st, sd_op(dag, st, 0));
                return .{n, 0};
            }
        }
    }
    return SD_NULL;
}
