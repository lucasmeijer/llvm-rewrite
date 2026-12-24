// DAGTypeLegalizer for vector types: widening (v2f32 -> v4f32, v2i32 -> v4i32, ...) and splitting (v8f32 ->
// 2 x v4f32, ...). Ports (a subset of) llvm/lib/CodeGen/SelectionDAG/LegalizeVectorTypes.cpp: WidenVectorResult /
// WidenVectorOperand (Binary, Unary, LOAD via GenWidenVectorLoads, STORE via GenWidenVectorStores, BUILD_VECTOR,
// INSERT/EXTRACT_VECTOR_ELT, VECTOR_SHUFFLE, BITCAST, CONCAT_VECTORS, EXTRACT_SUBVECTOR, SELECT, conversions by
// unrolling) and SplitVectorResult / SplitVectorOperand (the same node kinds). Node kinds outside this list fail
// loudly. The widened and split values live in tl.widened / tl.expanded_lo/hi (keyed by value), like LLVM's
// WidenedVectors / SplitVectors maps.

xl_get_widened :: (tl: *Xl_Type_Legalizer, v: SDValue) -> SDValue {
    found, w := table_find(*tl.widened, xl_vkey(v));
    if !found xl_fatal(tprint("type legalizer: operand % of % was not widened", v.res, isd_node_name(sd_opc(tl.dag, v.node))));
    return xl_tl_remap(tl, w);
}
// SetWidenedVector
xl_set_widened :: (tl: *Xl_Type_Legalizer, from: SDValue, to: SDValue) {
    r := xl_tl_analyze_new_value(tl, to);
    table_set(*tl.widened, xl_vkey(from), r);
    tl.changed = true;
}
// SetScalarizedVector
xl_set_scalarized :: (tl: *Xl_Type_Legalizer, from: SDValue, to: SDValue) {
    r := xl_tl_analyze_new_value(tl, to);
    table_set(*tl.scalarized, xl_vkey(from), r);
    tl.changed = true;
}

xl_is_elementwise_binop :: (opc: u32) -> bool {
    OPS :: u32.[ISD.ADD, ISD.SUB, ISD.MUL, ISD.AND, ISD.OR, ISD.XOR, ISD.SHL, ISD.SRA, ISD.SRL, ISD.FADD, ISD.FSUB,
                ISD.FMUL, ISD.FDIV, ISD.FREM, ISD.SMIN, ISD.SMAX, ISD.UMIN, ISD.UMAX, ISD.FMINNUM, ISD.FMAXNUM,
                ISD.FMINIMUM, ISD.FMAXIMUM, ISD.MULHU, ISD.MULHS, ISD.UADDSAT, ISD.SADDSAT, ISD.USUBSAT, ISD.SSUBSAT,
                ISD.FCOPYSIGN, ISD.ROTL, ISD.ROTR, ISD.ABDS, ISD.ABDU, ISD.AVGFLOORU, ISD.AVGCEILU];
    for OPS if it == opc return true;
    return false;
}
xl_is_elementwise_unop :: (opc: u32) -> bool {
    OPS :: u32.[ISD.FNEG, ISD.FABS, ISD.FSQRT, ISD.FCEIL, ISD.FFLOOR, ISD.FTRUNC, ISD.FRINT, ISD.FNEARBYINT,
                ISD.FROUND, ISD.FROUNDEVEN, ISD.ABS, ISD.CTPOP, ISD.CTLZ, ISD.CTTZ, ISD.BSWAP, ISD.BITREVERSE,
                ISD.FREEZE, ISD.FCANONICALIZE, ISD.ABS_MIN_POISON];
    for OPS if it == opc return true;
    return false;
}
xl_is_conversion :: (opc: u32) -> bool {
    OPS :: u32.[ISD.SINT_TO_FP, ISD.UINT_TO_FP, ISD.FP_TO_SINT, ISD.FP_TO_UINT, ISD.FP_EXTEND, ISD.FP_ROUND,
                ISD.SIGN_EXTEND, ISD.ZERO_EXTEND, ISD.ANY_EXTEND, ISD.TRUNCATE];
    for OPS if it == opc return true;
    return false;
}

// SelectionDAG::UnrollVectorOp: scalarize a one-result vector node into ResNE elements (undef padding)
sd_unroll_vector_op :: (dag: *Sel_Dag, n: u32, res_ne: u32) -> SDValue {
    vt := sd_node_vt(dag, n, 0);
    ne := mvt_vector_num_elements(vt);
    evt := mvt_vector_element_type(vt);
    opc := sd_opc(dag, n);
    out_n := ifx res_ne == 0 then ne else res_ne;
    elts := NewArray(out_n, SDValue,, allocator = temp);
    for i: 0..out_n - 1 {
        if i >= ne { elts[i] = sd_get_undef(dag, evt); continue; }
        ops := NewArray(sd_nops(dag, n), SDValue,, allocator = temp);
        for j: 0..sd_nops(dag, n) - 1 {
            o := sd_op(dag, n, j);
            ovt := sd_vt(dag, o);
            if mvt_is_vector(ovt) ops[j] = sd_get_extract_vector_elt(dag, mvt_vector_element_type(ovt), o, cast(u64) i);
            else ops[j] = o;
        }
        if opc == ISD.FP_ROUND ops[1] = sd_op(dag, n, 1);
        if (opc == ISD.SHL || opc == ISD.SRA || opc == ISD.SRL) && sd_vt(dag, ops[1]) != xl_shift_amount_ty(evt)
            ops[1] = sd_get_zext_or_trunc(dag, ops[1], xl_shift_amount_ty(evt));
        elts[i] = sd_get_node_flags(dag, ifx opc == ISD.VSELECT then cast(u32) ISD.SELECT else opc, evt, ops, dag.n_flags[n]);
    }
    rvt := mvt_get_vector_vt(evt, out_n);
    return sd_get_build_vector(dag, rvt, elts);
}

// GenWidenVectorLoads: load the memory width as one legal scalar (i64 / i32) into the low element, bitcast
xl_gen_widen_vector_load :: (tl: *Xl_Type_Legalizer, n: u32, wvt: MVT) -> SDValue, SDValue {
    dag := tl.dag;
    if sd_load_ext_type(dag, n) != ISD.NON_EXTLOAD xl_fatal("unsupported: widening an extending vector load");
    if sd_indexed_mode(dag, n) != 0 xl_fatal("unsupported: indexed vector load");
    vt := sd_node_vt(dag, n, 0);
    bits := mvt_size_in_bits(vt);
    if bits > 64 && mvt_size_in_bits(wvt) >= 128 { v, ch := xl_gen_widen_vector_load_chunks(tl, n, wvt); return v, ch; }
    if bits != 64 && bits != 32 && bits != 16 xl_fatal(tprint("unsupported: widening a % load", mvt_name(vt)));
    svt := mvt_get_integer_vt(bits);
    l := sd_get_load(dag, svt, sd_op(dag, n, 0), sd_op(dag, n, 1), dag.n_mmo[n]);
    if bits == 16 {
        ext := sd_get_node(dag, ISD.ANY_EXTEND, .i32, l);
        v := sd_get_node(dag, ISD.SCALAR_TO_VECTOR, .v4i32, ext);
        return xl_bitcast(dag, wvt, v), SDValue.{l.node, 1};
    }
    ivt := mvt_get_vector_vt(svt, 128 / bits);
    v := sd_get_node(dag, ISD.SCALAR_TO_VECTOR, ivt, l);
    return xl_bitcast(dag, wvt, v), SDValue.{l.node, 1};
}

