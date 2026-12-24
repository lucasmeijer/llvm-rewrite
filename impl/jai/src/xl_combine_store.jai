// DAGCombiner::visitSTORE's chain improvement and store merging: findBetterNeighborChains /
// parallelizeChainedStores / FindBetterChain / GatherAllAliases / mayAlias, and mergeConsecutiveStores for stores
// of constants and of extracted vector elements (getStoreMergeCandidates, checkMergeStoreCandidatesForDependencies,
// getConsecutiveStores, tryStoreMergeOfConstants, tryStoreMergeOfExtracts, mergeStoresOfConstantsOrVecElts,
// getMergeStoreChains, hasSameUnderlyingObj), plus BaseIndexOffset (match, equalBaseIndex, computeAliasing).
// Ported from llvm/lib/CodeGen/SelectionDAG/DAGCombiner.cpp and SelectionDAGAddressAnalysis.cpp (LLVM 23.1.5);
// the X86 hooks (canMergeStoresTo, storeOfVectorConstantIsCheap, mergeStoresAfterLegalization, allowsMemoryAccess)
// from llvm/lib/Target/X86/X86ISelLowering{.h,.cpp,Call.cpp}.
//
// Not ported (each only costs merges, never correctness): merging stores of loads (tryStoreMergeOfLoads), stores of
// constants whose memory type is a vector, stores of constant BUILD_VECTORs, truncating merged stores (never legal
// on x86-64: the promoted widths i24/i40/... have no simple MVT), vector merges wider than 128 bits or after
// operation legalization, and looking through LIFETIME_START/END in GatherAllAliases (treated as aliasing). The
// other visitSTORE folds before findBetterNeighborChains (bitcast stores, InferPtrAlign, TransformFPLoadStorePair,
// mergeTruncStores) are not ported either.

// state kept for one combiner run (DAGCombiner::ChainsWithoutMergeableStores, StoreRootCountMap)
Xl_Store_Merge_State :: struct {
    chains_without_mergeable: [..] u32;
    root_count: Table(u32, Xl_Root_Count);
}
Xl_Root_Count :: struct { root: u32; count: u32; }
STORE_MERGE_DEPENDENCE_LIMIT :: 10;   // -combiner-store-merge-dependence-limit
GATHER_ALL_ALIASES_MAX_DEPTH :: 18;   // TargetLoweringBase::GatherAllAliasesMaxDepth

// OptLevel == None for the combiner (llc -O0, -jai-isel-o0, optnone functions)
xl_cmb_opt_none :: () -> bool {
    if llc_opts.opt_level == 0 || mi_llc.isel_o0 return true;
    return mfn.ir_func != NONE && fn_has_fn_attr(mfn.ir_func, .OptimizeNone);
}

// ---------------------------------------------------------------- BaseIndexOffset

Xl_Base_Index_Offset :: struct {
    base: SDValue = SD_NULL;
    index: SDValue = SD_NULL;
    offset: s64;
    is_index_sext: bool;
}

xl_peek_through_bitcasts :: (dag: *Sel_Dag, v_in: SDValue) -> SDValue {
    v := v_in;
    while sd_vopc(dag, v) == ISD.BITCAST v = sd_op(dag, v.node, 0);
    return v;
}
// X86TargetLowering::unwrapAddress
xl_unwrap_address :: (dag: *Sel_Dag, v: SDValue) -> SDValue {
    o := sd_vopc(dag, v);
    if o == X86ISD.Wrapper || o == X86ISD.WrapperRIP return sd_op(dag, v.node, 0);
    return v;
}
xl_is_ga_node :: (dag: *Sel_Dag, n: u32) -> bool {
    o := dag.n_opc[n];
    return o == ISD.GlobalAddress || o == ISD.TargetGlobalAddress || o == ISD.GlobalTLSAddress || o == ISD.TargetGlobalTLSAddress;
}
xl_is_fi_node :: (dag: *Sel_Dag, n: u32) -> bool { o := dag.n_opc[n]; return o == ISD.FrameIndex || o == ISD.TargetFrameIndex; }
xl_is_cp_node :: (dag: *Sel_Dag, n: u32) -> bool { o := dag.n_opc[n]; return o == ISD.ConstantPool || o == ISD.TargetConstantPool; }
xl_is_ls_node :: (dag: *Sel_Dag, n: u32) -> bool { o := dag.n_opc[n]; return o == ISD.LOAD || o == ISD.STORE; }
xl_ls_base_ptr :: (dag: *Sel_Dag, n: u32) -> SDValue { return sd_op(dag, n, ifx dag.n_opc[n] == ISD.STORE then cast(u32) 2 else 1); }
xl_ls_offset :: (dag: *Sel_Dag, n: u32) -> SDValue { return sd_op(dag, n, ifx dag.n_opc[n] == ISD.STORE then cast(u32) 3 else 2); }
xl_is_any_add :: (dag: *Sel_Dag, v: SDValue) -> bool { o := sd_vopc(dag, v); return o == ISD.ADD || o == ISD.PTRADD; }

