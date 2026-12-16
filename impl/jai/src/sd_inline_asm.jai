// Inline assembly in the SelectionDAG builder: SelectionDAGBuilder::visitInlineAsm with determineConstraints,
// constructOperandInfo, computeConstraintToUse, prepareDAGLevelOperands, getRegistersForValue,
// getAddressForMemoryInput, RegsForValue::AddInlineAsmOperands/getCopyToRegs/getCopyFromRegs
// (llvm/lib/CodeGen/SelectionDAG/SelectionDAGBuilder.cpp), TargetLowering::ParseConstraints / ComputeConstraintToUse
// (TargetLowering.cpp, constraint parsing shared with CodeGenPrepare's cgp_asm_parse_constraints) and the X86 hooks
// getRegForInlineAsmConstraint / LowerAsmOperandForConstraint / getInlineAsmMemConstraint (X86ISelLowering.cpp).
//
// Supported: register classes r/q/l (GR*_NOREX2), tied operands ("0"), i/n immediates, memory (m/o/V and the
// memory choice of multi-letter constraints like "imr"/"g"), indirect outputs, clobbers of {flags}/{dirflag}/
// {fpsr}/{memory}. Everything else (explicit registers, x87/SSE classes, labels, callbr, invoke, multiple
// alternatives) fails loudly.

// InlineAsm::Kind and Extra_* (llvm/IR/InlineAsm.h)
IA_KIND_REG_USE :: 1; IA_KIND_REG_DEF :: 2; IA_KIND_REG_DEF_EARLY_CLOBBER :: 3; IA_KIND_CLOBBER :: 4;
IA_KIND_IMM :: 5; IA_KIND_MEM :: 6; IA_KIND_FUNC :: 7;
IA_EXTRA_HAS_SIDE_EFFECTS :: 1; IA_EXTRA_IS_ALIGN_STACK :: 2; IA_EXTRA_ASM_DIALECT :: 4; IA_EXTRA_MAY_LOAD :: 8;
IA_EXTRA_MAY_STORE :: 16; IA_EXTRA_IS_CONVERGENT :: 32; IA_EXTRA_MAY_UNWIND :: 64;
IA_MEM_CONSTRAINT_M :: 4;   // InlineAsm::ConstraintCode::m
IA_MEM_CONSTRAINT_O :: 5;   // ::o
IA_MEM_CONSTRAINT_V :: 6;   // ::v
IA_OP_FIRST_OPERAND :: 4;   // InlineAsm::Op_FirstOperand

// InlineAsm::Flag
ia_flag :: (kind: u32, num: u32) -> u32 { return (kind & 7) | ((num & 0x1FFF) << 3); }
ia_flag_kind :: (f: u32) -> u32 { return f & 7; }
ia_flag_num_operands :: (f: u32) -> u32 { return (f >> 3) & 0x1FFF; }
ia_flag_set_matching_op :: (f: u32, n: u32) -> u32 { return f | ((n & 0x7FFF) << 16) | (cast(u32) 1 << 31); }
ia_flag_is_matched :: (f: u32) -> bool { return (f >> 31) != 0; }
ia_flag_matched_operand :: (f: u32) -> u32 { return (f >> 16) & 0x7FFF; }
ia_flag_set_reg_class :: (f: u32, rc: u32) -> u32 { return f | (((rc + 1) & 0x3FFF) << 16); }
ia_flag_set_mem_constraint :: (f: u32, c: u32) -> u32 { return f | ((c & 0x7FFF) << 16); }
ia_flag_mem_constraint :: (f: u32) -> u32 { return (f >> 16) & 0x7FFF; }
// isUseOperandTiedToDef
ia_flag_tied_to_def :: (f: u32) -> (bool, u32) {
    if !ia_flag_is_matched(f) return false, 0;
    return true, ia_flag_matched_operand(f);
}

