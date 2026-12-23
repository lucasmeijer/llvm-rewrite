// FunctionLoweringInfo: port of llvm/lib/CodeGen/SelectionDAG/FunctionLoweringInfo.cpp (set, InitializeRegForValue,
// CreateReg(s), isUsedOutsideOfDefiningBlock) and the value-type part of llvm/lib/CodeGen/Analysis.cpp
// (ComputeValueVTs) / TargetLowering::getValueType, getRegisterType, getNumRegisters for x86-64 scalars.
//
// MachineBasicBlocks are numbered in function order (MF.CreateMachineBasicBlock + push_back); `mbb_of[block row]`.
// Virtual registers and frame objects belong to jai_cg_mir's MachineRegisterInfo / MachineFrameInfo; until those
// exist they are the marked STUB tables below (vreg = 0x8000_0000 | index, as Register::index2VirtReg).

SD_VREG_FLAG :: 0x8000_0000;

Sd_Fli :: struct {
    fn: Value_Id;
    xl: *X86_Lowering;
    value_map: Table(Value_Id, u32);         // ValueMap: Value -> first vreg
    static_alloca_map: Table(Value_Id, s32); // StaticAllocaMap: alloca -> frame index
    mbb_of: Table(Value_Id, u32);            // MBBMap: IR block -> MBB number
    mbb_blocks: [..] Value_Id;               // MBB number -> IR block
    preferred_extend: Table(Value_Id, u32);  // PreferredExtendType (only at -O1+)
    can_lower_return := true;
    demote_register: u32;                    // DemoteRegister: the hidden sret pointer when !can_lower_return
    // PHINodesToUpdate: (PHI, register index within the PHI's registers) gets `reg` as the input from the current MBB
    // (mi = the PHI MachineInstr when the MachineFunction layer is in use, NONE with the stubs)
    phi_nodes_to_update: [..] struct { phi: Value_Id; part: u32; reg: u32; mi: u32 = NONE; };
    mbb: u32;                                // the current MBB
    elided_arg_copy: Table(Value_Id, bool);  // ElidedArgCopyInstrs: argument stores replaced by copy elision
    bpi: *Bpi;                               // BPI: null at -O0 (SelectionDAGISel: UseMBPI && maintainPGOProfile)
    // LiveOutRegInfo (-O1+): what ComputeLiveOutVRegInfo / ComputePHILiveOutRegInfo know about a vreg. A missing
    // entry knows nothing (LLVM's default LiveOutInfo).
    live_out: Table(u32, Sd_Live_Out_Info);
    visited_bbs: Table(Value_Id, bool);      // VisitedBBs
    fast_isel: bool;                         // TM.Options.EnableFastISel (FastISel selects this function: fi_driver.jai)

    // STUB (jai_cg_sdag) until jai_cg_mir: MachineRegisterInfo vreg types and MachineFrameInfo objects
    vreg_vts: [..] MVT;
    frame_objects: [..] struct { size: u64; align: u64; alloca: Value_Id; };
}

// SD_USE_MIR: vregs, frame objects and MBBs live in jai_cg_mir's MachineFunction (`mfn`, mi_core.jai). Flip to
// true once mi_core.jai is on main; until then the marked STUB tables in Sd_Fli are used.
SD_USE_MIR :: true;

// X86TargetLowering::getRegClassFor (the addRegisterClass calls of the X86TargetLowering constructor, scalars)
sd_reg_class_for :: (xl: *X86_Lowering, vt: MVT) -> u32 {
    avx512 := xl != null && st_hasAVX512(xl);
    if vt == {
        case .i8; return X86.GR8RegClassID;
        case .i16; return X86.GR16RegClassID;
        case .i32; return X86.GR32RegClassID;
        case .i64; return X86.GR64RegClassID;
        case .f16; return ifx avx512 then cast(u32) X86.FR16XRegClassID else X86.FR16RegClassID;
        case .f32; return ifx avx512 then cast(u32) X86.FR32XRegClassID else X86.FR32RegClassID;
        case .f64; return ifx avx512 then cast(u32) X86.FR64XRegClassID else X86.FR64RegClassID;
        case .f80; return X86.RFP80RegClassID;
        case .f128; return ifx avx512 then cast(u32) X86.VR128XRegClassID else X86.VR128RegClassID;
        case .v16i8; #through; case .v8i16; #through; case .v4i32; #through; case .v2i64; #through;
        case .v4f32; #through; case .v2f64;
            return ifx avx512 then cast(u32) X86.VR128XRegClassID else X86.VR128RegClassID;
        case .v32i8; #through; case .v16i16; #through; case .v8i32; #through; case .v4i64; #through;
        case .v8f32; #through; case .v4f64;
            if st_hasAVX(xl) return ifx avx512 then cast(u32) X86.VR256XRegClassID else X86.VR256RegClassID;
    }
    fatal("unsupported: no register class for % (getRegClassFor)", mvt_name(vt));
    return 0;
}

