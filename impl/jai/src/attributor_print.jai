// -attributor-print-dep: AADepGraph::print, AbstractAttribute::print / printWithDeps and operator<<(IRPosition)
// (llvm/lib/Transforms/IPO/Attributor.cpp), the getAsStr of every abstract attribute (llvm/lib/Transforms/IPO/
// AttributorAttributes.cpp, AAMemoryLocation's in llvm/include/llvm/Transforms/IPO/Attributor.h, the AAICVTracker
// ones of llvm/lib/Transforms/IPO/OpenMPOpt.cpp), operator<< of the potential-values states, ConstantRange::print,
// operator<<(FPClassTest) and DenormalMode::print (llvm/lib/Support/FloatingPointMode.cpp, llvm/ADT/
// FloatingPointMode.h), and the Value::print cases these need (llvm/lib/IR/AsmWriter.cpp).
//
// AADepGraph::print writes to outs(). AbstractAttribute::print(OS) passes no Attributor to getAsStr (`A` is null),
// which only shows in AADereferenceable's string ("[non-null is unknown]").

// AADepGraph::print
atr_print_dependencies :: () {
    // every Instruction::print builds a fresh SlotTracker: earlier runs of the CGSCC pass changed attributes
    printer_note_ir_changed();
    sb: String_Builder; sb.allocator = temp;
    for r: atr.root {
        // printWithDeps
        aa_print(*sb, r);
        for d: aa(r).deps {
            append(*sb, "  updates ");
            aa_print(*sb, d >> 1);
        }
        append(*sb, "\n");
    }
    write_string(builder_to_string(*sb,, allocator = temp));
}

// AbstractAttribute::print(nullptr, OS)
aa_print :: (sb: *String_Builder, i: u32) {
    a := aa(i);
    print_to_builder(sb, "[%] for CtxI ", aa_kind_name(a.kind));
    ctx := irp_ctx_i(a.pos);
    if ctx != NONE print_to_builder(sb, "'%'", inst_to_string(ctx));
    else append(sb, "<<null inst>>");
    append(sb, " at position ");
    irp_print(sb, a.pos);
    append(sb, " with state ");
    append(sb, aa_as_str(i));
    append(sb, "\n");
}

// operator<<(raw_ostream &, IRPosition::Kind)
irp_kind_str :: (k: Irp_Kind) -> string {
    if k == {
        case .INVALID; return "inv";
        case .FLOAT; return "flt";
        case .RETURNED; return "fn_ret";
        case .CALL_SITE_RETURNED; return "cs_ret";
        case .FUNCTION; return "fn";
        case .CALL_SITE; return "cs";
        case .ARGUMENT; return "arg";
        case .CALL_SITE_ARGUMENT; return "cs_arg";
    }
    return "";
}
// operator<<(raw_ostream &, const IRPosition &)
irp_print :: (sb: *String_Builder, p: Irp) {
    print_to_builder(sb, "{%:% [%@%]", irp_kind_str(irp_kind(p)), atr_value_name(irp_assoc_value(p)),
        atr_value_name(irp_anchor(p)), irp_cs_arg_no(p));
    if p.ctx != NONE print_to_builder(sb, "[cb_context:%]", inst_to_string(p.ctx));
    append(sb, "}");
}
// Value::getName (constants have none)
atr_value_name :: (v: Value_Id) -> string {
    if v == NONE return "";
    k := vkind(v);
    if k == .ARGUMENT || k == .INST || k == .BLOCK || k == .FUNCTION || k == .GLOBAL_VAR || k == .ALIAS || k == .IFUNC return vname(v);
    return "";
}

