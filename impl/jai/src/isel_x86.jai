// X86DAGToDAGISel: the X86 parts of instruction selection — Select's custom cases, the node predicates,
// complex patterns and SDNodeXForms that X86GenDAGISel.inc's matcher table calls (CheckNodePredicate,
// CheckComplexPattern, RunSDNodeXForm, getValueTypeForHwMode), and Pre/PostprocessISelDAG.
// Ported from llvm/lib/Target/X86/X86ISelDAGToDAG.cpp and the C++ bodies in X86GenDAGISel.inc (LLVM 23.1.5).
// Vector/AVX-512/AMX-only paths stop with "unsupported" (fail loudly) until they are ported.

// HwMode for x86-64 is 1 (getValueTypeForHwMode: both indices give i64)
isel_value_type_for_hw_mode :: (index: u8) -> MVT { return x86_value_type_for_hw_mode(index, 1); }

// ---------------------------------------------------------------- small helpers

isel_get_i8_imm :: (st: *Isel_State, v: s64, at: u32) -> SDValue { return isel_get_signed_target_constant(st.dag, v, at, .i8); }
isel_get_i32_imm :: (st: *Isel_State, v: s64, at: u32) -> SDValue { return isel_get_signed_target_constant(st.dag, v, at, .i32); }
isel_get_i64_imm :: (st: *Isel_State, v: s64, at: u32) -> SDValue { return isel_get_signed_target_constant(st.dag, v, at, .i64); }

isel_mem_vt :: inline (dag: *Sel_Dag, n: u32) -> MVT { return dag.n_mem_vt[n]; }
isel_store_size :: inline (vt: MVT) -> u64 { return (mvt_size_in_bits(vt) + 7) / 8; }
// MemSDNode::getAlign: commonAlignment(base align, offset)
isel_mem_align :: (dag: *Sel_Dag, n: u32) -> u64 {
    m := sd_mmo(dag, n);
    a := m.align;
    if m.offset != 0 {
        off := cast,no_check(u64) m.offset;
        low := off & (~off + 1);   // largest power of two dividing the offset
        if low < a a = low;
    }
    return a;
}
// MemSDNode::isSimple: not volatile and not atomic (ordering NotAtomic = 0)
isel_mem_is_simple :: (dag: *Sel_Dag, n: u32) -> bool {
    m := sd_mmo(dag, n);
    return (m.flags & SD_MMO_VOLATILE) == 0 && m.ordering == 0;
}
isel_mem_is_non_temporal :: (dag: *Sel_Dag, n: u32) -> bool { return (sd_mmo(dag, n).flags & SD_MMO_NONTEMPORAL) != 0; }
isel_scalar_type :: (vt: MVT) -> MVT { return ifx mvt_is_vector(vt) then mvt_vector_element_type(vt) else vt; }

isel_is_power_of_2_64 :: (x: u64) -> bool { return x != 0 && (x & (x - 1)) == 0; }
isel_is_int_n :: (n: u32, x: s64) -> bool { lim := (cast(s64) 1) << (n - 1); return x >= -lim && x < lim; }
isel_is_uint_n :: (n: u32, x: s64) -> bool { if x < 0 return false; return n >= 64 || x < ((cast(s64) 1) << n); }
isel_countr_one :: (x: u64) -> u32 { c: u32 = 0; v := x; while v & 1 { c += 1; v >>= 1; } return c; }
isel_countr_zero :: (x: u64, bits: u32) -> u32 { if x == 0 return bits; c: u32 = 0; v := x; while !(v & 1) { c += 1; v >>= 1; } return c; }
isel_is_mask_64 :: (x: u64) -> bool { return x != 0 && ((x + 1) & x) == 0; }

isel_cc_is_unsigned_int :: (cc: u32) -> bool {
    return cc == ISD.SETUGT || cc == ISD.SETUGE || cc == ISD.SETULT || cc == ISD.SETULE;
}

