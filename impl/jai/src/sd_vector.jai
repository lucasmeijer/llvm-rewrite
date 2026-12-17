#load "sd_x86_intrinsics.jai";
// SelectionDAG vector support: VECTOR_SHUFFLE nodes (ShuffleVectorSDNode's mask), getVectorShuffle,
// getBuildVector / getSplatBuildVector, the getNode folds for the vector nodes, BuildVectorSDNode::getSplatValue,
// and the SelectionDAGBuilder visitors for extractelement / insertelement / shufflevector and vector constants.
// Ports from llvm/lib/CodeGen/SelectionDAG/SelectionDAG.cpp (getVectorShuffle, getNode cases EXTRACT_VECTOR_ELT,
// INSERT_VECTOR_ELT, BUILD_VECTOR (FoldBUILD_VECTOR), CONCAT_VECTORS (foldCONCAT_VECTORS), EXTRACT_SUBVECTOR) and
// SelectionDAGBuilder.cpp (visitExtractElement, visitInsertElement, visitShuffleVector, getValueImpl's vector
// constants).
//
// The shuffle mask of a VECTOR_SHUFFLE node is dag.shuffle_masks[n_aux]; it is part of the CSE key.

// ShuffleVectorSDNode::getMask
sd_shuffle_mask :: (dag: *Sel_Dag, n: u32) -> [] s32 {
    assert(dag.n_opc[n] == ISD.VECTOR_SHUFFLE);
    return dag.shuffle_masks[dag.n_aux[n]];
}

sd_is_undef :: inline (dag: *Sel_Dag, v: SDValue) -> bool {
    o := dag.n_opc[v.node];
    return o == ISD.UNDEF || o == ISD.POISON;
}

// ShuffleVectorSDNode::commuteMask + std::swap(N1, N2)
sd_commute_shuffle :: (n1: *SDValue, n2: *SDValue, mask: [] s32) {
    t := n1.*; n1.* = n2.*; n2.* = t;
    n := cast(s32) mask.count;
    for * mask {
        if it.* >= n it.* -= n;
        else if it.* >= 0 it.* += n;
    }
}

// BuildVectorSDNode::getSplatValue(&UndefElements): the common non-undef operand, or SD_NULL; undefs[i] set for
// undef operands. All-undef: returns operand 0 (an undef).
sd_build_vector_splat_value :: (dag: *Sel_Dag, n: u32, undefs: *[..] bool) -> SDValue {
    nops := sd_nops(dag, n);
    if undefs { undefs.allocator = temp; array_resize(undefs, nops); for * undefs.* it.* = false; }
    splat := SD_NULL;
    for i: 0..nops - 1 {
        o := sd_op(dag, n, i);
        if sd_is_undef(dag, o) { if undefs undefs.*[i] = true; continue; }
        if sd_is_null(splat) splat = o;
        else if !(splat == o) return SD_NULL;
    }
    if sd_is_null(splat) return sd_op(dag, n, 0);
    return splat;
}

