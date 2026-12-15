// Floating point in the X86 lowering layer: ConstantFP / ConstantPool, OptimizeFloatStore, and the FP custom
// lowerings of X86TargetLowering::LowerOperation.
// Ports from llvm/lib/CodeGen/SelectionDAG/LegalizeDAG.cpp (ExpandConstantFP, OptimizeFloatStore, the ConstantFP
// case of ExpandNode) and llvm/lib/Target/X86/X86ISelLowering.cpp (isFPImmLegal and the LegalFPImmediates list,
// ShouldShrinkFPConstant, LowerConstantPool, LowerFADDFSUB, LowerFP_EXTEND, ...).

// EVT::getTypeForEVT for the simple types the FP code needs
xl_type_for_mvt :: (vt: MVT) -> Type_Id {
    if vt == {
        case .f32;  return type_simple(.FLOAT);
        case .f64;  return type_simple(.DOUBLE);
        case .f80;  return type_simple(.X86_FP80);
        case .f128; return type_simple(.FP128);
        case .f16;  return type_simple(.HALF);
        case .i1; return type_int(1); case .i8; return type_int(8); case .i16; return type_int(16);
        case .i32; return type_int(32); case .i64; return type_int(64); case .i128; return type_int(128);
    }
    if mvt_is_vector(vt) return type_vector(cast(u64) mvt_vector_num_elements(vt), xl_type_for_mvt(mvt_vector_element_type(vt)), false);
    xl_fatal(tprint("unsupported: IR type for %", mvt_name(vt)));
    return NONE;
}

xl_fp_kind_of_mvt :: (vt: MVT) -> Type_Kind {
    if vt == {
        case .f32; return .FLOAT; case .f64; return .DOUBLE; case .f80; return .X86_FP80;
        case .f128; return .FP128; case .f16; return .HALF; case .bf16; return .BFLOAT;
    }
    xl_fatal(tprint("unsupported: FP kind of %", mvt_name(vt)));
    return .FLOAT;
}

// X86TargetLowering::isFPImmLegal: LegalFPImmediates of x86-64 with SSE2 and x87 (X86ISelLowering.cpp ~798-854):
// +0.0f, +0.0, and for f80 +-0.0, +-1.0. bitwiseIsEqual also compares the semantics, so this is per type.
xl_is_fp_imm_legal :: (c: Value_Id, vt: MVT) -> bool {
    k := type_kind(scalar_type(vtype(c)));
    w := const_fp_value(c);
    if k == .FLOAT  return w[0] == 0;
    if k == .DOUBLE return w[0] == 0;
    if k == .X86_FP80 {
        exp := w[1] & 0x7FFF;
        if w[0] == 0 && exp == 0 return true;                                   // +-0.0
        if w[0] == 0x8000_0000_0000_0000 && exp == 0x3FFF return true;        // +-1.0
        return false;
    }
    if k == .FP128 return w[0] == 0 && w[1] == 0;
    return false;
}

// X86TargetLowering::ShouldShrinkFPConstant: !hasSSE2() || VT == f80
xl_should_shrink_fp_constant :: (st: *X86_Lowering, vt: MVT) -> bool { return !st_hasSSE2(st) || vt == .f80; }

// MachinePointerInfo::getConstantPool loads
xl_mmo_constant_pool :: (dag: *Sel_Dag, vt: MVT, align: u64) -> u32 {
    m: Sd_Mem_Operand;
    m.offset = 0; m.flags = SD_MMO_LOAD | SD_MMO_DEREFERENCEABLE | SD_MMO_INVARIANT;
    m.size = xl_store_size(vt); m.align = align;
    return sd_new_mmo(dag, m);
}

// SelectionDAGLegalize::ExpandConstantFP(CFP, UseCP = true)
xl_expand_constant_fp :: (dag: *Sel_Dag, st: *X86_Lowering, n: u32) -> SDValue {
    vt := sd_node_vt(dag, n, 0);
    c := sd_const_fp_value(dag, n);
    orig_vt := vt;
    svt := vt;
    extend := false;
    k := xl_fp_kind_of_mvt(vt);
    d := fp_decode(k, const_fp_value(c));
    if !fp_is_signaling(k, d) {
        while svt != .f32 && svt != .f16 && svt != .bf16 {
            svt = cast(MVT) (cast(s64) svt - 1);
            if svt != .f64 && svt != .f32 && svt != .f80 && svt != .f16 && svt != .bf16 xl_fatal(tprint("unsupported: shrinking an FP constant through %", mvt_name(svt)));
            if svt == .f16 || svt == .bf16 continue;   // no extload from half types on x86 (not legal)
            sk := xl_fp_kind_of_mvt(svt);
            w, exact := fp_convert(k, sk, const_fp_value(c));
            if exact && xl_load_ext_action_mvt(st, ISD.EXTLOAD, orig_vt, svt) == LA_LEGAL && xl_should_shrink_fp_constant(st, orig_vt) {
                c = const_fp_words(xl_type_for_mvt(svt), w);
                k = sk;
                vt = svt;
                extend = true;
            }
        }
    }
    ptr_vt := xl_ptr_vt(dag);
    cp := sd_get_constant_pool(dag, c, ptr_vt);
    align := (cast(u64) 1) << sd_cp_align_log2(dag, cp.node);
    if extend return sd_get_ext_load(dag, ISD.EXTLOAD, orig_vt, dag.entry, cp, vt, xl_mmo_constant_pool(dag, vt, align));
    return sd_get_load(dag, orig_vt, dag.entry, cp, xl_mmo_constant_pool(dag, orig_vt, align));
}

