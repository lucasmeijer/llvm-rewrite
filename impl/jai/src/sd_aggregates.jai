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

// ComputeValueVTs with the byte offsets of the leaves (DataLayout struct layouts / array strides)
sd_compute_value_vts_offsets :: (t: Type_Id, base: u64, vts: *[..] MVT, offs: *[..] u64) {
    k := type_kind(t);
    if k == .VOID return;
    if k == .STRUCT {
        row := *ir.types[t];
        for i: 0..cast(s64) row.nsub - 1
            sd_compute_value_vts_offsets(ir.type_list[row.sub + cast(u32) i], base + dl_struct_offset(t, cast(u32) i), vts, offs);
        return;
    }
    if k == .ARRAY {
        row := *ir.types[t];
        elt := ir.type_list[row.sub];
        esz := dl_type_alloc_size(elt);
        for e: 0..cast(s64) row.a - 1 sd_compute_value_vts_offsets(elt, base + cast(u64) e * esz, vts, offs);
        return;
    }
    if k == .SVECTOR fatal("unsupported: scalable vector types in the SelectionDAG builder");   // a fixed vector is a leaf
    array_add(vts, sd_value_type(t));
    array_add(offs, base);
}

// visitLoad for a first-class aggregate: one load per leaf at its offset, chains joined by a TokenFactor
sdb_visit_load_aggregate :: (b: *Sd_Builder, i: Value_Id, mmo_flags: u32, constant_memory: bool) {
    dag := *b.dag;
    vts: [..] MVT; vts.allocator = temp;
    offs: [..] u64; offs.allocator = temp;
    sd_compute_value_vts_offsets(vtype(i), 0, *vts, *offs);
    if vts.count == 0 return;
    if vts.count > 64 fatal("unsupported: aggregate load with more than MaxParallelChains values");
    ptr := sdb_get_value(b, op(i, 0));
    volatile := (inst(i).flags & F_VOLATILE) != 0;
    root := ifx volatile then sdb_get_root(b) else ifx constant_memory then dag.entry else dag.root;
    sdb_cur_loc(b);
    values: [..] SDValue; values.allocator = temp;
    chains: [..] SDValue; chains.allocator = temp;
    for vt, k: vts {
        m: Sd_Mem_Operand;
        m.ptr = op(i, 0); m.offset = cast(s64) offs[k]; m.flags = mmo_flags; m.size = mvt_store_size(vt);
        m.align = inst(i).align;
        m.aa_tbaa = get_metadata(i, md_fixed("tbaa"));
        a := sd_object_ptr_offset(dag, ptr, offs[k]);
        l := sd_get_load(dag, vt, root, a, sd_new_mmo(dag, m));
        array_add(*chains, SDValue.{ l.node, 1 });
        array_add(*values, l);
    }
    if !constant_memory {
        chain := sd_get_token_factor(dag, chains);
        if volatile dag.root = chain; else array_add(*b.pending_loads, chain);
    }
    sdb_set_value(b, i, .{ sd_get_node_raw(dag, ISD.MERGE_VALUES, sd_get_vt_list_arr(dag, vts), values), 0 });
}

// visitStore of a first-class aggregate: one store per leaf
sdb_visit_store_aggregate :: (b: *Sd_Builder, i: Value_Id, mmo_flags: u32) {
    dag := *b.dag;
    vts: [..] MVT; vts.allocator = temp;
    offs: [..] u64; offs.allocator = temp;
    sd_compute_value_vts_offsets(vtype(op(i, 0)), 0, *vts, *offs);
    if vts.count == 0 return;
    if vts.count > 64 fatal("unsupported: aggregate store with more than MaxParallelChains values");
    src := sdb_get_value(b, op(i, 0));
    ptr := sdb_get_value(b, op(i, 1));
    root := sdb_get_root(b);
    sdb_cur_loc(b);
    chains: [..] SDValue; chains.allocator = temp;
    for vt, k: vts {
        m: Sd_Mem_Operand;
        m.ptr = op(i, 1); m.offset = cast(s64) offs[k]; m.flags = mmo_flags; m.size = mvt_store_size(vt);
        m.align = inst(i).align;
        m.aa_tbaa = get_metadata(i, md_fixed("tbaa"));
        a := sd_object_ptr_offset(dag, ptr, offs[k]);
        array_add(*chains, sd_get_store(dag, root, SDValue.{ src.node, src.res + cast(u32) k }, a, sd_new_mmo(dag, m)));
    }
    st := sd_get_token_factor(dag, chains);
    sdb_set_value(b, i, st);
    dag.root = st;
}


// visitSelect of a first-class aggregate: one SELECT per leaf, merged (the min/max matching needs scalar leaves)
sdb_visit_select_aggregate :: (b: *Sd_Builder, i: Value_Id) {
    dag := *b.dag;
    vts: [..] MVT; vts.allocator = temp;
    sd_compute_value_vts(vtype(i), *vts);
    if vts.count == 0 return;
    c := sdb_get_value(b, op(i, 0));
    l := sdb_get_value(b, op(i, 1));
    r := sdb_get_value(b, op(i, 2));
    sdb_cur_loc(b);
    opc: u32 = ifx mvt_is_vector(sd_vt(dag, c)) then cast(u32) ISD.VSELECT else ISD.SELECT;
    values: [..] SDValue; values.allocator = temp;
    for k: 0..vts.count - 1 {
        lv := SDValue.{ l.node, l.res + cast(u32) k };
        rv := SDValue.{ r.node, r.res + cast(u32) k };
        tmp: [3] SDValue; tmp[0] = c; tmp[1] = lv; tmp[2] = rv;
        array_add(*values, sd_get_node_flags(dag, opc, sd_vt(dag, lv), tmp, sdb_ir_flags(i)));
    }
    sdb_set_value(b, i, .{ sd_get_node_raw(dag, ISD.MERGE_VALUES, sd_get_vt_list_arr(dag, vts), values), 0 });
}
