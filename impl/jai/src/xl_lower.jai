// X86TargetLowering: argument / return / call lowering for the SysV x86-64 C calling convention.
// Ports llvm/lib/Target/X86/X86ISelLoweringCall.cpp (CanLowerReturn, LowerReturn, LowerCallResult,
// LowerMemArgument, LowerFormalArguments, LowerMemOpCallTo, LowerCall, getRegisterTypeForCallingConv,
// getNumRegistersForCallingConv) and LowerGlobalOrExternal / getGlobalWrapperKind of X86ISelLowering.cpp,
// classifyGlobalReference / classifyGlobalFunctionReference / classifyLocalReference of X86Subtarget.cpp.
//
// Not yet ported (fail loudly with "unsupported: ..."): tail calls (isEligibleForSiblingCallOpt; llc -O0 never
// tail-calls unless musttail), varargs callee (VarArgsLoweringHelper), byval call operands (memcpy), x87 returns
// (FP0/FP1 + FP stackifier), v*i1 masks, MMX, Win64, 32-bit x86, PIC GOT base.
//
// SDLoc: the DAG has none; nodes take IROrder from dag.cur_order (jai_cg_sdag).

// X86II target operand flags (X86BaseInfo.h): jai_cg_mir's mi_target.jai defines them; until that is loaded
// (jai_cg_sdag's SD_USE_MIR) the ones used here are declared locally.
#if !SD_USE_MIR {
    X86II_MO_NO_FLAG :: 0; X86II_MO_PIC_BASE_OFFSET :: 2; X86II_MO_GOT :: 3; X86II_MO_GOTOFF :: 4;
    X86II_MO_GOTPCREL :: 5; X86II_MO_GOTPCREL_NORELAX :: 6; X86II_MO_PLT :: 7;
}

// Relocation model / code model of the TargetMachine (llc -relocation-model, -code-model).
Reloc_Model :: enum u8 { Static; PIC_; DynamicNoPIC; ROPI; RWPI; ROPI_RWPI; }
xl_reloc_model: Reloc_Model = .Static;   // set by llc's -relocation-model (getEffectiveRelocModel: Static on ELF)

// TargetLowering::CallLoweringInfo (the fields LowerCall reads; built by SelectionDAGBuilder::LowerCallTo).
Call_Lowering_Info :: struct {
    chain: SDValue;
    ret_ty: Type_Id;
    callee: SDValue;
    cc: u32;
    is_var_arg: bool;
    is_tail_call: bool;
    is_must_tail: bool;
    does_not_return: bool;
    is_indirect: bool;              // CB->isIndirectCall()
    cb: Value_Id = NONE;            // the call instruction, NONE for libcalls
    outs: [..] Isd_Output_Arg;
    out_vals: [..] SDValue;
    ins: [..] Isd_Input_Arg;
}

// ---------------------------------------------------------------- helpers

xl_ptr_vt :: (dag: *Sel_Dag) -> MVT { return .i64; }   // x86-64 LP64 only for now

// The register class LowerFormalArguments picks for an incoming register argument.
xl_arg_reg_class :: (st: *X86_Lowering, vt: MVT) -> u32 {
    if vt == {
        case .i8;  return X86.GR8RegClassID;
        case .i16; return X86.GR16RegClassID;
        case .i32; return X86.GR32RegClassID;
        case .i64; return X86.GR64RegClassID;
        case .f16; return cast(u32) ifx st_hasAVX512(st) then X86.FR16XRegClassID else X86.FR16RegClassID;
        case .f32; return cast(u32) ifx st_hasAVX512(st) then X86.FR32XRegClassID else X86.FR32RegClassID;
        case .f64; return cast(u32) ifx st_hasAVX512(st) then X86.FR64XRegClassID else X86.FR64RegClassID;
        case .f80; return X86.RFP80RegClassID;
        case .f128; return X86.VR128RegClassID;
    }
    if mvt_is_vector(vt) {
        bits := mvt_size_in_bits(vt);
        if bits == 512 return X86.VR512RegClassID;
        if bits == 256 return cast(u32) ifx st_hasVLX(st) then X86.VR256XRegClassID else X86.VR256RegClassID;
        if bits == 128 return cast(u32) ifx st_hasVLX(st) then X86.VR128XRegClassID else X86.VR128RegClassID;
    }
    xl_fatal(tprint("unsupported: argument of type % in a register", mvt_name(vt)));
    return 0;
}

xl_unsupported_cc :: (st: *X86_Lowering, cc: u32) {
    if !st_is64Bit(st) xl_fatal("unsupported: 32-bit x86 calling conventions");
    if st_isTargetWin64(st) xl_fatal("unsupported: Win64 calling convention");
    if cc != CallingConv.C && cc != CallingConv.X86_64_SysV && cc != CallingConv.Fast && cc != CallingConv.Cold
        xl_fatal(tprint("unsupported: calling convention %", cc));
}

// X86::isCalleePop: only 32-bit stdcall/fastcall/... and guaranteed-TCO conventions pop; never for SysV C.
xl_is_callee_pop :: (cc: u32, is64: bool, is_var_arg: bool) -> bool {
    if is_var_arg return false;
    if cc == CallingConv.X86_StdCall || cc == CallingConv.X86_FastCall || cc == CallingConv.X86_ThisCall || cc == CallingConv.X86_VectorCall
        return !is64;
    return false;
}

// TargetMachine::shouldAssumeDSOLocal (ELF).
xl_should_assume_dso_local :: (gv: Value_Id) -> bool {
    if gv == NONE return false;
    g := glob(gv);
    // GlobalValue::maybeSetDsoLocal: local linkage and hidden/protected visibility imply dso_local
    return g.dso_local || g.linkage == .INTERNAL || g.linkage == .PRIVATE || g.visibility != 0;
}

// X86Subtarget::classifyLocalReference (64-bit ELF, small code model)
xl_classify_local_reference :: (st: *X86_Lowering, rm: Reloc_Model, gv: Value_Id) -> u8 {
    if rm == .Static return X86II_MO_NO_FLAG;   // !isPositionIndependent()
    return X86II_MO_NO_FLAG;                    // 64-bit ELF, small code model, not a large global
}
// X86Subtarget::classifyGlobalReference (64-bit ELF, small code model)
xl_classify_global_reference :: (st: *X86_Lowering, rm: Reloc_Model, gv: Value_Id) -> u8 {
    // Absolute symbols can be referenced directly.
    if gv != NONE {
        has_cr, cr := isel_absolute_symbol_range(gv);
        if has_cr {
            // See if we can use the 8-bit immediate form. Note that some instructions will sign extend the immediate
            // operand, so to be conservative we only accept the range [0,128).
            if ap_ult(cr_umax(cr), ap_from_u64(cr.lo.bits, 128)) return X86II_MO_ABS8;
            return X86II_MO_NO_FLAG;
        }
    }
    if xl_should_assume_dso_local(gv) return xl_classify_local_reference(st, rm, gv);
    return X86II_MO_GOTPCREL;
}
// X86Subtarget::classifyGlobalFunctionReference (64-bit ELF)
xl_classify_global_function_reference :: (st: *X86_Lowering, rm: Reloc_Model, gv: Value_Id) -> u8 {
    if xl_should_assume_dso_local(gv) return X86II_MO_NO_FLAG;
    if gv != NONE && vkind(gv) == .FUNCTION && fn_has_fn_attr(gv, .NonLazyBind) return X86II_MO_GOTPCREL;
    return X86II_MO_PLT;
}
xl_is_global_stub_reference :: (f: u8) -> bool { return f == X86II_MO_GOT || f == X86II_MO_GOTPCREL || f == X86II_MO_GOTPCREL_NORELAX; }
xl_is_global_relative_to_pic_base :: (f: u8) -> bool { return f == X86II_MO_GOTOFF || f == X86II_MO_GOT || f == X86II_MO_PIC_BASE_OFFSET; }