// matchLSNode / BaseIndexOffset::match (LIFETIME nodes: base = the frame index)
xl_bio_match :: (dag: *Sel_Dag, n: u32) -> Xl_Base_Index_Offset {
    r: Xl_Base_Index_Offset;
    if dag.n_opc[n] == ISD.LIFETIME_START || dag.n_opc[n] == ISD.LIFETIME_END { r.base = sd_op(dag, n, 1); return r; }
    if !xl_is_ls_node(dag, n) return r;
    base := xl_unwrap_address(dag, xl_ls_base_ptr(dag, n));
    offset: s64 = 0;
    am := sd_indexed_mode(dag, n);
    if am == ISD.PRE_INC || am == ISD.PRE_DEC {
        off := xl_ls_offset(dag, n);
        if !sd_is_constant(dag, off) return r;   // If unknown, give up now.
        if am == ISD.PRE_INC offset += sd_const_sext(dag, off.node); else offset -= sd_const_sext(dag, off.node);
    }
    // Consume constant adds & ors with appropriate masking.
    while true {
        o := sd_vopc(dag, base);
        if o == ISD.OR {
            c := sd_op(dag, base.node, 1);
            if sd_vopc(dag, c) == ISD.Constant && mvt_size_in_bits(sd_vt(dag, c)) <= 64
                && sd_masked_value_is_zero(dag, sd_op(dag, base.node, 0), dag.n_aux[c.node]) {
                offset += sd_const_sext(dag, c.node);
                base = xl_unwrap_address(dag, sd_op(dag, base.node, 0));
                continue;
            }
        } else if o == ISD.ADD || o == ISD.PTRADD {
            c := sd_op(dag, base.node, 1);
            if sd_vopc(dag, c) == ISD.Constant {
                offset += sd_const_sext(dag, c.node);
                base = xl_unwrap_address(dag, sd_op(dag, base.node, 0));
                continue;
            }
        } else if o == ISD.LOAD || o == ISD.STORE {
            idx_res: u32 = ifx o == ISD.LOAD then cast(u32) 1 else 0;
            bam := sd_indexed_mode(dag, base.node);
            if bam != ISD.UNINDEXED && base.res == idx_res {
                c := xl_ls_offset(dag, base.node);
                if sd_vopc(dag, c) == ISD.Constant {
                    off := sd_const_sext(dag, c.node);
                    if bam == ISD.PRE_DEC || bam == ISD.POST_DEC offset -= off; else offset += off;
                    base = xl_unwrap_address(dag, xl_ls_base_ptr(dag, base.node));
                    continue;
                }
            }
        }
        break;
    }
    index: SDValue = SD_NULL;
    is_sext := false;
    if xl_is_any_add(dag, base) {
        if sd_vopc(dag, sd_op(dag, base.node, 1)) == ISD.MUL { r.base = base; r.offset = offset; return r; }
        // Look at Base + Index + Offset cases.
        index = sd_op(dag, base.node, 1);
        potential_base := sd_op(dag, base.node, 0);
        if sd_vopc(dag, index) == ISD.SIGN_EXTEND { index = sd_op(dag, index.node, 0); is_sext = true; }
        if !xl_is_any_add(dag, index) || sd_vopc(dag, sd_op(dag, index.node, 1)) != ISD.Constant {
            r.base = potential_base; r.index = index; r.offset = offset; r.is_index_sext = is_sext;
            return r;
        }
        offset += sd_const_sext(dag, sd_op(dag, index.node, 1).node);
        index = sd_op(dag, index.node, 0);
        if sd_vopc(dag, index) == ISD.SIGN_EXTEND { index = sd_op(dag, index.node, 0); is_sext = true; }
        else is_sext = false;
        base = potential_base;
    }
    r.base = base; r.index = index; r.offset = offset; r.is_index_sext = is_sext;
    return r;
}

// BaseIndexOffset::equalBaseIndex
xl_bio_equal_base_index :: (dag: *Sel_Dag, a: Xl_Base_Index_Offset, b: Xl_Base_Index_Offset) -> bool, s64 {
    if sd_is_null(a.base) || sd_is_null(b.base) return false, 0;
    off := b.offset - a.offset;
    if b.index == a.index && b.is_index_sext == a.is_index_sext {
        if b.base == a.base return true, off;
        an := a.base.node; bn := b.base.node;
        if xl_is_ga_node(dag, an) {
            if xl_is_ga_node(dag, bn) && dag.n_aux[an] == dag.n_aux[bn]
                return true, off + cast,no_check(s64) dag.n_aux2[bn] - cast,no_check(s64) dag.n_aux2[an];
            return false, 0;
        }
        if xl_is_cp_node(dag, an) {
            if xl_is_cp_node(dag, bn) && sd_cp_value(dag, an) == sd_cp_value(dag, bn)
                return true, off + sd_cp_offset(dag, bn) - sd_cp_offset(dag, an);
            return false, 0;
        }
        if xl_is_fi_node(dag, an) && xl_is_fi_node(dag, bn) {
            if sd_frame_index(dag, an) == sd_frame_index(dag, bn) return true, off;
            // two fixed objects: their relative offset is known to LLVM (MFI.getObjectOffset); not here (no merge)
        }
    }
    return false, 0;
}

// BaseIndexOffset::computeAliasing: (decided, is_alias)
xl_bio_compute_aliasing :: (dag: *Sel_Dag, op0: u32, size0: s64, op1: u32, size1: s64) -> bool, bool {
    b0 := xl_bio_match(dag, op0);
    if sd_is_null(b0.base) return false, false;
    b1 := xl_bio_match(dag, op1);
    if sd_is_null(b1.base) return false, false;
    eq, diff := xl_bio_equal_base_index(dag, b0, b1);
    if eq {
        if diff >= 0 && size0 >= 0 return true, !(size0 <= diff);
        if diff < 0 && size1 >= 0 return true, !(diff + size1 <= 0);
        return false, false;
    }
    n0 := b0.base.node; n1 := b1.base.node;
    if xl_is_fi_node(dag, n0) && xl_is_fi_node(dag, n1) {
        a := sd_frame_index(dag, n0); b := sd_frame_index(dag, n1);
        // fixed objects have negative indices (MachineFrameInfo::isFixedObjectIndex)
        if a != b && (a >= 0 || b >= 0) return true, false;
    }
    fi0 := xl_is_fi_node(dag, n0); fi1 := xl_is_fi_node(dag, n1);
    gv0 := xl_is_ga_node(dag, n0); gv1 := xl_is_ga_node(dag, n1);
    cv0 := xl_is_cp_node(dag, n0); cv1 := xl_is_cp_node(dag, n1);
    if (fi0 || gv0 || cv0) && (fi1 || gv1 || cv1) {
        if fi0 != fi1 || gv0 != gv1 || cv0 != cv1 return true, false;
        if gv0 && gv1 {
            g0 := cast(Value_Id) dag.n_aux[n0]; g1 := cast(Value_Id) dag.n_aux[n1];
            if g0 != g1 && vkind(g0) != .ALIAS && vkind(g1) != .ALIAS return true, false;
        }
    }
    return false, false;
}

// ---------------------------------------------------------------- mayAlias, GatherAllAliases, FindBetterChain

xl_mmo_is_simple :: (dag: *Sel_Dag, n: u32) -> bool {
    m := sd_mmo(dag, n);
    return (m.flags & SD_MMO_VOLATILE) == 0 && m.ordering == 0;
}
xl_ls_is_simple_unindexed :: (dag: *Sel_Dag, n: u32) -> bool {
    return xl_mmo_is_simple(dag, n) && sd_indexed_mode(dag, n) == ISD.UNINDEXED;
}

