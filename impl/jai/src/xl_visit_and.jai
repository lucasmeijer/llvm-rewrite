// DAGCombiner::visitAND for scalars, with visitANDLike, reduceLoadWidth, BackwardsPropagateMask (SearchForAndLoads,
// isAndLoadExtLoad, isLegalNarrowLdSt for loads), unfoldExtremeBitClearingToShifts, combineShiftAnd1ToBitTest,
// foldAndToUsubsat, foldLogicOfShifts, foldLogicTreeOfShifts, foldMaskedMerge and foldBitwiseOpWithNeg.
// Ported from llvm/lib/CodeGen/SelectionDAG/DAGCombiner.cpp; X86 hooks from llvm/lib/Target/X86/X86ISelLowering.cpp
// (shouldReduceLoadWidth's scalar part, shouldFoldMaskToVariableShiftPair, hasAndNot, hasBitTest,
// isLegalAddImmediate). Scalars of at most 64 bits. Not ported (marked in place): the vector folds, foldAndOrOfSETCC,
// foldLogicOfSetCCs, foldBinOpIntoSelect, combineCarryDiamond, MatchBSwapHWordLow, reduceLoadWidth's truncated !range
// metadata (a narrowed plain load keeps !range only when the width is unchanged).

// X86TargetLowering::hasAndNot
xl_x86_has_and_not :: (dag: *Sel_Dag, st: *X86_Lowering, y: SDValue) -> bool {
    vt := sd_vt(dag, y);
    if !mvt_is_vector(vt) {
        if !st_hasBMI(st) return false;
        // There are only 32-bit and 64-bit forms for 'andn'.
        if vt != .i32 && vt != .i64 return false;
        return sd_vopc(dag, y) != ISD.Constant || sd_is_opaque(dag, y.node);
    }
    if mvt_size_in_bits(vt) < 128 return false;
    if vt == .v4i32 return true;
    return true;   // (SSE2: always on x86-64)
}

// isRound(): a power-of-two number of bits, at least 8
xl_bits_is_round :: (bits: s64) -> bool { return bits >= 8 && (bits & (bits - 1)) == 0; }

// TargetLoweringBase::isLoadLegal(ValVT, MemVT, Alignment, AddrSpace, ExtType, Atomic = false)
xl_is_load_legal :: (st: *X86_Lowering, ext: u32, val_vt: MVT, mem_vt: MVT) -> bool {
    if val_vt == .INVALID_SIMPLE_VALUE_TYPE || mem_vt == .INVALID_SIMPLE_VALUE_TYPE return false;   // (extended)
    return xl_load_ext_action_mvt(st, ext, val_vt, mem_vt) == LA_LEGAL;
}

// X86TargetLowering::shouldReduceLoadWidth (scalar loads: the 256/512-bit multi-use case doesn't apply)
xl_x86_should_reduce_load_width :: (dag: *Sel_Dag, ld: u32) -> bool {
    // "ELF Handling for Thread-Local Storage" specifies that R_X86_64_GOTTPOFF relocation target a movq or addq
    // instruction: don't let the load shrink.
    base := sd_op(dag, ld, 1);
    if sd_vopc(dag, base) == X86ISD.WrapperRIP {
        ga := sd_op(dag, base.node, 0);
        o := sd_vopc(dag, ga);
        if o == ISD.GlobalAddress || o == ISD.TargetGlobalAddress || o == ISD.GlobalTLSAddress || o == ISD.TargetGlobalTLSAddress
            return sd_target_flags(dag, ga.node) != X86II_MO_GOTTPOFF;
    }
    return true;
}

// DAGCombiner::isLegalNarrowLdSt for a load
xl_is_legal_narrow_load :: (c: *Xl_Combiner, ld: u32, ext: u32, mem_vt: MVT, sh_amt: u64) -> bool {
    dag := c.dag;
    // Only allow byte offsets.
    if sh_amt % 8 != 0 return false;
    // Do not generate loads of non-round integer types since these can be expensive (and would be wrong if the type is
    // not byte sized).
    if mem_vt == .INVALID_SIMPLE_VALUE_TYPE || !xl_bits_is_round(cast(s64) mvt_size_in_bits(mem_vt)) return false;
    // Don't change the width of a volatile or atomic loads.
    if !xl_mmo_is_simple(dag, ld) return false;
    ld_mem_vt := dag.n_mem_vt[ld];
    if mvt_is_vector(ld_mem_vt) return false;
    // Verify that we are actually reducing a load width here.
    if mvt_size_in_bits(ld_mem_vt) < mvt_size_in_bits(mem_vt) return false;
    // (Ensure that this isn't going to produce an unsupported memory access: X86 allows misaligned scalar accesses.)
    // It's not possible to generate a constant of extended or untyped type. (pointers are i64)
    // Don't transform one with multiple uses, this would require adding a new load.
    if !sd_value_has_one_use(dag, .{ld, 0}) return false;
    if c.legal_operations && !xl_is_load_legal(c.st, ext, sd_node_vt(dag, ld, 0), mem_vt) return false;
    // For the transform to be legal, the load must produce only two values (the value loaded and the chain).
    if sd_nvals(dag, ld) > 2 return false;
    // If the load that we're shrinking is an extload and we're not just discarding the extension we can't simply
    // shrink the load. Bail.
    if sd_load_ext_type(dag, ld) != ISD.NON_EXTLOAD && cast(u64) mvt_size_in_bits(ld_mem_vt) < cast(u64) mvt_size_in_bits(mem_vt) + sh_amt
        return false;
    if !xl_x86_should_reduce_load_width(dag, ld) return false;
    return true;
}

// the low set bits of a mask constant: (true, count) when m is 0..01..1 (APInt::isMask)
xl_and_is_mask :: (m: u64) -> bool, s64 {
    if m == 0 || (m & (m + 1)) != 0 return false, 0;
    return true, xl_db_ctz(~m, 64);
}
// APInt::isShiftedMask(Offset, Len)
xl_and_is_shifted_mask :: (m: u64) -> bool, s64, s64 {
    if m == 0 return false, 0, 0;
    off := xl_db_ctz(m, 64);
    ok, len := xl_and_is_mask(m >> cast(u64) off);
    return ok, off, len;
}

// DAGCombiner::isAndLoadExtLoad
xl_is_and_load_ext_load :: (c: *Xl_Combiner, and_c: u64, ld: u32, load_result_ty: MVT) -> bool, MVT {
    dag := c.dag; st := c.st;
    okm, active := xl_and_is_mask(and_c);
    if !okm return false, .INVALID_SIMPLE_VALUE_TYPE;
    ext_vt := mvt_get_integer_vt(cast(u32) active);
    loaded_vt := dag.n_mem_vt[ld];
    if ext_vt != .INVALID_SIMPLE_VALUE_TYPE && ext_vt == loaded_vt &&
       (!c.legal_operations || xl_is_load_legal(st, ISD.ZEXTLOAD, load_result_ty, ext_vt))
        // ZEXTLOAD will match without needing to change the size of the value being loaded.
        return true, ext_vt;
    // Do not change the width of a volatile or atomic loads.
    if !xl_mmo_is_simple(dag, ld) return false, ext_vt;
    // Do not generate loads of non-round integer types since these can be expensive (and would be wrong if the type is
    // not byte sized).
    if ext_vt == .INVALID_SIMPLE_VALUE_TYPE || mvt_is_vector(loaded_vt) || mvt_size_in_bits(loaded_vt) <= mvt_size_in_bits(ext_vt) ||
       !xl_bits_is_round(active) return false, ext_vt;
    if c.legal_operations && !xl_is_load_legal(st, ISD.ZEXTLOAD, load_result_ty, ext_vt) return false, ext_vt;
    if !xl_x86_should_reduce_load_width(dag, ld) return false, ext_vt;
    return true, ext_vt;
}

