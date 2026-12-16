// llc's IR pipeline up to instruction selection: port of llvm/tools/llc/llc.cpp (argument handling, the
// SetDataLayout callback, setFunctionAttributes) and of the IR half of llvm/lib/CodeGen/TargetPassConfig.cpp
// (addISelPasses -> addIRPasses, addCodeGenPrepare, addPassesToHandleExceptions, addISelPrepare) with
// llvm/lib/Target/X86/X86TargetMachine.cpp (X86PassConfig::addIRPasses / addISelPrepare).
//
// The legacy pass manager runs consecutive function passes as one FPPassManager: every pass on the first function,
// then every pass on the second, ... Module passes (PreISelIntrinsicLowering) split the function pass runs. Each pass
// is a `Cg_Pass` value and `cg_run_function_pass` is the switch that runs it on one function.

Cg_Pass :: enum u8 {
    OBJC_ARC_CONTRACT;
    PRE_ISEL_INTRINSIC_LOWERING;   // module pass
    EXPAND_IR_INSTS;
    ATOMIC_EXPAND;
    X86_LOWER_AMX_INTRINSICS;
    X86_LOWER_AMX_TYPE;
    LOOP_SIMPLIFY;                 // required by the loop pass manager below
    LSR_LOOP_PM;                   // LPPassManager { canon-freeze, IVUsers, loop-reduce }
    GC_LOWERING;
    SHADOW_STACK_GC_LOWERING;      // a module pass in LLVM, but it only looks at functions with gc "shadow-stack"
    UNREACHABLE_BLOCK_ELIM;
    CONSTANT_HOISTING;
    REPLACE_WITH_VECLIB;
    PARTIALLY_INLINE_LIBCALLS;
    POST_INLINE_EE_INSTRUMENT;
    SCALARIZE_MASKED_MEM_INTRIN;
    EXPAND_REDUCTIONS;
    INTERLEAVED_ACCESS;
    X86_PARTIAL_REDUCTION;
    INDIRECTBR_EXPAND;
    CODEGENPREPARE;
    DWARF_EH_PREPARE;
    INLINE_ASM_PREPARE;
    SAFE_STACK;
    STACK_PROTECTOR;
}

// TargetMachine::getOptLevel(): llc's -O level; opt creates its TargetMachine with -codegen-opt-level (default 0)
cg_tm_opt_level: u64 = 0;

llc_opts: struct {
    opt_level := 2;          // CodeGenOptLevel: 0 None, 1 Less, 2 Default, 3 Aggressive
    disable_lsr: bool;       // -disable-lsr
    disable_cgp: bool;       // -disable-cgp
    disable_consthoist: bool;  // -disable-constant-hoisting
    disable_partial_libcall_inlining: bool;  // -disable-partial-libcall-inlining
    disable_expand_reductions: bool;  // -disable-expand-reductions
    disable_replace_with_veclib: bool;   // -disable-replace-with-veclib
    disable_interleaved_access: bool;  // -lower-interleaved-accesses=false
    jai_dump_sdag: bool;
    jai_dump_sdag_selftest: bool;   // -jai-sdag-selftest (with -jai-dump-sdag)     // -jai-dump-sdag: print the initial SelectionDAGs to stderr (sd_builder.jai)
}