// WidenVectorResult
xl_widen_vector_result :: (tl: *Xl_Type_Legalizer, n: u32, r: u32) {
    dag := tl.dag;
    opc := sd_opc(dag, n);
    vt := sd_node_vt(dag, n, r);
    wvt := xl_tl_nvt(tl, vt);
    ne := mvt_vector_num_elements(vt);
    wne := mvt_vector_num_elements(wvt);
    evt := mvt_vector_element_type(vt);
    res: SDValue;
    if opc == ISD.MERGE_VALUES {
        // WidenVecRes_MERGE_VALUES: DisintegrateMERGE_VALUES, then the operand's widened vector
        for j: 0..sd_nvals(dag, n) - 1 if j != r xl_replace_value(tl, .{n, j}, sd_op(dag, n, j));
        o := sd_op(dag, n, r);
        if xl_tl_type_action(tl, sd_vt(dag, o)) != TA_WIDEN_VECTOR xl_fatal("unsupported: MERGE_VALUES operand not widened");
        xl_set_widened(tl, .{n, r}, xl_get_widened(tl, o));
        return;
    }
    if opc == ISD.UNDEF res = sd_get_undef(dag, wvt);
    else if opc == ISD.POISON res = sd_get_poison(dag, wvt);
    else if opc == ISD.BUILD_VECTOR {
        ops := NewArray(wne, SDValue,, allocator = temp);
        for i: 0..wne - 1 ops[i] = ifx i < ne then sd_op(dag, n, i) else sd_get_undef(dag, sd_vt(dag, sd_op(dag, n, 0)));
        res = sd_get_build_vector(dag, wvt, ops);
    } else if opc == ISD.INSERT_VECTOR_ELT {
        res = sd_get_node(dag, ISD.INSERT_VECTOR_ELT, wvt, xl_get_widened(tl, sd_op(dag, n, 0)), sd_op(dag, n, 1), sd_op(dag, n, 2));
    } else if opc == ISD.VECTOR_SHUFFLE {
        m := sd_shuffle_mask(dag, n);
        nm := NewArray(wne, s32,, allocator = temp);
        for i: 0..wne - 1 {
            nm[i] = -1;
            if i >= ne continue;
            idx := m[i];
            if idx < 0 continue;
            nm[i] = ifx idx < cast(s32) ne then idx else idx - cast(s32) ne + cast(s32) wne;
        }
        res = sd_get_vector_shuffle(dag, wvt, xl_get_widened(tl, sd_op(dag, n, 0)), xl_get_widened(tl, sd_op(dag, n, 1)), nm);
    } else if opc == ISD.LOAD {
        v, ch := xl_gen_widen_vector_load(tl, n, wvt);
        xl_replace_value(tl, .{n, 1}, ch);
        res = v;
    } else if xl_is_elementwise_binop(opc) {
        if opc == ISD.SDIV || opc == ISD.UDIV || opc == ISD.SREM || opc == ISD.UREM xl_fatal("unsupported: widening a vector division");
        a := xl_get_widened(tl, sd_op(dag, n, 0));
        b := xl_get_widened(tl, sd_op(dag, n, 1));
        res = sd_get_node_flags(dag, opc, wvt, .[a, b], dag.n_flags[n]);
    } else if opc == ISD.FMA || opc == ISD.FMAD {
        res = sd_get_node_flags(dag, opc, wvt, .[xl_get_widened(tl, sd_op(dag, n, 0)), xl_get_widened(tl, sd_op(dag, n, 1)), xl_get_widened(tl, sd_op(dag, n, 2))], dag.n_flags[n]);
    } else if opc == ISD.SDIV || opc == ISD.UDIV || opc == ISD.SREM || opc == ISD.UREM {
        res = sd_unroll_vector_op(tl.dag, n, wne);   // WidenVecRes_BinaryCanTrap: no wider safe op -> unroll
    } else if xl_is_elementwise_unop(opc) {
        res = sd_get_node_flags(dag, opc, wvt, .[xl_get_widened(tl, sd_op(dag, n, 0))], dag.n_flags[n]);
    } else if xl_is_conversion(opc) {
        // WidenVecRes_Convert: same element count after widening the input -> one wide op, else unroll
        in_op := sd_op(dag, n, 0);
        in_vt := sd_vt(dag, in_op);
        in_a := xl_tl_type_action(tl, in_vt);
        // Handle the case of ZERO_EXTEND where the promoted InVT element size does not equal that of WidenVT.
        if opc == ISD.ZERO_EXTEND && in_a == TA_PROMOTE_INTEGER &&
           mvt_size_in_bits(mvt_vector_element_type(xl_tl_nvt(tl, in_vt))) != mvt_size_in_bits(evt) {
            in_op = xl_zext_promoted(tl, in_op);
            in_vt = sd_vt(dag, in_op);
            in_a = xl_tl_type_action(tl, in_vt);
            if mvt_size_in_bits(evt) < mvt_size_in_bits(mvt_vector_element_type(in_vt)) opc = ISD.TRUNCATE;
        }
        // X86TargetLowering::ReplaceNodeResults: v2f64 -> v2f32 is VFPROUND to v4f32 (CVTPD2PS), v2f64 -> v2i32 is
        // CVTTP2SI to v4i32 (CVTTPD2DQ)
        if opc == ISD.FP_ROUND && vt == .v2f32 && in_vt == .v2f64 && in_a == TA_LEGAL {
            res = sd_get_node(dag, X86ISD.VFPROUND, .v4f32, in_op);
        } else if opc == ISD.TRUNCATE && vt == .v2i32 && in_vt == .v2i64 && in_a == TA_LEGAL {
            // X86 ReplaceNodeResults (TRUNCATE to a widened 128-bit type, i64 -> i32 elements): a shuffle of the
            // input's even dwords
            res = sd_get_vector_shuffle(dag, .v4i32, xl_bitcast(dag, .v4i32, in_op), sd_get_undef(dag, .v4i32), .[0, 2, -1, -1]);
        } else if opc == ISD.FP_TO_SINT && vt == .v2i32 && in_vt == .v2f64 && in_a == TA_LEGAL {
            res = sd_get_node(dag, X86ISD.CVTTP2SI, .v4i32, in_op);
        } else if opc == ISD.FP_TO_UINT && vt == .v2i32 && in_vt == .v2f64 && in_a == TA_LEGAL && !st_hasAVX512(tl.st) {
            // ReplaceNodeResults: unsigned v2f64 -> v2i32 without AVX-512 is expandFP_TO_UINT_SSE to v4i32
            res = xl_expand_fp_to_uint_sse(dag, tl.st, .v4i32, in_op);
        } else if in_a == TA_WIDEN_VECTOR && mvt_vector_num_elements(xl_tl_nvt(tl, in_vt)) == wne {
            w := xl_get_widened(tl, in_op);
            if opc == ISD.FP_ROUND res = sd_get_node(dag, opc, wvt, w, sd_op(dag, n, 1));
            else res = sd_get_node_flags(dag, opc, wvt, .[w], dag.n_flags[n]);
        } else {
            // (LLVM first tries widening/concatenating the input to a matching element count; unrolling into
            // scalar ops on the elements of the legal / split input gives the same values)
            if in_a != TA_LEGAL && in_a != TA_SPLIT_VECTOR && in_a != TA_WIDEN_VECTOR
                xl_fatal(tprint("unsupported: widening % with a % input (type action %)", isd_node_name(opc), mvt_name(in_vt), in_a));
            if in_op != sd_op(dag, n, 0) {
                // (the promoted input: unroll the replacement conversion)
                tmp := sd_get_node(dag, opc, vt, in_op);
                res = sd_unroll_vector_op(tl.dag, tmp.node, wne);
            } else res = sd_unroll_vector_op(tl.dag, n, wne);
        }
    } else if opc == ISD.SETCC {
        // WidenVecRes_SETCC: compare the widened operands (they must widen to the same element count)
        in_vt := sd_vt(dag, sd_op(dag, n, 0));
        if xl_tl_type_action(tl, in_vt) != TA_WIDEN_VECTOR || mvt_vector_num_elements(xl_tl_nvt(tl, in_vt)) != wne
            xl_fatal(tprint("unsupported: widening a % SETCC of % operands", mvt_name(vt), mvt_name(in_vt)));
        a := xl_get_widened(tl, sd_op(dag, n, 0));
        b := xl_get_widened(tl, sd_op(dag, n, 1));
        res = sd_get_setcc(dag, wvt, a, b, sd_cond_code(dag, sd_op(dag, n, 2)), dag.n_flags[n]);
    } else if opc == ISD.VSELECT {
        // WidenVecRes_Select: a widened mask, or WidenVSELECTMask for a SETCC mask (compare the widened operands
        // in the target's setcc result type)
        c := sd_op(dag, n, 0);
        cvt := sd_vt(dag, c);
        mask: SDValue;
        if xl_tl_type_action(tl, cvt) == TA_WIDEN_VECTOR mask = xl_get_widened(tl, c);
        else if sd_opc(dag, c.node) == ISD.SETCC {
            ovt := sd_vt(dag, sd_op(dag, c.node, 0));
            // (WidenVSELECTMask's mask conversion for differently shaped compares, convertMask, is not ported:
            // those are unrolled below)
            if xl_tl_type_action(tl, ovt) == TA_WIDEN_VECTOR && mvt_vector_num_elements(xl_tl_nvt(tl, ovt)) == wne {
                a := xl_get_widened(tl, sd_op(dag, c.node, 0));
                b := xl_get_widened(tl, sd_op(dag, c.node, 1));
                mvt := xl_setcc_result_type(tl.st, sd_vt(dag, a));
                mask = sd_get_setcc(dag, mvt, a, b, sd_cond_code(dag, sd_op(dag, c.node, 2)), dag.n_flags[c.node]);
            }
        }
        if sd_is_null(mask) res = sd_unroll_vector_op(tl.dag, n, wne);   // (ModifyToType of a promoted mask: unrolled instead)
        else res = sd_get_node(dag, ISD.VSELECT, wvt, mask, xl_get_widened(tl, sd_op(dag, n, 1)), xl_get_widened(tl, sd_op(dag, n, 2)));
    } else if opc == ISD.SELECT {
        res = sd_get_node(dag, ISD.SELECT, wvt, sd_op(dag, n, 0), xl_get_widened(tl, sd_op(dag, n, 1)), xl_get_widened(tl, sd_op(dag, n, 2)));
    } else if opc == ISD.BITCAST {
        in_op := sd_op(dag, n, 0);
        in_vt := sd_vt(dag, in_op);
        in_a := xl_tl_type_action(tl, in_vt);
        if in_a == TA_WIDEN_VECTOR && mvt_size_in_bits(xl_tl_nvt(tl, in_vt)) == mvt_size_in_bits(wvt) {
            res = xl_bitcast(dag, wvt, xl_get_widened(tl, in_op));
        } else if in_a == TA_LEGAL && !mvt_is_vector(in_vt) && mvt_size_in_bits(wvt) % mvt_size_in_bits(in_vt) == 0 {
            // a legal scalar: SCALAR_TO_VECTOR into a vector of that scalar, then bitcast
            nivt := mvt_get_vector_vt(in_vt, mvt_size_in_bits(wvt) / mvt_size_in_bits(in_vt));
            if nivt == .INVALID_SIMPLE_VALUE_TYPE || !xl_is_type_legal(tl.st, nivt) xl_fatal("unsupported: widening a BITCAST");
            res = xl_bitcast(dag, wvt, sd_get_node(dag, ISD.SCALAR_TO_VECTOR, nivt, in_op));
        } else xl_fatal(tprint("unsupported: widening a BITCAST from %", mvt_name(in_vt)));
    } else if opc == ISD.EXTRACT_SUBVECTOR {
        in_op := sd_op(dag, n, 0);
        idx := dag.n_aux[sd_op(dag, n, 1).node];
        if sd_vt(dag, in_op) == wvt && idx == 0 res = in_op;
        else {
            in_vt := sd_vt(dag, in_op);
            if xl_tl_type_action(tl, in_vt) == TA_WIDEN_VECTOR { in_op = xl_get_widened(tl, in_op); in_vt = sd_vt(dag, in_op); }
            ops := NewArray(wne, SDValue,, allocator = temp);
            for i: 0..wne - 1 {
                if i < ne ops[i] = sd_get_extract_vector_elt(dag, evt, in_op, idx + i);
                else ops[i] = sd_get_undef(dag, evt);
            }
            res = sd_get_build_vector(dag, wvt, ops);
        }
    } else if opc == ISD.CONCAT_VECTORS {
        // WidenVecRes_CONCAT_VECTORS: element-wise build
        ops: [..] SDValue; ops.allocator = temp;
        for j: 0..sd_nops(dag, n) - 1 {
            o := sd_op(dag, n, j);
            ovt := sd_vt(dag, o);
            src := o;
            if xl_tl_type_action(tl, ovt) == TA_WIDEN_VECTOR src = xl_get_widened(tl, o);
            for k: 0..mvt_vector_num_elements(ovt) - 1 array_add(*ops, sd_get_extract_vector_elt(dag, evt, src, k));
        }
        while ops.count < cast(s64) wne array_add(*ops, sd_get_undef(dag, evt));
        res = sd_get_build_vector(dag, wvt, ops);
    } else {
        xl_fatal(tprint("unsupported: widening the % result of % (vector type legalization)", mvt_name(vt), isd_node_name(opc)));
    }
    xl_set_widened(tl, .{n, r}, res);
}

