// DAGCombiner::visitFunnelShift (FSHL / FSHR): constant folds, amounts modulo the width, shifts of an undef/zero
// half, the x>>C0 | x<<C1 identity, consecutive-load merging, rotates when both halves are equal, and
// SimplifyDemandedBits. With SelectionDAG::areNonVolatileConsecutiveLoads and makeEquivalentMemoryOrdering.
// Ported from llvm/lib/CodeGen/SelectionDAG/DAGCombiner.cpp (visitFunnelShift) and
// llvm/lib/CodeGen/SelectionDAG/SelectionDAG.cpp (areNonVolatileConsecutiveLoads, makeEquivalentMemoryOrdering,
// the FSHL/FSHR case of FoldConstantArithmetic). Constant folding: scalars of up to 64 bits.

// SelectionDAG::areNonVolatileConsecutiveLoads
xl_are_non_volatile_consecutive_loads :: (dag: *Sel_Dag, ld: u32, base: u32, bytes: s64, dist: s64) -> bool {
    if (sd_mmo(dag, ld).flags & SD_MMO_VOLATILE) || (sd_mmo(dag, base).flags & SD_MMO_VOLATILE) return false;
    if !xl_mmo_is_simple(dag, ld) return false;
    if sd_indexed_mode(dag, ld) != ISD.UNINDEXED || sd_indexed_mode(dag, base) != ISD.UNINDEXED return false;
    if sd_op(dag, ld, 0) != sd_op(dag, base, 0) return false;
    if cast(s64) mvt_size_in_bits(dag.n_mem_vt[ld]) / 8 != bytes return false;
    bl := xl_bio_match(dag, base);
    l := xl_bio_match(dag, ld);
    ok, off := xl_bio_equal_base_index(dag, bl, l);
    return ok && dist * bytes == off;
}

// SelectionDAG::makeEquivalentMemoryOrdering(OldChain, NewMemOpChain)
xl_make_equivalent_memory_ordering :: (c: *Xl_Combiner, old_chain: SDValue, new_chain: SDValue) -> SDValue {
    dag := c.dag;
    if old_chain == new_chain || !sd_has_any_use_of_value(dag, old_chain) return new_chain;
    saved := dag.cur_order; dag.cur_order = dag.n_order[old_chain.node]; defer dag.cur_order = saved;
    tf := sd_get_token_factor(dag, .[old_chain, new_chain]);
    mark := dag.deleted_log.count;
    sd_replace_all_uses_with(dag, old_chain, tf);
    sd_update_node_operands(dag, tf.node, .[old_chain, new_chain]);
    for k: mark..dag.deleted_log.count - 1 xl_cmb_remove(c, dag.deleted_log[k].n);
    return tf;
}

