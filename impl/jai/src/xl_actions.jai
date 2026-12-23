// TargetLowering queries in the codegen's numbering (LLVM's ISD::NodeType and MVT::SimpleValueType, cgt_isd.jai /
// cgt_vt.jai), answered from the action tables of x86_lowering.jai (which use the TTI's private ISD_* / MVT_*
// encoding). Ports the inline getters of llvm/include/llvm/CodeGen/TargetLowering.h: getOperationAction,
// isOperationLegal(OrCustom), getLoadExtAction, getTruncStoreAction, getCondCodeAction, getTypeAction,
// getTypeToTransformTo, getRegisterType, getNumRegisters, isTypeLegal, getTypeToPromoteTo.
//
// LegalizeAction values are LA_* (x86_lowering.jai): Legal, Promote, Expand, LibCall, Custom.
// TypeLegalizeAction values are TA_*.

// Fail loudly: lowering hit something LLVM would report_fatal_error on (or we don't support yet).
xl_fatal :: (msg: string) {
    print_to_stderr :: (s: string) { write_string(s, to_standard_error = true); }
    print_to_stderr(tprint("LLVM ERROR: %\n", msg));
    fatal_cleanup();
    exit(1);
}

xl_to_tti_mvt :: inline (vt: MVT) -> u32 { if mvt_is_extended(vt) return 0; return LLVM_MVT_TO_TTI_MVT[cast(s64) vt]; }

// the ordinal of a simple MVT's TTI MVT (-1: none)
xl_vt_ord :: inline (st: *X86_Lowering, vt: MVT) -> s32 { return st.vt_ord[cast(s64) vt]; }

xl_tti_to_mvt_table: [..] MVT;
xl_from_tti_mvt :: (m: u32) -> MVT {
    if xl_tti_to_mvt_table.count == 0 {
        for MVT_ALL {
            o := xl_ord(it);
            while xl_tti_to_mvt_table.count <= o array_add(*xl_tti_to_mvt_table, cast(MVT) 0);
        }
        for LLVM_MVT_TO_TTI_MVT {
            if it == 0 continue;
            o := xl_ord(it);
            if o >= 0 xl_tti_to_mvt_table[o] = cast(MVT) it_index;
        }
    }
    o := xl_ord(m);
    if o < 0 return cast(MVT) 0;
    return xl_tti_to_mvt_table[o];
}

// TargetLoweringBase::getOperationAction. Target opcodes (>= ISD::BUILTIN_OP_END) are Custom.
xl_operation_action :: (st: *X86_Lowering, op: u32, vt: MVT) -> u8 {
    if mvt_is_extended_or_invalid(vt) return LA_EXPAND;
    if op >= XL_ISD_BUILTIN_OP_END return LA_CUSTOM;
    t := XL_ISD_TO_TTI[op];
    if t == 0xFFFF_FFFF return LA_LEGAL;
    o := xl_vt_ord(st, vt);
    if o < 0 return LA_LEGAL;
    // xl_op_action(st, t, m) with the ordinal known
    if isd_is_target(t) return LA_CUSTOM;
    m := LLVM_MVT_TO_TTI_MVT[cast(s64) vt];
    if m == MVT_i2 || m == MVT_i4 return LA_EXPAND;
    return st.op_actions[cast(s64) o * ISD_COUNT + t];
}
mvt_is_extended_or_invalid :: inline (vt: MVT) -> bool { return cast(s64) vt == 0 || mvt_is_extended(vt); }

xl_is_operation_legal :: (st: *X86_Lowering, op: u32, vt: MVT) -> bool {
    return xl_is_type_legal(st, vt) && xl_operation_action(st, op, vt) == LA_LEGAL;
}
xl_is_operation_legal_or_custom :: (st: *X86_Lowering, op: u32, vt: MVT) -> bool {
    a := xl_operation_action(st, op, vt);
    return (vt == .Other || xl_is_type_legal(st, vt)) && (a == LA_LEGAL || a == LA_CUSTOM);
}
xl_is_operation_legal_or_promote :: (st: *X86_Lowering, op: u32, vt: MVT) -> bool {
    a := xl_operation_action(st, op, vt);
    return (vt == .Other || xl_is_type_legal(st, vt)) && (a == LA_LEGAL || a == LA_PROMOTE);
}
xl_is_operation_legal_or_custom_or_promote :: (st: *X86_Lowering, op: u32, vt: MVT) -> bool {
    a := xl_operation_action(st, op, vt);
    return (vt == .Other || xl_is_type_legal(st, vt)) && (a == LA_LEGAL || a == LA_CUSTOM || a == LA_PROMOTE);
}
xl_is_operation_expand :: (st: *X86_Lowering, op: u32, vt: MVT) -> bool {
    return !xl_is_type_legal(st, vt) || xl_operation_action(st, op, vt) == LA_EXPAND;
}