// getVectorShuffle
sd_get_vector_shuffle :: (dag: *Sel_Dag, vt: MVT, n1_in: SDValue, n2_in: SDValue, mask_in: [] s32) -> SDValue {
    n1 := n1_in; n2 := n2_in;
    nelts := cast(s32) mask_in.count;
    assert(mvt_vector_num_elements(vt) == cast(u32) nelts);
    if sd_is_undef(dag, n1) && sd_is_undef(dag, n2) return sd_get_undef(dag, vt);
    mask := array_copy(mask_in,, temp);
    if n1 == n2 {
        n2 = sd_get_undef(dag, vt);
        for * mask if it.* >= nelts it.* -= nelts;
    }
    if sd_is_undef(dag, n1) sd_commute_shuffle(*n1, *n2, mask);
    // TLI->hasVectorBlend() (X86: true): blend a splat BUILD_VECTOR instead of shuffling it
    blend_splat :: (dag: *Sel_Dag, bv: SDValue, offset: s32, mask: [] s32, nelts: s32) {
        undefs: [..] bool;
        splat := sd_build_vector_splat_value(dag, bv.node, *undefs);
        if sd_is_null(splat) return;
        for i: 0..nelts - 1 {
            if mask[i] < offset || mask[i] >= offset + nelts continue;
            if undefs[mask[i] - offset] { mask[i] = -1; continue; }
            if !undefs[i] mask[i] = i + offset;
        }
    }
    if dag.n_opc[n1.node] == ISD.BUILD_VECTOR blend_splat(dag, n1, 0, mask, nelts);
    if dag.n_opc[n2.node] == ISD.BUILD_VECTOR blend_splat(dag, n2, nelts, mask, nelts);

    all_lhs := true; all_rhs := true;
    n2_undef := sd_is_undef(dag, n2);
    for i: 0..nelts - 1 {
        if mask[i] >= nelts {
            if n2_undef mask[i] = -1;
            else all_lhs = false;
        } else if mask[i] >= 0 all_rhs = false;
    }
    if all_lhs && all_rhs return sd_get_undef(dag, vt);
    if all_lhs && !n2_undef n2 = sd_get_undef(dag, vt);
    if all_rhs { n1 = sd_get_undef(dag, vt); sd_commute_shuffle(*n1, *n2, mask); }
    n2_undef = sd_is_undef(dag, n2);
    if sd_is_undef(dag, n1) && n2_undef return sd_get_undef(dag, vt);

    identity := true; all_same := true;
    for i: 0..nelts - 1 {
        if mask[i] >= 0 && mask[i] != i identity = false;
        if mask[i] != mask[0] all_same = false;
    }
    if identity && nelts return n1;

    if n2_undef {
        v := n1;
        while dag.n_opc[v.node] == ISD.BITCAST v = sd_op(dag, v.node, 0);
        if dag.n_opc[v.node] == ISD.BUILD_VECTOR {
            undefs: [..] bool;
            splat := sd_build_vector_splat_value(dag, v.node, *undefs);
            if !sd_is_null(splat) && sd_is_undef(dag, splat) return sd_get_undef(dag, vt);
            bvt := sd_vt(dag, v);
            same_num := mvt_vector_num_elements(bvt) == mvt_vector_num_elements(vt);
            none_undef := true; for undefs if it none_undef = false;
            if !sd_is_null(splat) && none_undef {
                if same_num || sd_is_null_constant(dag, splat) return n1;
            }
            if all_same && same_num {
                nbv := sd_get_splat_build_vector(dag, bvt, sd_op(dag, v.node, cast(u32) mask[0]));
                if bvt != vt nbv = sd_get_node(dag, ISD.BITCAST, vt, nbv);
                return nbv;
            }
        }
    }

    vts := sd_get_vt_list(dag, vt);
    ops: [2] SDValue; ops[0] = n1; ops[1] = n2;
    build_key :: (dag: *Sel_Dag, vts: u32, ops: [] SDValue, mask: [] s32) -> *Sd_Key {
        k := sd_key_build(dag, ISD.VECTOR_SHUFFLE, vts, ops, 0, 0, 0, .INVALID_SIMPLE_VALUE_TYPE, 0, 0);
        for mask sd_key_add(k, cast,no_check(u32) it);
        return k;
    }
    e := sd_cse_find(dag, build_key(dag, vts, ops, mask));
    if e != SD_NULL_NODE { sd_update_loc_on_merge(dag, e); return .{ e, 0 }; }
    n := sd_new_node(dag, ISD.VECTOR_SHUFFLE, vts, ops);
    dag.n_aux[n] = cast(u64) dag.shuffle_masks.count;
    array_add(*dag.shuffle_masks, array_copy(mask,, allocator = arena_allocator(*dag.strings)));
    sd_cse_insert(dag, n, build_key(dag, vts, ops, mask));
    return .{ n, 0 };
}

sd_is_null_constant :: (dag: *Sel_Dag, v: SDValue) -> bool {
    return dag.n_opc[v.node] == ISD.Constant && sd_const_is_zero(dag, v.node);
}

// getBuildVector(VT, DL, Ops) (FoldBUILD_VECTOR first)
sd_get_build_vector :: (dag: *Sel_Dag, vt: MVT, ops: [] SDValue) -> SDValue {
    f := sd_fold_build_vector(dag, vt, ops);
    if !sd_is_null(f) return f;
    return .{ sd_get_node_raw(dag, ISD.BUILD_VECTOR, sd_get_vt_list(dag, vt), ops), 0 };
}
// getSplatBuildVector
sd_get_splat_build_vector :: (dag: *Sel_Dag, vt: MVT, op: SDValue) -> SDValue {
    if sd_is_undef(dag, op) {
        return ifx dag.n_opc[op.node] == ISD.POISON then sd_get_poison(dag, vt) else sd_get_undef(dag, vt);
    }
    n := mvt_vector_num_elements(vt);
    ops := NewArray(n, SDValue,, allocator = temp);
    for * ops it.* = op;
    return sd_get_build_vector(dag, vt, ops);
}