Sdia_Op :: struct {
    using parsed: Cgp_Asm_Op;
    early_clobber: bool;
    vt: MVT = .Other;               // ConstraintVT
    code: string;                   // ConstraintCode
    ctype: u8 = C_UNKNOWN;          // ConstraintType
    call_operand_val: Value_Id = NONE;
    call_sd := SD_NULL;              // CallOperand
    regs: [..] u32;                 // AssignedRegs.Regs
    reg_vt: MVT = .Other;           // AssignedRegs.RegVTs[0]
}

// X86TargetLowering::getRegForInlineAsmConstraint (the supported subset): (physreg or 0, register class or NONE)
sdia_reg_for_constraint :: (code: string, vt: MVT) -> (u32, u32) {
    if code.count == 1 && (code[0] == #char "r" || code[0] == #char "l" || code[0] == #char "q") {
        if vt == .i8 || vt == .i1 return 0, X86.GR8_NOREX2RegClassID;
        if vt == .i16 return 0, X86.GR16_NOREX2RegClassID;
        if vt == .i32 || vt == .f32 return 0, X86.GR32_NOREX2RegClassID;
        if vt != .f80 && !mvt_is_vector(vt) && vt != .Other return 0, X86.GR64_NOREX2RegClassID;
        return 0, NONE;
    }
    if code == "{flags}" return X86.EFLAGS, X86.CCRRegClassID;
    if code == "{dirflag}" return X86.DF, X86.DFCCRRegClassID;
    if code == "{fpsr}" return X86.FPSW, X86.FPCCRRegClassID;
    if code.count > 2 && code[0] == #char "{" {
        // TargetLowering::getRegForInlineAsmConstraint finds the register by its asm name; X86 then resizes a GPR to
        // the operand's type (getX86SubSuperRegister) in GR8/GR16/GR32/GR64.
        name := slice(code, 1, code.count - 2);
        r := sdia_gpr_by_name(name);
        if r == 0 fatal("unsupported: inline asm register constraint '%'", code);
        bits := ifx vt == .Other then sdia_gpr_bits(r) else mvt_size_in_bits(vt);
        if bits == 1 bits = 8;
        if bits != 8 && bits != 16 && bits != 32 && bits != 64 return 0, NONE;
        r64 := sdia_gpr64(r);
        dest := ifx bits == 64 then r64 else x86_get_sub_reg(r64, ifx bits == 8 then cast(u32) X86.sub_8bit else ifx bits == 16 then cast(u32) X86.sub_16bit else X86.sub_32bit);
        if dest == 0 return 0, NONE;
        rc := ifx bits == 8 then cast(u32) X86.GR8RegClassID else ifx bits == 16 then cast(u32) X86.GR16RegClassID else ifx bits == 32 then cast(u32) X86.GR32RegClassID else X86.GR64RegClassID;
        return dest, rc;
    }
    if code.count == 1 && cgp_x86_constraint_type(code) == C_REGISTER_CLASS fatal("unsupported: inline asm register class constraint '%'", code);
    if code.count == 1 && cgp_x86_constraint_type(code) == C_REGISTER fatal("unsupported: inline asm register constraint '%'", code);
    return 0, NONE;
}

sdia_gpr_by_name :: (name: string) -> u32 {
    for r: 1..cast(u32) X86.NUM_TARGET_REGS - 1 {
        if !(x86_rc_contains(X86.GR8RegClassID, r) || x86_rc_contains(X86.GR16RegClassID, r) || x86_rc_contains(X86.GR32RegClassID, r) || x86_rc_contains(X86.GR64RegClassID, r)) continue;
        n := mi_target_reg_name(r);
        if n.count != name.count continue;
        eq := true;
        for k: 0..n.count - 1 {
            a := n[k]; b := name[k];
            if a >= #char "A" && a <= #char "Z" a += 32;
            if b >= #char "A" && b <= #char "Z" b += 32;
            if a != b { eq = false; break; }
        }
        if eq return r;
    }
    return 0;
}
sdia_gpr_bits :: (r: u32) -> u32 {
    if x86_rc_contains(X86.GR64RegClassID, r) return 64;
    if x86_rc_contains(X86.GR32RegClassID, r) return 32;
    if x86_rc_contains(X86.GR16RegClassID, r) return 16;
    return 8;
}
sdia_gpr64 :: (r: u32) -> u32 {
    if x86_rc_contains(X86.GR64RegClassID, r) return r;
    for s: x86_reg_superregs(r) if x86_rc_contains(X86.GR64RegClassID, s) return s;
    return 0;
}