// SelectionDAGLegalize::OptimizeFloatStore: `store float C` -> `store i32 bits(C)` (and f64 -> i64)
xl_optimize_float_store :: (dag: *Sel_Dag, st: *X86_Lowering, n: u32) -> SDValue {
    if sd_indexed_mode(dag, n) != ISD.UNINDEXED || sd_is_trunc_store(dag, n) return SD_NULL;
    chain := sd_op(dag, n, 0); val := sd_op(dag, n, 1); ptr := sd_op(dag, n, 2);
    if sd_vopc(dag, val) != ISD.ConstantFP return SD_NULL;
    vt := sd_vt(dag, val);
    c := sd_const_fp_value(dag, val.node);
    if vt == .f32 && xl_is_type_legal(st, .i32) {
        con := sd_get_constant(dag, const_fp_value(c)[0] & 0xFFFF_FFFF, .i32);
        return sd_get_store(dag, chain, con, ptr, xl_retype_mmo(dag, dag.n_mmo[n], .i32));
    }
    if vt == .f64 && !xl_is_fp_imm_legal(c, .f64) {
        if xl_is_type_legal(st, .i64) {
            con := sd_get_constant(dag, const_fp_value(c)[0], .i64);
            return sd_get_store(dag, chain, con, ptr, xl_retype_mmo(dag, dag.n_mmo[n], .i64));
        }
        xl_fatal("unsupported: f64 constant store as two i32 stores");
    }
    return SD_NULL;
}

// the store's MachineMemOperand, unchanged (getStore(Chain, dl, Con, Ptr, ST->getPointerInfo(), ...) keeps the
// pointer info, alignment, flags and AA info; the size is the same)
xl_retype_mmo :: (dag: *Sel_Dag, mmo: u32, vt: MVT) -> u32 { return mmo; }

// X86TargetLowering::LowerConstantPool (static relocation model, small code model)
xl_lower_constant_pool :: (dag: *Sel_Dag, op: SDValue) -> SDValue {
    n := op.node;
    flag: u8 = X86II_MO_NO_FLAG;   // classifyLocalReference(nullptr): no flag outside 32-bit PIC
    if xl_reloc_model != .Static xl_fatal("unsupported: constant pools with a PIC relocation model");
    ptr_vt := sd_vt(dag, op);
    res := sd_get_constant_pool(dag, sd_cp_value(dag, n), ptr_vt, sd_cp_align_log2(dag, n), sd_cp_offset(dag, n), is_target = true, tflags = flag);
    return sd_get_node(dag, xl_global_wrapper_kind(xl_reloc_model, flag), ptr_vt, res);
}

// The FP cases of X86TargetLowering::LowerOperation. `handled` = false: not an FP opcode.
xl_lower_operation_fp :: (dag: *Sel_Dag, st: *X86_Lowering, op: SDValue) -> SDValue, bool {
    n := op.node;
    opc := sd_opc(dag, n);
    vt := sd_node_vt(dag, n, 0);
    if opc == {
        case ISD.ConstantPool;
            return xl_lower_constant_pool(dag, op), true;
        case ISD.FADD; #through;
        case ISD.FSUB;
            // lowerFaddFsub: only horizontal-add formation (needs SSE3 / vectors); scalar ops stay as they are
            if mvt_is_vector(vt) xl_fatal("unsupported: vector FADD/FSUB lowering");
            return op, true;
        case ISD.FP_EXTEND;
            src := sd_vt(dag, sd_op(dag, n, 0));
            if vt == .f128 return SD_NULL, true;
            if src == .f16 || mvt_is_vector(src) xl_fatal(tprint("unsupported: FP_EXTEND from %", mvt_name(src)));
            return op, true;
        case ISD.SINT_TO_FP; return xl_lower_sint_to_fp(dag, st, op), true;
        case ISD.UINT_TO_FP; return xl_lower_uint_to_fp(dag, st, op), true;
        case ISD.FP_TO_SINT; #through;
        case ISD.FP_TO_UINT; return xl_lower_fp_to_int(dag, st, op), true;
        case ISD.FP_ROUND;
            // LowerFP_ROUND: only f16/bf16 results and f128 sources need work
            src := sd_vt(dag, sd_op(dag, n, 0));
            if src == .f128 return SD_NULL, true;
            if vt == .f16 || vt == .bf16 || mvt_is_vector(vt) xl_fatal(tprint("unsupported: FP_ROUND to %", mvt_name(vt)));
            return op, true;
        case ISD.FABS; #through;
        case ISD.FNEG;
            return xl_lower_fabs_or_fneg(dag, st, op), true;
        case ISD.EXTRACT_VECTOR_ELT;
            // LowerEXTRACT_VECTOR_ELT: element 0 of v4f32 / v2f64 is legal as it is (the FP subset)
            idx := sd_op(dag, n, 1);
            if (vt == .f32 || vt == .f64) && sd_vopc(dag, idx) == ISD.Constant && sd_const_zext(dag, idx.node) == 0 return op, true;
    }
    return SD_NULL, false;
}

