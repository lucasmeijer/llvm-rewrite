// DAGCombiner::visitSTORE in LLVM's order, with replaceStoreOfFPConstant, splitMergedValStore,
// ReduceLoadOpStoreWidth (CheckForMaskedLoad, ShrinkLoadReplaceStoreWithStore) and the X86 hooks
// isStoreBitCastBeneficial / isLoadBitCastBeneficial and isMultiStoresCheaperThanBitsMerge. The chain walk and
// store merging are in xl_combine_store.jai.
// Ported from llvm/lib/CodeGen/SelectionDAG/DAGCombiner.cpp (visitSTORE, replaceStoreOfFPConstant,
// splitMergedValStore, ReduceLoadOpStoreWidth, CheckForMaskedLoad, ShrinkLoadReplaceStoreWithStore),
// llvm/lib/CodeGen/SelectionDAG/SelectionDAG.cpp (SDValue::reachesChainWithoutSideEffects),
// llvm/lib/CodeGen/SelectionDAG/SelectionDAGAddressAnalysis.cpp (BaseIndexOffset::contains),
// llvm/lib/CodeGen/TargetLoweringBase.cpp (isLoadBitCastBeneficial) and llvm/lib/Target/X86/X86ISelLowering.{h,cpp}.
//
// Not ported (each only leaves a store less simplified): InferPtrAlign, mergeTruncStores, combineStoreConcatTruncVector,
// replaceStoreOfInsertLoad and foldToMaskedStore. TransformFPLoadStorePair never fires on x86
// (isDesirableToTransformToIntegerOp is false) and there are no indexed stores on x86.

// X86TargetLowering::isLoadBitCastBeneficial (the store form: isStoreBitCastBeneficial defaults to it)
xl_x86_is_load_bitcast_beneficial :: (st: *X86_Lowering, load_vt: MVT, bitcast_vt: MVT, m: *Sd_Mem_Operand) -> bool {
    lv := mvt_is_vector(load_vt); bv := mvt_is_vector(bitcast_vt);
    if !st_hasAVX512(st) && !lv && bv && mvt_vector_element_type(bitcast_vt) == .i1 return false;
    if !xs_has(st, X86F_FeatureDQI) && bitcast_vt == .v8i1 && load_vt == .i8 return false;
    if lv && bv {
        // If both types are legal vectors, it's always ok to convert them. Don't convert to an illegal type.
        if xl_is_type_legal(st, load_vt) return xl_is_type_legal(st, bitcast_vt);
    }
    // If we have a large vector type (even if illegal), don't bitcast to large (illegal) scalar types.
    if lv && !bv && mvt_is_integer(load_vt) && mvt_is_integer(bitcast_vt) && mvt_size_in_bits(load_vt) % 128 == 0 return false;
    // TargetLoweringBase::isLoadBitCastBeneficial: single-element vectors are scalarized.
    if lv && bv && mvt_vector_num_elements(bitcast_vt) == 1 return false;
    if mvt_is_extended(load_vt) || mvt_is_extended(bitcast_vt) return true;
    // Don't bother doing this if it's just going to be promoted again later.
    if xl_operation_action(st, ISD.LOAD, load_vt) == LA_PROMOTE && xl_type_to_promote_to(st, ISD.LOAD, load_vt) == bitcast_vt return false;
    return xl_allows_fast_access(st, bitcast_vt, m);
}

// SDValue::reachesChainWithoutSideEffects (Depth 2)
xl_reaches_chain_without_side_effects :: (dag: *Sel_Dag, v: SDValue, dest: SDValue, depth := 2) -> bool {
    if v == dest return true;
    // Don't search too deeply, we just want to be able to see through TokenFactor's etc.
    if depth == 0 return false;
    // If this is a token factor, all inputs to the TF happen in parallel.
    if sd_vopc(dag, v) == ISD.TokenFactor {
        // First, try a shallow search: Dest an operand of this TokenFactor with one use.
        for i: 0..cast(s64) sd_nops(dag, v.node) - 1
            if sd_op(dag, v.node, cast(u32) i) == dest && sd_value_has_one_use(dag, dest) return true;
        // Next, try a deep search: check whether every operand of the TokenFactor reaches Dest.
        for i: 0..cast(s64) sd_nops(dag, v.node) - 1
            if !xl_reaches_chain_without_side_effects(dag, sd_op(dag, v.node, cast(u32) i), dest, depth - 1) return false;
        return true;
    }
    // Loads don't have side effects, look through them. (isUnordered: approximated by a simple load.)
    if sd_vopc(dag, v) == ISD.LOAD && xl_mmo_is_simple(dag, v.node)
        return xl_reaches_chain_without_side_effects(dag, sd_op(dag, v.node, 0), dest, depth - 1);
    return false;
}