#if SD_USE_MIR {
fli_create_vreg :: (fli: *Sd_Fli, vt: MVT) -> u32 { return mri_create_vreg(sd_reg_class_for(fli.xl, vt)); }
fli_create_stack_object :: (fli: *Sd_Fli, size: u64, align: u64, alloca: Value_Id) -> s32 {
    return mfi_create_stack_object(cast(s64) size, sd_log2(align), false, alloca);
}
// MF.CreateMachineBasicBlock(&BB) + MF->push_back(MBB)
fli_create_mbb :: (fli: *Sd_Fli, b: Value_Id) -> u32 { m := mbb_create(b); mf_push_block(m); return m; }
fli_build_phi :: (fli: *Sd_Fli, m: u32, reg: u32) {
    phi := mi_build(m, MI_NONE, X86.PHI);
    mi_add_reg(phi, reg, MO_DEF);
}
fli_first_instr :: (fli: *Sd_Fli, m: u32) -> u32 { return mbb(m).first; }
// a fresh MachineFunction for the -jai-dump-sdag driver (the llc codegen loop does this itself)
sd_debug_mf_reset :: (f: Value_Id, n: s32) { mf_reset(f, vname(f), n); }
// MF->CreateMachineBasicBlock(BB) + MF->insert(BBI, MBB) (before = SD_NULL_NODE: at the end)
fli_insert_new_mbb :: (fli: *Sd_Fli, ir_block: Value_Id, before: u32) -> u32 {
    m := mbb_create(ir_block);
    mf_insert_block(ifx before == SD_NULL_NODE then MI_NONE else before, m);
    return m;
}
// MBB->getBasicBlock()
fli_mbb_ir_block :: (fli: *Sd_Fli, m: u32) -> Value_Id { return mbb(m).ir_block; }
// MF->erase(MBB) (a block created for merged conditions that is not used after all)
fli_erase_mbb :: (fli: *Sd_Fli, m: u32) { mf_erase_block(m); }
// MF->CreateMachineBasicBlock(BB) without inserting it; fli_insert_mbb inserts it before `before` (or at the end)
fli_create_detached_mbb :: (fli: *Sd_Fli, ir_block: Value_Id) -> u32 { return mbb_create(ir_block); }
fli_insert_mbb :: (fli: *Sd_Fli, m: u32, before: u32) { mf_insert_block(ifx before == SD_NULL_NODE then MI_NONE else before, m); }
// MachineJumpTableInfo::createJumpTableIndex (EK_BlockAddress: the static relocation model)
fli_create_jump_table :: (fli: *Sd_Fli, blocks: [] u32) -> s32 { return mf_create_jump_table(blocks); }
// MachineBasicBlock::addSuccessor(Dst) with an unknown probability (visitUncondBr, the default-only switch)
fli_add_successor_unknown :: (fli: *Sd_Fli, src: u32, dst: u32) { mbb_add_successor(src, dst); }
// SelectionDAGBuilder::addSuccessorWithProb: without BPI addSuccessorWithoutProb, else an unknown probability is
// getEdgeProbability(Src, Dst)
fli_add_successor :: (fli: *Sd_Fli, src: u32, dst: u32, prob: u32 = BP_UNKNOWN) {
    if !fli.bpi { mbb_add_successor_without_prob(src, dst); return; }
    p := prob;
    if p == BP_UNKNOWN p = fli_edge_probability(fli, src, dst);
    mbb_add_successor(src, dst, p);
}
// SelectionDAGBuilder::getEdgeProbability(Src, Dst) on the IR blocks of the MBBs
fli_edge_probability :: (fli: *Sd_Fli, src: u32, dst: u32) -> u32 {
    src_bb := mbb(src).ir_block;
    dst_bb := mbb(dst).ir_block;
    if !fli.bpi {
        n := block_num_successors(src_bb);
        if n < 1 n = 1;
        return bp_make(1, cast(u64) n);
    }
    return bpi_edge_probability(fli.bpi, src_bb, dst_bb);
}
fli_normalize_succ_probs :: (fli: *Sd_Fli, m: u32) { mbb_normalize_succ_probs(m); }
fli_next_instr :: (fli: *Sd_Fli, i: u32) -> u32 { if i == MI_NONE return MI_NONE; return mi(i).next; }
// SelectionDAGBuilder::NextBlock: the next MBB in layout order (SD_NULL_NODE = none)
fli_next_block :: (fli: *Sd_Fli, m: u32) -> u32 { n := mbb(m).next; if n == MI_NONE return SD_NULL_NODE; return n; }
} else {
// STUB MachineRegisterInfo::createVirtualRegister(TLI->getRegClassFor(VT))
fli_create_vreg :: (fli: *Sd_Fli, vt: MVT) -> u32 {
    array_add(*fli.vreg_vts, vt);
    return SD_VREG_FLAG | cast(u32) (fli.vreg_vts.count - 1);
}
// STUB MachineFrameInfo::CreateStackObject
fli_create_stack_object :: (fli: *Sd_Fli, size: u64, align: u64, alloca: Value_Id) -> s32 {
    array_add(*fli.frame_objects, .{ size, align, alloca });
    return cast(s32) (fli.frame_objects.count - 1);
}
fli_build_phi :: (fli: *Sd_Fli, m: u32, reg: u32) {}
sd_debug_mf_reset :: (f: Value_Id, n: s32) {}
fli_insert_new_mbb :: (fli: *Sd_Fli, ir_block: Value_Id, before: u32) -> u32 {
    fatal("unsupported: switch lowering needs the MachineFunction layer (SD_USE_MIR)");
    return 0;
}
fli_add_successor :: (fli: *Sd_Fli, src: u32, dst: u32, prob: u32 = BP_UNKNOWN) {}
fli_add_successor_unknown :: (fli: *Sd_Fli, src: u32, dst: u32) {}
fli_edge_probability :: (fli: *Sd_Fli, src: u32, dst: u32) -> u32 { return BP_UNKNOWN; }
fli_normalize_succ_probs :: (fli: *Sd_Fli, m: u32) {}
fli_create_detached_mbb :: (fli: *Sd_Fli, ir_block: Value_Id) -> u32 { fatal("unsupported: jump tables need SD_USE_MIR"); return 0; }
fli_insert_mbb :: (fli: *Sd_Fli, m: u32, before: u32) {}
fli_mbb_ir_block :: (fli: *Sd_Fli, m: u32) -> Value_Id { return fli.mbb_blocks[m]; }
fli_erase_mbb :: (fli: *Sd_Fli, m: u32) {}
fli_create_jump_table :: (fli: *Sd_Fli, blocks: [] u32) -> s32 { return 0; }
fli_first_instr :: (fli: *Sd_Fli, m: u32) -> u32 { return NONE; }
fli_next_instr :: (fli: *Sd_Fli, i: u32) -> u32 { return NONE; }
// STUB MBBs: numbered in function order
fli_create_mbb :: (fli: *Sd_Fli, b: Value_Id) -> u32 { return cast(u32) fli.mbb_blocks.count; }
fli_next_block :: (fli: *Sd_Fli, m: u32) -> u32 { if m + 1 >= fli.mbb_blocks.count return SD_NULL_NODE; return m + 1; }
}
sd_log2 :: (x: u64) -> u8 { r: u8 = 0; while (cast(u64) 1 << (r + 1)) <= x r += 1; return r; }

