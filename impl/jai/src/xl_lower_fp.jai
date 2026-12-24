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
    m.psv = .CONSTANT_POOL;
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
            if mvt_is_vector(src) xl_fatal(tprint("unsupported: FP_EXTEND from %", mvt_name(src)));
            if src == .f16 {
                // no F16C/FP16: f16 -> f32 is a libcall (__extendhfsf2); wider results extend through f32
                if vt == .f80 return SD_NULL, true;
                if vt != .f32 return sd_get_node(dag, ISD.FP_EXTEND, vt, sd_get_node(dag, ISD.FP_EXTEND, .f32, sd_op(dag, n, 0))), true;
                return SD_NULL, true;
            }
            return op, true;
        case ISD.FP_TO_SINT_SAT; #through;
        case ISD.FP_TO_UINT_SAT; return xl_lower_fp_to_int_sat(dag, st, op), true;
        case ISD.SINT_TO_FP; return xl_lower_sint_to_fp(dag, st, op), true;
        case ISD.UINT_TO_FP; return xl_lower_uint_to_fp(dag, st, op), true;
        case ISD.FP_TO_SINT; #through;
        case ISD.FP_TO_UINT; return xl_lower_fp_to_int(dag, st, op), true;
        case ISD.FP_ROUND;
            // LowerFP_ROUND: only f16/bf16 results and f128 sources need work
            src := sd_vt(dag, sd_op(dag, n, 0));
            if src == .f128 return SD_NULL, true;
            if vt == .f16 && src == .f80 return SD_NULL, true;
            if vt == .f16 && (src == .f64 || src == .f32) return SD_NULL, true;   // libcall (__trunc[sd]fhf2) without FP16/F16C
            if vt == .bf16 || mvt_is_vector(vt) xl_fatal(tprint("unsupported: FP_ROUND to %", mvt_name(vt)));
            return op, true;
        case ISD.FCOPYSIGN; return xl_lower_fcopysign(dag, st, op), true;
        case ISD.GET_ROUNDING; return xl_lower_get_rounding(dag, st, op), true;
        case ISD.SET_ROUNDING; return xl_lower_set_rounding(dag, st, op), true;
        case ISD.LRINT; #through;
        case ISD.LLRINT;
            // LowerLRINT_LLRINT: legal from an SSE register (CVTSS2SI/CVTSD2SI), else FIST through memory
            src := sd_vt(dag, sd_op(dag, n, 0));
            if mvt_is_vector(src) || src == .f16 xl_fatal(tprint("unsupported: LRINT from %", mvt_name(src)));
            if xl_is_scalar_fp_in_sse_reg(st, src) return op, true;
            return xl_lrint_llrint_helper(dag, st, n), true;
        case ISD.FABS; #through;
        case ISD.FNEG;
            return xl_lower_fabs_or_fneg(dag, st, op), true;
        case ISD.EXTRACT_VECTOR_ELT;
            // LowerEXTRACT_VECTOR_ELT: element 0 of v4f32 / v2f64 is legal as it is (the FP subset)
            idx := sd_op(dag, n, 1);
            if (vt == .f32 || vt == .f64 || vt == .f16) && sd_vopc(dag, idx) == ISD.Constant && sd_const_zext(dag, idx.node) == 0 return op, true;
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
    if vt != .f32 && vt != .f64 && vt != .f16 xl_fatal(tprint("unsupported: FABS/FNEG of %", mvt_name(vt)));
    logic_vt := ifx vt == .f64 then MVT.v2f64 else ifx vt == .f32 then MVT.v4f32 else MVT.v8f16;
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
    if vt == .f16 || vt == .bf16 return xl_promote_xint_to_fp(dag, op);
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
    if dst_vt == .f16 || dst_vt == .bf16 return xl_promote_xint_to_fp(dag, op);
    if dst_vt == .f128 return SD_NULL;
    // Promote i32 to i64 and use a signed conversion on 64-bit targets.
    if src_vt == .i32
        return sd_get_node(dag, ISD.SINT_TO_FP, dst_vt, sd_get_node(dag, ISD.ZERO_EXTEND, .i64, src));
    if src_vt == .i64 && dst_vt == .f64 && st_hasSSE2(st) {
        // LowerUINT_TO_FP_i64 (xl_lower_uint_to_fp.jai, jai_codegen)
        return xl_lower_uint_to_fp_i64(dag, st, src);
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
    if mvt_is_vector(dst_vt) {
        // VectorLegalizer::ExpandUINT_TO_FLOAT: TargetLowering::expandUINT_TO_FP first
        src := sd_op(dag, n, 0);
        svt := sd_vt(dag, src);
        // If the input is known to be non-negative and SINT_TO_FP is legal then use it.
        if (dag.n_flags[n] & SDF_NONNEG) && xl_is_operation_legal_or_custom(st, ISD.SINT_TO_FP, svt)
            return sd_get_node(dag, ISD.SINT_TO_FP, dst_vt, src);
        // i64 -> f64 elements, when the vector bit operations are available
        if mvt_scalar_type(svt) == .i64 && mvt_scalar_type(dst_vt) == .f64 &&
           xl_is_operation_legal_or_custom(st, ISD.SRL, svt) && xl_is_operation_legal_or_custom(st, ISD.FADD, dst_vt) &&
           xl_is_operation_legal_or_custom(st, ISD.FSUB, dst_vt) && xl_is_operation_legal_or_custom_or_promote(st, ISD.OR, svt) &&
           xl_is_operation_legal_or_custom_or_promote(st, ISD.AND, svt)
            return xl_expand_uint_to_fp_i64_f64(dag, dst_vt, src);   // (xl_vector.jai)
        // (the rest of ExpandUINT_TO_FLOAT, the two-halves form: not ported; UnrollVectorOp gives the same values)
        return xl_unroll_vector_op(dag, n);
    }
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
    if src_vt == .f16 || src_vt == .bf16   // isBF16orSoftF16: convert from f32
        return sd_get_node(dag, sd_opc(dag, n), vt, sd_get_node(dag, ISD.FP_EXTEND, .f32, src));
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

// SelectionDAGLegalize::ConvertNodeToLibcall, the FP operations (ExpandFPLibCall with the RTLIB names of
// x86_64-linux-gnu: <name>f for f32, <name> for f64, <name>l for f80, <name>f128 for f128). Returns SD_NULL for
// anything else.
xl_convert_fp_node_to_libcall :: (dag: *Sel_Dag, st: *X86_Lowering, n: u32) -> SDValue {
    opc := sd_opc(dag, n);
    vt := sd_node_vt(dag, n, 0);
    base: string;
    if opc == {
        case ISD.FSIN; base = "sin"; case ISD.FCOS; base = "cos"; case ISD.FTAN; base = "tan";
        case ISD.FASIN; base = "asin"; case ISD.FACOS; base = "acos"; case ISD.FATAN; base = "atan";
        case ISD.FATAN2; base = "atan2"; case ISD.FSINH; base = "sinh"; case ISD.FCOSH; base = "cosh";
        case ISD.FTANH; base = "tanh"; case ISD.FEXP; base = "exp"; case ISD.FEXP2; base = "exp2";
        case ISD.FEXP10; base = "exp10"; case ISD.FLOG; base = "log"; case ISD.FLOG2; base = "log2";
        case ISD.FLOG10; base = "log10"; case ISD.FPOW; base = "pow"; case ISD.FREM; base = "fmod";
        case ISD.FFLOOR; base = "floor"; case ISD.FCEIL; base = "ceil"; case ISD.FTRUNC; base = "trunc";
        case ISD.FRINT; base = "rint"; case ISD.FNEARBYINT; base = "nearbyint"; case ISD.FROUND; base = "round";
        case ISD.FROUNDEVEN; base = "roundeven"; case ISD.FMA; base = "fma"; case ISD.FSQRT; base = "sqrt";
        case ISD.FMINNUM; base = "fmin"; case ISD.FMAXNUM; base = "fmax"; case ISD.FCBRT; base = "cbrt";
        case ISD.SINT_TO_FP; #through; case ISD.UINT_TO_FP; #through;
        case ISD.FP_TO_SINT; #through; case ISD.FP_TO_UINT;
            if mvt_is_vector(vt) return xl_unroll_vector_op(dag, n);   // no vector instruction: per element
            return SD_NULL;
        case ISD.LROUND; #through; case ISD.LLROUND; #through; case ISD.LRINT; #through; case ISD.LLRINT;
            // ExpandArgFPLibCall: the name follows the argument type
            src := sd_vt(dag, sd_op(dag, n, 0));
            b := ifx opc == ISD.LROUND then "lround" else ifx opc == ISD.LLROUND then "llround" else ifx opc == ISD.LRINT then "lrint" else "llrint";
            nm: string;
            if src == .f32 nm = tprint("%f", b); else if src == .f64 nm = b; else if src == .f80 nm = tprint("%l", b);
            else xl_fatal(tprint("unsupported: % libcall from %", b, mvt_name(src)));
            ops: [1] SDValue; ops[0] = sd_op(dag, n, 0);
            res, chain := xl_make_lib_call(dag, nm, vt, ops, false);
            return res;
        case ISD.FMODF;
            // expandMultipleResultFPLibCall: modf(x, &int_part) with the integral part in a stack temporary
            if mvt_is_vector(vt) return xl_unroll_vector_op(dag, n);
            nm: string;
            if vt == .f32 nm = "modff"; else if vt == .f64 nm = "modf"; else if vt == .f80 nm = "modfl";
            else xl_fatal(tprint("unsupported: modf of %", mvt_name(vt)));
            tmp := xl_create_stack_temporary(dag, vt);
            fi := sd_frame_index(dag, tmp.node);
            ops: [2] SDValue; ops[0] = sd_op(dag, n, 0); ops[1] = tmp;
            res, chain := xl_make_lib_call(dag, nm, vt, ops, false);
            ld := sd_get_load(dag, vt, chain, tmp, xl_mmo_fixed_stack(dag, fi, 0, vt, false));
            mops: [2] SDValue; mops[0] = res; mops[1] = ld;
            return sd_get_node_vts(dag, ISD.MERGE_VALUES, dag.n_vts[n], mops);
        case ISD.FP_EXTEND; #through;
        case ISD.FP_ROUND;
            // RTLIB::getFPEXT / getFPROUND: the half conversions
            src := sd_vt(dag, sd_op(dag, n, 0));
            names :: struct { s: MVT; d: MVT; name: string; }
            TABLE :: names.[
                .{.f16, .f32, "__extendhfsf2"}, .{.f16, .f64, "__extendhfdf2"}, .{.f16, .f80, "__extendhfxf2"},
                .{.f32, .f16, "__truncsfhf2"}, .{.f64, .f16, "__truncdfhf2"}, .{.f80, .f16, "__truncxfhf2"}];
            for TABLE if it.s == src && it.d == vt {
                ops: [1] SDValue; ops[0] = sd_op(dag, n, 0);
                res, chain := xl_make_lib_call(dag, it.name, vt, ops, false);
                return res;
            }
            return SD_NULL;
        case; return SD_NULL;
    }
    if mvt_is_vector(vt) return xl_unroll_vector_op(dag, n);   // VectorLegalizer::Expand -> UnrollVectorOp
    name: string;
    if vt == {
        case .f32; name = tprint("%f", base);
        case .f64; name = base;
        case .f80; name = tprint("%l", base);
        case .f128; name = tprint("%f128", base);
        case; xl_fatal(tprint("unsupported: % libcall for %", isd_node_name(opc), mvt_name(vt)));
    }
    ops: [..] SDValue; ops.allocator = temp;
    for k: 0..cast(s64) sd_nops(dag, n) - 1 array_add(*ops, sd_op(dag, n, cast(u32) k));
    res, chain := xl_make_lib_call(dag, name, vt, ops, false);
    return res;
}

// FPClassTest bits: FC_* in fpclass.jai
FC_ALL :: FC_ALL_FLAGS;

// llvm::invertFPClassTestIfSimpler (CodeGenCommonISel.cpp)
xl_invert_fpclass_test_if_simpler :: (test: u32, use_fcmp: bool) -> u32 {
    inv := (~test) & FC_ALL;
    if inv == {
        case FC_NAN; #through; case FC_SNAN; #through; case FC_QNAN; #through; case FC_INF; #through;
        case FC_POS_INF; #through; case FC_NEG_INF; #through; case FC_NORMAL; #through; case FC_POS_NORMAL; #through;
        case FC_NEG_NORMAL; #through; case FC_SUBNORMAL; #through; case FC_POS_SUBNORMAL; #through;
        case FC_NEG_SUBNORMAL; #through; case FC_ZERO; #through; case FC_POS_ZERO; #through; case FC_NEG_ZERO; #through;
        case FC_FINITE; #through; case FC_POS_FINITE; #through; case FC_NEG_FINITE; #through;
        case FC_ZERO | FC_NAN; #through; case FC_SUBNORMAL | FC_ZERO; #through; case FC_SUBNORMAL | FC_ZERO | FC_NAN;
            return inv;
        case FC_INF | FC_NAN; #through; case FC_POS_INF | FC_NAN; #through; case FC_NEG_INF | FC_NAN;
            return ifx use_fcmp then inv else 0;
    }
    return 0;
}

// TargetLowering::expandIS_FPCLASS (scalar f32/f64; f80 only through the FP-compare forms). Denormal mode IEEE.
xl_expand_is_fpclass :: (dag: *Sel_Dag, result_vt: MVT, op: SDValue, orig_test: u32, no_fp_except: bool) -> SDValue {
    st := dag.xl;
    operand_vt := sd_vt(dag, op);
    is_vec := mvt_is_vector(operand_vt);
    scalar_vt := ifx is_vec then mvt_vector_element_type(operand_vt) else operand_vt;
    test := orig_test;
    if test == 0 return sd_get_constant(dag, 0, result_vt);
    if test == FC_ALL return sd_get_constant(dag, 1, result_vt);
    k := xl_fp_kind_of_mvt(scalar_vt);
    fp_const :: (dag: *Sel_Dag, vt: MVT, words: [] u64) -> SDValue { return sd_get_constant_fp(dag, const_fp_words(xl_type_for_mvt(vt), words), vt); }
    cc_ok :: (st: *X86_Lowering, cc: u32, vt: MVT) -> bool { a := xl_cond_code_action(st, cc, vt); return a == LA_LEGAL || a == LA_CUSTOM; }
    cc_legal :: (st: *X86_Lowering, cc: u32, vt: MVT) -> bool { return xl_cond_code_action(st, cc, vt) == LA_LEGAL; }
    // (vectors take only the constant-free compare form here; the others go to the integer expansion: same values)
    if no_fp_except && xl_is_operation_legal_or_custom(st, ISD.SETCC, scalar_vt) {
        fp_mask := test;
        is_inverted_fp := false;
        inv := xl_invert_fpclass_test_if_simpler(fp_mask, true);
        if inv != 0 { fp_mask = inv; is_inverted_fp = true; }
        ordered_cmp: u32 = ifx is_inverted_fp then cast(u32) ISD.SETUNE else ISD.SETOEQ;
        unordered_cmp: u32 = ifx is_inverted_fp then cast(u32) ISD.SETONE else ISD.SETUEQ;
        ordered_mask := fp_mask & ~cast(u32) FC_NAN;
        if (fp_mask & FC_NAN) != FC_NAN ordered_mask = fp_mask;
        is_ordered := fp_mask == ordered_mask;
        // isFCmpEqualZero (IEEE denormal mode)
        {
            nan_test := fp_mask & FC_NAN;
            om := fp_mask & ~cast(u32) FC_NAN;
            if !is_vec && (nan_test == 0 || nan_test == FC_NAN) && om == FC_ZERO {
                is_cmp0 := nan_test == 0;
                c := ifx is_cmp0 then ordered_cmp else unordered_cmp;
                if cc_ok(st, c, operand_vt) return sd_get_setcc(dag, result_vt, op, fp_const(dag, operand_vt, .[0, 0]), c);
            }
        }
        if fp_mask == FC_NAN && cc_ok(st, ifx is_inverted_fp then cast(u32) ISD.SETO else ISD.SETUO, scalar_vt)
            return sd_get_setcc(dag, result_vt, op, op, ifx is_inverted_fp then cast(u32) ISD.SETO else ISD.SETUO);
        // fcInf / fcInf|fcNan: needs isOperationLegal(ConstantFP), which X86 never has for scalars
        if !is_vec && (ordered_mask == FC_POS_INF || ordered_mask == FC_NEG_INF) {
            c := ifx is_ordered then ordered_cmp else unordered_cmp;
            if cc_ok(st, c, operand_vt) {
                inf := fp_inf(k, ordered_mask == FC_NEG_INF);
                return sd_get_setcc(dag, result_vt, op, sd_get_constant_fp(dag, const_fp_words(xl_type_for_mvt(operand_vt), inf), operand_vt), c);
            }
        }
        if !is_vec && ordered_mask == (FC_SUBNORMAL | FC_ZERO) && !is_ordered {
            ordered_op: u32 = ifx is_inverted_fp then cast(u32) ISD.SETUGE else ISD.SETOLT;
            unordered_op: u32 = ifx is_inverted_fp then cast(u32) ISD.SETOGE else ISD.SETULT;
            if cc_ok(st, ifx is_ordered then ordered_op else unordered_op, operand_vt) {
                abs := sd_get_node(dag, ISD.FABS, operand_vt, op);
                sn := fp_smallest_normalized(k, false);
                return sd_get_setcc(dag, result_vt, abs, sd_get_constant_fp(dag, const_fp_words(xl_type_for_mvt(operand_vt), sn), operand_vt), ifx is_ordered then ordered_op else unordered_op);
            }
        }
        // fcNormal needs isFAbsFree (false on X86)
    }
    // the integer expansion (masks as 128-bit lo/hi pairs: f80's bit patterns are 80 bits wide)
    is_inverted := false;
    inv := xl_invert_fpclass_test_if_simpler(test, false);
    if inv != 0 { test = inv; is_inverted = true; }
    is_f80 := scalar_vt == .f80;
    if scalar_vt != .f32 && scalar_vt != .f64 && !is_f80 xl_fatal(tprint("unsupported: is.fpclass integer expansion for %", mvt_name(operand_vt)));
    if is_f80 && is_vec xl_fatal("unsupported: vector x86_fp80 is.fpclass");
    W :: struct { lo: u64; hi: u64; }
    w_or :: (a: W, b: W) -> W { return .{a.lo | b.lo, a.hi | b.hi}; }
    w_andn :: (a: W, b: W) -> W { return .{a.lo & ~b.lo, a.hi & ~b.hi}; }   // a & ~b
    w_sub :: (a: W, b: W) -> W { lo := a.lo - b.lo; br: u64 = ifx a.lo < b.lo then cast(u64) 1 else 0; return .{lo, a.hi - b.hi - br}; }
    w_shl1 :: (a: W) -> W { return .{a.lo << 1, (a.hi << 1) | (a.lo >> 63)}; }
    bit :: (k: u32) -> W { if k < 64 return .{(cast(u64) 1) << k, 0}; return .{0, (cast(u64) 1) << (k - 64)}; }
    bits := mvt_size_in_bits(scalar_vt);
    int_vt := mvt_get_integer_vt(bits);
    if is_f80 int_vt = evt_get_integer_vt(80);   // the extended EVT i80
    if is_vec int_vt = mvt_get_vector_vt(int_vt, mvt_vector_num_elements(operand_vt));
    cst :: (dag: *Sel_Dag, w: W, vt: MVT) -> SDValue { return sd_get_constant(dag, w.lo, vt, hi = w.hi); }
    op_as_int := sd_get_bitcast(dag, int_vt, op);
    sign_bit := bit(bits - 1);
    value_mask := w_sub(sign_bit, W.{1, 0});                       // all bits but the sign
    // Inf: the exponent all ones (and f80's explicit integer bit)
    mant_bits: u32 = ifx bits == 32 then cast(u32) 23 else ifx bits == 64 then cast(u32) 52 else 64;
    inf := w_andn(value_mask, w_sub(bit(mant_bits), W.{1, 0}));
    if is_f80 inf = w_or(inf, bit(63));
    exp_mask := inf;
    if is_f80 exp_mask = w_andn(inf, bit(63));
    // getLargest & ~Inf: all mantissa bits (f80: without the explicit integer bit)
    all_one_mantissa := ifx is_f80 then W.{0x7FFF_FFFF_FFFF_FFFF, 0} else w_sub(bit(mant_bits), W.{1, 0});
    qnan_bit := ifx is_f80 then bit(62) else bit(mant_bits - 1);
    value_mask_v := cst(dag, value_mask, int_vt);
    sign_bit_v := cst(dag, sign_bit, int_vt);
    exp_mask_v := cst(dag, exp_mask, int_vt);
    zero_v := sd_get_constant(dag, 0, int_vt);
    inf_v := cst(dag, inf, int_vt);
    inversion_v := sd_get_constant(dag, 1, result_vt);   // all ones of i1
    res := SD_NULL;
    append :: (dag: *Sel_Dag, res: *SDValue, part: SDValue, vt: MVT) {
        if sd_is_null(part) return;
        if !sd_is_null(res.*) res.* = sd_get_node(dag, ISD.OR, vt, res.*, part);
        else res.* = part;
    }
    int_bit_is_set := SD_NULL;   // f80: the explicit integer bit is set
    get_int_bit_is_set :: (dag: *Sel_Dag, cache: *SDValue, op_as_int: SDValue, int_vt: MVT, zero_v: SDValue, result_vt: MVT) -> SDValue {
        if sd_is_null(cache.*) {
            m := sd_get_constant(dag, (cast(u64) 1) << 63, int_vt);
            b := sd_get_node(dag, ISD.AND, int_vt, op_as_int, m);
            cache.* = sd_get_setcc(dag, result_vt, b, zero_v, ISD.SETNE);
        }
        return cache.*;
    }
    abs_v := sd_get_node(dag, ISD.AND, int_vt, op_as_int, value_mask_v);
    sign_v := sd_get_setcc(dag, result_vt, op_as_int, sd_get_constant(dag, 0, int_vt), ISD.SETLT);
    partial := SD_NULL;
    if is_f80 {
        // f80: finite numbers are found class by class (their explicit integer bits differ)
    } else if (test & FC_FINITE) == FC_FINITE {
        one := sd_get_constant(dag, 1, ifx is_vec then int_vt else xl_shift_amount_ty(int_vt));
        twice_op := sd_get_node(dag, ISD.SHL, int_vt, op_as_int, one);
        twice_inf := sd_get_node(dag, ISD.SHL, int_vt, exp_mask_v, one);
        partial = sd_get_setcc(dag, result_vt, twice_op, twice_inf, ISD.SETULT);
        test &= ~cast(u32) FC_FINITE;
    } else if (test & FC_FINITE) == FC_POS_FINITE {
        partial = sd_get_setcc(dag, result_vt, op_as_int, exp_mask_v, ISD.SETULT);
        test &= ~cast(u32) FC_POS_FINITE;
    } else if (test & FC_FINITE) == FC_NEG_FINITE {
        partial = sd_get_setcc(dag, result_vt, abs_v, exp_mask_v, ISD.SETLT);
        partial = sd_get_node(dag, ISD.AND, result_vt, partial, sign_v);
        test &= ~cast(u32) FC_NEG_FINITE;
    }
    append(dag, *res, partial, result_vt);
    pc := test & (FC_ZERO | FC_SUBNORMAL);
    if pc == (FC_ZERO | FC_SUBNORMAL) {
        exp_bits := sd_get_node(dag, ISD.AND, int_vt, op_as_int, exp_mask_v);
        append(dag, *res, sd_get_setcc(dag, result_vt, exp_bits, zero_v, ISD.SETEQ), result_vt);
        test &= ~pc & FC_ALL;
    }
    pc = test & FC_ZERO;
    if pc {
        if pc == FC_POS_ZERO partial = sd_get_setcc(dag, result_vt, op_as_int, zero_v, ISD.SETEQ);
        else if pc == FC_ZERO partial = sd_get_setcc(dag, result_vt, abs_v, zero_v, ISD.SETEQ);
        else partial = sd_get_setcc(dag, result_vt, op_as_int, sign_bit_v, ISD.SETEQ);
        append(dag, *res, partial, result_vt);
    }
    pc = test & FC_SUBNORMAL;
    if pc {
        v := ifx pc == FC_POS_SUBNORMAL then op_as_int else abs_v;
        mantissa_v := cst(dag, all_one_mantissa, int_vt);
        vm1 := sd_get_node(dag, ISD.SUB, int_vt, v, sd_get_constant(dag, 1, int_vt));
        partial = sd_get_setcc(dag, result_vt, vm1, mantissa_v, ISD.SETULT);
        if pc == FC_NEG_SUBNORMAL partial = sd_get_node(dag, ISD.AND, result_vt, partial, sign_v);
        append(dag, *res, partial, result_vt);
    }
    pc = test & FC_INF;
    if pc {
        if pc == FC_POS_INF partial = sd_get_setcc(dag, result_vt, op_as_int, inf_v, ISD.SETEQ);
        else if pc == FC_INF partial = sd_get_setcc(dag, result_vt, abs_v, inf_v, ISD.SETEQ);
        else partial = sd_get_setcc(dag, result_vt, op_as_int, cst(dag, w_or(inf, sign_bit), int_vt), ISD.SETEQ);
        append(dag, *res, partial, result_vt);
    }
    pc = test & FC_NAN;
    if pc {
        inf_qnan_v := cst(dag, w_or(inf, qnan_bit), int_vt);
        if pc == FC_NAN {
            partial = sd_get_setcc(dag, result_vt, abs_v, inf_v, ISD.SETGT);
            if is_f80 {
                // unsupported encodings count as NaNs (glibc): (exp(V) == 0) == int_bit
                exp_bits := sd_get_node(dag, ISD.AND, int_vt, abs_v, exp_mask_v);
                exp_is_zero := sd_get_setcc(dag, result_vt, exp_bits, zero_v, ISD.SETEQ);
                is_pseudo := sd_get_setcc(dag, result_vt, get_int_bit_is_set(dag, *int_bit_is_set, op_as_int, int_vt, zero_v, result_vt), exp_is_zero, ISD.SETEQ);
                partial = sd_get_node(dag, ISD.OR, result_vt, partial, is_pseudo);
            }
        } else if pc == FC_QNAN partial = sd_get_setcc(dag, result_vt, abs_v, inf_qnan_v, ISD.SETGE);
        else {
            is_nan := sd_get_setcc(dag, result_vt, abs_v, inf_v, ISD.SETGT);
            is_not_qnan := sd_get_setcc(dag, result_vt, abs_v, inf_qnan_v, ISD.SETLT);
            partial = sd_get_node(dag, ISD.AND, result_vt, is_nan, is_not_qnan);
        }
        append(dag, *res, partial, result_vt);
    }
    pc = test & FC_NORMAL;
    if pc {
        exp_lsb := w_andn(exp_mask, w_shl1(exp_mask));
        exp_minus1 := sd_get_node(dag, ISD.SUB, int_vt, abs_v, cst(dag, exp_lsb, int_vt));
        exp_limit := w_sub(exp_mask, exp_lsb);
        partial = sd_get_setcc(dag, result_vt, exp_minus1, cst(dag, exp_limit, int_vt), ISD.SETULT);
        if pc == FC_NEG_NORMAL partial = sd_get_node(dag, ISD.AND, result_vt, partial, sign_v);
        else if pc == FC_POS_NORMAL {
            pos_sign := sd_get_node(dag, ISD.XOR, result_vt, sign_v, inversion_v);
            partial = sd_get_node(dag, ISD.AND, result_vt, partial, pos_sign);
        }
        if is_f80 partial = sd_get_node(dag, ISD.AND, result_vt, partial, get_int_bit_is_set(dag, *int_bit_is_set, op_as_int, int_vt, zero_v, result_vt));
        append(dag, *res, partial, result_vt);
    }
    if sd_is_null(res) return sd_get_constant(dag, ifx is_inverted then cast(u64) 1 else 0, result_vt);
    if is_inverted res = sd_get_node(dag, ISD.XOR, result_vt, res, inversion_v);
    return res;
}

// APFloat::getSmallestNormalized(Sem, Negative) as words
fp_smallest_normalized :: (k: Type_Kind, neg: bool) -> [] u64 {
    r := NewArray(2, u64,, allocator = temp);
    if k == {
        case .FLOAT;  r[0] = 0x0080_0000; if neg r[0] |= 0x8000_0000; r.count = 1;
        case .DOUBLE; r[0] = 0x0010_0000_0000_0000; if neg r[0] |= 0x8000_0000_0000_0000; r.count = 1;
        case .X86_FP80; r[0] = 0x8000_0000_0000_0000; r[1] = 1; if neg r[1] |= 0x8000;
        case; xl_fatal("unsupported: smallest normalized of this FP type");
    }
    return r;
}

// LowerFCOPYSIGN (scalar f32/f64 through 128-bit vectors)
xl_lower_fcopysign :: (dag: *Sel_Dag, st: *X86_Lowering, op: SDValue) -> SDValue {
    n := op.node;
    mag := sd_op(dag, n, 0);
    sign := sd_op(dag, n, 1);
    vt := sd_node_vt(dag, n, 0);
    if mvt_size_in_bits(sd_vt(dag, sign)) < mvt_size_in_bits(vt) sign = sd_get_node(dag, ISD.FP_EXTEND, vt, sign);
    if mvt_size_in_bits(sd_vt(dag, sign)) > mvt_size_in_bits(vt) sign = sd_get_node(dag, ISD.FP_ROUND, vt, sign, sd_get_int_ptr_constant(dag, 0, true));
    if vt != .f32 && vt != .f64 xl_fatal(tprint("unsupported: FCOPYSIGN of %", mvt_name(vt)));
    logic_vt := ifx vt == .f64 then MVT.v2f64 else MVT.v4f32;
    bits := mvt_size_in_bits(vt);
    sign_bit: u64 = (cast(u64) 1) << (bits - 1);
    sign_mask := xl_get_fp_splat_constant_load(dag, .[sign_bit], logic_vt);
    mag_mask := xl_get_fp_splat_constant_load(dag, .[sign_bit - 1], logic_vt);
    sign = sd_get_node(dag, ISD.SCALAR_TO_VECTOR, logic_vt, sign);
    sign_bits := xl_fp_logic_as_int(dag, st, X86ISD.FAND, logic_vt, sign, sign_mask);
    mag_bits: SDValue;
    if sd_vopc(dag, mag) == ISD.ConstantFP {
        w := const_fp_value(sd_const_fp_value(dag, mag.node))[0] & (sign_bit - 1);
        mag_bits = xl_get_fp_splat_constant_load(dag, .[w], logic_vt);
    } else {
        mag = sd_get_node(dag, ISD.SCALAR_TO_VECTOR, logic_vt, mag);
        mag_bits = xl_fp_logic_as_int(dag, st, X86ISD.FAND, logic_vt, mag, mag_mask);
    }
    or := xl_fp_logic_as_int(dag, st, X86ISD.FOR, logic_vt, mag_bits, sign_bits);
    return sd_get_node(dag, ISD.EXTRACT_VECTOR_ELT, vt, or, sd_get_int_ptr_constant(dag, 0));
}

// SelectionDAGLegalize::ExpandFCOPYSIGN, the FABS/FNEG-legal form (f80 on x87):
// FCOPYSIGN(x, y) => SignBit(y) ? -FABS(x) : FABS(x), the sign bit read through getSignAsIntValue
xl_expand_fcopysign :: (dag: *Sel_Dag, st: *X86_Lowering, n: u32) -> SDValue {
    mag := sd_op(dag, n, 0);
    sign := sd_op(dag, n, 1);
    float_vt := sd_vt(dag, mag);
    sign_vt := sd_vt(dag, sign);
    nbits := mvt_size_in_bits(sign_vt);
    int_value: SDValue;
    sign_mask: u64;
    ivt := mvt_get_integer_vt(nbits);
    if ivt != .INVALID_SIMPLE_VALUE_TYPE && xl_is_type_legal(st, ivt) {
        int_value = sd_get_bitcast(dag, ivt, sign);
        sign_mask = (cast(u64) 1) << (nbits - 1);
    } else {
        // store the float to memory, then load the byte with the sign bit
        load_ty := xl_register_type(st, .i8);
        tmp := xl_create_stack_temporary(dag, sign_vt);
        fi := sd_frame_index(dag, tmp.node);
        chain := sd_get_store(dag, dag.entry, sign, tmp, xl_mmo_fixed_stack(dag, fi, 0, sign_vt, true));
        off := cast(u64) (nbits / 8 - 1);
        int_ptr := sd_get_node(dag, ISD.ADD, sd_vt(dag, tmp), tmp, sd_get_constant(dag, off, sd_vt(dag, tmp)));
        int_value = sd_get_ext_load(dag, ISD.EXTLOAD, load_ty, chain, int_ptr, .i8, xl_mmo_fixed_stack(dag, fi, cast(s64) off, .i8));
        sign_mask = 0x80;
        ivt = load_ty;
    }
    sign_bit := sd_get_node(dag, ISD.AND, ivt, int_value, sd_get_constant(dag, sign_mask, ivt));
    if !(xl_is_operation_legal_or_custom(st, ISD.FABS, float_vt) && xl_is_operation_legal_or_custom(st, ISD.FNEG, float_vt))
        xl_fatal(tprint("unsupported: FCOPYSIGN expansion of % through integers", mvt_name(float_vt)));
    abs := sd_get_node(dag, ISD.FABS, float_vt, mag);
    neg := sd_get_node(dag, ISD.FNEG, float_vt, abs);
    cond := sd_get_setcc(dag, xl_setcc_result_type(st, ivt), sign_bit, sd_get_constant(dag, 0, ivt), ISD.SETNE);
    return sd_get_node(dag, ISD.SELECT, float_vt, cond, neg, abs);
}

// SelectionDAGLegalize::PromoteNode, the FP cases (f16 ops done in f32). SD_NULL: not an FP opcode handled here.
xl_promote_fp_node :: (dag: *Sel_Dag, st: *X86_Lowering, n: u32) -> SDValue {
    opc := sd_opc(dag, n);
    ovt := sd_node_vt(dag, n, 0);
    if opc == ISD.SETCC ovt = sd_vt(dag, sd_op(dag, n, 0));
    if !mvt_is_floating_point(ovt) return SD_NULL;
    nvt := xl_type_to_promote_to(st, opc, ovt);
    round :: (dag: *Sel_Dag, ovt: MVT, v: SDValue, is_trunc := false) -> SDValue {
        return sd_get_node(dag, ISD.FP_ROUND, ovt, v, sd_get_int_ptr_constant(dag, ifx is_trunc then cast(u64) 1 else 0, true));
    }
    ext :: (dag: *Sel_Dag, nvt: MVT, v: SDValue) -> SDValue { return sd_get_node(dag, ISD.FP_EXTEND, nvt, v); }
    if opc == {
        case ISD.FADD; #through; case ISD.FSUB; #through; case ISD.FMUL; #through; case ISD.FDIV; #through;
        case ISD.FREM; #through; case ISD.FMINNUM; #through; case ISD.FMAXNUM; #through; case ISD.FMINIMUM; #through;
        case ISD.FMAXIMUM; #through; case ISD.FMINIMUMNUM; #through; case ISD.FMAXIMUMNUM; #through;
        case ISD.FPOW; #through; case ISD.FATAN2;
            t1 := ext(dag, nvt, sd_op(dag, n, 0));
            t2 := ext(dag, nvt, sd_op(dag, n, 1));
            return round(dag, ovt, sd_get_node(dag, opc, nvt, t1, t2));
        case ISD.FMA;
            t1 := ext(dag, nvt, sd_op(dag, n, 0));
            t2 := ext(dag, nvt, sd_op(dag, n, 1));
            t3 := ext(dag, nvt, sd_op(dag, n, 2));
            return round(dag, ovt, sd_get_node(dag, opc, nvt, t1, t2, t3));
        case ISD.FCOPYSIGN; #through; case ISD.FLDEXP; #through; case ISD.FPOWI;
            t1 := ext(dag, nvt, sd_op(dag, n, 0));
            t3 := sd_get_node(dag, opc, nvt, t1, sd_op(dag, n, 1));
            return round(dag, ovt, t3, opc == ISD.FCOPYSIGN);
        case ISD.FFLOOR; #through; case ISD.FCEIL; #through; case ISD.FRINT; #through; case ISD.FNEARBYINT; #through;
        case ISD.FROUND; #through; case ISD.FROUNDEVEN; #through; case ISD.FTRUNC; #through; case ISD.FNEG; #through;
        case ISD.FSQRT; #through; case ISD.FSIN; #through; case ISD.FCOS; #through; case ISD.FTAN; #through;
        case ISD.FASIN; #through; case ISD.FACOS; #through; case ISD.FATAN; #through; case ISD.FSINH; #through;
        case ISD.FCOSH; #through; case ISD.FTANH; #through; case ISD.FLOG; #through; case ISD.FLOG2; #through;
        case ISD.FLOG10; #through; case ISD.FABS; #through; case ISD.FEXP; #through; case ISD.FEXP2; #through;
        case ISD.FEXP10; #through; case ISD.FCANONICALIZE;
            t1 := ext(dag, nvt, sd_op(dag, n, 0));
            return round(dag, ovt, sd_get_node(dag, opc, nvt, t1));
        case ISD.SETCC;
            t1 := ext(dag, nvt, sd_op(dag, n, 0));
            t2 := ext(dag, nvt, sd_op(dag, n, 1));
            ops: [3] SDValue; ops[0] = t1; ops[1] = t2; ops[2] = sd_op(dag, n, 2);
            return sd_get_node_flags(dag, ISD.SETCC, sd_node_vt(dag, n, 0), ops, dag.n_flags[n]);
    }
    return SD_NULL;
}

// promoteXINT_TO_FP (soft f16/bf16 results): convert to f32, then round
xl_promote_xint_to_fp :: (dag: *Sel_Dag, op: SDValue) -> SDValue {
    n := op.node;
    vt := sd_node_vt(dag, n, 0);
    cvt := sd_get_node(dag, sd_opc(dag, n), .f32, sd_op(dag, n, 0));
    return sd_get_node(dag, ISD.FP_ROUND, vt, cvt, sd_get_int_ptr_constant(dag, 0, true));
}

// SelectionDAG::isKnownNeverNaN, the cheap cases (nnan flag, non-NaN ConstantFP)
xl_is_known_never_nan :: (dag: *Sel_Dag, v: SDValue) -> bool {
    if (dag.n_flags[v.node] & SDF_NNAN) != 0 return true;
    if sd_vopc(dag, v) == ISD.ConstantFP {
        c := sd_const_fp_value(dag, v.node);
        k := type_kind(vtype(c));
        return fp_decode(k, const_fp_value(c)).cat != .NAN;
    }
    return false;
}

// combineFMinNumFMaxNum (an X86 DAG combine that runs at every opt level, before legalization; done here when the
// FMINNUM/FMAXNUM node is legalized): x86 min/max with the NaN input selected away. SD_NULL = no change.
xl_combine_fminnum_fmaxnum :: (dag: *Sel_Dag, st: *X86_Lowering, n: u32) -> SDValue {
    vt := sd_node_vt(dag, n, 0);
    if !((st_hasSSE1(st) && vt == .f32) || (st_hasSSE2(st) && vt == .f64)) return SD_NULL;
    op0 := sd_op(dag, n, 0); op1 := sd_op(dag, n, 1);
    flags := dag.n_flags[n];
    min_max: u32 = ifx sd_opc(dag, n) == ISD.FMAXNUM then cast(u32) ISD.PSEUDO_FMAX else ISD.PSEUDO_FMIN;
    two :: (dag: *Sel_Dag, opc: u32, vt: MVT, a: SDValue, b: SDValue, f: u32) -> SDValue {
        ops: [2] SDValue; ops[0] = a; ops[1] = b; return sd_get_node_flags(dag, opc, vt, ops, f);
    }
    if (flags & SDF_NNAN) != 0 return two(dag, min_max, vt, op0, op1, flags);
    if xl_is_known_never_nan(dag, op1) return two(dag, min_max, vt, op0, op1, flags);
    if xl_is_known_never_nan(dag, op0) return two(dag, min_max, vt, op1, op0, flags);
    if fn_has_fn_attr(mfn.ir_func, .MinSize) return SD_NULL;
    min_or_max := sd_get_node(dag, min_max, vt, op1, op0);
    is_op0_nan := sd_get_setcc(dag, xl_setcc_result_type(st, vt), op0, op0, ISD.SETUO);
    return sd_get_node(dag, ISD.SELECT, vt, is_op0_nan, op1, min_or_max);
}

// translateX86FSETCC: SSE compare predicate (CMPSS/CMPSD immediate) for an ISD condition code; may swap the operands
xl_translate_x86_fsetcc :: (cc: u32, op0: *SDValue, op1: *SDValue) -> u32 {
    ssecc: u32;
    swap := false;
    if cc == {
        case ISD.SETOEQ; #through; case ISD.SETEQ; ssecc = 0;
        case ISD.SETOGT; #through; case ISD.SETGT; swap = true; ssecc = 1;
        case ISD.SETLT; #through; case ISD.SETOLT; ssecc = 1;
        case ISD.SETOGE; #through; case ISD.SETGE; swap = true; ssecc = 2;
        case ISD.SETLE; #through; case ISD.SETOLE; ssecc = 2;
        case ISD.SETUO; ssecc = 3;
        case ISD.SETUNE; #through; case ISD.SETNE; ssecc = 4;
        case ISD.SETULE; swap = true; ssecc = 5;
        case ISD.SETUGE; ssecc = 5;
        case ISD.SETULT; swap = true; ssecc = 6;
        case ISD.SETUGT; ssecc = 6;
        case ISD.SETO; ssecc = 7;
        case ISD.SETUEQ; ssecc = 8;
        case ISD.SETONE; ssecc = 12;
        case; xl_fatal("Unexpected SETCC condition");
    }
    if swap { t := op0.*; op0.* = op1.*; op1.* = t; }
    return ssecc;
}

// LowerSELECT's first case: an SSE scalar FP select of an FP setcc becomes CMPSS/CMPSD + AND/ANDN/OR (no SSE4.1
// blend: that needs SSE41). Returns SD_NULL when it does not apply.
xl_lower_fp_select :: (dag: *Sel_Dag, st: *X86_Lowering, op: SDValue) -> SDValue {
    n := op.node;
    cond := sd_op(dag, n, 0);
    op1 := sd_op(dag, n, 1);
    op2 := sd_op(dag, n, 2);
    vt := sd_vt(dag, op1);
    if sd_vopc(dag, cond) != ISD.SETCC || !xl_is_scalar_fp_in_sse_reg(st, vt) return SD_NULL;
    if vt != sd_vt(dag, sd_op(dag, cond.node, 0)) || !sd_has_one_use(dag, cond.node) return SD_NULL;
    if st_hasAVX(st) || st_hasSSE41(st) xl_fatal("unsupported: FP select lowering with AVX/SSE4.1 (VBLENDV/FSETCCM)");
    c0 := sd_op(dag, cond.node, 0); c1 := sd_op(dag, cond.node, 1);
    ssecc := xl_translate_x86_fsetcc(sd_cond_code(dag, sd_op(dag, cond.node, 2)), *c0, *c1);
    if ssecc >= 8 return SD_NULL;
    cmp := sd_get_node(dag, X86ISD.FSETCC, vt, c0, c1, sd_get_target_constant(dag, cast(s64) ssecc, .i8));
    and_n := sd_get_node(dag, X86ISD.FANDN, vt, cmp, op2);
    and := sd_get_node(dag, X86ISD.FAND, vt, cmp, op1);
    return sd_get_node(dag, X86ISD.FOR, vt, and_n, and);
}

// SelectionDAG::UnrollVectorOp (result count = the vector's element count): one scalar node per element, rebuilt
// with BUILD_VECTOR; the scalar nodes are legalized afterwards (libcalls for FFLOOR & co.)
xl_unroll_vector_op :: (dag: *Sel_Dag, n: u32) -> SDValue {
    vt := sd_node_vt(dag, n, 0);
    evt := mvt_vector_element_type(vt);
    ne := mvt_vector_num_elements(vt);
    nops := sd_nops(dag, n);
    scalars := NewArray(ne, SDValue,, allocator = temp);
    ops := NewArray(nops, SDValue,, allocator = temp);
    for i: 0..ne - 1 {
        for j: 0..nops - 1 {
            o := sd_op(dag, n, j);
            ovt := sd_vt(dag, o);
            if mvt_is_vector(ovt) ops[j] = sd_get_extract_vector_elt(dag, mvt_vector_element_type(ovt), o, cast(u64) i);
            else ops[j] = o;
        }
        scalars[i] = sd_get_node_flags(dag, sd_opc(dag, n), evt, ops, dag.n_flags[n]);
    }
    return sd_get_build_vector(dag, vt, scalars);
}

// The vector FP cases of LowerOperation (called from xl_lower_vector_operation's fallthrough)
xl_lower_vector_operation_fp :: (dag: *Sel_Dag, st: *X86_Lowering, op: SDValue) -> SDValue, bool {
    n := op.node;
    // LowerSELECT of a vector with a scalar condition: X86ISD::CMOV (CMOV_VR128 + EmitLoweredSelect)
    if sd_opc(dag, n) == ISD.SELECT return xl_lower_select(dag, st, op), true;
    if sd_opc(dag, n) == ISD.FCOPYSIGN {
        // LowerFCOPYSIGN, vector form: (mag & ~signmask) | (sign & signmask) as integer logic ops
        vt := sd_node_vt(dag, n, 0);
        if vt != .v2f64 && vt != .v4f32 xl_fatal(tprint("unsupported: FCOPYSIGN of %", mvt_name(vt)));
        mag := sd_op(dag, n, 0); sign := sd_op(dag, n, 1);
        if sd_vt(dag, sign) != vt xl_fatal("unsupported: vector FCOPYSIGN with a different sign type");
        bits := mvt_size_in_bits(mvt_vector_element_type(vt));
        sign_bit: u64 = (cast(u64) 1) << (bits - 1);
        sign_mask := xl_get_fp_splat_constant_load(dag, .[sign_bit], vt);
        mag_mask := xl_get_fp_splat_constant_load(dag, .[sign_bit - 1], vt);
        sign_bits := xl_fp_logic_as_int(dag, st, X86ISD.FAND, vt, sign, sign_mask);
        mag_bits := xl_fp_logic_as_int(dag, st, X86ISD.FAND, vt, mag, mag_mask);
        return xl_fp_logic_as_int(dag, st, X86ISD.FOR, vt, mag_bits, sign_bits), true;
    }
    return SD_NULL, false;
}

// X86TargetLowering::LRINT_LLRINTHelper (x87 source): FIST (current rounding mode) into a stack slot, reload
xl_lrint_llrint_helper :: (dag: *Sel_Dag, st: *X86_Lowering, n: u32) -> SDValue {
    dst_vt := sd_node_vt(dag, n, 0);
    src := sd_op(dag, n, 0);
    src_vt := sd_vt(dag, src);
    if src_vt != .f80 xl_fatal(tprint("unsupported: LRINT_LLRINTHelper from %", mvt_name(src_vt)));
    tmp := xl_create_stack_temporary(dag, dst_vt);
    fi := sd_frame_index(dag, tmp.node);
    ops: [3] SDValue; ops[0] = dag.entry; ops[1] = src; ops[2] = tmp;
    chain := SDValue.{sd_get_mem_node(dag, X86ISD.FIST, sd_get_vt_list(dag, .Other), ops, dst_vt, xl_mmo_fixed_stack(dag, fi, 0, dst_vt, true), 0), 0};
    return sd_get_load(dag, dst_vt, chain, tmp, xl_mmo_fixed_stack(dag, fi, 0, dst_vt, false));
}

// isSoftF16: f16 without AVX512-FP16 (promoted to f32 for arithmetic)
xl_is_soft_f16 :: (st: *X86_Lowering, vt: MVT) -> bool {
    return (vt == .f16 || (mvt_is_vector(vt) && mvt_vector_element_type(vt) == .f16)) && !xs_has(st, X86F_FeatureFP16);
}

// a memory operation on a stack slot as an already-selected machine node (STMXCSR / LDMXCSR: X86 intrinsic nodes
// the matcher would select; target intrinsics are not supported by our isel yet)
xl_mem_machine_node :: (dag: *Sel_Dag, mopc: u32, chain: SDValue, fi: s32) -> SDValue {
    ops: [6] SDValue;
    ops[0] = sd_get_frame_index(dag, fi, .i64, is_target = true);
    ops[1] = sd_get_target_constant(dag, 1, .i8);
    ops[2] = sd_get_register(dag, 0, .i64);
    ops[3] = sd_get_target_constant(dag, 0, .i32);
    ops[4] = sd_get_register(dag, 0, .i16);
    ops[5] = chain;
    return .{sd_get_machine_node(dag, mopc, sd_get_vt_list(dag, .Other), ops), 0};
}

// X86TargetLowering::LowerGET_ROUNDING: x87 control word bits 11:10 through the 0x2d lookup table
xl_lower_get_rounding :: (dag: *Sel_Dag, st: *X86_Lowering, op: SDValue) -> SDValue {
    n := op.node;
    vt := sd_node_vt(dag, n, 0);
    fi := xl_mfi_create_stack_object(2, 1);
    slot := sd_get_frame_index(dag, fi, xl_ptr_vt(dag));
    ops: [2] SDValue; ops[0] = sd_op(dag, n, 0); ops[1] = slot;
    chain := SDValue.{sd_get_mem_node(dag, X86ISD.FNSTCW16m, sd_get_vt_list(dag, .Other), ops, .i16, xl_mmo_fixed_stack_al(dag, fi, 0, .i16, true, 2), 0), 0};
    cwd := sd_get_load(dag, .i16, chain, slot, xl_mmo_fixed_stack_al(dag, fi, 0, .i16, false, 2));
    chain = .{cwd.node, 1};
    shift := sd_get_node(dag, ISD.SRL, .i16, sd_get_node(dag, ISD.AND, .i16, cwd, sd_get_constant(dag, 0xc00, .i16)), sd_get_constant(dag, 9, .i8));
    shift = sd_get_node(dag, ISD.TRUNCATE, .i8, shift);
    lut := sd_get_constant(dag, 0x2d, .i32);
    ret := sd_get_node(dag, ISD.AND, .i32, sd_get_node(dag, ISD.SRL, .i32, lut, shift), sd_get_constant(dag, 3, .i32));
    ret = sd_get_zext_or_trunc(dag, ret, vt);
    mops: [2] SDValue; mops[0] = ret; mops[1] = chain;
    return sd_get_node_vts(dag, ISD.MERGE_VALUES, dag.n_vts[n], mops);
}

// X86TargetLowering::LowerSET_ROUNDING: the x87 control word and, with SSE, MXCSR
xl_lower_set_rounding :: (dag: *Sel_Dag, st: *X86_Lowering, op: SDValue) -> SDValue {
    n := op.node;
    chain := sd_op(dag, n, 0);
    fi := xl_mfi_create_stack_object(4, 2);
    slot := sd_get_frame_index(dag, fi, xl_ptr_vt(dag));
    ops: [2] SDValue; ops[0] = chain; ops[1] = slot;
    chain = .{sd_get_mem_node(dag, X86ISD.FNSTCW16m, sd_get_vt_list(dag, .Other), ops, .i16, xl_mmo_fixed_stack_al(dag, fi, 0, .i16, true, 2), 0), 0};
    cwd := sd_get_load(dag, .i16, chain, slot, xl_mmo_fixed_stack(dag, fi, 0, .i16, false));
    chain = .{cwd.node, 1};
    cwd = sd_get_node(dag, ISD.AND, .i16, cwd, sd_get_constant(dag, 0xf3ff, .i16));
    new_rm := sd_op(dag, n, 1);
    rm_bits: SDValue;
    if sd_vopc(dag, new_rm) == ISD.Constant {
        rm := sd_const_zext(dag, new_rm.node);
        field: u64;
        if rm == {
            case 0; field = 0xC00;   // TowardZero
            case 1; field = 0;       // NearestTiesToEven
            case 2; field = 0x800;   // TowardPositive
            case 3; field = 0x400;   // TowardNegative
            case; xl_fatal("error: rounding mode is not supported by X86 hardware");
        }
        rm_bits = sd_get_constant(dag, field, .i16);
    } else {
        shift_value := sd_get_node(dag, ISD.TRUNCATE, .i8, sd_get_node(dag, ISD.ADD, .i32,
                           sd_get_node(dag, ISD.SHL, .i32, new_rm, sd_get_constant(dag, 1, .i8)), sd_get_constant(dag, 4, .i32)));
        shifted := sd_get_node(dag, ISD.SHL, .i16, sd_get_constant(dag, 0xc9, .i16), shift_value);
        rm_bits = sd_get_node(dag, ISD.AND, .i16, shifted, sd_get_constant(dag, 0xc00, .i16));
    }
    cwd = sd_get_node(dag, ISD.OR, .i16, cwd, rm_bits);
    chain = sd_get_store(dag, chain, cwd, slot, xl_mmo_fixed_stack_al(dag, fi, 0, .i16, true, 2));
    lops: [2] SDValue; lops[0] = chain; lops[1] = slot;
    chain = .{sd_get_mem_node(dag, X86ISD.FLDCW16m, sd_get_vt_list(dag, .Other), lops, .i16, xl_mmo_fixed_stack_al(dag, fi, 0, .i16, false, 2), 0), 0};
    if st_hasSSE1(st) {
        chain = xl_mem_machine_node(dag, X86.STMXCSR, chain, fi);
        mx := sd_get_load(dag, .i32, chain, slot, xl_mmo_fixed_stack(dag, fi, 0, .i32, false));
        chain = .{mx.node, 1};
        mx = sd_get_node(dag, ISD.AND, .i32, mx, sd_get_constant(dag, 0xffff9fff, .i32));
        rb := sd_get_node(dag, ISD.ZERO_EXTEND, .i32, rm_bits);
        rb = sd_get_node(dag, ISD.SHL, .i32, rb, sd_get_constant(dag, 3, .i8));
        mx = sd_get_node(dag, ISD.OR, .i32, mx, rb);
        chain = sd_get_store(dag, chain, mx, slot, xl_mmo_fixed_stack_al(dag, fi, 0, .i32, true, 4));
        chain = xl_mem_machine_node(dag, X86.LDMXCSR, chain, fi);
    }
    return chain;
}

// X86TargetLowering::LowerFP_TO_INT_SAT (scalar f32 / f64 sources; the exactly-representable-bounds form only: the
// compare-and-select form for inexact bounds fails loudly)
xl_lower_fp_to_int_sat :: (dag: *Sel_Dag, st: *X86_Lowering, op: SDValue) -> SDValue {
    n := op.node;
    is_signed := sd_opc(dag, n) == ISD.FP_TO_SINT_SAT;
    fp_to_int: u32 = ifx is_signed then cast(u32) ISD.FP_TO_SINT else ISD.FP_TO_UINT;
    src := sd_op(dag, n, 0);
    src_vt := sd_vt(dag, src);
    dst_vt := sd_node_vt(dag, n, 0);
    tmp_vt := dst_vt;
    sat_vt := cast(MVT) dag.n_aux[sd_op(dag, n, 1).node];
    if mvt_is_vector(dst_vt) || (src_vt != .f32 && src_vt != .f64) xl_fatal(tprint("unsupported: FP_TO_%INT_SAT from %", ifx is_signed then "S" else "U", mvt_name(src_vt)));
    sat_width := cast(u32) mvt_size_in_bits(sat_vt);
    dst_width := cast(u32) mvt_size_in_bits(dst_vt);
    tmp_width := dst_width;
    // Promote result of FP_TO_*INT to at least 32 bits.
    if tmp_width < 32 { tmp_vt = .i32; tmp_width = 32; }
    // Promote conversions to unsigned 32-bit to 64-bit, because it will allow us to use a native signed conversion.
    if sat_width == 32 && !is_signed { tmp_vt = .i64; tmp_width = 64; }
    // If the saturation width is smaller than the size of the temporary result, we can always use signed conversion.
    if sat_width < tmp_width fp_to_int = ISD.FP_TO_SINT;
    // Determine minimum and maximum integer values and their corresponding floating-point values.
    min_int, max_int: float64;
    if is_signed { max_int = cast(float64) (((cast(u64) 1) << (sat_width - 1)) - 1); min_int = -max_int - 1; }
    else { min_int = 0; max_int = cast(float64) (((cast(u64) 1) << (sat_width - 1)) - 1) * 2 + 1; }
    mant := ifx src_vt == .f32 then 24 else 53;
    // the bounds are exact when the integer fits the significand (|bound| < 2^mant)
    exact := sat_width <= cast(u32) mant + (ifx is_signed then cast(u32) 1 else 0);
    if !exact xl_fatal("unsupported: FP_TO_INT_SAT with bounds that are not exactly representable (the compare-and-select form)");
    fp_const :: (dag: *Sel_Dag, vt: MVT, x: float64) -> SDValue {
        if vt == .f64 { y := x; return sd_get_constant_fp(dag, const_fp_words(type_simple(.DOUBLE), .[(cast(*u64) *y).*]), vt); }
        f := cast(float32) x;
        return sd_get_constant_fp(dag, const_fp_words(type_simple(.FLOAT), .[cast(u64) (cast(*u32) *f).*]), vt);
    }
    min_float := fp_const(dag, src_vt, min_int);
    max_float := fp_const(dag, src_vt, max_int);
    if dst_vt != tmp_vt {
        // Clamp by MinFloat from below. If Src is NaN, propagate NaN.
        min_clamped := sd_get_node(dag, ISD.PSEUDO_FMAX, src_vt, min_float, src);
        // Clamp by MaxFloat from above. If Src is NaN, propagate NaN.
        both_clamped := sd_get_node(dag, ISD.PSEUDO_FMIN, src_vt, max_float, min_clamped);
        // Convert clamped value to integer. NaN will become INDVAL, with the top bit set and the rest zero;
        // truncation will discard the top bit, resulting in zero.
        fp_to_int_v := sd_get_node(dag, fp_to_int, tmp_vt, both_clamped);
        return sd_get_node(dag, ISD.TRUNCATE, dst_vt, fp_to_int_v);
    }
    // Clamp by MinFloat from below. If Src is NaN, the result is MinFloat.
    min_clamped := sd_get_node(dag, ISD.PSEUDO_FMAX, src_vt, src, min_float);
    // Clamp by MaxFloat from above. NaN cannot occur.
    both_clamped := sd_get_node(dag, X86ISD.FMINC, src_vt, min_clamped, max_float);
    fp_to_int_v := sd_get_node(dag, fp_to_int, dst_vt, both_clamped);
    if !is_signed return fp_to_int_v;   // NaN was mapped to MinFloat, which is zero
    // Otherwise, select zero if Src is NaN.
    zero := sd_get_constant(dag, 0, dst_vt);
    return sd_get_node(dag, ISD.SELECT_CC, dst_vt, src, src, zero, fp_to_int_v, sd_get_cond_code(dag, ISD.SETUO));
}
