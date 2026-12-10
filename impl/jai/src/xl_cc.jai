// Calling-convention state for SelectionDAG lowering.
// Ports llvm/include/llvm/CodeGen/CallingConvLower.h + lib/CodeGen/CallingConvLower.cpp (CCState, CCValAssign),
// llvm/include/llvm/CodeGen/TargetCallingConv.h (ISD::ArgFlagsTy, ISD::InputArg, ISD::OutputArg) and the CCCustom
// helpers of llvm/lib/Target/X86/X86CallingConv.cpp. The CCAssignFns themselves (CC_X86, RetCC_X86, ...) are generated
// by jai_cg_tables into cgt_x86_cc.jai and call the cc_* procedures below.
//
// Registers and MVTs use LLVM's numbering (cgt_x86_enums.jai `X86.*`, cgt_vt.jai `MVT`).

#load "cgt_x86_cc.jai";   // the generated CCAssignFns (jai_cg_tables)

CC_Loc_Info :: enum u8 { Full; SExt; ZExt; AExt; SExtUpper; ZExtUpper; AExtUpper; BCvt; Trunc; VExt; FPExt; Indirect; }

// CCValAssign. Data is a register (kind REG), a stack offset (MEM) or target-specific pending info (PENDING).
CC_Val_Assign :: struct {
    Kind :: enum u8 { REG; MEM; PENDING; }
    kind: Kind;
    is_custom: bool;
    loc_info: CC_Loc_Info;
    val_no: u32;
    val_vt: MVT;
    loc_vt: MVT;
    reg: u32;          // kind == REG
    offset: s64;       // kind == MEM
    extra: u32;        // kind == PENDING
}

cc_val_assign_reg :: (val_no: u32, val_vt: MVT, reg: u32, loc_vt: MVT, loc_info: CC_Loc_Info, is_custom := false) -> CC_Val_Assign {
    r: CC_Val_Assign;
    r.kind = .REG; r.val_no = val_no; r.val_vt = val_vt; r.reg = reg; r.loc_vt = loc_vt; r.loc_info = loc_info; r.is_custom = is_custom;
    return r;
}
cc_val_assign_custom_reg :: (val_no: u32, val_vt: MVT, reg: u32, loc_vt: MVT, loc_info: CC_Loc_Info) -> CC_Val_Assign {
    return cc_val_assign_reg(val_no, val_vt, reg, loc_vt, loc_info, true);
}
cc_val_assign_mem :: (val_no: u32, val_vt: MVT, offset: s64, loc_vt: MVT, loc_info: CC_Loc_Info, is_custom := false) -> CC_Val_Assign {
    r: CC_Val_Assign;
    r.kind = .MEM; r.val_no = val_no; r.val_vt = val_vt; r.offset = offset; r.loc_vt = loc_vt; r.loc_info = loc_info; r.is_custom = is_custom;
    return r;
}
cc_val_assign_custom_mem :: (val_no: u32, val_vt: MVT, offset: s64, loc_vt: MVT, loc_info: CC_Loc_Info) -> CC_Val_Assign {
    return cc_val_assign_mem(val_no, val_vt, offset, loc_vt, loc_info, true);
}
cc_val_assign_pending :: (val_no: u32, val_vt: MVT, loc_vt: MVT, loc_info: CC_Loc_Info, extra: u32 = 0) -> CC_Val_Assign {
    r: CC_Val_Assign;
    r.kind = .PENDING; r.val_no = val_no; r.val_vt = val_vt; r.loc_vt = loc_vt; r.loc_info = loc_info; r.extra = extra;
    return r;
}
cc_convert_to_reg :: (a: *CC_Val_Assign, reg: u32) { a.kind = .REG; a.reg = reg; }
cc_convert_to_mem :: (a: *CC_Val_Assign, offset: s64) { a.kind = .MEM; a.offset = offset; }
cc_is_reg_loc :: inline (a: CC_Val_Assign) -> bool { return a.kind == .REG; }
cc_is_mem_loc :: inline (a: CC_Val_Assign) -> bool { return a.kind == .MEM; }
cc_is_extend :: (a: CC_Val_Assign) -> bool {
    return a.loc_info == .SExt || a.loc_info == .ZExt || a.loc_info == .AExt;
}
cc_is_upper_bit_extend :: (a: CC_Val_Assign) -> bool {
    return a.loc_info == .SExtUpper || a.loc_info == .ZExtUpper || a.loc_info == .AExtUpper;
}

