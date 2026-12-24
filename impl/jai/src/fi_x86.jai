// X86FastISel: port of llvm/lib/Target/X86/X86FastISel.cpp (the target hooks of FastISel, fi_core.jai), with
// X86AddressMode / addFullAddress / addConstantPoolReference of llvm/lib/Target/X86/X86InstrBuilder.h and
// X86::getX86ConditionCode / getCMovOpcode / getMOVriOpcode of X86InstrInfo.cpp.

// A Sel_Dag for the calling-convention queries that take one (only .xl is read): one, not one per call
fi_cc_dag: Sel_Dag;

// X86AddressMode
Fi_Addr :: struct {
    base_is_fi: bool;          // BaseType == FrameIndexBase
    base_reg: Mreg;
    base_fi: s32;
    scale: u32 = 1;
    index_reg: Mreg;
    disp: s32;
    gv: Value_Id = NONE;
    gv_flags: u8;
}

// isTypeLegal(Ty, VT, AllowI1)
fi_x86_is_type_legal :: (fi: *Fast_Isel, t: Type_Id, allow_i1 := false) -> bool, MVT {
    vt := fi_value_type(t);
    if vt == .Other return false, vt;   // Unhandled type. Halt "fast" selection and bail.
    // For now, require SSE/SSE2 for performing floating-point operations, since x87 requires additional work.
    if vt == .f64 && !st_hasSSE2(fi.xl) return false, vt;
    if vt == .f32 && !st_hasSSE1(fi.xl) return false, vt;
    // Similarly, no f80 support yet.
    if vt == .f80 return false, vt;
    return (allow_i1 && vt == .i1) || fi_is_type_legal(fi, vt), vt;
}

// isPICStyleRIPRel: PICStyle is RIPRel for position-independent 64-bit code (X86Subtarget::initSubtargetFeatures)
fi_x86_is_pic_style_rip_rel :: (fi: *Fast_Isel) -> bool { return st_is64Bit(fi.xl) && xl_reloc_model != .Static; }

// X86FastISel::addFullAddress: constrain the index register (operand NumOperands + X86::AddrIndexReg), then
// ::addFullAddress (base, scale, index, displacement or global, segment)
fi_x86_add_full_address :: (fi: *Fast_Isel, i: Mi, am: *Fi_Addr) {
    am.index_reg = fi_constrain_operand_reg_class(fi, mi(i).opcode, am.index_reg, mi_num_operands(i) + 2);
    if am.base_is_fi mi_add_fi(i, am.base_fi);
    else mi_add_reg(i, am.base_reg);
    mi_add_imm(i, am.scale);
    mi_add_reg(i, am.index_reg);
    if am.gv != NONE mi_add_global(i, am.gv, am.disp, am.gv_flags);
    else mi_add_imm(i, am.disp);
    mi_add_reg(i, 0);
}

fi_x86_add_mmo :: (i: Mi, m: Mach_Mem_Operand) { mi_add_mem_operand(i, m); }

// X86FastEmitLoad
fi_x86_emit_load :: (fi: *Fast_Isel, vt_in: MVT, am: *Fi_Addr, mmo: *Mach_Mem_Operand, alignment: u64 = 1) -> bool, Mreg {
    xl := fi.xl;
    has_sse1 := st_hasSSE1(xl); has_sse2 := st_hasSSE2(xl); has_sse41 := st_hasSSE41(xl);
    has_avx := st_hasAVX(xl); has_avx2 := st_hasAVX2(xl); has_avx512 := st_hasAVX512(xl); has_vlx := st_hasVLX(xl);
    is_non_temporal := mmo != null && (mmo.flags & MMO_NON_TEMPORAL) != 0;
    vt := vt_in;
    // Treat i1 loads the same as i8 loads. Masking will be done when storing.
    if vt == .i1 vt = .i8;
    opc: u32 = 0;
    if vt == {
      case .i8; opc = X86.MOV8rm;
      case .i16; opc = X86.MOV16rm;
      case .i32; opc = X86.MOV32rm;
      case .i64; opc = X86.MOV64rm;   // Must be in x86-64 mode.
      case .f32; opc = ifx has_avx512 then cast(u32) X86.VMOVSSZrm_alt else ifx has_avx then cast(u32) X86.VMOVSSrm_alt else ifx has_sse1 then cast(u32) X86.MOVSSrm_alt else cast(u32) X86.LD_Fp32m;
      case .f64; opc = ifx has_avx512 then cast(u32) X86.VMOVSDZrm_alt else ifx has_avx then cast(u32) X86.VMOVSDrm_alt else ifx has_sse2 then cast(u32) X86.MOVSDrm_alt else cast(u32) X86.LD_Fp64m;
      case .v4f32;
        if is_non_temporal && alignment >= 16 && has_sse41 opc = ifx has_vlx then cast(u32) X86.VMOVNTDQAZ128rm else ifx has_avx then cast(u32) X86.VMOVNTDQArm else cast(u32) X86.MOVNTDQArm;
        else if alignment >= 16 opc = ifx has_vlx then cast(u32) X86.VMOVAPSZ128rm else ifx has_avx then cast(u32) X86.VMOVAPSrm else cast(u32) X86.MOVAPSrm;
        else opc = ifx has_vlx then cast(u32) X86.VMOVUPSZ128rm else ifx has_avx then cast(u32) X86.VMOVUPSrm else cast(u32) X86.MOVUPSrm;
      case .v2f64;
        if is_non_temporal && alignment >= 16 && has_sse41 opc = ifx has_vlx then cast(u32) X86.VMOVNTDQAZ128rm else ifx has_avx then cast(u32) X86.VMOVNTDQArm else cast(u32) X86.MOVNTDQArm;
        else if alignment >= 16 opc = ifx has_vlx then cast(u32) X86.VMOVAPDZ128rm else ifx has_avx then cast(u32) X86.VMOVAPDrm else cast(u32) X86.MOVAPDrm;
        else opc = ifx has_vlx then cast(u32) X86.VMOVUPDZ128rm else ifx has_avx then cast(u32) X86.VMOVUPDrm else cast(u32) X86.MOVUPDrm;
      case .v4i32; #through; case .v2i64; #through; case .v8i16; #through; case .v16i8;
        if is_non_temporal && alignment >= 16 && has_sse41 opc = ifx has_vlx then cast(u32) X86.VMOVNTDQAZ128rm else ifx has_avx then cast(u32) X86.VMOVNTDQArm else cast(u32) X86.MOVNTDQArm;
        else if alignment >= 16 opc = ifx has_vlx then cast(u32) X86.VMOVDQA64Z128rm else ifx has_avx then cast(u32) X86.VMOVDQArm else cast(u32) X86.MOVDQArm;
        else opc = ifx has_vlx then cast(u32) X86.VMOVDQU64Z128rm else ifx has_avx then cast(u32) X86.VMOVDQUrm else cast(u32) X86.MOVDQUrm;
      case .v8f32;
        if is_non_temporal && alignment >= 32 && has_avx2 opc = ifx has_vlx then cast(u32) X86.VMOVNTDQAZ256rm else cast(u32) X86.VMOVNTDQAYrm;
        else if is_non_temporal && alignment >= 16 return false, 0;   // Force split for X86::VMOVNTDQArm
        else if alignment >= 32 opc = ifx has_vlx then cast(u32) X86.VMOVAPSZ256rm else cast(u32) X86.VMOVAPSYrm;
        else opc = ifx has_vlx then cast(u32) X86.VMOVUPSZ256rm else cast(u32) X86.VMOVUPSYrm;
      case .v4f64;
        if is_non_temporal && alignment >= 32 && has_avx2 opc = ifx has_vlx then cast(u32) X86.VMOVNTDQAZ256rm else cast(u32) X86.VMOVNTDQAYrm;
        else if is_non_temporal && alignment >= 16 return false, 0;
        else if alignment >= 32 opc = ifx has_vlx then cast(u32) X86.VMOVAPDZ256rm else cast(u32) X86.VMOVAPDYrm;
        else opc = ifx has_vlx then cast(u32) X86.VMOVUPDZ256rm else cast(u32) X86.VMOVUPDYrm;
      case .v8i32; #through; case .v4i64; #through; case .v16i16; #through; case .v32i8;
        if is_non_temporal && alignment >= 32 && has_avx2 opc = ifx has_vlx then cast(u32) X86.VMOVNTDQAZ256rm else cast(u32) X86.VMOVNTDQAYrm;
        else if is_non_temporal && alignment >= 16 return false, 0;
        else if alignment >= 32 opc = ifx has_vlx then cast(u32) X86.VMOVDQA64Z256rm else cast(u32) X86.VMOVDQAYrm;
        else opc = ifx has_vlx then cast(u32) X86.VMOVDQU64Z256rm else cast(u32) X86.VMOVDQUYrm;
      case;
        return false, 0;   // (f80, the AVX-512 types: not ported here)
    }
    rc := sd_reg_class_for(xl, vt);
    result := fi_create_result_reg(fi, rc);
    i := fi_build_def(fi, opc, result);
    fi_x86_add_full_address(fi, i, am);
    if mmo fi_x86_add_mmo(i, mmo.*);
    return true, result;
}

// X86FastEmitStore(VT, ValReg, AM, MMO, Aligned)
fi_x86_emit_store_reg :: (fi: *Fast_Isel, vt: MVT, val_reg_in: Mreg, am: *Fi_Addr, mmo: *Mach_Mem_Operand, aligned: bool) -> bool {
    xl := fi.xl;
    has_sse1 := st_hasSSE1(xl); has_sse2 := st_hasSSE2(xl); has_sse4a := xs_has(xl, X86FLD_HasSSE4A);
    has_avx := st_hasAVX(xl); has_avx512 := st_hasAVX512(xl); has_vlx := st_hasVLX(xl);
    is_non_temporal := mmo != null && (mmo.flags & MMO_NON_TEMPORAL) != 0;
    val_reg := val_reg_in;
    opc: u32 = 0;
    if vt == {
      case .i1;
        // Mask out all but lowest bit.
        and_result := fi_create_result_reg(fi, X86.GR8RegClassID);
        a := fi_build_def(fi, X86.AND8ri, and_result);
        mi_add_reg(a, val_reg); mi_add_imm(a, 1);
        val_reg = and_result;
        opc = X86.MOV8mr;   // handle i1 as i8.
      case .i8; opc = X86.MOV8mr;
      case .i16; opc = X86.MOV16mr;
      case .i32; opc = ifx is_non_temporal && has_sse2 then cast(u32) X86.MOVNTImr else cast(u32) X86.MOV32mr;
      case .i64; opc = ifx is_non_temporal && has_sse2 then cast(u32) X86.MOVNTI_64mr else cast(u32) X86.MOV64mr;
      case .f32;
        if has_sse1 {
            if is_non_temporal && has_sse4a opc = X86.MOVNTSS;
            else opc = ifx has_avx512 then cast(u32) X86.VMOVSSZmr else ifx has_avx then cast(u32) X86.VMOVSSmr else cast(u32) X86.MOVSSmr;
        } else opc = X86.ST_Fp32m;
      case .f64;
        if has_sse2 {
            if is_non_temporal && has_sse4a opc = X86.MOVNTSD;
            else opc = ifx has_avx512 then cast(u32) X86.VMOVSDZmr else ifx has_avx then cast(u32) X86.VMOVSDmr else cast(u32) X86.MOVSDmr;
        } else opc = X86.ST_Fp64m;
      case .v4f32;
        if aligned {
            if is_non_temporal opc = ifx has_vlx then cast(u32) X86.VMOVNTPSZ128mr else ifx has_avx then cast(u32) X86.VMOVNTPSmr else cast(u32) X86.MOVNTPSmr;
            else opc = ifx has_vlx then cast(u32) X86.VMOVAPSZ128mr else ifx has_avx then cast(u32) X86.VMOVAPSmr else cast(u32) X86.MOVAPSmr;
        } else opc = ifx has_vlx then cast(u32) X86.VMOVUPSZ128mr else ifx has_avx then cast(u32) X86.VMOVUPSmr else cast(u32) X86.MOVUPSmr;
      case .v2f64;
        if aligned {
            if is_non_temporal opc = ifx has_vlx then cast(u32) X86.VMOVNTPDZ128mr else ifx has_avx then cast(u32) X86.VMOVNTPDmr else cast(u32) X86.MOVNTPDmr;
            else opc = ifx has_vlx then cast(u32) X86.VMOVAPDZ128mr else ifx has_avx then cast(u32) X86.VMOVAPDmr else cast(u32) X86.MOVAPDmr;
        } else opc = ifx has_vlx then cast(u32) X86.VMOVUPDZ128mr else ifx has_avx then cast(u32) X86.VMOVUPDmr else cast(u32) X86.MOVUPDmr;
      case .v4i32; #through; case .v2i64; #through; case .v8i16; #through; case .v16i8;
        if aligned {
            if is_non_temporal opc = ifx has_vlx then cast(u32) X86.VMOVNTDQZ128mr else ifx has_avx then cast(u32) X86.VMOVNTDQmr else cast(u32) X86.MOVNTDQmr;
            else opc = ifx has_vlx then cast(u32) X86.VMOVDQA64Z128mr else ifx has_avx then cast(u32) X86.VMOVDQAmr else cast(u32) X86.MOVDQAmr;
        } else opc = ifx has_vlx then cast(u32) X86.VMOVDQU64Z128mr else ifx has_avx then cast(u32) X86.VMOVDQUmr else cast(u32) X86.MOVDQUmr;
      case .v8f32;
        if aligned {
            if is_non_temporal opc = ifx has_vlx then cast(u32) X86.VMOVNTPSZ256mr else cast(u32) X86.VMOVNTPSYmr;
            else opc = ifx has_vlx then cast(u32) X86.VMOVAPSZ256mr else cast(u32) X86.VMOVAPSYmr;
        } else opc = ifx has_vlx then cast(u32) X86.VMOVUPSZ256mr else cast(u32) X86.VMOVUPSYmr;
      case .v4f64;
        if aligned {
            if is_non_temporal opc = ifx has_vlx then cast(u32) X86.VMOVNTPDZ256mr else cast(u32) X86.VMOVNTPDYmr;
            else opc = ifx has_vlx then cast(u32) X86.VMOVAPDZ256mr else cast(u32) X86.VMOVAPDYmr;
        } else opc = ifx has_vlx then cast(u32) X86.VMOVUPDZ256mr else cast(u32) X86.VMOVUPDYmr;
      case .v8i32; #through; case .v4i64; #through; case .v16i16; #through; case .v32i8;
        if aligned {
            if is_non_temporal opc = ifx has_vlx then cast(u32) X86.VMOVNTDQZ256mr else cast(u32) X86.VMOVNTDQYmr;
            else opc = ifx has_vlx then cast(u32) X86.VMOVDQA64Z256mr else cast(u32) X86.VMOVDQAYmr;
        } else opc = ifx has_vlx then cast(u32) X86.VMOVDQU64Z256mr else cast(u32) X86.VMOVDQUYmr;
      case;
        return false;   // (f80, x86mmx, the AVX-512 types: not ported here)
    }
    // Some of the instructions in the previous switch use FR128 instead of FR32 for ValReg. Make sure the register
    // we feed the instruction matches its register class constraints.
    val_reg = fi_constrain_operand_reg_class(fi, opc, val_reg, cast(s64) mcid_num_operands(opc) - 1);
    i := fi_build(fi, opc);
    fi_x86_add_full_address(fi, i, am);
    mi_add_reg(i, val_reg);
    if mmo fi_x86_add_mmo(i, mmo.*);
    return true;
}