// The pass list of TargetPassConfig::addISelPasses for X86 up to (not including) x86-isel.
cg_build_pipeline :: (out: *[..] Cg_Pass) {
    o := llc_opts.opt_level;
    // TargetPassConfig::addISelPasses: ObjCARCContract (-O1+), PreISelIntrinsicLowering, ExpandIRInsts, addIRPasses()
    // (X86PassConfig: AtomicExpand, the two AMX passes, TargetPassConfig::addIRPasses, then InterleavedAccess and
    // X86PartialReduction at -O1+, IndirectBrExpand), addCodeGenPrepare, addPassesToHandleExceptions (DwarfEHPrepare
    // on ELF), addISelPrepare (InlineAsmPrepare, SafeStack, StackProtector). SelectOptimize is off
    // (-disable-select-optimize defaults to true), LoopTermFold too (-enable-loop-term-fold=false).
    if o > 0 array_add(out, .OBJC_ARC_CONTRACT);
    array_add(out, .PRE_ISEL_INTRINSIC_LOWERING);
    array_add(out, .EXPAND_IR_INSTS);
    array_add(out, .ATOMIC_EXPAND);
    array_add(out, .X86_LOWER_AMX_INTRINSICS);
    array_add(out, .X86_LOWER_AMX_TYPE);
    if o > 0 && !llc_opts.disable_lsr { array_add(out, .LOOP_SIMPLIFY); array_add(out, .LSR_LOOP_PM); }
    array_add(out, .GC_LOWERING);
    array_add(out, .SHADOW_STACK_GC_LOWERING);
    array_add(out, .UNREACHABLE_BLOCK_ELIM);
    if o > 0 && !llc_opts.disable_consthoist array_add(out, .CONSTANT_HOISTING);
    if o > 0 && !llc_opts.disable_replace_with_veclib array_add(out, .REPLACE_WITH_VECLIB);
    if o > 0 && !llc_opts.disable_partial_libcall_inlining array_add(out, .PARTIALLY_INLINE_LIBCALLS);
    array_add(out, .POST_INLINE_EE_INSTRUMENT);
    array_add(out, .SCALARIZE_MASKED_MEM_INTRIN);
    if !llc_opts.disable_expand_reductions array_add(out, .EXPAND_REDUCTIONS);
    if o > 0 {
        if !llc_opts.disable_interleaved_access array_add(out, .INTERLEAVED_ACCESS);
        array_add(out, .X86_PARTIAL_REDUCTION);
    }
    array_add(out, .INDIRECTBR_EXPAND);
    if o > 0 && !llc_opts.disable_cgp array_add(out, .CODEGENPREPARE);
    array_add(out, .DWARF_EH_PREPARE);
    array_add(out, .INLINE_ASM_PREPARE);
    array_add(out, .SAFE_STACK);
    array_add(out, .STACK_PROTECTOR);
}
cg_is_module_pass :: (p: Cg_Pass) -> bool { return p == .PRE_ISEL_INTRINSIC_LOWERING; }

cg_run_pipeline :: (passes: [] Cg_Pass) {
    i := 0;
    while i < passes.count {
        if cg_is_module_pass(passes[i]) {
            if time_passes tp_begin(tprint("cg:%", passes[i]));
            cg_run_module_pass(passes[i]);
            if time_passes tp_end();
            i += 1;
            continue;
        }
        j := i;
        while j < passes.count && !cg_is_module_pass(passes[j]) j += 1;
        cg_do_initialization(array_view(passes, i, j - i));
        // FPPassManager::runOnModule: functions in module order (a snapshot: passes don't add definitions)
        fns: [..] Value_Id;
        for ir.m_functions array_add(*fns, it);
        for f: fns {
            if vkind(f) != .FUNCTION || is_declaration(f) continue;
            for k: i..j-1 {
                if time_passes tp_begin(tprint("cg:%", passes[k]));
                pa := cg_run_function_pass(passes[k], f);
                fam_invalidate(f, pa);
                if time_passes tp_end();
                reset_temporary_storage();
            }
        }
        array_free(fns);
        i = j;
    }
}

// FPPassManager::doInitialization: every function pass's doInitialization(M), in pass order, before the first
// function is run
cg_ssgc: Ssgc;
cg_ssgc_active := false;
cg_do_initialization :: (passes: [] Cg_Pass) {
    for passes {
        if it == {
            case .GC_LOWERING;
                // LowerIntrinsics::doInitialization: GCModuleInfo::getFunctionInfo for every defined function
                // with a GC (an unknown strategy is a fatal error)
                collector_metadata_compute();
            case .SHADOW_STACK_GC_LOWERING;
                cg_ssgc = .{};
                cg_ssgc_active = ssgc_do_initialization(*cg_ssgc);
        }
        reset_temporary_storage();
    }
}

cg_run_module_pass :: (p: Cg_Pass) {
    if p == {
        case .PRE_ISEL_INTRINSIC_LOWERING;
            if pre_isel_intrinsic_lowering_run() {
                for ir.m_functions fam_invalidate(it, PRESERVE_NONE);
            }
        case; fatal("internal: % is not a module pass", p);
    }
    reset_temporary_storage();
}

// skipFunction(F) of a legacy FunctionPass: optnone (OptBisect is not used by llc here)
cg_skip_function :: (f: Value_Id) -> bool { return fn_has_fn_attr(f, .OptimizeNone); }