// ---------------------------------------------------------------- ISD::ArgFlagsTy

Isd_Arg_Flags :: struct {
    bits: u32;                  // ARGF_* below
    orig_align_log2: u8;        // OrigAlign (log2 + 1, 0 = none: LLVM's encode(MaybeAlign))
    mem_align_log2: u8;         // MemAlign (byval/byref alignment), same encoding
    byval_size: u32;            // ByValOrByRefSize
    pointer_addr_space: u32;
}
ARGF_ZEXT :: 1 << 0; ARGF_SEXT :: 1 << 1; ARGF_NOEXT :: 1 << 2; ARGF_INREG :: 1 << 3; ARGF_SRET :: 1 << 4;
ARGF_BYVAL :: 1 << 5; ARGF_BYREF :: 1 << 6; ARGF_NEST :: 1 << 7; ARGF_RETURNED :: 1 << 8; ARGF_SPLIT :: 1 << 9;
ARGF_INALLOCA :: 1 << 10; ARGF_PREALLOCATED :: 1 << 11; ARGF_SPLIT_END :: 1 << 12; ARGF_SWIFT_SELF :: 1 << 13;
ARGF_SWIFT_ASYNC :: 1 << 14; ARGF_SWIFT_ERROR :: 1 << 15; ARGF_CFGUARD_TARGET :: 1 << 16; ARGF_HVA :: 1 << 17;
ARGF_HVA_START :: 1 << 18; ARGF_SEC_ARG_PASS :: 1 << 19; ARGF_IN_CONSECUTIVE_REGS_LAST :: 1 << 20;
ARGF_IN_CONSECUTIVE_REGS :: 1 << 21; ARGF_COPY_ELISION_CANDIDATE :: 1 << 22; ARGF_POINTER :: 1 << 23;
ARGF_VARARG :: 1 << 24;

