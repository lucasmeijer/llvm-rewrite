// DAGCombiner::visitEXTRACT_SUBVECTOR and visitINSERT_SUBVECTOR with their helpers (narrowExtractedVectorLoad,
// foldExtractSubvectorFromConcatVectors, foldExtractSubvectorFromShuffleVector, narrowExtractedVectorBinOp,
// narrowInsertExtractVectorBinOp, getSubVectorSrc).
// Ported from llvm/lib/CodeGen/SelectionDAG/DAGCombiner.cpp. The SPLAT_VECTOR folds never apply to x86's fixed-width
// vectors and are left out.

// TargetLowering::isOperationLegalOrCustomOrPromote(Op, VT, LegalOnly)
xl_is_op_legal_custom_promote :: (st: *X86_Lowering, op: u32, vt: MVT, legal_only: bool) -> bool {
    if legal_only return xl_is_operation_legal(st, op, vt);
    a := xl_operation_action(st, op, vt);
    return (vt == .Other || xl_is_type_legal(st, vt)) && (a == LA_LEGAL || a == LA_CUSTOM || a == LA_PROMOTE);
}

// the constant index operand of an EXTRACT_SUBVECTOR / INSERT_SUBVECTOR
xl_subvector_index :: (dag: *Sel_Dag, v: SDValue) -> u64 { return dag.n_aux[v.node]; }

// getSubVectorSrc
xl_get_sub_vector_src :: (dag: *Sel_Dag, v: SDValue, index: u64, sub_vt: MVT) -> SDValue {
    if sd_vopc(dag, v) == ISD.INSERT_SUBVECTOR && sd_vt(dag, sd_op(dag, v.node, 1)) == sub_vt && xl_subvector_index(dag, sd_op(dag, v.node, 2)) == index
        return sd_op(dag, v.node, 1);
    if sd_vopc(dag, v) == ISD.CONCAT_VECTORS && sd_vt(dag, sd_op(dag, v.node, 0)) == sub_vt {
        sub := cast(u64) mvt_vector_num_elements(sub_vt);
        if index % sub == 0 return sd_op(dag, v.node, cast(u32) (index / sub));
    }
    return SD_NULL;
}

// narrowInsertExtractVectorBinOp: ext (binop (ins ?, X, Index), (ins ?, Y, Index)), Index --> binop X, Y
xl_narrow_insert_extract_vector_bin_op :: (c: *Xl_Combiner, sub_vt: MVT, bin_op: SDValue, index: u64) -> SDValue {
    dag := c.dag; st := c.st;
    opc := sd_vopc(dag, bin_op);
    if !xl_x86_is_bin_op(opc) || sd_nvals(dag, bin_op.node) != 1 return SD_NULL;
    vec_vt := sd_vt(dag, bin_op);
    b0 := sd_op(dag, bin_op.node, 0); b1 := sd_op(dag, bin_op.node, 1);
    if vec_vt != sd_vt(dag, b0) || vec_vt != sd_vt(dag, b1) return SD_NULL;
    if c.legal_operations { if !xl_is_operation_legal(st, opc, sub_vt) return SD_NULL; }
    else if !xl_is_operation_legal_or_custom(st, opc, sub_vt) return SD_NULL;
    s0 := xl_get_sub_vector_src(dag, b0, index, sub_vt);
    s1 := xl_get_sub_vector_src(dag, b1, index, sub_vt);
    if sd_is_null(s0) || sd_is_null(s1) return SD_NULL;
    return sd_get_node_flags(dag, opc, sub_vt, .[s0, s1], dag.n_flags[bin_op.node]);
}