// OS << *V (Value::print)
atr_value_print :: (v: Value_Id) -> string {
    k := vkind(v);
    if k == .INST return inst_to_string(v);
    if k == .GLOBAL_VAR {
        // AssemblyWriter::printGlobal with a module slot tracker
        if print_state.dirty { printer_reset(); print_state.dirty = false; print_state.all_md = false; }
        if !print_state.module_ready {
            type_printing_init();
            process_module();
            print_state.module_ready = true;
            print_state.module_md_count = W.md_order.count;
            print_state.module_as_count = W.as_order.count;
        }
        start := W.buf.count;
        print_global(v);
        s := copy_string(slice_of_buf(start),, allocator = temp);
        W.buf.count = start;
        return s;
    }
    if k == .BLOCK {
        // AssemblyWriter::printBasicBlock (the label line starts with a newline)
        f := block_fn(v);
        printer_begin_function(f);
        start := W.buf.count;
        print_basic_block(v, v == fn_entry(f));
        s := copy_string(slice_of_buf(start),, allocator = temp);
        W.buf.count = start;
        return s;
    }
    if k == .MD_VALUE {
        // Metadata::print with a ModuleSlotTracker(M, ShouldInitializeAllMetadata = true); the module is found
        // through an instruction user (getModuleFromVal)
        m := ir.v_aux[v];
        u := ir.v_first_use[v];
        user_fn: Value_Id = NONE;
        while u != NONE && user_fn == NONE { usr := ir.u_user[u]; if vkind(usr) == .INST user_fn = inst_fn(usr); u = ir.u_next[u]; }
        if user_fn == NONE fatal("attributor: -attributor-print-dep: printing metadata without an instruction user is not supported");
        printer_begin_function(user_fn, true);
        start := W.buf.count;
        write_md_operand(m, true);
        if m != NONE && !is_inline_md(m) && is_md_node(m) {
            out(" = ");
            if ir.mds[m].distinct out("distinct ");
            if ir.mds[m].kind == .SPECIAL write_di_node(m); else write_md_tuple(m);
        }
        s := copy_string(slice_of_buf(start),, allocator = temp);
        W.buf.count = start;
        return s;
    }
    if k == .FUNCTION {
        // AssemblyWriter::printFunction with a ModuleSlotTracker(M, ShouldInitializeAllMetadata = true)
        printer_begin_function(v, true);
        start := W.buf.count;
        print_function(v);
        s := copy_string(slice_of_buf(start),, allocator = temp);
        W.buf.count = start;
        return s;
    }
    if k == .ALIAS || k == .IFUNC {
        if print_state.dirty { printer_reset(); print_state.dirty = false; print_state.all_md = false; }
        if !print_state.module_ready {
            type_printing_init();
            process_module();
            print_state.module_ready = true;
            print_state.module_md_count = W.md_order.count;
            print_state.module_as_count = W.as_order.count;
        }
        start := W.buf.count;
        if k == .ALIAS print_alias(v); else print_ifunc(v);
        s := copy_string(slice_of_buf(start),, allocator = temp);
        W.buf.count = start;
        return s;
    }
    return value_as_operand_typed(v);   // constants, arguments, inline asm
}

// ConstantRange::print
cr_print_str :: (r: Const_Range) -> string {
    if cr_is_full_set(r) return "full-set";
    if cr_is_empty_set(r) return "empty-set";
    return tprint("[%,%)", ap_to_string_signed(r.lo), ap_to_string_signed(r.hi));
}
// operator<<(raw_ostream &, FPClassTest)
fpclass_print_str :: (mask_in: u64) -> string {
    mask := mask_in;
    if mask == 0 return "(none)";
    sb: String_Builder; sb.allocator = temp;
    append(*sb, "(");
    first := true;
    for FPCLASS_NAMES {
        if (mask & it.mask) == it.mask {
            if !first append(*sb, " ");
            first = false;
            append(*sb, it.name);
            mask &= ~it.mask;
        }
    }
    append(*sb, ")");
    return builder_to_string(*sb,, allocator = temp);
}
// DenormalMode::print(OS, Legacy = true, OmitIfSame = false) of an (output, input) nibble pair
denormal_mode_print_str :: (output: u32, input: u32) -> string {
    name :: (m: u32) -> string {
        if m == DENORMAL_IEEE return "ieee";
        if m == DENORMAL_PRESERVE_SIGN return "preserve-sign";
        if m == DENORMAL_POSITIVE_ZERO return "positive-zero";
        if m == DENORMAL_DYNAMIC return "dynamic";
        return "";
    }
    return tprint("%,%", name(output), name(input));
}
// AAMemoryLocation::getMemoryLocationsAsStr
ml_locations_str :: (mlk: u64) -> string {
    if (mlk & ML_NO_LOCATIONS) == 0 return "all memory";
    if mlk == ML_NO_LOCATIONS return "no memory";
    s := "memory:";
    if (mlk & ML_NO_LOCAL_MEM) == 0 s = join(s, "stack,");
    if (mlk & ML_NO_CONST_MEM) == 0 s = join(s, "constant,");
    if (mlk & ML_NO_GLOBAL_INTERNAL_MEM) == 0 s = join(s, "internal global,");
    if (mlk & ML_NO_GLOBAL_EXTERNAL_MEM) == 0 s = join(s, "external global,");
    if (mlk & ML_NO_ARGUMENT_MEM) == 0 s = join(s, "argument,");
    if (mlk & ML_NO_INACCESSIBLE_MEM) == 0 s = join(s, "inaccessible,");
    if (mlk & ML_NO_MALLOCED_MEM) == 0 s = join(s, "malloced,");
    if (mlk & ML_NO_UNKOWN_MEM) == 0 s = join(s, "unknown,");
    s.count -= 1;   // S.pop_back()
    return s;
}