// X86FastEmitStore(VT, Val, AM, MMO, Aligned)
fi_x86_emit_store :: (fi: *Fast_Isel, vt: MVT, val_in: Value_Id, am: *Fi_Addr, mmo: *Mach_Mem_Operand, aligned: bool) -> bool {
    val := val_in;
    // Handle 'null' like i32/i64 0.
    if vkind(val) == .C_NULL val = const_int(ir.t_i64, 0);
    // If this is a store of a simple constant, fold the constant into the store.
    if vkind(val) == .C_INT {
        opc: u32 = 0;
        signed := true;
        if vt == {
          case .i1; signed = false; opc = X86.MOV8mi;
          case .i8; opc = X86.MOV8mi;
          case .i16; opc = X86.MOV16mi;
          case .i32; opc = X86.MOV32mi;
          case .i64; c := fi_const_sext64(val); if c >= -0x8000_0000 && c <= 0x7FFF_FFFF opc = X86.MOV64mi32;   // Must be a 32-bit sign extended value.
        }
        if opc {
            i := fi_build(fi, opc);
            fi_x86_add_full_address(fi, i, am);
            mi_add_imm(i, ifx signed then fi_const_sext64(val) else cast,no_check(s64) const_int_zext(val));
            if mmo fi_x86_add_mmo(i, mmo.*);
            return true;
        }
    }
    val_reg := fi_get_reg_for_value(fi, val);
    if !val_reg return false;
    return fi_x86_emit_store_reg(fi, vt, val_reg, am, mmo, aligned);
}

// handleConstantAddresses
fi_x86_handle_constant_addresses :: (fi: *Fast_Isel, v: Value_Id, am: *Fi_Addr) -> bool {
    xl := fi.xl;
    // Handle constant address.
    if is_global_value(vkind(v)) {
        // (Can't handle alternate code models yet: llc's code model is Small)
        // Can't handle large objects yet.
        if x86_is_large_global_value(xl, v) return false;
        // Can't handle TLS yet.
        if vkind(v) == .GLOBAL_VAR && sd_global_is_tls(v) return false;
        // Can't handle !absolute_symbol references yet.
        if get_metadata(v, md_fixed("absolute_symbol")) != NONE return false;
        // RIP-relative addresses can't have additional register operands, so if we've already folded stuff into
        // the addressing mode, just force the global value into its own register, which we can use as the basereg.
        if !fi_x86_is_pic_style_rip_rel(fi) || (am.base_reg == 0 && am.index_reg == 0) {
            // Okay, we've committed to selecting this global. Set up the address.
            am.gv = v;
            // Allow the subtarget to classify the global.
            gv_flags := xl_classify_global_reference(xl, xl_reloc_model, v);
            // If this reference is relative to the pic base, set it now.
            if xl_is_global_relative_to_pic_base(gv_flags) fatal("unsupported: FastISel PIC base register (getGlobalBaseReg)");
            // Unless the ABI requires an extra load, return a direct reference to the global.
            if !xl_is_global_stub_reference(gv_flags) {
                if fi_x86_is_pic_style_rip_rel(fi) {
                    // Use rip-relative addressing if we can. Above we verified that the base and index registers
                    // are unused.
                    am.base_reg = X86.RIP;
                }
                am.gv_flags = gv_flags;
                return true;
            }
            // Ok, we need to do a load from a stub. If we've already loaded from this stub, reuse the loaded
            // pointer, otherwise emit the load now.
            found, load_reg := table_find(*fi.local_value_map, v);
            if !found || !load_reg {
                // Issue load from stub.
                stub: Fi_Addr;
                stub.base_reg = am.base_reg;
                stub.gv = v;
                stub.gv_flags = gv_flags;
                // Prepare for inserting code in the local-value area.
                save := fi_enter_local_value_area(fi);
                if fi_x86_is_pic_style_rip_rel(fi) || gv_flags == X86II_MO_GOTPCREL || gv_flags == X86II_MO_GOTPCREL_NORELAX
                    stub.base_reg = X86.RIP;
                load_reg = fi_create_result_reg(fi, X86.GR64RegClassID);
                l := fi_build_def(fi, X86.MOV64rm, load_reg);
                fi_x86_add_full_address(fi, l, *stub);
                // Ok, back to normal mode.
                fi_leave_local_value_area(fi, save);
                // Prevent loading GV stub multiple times in same MBB.
                table_set(*fi.local_value_map, v, load_reg);
            }
            // Now construct the final address. Note that the Disp, Scale, and Index values may already be set here.
            am.base_reg = load_reg;
            am.gv = NONE;
            return true;
        }
    }
    // If all else fails, try to materialize the value in a register.
    if am.gv == NONE || !fi_x86_is_pic_style_rip_rel(fi) {
        if am.base_reg == 0 && !am.base_is_fi {
            am.base_reg = fi_get_reg_for_value(fi, v);
            return am.base_reg != 0;
        }
        if am.index_reg == 0 {
            assert(am.scale == 1, "Scale with no index!");
            am.index_reg = fi_get_reg_for_value(fi, v);
            return am.index_reg != 0;
        }
    }
    return false;
}

// X86SelectAddress
fi_x86_select_address :: (fi: *Fast_Isel, v_in: Value_Id, am: *Fi_Addr) -> bool {
    geps: [..] Value_Id; geps.allocator = temp;
    v := v_in;
    while true {   // redo_gep
        opcode := Opcode.USEROP1;
        k := vkind(v);
        if k == .INST {
            // Don't walk into other basic blocks; it's possible we haven't visited them yet, so the instructions
            // may not yet be assigned virtual registers.
            if table_contains(*fi.fli.static_alloca_map, v) || fli_get_mbb(fi.fli, inst_block(v)) == fi.mbb opcode = inst_op(v);
        } else if k == .C_EXPR {
            opcode = cexpr(v).op;
        }
        t := vtype(v);
        if type_kind(t) == .PTR && type_addrspace(t) > 255 return false;   // special address spaces
        if opcode == {
          case .BITCAST;
            // Look past bitcasts.
            return fi_x86_select_address(fi, op(v, 0), am);
          case .INTTOPTR;
            // Look past no-op inttoptrs.
            if fi_value_type(vtype(op(v, 0))) == .i64 return fi_x86_select_address(fi, op(v, 0), am);
          case .PTRTOINT;
            // Look past no-op ptrtoints.
            if fi_value_type(vtype(v)) == .i64 return fi_x86_select_address(fi, op(v, 0), am);
          case .ALLOCA;
            // Do static allocas.
            found, fidx := table_find(*fi.fli.static_alloca_map, v);
            if found {
                am.base_is_fi = true;
                am.base_fi = fidx;
                return true;
            }
          case .ADD;
            // Adds of constants are common and easy enough.
            if vkind(op(v, 1)) == .C_INT {
                disp := (cast,no_check(u64) (cast(s64) am.disp)) + (cast,no_check(u64) fi_const_sext64(op(v, 1)));
                // They have to fit in the 32-bit signed displacement field though.
                if fi_is_int32(cast,no_check(s64) disp) {
                    am.disp = cast,no_check(s32) disp;
                    return fi_x86_select_address(fi, op(v, 0), am);
                }
            }
          case .GEP;
            saved := am.*;
            // Pattern-match simple GEPs.
            disp := cast,no_check(u64) (cast(s64) am.disp);
            index_reg := am.index_reg;
            scale := am.scale;
            ptr_vt := fi_value_type(vtype(v));
            if ptr_vt != .i64 break;   // (vector GEPs)
            ty := sdb_row(v).ty2;
            unsupported := false;
            for j: 1..cast(s64) nops(v) - 1 {
                o := op(v, cast(u32) j);
                if j > 1 && type_kind(ty) == .STRUCT {
                    field := cast(u32) const_int_zext(o);
                    disp += dl_struct_offset(ty, field);
                    ty = ir.type_list[ir.types[ty].sub + field];
                    continue;
                }
                elt_ty := ty;
                if j > 1 {
                    if type_kind(ty) != .ARRAY && type_kind(ty) != .VECTOR { unsupported = true; break; }
                    elt_ty = ir.type_list[ir.types[ty].sub];
                }
                ty = elt_ty;
                // A array/variable index is always of the form i*S where S is the constant scale size. See if we
                // can push the scale into immediates.
                s := dl_type_alloc_size(elt_ty);
                while true {
                    if vkind(o) == .C_INT {
                        // Constant-offset addressing.
                        disp += (cast,no_check(u64) fi_const_sext64(o)) * s;
                        break;
                    }
                    if fi_can_fold_add_into_gep(fi, v, o) {
                        // A compatible add with a constant operand. Fold the constant.
                        disp += (cast,no_check(u64) fi_const_sext64(op(o, 1))) * s;
                        // Iterate on the other operand.
                        o = op(o, 0);
                        continue;
                    }
                    if !index_reg && (am.gv == NONE || !fi_x86_is_pic_style_rip_rel(fi)) && (s == 1 || s == 2 || s == 4 || s == 8) {
                        // Scaled-index addressing.
                        scale = cast(u32) s;
                        index_reg = fi_get_reg_for_gep_index(fi, ptr_vt, o);
                        if !index_reg return false;
                        break;
                    }
                    // Unsupported.
                    unsupported = true;
                    break;
                }
                if unsupported break;
            }
            if unsupported break;   // Ok, the GEP indices weren't all covered.
            // Check for displacement overflow.
            if !fi_is_int32(cast,no_check(s64) disp) break;
            am.index_reg = index_reg;
            am.scale = scale;
            am.disp = cast,no_check(s32) disp;
            array_add(*geps, v);
            b := op(v, 0);
            if vkind(b) == .INST && inst_op(b) == .GEP {
                // Ok, the GEP indices were covered by constant-offset and scaled-index addressing. Update the
                // address state and move on to examining the base.
                v = b;
                continue;
            } else if fi_x86_select_address(fi, b, am) {
                return true;
            }
            // If we couldn't merge the gep value into this addr mode, revert back to our address and just match
            // the value instead of completely failing.
            am.* = saved;
            for < geps if fi_x86_handle_constant_addresses(fi, it, am) return true;
            return false;
        }
        break;
    }
    return fi_x86_handle_constant_addresses(fi, v, am);
}

fi_is_int32 :: inline (x: s64) -> bool { return x >= -0x8000_0000 && x <= 0x7FFF_FFFF; }

// X86SelectStore
fi_x86_select_store :: (fi: *Fast_Isel, i: Value_Id) -> bool {
    // Atomic stores need special handling.
    if inst(i).ord1 != 0 return false;
    ptr := op(i, 1);
    // (supportSwiftError: swifterror arguments / allocas)
    if vkind(ptr) == .ARGUMENT && fi_arg_has_attr(ptr, .SwiftError) return false;
    if vkind(ptr) == .INST && inst_op(ptr) == .ALLOCA && (inst(ptr).flags & F_SWIFTERR) return false;
    val := op(i, 0);
    ok, vt := fi_x86_is_type_legal(fi, vtype(val), allow_i1 = true);
    if !ok return false;
    alignment := inst(i).align;
    aligned := alignment >= dl_abi_align(vtype(val));
    am: Fi_Addr;
    if !fi_x86_select_address(fi, ptr, *am) return false;
    mmo := fi_create_mmo_for(fi, i);
    return fi_x86_emit_store(fi, vt, val, *am, *mmo, aligned);
}

fi_arg_has_attr :: (arg: Value_Id, k: Attr_Kind) -> bool {
    f := arg_parent(arg);
    for a: 0..cast(s64) glob(f).nargs - 1 if fn_arg(f, cast(u32) a) == arg return attr_set_has(attr_list_param(glob(f).attrs, cast(u32) a), k);
    return false;
}

// X86SelectLoad
fi_x86_select_load :: (fi: *Fast_Isel, i: Value_Id) -> bool {
    // Atomic loads need special handling.
    if inst(i).ord1 != 0 return false;
    sv := op(i, 0);
    if vkind(sv) == .ARGUMENT && fi_arg_has_attr(sv, .SwiftError) return false;
    if vkind(sv) == .INST && inst_op(sv) == .ALLOCA && (inst(sv).flags & F_SWIFTERR) return false;
    ok, vt := fi_x86_is_type_legal(fi, vtype(i), allow_i1 = true);
    if !ok return false;
    am: Fi_Addr;
    if !fi_x86_select_address(fi, sv, *am) return false;
    mmo := fi_create_mmo_for(fi, i);
    ok2, result := fi_x86_emit_load(fi, vt, *am, *mmo, inst(i).align);
    if !ok2 return false;
    fi_update_value_map(fi, i, result);
    return true;
}

// X86ChooseCmpOpcode
fi_x86_choose_cmp_opcode :: (fi: *Fast_Isel, vt: MVT) -> u32 {
    xl := fi.xl;
    if vt == {
      case .i8; return X86.CMP8rr;
      case .i16; return X86.CMP16rr;
      case .i32; return X86.CMP32rr;
      case .i64; return X86.CMP64rr;
      case .f32; return ifx st_hasAVX512(xl) then cast(u32) X86.VUCOMISSZrr else ifx st_hasAVX(xl) then cast(u32) X86.VUCOMISSrr else ifx st_hasSSE1(xl) then cast(u32) X86.UCOMISSrr else 0;
      case .f64; return ifx st_hasAVX512(xl) then cast(u32) X86.VUCOMISDZrr else ifx st_hasAVX(xl) then cast(u32) X86.VUCOMISDrr else ifx st_hasSSE2(xl) then cast(u32) X86.UCOMISDrr else 0;
    }
    return 0;
}

// X86ChooseCmpImmediateOpcode
fi_x86_choose_cmp_immediate_opcode :: (vt: MVT, rhsc: Value_Id) -> u32 {
    if vt == {
      case .i8; return X86.CMP8ri;
      case .i16; return X86.CMP16ri;
      case .i32; return X86.CMP32ri;
      case .i64;
        // 64-bit comparisons are only valid if the immediate fits in a 32-bit sext field.
        return ifx fi_is_int32(fi_const_sext64(rhsc)) then cast(u32) X86.CMP64ri32 else 0;
    }
    return 0;
}

// X86FastEmitCompare
fi_x86_emit_compare :: (fi: *Fast_Isel, op0: Value_Id, op1_in: Value_Id, vt: MVT) -> bool {
    op0_reg := fi_get_reg_for_value(fi, op0);
    if !op0_reg return false;
    op1 := op1_in;
    // Handle 'null' like i32/i64 0.
    if vkind(op1) == .C_NULL op1 = const_int(ir.t_i64, 0);
    // We have two options: compare with register or immediate. If the RHS of the compare is an immediate that we
    // can fold into this compare, use CMPri, otherwise use CMPrr.
    if vkind(op1) == .C_INT {
        imm_opc := fi_x86_choose_cmp_immediate_opcode(vt, op1);
        if imm_opc {
            c := fi_build(fi, imm_opc);
            mi_add_reg(c, op0_reg); mi_add_imm(c, fi_const_sext64(op1));
            return true;
        }
    }
    opc := fi_x86_choose_cmp_opcode(fi, vt);
    if opc == 0 return false;
    op1_reg := fi_get_reg_for_value(fi, op1);
    if !op1_reg return false;
    c := fi_build(fi, opc);
    mi_add_reg(c, op0_reg); mi_add_reg(c, op1_reg);
    return true;
}

// X86::getX86ConditionCode(CmpInst::Predicate): (CC, NeedSwap)
fi_x86_condition_code :: (p: u8) -> u32, bool {
    if p == {
      case FCMP_UEQ; return X86.COND_E, false;
      case FCMP_OLT; return X86.COND_A, true;
      case FCMP_OGT; return X86.COND_A, false;
      case FCMP_OLE; return X86.COND_AE, true;
      case FCMP_OGE; return X86.COND_AE, false;
      case FCMP_UGT; return X86.COND_B, true;
      case FCMP_ULT; return X86.COND_B, false;
      case FCMP_UGE; return X86.COND_BE, true;
      case FCMP_ULE; return X86.COND_BE, false;
      case FCMP_ONE; return X86.COND_NE, false;
      case FCMP_UNO; return X86.COND_P, false;
      case FCMP_ORD; return X86.COND_NP, false;
      case FCMP_OEQ; return X86.COND_INVALID, false;
      case FCMP_UNE; return X86.COND_INVALID, false;
      case ICMP_EQ; return X86.COND_E, false;
      case ICMP_NE; return X86.COND_NE, false;
      case ICMP_UGT; return X86.COND_A, false;
      case ICMP_UGE; return X86.COND_AE, false;
      case ICMP_ULT; return X86.COND_B, false;
      case ICMP_ULE; return X86.COND_BE, false;
      case ICMP_SGT; return X86.COND_G, false;
      case ICMP_SGE; return X86.COND_GE, false;
      case ICMP_SLT; return X86.COND_L, false;
      case ICMP_SLE; return X86.COND_LE, false;
    }
    return X86.COND_INVALID, false;
}