// X86TargetLowering::getGlobalWrapperKind
xl_global_wrapper_kind :: (rm: Reloc_Model, f: u8, gv: Value_Id = NONE) -> u32 {
    // References to absolute symbols are never PC-relative.
    if gv != NONE { has_cr, _ := isel_absolute_symbol_range(gv); if has_cr return X86ISD.Wrapper; }
    pic_rip_rel := rm != .Static;   // isPICStyleRIPRel: 64-bit, position independent
    if pic_rip_rel && f == X86II_MO_NO_FLAG return X86ISD.WrapperRIP;
    if f == X86II_MO_GOTPCREL || f == X86II_MO_GOTPCREL_NORELAX return X86ISD.WrapperRIP;
    return X86ISD.Wrapper;
}

// X86TargetLowering::LowerGlobalOrExternal (no absolute symbols, small code model, no PIC base register)
xl_lower_global_or_external :: (dag: *Sel_Dag, op: SDValue, for_call: bool) -> SDValue {
    st := dag.xl;
    rm := xl_reloc_model;
    n := op.node;
    gv: Value_Id = NONE;
    offset: s64 = 0;
    sym: string;
    is_gv := sd_opc(dag, n) == ISD.GlobalAddress;
    if is_gv { gv = xl_sd_global(dag, n); offset = xl_sd_global_offset(dag, n); }
    else sym = xl_sd_symbol(dag, n);
    flags := ifx for_call then xl_classify_global_function_reference(st, rm, gv) else xl_classify_global_reference(st, rm, gv);
    has_pic_reg := xl_is_global_relative_to_pic_base(flags);
    needs_load := xl_is_global_stub_reference(flags);
    if has_pic_reg xl_fatal("unsupported: PIC base register (32-bit PIC)");
    ptr_vt := sd_vt(dag, op);
    result: SDValue;
    if is_gv {
        global_offset: s64 = 0;
        // X86::isOffsetSuitableForCodeModel(Offset, Small, hasSymbolicDisplacement=true)
        if flags == X86II_MO_NO_FLAG && offset >= -0x8000_0000 && offset < 16 * 1024 * 1024 { global_offset = offset; offset = 0; }
        result = sd_get_global_address(dag, gv, ptr_vt, global_offset, true, flags);
    } else {
        result = sd_get_external_symbol(dag, sym, ptr_vt, true, flags);
    }
    if for_call && !needs_load && !has_pic_reg && offset == 0 return result;
    result = sd_get_node(dag, xl_global_wrapper_kind(rm, flags, gv), ptr_vt, result);
    if needs_load result = sd_get_load(dag, ptr_vt, dag.entry, result, xl_mmo_got(dag, ptr_vt));
    if offset != 0 result = sd_get_node(dag, ISD.ADD, ptr_vt, result, sd_get_constant(dag, cast(u64) offset, ptr_vt));
    return result;
}

// ---------------------------------------------------------------- calling-convention register types

// X86TargetLowering::getRegisterTypeForCallingConv (no v*i1 / f16-without-SSE2 / x87 special cases yet).
xl_get_register_type_for_calling_conv :: (dag: *Sel_Dag, cc: u32, vt: MVT) -> MVT {
    st := dag.xl;
    if mvt_is_vector(vt) && mvt_vector_element_type(vt) == .i1 xl_fatal("unsupported: v*i1 arguments");
    if (vt == .f64 || vt == .f32) && !st_hasSSE1(st) xl_fatal("unsupported: FP arguments without SSE");
    return xl_register_type(st, vt);
}
xl_get_num_registers_for_calling_conv :: (dag: *Sel_Dag, cc: u32, vt: MVT) -> u32 {
    st := dag.xl;
    if mvt_is_vector(vt) && mvt_vector_element_type(vt) == .i1 xl_fatal("unsupported: v*i1 arguments");
    return xl_num_registers(st, vt);
}

// ---------------------------------------------------------------- CanLowerReturn / LowerReturn

xl_can_lower_return :: (dag: *Sel_Dag, cc: u32, is_var_arg: bool, outs: [] Isd_Output_Arg) -> bool {
    locs: [..] CC_Val_Assign;
    locs.allocator = temp;
    s: Cc_State;
    cc_state_init(*s, cc, is_var_arg, dag.xl, *locs);
    return cc_check_return(*s, outs, .RetCC_X86);
}

xl_lower_return :: (dag: *Sel_Dag, chain_in: SDValue, cc: u32, is_var_arg: bool, outs: [] Isd_Output_Arg, out_vals: [] SDValue) -> SDValue {
    st := dag.xl;
    xl_unsupported_cc(st, cc);
        chain := chain_in;
    rv_locs: [..] CC_Val_Assign;
    rv_locs.allocator = temp;
    s: Cc_State;
    cc_state_init(*s, cc, is_var_arg, st, *rv_locs);
    cc_analyze_return(*s, outs, .RetCC_X86);

    Reg_Val :: struct { reg: u32; val: SDValue; }
    ret_vals: [..] Reg_Val;
    ret_vals.allocator = temp;
    outs_index := 0;
    for va: rv_locs {
        assert(va.kind == .REG, "Can only return in registers!");
        val := out_vals[outs_index];
        if va.loc_info == {
            case .SExt; val = sd_get_node(dag, ISD.SIGN_EXTEND, va.loc_vt, val);
            case .ZExt; val = sd_get_node(dag, ISD.ZERO_EXTEND, va.loc_vt, val);
            case .AExt; val = sd_get_node(dag, ISD.ANY_EXTEND, va.loc_vt, val);
            case .BCvt; val = sd_get_bitcast(dag, va.loc_vt, val);
        }
        if va.reg == X86.FP0 || va.reg == X86.FP1 {
            // Returns in ST0/ST1 are operands of the RET (the FP stackifier handles them); an SSE-class value is
            // FP_EXTENDed to the FP stack register class first.
            if xl_is_scalar_fp_in_sse_reg(st, va.val_vt) val = sd_get_node(dag, ISD.FP_EXTEND, .f80, val);
            array_add(*ret_vals, .{va.reg, val});
            outs_index += 1;
            continue;
        }
        if va.is_custom xl_fatal("unsupported: v64i1 return");
        array_add(*ret_vals, .{va.reg, val});
        outs_index += 1;
    }

    glue := SD_NULL;
    ret_ops: [..] SDValue;
    ret_ops.allocator = temp;
    array_add(*ret_ops, chain);
    array_add(*ret_ops, sd_get_target_constant(dag, xl_mf_bytes_to_pop_on_return(), .i32));
    for ret_vals {
        if it.reg == X86.FP0 || it.reg == X86.FP1 { array_add(*ret_ops, it.val); continue; }   // no copytoreg
        chain = sd_get_copy_to_reg_glued(dag, chain, it.reg, it.val, glue);
        glue = SDValue.{chain.node, 1};
        array_add(*ret_ops, sd_get_register(dag, it.reg, sd_vt(dag, it.val)));
    }
    if xl_mf_sret_return_reg() != 0 {
        val := sd_get_copy_from_reg(dag, ret_ops[0], xl_mf_sret_return_reg(), xl_ptr_vt(dag));
        ret_reg := cast(u32) X86.RAX;
        chain = sd_get_copy_to_reg_glued(dag, chain, ret_reg, val, glue);
        glue = SDValue.{chain.node, 1};
        array_add(*ret_ops, sd_get_register(dag, ret_reg, xl_ptr_vt(dag)));
    }
    ret_ops[0] = chain;
    if glue.node != SD_NULL.node array_add(*ret_ops, glue);
    return sd_get_node_vts(dag, X86ISD.RET_GLUE, sd_get_vt_list(dag, .Other), ret_ops);
}