// AbstractAttribute::getAsStr(nullptr)
aa_as_str :: (i: u32) -> string {
    a := aa(i);
    s := a.s;
    assumed := (s.assumed & 1) != 0;   // BooleanState::getAssumed
    if a.kind == {
      case .NO_UNWIND; return ifx assumed then "nounwind" else "may-unwind";
      case .NO_SYNC; return ifx assumed then "nosync" else "may-sync";
      case .NO_FREE; return ifx assumed then "nofree" else "may-free";
      case .NON_NULL; return ifx assumed then "nonnull" else "may-null";
      case .MUST_PROGRESS; return ifx assumed then "mustprogress" else "may-not-progress";
      case .NO_RECURSE; return ifx assumed then "norecurse" else "may-recurse";
      case .NON_CONVERGENT; return ifx assumed then "non-convergent" else "may-be-convergent";
      case .UNDEFINED_BEHAVIOR; return ifx assumed then "undefined-behavior" else "no-ub";
      case .WILL_RETURN; return ifx assumed then "willreturn" else "may-noreturn";
      case .NO_ALIAS; return ifx assumed then "noalias" else "may-alias";
      case .NO_RETURN; return ifx assumed then "noreturn" else "may-return";
      case .NO_UNDEF; return ifx assumed then "noundef" else "may-undef-or-poison";
      case .INSTANCE_INFO; return ifx assumed then "<unique [fAa]>" else "<unknown>";
      case .PRIVATIZABLE_PTR; return ifx assumed then "[priv]" else "[no-priv]";
      case .INTRA_REACH; #through;
      case .INTER_REACH;
        return tprint("#queries(%)", a.queries.count);   // CachedReachabilityAA
      case .IS_DEAD; return dead_as_str(i);
      case .DEREFERENCEABLE;
        if s.assumed == 0 return "unknown-dereferenceable";
        // A is null: IsAssumedNonNull stays false
        return tprint("dereferenceable_or_null%<%-%> [non-null is unknown]",
            ifx (a.g.assumed & 1) != 0 then "_globally" else "", s.known, s.assumed);
      case .ALIGN; return tprint("align<%-%>", align_value(s.known), align_value(s.assumed));   // Align(getKnown()).value(): log2-rounded
      case .NO_CAPTURE;
        if bs_is_known(s, NC_NO_CAPTURE) return "known not-captured";
        if bs_is_assumed(s, NC_NO_CAPTURE) return "assumed not-captured";
        if bs_is_known(s, NC_NO_CAPTURE_MAYBE_RETURNED) return "known not-captured-maybe-returned";
        if bs_is_assumed(s, NC_NO_CAPTURE_MAYBE_RETURNED) return "assumed not-captured-maybe-returned";
        return "assumed-captured";
      case .HEAP_TO_STACK;
        good, bad := 0, 0;
        for h2s_ext(i).allocs { if it.status == H2S_INVALID bad += 1; else good += 1; }
        return tprint("[H2S] Mallocs Good/Bad: %/%", good, bad);
      case .MEM_BEHAVIOR;
        if bs_is_assumed(s, MB_NO_ACCESSES) return "readnone";
        if bs_is_assumed(s, MB_NO_WRITES) return "readonly";
        if bs_is_assumed(s, MB_NO_READS) return "writeonly";
        return "may-read/write";
      case .MEM_LOCATION; return ml_locations_str(s.assumed);
      case .DENORMAL_FP;
        // the known state (dn_mode) is also the assumed one
        m := a.dn_mode;
        r := "AADenormalFPMath[";
        if dn_nibble(m, 0) != DN_INVALID && dn_nibble(m, 1) != DN_INVALID
            r = join(r, "denormal-fp-math=", denormal_mode_print_str(dn_nibble(m, 0), dn_nibble(m, 1)));
        else r = join(r, "invalid");
        if dn_nibble(m, 2) != DN_INVALID && dn_nibble(m, 3) != DN_INVALID
            r = join(r, " denormal-fp-math-f32=", denormal_mode_print_str(dn_nibble(m, 2), dn_nibble(m, 3)));
        return join(r, "]");
      case .VALUE_CONSTANT_RANGE;
        e := vcr_ext(i);
        return tprint("range(%)<% / %>", e.bw, cr_print_str(e.known), cr_print_str(e.assumed));
      case .POTENTIAL_CONSTANT_VALUES; return pcv_state_str(i);
      case .POTENTIAL_VALUES; return pv_state_str(i);
      case .NO_FPCLASS; return tprint("nofpclass%/%", fpclass_print_str(s.known), fpclass_print_str(s.assumed));
      case .CALL_EDGES; return tprint("CallEdges[%,%]", cast(s64) a.unknown_callee, a.callees.count);
      case .ASSUMPTION_INFO;
        e := asi_ext(i);
        // the known set is sorted, the assumed one printed in DenseSet iteration order
        known: [..] string; known.allocator = temp;
        for sds_elements(*e.known.set) array_add(*known, it);
        quick_sort(known, compare_strings);
        assumed_str := ifx e.assumed.universal then "Universal" else join(..sds_elements(*e.assumed.set), ",",, allocator = temp);
        return tprint("Known [%], Assumed [%]", join(..known, ",",, allocator = temp), assumed_str);
      case .UNDERLYING_OBJECTS;
        if !aa_is_valid(i) return "<invalid>";
        sb: String_Builder; sb.allocator = temp;
        print_to_builder(*sb, "underlying objects: inter % objects, intra % objects.\n", a.inter_objs.count, a.intra_objs.count);
        if a.inter_objs.count {
            append(*sb, "inter objects:\n");
            for a.inter_objs print_to_builder(*sb, "%\n", atr_value_print(it));
        }
        if a.intra_objs.count {
            append(*sb, "intra objects:\n");
            for a.intra_objs print_to_builder(*sb, "%\n", atr_value_print(it));
        }
        return builder_to_string(*sb,, allocator = temp);
      case .GLOBAL_VALUE_INFO; return tprint("[% uses]", gvi_ext(i).uses.count);
      case .INDIRECT_CALL_INFO;
        e := ici_ext(i);
        return tprint("% indirect call site with % functions", ifx e.all_known then "eliminate" else "specialize", e.assumed.count);
      case .INVARIANT_LOAD_POINTER;
        if ilp_is_known_invariant(i) return "load-invariant pointer";
        return "non-invariant pointer";
      case .ADDRESS_SPACE;
        if !aa_is_valid(i) return "addrspace(<invalid>)";
        fatal("attributor: -attributor-print-dep: a valid AAAddressSpace (GPU targets) is not supported");
      case .NO_ALIAS_ADDR_SPACE;
        if !aa_is_valid(i) return "<invalid>";
        fatal("attributor: -attributor-print-dep: a valid AANoAliasAddrSpace (GPU targets) is not supported");
      case .ALLOCATION_INFO;
        if !aa_is_valid(i) return "allocationinfo(<invalid>)";
        sz := alloc_info_ext(i).size;
        if sz == -2 return "allocationinfo(none)";
        return tprint("allocationinfo(%)", sz);
      case .POINTER_INFO;
        e := pi_ext(i);
        r := ifx aa_is_valid(i) then tprint("PointerInfo #% bins", e.bins.keys.count) else "PointerInfo <invalid>";
        if pi_reaches_return(i) {
            offs: [..] string; offs.allocator = temp;
            for e.returned.items array_add(*offs, tprint("%", it));
            r = tprint("% (returned:%)", r, join(..offs, ", ",, allocator = temp));
        }
        return r;
      // the OpenMPOpt AAs (llvm/lib/Transforms/IPO/OpenMPOpt.cpp)
      case .EXECUTION_DOMAIN;
        total, initial, aligned := 0, 0, 0;
        for ed, bb: ed_ext(i).bed_map {
            if bb == NONE continue;
            total += 1;
            if ed.initial_thread_only initial += 1;
            if ed.reached_from_aligned_barrier_only && ed.reaching_aligned_barrier_only aligned += 1;
        }
        return tprint("[AAExecutionDomain] %/% of % executed by initial thread / aligned", initial, aligned, total);
      case .HEAP_TO_SHARED; return tprint("[AAHeapToShared] % malloc calls eligible.", h2sh_ext(i).malloc_calls.count);
      case .KERNEL_INFO;
        k := kis_ext(i);
        count_or_invalid :: (b: *Bsv) -> string { if !bsv_is_valid(b) return "<invalid>"; return tprint("%", b.set.count); }
        head := tprint("%%", ifx bsv_is_assumed(*k.spmd) then "SPMD" else "generic", ifx bsv_is_fix(*k.spmd) then " [FIX]" else "");
        return tprint("% #PRs: %, #Unknown PRs: %, #Reaching Kernels: %, #ParLevels: %, NestedPar: %", head,
            count_or_invalid(*k.known_prs), count_or_invalid(*k.unknown_prs), count_or_invalid(*k.reaching_kernel_entries),
            count_or_invalid(*k.parallel_levels), ifx k.nested_parallelism then "yes" else "no");
      case .FOLD_RUNTIME_CALL;
        if !aa_is_valid(i) return "<invalid>";
        sv := frc_ext(i).simplified;
        if sv == OV_NOVAL return "simplified value: none";
        if sv == NONE return "simplified value: nullptr";
        if vkind(sv) == .C_INT return tprint("simplified value: %", ap_to_string_signed(const_ap(sv)));
        return "simplified value: unknown";
      case .ICV_TRACKER;
        pk := a.pk;
        if pk == .FUNCTION return "ICVTrackerFunction";
        if pk == .RETURNED return "ICVTrackerFunctionReturned";
        if pk == .CALL_SITE return "ICVTrackerCallSite";
        return "ICVTrackerCallSiteReturned";
    }
    fatal("attributor: -attributor-print-dep: the state string of % is not supported", aa_kind_name(a.kind));
    return "";
}