isd_arg_flags_is_zext :: inline (f: Isd_Arg_Flags) -> bool { return (f.bits & ARGF_ZEXT) != 0; }
isd_arg_flags_is_sext :: inline (f: Isd_Arg_Flags) -> bool { return (f.bits & ARGF_SEXT) != 0; }
isd_arg_flags_is_no_ext :: inline (f: Isd_Arg_Flags) -> bool { return (f.bits & ARGF_NOEXT) != 0; }
isd_arg_flags_is_in_reg :: inline (f: Isd_Arg_Flags) -> bool { return (f.bits & ARGF_INREG) != 0; }
isd_arg_flags_is_sret :: inline (f: Isd_Arg_Flags) -> bool { return (f.bits & ARGF_SRET) != 0; }
isd_arg_flags_is_by_val :: inline (f: Isd_Arg_Flags) -> bool { return (f.bits & ARGF_BYVAL) != 0; }
isd_arg_flags_is_byref :: inline (f: Isd_Arg_Flags) -> bool { return (f.bits & ARGF_BYREF) != 0; }
isd_arg_flags_is_nest :: inline (f: Isd_Arg_Flags) -> bool { return (f.bits & ARGF_NEST) != 0; }
isd_arg_flags_is_returned :: inline (f: Isd_Arg_Flags) -> bool { return (f.bits & ARGF_RETURNED) != 0; }
isd_arg_flags_is_split :: inline (f: Isd_Arg_Flags) -> bool { return (f.bits & ARGF_SPLIT) != 0; }
isd_arg_flags_is_split_end :: inline (f: Isd_Arg_Flags) -> bool { return (f.bits & ARGF_SPLIT_END) != 0; }
isd_arg_flags_is_inalloca :: inline (f: Isd_Arg_Flags) -> bool { return (f.bits & ARGF_INALLOCA) != 0; }
isd_arg_flags_is_preallocated :: inline (f: Isd_Arg_Flags) -> bool { return (f.bits & ARGF_PREALLOCATED) != 0; }
isd_arg_flags_is_swift_self :: inline (f: Isd_Arg_Flags) -> bool { return (f.bits & ARGF_SWIFT_SELF) != 0; }
isd_arg_flags_is_swift_async :: inline (f: Isd_Arg_Flags) -> bool { return (f.bits & ARGF_SWIFT_ASYNC) != 0; }
isd_arg_flags_is_swift_error :: inline (f: Isd_Arg_Flags) -> bool { return (f.bits & ARGF_SWIFT_ERROR) != 0; }
isd_arg_flags_is_cfguard_target :: inline (f: Isd_Arg_Flags) -> bool { return (f.bits & ARGF_CFGUARD_TARGET) != 0; }
isd_arg_flags_is_hva :: inline (f: Isd_Arg_Flags) -> bool { return (f.bits & ARGF_HVA) != 0; }
isd_arg_flags_is_hva_start :: inline (f: Isd_Arg_Flags) -> bool { return (f.bits & ARGF_HVA_START) != 0; }
isd_arg_flags_is_sec_arg_pass :: inline (f: Isd_Arg_Flags) -> bool { return (f.bits & ARGF_SEC_ARG_PASS) != 0; }
isd_arg_flags_is_in_consecutive_regs :: inline (f: Isd_Arg_Flags) -> bool { return (f.bits & ARGF_IN_CONSECUTIVE_REGS) != 0; }
isd_arg_flags_is_in_consecutive_regs_last :: inline (f: Isd_Arg_Flags) -> bool { return (f.bits & ARGF_IN_CONSECUTIVE_REGS_LAST) != 0; }
isd_arg_flags_is_copy_elision_candidate :: inline (f: Isd_Arg_Flags) -> bool { return (f.bits & ARGF_COPY_ELISION_CANDIDATE) != 0; }
isd_arg_flags_is_pointer :: inline (f: Isd_Arg_Flags) -> bool { return (f.bits & ARGF_POINTER) != 0; }
isd_arg_flags_is_vararg :: inline (f: Isd_Arg_Flags) -> bool { return (f.bits & ARGF_VARARG) != 0; }
isd_arg_flags_byval_size :: inline (f: Isd_Arg_Flags) -> s64 { return f.byval_size; }
// getNonZeroByValAlign / getNonZeroOrigAlign / getNonZeroMemAlign, in bytes
isd_arg_flags_byval_align :: (f: Isd_Arg_Flags) -> s64 { return ifx f.mem_align_log2 == 0 then 1 else (cast(s64) 1) << (f.mem_align_log2 - 1); }
isd_arg_flags_orig_align :: (f: Isd_Arg_Flags) -> s64 { return ifx f.orig_align_log2 == 0 then 1 else (cast(s64) 1) << (f.orig_align_log2 - 1); }
isd_arg_flags_set_orig_align :: (f: *Isd_Arg_Flags, bytes: s64) { f.orig_align_log2 = cast(u8) (xl_log2(bytes) + 1); }
isd_arg_flags_set_mem_align :: (f: *Isd_Arg_Flags, bytes: s64) { f.mem_align_log2 = cast(u8) (xl_log2(bytes) + 1); }
xl_log2 :: (v: s64) -> s64 { r := 0; while (cast(s64) 1 << (r + 1)) <= v r += 1; return r; }
xl_align_to :: inline (v: s64, a: s64) -> s64 { return (v + a - 1) / a * a; }

// ISD::InputArg / ISD::OutputArg (built by SelectionDAGBuilder for LowerFormalArguments / LowerCall / LowerReturn).
// arg_vt is the EVT of the original IR value part; only simple types for now (EVT support comes with LegalizeTypes).
ISD_NO_ARG_INDEX :: 0xFFFF_FFFF;
Isd_Input_Arg :: struct {
    flags: Isd_Arg_Flags;
    vt: MVT = .Other;
    arg_vt: MVT;
    orig_ty: Type_Id;
    used: bool;
    orig_arg_index: u32 = ISD_NO_ARG_INDEX;
    part_offset: u32;
}
Isd_Output_Arg :: struct {
    flags: Isd_Arg_Flags;
    vt: MVT;
    arg_vt: MVT;
    orig_ty: Type_Id;
    is_fixed: bool;
    orig_arg_index: u32;
    part_offset: u32;
}