xl_visit_funnel_shift :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag; st := c.st;
    vt := sd_node_vt(dag, n, 0);
    n0 := sd_op(dag, n, 0); n1 := sd_op(dag, n, 1); n2 := sd_op(dag, n, 2);
    is_fshl := dag.n_opc[n] == ISD.FSHL;
    bw := cast(u64) mvt_size_in_bits(mvt_scalar_type(vt));
    // fold (fshl/fshr C0, C1, C2) -> C3
    if !mvt_is_vector(vt) && bw <= 64 {
        ok0, a := xl_sat_const(dag, n0); ok1, b := xl_sat_const(dag, n1); ok2, s := xl_sat_const(dag, n2);
        if ok0 && ok1 && ok2 && bw != 0 {
            sh := s % bw;
            m := xl_db_mask(cast(s64) bw);
            r: u64;
            if sh == 0 r = ifx is_fshl then a else b;
            else if is_fshl r = ((a << sh) | (b >> (bw - sh))) & m;
            else r = ((a << (bw - sh)) | (b >> sh)) & m;
            return sd_get_constant(dag, r, vt);
        }
    }
    pow2 := bw > 0 && (bw & (bw - 1)) == 0;
    // fold (fshl N0, N1, 0) -> N0; fold (fshr N0, N1, 0) -> N1
    if pow2 && !mvt_is_vector(sd_vt(dag, n2)) && sd_masked_value_is_zero(dag, n2, bw - 1) return ifx is_fshl then n0 else n1;
    is_undef_or_zero :: (dag: *Sel_Dag, v: SDValue) -> bool {
        if sd_is_undef(dag, v) return true;
        if xl_is_null_constant(dag, v) return true;
        if sd_vopc(dag, v) == ISD.BUILD_VECTOR {   // isNullOrNullSplat(V, AllowUndefs)
            for i: 0..cast(s64) sd_nops(dag, v.node) - 1 { e := sd_op(dag, v.node, cast(u32) i); if !sd_is_undef(dag, e) && !xl_is_null_constant(dag, e) return false; }
            return true;
        }
        return false;
    }
    // (TODO in LLVM: non-uniform vector shift amounts)
    cst := n2;
    if sd_vopc(dag, cst) == ISD.BUILD_VECTOR { s := sd_build_vector_splat_value(dag, cst.node, null); cst = ifx !sd_is_null(s) then s else SD_NULL; }
    if !sd_is_null(cst) && sd_vopc(dag, cst) == ISD.Constant && dag.n_aux2[cst.node] == 0 {
        sh_ty := sd_vt(dag, n2);
        k := dag.n_aux[cst.node];
        mk :: (dag: *Sel_Dag, v: u64, ty: MVT) -> SDValue {
            if mvt_is_vector(ty) return sd_get_splat_build_vector(dag, ty, sd_get_constant(dag, v, mvt_scalar_type(ty)));
            return sd_get_constant(dag, v, ty);
        }
        // fold (fsh* N0, N1, c) -> (fsh* N0, N1, c % BitWidth)
        if k >= bw return sd_get_node(dag, dag.n_opc[n], vt, n0, n1, mk(dag, k % bw, sh_ty));
        if k == 0 return ifx is_fshl then n0 else n1;
        // fold fshl(undef_or_zero, N1, C) -> lshr(N1, BW-C); fshr(undef_or_zero, N1, C) -> lshr(N1, C)
        // fold fshl(N0, undef_or_zero, C) -> shl(N0, C);     fshr(N0, undef_or_zero, C) -> shl(N0, BW-C)
        if is_undef_or_zero(dag, n0) return sd_get_node(dag, ISD.SRL, vt, n1, mk(dag, ifx is_fshl then bw - k else k, sh_ty));
        if is_undef_or_zero(dag, n1) return sd_get_node(dag, ISD.SHL, vt, n0, mk(dag, ifx is_fshl then k else bw - k, sh_ty));
        // fold fshl/fshr(N0, N1, c) -> x where N0 contributes "x >> C0" and N1 "x << C1"
        c0e := ifx is_fshl then k else bw - k;
        c1e := ifx is_fshl then bw - k else k;
        spec :: (dag: *Sel_Dag, v: SDValue, want: u64) -> bool {   // m_SpecificInt (scalar or splat)
            s := v;
            if sd_vopc(dag, s) == ISD.BUILD_VECTOR { s = sd_build_vector_splat_value(dag, v.node, null); if sd_is_null(s) return false; }
            return sd_vopc(dag, s) == ISD.Constant && dag.n_aux[s.node] == want && dag.n_aux2[s.node] == 0;
        }
        val := SD_NULL;
        o0 := sd_vopc(dag, n0);
        if o0 == ISD.SRL && spec(dag, sd_op(dag, n0.node, 1), c0e) val = sd_op(dag, n0.node, 0);
        else if o0 == ISD.FSHR && spec(dag, sd_op(dag, n0.node, 2), c0e) val = sd_op(dag, n0.node, 1);
        else if o0 == ISD.FSHL && spec(dag, sd_op(dag, n0.node, 2), c1e) val = sd_op(dag, n0.node, 1);
        if !sd_is_null(val) {
            o1 := sd_vopc(dag, n1);
            if (o1 == ISD.SHL && sd_op(dag, n1.node, 0) == val && spec(dag, sd_op(dag, n1.node, 1), c1e)) ||
               (o1 == ISD.FSHL && sd_op(dag, n1.node, 0) == val && spec(dag, sd_op(dag, n1.node, 2), c1e)) ||
               (o1 == ISD.FSHR && sd_op(dag, n1.node, 0) == val && spec(dag, sd_op(dag, n1.node, 2), c0e))
                return val;
        }
        // fold (fshl ld1, ld0, c) / (fshr ld1, ld0, c) -> (ld0[ofs]) iff ld0 and ld1 are consecutive (little endian)
        if bw % 8 == 0 && k % 8 == 0 && !mvt_is_vector(vt) && sd_vopc(dag, n0) == ISD.LOAD && sd_vopc(dag, n1) == ISD.LOAD {
            lhs := n0.node; rhs := n1.node;
            if xl_mmo_is_simple(dag, lhs) && xl_mmo_is_simple(dag, rhs) &&
               (sd_value_has_one_use(dag, .{lhs, 0}) || sd_value_has_one_use(dag, .{rhs, 0})) &&
               sd_load_ext_type(dag, rhs) == ISD.NON_EXTLOAD && sd_load_ext_type(dag, lhs) == ISD.NON_EXTLOAD {
                if xl_are_non_volatile_consecutive_loads(dag, lhs, rhs, cast(s64) (bw / 8), 1) {
                    ptr_off := cast(s64) (ifx is_fshl then ((bw - k) % bw) / 8 else k / 8);
                    ra := sd_mmo(dag, rhs).*;
                    new_align := xl_mmo_align(*ra);
                    if ptr_off != 0 { low := cast(u64) (ptr_off & -ptr_off); if low < new_align new_align = low; }   // commonAlignment
                    if sd_x86_is_memory_access_fast(st, vt, new_align) {
                        saved := dag.cur_order; dag.cur_order = dag.n_order[rhs]; defer dag.cur_order = saved;   // SDLoc(RHS)
                        base := sd_op(dag, rhs, 1);
                        pvt := sd_vt(dag, base);
                        new_ptr := base;
                        if ptr_off != 0 new_ptr = sd_get_node(dag, ISD.ADD, pvt, base, sd_get_constant(dag, cast(u64) ptr_off, pvt));   // getMemBasePlusOffset
                        xl_cmb_add(c, new_ptr.node);
                        m := ra;
                        m.offset += ptr_off;
                        m.align = new_align;
                        m.size = mvt_store_size(vt);
                        m.ranges = NONE;
                        load := sd_get_load(dag, vt, sd_op(dag, rhs, 0), new_ptr, sd_new_mmo(dag, m));
                        xl_make_equivalent_memory_ordering(c, .{lhs, 1}, .{load.node, 1});
                        xl_make_equivalent_memory_ordering(c, .{rhs, 1}, .{load.node, 1});
                        return load;
                    }
                }
            }
        }
    }
    // fold fshr(undef_or_zero, N1, N2) -> lshr(N1, N2); fshl(N0, undef_or_zero, N2) -> shl(N0, N2), iff the shift
    // amount is known in range.
    if pow2 && !mvt_is_vector(sd_vt(dag, n2)) {
        amt_bits := cast(s64) mvt_size_in_bits(sd_vt(dag, n2));
        not_modulo := xl_db_mask(amt_bits) & ~(bw - 1);
        if is_undef_or_zero(dag, n0) && !is_fshl && sd_masked_value_is_zero(dag, n2, not_modulo) return sd_get_node(dag, ISD.SRL, vt, n1, n2);
        if is_undef_or_zero(dag, n1) && is_fshl && sd_masked_value_is_zero(dag, n2, not_modulo) return sd_get_node(dag, ISD.SHL, vt, n0, n2);
    }
    // fold (fshl N0, N0, N2) -> (rotl N0, N2); fold (fshr N0, N0, N2) -> (rotr N0, N2)
    rot_opc: u32 = ifx is_fshl then cast(u32) ISD.ROTL else ISD.ROTR;
    if n0 == n1 && xl_cmb_has_operation(c, rot_opc, vt) return sd_get_node(dag, rot_opc, vt, n0, n2);
    // Simplify, based on bits shifted out of N0/N1.
    if !mvt_is_vector(vt) && xl_cmb_simplify_demanded_bits(c, .{n, 0}) return .{n, 0};
    return SD_NULL;
}