// A splat FP constant of a 128-bit vector type, materialized the way LegalizeDAG's ExpandBUILD_VECTOR does for an
// all-constant BUILD_VECTOR (X86's LowerBUILD_VECTOR has no SSE2 lowering for it): a load from the constant pool.
// getConstantFP(APFloat, dl, LogicVT) + BUILD_VECTOR legalization, folded into one step.
xl_get_fp_splat_constant_load :: (dag: *Sel_Dag, elt_words: [] u64, vt: MVT) -> SDValue {
    evt := mvt_vector_element_type(vt);
    elt := const_fp_words(xl_type_for_mvt(evt), elt_words);
    ne := mvt_vector_num_elements(vt);
    elts := NewArray(ne, Value_Id,, allocator = temp);
    for 0..ne - 1 elts[it] = elt;
    cv := const_aggregate(.C_VECTOR, xl_type_for_mvt(vt), elts);
    cp := sd_get_constant_pool(dag, cv, xl_ptr_vt(dag));
    align := (cast(u64) 1) << sd_cp_align_log2(dag, cp.node);
    return sd_get_load(dag, vt, dag.entry, cp, xl_mmo_constant_pool(dag, vt, align));
}

// lowerX86FPLogicOp (combineFAnd/FOr/FXor at every opt level): vector FP logic ops become integer logic ops with SSE2
xl_fp_logic_as_int :: (dag: *Sel_Dag, st: *X86_Lowering, opc: u32, vt: MVT, a: SDValue, b: SDValue) -> SDValue {
    if !st_hasSSE2(st) return sd_get_node(dag, opc, vt, a, b);
    int_bits := mvt_size_in_bits(mvt_vector_element_type(vt));
    int_vt := mvt_get_vector_vt(mvt_get_integer_vt(int_bits), mvt_size_in_bits(vt) / int_bits);
    iopc: u32;
    if opc == X86ISD.FOR iopc = ISD.OR;
    else if opc == X86ISD.FXOR iopc = ISD.XOR;
    else if opc == X86ISD.FAND iopc = ISD.AND;
    else iopc = X86ISD.ANDNP;
    r := sd_get_node(dag, iopc, int_vt, sd_get_bitcast(dag, int_vt, a), sd_get_bitcast(dag, int_vt, b));
    return sd_get_bitcast(dag, vt, r);
}

// LowerFABSorFNEG (scalar f32/f64: through a 128-bit vector)
xl_lower_fabs_or_fneg :: (dag: *Sel_Dag, st: *X86_Lowering, op: SDValue) -> SDValue {
    n := op.node;
    is_fabs := sd_opc(dag, n) == ISD.FABS;
    if is_fabs for u: sd_users(dag, n) if sd_opc(dag, u) == ISD.FNEG return op;
    vt := sd_node_vt(dag, n, 0);
    if vt != .f32 && vt != .f64 xl_fatal(tprint("unsupported: FABS/FNEG of %", mvt_name(vt)));
    logic_vt := ifx vt == .f64 then MVT.v2f64 else MVT.v4f32;
    elt_bits := mvt_size_in_bits(vt);
    sign: u64 = (cast(u64) 1) << (elt_bits - 1);
    mask_elt: u64 = ifx is_fabs then sign - 1 else sign;
    mask := xl_get_fp_splat_constant_load(dag, .[mask_elt], logic_vt);
    op0 := sd_op(dag, n, 0);
    is_fnabs := !is_fabs && sd_vopc(dag, op0) == ISD.FABS;
    logic_op: u32 = ifx is_fabs then cast(u32) X86ISD.FAND else ifx is_fnabs then cast(u32) X86ISD.FOR else cast(u32) X86ISD.FXOR;
    operand := ifx is_fnabs then sd_op(dag, op0.node, 0) else op0;
    operand = sd_get_node(dag, ISD.SCALAR_TO_VECTOR, logic_vt, operand);
    logic := xl_fp_logic_as_int(dag, st, logic_op, logic_vt, operand, mask);
    return sd_get_node(dag, ISD.EXTRACT_VECTOR_ELT, vt, logic, sd_get_int_ptr_constant(dag, 0));
}

// isScalarFPTypeInSSEReg (x86-64: f32/f64 with SSE2; f16 with FP16)
xl_is_scalar_fp_in_sse_reg :: (st: *X86_Lowering, vt: MVT) -> bool {
    return (vt == .f64 && st_hasSSE2(st)) || (vt == .f32 && st_hasSSE1(st));
}