// ConstantFPSDNode value tests (via the IR constant)
isel_fp_is_pos_zero :: (dag: *Sel_Dag, n: u32) -> bool { return apf_is_pos_zero(apf_from_const(sd_const_fp_value(dag, n))); }
isel_fp_is_neg_zero :: (dag: *Sel_Dag, n: u32) -> bool { return apf_is_neg_zero(apf_from_const(sd_const_fp_value(dag, n))); }
isel_fp_is_one :: (dag: *Sel_Dag, n: u32) -> bool { return apf_is_exactly_one(apf_from_const(sd_const_fp_value(dag, n))); }
// APFloat::isMinusOne
isel_fp_is_minus_one :: (dag: *Sel_Dag, n: u32) -> bool {
    g := apf_from_const(sd_const_fp_value(dag, n));
    m1 := fp_from_integer(g.k, .[0xFFFF_FFFF_FFFF_FFFF], 64, true);
    for apf_words(*g) if it != m1[it_index] return false;
    return true;
}

// mayUseCarryFlag (X86ISelDAGToDAG.cpp)
isel_x86_may_use_carry_flag :: (cc: u32) -> bool {
    if cc == {
        // Comparisons which don't examine the CF flag.
        case X86.COND_O; #through; case X86.COND_NO; #through; case X86.COND_E; #through; case X86.COND_NE; #through;
        case X86.COND_S; #through; case X86.COND_NS; #through; case X86.COND_P; #through; case X86.COND_NP; #through;
        case X86.COND_L; #through; case X86.COND_GE; #through; case X86.COND_G; #through; case X86.COND_LE;
            return false;
    }
    // Anything else: assume conservatively.
    return true;
}

// hasNoCarryFlagUses: no user of the flags value examines CF. The CopyToReg(EFLAGS) path needs the condition
// codes of selected users (getCondFromNode); it answers conservatively (false) for now.
isel_x86_has_no_carry_flag_uses :: (st: *Isel_State, flags: SDValue) -> bool {
    dag := st.dag;
    u := dag.n_first_use[flags.node];
    while u != SD_NULL_NODE {
        defer u = dag.uses[u].next;
        // Only check things that use the flags.
        if dag.uses[u].res != flags.res continue;
        user := dag.uses[u].user;
        if user == SD_NULL_NODE return false;
        cc_op_no: u32;
        uo := isel_opcode(dag, user);
        if uo == {
            case X86ISD.SETCC;       cc_op_no = 0;
            case X86ISD.SETCC_CARRY; cc_op_no = 0;
            case X86ISD.CMOV;        cc_op_no = 2;
            case X86ISD.BRCOND;      cc_op_no = 2;
            case ISD.CopyToReg;
                // Only examine CopyToReg uses that copy to EFLAGS.
                if isel_register_of(dag, isel_operand(dag, user, 1).node) != X86.EFLAGS return false;
                fu := dag.n_first_use[user];
                while fu != SD_NULL_NODE {
                    defer fu = dag.uses[fu].next;
                    if dag.uses[fu].res != 1 continue;
                    fuser := dag.uses[fu].user;
                    if !isel_is_machine_node(dag, fuser) return false;
                    if isel_x86_may_use_carry_flag(isel_x86_cond_from_node(dag, fuser)) return false;
                }
                continue;   // This CopyToReg is ok.
            case; return false;   // Something unusual. Be conservative.
        }
        cc := cast(u32) isel_constant_zext(dag, isel_operand(dag, user, cc_op_no).node);
        if isel_x86_may_use_carry_flag(cc) return false;
    }
    return true;
}

// ---------------------------------------------------------------- CheckPatternPredicate

x86_isel_check_pattern_predicate :: (st: *Isel_State, pred_no: u32) -> bool {
    return x86_check_pattern_predicate(st.sub, pred_no);
}

// ---------------------------------------------------------------- CheckNodePredicate (X86GenDAGISel.inc)