// FoldBUILD_VECTOR
sd_fold_build_vector :: (dag: *Sel_Dag, vt: MVT, ops: [] SDValue) -> SDValue {
    // BUILD_VECTOR of all poison is poison, of undefs (and poison) is undef
    all_undef := true; all_poison := true;
    for ops {
        if dag.n_opc[it.node] != ISD.POISON all_poison = false;
        if !sd_is_undef(dag, it) all_undef = false;
    }
    if all_poison return sd_get_poison(dag, vt);
    if all_undef return sd_get_undef(dag, vt);
    // BUILD_VECTOR of seq extract/insert from the same vector + type is the identity
    identity := SD_NULL;
    for ops {
        if dag.n_opc[it.node] != ISD.EXTRACT_VECTOR_ELT return SD_NULL;
        src := sd_op(dag, it.node, 0); idx := sd_op(dag, it.node, 1);
        if !sd_is_constant(dag, idx) || dag.n_aux[idx.node] != cast(u64) it_index return SD_NULL;
        if sd_is_null(identity) identity = src;
        else if !(identity == src) return SD_NULL;
        if sd_vt(dag, src) != vt return SD_NULL;
    }
    return identity;
}

// foldCONCAT_VECTORS
sd_fold_concat_vectors :: (dag: *Sel_Dag, vt: MVT, ops: [] SDValue) -> SDValue {
    if ops.count == 1 return ops[0];
    all_undef := true; all_poison := true;
    for ops {
        if dag.n_opc[it.node] != ISD.POISON all_poison = false;
        if !sd_is_undef(dag, it) all_undef = false;
    }
    if all_poison return sd_get_poison(dag, vt);
    if all_undef return sd_get_undef(dag, vt);
    // concat of consecutive EXTRACT_SUBVECTORs of the same source of type VT
    idt := SD_NULL;
    ok := true;
    for ops {
        if dag.n_opc[it.node] != ISD.EXTRACT_SUBVECTOR { ok = false; break; }
        src := sd_op(dag, it.node, 0); idx := sd_op(dag, it.node, 1);
        if sd_vt(dag, src) != vt { ok = false; break; }
        if !sd_is_null(idt) && !(idt == src) { ok = false; break; }
        idt = src;
        if dag.n_aux[idx.node] != cast(u64) (it_index * cast(s64) mvt_vector_num_elements(sd_vt(dag, it))) { ok = false; break; }
    }
    if ok && !sd_is_null(idt) return idt;
    // concat of BUILD_VECTORs (and undefs) is a BUILD_VECTOR
    all_bv := true;
    for ops if dag.n_opc[it.node] != ISD.BUILD_VECTOR && !sd_is_undef(dag, it) all_bv = false;
    if !all_bv return SD_NULL;
    elts: [..] SDValue; elts.allocator = temp;
    svt := MVT.INVALID_SIMPLE_VALUE_TYPE;
    for ops if dag.n_opc[it.node] == ISD.BUILD_VECTOR {
        for i: 0..sd_nops(dag, it.node) - 1 {
            o := sd_op(dag, it.node, i);
            if !sd_is_undef(dag, o) {
                ovt := sd_vt(dag, o);
                if svt == .INVALID_SIMPLE_VALUE_TYPE || mvt_size_in_bits(ovt) > mvt_size_in_bits(svt) svt = ovt;
            }
        }
    }
    if svt == .INVALID_SIMPLE_VALUE_TYPE svt = mvt_vector_element_type(vt);
    for ops {
        if sd_is_undef(dag, it) {
            for 1..mvt_vector_num_elements(sd_vt(dag, it)) array_add(*elts, sd_get_undef(dag, svt));
        } else {
            for i: 0..sd_nops(dag, it.node) - 1 {
                o := sd_op(dag, it.node, i);
                if sd_vt(dag, o) != svt {
                    if sd_is_undef(dag, o) o = sd_get_undef(dag, svt);
                    else if mvt_is_floating_point(svt) return SD_NULL;
                    else o = sd_get_sext_or_trunc(dag, o, svt);   // (LLVM: getAnyExtOrTrunc for constants: same value)
                }
                array_add(*elts, o);
            }
        }
    }
    return sd_get_build_vector(dag, vt, elts);
}