// LowerSINT_TO_FP (scalar). vectorizeExtractedCast / lowerFPToIntToFP are not ported: they only replace a scalar
// conversion pair by the equivalent 128-bit vector instructions (same values); fail loudly is not needed here.
xl_lower_sint_to_fp :: (dag: *Sel_Dag, st: *X86_Lowering, op: SDValue) -> SDValue {
    n := op.node;
    src := sd_op(dag, n, 0);
    src_vt := sd_vt(dag, src);
    vt := sd_node_vt(dag, n, 0);
    if mvt_is_vector(vt) || mvt_is_vector(src_vt) xl_fatal("unsupported: vector SINT_TO_FP");
    if vt == .f16 || vt == .bf16 xl_fatal("unsupported: SINT_TO_FP to half types");
    use_sse := xl_is_scalar_fp_in_sse_reg(st, vt);
    if src_vt == .i32 && use_sse return op;
    if src_vt == .i64 && use_sse return op;
    if src_vt == .i16 && (use_sse || vt == .f128)
        return sd_get_node(dag, ISD.SINT_TO_FP, vt, sd_get_node(dag, ISD.SIGN_EXTEND, .i32, src));
    if vt == .f128 return SD_NULL;
    // x87: store to a stack slot and FILD
    size := xl_store_size(src_vt);
    fi := xl_mfi_create_stack_object(cast(s64) size, cast(u8) xl_log2(cast(s64) size));
    slot := sd_get_frame_index(dag, fi, xl_ptr_vt(dag));
    chain := sd_get_store(dag, dag.entry, src, slot, xl_mmo_fixed_stack_al(dag, fi, 0, src_vt, true, size));
    res, ch := xl_build_fild(dag, st, vt, src_vt, chain, slot, fi, size);
    return res;
}

xl_mmo_fixed_stack_al :: (dag: *Sel_Dag, fi: s32, offset: s64, vt: MVT, is_store: bool, align: u64) -> u32 {
    m := xl_mmo_fixed_stack(dag, fi, offset, vt, is_store);
    dag.mmos[m].align = align;
    return m;
}

// X86TargetLowering::BuildFILD
xl_build_fild :: (dag: *Sel_Dag, st: *X86_Lowering, dst_vt: MVT, src_vt: MVT, chain: SDValue, ptr: SDValue, fi: s32, align: u64) -> SDValue, SDValue {
    use_sse := xl_is_scalar_fp_in_sse_reg(st, dst_vt);
    tys := ifx use_sse then sd_get_vt_list(dag, .f80, .Other) else sd_get_vt_list(dag, dst_vt, .Other);
    mmo := xl_mmo_fixed_stack_al(dag, fi, 0, src_vt, false, align);
    ops: [2] SDValue; ops[0] = chain; ops[1] = ptr;
    res := SDValue.{sd_get_mem_node(dag, X86ISD.FILD, tys, ops, src_vt, mmo, 0), 0};
    ch := SDValue.{res.node, 1};
    if use_sse {
        sz := xl_store_size(dst_vt);
        fi2 := xl_mfi_create_stack_object(cast(s64) sz, cast(u8) xl_log2(cast(s64) sz));
        slot := sd_get_frame_index(dag, fi2, xl_ptr_vt(dag));
        smmo := xl_mmo_fixed_stack_al(dag, fi2, 0, dst_vt, true, sz);
        fops: [3] SDValue; fops[0] = ch; fops[1] = res; fops[2] = slot;
        ch = SDValue.{sd_get_mem_node(dag, X86ISD.FST, sd_get_vt_list(dag, .Other), fops, dst_vt, smmo, 0), 0};
        res = sd_get_load(dag, dst_vt, ch, slot, xl_mmo_fixed_stack_al(dag, fi2, 0, dst_vt, false, sz));
        ch = SDValue.{res.node, 1};
    }
    return res, ch;
}