x86_isel_check_node_predicate :: (st: *Isel_State, op: SDValue, pred_no: u32) -> bool {
    dag := st.dag;
    n := op.node;
    if pred_no == {
      case 1;  return sd_load_ext_type(dag, n) == ISD.NON_EXTLOAD;                         // load
      case 2;  return sd_indexed_mode(dag, n) == ISD.UNINDEXED;                            // unindexedload
      case 6;  return sd_indexed_mode(dag, n) == ISD.UNINDEXED;                            // unindexedstore
      case 7;  return !sd_is_trunc_store(dag, n);                                          // store
      case 8;  return sd_has_one_use(dag, n);                                              // *_su
      case 9;  return !isel_x86_should_avoid_immediate_inst_forms_for_size(st, n);         // *relocImm*_su
      case 10; #through;                                                                   // memop
      case 76; return isel_has_sse_unaligned_mem(st) || isel_mem_align(dag, n) >= isel_store_size(isel_mem_vt(dag, n));   // memopf128
      case 11; #through; case 13;                                                          // loadi32, loadi16
        ext := sd_load_ext_type(dag, n);
        if ext == ISD.NON_EXTLOAD return true;
        min_align: u64 = ifx pred_no == 11 then cast(u64) 4 else 2;
        if ext == ISD.EXTLOAD return isel_mem_align(dag, n) >= min_align && isel_mem_is_simple(dag, n);
        return false;
      case 12; return isel_fp_is_pos_zero(dag, n);                                         // fp*imm0
      case 16; return !(isel_is_constant(dag, isel_operand(dag, n, 1).node) && isel_constant_zext(dag, isel_operand(dag, n, 1).node) == 0);   // vextract*_extract
      case 17; return isel_mem_vt(dag, n) == .i16;
      case 18; return isel_mem_vt(dag, n) == .i32;
      case 19;                                                                             // loadi8
        ext := sd_load_ext_type(dag, n);
        return ext == ISD.NON_EXTLOAD || ext == ISD.EXTLOAD || ext == ISD.ZEXTLOAD;
      case 20; return isel_mem_is_simple(dag, n);                                          // simple_load
      case 21; return !isel_x86_should_avoid_immediate_inst_forms_for_size(st, n);         // i64immSExt32_su
      case 22; return isel_mem_align(dag, n) >= 16;
      case 24; return !isel_cc_is_unsigned_int(sd_cond_code(dag, isel_operand(dag, n, 2)));
      case 25; return isel_cc_is_unsigned_int(sd_cond_code(dag, isel_operand(dag, n, 2)));
      case 14; return sd_has_one_use(dag, n) && !isel_cc_is_unsigned_int(sd_cond_code(dag, isel_operand(dag, n, 2)));
      case 15; return sd_has_one_use(dag, n) && isel_cc_is_unsigned_int(sd_cond_code(dag, isel_operand(dag, n, 2)));
      case 26; return isel_is_int_n(32, sd_const_sext(dag, n));                            // i64immSExt32
      case 27; return isel_mem_vt(dag, n) == .i8;
      case 28; return isel_mem_vt(dag, n) == .i64;
      case 29; return isel_x86_is_unneeded_shift_mask(st, n, 5);                           // shiftMask32
      case 30; return isel_x86_is_sext_absolute_symbol_ref(st, 32, n);
      case 31; return isel_mem_align(dag, n) >= 32;
      case 32; return sd_load_ext_type(dag, n) == ISD.EXTLOAD;                             // extload
      case 33; return isel_x86_is_unneeded_shift_mask(st, n, 6);
      case 35; return isel_mem_align(dag, n) >= 64;
      case 37; return sd_load_ext_type(dag, n) == ISD.ZEXTLOAD;                            // zextload
      case 38; return isel_x86_has_no_carry_flag_uses(st, SDValue.{n, 1});                 // X86add_flag_nocf
      case 40; return isel_scalar_type(isel_mem_vt(dag, n)) == .i8;
      case 42; return isel_mem_is_non_temporal(dag, n);                                    // nontemporalstore
      case 43; return isel_mem_vt(dag, n) == .f32;
      case 44; return isel_scalar_type(isel_mem_vt(dag, n)) == .i16;
      case 47; return isel_mem_align(dag, n) >= isel_store_size(isel_mem_vt(dag, n));     // alignedloadf128
      case 48; return isel_mem_align(dag, n) >= isel_store_size(isel_mem_vt(dag, n));     // alignednontemporalstore
      case 49; return isel_mem_is_non_temporal(dag, n);                                    // nontemporalload
      case 50; return isel_scalar_type(isel_mem_vt(dag, n)) == .i32;
      case 52; return isel_mem_vt(dag, n) == .f64;
      case 54; return sd_load_ext_type(dag, n) == ISD.NON_EXTLOAD;                         // atomic_load_nonext
      case 55; return isel_is_int_n(8, sd_const_sext(dag, n));                             // i16immSExt8 & co
      case 56; return sd_load_ext_type(dag, n) == ISD.SEXTLOAD;                            // sextload
      case 57; return isel_x86_is_unneeded_shift_mask(st, n, 4);
      case 60; return sd_is_trunc_store(dag, n);                                           // truncstore
      case 61; return isel_scalar_type(isel_mem_vt(dag, n)) == .i8;
      case 64; return isel_scalar_type(isel_mem_vt(dag, n)) == .f16;
      case 65; return isel_x86_is_unneeded_shift_mask(st, n, 3);
      case 66; return isel_x86_has_no_carry_flag_uses(st, SDValue.{n, 0});                 // X86lock_add_nocf
      case 67; return isel_scalar_type(isel_mem_vt(dag, n)) == .f32;
      case 68; return isel_x86_only_uses_zero_flag(st, SDValue.{n, 1});
      case 70; return isel_x86_is_sext_absolute_symbol_ref(st, 8, n);
      case 71; return isel_mem_is_simple(dag, n);                                          // simple_store
      case 72; return isel_scalar_type(isel_mem_vt(dag, n)) == .i16;
      case 74;                                                                             // def32
        o := isel_opcode(dag, n);
        if o == ISD.TRUNCATE || o == X86.EXTRACT_SUBREG || o == ISD.CopyFromReg || o == ISD.AssertSext ||
           o == ISD.AssertZext || o == ISD.AssertAlign || o == ISD.FREEZE return false;
        if o == X86ISD.BSF || o == X86ISD.BSR {
            op0 := isel_operand(dag, n, 0);
            oo := isel_opcode(dag, op0.node);
            if oo != ISD.UNDEF && oo != ISD.POISON && !isel_is_constant(dag, op0.node) return false;
        }
        return true;
      case 75; return sd_has_n_uses_of_value(dag, n, 2, 0);                                // and_du
      case 78; return isel_mem_vt(dag, n) == .i1;
      case 79; return isel_mem_vt(dag, n) == .f32;
      case 80;                                                                             // CommutableCMPCC
        imm := isel_constant_zext(dag, n) & 7;
        return imm == 0 || imm == 3 || imm == 4 || imm == 7;
      case 81;                                                                             // or_disjoint
        return (dag.n_flags[n] & SDF_DISJOINT) != 0 || sd_have_no_common_bits_set(dag, isel_operand(dag, n, 0), isel_operand(dag, n, 1));
      case 82; imm := sd_const_sext(dag, n); return isel_is_mask_64(cast,no_check(u64) imm) && !isel_is_uint_n(32, imm);   // AndMask64
      case 83; return isel_mem_vt(dag, n) == .f64;
      case 84; return isel_scalar_type(isel_mem_vt(dag, n)) == .i32;
      case 86; return isel_mem_vt(dag, n) == .i32;
      case 87; return isel_mem_vt(dag, n) == .i64;
      case 88; return isel_fp_is_pos_zero(dag, n);
      case 89; return isel_fp_is_one(dag, n);
      case 90; return isel_fp_is_neg_zero(dag, n);
      case 91; return isel_fp_is_minus_one(dag, n);
      case 92; imm := sd_const_sext(dag, n); return !isel_is_int_n(32, imm) && isel_is_power_of_2_64(cast,no_check(u64) imm);   // BTCBTSMask64
      case 93; return isel_is_uint_n(32, sd_const_sext(dag, n));                           // i64immZExt32
      case 94; return !isel_value_use_empty(dag, SDValue.{n, 0}) && isel_x86_has_no_carry_flag_uses(st, SDValue.{n, 1});   // X86sub_flag_nocf
      case 95; return isel_mem_vt(dag, n) == .f80;
      case 96; return false;   // upper half of each element known zero: MaskedValueIsZero needs known bits (FIXME)
      case 97; return false;   // upper elements known zero: MaskedVectorIsZero needs known bits (FIXME)
      case 98; return sd_const_sext(dag, n) <= 3;                                          // PrefetchWLevel
      case 99; imm := sd_const_sext(dag, n); return imm >= 0xff00 && imm <= 0xffff;        // immff00_ffff
      case 100; imm := sd_const_sext(dag, n); return !isel_is_uint_n(32, imm) && !isel_is_int_n(32, imm) && isel_is_power_of_2_64(~cast,no_check(u64) imm);   // BTRMask64
      case 101; return x86_check_tcret_enough_regs(st, n);                                  // X86tcret_enough_regs
      case 102;                                                                            // extloadi64i32
        if sd_load_ext_type(dag, n) != ISD.EXTLOAD return false;
        if isel_mem_vt(dag, n) == .i32 return true;
        return isel_mem_align(dag, n) >= 4 && isel_mem_is_simple(dag, n);
      case 103; return isel_mem_vt(dag, n) == .v2i64;
      case 104; return isel_mem_vt(dag, n) == .v4i32;
      case 105;                                                                            // anyext_sdiv
        op0 := isel_operand(dag, n, 0);
        return isel_opcode(dag, op0.node) == ISD.SDIVREM && op0.res == 1;
      case 106; has_cr, _ := isel_absolute_symbol_range(sd_global(dag, n)); return !has_cr;   // globalAddrNoAbsSym
    }
    isel_fatal(tprint("unsupported: X86 node predicate % (vector/AVX-512 forms are not ported)", pred_no));
    return false;
}