// ---------------------------------------------------------------- value types (x86-64)

// TargetLowering::getValueType for a first-class scalar IR type (EVTs that are not simple are unsupported)
sd_value_type :: (t: Type_Id) -> MVT {
    k := type_kind(t);
    if k == {
        case .INT;
            return evt_get_integer_vt(type_bits(t));   // extended EVTs (i24, i72) are MVT_EXT_INT_BASE + bits
        case .PTR; return .i64;
        case .HALF; return .f16;
        case .BFLOAT; return .bf16;
        case .FLOAT; return .f32;
        case .DOUBLE; return .f64;
        case .X86_FP80; return .f80;
        case .FP128; return .f128;
        case .VECTOR;
            // EVT::getVectorVT(getValueType(elt), n): only simple (MVT) vector types
            elt := ifx type_kind(type_elem(t)) == .PTR then MVT.i64 else sd_value_type(type_elem(t));
            vt := mvt_get_vector_vt(elt, cast(u32) type_count(t));
            if vt == .INVALID_SIMPLE_VALUE_TYPE fatal("unsupported: vector type with % x % in the SelectionDAG (extended EVT)", type_count(t), mvt_name(elt));
            return vt;
    }
    fatal("unsupported: IR type kind % in the SelectionDAG builder", k);
    return .INVALID_SIMPLE_VALUE_TYPE;
}