// DAGCombiner::reduceLoadWidth (N is an AND, SRL, SRA, SIGN_EXTEND_INREG or TRUNCATE-like node)
xl_reduce_load_width :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag; st := c.st;
    opc := sd_opc(dag, n);
    ext_type: u32 = ISD.NON_EXTLOAD;
    n0 := sd_op(dag, n, 0);
    vt := sd_node_vt(dag, n, 0);
    ext_vt := vt;
    // This transformation isn't valid for vector loads.
    if mvt_is_vector(vt) || mvt_size_in_bits(vt) > 64 return SD_NULL;
    // ShAmt: the narrowed load skips the ShAmt least significant bits. ShiftedOffset: the low bits are masked away by an
    // AND rather than a right shift; the narrowed load is shifted left by it.
    sh_amt: u64 = 0;
    shifted_offset: u64 = 0;
    if opc == ISD.SIGN_EXTEND_INREG {
        ext_type = ISD.SEXTLOAD;
        ext_vt = xl_db_vt_operand(dag, sd_op(dag, n, 1));
    } else if opc == ISD.SRL || opc == ISD.SRA {
        // Only handle shift with constant shift amount, and the shiftee must be a load.
        n1 := sd_op(dag, n, 1);
        if sd_vopc(dag, n1) != ISD.Constant || sd_vopc(dag, n0) != ISD.LOAD || n0.res != 0 return SD_NULL;
        ln := n0.node;
        // If the shift amount is larger than the memory type then we're not accessing any of the loaded bytes.
        sh_amt = dag.n_aux[n1.node];
        memory_width := cast(u64) mvt_size_in_bits(mvt_scalar_type(dag.n_mem_vt[ln]));
        if memory_width <= sh_amt || dag.n_aux2[n1.node] != 0 return SD_NULL;
        // Attempt to fold away the SRL by using ZEXTLOAD and SRA by using SEXTLOAD.
        ext_type = ifx opc == ISD.SRL then cast(u32) ISD.ZEXTLOAD else ISD.SEXTLOAD;
        ext_vt = mvt_get_integer_vt(cast(u32) (memory_width - sh_amt));
        lext := sd_load_ext_type(dag, ln);
        if (lext == ISD.SEXTLOAD || lext == ISD.ZEXTLOAD) && lext != ext_type return SD_NULL;
    } else if opc == ISD.AND {
        // An AND with a constant mask is the same as a truncate + zero-extend.
        and_c := sd_op(dag, n, 1);
        if sd_vopc(dag, and_c) != ISD.Constant return SD_NULL;
        mask := dag.n_aux[and_c.node] & kb_mask(cast(u32) mvt_size_in_bits(vt));
        active: s64;
        okm, act := xl_and_is_mask(mask);
        if okm active = act;
        else {
            oks, off, len := xl_and_is_shifted_mask(mask);
            if !oks return SD_NULL;
            sh_amt = cast(u64) off; active = len; shifted_offset = sh_amt;
        }
        ext_type = ISD.ZEXTLOAD;
        ext_vt = mvt_get_integer_vt(cast(u32) active);
    }
    // In case Opc==SRL we've already prepared ExtVT/ExtType/ShAmt based on doing a right shift. Here we redo some of
    // those checks, to possibly adjust the ExtVT even further based on "a masking AND".
    if opc == ISD.SRL || sd_vopc(dag, n0) == ISD.SRL {
        srl := ifx opc == ISD.SRL then SDValue.{n, 0} else n0;
        // Bail out when the SRL has more than one use.
        if !sd_value_has_one_use(dag, srl) return SD_NULL;
        // Only handle shift with constant shift amount, and the shiftee must be a load.
        s0 := sd_op(dag, srl.node, 0); s1 := sd_op(dag, srl.node, 1);
        if sd_vopc(dag, s1) != ISD.Constant || sd_vopc(dag, s0) != ISD.LOAD || s0.res != 0 || dag.n_aux2[s1.node] != 0 return SD_NULL;
        ln := s0.node;
        // If the shift amount is larger than the input type then we're not accessing any of the loaded bytes.
        sh_amt = dag.n_aux[s1.node];
        memory_width := cast(u64) mvt_size_in_bits(dag.n_mem_vt[ln]);
        if sh_amt >= memory_width return SD_NULL;
        // Because a SRL must be assumed to *need* to zero-extend the high bits (as opposed to anyext the high bits), we
        // can't combine the zextload lowering of SRL and an sextload.
        if sd_load_ext_type(dag, ln) == ISD.SEXTLOAD return SD_NULL;
        // Avoid reading outside the memory accessed by the original load: narrow the load even further.
        if ext_vt == .INVALID_SIMPLE_VALUE_TYPE || cast(u64) mvt_size_in_bits(ext_vt) > memory_width - sh_amt {
            // Don't replace sextload by zextload.
            if ext_type == ISD.SEXTLOAD return SD_NULL;
            ext_type = ISD.ZEXTLOAD;
            ext_vt = mvt_get_integer_vt(cast(u32) (memory_width - sh_amt));
        }
        // If the SRL is only used by a masking AND, we may be able to adjust the ExtVT to make the AND redundant.
        users := sd_users(dag, srl.node);
        mask_n := ifx users.count > 0 then users[0] else SD_NULL_NODE;
        if mask_n != SD_NULL_NODE && sd_opc(dag, mask_n) == ISD.AND && sd_vopc(dag, sd_op(dag, mask_n, 1)) == ISD.Constant && ext_vt != .INVALID_SIMPLE_VALUE_TYPE {
            shift_mask := dag.n_aux[sd_op(dag, mask_n, 1).node] & kb_mask(cast(u32) mvt_size_in_bits(sd_node_vt(dag, mask_n, 0)));
            srl_vt := sd_vt(dag, srl);
            okm, ones := xl_and_is_mask(shift_mask);
            if okm {
                masked_vt := mvt_get_integer_vt(cast(u32) ones);
                // If the mask is smaller, recompute the type.
                if mvt_size_in_bits(ext_vt) > cast(u32) ones && xl_is_load_legal(st, ext_type, srl_vt, masked_vt) ext_vt = masked_vt;
            } else if ext_type == ISD.ZEXTLOAD {
                oks, off, len := xl_and_is_shifted_mask(shift_mask);
                if oks && cast(u64) off + sh_amt < cast(u64) mvt_size_in_bits(vt) {
                    masked_vt := mvt_get_integer_vt(cast(u32) len);
                    // If the mask is shifted we can use a narrower load and a shl to insert the trailing zeros.
                    if off + len <= cast(s64) mvt_size_in_bits(ext_vt) && xl_is_load_legal(st, ext_type, srl_vt, masked_vt) {
                        ext_vt = masked_vt;
                        sh_amt = cast(u64) off + sh_amt;
                        shifted_offset = cast(u64) off;
                    }
                }
            }
        }
        n0 = s0;
    }
    // If the load is shifted left (and the result isn't shifted back right), we can fold a truncate through the shift:
    //   (truncate (shl (load x), c))) -> (shl (narrow load x), c)
    sh_left_amt: u64 = 0;
    if sh_amt == 0 && sd_vopc(dag, n0) == ISD.SHL && sd_value_has_one_use(dag, n0) && ext_vt == vt &&
       xl_is_narrowing_profitable(sd_vt(dag, n0), vt) {
        n01 := sd_op(dag, n0.node, 1);
        if sd_vopc(dag, n01) == ISD.Constant {
            sh_left_amt = dag.n_aux[n01.node];
            n0 = sd_op(dag, n0.node, 0);
        }
    }
    // Look through a freeze if present between the operation and the load.
    freeze_node := SD_NULL;
    if sd_vopc(dag, n0) == ISD.FREEZE { freeze_node = n0; n0 = sd_op(dag, n0.node, 0); }
    // If we haven't found a load, we can't narrow it.
    if sd_vopc(dag, n0) != ISD.LOAD || n0.res != 0 return SD_NULL;
    ln0 := n0.node;
    // Reducing the width of a volatile load is illegal.
    if ext_vt == .INVALID_SIMPLE_VALUE_TYPE || !xl_mmo_is_simple(dag, ln0) || !xl_is_legal_narrow_load(c, ln0, ext_type, ext_vt, sh_amt)
        return SD_NULL;
    // Bail early when looking through a multi-use freeze, since other users of the freeze can depend on the full load
    // value. But its still safe to change the extension type from anyext to zext.
    if !sd_is_null(freeze_node) && !sd_value_has_one_use(dag, freeze_node) &&
       (mvt_size_in_bits(dag.n_mem_vt[ln0]) > mvt_size_in_bits(ext_vt) || ext_type != ISD.ZEXTLOAD ||
        (sd_load_ext_type(dag, ln0) != ISD.EXTLOAD && sd_load_ext_type(dag, ln0) != ISD.ZEXTLOAD)) return SD_NULL;
    // We need to adjust the pointer to the load by ShAmt bits in order to load the correct bytes (little endian).
    ptr_off := sh_amt / 8;
    saved := dag.cur_order; dag.cur_order = dag.n_order[ln0];   // SDLoc(LN0)
    base := sd_op(dag, ln0, 1);
    pvt := sd_vt(dag, base);
    // The original load itself didn't wrap, so an offset within it doesn't.
    new_ptr := base;
    if ptr_off != 0 new_ptr = sd_get_node_flags(dag, ISD.ADD, pvt, .[base, sd_get_constant(dag, ptr_off, pvt)], SDF_NUW);
    xl_cmb_add(c, new_ptr.node);
    m := sd_mmo(dag, ln0).*;
    m.offset += cast(s64) ptr_off;
    m.ranges = NONE;
    load: SDValue;
    if ext_type == ISD.NON_EXTLOAD {
        m.size = mvt_store_size(vt);
        // (a narrowed load gets its !range truncated: not ported; the same width keeps it)
        if sh_amt == 0 && sd_mmo(dag, ln0).ranges != NONE && mvt_size_in_bits(dag.n_mem_vt[ln0]) == mvt_size_in_bits(vt) m.ranges = sd_mmo(dag, ln0).ranges;
        load = sd_get_load(dag, vt, sd_op(dag, ln0, 0), new_ptr, sd_new_mmo(dag, m));
    } else {
        m.size = mvt_store_size(ext_vt);
        load = sd_get_ext_load(dag, ext_type, vt, sd_op(dag, ln0, 0), new_ptr, ext_vt, sd_new_mmo(dag, m));
    }
    // Replace the old load's chain with the new load's chain.
    mark := dag.deleted_log.count;
    sd_replace_all_uses_with(dag, .{ln0, 1}, .{load.node, 1});
    // Replace old load value for multi-use freeze so all users benefit.
    if !sd_is_null(freeze_node) && !sd_value_has_one_use(dag, freeze_node) sd_replace_all_uses_with(dag, .{ln0, 0}, load);
    for k: mark..dag.deleted_log.count - 1 xl_cmb_remove(c, dag.deleted_log[k].n);
    // If we looked through a freeze, rewrap the narrowed result and add an Assert node.
    result := load;
    if !sd_is_null(freeze_node) {
        result = sd_get_node(dag, ISD.FREEZE, vt, result);
        if ext_type == ISD.ZEXTLOAD      result = sd_get_node(dag, ISD.AssertZext, vt, result, sd_get_value_type(dag, ext_vt));
        else if ext_type == ISD.SEXTLOAD result = sd_get_node(dag, ISD.AssertSext, vt, result, sd_get_value_type(dag, ext_vt));
    }
    // Shift the result left, if we've swallowed a left shift.
    if sh_left_amt != 0 {
        if sh_left_amt >= cast(u64) mvt_size_in_bits(vt) result = sd_get_constant(dag, 0, vt);
        else result = sd_get_node(dag, ISD.SHL, vt, result, sd_get_constant(dag, sh_left_amt, xl_shift_amount_ty(vt)));
    }
    if shifted_offset != 0 {
        // We're using a shifted mask, so the load now has an offset: shl the loaded data into the correct position.
        shift_c := sd_get_constant(dag, shifted_offset, vt);
        result = sd_get_node(dag, ISD.SHL, vt, result, shift_c);
        mark2 := dag.deleted_log.count;
        sd_replace_all_uses_with(dag, .{n, 0}, result);
        for k: mark2..dag.deleted_log.count - 1 xl_cmb_remove(c, dag.deleted_log[k].n);
    }
    dag.cur_order = saved;
    // Return the new loaded value.
    return result;
}