// getX86SSEConditionCode: (CC, NeedSwap)
fi_x86_sse_condition_code :: (p: u8) -> u32, bool {
    if p == {
      case FCMP_OEQ; return 0, false;
      case FCMP_OGT; return 1, true;
      case FCMP_OLT; return 1, false;
      case FCMP_OGE; return 2, true;
      case FCMP_OLE; return 2, false;
      case FCMP_UNO; return 3, false;
      case FCMP_UNE; return 4, false;
      case FCMP_ULE; return 5, true;
      case FCMP_UGE; return 5, false;
      case FCMP_ULT; return 6, true;
      case FCMP_UGT; return 6, false;
      case FCMP_ORD; return 7, false;
      case FCMP_UEQ; return 8, false;
      case FCMP_ONE; return 12, false;
    }
    fatal("Unexpected predicate");
    return 0, false;
}

// GET_SETCC: SETCCr unless hasZU() && !preferLegacySetCC()
fi_x86_setcc_opc :: (fi: *Fast_Isel) -> u32 {
    if xs_has(fi.xl, X86FLD_HasZU) && !xs_has(fi.xl, X86FLD_PreferLegacySetCC) return X86.SETZUCCr;
    return X86.SETCCr;
}

fi_is_cmp :: (v: Value_Id) -> bool { return vkind(v) == .INST && (inst_op(v) == .ICMP || inst_op(v) == .FCMP); }
fi_is_fp_zero :: (v: Value_Id) -> bool {
    k := vkind(v);
    if k == .C_ZERO return true;
    if k != .C_FP return false;
    return fi_fp_bits_are_zero(v);
}

// X86SelectCmp
fi_x86_select_cmp :: (fi: *Fast_Isel, i: Value_Id) -> bool {
    ok, vt := fi_x86_is_type_legal(fi, vtype(op(i, 0)));
    if !ok return false;
    // Below code only works for scalars.
    if mvt_is_vector(vt) return false;
    // Try to optimize or fold the cmp.
    pred := fi_optimize_cmp_predicate(i);
    result: Mreg = 0;
    if pred == FCMP_FALSE {
        r32 := fi_create_result_reg(fi, X86.GR32RegClassID);
        fi_build_def(fi, X86.MOV32r0, r32);
        result = fi_emit_inst_extractsubreg(fi, .i8, r32, X86.sub_8bit);
        if !result return false;
    } else if pred == FCMP_TRUE {
        result = fi_create_result_reg(fi, X86.GR8RegClassID);
        m := fi_build_def(fi, X86.MOV8ri, result);
        mi_add_imm(m, 1);
    }
    if result { fi_update_value_map(fi, i, result); return true; }
    lhs := op(i, 0); rhs := op(i, 1);
    // The optimizer might have replaced fcmp oeq %x, %x with fcmp ord %x, 0.0. We don't have to materialize a
    // zero constant for this case and can just use %x again on the RHS.
    if (pred == FCMP_ORD || pred == FCMP_UNO) && fi_is_fp_zero(rhs) rhs = lhs;
    // FCMP_OEQ and FCMP_UNE cannot be checked with a single instruction.
    result = fi_create_result_reg(fi, X86.GR8RegClassID);
    if pred == FCMP_OEQ || pred == FCMP_UNE {
        c0: u32 = X86.COND_E; c1: u32 = X86.COND_NP; o: u32 = X86.AND8rr;
        if pred == FCMP_UNE { c0 = X86.COND_NE; c1 = X86.COND_P; o = X86.OR8rr; }
        if !fi_x86_emit_compare(fi, lhs, rhs, vt) return false;
        f1 := fi_create_result_reg(fi, X86.GR8RegClassID);
        f2 := fi_create_result_reg(fi, X86.GR8RegClassID);
        s1 := fi_build_def(fi, fi_x86_setcc_opc(fi), f1); mi_add_imm(s1, c0);
        s2 := fi_build_def(fi, fi_x86_setcc_opc(fi), f2); mi_add_imm(s2, c1);
        a := fi_build_def(fi, o, result); mi_add_reg(a, f1); mi_add_reg(a, f2);
        fi_update_value_map(fi, i, result);
        return true;
    }
    cc, swap := fi_x86_condition_code(pred);
    if swap { t := lhs; lhs = rhs; rhs = t; }
    // Emit a compare of LHS/RHS.
    if !fi_x86_emit_compare(fi, lhs, rhs, vt) return false;
    s := fi_build_def(fi, fi_x86_setcc_opc(fi), result); mi_add_imm(s, cc);
    fi_update_value_map(fi, i, result);
    return true;
}

// X86SelectZExt
fi_x86_select_zext :: (fi: *Fast_Isel, i: Value_Id) -> bool {
    dst_vt := fi_value_type(vtype(i));
    if !fi_is_type_legal(fi, dst_vt) return false;
    result := fi_get_reg_for_value(fi, op(i, 0));
    if !result return false;
    // Handle zero-extension from i1 to i8, which is common.
    src_vt := fi_value_type(vtype(op(i, 0)));
    if src_vt == .i1 {
        // Set the high bits to zero.
        result = fi_fast_emit_zext_from_i1(fi, .i8, result);
        src_vt = .i8;
        if !result return false;
    }
    if dst_vt == .i64 {
        // Handle extension to 64-bits via sub-register shenanigans.
        mov: u32;
        if src_vt == {
          case .i8; mov = X86.MOVZX32rr8;
          case .i16; mov = X86.MOVZX32rr16;
          case .i32; mov = X86.MOV32rr;
          case; fatal("Unexpected zext to i64 source type");
        }
        r32 := fi_create_result_reg(fi, X86.GR32RegClassID);
        m := fi_build_def(fi, mov, r32); mi_add_reg(m, result);
        result = fi_create_result_reg(fi, X86.GR64RegClassID);
        s := fi_build_def(fi, X86.SUBREG_TO_REG, result); mi_add_reg(s, r32); mi_add_imm(s, X86.sub_32bit);
    } else if dst_vt == .i16 {
        // i8->i16 doesn't exist in the autogenerated isel table. Need to zero extend to 32-bits and then extract
        // down to 16-bits.
        r32 := fi_create_result_reg(fi, X86.GR32RegClassID);
        m := fi_build_def(fi, X86.MOVZX32rr8, r32); mi_add_reg(m, result);
        result = fi_emit_inst_extractsubreg(fi, .i16, r32, X86.sub_16bit);
    } else if dst_vt != .i8 {
        result = fi_fast_emit_r(fi, .i8, dst_vt, ISD.ZERO_EXTEND, result);
        if !result return false;
    }
    fi_update_value_map(fi, i, result);
    return true;
}

// X86SelectSExt
fi_x86_select_sext :: (fi: *Fast_Isel, i: Value_Id) -> bool {
    dst_vt := fi_value_type(vtype(i));
    if !fi_is_type_legal(fi, dst_vt) return false;
    result := fi_get_reg_for_value(fi, op(i, 0));
    if !result return false;
    // Handle sign-extension from i1 to i8.
    src_vt := fi_value_type(vtype(op(i, 0)));
    if src_vt == .i1 {
        // Set the high bits to zero.
        zext := fi_fast_emit_zext_from_i1(fi, .i8, result);
        if !zext return false;
        // Negate the result to make an 8-bit sign extended value.
        result = fi_create_result_reg(fi, X86.GR8RegClassID);
        n := fi_build_def(fi, X86.NEG8r, result); mi_add_reg(n, zext);
        src_vt = .i8;
    }
    if dst_vt == .i16 {
        // i8->i16 doesn't exist in the autogenerated isel table. Need to sign extend to 32-bits and then extract
        // down to 16-bits.
        r32 := fi_create_result_reg(fi, X86.GR32RegClassID);
        m := fi_build_def(fi, X86.MOVSX32rr8, r32); mi_add_reg(m, result);
        result = fi_emit_inst_extractsubreg(fi, .i16, r32, X86.sub_16bit);
    } else if dst_vt != .i8 {
        result = fi_fast_emit_r(fi, .i8, dst_vt, ISD.SIGN_EXTEND, result);
        if !result return false;
    }
    fi_update_value_map(fi, i, result);
    return true;
}

fi_build_jcc :: (fi: *Fast_Isel, target: Mbb, cc: u32) {
    j := fi_build(fi, X86.JCC_1);
    mi_add_mbb(j, target); mi_add_imm(j, cc);
}

// X86SelectBranch (conditional branches; unconditional ones are the target-independent selector's)
fi_x86_select_branch :: (fi: *Fast_Isel, i: Value_Id) -> bool {
    cond := op(i, 0);
    true_mbb := fli_get_mbb(fi.fli, get_successor(i, 0));
    false_mbb := fli_get_mbb(fi.fli, get_successor(i, 1));
    bb := inst_block(i);
    // Fold the common case of a conditional branch with a comparison in the same block (values defined on other
    // blocks may not have initialized registers).
    if fi_is_cmp(cond) {
        if has_one_use(cond) && inst_block(cond) == bb {
            vt := fi_value_type(vtype(op(cond, 0)));
            // Try to optimize or fold the cmp.
            pred := fi_optimize_cmp_predicate(cond);
            if pred == FCMP_FALSE { fi_fast_emit_branch(fi, false_mbb); return true; }
            if pred == FCMP_TRUE { fi_fast_emit_branch(fi, true_mbb); return true; }
            lhs := op(cond, 0); rhs := op(cond, 1);
            if (pred == FCMP_ORD || pred == FCMP_UNO) && fi_is_fp_zero(rhs) rhs = lhs;
            // Try to take advantage of fallthrough opportunities.
            if mbb(fi.mbb).next == true_mbb {
                t := true_mbb; true_mbb = false_mbb; false_mbb = t;
                pred = cmp_inverse(pred);
            }
            // FCMP_OEQ and FCMP_UNE cannot be expressed with a single flag/condition code check. Instead two branch
            // instructions are required to check all the flags. First we change the predicate to a supported
            // condition code, which will be the first branch. Later one we will emit the second branch.
            need_extra_branch := false;
            if pred == FCMP_OEQ { t := true_mbb; true_mbb = false_mbb; false_mbb = t; }
            if pred == FCMP_OEQ || pred == FCMP_UNE { need_extra_branch = true; pred = FCMP_ONE; }
            cc, swap := fi_x86_condition_code(pred);
            if swap { t := lhs; lhs = rhs; rhs = t; }
            // Emit a compare of the LHS and RHS, setting the flags.
            if !fi_x86_emit_compare(fi, lhs, rhs, vt) return false;
            fi_build_jcc(fi, true_mbb, cc);
            // X86 requires a second branch to handle UNE (and OEQ, which is mapped to UNE above).
            if need_extra_branch fi_build_jcc(fi, true_mbb, X86.COND_P);
            fi_finish_cond_branch(fi, bb, true_mbb, false_mbb);
            return true;
        }
    } else if vkind(cond) == .INST && inst_op(cond) == .TRUNC {
        // Handle things like "%cond = trunc i32 %X to i1 / br i1 %cond", which typically happen for _Bool and C++
        // bools.
        if has_one_use(cond) && inst_block(cond) == bb {
            ok, source_vt := fi_x86_is_type_legal(fi, vtype(op(cond, 0)));
            if ok {
                test_opc: u32 = 0;
                if source_vt == {
                  case .i8; test_opc = X86.TEST8ri;
                  case .i16; test_opc = X86.TEST16ri;
                  case .i32; test_opc = X86.TEST32ri;
                  case .i64; test_opc = X86.TEST64ri32;
                }
                if test_opc {
                    op_reg := fi_get_reg_for_value(fi, op(cond, 0));
                    if !op_reg return false;
                    t := fi_build(fi, test_opc); mi_add_reg(t, op_reg); mi_add_imm(t, 1);
                    jmp_cond: u32 = X86.COND_NE;
                    if mbb(fi.mbb).next == true_mbb {
                        tt := true_mbb; true_mbb = false_mbb; false_mbb = tt;
                        jmp_cond = X86.COND_E;
                    }
                    fi_build_jcc(fi, true_mbb, jmp_cond);
                    fi_finish_cond_branch(fi, bb, true_mbb, false_mbb);
                    return true;
                }
            }
        }
    } else {
        ok, cc := fi_x86_fold_xalu_intrinsic(fi, i, cond);
        if ok {
            // Fake request the condition, otherwise the intrinsic might be completely optimized away.
            tmp := fi_get_reg_for_value(fi, cond);
            if !tmp return false;
            fi_build_jcc(fi, true_mbb, cc);
            fi_finish_cond_branch(fi, bb, true_mbb, false_mbb);
            return true;
        }
    }
    // Otherwise do a clumsy setcc and re-test it. Note that i1 essentially gets ANY_EXTEND'ed to i8 where it
    // isn't used in an explicit cast, so make sure to handle that correctly.
    op_reg := fi_get_reg_for_value(fi, cond);
    if !op_reg return false;
    // (a K register condition: AVX-512 only)
    t := fi_build(fi, X86.TEST8ri); mi_add_reg(t, op_reg); mi_add_imm(t, 1);
    fi_build_jcc(fi, true_mbb, X86.COND_NE);
    fi_finish_cond_branch(fi, bb, true_mbb, false_mbb);
    return true;
}

FI_IID_SADD_O :: #run iid_by_name("llvm.sadd.with.overflow");
FI_IID_UADD_O :: #run iid_by_name("llvm.uadd.with.overflow");
FI_IID_SSUB_O :: #run iid_by_name("llvm.ssub.with.overflow");
FI_IID_USUB_O :: #run iid_by_name("llvm.usub.with.overflow");
FI_IID_SMUL_O :: #run iid_by_name("llvm.smul.with.overflow");
FI_IID_UMUL_O :: #run iid_by_name("llvm.umul.with.overflow");

// foldX86XALUIntrinsic: (ok, CC)
fi_x86_fold_xalu_intrinsic :: (fi: *Fast_Isel, i: Value_Id, cond: Value_Id) -> bool, u32 {
    if vkind(cond) != .INST || inst_op(cond) != .EXTRACTVALUE return false, 0;
    ii := op(cond, 0);
    if vkind(ii) != .INST || inst_op(ii) != .CALL || call_iid(ii) == NOT_INTRINSIC return false, 0;
    ret_ty := ir.type_list[ir.types[vtype(ii)].sub];   // getTypeAtIndex(0)
    ok, ret_vt := fi_x86_is_type_legal(fi, ret_ty);
    if !ok return false, 0;
    if ret_vt != .i32 && ret_vt != .i64 return false, 0;
    tmp_cc: u32;
    iid := call_iid(ii);
    if iid == FI_IID_SADD_O || iid == FI_IID_SSUB_O || iid == FI_IID_SMUL_O || iid == FI_IID_UMUL_O tmp_cc = X86.COND_O;
    else if iid == FI_IID_UADD_O || iid == FI_IID_USUB_O tmp_cc = X86.COND_B;
    else return false, 0;
    // Check if both instructions are in the same basic block.
    if inst_block(ii) != inst_block(i) return false, 0;
    // Make sure nothing is in the way
    itr := inst_prev(i);
    while itr != ii {
        // We only expect extractvalue instructions between the intrinsic and the instruction to be selected.
        if itr == NONE || inst_op(itr) != .EXTRACTVALUE return false, 0;
        // Check that the extractvalue operand comes from the intrinsic.
        if op(itr, 0) != ii return false, 0;
        itr = inst_prev(itr);
    }
    // Make sure no potentially eflags clobbering phi moves can be inserted in between.
    if is_terminator(inst_op(i)) {
        for s: 0..cast(s64) num_successors(i) - 1 {
            f := block_first(get_successor(i, cast(u32) s));
            if f != NONE && inst_op(f) == .PHI return false, 0;
        }
    }
    // Make sure there are no potentially eflags clobbering constant materializations in between.
    for k: 0..cast(s64) nops(i) - 1 if is_constant_kind(vkind(op(i, cast(u32) k))) return false, 0;
    return true, tmp_cc;
}