// ---------------------------------------------------------------- CCState

Cc_State :: struct {
    calling_conv: u32;           // CallingConv::ID
    is_var_arg: bool;
    analyzing_must_tail_forwarded_regs: bool;
    negative_offsets: bool;
    st: *X86_Lowering;           // the subtarget (features, triple)
    locs: *[..] CC_Val_Assign;
    used_regs: [..] u32;         // bit per physical register (aliases marked too)
    stack_size: s64;
    max_stack_arg_align: s64 = 1;
    max_align: s64 = 1;          // ensureMaxAlignment requests; the caller applies them to MachineFrameInfo
    pending_locs: [..] CC_Val_Assign;
    pending_arg_flags: [..] Isd_Arg_Flags;
    // byval registers info (unused on x86, kept for parity)
    in_regs_param_record_index: u32;
}

cc_state_init :: (s: *Cc_State, cc: u32, is_var_arg: bool, st: *X86_Lowering, locs: *[..] CC_Val_Assign, negative_offsets := false) {
    s.calling_conv = cc;
    s.is_var_arg = is_var_arg;
    s.st = st;
    s.locs = locs;
    s.negative_offsets = negative_offsets;
    s.stack_size = 0;
    array_resize(*s.used_regs, (X86.NUM_TARGET_REGS + 31) / 32);
    for * s.used_regs it.* = 0;
}

cc_calling_conv :: inline (s: *Cc_State) -> u32 { return s.calling_conv; }
cc_is_var_arg :: inline (s: *Cc_State) -> bool { return s.is_var_arg; }
cc_get_stack_size :: inline (s: *Cc_State) -> s64 { return s.stack_size; }
// CCState::getAlignedCallFrameSize
cc_get_aligned_call_frame_size :: (s: *Cc_State) -> s64 { return xl_align_to(s.stack_size, s.max_stack_arg_align); }
cc_get_pending_locs :: inline (s: *Cc_State) -> *[..] CC_Val_Assign { return *s.pending_locs; }
cc_get_pending_arg_flags :: inline (s: *Cc_State) -> *[..] Isd_Arg_Flags { return *s.pending_arg_flags; }
cc_add_loc :: (s: *Cc_State, v: CC_Val_Assign) { array_add(s.locs, v); }