// WidenVectorOperand
xl_widen_vector_operand :: (tl: *Xl_Type_Legalizer, n: u32, op_no: u32) -> bool {
    dag := tl.dag;
    opc := sd_opc(dag, n);
    ops := sd_node_ops(dag, n);
    op := ops[op_no];
    w := xl_get_widened(tl, op);
    vt := sd_vt(dag, op);
    evt := mvt_vector_element_type(vt);
    ne := mvt_vector_num_elements(vt);
    res: SDValue;
    if opc == ISD.INSERT_SUBVECTOR && op_no == 1 {
        // WidenVecOp_INSERT_SUBVECTOR
        rvt := sd_node_vt(dag, n, 0);
        in_vec := ops[0];
        idx := dag.n_aux[ops[2].node];
        // If we statically know that VT can fit SubVT, the indices are valid.
        indices_valid := mvt_size_in_bits(rvt) >= mvt_size_in_bits(sd_vt(dag, w));
        if indices_valid && sd_is_undef(dag, in_vec) && idx == 0 {
            res = sd_get_node(dag, ISD.INSERT_SUBVECTOR, rvt, in_vec, w, ops[2]);
        } else {
            if !indices_valid xl_fatal("unsupported: widening an INSERT_SUBVECTOR whose widened operand does not fit");
            // If the operands can't be widened legally, just replace the INSERT_SUBVECTOR with a series of
            // INSERT_VECTOR_ELT
            ins := in_vec;
            for i: 0..cast(u64) ne - 1 {
                e := sd_get_node(dag, ISD.EXTRACT_VECTOR_ELT, mvt_vector_element_type(rvt), w, sd_get_vector_idx_constant(dag, i));
                ins = sd_get_node(dag, ISD.INSERT_VECTOR_ELT, rvt, ins, e, sd_get_vector_idx_constant(dag, i + idx));
            }
            res = ins;
        }
    } else if opc == ISD.STORE {
        // GenWidenVectorStores: store the low memory-width bits as one scalar
        assert(op_no == 1);
        if sd_is_trunc_store(dag, n) xl_fatal("unsupported: widening a truncating vector store");
        bits := mvt_size_in_bits(vt);
        if bits > 64 && mvt_size_in_bits(sd_vt(dag, w)) >= 128 {
            // GenWidenVectorStores for odd sizes: 128-bit chunk stores, element stores for the tail
            evt := mvt_vector_element_type(vt);
            ebytes := cast(u64) mvt_store_size(evt);
            ne := cast(u64) mvt_vector_num_elements(vt);
            ptr := ops[2];
            base_m := dag.mmos[dag.n_mmo[n]];
            stores: [..] SDValue; stores.allocator = temp;
            i: u64 = 0;
            wvt := sd_vt(dag, w);
            cvt := mvt_get_vector_vt(evt, 128 / mvt_size_in_bits(evt));
            ce := cast(u64) mvt_vector_num_elements(cvt);
            while i < ne {
                off := i * ebytes;
                p := ifx off == 0 then ptr else sd_get_node(dag, ISD.ADD, sd_vt(dag, ptr), ptr, sd_get_constant(dag, off, sd_vt(dag, ptr)));
                m := base_m; m.offset += cast(s64) off;
                a := base_m.align; while a > 1 && (off % a) != 0 a /= 2;
                m.align = a;
                if i + ce <= ne {
                    m.size = 16;
                    piece := ifx wvt == cvt then w else sd_get_extract_subvector(dag, cvt, w, i);
                    array_add(*stores, sd_get_store(dag, ops[0], piece, p, sd_new_mmo(dag, m)));
                    i += ce;
                } else {
                    m.size = ebytes;
                    array_add(*stores, sd_get_store(dag, ops[0], sd_get_extract_vector_elt(dag, evt, w, i), p, sd_new_mmo(dag, m)));
                    i += 1;
                }
            }
            xl_replace_value(tl, .{n, 0}, sd_get_token_factor(dag, stores));
            return false;
        }
        if bits != 64 && bits != 32 && bits != 16 xl_fatal(tprint("unsupported: widening a % store", mvt_name(vt)));
        svt := mvt_get_integer_vt(bits);
        ivt := mvt_get_vector_vt(svt, 128 / bits);
        e := sd_get_extract_vector_elt(dag, svt, xl_bitcast(dag, ivt, w), 0);
        st := sd_get_store(dag, ops[0], e, ops[2], dag.n_mmo[n]);
        xl_replace_value(tl, .{n, 0}, st);
        return false;
    } else if opc == ISD.EXTRACT_VECTOR_ELT {
        res = sd_get_node(dag, ISD.EXTRACT_VECTOR_ELT, sd_node_vt(dag, n, 0), w, ops[1]);
    } else if opc == ISD.CONCAT_VECTORS {
        // WidenVecOp_CONCAT_VECTORS: if the widened operand type is the concat's type and all but the first
        // operand are undef, use the widened operand; otherwise a BUILD_VECTOR of the widened inputs' elements
        // (which DAGCombiner's visitBUILD_VECTOR turns back into shuffles).
        rvt := sd_node_vt(dag, n, 0);
        wvt := sd_vt(dag, w);
        rest_undef := true;
        for j: 1..sd_nops(dag, n) - 1 if !sd_is_undef(dag, ops[j]) { rest_undef = false; break; }
        if rvt == wvt && rest_undef {
            res = xl_get_widened(tl, ops[0]);
        } else {
            elts: [..] SDValue; elts.allocator = temp;
            for j: 0..sd_nops(dag, n) - 1 {
                o := ops[j];
                src := ifx xl_tl_type_action(tl, sd_vt(dag, o)) == TA_WIDEN_VECTOR then xl_get_widened(tl, o) else o;
                for k: 0..mvt_vector_num_elements(sd_vt(dag, o)) - 1 array_add(*elts, sd_get_extract_vector_elt(dag, evt, src, k));
            }
            res = sd_get_build_vector(dag, rvt, elts);
        }
    } else if opc == ISD.EXTRACT_SUBVECTOR {
        rvt := sd_node_vt(dag, n, 0);
        idx := dag.n_aux[ops[1].node];
        elts := NewArray(mvt_vector_num_elements(rvt), SDValue,, allocator = temp);
        for i: 0..elts.count - 1 elts[i] = sd_get_extract_vector_elt(dag, evt, w, idx + cast(u64) i);
        res = sd_get_build_vector(dag, rvt, elts);
    } else if opc == ISD.BITCAST {
        rvt := sd_node_vt(dag, n, 0);
        bits := mvt_size_in_bits(vt);
        if !mvt_is_vector(rvt) && mvt_size_in_bits(rvt) == bits && (bits == 64 || bits == 32) {
            ivt := mvt_get_vector_vt(rvt, mvt_size_in_bits(sd_vt(dag, w)) / bits);
            if ivt == .INVALID_SIMPLE_VALUE_TYPE || !xl_is_type_legal(tl.st, ivt) xl_fatal("unsupported: BITCAST of a widened vector");
            res = sd_get_extract_vector_elt(dag, rvt, xl_bitcast(dag, ivt, w), 0);
        } else xl_fatal(tprint("unsupported: BITCAST of a widened % to %", mvt_name(vt), mvt_name(rvt)));
    } else if opc == ISD.SINT_TO_FP && sd_node_vt(dag, n, 0) == .v2f64 && sd_vt(dag, w) == .v4i32 {
        // X86 LowerSINT_TO_FP / WidenVecOp_Convert: v2i32 -> v2f64 is CVTSI2P of the widened v4i32 (CVTDQ2PD)
        res = sd_get_node(dag, X86ISD.CVTSI2P, .v2f64, w);
    } else if opc == ISD.FP_EXTEND && sd_node_vt(dag, n, 0) == .v2f64 && sd_vt(dag, w) == .v4f32 {
        // X86 LowerFP_EXTEND: v2f32 -> v2f64 is VFPEXT of the widened v4f32 (CVTPS2PD)
        res = sd_get_node(dag, X86ISD.VFPEXT, .v2f64, w);
    } else if (opc == ISD.SIGN_EXTEND || opc == ISD.ZERO_EXTEND || opc == ISD.ANY_EXTEND) &&
              mvt_size_in_bits(sd_vt(dag, w)) == mvt_size_in_bits(sd_node_vt(dag, n, 0)) && mvt_size_in_bits(sd_vt(dag, w)) == 128 &&
              !st_hasSSE41(tl.st) && (sd_vt(dag, w) == .v4i32 || (opc != ISD.ANY_EXTEND && (sd_vt(dag, w) == .v8i16 || sd_vt(dag, w) == .v16i8))) {
        // (only v4i32 inputs: the v8i16 / v16i8 shuffles these expansions need, lowerShuffleAsZeroOrAnyExtend and
        //  friends, are not ported; those inputs are still unrolled)
        // WidenVecOp_EXTEND: *_EXTEND_VECTOR_INREG of the widened input, expanded right away the way SSE2 x86 does it
        // (LowerEXTEND_VECTOR_INREG for sign, VectorLegalizer::ExpandZERO/ANY_EXTEND_VECTOR_INREG for the others)
        res = xl_extend_vector_inreg(dag, opc, sd_node_vt(dag, n, 0), w);
    } else if xl_is_conversion(opc) || xl_is_elementwise_binop(opc) || xl_is_elementwise_unop(opc) || opc == ISD.SETCC {
        // WidenVecOp_Convert / the generic fallback: unroll (the result type is legal)
        rvt := sd_node_vt(dag, n, 0);
        if opc == ISD.SETCC xl_fatal("unsupported: SETCC with widened vector operands");
        res = sd_unroll_vector_op(tl.dag, n, 0);
        if sd_vt(dag, res) != rvt xl_fatal("unsupported: unrolled vector op type mismatch");
    } else if opc == ISD.CopyToReg {
        xl_fatal("unsupported: CopyToReg of an illegal vector type");
    } else if opc >= ISD.VECREDUCE_ADD && opc <= ISD.VECREDUCE_UMIN {
        res = xl_widen_vecop_vecreduce(dag, n, w, ne);   // xl_vecreduce.jai
    } else {
        xl_fatal(tprint("unsupported: widening operand % of % (vector type legalization)", op_no, isd_node_name(opc)));
    }
    // If the result is N, the sub-method updated N in place. Tell the legalizer core about this.
    if res.node == n return true;
    // Update the DAG with the new node.
    xl_replace_value(tl, .{n, 0}, res);
    return false;
}