// ---------------------------------------------------------------- LowerFormalArguments

// X86TargetLowering::LowerMemArgument (no copy elision of split values beyond the first part, no byval TCO).
xl_lower_mem_argument :: (dag: *Sel_Dag, chain: SDValue, cc: u32, ins: [] Isd_Input_Arg, va: CC_Val_Assign, i: s64) -> SDValue {
    flags := ins[i].flags;
    is_immutable := !isd_arg_flags_is_by_val(flags);
    ptr_vt := xl_ptr_vt(dag);
    val_vt := ifx va.loc_info == .Indirect then va.loc_vt else va.val_vt;
    if isd_arg_flags_is_by_val(flags) {
        bytes := isd_arg_flags_byval_size(flags);
        if bytes == 0 bytes = 1;
        fi := xl_mfi_create_fixed_object(bytes, va.offset, is_immutable, is_aliased = true);
        return sd_get_frame_index(dag, fi, ptr_vt);
    }
    arg_vt := ins[i].arg_vt;
    scalarized_vector := mvt_is_vector(arg_vt) && !mvt_is_vector(va.loc_vt);
    if isd_arg_flags_is_copy_elision_candidate(flags) && va.loc_info != .Indirect && !scalarized_vector {
        if ins[i].part_offset == 0 {
            fi := xl_mfi_create_fixed_object((mvt_size_in_bits(arg_vt) + 7) / 8, va.offset, false);
            addr := sd_get_frame_index(dag, fi, ptr_vt);
            return sd_get_load(dag, val_vt, chain, addr, xl_mmo_fixed_stack(dag, fi, 0, val_vt));
        }
        // Not the first piece of an argument in memory: load from the fixed object the first piece created
        part_begin := va.offset;
        part_end := part_begin + mvt_size_in_bits(val_vt) / 8;
        #if SD_USE_MIR {
            fi := cast(s32) mfi_object_index_begin();
            while mfi_is_fixed(fi) {
                ob := mfi_object(fi);
                if ob.sp_offset <= part_begin && part_end <= ob.sp_offset + ob.size break;
                fi += 1;
            }
            if mfi_is_fixed(fi) {
                off := cast(s64) ins[i].part_offset;
                addr := sd_get_node(dag, ISD.ADD, ptr_vt, sd_get_frame_index(dag, fi, ptr_vt), sd_get_int_ptr_constant(dag, cast(u64) off));
                return sd_get_load(dag, val_vt, chain, addr, xl_mmo_fixed_stack(dag, fi, off, val_vt));
            }
        }
    }
    fi := xl_mfi_create_fixed_object(mvt_size_in_bits(val_vt) / 8, va.offset, is_immutable);
    // MFI.setObjectZExt/SExt: only read by optimizations; not modelled.
    fin := sd_get_frame_index(dag, fi, ptr_vt);
    return sd_get_load(dag, val_vt, chain, fin, xl_mmo_fixed_stack(dag, fi, 0, val_vt));
}

xl_lower_formal_arguments :: (dag: *Sel_Dag, chain_in: SDValue, cc: u32, is_var_arg: bool, ins: [] Isd_Input_Arg, in_vals: *[..] SDValue) -> SDValue {
    st := dag.xl;
    xl_unsupported_cc(st, cc);
        chain := chain_in;
    arg_locs: [..] CC_Val_Assign;
    arg_locs.allocator = temp;
    s: Cc_State;
    cc_state_init(*s, cc, is_var_arg, st, *arg_locs);
    cc_analyze_formal_arguments(*s, ins, .CC_X86);   // AnalyzeArguments == AnalyzeFormalArguments
    cc_apply_max_alignment(dag, *s);

    ins_index := 0;
    for va: arg_locs {
        arg_value: SDValue;
        if va.kind == .REG {
            reg_vt := va.loc_vt;
            if va.is_custom xl_fatal("unsupported: v64i1 argument");
            rc := xl_arg_reg_class(st, reg_vt);
            vreg := xl_mf_add_live_in(va.reg, rc);
            arg_value = sd_get_copy_from_reg(dag, chain, vreg, reg_vt);
            if va.loc_info == .SExt
                arg_value = sd_get_node(dag, ISD.AssertSext, reg_vt, arg_value, sd_get_value_type(dag, va.val_vt));
            else if va.loc_info == .ZExt
                arg_value = sd_get_node(dag, ISD.AssertZext, reg_vt, arg_value, sd_get_value_type(dag, va.val_vt));
            else if va.loc_info == .BCvt
                arg_value = sd_get_bitcast(dag, va.val_vt, arg_value);
            if cc_is_extend(va) {
                if mvt_is_vector(reg_vt) xl_fatal("unsupported: MMX / mask argument");
                arg_value = sd_get_node(dag, ISD.TRUNCATE, va.val_vt, arg_value);
            }
        } else {
            arg_value = xl_lower_mem_argument(dag, chain, cc, ins, va, ins_index);
        }
        if va.loc_info == .Indirect && !(isd_arg_flags_is_by_val(ins[ins_index].flags) && va.kind == .REG)
            arg_value = sd_get_load(dag, va.val_vt, chain, arg_value, xl_mmo_unknown(dag, va.val_vt));
        array_add(in_vals, arg_value);
        ins_index += 1;
    }

    for ins {
        if isd_arg_flags_is_swift_async(it.flags) xl_fatal("unsupported: swiftasync");
        if isd_arg_flags_is_sret(it.flags) {
            assert(xl_mf_sret_return_reg() == 0, "SRet return has already been set");
            reg := xl_mri_create_vreg(X86.GR64RegClassID);
            xl_mf_set_sret_return_reg(reg);
            copy := sd_get_copy_to_reg(dag, dag.entry, reg, in_vals.*[it_index]);
            chain = sd_get_node(dag, ISD.TokenFactor, .Other, copy, chain);
            break;
        }
    }

    stack_size := cc_get_stack_size(*s);
    if is_var_arg xl_lower_var_args_parameters(dag, *s, cc, *chain, stack_size);
    xl_mf_set_bytes_to_pop_on_return(0);
    xl_mf_set_arg_area_size(stack_size);
    return chain;
}