// an MMO for getStore/getLoad(Chain, DL, Val, Ptr, PtrInfo.getWithOffset(off), Alignment, Flags, AAInfo);
// keep_flags = false is a store created without flags or AA info
xl_store_mmo_with_offset :: (dag: *Sel_Dag, from: u32, off: s64, size: u64, align: u64, keep_flags: bool) -> u32 {
    m := sd_mmo(dag, from).*;
    m.offset += off;
    m.size = size;
    m.align = align;
    m.ranges = NONE;
    m.ordering = 0; m.failure_ordering = 0;
    // (getStore always adds MOStore to the flags it is given; without flags the store has only MOStore)
    if !keep_flags { m.flags = SD_MMO_STORE; m.aa_tbaa = NONE; }
    return sd_new_mmo(dag, m);
}

// visitSTORE
xl_visit_store :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag; st := c.st;
    chain := sd_op(dag, n, 0);
    value := sd_op(dag, n, 1);
    ptr := sd_op(dag, n, 2);
    unindexed := sd_indexed_mode(dag, n) == ISD.UNINDEXED;
    mem_vt := dag.n_mem_vt[n];
    is_trunc := sd_is_trunc_store(dag, n);

    // If this is a store of a bit convert, store the input value if the resultant store does not need a higher
    // alignment than the original.
    if sd_vopc(dag, value) == ISD.BITCAST && !is_trunc && unindexed {
        svt := sd_vt(dag, sd_op(dag, value.node, 0));
        // If the store is volatile, we only want to change the store type if the resulting store is legal.
        if ((!c.legal_operations && xl_mmo_is_simple(dag, n)) || xl_is_operation_legal(st, ISD.STORE, svt)) &&
           xl_x86_is_load_bitcast_beneficial(st, sd_vt(dag, value), svt, sd_mmo(dag, n))
            return sd_get_store(dag, chain, sd_op(dag, value.node, 0), ptr, dag.n_mmo[n]);
    }
    // Turn 'store undef, Ptr' -> nothing.
    if sd_is_undef(dag, value) && unindexed && (sd_mmo(dag, n).flags & SD_MMO_VOLATILE) == 0 return chain;

    if unindexed && !xl_cmb_opt_none() {
        // Walk up chain skipping non-aliasing memory nodes, on this store and any adjacent stores.
        if xl_find_better_neighbor_chains(c, n) return .{n, 0};
        chain = sd_op(dag, n, 0);
    }

    // FIXME: is there such a thing as a truncating indexed store?
    if is_trunc && unindexed && mvt_is_integer(sd_vt(dag, value)) && !(sd_vopc(dag, value) == ISD.Constant && sd_is_opaque(dag, value.node)) {
        vo := sd_vopc(dag, value);
        // Convert a truncating store of a extension into a standard store.
        if (vo == ISD.ZERO_EXTEND || vo == ISD.SIGN_EXTEND || vo == ISD.ANY_EXTEND) &&
           sd_vt(dag, sd_op(dag, value.node, 0)) == mem_vt && xl_is_operation_legal_or_custom(st, ISD.STORE, mem_vt)
            return sd_get_store(dag, chain, sd_op(dag, value.node, 0), ptr, dag.n_mmo[n]);
        vbits := xl_scalar_value_bits(dag, value);
        if vbits <= 64 {
            trunc_demanded := xl_db_mask(cast(s64) mvt_size_in_bits(mvt_scalar_type(mem_vt)));
            // See if we can simplify the operation with SimplifyDemandedBits, which only works if the value has a
            // single use.
            xl_cmb_add(c, value.node);
            if xl_cmb_simplify_demanded_bits_mask(c, value, trunc_demanded) {
                // Re-visit the store if anything changed and the store hasn't been merged with another node.
                if dag.n_opc[n] != ISD.DELETED_NODE xl_cmb_add(c, n);
                return .{n, 0};
            }
            // Otherwise, see if we can simplify the input to this truncstore with knowledge that only the low bits
            // are being used: "truncstore (or (shl x, 8), y), i8" -> "truncstore y, i8"
            shorter := xl_smudb(c, value, trunc_demanded, 1, 0);
            if !sd_is_null(shorter) return sd_get_store_full(dag, chain, shorter, ptr, mem_vt, dag.n_mmo[n], true);
            // If we're storing a truncated constant, see if we can simplify it.
            if sd_vopc(dag, value) == ISD.Constant && !sd_is_opaque(dag, value.node) {
                cv := dag.n_aux[value.node] & xl_db_mask(vbits);
                nv := cv & trunc_demanded;
                if nv != cv return sd_get_store_full(dag, chain, sd_get_constant(dag, nv, sd_vt(dag, value)), ptr, mem_vt, dag.n_mmo[n], true);
            }
        }
    }

    // If this is a load followed by a store to the same location, then the store is dead/noop. Peek through any
    // truncates (little endian).
    trunc_val := value;
    while sd_vopc(dag, trunc_val) == ISD.TRUNCATE trunc_val = sd_op(dag, trunc_val.node, 0);
    if sd_vopc(dag, trunc_val) == ISD.LOAD {
        ld := trunc_val.node;
        if sd_op(dag, ld, 1) == ptr && mem_vt == dag.n_mem_vt[ld] && unindexed && xl_mmo_is_simple(dag, n) &&
           // There can't be any side effects between the load and store, such as a call or store.
           xl_reaches_chain_without_side_effects(dag, chain, .{ld, 1})
            return chain;   // The store is dead, remove it.
    }

    // (replaceStoreOfInsertLoad: not ported)

    if dag.n_opc[chain.node] == ISD.STORE {
        st1 := chain.node;
        if unindexed && xl_mmo_is_simple(dag, n) && sd_indexed_mode(dag, st1) == ISD.UNINDEXED && xl_mmo_is_simple(dag, st1) {
            // If this is a store followed by a store with the same value to the same location, then the store is
            // dead/noop.
            if !xl_cmb_opt_none() && sd_op(dag, st1, 2) == ptr && sd_op(dag, st1, 1) == value && mem_vt == dag.n_mem_vt[st1]
                return chain;
            if !xl_cmb_opt_none() && sd_has_one_use(dag, st1) && !sd_is_undef(dag, sd_op(dag, st1, 2)) {
                // If this is a store who's preceding store to a subset of the current location and no one other
                // node is chained to that store we can effectively drop the store. Do not remove stores to undef as
                // they may be used as data sinks.
                st_base := xl_bio_match(dag, n);
                chain_base := xl_bio_match(dag, st1);
                ok, off := xl_bio_equal_base_index(dag, st_base, chain_base);
                if !sd_is_null(st_base.base) && ok && off >= 0 &&
                   8 * off + cast(s64) mvt_size_in_bits(dag.n_mem_vt[st1]) <= cast(s64) mvt_size_in_bits(mem_vt) {
                    xl_cmb_combine_to_node(c, st1, sd_op(dag, st1, 0));
                    return .{n, 0};
                }
            }
        }
    }

    // If this is an FP_ROUND or TRUNC followed by a store, fold this into a truncating store. We can do this even
    // if this is already a truncstore.
    vo := sd_vopc(dag, value);
    if (vo == ISD.FP_ROUND || vo == ISD.TRUNCATE) && sd_value_has_one_use(dag, value) && unindexed {
        src_vt := sd_vt(dag, sd_op(dag, value.node, 0));
        // canCombineTruncStore(ValVT, MemVT, Alignment, AddrSpace, LegalOnly = LegalOperations)
        a := xl_trunc_store_action_mvt(st, src_vt, mem_vt);
        ok := xl_is_type_legal(st, src_vt) && (a == LA_LEGAL || (!c.legal_operations && a == LA_CUSTOM));
        if ok return sd_get_store_full(dag, chain, sd_op(dag, value.node, 0), ptr, mem_vt, dag.n_mmo[n], true);
    }

    // Always perform this optimization before types are legal. X86 mergeStoresAfterLegalization: !MemVT.isVector()
    if !xl_cmb_opt_none() && (!c.legal_types || !mvt_is_vector(mem_vt)) {
        while true {
            // There can be multiple store sequences on the same chain.
            changed := xl_merge_consecutive_stores(c, n);
            if !changed break;
            // Return N as merge only uses CombineTo and no worklist clean up is necessary.
            if dag.n_opc[n] != ISD.STORE return .{n, 0};
        }
    }

    // (No indexed stores on x86: CombineToPreIndexedLoadStore / CombineToPostIndexedLoadStore never apply.)

    // Turn 'store float 1.0, Ptr' -> 'store int 0x12345678, Ptr'. Only after attempting to merge stores, to avoid
    // changing the types of some subset of stores due to visit order.
    if sd_vopc(dag, sd_op(dag, n, 1)) == ISD.ConstantFP {
        r := xl_replace_store_of_fp_constant(c, n);
        if !sd_is_null(r) return r;
    }
    r := xl_split_merged_val_store(c, n);
    if !sd_is_null(r) return r;
    // (foldToMaskedStore: not ported)
    return xl_reduce_load_op_store_width(c, n);
}