// ---------------------------------------------------------------- splitting

xl_get_split :: (tl: *Xl_Type_Legalizer, v: SDValue) -> SDValue, SDValue {
    found, lo := table_find(*tl.expanded_lo, xl_vkey(v));
    if !found xl_fatal(tprint("type legalizer: operand % of % was not split", v.res, isd_node_name(sd_opc(tl.dag, v.node))));
    _, hi := table_find(*tl.expanded_hi, xl_vkey(v));
    return xl_tl_remap(tl, lo), xl_tl_remap(tl, hi);
}
// GetSplitVector for an operand that may be legal (EXTRACT_SUBVECTOR halves) or split
xl_split_any :: (tl: *Xl_Type_Legalizer, v: SDValue, half_vt: MVT) -> SDValue, SDValue {
    dag := tl.dag;
    if xl_tl_type_action(tl, sd_vt(dag, v)) == TA_SPLIT_VECTOR { l, h := xl_get_split(tl, v); return l, h; }
    hn := cast(u64) mvt_vector_num_elements(half_vt);
    return sd_get_extract_subvector(dag, half_vt, v, 0), sd_get_extract_subvector(dag, half_vt, v, hn);
}
xl_half_vt :: (vt: MVT) -> MVT {
    return mvt_get_vector_vt(mvt_vector_element_type(vt), mvt_vector_num_elements(vt) / 2);
}