x86_isel_check_node_predicate_with_operands :: (st: *Isel_State, op: SDValue, pred_no: u32, operands: [] SDValue) -> bool {
    isel_fatal(tprint("unsupported: X86 node predicate with operands %", pred_no));
    return false;
}

isel_value_use_empty :: (dag: *Sel_Dag, v: SDValue) -> bool { return !isel_has_any_use_of_value(dag, v.node, v.res); }

// shouldAvoidImmediateInstFormsForSize (X86ISelDAGToDAG.cpp): with optsize/minsize, an immediate with more than
// one real use is materialized in a register instead of being folded into each instruction
isel_x86_should_avoid_immediate_inst_forms_for_size :: (st: *Isel_State, n: u32) -> bool {
    if !st.sub.opt_for_size return false;
    dag := st.dag;
    use_count := 0;
    for user: isel_users(dag, n) {
        if use_count >= 2 break;
        uo := isel_opcode(dag, user);
        if isel_is_machine_opcode(uo) { use_count += 1; continue; }
        if uo == ISD.STORE && isel_operand(dag, user, 1).node == n { use_count += 1; continue; }
        if isel_num_operands(dag, user) != 2 continue;
        o := isel_opcode(dag, n);
        if o == ISD.Constant || o == ISD.TargetConstant {
            c := sd_const_sext(dag, n);
            if c >= -128 && c <= 127 continue;
        }
        if uo == X86ISD.ADD || uo == ISD.ADD || uo == X86ISD.SUB || uo == ISD.SUB {
            other := isel_operand(dag, user, 0);
            if other.node == n other = isel_operand(dag, user, 1);
            if isel_opcode(dag, other.node) == ISD.CopyFromReg {
                r := isel_operand(dag, other.node, 1);
                if isel_opcode(dag, r.node) == ISD.Register {
                    reg := sd_reg(dag, r.node);
                    if reg == X86.ESP || reg == X86.RSP continue;
                }
            }
        }
        use_count += 1;
    }
    return use_count > 1;
}