// narrowExtractedVectorBinOp
xl_narrow_extracted_vector_bin_op :: (c: *Xl_Combiner, vt: MVT, src: SDValue, index: u64) -> SDValue {
    dag := c.dag; st := c.st;
    r := xl_narrow_insert_extract_vector_bin_op(c, vt, src, index);
    if !sd_is_null(r) return r;
    // We are looking for an optionally bitcasted wide vector binary operator feeding an extract subvector.
    bin_op := xl_peek_through_bitcasts(dag, src);
    bop := sd_vopc(dag, bin_op);
    if !xl_x86_is_bin_op(bop) || sd_nvals(dag, bin_op.node) != 1 return SD_NULL;
    // Exclude the fake form of fneg (fsub -0.0, x).
    if bop == ISD.FSUB {
        ok, b := xl_fp_splat_constant_bits(dag, sd_op(dag, bin_op.node, 0));
        if ok {
            fbits := mvt_size_in_bits(mvt_scalar_type(sd_vt(dag, bin_op)));
            if b == (cast(u64) 1) << (fbits - 1) return SD_NULL;
        }
    }
    wide_vt := sd_vt(dag, bin_op);
    if !mvt_is_vector(wide_vt) return SD_NULL;
    wide := cast(u64) mvt_size_in_bits(wide_vt);
    narrow := cast(u64) mvt_size_in_bits(vt);
    if wide % narrow != 0 return SD_NULL;
    ratio := wide / narrow;
    wide_ne := cast(u64) mvt_vector_num_elements(wide_vt);
    if wide_ne % ratio != 0 return SD_NULL;
    narrow_bvt := mvt_get_vector_vt(mvt_scalar_type(wide_vt), cast(u32) (wide_ne / ratio));
    if narrow_bvt == .INVALID_SIMPLE_VALUE_TYPE || !xl_is_op_legal_custom_promote(st, bop, narrow_bvt, c.legal_operations) return SD_NULL;
    concat_op_num := index / cast(u64) mvt_vector_num_elements(vt);
    ext_bo_idx := concat_op_num * cast(u64) mvt_vector_num_elements(narrow_bvt);
    // If extraction is cheap, the narrow binop alone makes this transform profitable.
    if xl_is_extract_subvector_cheap(st, narrow_bvt, wide_vt, ext_bo_idx) && sd_value_has_one_use(dag, bin_op) && sd_has_one_use(dag, src.node) {
        idx := sd_get_vector_idx_constant(dag, ext_bo_idx);
        x := sd_get_node(dag, ISD.EXTRACT_SUBVECTOR, narrow_bvt, sd_op(dag, bin_op.node, 0), idx);
        y := sd_get_node(dag, ISD.EXTRACT_SUBVECTOR, narrow_bvt, sd_op(dag, bin_op.node, 1), idx);
        nb := sd_get_node_flags(dag, bop, narrow_bvt, .[x, y], dag.n_flags[bin_op.node]);
        return sd_get_bitcast(dag, vt, nb);
    }
    // Only handle the case where we are doubling and then halving, for bitwise logic.
    if ratio != 2 return SD_NULL;
    if bop != ISD.AND && bop != ISD.OR && bop != ISD.XOR return SD_NULL;
    get_sub :: (dag: *Sel_Dag, v: SDValue, k: u64) -> SDValue {
        if sd_vopc(dag, v) == ISD.CONCAT_VECTORS && sd_nops(dag, v.node) == 2 return sd_op(dag, v.node, cast(u32) k);
        return SD_NULL;
    }
    sl := get_sub(dag, xl_peek_through_bitcasts(dag, sd_op(dag, bin_op.node, 0)), concat_op_num);
    sr := get_sub(dag, xl_peek_through_bitcasts(dag, sd_op(dag, bin_op.node, 1)), concat_op_num);
    if !sd_is_null(sl) || !sd_is_null(sr) {
        idx := sd_get_vector_idx_constant(dag, ext_bo_idx);
        x := ifx !sd_is_null(sl) then sd_get_bitcast(dag, narrow_bvt, sl) else sd_get_node(dag, ISD.EXTRACT_SUBVECTOR, narrow_bvt, sd_op(dag, bin_op.node, 0), idx);
        y := ifx !sd_is_null(sr) then sd_get_bitcast(dag, narrow_bvt, sr) else sd_get_node(dag, ISD.EXTRACT_SUBVECTOR, narrow_bvt, sd_op(dag, bin_op.node, 1), idx);
        nb := sd_get_node_flags(dag, bop, narrow_bvt, .[x, y], dag.n_flags[bin_op.node]);
        return sd_get_bitcast(dag, vt, nb);
    }
    return SD_NULL;
}