// LowerUINT_TO_FP (scalar, x86-64 with SSE2, no AVX-512)
xl_lower_uint_to_fp :: (dag: *Sel_Dag, st: *X86_Lowering, op: SDValue) -> SDValue {
    n := op.node;
    src := sd_op(dag, n, 0);
    src_vt := sd_vt(dag, src);
    dst_vt := sd_node_vt(dag, n, 0);
    if mvt_is_vector(dst_vt) || mvt_is_vector(src_vt) xl_fatal("unsupported: vector UINT_TO_FP");
    if dst_vt == .f16 || dst_vt == .bf16 xl_fatal("unsupported: UINT_TO_FP to half types");
    if dst_vt == .f128 return SD_NULL;
    // Promote i32 to i64 and use a signed conversion on 64-bit targets.
    if src_vt == .i32
        return sd_get_node(dag, ISD.SINT_TO_FP, dst_vt, sd_get_node(dag, ISD.ZERO_EXTEND, .i64, src));
    if src_vt == .i64 && dst_vt == .f64 && st_hasSSE2(st) {
        // LowerUINT_TO_FP_i64 does __floatundidf's algorithm in vector registers (punpckldq/subpd/addpd). We emit
        // the same algorithm in scalar form (TargetLowering::expandUINT_TO_FP): identical results for every input.
        return xl_expand_uint_to_fp_i64_f64(dag, src);
    }
    if src_vt == .i64 && (dst_vt == .f32 || dst_vt == .f64) return SD_NULL;
    if src_vt != .i64 xl_fatal(tprint("unsupported: UINT_TO_FP from %", mvt_name(src_vt)));
    // f80: FILD of the i64, plus 2^64 if the sign bit was set (done in x87 precision)
    fi := xl_mfi_create_stack_object(8, 3);
    slot := sd_get_frame_index(dag, fi, xl_ptr_vt(dag));
    store := sd_get_store(dag, dag.entry, src, slot, xl_mmo_fixed_stack_al(dag, fi, 0, .i64, true, 8));
    ops: [2] SDValue; ops[0] = store; ops[1] = slot;
    fild := SDValue.{sd_get_mem_node(dag, X86ISD.FILD, sd_get_vt_list(dag, .f80, .Other), ops, .i64, xl_mmo_fixed_stack_al(dag, fi, 0, .i64, false, 8), 0), 0};
    chain := SDValue.{fild.node, 1};
    sign_set := sd_get_setcc(dag, xl_setcc_result_type(st, .i64), src, sd_get_constant(dag, 0, .i64), ISD.SETLT);
    ff := const_int(type_int(64), 0x5F80_0000_0000_0000);
    fudge_ptr := sd_get_constant_pool(dag, ff, xl_ptr_vt(dag));
    cp_align := (cast(u64) 1) << sd_cp_align_log2(dag, fudge_ptr.node);
    zero := sd_get_int_ptr_constant(dag, 0);
    four := sd_get_int_ptr_constant(dag, 4);
    offset := sd_get_node(dag, ISD.SELECT, xl_ptr_vt(dag), sign_set, four, zero);
    fudge_ptr = sd_get_node(dag, ISD.ADD, xl_ptr_vt(dag), fudge_ptr, offset);
    fudge := sd_get_ext_load(dag, ISD.EXTLOAD, .f80, chain, fudge_ptr, .f32, xl_mmo_constant_pool(dag, .f32, cp_align));
    add := sd_get_node(dag, ISD.FADD, .f80, fild, fudge);
    if dst_vt == .f80 return add;   // (getNode(FP_ROUND, f80 -> f80) folds to its operand)
    return sd_get_node(dag, ISD.FP_ROUND, dst_vt, add, sd_get_int_ptr_constant(dag, 0, true));
}

// TargetLowering::expandUINT_TO_FP, the i64 -> f64 part (__floatundidf)
xl_expand_uint_to_fp_i64_f64 :: (dag: *Sel_Dag, src: SDValue) -> SDValue {
    two_p52 := sd_get_constant(dag, 0x4330_0000_0000_0000, .i64);
    two_p84_plus_two_p52 := sd_get_constant_fp(dag, const_fp_words(type_simple(.DOUBLE), .[0x4530_0000_0010_0000]), .f64);
    two_p84 := sd_get_constant(dag, 0x4530_0000_0000_0000, .i64);
    lo_mask := sd_get_constant(dag, 0xFFFF_FFFF, .i64);
    hi_shift := sd_get_constant(dag, 32, xl_shift_amount_ty(.i64));
    lo := sd_get_node(dag, ISD.AND, .i64, src, lo_mask);
    hi := sd_get_node(dag, ISD.SRL, .i64, src, hi_shift);
    lo_or := sd_get_node(dag, ISD.OR, .i64, lo, two_p52);
    hi_or := sd_get_node(dag, ISD.OR, .i64, hi, two_p84);
    lo_flt := sd_get_bitcast(dag, .f64, lo_or);
    hi_flt := sd_get_bitcast(dag, .f64, hi_or);
    hi_sub := sd_get_node(dag, ISD.FSUB, .f64, hi_flt, two_p84_plus_two_p52);
    return sd_get_node(dag, ISD.FADD, .f64, lo_flt, hi_sub);
}