// getNode folds for EXTRACT_VECTOR_ELT (N1 = vector, N2 = index); SD_NULL = no fold
sd_fold_extract_vector_elt :: (dag: *Sel_Dag, vt: MVT, n1: SDValue, n2: SDValue) -> SDValue {
    if sd_is_undef(dag, n1) || sd_is_undef(dag, n2) return sd_get_undef(dag, vt);
    n2c := sd_is_constant(dag, n2);
    if n2c && dag.n_aux[n2.node] >= mvt_vector_num_elements(sd_vt(dag, n1)) return sd_get_poison(dag, vt);
    o1 := dag.n_opc[n1.node];
    if n2c && o1 == ISD.CONCAT_VECTORS {
        factor := cast(u64) mvt_vector_num_elements(sd_vt(dag, sd_op(dag, n1.node, 0)));
        idx := dag.n_aux[n2.node];
        return sd_get_extract_vector_elt(dag, vt, sd_op(dag, n1.node, cast(u32) (idx / factor)), idx % factor);
    }
    if n2c && o1 == ISD.BUILD_VECTOR {
        elt := sd_op(dag, n1.node, cast(u32) dag.n_aux[n2.node]);
        if vt != sd_vt(dag, elt) elt = sd_get_any_ext_or_trunc(dag, elt, vt);
        return elt;
    }
    if o1 == ISD.INSERT_VECTOR_ELT {
        i2 := sd_op(dag, n1.node, 2);
        if n2c && sd_is_constant(dag, i2) {
            if dag.n_aux[i2.node] == dag.n_aux[n2.node] {
                ins := sd_op(dag, n1.node, 1);
                if vt == sd_vt(dag, ins) return ins;
                if mvt_is_floating_point(vt) sd_fatal_vec("EXTRACT_VECTOR_ELT of INSERT_VECTOR_ELT with an FP extension");
                return sd_get_sext_or_trunc(dag, ins, vt);
            }
            return sd_get_node(dag, ISD.EXTRACT_VECTOR_ELT, vt, sd_op(dag, n1.node, 0), n2);
        }
    }
    if o1 == ISD.EXTRACT_SUBVECTOR && mvt_vector_num_elements(sd_vt(dag, n1)) == 1
        return sd_get_node(dag, ISD.EXTRACT_VECTOR_ELT, vt, sd_op(dag, n1.node, 0), sd_op(dag, n1.node, 1));
    return SD_NULL;
}

// getNode folds for INSERT_VECTOR_ELT (N1 = vector, N2 = element, N3 = index)
sd_fold_insert_vector_elt :: (dag: *Sel_Dag, vt: MVT, n1: SDValue, n2: SDValue, n3: SDValue) -> SDValue {
    if sd_is_constant(dag, n3) && dag.n_aux[n3.node] >= mvt_vector_num_elements(vt) return sd_get_undef(dag, vt);
    if sd_is_undef(dag, n3) return sd_get_undef(dag, vt);
    if dag.n_opc[n2.node] == ISD.POISON return n1;
    if dag.n_opc[n2.node] == ISD.UNDEF && sd_is_undef(dag, n1) return sd_get_undef(dag, vt);
    // insert_vector_elt(x, extract_vector_elt(x, c), c) -> x
    if dag.n_opc[n2.node] == ISD.EXTRACT_VECTOR_ELT && sd_op(dag, n2.node, 0) == n1 && sd_op(dag, n2.node, 1) == n3
        return n1;
    return SD_NULL;
}

// getNode folds for EXTRACT_SUBVECTOR (N1 = vector, N2 = index)
sd_fold_extract_subvector :: (dag: *Sel_Dag, vt: MVT, n1: SDValue, n2: SDValue) -> SDValue {
    n1vt := sd_vt(dag, n1);
    if vt == n1vt return n1;
    if sd_is_undef(dag, n1) return sd_get_undef(dag, vt);
    idx := dag.n_aux[n2.node];
    // EXTRACT_SUBVECTOR of CONCAT_VECTORS with a matching piece
    if dag.n_opc[n1.node] == ISD.CONCAT_VECTORS && sd_vt(dag, sd_op(dag, n1.node, 0)) == vt {
        return sd_op(dag, n1.node, cast(u32) (idx / mvt_vector_num_elements(vt)));
    }
    // EXTRACT_SUBVECTOR of INSERT_SUBVECTOR at the same index
    if dag.n_opc[n1.node] == ISD.INSERT_SUBVECTOR && sd_op(dag, n1.node, 2) == n2 && sd_vt(dag, sd_op(dag, n1.node, 1)) == vt
        return sd_op(dag, n1.node, 1);
    return SD_NULL;
}