// narrowExtractedVectorLoad: (extract_subvector (load wide vector)) --> (load narrow vector)
xl_narrow_extracted_vector_load :: (c: *Xl_Combiner, vt: MVT, src: SDValue, index: u64) -> SDValue {
    dag := c.dag; st := c.st;
    if sd_vopc(dag, src) != ISD.LOAD || sd_load_ext_type(dag, src.node) != ISD.NON_EXTLOAD || sd_indexed_mode(dag, src.node) != ISD.UNINDEXED ||
       !xl_mmo_is_simple(dag, src.node) return SD_NULL;
    ld := src.node;
    // We can only create byte sized loads.
    if mvt_size_in_bits(vt) % 8 != 0 return SD_NULL;
    if !xl_is_op_legal_custom_promote(st, ISD.LOAD, vt, false) return SD_NULL;
    ne := cast(u64) mvt_vector_num_elements(vt);
    if index == 0 && ne >= cast(u64) mvt_vector_num_elements(sd_node_vt(dag, ld, 0)) return SD_NULL;
    offset := cast(u64) mvt_store_size(vt) * (index / ne);
    if !xl_x86_should_reduce_load_width(dag, ld) return SD_NULL;
    // The narrow load will be offset from the base address of the old load (little-endian).
    base := sd_op(dag, ld, 1);
    pvt := sd_vt(dag, base);
    new_addr := base;
    if offset != 0 new_addr = sd_get_node(dag, ISD.ADD, pvt, base, sd_get_constant(dag, offset, pvt));   // getMemBasePlusOffset
    // getMachineMemOperand(Ld->getMemOperand(), Offset, StoreSize)
    m := sd_mmo(dag, ld).*;
    m.offset += cast(s64) offset;
    m.size = mvt_store_size(vt);
    m.ranges = NONE;
    new_ld := sd_get_load(dag, vt, sd_op(dag, ld, 0), new_addr, sd_new_mmo(dag, m));
    xl_make_equivalent_memory_ordering(c, .{ld, 1}, .{new_ld.node, 1});
    return new_ld;
}

// foldExtractSubvectorFromShuffleVector: EXTRACT_SUBVECTOR(VECTOR_SHUFFLE(Op0, Op1, Mask)) -> a narrow shuffle of at
// most two extracted subvectors
xl_fold_extract_subvector_from_shuffle_vector :: (c: *Xl_Combiner, narrow_vt: MVT, src: SDValue, index: u64) -> SDValue {
    dag := c.dag; st := c.st;
    wide_vt := sd_vt(dag, src);
    if sd_vopc(dag, src) != ISD.VECTOR_SHUFFLE || !sd_value_has_one_use(dag, src) return SD_NULL;
    if c.legal_operations && !xl_is_operation_legal_or_custom(st, ISD.VECTOR_SHUFFLE, narrow_vt) return SD_NULL;
    n_ext := cast(s64) mvt_vector_num_elements(narrow_vt);
    wide_ne := cast(s64) mvt_vector_num_elements(wide_vt);
    wmask := sd_shuffle_mask(dag, src.node);
    new_mask := NewArray(n_ext, s32,, allocator = temp);
    dem_ops: [2] SDValue; dem_idx: [2] s64; ndem := 0;
    for i: 0..n_ext - 1 {
        m := cast(s64) wmask[cast(s64) index + i];
        if m < 0 { new_mask[i] = cast(s32) m; continue; }   // does not depend on operands
        op_idx := m / wide_ne;
        elt := m % wide_ne;
        sub_idx := elt / n_ext;
        elt_in_sub := elt % n_ext;
        op := sd_op(dag, src.node, cast(u32) op_idx);
        if sd_is_undef(dag, op) { new_mask[i] = -1; continue; }   // picking from an undef operand
        k := -1;
        for d: 0..ndem - 1 if dem_ops[d] == op && dem_idx[d] == sub_idx { k = d; break; }
        if k == -1 {
            if ndem == 2 return SD_NULL;   // We can't handle more than two subvectors.
            // Bail out if the extraction isn't going to be cheap.
            if !xl_is_extract_subvector_cheap(st, narrow_vt, wide_vt, cast(u64) (n_ext * sub_idx)) return SD_NULL;
            dem_ops[ndem] = op; dem_idx[ndem] = sub_idx; k = ndem; ndem += 1;
        }
        new_mask[i] = cast(s32) (elt_in_sub + k * n_ext);
    }
    // Did we discover that the shuffle does not actually depend on operands?
    if ndem == 0 return sd_get_poison(dag, narrow_vt);
    // Profitability check: only deal with extractions from the first subvector unless the mask becomes an identity.
    identity := true;
    for new_mask if it != cast(s32) it_index { identity = false; break; }   // (isIdentityMask without undefs)
    if !identity for d: 0..ndem - 1 if dem_idx[d] != 0 return SD_NULL;
    // Do not turn a legal shuffle into an illegal one.
    if xl_is_shuffle_mask_legal(st, wide_vt) && !xl_is_shuffle_mask_legal(st, narrow_vt) return SD_NULL;
    ops: [2] SDValue;
    for d: 0..ndem - 1 ops[d] = sd_get_node(dag, ISD.EXTRACT_SUBVECTOR, narrow_vt, dem_ops[d], sd_get_vector_idx_constant(dag, cast(u64) (n_ext * dem_idx[d])));
    if ndem == 1 ops[1] = sd_get_poison(dag, narrow_vt);
    return sd_get_vector_shuffle(dag, narrow_vt, ops[0], ops[1], new_mask);
}