// DAGCombiner::mayAlias for two LOAD/STORE nodes (callers stop at anything else)
xl_may_alias :: (dag: *Sel_Dag, op0: u32, op1: u32) -> bool {
    m0 := sd_mmo(dag, op0); m1 := sd_mmo(dag, op1);
    base0 := xl_ls_base_ptr(dag, op0); base1 := xl_ls_base_ptr(dag, op1);
    off0 := xl_ls_pre_offset(dag, op0); off1 := xl_ls_pre_offset(dag, op1);
    size0 := cast(s64) mvt_store_size(dag.n_mem_vt[op0]); size1 := cast(s64) mvt_store_size(dag.n_mem_vt[op1]);
    // If they are to the same address, then they must be aliases.
    if base0 == base1 && off0 == off1 return true;
    vol0 := (m0.flags & SD_MMO_VOLATILE) != 0; vol1 := (m1.flags & SD_MMO_VOLATILE) != 0;
    if vol0 && vol1 return true;
    if m0.ordering != 0 && m1.ordering != 0 return true;
    if ((m0.flags & SD_MMO_INVARIANT) && (m1.flags & SD_MMO_STORE)) || ((m1.flags & SD_MMO_INVARIANT) && (m0.flags & SD_MMO_STORE)) return false;
    decided, is_alias := xl_bio_compute_aliasing(dag, op0, size0, op1, size1);
    if decided return is_alias;
    // relatively aligned accesses of the same size
    o0 := m0.offset; o1 := m1.offset;
    a0 := cast(s64) m0.align; a1 := cast(s64) m1.align;
    if a0 == a1 && o0 != o1 && size0 == size1 && a0 > size0 && o0 % size0 == 0 && o1 % size1 == 0 {
        oa0 := o0 % a0; oa1 := o1 % a1;
        if oa0 + size0 <= oa1 || oa1 + size1 <= oa0 return false;
    }
    // (UseAA: X86Subtarget::useAA() is false)
    return true;
}
xl_ls_pre_offset :: (dag: *Sel_Dag, n: u32) -> s64 {
    c := xl_ls_offset(dag, n);
    if !sd_is_constant(dag, c) return 0;
    am := sd_indexed_mode(dag, n);
    if am == ISD.PRE_INC return sd_const_sext(dag, c.node);
    if am == ISD.PRE_DEC return -sd_const_sext(dag, c.node);
    return 0;
}

// DAGCombiner::GatherAllAliases
xl_gather_all_aliases :: (dag: *Sel_Dag, n: u32, original_chain: SDValue, aliases: *[..] SDValue) {
    chains: [..] SDValue; chains.allocator = temp;
    visited: [..] u32; visited.allocator = temp;
    is_load := dag.n_opc[n] == ISD.LOAD && xl_mmo_is_simple(dag, n);
    array_add(*chains, original_chain);
    depth := 0;
    while chains.count {
        chain := pop(*chains);
        if array_find(visited, chain.node) continue;
        array_add(*visited, chain.node);
        if depth > GATHER_ALL_ALIASES_MAX_DEPTH {
            aliases.count = 0;
            array_add(aliases, original_chain);
            return;
        }
        if sd_vopc(dag, chain) == ISD.TokenFactor {
            if sd_nops(dag, chain.node) > 16 { array_add(aliases, chain); continue; }
            i := cast(s64) sd_nops(dag, chain.node);
            while i > 0 { i -= 1; array_add(*chains, sd_op(dag, chain.node, cast(u32) i)); }
            depth += 1;
            continue;
        }
        // ImproveChain
        o := sd_vopc(dag, chain);
        improved := false;
        c := chain;
        if o == ISD.EntryToken { c = SD_NULL; improved = true; }
        else if o == ISD.LOAD || o == ISD.STORE {
            is_op_load := o == ISD.LOAD && xl_mmo_is_simple(dag, chain.node);
            if (is_load && is_op_load) || !xl_may_alias(dag, n, chain.node) { c = sd_op(dag, chain.node, 0); improved = true; }
        } else if o == ISD.CopyFromReg { c = sd_op(dag, chain.node, 0); improved = true; }
        // (LIFETIME_START/END: treated as aliasing)
        if improved {
            if !sd_is_null(c) array_add(*chains, c);
            depth += 1;
            continue;
        }
        array_add(aliases, chain);
    }
}

// DAGCombiner::FindBetterChain
xl_find_better_chain :: (dag: *Sel_Dag, n: u32, old_chain: SDValue) -> SDValue {
    aliases: [..] SDValue; aliases.allocator = temp;
    xl_gather_all_aliases(dag, n, old_chain, *aliases);
    if aliases.count == 0 return dag.entry;
    if aliases.count == 1 return aliases[0];
    saved := dag.cur_order; dag.cur_order = dag.n_order[n]; defer dag.cur_order = saved;
    return sd_get_token_factor(dag, aliases);
}

// CombineTo(N, Res, AddTo) for a one-result node
xl_cmb_combine_to_node :: (c: *Xl_Combiner, n: u32, r: SDValue, add_to := true) {
    dag := c.dag;
    mark := dag.deleted_log.count;
    sd_replace_all_uses_with(dag, .{n, 0}, r);
    for k: mark..dag.deleted_log.count - 1 xl_cmb_remove(c, dag.deleted_log[k].n);
    if add_to && dag.n_opc[r.node] != ISD.DELETED_NODE xl_cmb_add_with_users(c, r.node);
    if dag.n_opc[n] != ISD.DELETED_NODE && sd_use_empty(dag, n) {
        // deleteAndRecombine
        xl_cmb_remove(c, n);
        ops: [..] u32; ops.allocator = temp;
        for i: 0..cast(s64) sd_nops(dag, n) - 1 array_add(*ops, sd_op(dag, n, cast(u32) i).node);
        sd_delete_node(dag, n);
        for ops if dag.n_opc[it] != ISD.DELETED_NODE && (sd_has_one_use(dag, it) || sd_use_empty(dag, it)) xl_cmb_add(c, it);
    }
}

// DAGCombiner::replaceStoreChain
xl_replace_store_chain :: (c: *Xl_Combiner, st: u32, better_chain: SDValue) {
    dag := c.dag;
    saved := dag.cur_order; dag.cur_order = dag.n_order[st]; defer dag.cur_order = saved;
    repl := sd_get_store_full(dag, better_chain, sd_op(dag, st, 1), sd_op(dag, st, 2), dag.n_mem_vt[st], dag.n_mmo[st], sd_is_trunc_store(dag, st));
    token := sd_get_node(dag, ISD.TokenFactor, MVT.Other, sd_op(dag, st, 0), repl);
    xl_cmb_add(c, token.node);
    xl_cmb_combine_to_node(c, st, token, add_to = false);
}

// Intervals of parallelizeChainedStores' IntervalMap (half-open, coalesced)
Xl_Interval :: struct { start: s64; stop: s64; }