// ComputeValueVTs (scalars, structs, arrays)
sd_compute_value_vts :: (t: Type_Id, out: *[..] MVT) {
    k := type_kind(t);
    if k == .VOID return;
    if k == .STRUCT {
        row := *ir.types[t];
        for i: 0..cast(s64) row.nsub - 1 sd_compute_value_vts(ir.type_list[row.sub + cast(u32) i], out);
        return;
    }
    if k == .ARRAY {
        row := *ir.types[t];
        elt := ir.type_list[row.sub];
        for 1..row.a sd_compute_value_vts(elt, out);
        return;
    }
    if k == .SVECTOR fatal("unsupported: scalable vector types in the SelectionDAG builder");
    array_add(out, sd_value_type(t));
}

// TargetLowering::getRegisterType / getNumRegisters for scalar VTs on x86-64 with SSE2 (legal: i8 i16 i32 i64
// f32 f64 f80 f128 and, with SSE2, f16; i1 promotes to i8; i128 expands to 2 x i64)
sd_register_type :: (vt: MVT) -> MVT {
    if mvt_is_vector(vt) return xl_register_type(sd_cur_xl, vt);   // getVectorTypeBreakdown (vectors: x86 tables)
    if mvt_is_extended(vt) return sd_register_type(evt_round_integer_type(vt));   // i24 -> i32, i72 -> i128 -> i64
    if vt == {
        case .i1; #through; case .i2; #through; case .i4; return .i8;   // promoted to i8
        case .i8; #through; case .i16; #through; case .i32; #through; case .i64; #through;
        case .f32; #through; case .f64; #through; case .f80; #through; case .f128; return vt;
        case .i128; return .i64;
        case .f16; return xl_register_type(sd_cur_xl, vt);   // FR16 with SSE2 (a legal type: f16)
    }
    fatal("unsupported: value type % in registers (getRegisterType)", mvt_name(vt));
    return vt;
}
sd_num_registers :: (vt: MVT) -> u32 {
    if mvt_is_extended(vt) { rb := mvt_size_in_bits(sd_register_type(vt)); return (mvt_size_in_bits(vt) + rb - 1) / rb; }
    if vt == .i128 return 2;
    if mvt_is_vector(vt) return xl_num_registers(sd_cur_xl, vt);
    sd_register_type(vt);
    return 1;
}

// ---------------------------------------------------------------- FunctionLoweringInfo::set

// isUsedOutsideOfDefiningBlock
sd_is_used_outside_of_defining_block :: (i: Value_Id) -> bool {
    if !has_uses(i) return false;
    if inst_op(i) == .PHI return true;
    bb := inst_block(i);
    u := ir.v_first_use[i];
    while u != NONE {
        user := ir.u_user[u];
        if vkind(user) != .INST || inst_block(user) != bb || inst_op(user) == .PHI return true;
        u = ir.u_next[u];
    }
    return false;
}

