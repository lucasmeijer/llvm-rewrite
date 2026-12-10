// SelectionDAG printing: port of llvm/lib/CodeGen/SelectionDAG/SelectionDAGDumper.cpp (SelectionDAG::dump,
// SDNode::print/printr/print_types/print_details, DumpNodes, printOperand). Node ids print as tN with
// N = the node row, which is SDNode::PersistentId (rows are never reused). MachineMemOperand printing is a
// subset of MachineMemOperand::print ("load (s32) from %ir.x, align 4"); registers print as printReg does
// for virtual registers (%N) and physical ones ($name, via sd_phys_reg_name).

sd_vt_string :: (vt: MVT) -> string {
    if vt == .Other return "ch";
    if vt == .Glue return "glue";
    return mvt_name(vt);   // EVT::getEVTString for simple types
}

// SDNode::getOperationName
sd_operation_name :: (dag: *Sel_Dag, n: u32) -> string {
    opc := dag.n_opc[n];
    if sd_is_machine_opcode(opc) return sd_machine_opcode_name(~opc);
    if opc == ISD.Constant && sd_is_opaque(dag, n) return "OpaqueConstant";
    if opc == ISD.TargetConstant && sd_is_opaque(dag, n) return "OpaqueTargetConstant";
    if opc == ISD.Constant return "Constant";
    if opc == ISD.TargetConstant return "TargetConstant";
    if opc == ISD.CONDCODE return sd_cond_code_name(cast(u32) dag.n_aux[n]);
    return isd_node_name(opc);
}

sd_cond_code_name :: (cc: u32) -> string {
    if cc == {
        case ISD.SETOEQ; return "setoeq"; case ISD.SETOGT; return "setogt"; case ISD.SETOGE; return "setoge";
        case ISD.SETOLT; return "setolt"; case ISD.SETOLE; return "setole"; case ISD.SETONE; return "setone";
        case ISD.SETO; return "seto"; case ISD.SETUO; return "setuo"; case ISD.SETUEQ; return "setueq";
        case ISD.SETUGT; return "setugt"; case ISD.SETUGE; return "setuge"; case ISD.SETULT; return "setult";
        case ISD.SETULE; return "setule"; case ISD.SETUNE; return "setune"; case ISD.SETEQ; return "seteq";
        case ISD.SETGT; return "setgt"; case ISD.SETGE; return "setge"; case ISD.SETLT; return "setlt";
        case ISD.SETLE; return "setle"; case ISD.SETNE; return "setne"; case ISD.SETTRUE; return "settrue";
        case ISD.SETTRUE2; return "settrue2"; case ISD.SETFALSE; return "setfalse"; case ISD.SETFALSE2; return "setfalse2";
    }
    return "<<Unknown Condition Code>>";
}

// printReg for the DAG: virtual registers have bit 31 set (Register::isVirtual), %index
sd_print_reg :: (sb: *String_Builder, r: u32) {
    if r == 0 { append(sb, "$noreg"); return; }
    if r & 0x8000_0000 { print_to_builder(sb, "%1%2", "%", r & 0x7FFF_FFFF); return; }
    print_to_builder(sb, "$%", sd_phys_reg_name(r));
}

sd_print_types :: (sb: *String_Builder, dag: *Sel_Dag, n: u32) {
    for i: 0..cast(s64) sd_nvals(dag, n) - 1 {
        if i append(sb, ",");
        append(sb, sd_vt_string(sd_node_vt(dag, n, cast(u32) i)));
    }
}

sd_print_mem_operand :: (sb: *String_Builder, dag: *Sel_Dag, m: *Sd_Mem_Operand) {
    append(sb, "(");
    if m.flags & SD_MMO_VOLATILE append(sb, "volatile ");
    if m.flags & SD_MMO_NONTEMPORAL append(sb, "non-temporal ");
    if m.flags & SD_MMO_DEREFERENCEABLE append(sb, "dereferenceable ");
    if m.flags & SD_MMO_INVARIANT append(sb, "invariant ");
    if (m.flags & SD_MMO_LOAD) && (m.flags & SD_MMO_STORE) append(sb, "load store ");
    else if m.flags & SD_MMO_LOAD append(sb, "load ");
    else if m.flags & SD_MMO_STORE append(sb, "store ");
    print_to_builder(sb, "(s%)", m.size * 8);
    if m.ptr != NONE || m.fi != -0x8000_0000 {
        if m.flags & SD_MMO_LOAD append(sb, " from "); else append(sb, " into ");
        if m.ptr != NONE {
            name := vname(m.ptr);
            if name.count print_to_builder(sb, "%1ir.%2", "%", name);
            else append(sb, "%ir.<unnamed>");
        } else {
            print_to_builder(sb, "%1fixed-stack.%2", "%", m.fi);
        }
        if m.offset > 0 print_to_builder(sb, " + %", m.offset);
        else if m.offset < 0 print_to_builder(sb, " - %", -m.offset);
    }
    if m.align != m.size || (m.ptr == NONE && m.fi == -0x8000_0000) print_to_builder(sb, ", align %", m.align);
    append(sb, ")");
}