// SplitVectorResult
xl_split_vector_result :: (tl: *Xl_Type_Legalizer, n: u32, r: u32) {
    dag := tl.dag;
    opc := sd_opc(dag, n);
    vt := sd_node_vt(dag, n, r);
    hvt := xl_half_vt(vt);
    hn := mvt_vector_num_elements(hvt);
    evt := mvt_vector_element_type(vt);
    lo, hi: SDValue;
    if opc == ISD.MERGE_VALUES {
        // SplitVecRes_MERGE_VALUES
        for j: 0..sd_nvals(dag, n) - 1 if j != r xl_replace_value(tl, .{n, j}, sd_op(dag, n, j));
        l, h := xl_split_any(tl, sd_op(dag, n, r), hvt);
        xl_set_expanded(tl, .{n, r}, l, h);
        return;
    }
    if opc == ISD.UNDEF || opc == ISD.POISON { lo = sd_get_undef(dag, hvt); hi = lo; }
    else if opc == ISD.BUILD_VECTOR {
        ops := sd_node_ops(dag, n);
        lo = sd_get_build_vector(dag, hvt, array_view(ops, 0, hn));
        hi = sd_get_build_vector(dag, hvt, array_view(ops, hn, hn));
    } else if opc == ISD.CONCAT_VECTORS {
        ops := sd_node_ops(dag, n);
        if ops.count == 2 { lo = ops[0]; hi = ops[1]; }
        else {
            h := ops.count / 2;
            lo = sd_get_concat_vectors(dag, hvt, array_view(ops, 0, h));
            hi = sd_get_concat_vectors(dag, hvt, array_view(ops, h, h));
        }
    } else if opc == ISD.EXTRACT_SUBVECTOR {
        // SplitVecRes_EXTRACT_SUBVECTOR: both halves extracted from the (unsplit) source
        vec := sd_op(dag, n, 0);
        idx := dag.n_aux[sd_op(dag, n, 1).node];
        lo = sd_get_node(dag, ISD.EXTRACT_SUBVECTOR, hvt, vec, sd_op(dag, n, 1));
        hi = sd_get_node(dag, ISD.EXTRACT_SUBVECTOR, hvt, vec, sd_get_vector_idx_constant(dag, idx + cast(u64) hn));
    } else if opc == ISD.INSERT_VECTOR_ELT {
        l, h := xl_split_any(tl, sd_op(dag, n, 0), hvt);
        idx := sd_op(dag, n, 2);
        if !sd_is_constant(dag, idx) xl_fatal("unsupported: INSERT_VECTOR_ELT with a variable index into a split vector");
        c := dag.n_aux[idx.node];
        if c < hn { lo = sd_get_node(dag, ISD.INSERT_VECTOR_ELT, hvt, l, sd_op(dag, n, 1), idx); hi = h; }
        else { lo = l; hi = sd_get_node(dag, ISD.INSERT_VECTOR_ELT, hvt, h, sd_op(dag, n, 1), sd_get_vector_idx_constant(dag, c - hn)); }
    } else if opc == ISD.LOAD {
        if sd_load_ext_type(dag, n) != ISD.NON_EXTLOAD || sd_indexed_mode(dag, n) != 0 xl_fatal("unsupported: splitting an extending/indexed vector load");
        ch := sd_op(dag, n, 0); ptr := sd_op(dag, n, 1);
        m := dag.mmos[dag.n_mmo[n]];
        hbytes := cast(u64) mvt_store_size(hvt);
        m1 := m; m1.size = hbytes;
        m2 := m; m2.size = hbytes; m2.offset += cast(s64) hbytes;
        if m2.align > hbytes m2.align = hbytes;
        lo = sd_get_load(dag, hvt, ch, ptr, sd_new_mmo(dag, m1));
        p2 := sd_get_node(dag, ISD.ADD, sd_vt(dag, ptr), ptr, sd_get_constant(dag, hbytes, sd_vt(dag, ptr)));
        hi = sd_get_load(dag, hvt, ch, p2, sd_new_mmo(dag, m2));
        tf := sd_get_token_factor(dag, .[SDValue.{lo.node, 1}, SDValue.{hi.node, 1}]);
        xl_replace_value(tl, .{n, 1}, tf);
    } else if xl_is_elementwise_binop(opc) || opc == ISD.SDIV || opc == ISD.UDIV || opc == ISD.SREM || opc == ISD.UREM {
        al, ah := xl_split_any(tl, sd_op(dag, n, 0), hvt);
        bl, bh := xl_split_any(tl, sd_op(dag, n, 1), hvt);
        lo = sd_get_node_flags(dag, opc, hvt, .[al, bl], dag.n_flags[n]);
        hi = sd_get_node_flags(dag, opc, hvt, .[ah, bh], dag.n_flags[n]);
    } else if opc == ISD.FMA || opc == ISD.FMAD {
        al, ah := xl_split_any(tl, sd_op(dag, n, 0), hvt);
        bl, bh := xl_split_any(tl, sd_op(dag, n, 1), hvt);
        cl, ch := xl_split_any(tl, sd_op(dag, n, 2), hvt);
        lo = sd_get_node_flags(dag, opc, hvt, .[al, bl, cl], dag.n_flags[n]);
        hi = sd_get_node_flags(dag, opc, hvt, .[ah, bh, ch], dag.n_flags[n]);
    } else if xl_is_elementwise_unop(opc) || xl_is_conversion(opc) {
        in_op := sd_op(dag, n, 0);
        in_vt := sd_vt(dag, in_op);
        if !mvt_is_vector(in_vt) xl_fatal("unsupported: splitting a scalar-input vector op");
        ihvt := xl_half_vt(in_vt);
        il, ih := xl_split_any(tl, in_op, ihvt);
        if opc == ISD.FP_ROUND {
            lo = sd_get_node(dag, opc, hvt, il, sd_op(dag, n, 1));
            hi = sd_get_node(dag, opc, hvt, ih, sd_op(dag, n, 1));
        } else {
            lo = sd_get_node_flags(dag, opc, hvt, .[il], dag.n_flags[n]);
            hi = sd_get_node_flags(dag, opc, hvt, .[ih], dag.n_flags[n]);
        }
    } else if opc == ISD.SETCC {
        // SplitVecRes_SETCC
        in_vt := sd_vt(dag, sd_op(dag, n, 0));
        ihvt := xl_half_vt(in_vt);
        al, ah := xl_split_any(tl, sd_op(dag, n, 0), ihvt);
        bl, bh := xl_split_any(tl, sd_op(dag, n, 1), ihvt);
        lo = sd_get_setcc(dag, hvt, al, bl, sd_cond_code(dag, sd_op(dag, n, 2)), dag.n_flags[n]);
        hi = sd_get_setcc(dag, hvt, ah, bh, sd_cond_code(dag, sd_op(dag, n, 2)), dag.n_flags[n]);
    } else if opc == ISD.VSELECT {
        cl, ch := xl_split_any(tl, sd_op(dag, n, 0), xl_half_vt(sd_vt(dag, sd_op(dag, n, 0))));
        al, ah := xl_split_any(tl, sd_op(dag, n, 1), hvt);
        bl, bh := xl_split_any(tl, sd_op(dag, n, 2), hvt);
        lo = sd_get_node(dag, ISD.VSELECT, hvt, cl, al, bl);
        hi = sd_get_node(dag, ISD.VSELECT, hvt, ch, ah, bh);
    } else if opc == ISD.SELECT {
        al, ah := xl_split_any(tl, sd_op(dag, n, 1), hvt);
        bl, bh := xl_split_any(tl, sd_op(dag, n, 2), hvt);
        c := sd_op(dag, n, 0);
        if mvt_is_vector(sd_vt(dag, c)) xl_fatal("unsupported: splitting a SELECT with a vector condition");
        lo = sd_get_node(dag, ISD.SELECT, hvt, c, al, bl);
        hi = sd_get_node(dag, ISD.SELECT, hvt, c, ah, bh);
    } else if opc == ISD.VECTOR_SHUFFLE {
        // SplitVecRes_VECTOR_SHUFFLE (the BUILD_VECTOR fallback): each half from element extracts
        m := sd_shuffle_mask(dag, n);
        ne := cast(s32) mvt_vector_num_elements(vt);
        srcs: [4] SDValue;
        s0, s1 := xl_split_any(tl, sd_op(dag, n, 0), hvt);
        s2, s3 := xl_split_any(tl, sd_op(dag, n, 1), hvt);
        srcs[0] = s0; srcs[1] = s1; srcs[2] = s2; srcs[3] = s3;
        for half: 0..1 {
            ops := NewArray(hn, SDValue,, allocator = temp);
            for i: 0..hn - 1 {
                idx := m[half * cast(s64) hn + i];
                if idx < 0 { ops[i] = sd_get_undef(dag, evt); continue; }
                which := idx / cast(s32) hn;   // 0..3: lo/hi of op0, lo/hi of op1
                ops[i] = sd_get_extract_vector_elt(dag, evt, srcs[which], cast(u64) (idx % cast(s32) hn));
            }
            hv := sd_get_build_vector(dag, hvt, ops);
            if half == 0 lo = hv; else hi = hv;
        }
        _ = ne;
    } else if opc == ISD.BITCAST {
        in_op := sd_op(dag, n, 0);
        in_vt := sd_vt(dag, in_op);
        if !mvt_is_vector(in_vt) || xl_tl_type_action(tl, in_vt) != TA_SPLIT_VECTOR xl_fatal("unsupported: splitting a BITCAST");
        il, ih := xl_get_split(tl, in_op);
        lo = xl_bitcast(dag, hvt, il); hi = xl_bitcast(dag, hvt, ih);
    } else {
        xl_fatal(tprint("unsupported: splitting the % result of % (vector type legalization)", mvt_name(vt), isd_node_name(opc)));
    }
    xl_set_expanded(tl, .{n, r}, lo, hi);
}