// CreateRegs(V) / InitializeRegForValue: one vreg per register of each value VT, consecutive
fli_create_regs :: (fli: *Sd_Fli, t: Type_Id) -> u32 {
    vts: [..] MVT; vts.allocator = temp;
    sd_compute_value_vts(t, *vts);
    first: u32 = 0;
    for vt: vts {
        rvt := sd_register_type(vt);
        for 1..sd_num_registers(vt) {
            r := fli_create_vreg(fli, rvt);
            if first == 0 first = r;
        }
    }
    return first;
}
fli_initialize_reg_for_value :: (fli: *Sd_Fli, v: Value_Id) -> u32 {
    found, r := table_find(*fli.value_map, v);
    if found return r;   // (LLVM asserts the value has no register yet)
    r = fli_create_regs(fli, vtype(v));
    table_set(*fli.value_map, v, r);
    return r;
}

// the current function's TargetLowering, for the vector register breakdown in sd_register_type / sd_num_registers
sd_cur_xl: *X86_Lowering;
FLI_IID_VASTART :: #run iid_by_name("llvm.va_start");

fli_set :: (fli: *Sd_Fli, f: Value_Id, xl: *X86_Lowering) {
    sd_cur_xl = xl;
    #if SD_USE_XL {
        // CanLowerReturn = TLI->CanLowerReturn(CC, MF, isVarArg, GetReturnInfo(...)): false means the return value
        // goes through a hidden sret pointer (sret demotion)
        ret_attrs := attr_list_ret(glob(f).attrs);
        outs: [..] Isd_Output_Arg; outs.allocator = temp;
        dummy := *fi_cc_dag; dummy.xl = xl;   // (only .xl is read; fi_x86.jai)
        sd_get_return_info(dummy, glob(f).cc, fn_ret_type(f), attr_set_has(ret_attrs, .SExt), attr_set_has(ret_attrs, .ZExt),
                           attr_set_has(ret_attrs, .InReg), attr_set_has(ret_attrs, .NoExt), *outs);
        fli.can_lower_return = xl_can_lower_return(dummy, glob(f).cc, (ir.types[glob(f).value_type].flags & TYF_VARARG) != 0, outs);
    }
    fli.fn = f;
    fli.xl = xl;
    for b: fn_blocks(f) {
        for i: block_insts(b) {
            if inst_op(i) == .ALLOCA {
                // X86FrameLowering: the stack is realignable, so every static alloca gets a fixed frame object
                if is_static_alloca(i) {
                    size := dl_type_alloc_size(inst(i).ty2) * const_int_zext(op(i, 0));
                    if size == 0 size = 1;   // Don't create zero-sized stack objects.
                    fi := fli_create_stack_object(fli, size, inst(i).align, i);
                    table_set(*fli.static_alloca_map, i, fi);
                } else {
                    // Inform the Frame Information that we have variable-sized objects.
                    a := inst(i).align;
                    mfi_create_variable_sized_object(ifx a <= 16 then cast(u8) 0 else log2_of_align(a), i);
                }
            }
            // Look for calls to the @llvm.va_start intrinsic (FunctionLoweringInfo::set): the varargs prologue
            // (register save area) is only emitted when the function calls va_start.
            #if SD_USE_MIR { if call_iid(i) == FLI_IID_VASTART mfn.frame.has_va_start = true; }
            if sd_is_used_outside_of_defining_block(i) {
                is_static := inst_op(i) == .ALLOCA && table_find_pointer(*fli.static_alloca_map, i) != null;
                if !is_static && vtype(i) != ir.t_void fli_initialize_reg_for_value(fli, i);
            }
        }
    }
    for b: fn_blocks(f) {
        n := fli_create_mbb(fli, b);
        // Transfer the address-taken flag (only the MBB of the IR block itself is the address-taken one).
        #if SD_USE_MIR { if block_has_address_taken(b) mbb(n).address_taken_ir_block = b; }
        array_add(*fli.mbb_blocks, b);
        table_set(*fli.mbb_of, b, n);
        // BuildMI(MBB, DL, TII->get(TargetOpcode::PHI), PHIReg + i) for every register of every used PHI
        for i: block_insts(b) {
            if inst_op(i) != .PHI break;
            if !has_uses(i) continue;
            vts: [..] MVT; vts.allocator = temp;
            sd_compute_value_vts(vtype(i), *vts);
            if vts.count == 0 continue;
            found, reg := table_find(*fli.value_map, i);
            assert(found, "PHI node does not have an assigned virtual register!");
            for vt: vts {
                for 1..sd_num_registers(vt) {
                    fli_build_phi(fli, n, reg);
                    reg += 1;
                }
            }
        }
    }
}