// X86SelectShift
fi_x86_select_shift :: (fi: *Fast_Isel, i: Value_Id) -> bool {
    t := vtype(i);
    if type_kind(t) != .INT return false;
    o := inst_op(i);
    creg: u32; rc: u32; opc: u32;
    bits := type_bits(t);
    if bits == {
      case 8; creg = X86.CL; rc = X86.GR8RegClassID;
        opc = ifx o == .LSHR then cast(u32) X86.SHR8rCL else ifx o == .ASHR then cast(u32) X86.SAR8rCL else cast(u32) X86.SHL8rCL;
      case 16; creg = X86.CX; rc = X86.GR16RegClassID;
        opc = ifx o == .LSHR then cast(u32) X86.SHR16rCL else ifx o == .ASHR then cast(u32) X86.SAR16rCL else cast(u32) X86.SHL16rCL;
      case 32; creg = X86.ECX; rc = X86.GR32RegClassID;
        opc = ifx o == .LSHR then cast(u32) X86.SHR32rCL else ifx o == .ASHR then cast(u32) X86.SAR32rCL else cast(u32) X86.SHL32rCL;
      case 64; creg = X86.RCX; rc = X86.GR64RegClassID;
        opc = ifx o == .LSHR then cast(u32) X86.SHR64rCL else ifx o == .ASHR then cast(u32) X86.SAR64rCL else cast(u32) X86.SHL64rCL;
      case; return false;
    }
    ok, vt := fi_x86_is_type_legal(fi, t);
    if !ok return false;
    op0 := fi_get_reg_for_value(fi, op(i, 0));
    if !op0 return false;
    op1 := fi_get_reg_for_value(fi, op(i, 1));
    if !op1 return false;
    fi_build_copy(fi, creg, op1);
    // The shift instruction uses X86::CL. If we defined a super-register of X86::CL, emit a subreg KILL to
    // precisely describe what we're doing here.
    if creg != X86.CL {
        k := fi_build_def(fi, X86.KILL, X86.CL);
        mi_add_reg(k, creg, MO_KILL);
    }
    result := fi_create_result_reg(fi, rc);
    s := fi_build_def(fi, opc, result); mi_add_reg(s, op0);
    fi_update_value_map(fi, i, result);
    return true;
}

// X86SelectDivRem
fi_x86_select_div_rem :: (fi: *Fast_Isel, i: Value_Id) -> bool {
    ok, vt := fi_x86_is_type_legal(fi, vtype(i));
    if !ok return false;
    rc, low_in, high_in: u32;
    if vt == {
      case .i8; rc = X86.GR8RegClassID; low_in = X86.AX; high_in = 0;
      case .i16; rc = X86.GR16RegClassID; low_in = X86.AX; high_in = X86.DX;
      case .i32; rc = X86.GR32RegClassID; low_in = X86.EAX; high_in = X86.EDX;
      case .i64; rc = X86.GR64RegClassID; low_in = X86.RAX; high_in = X86.RDX;
      case; return false;
    }
    o := inst_op(i);
    is_signed := o == .SDIV || o == .SREM;
    is_rem := o == .SREM || o == .UREM;
    op_div_rem, op_sign_extend, op_copy, result_reg_phys: u32;
    if vt == {
      case .i8;
        op_div_rem = ifx is_signed then cast(u32) X86.IDIV8r else cast(u32) X86.DIV8r;
        op_sign_extend = 0;
        op_copy = ifx is_signed then cast(u32) X86.MOVSX16rr8 else cast(u32) X86.MOVZX16rr8;
        result_reg_phys = ifx is_rem then cast(u32) X86.AH else cast(u32) X86.AL;
      case .i16;
        op_div_rem = ifx is_signed then cast(u32) X86.IDIV16r else cast(u32) X86.DIV16r;
        op_sign_extend = ifx is_signed then cast(u32) X86.CWD else cast(u32) X86.MOV32r0;
        op_copy = X86.COPY;
        result_reg_phys = ifx is_rem then cast(u32) X86.DX else cast(u32) X86.AX;
      case .i32;
        op_div_rem = ifx is_signed then cast(u32) X86.IDIV32r else cast(u32) X86.DIV32r;
        op_sign_extend = ifx is_signed then cast(u32) X86.CDQ else cast(u32) X86.MOV32r0;
        op_copy = X86.COPY;
        result_reg_phys = ifx is_rem then cast(u32) X86.EDX else cast(u32) X86.EAX;
      case .i64;
        op_div_rem = ifx is_signed then cast(u32) X86.IDIV64r else cast(u32) X86.DIV64r;
        op_sign_extend = ifx is_signed then cast(u32) X86.CQO else cast(u32) X86.MOV32r0;
        op_copy = X86.COPY;
        result_reg_phys = ifx is_rem then cast(u32) X86.RDX else cast(u32) X86.RAX;
    }
    op0 := fi_get_reg_for_value(fi, op(i, 0));
    if !op0 return false;
    op1 := fi_get_reg_for_value(fi, op(i, 1));
    if !op1 return false;
    // Move op0 into low-order input register.
    m := fi_build_def(fi, op_copy, low_in); mi_add_reg(m, op0);
    // Zero-extend or sign-extend into high-order input register.
    if op_sign_extend {
        if is_signed fi_build(fi, op_sign_extend);
        else {
            zero32 := fi_create_result_reg(fi, X86.GR32RegClassID);
            fi_build_def(fi, X86.MOV32r0, zero32);
            // Copy the zero into the appropriate sub/super/identical physical register.
            if vt == .i16 { c := fi_build_def(fi, X86.COPY, high_in); mi_add_reg(c, zero32, 0, X86.sub_16bit); }
            else if vt == .i32 { c := fi_build_def(fi, X86.COPY, high_in); mi_add_reg(c, zero32); }
            else if vt == .i64 { c := fi_build_def(fi, X86.SUBREG_TO_REG, high_in); mi_add_reg(c, zero32); mi_add_imm(c, X86.sub_32bit); }
        }
    }
    // Generate the DIV/IDIV instruction.
    d := fi_build(fi, op_div_rem); mi_add_reg(d, op1);
    // For i8 remainder, we can't reference ah directly, as we'll end up with bogus copies like %r9b = COPY %ah.
    // Reference ax instead to prevent ah references in a rex instruction.
    result: Mreg = 0;
    if is_rem && result_reg_phys == X86.AH && st_is64Bit(fi.xl) {
        source_super := fi_create_result_reg(fi, X86.GR16RegClassID);
        result_super := fi_create_result_reg(fi, X86.GR16RegClassID);
        fi_build_copy(fi, source_super, X86.AX);
        // Shift AX right by 8 bits instead of using AH.
        s := fi_build_def(fi, X86.SHR16ri, result_super); mi_add_reg(s, source_super); mi_add_imm(s, 8);
        // Now reference the 8-bit subreg of the result.
        result = fi_emit_inst_extractsubreg(fi, .i8, result_super, X86.sub_8bit);
    }
    // Copy the result out of the physreg if we haven't already.
    if !result {
        result = fi_create_result_reg(fi, rc);
        fi_build_copy(fi, result, result_reg_phys);
    }
    fi_update_value_map(fi, i, result);
    return true;
}

// X86FastEmitCMoveSelect
fi_x86_emit_cmove_select :: (fi: *Fast_Isel, ret_vt: MVT, i: Value_Id) -> bool {
    // Check if the subtarget supports these instructions.
    if !st_canUseCMOV(fi.xl) return false;   // Subtarget->canUseCMOV()
    // FIXME: Add support for i8.
    if ret_vt != .i16 && ret_vt != .i32 && ret_vt != .i64 return false;
    cond := op(i, 0);
    rc := sd_reg_class_for(fi.xl, ret_vt);
    need_test := true;
    cc: u32 = X86.COND_NE;
    // Optimize conditions coming from a compare if both instructions are in the same basic block (values defined
    // in other basic blocks may not have initialized registers).
    if fi_is_cmp(cond) && inst_block(cond) == inst_block(i) {
        pred := fi_optimize_cmp_predicate(cond);
        // FCMP_OEQ and FCMP_UNE cannot be checked with a single instruction.
        setf := 0;
        if pred == FCMP_OEQ { setf = 1; pred = ICMP_NE; }
        else if pred == FCMP_UNE { setf = 2; pred = ICMP_NE; }
        swap: bool;
        cc, swap = fi_x86_condition_code(pred);
        lhs := op(cond, 0); rhs := op(cond, 1);
        if swap { t := lhs; lhs = rhs; rhs = t; }
        cmp_vt := fi_value_type(vtype(lhs));
        // Emit a compare of the LHS and RHS, setting the flags.
        if !fi_x86_emit_compare(fi, lhs, rhs, cmp_vt) return false;
        if setf {
            c0: u32 = X86.COND_NP; c1: u32 = X86.COND_E; o: u32 = X86.TEST8rr;
            if setf == 2 { c0 = X86.COND_P; c1 = X86.COND_NE; o = X86.OR8rr; }
            f1 := fi_create_result_reg(fi, X86.GR8RegClassID);
            f2 := fi_create_result_reg(fi, X86.GR8RegClassID);
            s1 := fi_build_def(fi, fi_x86_setcc_opc(fi), f1); mi_add_imm(s1, c0);
            s2 := fi_build_def(fi, fi_x86_setcc_opc(fi), f2); mi_add_imm(s2, c1);
            if mcid_num_defs(o) {
                tmp := fi_create_result_reg(fi, X86.GR8RegClassID);
                a := fi_build_def(fi, o, tmp); mi_add_reg(a, f2); mi_add_reg(a, f1);
            } else {
                a := fi_build(fi, o); mi_add_reg(a, f2); mi_add_reg(a, f1);
            }
        }
        need_test = false;
    } else {
        ok, xcc := fi_x86_fold_xalu_intrinsic(fi, i, cond);
        if ok {
            cc = xcc;
            // Fake request the condition, otherwise the intrinsic might be completely optimized away.
            tmp := fi_get_reg_for_value(fi, cond);
            if !tmp return false;
            need_test = false;
        }
    }
    if need_test {
        // Selects operate on i1, however, CondReg is 8 bits width and may contain garbage. Indeed, only the less
        // significant bit is supposed to be accurate. If we read more than the lsb, we may see non-zero values
        // whereas lsb is zero. Therefore, we have to truncate Op0Reg to i1 for the select. This is achieved by
        // performing TEST against 1.
        cond_reg := fi_get_reg_for_value(fi, cond);
        if !cond_reg return false;
        t := fi_build(fi, X86.TEST8ri); mi_add_reg(t, cond_reg); mi_add_imm(t, 1);
    }
    rhs_reg := fi_get_reg_for_value(fi, op(i, 2));
    lhs_reg := fi_get_reg_for_value(fi, op(i, 1));
    if !lhs_reg || !rhs_reg return false;
    // X86::getCMovOpcode(RegBytes, false, hasNDD)
    ndd := xs_has(fi.xl, X86FLD_HasNDD);
    opc: u32;
    if ret_vt == {
      case .i16; opc = ifx ndd then cast(u32) X86.CMOV16rr_ND else cast(u32) X86.CMOV16rr;
      case .i32; opc = ifx ndd then cast(u32) X86.CMOV32rr_ND else cast(u32) X86.CMOV32rr;
      case; opc = ifx ndd then cast(u32) X86.CMOV64rr_ND else cast(u32) X86.CMOV64rr;
    }
    result := fi_emit_inst_rri(fi, opc, rc, rhs_reg, lhs_reg, cc);
    fi_update_value_map(fi, i, result);
    return true;
}

// X86FastEmitSSESelect (the SSE1/SSE2 and AVX forms; AVX-512 fails over to the pseudo select)
fi_x86_emit_sse_select :: (fi: *Fast_Isel, ret_vt: MVT, i: Value_Id) -> bool {
    ci := op(i, 0);
    if vkind(ci) != .INST || inst_op(ci) != .FCMP || inst_block(ci) != inst_block(i) return false;
    xl := fi.xl;
    if vtype(i) != vtype(op(ci, 0)) || !((st_hasSSE1(xl) && ret_vt == .f32) || (st_hasSSE2(xl) && ret_vt == .f64)) return false;
    cmp_lhs := op(ci, 0); cmp_rhs := op(ci, 1);
    pred := fi_optimize_cmp_predicate(ci);
    if (pred == FCMP_ORD || pred == FCMP_UNO) && fi_is_fp_zero(cmp_rhs) cmp_rhs = cmp_lhs;
    cc, swap := fi_x86_sse_condition_code(pred);
    if cc > 7 && !st_hasAVX(xl) return false;
    if swap { t := cmp_lhs; cmp_lhs = cmp_rhs; cmp_rhs = t; }
    lhs_reg := fi_get_reg_for_value(fi, op(i, 1));
    rhs_reg := fi_get_reg_for_value(fi, op(i, 2));
    cmp_lhs_reg := fi_get_reg_for_value(fi, cmp_lhs);
    cmp_rhs_reg := fi_get_reg_for_value(fi, cmp_rhs);
    if !lhs_reg || !rhs_reg || !cmp_lhs_reg || !cmp_rhs_reg return false;
    rc := sd_reg_class_for(xl, ret_vt);
    result: Mreg;
    if st_hasAVX512(xl) {
        fatal("unsupported: FastISel AVX-512 select");
    } else if st_hasAVX(xl) {
        cmp_opc := ifx ret_vt == .f32 then cast(u32) X86.VCMPSSrri else cast(u32) X86.VCMPSDrri;
        blend_opc := ifx ret_vt == .f32 then cast(u32) X86.VBLENDVPSrrr else cast(u32) X86.VBLENDVPDrrr;
        cmp_reg := fi_emit_inst_rri(fi, cmp_opc, rc, cmp_lhs_reg, cmp_rhs_reg, cc);
        vblend := fi_emit_inst_rrr(fi, blend_opc, X86.VR128RegClassID, rhs_reg, lhs_reg, cmp_reg);
        result = fi_create_result_reg(fi, rc);
        fi_build_copy(fi, result, vblend);
    } else {
        o0, o1, o2, o3: u32;
        if ret_vt == .f32 { o0 = X86.CMPSSrri; o1 = X86.ANDPSrr; o2 = X86.ANDNPSrr; o3 = X86.ORPSrr; }
        else { o0 = X86.CMPSDrri; o1 = X86.ANDPDrr; o2 = X86.ANDNPDrr; o3 = X86.ORPDrr; }
        cmp_reg := fi_emit_inst_rri(fi, o0, rc, cmp_lhs_reg, cmp_rhs_reg, cc);
        and_reg := fi_emit_inst_rr(fi, o1, X86.VR128RegClassID, cmp_reg, lhs_reg);
        andn_reg := fi_emit_inst_rr(fi, o2, X86.VR128RegClassID, cmp_reg, rhs_reg);
        or_reg := fi_emit_inst_rr(fi, o3, X86.VR128RegClassID, andn_reg, and_reg);
        result = fi_create_result_reg(fi, rc);
        fi_build_copy(fi, result, or_reg);
    }
    fi_update_value_map(fi, i, result);
    return true;
}

// X86FastEmitPseudoSelect
fi_x86_emit_pseudo_select :: (fi: *Fast_Isel, ret_vt: MVT, i: Value_Id) -> bool {
    avx512 := st_hasAVX512(fi.xl);
    opc: u32;
    if ret_vt == {
      case .i8; opc = X86.CMOV_GR8;
      case .i16; opc = X86.CMOV_GR16;
      case .i32; opc = X86.CMOV_GR32;
      case .f16; opc = ifx avx512 then cast(u32) X86.CMOV_FR16X else cast(u32) X86.CMOV_FR16;
      case .f32; opc = ifx avx512 then cast(u32) X86.CMOV_FR32X else cast(u32) X86.CMOV_FR32;
      case .f64; opc = ifx avx512 then cast(u32) X86.CMOV_FR64X else cast(u32) X86.CMOV_FR64;
      case; return false;
    }
    cond := op(i, 0);
    cc: u32 = X86.COND_NE;
    // Optimize conditions coming from a compare if both instructions are in the same basic block.
    if fi_is_cmp(cond) && inst_block(cond) == inst_block(i) {
        swap: bool;
        cc, swap = fi_x86_condition_code(inst(cond).pred);
        if cc > X86.LAST_VALID_COND return false;
        lhs := op(cond, 0); rhs := op(cond, 1);
        if swap { t := lhs; lhs = rhs; rhs = t; }
        cmp_vt := fi_value_type(vtype(lhs));
        if !fi_x86_emit_compare(fi, lhs, rhs, cmp_vt) return false;
    } else {
        cond_reg := fi_get_reg_for_value(fi, cond);
        if !cond_reg return false;
        t := fi_build(fi, X86.TEST8ri); mi_add_reg(t, cond_reg); mi_add_imm(t, 1);
    }
    lhs_reg := fi_get_reg_for_value(fi, op(i, 1));
    rhs_reg := fi_get_reg_for_value(fi, op(i, 2));
    if !lhs_reg || !rhs_reg return false;
    rc := sd_reg_class_for(fi.xl, ret_vt);
    result := fi_emit_inst_rri(fi, opc, rc, rhs_reg, lhs_reg, cc);
    fi_update_value_map(fi, i, result);
    return true;
}