// DAGCombiner::SearchForAndLoads
xl_search_for_and_loads :: (c: *Xl_Combiner, n: u32, loads: *[..] u32, nodes_with_consts: *[..] u32, mask: u64, node_to_mask: *u32) -> bool {
    dag := c.dag;
    // Recursively search for the operands, looking for loads which can be narrowed.
    for i: 0..cast(s64) sd_nops(dag, n) - 1 {
        op := sd_op(dag, n, cast(u32) i);
        if mvt_is_vector(sd_vt(dag, op)) return false;
        // Some constants may need fixing up later if they are too large.
        if sd_vopc(dag, op) == ISD.Constant {
            cv := dag.n_aux[op.node];
            if (cv & ~mask) != 0 || dag.n_aux2[op.node] != 0 {
                found := false;
                for nodes_with_consts.* if it == n found = true;
                if !found array_add(nodes_with_consts, n);
            }
            continue;
        }
        if !sd_value_has_one_use(dag, op) return false;
        o := sd_vopc(dag, op);
        handled := false;
        if o == {
          case ISD.LOAD;
            ld := op.node;
            ok, ext_vt := xl_is_and_load_ext_load(c, mask, ld, sd_node_vt(dag, ld, 0));
            if ok && xl_is_legal_narrow_load(c, ld, ISD.ZEXTLOAD, ext_vt, 0) {
                // ZEXTLOAD is already small enough.
                if sd_load_ext_type(dag, ld) == ISD.ZEXTLOAD && mvt_size_in_bits(ext_vt) >= mvt_size_in_bits(dag.n_mem_vt[ld]) continue;
                // Use LE to convert equal sized loads to zext.
                if mvt_size_in_bits(ext_vt) <= mvt_size_in_bits(dag.n_mem_vt[ld]) array_add(loads, ld);
                continue;
            }
            return false;
          case ISD.ZERO_EXTEND; #through;
          case ISD.AssertZext;
            _, active := xl_and_is_mask(mask);
            evt_bits := ifx o == ISD.AssertZext then mvt_size_in_bits(xl_db_vt_operand(dag, sd_op(dag, op.node, 1)))
                        else mvt_size_in_bits(sd_vt(dag, sd_op(dag, op.node, 0)));
            // We can accept extending nodes if the mask is wider or an equal width to the original type.
            if active >= cast(s64) evt_bits continue;
          case ISD.OR; #through; case ISD.XOR; #through; case ISD.AND;
            if !xl_search_for_and_loads(c, op.node, loads, nodes_with_consts, mask, node_to_mask) return false;
            continue;
        }
        // Allow one node which will masked along with any loads found.
        if node_to_mask.* != SD_NULL_NODE return false;
        // Also ensure that the node to be masked only produces one data result.
        node_to_mask.* = op.node;
        nv := cast(s64) sd_nvals(dag, op.node);
        if nv > 1 {
            has_value := false;
            for k: 0..nv - 1 {
                kvt := sd_node_vt(dag, op.node, cast(u32) k);
                if kvt != .Glue && kvt != .Other {
                    if has_value { node_to_mask.* = SD_NULL_NODE; return false; }
                    has_value = true;
                }
            }
        }
    }
    return true;
}

