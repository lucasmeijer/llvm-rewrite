// X86 LowerUINT_TO_FP_i64: u64 -> f64 in XMM registers (movq; punpckldq c0; subpd c1; then haddpd, or a
// shuffle + addpd), called from xl_lower_uint_to_fp (xl_lower_fp.jai).
// Ported from llvm/lib/Target/X86/X86ISelLowering.cpp (LowerUINT_TO_FP_i64, shouldUseHorizontalOp, getUnpackl).

// shouldUseHorizontalOp
xl_should_use_horizontal_op :: (st: *X86_Lowering, is_single_source: bool) -> bool {
    opt_for_size := false;
    #if SD_USE_MIR { f := mfn.ir_func; opt_for_size = f != NONE && (fn_has_fn_attr(f, .OptimizeForSize) || fn_has_fn_attr(f, .MinSize)); }
    return !is_single_source || opt_for_size || xs_has(st, X86FLD_HasFastHorizontalOps);
}

// LowerUINT_TO_FP_i64 (non-strict)
xl_lower_uint_to_fp_i64 :: (dag: *Sel_Dag, st: *X86_Lowering, src: SDValue) -> SDValue {
    ptr_vt := xl_ptr_vt(dag);
    // Build some magic constants. c0: (uint4){ 0x43300000U, 0x45300000U, 0U, 0U }
    i32t := type_int(32);
    cv0 := const_aggregate(.C_VECTOR, xl_type_for_mvt(.v4i32), .[const_int(i32t, 0x4330_0000), const_int(i32t, 0x4530_0000), const_int(i32t, 0), const_int(i32t, 0)]);
    cp_idx0 := sd_get_constant_pool(dag, cv0, ptr_vt, 4);   // Align(16)
    // c1: (double2){ 0x1.0p52, 0x1.0p52 * 0x1.0p32 }
    dt := type_simple(.DOUBLE);
    cv1 := const_aggregate(.C_VECTOR, xl_type_for_mvt(.v2f64), .[const_fp_words(dt, .[0x4330_0000_0000_0000]), const_fp_words(dt, .[0x4530_0000_0000_0000])]);
    cp_idx1 := sd_get_constant_pool(dag, cv1, ptr_vt, 4);   // Align(16)
    // Load the 64-bit value into an XMM register.
    xr1 := sd_get_node(dag, ISD.SCALAR_TO_VECTOR, .v2i64, src);
    clod0 := sd_get_load(dag, .v4i32, dag.entry, cp_idx0, xl_mmo_constant_pool(dag, .v4i32, 16));
    // getUnpackl: the unpacklo shuffle mask <0, 4, 1, 5>
    unpck1 := sd_get_vector_shuffle(dag, .v4i32, sd_get_bitcast(dag, .v4i32, xr1), clod0, .[0, 4, 1, 5]);
    clod1 := sd_get_load(dag, .v2f64, .{clod0.node, 1}, cp_idx1, xl_mmo_constant_pool(dag, .v2f64, 16));
    xr2f := sd_get_bitcast(dag, .v2f64, unpck1);
    sub := sd_get_node(dag, ISD.FSUB, .v2f64, xr2f, clod1);
    result: SDValue;
    if st_hasSSE3(st) && xl_should_use_horizontal_op(st, true) {
        result = sd_get_node(dag, X86ISD.FHADD, .v2f64, sub, sub);
    } else {
        shuffle := sd_get_vector_shuffle(dag, .v2f64, sub, sub, .[1, -1]);
        result = sd_get_node(dag, ISD.FADD, .v2f64, shuffle, sub);
    }
    return sd_get_node(dag, ISD.EXTRACT_VECTOR_ELT, .f64, result, sd_get_vector_idx_constant(dag, 0));
}