// SplitVectorOperand
xl_split_vector_operand :: (tl: *Xl_Type_Legalizer, n: u32, op_no: u32) -> bool {
    dag := tl.dag;
    opc := sd_opc(dag, n);
    ops := sd_node_ops(dag, n);
    op := ops[op_no];
    vt := sd_vt(dag, op);
    hvt := xl_half_vt(vt);
    hn := cast(u64) mvt_vector_num_elements(hvt);
    evt := mvt_vector_element_type(vt);
    // See if the target wants to custom split this node (CustomLowerNode: X86's LowerTRUNCATE for a TRUNCATE whose
    // operand type is Custom).
    if opc == ISD.TRUNCATE && xl_operation_action(tl.st, ISD.TRUNCATE, vt) == LA_CUSTOM {
        r := xl_lower_truncate_illegal_types(dag, tl.st, n);
        if !sd_is_null(r) { xl_replace_value(tl, .{n, 0}, r); return false; }
    }
    lo, hi := xl_get_split(tl, op);
    res: SDValue;
    if opc == ISD.STORE {
        assert(op_no == 1);
        if sd_is_trunc_store(dag, n) || sd_indexed_mode(dag, n) != 0 xl_fatal("unsupported: splitting a truncating/indexed vector store");
        ptr := ops[2];
        m := dag.mmos[dag.n_mmo[n]];
        hbytes := cast(u64) mvt_store_size(hvt);
        m1 := m; m1.size = hbytes;
        m2 := m; m2.size = hbytes; m2.offset += cast(s64) hbytes;
        if m2.align > hbytes m2.align = hbytes;
        s1 := sd_get_store(dag, ops[0], lo, ptr, sd_new_mmo(dag, m1));
        p2 := sd_get_node(dag, ISD.ADD, sd_vt(dag, ptr), ptr, sd_get_constant(dag, hbytes, sd_vt(dag, ptr)));
        s2 := sd_get_store(dag, ops[0], hi, p2, sd_new_mmo(dag, m2));
        res = sd_get_token_factor(dag, .[s1, s2]);
    } else if opc == ISD.EXTRACT_VECTOR_ELT {
        idx := ops[1];
        rvt := sd_node_vt(dag, n, 0);
        if !sd_is_constant(dag, idx) {
            // SplitVecOp_EXTRACT_VECTOR_ELT, variable index: store the vector to a stack slot, load the element
            fi := xl_mfi_create_stack_object(cast(s64) mvt_store_size(vt), cast(u8) xl_log2(cast(s64) xl_abi_align(hvt)));
            ptr := sd_get_frame_index(dag, fi, .i64);
            hbytes := cast(u64) mvt_store_size(hvt);
            s1 := sd_get_store(dag, dag.entry, lo, ptr, xl_mmo_fixed_stack(dag, fi, 0, hvt, true));
            p2 := sd_get_node(dag, ISD.ADD, .i64, ptr, sd_get_constant(dag, hbytes, .i64));
            s2 := sd_get_store(dag, dag.entry, hi, p2, xl_mmo_fixed_stack(dag, fi, cast(s64) hbytes, hvt, true));
            ch := sd_get_token_factor(dag, .[s1, s2]);
            ep := xl_vector_element_pointer(dag, ptr, vt, idx);
            mmo := xl_mmo_fi_unknown_offset(dag, fi, evt, SD_MMO_LOAD);
            if rvt == evt res = sd_get_load(dag, evt, ch, ep, mmo);
            else res = sd_get_ext_load(dag, ISD.EXTLOAD, rvt, ch, ep, evt, mmo);
            xl_replace_value(tl, .{n, 0}, res);
            return false;
        }
        c := dag.n_aux[idx.node];
        if c < hn res = sd_get_node(dag, ISD.EXTRACT_VECTOR_ELT, rvt, lo, idx);
        else res = sd_get_node(dag, ISD.EXTRACT_VECTOR_ELT, rvt, hi, sd_get_vector_idx_constant(dag, c - hn));
    } else if opc == ISD.EXTRACT_SUBVECTOR {
        rvt := sd_node_vt(dag, n, 0);
        c := dag.n_aux[ops[1].node];
        rn := cast(u64) mvt_vector_num_elements(rvt);
        if c + rn <= hn res = sd_get_extract_subvector(dag, rvt, lo, c);
        else if c >= hn res = sd_get_extract_subvector(dag, rvt, hi, c - hn);
        else xl_fatal("unsupported: EXTRACT_SUBVECTOR across the halves of a split vector");
    } else if opc == ISD.CONCAT_VECTORS {
        // the result is legal (or will be split itself): concat of all the halves
        rvt := sd_node_vt(dag, n, 0);
        all: [..] SDValue; all.allocator = temp;
        for o: ops {
            if xl_tl_type_action(tl, sd_vt(dag, o)) == TA_SPLIT_VECTOR { l, h := xl_get_split(tl, o); array_add(*all, l, h); }
            else array_add(*all, o);
        }
        res = sd_get_concat_vectors(dag, rvt, all);
    } else if xl_is_conversion(opc) || xl_is_elementwise_unop(opc) {
        rvt := sd_node_vt(dag, n, 0);
        rhvt := xl_half_vt(rvt);
        l, h: SDValue;
        if opc == ISD.FP_ROUND { l = sd_get_node(dag, opc, rhvt, lo, ops[1]); h = sd_get_node(dag, opc, rhvt, hi, ops[1]); }
        else { l = sd_get_node_flags(dag, opc, rhvt, .[lo], dag.n_flags[n]); h = sd_get_node_flags(dag, opc, rhvt, .[hi], dag.n_flags[n]); }
        res = sd_get_concat_vectors(dag, rvt, .[l, h]);
    } else if opc == ISD.BITCAST {
        rvt := sd_node_vt(dag, n, 0);
        if !mvt_is_vector(rvt) xl_fatal("unsupported: BITCAST of a split vector to a scalar");
        rhvt := xl_half_vt(rvt);
        res = sd_get_concat_vectors(dag, rvt, .[xl_bitcast(dag, rhvt, lo), xl_bitcast(dag, rhvt, hi)]);
    } else if opc == ISD.CTTZ_ELTS || opc == ISD.CTTZ_ELTS_ZERO_POISON {
        // SplitVecOp_CttzElts: cttz(lo) != VL ? cttz(lo) : VL + cttz(hi)
        rvt := sd_node_vt(dag, n, 0);
        res_lo := sd_get_node(dag, ISD.CTTZ_ELTS, rvt, lo);
        vl := sd_get_constant(dag, cast(u64) mvt_vector_num_elements(sd_vt(dag, lo)), rvt);
        ne_vl := sd_get_setcc(dag, xl_setcc_result_type(tl.st, rvt), res_lo, vl, ISD.SETNE);
        res_hi := sd_get_node(dag, opc, rvt, hi);
        res = sd_get_node(dag, ISD.SELECT, rvt, ne_vl, res_lo, sd_get_node(dag, ISD.ADD, rvt, vl, res_hi));
    } else if opc >= ISD.VECREDUCE_ADD && opc <= ISD.VECREDUCE_UMIN {
        // SplitVecOp_VECREDUCE: reduce(op(lo, hi))
        partial := sd_get_node(dag, xl_vecreduce_base_opcode(opc), sd_vt(dag, lo), lo, hi);
        res = sd_get_node_flags(dag, opc, sd_node_vt(dag, n, 0), .[partial], dag.n_flags[n]);
    } else {
        xl_fatal(tprint("unsupported: splitting operand % of % (vector type legalization)", op_no, isd_node_name(opc)));
    }
    _ = evt;
    // If the result is N, the sub-method updated N in place. Tell the legalizer core about this.
    if res.node == n return true;
    // Update the DAG with the new node.
    xl_replace_value(tl, .{n, 0}, res);
    return false;
}