cg_run_function_pass :: (p: Cg_Pass, f: Value_Id) -> Preserved {
    if p == {
        case .OBJC_ARC_CONTRACT; return objc_arc_contract_check(f);
        case .EXPAND_IR_INSTS; return expand_ir_insts_run(f);
        case .ATOMIC_EXPAND; return atomic_expand_run(f);
        case .X86_LOWER_AMX_INTRINSICS; return x86_lower_amx_intrinsics_run(f);   // pass_x86_lower_amx_intrinsics.jai
        case .X86_LOWER_AMX_TYPE; if lower_amx_type(f) return preserved_cfg(); return PRESERVE_ALL;   // pass_x86_lower_amx_type.jai
        case .LOOP_SIMPLIFY; return loop_simplify_run(f);
        case .LSR_LOOP_PM; return lsr_loop_pm_run(f);
        case .GC_LOWERING; return gc_lowering_run(f);   // LowerIntrinsics (registry_small_passes.jai)
        case .SHADOW_STACK_GC_LOWERING;
            // ShadowStackGCLowering::runOnFunction (doInitialization ran in cg_do_initialization)
            if !cg_ssgc_active return PRESERVE_ALL;
            cg_ssgc.roots.data = null; cg_ssgc.roots.count = 0; cg_ssgc.roots.allocated = 0; cg_ssgc.roots.allocator = temp;
            cg_ssgc.offsets.data = null; cg_ssgc.offsets.count = 0; cg_ssgc.offsets.allocated = 0; cg_ssgc.offsets.allocator = temp;
            nblocks := fn_num_blocks(f);
            if !ssgc_run_on_function(*cg_ssgc, f) return PRESERVE_ALL;
            if fn_num_blocks(f) != nblocks return PRESERVE_NONE;   // EscapeEnumerator's invokes: see ssgc_run_on_function
            return ssgc_function_pa();
        case .UNREACHABLE_BLOCK_ELIM; return unreachable_block_elim_run(f);
        case .CONSTANT_HOISTING; return consthoist_run(f);
        case .REPLACE_WITH_VECLIB; return replace_with_veclib_run(f);
        case .PARTIALLY_INLINE_LIBCALLS; return partially_inline_libcalls_run(f);
        case .POST_INLINE_EE_INSTRUMENT; return ee_instrument_run(f, "ee-instrument<post-inline>");   // PostInlineEntryExitInstrumenter
        case .SCALARIZE_MASKED_MEM_INTRIN; return scalarize_masked_mem_intrin_run(f);
        case .EXPAND_REDUCTIONS; return expand_reductions_run(f);
        case .INTERLEAVED_ACCESS; return interleaved_access_run(f);
        case .X86_PARTIAL_REDUCTION; return x86_partial_reduction_run(f);
        case .INDIRECTBR_EXPAND; return indirectbr_expand_run(f);
        case .CODEGENPREPARE; return codegenprepare_run(f);
        case .DWARF_EH_PREPARE; return dwarf_eh_prepare_llc_run(f);   // pass_dwarf_eh_prepare.jai
        case .INLINE_ASM_PREPARE; return inline_asm_prepare_opt_run(f);   // registry_small_passes.jai
        case .SAFE_STACK; return safe_stack_run(f);   // pass_safe_stack.jai
        case .STACK_PROTECTOR; return stack_protector_run(f);   // pass_stack_protector.jai
        case .PRE_ISEL_INTRINSIC_LOWERING; fatal("internal: pre-isel-intrinsic-lowering is a module pass");
    }
    return PRESERVE_ALL;
}

// codegen target triple: llc's TheTriple (the module's, else -mtriple, else the default triple). TTI queries use it
// even when the module itself has no triple (TargetLibraryInfo still uses the module's).
LLC_DEFAULT_TRIPLE :: "x86_64-unknown-linux-gnu";