// isUnneededShiftMask: the AND mask (with the input's known-zero bits) keeps at least the low Width bits
isel_x86_is_unneeded_shift_mask :: (st: *Isel_State, n: u32, width: u32) -> bool {
    val := isel_constant_zext(st.dag, isel_operand(st.dag, n, 1).node);
    if isel_countr_one(val) >= width return true;
    mask := val | sd_compute_known_bits(st.dag, isel_operand(st.dag, n, 0)).zero;
    return isel_countr_one(mask) >= width;
}

// X86::getCondSrcNoFromDesc + getCondFromNode: the condition code operand of a selected JCC / SETCC / CMOV (the
// opcode-name test stands in for X86::isJCC / isSETCC / isSETZUCC / isCMOVCC / isCFCMOVCC / isCCMPCC / isCTESTCC)
isel_x86_cond_from_node :: (dag: *Sel_Dag, n: u32) -> u32 {
    opc := isel_machine_opc(dag, n);
    name := x86_opcode_name(opc);
    if !(begins_with(name, "JCC") || begins_with(name, "SETCC") || begins_with(name, "SETZUCC") || begins_with(name, "CMOV") ||
         begins_with(name, "CFCMOV") || begins_with(name, "CCMP") || begins_with(name, "CTEST")) return X86.COND_INVALID;
    cond_no := mcid_num_operands(opc) - mcid_num_defs(opc) - 1;
    return cast(u32) isel_constant_zext(dag, isel_operand(dag, n, cond_no).node);
}