// replaceStoreOfFPConstant
xl_replace_store_of_fp_constant :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag; st := c.st;
    value := sd_op(dag, n, 1);
    if sd_vopc(dag, value) == ISD.TargetConstantFP return SD_NULL;
    if !xl_is_normal_store(dag, n) return SD_NULL;
    chain := sd_op(dag, n, 0); ptr := sd_op(dag, n, 2);
    // NOTE: If the original store is volatile, this transform must not increase the number of stores.
    vt := sd_vt(dag, value);
    bits := xl_const_bits(dag, value);
    if vt == {
      case .f32;
        if (xl_is_type_legal(st, .i32) && !c.legal_operations && xl_mmo_is_simple(dag, n)) || xl_is_operation_legal_or_custom(st, ISD.STORE, .i32) {
            saved := dag.cur_order; dag.cur_order = dag.n_order[value.node];   // SDLoc(CFP)
            tmp := sd_get_constant(dag, bits & 0xFFFF_FFFF, .i32);
            dag.cur_order = saved;
            return sd_get_store(dag, chain, tmp, ptr, dag.n_mmo[n]);
        }
      case .f64;
        if (xl_is_type_legal(st, .i64) && !c.legal_operations && xl_mmo_is_simple(dag, n)) || xl_is_operation_legal_or_custom(st, ISD.STORE, .i64) {
            saved := dag.cur_order; dag.cur_order = dag.n_order[value.node];   // SDLoc(CFP)
            tmp := sd_get_constant(dag, bits, .i64);
            dag.cur_order = saved;
            return sd_get_store(dag, chain, tmp, ptr, dag.n_mmo[n]);
        }
        // (the two-i32-stores form is for targets without legal i64 stores: never x86-64)
    }
    // f16, bf16, f80, f128: we don't do this for these yet.
    return SD_NULL;
}