cc_is_allocated :: (s: *Cc_State, reg: u32) -> bool { return (s.used_regs[reg / 32] >> (reg & 31)) & 1 != 0; }
cc_mark_allocated :: (s: *Cc_State, reg: u32) {
    for x86_reg_aliases(reg) { a := cast(u32) it; s.used_regs[a / 32] |= cast(u32) 1 << (a & 31); }
}
cc_mark_unallocated :: (s: *Cc_State, reg: u32) {
    for x86_reg_aliases(reg) { a := cast(u32) it; s.used_regs[a / 32] &= ~(cast(u32) 1 << (a & 31)); }
}
// CCState::IsShadowAllocatedReg
cc_is_shadow_allocated_reg :: (s: *Cc_State, reg: u32) -> bool {
    if !cc_is_allocated(s, reg) return false;
    for s.locs.* if it.kind == .REG && x86_regs_overlap(it.reg, reg) return false;
    return true;
}
cc_get_first_unallocated :: (s: *Cc_State, regs: [] u16) -> s64 {
    for regs if !cc_is_allocated(s, it) return it_index;
    return regs.count;
}
// AllocateReg: 0 when every register of the list is taken.
cc_allocate_reg :: (s: *Cc_State, reg: u32) -> u32 {
    if cc_is_allocated(s, reg) return 0;
    cc_mark_allocated(s, reg);
    return reg;
}
cc_allocate_reg :: (s: *Cc_State, regs: [] u16) -> u32 {
    i := cc_get_first_unallocated(s, regs);
    if i == regs.count return 0;
    r := cast(u32) regs[i];
    cc_mark_allocated(s, r);
    return r;
}
cc_allocate_reg_shadow :: (s: *Cc_State, regs: [] u16, shadows: [] u16) -> u32 {
    i := cc_get_first_unallocated(s, regs);
    if i == regs.count return 0;
    r := cast(u32) regs[i];
    cc_mark_allocated(s, r);
    cc_mark_allocated(s, shadows[i]);
    return r;
}
// AllocateRegBlock: empty when no block of `n` consecutive free registers exists.
cc_allocate_reg_block :: (s: *Cc_State, regs: [] u16, n: s64) -> [] u16 {
    empty: [] u16;
    if n > regs.count return empty;
    for start: 0..regs.count - n {
        ok := true;
        for k: 0..n-1 if cc_is_allocated(s, regs[start + k]) { ok = false; break; }
        if ok {
            for k: 0..n-1 cc_mark_allocated(s, regs[start + k]);
            r: [] u16; r.data = regs.data + start; r.count = n;
            return r;
        }
    }
    return empty;
}
cc_deallocate_reg :: (s: *Cc_State, reg: u32) { cc_mark_unallocated(s, reg); }
cc_ensure_max_alignment :: (s: *Cc_State, align: s64) { if align > s.max_align s.max_align = align; }
cc_allocate_stack :: (s: *Cc_State, size: s64, align: s64) -> s64 {
    offset: s64;
    if s.negative_offsets {
        s.stack_size = xl_align_to(s.stack_size + size, align);
        offset = -s.stack_size;
    } else {
        offset = xl_align_to(s.stack_size, align);
        s.stack_size = offset + size;
    }
    if align > s.max_stack_arg_align s.max_stack_arg_align = align;
    cc_ensure_max_alignment(s, align);
    return offset;
}
cc_allocate_stack_shadow :: (s: *Cc_State, size: s64, align: s64, shadows: [] u16) -> s64 {
    for shadows cc_mark_allocated(s, it);
    return cc_allocate_stack(s, size, align);
}
// CCState::HandleByVal (X86TargetLowering does not override TargetLowering::HandleByVal, a no-op).
cc_handle_byval :: (s: *Cc_State, val_no: u32, val_vt: MVT, loc_vt: MVT, loc_info: CC_Loc_Info, min_size: s64, min_align: s64, flags: Isd_Arg_Flags) {
    align := isd_arg_flags_byval_align(flags);
    size := isd_arg_flags_byval_size(flags);
    if min_size > size size = min_size;
    if min_align > align align = min_align;
    cc_ensure_max_alignment(s, align);
    size = xl_align_to(size, min_align);
    offset := cc_allocate_stack(s, size, align);
    cc_add_loc(s, cc_val_assign_mem(val_no, val_vt, offset, loc_vt, loc_info));
}

// Subtarget queries used by the generated CCAssignFns.
cc_subtarget_is_64bit :: (s: *Cc_State) -> bool { return st_is64Bit(s.st); }
cc_subtarget_is_target_win64 :: (s: *Cc_State) -> bool { return st_isTargetWin64(s.st); }
cc_subtarget_is_target_uefi64 :: (s: *Cc_State) -> bool { return st_is64Bit(s.st) && st_os(s.st) == "uefi"; }
cc_subtarget_is_target_64bit_ilp32 :: (s: *Cc_State) -> bool { return st_is64Bit(s.st) && st_ptr_bits(s.st) == 32; }
cc_subtarget_is_target_darwin :: (s: *Cc_State) -> bool { return st_isTargetDarwin(s.st); }
cc_subtarget_is_target_mcu :: (s: *Cc_State) -> bool { return st_os(s.st) == "elfiamcu"; }
cc_subtarget_has_sse1 :: (s: *Cc_State) -> bool { return st_hasSSE1(s.st); }
cc_subtarget_has_sse2 :: (s: *Cc_State) -> bool { return st_hasSSE2(s.st); }
cc_subtarget_has_avx :: (s: *Cc_State) -> bool { return st_hasAVX(s.st); }
cc_subtarget_has_avx512 :: (s: *Cc_State) -> bool { return st_hasAVX512(s.st); }
cc_subtarget_has_x87 :: (s: *Cc_State) -> bool { return st_hasX87(s.st); }
cc_subtarget_is_32bit :: (s: *Cc_State) -> bool { return st_is32Bit(s.st); }
cc_subtarget_is_target_cyg_ming :: (s: *Cc_State) -> bool { return st_isTargetCygMing(s.st); }
cc_subtarget_is_target_win32 :: (s: *Cc_State) -> bool { return !st_is64Bit(s.st) && st_isOSWindows(s.st); }
cc_subtarget_is_windows_msvc_environment :: (s: *Cc_State) -> bool { return st_isTargetWindowsMSVC(s.st); }
// Module::getModuleFlag(name) != null (only "RegCallv4" is asked)
cc_module_has_flag :: (s: *Cc_State, name: string) -> bool { return module_flag(name) != NONE; }