// X86SelectSelect
fi_x86_select_select :: (fi: *Fast_Isel, i: Value_Id) -> bool {
    ok, ret_vt := fi_x86_is_type_legal(fi, vtype(i));
    if !ok return false;
    // Check if we can fold the select.
    cond := op(i, 0);
    if fi_is_cmp(cond) {
        pred := fi_optimize_cmp_predicate(cond);
        opnd: Value_Id = NONE;
        if pred == FCMP_FALSE opnd = op(i, 2);
        else if pred == FCMP_TRUE opnd = op(i, 1);
        // No need for a select anymore - this is an unconditional move.
        if opnd != NONE {
            op_reg := fi_get_reg_for_value(fi, opnd);
            if !op_reg return false;
            result := fi_create_result_reg(fi, sd_reg_class_for(fi.xl, ret_vt));
            fi_build_copy(fi, result, op_reg);
            fi_update_value_map(fi, i, result);
            return true;
        }
    }
    // First try to use real conditional move instructions.
    if fi_x86_emit_cmove_select(fi, ret_vt, i) return true;
    // Try to use a sequence of SSE instructions to simulate a conditional move.
    if fi_x86_emit_sse_select(fi, ret_vt, i) return true;
    // Fall-back to pseudo conditional move instructions, which will be later converted to control-flow.
    if fi_x86_emit_pseudo_select(fi, ret_vt, i) return true;
    return false;
}

// X86SelectIntToFP (AVX only: the target-independent selector handles SSE's SINT_TO_FP)
fi_x86_select_int_to_fp :: (fi: *Fast_Isel, i: Value_Id, is_signed: bool) -> bool {
    xl := fi.xl;
    has_avx512 := st_hasAVX512(xl);
    if !st_hasAVX(xl) || (!is_signed && !has_avx512) return false;
    src_vt := fi_value_type(vtype(op(i, 0)));
    if src_vt != .i32 && src_vt != .i64 return false;
    op_reg := fi_get_reg_for_value(fi, op(i, 0));
    if !op_reg return false;
    is64 := src_vt == .i64;
    opc: u32;
    k := type_kind(vtype(i));
    if k == .DOUBLE {
        if is_signed opc = ifx has_avx512 then (ifx is64 then cast(u32) X86.VCVTSI642SDZrr else cast(u32) X86.VCVTSI2SDZrr) else (ifx is64 then cast(u32) X86.VCVTSI642SDrr else cast(u32) X86.VCVTSI2SDrr);
        else opc = ifx is64 then cast(u32) X86.VCVTUSI642SDZrr else cast(u32) X86.VCVTUSI2SDZrr;
    } else if k == .FLOAT {
        if is_signed opc = ifx has_avx512 then (ifx is64 then cast(u32) X86.VCVTSI642SSZrr else cast(u32) X86.VCVTSI2SSZrr) else (ifx is64 then cast(u32) X86.VCVTSI642SSrr else cast(u32) X86.VCVTSI2SSrr);
        else opc = ifx is64 then cast(u32) X86.VCVTUSI642SSZrr else cast(u32) X86.VCVTUSI2SSZrr;
    } else return false;
    dst_vt := fi_value_type(vtype(i));
    rc := sd_reg_class_for(xl, dst_vt);
    implicit_def := fi_create_result_reg(fi, rc);
    fi_build_def(fi, X86.IMPLICIT_DEF, implicit_def);
    result := fi_emit_inst_rr(fi, opc, rc, implicit_def, op_reg);
    fi_update_value_map(fi, i, result);
    return true;
}

// X86SelectFPExtOrFPTrunc
fi_x86_select_fp_ext_or_trunc :: (fi: *Fast_Isel, i: Value_Id, opc: u32, rc: u32) -> bool {
    has_avx := st_hasAVX(fi.xl);
    op_reg := fi_get_reg_for_value(fi, op(i, 0));
    if !op_reg return false;
    implicit_def: Mreg = 0;
    if has_avx {
        implicit_def = fi_create_result_reg(fi, rc);
        fi_build_def(fi, X86.IMPLICIT_DEF, implicit_def);
    }
    result := fi_create_result_reg(fi, rc);
    m := fi_build_def(fi, opc, result);
    if has_avx mi_add_reg(m, implicit_def);
    mi_add_reg(m, op_reg);
    fi_update_value_map(fi, i, result);
    return true;
}

fi_x86_select_fp_ext :: (fi: *Fast_Isel, i: Value_Id) -> bool {
    xl := fi.xl;
    if st_hasSSE2(xl) && type_kind(vtype(i)) == .DOUBLE && type_kind(vtype(op(i, 0))) == .FLOAT {
        opc := ifx st_hasAVX512(xl) then cast(u32) X86.VCVTSS2SDZrr else ifx st_hasAVX(xl) then cast(u32) X86.VCVTSS2SDrr else cast(u32) X86.CVTSS2SDrr;
        return fi_x86_select_fp_ext_or_trunc(fi, i, opc, sd_reg_class_for(xl, .f64));
    }
    return false;
}

fi_x86_select_fp_trunc :: (fi: *Fast_Isel, i: Value_Id) -> bool {
    xl := fi.xl;
    if st_hasSSE2(xl) && type_kind(vtype(i)) == .FLOAT && type_kind(vtype(op(i, 0))) == .DOUBLE {
        opc := ifx st_hasAVX512(xl) then cast(u32) X86.VCVTSD2SSZrr else ifx st_hasAVX(xl) then cast(u32) X86.VCVTSD2SSrr else cast(u32) X86.CVTSD2SSrr;
        return fi_x86_select_fp_ext_or_trunc(fi, i, opc, sd_reg_class_for(xl, .f32));
    }
    return false;
}

// X86SelectTrunc
fi_x86_select_trunc :: (fi: *Fast_Isel, i: Value_Id) -> bool {
    src_vt := fi_value_type(vtype(op(i, 0)));
    dst_vt := fi_value_type(vtype(i));
    // This code only handles truncation to byte.
    if dst_vt != .i8 && dst_vt != .i1 return false;
    if !fi_is_type_legal(fi, src_vt) return false;
    input := fi_get_reg_for_value(fi, op(i, 0));
    if !input return false;
    if src_vt == .i8 {
        // Truncate from i8 to i1; no code needed.
        fi_update_value_map(fi, i, input);
        return true;
    }
    // Issue an extract_subreg.
    result := fi_emit_inst_extractsubreg(fi, .i8, input, X86.sub_8bit);
    if !result return false;
    fi_update_value_map(fi, i, result);
    return true;
}

// X86SelectBitCast
fi_x86_select_bit_cast :: (fi: *Fast_Isel, i: Value_Id) -> bool {
    // Select SSE2/AVX bitcasts between 128/256/512 bit vector types.
    if !st_hasSSE2(fi.xl) return false;
    ok1, src_vt := fi_x86_is_type_legal(fi, vtype(op(i, 0)));
    ok2, dst_vt := fi_x86_is_type_legal(fi, vtype(i));
    if !ok1 || !ok2 return false;
    // Only allow vectors that use xmm/ymm/zmm.
    if !mvt_is_vector(src_vt) || !mvt_is_vector(dst_vt) || mvt_vector_element_type(src_vt) == .i1 || mvt_vector_element_type(dst_vt) == .i1 return false;
    reg := fi_get_reg_for_value(fi, op(i, 0));
    if !reg return false;
    // Emit a reg-reg copy so we don't propagate cached known bits information with the wrong VT if we fall out of
    // fast isel after selecting this.
    result := fi_create_result_reg(fi, sd_reg_class_for(fi.xl, dst_vt));
    fi_build_copy(fi, result, reg);
    fi_update_value_map(fi, i, result);
    return true;
}

// fastSelectInstruction
fi_x86_select_instruction :: (fi: *Fast_Isel, i: Value_Id) -> bool {
    o := inst_op(i);
    if o == {
      case .LOAD; return fi_x86_select_load(fi, i);
      case .STORE; return fi_x86_select_store(fi, i);
      case .RET; return fi_x86_select_ret(fi, i);
      case .ICMP; #through;
      case .FCMP; return fi_x86_select_cmp(fi, i);
      case .ZEXT; return fi_x86_select_zext(fi, i);
      case .SEXT; return fi_x86_select_sext(fi, i);
      case .CONDBR; return fi_x86_select_branch(fi, i);
      case .LSHR; #through; case .ASHR; #through;
      case .SHL; return fi_x86_select_shift(fi, i);
      case .SDIV; #through; case .UDIV; #through; case .SREM; #through;
      case .UREM; return fi_x86_select_div_rem(fi, i);
      case .SELECT; return fi_x86_select_select(fi, i);
      case .TRUNC; return fi_x86_select_trunc(fi, i);
      case .FPEXT; return fi_x86_select_fp_ext(fi, i);
      case .FPTRUNC; return fi_x86_select_fp_trunc(fi, i);
      case .SITOFP; return fi_x86_select_int_to_fp(fi, i, true);
      case .UITOFP; return fi_x86_select_int_to_fp(fi, i, false);
      case .INTTOPTR; #through;
      case .PTRTOINT;
        src_vt := fi_value_type(vtype(op(i, 0)));
        dst_vt := fi_value_type(vtype(i));
        if src_vt == .Other || dst_vt == .Other return false;
        if mvt_size_in_bits(dst_vt) > mvt_size_in_bits(src_vt) return fi_x86_select_zext(fi, i);
        if mvt_size_in_bits(dst_vt) < mvt_size_in_bits(src_vt) return fi_x86_select_trunc(fi, i);
        reg := fi_get_reg_for_value(fi, op(i, 0));
        if !reg return false;
        fi_update_value_map(fi, i, reg);
        return true;
      case .BITCAST; return fi_x86_select_bit_cast(fi, i);
    }
    return false;
}

// ---------------------------------------------------------------- materialization

// X86MaterializeInt
fi_x86_materialize_int :: (fi: *Fast_Isel, ci: Value_Id, vt_in: MVT) -> Mreg {
    vt := vt_in;
    if vt != .i1 && vt != .i8 && vt != .i16 && vt != .i32 && vt != .i64 return 0;
    imm := const_int_zext(ci);
    if imm == 0 {
        src := fi_emit_inst_(fi, X86.MOV32r0, X86.GR32RegClassID);
        if vt == {
          case .i1; #through; case .i8; return fi_emit_inst_extractsubreg(fi, .i8, src, X86.sub_8bit);
          case .i16; return fi_emit_inst_extractsubreg(fi, .i16, src, X86.sub_16bit);
          case .i32; return src;
          case .i64;
            result := fi_create_result_reg(fi, X86.GR64RegClassID);
            s := fi_build_def(fi, X86.SUBREG_TO_REG, result); mi_add_reg(s, src); mi_add_imm(s, X86.sub_32bit);
            return result;
        }
    }
    opc: u32;
    if vt == {
      case .i1; vt = .i8; opc = X86.MOV8ri;
      case .i8; opc = X86.MOV8ri;
      case .i16; opc = X86.MOV16ri;
      case .i32; opc = X86.MOV32ri;
      case .i64;
        // X86::getMOVriOpcode(Use64BitReg = true, Imm)
        if imm <= 0xFFFF_FFFF opc = X86.MOV32ri64;
        else if fi_is_int32(cast,no_check(s64) imm) opc = X86.MOV64ri32;
        else opc = X86.MOV64ri;
    }
    return fi_emit_inst_i(fi, opc, sd_reg_class_for(fi.xl, vt), imm);
}

// X86MaterializeFP
fi_x86_materialize_fp :: (fi: *Fast_Isel, cfp: Value_Id, vt: MVT) -> Mreg {
    if fi_is_fp_zero(cfp) return fi_x86_materialize_float_zero(fi, cfp);
    xl := fi.xl;
    opc: u32;
    if vt == {
      case .f32; opc = ifx st_hasAVX512(xl) then cast(u32) X86.VMOVSSZrm_alt else ifx st_hasAVX(xl) then cast(u32) X86.VMOVSSrm_alt else ifx st_hasSSE1(xl) then cast(u32) X86.MOVSSrm_alt else cast(u32) X86.LD_Fp32m;
      case .f64; opc = ifx st_hasAVX512(xl) then cast(u32) X86.VMOVSDZrm_alt else ifx st_hasAVX(xl) then cast(u32) X86.VMOVSDrm_alt else ifx st_hasSSE2(xl) then cast(u32) X86.MOVSDrm_alt else cast(u32) X86.LD_Fp64m;
      case; return 0;
    }
    // MachineConstantPool wants an explicit alignment.
    alignment := dl_pref_align(vtype(cfp));
    // (64-bit small code model: PICBase = RIP, OpFlag = classifyLocalReference(nullptr) = MO_NO_FLAG)
    cpi := mf_constant_pool_index(cfp, log2_of_align(alignment));
    result := fi_create_result_reg(fi, sd_reg_class_for(xl, vt));
    // addConstantPoolReference: base RIP, scale 1, no index, the constant pool entry, no segment
    m := fi_build_def(fi, opc, result);
    mi_add_reg(m, X86.RIP); mi_add_imm(m, 1); mi_add_reg(m, 0); mi_add_cpi(m, cpi, 0, X86II_MO_NO_FLAG); mi_add_reg(m, 0);
    // (addConstantPoolReference adds the constant-pool memory operand: getFixedStack-like MOLoad, pointer size)
    mm: Mach_Mem_Operand;
    mm.flags = MMO_LOAD; mm.ptr_kind = .CONSTANT_POOL;
    mm.mem_ty = llt_scalar(cast(u32) dl_type_store_size(vtype(cfp)) * 8);
    mm.base_align_log2 = log2_of_align(alignment);
    mi_add_mem_operand(m, mm);
    return result;
}

// X86MaterializeGV
fi_x86_materialize_gv :: (fi: *Fast_Isel, gv: Value_Id, vt: MVT) -> Mreg {
    if x86_is_large_global_value(fi.xl, gv) return 0;
    // Materialize addresses with LEA/MOV instructions.
    am: Fi_Addr;
    if fi_x86_select_address(fi, gv, *am) {
        // If the expression is just a basereg, then we're done, otherwise we need to emit an LEA.
        if !am.base_is_fi && am.index_reg == 0 && am.disp == 0 && am.gv == NONE return am.base_reg;
        result := fi_create_result_reg(fi, sd_reg_class_for(fi.xl, vt));
        if xl_reloc_model == .Static {
            // The displacement code could be more than 32 bits away so we need to use an instruction with a 64
            // bit immediate
            m := fi_build_def(fi, X86.MOV64ri, result);
            mi_add_global(m, gv);
        } else {
            m := fi_build_def(fi, X86.LEA64r, result);
            fi_x86_add_full_address(fi, m, *am);
        }
        return result;
    }
    return 0;
}

// fastMaterializeConstant
fi_x86_materialize_constant :: (fi: *Fast_Isel, c: Value_Id) -> Mreg {
    vt := fi_value_type(vtype(c));
    // Only handle simple types.
    if vt == .Other return 0;
    k := vkind(c);
    if k == .C_INT return fi_x86_materialize_int(fi, c, vt);
    if k == .C_FP || (k == .C_ZERO && type_is_fp(vtype(c))) return fi_x86_materialize_fp(fi, c, vt);
    if is_global_value(k) return fi_x86_materialize_gv(fi, c, vt);
    if k == .C_UNDEF || k == .C_POISON {
        opc: u32 = 0;
        if vt == .f32 && !st_hasSSE1(fi.xl) opc = X86.LD_Fp032;
        else if vt == .f64 && !st_hasSSE2(fi.xl) opc = X86.LD_Fp064;
        else if vt == .f80 opc = X86.LD_Fp080;
        if opc {
            result := fi_create_result_reg(fi, sd_reg_class_for(fi.xl, vt));
            fi_build_def(fi, opc, result);
            return result;
        }
    }
    return 0;
}