// DAGCombiner::parallelizeChainedStores
xl_parallelize_chained_stores :: (c: *Xl_Combiner, st: u32) -> bool {
    dag := c.dag;
    chained: [..] u32; chained.allocator = temp;
    st_chain := st;
    intervals: [..] Xl_Interval; intervals.allocator = temp;
    base := xl_bio_match(dag, st);
    if sd_is_null(base.base) return false;
    if sd_is_undef(dag, base.base) return false;
    mem_vt := dag.n_mem_vt[st];
    if mvt_size_in_bits(mem_vt) == 0 return false;
    if mvt_is_scalable_vector(mem_vt) return false;
    array_add(*intervals, .{0, (cast(s64) mvt_size_in_bits(mem_vt) + 7) / 8});
    while true {
        ch := sd_op(dag, st_chain, 0).node;
        if dag.n_opc[ch] != ISD.STORE break;
        if mvt_is_scalable_vector(dag.n_mem_vt[ch]) return false;
        // If the chain has more than one use, then we can't reorder the mem ops.
        if !sd_value_has_one_use(dag, .{ch, 0}) break;
        if !xl_ls_is_simple_unindexed(dag, ch) break;
        ptr := xl_bio_match(dag, ch);
        eq, offset := xl_bio_equal_base_index(dag, base, ptr);
        if !eq break;
        length := (cast(s64) mvt_size_in_bits(dag.n_mem_vt[ch]) + 7) / 8;
        i := 0;
        while i < intervals.count && intervals[i].stop <= offset i += 1;
        if i < intervals.count && intervals[i].start < offset + length break;
        if i > 0 && intervals[i - 1].stop <= offset break;
        // insert [offset, offset + length) at i, coalescing with touching neighbours
        array_insert_at(*intervals, .{offset, offset + length}, i);
        if i + 1 < intervals.count && intervals[i + 1].start == intervals[i].stop {
            intervals[i].stop = intervals[i + 1].stop;
            array_ordered_remove_by_index(*intervals, i + 1);
        }
        if i > 0 && intervals[i - 1].stop == intervals[i].start {
            intervals[i - 1].stop = intervals[i].stop;
            array_ordered_remove_by_index(*intervals, i);
        }
        array_add(*chained, ch);
        st_chain = ch;
    }
    if chained.count == 0 return false;
    new_chain := sd_op(dag, st_chain, 0);
    tf_ops: [..] SDValue; tf_ops.allocator = temp;
    i := chained.count;
    while i > 0 {
        i -= 1;
        s := chained[i];
        better := xl_find_better_chain(dag, s, new_chain);
        ops: [4] SDValue; ops[0] = better; ops[1] = sd_op(dag, s, 1); ops[2] = sd_op(dag, s, 2); ops[3] = sd_op(dag, s, 3);
        s = sd_update_node_operands(dag, s, ops);
        array_add(*tf_ops, SDValue.{s, 0});
        chained[i] = s;
    }
    // Improve St's chain. Use a new node to avoid creating a loop from CombineTo.
    better := xl_find_better_chain(dag, st, new_chain);
    saved := dag.cur_order; dag.cur_order = dag.n_order[st];
    new_st := sd_get_store_full(dag, better, sd_op(dag, st, 1), sd_op(dag, st, 2), mem_vt, dag.n_mmo[st], sd_is_trunc_store(dag, st));
    dag.cur_order = saved;
    array_add(*tf_ops, new_st);
    add_new_chain := true;
    for tf_ops if sd_op(dag, it.node, 0) == new_chain { add_new_chain = false; break; }
    if add_new_chain array_insert_at(*tf_ops, new_chain, 0);
    dag.cur_order = dag.n_order[st_chain];   // SDLoc(STChain)
    tf := sd_get_token_factor(dag, tf_ops);
    dag.cur_order = saved;
    xl_cmb_combine_to_node(c, st, tf);
    if dag.n_opc[tf.node] != ISD.DELETED_NODE {
        xl_cmb_add(c, tf.node);
        for k: 0..cast(s64) sd_nops(dag, tf.node) - 1 xl_cmb_add(c, sd_op(dag, tf.node, cast(u32) k).node);
    }
    if dag.n_opc[st_chain] != ISD.DELETED_NODE xl_cmb_add(c, st_chain);
    return true;
}

// DAGCombiner::findBetterNeighborChains
xl_find_better_neighbor_chains :: (c: *Xl_Combiner, st: u32) -> bool {
    dag := c.dag;
    base := xl_bio_match(dag, st);
    if sd_is_null(base.base) return false;
    if sd_is_undef(dag, base.base) return false;
    if xl_parallelize_chained_stores(c, st) return true;
    chain := sd_op(dag, st, 0);
    better := xl_find_better_chain(dag, st, chain);
    if chain != better { xl_replace_store_chain(c, st, better); return true; }
    return false;
}

// ---------------------------------------------------------------- mergeConsecutiveStores (constants)

Xl_Mem_Op_Link :: struct { node: u32; offset: s64; }

// getStoreSource (Load: not ported, treated as Unknown)
XL_STORE_SRC_UNKNOWN :: 0;
XL_STORE_SRC_CONSTANT :: 1;
XL_STORE_SRC_EXTRACT :: 2;
xl_store_source :: (dag: *Sel_Dag, v: SDValue) -> s64 {
    if xl_is_store_const_source(dag, v) return XL_STORE_SRC_CONSTANT;
    o := sd_vopc(dag, v);
    if o == ISD.EXTRACT_VECTOR_ELT || o == ISD.EXTRACT_SUBVECTOR return XL_STORE_SRC_EXTRACT;
    return XL_STORE_SRC_UNKNOWN;
}

// the scalar constant subset of getStoreSource(...) == StoreSource::Constant
xl_is_store_const_source :: (dag: *Sel_Dag, v: SDValue) -> bool {
    o := sd_vopc(dag, v);
    if o == ISD.Constant return mvt_size_in_bits(sd_vt(dag, v)) <= 64;
    if o == ISD.ConstantFP { t := sd_vt(dag, v); return t == .f32 || t == .f64; }
    return false;
}
xl_const_is_zero :: (dag: *Sel_Dag, v: SDValue) -> bool {
    o := sd_vopc(dag, v);
    if o == ISD.Constant return sd_const_is_zero(dag, v.node);
    if o == ISD.ConstantFP { c := sd_const_fp_value(dag, v.node); w := const_fp_value(c); return w.count > 0 && w[0] == 0; }
    return false;
}
xl_const_bits :: (dag: *Sel_Dag, v: SDValue) -> u64 {
    if sd_vopc(dag, v) == ISD.ConstantFP {
        w := const_fp_value(sd_const_fp_value(dag, v.node));
        if w.count == 0 return 0;
        return w[0];
    }
    return dag.n_aux[v.node];
}

