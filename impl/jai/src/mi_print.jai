// MIR printer: llc's -stop-after/-stop-before/-print-after output (yaml::MachineFunction through yaml::Output).
// Ported from llvm/lib/CodeGen/MIRPrinter.cpp (printMF, convertMRI/MFI/StackObjects/MCP/MJTI, printMBB, printMI,
// printMIOperand), MachineOperand.cpp (MachineOperand::print, MachineMemOperand::print), MachineBasicBlock.cpp
// (printName) and the parts of llvm/lib/Support/YAMLTraits.cpp (Output: paddedKey, flow mappings wrapping at
// column 70, needsQuotes) the output depends on. The printer runs with SimplifyMIR off (llc's default).

#scope_file

Yaml_Out :: struct {
    sb: String_Builder;
    column: s64;
}

yo_out :: (y: *Yaml_Out, s: string) {
    append(*y.sb, s);
    // Column tracks the current line (YAML Output::output)
    nl := -1;
    for i: 0..s.count-1 if s[i] == #char "\n" nl = i;
    if nl >= 0 y.column = s.count - nl - 1; else y.column += s.count;
}

// needsQuotes(S, ForcePreserveAsString) -> 0 none, 1 single, 2 double
yaml_needs_quotes :: (s: string, force_preserve := true) -> s64 {
    if s.count == 0 return 1;
    q := 0;
    is_space :: (c: u8) -> bool { return c == #char " " || c == #char "\t" || c == #char "\n" || c == #char "\r" || c == 11 || c == 12; }
    if is_space(s[0]) || is_space(s[s.count-1]) q = 1;
    if force_preserve {
        if s == "null" || s == "Null" || s == "NULL" || s == "~" q = 1;
        if s == "true" || s == "True" || s == "TRUE" || s == "false" || s == "False" || s == "FALSE" q = 1;
        numeric := true;
        for i: 0..s.count-1 { c := s[i]; if !(c >= #char "0" && c <= #char "9") && !(i == 0 && (c == #char "-" || c == #char "+")) { numeric = false; break; } }
        if numeric && s.count > 0 && !(s.count == 1 && (s[0] == #char "-" || s[0] == #char "+")) q = 1;
    }
    specials := "-?:\\,[]{}#&*!|>'\"%@`";
    for i: 0..specials.count-1 if s[0] == specials[i] { q = 1; break; }
    for i: 0..s.count-1 {
        c := s[i];
        if (c >= #char "a" && c <= #char "z") || (c >= #char "A" && c <= #char "Z") || (c >= #char "0" && c <= #char "9") continue;
        if c == #char "_" || c == #char "-" || c == #char "^" || c == #char "." || c == #char "," || c == #char " " || c == 9 continue;
        if c == 0xA || c == 0xD || c == 0x7F || c <= 0x1F || (c & 0x80) return 2;
        q = 1;
    }
    return q;
}

yaml_scalar :: (s: string, force_preserve := true) -> string {
    q := yaml_needs_quotes(s, force_preserve);
    if q == 0 return s;
    sb: String_Builder;
    sb.allocator = temp;
    if q == 1 {
        append(*sb, "'");
        for i: 0..s.count-1 { if s[i] == #char "'" append(*sb, "''"); else append(*sb, s[i]); }
        append(*sb, "'");
    } else {
        append(*sb, "\"");
        for i: 0..s.count-1 {
            c := s[i];
            if c == #char "\"" append(*sb, "\\\"");
            else if c == #char "\\" append(*sb, "\\\\");
            else if c == 0xA append(*sb, "\\n");
            else if c == 0xD append(*sb, "\\r");
            else if c == 9 append(*sb, "\\t");
            else if c < 0x20 || c == 0x7F print_to_builder(*sb, "\\x%", formatInt(c, base = 16, minimum_digits = 2));
            else append(*sb, c);
        }
        append(*sb, "\"");
    }
    return builder_to_string(*sb,, allocator = temp);
}

// block-mapping key with paddedKey's alignment: "key:" then spaces to column 17 (relative to the indent)
yo_key :: (y: *Yaml_Out, indent: s64, key: string, value: string) {
    for 1..indent yo_out(y, " ");
    yo_out(y, key);
    yo_out(y, ":");
    pad := 16 - key.count;
    if pad < 1 pad = 1; else pad += 0;
    if key.count < 16 { for 1..16-key.count yo_out(y, " "); } else yo_out(y, " ");
    yo_out(y, value);
    yo_out(y, "\n");
}

// a flow mapping element of a sequence: "  - { k: v, k: v }" wrapping after column 70 (Output::flowKey)
Flow_Item :: struct { key: string; value: string; }
yo_flow_map_item :: (y: *Yaml_Out, indent: s64, items: [] Flow_Item) {
    for 1..indent yo_out(y, " ");
    yo_out(y, "- ");
    start := y.column;
    yo_out(y, "{ ");
    for items {
        if it_index > 0 yo_out(y, ", ");
        if y.column > 70 {
            yo_out(y, "\n");
            for 1..start yo_out(y, " ");
            yo_out(y, "  ");
        }
        yo_out(y, it.key);
        yo_out(y, ": ");
        yo_out(y, it.value);
    }
    yo_out(y, " }\n");
}

bool_str :: (b: bool) -> string { return ifx b then "true" else "false"; }

#scope_export

// printReg(Reg, TRI): $noreg, $<lowercase name>, %N or %name
mi_reg_to_string :: (r: Mreg) -> string {
    if r == 0 return "$noreg";
    if mreg_is_virtual(r) {
        v := mri_vreg(r);
        if v.name.count return tprint("%%", PCT, v.name);
        return tprint("%%", PCT, mreg_virt_index(r));
    }
    return tprint("$%", to_lower_copy(mi_target_reg_name(r),, allocator = temp));
}

mi_reg_class_name :: (r: Mreg) -> string {
    rc := mri_reg_class(r);
    if rc == NONE return "_";
    return to_lower_copy(mi_target_reg_class_name(rc),, allocator = temp);
}

// printMBBReference: %bb.N
mi_mbb_ref :: (b: Mbb) -> string { return tprint("%bb.%", PCT, mbb(b).number); }

// Value::printAsOperand through the module printer state (value_as_operand in print_util.jai)
mi_ir_name_without_prefix :: (name: string) -> string {
    start := W.buf.count;
    print_llvm_name_without_prefix(name);
    s := copy_string(slice_of_buf(start),, allocator = temp);
    W.buf.count = start;
    return s;
}

mi_md_as_operand :: (m: Md_Id) -> string {
    start := W.buf.count;
    write_md_operand(m, false);
    s := copy_string(slice_of_buf(start),, allocator = temp);
    W.buf.count = start;
    return s;
}

// MIRFormatter::printIRValue
mi_ir_value_ref :: (v: Value_Id) -> string {
    k := ir.v_kind[v];
    if is_global_value(k) return value_as_operand(v);
    if is_constant_kind(k) return tprint("`%`", value_as_operand_typed(v));
    if vname(v).count return tprint("%ir.%", PCT, mi_ir_name_without_prefix(vname(v)));
    printer_begin_function(mfn.ir_func);
    s := ifx v < W.fslot.count then W.fslot[v] else -1;
    if s < 0 return "%ir.<badref>";
    return tprint("%ir.%", PCT, s);
}

// MachineBasicBlock::printName(PrintNameIr | PrintNameAttributes)
mi_mbb_name :: (b: Mbb) -> string {
    sb: String_Builder;
    sb.allocator = temp;
    bb := mbb(b);
    print_to_builder(*sb, "bb.%", bb.number);
    has_attrs := false;
    bb_ref :: (blk: Value_Id) -> string {
        if vname(blk).count return tprint("%ir-block.%", PCT, vname(blk));
        printer_begin_function(mfn.ir_func);
        s := ifx blk < W.fslot.count then W.fslot[blk] else -1;
        if s < 0 return "%ir-block.<ir-block badref>";
        return tprint("%ir-block.%", PCT, s);
    }
    if bb.ir_block != NONE {
        if vname(bb.ir_block).count print_to_builder(*sb, ".%", vname(bb.ir_block));
        else { has_attrs = true; print_to_builder(*sb, " (%", bb_ref(bb.ir_block)); }
    }
    attr :: (s: string) #expand { append(*`sb, ifx `has_attrs then ", " else " ("); append(*`sb, s); `has_attrs = true; }
    if bb.machine_block_address_taken attr("machine-block-address-taken");
    if bb.address_taken_ir_block != NONE attr(tprint("ir-block-address-taken %", bb_ref(bb.address_taken_ir_block)));
    if bb.is_eh_pad attr("landing-pad");
    if bb.is_inline_asm_br_indirect_target attr("inlineasm-br-indirect-target");
    if bb.is_eh_funclet_entry attr("ehfunclet-entry");
    if bb.is_eh_scope_entry attr("ehscope-entry");
    if bb.align_log2 != 0 attr(tprint("align %", (cast(u64) 1) << bb.align_log2));
    if bb.call_frame_size != 0 attr(tprint("call-frame-size %", bb.call_frame_size));
    if has_attrs append(*sb, ")");
    return builder_to_string(*sb,, allocator = temp);
}

// LLT printing: s32, p0, <4 x s32>
mi_llt_to_string :: (t: Llt) -> string {
    if t.kind == {
        case .SCALAR; return tprint("s%", t.bits);
        case .POINTER; return tprint("p%", t.addrspace);
        case .VECTOR_SCALAR; return tprint("<%1% x s%>", ifx t.scalable then "vscale x " else "", t.elems, t.bits);
        case .VECTOR_POINTER; return tprint("<%1% x p%>", ifx t.scalable then "vscale x " else "", t.elems, t.addrspace);
    }
    return "invalid";
}

// MIR frame index reference: %stack.N.name / %fixed-stack.N (ids: position among the non-dead objects' ids, which
// equal object numbers here)
mi_frame_index_ref :: (fi: s64) -> string {
    if fi < 0 return tprint("%fixed-stack.%", PCT, fi + mfn.frame.num_fixed_objects);
    o := mfi_object(fi);
    if o.alloca != NONE && vname(o.alloca).count return tprint("%stack.%.%", PCT, fi, vname(o.alloca));
    return tprint("%stack.%", PCT, fi);
}

// MIPrinter::print's inline asm immediates: the extra-info word as names, flag words as kind[:class|:mem] [tiedto:$N]
mi_print_inline_asm_imm :: (sb: *String_Builder, i: Mi, k: s64) -> bool {
    if mi(i).opcode != X86.INLINEASM && mi(i).opcode != X86.INLINEASM_BR return false;
    v := cast(u32) mi_op(i, k).imm;
    if k == 1 {
        names: [..] string; names.allocator = temp;
        if v & IA_EXTRA_HAS_SIDE_EFFECTS array_add(*names, "sideeffect");
        if v & IA_EXTRA_MAY_LOAD array_add(*names, "mayload");
        if v & IA_EXTRA_MAY_STORE array_add(*names, "maystore");
        if v & IA_EXTRA_IS_CONVERGENT array_add(*names, "isconvergent");
        if v & IA_EXTRA_IS_ALIGN_STACK array_add(*names, "alignstack");
        if v & IA_EXTRA_MAY_UNWIND array_add(*names, "unwind");
        array_add(*names, ifx v & IA_EXTRA_ASM_DIALECT then "inteldialect" else "attdialect");
        append(sb, join(..names, " ",, allocator = temp));
        return true;
    }
    // findInlineAsmFlagIdx
    g := 2;
    while g < k {
        if mi_op(i, g).kind != .IMMEDIATE return false;
        g += cast(s64) ia_flag_num_operands(cast(u32) mi_op(i, g).imm) + 1;
    }
    if g != k return false;
    kind := ia_flag_kind(v);
    kinds :: string.["", "reguse", "regdef", "regdef-ec", "clobber", "imm", "mem", "func"];
    append(sb, kinds[kind]);
    tied, to := ia_flag_tied_to_def(v);
    if (kind == IA_KIND_REG_DEF || kind == IA_KIND_REG_USE || kind == IA_KIND_REG_DEF_EARLY_CLOBBER) && !tied {
        rc := (v >> 16) & 0x3FFF;
        if rc != 0 print_to_builder(sb, ":%", x86_rc_name(rc - 1));
    }
    if kind == IA_KIND_MEM {
        mc := ia_flag_mem_constraint(v);
        names :: string.["unknown", "es", "i", "k", "m", "o", "v", "A", "Q", "R", "S", "T", "Um", "Un", "Uq", "Us", "Ut", "Uv", "Uy", "X", "Z", "ZB", "ZC", "Zy", "p", "ZQ", "ZR", "ZS", "ZT"];
        print_to_builder(sb, ":%", ifx mc < names.count then names[mc] else "?");
    }
    if tied print_to_builder(sb, " tiedto:$%", to);
    return true;
}

mi_print_operand :: (sb: *String_Builder, i: Mi, k: s64, print_def: bool, print_ties: bool) {
    op := mi_op(i, k);
    if op.target_flags {
        name := mi_target_flag_name(op.target_flags);
        print_to_builder(sb, "target-flags(%) ", ifx name.count then name else "<unknown target flag>");
    }
    if op.kind == {
        case .REGISTER;
            if op.flags & MO_IMPLICIT append(sb, ifx op.flags & MO_DEF then "implicit-def " else "implicit ");
            else if print_def && (op.flags & MO_DEF) append(sb, "def ");
            if op.flags & MO_INTERNAL_READ append(sb, "internal ");
            if op.flags & MO_DEAD append(sb, "dead ");
            if op.flags & MO_KILL append(sb, "killed ");
            if op.flags & MO_UNDEF append(sb, "undef ");
            if op.flags & MO_EARLY_CLOBBER append(sb, "early-clobber ");
            if mreg_is_physical(op.reg) && (op.flags & MO_RENAMABLE) append(sb, "renamable ");
            append(sb, mi_reg_to_string(op.reg));
            if op.sub_reg print_to_builder(sb, ".%", mi_target_sub_reg_index_name(op.sub_reg));
            if mreg_is_virtual(op.reg) {
                def_empty := true;
                o := mri_reg_list_head(op.reg);
                if o != MI_NONE && (mfn.operands[o].flags & MO_DEF) def_empty = false;
                if !print_def || def_empty print_to_builder(sb, ":%", mi_reg_class_name(op.reg));
            }
            if print_ties && op.tied_to != 0 && !(op.flags & MO_DEF) print_to_builder(sb, "(tied-def %)", op.tied_to - 1);
        case .IMMEDIATE;
            if mi_is_operand_subreg_idx(i, k) print_to_builder(sb, "%subreg.%", PCT, mi_target_sub_reg_index_name(cast(u16) op.imm));
            else if !mi_print_inline_asm_imm(sb, i, k) print_to_builder(sb, "%", op.imm);
        case .CIMMEDIATE; append(sb, value_as_operand_typed(op.value));
        case .FP_IMMEDIATE; append(sb, value_as_operand_typed(op.value));
        case .MBB; append(sb, mi_mbb_ref(cast(Mbb) op.index));
        case .FRAME_INDEX; append(sb, mi_frame_index_ref(op.index));
        case .CONSTANT_POOL_INDEX; print_to_builder(sb, "%const.%", PCT, op.index); mi_print_offset(sb, op.imm);
        case .TARGET_INDEX; append(sb, "target-index(<unknown>)"); mi_print_offset(sb, op.imm);
        case .JUMP_TABLE_INDEX; print_to_builder(sb, "%jump-table.%", PCT, op.index);
        case .GLOBAL_ADDRESS; append(sb, value_as_operand(op.value)); mi_print_offset(sb, op.imm);
        case .EXTERNAL_SYMBOL;
            append(sb, "&");
            if op.sym.count == 0 append(sb, "\"\""); else append(sb, mi_ir_name_without_prefix(op.sym));
            mi_print_offset(sb, op.imm);
        case .BLOCK_ADDRESS;
            // the blockaddress constant's function and block operands
            print_to_builder(sb, "blockaddress(%, %)", value_as_operand(ir.u_val[ir.v_ops[op.value]]), mi_ir_block_ref(ir.u_val[ir.v_ops[op.value] + 1]));
            mi_print_offset(sb, op.imm);
        case .REGISTER_MASK;
            mask := mfn.reg_masks[op.index];
            name := mi_target_reg_mask_name(mask);
            if name.count append(sb, to_lower_copy(name,, allocator = temp));
            else {
                append(sb, "CustomRegMask(");
                first := true;
                for r: 0..mi_target_num_regs()-1 {
                    if r / 32 < mask.count && (mask[r / 32] & (cast(u32) 1 << cast(u32) (r % 32))) {
                        if !first append(sb, ",");
                        append(sb, mi_reg_to_string(cast(Mreg) r));
                        first = false;
                    }
                }
                append(sb, ")");
            }
        case .REGISTER_LIVE_OUT; append(sb, "liveout(<unknown>)");
        case .METADATA; append(sb, mi_md_as_operand(op.value));
        case .MC_SYMBOL; print_to_builder(sb, "<mcsymbol %>", op.sym);
        case .CFI_INDEX; mi_print_cfi(sb, *mfn.frame_insts[op.index]);
        case .INTRINSIC_ID; print_to_builder(sb, "intrinsic(%)", op.index);
        case .PREDICATE; print_to_builder(sb, "%", op.index);
        case .SHUFFLE_MASK; append(sb, "shufflemask(<unknown>)");
        case .DBG_INSTR_REF; print_to_builder(sb, "dbg-instr-ref(%, %)", op.index, op.index2);
        case .LANE_MASK; print_to_builder(sb, "lanemask(0x%)", formatInt(op.imm, base = 16, minimum_digits = 16));
    }
}

mi_ir_block_ref :: (blk: Value_Id) -> string {
    if vname(blk).count return tprint("%ir-block.%", PCT, mi_ir_name_without_prefix(vname(blk)));
    printer_begin_function(mfn.ir_func);
    s := ifx blk < W.fslot.count then W.fslot[blk] else -1;
    return tprint("%ir-block.%", PCT, s);
}

mi_print_offset :: (sb: *String_Builder, off: s64) {
    if off == 0 return;
    if off < 0 print_to_builder(sb, " - %", -off); else print_to_builder(sb, " + %", off);
}

// MachineInstr::hasComplexRegisterTies: a use whose tie differs from the description's TIED_TO constraint
mi_has_complex_register_ties :: (i: Mi) -> bool {
    opc := mi(i).opcode;
    if opc == X86.STATEPOINT return true;
    for k: 0..mi_num_operands(i)-1 {
        o := mi_op(i, k);
        if o.kind != .REGISTER || (o.flags & MO_DEF) continue;
        expected := mcid_tied_to(opc, cast(u32) k);
        tied := ifx o.tied_to != 0 then cast(s32) o.tied_to - 1 else -1;
        if expected != tied return true;
    }
    return false;
}

mi_print_mem_operand :: (sb: *String_Builder, m: *Mach_Mem_Operand) {
    append(sb, "(");
    if m.flags & MMO_VOLATILE append(sb, "volatile ");
    if m.flags & MMO_NON_TEMPORAL append(sb, "non-temporal ");
    if m.flags & MMO_DEREFERENCEABLE append(sb, "dereferenceable ");
    if m.flags & MMO_INVARIANT append(sb, "invariant ");
    // X86 has no serializable MMO target flags
    if m.flags & MMO_TARGET_FLAG1 append(sb, "\"MOTargetFlag1\" ");
    if m.flags & MMO_TARGET_FLAG2 append(sb, "\"MOTargetFlag2\" ");
    if m.flags & MMO_TARGET_FLAG3 append(sb, "\"MOTargetFlag3\" ");
    if m.flags & MMO_TARGET_FLAG4 append(sb, "\"MOTargetFlag4\" ");
    is_load := (m.flags & MMO_LOAD) != 0;
    is_store := (m.flags & MMO_STORE) != 0;
    if is_load append(sb, "load ");
    if is_store append(sb, "store ");
    if m.sync_scope == 0 && m.ordering != 0 append(sb, "syncscope(\"singlethread\") ");
    ord_name :: (o: u8) -> string {
        if o == {
            case 1; return "unordered"; case 2; return "monotonic"; case 4; return "acquire"; case 5; return "release";
            case 6; return "acq_rel"; case 7; return "seq_cst";
        }
        return "";
    }
    if m.ordering != 0 print_to_builder(sb, "% ", ord_name(m.ordering));
    if m.failure_ordering != 0 print_to_builder(sb, "% ", ord_name(m.failure_ordering));
    if m.mem_ty.kind != .INVALID print_to_builder(sb, "(%)", mi_llt_to_string(m.mem_ty));
    else append(sb, "unknown-size");
    dir := ifx is_load && is_store then " on " else ifx is_load then " from " else " into ";
    if m.ptr_kind == {
        case .IR_VALUE; append(sb, dir); append(sb, mi_ir_value_ref(m.ptr_value));
        case .STACK; append(sb, dir); append(sb, "stack");
        case .GOT; append(sb, dir); append(sb, "got");
        case .JUMP_TABLE; append(sb, dir); append(sb, "jump-table");
        case .CONSTANT_POOL; append(sb, dir); append(sb, "constant-pool");
        case .FIXED_STACK; append(sb, dir); append(sb, mi_frame_index_ref(m.ptr_fi));
        case .GLOBAL_VALUE_CALL_ENTRY; append(sb, dir); print_to_builder(sb, "call-entry %", value_as_operand(m.ptr_value));
        case .EXTERNAL_SYMBOL_CALL_ENTRY; append(sb, dir); print_to_builder(sb, "call-entry &%", mi_ir_name_without_prefix(m.ptr_sym));
        case .NONE; if m.offset != 0 { append(sb, dir); append(sb, "unknown-address"); }
    }
    mi_print_offset(sb, m.offset);
    // getAlign() = commonAlignment(BaseAlign, Offset)
    align_log2 := m.base_align_log2;
    if m.offset != 0 {
        tz: u8 = 0;
        while tz < align_log2 && ((cast(u64) m.offset >> tz) & 1) == 0 tz += 1;
        align_log2 = tz;
    }
    align := (cast(u64) 1) << align_log2;
    size_bytes: u64 = 0;
    has_size := m.mem_ty.kind != .INVALID && !m.size_unknown;
    if has_size {
        bits := cast(u64) m.mem_ty.bits;
        if m.mem_ty.kind == .VECTOR_SCALAR || m.mem_ty.kind == .VECTOR_POINTER bits *= m.mem_ty.elems;
        size_bytes = (bits + 7) / 8;
    }
    if !has_size || (size_bytes != 0 && align != size_bytes) print_to_builder(sb, ", align %", align);
    if align_log2 != m.base_align_log2 print_to_builder(sb, ", basealign %", (cast(u64) 1) << m.base_align_log2);
    if m.tbaa != NONE print_to_builder(sb, ", !tbaa %", mi_md_as_operand(m.tbaa));
    if m.scope != NONE print_to_builder(sb, ", !alias.scope %", mi_md_as_operand(m.scope));
    if m.noalias != NONE print_to_builder(sb, ", !noalias %", mi_md_as_operand(m.noalias));
    if m.ranges != NONE print_to_builder(sb, ", !range %", mi_md_as_operand(m.ranges));
    if m.addrspace print_to_builder(sb, ", addrspace %", m.addrspace);
    append(sb, ")");
}

// printMI
mi_print_instr :: (sb: *String_Builder, i: Mi) {
    m := mi(i);
    ties := mi_has_complex_register_ties(i);
    k := 0;
    while k < m.num_ops {
        op := mi_op(i, k);
        if op.kind != .REGISTER || !(op.flags & MO_DEF) || (op.flags & MO_IMPLICIT) break;
        if k > 0 append(sb, ", ");
        mi_print_operand(sb, i, k, false, ties);
        k += 1;
    }
    if k > 0 append(sb, " = ");
    f := m.flags;
    if f & MIF_FRAME_SETUP append(sb, "frame-setup ");
    if f & MIF_FRAME_DESTROY append(sb, "frame-destroy ");
    if f & MIF_FM_NO_NANS append(sb, "nnan ");
    if f & MIF_FM_NO_INFS append(sb, "ninf ");
    if f & MIF_FM_NSZ append(sb, "nsz ");
    if f & MIF_FM_ARCP append(sb, "arcp ");
    if f & MIF_FM_CONTRACT append(sb, "contract ");
    if f & MIF_FM_AFN append(sb, "afn ");
    if f & MIF_FM_REASSOC append(sb, "reassoc ");
    if f & MIF_NO_UWRAP append(sb, "nuw ");
    if f & MIF_NO_SWRAP append(sb, "nsw ");
    if f & MIF_IS_EXACT append(sb, "exact ");
    if f & MIF_NO_FP_EXCEPT append(sb, "nofpexcept ");
    if f & MIF_NO_MERGE append(sb, "nomerge ");
    if f & MIF_UNPREDICTABLE append(sb, "unpredictable ");
    if f & MIF_NO_CONVERGENT append(sb, "noconvergent ");
    if f & MIF_NON_NEG append(sb, "nneg ");
    if f & MIF_DISJOINT append(sb, "disjoint ");
    if f & MIF_NO_USWRAP append(sb, "nusw ");
    if f & MIF_SAME_SIGN append(sb, "samesign ");
    if f & MIF_IN_BOUNDS append(sb, "inbounds ");
    if f & MIF_LRSPLIT append(sb, "lr-split ");
    append(sb, mi_target_opcode_name(m.opcode));
    first := true;
    sep :: () #expand { append(`sb, ifx `first then " " else ", "); `first = false; }
    while k < m.num_ops {
        sep();
        mi_print_operand(sb, i, k, true, ties);
        k += 1;
    }
    if m.pre_sym.count { sep(); print_to_builder(sb, "pre-instr-symbol <mcsymbol %>", m.pre_sym); }
    if m.post_sym.count { sep(); print_to_builder(sb, "post-instr-symbol <mcsymbol %>", m.post_sym); }
    if m.instr_num { sep(); print_to_builder(sb, "debug-instr-number %", m.instr_num); }
    if m.debug_loc != NONE { sep(); print_to_builder(sb, "debug-location %", mi_md_as_operand(m.debug_loc)); }
    if m.mem_ops.count {
        append(sb, " :: ");
        for m.mem_ops {
            if it_index > 0 append(sb, ", ");
            mi_print_mem_operand(sb, *mfn.mem_operands[it]);
        }
    }
}

// printMBB
mi_print_block :: (sb: *String_Builder, b: Mbb) {
    bb := mbb(b);
    append(sb, mi_mbb_name(b));
    append(sb, ":\n");
    has_line_attrs := false;
    if bb.succs.count || !mi_can_predict_successors(b) {
        append(sb, ifx bb.succs.count then "  successors: " else "  successors:");
        for bb.succs {
            if it_index > 0 append(sb, ", ");
            append(sb, mi_mbb_ref(it));
            // getSuccProbability: unknown -> 1/N of the successors without a known probability
            p := mbb_get_succ_probability(b, it_index);
            print_to_builder(sb, "(0x%)", formatInt(p, base = 16, minimum_digits = 8));
        }
        append(sb, "\n");
        has_line_attrs = true;
    }
    if bb.live_ins.count {
        append(sb, "  liveins: ");
        for bb.live_ins {
            if it_index > 0 append(sb, ", ");
            append(sb, mi_reg_to_string(it.reg));
            if it.lane_mask != 0xFFFF_FFFF_FFFF_FFFF print_to_builder(sb, ":0x%", formatInt(it.lane_mask, base = 16, minimum_digits = 16));
        }
        append(sb, "\n");
        has_line_attrs = true;
    }
    if has_line_attrs && bb.first != MI_NONE append(sb, "\n");
    in_bundle := false;
    i := bb.first;
    while i != MI_NONE {
        m := mi(i);
        if in_bundle && !(m.flags & MIF_BUNDLED_PRED) { append(sb, "  }\n"); in_bundle = false; }
        append(sb, ifx in_bundle then "    " else "  ");
        mi_print_instr(sb, i);
        if !in_bundle && (m.flags & MIF_BUNDLED_SUCC) { append(sb, " {"); in_bundle = true; }
        append(sb, "\n");
        i = m.next;
    }
    if in_bundle append(sb, "  }\n");
}

// printMF: one YAML document for the current machine function
mi_print_function :: (out_sb: *String_Builder) {
    printer_begin_function(mfn.ir_func);
    y: Yaml_Out;
    y.sb.allocator = temp;
    yo_out(*y, "---\n");
    fr := *mfn.frame;
    p := mfn.properties;
    yo_key(*y, 0, "name", yaml_scalar(mfn.name, false));
    yo_key(*y, 0, "alignment", tprint("%", (cast(u64) 1) << mfn.align_log2));
    yo_key(*y, 0, "exposesReturnsTwice", bool_str(mfn.exposes_returns_twice));
    yo_key(*y, 0, "legalized", bool_str((p & MFP_LEGALIZED) != 0));
    yo_key(*y, 0, "regBankSelected", bool_str((p & MFP_REG_BANK_SELECTED) != 0));
    yo_key(*y, 0, "selected", bool_str((p & MFP_SELECTED) != 0));
    yo_key(*y, 0, "failedISel", bool_str((p & MFP_FAILED_ISEL) != 0));
    yo_key(*y, 0, "tracksRegLiveness", bool_str((p & MFP_TRACKS_LIVENESS) != 0));
    yo_key(*y, 0, "hasWinCFI", bool_str(mfn.has_win_cfi));
    yo_key(*y, 0, "noPhis", bool_str((p & MFP_NO_PHIS) != 0));
    yo_key(*y, 0, "isSSA", bool_str((p & MFP_IS_SSA) != 0));
    yo_key(*y, 0, "noVRegs", bool_str((p & MFP_NO_VREGS) != 0));
    yo_key(*y, 0, "hasFakeUses", bool_str(mfn.has_fake_uses));
    yo_key(*y, 0, "callsEHReturn", bool_str(mfn.calls_eh_return));
    yo_key(*y, 0, "callsUnwindInit", bool_str(mfn.calls_unwind_init));
    yo_key(*y, 0, "hasEHContTarget", bool_str(mfn.has_eh_cont_target));
    yo_key(*y, 0, "hasEHScopes", bool_str(mfn.has_eh_scopes));
    yo_key(*y, 0, "hasEHFunclets", bool_str(mfn.has_eh_funclets));
    yo_key(*y, 0, "isOutlined", bool_str(mfn.is_outlined));
    yo_key(*y, 0, "debugInstrRef", bool_str(mfn.use_debug_instr_ref));
    yo_key(*y, 0, "failsVerification", bool_str((p & MFP_FAILS_VERIFICATION) != 0));
    yo_key(*y, 0, "tracksDebugUserValues", bool_str((p & MFP_TRACKS_DEBUG_USER_VALUES) != 0));

    // registers (named vregs are not listed)
    nregs := 0;
    for mfn.vregs if it.name.count == 0 nregs += 1;
    if nregs == 0 yo_key(*y, 0, "registers", "[]");
    else {
        yo_out(*y, "registers:\n");
        for v, idx: mfn.vregs {
            if v.name.count continue;
            items: [4] Flow_Item;
            items[0] = .{"id", tprint("%", idx)};
            items[1] = .{"class", ifx v.rc == NONE then "_" else to_lower_copy(mi_target_reg_class_name(v.rc),, allocator = temp)};
            items[2] = .{"preferred-register", yaml_scalar(ifx v.hint_type == 0 && v.hint_reg != 0 then mi_reg_to_string(v.hint_reg) else "")};
            items[3] = .{"flags", "[  ]"};
            yo_flow_map_item(*y, 2, items);
        }
    }
    if mfn.live_ins.count == 0 yo_key(*y, 0, "liveins", "[]");
    else {
        yo_out(*y, "liveins:\n");
        for mfn.live_ins {
            if it.virt {
                items: [2] Flow_Item;
                items[0] = .{"reg", yaml_scalar(mi_reg_to_string(it.phys))};
                items[1] = .{"virtual-reg", yaml_scalar(mi_reg_to_string(it.virt))};
                yo_flow_map_item(*y, 2, items);
            } else {
                items: [2] Flow_Item;
                items[0] = .{"reg", yaml_scalar(mi_reg_to_string(it.phys))};
                items[1] = .{"virtual-reg", "''"};
                yo_flow_map_item(*y, 2, items);
            }
        }
    }
    yo_out(*y, "frameInfo:\n");
    yo_key(*y, 2, "isFrameAddressTaken", bool_str(fr.frame_address_taken));
    yo_key(*y, 2, "isReturnAddressTaken", bool_str(fr.return_address_taken));
    yo_key(*y, 2, "hasStackMap", bool_str(fr.has_stack_map));
    yo_key(*y, 2, "hasPatchPoint", bool_str(fr.has_patch_point));
    yo_key(*y, 2, "stackSize", tprint("%", fr.stack_size));
    yo_key(*y, 2, "offsetAdjustment", tprint("%", fr.offset_adjustment));
    yo_key(*y, 2, "maxAlignment", tprint("%", (cast(u64) 1) << fr.max_align_log2));
    yo_key(*y, 2, "adjustsStack", bool_str(fr.adjusts_stack));
    yo_key(*y, 2, "hasCalls", bool_str(fr.has_calls));
    yo_key(*y, 2, "framePointerPolicy", "none");
    yo_key(*y, 2, "stackProtector", ifx fr.stack_protector_idx >= 0 || fr.stack_protector_idx < -1 then yaml_scalar(mi_frame_index_ref(fr.stack_protector_idx)) else "''");
    yo_key(*y, 2, "functionContext", ifx fr.function_context_idx != -1 then yaml_scalar(mi_frame_index_ref(fr.function_context_idx)) else "''");
    yo_key(*y, 2, "maxCallFrameSize", tprint("%", fr.max_call_frame_size));
    yo_key(*y, 2, "cvBytesOfCalleeSavedRegisters", tprint("%", fr.cv_bytes_of_callee_saved_registers));
    yo_key(*y, 2, "hasOpaqueSPAdjustment", bool_str(fr.has_opaque_sp_adjustment));
    yo_key(*y, 2, "hasVAStart", bool_str(fr.has_va_start));
    yo_key(*y, 2, "hasMustTailInVarArgFunc", bool_str(fr.has_must_tail_in_var_arg_func));
    yo_key(*y, 2, "hasTailCall", bool_str(fr.has_tail_call));
    yo_key(*y, 2, "isCalleeSavedInfoValid", bool_str(fr.csi_valid));
    yo_key(*y, 2, "localFrameSize", tprint("%", fr.local_frame_size));
    if fr.save_point != MI_NONE {
        yo_out(*y, "  savePoint:\n");
        yo_out(*y, tprint("    - point:           '%'\n", mi_mbb_ref(fr.save_point)));
        yo_out(*y, "      registers:       []\n");
    }
    if fr.restore_point != MI_NONE {
        yo_out(*y, "  restorePoint:\n");
        yo_out(*y, tprint("    - point:           '%'\n", mi_mbb_ref(fr.restore_point)));
        yo_out(*y, "      registers:       []\n");
    }

    // callee-saved register of a frame object
    csr_of :: (fi: s64) -> string, bool {
        for mfn.frame.csi if !it.spilled_to_reg && it.frame_idx == fi return yaml_scalar(mi_reg_to_string(it.reg)), it.restored;
        return "''", true;
    }
    nfixed := 0;
    for k: 0..fr.num_fixed_objects-1 if !fr.objects[k].is_dead nfixed += 1;
    if nfixed == 0 yo_key(*y, 0, "fixedStack", "[]");
    else {
        yo_out(*y, "fixedStack:\n");
        for k: 0..fr.num_fixed_objects-1 {
            o := *fr.objects[k];
            if o.is_dead continue;
            fi := k - fr.num_fixed_objects;
            csr, restored := csr_of(fi);
            items: [12] Flow_Item;
            items[0] = .{"id", tprint("%", k)};
            items[1] = .{"type", ifx o.is_spill_slot then "spill-slot" else "default"};
            items[2] = .{"offset", tprint("%", o.sp_offset)};
            items[3] = .{"size", tprint("%", o.size)};
            items[4] = .{"alignment", tprint("%", (cast(u64) 1) << o.align_log2)};
            items[5] = .{"stack-id", mi_stack_id_name(o.stack_id)};
            items[6] = .{"isImmutable", bool_str(o.is_immutable)};
            items[7] = .{"isAliased", bool_str(o.is_aliased)};
            items[8] = .{"callee-saved-register", csr};
            items[9] = .{"callee-saved-restored", bool_str(restored)};
            items[10] = .{"debug-info-variable", "''"};
            items[11] = .{"debug-info-expression", "''"};
            yo_flow_map_item_with_loc(*y, items);
        }
    }
    nobj := 0;
    for k: fr.num_fixed_objects..fr.objects.count-1 if !fr.objects[k].is_dead nobj += 1;
    if nobj == 0 yo_key(*y, 0, "stack", "[]");
    else {
        yo_out(*y, "stack:\n");
        for k: fr.num_fixed_objects..fr.objects.count-1 {
            o := *fr.objects[k];
            if o.is_dead continue;
            fi := k - fr.num_fixed_objects;
            csr, restored := csr_of(fi);
            name := ifx o.alloca != NONE then vname(o.alloca) else "";
            items: [12] Flow_Item;
            items[0] = .{"id", tprint("%", fi)};
            items[1] = .{"name", yaml_scalar(name)};
            items[2] = .{"type", ifx o.is_spill_slot then "spill-slot" else ifx o.is_variable_sized then "variable-sized" else "default"};
            items[3] = .{"offset", tprint("%", o.sp_offset)};
            items[4] = .{"size", tprint("%", o.size)};
            items[5] = .{"alignment", tprint("%", (cast(u64) 1) << o.align_log2)};
            items[6] = .{"stack-id", mi_stack_id_name(o.stack_id)};
            items[7] = .{"callee-saved-register", csr};
            items[8] = .{"callee-saved-restored", bool_str(restored)};
            items[9] = .{"debug-info-variable", "''"};
            items[10] = .{"debug-info-expression", "''"};
            yo_flow_map_item_with_loc(*y, items);
        }
    }
    yo_key(*y, 0, "entry_values", "[]");
    yo_key(*y, 0, "callSites", "[]");
    yo_key(*y, 0, "debugValueSubstitutions", "[]");
    if mfn.constant_pool.count == 0 yo_key(*y, 0, "constants", "[]");
    else {
        yo_out(*y, "constants:\n");
        for mfn.constant_pool {
            yo_out(*y, tprint("  - id:              %\n", it_index));
            yo_out(*y, tprint("    value:           %\n", yaml_scalar(value_as_operand_typed(it.value))));
            yo_out(*y, tprint("    alignment:       %\n", (cast(u64) 1) << it.align_log2));
            yo_out(*y, "    isTargetSpecific: false\n");
        }
    }
    if mfn.jump_tables.count {
        yo_out(*y, "jumpTable:\n");
        yo_out(*y, tprint("  kind:            %\n", mi_jt_kind_name(mfn.jt_entry_kind)));
        yo_out(*y, "  entries:\n");
        for mfn.jump_tables {
            yo_out(*y, tprint("    - id:              %\n", it_index));
            yo_out(*y, "      blocks:          [ ");
            for b: it.blocks { if it_index > 0 yo_out(*y, ", "); yo_out(*y, tprint("'%'", mi_mbb_ref(b))); }
            yo_out(*y, " ]\n");
        }
    }
    yo_out(*y, "machineFunctionInfo:\n");
    yo_key(*y, 2, "amxProgModel", ifx mfn.x86.amx_prog_model == 0 then "None" else ifx mfn.x86.amx_prog_model == 1 then "ManagedRA" else "FastConfig");
    yo_out(*y, "body:             |\n");
    body: String_Builder;
    body.allocator = temp;
    b := mfn.first_block;
    first := true;
    while b != MI_NONE {
        if !first append(*body, "\n");
        first = false;
        mi_print_block(*body, b);
        b = mbb(b).next;
    }
    // the literal block: every line indented by 2
    text := builder_to_string(*body,, allocator = temp);
    while text.count {
        nl := find_index_from_left(text, #char "\n");
        line := ifx nl < 0 then text else slice(text, 0, nl);
        text = ifx nl < 0 then "" else slice(text, nl + 1, text.count - nl - 1);
        yo_out(*y, "  ");
        yo_out(*y, line);
        yo_out(*y, "\n");
    }
    yo_out(*y, "...\n");
    append(out_sb, builder_to_string(*y.sb,, allocator = temp));
}

#scope_file

yo_flow_map_item_with_loc :: (y: *Yaml_Out, items: [] Flow_Item) {
    all: [..] Flow_Item;
    all.allocator = temp;
    for items if it.key.count array_add(*all, it);
    array_add(*all, .{"debug-info-location", "''"});
    yo_flow_map_item(y, 2, all);
}

mi_stack_id_name :: (id: u8) -> string {
    if id == {
        case 0; return "default"; case 1; return "sgpr-spill"; case 2; return "scalable-vector";
        case 3; return "wasm-local"; case 4; return "scalable-predicate-vector";
    }
    return "noalloc";
}

mi_jt_kind_name :: (k: Jt_Entry_Kind) -> string {
    if k == {
        case .BLOCK_ADDRESS; return "block-address";
        case .GP_REL64_BLOCK_ADDRESS; return "gp-rel64-block-address";
        case .GP_REL32_BLOCK_ADDRESS; return "gp-rel32-block-address";
        case .LABEL_DIFFERENCE32; return "label-difference32";
        case .LABEL_DIFFERENCE64; return "label-difference64";
        case .INLINE; return "inline";
        case .CUSTOM32; return "custom32";
    }
    return "";
}

#scope_export

// llc -stop-after: the module as a YAML literal block ("--- |", IR indented by 2), then one document per function
mi_print_module_header :: (sb: *String_Builder) {
    text := print_module_fresh();
    append(sb, "--- |\n");
    while text.count {
        nl := find_index_from_left(text, #char "\n");
        line := ifx nl < 0 then text else slice(text, 0, nl);
        text = ifx nl < 0 then "" else slice(text, nl + 1, text.count - nl - 1);
        append(sb, "  ");
        append(sb, line);
        append(sb, "\n");
    }
    append(sb, "...\n");
}
PCT :: "%";

// MachineOperand.cpp printCFI
mi_print_cfi :: (sb: *String_Builder, c: *Mc_Cfi) {
    reg :: (r: u32) -> string {
        m := mi_target_dwarf_to_reg(r);
        if m == 0 return tprint("%%dwarfreg.%", PCT, r);
        return mi_reg_to_string(m);
    }
    label :: () #expand { if `c.label.count print_to_builder(`sb, "<mcsymbol %> ", `c.label); }
    if c.op == {
        case .SAME_VALUE; append(sb, "same_value "); label(); append(sb, reg(c.reg));
        case .REMEMBER_STATE; append(sb, "remember_state "); label();
        case .RESTORE_STATE; append(sb, "restore_state "); label();
        case .OFFSET; append(sb, "offset "); label(); print_to_builder(sb, "%, %", reg(c.reg), c.offset);
        case .DEF_CFA_REGISTER; append(sb, "def_cfa_register "); label(); append(sb, reg(c.reg));
        case .DEF_CFA_OFFSET; append(sb, "def_cfa_offset "); label(); print_to_builder(sb, "%", c.offset);
        case .DEF_CFA; append(sb, "def_cfa "); label(); print_to_builder(sb, "%, %", reg(c.reg), c.offset);
        case .LLVM_DEF_ASPACE_CFA; append(sb, "llvm_def_aspace_cfa "); label(); print_to_builder(sb, "%, %, %", reg(c.reg), c.offset, c.address_space);
        case .REL_OFFSET; append(sb, "rel_offset "); label(); print_to_builder(sb, "%, %", reg(c.reg), c.offset);
        case .ADJUST_CFA_OFFSET; append(sb, "adjust_cfa_offset "); label(); print_to_builder(sb, "%", c.offset);
        case .RESTORE; append(sb, "restore "); label(); append(sb, reg(c.reg));
        case .ESCAPE;
            append(sb, "escape ");
            label();
            for i: 0..c.values.count-1 {
                if i > 0 append(sb, ", ");
                print_to_builder(sb, "0x%", formatInt(c.values[i], base = 16, minimum_digits = 2));
            }
        case .UNDEFINED; append(sb, "undefined "); label(); append(sb, reg(c.reg));
        case .REGISTER; append(sb, "register "); label(); print_to_builder(sb, "%, %", reg(c.reg), reg(c.reg2));
        case .WINDOW_SAVE; append(sb, "window_save "); label();
        case .NEGATE_RA_STATE; append(sb, "negate_ra_sign_state "); label();
        case; append(sb, "<unsupported cfi>");
    }
}

// MachineInstr::isOperandSubregIdx
mi_is_operand_subreg_idx :: (i: Mi, k: s64) -> bool {
    opc := mi(i).opcode;
    if opc == MI_TARGET_EXTRACT_SUBREG && k == 2 return true;
    if opc == MI_TARGET_INSERT_SUBREG && k == 3 return true;
    if opc == MI_TARGET_REG_SEQUENCE && k > 1 && (k % 2) == 0 return true;
    if opc == MI_TARGET_SUBREG_TO_REG && k == 2 return true;
    return false;
}

// MIRPrinter.cpp guessSuccessors + canPredictSuccessors
mi_can_predict_successors :: (b: Mbb) -> bool {
    guessed: [..] Mbb;
    guessed.allocator = temp;
    bb := mbb(b);
    i := bb.first;
    last_non_debug := MI_NONE;
    while i != MI_NONE {
        if mi(i).opcode != MI_TARGET_PHI {
            for k: 0..mi_num_operands(i)-1 {
                o := mi_op(i, k);
                if o.kind != .MBB continue;
                seen := false;
                for guessed if it == cast(Mbb) o.index seen = true;
                if !seen array_add(*guessed, cast(Mbb) o.index);
            }
        }
        if !mi_is_debug_instr(i) last_non_debug = i;
        i = mi(i).next;
    }
    fallthrough := last_non_debug == MI_NONE || !mcid_is_barrier(mi(last_non_debug).opcode);
    if fallthrough && bb.next != MI_NONE {
        seen := false;
        for guessed if it == bb.next seen = true;
        if !seen array_add(*guessed, bb.next);
    }
    if guessed.count != bb.succs.count return false;
    for guessed if it != bb.succs[it_index] return false;
    return true;
}