// fastMaterializeAlloca
fi_x86_materialize_alloca :: (fi: *Fast_Isel, a: Value_Id) -> Mreg {
    // Fail on dynamic allocas.
    if !table_contains(*fi.fli.static_alloca_map, a) return 0;
    am: Fi_Addr;
    if !fi_x86_select_address(fi, a, *am) return 0;
    result := fi_create_result_reg(fi, X86.GR64RegClassID);
    m := fi_build_def(fi, X86.LEA64r, result);
    fi_x86_add_full_address(fi, m, *am);
    return result;
}

// fastMaterializeFloatZero
fi_x86_materialize_float_zero :: (fi: *Fast_Isel, cf: Value_Id) -> Mreg {
    ok, vt := fi_x86_is_type_legal(fi, vtype(cf));
    if !ok return 0;
    xl := fi.xl;
    avx512 := st_hasAVX512(xl);
    opc: u32;
    if vt == {
      case .f16; opc = ifx avx512 then cast(u32) X86.AVX512_FsFLD0SH else cast(u32) X86.FsFLD0SH;
      case .f32; opc = ifx avx512 then cast(u32) X86.AVX512_FsFLD0SS else ifx st_hasSSE1(xl) then cast(u32) X86.FsFLD0SS else cast(u32) X86.LD_Fp032;
      case .f64; opc = ifx avx512 then cast(u32) X86.AVX512_FsFLD0SD else ifx st_hasSSE2(xl) then cast(u32) X86.FsFLD0SD else cast(u32) X86.LD_Fp064;
      case; return 0;
    }
    result := fi_create_result_reg(fi, sd_reg_class_for(xl, vt));
    fi_build_def(fi, opc, result);
    return result;
}

// ---------------------------------------------------------------- not yet ported (fall back to the SelectionDAG)


// ---------------------------------------------------------------- returns and arguments

// X86SelectRet
fi_x86_select_ret :: (fi: *Fast_Isel, i: Value_Id) -> bool {
    f := inst_fn(i);
    if !fi.fli.can_lower_return return false;
    // (supportSwiftError: a swifterror attribute anywhere)
    for a: 0..cast(s64) glob(f).nargs - 1 if attr_set_has(attr_list_param(glob(f).attrs, cast(u32) a), .SwiftError) return false;
    cc := glob(f).cc;
    if cc != CallingConv.C && cc != CallingConv.Fast && cc != CallingConv.Tail && cc != CallingConv.SwiftTail &&
       cc != CallingConv.X86_FastCall && cc != CallingConv.X86_StdCall && cc != CallingConv.X86_ThisCall &&
       cc != CallingConv.X86_64_SysV && cc != CallingConv.Win64 return false;
    // Don't handle popping bytes if they don't fit the ret's immediate.
    bytes_to_pop := xl_mf_bytes_to_pop_on_return();
    if bytes_to_pop < 0 || bytes_to_pop > 0xFFFF return false;
    // fastcc with -tailcallopt is intended to provide a guaranteed tail call optimization. Fastisel doesn't know
    // how to do that. (GuaranteedTailCallOpt is off)
    if cc == CallingConv.Tail || cc == CallingConv.SwiftTail return false;
    // Let SDISel handle vararg functions.
    if (ir.types[glob(f).value_type].flags & TYF_VARARG) != 0 return false;
    // Build a list of return value registers.
    ret_regs: [4] u32; nret := 0;
    if nops(i) > 0 {
        ret_attrs := attr_list_ret(glob(f).attrs);
        outs: [..] Isd_Output_Arg; outs.allocator = temp;
        dummy := *fi_cc_dag; dummy.xl = fi.xl;
        sd_get_return_info(dummy, cc, fn_ret_type(f), attr_set_has(ret_attrs, .SExt), attr_set_has(ret_attrs, .ZExt),
                           attr_set_has(ret_attrs, .InReg), attr_set_has(ret_attrs, .NoExt), *outs);
        // Analyze operands of the call, assigning locations to each operand.
        val_locs: [..] CC_Val_Assign; val_locs.allocator = temp;
        ccs: Cc_State;
        cc_state_init(*ccs, cc, false, fi.xl, *val_locs);
        cc_analyze_return(*ccs, outs, .RetCC_X86);
        rv := op(i, 0);
        reg := fi_get_reg_for_value(fi, rv);
        if !reg return false;
        // Only handle a single return value for now.
        if val_locs.count != 1 return false;
        va := val_locs[0];
        // Don't bother handling odd stuff for now.
        if va.loc_info != .Full return false;
        // Only handle register returns for now.
        if va.kind != .REG return false;
        // The calling-convention tables for x87 returns don't tell the whole story.
        if va.reg == X86.FP0 || va.reg == X86.FP1 return false;
        src_reg := reg + va.val_no;
        src_vt := fi_value_type(vtype(rv));
        dst_vt := va.val_vt;
        // Special handling for extended integers.
        if src_vt != dst_vt {
            if src_vt != .i1 && src_vt != .i8 && src_vt != .i16 return false;
            zext := (outs[0].flags.bits & ARGF_ZEXT) != 0;
            sext := (outs[0].flags.bits & ARGF_SEXT) != 0;
            if !zext && !sext return false;
            if src_vt == .i1 {
                if sext return false;
                src_reg = fi_fast_emit_zext_from_i1(fi, .i8, src_reg);
                src_vt = .i8;
            }
            if src_vt != dst_vt {
                src_reg = fi_fast_emit_r(fi, src_vt, dst_vt, ifx zext then cast(u32) ISD.ZERO_EXTEND else cast(u32) ISD.SIGN_EXTEND, src_reg);
            }
        }
        // Make the copy.
        dst_reg := va.reg;
        // Avoid a cross-class copy. This is very unlikely.
        if !x86_rc_contains(mri_reg_class(src_reg), dst_reg) return false;
        fi_build_copy(fi, dst_reg, src_reg);
        // Add register to return instruction.
        ret_regs[nret] = va.reg; nret += 1;
    }
    // All x86 ABIs require that for returning structs by value we copy the sret argument into %rax/%eax
    // (depending on ABI) for the return.
    if fi_fn_has_struct_ret_attr(f) && cc != CallingConv.Swift && cc != CallingConv.SwiftTail {
        reg := xl_mf_sret_return_reg();
        assert(reg != 0, "SRetReturnReg should have been set in LowerFormalArguments()!");
        fi_build_copy(fi, X86.RAX, reg);
        ret_regs[nret] = X86.RAX; nret += 1;
    }
    // Now emit the RET.
    r: Mi;
    if bytes_to_pop { r = fi_build(fi, X86.RETI64); mi_add_imm(r, bytes_to_pop); }
    else r = fi_build(fi, X86.RET64);
    for k: 0..nret - 1 mi_add_reg(r, ret_regs[k], MO_IMPLICIT);
    return true;
}

// Function::hasStructRetAttr: the first or the second parameter is sret
fi_fn_has_struct_ret_attr :: (f: Value_Id) -> bool {
    n := glob(f).nargs;
    if n > 0 && attr_set_has(attr_list_param(glob(f).attrs, 0), .StructRet) return true;
    if n > 1 && attr_set_has(attr_list_param(glob(f).attrs, 1), .StructRet) return true;
    return false;
}

// fastLowerArguments
fi_x86_fast_lower_arguments :: (fi: *Fast_Isel) -> bool {
    if !fi.fli.can_lower_return return false;
    f := fi.fli.fn;
    if (ir.types[glob(f).value_type].flags & TYF_VARARG) != 0 return false;
    cc := glob(f).cc;
    if cc != CallingConv.C return false;
    if st_isTargetWin64(fi.xl) return false;   // isCallingConvWin64(C)
    if !st_is64Bit(fi.xl) return false;
    if xs_has(fi.xl, X86FLD_UseSoftFloat) return false;
    // Only handle simple cases. i.e. Up to 6 i32/i64 scalar arguments.
    gpr_cnt := 0; fpr_cnt := 0;
    nargs := cast(s64) glob(f).nargs;
    for a: 0..nargs - 1 {
        attrs := attr_list_param(glob(f).attrs, cast(u32) a);
        if attr_set_has(attrs, .ByVal) || attr_set_has(attrs, .InReg) || attr_set_has(attrs, .StructRet) ||
           attr_set_has(attrs, .SwiftSelf) || attr_set_has(attrs, .SwiftAsync) || attr_set_has(attrs, .SwiftError) ||
           attr_set_has(attrs, .Nest) return false;
        t := vtype(fn_arg(f, cast(u32) a));
        k := type_kind(t);
        if k == .STRUCT || k == .ARRAY || k == .VECTOR return false;
        vt := fi_value_type(t);
        if vt == {
          case .i32; #through; case .i64; gpr_cnt += 1;
          case .f32; #through; case .f64;
            if !st_hasSSE1(fi.xl) return false;
            fpr_cnt += 1;
          case; return false;
        }
        if gpr_cnt > 6 return false;
        if fpr_cnt > 8 return false;
    }
    GPR32 :: u32.[X86.EDI, X86.ESI, X86.EDX, X86.ECX, X86.R8D, X86.R9D];
    GPR64 :: u32.[X86.RDI, X86.RSI, X86.RDX, X86.RCX, X86.R8, X86.R9];
    XMM :: u32.[X86.XMM0, X86.XMM1, X86.XMM2, X86.XMM3, X86.XMM4, X86.XMM5, X86.XMM6, X86.XMM7];
    gpr_idx := 0; fpr_idx := 0;
    for a: 0..nargs - 1 {
        arg := fn_arg(f, cast(u32) a);
        vt := fi_value_type(vtype(arg));
        rc := sd_reg_class_for(fi.xl, vt);
        src: u32;
        if vt == {
          case .i32; src = GPR32[gpr_idx]; gpr_idx += 1;
          case .i64; src = GPR64[gpr_idx]; gpr_idx += 1;
          case; src = XMM[fpr_idx]; fpr_idx += 1;
        }
        dst := xl_mf_add_live_in(src, rc);   // MachineFunction::addLiveIn(SrcReg, RC)
        // FIXME: Unfortunately it's necessary to emit a copy from the livein copy. Without this, EmitLiveInCopies
        // may eliminate the livein if its only use is a bitcast (which isn't turned into an instruction).
        result := fi_create_result_reg(fi, rc);
        c := fi_build_def(fi, X86.COPY, result);
        mi_add_reg(c, dst, MO_KILL);
        fi_update_value_map(fi, arg, result);
    }
    return true;
}

// ---------------------------------------------------------------- calls

// FastISel::ArgListEntry / CallLoweringInfo (the fields lowerCallTo and fastLowerCall read)
Fi_Arg :: struct {
    val: Value_Id;
    ty: Type_Id;
    is_sext, is_zext, is_inreg, is_sret, is_nest, is_byval, is_inalloca, is_preallocated: bool;
    is_swift_self, is_swift_async, is_swift_error: bool;
    alignment: u64;
    indirect_type: Type_Id = NONE;
}

// FastISel::lowerCall
fi_lower_call :: (fi: *Fast_Isel, ci: Value_Id) -> bool { return fi_lower_call_to(fi, ci); }