// DataLayout::getTypeAllocSize / getABITypeAlign of EVT(VT).getTypeForEVT (x86-64 SysV data layout)
cc_type_alloc_size :: (s: *Cc_State, vt: MVT) -> s64 {
    if vt == .f80 return 16;
    return xl_align_to((cast(s64) mvt_size_in_bits(vt) + 7) / 8, cc_abi_type_align(s, vt));
}
cc_abi_type_align :: (s: *Cc_State, vt: MVT) -> s64 {
    if vt == .f80 || vt == .f128 || vt == .i128 return 16;
    if mvt_is_vector(vt) { b := (cast(s64) mvt_size_in_bits(vt) + 7) / 8; a := 1; while a < b a *= 2; return a; }
    b := (cast(s64) mvt_size_in_bits(vt) + 7) / 8;
    a := 1; while a < b && a < 8 a *= 2;
    return a;
}

// ---------------------------------------------------------------- Analyze* (CallingConvLower.cpp)
// The assign function is chosen by `fn` (an enum, not a function pointer): see xl_cc_assign.

Cc_Assign_Fn :: enum u8 { CC_X86; RetCC_X86; }

xl_cc_assign :: (fn: Cc_Assign_Fn, val_no: u32, val_vt: MVT, loc_vt: MVT, loc_info: CC_Loc_Info, flags: Isd_Arg_Flags, orig_ty: Type_Id, s: *Cc_State) -> bool {
    if #complete fn == {
        case .CC_X86;    return CC_X86(val_no, val_vt, loc_vt, loc_info, flags, orig_ty, s);
        case .RetCC_X86; return RetCC_X86(val_no, val_vt, loc_vt, loc_info, flags, orig_ty, s);
    }
    return true;
}

cc_analyze_formal_arguments :: (s: *Cc_State, ins: [] Isd_Input_Arg, fn: Cc_Assign_Fn) {
    for ins if xl_cc_assign(fn, cast(u32) it_index, it.vt, it.vt, .Full, it.flags, it.orig_ty, s)
        xl_fatal(tprint("unable to allocate function argument #%", it_index));
}
cc_check_return :: (s: *Cc_State, outs: [] Isd_Output_Arg, fn: Cc_Assign_Fn) -> bool {
    for outs if xl_cc_assign(fn, cast(u32) it_index, it.vt, it.vt, .Full, it.flags, it.orig_ty, s) return false;
    return true;
}
cc_analyze_return :: (s: *Cc_State, outs: [] Isd_Output_Arg, fn: Cc_Assign_Fn) {
    for outs if xl_cc_assign(fn, cast(u32) it_index, it.vt, it.vt, .Full, it.flags, it.orig_ty, s)
        xl_fatal(tprint("unable to allocate function return #%", it_index));
}
cc_analyze_call_operands :: (s: *Cc_State, outs: [] Isd_Output_Arg, fn: Cc_Assign_Fn) {
    for outs if xl_cc_assign(fn, cast(u32) it_index, it.vt, it.vt, .Full, it.flags, it.orig_ty, s)
        xl_fatal(tprint("call operand #% has unhandled type %", it_index, it.vt));
}
cc_analyze_call_result :: (s: *Cc_State, ins: [] Isd_Input_Arg, fn: Cc_Assign_Fn) {
    for ins if xl_cc_assign(fn, cast(u32) it_index, it.vt, it.vt, .Full, it.flags, it.orig_ty, s)
        xl_fatal(tprint("call result #% has unhandled type %", it_index, it.vt));
}