// DAGCombiner::BackwardsPropagateMask
xl_backwards_propagate_mask :: (c: *Xl_Combiner, n: u32) -> bool {
    dag := c.dag;
    mask_op := sd_op(dag, n, 1);
    if sd_vopc(dag, mask_op) != ISD.Constant || dag.n_aux2[mask_op.node] != 0 return false;
    vt := sd_node_vt(dag, n, 0);
    if mvt_is_vector(vt) || mvt_size_in_bits(vt) > 64 return false;
    mask := dag.n_aux[mask_op.node] & kb_mask(cast(u32) mvt_size_in_bits(vt));
    okm, _ := xl_and_is_mask(mask);
    if !okm return false;
    // No need to do anything if the and directly uses a load.
    if sd_vopc(dag, sd_op(dag, n, 0)) == ISD.LOAD return false;
    loads: [..] u32; loads.allocator = temp;
    nodes_with_consts: [..] u32; nodes_with_consts.allocator = temp;
    fixup: u32 = SD_NULL_NODE;
    if !xl_search_for_and_loads(c, n, *loads, *nodes_with_consts, mask, *fixup) return false;
    if loads.count == 0 return false;
    mark := dag.deleted_log.count;
    // If it exists, fixup the single node we allow in the tree that needs masking.
    if fixup != SD_NULL_NODE {
        saved := dag.cur_order; dag.cur_order = dag.n_order[fixup];
        fvt := sd_node_vt(dag, fixup, 0);
        and := sd_get_node(dag, ISD.AND, fvt, .{fixup, 0}, mask_op);
        dag.cur_order = saved;
        sd_replace_all_uses_with(dag, .{fixup, 0}, and);
        if sd_vopc(dag, and) == ISD.AND sd_update_node_operands(dag, and.node, .[.{fixup, 0}, mask_op]);
    }
    // Narrow any constants that need it.
    for logic_n: nodes_with_consts {
        op0 := sd_op(dag, logic_n, 0); op1 := sd_op(dag, logic_n, 1);
        // We only need to fix AND if both inputs are constants. And we only need to fix one of the constants.
        is_c0 := sd_vopc(dag, op0) == ISD.Constant; is_c1 := sd_vopc(dag, op1) == ISD.Constant;
        if sd_opc(dag, logic_n) == ISD.AND && (!is_c0 || !is_c1) continue;
        if is_c0 && sd_opc(dag, logic_n) != ISD.AND {
            saved := dag.cur_order; dag.cur_order = dag.n_order[op0.node];
            op0 = sd_get_node(dag, ISD.AND, sd_vt(dag, op0), op0, mask_op);
            dag.cur_order = saved;
        }
        if is_c1 {
            saved := dag.cur_order; dag.cur_order = dag.n_order[op1.node];
            op1 = sd_get_node(dag, ISD.AND, sd_vt(dag, op1), op1, mask_op);
            dag.cur_order = saved;
        }
        if sd_vopc(dag, op0) == ISD.Constant && sd_vopc(dag, op1) != ISD.Constant { t := op0; op0 = op1; op1 = t; }
        sd_update_node_operands(dag, logic_n, .[op0, op1]);
    }
    // Create narrow loads.
    for ld: loads {
        saved := dag.cur_order; dag.cur_order = dag.n_order[ld];
        lvt := sd_node_vt(dag, ld, 0);
        and := sd_get_node(dag, ISD.AND, lvt, .{ld, 0}, mask_op);
        dag.cur_order = saved;
        sd_replace_all_uses_with(dag, .{ld, 0}, and);
        if sd_vopc(dag, and) == ISD.AND and = .{sd_update_node_operands(dag, and.node, .[.{ld, 0}, mask_op]), 0};
        new_load := xl_reduce_load_width(c, and.node);
        assert(!sd_is_null(new_load), "Shouldn't be masking the load if it can't be narrowed");
        xl_cmb_combine_to2(c, ld, new_load, .{new_load.node, 1});
    }
    // DAG.ReplaceAllUsesWith(N, N->getOperand(0).getNode())
    sd_rauw_node(dag, n, sd_op(dag, n, 0).node);
    for k: mark..dag.deleted_log.count - 1 xl_cmb_remove(c, dag.deleted_log[k].n);
    return true;
}

// visitANDLike (scalars; foldLogicOfSetCCs: not ported)
xl_visit_and_like :: (c: *Xl_Combiner, n0_in: SDValue, n1_in: SDValue, n: u32) -> SDValue {
    dag := c.dag;
    n0 := n0_in; n1 := n1_in;
    vt := sd_vt(dag, n1);
    // fold (and x, undef) -> 0
    if sd_is_undef(dag, n0) || sd_is_undef(dag, n1) return sd_get_constant(dag, 0, vt);
    // (foldLogicOfSetCCs: not ported)
    // Canonicalize: and(x, add) -> and(add, x)
    if sd_vopc(dag, n1) == ISD.ADD { t := n0; n0 = n1; n1 = t; }
    if sd_vopc(dag, n0) == ISD.ADD && sd_vopc(dag, n1) == ISD.SRL && mvt_is_scalar_integer(vt) && mvt_size_in_bits(vt) <= 64 &&
       sd_has_one_use(dag, n0.node) {
        addi := sd_op(dag, n0.node, 1); srli := sd_op(dag, n1.node, 1);
        if sd_vopc(dag, addi) == ISD.Constant && sd_vopc(dag, srli) == ISD.Constant {
            // Look for (and (add x, c1), (lshr y, c2)). If C1 wasn't a legal immediate for an add, but it is legal if its
            // top c2 bits are set, transform the ADD so the immediate doesn't need to be materialized in a register.
            bits := cast(u32) mvt_size_in_bits(vt);
            addc := kb_sext_val(dag.n_aux[addi.node], bits);
            srlc := dag.n_aux[srli.node];
            legal_add_imm :: (v: s64) -> bool { return v >= -0x8000_0000 && v <= 0x7FFF_FFFF; }
            if srlc < cast(u64) bits && !legal_add_imm(addc) {
                mask := kb_mask(bits) & ~(kb_mask(bits) >> srlc);
                if sd_masked_value_is_zero(dag, addi, mask) {
                    addc2 := kb_sext_val(((cast(u64) addc) | mask) & kb_mask(bits), bits);
                    if legal_add_imm(addc2) {
                        saved := dag.cur_order; dag.cur_order = dag.n_order[n0.node];
                        new_add := sd_get_node(dag, ISD.ADD, vt, sd_op(dag, n0.node, 0), sd_get_constant(dag, (cast(u64) addc2) & kb_mask(bits), vt));
                        dag.cur_order = saved;
                        xl_cmb_combine_to1(c, n0.node, new_add);
                        // Return N so it doesn't get rechecked!
                        return .{n, 0};
                    }
                }
            }
        }
    }
    return SD_NULL;
}