// ---------------------------------------------------------------- varargs callee (VarArgsLoweringHelper)

XL_ARG_GPRS_64 :: u16.[X86.RDI, X86.RSI, X86.RDX, X86.RCX, X86.R8, X86.R9];
XL_ARG_XMMS_64 :: u16.[X86.XMM0, X86.XMM1, X86.XMM2, X86.XMM3, X86.XMM4, X86.XMM5, X86.XMM6, X86.XMM7];

// get64BitArgumentXMMs (SysV): none without SSE1, with soft-float or noimplicitfloat
xl_arg_xmms_64 :: (st: *X86_Lowering) -> [] u16 {
    if !st_hasSSE1(st) return .[];
    #if SD_USE_MIR { if mfn.ir_func != NONE && fn_has_fn_attr(mfn.ir_func, .NoImplicitFloat) return .[]; }
    return XL_ARG_XMMS_64;
}

// VarArgsLoweringHelper::lowerVarArgsParameters (SysV x86-64; musttail forwarding fails loudly)
xl_lower_var_args_parameters :: (dag: *Sel_Dag, s: *Cc_State, cc: u32, chain: *SDValue, stack_size: s64) {
    #if SD_USE_MIR {
        mfn.x86.varargs_frame_index = 0xAAAAAAA;
        mfn.x86.reg_save_frame_index = 0xAAAAAAA;
        if mfn.frame.has_va_start xl_create_var_arg_area_and_store_registers(dag, s, cc, chain, stack_size);
        if mfn.frame.has_must_tail_in_var_arg_func xl_fatal("unsupported: musttail call in a varargs function");
    } else xl_no_mf();
}

// VarArgsLoweringHelper::createVarArgAreaAndStoreRegisters (64-bit SysV)
xl_create_var_arg_area_and_store_registers :: (dag: *Sel_Dag, s: *Cc_State, cc: u32, chain: *SDValue, stack_size: s64) {
  #if SD_USE_MIR {
    st := dag.xl;
    ptr_vt := xl_ptr_vt(dag);
    mfn.x86.varargs_frame_index = xl_mfi_create_fixed_object(1, stack_size, true);
    arg_gprs := XL_ARG_GPRS_64;
    arg_xmms := xl_arg_xmms_64(st);
    num_int_regs := cc_get_first_unallocated(s, arg_gprs);
    num_xmm_regs := cc_get_first_unallocated(s, arg_xmms);
    mfn.x86.varargs_gp_offset = cast(u32) (num_int_regs * 8);
    mfn.x86.varargs_fp_offset = cast(u32) (arg_gprs.count * 8 + num_xmm_regs * 16);
    mfn.x86.reg_save_frame_index = xl_mfi_create_stack_object(arg_gprs.count * 8 + arg_xmms.count * 16, 4);

    live_gprs: [..] SDValue; live_gprs.allocator = temp;
    live_xmms: [..] SDValue; live_xmms.allocator = temp;
    al_val := SD_NULL;
    for k: num_int_regs..arg_gprs.count - 1 {
        gpr := xl_mf_add_live_in(arg_gprs[k], X86.GR64RegClassID);
        array_add(*live_gprs, sd_get_copy_from_reg(dag, chain.*, gpr, .i64));
    }
    if num_xmm_regs < arg_xmms.count {
        al := xl_mf_add_live_in(X86.AL, X86.GR8RegClassID);
        al_val = sd_get_copy_from_reg(dag, chain.*, al, .i8);
        for k: num_xmm_regs..arg_xmms.count - 1 {
            // FastRegisterAllocator spills virtual registers at block boundaries; VASTART_SAVE_XMM_REGS takes the
            // physical registers so the xmm uses stay behind the %al check.
            xl_mri_add_live_in(arg_xmms[k], 0);
            array_add(*live_xmms, sd_get_register(dag, arg_xmms[k], .v4f32));
        }
    }

    mem_ops: [..] SDValue; mem_ops.allocator = temp;
    rsfi := mfn.x86.reg_save_frame_index;
    rsfin := sd_get_frame_index(dag, rsfi, ptr_vt);
    offset := cast(s64) mfn.x86.varargs_gp_offset;
    for val: live_gprs {
        fin := sd_get_node(dag, ISD.ADD, ptr_vt, rsfin, sd_get_int_ptr_constant(dag, cast(u64) offset));
        store := sd_get_store(dag, SDValue.{val.node, 1}, val, fin, xl_mmo_fixed_stack(dag, rsfi, offset, .i64, is_store = true));
        array_add(*mem_ops, store);
        offset += 8;
    }
    if live_xmms.count {
        ops: [..] SDValue; ops.allocator = temp;
        array_add(*ops, chain.*);
        array_add(*ops, al_val);
        array_add(*ops, rsfin);
        array_add(*ops, sd_get_target_constant(dag, cast(s64) mfn.x86.varargs_fp_offset, .i32));
        for live_xmms array_add(*ops, it);
        m: Sd_Mem_Operand;
        m.fi = rsfi; m.offset = offset; m.flags = SD_MMO_STORE; m.size = 128; m.align = 16;
        mmo := sd_new_mmo(dag, m);
        n := sd_get_mem_node(dag, X86ISD.VASTART_SAVE_XMM_REGS, sd_get_vt_list(dag, .Other), ops, .i8, mmo, 0);
        array_add(*mem_ops, SDValue.{n, 0});
    }
    if mem_ops.count chain.* = sd_get_token_factor(dag, mem_ops);
  } else xl_no_mf();
}