sd_get_extract_vector_elt :: (dag: *Sel_Dag, vt: MVT, v: SDValue, idx: u64) -> SDValue {
    return sd_get_node(dag, ISD.EXTRACT_VECTOR_ELT, vt, v, sd_get_vector_idx_constant(dag, idx));
}
// getVectorIdxConstant: TLI.getVectorIdxTy = the pointer type (i64)
sd_get_vector_idx_constant :: (dag: *Sel_Dag, idx: u64, is_target := false) -> SDValue {
    return sd_get_constant(dag, idx, .i64, is_target);
}

sd_fatal_vec :: (msg: string) { fatal(tprint("unsupported: %", msg)); }

// ---------------------------------------------------------------- SelectionDAGBuilder

// getValueImpl for vector constants: ConstantVector / ConstantDataVector / zeroinitializer -> BUILD_VECTOR
sdb_get_vector_constant :: (b: *Sd_Builder, v: Value_Id) -> SDValue {
    dag := *b.dag;
    t := vtype(v);
    vt := sd_value_type(t);
    n := cast(s64) type_count(t);
    ops := NewArray(n, SDValue,, allocator = temp);
    k := vkind(v);
    if k == .C_ZERO || k == .C_NULL {
        et := type_elem(t);
        evt := sd_value_type(et);
        op: SDValue;
        if mvt_is_floating_point(evt) op = sd_get_constant_fp(dag, const_null_value(et), evt);
        else op = sd_get_constant(dag, 0, evt);
        for * ops it.* = op;
    } else {
        for i: 0..n - 1 {
            e := cf_elt(v, cast(u64) i);
            if e == NONE fatal("unsupported: vector constant element in the SelectionDAG builder");
            ops[i] = sdb_get_value(b, e);
        }
    }
    sdb_cur_loc(b);
    return sd_get_build_vector(dag, vt, ops);
}

// visitExtractElement
sdb_visit_extract_element :: (b: *Sd_Builder, i: Value_Id) {
    dag := *b.dag;
    in_vec := sdb_get_value(b, op(i, 0));
    in_idx := sdb_get_value(b, op(i, 1));
    sdb_cur_loc(b);
    in_idx = sd_get_zext_or_trunc(dag, in_idx, .i64);
    sdb_set_value(b, i, sd_get_node(dag, ISD.EXTRACT_VECTOR_ELT, sd_value_type(vtype(i)), in_vec, in_idx));
}

// visitInsertElement
sdb_visit_insert_element :: (b: *Sd_Builder, i: Value_Id) {
    dag := *b.dag;
    in_vec := sdb_get_value(b, op(i, 0));
    in_val := sdb_get_value(b, op(i, 1));
    in_idx := sdb_get_value(b, op(i, 2));
    sdb_cur_loc(b);
    in_idx = sd_get_zext_or_trunc(dag, in_idx, .i64);
    sdb_set_value(b, i, sd_get_node(dag, ISD.INSERT_VECTOR_ELT, sd_value_type(vtype(i)), in_vec, in_val, in_idx));
}