// unfoldExtremeBitClearingToShifts: x & (-1 'logical shift' y) -> (x 'opposite logical shift' y) 'logical shift' y
xl_unfold_extreme_bit_clearing_to_shifts :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag;
    n0 := sd_op(dag, n, 0); n1 := sd_op(dag, n, 1);
    // Do we actually prefer shifts over mask? (X86 shouldFoldMaskToVariableShiftPair: scalars of at most 64 bits)
    if mvt_is_vector(sd_vt(dag, n0)) || mvt_size_in_bits(sd_vt(dag, n0)) > 64 return SD_NULL;
    match_mask :: (dag: *Sel_Dag, m: SDValue) -> bool, u32, u32, SDValue {
        if !sd_value_has_one_use(dag, m) return false, 0, 0, SD_NULL;
        outer := sd_vopc(dag, m);
        inner: u32;
        if outer == ISD.SHL inner = ISD.SRL;
        else if outer == ISD.SRL inner = ISD.SHL;
        else return false, 0, 0, SD_NULL;
        if !xl_is_all_ones_constant(dag, sd_op(dag, m.node, 0)) return false, 0, 0, SD_NULL;
        return true, outer, inner, sd_op(dag, m.node, 1);
    }
    x: SDValue;
    ok, outer, inner, y := match_mask(dag, n1);
    if ok x = n0;
    else {
        ok, outer, inner, y = match_mask(dag, n0);
        if !ok return SD_NULL;
        x = n1;
    }
    vt := sd_node_vt(dag, n, 0);
    t0 := sd_get_node(dag, inner, vt, x, y);
    return sd_get_node(dag, outer, vt, t0, y);
}

// combineShiftAnd1ToBitTest: and (not (srl X, C)), 1 --> (and X, 1<<C) == 0; and (srl (not X), C)), 1 --> same
xl_combine_shift_and1_to_bit_test :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag; st := c.st;
    // Look through an optional extension.
    and0 := sd_op(dag, n, 0); and1 := sd_op(dag, n, 1);
    if sd_vopc(dag, and0) == ISD.ANY_EXTEND && sd_value_has_one_use(dag, and0) and0 = sd_op(dag, and0.node, 0);
    if !xl_is_one_constant(dag, and1) || !sd_value_has_one_use(dag, and0) return SD_NULL;
    src := and0;
    // Attempt to find a 'not' op.
    found_not := false;
    if xl_db_is_bitwise_not(dag, src) {
        found_not = true;
        src = sd_op(dag, src.node, 0);
        // Look though an optional truncation.
        if sd_vopc(dag, src) == ISD.TRUNCATE && sd_value_has_one_use(dag, src) src = sd_op(dag, src.node, 0);
    }
    // Match a shift-right by constant.
    if sd_vopc(dag, src) != ISD.SRL || !sd_value_has_one_use(dag, src) return SD_NULL;
    // This is probably not worthwhile without a supported type.
    src_vt := sd_vt(dag, src);
    if !xl_is_type_legal(st, src_vt) || mvt_is_vector(src_vt) return SD_NULL;
    // We might have looked through casts that make this transform invalid.
    bits := cast(u64) mvt_size_in_bits(src_vt);
    shift_amt := sd_op(dag, src.node, 1);
    if sd_vopc(dag, shift_amt) != ISD.Constant || dag.n_aux2[shift_amt.node] != 0 || dag.n_aux[shift_amt.node] >= bits return SD_NULL;
    // Set source to shift source.
    src = sd_op(dag, src.node, 0);
    // Try again to find a 'not' op.
    if !found_not {
        if !xl_db_is_bitwise_not(dag, src) return SD_NULL;
        src = sd_op(dag, src.node, 0);
    }
    // (X86 hasBitTest: scalar integers)
    if !mvt_is_scalar_integer(sd_vt(dag, src)) return SD_NULL;
    x := sd_get_zext_or_trunc(dag, src, src_vt);
    ccvt := xl_setcc_result_type(st, src_vt);
    mask := sd_get_constant(dag, (cast(u64) 1) << dag.n_aux[shift_amt.node], src_vt);
    new_and := sd_get_node(dag, ISD.AND, src_vt, x, mask);
    zero := sd_get_constant(dag, 0, src_vt);
    setcc := sd_get_setcc(dag, ccvt, new_and, zero, ISD.SETEQ);
    return sd_get_zext_or_trunc(dag, setcc, sd_node_vt(dag, n, 0));
}

// foldAndToUsubsat: (X ^ SignMask) & (X s>> BW-1) --> usubsat X, SignMask (also with add)
xl_fold_and_to_usubsat :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag;
    vt := sd_node_vt(dag, n, 0);
    bits := cast(u32) mvt_size_in_bits(vt);
    sign := (cast(u64) 1) << cast(u64) (bits - 1);
    match_x :: (dag: *Sel_Dag, a: SDValue, b: SDValue, sign: u64, bits: u32) -> SDValue {
        oa := sd_vopc(dag, a);
        if (oa != ISD.XOR && oa != ISD.ADD) || !sd_value_has_one_use(dag, a) return SD_NULL;
        if sd_vopc(dag, b) != ISD.SRA || !sd_value_has_one_use(dag, b) return SD_NULL;
        // (m_Xor / m_Add are commutative)
        x := SD_NULL;
        for k: 0..1 {
            cst := sd_op(dag, a.node, cast(u32) (1 - k));
            if sd_vopc(dag, cst) == ISD.Constant && (dag.n_aux[cst.node] & kb_mask(bits)) == sign { x = sd_op(dag, a.node, cast(u32) k); break; }
        }
        if sd_is_null(x) || sd_op(dag, b.node, 0) != x return SD_NULL;
        sh := sd_op(dag, b.node, 1);
        if sd_vopc(dag, sh) != ISD.Constant || dag.n_aux[sh.node] != cast(u64) (bits - 1) return SD_NULL;
        return x;
    }
    // (m_And is commutative)
    x := match_x(dag, sd_op(dag, n, 0), sd_op(dag, n, 1), sign, bits);
    if sd_is_null(x) x = match_x(dag, sd_op(dag, n, 1), sd_op(dag, n, 0), sign, bits);
    if sd_is_null(x) return SD_NULL;
    return sd_get_node(dag, ISD.USUBSAT, vt, x, sd_get_constant(dag, sign, vt));
}