// SelectionDAGLegalize::ExpandLegalINT_TO_FP, the unsigned i32/i64 -> f32 (and i64 -> f64) part (__floatundisf)
xl_expand_legal_uint_to_fp :: (dag: *Sel_Dag, st: *X86_Lowering, n: u32) -> SDValue {
    dst_vt := sd_node_vt(dag, n, 0);
    op0 := sd_op(dag, n, 0);
    src_vt := sd_vt(dag, op0);
    if !(((src_vt == .i32 || src_vt == .i64) && dst_vt == .f32) || (src_vt == .i64 && dst_vt == .f64))
        xl_fatal(tprint("unsupported: expanding UINT_TO_FP % -> %", mvt_name(src_vt), mvt_name(dst_vt)));
    sign_bit_test := sd_get_setcc(dag, xl_setcc_result_type(st, src_vt), op0, sd_get_constant(dag, 0, src_vt), ISD.SETLT);
    shift_const := sd_get_constant(dag, 1, xl_shift_amount_ty(src_vt));
    shr := sd_get_node(dag, ISD.SRL, src_vt, op0, shift_const);
    and_const := sd_get_constant(dag, 1, src_vt);
    and := sd_get_node(dag, ISD.AND, src_vt, op0, and_const);
    or := sd_get_node(dag, ISD.OR, src_vt, and, shr);
    sign_cvt := sd_get_node(dag, ISD.SINT_TO_FP, dst_vt, or);
    slow := sd_get_node(dag, ISD.FADD, dst_vt, sign_cvt, sign_cvt);
    fast := sd_get_node(dag, ISD.SINT_TO_FP, dst_vt, op0);
    return sd_get_node(dag, ISD.SELECT, dst_vt, sign_bit_test, slow, fast);
}

// LowerFP_TO_INT (scalar; SSE sources and the x87 fallback)
xl_lower_fp_to_int :: (dag: *Sel_Dag, st: *X86_Lowering, op: SDValue) -> SDValue {
    n := op.node;
    is_signed := sd_opc(dag, n) == ISD.FP_TO_SINT;
    vt := sd_node_vt(dag, n, 0);
    src := sd_op(dag, n, 0);
    src_vt := sd_vt(dag, src);
    if mvt_is_vector(vt) xl_fatal("unsupported: vector FP_TO_INT");
    if src_vt == .f16 || src_vt == .bf16 xl_fatal("unsupported: FP_TO_INT from half types");
    use_sse := xl_is_scalar_fp_in_sse_reg(st, src_vt);
    if !is_signed && use_sse {
        if vt == .i64 {
            // cvttss2si/cvttsd2si set the sign bit iff the value was out of range
            dst_bits := mvt_size_in_bits(vt);
            limit := ifx src_vt == .f64 then const_fp_words(type_simple(.DOUBLE), .[0x43E0_0000_0000_0000])   // 2^63
                                        else const_fp_words(type_simple(.FLOAT), .[0x5F00_0000]);
            // (getNode(UINT_TO_FP, SrcVT, Constant 2^63) constant-folds to this ConstantFP)
            float_offset := sd_get_constant_fp(dag, limit, src_vt);
            src_vec_vt := mvt_get_vector_vt(src_vt, 128 / mvt_size_in_bits(src_vt));
            small := sd_get_node(dag, X86ISD.CVTTS2SI, vt, sd_get_node(dag, ISD.SCALAR_TO_VECTOR, src_vec_vt, src));
            big := sd_get_node(dag, X86ISD.CVTTS2SI, vt, sd_get_node(dag, ISD.SCALAR_TO_VECTOR, src_vec_vt,
                                                                    sd_get_node(dag, ISD.FSUB, src_vt, src, float_offset)));
            is_overflown := sd_get_node(dag, ISD.SRA, vt, small, sd_get_constant(dag, cast(u64) (dst_bits - 1), .i8));
            return sd_get_node(dag, ISD.OR, vt, small, sd_get_node(dag, ISD.AND, vt, big, is_overflown));
        }
        if vt != .i32 xl_fatal(tprint("unsupported: FP_TO_UINT to %", mvt_name(vt)));
        res := sd_get_node(dag, ISD.FP_TO_SINT, .i64, src);
        return sd_get_node(dag, ISD.TRUNCATE, vt, res);
    }
    if vt == .i16 && (use_sse || src_vt == .f128) {
        res := sd_get_node(dag, ISD.FP_TO_SINT, .i32, src);
        return sd_get_node(dag, ISD.TRUNCATE, vt, res);
    }
    if use_sse && is_signed return op;
    if src_vt == .f128 xl_fatal("unsupported: fp128 FP_TO_INT libcall");
    return xl_fp_to_int_helper(dag, st, op, is_signed);
}

