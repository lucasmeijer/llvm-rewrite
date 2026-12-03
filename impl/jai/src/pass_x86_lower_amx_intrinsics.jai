// x86-lower-amx-intrinsics: a port of llvm/lib/Target/X86/X86LowerAMXIntrinsics.cpp (X86LowerAMXIntrinsicsPass::run,
// shouldRunLowerAMXIntrinsics, X86LowerAMXIntrinsics: visit, createLoop, createTileLoadStoreLoops,
// createTileDPLoops, lowerTileLoadStore, lowerTileDP, lowerTileZero). It only acts with -enable-x86-scalar-amx on
// optnone functions or at codegen opt level None.
//
// LLVM updates the DominatorTree (lazily) and the LoopInfo for the loops it creates and preserves both; here both
// are dropped instead (recomputed on demand). The IR is the same; only a later pass in the same pipeline could see
// a different (but equivalent) analysis order.

amxi_cl: struct {
    scalarize := false;   // -enable-x86-scalar-amx
};
amxi_parse_cl_opt :: (name: string, value: string, has_value: bool) -> bool {
    if name != "enable-x86-scalar-amx" return false;
    if !has_value || value == "true" || value == "1" || value == "TRUE" || value == "True" amxi_cl.scalarize = true;
    else if value == "false" || value == "0" || value == "FALSE" || value == "False" amxi_cl.scalarize = false;
    else fatal("invalid boolean value '%' for option -%", value, name);
    return true;
}

amxi_i16 :: (v: u64) -> Value_Id { return const_int(type_int(16), v); }
amxi_v256i32 :: () -> Type_Id { return type_vector(256, ir.t_i32, false); }

// createLoop: header / body / latch in front of `exit`; returns the body
amxi_create_loop :: (preheader: Value_Id, exit: Value_Id, bound: Value_Id, step: u64, name: string, b: *Irb) -> Value_Id {
    f := block_fn(preheader);
    header := create_block(f, tconcat(name, ".header"), exit);
    body := create_block(f, tconcat(name, ".body"), exit);
    latch := create_block(f, tconcat(name, ".latch"), exit);
    block_append_inst(header, create_br(body));
    block_append_inst(body, create_br(latch));
    iv := create_phi(type_int(16), 2);
    insert_at_position(iv, header, block_terminator(header), false);
    set_name(iv, tconcat(name, ".iv"));
    phi_add_incoming(iv, amxi_i16(0), preheader);
    irb_set_end(b, latch);   // SetInsertPoint(BB): the debug location stays
    inc := irb_binop(b, .ADD, iv, amxi_i16(step), tconcat(name, ".step"));
    cond := irb_icmp(b, ICMP_NE, inc, bound, tconcat(name, ".cond"));
    br := create_cond_br(cond, header, exit);
    block_append_inst(latch, br);
    // ProfcheckDisableMetadataFixes is off
    if vkind(bound) == .C_INT {
        w := u64.[const_int_zext(bound) / step, 1];
        set_fitted_branch_weights(br, w);
    } else {
        set_explicitly_unknown_branch_weights_if_profiled(br, "x86-lower-amx-intrinsics");
    }
    phi_add_incoming(iv, inc, latch);
    pt := block_terminator(preheader);
    if inst_op(pt) != .BR fatal("x86-lower-amx-intrinsics: internal: the preheader does not end in an unconditional branch");
    set_op(pt, 0, header);
    return body;
}
amxi_single_succ :: (bb: Value_Id) -> Value_Id {
    s: [..] Value_Id; s.allocator = temp;
    block_successors(bb, *s);
    if s.count != 1 return NONE;
    return s[0];
}
amxi_single_pred :: (bb: Value_Id) -> Value_Id {
    p: [..] Value_Id; p.allocator = temp;
    block_predecessors(bb, *p);
    if p.count != 1 return NONE;
    return p[0];
}
amxi_bitcast_operand :: (v: Value_Id, what: string) -> Value_Id {
    if !is_inst(v) || inst_op(v) != .BITCAST fatal("x86-lower-amx-intrinsics: the % is not a bitcast (LLVM: cast<BitCastInst> fails)", what);
    return op(v, 0);
}