// *TRI.legalclasstypes_begin(*RC)
sdia_class_vt :: (rc: u32) -> MVT {
    if rc == {
        case X86.GR8_NOREX2RegClassID; return .i8;
        case X86.GR16_NOREX2RegClassID; return .i16;
        case X86.GR32_NOREX2RegClassID; return .i32;
        case X86.GR64_NOREX2RegClassID; return .i64;
        case X86.GR8RegClassID; return .i8;
        case X86.GR16RegClassID; return .i16;
        case X86.GR32RegClassID; return .i32;
        case X86.GR64RegClassID; return .i64;
        case X86.CCRRegClassID; return .i32;
        case X86.DFCCRRegClassID; return .i32;
        case X86.FPCCRRegClassID; return .i16;
    }
    fatal("unsupported: inline asm register class %", rc);
    return .Other;
}

// X86TargetLowering::LowerAsmOperandForConstraint for 'i'/'n' (+ the immediate-range letters fail loudly)
sdia_lower_operand_for_constraint :: (dag: *Sel_Dag, op: SDValue, code: string) -> SDValue {
    if sd_is_null(op) return SD_NULL;
    if code == "i" || code == "n" {
        if sd_vopc(dag, op) == ISD.Constant {
            // Literal immediates are always ok: an i64 target constant, sign-extended (i1: zero-extended)
            v := ifx sd_vt(dag, op) == .i1 then cast(s64) sd_const_zext(dag, op.node) else sd_const_sext(dag, op.node);
            return sd_get_target_constant(dag, v, .i64);
        }
        // Non-PIC (static relocation model): the address of a global, with its displacement, is an immediate.
        if code == "i" {
            ok, gv, off := sd_is_ga_plus_offset(dag, op);
            if ok && !sd_global_is_tls(gv) return sd_get_global_address(dag, gv, sd_vt(dag, op), off, true);
        }
        return SD_NULL;
    }
    if code.count == 1 && cgp_x86_constraint_type(code) == C_IMMEDIATE fatal("unsupported: inline asm immediate constraint '%'", code);
    if code == "X" fatal("unsupported: inline asm 'X' constraint");
    return SD_NULL;
}

// TargetLowering::ComputeConstraintToUse (with the DAG operand: lowerImmediateIfPossible)
sdia_compute_constraint_to_use :: (dag: *Sel_Dag, o: *Sdia_Op, op: SDValue) {
    if o.codes.count == 1 {
        o.code = o.codes[0];
        o.ctype = cgp_x86_constraint_type(o.code);
    } else {
        // getConstraintPreferences: drop what the operand can't use, stable-sort by priority
        Pref :: struct { code: string; ct: u8; }
        g: [..] Pref; g.allocator = temp;
        for o.codes {
            ct := cgp_x86_constraint_type(it);
            if o.indirect && !(ct == C_MEMORY || ct == C_REGISTER || ct == C_REGISTER_CLASS) continue;
            if ct == C_MEMORY && o.matching_input != -1 continue;
            array_add(*g, .{ it, ct });
        }
        if g.count == 0 return;
        for i: 1..g.count - 1 {
            x := g[i]; j := i;
            while j > 0 && cgp_asm_priority(g[j - 1].ct) < cgp_asm_priority(x.ct) { g[j] = g[j - 1]; j -= 1; }
            g[j] = x;
        }
        best := 0;
        while best < g.count && (g[best].ct == C_OTHER || g[best].ct == C_IMMEDIATE) {
            if !sd_is_null(sdia_lower_operand_for_constraint(dag, op, g[best].code)) break;
            if best + 1 == g.count { best = 0; break; }
            best += 1;
        }
        o.code = g[best].code;
        o.ctype = g[best].ct;
    }
    if o.code == "X" fatal("unsupported: inline asm 'X' constraint");
}