// splitMergedValStore: store (or (zext lo), (shl (zext hi), half)) -> two half-width stores when the halves mix
// float and int (X86 isMultiStoresCheaperThanBitsMerge)
xl_split_merged_val_store :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag;
    if xl_cmb_opt_none() return SD_NULL;
    // Can't change the number of memory accesses for a volatile store or break atomicity for an atomic one.
    if !xl_mmo_is_simple(dag, n) return SD_NULL;
    val := sd_op(dag, n, 1);
    // Match OR operand.
    if !mvt_is_scalar_integer(sd_vt(dag, val)) || sd_vopc(dag, val) != ISD.OR return SD_NULL;
    // Match SHL operand and get Lower and Higher parts of Val.
    op1 := sd_op(dag, val.node, 0); op2 := sd_op(dag, val.node, 1);
    if sd_vopc(dag, op1) != ISD.SHL {
        op1, op2 = op2, op1;
        if sd_vopc(dag, op1) != ISD.SHL return SD_NULL;
    }
    lo := op2;
    hi := sd_op(dag, op1.node, 0);
    if !sd_value_has_one_use(dag, op1) return SD_NULL;
    // Match shift amount to HalfValBitSize.
    half := mvt_size_in_bits(sd_vt(dag, val)) / 2;
    sh := sd_op(dag, op1.node, 1);
    if sd_vopc(dag, sh) != ISD.Constant || dag.n_aux[sh.node] != cast(u64) half return SD_NULL;
    // Lo and Hi are zero-extended from int with size less equal than 32 to i64.
    ok_part :: (dag: *Sel_Dag, v: SDValue, half: u32) -> bool {
        if sd_vopc(dag, v) != ISD.ZERO_EXTEND || !sd_value_has_one_use(dag, v) return false;
        o := sd_op(dag, v.node, 0);
        return mvt_is_scalar_integer(sd_vt(dag, o)) && mvt_size_in_bits(sd_vt(dag, o)) <= half;
    }
    if !ok_part(dag, lo, half) || !ok_part(dag, hi, half) return SD_NULL;
    // Use the EVT of low and high parts before bitcast as the input of target query.
    lo0 := sd_op(dag, lo.node, 0); hi0 := sd_op(dag, hi.node, 0);
    low_ty := ifx sd_vopc(dag, lo0) == ISD.BITCAST then sd_vt(dag, lo0) else sd_vt(dag, lo);
    high_ty := ifx sd_vopc(dag, hi0) == ISD.BITCAST then sd_vt(dag, hi0) else sd_vt(dag, hi);
    // X86TargetLowering::isMultiStoresCheaperThanBitsMerge: a mixture of float and int values
    if !((mvt_is_floating_point(low_ty) && mvt_is_integer(high_ty)) || (mvt_is_integer(low_ty) && mvt_is_floating_point(high_ty))) return SD_NULL;
    // Start to split store.
    saved := dag.cur_order; dag.cur_order = dag.n_order[n]; defer dag.cur_order = saved;   // SDLoc(ST)
    vt := mvt_get_integer_vt(half);
    lo = sd_get_node(dag, ISD.ZERO_EXTEND, vt, lo0);
    hi = sd_get_node(dag, ISD.ZERO_EXTEND, vt, hi0);
    chain := sd_op(dag, n, 0);
    ptr := sd_op(dag, n, 2);
    base_align := sd_mmo(dag, n).align;
    // Lower value store.
    st0 := sd_get_store(dag, chain, lo, ptr, xl_store_mmo_with_offset(dag, n, 0, cast(u64) half / 8, base_align, true));
    pvt := sd_vt(dag, ptr);
    ptr = sd_get_node(dag, ISD.ADD, pvt, ptr, sd_get_constant(dag, cast(u64) half / 8, pvt));   // getMemBasePlusOffset
    // Higher value store.
    return sd_get_store(dag, st0, hi, ptr, xl_store_mmo_with_offset(dag, n, cast(s64) half / 8, cast(u64) half / 8, base_align, true));
}