// TargetLoweringBase::getMaximumLegalStoreInBits (the widest legal type: f128 with SSE, the vector registers)
xl_max_legal_store_bits :: (st: *X86_Lowering) -> u32 {
    if st_hasAVX512(st) return 512;
    if st_hasAVX(st) return 256;
    if st_hasSSE1(st) return 128;
    return 80;
}
xl_no_implicit_float :: () -> bool { return mfn.ir_func != NONE && fn_has_fn_attr(mfn.ir_func, .NoImplicitFloat); }
// X86TargetLowering::canMergeStoresTo
xl_can_merge_stores_to :: (st: *X86_Lowering, bits: u32) -> bool {
    if xl_no_implicit_float() return bits <= 64;
    return bits <= st_getPreferVectorWidth(st);
}
// MachineMemOperand::getAlign
xl_mmo_align :: (m: *Sd_Mem_Operand) -> u64 {
    a := m.align;
    if a == 0 return 1;
    off := cast,no_check(u64) m.offset;
    if off == 0 return a;
    low := off & (0 - off);
    return ifx low < a then low else a;
}
// X86TargetLowering::allowsMemoryAccess(...) && IsFast (scalars and vectors up to 128 bits, not non-temporal)
xl_allows_fast_access :: (st: *X86_Lowering, vt: MVT, m: *Sd_Mem_Operand) -> bool {
    bits := mvt_size_in_bits(vt);
    if bits > 128 return false;
    if mvt_is_vector(vt) && (m.flags & SD_MMO_NONTEMPORAL) return false;
    return sd_x86_is_memory_access_fast(st, vt, xl_mmo_align(m));
}

// DAGCombiner::getStoreMergeCandidates: returns RootNode (SD_NULL_NODE = none)
xl_get_store_merge_candidates :: (c: *Xl_Combiner, st: u32, nodes: *[..] Xl_Mem_Op_Link) -> u32 {
    dag := c.dag;
    base := xl_bio_match(dag, st);
    if sd_is_null(base.base) || sd_is_undef(dag, base.base) return SD_NULL_NODE;
    mem_vt := dag.n_mem_vt[st];
    nt := (sd_mmo(dag, st).flags & SD_MMO_NONTEMPORAL) != 0;
    src := xl_store_source(dag, xl_peek_through_bitcasts(dag, sd_op(dag, st, 1)));
    candidate_match :: (dag: *Sel_Dag, other: u32, base: Xl_Base_Index_Offset, mem_vt: MVT, nt: bool, src: s64) -> bool, s64 {
        if !xl_ls_is_simple_unindexed(dag, other) return false, 0;
        if ((sd_mmo(dag, other).flags & SD_MMO_NONTEMPORAL) != 0) != nt return false, 0;
        other_bc := xl_peek_through_bitcasts(dag, sd_op(dag, other, 1));
        // Allow merging constants of different types as integers.
        omv := dag.n_mem_vt[other];
        no_type_match := ifx mvt_is_integer(mem_vt) then mvt_size_in_bits(mem_vt) != mvt_size_in_bits(omv) else omv != mem_vt;
        if no_type_match return false, 0;
        if src == XL_STORE_SRC_CONSTANT {
            if !xl_is_store_const_source(dag, other_bc) return false, 0;
        } else {
            // StoreSource::Extract. Do not merge truncated stores here.
            if sd_is_trunc_store(dag, other) return false, 0;
            if mvt_size_in_bits(mem_vt) != mvt_size_in_bits(sd_vt(dag, other_bc)) return false, 0;
            o := sd_vopc(dag, other_bc);
            if o != ISD.EXTRACT_VECTOR_ELT && o != ISD.EXTRACT_SUBVECTOR return false, 0;
        }
        ptr := xl_bio_match(dag, other);
        ok, d := xl_bio_equal_base_index(dag, base, ptr);
        return ok, d;
    }
    root := sd_op(dag, st, 0).node;
    if array_find(c.sm.chains_without_mergeable, root) return SD_NULL_NODE;
    over_limit :: (c: *Xl_Combiner, sn: u32, root: u32) -> bool {
        rc := table_find_pointer(*c.sm.root_count, sn);
        return rc != null && rc.root == root && rc.count > STORE_MERGE_DEPENDENCE_LIMIT;
    }
    try_add :: (c: *Xl_Combiner, u: u32, base: Xl_Base_Index_Offset, mem_vt: MVT, nt: bool, root: u32, nodes: *[..] Xl_Mem_Op_Link, src: s64) {
        dag := c.dag;
        user := dag.uses[u].user;
        if user == SD_NULL_NODE return;
        if u - dag.n_ops[user] != 0 return;   // This must be a chain use.
        if dag.n_opc[user] != ISD.STORE return;
        ok, diff := candidate_match(dag, user, base, mem_vt, nt, src);
        if ok && !over_limit(c, user, root) array_add(nodes, .{user, diff});
    }
    explored := 0;
    if dag.n_opc[root] == ISD.LOAD {
        root = sd_op(dag, root, 0).node;
        if array_find(c.sm.chains_without_mergeable, root) return SD_NULL_NODE;
        u := dag.n_first_use[root];
        while u != SD_NULL_NODE && explored < 1024 {
            user := dag.uses[u].user;
            if user != SD_NULL_NODE && u - dag.n_ops[user] == 0 {
                if dag.n_opc[user] == ISD.LOAD {   // walk down chain
                    u2 := dag.n_first_use[user];
                    while u2 != SD_NULL_NODE { try_add(c, u2, base, mem_vt, nt, root, nodes, src); u2 = dag.uses[u2].next; }
                }
                if dag.n_opc[user] == ISD.STORE try_add(c, u, base, mem_vt, nt, root, nodes, src);
            }
            u = dag.uses[u].next;
            explored += 1;
        }
    } else {
        u := dag.n_first_use[root];
        while u != SD_NULL_NODE && explored < 1024 {
            try_add(c, u, base, mem_vt, nt, root, nodes, src);
            u = dag.uses[u].next;
            explored += 1;
        }
    }
    return root;
}

// DAGCombiner::checkMergeStoreCandidatesForDependencies
xl_check_merge_store_candidates_for_dependencies :: (c: *Xl_Combiner, nodes: [] Xl_Mem_Op_Link, num: s64, root: u32) -> bool {
    dag := c.dag;
    visited: Table(u32, bool); visited.allocator = temp;
    worklist: [..] u32; worklist.allocator = temp;
    array_add(*worklist, root);
    while worklist.count {
        n := pop(*worklist);
        if table_find_pointer(*visited, n) continue;
        table_set(*visited, n, true);
        if dag.n_opc[n] == ISD.TokenFactor
            for i: 0..cast(s64) sd_nops(dag, n) - 1 array_add(*worklist, sd_op(dag, n, cast(u32) i).node);
    }
    max := 1024 + visited.count;
    for i: 0..num - 1 {
        n := nodes[i].node;
        for k: 0..cast(s64) sd_nops(dag, n) - 1 array_add(*worklist, sd_op(dag, n, cast(u32) k).node);
    }
    for i: 0..num - 1 {
        if isel_has_predecessor_helper(dag, nodes[i].node, *visited, *worklist, max, false) {
            if visited.count >= max {
                rc := table_find_pointer(*c.sm.root_count, nodes[i].node);
                if rc && rc.root == root rc.count += 1;
                else table_set(*c.sm.root_count, nodes[i].node, .{root, 1});
            }
            return false;
        }
    }
    return true;
}