// TargetLowering::AsmOperandInfo::hasMemory
sdia_has_memory :: (o: *Sdia_Op) -> bool {
    for o.codes if cgp_x86_constraint_type(it) == C_MEMORY return true;
    return false;
}

// TLI.getInlineAsmMemConstraint
sdia_mem_constraint :: (code: string) -> u32 {
    if code == "m" return IA_MEM_CONSTRAINT_M;
    if code == "o" return IA_MEM_CONSTRAINT_O;
    if code == "V" return IA_MEM_CONSTRAINT_V;
    fatal("unsupported: inline asm memory constraint '%'", code);
    return 0;
}

// RegsForValue::AddInlineAsmOperands
sdia_add_operands :: (dag: *Sel_Dag, o: *Sdia_Op, kind: u32, has_matching: bool, matching_idx: u32, ops: *[..] SDValue) {
    flag := ia_flag(kind, cast(u32) o.regs.count);
    if has_matching flag = ia_flag_set_matching_op(flag, matching_idx);
    else if o.regs.count && mreg_is_virtual(o.regs[0]) flag = ia_flag_set_reg_class(flag, mri_reg_class(o.regs[0]));
    array_add(ops, sd_get_target_constant(dag, flag, .i32));
    for o.regs array_add(ops, sd_get_register(dag, it, o.reg_vt));
}

// getRegistersForValue
sdia_get_registers_for_value :: (b: *Sd_Builder, o: *Sdia_Op, ref: *Sdia_Op) {
    if o.ctype == C_MEMORY || o.ctype == C_ADDRESS return;
    assigned, rc := sdia_reg_for_constraint(ref.code, ref.vt);
    if rc == NONE return;
    reg_vt := sdia_class_vt(rc);
    if o.vt != .Other && o.vt != reg_vt && (o.type == ASM_IS_OUTPUT || o.type == ASM_IS_INPUT)
        fatal("unsupported: inline asm operand of type % in a % register class (bitcast)", mvt_name(o.vt), mvt_name(reg_vt));
    nregs := 1;
    if o.vt != .Other nregs = cast(s64) sd_num_registers(o.vt);
    if nregs != 1 fatal("unsupported: inline asm operand needing % registers", nregs);
    o.regs.allocator = temp;
    array_add(*o.regs, ifx assigned != 0 then assigned else mri_create_vreg(rc));
    o.reg_vt = reg_vt;
}