// createTileLoadStoreLoops
amxi_create_tile_load_store_loops :: (is_load: bool, start: Value_Id, end: Value_Id, b: *Irb, row: Value_Id, col: Value_Id,
                                      ptr: Value_Id, stride: Value_Id, tile: Value_Id) -> Value_Id {
    nm := ifx is_load then "tileload" else "tilestore";
    row_body := amxi_create_loop(start, end, row, 1, tconcat(nm, ".scalarize.rows"), b);
    row_latch := amxi_single_succ(row_body);
    col_body := amxi_create_loop(row_body, row_latch, col, 1, tconcat(nm, ".scalarize.cols"), b);
    col_latch := amxi_single_succ(col_body);
    col_header := amxi_single_pred(col_body);
    row_header := amxi_single_pred(row_body);
    cur_row := block_first(row_header);
    cur_col := block_first(col_header);
    v256 := amxi_v256i32();
    irb_set_before(b, block_terminator(col_body));
    st := vtype(stride);
    row_z := irb_cast(b, .ZEXT, cur_row, st);
    col_z := irb_cast(b, .ZEXT, cur_col, st);
    offset := irb_binop(b, .ADD, irb_binop(b, .MUL, row_z, stride), col_z);
    elt_ptr := irb_gep(b, ir.t_i32, ptr, .[offset]);
    idx := irb_binop(b, .ADD, irb_binop(b, .MUL, cur_row, amxi_i16(16)), cur_col);
    if is_load {
        irb_set_before(b, block_terminator(row_header));
        row_phi := irb_phi(b, v256, 2, "vec.phi.row");
        phi_add_incoming(row_phi, const_null_value(v256), start);
        irb_set_before(b, block_terminator(col_header));
        vec_phi := irb_phi(b, v256, 2, "vec.phi");
        phi_add_incoming(vec_phi, row_phi, row_body);
        irb_set_before(b, block_terminator(col_body));
        elt := irb_load(b, ir.t_i32, elt_ptr, dl_abi_align(ir.t_i32));
        res := irb_insert_element_v(b, vec_phi, elt, idx);
        phi_add_incoming(vec_phi, res, col_latch);
        phi_add_incoming(row_phi, res, row_latch);
        return res;
    }
    vec := amxi_bitcast_operand(tile, "stored tile");
    irb_set_before(b, block_terminator(col_body));
    elt := irb_extract_element_v(b, vec, idx);
    irb_store(b, elt, elt_ptr, dl_abi_align(ir.t_i32));
    return NONE;
}