// X86TargetLowering::FP_TO_INTHelper: FIST into a stack slot (FP_TO_INT_IN_MEM), then load the integer
xl_fp_to_int_helper :: (dag: *Sel_Dag, st: *X86_Lowering, op: SDValue, is_signed: bool) -> SDValue {
    n := op.node;
    orig_vt := sd_node_vt(dag, n, 0);
    dst_ty := orig_vt;
    value := sd_op(dag, n, 0);
    the_vt := sd_vt(dag, value);
    ptr_vt := xl_ptr_vt(dag);
    if the_vt != .f32 && the_vt != .f64 && the_vt != .f80 xl_fatal(tprint("unsupported: FP_TO_INT from %", mvt_name(the_vt)));
    unsigned_fixup := !is_signed && dst_ty == .i64;
    if !is_signed && dst_ty != .i64 {
        if dst_ty != .i32 xl_fatal("Unexpected FP_TO_UINT");
        dst_ty = .i64;   // fp-to-sint64 FIST; the low 32 bits are the uint32 result
    }
    if dst_ty != .i16 && dst_ty != .i32 && dst_ty != .i64 xl_fatal("Unknown FP_TO_INT to lower!");
    mem_size := xl_store_size(dst_ty);
    ssfi := xl_mfi_create_stack_object(cast(s64) mem_size, cast(u8) xl_log2(cast(s64) mem_size));
    slot := sd_get_frame_index(dag, ssfi, ptr_vt);
    chain := dag.entry;
    adjust: SDValue;
    if unsigned_fixup {
        thresh: Value_Id;
        if the_vt == .f32 thresh = const_fp_words(type_simple(.FLOAT), .[0x5F00_0000]);
        else if the_vt == .f64 thresh = const_fp_words(type_simple(.DOUBLE), .[0x43E0_0000_0000_0000]);
        else thresh = const_fp_words(type_simple(.X86_FP80), .[0x8000_0000_0000_0000, 0x403E]);
        thresh_val := sd_get_constant_fp(dag, thresh, the_vt);
        res_vt := xl_setcc_result_type(st, the_vt);
        cmp := sd_get_setcc(dag, res_vt, value, thresh_val, ISD.SETGE);
        zext := sd_get_node(dag, ISD.ZERO_EXTEND, .i64, cmp);
        adjust = sd_get_node(dag, ISD.SHL, .i64, zext, sd_get_constant(dag, 63, .i8));
        zero := sd_get_constant_fp(dag, const_fp_words(xl_type_for_mvt(the_vt), .[0, 0]), the_vt);
        flt_ofs := sd_get_node(dag, ISD.SELECT, the_vt, cmp, thresh_val, zero);
        value = sd_get_node(dag, ISD.FSUB, the_vt, value, flt_ofs);
    }
    if xl_is_scalar_fp_in_sse_reg(st, the_vt) {
        if dst_ty != .i64 xl_fatal("Invalid FP_TO_SINT to lower!");
        chain = sd_get_store(dag, chain, value, slot, xl_mmo_fixed_stack_al(dag, ssfi, 0, the_vt, true, mem_size));
        fld_size := xl_store_size(the_vt);
        ops: [2] SDValue; ops[0] = chain; ops[1] = slot;
        value = SDValue.{sd_get_mem_node(dag, X86ISD.FLD, sd_get_vt_list(dag, .f80, .Other), ops, the_vt, xl_mmo_fixed_stack_al(dag, ssfi, 0, the_vt, false, fld_size), 0), 0};
        chain = SDValue.{value.node, 1};
    }
    fops: [3] SDValue; fops[0] = chain; fops[1] = value; fops[2] = slot;
    fist := SDValue.{sd_get_mem_node(dag, X86ISD.FP_TO_INT_IN_MEM, sd_get_vt_list(dag, .Other), fops, dst_ty, xl_mmo_fixed_stack_al(dag, ssfi, 0, dst_ty, true, mem_size), 0), 0};
    res := sd_get_load(dag, orig_vt, fist, slot, xl_mmo_fixed_stack(dag, ssfi, 0, orig_vt, false));
    if unsigned_fixup res = sd_get_node(dag, ISD.XOR, .i64, res, adjust);
    return res;
}

// SelectionDAGLegalize::PromoteLegalINT_TO_FP / PromoteLegalFP_TO_INT
xl_promote_fp_int_conversion :: (dag: *Sel_Dag, st: *X86_Lowering, n: u32) -> SDValue {
    opc := sd_opc(dag, n);
    vt := sd_node_vt(dag, n, 0);
    if opc == ISD.SINT_TO_FP || opc == ISD.UINT_TO_FP {
        is_signed := opc == ISD.SINT_TO_FP;
        legal_op := sd_op(dag, n, 0);
        new_in := sd_vt(dag, legal_op);
        op_to_use: u32;
        while true {
            new_in = cast(MVT) (cast(s64) new_in + 1);
            if !mvt_is_integer(new_in) xl_fatal("Ran out of possibilities!");
            if xl_is_operation_legal_or_custom(st, ISD.SINT_TO_FP, new_in) { op_to_use = ISD.SINT_TO_FP; break; }
            if is_signed continue;
            if xl_is_operation_legal_or_custom(st, ISD.UINT_TO_FP, new_in) { op_to_use = ISD.UINT_TO_FP; break; }
        }
        ext := sd_get_node(dag, ifx is_signed then cast(u32) ISD.SIGN_EXTEND else ISD.ZERO_EXTEND, new_in, legal_op);
        return sd_get_node(dag, op_to_use, vt, ext);
    }
    is_signed := opc == ISD.FP_TO_SINT;
    legal_op := sd_op(dag, n, 0);
    new_out := vt;
    op_to_use: u32;
    while true {
        new_out = cast(MVT) (cast(s64) new_out + 1);
        if !mvt_is_integer(new_out) xl_fatal("Ran out of possibilities!");
        op_to_use = ISD.FP_TO_SINT;
        if xl_is_operation_legal_or_custom(st, op_to_use, new_out) break;
        op_to_use = ISD.FP_TO_UINT;
        if !is_signed && xl_is_operation_legal_or_custom(st, op_to_use, new_out) break;
    }
    operation := sd_get_node(dag, op_to_use, new_out, legal_op);
    return sd_get_node(dag, ISD.TRUNCATE, vt, operation);
}