// The first `target triple = "..."` among the module's leading target definitions (what LLParser has parsed when it
// calls the DataLayout callback).
llc_prescan_triple :: (src: string) -> string {
    s := src;
    while s.count {
        nl := find_index_from_left(s, #char "\n");
        line := ifx nl < 0 then s else slice(s, 0, nl);
        s = ifx nl < 0 then "" else slice(s, nl + 1, s.count - nl - 1);
        t := trim(line);
        if t.count == 0 || t[0] == #char ";" continue;
        if begins_with(t, "source_filename") continue;
        if begins_with(t, "target") {
            rest := trim(slice(t, 6, t.count - 6));
            if begins_with(rest, "triple") {
                q := find_index_from_left(rest, #char "\"");
                if q < 0 return "";
                r := slice(rest, q + 1, rest.count - q - 1);
                e := find_index_from_left(r, #char "\"");
                if e < 0 return "";
                return slice(r, 0, e);
            }
            continue;
        }
        break;
    }
    return "";
}

llc_main :: () {
    tool_name = "llc";
    args := get_command_line_arguments();
    input := "";
    output := "-";
    stop_before := "";
    i := 1;
    while i < args.count {
        a := args[i];
        i += 1;
        if a == "-o" { if i >= args.count fatal("-o needs a file"); output = args[i]; i += 1; continue; }
        if a == "-O0" || a == "--O0" { llc_opts.opt_level = 0; continue; }
        if a == "-O1" || a == "--O1" { llc_opts.opt_level = 1; continue; }
        if a == "-O2" || a == "--O2" { llc_opts.opt_level = 2; continue; }
        if a == "-O3" || a == "--O3" { llc_opts.opt_level = 3; continue; }
        if begins_with(a, "-stop-before=") || begins_with(a, "--stop-before=") {
            stop_before = slice(a, find_index_from_left(a, #char "=") + 1, a.count - find_index_from_left(a, #char "=") - 1);
            continue;
        }
        if a == "-time-passes" || a == "--time-passes" { time_passes = true; continue; }   // time_passes.jai
        if a == "-mtriple" || a == "--mtriple" { if i >= args.count fatal("-mtriple needs a value"); opts.mtriple = args[i]; i += 1; continue; }
        if begins_with(a, "-") && a != "-" {
            if mi_llc_parse_option(a) continue;   // backend switches (mi_llc.jai)
            if parse_cl_opt(a) continue;
            fatal("unsupported option '%'", a);
        }
        input = a;
    }
    if stop_before.count && stop_before != "x86-isel" fatal("-stop-before=% is not supported (only -stop-before=x86-isel)", stop_before);
    if input.count == 0 fatal("no input file");
    if input == "-" fatal("reading from stdin is not supported");
    src, ok := read_entire_file(input);
    if !ok fatal("could not open input file '%'", input);
    // llc.cpp SetDataLayout: the target's data layout replaces the module's
    tt := ifx opts.mtriple.count then normalize_triple(opts.mtriple) else llc_prescan_triple(src);
    if tt.count == 0 tt = LLC_DEFAULT_TRIPLE;
    if !tti_is_x86_triple(tt) fatal("target triple '%' is not supported (only x86)", tt);
    dl, dl_ok := compute_default_datalayout(tt);
    if !dl_ok fatal("no data layout for target triple '%'", tt);
    cl_data_layout = dl;
    ir_init();
    ir.module_id = input;
    if time_passes tp_begin("(parse)");
    parse_module(src, input);
    if time_passes tp_end();
    if opts.mtriple.count ir.triple = normalize_triple(opts.mtriple);
    codegen_triple = ifx ir.triple.count then ir.triple else tt;
    if !tti_is_x86_triple(codegen_triple) fatal("target triple '%' is not supported (only x86)", codegen_triple);
    if !triple_is_x86_64_elf(codegen_triple) fatal("target triple '%' is not supported (only x86-64 ELF)", codegen_triple);
    tti_create_target_machine();
    opt_set_function_attributes();
    if ir.source_filename.count == 0 && !saw_source_filename ir.source_filename = input;
    cg_tm_opt_level = cast(u64) llc_opts.opt_level;
    libcall_lowering_info_cached = true;   // the legacy LibcallLoweringInfoWrapper is always available
    passes: [..] Cg_Pass;
    cg_build_pipeline(*passes);
    cg_run_pipeline(passes);
    if llc_opts.jai_dump_sdag {
        // debugging aid (jai_cg_sdag): the initial SelectionDAG of every block, as -debug-only=isel prints it
        sb: String_Builder;
        sd_dump_initial_dags(*sb);
        if llc_opts.jai_dump_sdag_selftest sd_selftest(*sb);
        write_string(builder_to_string(*sb), to_standard_error = true);
    }
    if stop_before != "x86-isel" { mi_llc_codegen(output); tp_report(); return; }   // mi_llc.jai
    text := print_module_fresh();
    if output == "-" write_string(text);
    else if !write_entire_file(output, text) fatal("could not write '%'", output);
}

triple_is_x86_64_elf :: (t: string) -> bool {
    tr := triple_parse(t);
    return tr.arch == .x86_64 && tr.obj == .ELF && tr.env != .GNUX32;
}

// cl::opts of the codegen IR passes (and llc's TargetPassConfig switches)
cg_parse_cl_opt :: (name: string, value: string, has_value: bool) -> bool {
    bool_opt :: (p: *bool) #expand {
        if !`has_value || `value == "true" || `value == "1" || `value == "TRUE" || `value == "True" p.* = true;
        else if `value == "false" || `value == "0" || `value == "FALSE" || `value == "False" p.* = false;
        else fatal("invalid boolean value '%' for option -%", `value, `name);
        `return true;
    }
    uint_opt :: (p: *u64) #expand {
        if !`has_value fatal("option -% needs a value", `name);
        v, ok := parse_c_uint(`value);
        if !ok fatal("invalid unsigned value '%' for option -%", `value, `name);
        p.* = cast(u64) v;
        `return true;
    }
    if name == {
        case "disable-cgp-branch-opts"; bool_opt(*cgp_cl.disable_branch_opts);
        case "disable-cgp-gc-opts"; bool_opt(*cgp_cl.disable_gc_opts);
        case "disable-cgp-select2branch"; bool_opt(*cgp_cl.disable_select_to_branch);
        case "addr-sink-using-gep"; bool_opt(*cgp_cl.addr_sink_using_geps);
        case "cgp-verify-bfi-updates"; bool_opt(*cgp_cl.verify_bfi_updates);   // verification only: no output change
        case "enable-andcmp-sinking"; bool_opt(*cgp_cl.enable_and_cmp_sinking);
        case "disable-cgp-store-extract"; bool_opt(*cgp_cl.disable_store_extract);
        case "stress-cgp-store-extract"; bool_opt(*cgp_cl.stress_store_extract);
        case "disable-cgp-ext-ld-promotion"; bool_opt(*cgp_cl.disable_ext_ld_promotion);
        case "stress-cgp-ext-ld-promotion"; bool_opt(*cgp_cl.stress_ext_ld_promotion);
        case "disable-preheader-prot"; bool_opt(*cgp_cl.disable_preheader_protect);
        case "cgp-freq-ratio-to-skip-merge"; uint_opt(*cgp_cl.freq_ratio_to_skip_merge);
        case "force-split-store"; bool_opt(*cgp_cl.force_split_store);
        case "cgp-type-promotion-merge"; bool_opt(*cgp_cl.enable_type_promotion_merge);
        case "disable-complex-addr-modes"; bool_opt(*cgp_cl.disable_complex_addr_modes);
        case "addr-sink-new-phis"; bool_opt(*cgp_cl.addr_sink_new_phis);
        case "addr-sink-new-select"; bool_opt(*cgp_cl.addr_sink_new_selects);
        // read only with a basic-block-sections profile reader (a cached bb-sections-profile-reader result, which
        // opt never has: the TargetMachine's BBSectionsFuncListBuf is empty and we register no such analysis)
        case "bbsections-guided-section-prefix"; dummy: bool; bool_opt(*dummy);
        // InterleavedAccessPass.cpp: read by the legacy pass only (the new pass manager's interleaved-access
        // always lowers)
        case "lower-interleaved-accesses"; dummy: bool; bool_opt(*dummy);
        case "addr-sink-combine-base-reg"; bool_opt(*cgp_cl.addr_sink_combine_base_reg);
        case "addr-sink-combine-base-gv"; bool_opt(*cgp_cl.addr_sink_combine_base_gv);
        case "addr-sink-combine-base-offs"; bool_opt(*cgp_cl.addr_sink_combine_base_offs);
        case "addr-sink-combine-scaled-reg"; bool_opt(*cgp_cl.addr_sink_combine_scaled_reg);
        case "cgp-split-large-offset-gep"; bool_opt(*cgp_cl.enable_gep_offset_split);
        case "cgp-icmp-eq2icmp-st"; bool_opt(*cgp_cl.enable_icmp_eq_to_icmp_st);
        case "cgp-optimize-phi-types"; bool_opt(*cgp_cl.optimize_phi_types);
        case "cgpp-huge-func"; uint_opt(*cgp_cl.huge_func_threshold);
        case "cgp-max-address-users-to-scan"; uint_opt(*cgp_cl.max_address_users_to_scan);
        case "disable-cgp-delete-phis"; bool_opt(*cgp_cl.disable_delete_phis);
        case "codegen-opt-level"; uint_opt(*cg_tm_opt_level);
        case "disable-lsr"; bool_opt(*llc_opts.disable_lsr);
        case "jai-dump-sdag"; bool_opt(*llc_opts.jai_dump_sdag);
        case "jai-sdag-selftest"; bool_opt(*llc_opts.jai_dump_sdag_selftest);
        case "disable-cgp"; bool_opt(*llc_opts.disable_cgp);
        case "disable-constant-hoisting"; bool_opt(*llc_opts.disable_consthoist);
        case "disable-partial-libcall-inlining"; bool_opt(*llc_opts.disable_partial_libcall_inlining);
        case "disable-expand-reductions"; bool_opt(*llc_opts.disable_expand_reductions);
        case "disable-replace-with-veclib"; bool_opt(*llc_opts.disable_replace_with_veclib);
    }
    return false;
}