// visitShuffleVector
sdb_visit_shuffle_vector :: (b: *Sd_Builder, i: Value_Id) {
    dag := *b.dag;
    src1 := sdb_get_value(b, op(i, 0));
    src2 := sdb_get_value(b, op(i, 1));
    raw := shuffle_mask(i);
    mask := NewArray(raw.count, s32,, allocator = temp);
    for raw mask[it_index] = ifx it == 0xFFFF_FFFF then cast(s32) -1 else cast(s32) it;
    sdb_cur_loc(b);
    vt := sd_value_type(vtype(i));
    src_vt := sd_vt(dag, src1);
    src_n := cast(s32) mvt_vector_num_elements(src_vt);
    mask_n := cast(s32) mask.count;
    if src_n == mask_n { sdb_set_value(b, i, sd_get_vector_shuffle(dag, vt, src1, src2, mask)); return; }
    if src_n < mask_n {
        if mask_n % src_n == 0 {
            num_concat := mask_n / src_n;
            is_concat := true;
            concat_srcs := NewArray(num_concat, s32,, allocator = temp);
            for * concat_srcs it.* = -1;
            for k: 0..mask_n - 1 {
                idx := mask[k];
                if idx < 0 continue;
                if idx % src_n != k % src_n || (concat_srcs[k / src_n] >= 0 && concat_srcs[k / src_n] != idx / src_n) {
                    is_concat = false; break;
                }
                concat_srcs[k / src_n] = idx / src_n;
            }
            if is_concat {
                cops := NewArray(num_concat, SDValue,, allocator = temp);
                for s, j: concat_srcs {
                    if s < 0 cops[j] = sd_get_undef(dag, src_vt);
                    else if s == 0 cops[j] = src1;
                    else cops[j] = src2;
                }
                sdb_set_value(b, i, sd_get_concat_vectors(dag, vt, cops));
                return;
            }
        }
        padded := ((mask_n + src_n - 1) / src_n) * src_n;
        num_concat := padded / src_n;
        padded_vt := mvt_get_vector_vt(mvt_vector_element_type(vt), cast(u32) padded);
        if padded_vt == .INVALID_SIMPLE_VALUE_TYPE sd_fatal_vec("shufflevector padding to an extended vector type");
        u := sd_get_undef(dag, src_vt);
        m1 := NewArray(num_concat, SDValue,, allocator = temp); m2 := NewArray(num_concat, SDValue,, allocator = temp);
        for k: 0..num_concat - 1 { m1[k] = u; m2[k] = u; }
        m1[0] = src1; m2[0] = src2;
        src1 = sd_get_concat_vectors(dag, padded_vt, m1);
        src2 = sd_get_concat_vectors(dag, padded_vt, m2);
        mapped := NewArray(padded, s32,, allocator = temp);
        for * mapped it.* = -1;
        for k: 0..mask_n - 1 {
            idx := mask[k];
            if idx >= src_n idx -= src_n - padded;
            mapped[k] = idx;
        }
        result := sd_get_vector_shuffle(dag, padded_vt, src1, src2, mapped);
        if mask_n != padded result = sd_get_extract_subvector(dag, vt, result, 0);
        sdb_set_value(b, i, result);
        return;
    }
    // SrcNumElts > MaskNumElts
    start_idx: [2] s32 = .[-1, -1];
    can_extract := true;
    for idx_in: mask {
        idx := idx_in;
        input := 0;
        if idx < 0 continue;
        if idx >= src_n { input = 1; idx -= src_n; }
        new_start := (idx / mask_n) * mask_n;
        if new_start + mask_n > src_n || (start_idx[input] >= 0 && start_idx[input] != new_start) can_extract = false;
        start_idx[input] = new_start;
    }
    if start_idx[0] < 0 && start_idx[1] < 0 { sdb_set_value(b, i, sd_get_undef(dag, vt)); return; }
    if can_extract {
        for input: 0..1 {
            src := ifx input == 0 then *src1 else *src2;
            if start_idx[input] < 0 src.* = sd_get_undef(dag, vt);
            else src.* = sd_get_extract_subvector(dag, vt, src.*, cast(u64) start_idx[input]);
        }
        mapped := array_copy(mask,, temp);
        for * mapped {
            if it.* >= src_n it.* -= src_n + start_idx[1] - mask_n;
            else if it.* >= 0 it.* -= start_idx[0];
        }
        sdb_set_value(b, i, sd_get_vector_shuffle(dag, vt, src1, src2, mapped));
        return;
    }
    evt := mvt_vector_element_type(vt);
    ops := NewArray(mask_n, SDValue,, allocator = temp);
    for idx_in, k: mask {
        idx := idx_in;
        if idx < 0 { ops[k] = sd_get_undef(dag, evt); continue; }
        src := ifx idx < src_n then src1 else src2;
        if idx >= src_n idx -= src_n;
        ops[k] = sd_get_extract_vector_elt(dag, evt, src, cast(u64) idx);
    }
    sdb_set_value(b, i, sd_get_build_vector(dag, vt, ops));
}