// foldLogicOfShifts: LOGIC (LOGIC (SH X0, Y), Z), (SH X1, Y) --> LOGIC (SH (LOGIC X0, X1), Y), Z
xl_fold_logic_of_shifts :: (dag: *Sel_Dag, n: u32, logic_op: SDValue, shift_op: SDValue) -> SDValue {
    lopc := sd_opc(dag, n);
    if !sd_value_has_one_use(dag, logic_op) || !sd_value_has_one_use(dag, shift_op) return SD_NULL;
    // Match another bitwise logic op and a shift.
    sopc := sd_vopc(dag, shift_op);
    if sd_vopc(dag, logic_op) != lopc || !(sopc == ISD.SHL || sopc == ISD.SRL || sopc == ISD.SRA) return SD_NULL;
    // Match another shift op inside the first logic operand. Handle both commuted possibilities.
    x1 := sd_op(dag, shift_op.node, 0);
    y := sd_op(dag, shift_op.node, 1);
    x0, z: SDValue;
    l0 := sd_op(dag, logic_op.node, 0); l1 := sd_op(dag, logic_op.node, 1);
    if sd_vopc(dag, l0) == sopc && sd_op(dag, l0.node, 1) == y { x0 = sd_op(dag, l0.node, 0); z = l1; }
    else if sd_vopc(dag, l1) == sopc && sd_op(dag, l1.node, 1) == y { x0 = sd_op(dag, l1.node, 0); z = l0; }
    else return SD_NULL;
    vt := sd_node_vt(dag, n, 0);
    logic_x := sd_get_node(dag, lopc, vt, x0, x1);
    new_shift := sd_get_node(dag, sopc, vt, logic_x, y);
    return sd_get_node(dag, lopc, vt, new_shift, z);
}

// foldLogicTreeOfShifts: LOGIC (LOGIC (SH X0, Y), Z), (LOGIC (SH X1, Y), W) --> LOGIC (SH (LOGIC X0, X1), Y), (LOGIC Z, W)
xl_fold_logic_tree_of_shifts :: (dag: *Sel_Dag, n: u32, left: SDValue, right: SDValue) -> SDValue {
    lopc := sd_opc(dag, n);
    if sd_vopc(dag, left) != lopc || sd_vopc(dag, right) != lopc return SD_NULL;
    if !sd_value_has_one_use(dag, left) || !sd_value_has_one_use(dag, right) return SD_NULL;
    r0 := sd_op(dag, right.node, 0); r1 := sd_op(dag, right.node, 1);
    w: SDValue;
    combined := xl_fold_logic_of_shifts(dag, n, left, r0);
    if !sd_is_null(combined) w = r1;
    else {
        combined = xl_fold_logic_of_shifts(dag, n, left, r1);
        if sd_is_null(combined) return SD_NULL;
        w = r0;
    }
    return sd_get_node(dag, lopc, sd_node_vt(dag, n, 0), combined, w);
}

// foldMaskedMerge: (m & x) | (~m & y) and (~m | x) & (m | y) --> ((x ^ y) & m) ^ y, without and-not
xl_fold_masked_merge :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag;
    // If the target supports and-not, don't fold this.
    if xl_x86_has_and_not(dag, c.st, .{n, 0}) return SD_NULL;
    opc := sd_opc(dag, n);
    inner_opc: u32 = ifx opc == ISD.OR then cast(u32) ISD.AND else ISD.OR;
    // OR:  m_Or(m_OneUse(m_And(m_OneUse(m_Not(M)), Y)), m_OneUse(m_And(m_Deferred(M), X)))
    // AND: m_And(m_OneUse(m_Or(m_OneUse(m_Not(M)), X)), m_OneUse(m_Or(m_Deferred(M), Y)))
    // (all binary matchers are commutative)
    for k: 0..1 {
        a := sd_op(dag, n, cast(u32) k); b := sd_op(dag, n, cast(u32) (1 - k));
        if sd_vopc(dag, a) != inner_opc || !sd_value_has_one_use(dag, a) || sd_vopc(dag, b) != inner_opc || !sd_value_has_one_use(dag, b) continue;
        for ka: 0..1 {
            not_m := sd_op(dag, a.node, cast(u32) ka);
            other_a := sd_op(dag, a.node, cast(u32) (1 - ka));
            if !sd_value_has_one_use(dag, not_m) || !xl_db_is_bitwise_not(dag, not_m) continue;
            m := sd_op(dag, not_m.node, 0);
            for kb: 0..1 {
                if sd_op(dag, b.node, cast(u32) kb) != m continue;
                other_b := sd_op(dag, b.node, cast(u32) (1 - kb));
                x, y: SDValue;
                if opc == ISD.OR { y = other_a; x = other_b; } else { x = other_a; y = other_b; }
                vt := sd_vt(dag, m);
                xor := sd_get_node(dag, ISD.XOR, vt, x, y);
                and := sd_get_node(dag, ISD.AND, vt, xor, m);
                return sd_get_node(dag, ISD.XOR, vt, and, y);
            }
        }
    }
    return SD_NULL;
}

// foldBitwiseOpWithNeg: logic X, (add (not Y), Z) -> logic X, (not (sub Y, Z)); logic X, (sub (not Y), Z) ->
// logic X, (not (add Y, Z))
xl_fold_bitwise_op_with_neg :: (c: *Xl_Combiner, n: u32, vt: MVT) -> SDValue {
    dag := c.dag;
    opc := sd_opc(dag, n);
    for k: 0..1 {
        x := sd_op(dag, n, cast(u32) k); r := sd_op(dag, n, cast(u32) (1 - k));
        if sd_vopc(dag, r) == ISD.ADD {
            for ka: 0..1 {
                nt := sd_op(dag, r.node, cast(u32) ka);
                if !xl_db_is_bitwise_not(dag, nt) continue;
                z := sd_op(dag, r.node, cast(u32) (1 - ka));
                return sd_get_node(dag, opc, vt, x, sd_get_not(dag, sd_get_node(dag, ISD.SUB, vt, sd_op(dag, nt.node, 0), z), vt));
            }
        }
    }
    for k: 0..1 {
        x := sd_op(dag, n, cast(u32) k); r := sd_op(dag, n, cast(u32) (1 - k));
        if sd_vopc(dag, r) == ISD.SUB {
            nt := sd_op(dag, r.node, 0);
            if !sd_value_has_one_use(dag, nt) || !xl_db_is_bitwise_not(dag, nt) continue;
            z := sd_op(dag, r.node, 1);
            return sd_get_node(dag, opc, vt, x, sd_get_not(dag, sd_get_node(dag, ISD.ADD, vt, sd_op(dag, nt.node, 0), z), vt));
        }
    }
    return SD_NULL;
}