// foldExtractSubvectorFromConcatVectors
xl_fold_extract_subvector_from_concat_vectors :: (c: *Xl_Combiner, vt: MVT, v: SDValue, ext_idx: u64) -> SDValue {
    dag := c.dag;
    ext_ne := cast(u64) mvt_vector_num_elements(vt);
    concat_src_vt := sd_vt(dag, sd_op(dag, v.node, 0));
    src_ne := cast(u64) mvt_vector_num_elements(concat_src_vt);
    op_idx := ext_idx / src_ne;
    if op_idx >= cast(u64) sd_nops(dag, v.node) return SD_NULL;
    // extract_subvector (concat V1, V2, ...), i --> Vi
    if ext_ne == src_ne return sd_op(dag, v.node, cast(u32) op_idx);
    // Extract a fraction of one concat operand directly.
    if src_ne % ext_ne == 0 return sd_get_extract_subvector(dag, vt, sd_op(dag, v.node, cast(u32) op_idx), ext_idx - op_idx * src_ne);
    // If the extract covers multiple whole concat operands, rebuild that smaller concat directly.
    if ext_ne % src_ne == 0 && ext_idx % src_ne == 0 && (!c.legal_operations || xl_cmb_has_operation(c, ISD.CONCAT_VECTORS, vt)) {
        k := ext_ne / src_ne;
        ops := NewArray(cast(s64) k, SDValue,, allocator = temp);
        for i: 0..ops.count - 1 ops[i] = sd_op(dag, v.node, cast(u32) (op_idx + cast(u64) i));
        return sd_get_concat_vectors(dag, vt, ops);
    }
    return SD_NULL;
}