// X86TargetLowering::LowerVASTART (SysV x86-64: fill in the __va_list_tag)
xl_lower_vastart :: (dag: *Sel_Dag, st: *X86_Lowering, op: SDValue) -> SDValue {
  #if SD_USE_MIR {
    n := op.node;
    chain := sd_op(dag, n, 0);
    ptr := sd_op(dag, n, 1);
    ptr_vt := sd_vt(dag, ptr);
    sv := xl_sd_src_value(dag, sd_op(dag, n, 2).node);
    if st_isTargetWin64(st) xl_fatal("unsupported: Win64 va_start");
    mmo_sv :: (dag: *Sel_Dag, sv: Value_Id, offset: s64, vt: MVT) -> u32 {
        m: Sd_Mem_Operand;
        m.ptr = sv; m.offset = offset; m.flags = SD_MMO_STORE; m.size = xl_store_size(vt);
        // MachinePointerInfo(SV, Off) with no alignment given: getStore uses getEVTAlign(VT)
        m.align = xl_abi_align(vt);
        return sd_new_mmo(dag, m);
    }
    mem_ops: [4] SDValue;
    fin := ptr;
    mem_ops[0] = sd_get_store(dag, chain, sd_get_constant(dag, mfn.x86.varargs_gp_offset, .i32), fin, mmo_sv(dag, sv, 0, .i32));
    fin = sd_get_node(dag, ISD.ADD, ptr_vt, fin, sd_get_constant(dag, 4, ptr_vt));   // getMemBasePlusOffset
    mem_ops[1] = sd_get_store(dag, chain, sd_get_constant(dag, mfn.x86.varargs_fp_offset, .i32), fin, mmo_sv(dag, sv, 4, .i32));
    fin = sd_get_node(dag, ISD.ADD, ptr_vt, fin, sd_get_int_ptr_constant(dag, 4));
    ovfin := sd_get_frame_index(dag, mfn.x86.varargs_frame_index, ptr_vt);
    mem_ops[2] = sd_get_store(dag, chain, ovfin, fin, mmo_sv(dag, sv, 8, ptr_vt));
    fin = sd_get_node(dag, ISD.ADD, ptr_vt, fin, sd_get_int_ptr_constant(dag, 8));
    rsfin := sd_get_frame_index(dag, mfn.x86.reg_save_frame_index, ptr_vt);
    mem_ops[3] = sd_get_store(dag, chain, rsfin, fin, mmo_sv(dag, sv, 16, ptr_vt));
    return sd_get_token_factor(dag, mem_ops);
  } else { xl_no_mf(); return SD_NULL; }
}

// LowerVACOPY (SysV x86-64: the va_list is a 24-byte struct { i32, i32, ptr, ptr })
xl_lower_vacopy :: (dag: *Sel_Dag, st: *X86_Lowering, op: SDValue) -> SDValue {
    n := op.node;
    if st_isTargetWin64(st) xl_fatal("unsupported: Win64 va_copy");
    chain := sd_op(dag, n, 0);
    dst := sd_op(dag, n, 1);
    src := sd_op(dag, n, 2);
    dst_sv := xl_sd_src_value(dag, sd_op(dag, n, 3).node);
    src_sv := xl_sd_src_value(dag, sd_op(dag, n, 4).node);
    r := sd_get_memcpy(dag, chain, dst, src, sd_get_int_ptr_constant(dag, 24), 8, 8, false, false, dst_sv, src_sv);
    if sd_is_null(r) xl_fatal("unsupported: va_copy through a memcpy libcall");
    return r;
}

// CreateCopyOfByValArgument: an always-inline memcpy of the byval object into the outgoing argument slot
xl_create_copy_of_by_val_argument :: (dag: *Sel_Dag, src: SDValue, dst: SDValue, chain: SDValue, flags: Isd_Arg_Flags) -> SDValue {
    size := sd_get_int_ptr_constant(dag, cast(u64) isd_arg_flags_byval_size(flags));
    a := cast(u64) isd_arg_flags_byval_align(flags);
    r := sd_get_memcpy(dag, chain, dst, src, size, a, a, false, true, NONE, NONE);
    if sd_is_null(r) xl_fatal("unsupported: byval copy through a memcpy libcall");
    return r;
}

// ---------------------------------------------------------------- LowerCall

// X86TargetLowering::LowerMemOpCallTo
xl_lower_mem_op_call_to :: (dag: *Sel_Dag, chain: SDValue, stack_ptr: SDValue, arg: SDValue, va: CC_Val_Assign, flags: Isd_Arg_Flags, is_byval: bool) -> SDValue {
    ptr_vt := xl_ptr_vt(dag);
    ptr_off := sd_get_node(dag, ISD.ADD, ptr_vt, stack_ptr, sd_get_constant(dag, cast(u64) va.offset, ptr_vt));
    if is_byval return xl_create_copy_of_by_val_argument(dag, arg, ptr_off, chain, flags);
    return sd_get_store(dag, chain, arg, ptr_off, xl_mmo_stack(dag, va.offset, sd_vt(dag, arg)));
}