fli_get_mbb :: (fli: *Sd_Fli, b: Value_Id) -> u32 {
    found, n := table_find(*fli.mbb_of, b);
    assert(found);
    return n;
}

// ReversePostOrderTraversal<const Function *>: successors in order, iterative DFS
sd_function_rpo :: (f: Value_Id) -> [] Value_Id {
    po: [..] Value_Id; po.allocator = temp;
    visited: Table(Value_Id, bool); visited.allocator = temp;
    Frame :: struct { b: Value_Id; next: u32; }
    stack: [..] Frame; stack.allocator = temp;
    entry := fn_entry(f);
    table_set(*visited, entry, true);
    array_add(*stack, .{ entry, 0 });
    while stack.count {
        top := *stack[stack.count - 1];
        t := block_terminator(top.b);
        ns: u32 = ifx t == NONE then cast(u32) 0 else num_successors(t);
        if top.next < ns {
            s := get_successor(t, top.next);
            top.next += 1;
            if !table_find_pointer(*visited, s) {
                table_set(*visited, s, true);
                array_add(*stack, .{ s, 0 });
            }
        } else {
            array_add(*po, top.b);
            stack.count -= 1;
        }
    }
    rpo := NewArray(po.count, Value_Id,, allocator = temp);
    for po rpo[po.count - 1 - it_index] = it;
    return rpo;
}

// FunctionLoweringInfo::LiveOutInfo
Sd_Live_Out_Info :: struct {
    num_sign_bits: u32;
    known: Sd_Known;
    valid := true;
}

// FunctionLoweringInfo::AddLiveOutRegInfo: only install this information if it tells us something.
fli_add_live_out_reg_info :: (fli: *Sd_Fli, reg: u32, num_sign_bits: u32, known: Sd_Known) {
    if num_sign_bits == 1 && kb_is_unknown(known) return;
    table_set(*fli.live_out, reg, .{num_sign_bits, known, true});
}

// FunctionLoweringInfo::GetLiveOutRegInfo(Reg, BitWidth): null when the register is a PHI destination whose info is
// invalid; a smaller recorded width is any-extended. A register without an entry knows nothing.
fli_get_live_out_reg_info :: (fli: *Sd_Fli, reg: u32, bit_width: u32 = 0) -> (bool, Sd_Live_Out_Info) {
    p := table_find_pointer(*fli.live_out, reg);
    if !p {
        bw := ifx bit_width then bit_width else 1;
        return true, .{num_sign_bits = 1, known = kb_unknown(bw)};
    }
    if !p.valid return false, .{};
    if bit_width > p.known.bits {
        p.num_sign_bits = 1;
        p.known = kb_anyext(p.known, bit_width);
    }
    return true, p.*;
}

// FunctionLoweringInfo::InvalidatePHILiveOutRegInfo
fli_invalidate_phi_live_out_reg_info :: (fli: *Sd_Fli, phi: Value_Id) {
    found, reg := table_find(*fli.value_map, phi);
    if !found || reg == 0 return;
    table_set(*fli.live_out, reg, .{valid = false});
}

