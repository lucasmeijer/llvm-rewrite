// First-class aggregates in the SelectionDAGBuilder (llvm/lib/CodeGen/SelectionDAG/SelectionDAGBuilder.cpp):
// visitExtractValue / visitInsertValue (ComputeLinearIndex from llvm/lib/CodeGen/Analysis.cpp) and the aggregate
// constants of getValueImpl (ConstantStruct / ConstantArray / ConstantDataSequential arrays / zero / undef
// aggregates become MERGE_VALUES of their flattened leaf values).

// ComputeLinearIndex(Ty, Indices): the index of the first leaf value of the indexed sub-aggregate. has_indices =
// false is LLVM's Indices == nullptr (count every leaf of Ty).
sd_compute_linear_index :: (t: Type_Id, indices: [] u32, cur_in: u32 = 0, has_indices := true) -> u32 {
    cur := cur_in;
    if has_indices && indices.count == 0 return cur;
    rest: [] u32;
    if has_indices { rest.data = indices.data + 1; rest.count = indices.count - 1; }
    k := type_kind(t);
    if k == .STRUCT {
        row := *ir.types[t];
        for i: 0..cast(s64) row.nsub - 1 {
            et := ir.type_list[row.sub + cast(u32) i];
            if has_indices && indices[0] == i return sd_compute_linear_index(et, rest, cur);
            cur = sd_compute_linear_index(et, .[], cur, false);
        }
        return cur;
    }
    if k == .ARRAY {
        et := ir.type_list[ir.types[t].sub];
        elt_off := sd_compute_linear_index(et, .[], 0, false);
        if has_indices return sd_compute_linear_index(et, rest, cur + elt_off * indices[0]);
        return cur + elt_off * cast(u32) ir.types[t].a;
    }
    return cur + 1;
}

sd_leaf_count :: (t: Type_Id) -> u32 {
    vts: [..] MVT; vts.allocator = temp;
    sd_compute_value_vts(t, *vts);
    return cast(u32) vts.count;
}

// visitExtractValue
sdb_visit_extract_value :: (b: *Sd_Builder, i: Value_Id) {
    dag := *b.dag;
    op0 := op(i, 0);
    out_of_undef := vkind(op0) == .C_UNDEF || vkind(op0) == .C_POISON;
    linear := sd_compute_linear_index(vtype(op0), inst_indices(i));
    val_vts: [..] MVT; val_vts.allocator = temp;
    sd_compute_value_vts(vtype(i), *val_vts);
    if val_vts.count == 0 { sdb_set_value(b, i, sd_get_undef(dag, .Other)); return; }
    agg := sdb_get_value(b, op0);
    sdb_cur_loc(b);
    values: [..] SDValue; values.allocator = temp;
    for k: 0..val_vts.count - 1 {
        r := agg.res + linear + cast(u32) k;
        if out_of_undef array_add(*values, sd_get_undef(dag, sd_node_vt(dag, agg.node, r)));
        else array_add(*values, SDValue.{ agg.node, r });
    }
    sdb_set_value(b, i, sd_get_merge_values(dag, values));
}

// visitInsertValue
sdb_visit_insert_value :: (b: *Sd_Builder, i: Value_Id) {
    dag := *b.dag;
    op0 := op(i, 0); op1 := op(i, 1);
    into_undef := vkind(op0) == .C_UNDEF || vkind(op0) == .C_POISON;
    from_undef := vkind(op1) == .C_UNDEF || vkind(op1) == .C_POISON;
    linear := sd_compute_linear_index(vtype(op0), inst_indices(i));
    agg_vts: [..] MVT; agg_vts.allocator = temp;
    sd_compute_value_vts(vtype(op0), *agg_vts);
    nval := sd_leaf_count(vtype(op1));
    if agg_vts.count == 0 { sdb_set_value(b, i, sd_get_undef(dag, .Other)); return; }
    agg := sdb_get_value(b, op0);
    values: [..] SDValue; values.allocator = temp;
    k: u32 = 0;
    n := cast(u32) agg_vts.count;
    while k != linear {
        array_add(*values, ifx into_undef then sd_get_undef(dag, agg_vts[k]) else SDValue.{ agg.node, agg.res + k });
        k += 1;
    }
    if nval {
        val := sdb_get_value(b, op1);
        while k != linear + nval {
            array_add(*values, ifx from_undef then sd_get_undef(dag, agg_vts[k]) else SDValue.{ val.node, val.res + k - linear });
            k += 1;
        }
    }
    while k != n {
        array_add(*values, ifx into_undef then sd_get_undef(dag, agg_vts[k]) else SDValue.{ agg.node, agg.res + k });
        k += 1;
    }
    sdb_cur_loc(b);
    sdb_set_value(b, i, .{ sd_get_node_raw(dag, ISD.MERGE_VALUES, sd_get_vt_list_arr(dag, agg_vts), values), 0 });
}