// visitEXTRACT_SUBVECTOR
xl_visit_extract_subvector :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag; st := c.st;
    nvt := sd_node_vt(dag, n, 0);
    v := sd_op(dag, n, 0);
    ext_idx := xl_subvector_index(dag, sd_op(dag, n, 1));
    // Extract from UNDEF is UNDEF.
    if sd_is_undef(dag, v) return sd_get_undef(dag, nvt);
    r := xl_narrow_extracted_vector_load(c, nvt, v, ext_idx);
    if !sd_is_null(r) return r;
    // ext (ext X, C1), C2 --> ext X, C1 + C2
    if sd_vopc(dag, v) == ISD.EXTRACT_SUBVECTOR && sd_value_has_one_use(dag, v) {
        new_idx := xl_subvector_index(dag, sd_op(dag, v.node, 1)) + ext_idx;
        if new_idx % cast(u64) mvt_vector_num_elements(nvt) == 0 && xl_is_extract_subvector_cheap(st, nvt, sd_vt(dag, sd_op(dag, v.node, 0)), new_idx) &&
           xl_is_operation_legal_or_custom(st, ISD.EXTRACT_SUBVECTOR, nvt)
            return sd_get_extract_subvector(dag, nvt, sd_op(dag, v.node, 0), new_idx);
    }
    // extract_subvector(insert_subvector(x,y,c1),c2) --> extract_subvector(y,c2-c1) iff extracting only from y
    if sd_vopc(dag, v) == ISD.INSERT_SUBVECTOR {
        ins_sub := sd_op(dag, v.node, 1);
        ins_vt := sd_vt(dag, ins_sub);
        n_ins := cast(u64) mvt_vector_num_elements(ins_vt);
        ins_idx := xl_subvector_index(dag, sd_op(dag, v.node, 2));
        n_sub := cast(u64) mvt_vector_num_elements(nvt);
        if ins_idx <= ext_idx && ext_idx + n_sub <= ins_idx + n_ins && xl_is_extract_subvector_cheap(st, nvt, ins_vt, ext_idx - ins_idx)
            return sd_get_node(dag, ISD.EXTRACT_SUBVECTOR, nvt, ins_sub, sd_get_vector_idx_constant(dag, ext_idx - ins_idx));
    }
    // extract_subv (bitcast X), Index --> bitcast (extract_subv X, Index')
    if sd_vopc(dag, v) == ISD.BITCAST && mvt_is_vector(sd_vt(dag, sd_op(dag, v.node, 0))) && (!c.legal_operations || xl_is_operation_legal(st, ISD.BITCAST, nvt)) {
        src_op := sd_op(dag, v.node, 0);
        svt := sd_vt(dag, src_op);
        src_ne := cast(u64) mvt_vector_num_elements(svt);
        dest_ne := cast(u64) mvt_vector_num_elements(sd_vt(dag, v));
        nne := cast(u64) mvt_vector_num_elements(nvt);
        if src_ne % dest_ne == 0 {
            ratio := src_ne / dest_ne;
            new_vt := mvt_get_vector_vt(mvt_scalar_type(svt), cast(u32) (nne * ratio));
            if new_vt != .INVALID_SIMPLE_VALUE_TYPE && xl_is_operation_legal_or_custom(st, ISD.EXTRACT_SUBVECTOR, new_vt) {
                ne := sd_get_node(dag, ISD.EXTRACT_SUBVECTOR, new_vt, src_op, sd_get_vector_idx_constant(dag, ext_idx * ratio));
                return sd_get_bitcast(dag, nvt, ne);
            }
        }
        if dest_ne % src_ne == 0 {
            ratio := dest_ne / src_ne;
            if nne % ratio == 0 && ext_idx % ratio == 0 {
                scaled := ext_idx / ratio;
                new_ne := nne / ratio;
                new_vt := mvt_get_vector_vt(mvt_scalar_type(svt), cast(u32) new_ne);
                if new_vt != .INVALID_SIMPLE_VALUE_TYPE && xl_is_operation_legal_or_custom(st, ISD.EXTRACT_SUBVECTOR, new_vt) {
                    ne := sd_get_node(dag, ISD.EXTRACT_SUBVECTOR, new_vt, src_op, sd_get_vector_idx_constant(dag, scaled));
                    return sd_get_bitcast(dag, nvt, ne);
                }
                if new_ne == 1 && xl_is_operation_legal_or_custom(st, ISD.EXTRACT_VECTOR_ELT, mvt_scalar_type(svt)) {
                    ne := sd_get_node(dag, ISD.EXTRACT_VECTOR_ELT, mvt_scalar_type(svt), src_op, sd_get_vector_idx_constant(dag, scaled));
                    return sd_get_bitcast(dag, nvt, ne);
                }
            }
        }
    }
    if sd_vopc(dag, v) == ISD.CONCAT_VECTORS {
        r = xl_fold_extract_subvector_from_concat_vectors(c, nvt, v, ext_idx);
        if !sd_is_null(r) return r;
    }
    r = xl_fold_extract_subvector_from_shuffle_vector(c, nvt, v, ext_idx);
    if !sd_is_null(r) return r;
    r = xl_narrow_extracted_vector_bin_op(c, nvt, v, ext_idx);
    if !sd_is_null(r) return r;
    v = xl_peek_through_bitcasts(dag, v);
    // If the input is a build vector, try to make a smaller build vector.
    if sd_vopc(dag, v) == ISD.BUILD_VECTOR {
        in_vt := sd_vt(dag, v);
        extract_size := cast(u64) mvt_size_in_bits(nvt);
        elt_size := cast(u64) mvt_size_in_bits(mvt_scalar_type(in_vt));
        if extract_size % elt_size == 0 {
            num := extract_size / elt_size;
            elt_vt := mvt_vector_element_type(in_vt);
            ext_vt := ifx num == 1 then elt_vt else mvt_get_vector_vt(elt_vt, cast(u32) num);
            if ext_vt != .INVALID_SIMPLE_VALUE_TYPE &&
               (c.level < .AfterLegalizeDAG || num == 1 || xl_is_operation_legal(st, ISD.BUILD_VECTOR, ext_vt)) &&
               (!c.legal_types || xl_is_type_legal(st, ext_vt)) {
                idx_val := (ext_idx * cast(u64) mvt_size_in_bits(mvt_scalar_type(nvt))) / elt_size;
                if num == 1 {
                    s := sd_op(dag, v.node, cast(u32) idx_val);
                    if elt_vt != sd_vt(dag, s) s = sd_get_node(dag, ISD.TRUNCATE, elt_vt, s);
                    return sd_get_bitcast(dag, nvt, s);
                }
                ops := NewArray(cast(s64) num, SDValue,, allocator = temp);
                for i: 0..ops.count - 1 ops[i] = sd_op(dag, v.node, cast(u32) (idx_val + cast(u64) i));
                return sd_get_bitcast(dag, nvt, sd_get_build_vector(dag, ext_vt, ops));
            }
        }
    }
    if sd_vopc(dag, v) == ISD.INSERT_SUBVECTOR {
        // Only the case where the inserted and extracted vectors are of the same size.
        small_vt := sd_vt(dag, sd_op(dag, v.node, 1));
        if mvt_size_in_bits(nvt) == mvt_size_in_bits(small_vt) {
            ins_idx := xl_subvector_index(dag, sd_op(dag, v.node, 2));
            if ins_idx * cast(u64) mvt_size_in_bits(mvt_scalar_type(small_vt)) == ext_idx * cast(u64) mvt_size_in_bits(mvt_scalar_type(nvt)) {
                if !c.legal_operations || xl_is_operation_legal(st, ISD.BITCAST, nvt) return sd_get_bitcast(dag, nvt, sd_op(dag, v.node, 1));
            } else {
                return sd_get_node(dag, ISD.EXTRACT_SUBVECTOR, nvt, sd_get_bitcast(dag, sd_vt(dag, sd_op(dag, n, 0)), sd_op(dag, v.node, 0)), sd_op(dag, n, 1));
            }
        }
    }
    // If only EXTRACT_SUBVECTOR nodes use the source vector we can simplify it based on the (valid) extractions.
    vne := cast(s64) mvt_vector_num_elements(sd_vt(dag, v));
    if vne <= 64 {
        only_extracts := true; any := false;
        for u: sd_users(dag, v.node) {
            if u == SD_NULL_NODE continue;
            any = true;
            if !(dag.n_opc[u] == ISD.EXTRACT_SUBVECTOR && sd_op(dag, u, 0) == v) { only_extracts = false; break; }
        }
        if any && only_extracts {
            dem: u64 = 0;
            for u: sd_users(dag, v.node) {
                if u == SD_NULL_NODE continue;
                ei := cast(s64) xl_subvector_index(dag, sd_op(dag, u, 1));
                ns := cast(s64) mvt_vector_num_elements(sd_node_vt(dag, u, 0));
                for k: ei..ei + ns - 1 if k < 64 dem |= xl_bit(k);
            }
            if xl_cmb_simplify_demanded_vector_elts(c, v, dem, true) {
                // If this extract is not dead, visit it again so it is folded properly.
                if dag.n_opc[n] != ISD.DELETED_NODE xl_cmb_add(c, n);
                return .{n, 0};
            }
        } else {
            nne := cast(s64) mvt_vector_num_elements(nvt);
            if nne <= 64 && xl_cmb_simplify_demanded_vector_elts(c, .{n, 0}, xl_db_mask(nne), false) return .{n, 0};
        }
    }
    return SD_NULL;
}