// CheckForMaskedLoad: (MaskedBytes, ByteShift), (0, 0) when V is not (and (load Ptr), mask) with a byte-run mask
xl_check_for_masked_load :: (dag: *Sel_Dag, v: SDValue, ptr: SDValue, chain: SDValue) -> u32, u32 {
    // Check for the structure we're looking for.
    if sd_vopc(dag, v) != ISD.AND || sd_vopc(dag, sd_op(dag, v.node, 1)) != ISD.Constant return 0, 0;
    ld := sd_op(dag, v.node, 0);
    if !(sd_vopc(dag, ld) == ISD.LOAD && sd_load_ext_type(dag, ld.node) == ISD.NON_EXTLOAD && sd_indexed_mode(dag, ld.node) == ISD.UNINDEXED) return 0, 0;
    // Check the chain and pointer.
    if sd_op(dag, ld.node, 1) != ptr return 0, 0;   // Not from same pointer.
    // This only handles simple types.
    vt := sd_vt(dag, v);
    if vt != .i16 && vt != .i32 && vt != .i64 return 0, 0;
    bits := mvt_size_in_bits(vt);
    // Check the constant mask. Invert it so that the bits being masked out are 0 and the bits being kept are 1.
    // Use the sign-extended value so that leading bits follow the sign bit.
    cv := dag.n_aux[sd_op(dag, v.node, 1).node];
    if bits < 64 && (cv & ((cast(u64) 1) << (bits - 1))) cv |= ~xl_db_mask(cast(s64) bits);
    not_mask := ~cv;
    lz := cast(u32) xl_count_leading_zeros_u64(not_mask);
    if lz & 7 return 0, 0;   // Must be multiple of a byte.
    tz := cast(u32) xl_count_trailing_zeros_u64(not_mask);
    if tz & 7 return 0, 0;   // Must be multiple of a byte.
    if lz == 64 return 0, 0;   // All zero mask.
    // See if we have a continuous run of bits. If so, we have 0*1+0*
    if cast(u32) xl_count_trailing_zeros_u64(~(not_mask >> tz)) + tz + lz != 64 return 0, 0;
    // Adjust NotMaskLZ down to be from the actual size of the int instead of i64.
    if vt != .i64 && lz != 0 lz -= 64 - bits;
    masked_bytes := (bits - lz - tz) / 8;
    if masked_bytes != 1 && masked_bytes != 2 && masked_bytes != 4 return 0, 0;   // All one mask, or 5-byte mask.
    // Verify that the first bit starts at a multiple of mask so that the access is aligned the same as the access
    // width.
    if tz != 0 && (tz / 8) % masked_bytes != 0 return 0, 0;
    // For narrowing to be valid, the load must be the immediately preceding memory operation before the store.
    if ld.node == chain.node {
        // ok.
    } else if sd_vopc(dag, chain) == ISD.TokenFactor && sd_value_has_one_use(dag, .{ld.node, 1}) {
        // LD has only 1 chain use so they are no indirect dependencies.
        is_op := false;
        for i: 0..cast(s64) sd_nops(dag, chain.node) - 1 if sd_op(dag, chain.node, cast(u32) i).node == ld.node { is_op = true; break; }
        if !is_op return 0, 0;
    } else {
        return 0, 0;
    }
    return masked_bytes, tz / 8;
}
xl_count_leading_zeros_u64 :: (x: u64) -> s64 { if x == 0 return 64; n := 0; v := x; while (v & 0x8000_0000_0000_0000) == 0 { n += 1; v <<= 1; } return n; }
xl_count_trailing_zeros_u64 :: (x: u64) -> s64 { if x == 0 return 64; n := 0; v := x; while (v & 1) == 0 { n += 1; v >>= 1; } return n; }