// ---------------------------------------------------------------- scalarizing (v1 types; LegalizeVectorTypes.cpp
// ScalarizeVectorResult / ScalarizeVectorOperand, the common node kinds)

xl_get_scalarized :: (tl: *Xl_Type_Legalizer, v: SDValue) -> SDValue {
    found, w := table_find(*tl.scalarized, xl_vkey(v));
    if !found xl_fatal(tprint("type legalizer: operand % of % was not scalarized", v.res, isd_node_name(sd_opc(tl.dag, v.node))));
    return xl_tl_remap(tl, w);
}
// GetScalarizedVector for an operand that may also be a legal vector (then element 0 is extracted)
xl_scalar_of :: (tl: *Xl_Type_Legalizer, v: SDValue) -> SDValue {
    vt := sd_vt(tl.dag, v);
    if xl_tl_type_action(tl, vt) == TA_SCALARIZE_VECTOR return xl_get_scalarized(tl, v);
    return sd_get_extract_vector_elt(tl.dag, mvt_vector_element_type(vt), v, 0);
}

xl_scalarize_vector_result :: (tl: *Xl_Type_Legalizer, n: u32, r: u32) {
    dag := tl.dag;
    opc := sd_opc(dag, n);
    vt := sd_node_vt(dag, n, r);
    evt := mvt_vector_element_type(vt);
    res: SDValue;
    if opc == ISD.MERGE_VALUES {
        for j: 0..sd_nvals(dag, n) - 1 if j != r xl_replace_value(tl, .{n, j}, sd_op(dag, n, j));
        xl_set_scalarized(tl, .{n, r}, xl_scalar_of(tl, sd_op(dag, n, r)));
        tl.changed = true;
        return;
    }
    if opc == ISD.UNDEF || opc == ISD.POISON res = sd_get_undef(dag, evt);
    else if opc == ISD.BUILD_VECTOR {
        res = sd_op(dag, n, 0);
        if sd_vt(dag, res) != evt res = sd_get_any_ext_or_trunc(dag, res, evt);   // (an implicitly truncated element)
    } else if opc == ISD.SCALAR_TO_VECTOR res = sd_op(dag, n, 0);
    else if opc == ISD.INSERT_VECTOR_ELT {
        res = sd_op(dag, n, 1);
        if sd_vt(dag, res) != evt res = sd_get_any_ext_or_trunc(dag, res, evt);
    } else if opc == ISD.EXTRACT_SUBVECTOR {
        res = sd_get_extract_vector_elt(dag, evt, sd_op(dag, n, 0), dag.n_aux[sd_op(dag, n, 1).node]);
    } else if opc == ISD.VECTOR_SHUFFLE {
        m := sd_shuffle_mask(dag, n)[0];
        if m < 0 res = sd_get_undef(dag, evt);
        else res = xl_scalar_of(tl, sd_op(dag, n, ifx m == 0 then cast(u32) 0 else 1));
    } else if opc == ISD.LOAD {
        if sd_load_ext_type(dag, n) != ISD.NON_EXTLOAD || sd_indexed_mode(dag, n) != 0 xl_fatal("unsupported: scalarizing an extending/indexed load");
        l := sd_get_load(dag, evt, sd_op(dag, n, 0), sd_op(dag, n, 1), dag.n_mmo[n]);
        xl_replace_value(tl, .{n, 1}, .{l.node, 1});
        res = l;
    } else if xl_is_elementwise_binop(opc) || opc == ISD.SDIV || opc == ISD.UDIV || opc == ISD.SREM || opc == ISD.UREM {
        a := xl_scalar_of(tl, sd_op(dag, n, 0)); b := xl_scalar_of(tl, sd_op(dag, n, 1));
        if (opc == ISD.SHL || opc == ISD.SRA || opc == ISD.SRL) && sd_vt(dag, b) != xl_shift_amount_ty(evt) b = sd_get_zext_or_trunc(dag, b, xl_shift_amount_ty(evt));
        res = sd_get_node_flags(dag, opc, evt, .[a, b], dag.n_flags[n]);
    } else if xl_is_elementwise_unop(opc) || xl_is_conversion(opc) {
        a := xl_scalar_of(tl, sd_op(dag, n, 0));
        if opc == ISD.FP_ROUND res = sd_get_node(dag, opc, evt, a, sd_op(dag, n, 1));
        else res = sd_get_node_flags(dag, opc, evt, .[a], dag.n_flags[n]);
    } else if opc == ISD.BITCAST {
        in_op := sd_op(dag, n, 0);
        in_vt := sd_vt(dag, in_op);
        src := ifx mvt_is_vector(in_vt) && mvt_vector_num_elements(in_vt) == 1 then xl_scalar_of(tl, in_op) else in_op;
        if mvt_size_in_bits(sd_vt(dag, src)) != mvt_size_in_bits(evt) xl_fatal("unsupported: scalarizing a BITCAST of a multi-element vector");
        res = xl_bitcast(dag, evt, src);
    } else if opc == ISD.SETCC {
        a := xl_scalar_of(tl, sd_op(dag, n, 0)); b := xl_scalar_of(tl, sd_op(dag, n, 1));
        // ScalarizeVecRes_SETCC: the scalar setcc in the target boolean type, then extended to the element type
        svt := xl_setcc_result_type(tl.st, sd_vt(dag, a));
        c := sd_get_setcc(dag, svt, a, b, sd_cond_code(dag, sd_op(dag, n, 2)), dag.n_flags[n]);
        res = sd_get_any_ext_or_trunc(dag, c, evt);
    } else if opc == ISD.VSELECT || opc == ISD.SELECT {
        c := sd_op(dag, n, 0);
        if mvt_is_vector(sd_vt(dag, c)) c = xl_scalar_of(tl, c);
        res = sd_get_node(dag, ISD.SELECT, evt, c, xl_scalar_of(tl, sd_op(dag, n, 1)), xl_scalar_of(tl, sd_op(dag, n, 2)));
    } else {
        xl_fatal(tprint("unsupported: scalarizing the % result of % (vector type legalization)", mvt_name(vt), isd_node_name(opc)));
    }
    xl_set_scalarized(tl, .{n, r}, res);
    tl.changed = true;
}

xl_scalarize_vector_operand :: (tl: *Xl_Type_Legalizer, n: u32, op_no: u32) -> bool {
    dag := tl.dag;
    opc := sd_opc(dag, n);
    ops := sd_node_ops(dag, n);
    s := xl_get_scalarized(tl, ops[op_no]);
    res: SDValue;
    if opc == ISD.STORE {
        if sd_is_trunc_store(dag, n) || sd_indexed_mode(dag, n) != 0 xl_fatal("unsupported: scalarizing a truncating/indexed store");
        res = sd_get_store(dag, ops[0], s, ops[2], dag.n_mmo[n]);
    } else if opc == ISD.EXTRACT_VECTOR_ELT {
        res = s;
        rvt := sd_node_vt(dag, n, 0);
        if sd_vt(dag, res) != rvt res = sd_get_any_ext_or_trunc(dag, res, rvt);
    } else if opc == ISD.CONCAT_VECTORS {
        elts := NewArray(ops.count, SDValue,, allocator = temp);
        for o, j: ops elts[j] = xl_scalar_of(tl, o);
        res = sd_get_build_vector(dag, sd_node_vt(dag, n, 0), elts);
    } else if opc == ISD.BITCAST {
        res = xl_bitcast(dag, sd_node_vt(dag, n, 0), s);
    } else if xl_is_conversion(opc) || xl_is_elementwise_unop(opc) {
        rvt := sd_node_vt(dag, n, 0);
        if !mvt_is_vector(rvt) || mvt_vector_num_elements(rvt) != 1 xl_fatal("unsupported: scalarizing a conversion operand");
        e: SDValue;
        if opc == ISD.FP_ROUND e = sd_get_node(dag, opc, mvt_vector_element_type(rvt), s, ops[1]);
        else e = sd_get_node(dag, opc, mvt_vector_element_type(rvt), s);
        res = sd_get_node(dag, ISD.SCALAR_TO_VECTOR, rvt, e);
    } else if opc == ISD.INSERT_SUBVECTOR || opc == ISD.CONCAT_VECTORS {
        xl_fatal("unsupported: INSERT_SUBVECTOR of a v1 vector");
    } else {
        xl_fatal(tprint("unsupported: scalarizing operand % of % (vector type legalization)", op_no, isd_node_name(opc)));
    }
    // If the result is N, the sub-method updated N in place. Tell the legalizer core about this.
    if res.node == n return true;
    // Update the DAG with the new node.
    xl_replace_value(tl, .{n, 0}, res);
    return false;
}