// FastISel::lowerCall / lowerCallTo(CI, SymName, NumArgs) + lowerCallTo(CLI) + X86FastISel::fastLowerCall. With a
// symbol, the first nargs_in operands are the arguments and the call goes to the external symbol.
fi_lower_call_to :: (fi: *Fast_Isel, ci: Value_Id, nargs_in: s64 = -1, symbol := "") -> bool {
    xl := fi.xl;
    fty := inst(ci).ty2;
    ret_ty := vtype(ci);
    args: [..] Fi_Arg; args.allocator = temp;
    callee_fn := call_called_function(ci);
    nargs := ifx nargs_in >= 0 then nargs_in else cast(s64) call_arg_count(ci);
    for a: 0..nargs - 1 {
        v := op(ci, cast(u32) a);
        // Skip empty types
        if !symbol && fi_is_empty_type(vtype(v)) continue;
        e: Fi_Arg;
        e.val = v; e.ty = vtype(v);
        k := cast(u32) a;
        // ArgListEntry::setAttributes (CallBase::paramHasAttr: the call site's attributes, then the callee's)
        set1 := attr_list_param(inst(ci).attrs, k);
        set2: u32 = 0;
        if callee_fn != NONE set2 = attr_list_param(glob(callee_fn).attrs, k);
        if set1 || set2 {
            pa :: (s1: u32, s2: u32, kind: Attr_Kind) -> *Attr {
                r := attr_set_find(s1, kind);
                if r return r;
                return attr_set_find(s2, kind);
            }
            e.is_sext = pa(set1, set2, .SExt) != null;
            e.is_zext = pa(set1, set2, .ZExt) != null;
            e.is_inreg = pa(set1, set2, .InReg) != null;
            e.is_sret = pa(set1, set2, .StructRet) != null;
            e.is_nest = pa(set1, set2, .Nest) != null;
            e.is_byval = pa(set1, set2, .ByVal) != null;
            e.is_preallocated = pa(set1, set2, .Preallocated) != null;
            e.is_inalloca = pa(set1, set2, .InAlloca) != null;
            e.is_swift_self = pa(set1, set2, .SwiftSelf) != null;
            e.is_swift_async = pa(set1, set2, .SwiftAsync) != null;
            e.is_swift_error = pa(set1, set2, .SwiftError) != null;
            sa := pa(set1, set2, .StackAlignment);
            if sa e.alignment = sa.ival;
            if e.is_byval {
                e.indirect_type = call_param_byval_type(ci, k);
                if !e.alignment { pal := pa(set1, set2, .Alignment); if pal e.alignment = pal.ival; }
            }
        }
        array_add(*args, e);
    }
    // Check if target-independent constraints permit a tail call here. Target-dependent constraints are checked
    // within fastLowerCall.
    tail := (inst(ci).flags >> TAIL_SHIFT) & 3;
    is_tail_call := (tail == 1 || tail == 2) && !symbol;
    if is_tail_call && !sp_is_in_tail_call_position(ci) is_tail_call = false;
    if is_tail_call && tail != 2 && fn_str_attr_bool(inst_fn(ci), "disable-tail-calls") is_tail_call = false;
    cc := inst(ci).cc;
    is_var_arg := (ir.types[fty].flags & TYF_VARARG) != 0;
    ret_sext := call_has_ret_attr(ci, .SExt);
    ret_zext := call_has_ret_attr(ci, .ZExt);
    ret_inreg := call_has_ret_attr(ci, .InReg);

    // ---- lowerCallTo(CLI): Handle the incoming return values from the call.
    ret_vts: [..] MVT; ret_vts.allocator = temp;
    if !fi_compute_value_vts_checked(ret_ty, *ret_vts) return false;
    outs: [..] Isd_Output_Arg; outs.allocator = temp;
    dummy := *fi_cc_dag; dummy.xl = xl;
    sd_get_return_info(dummy, cc, ret_ty, ret_sext, ret_zext, ret_inreg, false, *outs);
    // FIXME: sret demotion isn't supported yet - bail out.
    if !xl_can_lower_return(dummy, cc, is_var_arg, outs) return false;
    ins: [..] Isd_Input_Arg; ins.allocator = temp;
    for vt: ret_vts {
        rvt := sd_register_type(vt);
        nregs := sd_num_registers(vt);
        for 1..nregs {
            in: Isd_Input_Arg;
            if ret_sext in.flags.bits |= ARGF_SEXT;
            if ret_zext in.flags.bits |= ARGF_ZEXT;
            if ret_inreg in.flags.bits |= ARGF_INREG;
            in.vt = rvt; in.arg_vt = vt; in.orig_ty = ret_ty; in.used = has_uses(ci);
            array_add(*ins, in);
        }
    }
    // Handle all of the outgoing arguments.
    out_vals: [..] Value_Id; out_vals.allocator = temp;
    out_flags: [..] Isd_Arg_Flags; out_flags.allocator = temp;
    for *arg: args {
        final_type := arg.ty;
        if arg.is_byval final_type = arg.indirect_type;
        needs_reg_block := sd_needs_consecutive_registers(final_type);
        f: Isd_Arg_Flags;
        if arg.is_zext f.bits |= ARGF_ZEXT;
        if arg.is_sext f.bits |= ARGF_SEXT;
        if arg.is_inreg f.bits |= ARGF_INREG;
        if arg.is_sret f.bits |= ARGF_SRET;
        if arg.is_swift_self f.bits |= ARGF_SWIFT_SELF;
        if arg.is_swift_async f.bits |= ARGF_SWIFT_ASYNC;
        if arg.is_swift_error f.bits |= ARGF_SWIFT_ERROR;
        if arg.is_byval f.bits |= ARGF_BYVAL;
        if arg.is_inalloca { f.bits |= ARGF_INALLOCA | ARGF_BYVAL; }
        if arg.is_preallocated { f.bits |= ARGF_PREALLOCATED | ARGF_BYVAL; }
        mem_align := arg.alignment;
        if arg.is_byval || arg.is_inalloca || arg.is_preallocated {
            frame_size := dl_type_alloc_size(arg.indirect_type);
            // For ByVal, alignment should come from FE. BE will guess if this info is not there.
            if !mem_align mem_align = max(dl_abi_align(arg.indirect_type), 8);   // X86 getByValTypeAlignment (64-bit)
            f.byval_size = cast(u32) frame_size;
        } else if !mem_align {
            mem_align = dl_abi_align(arg.ty);
        }
        isd_arg_flags_set_mem_align(*f, cast(s64) mem_align);
        if arg.is_nest f.bits |= ARGF_NEST;
        if needs_reg_block f.bits |= ARGF_IN_CONSECUTIVE_REGS;
        isd_arg_flags_set_orig_align(*f, cast(s64) dl_abi_align(arg.ty));
        array_add(*out_vals, arg.val);
        array_add(*out_flags, f);
    }

    // ---- X86FastISel::fastLowerCall
    // If the return type is illegal, check if the ABI requires a type conversion that FastISel cannot handle.
    ret_tys: [..] Type_Id; ret_tys.allocator = temp;
    fi_compute_value_types(ret_ty, *ret_tys);
    for rt: ret_tys {
        ok, rvt := fi_x86_is_type_legal(fi, rt);
        if !ok {
            if rvt == .Other return false;   // Unknown type, let DAG ISel handle it.
            abi_vt := xl_get_register_type_for_calling_conv(dummy, cc, rvt);
            reg_vt := sd_register_type(rvt);
            if abi_vt != reg_vt return false;
        }
    }
    // Call / invoke instructions with NoCfCheck attribute require special handling.
    if call_has_fn_attr(ci, .NoCfCheck) return false;
    // Functions with no_caller_saved_registers / no_callee_saved_registers need special handling.
    if call_has_fn_attr_str(ci, "no_caller_saved_registers") return false;
    if call_has_fn_attr_str(ci, "no_callee_saved_registers") return false;
    // (Indirect calls with a kcfi bundle: bundles never reach here)
    // Functions using thunks for indirect calls need to use SDISel.
    if xs_has(xl, X86FLD_UseRetpolineIndirectCalls) || xs_has(xl, X86FLD_UseLVIControlFlowIntegrity) return false;
    // Handle only C and fastcc calling conventions for now.
    if cc != CallingConv.C && cc != CallingConv.Fast && cc != CallingConv.Tail && cc != CallingConv.Swift &&
       cc != CallingConv.SwiftTail && cc != CallingConv.X86_FastCall && cc != CallingConv.X86_StdCall &&
       cc != CallingConv.X86_ThisCall && cc != CallingConv.Win64 && cc != CallingConv.X86_64_SysV &&
       cc != CallingConv.CFGuard_Check return false;
    // Allow SelectionDAG isel to handle tail calls.
    if is_tail_call return false;
    // fastcc with -tailcallopt is intended to provide a guaranteed tail call optimization.
    if cc == CallingConv.Tail || cc == CallingConv.SwiftTail return false;
    is_win64 := st_isTargetWin64(xl);
    // Don't know how to handle Win64 varargs yet.
    if is_var_arg && is_win64 return false;
    // Don't know about inalloca yet.
    for args if it.is_inalloca return false;
    for out_flags if (it.bits & ARGF_SWIFT_ERROR) || (it.bits & ARGF_PREALLOCATED) return false;
    // Can't handle import call optimization.
    if fi.pp.module_flag_import_call_optimization return false;

    out_vts: [..] MVT; out_vts.allocator = temp;
    arg_tys: [..] Type_Id; arg_tys.allocator = temp;
    arg_regs: [..] Mreg; arg_regs.allocator = temp;
    // If this is a constant i1/i8/i16 argument, promote to i32 to avoid an extra instruction.
    for k: 0..out_vals.count - 1 {
        val := out_vals[k];
        f := out_flags[k];
        if vkind(val) == .C_INT {
            bw := type_bits(vtype(val));
            if bw < 32 {
                x := const_int_zext(val);
                if f.bits & ARGF_SEXT {
                    if bw > 0 && (x >> (bw - 1)) & 1 x |= ~((cast(u64) 1 << bw) - 1);
                }
                val = const_int(ir.t_i32, x & 0xFFFF_FFFF);
                out_vals[k] = val;
            }
        }
        // Passing bools around ends up doing a trunc to i1 and passing it. Codegen this as an argument + "and 1".
        vt: MVT;
        result: Mreg;
        if vkind(val) == .INST && inst_op(val) == .TRUNC && type_kind(vtype(val)) == .INT && type_bits(vtype(val)) == 1 &&
           inst_block(val) == inst_block(ci) && has_one_use(val) {
            prev := op(val, 0);
            result = fi_get_reg_for_value(fi, prev);
            if !result return false;
            ok: bool;
            ok, vt = fi_x86_is_type_legal(fi, vtype(prev));
            if !ok return false;
            result = fi_fast_emit_ri(fi, vt, vt, ISD.AND, result, 1);
        } else {
            ok: bool;
            ok, vt = fi_x86_is_type_legal(fi, vtype(val));
            if !ok || (mvt_is_vector(vt) && mvt_vector_element_type(vt) == .i1) return false;
            result = fi_get_reg_for_value(fi, val);
        }
        if !result return false;
        array_add(*arg_regs, result);
        array_add(*out_vts, vt);
        array_add(*arg_tys, vtype(val));
    }
    // Analyze operands of the call, assigning locations to each operand.
    arg_locs: [..] CC_Val_Assign; arg_locs.allocator = temp;
    ccs: Cc_State;
    cc_state_init(*ccs, cc, is_var_arg, xl, *arg_locs);
    if is_win64 cc_allocate_stack(*ccs, 32, 8);
    for k: 0..out_vts.count - 1 {
        if xl_cc_assign(.CC_X86, cast(u32) k, out_vts[k], out_vts[k], .Full, out_flags[k], arg_tys[k], *ccs)
            fatal(tprint("call operand #% has unhandled type %", k, out_vts[k]));
    }
    xl_mfi_ensure_max_alignment(cast(u8) xl_log2(ccs.max_align));
    // Get a count of how many bytes are to be pushed on the stack.
    num_bytes := cc_get_aligned_call_frame_size(*ccs);
    // Issue CALLSEQ_START
    d := fi_build(fi, X86.ADJCALLSTACKDOWN64);
    mi_add_imm(d, num_bytes); mi_add_imm(d, 0); mi_add_imm(d, 0);
    out_regs: [..] Mreg; out_regs.allocator = temp;
    // Walk the register/memloc assignments, inserting copies/loads.
    for va: arg_locs {
        arg_val := out_vals[va.val_no];
        arg_vt := out_vts[va.val_no];
        if arg_vt == .x86mmx return false;
        arg_reg := arg_regs[va.val_no];
        // Promote the value if needed.
        if va.loc_info == {
          case .Full;
          case .SExt;
            if arg_vt == .i1 return false;
            arg_reg = fi_fast_emit_r(fi, arg_vt, va.loc_vt, ISD.SIGN_EXTEND, arg_reg);
            assert(arg_reg != 0, "Failed to emit a sext!");
            arg_vt = va.loc_vt;
          case .ZExt;
            // Handle zero-extension from i1 to i8, which is common.
            if arg_vt == .i1 {
                arg_reg = fi_fast_emit_zext_from_i1(fi, .i8, arg_reg);
                arg_vt = .i8;
                if !arg_reg return false;
            }
            arg_reg = fi_fast_emit_r(fi, arg_vt, va.loc_vt, ISD.ZERO_EXTEND, arg_reg);
            assert(arg_reg != 0, "Failed to emit a zext!");
            arg_vt = va.loc_vt;
          case .AExt;
            r := fi_fast_emit_r(fi, arg_vt, va.loc_vt, ISD.ANY_EXTEND, arg_reg);
            if !r r = fi_fast_emit_r(fi, arg_vt, va.loc_vt, ISD.ZERO_EXTEND, arg_reg);
            if !r r = fi_fast_emit_r(fi, arg_vt, va.loc_vt, ISD.SIGN_EXTEND, arg_reg);
            assert(r != 0, "Failed to emit a aext!");
            arg_reg = r;
            arg_vt = va.loc_vt;
          case .BCvt;
            arg_reg = fi_fast_emit_r(fi, arg_vt, va.loc_vt, ISD.BITCAST, arg_reg);
            assert(arg_reg != 0, "Failed to emit a bitcast!");
            arg_vt = va.loc_vt;
          case;
            return false;   // VExt / Indirect (and the unexpected ones)
        }
        if va.kind == .REG {
            fi_build_copy(fi, va.reg, arg_reg);
            array_add(*out_regs, va.reg);
        } else {
            // Don't emit stores for undef values.
            if vkind(arg_val) == .C_UNDEF || vkind(arg_val) == .C_POISON continue;
            am: Fi_Addr;
            am.base_reg = X86.RSP;
            am.disp = cast(s32) va.offset;
            f := out_flags[va.val_no];
            mm: Mach_Mem_Operand;
            mm.flags = MMO_STORE; mm.ptr_kind = .STACK; mm.offset = va.offset;
            mm.mem_ty = llt_scalar(cast(u32) ((mvt_size_in_bits(arg_vt) + 7) / 8) * 8);
            mm.base_align_log2 = log2_of_align(dl_abi_align(vtype(arg_val)));
            if f.bits & ARGF_BYVAL {
                src_am: Fi_Addr;
                src_am.base_reg = arg_reg;
                if !fi_x86_try_emit_small_memcpy(fi, am, src_am, cast(u64) f.byval_size) return false;
            } else if vkind(arg_val) == .C_INT || vkind(arg_val) == .C_NULL {
                // If this is a really simple value, emit this with the Value* version of X86FastEmitStore.
                if !fi_x86_emit_store(fi, arg_vt, arg_val, *am, *mm, false) return false;
            } else {
                if !fi_x86_emit_store_reg(fi, arg_vt, arg_reg, *am, *mm, false) return false;
            }
        }
    }
    // (ELF / PIC GOT in EBX: 32-bit only)
    if st_is64Bit(xl) && is_var_arg && !is_win64 {
        // %al is used as hidden argument to specify the number of SSE registers used.
        XMM :: u16.[X86.XMM0, X86.XMM1, X86.XMM2, X86.XMM3, X86.XMM4, X86.XMM5, X86.XMM6, X86.XMM7];
        num_xmm := cc_get_first_unallocated(*ccs, XMM);
        m := fi_build_def(fi, X86.MOV8ri, X86.AL);
        mi_add_imm(m, num_xmm);
    }
    // Materialize callee address in a register.
    callee_am: Fi_Addr;
    if !fi_x86_select_call_address(fi, callee_operand(ci), *callee_am) return false;
    callee_op: Mreg = 0;
    gv: Value_Id = NONE;
    if callee_am.gv != NONE gv = callee_am.gv;
    else if callee_am.base_reg callee_op = callee_am.base_reg;
    else return false;
    // Issue the call.
    call: Mi;
    if callee_op {
        // Register-indirect call.
        call = fi_build(fi, X86.CALL64r);
        mi_add_reg(call, callee_op);
    } else {
        // Direct call. See if we need any target-specific flags on the GV operand.
        op_flags := xl_classify_global_function_reference(xl, xl_reloc_model, gv);
        // This will be a direct call, or an indirect call through memory for NonLazyBind calls or dllimport calls.
        need_load := op_flags == X86II_MO_DLLIMPORT || op_flags == X86II_MO_GOTPCREL || op_flags == X86II_MO_GOTPCREL_NORELAX || op_flags == X86II_MO_COFFSTUB;
        call = fi_build(fi, ifx need_load then cast(u32) X86.CALL64m else cast(u32) X86.CALL64pcrel32);
        if need_load { mi_add_reg(call, X86.RIP); mi_add_imm(call, 1); mi_add_reg(call, 0); }
        if symbol mi_add_es(call, symbol, 0, op_flags);
        else mi_add_global(call, gv, 0, op_flags);
        if need_load mi_add_reg(call, 0);
    }
    // Add a register mask operand representing the call-preserved registers.
    mi_add_regmask(call, mf_add_reg_mask(xl_call_preserved_mask(xl, cc)));
    if st_is64Bit(xl) && is_var_arg && !is_win64 mi_add_reg(call, X86.AL, MO_IMPLICIT);
    // Add implicit physical register uses to the call.
    for out_regs mi_add_reg(call, it, MO_IMPLICIT);
    // Issue CALLSEQ_END
    pop_bytes := ifx xl_is_callee_pop(cc, st_is64Bit(xl), is_var_arg) then num_bytes else 0;
    u := fi_build(fi, X86.ADJCALLSTACKUP64);
    mi_add_imm(u, num_bytes); mi_add_imm(u, pop_bytes);
    // Now handle call return values.
    rv_locs: [..] CC_Val_Assign; rv_locs.allocator = temp;
    rcs: Cc_State;
    cc_state_init(*rcs, cc, is_var_arg, xl, *rv_locs);
    cc_analyze_call_result(*rcs, ins, .RetCC_X86);
    // Copy all of the result registers out of their specified physreg.
    result_reg := fli_create_regs(fi.fli, ret_ty);
    in_regs: [..] Mreg; in_regs.allocator = temp;
    for va, k: rv_locs {
        copy_vt := va.val_vt;
        copy_reg := result_reg + cast(u32) k;
        src_reg := va.reg;
        // If this is x86-64, and we disabled SSE, we can't return FP values
        if (copy_vt == .f32 || copy_vt == .f64) && !st_hasSSE1(xl) fatal("SSE register return with SSE disabled");
        // If we prefer to use the value in xmm registers, copy it out as f80 and use a truncate to move it from fp
        // stack reg to xmm reg.
        if (src_reg == X86.FP0 || src_reg == X86.FP1) && xl_is_scalar_fp_in_sse_reg(xl, va.val_vt)
            fatal("unsupported: FastISel x87 return of an SSE-class value");
        fi_build_copy(fi, copy_reg, src_reg);
        array_add(*in_regs, va.reg);
    }
    // Set all unused physreg defs as dead.
    isel_set_phys_regs_dead_except(call, in_regs);
    if rv_locs.count fi_update_value_map(fi, ci, result_reg, cast(u32) rv_locs.count);
    return true;
}

// Type::isEmptyTy
fi_is_empty_type :: (t: Type_Id) -> bool {
    k := type_kind(t);
    if k == .STRUCT {
        row := *ir.types[t];
        for f: 0..cast(s64) row.nsub - 1 if !fi_is_empty_type(ir.type_list[row.sub + cast(u32) f]) return false;
        return true;
    }
    if k == .ARRAY return ir.types[t].a == 0 || fi_is_empty_type(ir.type_list[ir.types[t].sub]);
    return false;
}

// ComputeValueVTs for a call's return type, without failing loudly on types the SelectionDAG can't express
fi_compute_value_vts_checked :: (t: Type_Id, out: *[..] MVT) -> bool {
    tys: [..] Type_Id; tys.allocator = temp;
    fi_compute_value_types(t, *tys);
    for tys {
        k := type_kind(it);
        if k == .SVECTOR return false;
        if k == .VECTOR && fi_value_type(it) == .Other return false;
        if k == .TOKEN || k == .VOID || k == .LABEL || k == .METADATA return false;
    }
    sd_compute_value_vts(t, out);
    return true;
}