xl_lower_call :: (dag: *Sel_Dag, cli: *Call_Lowering_Info, in_vals: *[..] SDValue) -> SDValue {
    st := dag.xl;
    cc := cli.cc;
    xl_unsupported_cc(st, cc);
    chain := cli.chain;
    callee := cli.callee;
    is_var_arg := cli.is_var_arg;
    outs := cli.outs;
    out_vals := cli.out_vals;

    arg_locs: [..] CC_Val_Assign;
    arg_locs.allocator = temp;
    s: Cc_State;
    cc_state_init(*s, cc, is_var_arg, st, *arg_locs);
    cc_analyze_call_operands(*s, outs, .CC_X86);
    cc_apply_max_alignment(dag, *s);

    // Check if this tail call is a "sibling" call: a tail call that doesn't need the return address moved or byval
    // arguments swapped. Some musttail calls are sibling calls too. (-tailcallopt / GuaranteedTailCallOpt is off and
    // the tail / swifttail conventions are rejected by xl_unsupported_cc, so ShouldGuaranteeTCO is always false.)
    is_tail := cli.is_tail_call;
    is_must_tail := cli.is_must_tail;
    is_sibcall := false;
    if is_tail {
        is_sibcall = xl_is_eligible_for_sibling_call_opt(dag, cli, *s, arg_locs);
        is_tail = is_sibcall || is_must_tail;
    }
    if is_must_tail && !is_tail xl_fatal("failed to perform tail call elimination on a call site marked musttail");
    if is_tail && !is_sibcall xl_fatal("unsupported: musttail call that is not a sibling call (argument shuffling through the stack)");
    cli.is_tail_call = is_tail;

    num_bytes := cc_get_aligned_call_frame_size(*s);
    if is_sibcall num_bytes = 0;   // the memory operands are already in the caller's own caller's stack
    num_bytes_to_push := num_bytes;
    num_bytes_to_pop := num_bytes;
    if outs.count && isd_arg_flags_is_inalloca(outs[outs.count - 1].flags) xl_fatal("unsupported: inalloca");

    if !is_sibcall && !is_must_tail
        chain = sd_get_callseq_start(dag, chain, cast(u64) num_bytes_to_push, cast(u64) (num_bytes - num_bytes_to_push));

    Reg_Val :: struct { reg: u32; val: SDValue; }
    regs_to_pass: [..] Reg_Val;
    regs_to_pass.allocator = temp;
    mem_op_chains: [..] SDValue;
    mem_op_chains.allocator = temp;
    stack_ptr := SD_NULL;
    out_index := 0;
    for va: arg_locs {
        flags := outs[out_index].flags;
        defer out_index += 1;
        if isd_arg_flags_is_inalloca(flags) || isd_arg_flags_is_preallocated(flags) continue;
        reg_vt := va.loc_vt;
        arg := out_vals[out_index];
        is_byval := isd_arg_flags_is_by_val(flags);
        if va.loc_info == {
            case .Full;
            case .SExt; arg = sd_get_node(dag, ISD.SIGN_EXTEND, reg_vt, arg);
            case .ZExt; arg = sd_get_node(dag, ISD.ZERO_EXTEND, reg_vt, arg);
            case .AExt;
                if mvt_is_vector(sd_vt(dag, arg)) || mvt_is_vector(reg_vt) xl_fatal("unsupported: vector any-extended call operand");
                arg = sd_get_node(dag, ISD.ANY_EXTEND, reg_vt, arg);
            case .BCvt; arg = sd_get_bitcast(dag, reg_vt, arg);
            case .Indirect;
                if is_byval xl_fatal("unsupported: indirect byval call operand");
                slot := xl_create_stack_temporary(dag, va.val_vt);
                chain = sd_get_store(dag, chain, arg, slot, xl_mmo_fixed_stack(dag, sd_frame_index(dag, slot.node), 0, va.val_vt));
                arg = slot;
            case; xl_fatal("Unknown loc info!");
        }
        if va.is_custom xl_fatal("unsupported: v64i1 call operand");
        if va.kind == .REG {
            array_add(*regs_to_pass, .{va.reg, arg});
        } else if !is_sibcall && (!is_tail || (is_byval && !is_must_tail)) {
            if stack_ptr.node == SD_NULL.node
                stack_ptr = sd_get_copy_from_reg(dag, chain, X86.RSP, xl_ptr_vt(dag));
            array_add(*mem_op_chains, xl_lower_mem_op_call_to(dag, chain, stack_ptr, arg, va, flags, is_byval));
        }
    }
    if mem_op_chains.count chain = sd_get_token_factor(dag, mem_op_chains);

    // SysV varargs: %al = upper bound on the number of vector registers used.
    if is_var_arg && !is_must_tail {
        XMM_ARG_REGS :: u16.[X86.XMM0, X86.XMM1, X86.XMM2, X86.XMM3, X86.XMM4, X86.XMM5, X86.XMM6, X86.XMM7];
        n := cc_get_first_unallocated(*s, XMM_ARG_REGS);
        array_add(*regs_to_pass, .{cast(u32) X86.AL, sd_get_constant(dag, cast(u64) n, .i8)});
    }

    in_glue := SD_NULL;
    for regs_to_pass {
        chain = sd_get_copy_to_reg_glued(dag, chain, it.reg, it.val, in_glue);
        in_glue = SDValue.{chain.node, 1};
    }

    copc := sd_opc(dag, callee.node);
    if copc == ISD.GlobalAddress || copc == ISD.ExternalSymbol
        callee = xl_lower_global_or_external(dag, callee, true);

    ops: [..] SDValue;
    ops.allocator = temp;
    array_add(*ops, chain);
    array_add(*ops, callee);
    if is_tail array_add(*ops, sd_get_target_constant(dag, 0, .i32));   // FPDiff (0 for sibling calls)
    for regs_to_pass array_add(*ops, sd_get_register(dag, it.reg, sd_vt(dag, it.val)));
    // getCallPreservedMask(MF, C) on x86-64 SysV = CSR_64
    array_add(*ops, sd_get_register_mask(dag, xl_call_preserved_mask(st, cc)));
    if in_glue.node != SD_NULL.node array_add(*ops, in_glue);

    if is_tail {
        // the return value is merely live-out: no nodes represent it
        #if SD_USE_MIR mfn.frame.has_tail_call = true;
        return sd_get_node_vts(dag, X86ISD.TC_RETURN, sd_get_vt_list(dag, .Other), ops);
    }

    chain = sd_get_node_vts(dag, X86ISD.CALL, sd_get_vt_list(dag, .Other, .Glue), ops);
    in_glue = SDValue.{chain.node, 1};

    num_bytes_for_callee_to_pop: s64 = 0;
    if xl_is_callee_pop(cc, st_is64Bit(st), is_var_arg) num_bytes_for_callee_to_pop = num_bytes;
    chain = sd_get_callseq_end(dag, chain, cast(u64) num_bytes_to_pop, cast(u64) num_bytes_for_callee_to_pop, in_glue);
    in_glue = SDValue.{chain.node, 1};

    return xl_lower_call_result(dag, chain, in_glue, cc, is_var_arg, cli.ins, in_vals);
}

// ---------------------------------------------------------------- sibling calls

// canGuaranteeTCO / mayTailCallThisCC
xl_can_guarantee_tco :: (cc: u32) -> bool {
    return cc == CallingConv.Fast || cc == CallingConv.GHC || cc == CallingConv.X86_RegCall || cc == CallingConv.HiPE ||
           cc == CallingConv.Tail || cc == CallingConv.SwiftTail;
}
xl_may_tail_call_this_cc :: (cc: u32) -> bool {
    if cc == CallingConv.C || cc == CallingConv.Win64 || cc == CallingConv.X86_64_SysV || cc == CallingConv.PreserveNone ||
       cc == CallingConv.X86_ThisCall || cc == CallingConv.X86_StdCall || cc == CallingConv.X86_VectorCall ||
       cc == CallingConv.X86_FastCall || cc == CallingConv.Swift return true;
    return xl_can_guarantee_tco(cc);
}

// MatchingStackOffset: the stack argument is already in the same place of the caller's incoming argument area.
// (The CopyFromReg-of-a-vreg case, an argument loaded in another block, answers false: LLVM looks at the vreg's
// defining MachineInstr; that only costs a tail call, never correctness. MFI's SExt/ZExt object flags are not
// modelled, so arguments in a wider location than their type are not matched either.)
xl_matching_stack_offset :: (dag: *Sel_Dag, arg_in: SDValue, offset: s64, flags: Isd_Arg_Flags, va: CC_Val_Assign) -> bool {
  #if SD_USE_MIR {
    arg := arg_in;
    bytes := cast(s64) mvt_size_in_bits(sd_vt(dag, arg)) / 8;
    while true {
        o := sd_vopc(dag, arg);
        if o == ISD.ZERO_EXTEND || o == ISD.ANY_EXTEND || o == ISD.BITCAST || o == ISD.AssertZext { arg = sd_op(dag, arg.node, 0); continue; }
        if o == ISD.TRUNCATE {
            t := sd_op(dag, arg.node, 0);
            if sd_vopc(dag, t) == ISD.AssertZext && cast(MVT) dag.n_aux[sd_op(dag, t.node, 1).node] == sd_vt(dag, arg) { arg = sd_op(dag, t.node, 0); continue; }
        }
        break;
    }
    fi: s32;
    o := sd_vopc(dag, arg);
    if o == ISD.LOAD {
        if isd_arg_flags_is_by_val(flags) return false;
        p := sd_op(dag, arg.node, 1);
        if sd_vopc(dag, p) != ISD.FrameIndex return false;
        fi = sd_frame_index(dag, p.node);
    } else if o == ISD.FrameIndex && isd_arg_flags_is_by_val(flags) {
        fi = sd_frame_index(dag, arg.node);
        bytes = isd_arg_flags_byval_size(flags);
    } else return false;
    if !mfi_is_fixed(fi) return false;
    ob := mfi_object(fi);
    if offset != ob.sp_offset return false;
    if !isd_arg_flags_is_by_val(flags) && !ob.is_immutable return false;
    if mvt_size_in_bits(va.loc_vt) > mvt_size_in_bits(sd_vt(dag, arg)) && (isd_arg_flags_is_zext(flags) || isd_arg_flags_is_sext(flags)) return false;
    return bytes == ob.size;
  } else return false;
}