// DAGCombiner::getConsecutiveStores
xl_get_consecutive_stores :: (nodes: *[..] Xl_Mem_Op_Link, elem_bytes: s64) -> s64 {
    while true {
        start := 0;
        while start + 1 < nodes.count && nodes.*[start].offset + elem_bytes != nodes.*[start + 1].offset start += 1;
        if start + 1 >= nodes.count return 0;
        if start xl_erase_front(nodes, start);
        num := 1;
        start_addr := nodes.*[0].offset;
        for i: 1..nodes.count - 1 {
            if nodes.*[i].offset - start_addr != elem_bytes * i break;
            num = i + 1;
        }
        if num > 1 return num;
        xl_erase_front(nodes, 1);
    }
    return 0;
}
xl_erase_front :: (nodes: *[..] Xl_Mem_Op_Link, k: s64) {
    for i: k..nodes.count - 1 nodes.*[i - k] = nodes.*[i];
    nodes.count -= k;
}

// DAGCombiner::getMergeStoreChains
xl_get_merge_store_chains :: (dag: *Sel_Dag, nodes: [] Xl_Mem_Op_Link, num: s64) -> SDValue {
    visited: [..] u32; visited.allocator = temp;
    chains: [..] SDValue; chains.allocator = temp;
    for i: 0..num - 1 array_add(*visited, nodes[i].node);
    for i: 0..num - 1 {
        ch := sd_op(dag, nodes[i].node, 0);
        if !array_find(visited, ch.node) { array_add(*visited, ch.node); array_add(*chains, ch); }
    }
    return sd_get_token_factor(dag, chains);
}

// DAGCombiner::hasSameUnderlyingObj
xl_has_same_underlying_obj :: (dag: *Sel_Dag, nodes: [] Xl_Mem_Op_Link, num: s64) -> bool {
    obj: Value_Id = NONE;
    for i: 0..num - 1 {
        m := sd_mmo(dag, nodes[i].node);
        if m.fi != -0x8000_0000 || (m.psv != .NONE && m.psv != .IR_VALUE) return false;
        if m.ptr == NONE return false;
        o := get_underlying_object(m.ptr);
        if obj != NONE && obj != o return false;
        if obj == NONE obj = o;
    }
    return true;
}

// DAGCombiner::mergeStoresOfConstantsOrVecElts (IsConstantSrc = true, UseTrunc = false)
xl_merge_stores_of_constants :: (c: *Xl_Combiner, nodes: [] Xl_Mem_Op_Link, mem_vt: MVT, num: s64, use_vector: bool, is_constant_src := true) -> bool {
    dag := c.dag;
    if num < 2 return false;
    first := nodes[0].node;
    saved := dag.cur_order; dag.cur_order = dag.n_order[first]; defer dag.cur_order = saved;
    elem_bits := cast(u32) mvt_store_size(mem_vt) * 8;
    size_bits := cast(u32) num * elem_bits;
    flags := sd_mmo(dag, first).flags;
    tbaa := sd_mmo(dag, first).aa_tbaa;
    for i: 1..num - 1 {
        m := sd_mmo(dag, nodes[i].node);
        if m.flags != flags return false;   // Skip merging if there's an inconsistent flag.
        if m.aa_tbaa != tbaa tbaa = NONE;   // AAMDNodes::concat
    }
    stored: SDValue;
    if use_vector && !is_constant_src {
        num_mem_elts := ifx mvt_is_vector(mem_vt) then cast(s64) mvt_vector_num_elements(mem_vt) else 1;
        store_ty := mvt_get_vector_vt(mvt_scalar_type(mem_vt), cast(u32) (num * num_mem_elts));
        ops: [..] SDValue; ops.allocator = temp;
        for i: 0..num - 1 {
            val := xl_peek_through_bitcasts(dag, sd_op(dag, nodes[i].node, 1));
            // All operands of BUILD_VECTOR / CONCAT_VECTOR must be of type MemVT: recast an extraction of an
            // appropriate vector (possibly converting between EXTRACT_VECTOR_ELT and EXTRACT_SUBVECTOR).
            vo := sd_vopc(dag, val);
            if mem_vt != sd_vt(dag, val) && (vo == ISD.EXTRACT_VECTOR_ELT || vo == ISD.EXTRACT_SUBVECTOR) {
                if mvt_scalar_type(mem_vt) != mvt_scalar_type(sd_vt(dag, val)) {
                    val = sd_get_bitcast(dag, mem_vt, val);
                } else if mvt_is_vector(mem_vt) && vo == ISD.EXTRACT_VECTOR_ELT {
                    val = sd_get_build_vector(dag, mem_vt, .[val]);
                } else {
                    opc: u32 = ISD.EXTRACT_VECTOR_ELT; if mvt_is_vector(mem_vt) opc = ISD.EXTRACT_SUBVECTOR;
                    vsaved := dag.cur_order; dag.cur_order = dag.n_order[val.node];   // SDLoc(Val)
                    val = sd_get_node(dag, opc, mem_vt, sd_op(dag, val.node, 0), sd_op(dag, val.node, 1));
                    dag.cur_order = vsaved;
                }
            }
            array_add(*ops, val);
        }
        // Build the extracted vector elements back into a vector.
        if mvt_is_vector(mem_vt) stored = sd_get_concat_vectors(dag, store_ty, ops);
        else stored = sd_get_build_vector(dag, store_ty, ops);
    } else if use_vector {
        store_ty := mvt_get_vector_vt(mvt_scalar_type(mem_vt), cast(u32) num);
        elts: [..] SDValue; elts.allocator = temp;
        for i: 0..num - 1 {
            val := sd_op(dag, nodes[i].node, 1);
            if mem_vt != sd_vt(dag, val) {
                val = xl_peek_through_bitcasts(dag, val);
                if elem_bits != mvt_size_in_bits(sd_vt(dag, val)) {
                    if sd_vopc(dag, val) != ISD.Constant return false;   // Not clear how to truncate FP values.
                    val = sd_get_constant(dag, sd_trunc_to_bits(dag.n_aux[val.node], elem_bits), mvt_get_integer_vt(cast(u32) mvt_size_in_bits(mem_vt)));
                }
                val = sd_get_bitcast(dag, mem_vt, val);
            }
            array_add(*elts, val);
        }
        stored = sd_get_build_vector(dag, store_ty, elts);
    } else {
        store_int: u64 = 0;
        i := 0;
        while i < num {
            idx := num - 1 - i;   // little endian
            val := xl_peek_through_bitcasts(dag, sd_op(dag, nodes[idx].node, 1));
            if elem_bits < 64 store_int <<= elem_bits;
            if sd_vopc(dag, val) == ISD.ConstantFP {
                if mvt_size_in_bits(mem_vt) != elem_bits return false;
                store_int |= sd_trunc_to_bits(xl_const_bits(dag, val), elem_bits);
            } else if sd_vopc(dag, val) == ISD.Constant {
                store_int |= sd_trunc_to_bits(dag.n_aux[val.node], elem_bits);
            } else return false;
            i += 1;
        }
        stored = sd_get_constant(dag, store_int, mvt_get_integer_vt(size_bits));
    }
    new_chain := xl_get_merge_store_chains(dag, nodes, num);
    fm := sd_mmo(dag, first).*;
    m := fm;
    m.size = cast(u64) size_bits / 8;
    m.align = xl_mmo_align(*fm);
    m.aa_tbaa = tbaa;
    m.ranges = NONE;
    if !xl_has_same_underlying_obj(dag, nodes, num) {
        // MachinePointerInfo(AddrSpace): no value, offset 0
        m.ptr = NONE; m.fi = -0x8000_0000; m.psv = .NONE; m.offset = 0;
    }
    mmo := sd_new_mmo(dag, m);
    new_store := sd_get_store(dag, new_chain, stored, xl_ls_base_ptr(dag, first), mmo);
    for i: 0..num - 1 xl_cmb_combine_to_node(c, nodes[i].node, new_store);
    if dag.n_opc[new_chain.node] != ISD.DELETED_NODE xl_cmb_add(c, new_chain.node);
    return true;
}