sd_print_details :: (sb: *String_Builder, dag: *Sel_Dag, n: u32) {
    f := dag.n_flags[n];
    if f & SDF_NUW append(sb, " nuw");
    if f & SDF_NSW append(sb, " nsw");
    if f & SDF_EXACT append(sb, " exact");
    if f & SDF_DISJOINT append(sb, " disjoint");
    if f & SDF_SAMESIGN append(sb, " samesign");
    if f & SDF_INBOUNDS append(sb, " inbounds");
    if f & SDF_NONNEG append(sb, " nneg");
    if f & SDF_NNAN append(sb, " nnan");
    if f & SDF_NINF append(sb, " ninf");
    if f & SDF_NSZ append(sb, " nsz");
    if f & SDF_ARCP append(sb, " arcp");
    if f & SDF_CONTRACT append(sb, " contract");
    if f & SDF_AFN append(sb, " afn");
    if f & SDF_REASSOC append(sb, " reassoc");
    if f & SDF_NOFPEXCEPT append(sb, " nofpexcept");
    opc := dag.n_opc[n];
    if sd_is_machine_opcode(opc) {
        if dag.n_nmmo[n] {
            append(sb, "<Mem:");
            for i: 0..cast(s64) dag.n_nmmo[n] - 1 {
                if i append(sb, " ");
                sd_print_mem_operand(sb, dag, *dag.mmos[dag.memref_pool[dag.n_mmo[n] + cast(u32) i]]);
            }
            append(sb, ">");
        }
        return;
    }
    if opc == {
      case ISD.Constant; #through;
      case ISD.TargetConstant;
        bits := sd_scalar_bits(sd_node_vt(dag, n, 0));
        // APInt printing is signed: operator<<(raw_ostream&, const APInt&) prints with isSigned = true
        if bits <= 64 {
            if bits == 1 print_to_builder(sb, "<%>", ifx dag.n_aux[n] then -1 else 0);
            else print_to_builder(sb, "<%>", sd_sext_bits(dag.n_aux[n], bits));
        } else {
            print_to_builder(sb, "<0x%_%>", formatInt(dag.n_aux2[n], base = 16), formatInt(dag.n_aux[n], base = 16, minimum_digits = 16));
        }
      case ISD.ConstantFP; #through;
      case ISD.TargetConstantFP;
        print_to_builder(sb, "<APFloat(%)>", dag.n_aux[n]);   // TODO: value printing
      case ISD.GlobalAddress; #through;
      case ISD.TargetGlobalAddress; #through;
      case ISD.GlobalTLSAddress; #through;
      case ISD.TargetGlobalTLSAddress;
        print_to_builder(sb, "<ptr @%>", vname(cast(Value_Id) dag.n_aux[n]));
        off := cast,no_check(s64) dag.n_aux2[n];
        if off > 0 print_to_builder(sb, " + %", off); else print_to_builder(sb, " %", off);
        if dag.n_sub[n] print_to_builder(sb, " [TF=%]", dag.n_sub[n]);
      case ISD.FrameIndex; #through;
      case ISD.TargetFrameIndex;
        print_to_builder(sb, "<%>", sd_frame_index(dag, n));
      case ISD.BasicBlock;
        print_to_builder(sb, "<%bb.%>", "%", dag.n_aux[n]);
      case ISD.Register;
        append(sb, " ");
        sd_print_reg(sb, cast(u32) dag.n_aux[n]);
      case ISD.ExternalSymbol; #through;
      case ISD.TargetExternalSymbol;
        print_to_builder(sb, "'%'", dag.symbols[dag.n_aux[n]]);
        if dag.n_sub[n] print_to_builder(sb, " [TF=%]", dag.n_sub[n]);
      case ISD.VALUETYPE;
        print_to_builder(sb, ":%", sd_vt_string(cast(MVT) dag.n_aux[n]));
      case ISD.LOAD;
        append(sb, "<");
        sd_print_mem_operand(sb, dag, sd_mmo(dag, n));
        ext := sd_load_ext_type(dag, n);
        if ext == ISD.EXTLOAD append(sb, ", anyext");
        else if ext == ISD.SEXTLOAD append(sb, ", sext");
        else if ext == ISD.ZEXTLOAD append(sb, ", zext");
        if ext != ISD.NON_EXTLOAD print_to_builder(sb, " from %", sd_vt_string(dag.n_mem_vt[n]));
        sd_print_indexed_mode(sb, sd_indexed_mode(dag, n));
        append(sb, ">");
      case ISD.STORE;
        append(sb, "<");
        sd_print_mem_operand(sb, dag, sd_mmo(dag, n));
        if sd_is_trunc_store(dag, n) print_to_builder(sb, ", trunc to %", sd_vt_string(dag.n_mem_vt[n]));
        sd_print_indexed_mode(sb, sd_indexed_mode(dag, n));
        append(sb, ">");
      case;
        if dag.n_mmo[n] != NONE {
            append(sb, "<");
            sd_print_mem_operand(sb, dag, sd_mmo(dag, n));
            append(sb, ">");
        }
    }
}
sd_print_indexed_mode :: (sb: *String_Builder, am: u32) {
    if am == {
        case ISD.PRE_INC; append(sb, ", <pre-inc>"); case ISD.PRE_DEC; append(sb, ", <pre-dec>");
        case ISD.POST_INC; append(sb, ", <post-inc>"); case ISD.POST_DEC; append(sb, ", <post-dec>");
    }
}