// getLoadExtAction(ExtType, ValVT, MemVT)
xl_load_ext_action_mvt :: (st: *X86_Lowering, ext: u32, val_vt: MVT, mem_vt: MVT) -> u8 {
    if ext == 0 return LA_LEGAL;   // NON_EXTLOAD
    if mvt_is_extended(val_vt) || mvt_is_extended(mem_vt) return LA_EXPAND;
    return xl_load_ext_action(st, XL_LOADEXT_TO_TTI[ext], xl_to_tti_mvt(val_vt), xl_to_tti_mvt(mem_vt));
}
xl_is_load_ext_legal :: (st: *X86_Lowering, ext: u32, val_vt: MVT, mem_vt: MVT) -> bool {
    return xl_is_type_legal(st, val_vt) && xl_load_ext_action_mvt(st, ext, val_vt, mem_vt) == LA_LEGAL;
}
xl_trunc_store_action_mvt :: (st: *X86_Lowering, val_vt: MVT, mem_vt: MVT) -> u8 {
    if mvt_is_extended(val_vt) || mvt_is_extended(mem_vt) return LA_EXPAND;
    return xl_trunc_store_action(st, xl_to_tti_mvt(val_vt), xl_to_tti_mvt(mem_vt));
}
xl_is_trunc_store_legal :: (st: *X86_Lowering, val_vt: MVT, mem_vt: MVT) -> bool {
    return xl_is_type_legal(st, val_vt) && xl_trunc_store_action_mvt(st, val_vt, mem_vt) == LA_LEGAL;
}
// getCondCodeAction(CC, VT)
xl_cond_code_action :: (st: *X86_Lowering, cc: u32, vt: MVT) -> u8 {
    t := XL_CC_TO_TTI[cc];
    if t == 0xFFFF_FFFF return LA_LEGAL;
    found, a := table_find(*st.cond_code, ((cast(u64) t) << 32) | cast(u64) xl_ord(xl_to_tti_mvt(vt)));
    return ifx found then a else LA_LEGAL;
}
xl_is_cond_code_legal :: (st: *X86_Lowering, cc: u32, vt: MVT) -> bool { return xl_cond_code_action(st, cc, vt) == LA_LEGAL; }

// getTypeToPromoteTo (the AddPromotedToType map, else the next larger legal type the op is legal for)
xl_type_to_promote_to :: (st: *X86_Lowering, op: u32, vt: MVT) -> MVT {
    assert(xl_operation_action(st, op, vt) == LA_PROMOTE);
    t := XL_ISD_TO_TTI[op];
    found, to := table_find(*st.promote_to, ((cast(u64) t) << 32) | cast(u64) xl_ord(xl_to_tti_mvt(vt)));
    if found return xl_from_tti_mvt(to);
    assert(mvt_is_integer(vt) || mvt_is_floating_point(vt), "Cannot autopromote this type, add it with AddPromotedToType.");
    nvt := cast(s64) vt;
    while true {
        nvt += 1;
        assert(nvt <= cast(s64) MVT.LAST_VALUETYPE, "Didn't find type to promote to!");
        m := cast(MVT) nvt;
        if mvt_is_integer(m) != mvt_is_integer(vt) || mvt_is_vector(m) != mvt_is_vector(vt) continue;
        if xl_is_type_legal(st, m) && xl_operation_action(st, op, m) != LA_PROMOTE return m;
    }
    return vt;
}

// ---------------------------------------------------------------- types

xl_is_type_legal :: (st: *X86_Lowering, vt: MVT) -> bool {
    if mvt_is_extended(vt) return false;
    m := xl_to_tti_mvt(vt);
    if m == 0 return false;
    o := xl_ord(m);
    return o >= 0 && st.reg_class[o];
}
// getTypeAction for simple types (extended EVTs come with LegalizeTypes' EVT support)
xl_type_action_mvt :: (st: *X86_Lowering, vt: MVT) -> s64 {
    // getTypeConversion for an extended integer: promote to the round type first (never a legal type here)
    if mvt_is_extended(vt) return TA_PROMOTE_INTEGER;
    o := xl_vt_ord(st, vt);
    if o < 0 xl_fatal(tprint("unsupported: type action for MVT %", cast(s64) vt));
    return st.type_action[o];
}
xl_type_to_transform_to_mvt :: (st: *X86_Lowering, vt: MVT) -> MVT {
    if mvt_is_extended(vt) {
        // getTypeConversion: "first promote to a power-of-two size, then expand if necessary"; avoid multi-step
        // promotion (i4 -> i8 directly is a simple type; extended widths round up to a simple one)
        nvt := evt_round_integer_type(vt);
        if mvt_is_extended(nvt) xl_fatal(tprint("unsupported: integer type % wider than i512", mvt_name(vt)));
        if xl_type_action_mvt(st, nvt) == TA_PROMOTE_INTEGER return xl_type_to_transform_to_mvt(st, nvt);
        return nvt;
    }
    o := xl_vt_ord(st, vt);
    if o < 0 xl_fatal(tprint("unsupported: type transform for MVT %", cast(s64) vt));
    return xl_from_tti_mvt(st.transform_to[o]);
}
// getRegisterType(MVT) / getNumRegisters(MVT)
xl_register_type :: (st: *X86_Lowering, vt: MVT) -> MVT {
    // getRegisterType(Context, EVT) for an extended integer: the register type of what it transforms to
    if mvt_is_extended(vt) return xl_register_type(st, xl_type_to_transform_to_mvt(st, vt));
    o := xl_vt_ord(st, vt);
    if o < 0 xl_fatal(tprint("unsupported: register type for MVT %", cast(s64) vt));
    return xl_from_tti_mvt(st.register_type[o]);
}
xl_num_registers :: (st: *X86_Lowering, vt: MVT) -> u32 {
    if mvt_is_extended(vt) {
        // getNumRegisters(Context, EVT): ceil(bits / register width)
        rbits := mvt_size_in_bits(xl_register_type(st, vt));
        return (mvt_size_in_bits(vt) + rbits - 1) / rbits;
    }
    o := xl_vt_ord(st, vt);
    if o < 0 xl_fatal(tprint("unsupported: register count for MVT %", cast(s64) vt));
    return st.num_registers[o];
}