// ShrinkLoadReplaceStoreWithStore: replace the store with a narrower store of the truncated IVal if IVal provides
// exactly the bytes the masked load replaces
xl_shrink_load_replace_store_with_store :: (c: *Xl_Combiner, num_bytes: u32, byte_shift: u32, ival_in: SDValue, n: u32) -> SDValue {
    dag := c.dag; st := c.st;
    ival := ival_in;
    ibits := mvt_size_in_bits(sd_vt(dag, ival));
    // Check to see if IVal is all zeros in the part being masked in by the 'or' that uses this.
    keep := xl_db_mask(cast(s64) (byte_shift + num_bytes) * 8) & ~xl_db_mask(cast(s64) byte_shift * 8);
    if !sd_masked_value_is_zero(dag, ival, xl_db_mask(cast(s64) ibits) & ~keep) return SD_NULL;
    // It is legal if the new VT is legal or we're still before type legalization; else try a truncating store.
    vt := mvt_get_integer_vt(num_bytes * 8);
    use_trunc_store: bool;
    if !c.legal_types || xl_is_type_legal(st, vt) use_trunc_store = false;   // (DAGCombiner::isTypeLegal)
    else if xl_is_type_legal(st, sd_vt(dag, ival)) && xl_is_trunc_store_legal(st, sd_vt(dag, ival), vt) use_trunc_store = true;
    else return SD_NULL;
    // Can't do this for indexed stores.
    if sd_indexed_mode(dag, n) != ISD.UNINDEXED return SD_NULL;
    // Check that the target doesn't think this is a bad idea (allowsMemoryAccess without IsFast: X86's
    // allowsMisalignedMemoryAccesses accepts every scalar i8/i16/i32 access).
    // Replace the store with a store of IVal shifted by ByteShift and truncated down to NumBytes.
    if byte_shift != 0 {
        saved := dag.cur_order; dag.cur_order = dag.n_order[ival.node];   // SDLoc(IVal)
        ival = sd_get_node(dag, ISD.SRL, sd_vt(dag, ival), ival, sd_get_constant(dag, cast(u64) byte_shift * 8, xl_shift_amount_ty(sd_vt(dag, ival))));
        dag.cur_order = saved;
    }
    // Figure out the offset for the store and the alignment of the access (little endian).
    st_offset := byte_shift;
    ptr := sd_op(dag, n, 2);
    if st_offset != 0 {
        saved := dag.cur_order; dag.cur_order = dag.n_order[ival.node];
        pvt := sd_vt(dag, ptr);
        ptr = sd_get_node(dag, ISD.ADD, pvt, ptr, sd_get_constant(dag, cast(u64) st_offset, pvt));   // getMemBasePlusOffset
        dag.cur_order = saved;
    }
    saved := dag.cur_order; dag.cur_order = dag.n_order[n]; defer dag.cur_order = saved;   // SDLoc(St)
    base_align := sd_mmo(dag, n).align;
    // (getStore/getTruncStore with PointerInfo and BaseAlign only: no flags, no AA info)
    if use_trunc_store
        return sd_get_store_full(dag, sd_op(dag, n, 0), ival, ptr, vt, xl_store_mmo_with_offset(dag, n, cast(s64) st_offset, cast(u64) num_bytes, base_align, false), true);
    // Truncate down to the new size.
    {
        s2 := dag.cur_order; dag.cur_order = dag.n_order[ival.node];
        ival = sd_get_node(dag, ISD.TRUNCATE, vt, ival);
        dag.cur_order = s2;
    }
    return sd_get_store(dag, sd_op(dag, n, 0), ival, ptr, xl_store_mmo_with_offset(dag, n, cast(s64) st_offset, cast(u64) num_bytes, base_align, false));
}