// mayBeSRetTailCallCompatible: the caller forwards its own sret pointer to the callee's sret argument
xl_may_be_sret_tail_call_compatible :: (dag: *Sel_Dag, cli: *Call_Lowering_Info, caller_sret_reg: u32) -> bool {
    pos := -1;
    for cli.outs if isd_arg_flags_is_sret(it.flags) { pos = it_index; break; }
    if pos < 0 return false;
    v := cli.out_vals[pos];
    for user: sd_users(dag, v.node) {
        if sd_opc(dag, user) != ISD.CopyToReg continue;
        if sd_reg(dag, sd_op(dag, user, 1).node) == caller_sret_reg && sd_op(dag, user, 2).node == v.node && sd_op(dag, user, 2).res == v.res return true;
    }
    return false;
}

// X86TargetLowering::isEligibleForSiblingCallOpt (x86-64 SysV, static relocation model)
xl_is_eligible_for_sibling_call_opt :: (dag: *Sel_Dag, cli: *Call_Lowering_Info, s: *Cc_State, arg_locs: [] CC_Val_Assign) -> bool {
  #if SD_USE_MIR {
    st := dag.xl;
    callee_cc := cli.cc;
    if !xl_may_tail_call_this_cc(callee_cc) return false;
    caller := mfn.ir_func;
    caller_cc := glob(caller).cc;
    // an x86_fp80 return of the caller fed by a different callee return type needs an FP_EXTEND
    if type_kind(fn_ret_type(caller)) == .X86_FP80 && type_kind(cli.ret_ty) != .X86_FP80 return false;
    // (Win64 mismatches, LFI and PIC/GOT don't apply: SysV, static relocation model)
    // dynamic stack realignment needs a special epilogue
    if mfn.frame.max_align_log2 > 4 || fn_has_str_attr(caller, "stackrealign") return false;
    if xl_mf_sret_return_reg() != 0 {
        if !xl_may_be_sret_tail_call_compatible(dag, cli, xl_mf_sret_return_reg()) return false;
    }   // (hasCalleePopSRet: 32-bit only)
    // varargs: only when every argument is in a register
    if cli.is_var_arg && cli.outs.count for arg_locs if it.kind != .REG return false;
    // results in ST0/ST1 that the call doesn't use would have to be popped
    unused := false;
    for cli.ins if !it.used { unused = true; break; }
    if unused {
        rv: [..] CC_Val_Assign; rv.allocator = temp;
        rs: Cc_State;
        cc_state_init(*rs, callee_cc, false, st, *rv);
        cc_analyze_call_result(*rs, cli.ins, .RetCC_X86);
        for rv if it.reg == X86.FP0 || it.reg == X86.FP1 return false;
    }
    // CCState::resultsCompatible: the results come back the same way for both conventions
    if callee_cc != caller_cc {
        r1: [..] CC_Val_Assign; r1.allocator = temp;
        r2: [..] CC_Val_Assign; r2.allocator = temp;
        s1, s2: Cc_State;
        cc_state_init(*s1, callee_cc, false, st, *r1); cc_analyze_call_result(*s1, cli.ins, .RetCC_X86);
        cc_state_init(*s2, caller_cc, false, st, *r2); cc_analyze_call_result(*s2, cli.ins, .RetCC_X86);
        if r1.count != r2.count return false;
        for a, k: r1 {
            b := r2[k];
            if a.loc_info != b.loc_info return false;
            if a.kind == .REG && b.kind == .REG { if a.reg != b.reg return false; }
            else if a.kind != .REG && b.kind != .REG { if a.offset != b.offset return false; }
            else return false;
        }
        // the callee must preserve what the caller preserves: C, fast and cold all use CSR_64 here
    }
    if fn_has_str_attr(caller, "no_caller_saved_registers") return false;
    stack_args_size := cc_get_stack_size(s);
    if cli.outs.count {
        if stack_args_size > 0 {
            for va, k: arg_locs {
                if va.loc_info == .Indirect return false;
                if va.kind != .REG && !xl_matching_stack_offset(dag, cli.out_vals[k], va.offset, cli.outs[k].flags, va) return false;
            }
        }
        // parametersInCSRMatch: SysV argument registers are never callee-saved, nothing to check
    }
    // X86::isCalleePop is false for every convention accepted here, and BytesToPopOnReturn is 0
    return true;
  } else return false;
}

// X86TargetLowering::LowerCallResult (no regmask editing: SysV C never disables registers)
xl_lower_call_result :: (dag: *Sel_Dag, chain_in: SDValue, in_glue_in: SDValue, cc: u32, is_var_arg: bool, ins: [] Isd_Input_Arg, in_vals: *[..] SDValue) -> SDValue {
    st := dag.xl;
    chain := chain_in;
    in_glue := in_glue_in;
    rv_locs: [..] CC_Val_Assign;
    rv_locs.allocator = temp;
    s: Cc_State;
    cc_state_init(*s, cc, is_var_arg, st, *rv_locs);
    cc_analyze_call_result(*s, ins, .RetCC_X86);
    for va: rv_locs {
        copy_vt := va.loc_vt;
        // An x87 result that we prefer in an xmm register: copy it out as f80, then FP_ROUND it.
        round_after_copy := false;
        x87_result := va.reg == X86.FP0 || va.reg == X86.FP1;
        if x87_result && xl_is_scalar_fp_in_sse_reg(st, va.val_vt) {
            copy_vt = .f80;
            round_after_copy = copy_vt != va.loc_vt;
        }
        if va.is_custom xl_fatal("unsupported: v64i1 call result");
        chain = SDValue.{sd_get_copy_from_reg(dag, chain, va.reg, copy_vt, in_glue).node, 1};
        val := SDValue.{chain.node, 0};
        in_glue = SDValue.{chain.node, 2};
        if cc_is_extend(va) val = sd_get_node(dag, ISD.TRUNCATE, va.val_vt, val);
        if va.loc_info == .BCvt val = sd_get_bitcast(dag, va.val_vt, val);
        if round_after_copy val = sd_get_node(dag, ISD.FP_ROUND, va.val_vt, val, sd_get_int_ptr_constant(dag, 1, true));
        array_add(in_vals, val);
    }
    return chain;
}