// visitINSERT_SUBVECTOR
xl_visit_insert_subvector :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag; st := c.st;
    vt := sd_node_vt(dag, n, 0);
    n0 := sd_op(dag, n, 0); n1 := sd_op(dag, n, 1); n2 := sd_op(dag, n, 2);
    ins_idx := xl_subvector_index(dag, n2);
    // Remove insert of UNDEF/POISON.
    if sd_is_undef(dag, n1) {
        if sd_vopc(dag, n1) == ISD.POISON || sd_vopc(dag, n0) == ISD.UNDEF return n0;
        return sd_get_node(dag, ISD.FREEZE, vt, n0);
    }
    // insert of an extracted vector into an undef/poison vector
    if sd_is_undef(dag, n0) && sd_vopc(dag, n1) == ISD.EXTRACT_SUBVECTOR && sd_op(dag, n1.node, 1) == n2 {
        n1vt := sd_vt(dag, n1);
        src_vt := sd_vt(dag, sd_op(dag, n1.node, 0));
        if src_vt == vt {
            // Need to ensure that result isn't more poisonous if skipping both the extract+insert.
            if sd_vopc(dag, n0) == ISD.POISON return sd_op(dag, n1.node, 0);
            ne := cast(s64) mvt_vector_num_elements(vt);
            sub := cast(s64) mvt_vector_num_elements(n1vt);
            if ne <= 64 {
                elt_mask := xl_db_mask(cast(s64) ins_idx + sub) & ~xl_db_mask(cast(s64) ins_idx);
                if sd_is_guaranteed_not_undef_or_poison(dag, sd_op(dag, n1.node, 0), ~elt_mask & xl_db_mask(ne), SD_POISON_ONLY) return sd_op(dag, n1.node, 0);
            }
        }
        if xl_is_null_constant(dag, n2) {
            if mvt_size_in_bits(vt) >= mvt_size_in_bits(src_vt) return sd_get_node(dag, ISD.INSERT_SUBVECTOR, vt, n0, sd_op(dag, n1.node, 0), n2);
            if mvt_size_in_bits(vt) <= mvt_size_in_bits(src_vt) return sd_get_node(dag, ISD.EXTRACT_SUBVECTOR, vt, sd_op(dag, n1.node, 0), n2);
        }
    }
    // insert_subvector(N0, extract_subvector(N0, N2), N2) --> N0
    if sd_vopc(dag, n1) == ISD.EXTRACT_SUBVECTOR && sd_op(dag, n1.node, 0) == n0 && sd_op(dag, n1.node, 1) == n2 return n0;
    // (the SPLAT_VECTOR folds: no SPLAT_VECTOR on x86's fixed-width vectors)
    // INSERT_SUBVECTOR UNDEF (BITCAST (EXTRACT_SUBVECTOR X, N2)) N2 -> BITCAST X (same element count and size)
    if sd_is_undef(dag, n0) && sd_vopc(dag, n1) == ISD.BITCAST && sd_vopc(dag, sd_op(dag, n1.node, 0)) == ISD.EXTRACT_SUBVECTOR {
        e := sd_op(dag, n1.node, 0);
        x := sd_op(dag, e.node, 0);
        if sd_op(dag, e.node, 1) == n2 && mvt_vector_num_elements(sd_vt(dag, x)) == mvt_vector_num_elements(vt) && mvt_size_in_bits(sd_vt(dag, x)) == mvt_size_in_bits(vt)
            return sd_get_bitcast(dag, vt, x);
    }
    // INSERT_SUBVECTOR (BITCAST N0) (BITCAST N1) N2 -> BITCAST (INSERT_SUBVECTOR N0 N1 N2)
    if sd_vopc(dag, n0) == ISD.BITCAST && sd_vopc(dag, n1) == ISD.BITCAST {
        cn0 := sd_op(dag, n0.node, 0); cn1 := sd_op(dag, n1.node, 0);
        c0vt := sd_vt(dag, cn0); c1vt := sd_vt(dag, cn1);
        if mvt_is_vector(c0vt) && mvt_is_vector(c1vt) && mvt_vector_element_type(c0vt) == mvt_vector_element_type(c1vt) &&
           mvt_vector_num_elements(c0vt) == mvt_vector_num_elements(vt) {
            ni := sd_get_node(dag, ISD.INSERT_SUBVECTOR, c0vt, cn0, cn1, n2);
            return sd_get_bitcast(dag, vt, ni);
        }
    }
    // INSERT_SUBVECTOR( INSERT_SUBVECTOR( Vec, SubOld, Idx ), SubNew, Idx ) --> INSERT_SUBVECTOR( Vec, SubNew, Idx )
    if sd_vopc(dag, n0) == ISD.INSERT_SUBVECTOR && sd_vt(dag, sd_op(dag, n0.node, 1)) == sd_vt(dag, n1) && sd_op(dag, n0.node, 2) == n2
        return sd_get_node(dag, ISD.INSERT_SUBVECTOR, vt, sd_op(dag, n0.node, 0), n1, n2);
    // insert_subvector undef, (insert_subvector undef, X, 0), 0 --> insert_subvector undef, X, 0
    if sd_is_undef(dag, n0) && sd_vopc(dag, n1) == ISD.INSERT_SUBVECTOR && sd_is_undef(dag, sd_op(dag, n1.node, 0)) &&
       xl_is_null_constant(dag, sd_op(dag, n1.node, 2)) && xl_is_null_constant(dag, n2)
        return sd_get_node(dag, ISD.INSERT_SUBVECTOR, vt, n0, sd_op(dag, n1.node, 1), n2);
    // insert_subvector(bitcast(v), bitcast(s), c1) -> bitcast(insert_subvector(v, s, c2))
    if (sd_is_undef(dag, n0) || sd_vopc(dag, n0) == ISD.BITCAST) && sd_vopc(dag, n1) == ISD.BITCAST {
        n0src := xl_peek_through_bitcasts(dag, n0);
        n1src := xl_peek_through_bitcasts(dag, n1);
        s0 := mvt_scalar_type(sd_vt(dag, n0src)); s1 := mvt_scalar_type(sd_vt(dag, n1src));
        if (sd_is_undef(dag, n0) || s0 == s1) && mvt_is_vector(sd_vt(dag, n0src)) && mvt_is_vector(sd_vt(dag, n1src)) {
            ne := cast(u64) mvt_vector_num_elements(vt);
            esz := cast(u64) mvt_size_in_bits(mvt_scalar_type(vt));
            s1sz := cast(u64) mvt_size_in_bits(s1);
            new_vt := MVT.INVALID_SIMPLE_VALUE_TYPE; new_idx: u64; have := false;
            if esz % s1sz == 0 {
                scale := esz / s1sz;
                new_vt = mvt_get_vector_vt(s1, cast(u32) (ne * scale)); new_idx = ins_idx * scale; have = true;
            } else if s1sz % esz == 0 {
                scale := s1sz / esz;
                if ne % scale == 0 && ins_idx % scale == 0 { new_vt = mvt_get_vector_vt(s1, cast(u32) (ne / scale)); new_idx = ins_idx / scale; have = true; }
            }
            if have && new_vt != .INVALID_SIMPLE_VALUE_TYPE && xl_cmb_has_operation(c, ISD.INSERT_SUBVECTOR, new_vt) {
                res := sd_get_bitcast(dag, new_vt, n0src);
                res = sd_get_node(dag, ISD.INSERT_SUBVECTOR, new_vt, res, n1src, sd_get_vector_idx_constant(dag, new_idx));
                return sd_get_bitcast(dag, vt, res);
            }
        }
    }
    // Canonicalize: (insert_subvector (insert_subvector A, Idx0), Idx1) -> (insert_subvector (insert_subvector A, Idx1), Idx0)
    if sd_vopc(dag, n0) == ISD.INSERT_SUBVECTOR && sd_value_has_one_use(dag, n0) && sd_vt(dag, n1) == sd_vt(dag, sd_op(dag, n0.node, 1)) {
        other := xl_subvector_index(dag, sd_op(dag, n0.node, 2));
        if ins_idx < other {
            new_op := sd_get_node(dag, ISD.INSERT_SUBVECTOR, vt, sd_op(dag, n0.node, 0), n1, n2);
            xl_cmb_add(c, new_op.node);
            saved := dag.cur_order; dag.cur_order = dag.n_order[n0.node]; defer dag.cur_order = saved;   // SDLoc(N0)
            return sd_get_node(dag, ISD.INSERT_SUBVECTOR, vt, new_op, sd_op(dag, n0.node, 1), sd_op(dag, n0.node, 2));
        }
    }
    // If the input vector is a concatenation and the insert is wholly contained in one of its operands, push the
    // insertion into that operand.
    if sd_vopc(dag, n0) == ISD.CONCAT_VECTORS && sd_value_has_one_use(dag, n0) {
        cvt := sd_vt(dag, sd_op(dag, n0.node, 0));
        ins_vt := sd_vt(dag, n1);
        factor := cast(u64) mvt_vector_num_elements(cvt);
        cidx := ins_idx / factor;
        rel := ins_idx - cidx * factor;
        if rel == 0 && cvt == ins_vt {
            ops := NewArray(sd_nops(dag, n0.node), SDValue,, allocator = temp);
            for i: 0..ops.count - 1 ops[i] = sd_op(dag, n0.node, cast(u32) i);
            ops[cidx] = n1;
            return sd_get_concat_vectors(dag, vt, ops);
        }
        if xl_cmb_has_operation(c, ISD.INSERT_SUBVECTOR, cvt) {
            n_cop := cast(u64) mvt_vector_num_elements(cvt);
            n_ins := cast(u64) mvt_vector_num_elements(ins_vt);
            if rel % n_ins == 0 && rel + n_ins <= n_cop {
                ops := NewArray(sd_nops(dag, n0.node), SDValue,, allocator = temp);
                for i: 0..ops.count - 1 ops[i] = sd_op(dag, n0.node, cast(u32) i);
                ops[cidx] = sd_get_insert_subvector(dag, ops[cidx], n1, rel);
                return sd_get_concat_vectors(dag, vt, ops);
            }
        }
    }
    // Simplify source operands based on insertion.
    ne := cast(s64) mvt_vector_num_elements(vt);
    if ne <= 64 && xl_cmb_simplify_demanded_vector_elts(c, .{n, 0}, xl_db_mask(ne), false) return .{n, 0};
    return SD_NULL;
}