// SelectionDAGBuilder::visitInlineAsm (call, not invoke/callbr)
sdb_visit_inline_asm :: (b: *Sd_Builder, i: Value_Id) {
    dag := *b.dag;
    asm := callee_operand(i);
    row := inline_asms[ir.v_aux[asm]];
    parsed := cgp_asm_parse_constraints(row.constraints);
    if parsed.count == 0 && row.constraints.count fatal("unsupported: inline asm constraint string '%'", row.constraints);
    ops: [..] Sdia_Op; ops.allocator = temp;
    // TargetLowering::ParseConstraints: operand values and ConstraintVTs
    pieces := split(row.constraints, ",",, temp);
    arg_no: u32 = 0; res_no: u32 = 0;
    rt := vtype(i);
    for p, k: parsed {
        o: Sdia_Op;
        o.parsed = p;
        if p.multi fatal("unsupported: inline asm constraints with multiple alternatives");
        if p.type == ASM_IS_LABEL fatal("unsupported: inline asm label operands (callbr)");
        // '&' (early clobber) comes after '=' / '*'
        for c: pieces[k] { if c == #char "&" { o.early_clobber = true; break; } if c == #char "{" break; }
        if p.type == ASM_IS_OUTPUT && !p.indirect {
            t := ifx type_kind(rt) == .STRUCT then type_sub(rt, res_no) else rt;
            res_no += 1;
            o.vt = sd_value_type(cgp_asm_operand_type(t));
        } else if p.type == ASM_IS_INPUT || (p.type == ASM_IS_OUTPUT && p.indirect) {
            o.call_operand_val = op(i, arg_no);
            t := vtype(o.call_operand_val);
            if p.indirect t = call_param_elementtype(i, arg_no);
            t = cgp_asm_operand_type(t);
            k := type_kind(t);
            o.vt = ifx k == .INT || k == .PTR || k == .FLOAT || k == .DOUBLE || k == .X86_FP80 then sd_value_type(t) else .Other;
            arg_no += 1;
        }
        array_add(*ops, o);
    }
    // ParseConstraints' tied-operand check and patchMatchingInput: no constraint code is chosen yet, so both sides
    // get no register class; only integer vs non-integer is an error. The input takes the output's type.
    for o: ops {
        if o.matching_input == -1 continue;
        inp := *ops[o.matching_input];
        if o.vt == inp.vt continue;
        if mvt_is_integer(o.vt) != mvt_is_integer(inp.vt) fatal("Unsupported asm: input constraint with a matching output constraint of incompatible type!");
        inp.vt = o.vt;
    }
    // constructOperandInfo
    has_side_effect := (row.flags & 1) != 0;
    extra: u32 = 0;
    if row.flags & 1 extra |= IA_EXTRA_HAS_SIDE_EFFECTS;
    if row.flags & 2 extra |= IA_EXTRA_IS_ALIGN_STACK;
    if row.flags & 8 fatal("unsupported: unwinding inline asm");
    if row.flags & 4 extra |= IA_EXTRA_ASM_DIALECT;
    if call_has_fn_attr(i, .Convergent) extra |= IA_EXTRA_IS_CONVERGENT;
    for *o: ops {
        if o.call_operand_val != NONE o.call_sd = sdb_get_value(b, o.call_operand_val);
        if !has_side_effect has_side_effect = sdia_has_memory(o);
        // ComputeConstraintToUse(T, SDValue()) on the target copy, for ExtraFlags::update
        t := o.*;
        sdia_compute_constraint_to_use(dag, *t, SD_NULL);
        if t.ctype == C_IMMEDIATE && !sd_is_null(o.call_sd) && sd_vopc(dag, o.call_sd) != ISD.Constant
            fatal("constraint '%' expects an integer constant expression", t.code);
        if t.ctype == C_MEMORY || t.ctype == C_OTHER {
            if o.type == ASM_IS_INPUT extra |= IA_EXTRA_MAY_LOAD;
            else if o.type == ASM_IS_OUTPUT extra |= IA_EXTRA_MAY_STORE;
            else if o.type == ASM_IS_CLOBBER extra |= IA_EXTRA_MAY_LOAD | IA_EXTRA_MAY_STORE;
        }
    }
    chain := ifx has_side_effect then sdb_get_root(b) else dag.root;
    sdb_cur_loc(b);
    // computeConstraintToUse
    for *o: ops {
        sdia_compute_constraint_to_use(dag, o, o.call_sd);
        if (o.ctype == C_MEMORY && o.type == ASM_IS_CLOBBER) || o.ctype == C_ADDRESS continue;
        if o.ctype == C_MEMORY && !o.indirect {
            // getAddressForMemoryInput: constants would go to the constant pool; otherwise a stack slot
            v := o.call_operand_val;
            kv := vkind(v);
            if kv == .C_FP || kv == .C_INT || kv == .C_VECTOR || kv == .C_DATA fatal("unsupported: constant inline asm memory operand (constant pool)");
            ty := vtype(v);
            fi := fli_create_stack_object(b.fli, dl_type_alloc_size(ty), dl_pref_align(ty), NONE);
            slot := sd_get_frame_index(dag, fi, SD_PTR_VT);
            m: Sd_Mem_Operand;
            m.fi = fi; m.flags = SD_MMO_STORE; m.size = dl_type_store_size(ty); m.align = dl_pref_align(ty);
            chain = sd_get_store(dag, chain, o.call_sd, slot, sd_new_mmo(dag, m));
            o.call_sd = slot;
            o.call_operand_val = NONE;
            o.indirect = true;
        }
    }
    // AsmNodeOperands
    asm_ops: [..] SDValue; asm_ops.allocator = temp;
    array_add(*asm_ops, SD_NULL);
    array_add(*asm_ops, sd_get_target_external_symbol(dag, row.asm_str, SD_PTR_VT));
    srcloc := get_metadata(i, md_kind_id("srcloc"));
    array_add(*asm_ops, SDValue.{ sd_get_leaf(dag, ISD.MDNODE_SDNODE, .Other, cast(u64) srcloc), 0 });
    array_add(*asm_ops, sd_get_target_constant(dag, extra, SD_PTR_VT));
    glue := SD_NULL;
    // prepareDAGLevelOperands
    for *o, oi: ops {
        ref := o;
        if o.matching_input == -1 && o.type == ASM_IS_INPUT && o.codes.count == 1 && cgp_is_digits(o.codes[0])
            ref = *ops[string_to_int(o.codes[0])];
        sdia_get_registers_for_value(b, o, ref);
        if o.type == {
          case ASM_IS_OUTPUT;
            if o.ctype == C_MEMORY {
                flag := ia_flag_set_mem_constraint(ia_flag(IA_KIND_MEM, 1), sdia_mem_constraint(o.code));
                array_add(*asm_ops, sd_get_target_constant(dag, flag, .i32));
                array_add(*asm_ops, o.call_sd);
            } else {
                if o.regs.count == 0 fatal("could not allocate output register for constraint '%'", o.code);
                sdia_add_operands(dag, o, ifx o.early_clobber then cast(u32) IA_KIND_REG_DEF_EARLY_CLOBBER else IA_KIND_REG_DEF, false, 0, *asm_ops);
            }
          case ASM_IS_INPUT;
            in_val := o.call_sd;
            if ref != o {
                matched := cast(u32) string_to_int(o.codes[0]);
                // findMatchingInlineAsmOperand
                cur := IA_OP_FIRST_OPERAND;
                for 1..matched {
                    f := cast(u32) sd_const_zext(dag, asm_ops[cur].node);
                    cur += cast(s64) ia_flag_num_operands(f) + 1;
                }
                f := cast(u32) sd_const_zext(dag, asm_ops[cur].node);
                kind := ia_flag_kind(f);
                if kind == IA_KIND_REG_DEF || kind == IA_KIND_REG_DEF_EARLY_CLOBBER {
                    if o.indirect fatal("inline asm not supported yet: cannot handle tied indirect register inputs");
                    tied := sd_reg(dag, asm_ops[cur + 1].node);
                    rvt := sd_node_vt(dag, asm_ops[cur + 1].node, 0);
                    if !mreg_is_virtual(tied) fatal("unsupported: inline asm input tied to a physical register output");
                    m: Sdia_Op;
                    m.regs.allocator = temp;
                    for 1..ia_flag_num_operands(f) array_add(*m.regs, mri_create_vreg(mri_reg_class(tied)));
                    m.reg_vt = rvt;
                    // getCopyToRegs (glued)
                    // getCopyToParts into one part: truncate or any-extend integers
                    ivt := sd_vt(dag, in_val);
                    if ivt != rvt {
                        if !mvt_is_integer(ivt) || !mvt_is_integer(rvt) fatal("unsupported: inline asm tied input of type %", mvt_name(ivt));
                        in_val = sd_get_node(dag, ifx mvt_size_in_bits(ivt) > mvt_size_in_bits(rvt) then cast(u32) ISD.TRUNCATE else ISD.ANY_EXTEND, rvt, in_val);
                    }
                    for m.regs {
                        c := sd_get_copy_to_reg_glued(dag, chain, it, in_val, glue);
                        chain = c; glue = .{ c.node, 1 };
                    }
                    sdia_add_operands(dag, *m, IA_KIND_REG_USE, true, matched, *asm_ops);
                    continue;
                }
                assert(kind == IA_KIND_MEM, "Unknown matching constraint!");
                fatal("unsupported: inline asm input tied to a memory output");
            }
            if o.ctype == C_OTHER && o.indirect o.ctype = C_MEMORY;
            if o.ctype == C_IMMEDIATE || o.ctype == C_OTHER {
                c := sdia_lower_operand_for_constraint(dag, in_val, o.code);
                if sd_is_null(c) fatal("invalid operand for inline asm constraint '%'", o.code);
                array_add(*asm_ops, sd_get_target_constant(dag, ia_flag(IA_KIND_IMM, 1), SD_PTR_VT));
                array_add(*asm_ops, c);
                continue;
            }
            if o.ctype == C_MEMORY {
                flag := ia_flag_set_mem_constraint(ia_flag(IA_KIND_MEM, 1), sdia_mem_constraint(o.code));
                array_add(*asm_ops, sd_get_target_constant(dag, flag, .i32));
                array_add(*asm_ops, in_val);
                continue;
            }
            if o.ctype == C_ADDRESS fatal("unsupported: inline asm address operands ('p')");
            if o.ctype != C_REGISTER_CLASS && o.ctype != C_REGISTER fatal("unknown asm constraint '%'", o.code);
            if o.indirect fatal("cannot handle indirect register inputs yet for constraint '%'", o.code);
            if o.regs.count == 0 fatal("could not allocate input reg for constraint '%'", o.code);
            if sd_vt(dag, in_val) != o.reg_vt fatal("unsupported: inline asm input of type % in a % register", mvt_name(sd_vt(dag, in_val)), mvt_name(o.reg_vt));
            for o.regs {
                c := sd_get_copy_to_reg_glued(dag, chain, it, in_val, glue);
                chain = c; glue = .{ c.node, 1 };
            }
            sdia_add_operands(dag, o, IA_KIND_REG_USE, false, 0, *asm_ops);
          case ASM_IS_CLOBBER;
            if o.regs.count sdia_add_operands(dag, o, IA_KIND_CLOBBER, false, 0, *asm_ops);
        }
    }
    asm_ops[0] = chain;
    if !sd_is_null(glue) array_add(*asm_ops, glue);
    sdb_cur_loc(b);
    node := sd_get_node_vts(dag, ISD.INLINEASM, sd_get_vt_list(dag, .Other, .Glue), asm_ops);
    chain = .{ node.node, 0 };
    glue = .{ node.node, 1 };
    // outputs
    result_values: [..] SDValue; result_values.allocator = temp;
    out_chains: [..] SDValue; out_chains.allocator = temp;
    for *o: ops {
        if o.type != ASM_IS_OUTPUT || o.regs.count == 0 continue;
        if o.ctype != C_REGISTER && o.ctype != C_REGISTER_CLASS fatal("unsupported: inline asm output of constraint type %", o.ctype);
        // getCopyFromRegs (glued)
        cf := sd_get_copy_from_reg(dag, chain, o.regs[0], o.reg_vt, glue);
        chain = .{ cf.node, 1 }; glue = .{ cf.node, 2 };
        val := cf;
        if o.indirect {
            m: Sd_Mem_Operand;
            m.ptr = o.call_operand_val; m.flags = SD_MMO_STORE; m.size = mvt_store_size(sd_vt(dag, val));
            m.align = dl_alignment(type_int(mvt_size_in_bits(sd_vt(dag, val))), true);
            array_add(*out_chains, sd_get_store(dag, chain, val, sdb_get_value(b, o.call_operand_val), sd_new_mmo(dag, m)));
        } else {
            array_add(*result_values, val);
        }
    }
    if result_values.count sdb_set_value(b, i, sd_get_merge_values(dag, result_values));
    if out_chains.count chain = sd_get_token_factor(dag, out_chains);
    if result_values.count == 0 || has_side_effect || out_chains.count dag.root = chain;
}

cgp_is_digits :: (s: string) -> bool {
    if s.count == 0 return false;
    for s if it < #char "0" || it > #char "9" return false;
    return true;
}