// X86RegisterInfo::getCallPreservedMask for 64-bit SysV (C/fast/cold all use CSR_64; AVX-512 etc. don't change it).
xl_call_preserved_mask :: (st: *X86_Lowering, cc: u32) -> [] u32 {
    return x86_reg_mask_by_index(xl_reg_mask_index("CSR_64"));
}
xl_reg_mask_index :: (name: string) -> s64 {
    for X86_REG_MASK_NAMES if it == name return it_index;
    xl_fatal(tprint("no register mask %", name));
    return -1;
}

cc_apply_max_alignment :: (dag: *Sel_Dag, s: *Cc_State) {
    xl_mfi_ensure_max_alignment(cast(u8) xl_log2(s.max_align));
}

// MachineFunction::addLiveIn
xl_mf_add_live_in :: (preg: u32, rc: u32) -> u32 {
    vreg := xl_mri_live_in_virt_reg(preg);
    if vreg != 0 {
        // A physreg can be live-in more than once with different classes; LLVM then reuses the vreg only when
        // the classes are compatible (the -O0 lowering never asks twice).
        return vreg;
    }
    vreg = xl_mri_create_vreg(rc);
    xl_mri_add_live_in(preg, vreg);
    return vreg;
}

// ---------------------------------------------------------------- memory operands (MachinePointerInfo + MMO)

xl_store_size :: (vt: MVT) -> u64 { return (cast(u64) mvt_size_in_bits(vt) + 7) / 8; }
// DataLayout ABI alignment of the type of `vt` (x86-64 SysV: f80 and i128 are 16)
xl_abi_align :: (vt: MVT) -> u64 {
    if vt == .f80 || vt == .i128 || vt == .f128 return 16;
    sz := xl_store_size(vt);
    a: u64 = 1;
    while a < sz && a < 64 a *= 2;
    return a;
}
xl_mmo :: (dag: *Sel_Dag, fi: s32, offset: s64, vt: MVT, flags: u32) -> u32 {
    m: Sd_Mem_Operand;
    m.fi = fi; m.offset = offset; m.flags = flags; m.size = xl_store_size(vt); m.align = xl_abi_align(vt);
    return sd_new_mmo(dag, m);
}
// MachinePointerInfo::getFixedStack(MF, FI, Offset)
xl_mmo_fixed_stack :: (dag: *Sel_Dag, fi: s32, offset: s64, vt: MVT, is_store := false) -> u32 {
    return xl_mmo(dag, fi, offset, vt, ifx is_store then cast(u32) SD_MMO_STORE else SD_MMO_LOAD);
}
// MachinePointerInfo::getStack(MF, Offset): outgoing argument area (no FI; the Stack pseudo source value)
xl_mmo_stack :: (dag: *Sel_Dag, offset: s64, vt: MVT) -> u32 { return xl_mmo(dag, -0x8000_0000, offset, vt, SD_MMO_STORE); }
// MachinePointerInfo::getGOT(MF): load from the GOT (dereferenceable, invariant)
xl_mmo_got :: (dag: *Sel_Dag, vt: MVT) -> u32 { return xl_mmo(dag, -0x8000_0000, 0, vt, SD_MMO_LOAD | SD_MMO_DEREFERENCEABLE | SD_MMO_INVARIANT); }
xl_mmo_unknown :: (dag: *Sel_Dag, vt: MVT) -> u32 { return xl_mmo(dag, -0x8000_0000, 0, vt, SD_MMO_LOAD); }

// SelectionDAG::CreateStackTemporary(VT)
xl_create_stack_temporary :: (dag: *Sel_Dag, vt: MVT) -> SDValue {
    fi := xl_mfi_create_stack_object(cast(s64) xl_store_size(vt), cast(u8) xl_log2(cast(s64) xl_abi_align(vt)));
    return sd_get_frame_index(dag, fi, xl_ptr_vt(dag));
}

// GlobalAddressSDNode / ExternalSymbolSDNode payloads
xl_sd_global :: (dag: *Sel_Dag, n: u32) -> Value_Id { return cast(Value_Id) dag.n_aux[n]; }
xl_sd_global_offset :: (dag: *Sel_Dag, n: u32) -> s64 { return cast,no_check(s64) dag.n_aux2[n]; }
xl_sd_src_value :: (dag: *Sel_Dag, n: u32) -> Value_Id { return cast(Value_Id) dag.n_aux[n]; }   // SrcValueSDNode
xl_sd_symbol :: (dag: *Sel_Dag, n: u32) -> string { return dag.symbols[dag.n_aux[n]]; }

// ---------------------------------------------------------------- MachineFunction access (jai_cg_mir's `mfn`)
// Behind jai_cg_sdag's SD_USE_MIR switch until mi_core.jai is loaded; without it these fail loudly.

xl_no_mf :: () { xl_fatal("unsupported: X86 lowering needs the MachineFunction layer (SD_USE_MIR)"); }
xl_mf_sret_return_reg :: () -> u32 { #if SD_USE_MIR return mfn.x86.sret_return_reg; else { xl_no_mf(); return 0; } }
xl_mf_set_sret_return_reg :: (r: u32) { #if SD_USE_MIR mfn.x86.sret_return_reg = r; else xl_no_mf(); }
xl_mf_bytes_to_pop_on_return :: () -> s64 { #if SD_USE_MIR return cast(s64) mfn.x86.bytes_to_pop_on_return; else { xl_no_mf(); return 0; } }
xl_mf_set_bytes_to_pop_on_return :: (v: s64) { #if SD_USE_MIR mfn.x86.bytes_to_pop_on_return = cast(u32) v; else xl_no_mf(); }
xl_mf_set_arg_area_size :: (v: s64) { #if SD_USE_MIR mfn.x86.arg_area_size = cast(u32) v; else xl_no_mf(); }
xl_mfi_create_fixed_object :: (size: s64, sp_offset: s64, is_immutable: bool, is_aliased := false) -> s32 {
    #if SD_USE_MIR return mfi_create_fixed_object(size, sp_offset, is_immutable, is_aliased); else { xl_no_mf(); return 0; }
}
xl_mfi_create_stack_object :: (size: s64, align_log2: u8) -> s32 {
    #if SD_USE_MIR return mfi_create_stack_object(size, align_log2, false); else { xl_no_mf(); return 0; }
}
xl_mfi_ensure_max_alignment :: (align_log2: u8) { #if SD_USE_MIR mfi_ensure_max_alignment(align_log2); else xl_no_mf(); }
xl_mri_create_vreg :: (rc: u32) -> u32 { #if SD_USE_MIR return mri_create_vreg(rc); else { xl_no_mf(); return 0; } }
xl_mri_live_in_virt_reg :: (preg: u32) -> u32 { #if SD_USE_MIR return mri_live_in_virt_reg(preg); else { xl_no_mf(); return 0; } }
xl_mri_add_live_in :: (preg: u32, vreg: u32) { #if SD_USE_MIR mri_add_live_in(preg, vreg); else xl_no_mf(); }