// ---------------------------------------------------------------- X86CallingConv.cpp custom handlers

// Conventions we don't lower yet: the custom handlers fail loudly.
CC_X86_32_I128_FP128 :: (val_no: *u32, val_vt: *MVT, loc_vt: *MVT, loc_info: *CC_Loc_Info, flags: *Isd_Arg_Flags, s: *Cc_State) -> bool { xl_fatal("unsupported: 32-bit x86 i128/fp128 arguments"); return true; }
CC_X86_32_MCUInReg :: (val_no: *u32, val_vt: *MVT, loc_vt: *MVT, loc_info: *CC_Loc_Info, flags: *Isd_Arg_Flags, s: *Cc_State) -> bool { xl_fatal("unsupported: x86 MCU calling convention"); return true; }
CC_X86_32_RegCall_Assign2Regs :: (val_no: *u32, val_vt: *MVT, loc_vt: *MVT, loc_info: *CC_Loc_Info, flags: *Isd_Arg_Flags, s: *Cc_State) -> bool { xl_fatal("unsupported: x86 regcall"); return true; }
CC_X86_32_VectorCall :: (val_no: *u32, val_vt: *MVT, loc_vt: *MVT, loc_info: *CC_Loc_Info, flags: *Isd_Arg_Flags, s: *Cc_State) -> bool { xl_fatal("unsupported: vectorcall"); return true; }
CC_X86_64_VectorCall :: (val_no: *u32, val_vt: *MVT, loc_vt: *MVT, loc_info: *CC_Loc_Info, flags: *Isd_Arg_Flags, s: *Cc_State) -> bool { xl_fatal("unsupported: vectorcall"); return true; }
// CC_X86_AnyReg_Error
CC_X86_AnyReg_Error :: (val_no: *u32, val_vt: *MVT, loc_vt: *MVT, loc_info: *CC_Loc_Info, flags: *Isd_Arg_Flags, s: *Cc_State) -> bool {
    xl_fatal("The AnyReg calling convention is only supported by the stackmap and patchpoint intrinsics.");
    return true;
}
CC_X86_Intr :: (val_no: *u32, val_vt: *MVT, loc_vt: *MVT, loc_info: *CC_Loc_Info, flags: *Isd_Arg_Flags, s: *Cc_State) -> bool { xl_fatal("unsupported: x86_intrcc"); return true; }

// CC_X86_64_Pointer
CC_X86_64_Pointer :: (val_no: *u32, val_vt: *MVT, loc_vt: *MVT, loc_info: *CC_Loc_Info, flags: *Isd_Arg_Flags, s: *Cc_State) -> bool {
    if loc_vt.* != .i64 { loc_vt.* = .i64; loc_info.* = .ZExt; }
    return false;
}

// CC_X86_64_I128: both i64 halves in two consecutive GPRs, or both on the stack (16-byte aligned).
CC_X86_64_I128 :: (val_no: *u32, val_vt: *MVT, loc_vt: *MVT, loc_info: *CC_Loc_Info, flags: *Isd_Arg_Flags, s: *Cc_State) -> bool {
    array_add(*s.pending_locs, cc_val_assign_pending(val_no.*, val_vt.*, loc_vt.*, loc_info.*));
    if !isd_arg_flags_is_in_consecutive_regs_last(flags.*) return true;
    REGS :: u16.[X86.RDI, X86.RSI, X86.RDX, X86.RCX, X86.R8, X86.R9];
    n := s.pending_locs.count;
    assert(n == 2, "CC_X86_64_I128: should have two parts");
    allocated := cc_allocate_reg_block(s, REGS, n);
    if allocated.count {
        cc_convert_to_reg(*s.pending_locs[0], allocated[0]);
        cc_convert_to_reg(*s.pending_locs[1], allocated[1]);
    } else {
        off := cc_allocate_stack(s, 16, 16);
        cc_convert_to_mem(*s.pending_locs[0], off);
        cc_convert_to_mem(*s.pending_locs[1], off + 8);
    }
    cc_add_loc(s, s.pending_locs[0]);
    cc_add_loc(s, s.pending_locs[1]);
    s.pending_locs.count = 0;
    return true;
}