// ReduceLoadOpStoreWidth: narrow load / or,xor,and-with-immediate / store sequences that only touch some bytes
xl_reduce_load_op_store_width :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag; st := c.st;
    if !xl_mmo_is_simple(dag, n) return SD_NULL;
    chain := sd_op(dag, n, 0);
    value := sd_op(dag, n, 1);
    ptr := sd_op(dag, n, 2);
    vt := sd_vt(dag, value);
    if sd_is_trunc_store(dag, n) || mvt_is_vector(vt) return SD_NULL;
    opc := sd_vopc(dag, value);
    if (opc != ISD.OR && opc != ISD.XOR && opc != ISD.AND) || !sd_value_has_one_use(dag, value) return SD_NULL;
    // If this is "store (or X, Y), P" and X is "(and (load P), cst)", where cst is a byte mask indicating a
    // consecutive number of bytes, check to see if Y is known to provide just those bytes. If so, we try to replace
    // the load + replace + store sequence with a single (narrower) store, which makes the load dead.
    if opc == ISD.OR {
        mb, bs := xl_check_for_masked_load(dag, sd_op(dag, value.node, 0), ptr, chain);
        if mb != 0 {
            r := xl_shrink_load_replace_store_with_store(c, mb, bs, sd_op(dag, value.node, 1), n);
            if !sd_is_null(r) return r;
        }
        // Or is commutative, so try swapping X and Y.
        mb, bs = xl_check_for_masked_load(dag, sd_op(dag, value.node, 1), ptr, chain);
        if mb != 0 {
            r := xl_shrink_load_replace_store_with_store(c, mb, bs, sd_op(dag, value.node, 0), n);
            if !sd_is_null(r) return r;
        }
    }
    if sd_vopc(dag, sd_op(dag, value.node, 1)) != ISD.Constant return SD_NULL;
    n0 := sd_op(dag, value.node, 0);
    if !(sd_vopc(dag, n0) == ISD.LOAD && sd_load_ext_type(dag, n0.node) == ISD.NON_EXTLOAD && sd_indexed_mode(dag, n0.node) == ISD.UNINDEXED) ||
       !sd_value_has_one_use(dag, n0) || chain != SDValue.{n0.node, 1}
        return SD_NULL;
    ld := n0.node;
    if sd_op(dag, ld, 1) != ptr return SD_NULL;
    // Find the type NewVT to narrow the load / op / store to.
    n1 := sd_op(dag, value.node, 1);
    bit_width := cast(s64) mvt_size_in_bits(sd_vt(dag, n1));
    if bit_width > 64 return SD_NULL;
    all := xl_db_mask(bit_width);
    imm := dag.n_aux[n1.node] & all;
    if opc == ISD.AND imm = ~imm & all;
    if imm == 0 || imm == all return SD_NULL;
    // Find least/most significant bit that need to be part of the narrowed operation (byte boundaries).
    lsb := xl_count_trailing_zeros_u64(imm) & ~cast(s64) 7;
    msb := ((64 - xl_count_leading_zeros_u64(imm)) - 1) | 7;
    next_pow2 :: (x: s64) -> s64 { p: s64 = 1; while p <= x p <<= 1; return p; }   // NextPowerOf2 (strictly greater)
    new_bw := next_pow2(msb - lsb);
    new_vt := mvt_get_integer_vt(cast(u32) new_bw);
    // The narrowing should be profitable, the load/store operation should be legal (or custom) and the store size
    // should be equal to the NewVT width.
    while new_bw < bit_width &&
          (new_vt == .INVALID_SIMPLE_VALUE_TYPE || cast(s64) mvt_store_size(new_vt) * 8 != new_bw ||
           !xl_is_operation_legal_or_custom(st, opc, new_vt) || !xl_is_narrowing_profitable(vt, new_vt)) {
        new_bw = next_pow2(new_bw);
        new_vt = mvt_get_integer_vt(cast(u32) new_bw);
    }
    if new_bw >= bit_width return SD_NULL;
    // Find how to align the memory accesses: ShAmt bits to skip from the LSB of Imm, PtrOff bytes for the pointer.
    vt_store_size := cast(s64) mvt_store_size(vt) * 8;
    sh_amt: s64 = 0;
    ptr_off: s64 = 0;
    ld_align := xl_mmo_align(sd_mmo(dag, ld));
    common_align :: (a: u64, off: s64) -> u64 { if off == 0 return a; low := cast(u64) (off & -off); return ifx low < a then low else a; }
    // (for (; ShAmt + NewBW <= VTStoreSize; ShAmt += 8): no defer, which would also run on the break)
    while sh_amt + new_bw <= vt_store_size {
        // Make sure the range [ShAmt, ShAmt+NewBW) cover both LSB and MSB.
        if sh_amt > lsb return SD_NULL;
        if sh_amt + new_bw >= msb {
            ptr_off = sh_amt / 8;   // little endian
            // Now check if narrow access is allowed and fast, considering alignments.
            new_align := common_align(ld_align, ptr_off);
            if sd_x86_is_memory_access_fast(st, new_vt, new_align) break;
        }
        sh_amt += 8;
    }
    // If loop above did not find any accepted ShAmt we need to exit here.
    if sh_amt + new_bw > vt_store_size return SD_NULL;
    new_imm := (imm >> cast(u64) sh_amt) & xl_db_mask(new_bw);
    if opc == ISD.AND new_imm = ~new_imm & xl_db_mask(new_bw);
    new_align := common_align(ld_align, ptr_off);
    saved := dag.cur_order; defer dag.cur_order = saved;
    dag.cur_order = dag.n_order[ld];   // SDLoc(LD)
    pvt := sd_vt(dag, ptr);
    new_ptr := ptr;
    if ptr_off != 0 new_ptr = sd_get_node(dag, ISD.ADD, pvt, ptr, sd_get_constant(dag, cast(u64) ptr_off, pvt));   // getMemBasePlusOffset
    dag.cur_order = dag.n_order[n0.node];   // SDLoc(N0)
    new_ld := sd_get_load(dag, new_vt, sd_op(dag, ld, 0), new_ptr, xl_store_mmo_with_offset(dag, ld, ptr_off, mvt_store_size(new_vt), new_align, true));
    dag.cur_order = dag.n_order[value.node];   // SDLoc(Value)
    new_val := sd_get_node(dag, opc, new_vt, new_ld, sd_get_constant(dag, new_imm, new_vt));
    dag.cur_order = dag.n_order[n];   // SDLoc(N)
    new_st := sd_get_store(dag, chain, new_val, new_ptr, xl_store_mmo_with_offset(dag, n, ptr_off, mvt_store_size(new_vt), new_align, false));
    xl_cmb_add(c, new_ptr.node);
    xl_cmb_add(c, new_ld.node);
    xl_cmb_add(c, new_val.node);
    mark := dag.deleted_log.count;
    sd_replace_all_uses_with(dag, .{ld, 1}, .{new_ld.node, 1});
    for k: mark..dag.deleted_log.count - 1 xl_cmb_remove(c, dag.deleted_log[k].n);
    return new_st;
}