// GenWidenVectorLoads for wider odd sizes (v3i32 / v5i32 / v7f32 ...): 128-bit vector loads for the whole chunks,
// element loads for the tail (LLVM picks the widest legal scalar for the tail; the loaded bytes are the same),
// assembled into the widened type (CONCAT_VECTORS of 128-bit pieces)
xl_gen_widen_vector_load_chunks :: (tl: *Xl_Type_Legalizer, n: u32, wvt: MVT) -> SDValue, SDValue {
    dag := tl.dag;
    vt := sd_node_vt(dag, n, 0);
    evt := mvt_vector_element_type(vt);
    ebytes := cast(u64) mvt_store_size(evt);
    ne := cast(u64) mvt_vector_num_elements(vt);
    cvt := mvt_get_vector_vt(evt, 128 / mvt_size_in_bits(evt));
    ce := cast(u64) mvt_vector_num_elements(cvt);
    chain := sd_op(dag, n, 0); ptr := sd_op(dag, n, 1);
    base_m := dag.mmos[dag.n_mmo[n]];
    chains: [..] SDValue; chains.allocator = temp;
    pieces: [..] SDValue; pieces.allocator = temp;
    at :: (dag: *Sel_Dag, ptr: SDValue, off: u64) -> SDValue {
        if off == 0 return ptr;
        return sd_get_node(dag, ISD.ADD, sd_vt(dag, ptr), ptr, sd_get_constant(dag, off, sd_vt(dag, ptr)));
    }
    mmo_at :: (dag: *Sel_Dag, base: Sd_Mem_Operand, off: u64, size: u64) -> u32 {
        m := base; m.offset += cast(s64) off; m.size = size;
        a := base.align; while a > 1 && (off % a) != 0 a /= 2;
        m.align = a;
        return sd_new_mmo(dag, m);
    }
    i: u64 = 0;
    while i + ce <= ne {
        l := sd_get_load(dag, cvt, chain, at(dag, ptr, i * ebytes), mmo_at(dag, base_m, i * ebytes, 16));
        array_add(*chains, SDValue.{l.node, 1});
        array_add(*pieces, l);
        i += ce;
    }
    if i < ne {
        elts := NewArray(cast(s64) ce, SDValue,, allocator = temp);
        for k: 0..ce - 1 {
            if i + k < ne {
                l := sd_get_load(dag, evt, chain, at(dag, ptr, (i + k) * ebytes), mmo_at(dag, base_m, (i + k) * ebytes, ebytes));
                array_add(*chains, SDValue.{l.node, 1});
                elts[k] = l;
            } else elts[k] = sd_get_undef(dag, evt);
        }
        array_add(*pieces, sd_get_build_vector(dag, cvt, elts));
    }
    wpieces := mvt_size_in_bits(wvt) / 128;
    while pieces.count < cast(s64) wpieces array_add(*pieces, sd_get_undef(dag, cvt));
    v := ifx pieces.count == 1 then pieces[0] else sd_get_concat_vectors(dag, wvt, pieces);
    return v, sd_get_token_factor(dag, chains);
}

// SIGN/ZERO/ANY_EXTEND_VECTOR_INREG (the low elements of `in` extended to vt; 128-bit SSE2, no SSE4.1):
// X86 LowerEXTEND_VECTOR_INREG's pre-SSE4.1 sign path and VectorLegalizer::ExpandZERO_EXTEND_VECTOR_INREG /
// ExpandANY_EXTEND_VECTOR_INREG (little endian).
xl_extend_vector_inreg :: (dag: *Sel_Dag, ext_opc: u32, vt: MVT, in: SDValue) -> SDValue {
    in_vt := sd_vt(dag, in);
    num_elts := cast(s32) mvt_vector_num_elements(vt);
    in_num_elts := cast(s32) mvt_vector_num_elements(in_vt);
    scale := in_num_elts / num_elts;
    if ext_opc == ISD.ANY_EXTEND {
        mask := NewArray(in_num_elts, s32,, allocator = temp);
        for * mask it.* = -1;
        for i: 0..num_elts - 1 mask[i * scale] = i;
        return xl_bitcast(dag, vt, sd_get_vector_shuffle(dag, in_vt, in, sd_get_undef(dag, in_vt), mask));
    }
    if ext_opc == ISD.ZERO_EXTEND && in_vt != .v4i32 {
        // (v8i16 / v16i8: ExpandZERO_EXTEND_VECTOR_INREG's shuffle with the zero vector, written as the unpacks with
        //  zero that lowerShuffleAsZeroOrAnyExtend would pick; one doubling step at a time)
        cur := in;
        cvt := in_vt;
        while mvt_size_in_bits(mvt_vector_element_type(cvt)) < mvt_size_in_bits(mvt_vector_element_type(vt)) {
            ce := cast(s32) mvt_vector_num_elements(cvt);
            // (the X86ISD::UNPCKL the shuffle lowers to, built directly: the generic shuffle of a zero vector is
            //  canonicalized in ways our v8i16/v16i8 lowering doesn't handle)
            cur = sd_get_node(dag, X86ISD.UNPCKL, cvt, cur, sd_get_constant(dag, 0, cvt));
            nvt := mvt_get_vector_vt(mvt_get_integer_vt(mvt_size_in_bits(mvt_vector_element_type(cvt)) * 2), cast(u32) (ce / 2));
            cur = xl_bitcast(dag, nvt, cur);
            cvt = nvt;
        }
        return xl_bitcast(dag, vt, cur);
    }
    if ext_opc == ISD.ZERO_EXTEND {
        // Shuffle the incoming lanes into the correct position, and pull all other lanes from the zero vector.
        zero := sd_get_constant(dag, 0, in_vt);
        mask := NewArray(in_num_elts, s32,, allocator = temp);
        for i: 0..in_num_elts - 1 mask[i] = i;
        for i: 0..num_elts - 1 mask[i * scale] = in_num_elts + i;
        return xl_bitcast(dag, vt, sd_get_vector_shuffle(dag, in_vt, zero, in, mask));
    }
    in_svt := mvt_vector_element_type(in_vt);
    // If the source elements are already all-signbits, we don't need to extend, just splat the elements.
    if sd_compute_num_sign_bits(dag, in) == cast(u32) mvt_size_in_bits(in_svt) {
        mask := NewArray(in_num_elts, s32,, allocator = temp);
        k := 0;
        for i: 0..num_elts - 1 for 1..scale { mask[k] = i; k += 1; }
        while k < in_num_elts { mask[k] = -1; k += 1; }
        return xl_bitcast(dag, vt, sd_get_vector_shuffle(dag, in_vt, in, in, mask));
    }
    // pre-SSE41 targets unpack lower lanes and then sign-extend using SRAI (only up to i32; i64 separately).
    curr := in;
    sign_ext := curr;
    if in_vt != .v4i32 {
        dest_vt := ifx vt == .v2i64 then MVT.v4i32 else vt;
        dest_width := mvt_size_in_bits(mvt_vector_element_type(dest_vt));
        dscale := cast(s32) (dest_width / mvt_size_in_bits(in_svt));
        dest_elts := cast(s32) mvt_vector_num_elements(dest_vt);
        mask := NewArray(in_num_elts, s32,, allocator = temp);
        for * mask it.* = -1;
        for i: 0..dest_elts - 1 mask[i * dscale + (dscale - 1)] = i;
        curr = sd_get_vector_shuffle(dag, in_vt, in, in, mask);
        curr = xl_bitcast(dag, dest_vt, curr);
        shift := cast(u64) (dest_width - mvt_size_in_bits(in_svt));
        sign_ext = sd_get_node(dag, X86ISD.VSRAI, dest_vt, curr, xl_imm8(dag, shift));
    }
    if vt == .v2i64 {
        zero := sd_get_constant(dag, 0, .v4i32);
        sign := sd_get_setcc(dag, .v4i32, zero, curr, ISD.SETGT);
        sign_ext = sd_get_vector_shuffle(dag, .v4i32, sign_ext, sign, .[0, 4, 1, 5]);
        sign_ext = xl_bitcast(dag, vt, sign_ext);
    }
    return sign_ext;
}