// AAIsDead*::getAsStr
dead_as_str :: (i: u32) -> string {
    a := aa(i);
    pk := a.pk;
    if pk == .FUNCTION {
        // AAIsDeadFunction
        e := dead_fn_ext(i);
        f := irp_anchor_scope(a.pos);
        nb := 0;
        for fn_blocks(f) nb += 1;
        return tprint("Live[#BB %/%][#TBEP %][#KDE %]", e.live_blocks.count, nb, e.to_be_explored_from.count, e.known_dead_ends.count);
    }
    if pk == .CALL_SITE_RETURNED {
        if dead_is_assumed_dead(i) return "assumed-dead";
        return ifx a.s.assumed != 0 then "assumed-dead-users" else "assumed-live";
    }
    if pk == .FLOAT || pk == .ARGUMENT {
        // AAIsDeadFloating (AAIsDeadArgument derives from it)
        v := irp_assoc_value(a.pos);
        if is_inst(v) && inst_op(v) == .STORE && aa_is_valid(i) return "assumed-dead-store";
        if is_inst(v) && inst_op(v) == .FENCE && aa_is_valid(i) return "assumed-dead-fence";
    }
    return ifx dead_is_assumed_dead(i) then "assumed-dead" else "assumed-live";
}

// operator<<(raw_ostream &, const PotentialLLVMValuesState &)
pv_state_str :: (i: u32) -> string {
    sb: String_Builder; sb.allocator = temp;
    append(*sb, "set-state(< {");
    if !aa_is_valid(i) append(*sb, "full-set");
    else {
        st := pv_st(i);
        for st.set {
            if vkind(it.v) == .FUNCTION print_to_builder(*sb, "@%[%], ", vname(it.v), it.s);
            else print_to_builder(*sb, "%[%], ", atr_value_print(it.v), it.s);
        }
        if st.undef append(*sb, "undef ");
    }
    append(*sb, "} >)");
    return builder_to_string(*sb,, allocator = temp);
}
// operator<<(raw_ostream &, const PotentialConstantIntValuesState &)
pcv_state_str :: (i: u32) -> string {
    sb: String_Builder; sb.allocator = temp;
    append(*sb, "set-state(< {");
    if !aa_is_valid(i) append(*sb, "full-set");
    else {
        e := pcv_ext(i);
        for e.set print_to_builder(*sb, "%, ", ap_to_string_signed(it));
        if e.undef append(*sb, "undef ");
    }
    append(*sb, "} >)");
    return builder_to_string(*sb,, allocator = temp);
}