// SDNode::printr
sd_printr :: (sb: *String_Builder, dag: *Sel_Dag, n: u32) {
    print_to_builder(sb, "t%: ", n);
    sd_print_types(sb, dag, n);
    append(sb, " = ");
    append(sb, sd_operation_name(dag, n));
    sd_print_details(sb, dag, n);
}

sd_should_print_inline :: (dag: *Sel_Dag, n: u32) -> bool {
    if dag.n_opc[n] == ISD.EntryToken return false;
    return dag.n_nops[n] == 0;
}

sd_print_operand :: (sb: *String_Builder, dag: *Sel_Dag, v: SDValue) -> bool {
    if sd_is_null(v) { append(sb, "<null>"); return false; }
    if sd_should_print_inline(dag, v.node) {
        append(sb, sd_operation_name(dag, v.node));
        append(sb, ":");
        sd_print_types(sb, dag, v.node);
        sd_print_details(sb, dag, v.node);
        return true;
    }
    print_to_builder(sb, "t%", v.node);
    if v.res print_to_builder(sb, ":%", v.res);
    return false;
}

// SDNode::print
sd_print_node :: (sb: *String_Builder, dag: *Sel_Dag, n: u32) {
    sd_printr(sb, dag, n);
    for i: 0..cast(s64) dag.n_nops[n] - 1 {
        if i append(sb, ", "); else append(sb, " ");
        sd_print_operand(sb, dag, sd_op(dag, n, cast(u32) i));
    }
}

sd_dump_nodes :: (sb: *String_Builder, dag: *Sel_Dag, n: u32, indent: s64) {
    for i: 0..cast(s64) dag.n_nops[n] - 1 {
        op := sd_op(dag, n, cast(u32) i);
        if sd_should_print_inline(dag, op.node) continue;
        if sd_has_one_use(dag, op.node) sd_dump_nodes(sb, dag, op.node, indent + 2);
    }
    for 1..indent append(sb, " ");
    sd_print_node(sb, dag, n);
    append(sb, "\n");
}

// SelectionDAG::dump()
sd_dump :: (sb: *String_Builder, dag: *Sel_Dag) {
    print_to_builder(sb, "SelectionDAG has % nodes:\n", dag.num_nodes);
    n := dag.first;
    while n != SD_NULL_NODE {
        if !sd_has_one_use(dag, n) && n != dag.root.node && (!sd_should_print_inline(dag, n) || sd_use_empty(dag, n))
            sd_dump_nodes(sb, dag, n, 2);
        n = dag.n_next[n];
    }
    if !sd_is_null(dag.root) sd_dump_nodes(sb, dag, dag.root.node, 2);
    append(sb, "\n\n");
}

// printReg: physical registers print as the lower-cased TableGen name
sd_phys_reg_name :: (r: u32) -> string { return to_lower_copy(x86_reg_name(r),, temp); }
sd_machine_opcode_name :: (opc: u32) -> string {
    if opc >= X86.INSTRUCTION_LIST_END return tprint("<<Unknown Machine Node #%>>", ~opc);
    return x86_opcode_name(opc);
}