// createTileDPLoops
amxi_create_tile_dp_loops :: (iid: string, start: Value_Id, end: Value_Id, b: *Irb, row: Value_Id, col: Value_Id, k: Value_Id,
                              acc: Value_Id, lhs: Value_Id, rhs: Value_Id) -> Value_Id {
    nm: string;
    if iid == {
        case "llvm.x86.tdpbssd.internal"; nm = "tiledpbssd";
        case "llvm.x86.tdpbsud.internal"; nm = "tiledpbsud";
        case "llvm.x86.tdpbusd.internal"; nm = "tiledpbusd";
        case "llvm.x86.tdpbuud.internal"; nm = "tiledpbuud";
        case "llvm.x86.tdpbf16ps.internal"; nm = "tiledpbf16ps";
    }
    row_body := amxi_create_loop(start, end, row, 1, tconcat(nm, ".scalarize.rows"), b);
    row_latch := amxi_single_succ(row_body);
    col_body := amxi_create_loop(row_body, row_latch, col, 1, tconcat(nm, ".scalarize.cols"), b);
    col_latch := amxi_single_succ(col_body);
    irb_set_before(b, block_terminator(col_body));
    inner_body := amxi_create_loop(col_body, col_latch, k, 1, tconcat(nm, ".scalarize.inner"), b);
    col_header := amxi_single_pred(col_body);
    row_header := amxi_single_pred(row_body);
    inner_header := amxi_single_pred(inner_body);
    inner_latch := amxi_single_succ(inner_body);
    cur_row := block_first(row_header);
    cur_col := block_first(col_header);
    cur_inner := block_first(inner_header);
    v256 := amxi_v256i32();
    vec_c := amxi_bitcast_operand(acc, "accumulator");
    vec_a := amxi_bitcast_operand(lhs, "left operand");
    vec_b := amxi_bitcast_operand(rhs, "right operand");

    irb_set_before(b, block_terminator(row_header));
    c_row := irb_phi(b, v256, 2, "vec.c.phi.row");
    phi_add_incoming(c_row, vec_c, start);
    zero := const_null_value(v256);
    d_row := irb_phi(b, v256, 2, "vec.d.phi.row");
    phi_add_incoming(d_row, zero, start);

    irb_set_before(b, block_terminator(col_header));
    c_col := irb_phi(b, v256, 2, "vec.c.phi.col");
    phi_add_incoming(c_col, c_row, row_body);
    d_col := irb_phi(b, v256, 2, "vec.d.phi.col");
    phi_add_incoming(d_col, d_row, row_body);
    idx_c := irb_binop(b, .ADD, irb_binop(b, .MUL, cur_row, amxi_i16(16)), cur_col);

    irb_set_before(b, block_terminator(inner_header));
    c_inner := irb_phi(b, v256, 2, "vec.c.inner.phi");
    phi_add_incoming(c_inner, c_col, col_body);

    irb_set_before(b, block_terminator(inner_body));
    idx_a := irb_binop(b, .ADD, irb_binop(b, .MUL, cur_row, amxi_i16(16)), cur_inner);
    idx_b := irb_binop(b, .ADD, irb_binop(b, .MUL, cur_inner, amxi_i16(16)), cur_col);
    new_c: Value_Id;
    if iid != "llvm.x86.tdpbf16ps.internal" {
        v4i8 := type_vector(4, type_int(8), false);
        v4i32 := type_vector(4, ir.t_i32, false);
        elt_c := irb_extract_element_v(b, c_inner, idx_c);
        elt_a := irb_extract_element_v(b, vec_a, idx_a);
        sub_a := irb_cast(b, .BITCAST, elt_a, v4i8);
        elt_b := irb_extract_element_v(b, vec_b, idx_b);
        sub_b := irb_cast(b, .BITCAST, elt_b, v4i8);
        ext_b, ext_a: Value_Id;
        if iid == {
            case "llvm.x86.tdpbssd.internal"; ext_b = irb_cast(b, .SEXT, sub_b, v4i32); ext_a = irb_cast(b, .SEXT, sub_a, v4i32);
            case "llvm.x86.tdpbsud.internal"; ext_b = irb_cast(b, .ZEXT, sub_b, v4i32); ext_a = irb_cast(b, .SEXT, sub_a, v4i32);
            case "llvm.x86.tdpbusd.internal"; ext_b = irb_cast(b, .SEXT, sub_b, v4i32); ext_a = irb_cast(b, .ZEXT, sub_a, v4i32);
            case "llvm.x86.tdpbuud.internal"; ext_b = irb_cast(b, .ZEXT, sub_b, v4i32); ext_a = irb_cast(b, .ZEXT, sub_a, v4i32);
        }
        m := irb_binop(b, .MUL, ext_a, ext_b);
        r := irb_intrinsic(b, "llvm.vector.reduce.add", .[v4i32], .[m]);
        res := irb_binop(b, .ADD, elt_c, r);
        new_c = irb_insert_element_v(b, c_inner, res, idx_c);
    } else {
        v2i16 := type_vector(2, type_int(16), false);
        v2f32 := type_vector(2, type_simple(.FLOAT), false);
        elt_c := irb_extract_element_v(b, c_inner, idx_c);
        elt_cf := irb_cast(b, .BITCAST, elt_c, type_simple(.FLOAT));
        elt_a := irb_extract_element_v(b, vec_a, idx_a);
        sub_a := irb_cast(b, .BITCAST, elt_a, v2i16);
        elt_b := irb_extract_element_v(b, vec_b, idx_b);
        sub_b := irb_cast(b, .BITCAST, elt_b, v2i16);
        z := const_null_value(v2i16);
        mask := u32.[2, 0, 3, 1];
        av := irb_cast(b, .BITCAST, irb_shuffle(b, sub_a, z, mask), v2f32);
        bv := irb_cast(b, .BITCAST, irb_shuffle(b, sub_b, z, mask), v2f32);
        m := irb_binop(b, .FMUL, av, bv);
        r := irb_intrinsic(b, "llvm.vector.reduce.fadd", .[v2f32], .[elt_cf, m]);
        res := irb_cast(b, .BITCAST, r, ir.t_i32);
        new_c = irb_insert_element_v(b, c_inner, res, idx_c);
    }
    irb_set_before(b, block_terminator(col_latch));
    new_elt_c := irb_extract_element_v(b, new_c, idx_c);
    new_d := irb_insert_element_v(b, d_col, new_elt_c, idx_c);
    phi_add_incoming(c_inner, new_c, inner_latch);
    phi_add_incoming(c_row, new_c, row_latch);
    phi_add_incoming(c_col, new_c, col_latch);
    phi_add_incoming(d_row, new_d, row_latch);
    phi_add_incoming(d_col, new_d, col_latch);
    return new_d;
}