// ComputeValueTypes: the leaf types of an aggregate
fi_compute_value_types :: (t: Type_Id, out: *[..] Type_Id) {
    k := type_kind(t);
    if k == .VOID return;
    if k == .STRUCT {
        row := *ir.types[t];
        for f: 0..cast(s64) row.nsub - 1 fi_compute_value_types(ir.type_list[row.sub + cast(u32) f], out);
        return;
    }
    if k == .ARRAY {
        elt := ir.type_list[ir.types[t].sub];
        for 1..ir.types[t].a fi_compute_value_types(elt, out);
        return;
    }
    array_add(out, t);
}

// X86SelectCallAddress
fi_x86_select_call_address :: (fi: *Fast_Isel, v: Value_Id, am: *Fi_Addr) -> bool {
    k := vkind(v);
    opcode := Opcode.USEROP1;
    in_mbb := true;
    if k == .INST {
        opcode = inst_op(v);
        in_mbb = inst_block(v) == mbb(fi.mbb).ir_block;
    } else if k == .C_EXPR {
        opcode = cexpr(v).op;
    }
    if opcode == {
      case .BITCAST;
        // Look past bitcasts if its operand is in the same BB.
        if in_mbb return fi_x86_select_call_address(fi, op(v, 0), am);
      case .INTTOPTR;
        if in_mbb && fi_value_type(vtype(op(v, 0))) == .i64 return fi_x86_select_call_address(fi, op(v, 0), am);
      case .PTRTOINT;
        if in_mbb && fi_value_type(vtype(v)) == .i64 return fi_x86_select_call_address(fi, op(v, 0), am);
    }
    // Handle constant address.
    if is_global_value(k) {
        // RIP-relative addresses can't have additional register operands.
        if fi_x86_is_pic_style_rip_rel(fi) && (am.base_reg != 0 || am.index_reg != 0) return false;
        // Can't handle TLS.
        if k == .GLOBAL_VAR && sd_global_is_tls(v) return false;
        // Okay, we've committed to selecting this global. Set up the basic address.
        am.gv = v;
        // Return a direct reference to the global. Fastisel can handle calls to functions that require loads,
        // such as dllimport and nonlazybind functions.
        if fi_x86_is_pic_style_rip_rel(fi) am.base_reg = X86.RIP;
        else am.gv_flags = xl_classify_local_reference(fi.xl, xl_reloc_model, NONE);
        return true;
    }
    // If all else fails, try to materialize the value in a register.
    if am.gv == NONE || !fi_x86_is_pic_style_rip_rel(fi) {
        if am.base_reg == 0 {
            am.base_reg = fi_get_reg_for_value(fi, v);
            return am.base_reg != 0;
        }
        if am.index_reg == 0 {
            am.index_reg = fi_get_reg_for_value(fi, v);
            return am.index_reg != 0;
        }
    }
    return false;
}

// IsMemcpySmall / TryEmitSmallMemcpy
fi_x86_is_memcpy_small :: (len: u64) -> bool { return len <= 32; }
fi_x86_try_emit_small_memcpy :: (fi: *Fast_Isel, dest_in: Fi_Addr, src_in: Fi_Addr, len_in: u64) -> bool {
    // Make sure we don't bloat code by inlining very large memcpy's.
    if !fi_x86_is_memcpy_small(len_in) return false;
    dest := dest_in; src := src_in; len := len_in;
    // We don't care about alignment here since we just emit integer accesses.
    while len {
        vt: MVT;
        if len >= 8 vt = .i64;
        else if len >= 4 vt = .i32;
        else if len >= 2 vt = .i16;
        else vt = .i8;
        ok, reg := fi_x86_emit_load(fi, vt, *src, null);
        ok2 := fi_x86_emit_store_reg(fi, vt, reg, *dest, null, false);
        assert(ok && ok2, "Failed to emit load or store??");
        size := mvt_size_in_bits(vt) / 8;
        len -= size;
        dest.disp += cast(s32) size;
        src.disp += cast(s32) size;
    }
    return true;
}

// ---------------------------------------------------------------- intrinsics

FI_IID_FRAMEADDRESS :: #run iid_by_name("llvm.frameaddress");
FI_IID_MEMCPY :: #run iid_by_name("llvm.memcpy");
FI_IID_MEMSET :: #run iid_by_name("llvm.memset");
FI_IID_SQRT :: #run iid_by_name("llvm.sqrt");

// fastLowerIntrinsicCall (frameaddress, memcpy, memset, trap, sqrt, the overflow intrinsics; the rest fall back:
// stackprotector, dbg_declare, the SSE cvtt and crc32 intrinsics are not ported)
fi_x86_lower_intrinsic_call :: (fi: *Fast_Isel, ii: Value_Id, iid: Intrinsic_Id) -> bool {
    xl := fi.xl;
    if iid == FI_IID_FRAMEADDRESS {
        ok, vt := fi_x86_is_type_legal(fi, vtype(ii));
        if !ok return false;
        if vt != .i64 return false;
        // This needs to be set before we call getPtrSizedFrameRegister, otherwise we get the wrong frame register.
        mfn.frame.frame_address_taken = true;
        // Always make a copy of the frame register to a vreg first, so that we never directly reference the frame
        // register (the TwoAddressInstructionPass doesn't like that).
        src := fi_create_result_reg(fi, X86.GR64RegClassID);
        fi_build_copy(fi, src, X86.RBP);
        // Now recursively load from the frame address.
        depth := const_int_zext(op(ii, 0));
        while depth > 0 {
            depth -= 1;
            dst := fi_create_result_reg(fi, X86.GR64RegClassID);
            m := fi_build_def(fi, X86.MOV64rm, dst);
            // addDirectMem: base, scale 1, no index, disp 0, no segment
            mi_add_reg(m, src); mi_add_imm(m, 1); mi_add_reg(m, 0); mi_add_imm(m, 0); mi_add_reg(m, 0);
            src = dst;
        }
        fi_update_value_map(fi, ii, src);
        return true;
    }
    if iid == FI_IID_MEMCPY {
        // Don't handle volatile or variable length memcpys.
        if fi_mem_intrinsic_is_volatile(ii) return false;
        len_v := op(ii, 2);
        if vkind(len_v) == .C_INT {
            // Small memcpy's are common enough that we want to do them without a call if possible.
            len := const_int_zext(len_v);
            if fi_x86_is_memcpy_small(len) {
                dest_am, src_am: Fi_Addr;
                if !fi_x86_select_address(fi, op(ii, 0), *dest_am) || !fi_x86_select_address(fi, op(ii, 1), *src_am) return false;
                fi_x86_try_emit_small_memcpy(fi, dest_am, src_am, len);
                return true;
            }
        }
        if type_kind(vtype(len_v)) != .INT || type_bits(vtype(len_v)) != 64 return false;
        if type_addrspace(vtype(op(ii, 0))) > 255 || type_addrspace(vtype(op(ii, 1))) > 255 return false;
        return fi_lower_call_to(fi, ii, call_arg_count(ii) - 1, "memcpy");
    }
    if iid == FI_IID_MEMSET {
        if fi_mem_intrinsic_is_volatile(ii) return false;
        len_v := op(ii, 2);
        if type_kind(vtype(len_v)) != .INT || type_bits(vtype(len_v)) != 64 return false;
        if type_addrspace(vtype(op(ii, 0))) > 255 return false;
        return fi_lower_call_to(fi, ii, call_arg_count(ii) - 1, "memset");
    }
    if iid == FI_IID_TRAP {
        fi_build(fi, X86.TRAP);
        return true;
    }
    if iid == FI_IID_SQRT {
        if !st_hasSSE1(xl) return false;
        ok, vt := fi_x86_is_type_legal(fi, vtype(ii));
        if !ok return false;
        avx_level := ifx st_hasAVX512(xl) then 2 else ifx st_hasAVX(xl) then 1 else 0;
        opc: u32;
        if vt == .f32 opc = u32.[X86.SQRTSSr, X86.VSQRTSSr, X86.VSQRTSSZr][avx_level];
        else if vt == .f64 opc = u32.[X86.SQRTSDr, X86.VSQRTSDr, X86.VSQRTSDZr][avx_level];
        else return false;
        src := fi_get_reg_for_value(fi, op(ii, 0));
        if !src return false;
        rc := sd_reg_class_for(xl, vt);
        implicit_def: Mreg = 0;
        if avx_level > 0 {
            implicit_def = fi_create_result_reg(fi, rc);
            fi_build_def(fi, X86.IMPLICIT_DEF, implicit_def);
        }
        result := fi_create_result_reg(fi, rc);
        m := fi_build_def(fi, opc, result);
        if implicit_def mi_add_reg(m, implicit_def);
        mi_add_reg(m, src);
        fi_update_value_map(fi, ii, result);
        return true;
    }
    if iid == FI_IID_SADD_O || iid == FI_IID_UADD_O || iid == FI_IID_SSUB_O || iid == FI_IID_USUB_O || iid == FI_IID_SMUL_O || iid == FI_IID_UMUL_O {
        // This implements the basic lowering of the xalu with overflow intrinsics into add/sub/mul followed by
        // either seto or setb.
        ret_ty := ir.type_list[ir.types[vtype(ii)].sub];
        ok, vt := fi_x86_is_type_legal(fi, ret_ty);
        if !ok return false;
        if vt != .i8 && vt != .i16 && vt != .i32 && vt != .i64 return false;
        lhs := op(ii, 0); rhs := op(ii, 1);
        // Canonicalize immediate to the RHS.
        commutative := iid == FI_IID_SADD_O || iid == FI_IID_UADD_O || iid == FI_IID_SMUL_O || iid == FI_IID_UMUL_O;
        if vkind(lhs) == .C_INT && vkind(rhs) != .C_INT && commutative { t := lhs; lhs = rhs; rhs = t; }
        base_opc, cond_code: u32;
        if iid == FI_IID_SADD_O { base_opc = ISD.ADD; cond_code = X86.COND_O; }
        else if iid == FI_IID_UADD_O { base_opc = ISD.ADD; cond_code = X86.COND_B; }
        else if iid == FI_IID_SSUB_O { base_opc = ISD.SUB; cond_code = X86.COND_O; }
        else if iid == FI_IID_USUB_O { base_opc = ISD.SUB; cond_code = X86.COND_B; }
        else if iid == FI_IID_SMUL_O { base_opc = X86ISD.SMUL; cond_code = X86.COND_O; }
        else { base_opc = X86ISD.UMUL; cond_code = X86.COND_O; }
        lhs_reg := fi_get_reg_for_value(fi, lhs);
        if !lhs_reg return false;
        vi := ifx vt == .i8 then 0 else ifx vt == .i16 then 1 else ifx vt == .i32 then 2 else 3;
        result: Mreg = 0;
        // Check if we have an immediate version.
        if vkind(rhs) == .C_INT {
            if const_int_zext(rhs) == 1 && fi_const_is_one(rhs) && (base_opc == ISD.ADD || base_opc == ISD.SUB) && cond_code == X86.COND_O {
                // We can use INC/DEC.
                result = fi_create_result_reg(fi, sd_reg_class_for(xl, vt));
                is_dec := base_opc == ISD.SUB;
                opc := ifx is_dec then u32.[X86.DEC8r, X86.DEC16r, X86.DEC32r, X86.DEC64r][vi] else u32.[X86.INC8r, X86.INC16r, X86.INC32r, X86.INC64r][vi];
                m := fi_build_def(fi, opc, result); mi_add_reg(m, lhs_reg);
            } else {
                result = fi_fast_emit_ri(fi, vt, vt, base_opc, lhs_reg, const_int_zext(rhs));
            }
        }
        rhs_reg: Mreg = 0;
        if !result {
            rhs_reg = fi_get_reg_for_value(fi, rhs);
            if !rhs_reg return false;
            result = fi_fast_emit_rr(fi, vt, vt, base_opc, lhs_reg, rhs_reg);
        }
        // FastISel doesn't have a pattern for all X86::MUL*r and X86::IMUL*r. Emit it manually.
        if base_opc == X86ISD.UMUL && !result {
            regs := u32.[X86.AL, X86.AX, X86.EAX, X86.RAX];
            fi_build_copy(fi, regs[vi], lhs_reg);
            result = fi_emit_inst_r(fi, u32.[X86.MUL8r, X86.MUL16r, X86.MUL32r, X86.MUL64r][vi], sd_reg_class_for(xl, vt), rhs_reg);
        } else if base_opc == X86ISD.SMUL && !result {
            if vt == .i8 {
                fi_build_copy(fi, X86.AL, lhs_reg);
                result = fi_emit_inst_r(fi, X86.IMUL8r, sd_reg_class_for(xl, vt), rhs_reg);
            } else {
                result = fi_emit_inst_rr(fi, u32.[X86.IMUL8r, X86.IMUL16rr, X86.IMUL32rr, X86.IMUL64rr][vi], sd_reg_class_for(xl, vt), lhs_reg, rhs_reg);
            }
        }
        if !result return false;
        // Assign to a GPR since the overflow return value is lowered to a SETcc.
        result2 := fi_create_result_reg(fi, X86.GR8RegClassID);
        assert(result + 1 == result2, "Nonconsecutive result registers.");
        s := fi_build_def(fi, fi_x86_setcc_opc(fi), result2); mi_add_imm(s, cond_code);
        fi_update_value_map(fi, ii, result, 2);
        return true;
    }
    return false;
}

fi_const_is_one :: (v: Value_Id) -> bool {
    bits := type_bits(vtype(v));
    nw := (bits + 63) / 64;
    if ir.words[ir.v_aux[v]] != 1 return false;
    for w: 1..cast(s64) nw - 1 if ir.words[ir.v_aux[v] + cast(u32) w] != 0 return false;
    return true;
}

// MemIntrinsic::isVolatile: the last argument (i1 isvolatile)
fi_mem_intrinsic_is_volatile :: (ii: Value_Id) -> bool {
    v := op(ii, call_arg_count(ii) - 1);
    return vkind(v) == .C_INT && const_int_zext(v) != 0;
}

// tryToFoldLoadIntoMI
fi_x86_try_to_fold_load_into_mi :: (fi: *Fast_Isel, user: Mi, op_no: s64, li: Value_Id) -> bool {
    am: Fi_Addr;
    if !fi_x86_select_address(fi, op(li, 0), *am) return false;
    size := cast(s64) dl_type_alloc_size(vtype(li));
    // AM.getFullAddress(AddrOps)
    mos: [5] Mach_Operand;
    if am.base_is_fi { mos[0].kind = .FRAME_INDEX; mos[0].index = am.base_fi; }
    else { mos[0].kind = .REGISTER; mos[0].reg = am.base_reg; }
    mos[1].kind = .IMMEDIATE; mos[1].imm = am.scale;
    mos[2].kind = .REGISTER; mos[2].reg = am.index_reg;
    if am.gv != NONE { mos[3].kind = .GLOBAL_ADDRESS; mos[3].value = am.gv; mos[3].imm = am.disp; mos[3].target_flags = am.gv_flags; }
    else { mos[3].kind = .IMMEDIATE; mos[3].imm = am.disp; }
    mos[4].kind = .REGISTER; mos[4].reg = 0;
    align := inst(li).align;
    if !align align = dl_abi_align(vtype(li));
    result := fold_memory_operand_impl_op(user, op_no, mos, fi.insert_pt, size, log2_of_align(align), true);
    if result == MI_NONE return false;
    // The index register could be in the wrong register class. Unfortunately, foldMemoryOperandImpl could have
    // commuted the instruction so its not enough to just look at OpNo + the offset to the index reg. We actually
    // need to scan the instruction to find the index reg and see if its the correct reg class.
    for k: 0..mi_num_operands(result) - 1 {
        o := mi_op(result, k);
        if o.kind != .REGISTER || (o.flags & MO_DEF) || o.reg != am.index_reg continue;
        // Found the index reg, now try to rewrite it.
        index_reg := fi_constrain_operand_reg_class(fi, mi(result).opcode, o.reg, k);
        if index_reg == o.reg continue;
        mo_set_reg(mi_op_id(result, k), index_reg);
    }
    mi_add_mem_operand(result, fi_create_mmo_for(fi, li));
    fi_remove_dead_code(fi, user, mi(user).next);
    return true;
}