// FunctionLoweringInfo::ComputePHILiveOutRegInfo (X86 signExtendConstant is false: constants zero-extend)
fli_compute_phi_live_out_reg_info :: (fli: *Sd_Fli, phi: Value_Id) {
    ty := vtype(phi);
    if type_kind(ty) != .INT return;
    vts: [..] MVT; vts.allocator = temp;
    sd_compute_value_vts(ty, *vts);
    if vts.count != 1 return;
    int_vt := vts[0];
    num_registers := sd_num_registers(int_vt);
    reg_vt := sd_register_type(int_vt);
    bit_width := cast(u32) mvt_size_in_bits(reg_vt);
    if bit_width > 64 || type_bits(ty) > 64 return;   // (wider constants: not modelled; the info stays unknown)
    found, base_reg := table_find(*fli.value_map, phi);
    if !found || base_reg == 0 return;
    const_info :: (v: Value_Id, bit_width: u32, idx: u32) -> Sd_Live_Out_Info {
        val := const_int_zext(v);
        extracted := ifx idx == 0 then val & kb_mask(bit_width) else cast(u64) 0;
        k := kb_constant(extracted, bit_width);
        nsb := ifx (extracted >> (bit_width - 1)) & 1 then kb_clo(extracted, bit_width) else kb_clz(extracted, bit_width);
        return .{nsb, k, true};
    }
    is_undef_or_ce :: (v: Value_Id) -> bool { k := vkind(v); return k == .C_UNDEF || k == .C_POISON || k == .C_EXPR; }
    for reg_idx: 0..cast(u32) num_registers - 1 {
        dest_reg := base_reg + reg_idx;
        dest: Sd_Live_Out_Info;
        v := phi_value(phi, 0);
        if is_undef_or_ce(v) {
            dest = .{1, kb_unknown(bit_width), true};
            table_set(*fli.live_out, dest_reg, dest);
            continue;
        }
        if vkind(v) == .C_INT {
            dest = const_info(v, bit_width, reg_idx);
        } else {
            sfound, src_reg := table_find(*fli.value_map, v);
            if !sfound || !mreg_is_virtual(src_reg) { table_set(*fli.live_out, dest_reg, .{valid = false}); continue; }
            ok, src := fli_get_live_out_reg_info(fli, src_reg + reg_idx, bit_width);
            if !ok { table_set(*fli.live_out, dest_reg, .{valid = false}); continue; }
            dest = src;
        }
        for i: 1..cast(s64) phi_num_incoming(phi) - 1 {
            w := phi_value(phi, cast(u32) i);
            if is_undef_or_ce(w) { dest = .{1, kb_unknown(bit_width), true}; break; }
            if vkind(w) == .C_INT {
                ci := const_info(w, bit_width, reg_idx);
                dest.num_sign_bits = min(dest.num_sign_bits, ci.num_sign_bits);
                dest.known = kb_intersect(dest.known, ci.known);
                continue;
            }
            sfound, src_reg := table_find(*fli.value_map, w);
            if !sfound || !mreg_is_virtual(src_reg) { dest.valid = false; break; }
            ok, src := fli_get_live_out_reg_info(fli, src_reg + reg_idx, bit_width);
            if !ok { dest.valid = false; break; }
            dest.num_sign_bits = min(dest.num_sign_bits, src.num_sign_bits);
            dest.known = kb_intersect(dest.known, src.known);
        }
        table_set(*fli.live_out, dest_reg, dest);
    }
}

// SelectionDAGISel::ComputeLiveOutVRegInfo: the known bits / sign bits of every value copied into a vreg along the
// chains from the root
sd_compute_live_out_vreg_info :: (dag: *Sel_Dag, fli: *Sd_Fli) {
    added: [..] bool; added.allocator = temp;   // by node row
    array_resize(*added, dag.n_opc.count, initialize = false);
    memset(added.data, 0, added.count);
    worklist: [..] u32; worklist.allocator = temp;
    array_add(*worklist, dag.root.node);
    added[dag.root.node] = true;
    while worklist.count {
        n := pop(*worklist);
        for i: 0..cast(s64) sd_nops(dag, n) - 1 {
            o := sd_op(dag, n, cast(u32) i);
            if sd_vt(dag, o) == .Other && !added[o.node] {
                added[o.node] = true;
                array_add(*worklist, o.node);
            }
        }
        if sd_opc(dag, n) != ISD.CopyToReg continue;
        dest_reg := sd_reg(dag, sd_op(dag, n, 1).node);
        if !mreg_is_virtual(dest_reg) continue;
        src := sd_op(dag, n, 2);
        svt := sd_vt(dag, src);
        if !mvt_is_integer(svt) continue;
        num_sign_bits := sd_compute_num_sign_bits(dag, src);
        known := sd_compute_known_bits(dag, src);
        if known.bits == 0 known = kb_unknown(cast(u32) min(mvt_size_in_bits(svt), 64));
        fli_add_live_out_reg_info(fli, dest_reg, num_sign_bits, known);
    }
}