// the bitcast users of `i` take `v`, then are erased (make_early_inc_range over the uses)
amxi_replace_bitcast_users :: (i: Value_Id, v: Value_Id) {
    u := ir.v_first_use[i];
    while u != NONE {
        nx := ir.u_next[u];
        usr := ir.u_user[u];
        if inst_op(usr) == .BITCAST {
            rauw_with_metadata(usr, v);
            erase_inst_with_metadata(usr);
        }
        u = nx;
    }
}
// the x86_amx bitcast of the result at the head of `end` (Builder.SetInsertPoint(End, End->getFirstNonPHIIt()))
amxi_result_bitcast :: (end: Value_Id, v: Value_Id) -> Value_Id {
    b: Irb; irb_set_at(*b, end, wehs_first_non_phi(end), true);
    return irb_cast(*b, .BITCAST, v, type_simple(.X86_AMX));
}

// lowerTileDP
amxi_lower_tile_dp :: (dp: Value_Id) {
    iid := amx_iid_name(dp);
    m := call_arg(dp, 0); n := call_arg(dp, 1); k := call_arg(dp, 2);
    c := call_arg(dp, 3); a := call_arg(dp, 4); bv := call_arg(dp, 5);
    pre: Irb; irb_set_before(*pre, dp);
    n_dword := irb_binop(*pre, .LSHR, n, amxi_i16(2));
    k_dword := irb_binop(*pre, .LSHR, k, amxi_i16(2));
    start := inst_block(dp);
    end := split_basic_block(start, dp, "continue");
    b: Irb; irb_set_before(*b, dp);
    res := amxi_create_tile_dp_loops(iid, start, end, *b, m, n_dword, k_dword, c, a, bv);
    res_amx := amxi_result_bitcast(end, res);
    amxi_replace_bitcast_users(dp, res);
    rauw_with_metadata(dp, res_amx);
    erase_inst_with_metadata(dp);
}
// lowerTileLoadStore
amxi_lower_tile_load_store :: (i: Value_Id, is_load: bool) {
    m := call_arg(i, 0); n := call_arg(i, 1); ptr := call_arg(i, 2); stride := call_arg(i, 3);
    tile := ifx is_load then NONE else call_arg(i, 4);
    pre: Irb; irb_set_before(*pre, i);
    n_dword := irb_binop(*pre, .LSHR, n, amxi_i16(2));
    stride_dword := irb_binop(*pre, .LSHR, stride, const_int(ir.t_i64, 2));
    start := inst_block(i);
    end := split_basic_block(start, i, "continue");
    b: Irb; irb_set_before(*b, i);
    res := amxi_create_tile_load_store_loops(is_load, start, end, *b, m, n_dword, ptr, stride_dword, tile);
    if is_load {
        res_amx := amxi_result_bitcast(end, res);
        amxi_replace_bitcast_users(i, res);
        rauw_with_metadata(i, res_amx);
    }
    erase_inst_with_metadata(i);
}
// lowerTileZero
amxi_lower_tile_zero :: (tz: Value_Id) {
    zero := const_null_value(amxi_v256i32());
    amxi_replace_bitcast_users(tz, zero);
    if has_uses(tz) fatal("x86-lower-amx-intrinsics: a tilezero with non-bitcast uses (LLVM erases it while in use)");
    erase_inst_with_metadata(tz);
}

// X86LowerAMXIntrinsicsPass::run
x86_lower_amx_intrinsics_run :: (f: Value_Id) -> Preserved {
    // shouldRunLowerAMXIntrinsics
    if !(amxi_cl.scalarize && (fn_has_fn_attr(f, .OptimizeNone) || cg_tm_opt_level == 0)) return PRESERVE_ALL;
    work: [..] Value_Id; work.allocator = temp;
    dfs: [..] Value_Id; dfs.allocator = temp;
    cfg_depth_first(fn_entry(f), *dfs);
    for bb: dfs for i: block_insts(bb) {
        n := amx_iid_name(i);
        if n == "llvm.x86.tdpbssd.internal" || n == "llvm.x86.tdpbsud.internal" || n == "llvm.x86.tdpbusd.internal" ||
           n == "llvm.x86.tdpbuud.internal" || n == "llvm.x86.tileloadd64.internal" || n == "llvm.x86.tilestored64.internal" ||
           n == "llvm.x86.tilezero.internal" || n == "llvm.x86.tdpbf16ps.internal"
            array_add(*work, i);
    }
    if work.count == 0 return PRESERVE_ALL;
    for i: work {
        n := amx_iid_name(i);
        if n == "llvm.x86.tileloadd64.internal" amxi_lower_tile_load_store(i, true);
        else if n == "llvm.x86.tilestored64.internal" amxi_lower_tile_load_store(i, false);
        else if n == "llvm.x86.tilezero.internal" amxi_lower_tile_zero(i);
        else amxi_lower_tile_dp(i);
    }
    return PRESERVE_NONE;   // LLVM preserves the updated DominatorTree and LoopInfo; here they are recomputed
}