// ISD::getSetCCInverse(Op, Type): integer-like types flip the result bits (^ 7), FP ones flip ordered/unordered too
xl_cc_inverse :: (cc: u32, vt: MVT) -> u32 {
    if mvt_is_integer(vt) return cc ^ 7;
    return cc ^ 15;
}

// The SETCC case of SelectionDAGLegalize::ExpandNode with TargetLowering::LegalizeSetCCCondCode (non-VP, non-strict).
xl_expand_setcc :: (dag: *Sel_Dag, st: *X86_Lowering, n: u32) -> SDValue {
    vt := sd_node_vt(dag, n, 0);
    lhs := sd_op(dag, n, 0); rhs := sd_op(dag, n, 1);
    cc := sd_cond_code(dag, sd_op(dag, n, 2));
    op_vt := sd_vt(dag, lhs);
    flags := dag.n_flags[n];
    legal_or_custom :: (st: *X86_Lowering, c: u32, t: MVT) -> bool { a := xl_cond_code_action(st, c, t); return a == LA_LEGAL || a == LA_CUSTOM; }
    a := xl_cond_code_action(st, cc, op_vt);
    if a == LA_LEGAL xl_fatal("unsupported: expanding a SETCC whose condition code is legal (SELECT_CC form)");
    if a != LA_EXPAND xl_fatal(tprint("unsupported: condition code action %", a));
    remake :: (dag: *Sel_Dag, vt: MVT, l: SDValue, r: SDValue, c: u32, flags: u32) -> SDValue {
        ops: [3] SDValue; ops[0] = l; ops[1] = r; ops[2] = sd_get_cond_code(dag, c);
        return sd_get_node_flags(dag, ISD.SETCC, vt, ops, flags);
    }
    not :: (dag: *Sel_Dag, v: SDValue, vt: MVT) -> SDValue {   // getLogicalNOT (ZeroOrOneBooleanContent)
        return sd_get_node(dag, ISD.XOR, vt, v, sd_get_constant(dag, 1, vt));
    }
    inv := sd_cc_swapped(cc);
    if legal_or_custom(st, inv, op_vt) return remake(dag, vt, rhs, lhs, inv, flags);
    need_swap := false;
    inv = xl_cc_inverse(cc, op_vt);
    if !legal_or_custom(st, inv, op_vt) { inv = sd_cc_swapped(inv); need_swap = true; }
    if legal_or_custom(st, inv, op_vt) {
        r := ifx need_swap then remake(dag, vt, rhs, lhs, inv, flags) else remake(dag, vt, lhs, rhs, inv, flags);
        return not(dag, r, vt);
    }
    if mvt_is_integer(op_vt) xl_fatal("unsupported: expanding an integer condition code");
    cc1, cc2, opc: u32;
    need_invert := false;
    if cc == ISD.SETUO || cc == ISD.SETO {
        if cc == ISD.SETUO && xl_cond_code_action(st, ISD.SETUNE, op_vt) == LA_LEGAL { cc1 = ISD.SETUNE; cc2 = ISD.SETUNE; opc = ISD.OR; }
        else { if cc == ISD.SETUO need_invert = true; cc1 = ISD.SETOEQ; cc2 = ISD.SETOEQ; opc = ISD.AND; }
    } else {
        handled := false;
        if cc == ISD.SETONE || cc == ISD.SETUEQ {
            cc2 = ifx (cc & 8) != 0 then cast(u32) ISD.SETUO else ISD.SETO;
            if xl_cond_code_action(st, cc2, op_vt) != LA_LEGAL &&
               (xl_cond_code_action(st, ISD.SETOGT, op_vt) == LA_LEGAL || xl_cond_code_action(st, ISD.SETOLT, op_vt) == LA_LEGAL) {
                cc1 = ISD.SETOGT; cc2 = ISD.SETOLT; opc = ISD.OR; need_invert = (cc & 8) != 0; handled = true;
            }
        }
        if !handled {
            cc2 = ifx (cc & 8) != 0 then cast(u32) ISD.SETUO else ISD.SETO;
            opc = ifx (cc & 8) != 0 then cast(u32) ISD.OR else ISD.AND;
            cc1 = (cc & 7) | 0x10;
        }
    }
    s1, s2: SDValue;
    if cc != ISD.SETO && cc != ISD.SETUO {
        s1 = sd_get_setcc(dag, vt, lhs, rhs, cc1);
        s2 = sd_get_setcc(dag, vt, lhs, rhs, cc2);
    } else {
        s1 = sd_get_setcc(dag, vt, lhs, lhs, cc1);
        s2 = sd_get_setcc(dag, vt, rhs, rhs, cc2);
    }
    res := sd_get_node(dag, opc, vt, s1, s2);
    if need_invert res = not(dag, res, vt);
    return res;
}