// DAGCombiner::tryStoreMergeOfExtracts
xl_try_store_merge_of_extracts :: (c: *Xl_Combiner, nodes: *[..] Xl_Mem_Op_Link, num_in: s64, mem_vt: MVT, root: u32) -> bool {
    dag := c.dag; st := c.st;
    num_mem_elts := ifx mvt_is_vector(mem_vt) then cast(s64) mvt_vector_num_elements(mem_vt) else 1;
    num := num_in;
    made_change := false;
    // Loop on Consecutive Stores on success.
    while num >= 2 {
        first := nodes.*[0].node;
        first_mmo := sd_mmo(dag, first);
        first_align := xl_mmo_align(first_mmo);
        num_to_merge := 1;
        for i: 0..num - 1 {
            // Find a legal type for the vector store.
            elts := (i + 1) * num_mem_elts;
            ty := mvt_get_vector_vt(mvt_scalar_type(mem_vt), cast(u32) elts);
            // Break early when size is too large to be legal.
            if cast(s64) mvt_size_in_bits(mem_vt) * (i + 1) > cast(s64) xl_max_legal_store_bits(st) break;
            if ty == .INVALID_SIMPLE_VALUE_TYPE continue;   // (an extended EVT is never legal)
            if xl_is_type_legal(st, ty) && xl_can_merge_stores_to(st, cast(u32) mvt_size_in_bits(ty)) && xl_allows_fast_access(st, ty, first_mmo)
                num_to_merge = i + 1;
        }
        // Check if we found a legal type creating a meaningful merge.
        if num_to_merge < 2 {
            // A merge may start later in the sequence only if the alignment has improved: drop what we can.
            num_skip := 1;
            while num_skip < num && xl_mmo_align(sd_mmo(dag, nodes.*[num_skip].node)) <= first_align num_skip += 1;
            xl_erase_front(nodes, num_skip);
            num -= num_skip;
            continue;
        }
        // Check that we can merge these candidates without causing a cycle.
        if !xl_check_merge_store_candidates_for_dependencies(c, nodes.*, num_to_merge, root) {
            xl_erase_front(nodes, num_to_merge);
            num -= num_to_merge;
            continue;
        }
        made_change |= xl_merge_stores_of_constants(c, nodes.*, mem_vt, num_to_merge, true, is_constant_src = false);
        xl_erase_front(nodes, num_to_merge);
        num -= num_to_merge;
    }
    return made_change;
}

// DAGCombiner::tryStoreMergeOfConstants
xl_try_store_merge_of_constants :: (c: *Xl_Combiner, nodes: *[..] Xl_Mem_Op_Link, num_in: s64, mem_vt: MVT, root: u32, allow_vectors: bool) -> bool {
    dag := c.dag; st := c.st;
    elem_bytes := cast(s64) mvt_store_size(mem_vt);
    num := num_in;
    made_change := false;
    max_store := cast(s64) xl_max_legal_store_bits(st);
    while num >= 2 {
        first := nodes.*[0].node;
        first_mmo := sd_mmo(dag, first);
        first_align := xl_mmo_align(first_mmo);
        last_legal_type := 1;
        last_legal_vector := 1;
        non_zero := false;
        first_zero_after_non_zero := num;
        for i: 0..num - 1 {
            val := sd_op(dag, nodes.*[i].node, 1);
            is_zero := xl_const_is_zero(dag, val);
            if is_zero { if non_zero && first_zero_after_non_zero == num first_zero_after_non_zero = i; }
            non_zero |= !is_zero;
            size_bits := (i + 1) * elem_bytes * 8;
            if size_bits > max_store break;
            store_ty := mvt_get_integer_vt(cast(u32) size_bits);
            if store_ty != .INVALID_SIMPLE_VALUE_TYPE && xl_is_type_legal(st, store_ty) && xl_can_merge_stores_to(st, cast(u32) size_bits)
                && xl_allows_fast_access(st, store_ty, first_mmo) {
                last_legal_type = i + 1;
            }
            // (else: a truncating store of the promoted type; never legal on x86-64)
            // X86TargetLowering::storeOfVectorConstantIsCheap: IsZero || NumElem > 2
            if (!non_zero || i + 1 > 2) && allow_vectors && !c.legal_operations {
                ty := mvt_get_vector_vt(mvt_scalar_type(mem_vt), cast(u32) (i + 1));
                if ty != .INVALID_SIMPLE_VALUE_TYPE && xl_is_type_legal(st, ty) && xl_is_type_legal(st, mem_vt)
                    && xl_can_merge_stores_to(st, cast(u32) mvt_size_in_bits(ty)) && xl_allows_fast_access(st, ty, first_mmo)
                    last_legal_vector = i + 1;
            }
        }
        use_vector := last_legal_vector > last_legal_type && allow_vectors;
        num_elem := ifx use_vector then last_legal_vector else last_legal_type;
        if num_elem < 2 {
            num_skip := 1;
            while num_skip < num && num_skip < first_zero_after_non_zero && xl_mmo_align(sd_mmo(dag, nodes.*[num_skip].node)) <= first_align
                num_skip += 1;
            xl_erase_front(nodes, num_skip);
            num -= num_skip;
            continue;
        }
        if !xl_check_merge_store_candidates_for_dependencies(c, nodes.*, num_elem, root) {
            xl_erase_front(nodes, num_elem);
            num -= num_elem;
            continue;
        }
        made_change |= xl_merge_stores_of_constants(c, nodes.*, mem_vt, num_elem, use_vector);
        xl_erase_front(nodes, num_elem);
        num -= num_elem;
    }
    return made_change;
}