sd_is_aggregate_type :: (t: Type_Id) -> bool { k := type_kind(t); return k == .STRUCT || k == .ARRAY; }

// getValueImpl for constants of struct / array type
sdb_get_aggregate_constant :: (b: *Sd_Builder, v: Value_Id) -> SDValue {
    dag := *b.dag;
    k := vkind(v);
    t := vtype(v);
    ops: [..] SDValue; ops.allocator = temp;
    if k == .C_STRUCT || k == .C_ARRAY {
        for u: 0..cast(s64) nops(v) - 1 {
            val := sdb_get_value(b, op(v, cast(u32) u));
            if sd_is_null(val) || sd_opc(dag, val.node) == ISD.UNDEF && sd_node_vt(dag, val.node, 0) == .Other continue;
            for r: 0..cast(s64) sd_nvals(dag, val.node) - 1 array_add(*ops, SDValue.{ val.node, cast(u32) r });
        }
        sdb_cur_loc(b);
        return sd_get_merge_values(dag, ops);
    }
    if k == .C_DATA {
        et := ir.type_list[ir.types[t].sub];
        for e: 0..cast(s64) const_data_count(v) - 1 {
            w := const_data_elt(v, cast(u64) e);
            c: Value_Id;
            if type_kind(et) == .INT c = const_int(et, w);
            else c = const_fp_words(et, .[w]);
            array_add(*ops, sdb_get_value(b, c));
        }
        sdb_cur_loc(b);
        return sd_get_merge_values(dag, ops);
    }
    if k == .C_ZERO || k == .C_UNDEF || k == .C_POISON || k == .C_NULL {
        vts: [..] MVT; vts.allocator = temp;
        sd_compute_value_vts(t, *vts);
        sdb_cur_loc(b);
        for vt, e: vts {
            if k == .C_UNDEF || k == .C_POISON array_add(*ops, sd_get_undef(dag, vt));
            else if mvt_is_floating_point(vt) {
                // getConstantFP(0.0, EltVT): the IR zero of the leaf type
                leaf := sd_leaf_type(t, cast(u32) e);
                array_add(*ops, sd_get_constant_fp(dag, const_null_value(leaf), vt));
            } else array_add(*ops, sd_get_constant(dag, 0, vt));
        }
        return sd_get_merge_values(dag, ops);
    }
    fatal("unsupported: aggregate constant of kind % in the SelectionDAG builder", k);
    return SD_NULL;
}

// the IR type of leaf number `idx` of aggregate type t
sd_leaf_type :: (t: Type_Id, idx: u32) -> Type_Id {
    k := type_kind(t);
    if k == .STRUCT {
        row := *ir.types[t];
        cur := idx;
        for i: 0..cast(s64) row.nsub - 1 {
            et := ir.type_list[row.sub + cast(u32) i];
            n := sd_leaf_count(et);
            if cur < n return sd_leaf_type(et, cur);
            cur -= n;
        }
    } else if k == .ARRAY {
        et := ir.type_list[ir.types[t].sub];
        n := sd_leaf_count(et);
        return sd_leaf_type(et, idx % n);
    } else return t;
    fatal("bad leaf index");
    return t;
}