// visitAND (scalars)
xl_visit_and :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag; st := c.st;
    n0 := sd_op(dag, n, 0); n1 := sd_op(dag, n, 1);
    vt := sd_vt(dag, n1);
    // x & x --> x
    if n0 == n1 return n0;
    // (fold (and c1, c2) and canonicalizing the constant to the RHS happen in getNode)
    if mvt_is_vector(vt) || !mvt_is_integer(vt) || mvt_size_in_bits(vt) > 64 return SD_NULL;   // (the vector folds: not ported)
    bits := cast(u32) mvt_size_in_bits(vt);
    all := kb_mask(bits);
    if (xl_db_is_bitwise_not(dag, n0) && sd_op(dag, n0.node, 0) == n1) || (xl_db_is_bitwise_not(dag, n1) && sd_op(dag, n1.node, 0) == n0)
        return sd_get_constant(dag, 0, vt);
    // fold (and x, -1) -> x
    if xl_is_all_ones_constant(dag, n1) return n0;
    // if (and x, c) is known to be zero, return 0
    n1c := sd_vopc(dag, n1) == ISD.Constant;
    n1v := dag.n_aux[n1.node] & all;
    if n1c && sd_masked_value_is_zero(dag, .{n, 0}, all) return sd_get_constant(dag, 0, vt);
    // (foldAndOrOfSETCC, foldBinOpIntoSelect: not ported)
    // reassociate and
    r := xl_reassociate_ops(c, ISD.AND, n0, n1, dag.n_flags[n]);
    if !sd_is_null(r) return r;
    n0o := sd_vopc(dag, n0);
    // fold (and (or x, C), D) -> D if (C & D) == D
    if n0o == ISD.OR && n1c {
        c0 := sd_op(dag, n0.node, 1);
        if sd_vopc(dag, c0) == ISD.Constant && (n1v & ~(dag.n_aux[c0.node] & all)) == 0 return n1;
    }
    if n1c && n0o == ISD.ANY_EXTEND {
        n0op0 := sd_op(dag, n0.node, 0);
        src_vt := sd_vt(dag, n0op0);
        src_bits := cast(u32) mvt_size_in_bits(src_vt);
        if !mvt_is_vector(src_vt) && src_bits <= 64 {
            mask := ~n1v & kb_mask(src_bits);
            // fold (and (any_ext V), c) -> (zero_ext V) if 'and' only clears top bits.
            if sd_masked_value_is_zero(dag, n0op0, mask) return sd_get_node(dag, ISD.ZERO_EXTEND, vt, n0op0);
            // fold (and (any_ext V), c) -> (zero_ext (and (trunc V), c)) if profitable.
            if xl_db_clz(n1v, cast(s64) bits) >= cast(s64) (bits - src_bits) && xl_is_truncate_free_vt(vt, src_vt) && xl_is_zext_free_vt(src_vt, vt) &&
               xl_is_type_desirable_for_op(st, ISD.AND, src_vt) && xl_is_narrowing_profitable(vt, src_vt)
                return sd_get_node(dag, ISD.ZERO_EXTEND, vt, sd_get_node(dag, ISD.AND, src_vt, n0op0, sd_get_zext_or_trunc(dag, n1, src_vt)));
        }
    }
    // fold (and (ext (and V, c1)), c2) -> (and (ext V), (and c1, (ext c2)))
    if n0o == ISD.ANY_EXTEND || n0o == ISD.ZERO_EXTEND || n0o == ISD.SIGN_EXTEND {
        n0op0 := sd_op(dag, n0.node, 0);
        if sd_vopc(dag, n0op0) == ISD.AND && (n0o != ISD.ZERO_EXTEND || !xl_is_zext_free_val(dag, n0op0, vt)) &&
           sd_has_one_use(dag, n0.node) && sd_has_one_use(dag, n0op0.node) {
            c1 := sd_op(dag, n0op0.node, 1);
            if n1c && sd_vopc(dag, c1) == ISD.Constant && !sd_is_opaque(dag, c1.node) && !sd_is_opaque(dag, n1.node) {
                ib := cast(u32) mvt_size_in_bits(sd_vt(dag, c1));
                cv := dag.n_aux[c1.node] & kb_mask(ib);
                ext: u64 = ifx n0o == ISD.SIGN_EXTEND then (cast(u64) kb_sext_val(cv, ib)) & all else cv;
                new_mask := sd_get_constant(dag, n1v & ext, vt);
                return sd_get_node(dag, ISD.AND, vt, sd_get_node(dag, n0o, vt, sd_op(dag, n0op0.node, 0)), new_mask);
            }
        }
    }
    // similarly fold (and (X (load ([non_ext|any_ext|zero_ext] V))), c) -> (X (load ([non_ext|zero_ext] V))) if 'and'
    // only clears top bits which must already be zero by virtue of the width of the base type of the load. The 'X'
    // node here can either be nothing or an extract_vector_elt.
    if n1c && ((n0o == ISD.EXTRACT_VECTOR_ELT && cast(s64) bits == xl_scalar_value_bits(dag, sd_op(dag, n0.node, 0)) &&
                sd_vopc(dag, sd_op(dag, n0.node, 0)) == ISD.LOAD && sd_op(dag, n0.node, 0).res == 0) ||
               (n0o == ISD.LOAD && n0.res == 0)) {
        ld := ifx n0o == ISD.LOAD then n0.node else sd_op(dag, n0.node, 0).node;
        // If we want to change an EXTLOAD to a ZEXTLOAD, ensure a ZEXTLOAD is actually legal.
        can_zext := xl_is_load_legal(st, ISD.ZEXTLOAD, sd_node_vt(dag, ld, 0), dag.n_mem_vt[ld]);
        // Resize the constant to the same size as the original memory access before extension.
        mbits := cast(u32) mvt_size_in_bits(mvt_scalar_type(dag.n_mem_vt[ld]));
        constant := n1v;
        if mbits < 64 constant &= kb_mask(mbits);
        b: bool;
        et := sd_load_ext_type(dag, ld);
        if et == ISD.EXTLOAD b = can_zext;
        else if et == ISD.ZEXTLOAD || et == ISD.NON_EXTLOAD b = true;
        if b && mbits <= 64 && constant == kb_mask(mbits) {
            // Fold the AND away. NewLoad may get replaced immediately.
            xl_cmb_combine_to1(c, n, ifx n0.node == ld then SDValue.{ld, 0} else n0);
            if et == ISD.EXTLOAD && dag.n_opc[ld] != ISD.DELETED_NODE {
                saved := dag.cur_order; dag.cur_order = dag.n_order[ld];
                new_load := sd_get_load_full(dag, sd_indexed_mode(dag, ld), ISD.ZEXTLOAD, sd_node_vt(dag, ld, 0), sd_op(dag, ld, 0), sd_op(dag, ld, 1),
                                             sd_op(dag, ld, 2), dag.n_mem_vt[ld], dag.n_mmo[ld]);
                dag.cur_order = saved;
                // Replace uses of the EXTLOAD with the new ZEXTLOAD.
                if sd_nvals(dag, ld) == 3 {
                    mark := dag.deleted_log.count;
                    xl_cmb_add_with_users(c, new_load.node);
                    sd_rauw_node(dag, ld, new_load.node);
                    for k: mark..dag.deleted_log.count - 1 xl_cmb_remove(c, dag.deleted_log[k].n);
                    if dag.n_opc[ld] != ISD.DELETED_NODE xl_cmb_delete_unused(c, ld);
                } else xl_cmb_combine_to2(c, ld, new_load, .{new_load.node, 1});
            }
            return .{n, 0};   // Return N so it doesn't get rechecked!
        }
    }
    // (combineCarryDiamond: not ported; the EXTRACT_SUBVECTOR and masked gather folds are vector-only)
    // fold (and (load x), 255) -> (zextload x, i8); fold (and (extload x, i16), 255) -> (zextload x, i8)
    // fold (and (freeze (load x)), 255) -> (freeze (zextload x, i8)) and the extload version
    if n1c {
        inner := n0;
        if sd_vopc(dag, inner) == ISD.FREEZE inner = sd_op(dag, inner.node, 0);
        if sd_vopc(dag, inner) == ISD.LOAD {
            res := xl_reduce_load_width(c, n);
            if !sd_is_null(res) return res;
        }
    }
    if c.legal_types {
        // Attempt to propagate the AND back up to the leaves which, if they're loads, can be combined to narrow loads and
        // the AND node can be removed.
        if xl_backwards_propagate_mask(c, n) return .{n, 0};
    }
    r = xl_visit_and_like(c, n0, n1, n);
    if !sd_is_null(r) return r;
    // Simplify: (and (op x...), (op y...))  -> (op (and x, y))  (xl_visit_logic.jai)
    if n0o == sd_vopc(dag, n1) {
        r = xl_hoist_logic_op_with_same_opcode_hands(c, n);
        if !sd_is_null(r) return r;
    }
    r = xl_fold_logic_of_shifts(dag, n, n0, n1);
    if !sd_is_null(r) return r;
    r = xl_fold_logic_of_shifts(dag, n, n1, n0);
    if !sd_is_null(r) return r;
    has_and_not := xl_x86_has_and_not(dag, st, .{n, 0});
    // Fold (and X, (bswap (not Y))) -> (and X, (not (bswap Y)))
    // Fold (and X, (bitreverse (not Y))) -> (and X, (not (bitreverse Y)))
    for opc: u32.[ISD.BSWAP, ISD.BITREVERSE] {
        for k: 0..1 {
            x := sd_op(dag, n, cast(u32) k); u := sd_op(dag, n, cast(u32) (1 - k));
            if sd_vopc(dag, u) != opc || !sd_value_has_one_use(dag, u) continue;
            not_y := sd_op(dag, u.node, 0);
            if !xl_db_is_bitwise_not(dag, not_y) || !(has_and_not || sd_value_has_one_use(dag, not_y)) continue;
            return sd_get_node(dag, ISD.AND, vt, x, sd_get_not(dag, sd_get_node(dag, opc, vt, sd_op(dag, not_y.node, 0)), vt));
        }
    }
    // Fold (and X, (rot (not Y), Z)) -> (and X, (not (rot Y, Z)))
    for opc: u32.[ISD.ROTL, ISD.ROTR] {
        for k: 0..1 {
            x := sd_op(dag, n, cast(u32) k); u := sd_op(dag, n, cast(u32) (1 - k));
            if sd_vopc(dag, u) != opc || !sd_value_has_one_use(dag, u) continue;
            not_y := sd_op(dag, u.node, 0);
            if !xl_db_is_bitwise_not(dag, not_y) || !(has_and_not || sd_value_has_one_use(dag, not_y)) continue;
            return sd_get_node(dag, ISD.AND, vt, x, sd_get_not(dag, sd_get_node(dag, opc, vt, sd_op(dag, not_y.node, 0), sd_op(dag, u.node, 1)), vt));
        }
    }
    // Fold (and X, (add (not Y), Z)) -> (and X, (not (sub Y, Z))); (and X, (sub (not Y), Z)) -> (and X, (not (add Y, Z)))
    if has_and_not {
        r = xl_fold_bitwise_op_with_neg(c, n, vt);
        if !sd_is_null(r) return r;
    }
    // Fold (and (srl X, C), 1) -> (srl X, BW-1) for signbit extraction
    if n0o == ISD.SRL && xl_is_one_constant(dag, n1) {
        x := sd_op(dag, n0.node, 0);
        amt := sd_op(dag, n0.node, 1);
        if sd_vopc(dag, amt) == ISD.Constant && dag.n_aux2[amt.node] == 0 {
            a := dag.n_aux[amt.node];
            if a < cast(u64) (bits - 1) && a >= cast(u64) bits - cast(u64) sd_compute_num_sign_bits(dag, x)
                return sd_get_node(dag, ISD.SRL, vt, x, sd_get_constant(dag, cast(u64) (bits - 1), xl_shift_amount_ty(vt)));
        }
    }
    // Masking the negated extension of a boolean is just the zero-extended boolean:
    // and (sub 0, zext(bool X)), 1 --> zext(bool X); and (sub 0, sext(bool X)), 1 --> zext(bool X)
    if n0o == ISD.SUB && xl_is_null_constant(dag, sd_op(dag, n0.node, 0)) && xl_is_one_constant(dag, n1) {
        x := sd_op(dag, n0.node, 1);
        if sd_vopc(dag, x) == ISD.ZERO_EXTEND && xl_scalar_value_bits(dag, sd_op(dag, x.node, 0)) == 1 return x;
        if sd_vopc(dag, x) == ISD.SIGN_EXTEND && xl_scalar_value_bits(dag, sd_op(dag, x.node, 0)) == 1
            return sd_get_node(dag, ISD.ZERO_EXTEND, vt, sd_op(dag, x.node, 0));
    }
    // fold (and (sign_extend_inreg x, i16 to i32), 1) -> (and x, 1)
    // fold (and (sra)) -> (and (srl)) when possible. (xl_demanded_bits.jai)
    if xl_cmb_simplify_demanded_bits(c, .{n, 0}) return .{n, 0};
    // fold (zext_inreg (extload x)) -> (zextload x); fold (zext_inreg (sextload x)) -> (zextload x) iff load has one use
    if n0o == ISD.LOAD && n0.res == 0 && sd_indexed_mode(dag, n0.node) == ISD.UNINDEXED &&
       (sd_load_ext_type(dag, n0.node) == ISD.EXTLOAD || (sd_load_ext_type(dag, n0.node) == ISD.SEXTLOAD && sd_value_has_one_use(dag, n0))) {
        ln0 := n0.node;
        mem_vt := dag.n_mem_vt[ln0];
        // If we zero all the possible extended bits, then we can turn this into a zextload if we are running before
        // legalize or the operation is legal.
        ext_bits := all & ~kb_mask(cast(u32) mvt_size_in_bits(mvt_scalar_type(mem_vt)));
        if sd_masked_value_is_zero(dag, n1, ext_bits) &&
           ((!c.legal_operations && xl_mmo_is_simple(dag, ln0)) || xl_is_load_legal(st, ISD.ZEXTLOAD, vt, mem_vt)) {
            saved := dag.cur_order; dag.cur_order = dag.n_order[ln0];
            ext_load := sd_get_ext_load(dag, ISD.ZEXTLOAD, vt, sd_op(dag, ln0, 0), sd_op(dag, ln0, 1), mem_vt, dag.n_mmo[ln0]);
            dag.cur_order = saved;
            xl_cmb_add(c, n);
            xl_cmb_combine_to2(c, ln0, ext_load, .{ext_load.node, 1});
            return .{n, 0};   // Return N so it doesn't get rechecked!
        }
    }
    // (fold (and (or (srl N, 8), (shl N, 8)), 0xffff) -> (srl (bswap N), const): MatchBSwapHWordLow not ported)
    r = xl_unfold_extreme_bit_clearing_to_shifts(c, n);
    if !sd_is_null(r) return r;
    r = xl_combine_shift_and1_to_bit_test(c, n);
    if !sd_is_null(r) return r;
    // Replace (and (sign_extend ...) #bitmask) with (zero_extend ...), bitmask a mask of the narrow type's width.
    if n0o == ISD.SIGN_EXTEND && n1c && (!c.legal_operations || xl_is_operation_legal(st, ISD.ZERO_EXTEND, vt)) {
        nb := cast(u32) xl_scalar_value_bits(dag, sd_op(dag, n0.node, 0));
        if nb < 64 && n1v == kb_mask(nb) return sd_get_node(dag, ISD.ZERO_EXTEND, vt, sd_op(dag, n0.node, 0));
    }
    if xl_cmb_legal_or_custom(c, ISD.USUBSAT, vt) {
        r = xl_fold_and_to_usubsat(c, n);
        if !sd_is_null(r) return r;
    }
    // Postpone until legalization completed to avoid interference with bswap folding
    if c.legal_operations {
        r = xl_fold_logic_tree_of_shifts(dag, n, n0, n1);
        if !sd_is_null(r) return r;
    }
    if mvt_is_scalar_integer(vt) && vt != .i1 {
        r = xl_fold_masked_merge(c, n);
        if !sd_is_null(r) return r;
    }
    return SD_NULL;
}