// DAGCombiner::mergeConsecutiveStores (StoreSource::Constant only)
xl_merge_consecutive_stores :: (c: *Xl_Combiner, st: u32) -> bool {
    dag := c.dag;
    mem_vt := dag.n_mem_vt[st];
    if mvt_is_extended(mem_vt) return false;
    if mvt_size_in_bits(mem_vt) * 2 > xl_max_legal_store_bits(c.st) return false;
    elem_bytes := cast(s64) mvt_store_size(mem_vt);
    if elem_bytes * 8 != cast(s64) mvt_size_in_bits(mem_vt) return false;
    // Do not bother looking at stored values that are not constants or extracted vector elements (loads: not
    // ported).
    stored := xl_peek_through_bitcasts(dag, sd_op(dag, st, 1));
    src := xl_store_source(dag, stored);
    if src == XL_STORE_SRC_UNKNOWN return false;
    if src == XL_STORE_SRC_CONSTANT && mvt_is_vector(mem_vt) return false;   // (vector constants: not ported)
    nodes: [..] Xl_Mem_Op_Link; nodes.allocator = temp;
    root := xl_get_store_merge_candidates(c, st, *nodes);
    if nodes.count < 2 return false;
    // sort by offset (insertion sort: stable)
    for i: 1..nodes.count - 1 {
        x := nodes[i]; j := i;
        while j > 0 && nodes[j - 1].offset > x.offset { nodes[j] = nodes[j - 1]; j -= 1; }
        nodes[j] = x;
    }
    allow_vectors := !xl_no_implicit_float();
    made_change := false;
    while nodes.count > 1 {
        num := xl_get_consecutive_stores(*nodes, elem_bytes);
        if num == 0 return made_change;
        if src == XL_STORE_SRC_CONSTANT made_change |= xl_try_store_merge_of_constants(c, *nodes, num, mem_vt, root, allow_vectors);
        else made_change |= xl_try_store_merge_of_extracts(c, *nodes, num, mem_vt, root);
    }
    if !made_change array_add(*c.sm.chains_without_mergeable, root);
    return made_change;
}

// DAGCombiner::visitSTORE (the ported part)
xl_visit_store :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag;
    chain := sd_op(dag, n, 0);
    value := sd_op(dag, n, 1);
    unindexed := sd_indexed_mode(dag, n) == ISD.UNINDEXED;
    // Turn 'store undef, Ptr' -> nothing.
    if sd_is_undef(dag, value) && unindexed && (sd_mmo(dag, n).flags & SD_MMO_VOLATILE) == 0 return chain;
    if xl_cmb_opt_none() return SD_NULL;
    if unindexed {
        // Walk up chain skipping non-aliasing memory nodes, on this store and any adjacent stores.
        if xl_find_better_neighbor_chains(c, n) return .{n, 0};
    }
    // Always perform this optimization before types are legal. X86 mergeStoresAfterLegalization: !MemVT.isVector()
    if !c.legal_types || !mvt_is_vector(dag.n_mem_vt[n]) {
        while true {
            changed := xl_merge_consecutive_stores(c, n);
            if !changed break;
            if dag.n_opc[n] != ISD.STORE return .{n, 0};
        }
    }
    return SD_NULL;
}

// DAGCombiner::visitLOAD (the ported part: dead simple unindexed loads, FindBetterChain). Not ported:
// ForwardStoreValueToDirectLoad, InferPtrAlign, indexed loads, load slicing.
xl_visit_load :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag;
    chain := sd_op(dag, n, 0);
    ptr := sd_op(dag, n, 1);
    unindexed := sd_indexed_mode(dag, n) == ISD.UNINDEXED;
    if xl_mmo_is_simple(dag, n) && unindexed {
        // If load is not volatile and there are no uses of the loaded value, change uses of the chain value into
        // uses of the chain input (i.e. delete the dead load).
        has_value_use := false;
        u := dag.n_first_use[n];
        while u != SD_NULL_NODE { if dag.uses[u].res == 0 { has_value_use = true; break; } u = dag.uses[u].next; }
        if !has_value_use {
            mark := dag.deleted_log.count;
            sd_replace_all_uses_with(dag, .{n, 1}, chain);
            for k: mark..dag.deleted_log.count - 1 xl_cmb_remove(c, dag.deleted_log[k].n);
            // AddUsersToWorklist(Chain)
            if dag.n_opc[chain.node] != ISD.DELETED_NODE for sd_users(dag, chain.node) if it != SD_NULL_NODE xl_cmb_add(c, it);
            if dag.n_opc[n] != ISD.DELETED_NODE && sd_use_empty(dag, n) {
                xl_cmb_remove(c, n);
                ops: [..] u32; ops.allocator = temp;
                for i: 0..cast(s64) sd_nops(dag, n) - 1 array_add(*ops, sd_op(dag, n, cast(u32) i).node);
                sd_delete_node(dag, n);
                for ops if dag.n_opc[it] != ISD.DELETED_NODE && (sd_has_one_use(dag, it) || sd_use_empty(dag, it)) xl_cmb_add(c, it);
            }
            return .{n, 0};
        }
    }
    if xl_cmb_opt_none() || !unindexed return SD_NULL;
    // Walk up chain skipping non-aliasing memory nodes.
    better := xl_find_better_chain(dag, n, chain);
    if chain == better return SD_NULL;
    saved := dag.cur_order; dag.cur_order = dag.n_order[n]; defer dag.cur_order = saved;
    vt := sd_node_vt(dag, n, 0);
    repl := sd_get_load_full(dag, ISD.UNINDEXED, sd_load_ext_type(dag, n), vt, better, ptr, xl_ls_offset(dag, n), dag.n_mem_vt[n], dag.n_mmo[n]);
    // Create token factor to keep old chain connected.
    token := sd_get_node(dag, ISD.TokenFactor, MVT.Other, chain, SDValue.{repl.node, 1});
    return xl_cmb_combine_to2(c, n, .{repl.node, 0}, token);
}