// X86DAGToDAGISel::onlyUsesZeroFlag
isel_x86_only_uses_zero_flag :: (st: *Isel_State, flags: SDValue) -> bool {
    dag := st.dag;
    u := dag.n_first_use[flags.node];
    while u != SD_NULL_NODE {
        defer u = dag.uses[u].next;
        if dag.uses[u].res != flags.res continue;
        user := dag.uses[u].user;
        // Only examine CopyToReg uses that copy to EFLAGS.
        if isel_opcode(dag, user) != ISD.CopyToReg || isel_register_of(dag, isel_operand(dag, user, 1).node) != X86.EFLAGS return false;
        fu := dag.n_first_use[user];
        while fu != SD_NULL_NODE {
            defer fu = dag.uses[fu].next;
            if dag.uses[fu].res != 1 continue;
            fuser := dag.uses[fu].user;
            if !isel_is_machine_node(dag, fuser) return false;
            cc := isel_x86_cond_from_node(dag, fuser);
            if cc != X86.COND_E && cc != X86.COND_NE return false;
        }
    }
    return true;
}

// GlobalValue::getAbsoluteSymbolRange: the range of !absolute_symbol (only a GlobalObject has it, not an alias)
isel_absolute_symbol_range :: (gv: Value_Id) -> bool, Const_Range {
    none: Const_Range;
    k := vkind(gv);
    if k != .GLOBAL_VAR && k != .FUNCTION && k != .IFUNC return false, none;
    md := get_metadata(gv, md_fixed("absolute_symbol"));
    if md == NONE return false, none;
    return true, cr_from_range_md(md);
}

// X86DAGToDAGISel::isSExtAbsoluteSymbolRef
isel_x86_is_sext_absolute_symbol_ref :: (st: *Isel_State, width: u32, n_in: u32) -> bool {
    dag := st.dag;
    n := n_in;
    if isel_opcode(dag, n) == ISD.TRUNCATE n = isel_operand(dag, n, 0).node;
    if isel_opcode(dag, n) != X86ISD.Wrapper return false;
    ga := isel_operand(dag, n, 0).node;
    o := isel_opcode(dag, ga);
    if o != ISD.GlobalAddress && o != ISD.TargetGlobalAddress && o != ISD.GlobalTLSAddress && o != ISD.TargetGlobalTLSAddress
        return false;   // dyn_cast<GlobalAddressSDNode>
    gv := sd_global(dag, ga);
    has_cr, cr := isel_absolute_symbol_range(gv);
    if has_cr {
        bits := cr.lo.bits;
        return ap_sge(cr_smin(cr), ap_from_s64(bits, -(cast(s64) 1 << width))) && ap_slt(cr_smax(cr), ap_from_s64(bits, cast(s64) 1 << width));
    }
    // In the kernel code model, globals are in the negative 2GB of the address space, so globals can be a sign
    // extended 32-bit immediate. In other code models, small globals are in the low 2GB of the address space, so
    // sign extending them is equivalent to zero extending them.
    return x86_code_model() != CM_LARGE && width == 32 && !x86_is_large_global_value(st.sub.st, gv);
}