sd_get_concat_vectors :: (dag: *Sel_Dag, vt: MVT, ops: [] SDValue) -> SDValue {
    f := sd_fold_concat_vectors(dag, vt, ops);
    if !sd_is_null(f) return f;
    return .{ sd_get_node_raw(dag, ISD.CONCAT_VECTORS, sd_get_vt_list(dag, vt), ops), 0 };
}
sd_get_extract_subvector :: (dag: *Sel_Dag, vt: MVT, v: SDValue, idx: u64) -> SDValue {
    return sd_get_node(dag, ISD.EXTRACT_SUBVECTOR, vt, v, sd_get_vector_idx_constant(dag, idx));
}
sd_get_insert_subvector :: (dag: *Sel_Dag, vec: SDValue, sub: SDValue, idx: u64) -> SDValue {
    return sd_get_node(dag, ISD.INSERT_SUBVECTOR, sd_vt(dag, vec), vec, sub, sd_get_vector_idx_constant(dag, idx));
}

// getCopyFromPartsVector (non-ABI register copies; the breakdown of x86 vector types has vector intermediates
// equal to the register type)
sd_copy_from_parts_vector :: (dag: *Sel_Dag, parts: [] SDValue, part_vt: MVT, value_vt: MVT) -> SDValue {
    val := parts[0];
    if parts.count > 1 && !mvt_is_vector(part_vt) && part_vt == mvt_vector_element_type(value_vt) && parts.count == mvt_vector_num_elements(value_vt)
        return sd_get_build_vector(dag, value_vt, parts);   // scalar intermediates (non-power-of-2 vector): BUILD_VECTOR
    if parts.count > 1 {
        if !mvt_is_vector(part_vt) sd_fatal_vec("getCopyFromParts of a vector from scalar parts");
        built := mvt_get_vector_vt(mvt_vector_element_type(part_vt), mvt_vector_num_elements(part_vt) * cast(u32) parts.count);
        if built == .INVALID_SIMPLE_VALUE_TYPE sd_fatal_vec("getCopyFromParts: extended vector type");
        val = sd_get_concat_vectors(dag, built, parts);
    }
    pvt := sd_vt(dag, val);
    if pvt == value_vt return val;
    if !mvt_is_vector(pvt) sd_fatal_vec(tprint("getCopyFromParts % from %", mvt_name(value_vt), mvt_name(pvt)));
    if mvt_size_in_bits(value_vt) == mvt_size_in_bits(pvt) return sd_get_node(dag, ISD.BITCAST, value_vt, val);
    if mvt_vector_num_elements(pvt) != mvt_vector_num_elements(value_vt) {
        pvt = mvt_get_vector_vt(mvt_vector_element_type(pvt), mvt_vector_num_elements(value_vt));
        val = sd_get_extract_subvector(dag, pvt, val, 0);
        if pvt == value_vt return val;
        if mvt_size_in_bits(value_vt) == mvt_size_in_bits(pvt) return sd_get_node(dag, ISD.BITCAST, value_vt, val);
    }
    return sd_get_any_ext_or_trunc(dag, val, value_vt);   // promoted vector extract
}

// getCopyToPartsVector (non-ABI)
sd_copy_to_parts_vector :: (dag: *Sel_Dag, val_in: SDValue, part_vt: MVT, nparts: u32, out: *[..] SDValue) {
    val := val_in;
    vvt := sd_vt(dag, val);
    if nparts == 1 {
        if part_vt == vvt {
        } else if mvt_size_in_bits(part_vt) == mvt_size_in_bits(vvt) {
            val = sd_get_node(dag, ISD.BITCAST, part_vt, val);
        } else if mvt_is_vector(part_vt) && mvt_vector_element_type(part_vt) == mvt_vector_element_type(vvt)
                  && mvt_vector_num_elements(part_vt) > mvt_vector_num_elements(vvt) {
            // widenVectorToPartType: BUILD_VECTOR of the elements padded with undef
            evt := mvt_vector_element_type(vvt);
            ops := NewArray(mvt_vector_num_elements(part_vt), SDValue,, allocator = temp);
            for i: 0..ops.count - 1 {
                if i < cast(s64) mvt_vector_num_elements(vvt) ops[i] = sd_get_extract_vector_elt(dag, evt, val, cast(u64) i);
                else ops[i] = sd_get_undef(dag, evt);
            }
            val = sd_get_build_vector(dag, part_vt, ops);
        } else if mvt_is_vector(part_vt) && mvt_vector_num_elements(part_vt) == mvt_vector_num_elements(vvt)
                  && mvt_size_in_bits(mvt_vector_element_type(part_vt)) >= mvt_size_in_bits(mvt_vector_element_type(vvt)) {
            val = sd_get_any_ext_or_trunc(dag, val, part_vt);   // promoted vector
        } else {
            sd_fatal_vec(tprint("getCopyToParts % to %", mvt_name(vvt), mvt_name(part_vt)));
        }
        array_add(out, val);
        return;
    }
    // non-power-of-2 vectors break down into scalars (getVectorTypeBreakdown): EXTRACT_VECTOR_ELT per part
    if !mvt_is_vector(part_vt) && part_vt == mvt_vector_element_type(vvt) && nparts == mvt_vector_num_elements(vvt) {
        for i: 0..cast(u64) nparts - 1 array_add(out, sd_get_extract_vector_elt(dag, part_vt, val, i));
        return;
    }
    // split: the intermediate type is the register type (x86 breakdown)
    if !mvt_is_vector(part_vt) || mvt_vector_element_type(part_vt) != mvt_vector_element_type(vvt)
       || mvt_vector_num_elements(part_vt) * nparts != mvt_vector_num_elements(vvt)
        sd_fatal_vec(tprint("getCopyToParts % into % x %", mvt_name(vvt), nparts, mvt_name(part_vt)));
    pn := cast(u64) mvt_vector_num_elements(part_vt);
    for i: 0..cast(u64) nparts - 1 array_add(out, sd_get_extract_subvector(dag, part_vt, val, i * pn));
}