// ---------------------------------------------------------------- RunSDNodeXForm (X86GenDAGISel.inc)

x86_isel_run_sdnode_xform :: (st: *Isel_State, v: SDValue, xform: u32) -> SDValue {
    dag := st.dag;
    n := v.node;
    if xform == {
      case 2;  return isel_get_i64_imm(st, cast(u8) isel_countr_zero(isel_constant_zext(dag, n), mvt_size_in_bits(isel_value_type(dag, v))), n);   // lowest 1
      case 3;  return isel_get_i8_imm(st, 32 - cast,no_check(s64) isel_constant_zext(dag, n), n);   // ROTL -> ROTR (32)
      case 4;  return isel_get_i8_imm(st, 64 - cast,no_check(s64) isel_constant_zext(dag, n), n);   // ROTL -> ROTR (64)
      case 5;  return isel_get_i32_imm(st, (cast(s64) isel_countr_one(isel_constant_zext(dag, n))) << 8, n);
      case 6;  return isel_get_i8_imm(st, isel_countr_one(isel_constant_zext(dag, n)), n);
      case 7;  return isel_get_i64_imm(st, cast(u8) isel_countr_one(isel_constant_zext(dag, n)), n);   // lowest 0
      case 8;  return isel_get_i32_imm(st, cast(s64) cast(u32) (isel_constant_zext(dag, n) & 0xFFFF_FFFF), n);   // low 32 bits
      case 12;                                                                                        // GetOppositeBranchCondition
        cc := isel_constant_zext(dag, n);
        return isel_get_signed_target_constant(dag, cast(s64) (cc ^ 1), n, .i8);
      case 13; return isel_get_i8_imm(st, cast(s64) cast(u8) (isel_constant_zext(dag, n) * 2), n);
      case 16; return isel_get_i8_imm(st, cast(s64) cast(u8) (isel_constant_zext(dag, n) * 8), n);
      case 17; return isel_get_i8_imm(st, cast(s64) cast(u8) (isel_constant_zext(dag, n) * 4), n);
      case 25; return isel_get_i8_imm(st, cast(s64) ((isel_constant_zext(dag, n) & 0xff) ^ 0xff), n);
      case 26; return isel_get_i8_imm(st, cast(s64) ((isel_constant_zext(dag, n) & 0x0f) ^ 0x0f), n);
      case 33; return isel_get_i8_imm(st, cast(s64) ((isel_constant_zext(dag, n) & 0x03) ^ 0x03), n);
      case 34; imm := cast(u8) (isel_constant_zext(dag, n) & 0xff); return isel_get_i8_imm(st, cast(s64) cast(u8) ((imm >> 4) | (imm << 4)), n);
      case 35; return isel_get_i8_imm(st, cast(s64) cast(u8) ((isel_constant_zext(dag, n) ^ 0x22) & 0xff), n);
    }
    isel_fatal(tprint("unsupported: X86 SDNodeXForm % (vector forms are not ported)", xform));
    return v;
}

// ---------------------------------------------------------------- CheckComplexPattern (X86GenDAGISel.inc)

x86_isel_check_complex_pattern :: (st: *Isel_State, root: u32, parent: u32, n: SDValue, pattern_no: u32, result: *[..] Isel_Recorded) -> bool {
    next_res := result.count;
    if pattern_no == {
      case 0;
        array_resize(result, next_res + 5);
        return x86_select_addr(st, parent, n, result.*, next_res);
      case 2;
        array_resize(result, next_res + 1);
        return x86_select_reloc_imm(st, n, *result.*[next_res].v);
      case 3;
        array_resize(result, next_res + 5);
        return x86_select_lea64_addr(st, n, result.*, next_res);
      case 4; #through; case 5;
        array_resize(result, next_res + 5);
        return x86_select_lea_addr(st, n, result.*, next_res);
      case 10;
        array_resize(result, next_res + 1);
        return x86_select_mov64_imm32(st, n, *result.*[next_res].v);
    }
    isel_fatal(tprint("unsupported: X86 complex pattern % (NDD/TLS address forms are not ported)", pattern_no));
    return false;
}