// visitGetElementPtr for a vector GEP: scalar operands are splatted, offsets are splat constants
sdb_visit_gep_vector :: (b: *Sd_Builder, i: Value_Id) {
    dag := *b.dag;
    n := sdb_get_value(b, op(i, 0));
    sdb_cur_loc(b);
    vt := sd_value_type(vtype(i));   // vNi64
    if !mvt_is_vector(sd_vt(dag, n)) n = sd_get_splat_build_vector(dag, vt, n);
    ty := sdb_row(i).ty2;
    const_index :: (idx: Value_Id) -> bool, s64 {
        c := idx;
        if type_kind(vtype(c)) == .VECTOR c = cf_splat(c);
        if c == NONE || vkind(c) != .C_INT return false, 0;
        return true, const_int_sext(c);
    }
    for k: 1..cast(s64) nops(i) - 1 {
        idx := op(i, cast(u32) k);
        if k > 1 && type_kind(ty) == .STRUCT {
            ok, field := const_index(idx);
            if !ok fatal("unsupported: non-constant struct index in a vector GEP");
            if field {
                off := dl_struct_offset(ty, cast(u32) field);
                n = sd_get_node(dag, ISD.ADD, vt, n, sd_get_constant(dag, off, vt));
            }
            ty = ir.type_list[ir.types[ty].sub + cast(u32) field];
            continue;
        }
        elt_ty := ty;
        if k > 1 elt_ty = ir.type_list[ir.types[ty].sub];
        if k > 1 && type_kind(ty) != .ARRAY && type_kind(ty) != .VECTOR fatal("unsupported: GEP through % in the SelectionDAG builder", type_kind(ty));
        esize := dl_type_alloc_size(elt_ty);
        ty = elt_ty;
        ok, c := const_index(idx);
        if ok {
            if c == 0 continue;
            n = sd_get_node(dag, ISD.ADD, vt, n, sd_get_constant(dag, cast,no_check(u64) (c * cast(s64) esize), vt));
            continue;
        }
        idxn := sdb_get_value(b, idx);
        sdb_cur_loc(b);
        if !mvt_is_vector(sd_vt(dag, idxn)) idxn = sd_get_splat_build_vector(dag, mvt_get_vector_vt(sd_vt(dag, idxn), mvt_vector_num_elements(vt)), idxn);
        // getSExtOrTrunc to the pointer vector type (element widths compared)
        ib := mvt_size_in_bits(mvt_vector_element_type(sd_vt(dag, idxn)));
        if ib < 64 idxn = sd_get_node(dag, ISD.SIGN_EXTEND, vt, idxn);
        else if ib > 64 idxn = sd_get_node(dag, ISD.TRUNCATE, vt, idxn);
        if esize != 1 {
            if (esize & (esize - 1)) == 0 {
                amt: u64 = 0; while (cast(u64) 1 << amt) < esize amt += 1;
                idxn = sd_get_node(dag, ISD.SHL, vt, idxn, sd_get_constant(dag, amt, vt));
            } else {
                idxn = sd_get_node(dag, ISD.MUL, vt, idxn, sd_get_constant(dag, esize, vt));
            }
        }
        n = sd_get_node(dag, ISD.ADD, vt, n, idxn);
    }
    sdb_set_value(b, i, n);
}
