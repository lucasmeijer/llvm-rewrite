// llc's code generation driver after the IR pipeline: per function, instruction selection -> machine passes ->
// AsmPrinter, or MIR output for -stop-after / -stop-before of a machine pass. (llc.cpp compileModule +
// TargetPassConfig/CodeGenTargetMachineImpl::addPassesToEmitFile; the pass order is X86PassConfig's, see
// codegen_pipeline.jai for the IR part.)
//
// The machine pass list is data (Mi_Pass), dispatched by a switch in mi_run_machine_pass.

Mi_Pass :: enum u8 {
    X86_ISEL;               // "x86-isel"            X86 DAG->DAG Instruction Selection (+ FunctionLoweringInfo)
    FINALIZE_ISEL;          // "finalize-isel"
    // SSA machine passes of llc -O1+ (TargetPassConfig::addMachineSSAOptimization + X86PassConfig::addPreRegAlloc;
    // ms_*.jai). Skipped at -O0 and with -jai-machine-ssa=0 (mi_pass_enabled).
    EARLY_TAILDUP;          // "early-tailduplication"
    OPT_PHIS;               // "opt-phis"
    STACK_COLORING;         // "stack-coloring"
    DEAD_MI_ELIM;           // "dead-mi-elimination"
    MACHINE_COMBINER;       // "machine-combiner"
    X86_CMOV_CONVERSION;    // "x86-cmov-conversion"
    EARLY_MACHINE_LICM;     // "early-machinelicm"
    MACHINE_CSE;            // "machine-cse"
    MACHINE_SINK;           // "machine-sink"
    PEEPHOLE_OPT;           // "peephole-opt"
    DEAD_MI_ELIM_2;         // "dead-mi-elimination,1"
    LRSHRINK;               // "lrshrink"
    X86_FIXUP_SETCC;        // "x86-fixup-setcc"
    X86_OPTIMIZE_LEAS;      // "x86-optimize-leas"
    X86_CF_OPT;             // "x86-cf-opt"
    PR_X86_AVOID_SFB;       // "x86-avoid-sfb" (pr_avoid_sfb.jai; L5.post-ra)
    X86_FLAGS_COPY_LOWERING;// "x86-flags-copy-lowering"
    // TargetPassConfig::addOptimizedRegAlloc (ra_l5_*.jai, ra_live_*.jai; jai_l5_liveness). Skipped at -O0 and with
    // -jai-regalloc-o2=0; PHI_ELIM / TWO_ADDRESS then run in their LiveVariables mode.
    PROCESS_IMP_DEFS;       // "processimpdefs"
    UNREACHABLE_MBB_ELIM;   // "unreachable-mbb-elimination"
    LIVE_VARIABLES;         // "livevars"
    PHI_ELIM;               // "phi-node-elimination"
    TWO_ADDRESS;            // "twoaddressinstruction"
    REGISTER_COALESCER;     // "register-coalescer"   (+ slot-indexes, liveintervals)
    MACHINE_SCHEDULER;      // "machine-scheduler"
    // greedy register allocation (ra_greedy*.jai; jai_l5_greedy): with -jai-greedy (mi_greedy_enabled) instead of
    // regallocfast. LiveIntervals is computed at GREEDY.
    GREEDY;                 // "greedy"
    VIRT_REG_REWRITER;      // "virtregrewriter"
    STACK_SLOT_COLORING;    // "stack-slot-coloring"
    REG_ALLOC_FAST;         // "regallocfast"
    // post-RA passes of -O1+ (pr_driver.jai; L5.post-ra)
    PR_MACHINE_CP;          // "machine-cp"
    PR_MACHINE_LICM;        // "machinelicm"
    X86_FP_STACKIFIER;      // "x86-codegen" (X86PassConfig::addPostRegAlloc; with greedy; jai_l5_greedy)
    PR_POSTRA_SINK;         // "postra-machine-sink"
    PR_SHRINK_WRAP;         // "shrink-wrap"
    PROLOG_EPILOG;          // "prolog-epilog"
    PR_LATE_CLEANUP;        // "machine-latecleanup"
    PR_BRANCH_FOLDER;       // "branch-folder"
    PR_TAIL_DUP;            // "tailduplication"
    PR_MACHINE_CP2;         // "machine-cp" (second instance)
    POST_RA_PSEUDO;         // "postrapseudos"
    X86_PSEUDO;             // "x86-pseudo"
    PR_POST_RA_SCHED;       // "post-RA-sched"
    PR_BLOCK_PLACEMENT;     // "block-placement"
    PR_EXEC_DOMAIN_FIX;     // "x86-execution-domain-fix"
    PR_BREAK_FALSE_DEPS;    // "break-false-deps"
    PR_FIXUP_BW;            // "x86-fixup-bw-insts"
    PR_FIXUP_LEA;           // "x86-fixup-leas"
    PR_FIXUP_VECTOR_CONSTANTS; // "x86-fixup-vector-constants"
    CFI_INSTR_INSERTER;     // "cfi-instr-inserter"   (X86 addPreEmitPass2)
}

mi_pass_name :: (p: Mi_Pass) -> string {
    if p == {
        case .X86_ISEL; return "x86-isel";
        case .FINALIZE_ISEL; return "finalize-isel";
        case .EARLY_TAILDUP; return "early-tailduplication";
        case .OPT_PHIS; return "opt-phis";
        case .STACK_COLORING; return "stack-coloring";
        case .DEAD_MI_ELIM; return "dead-mi-elimination";
        case .MACHINE_COMBINER; return "machine-combiner";
        case .X86_CMOV_CONVERSION; return "x86-cmov-conversion";
        case .EARLY_MACHINE_LICM; return "early-machinelicm";
        case .MACHINE_CSE; return "machine-cse";
        case .MACHINE_SINK; return "machine-sink";
        case .PEEPHOLE_OPT; return "peephole-opt";
        case .DEAD_MI_ELIM_2; return "dead-mi-elimination,1";
        case .LRSHRINK; return "lrshrink";
        case .X86_FIXUP_SETCC; return "x86-fixup-setcc";
        case .X86_OPTIMIZE_LEAS; return "x86-optimize-leas";
        case .X86_CF_OPT; return "x86-cf-opt";
        case .PR_X86_AVOID_SFB; return "x86-avoid-sfb";
        case .X86_FLAGS_COPY_LOWERING; return "x86-flags-copy-lowering";
        case .PROCESS_IMP_DEFS; return "processimpdefs";
        case .UNREACHABLE_MBB_ELIM; return "unreachable-mbb-elimination";
        case .LIVE_VARIABLES; return "livevars";
        case .PHI_ELIM; return "phi-node-elimination";
        case .TWO_ADDRESS; return "twoaddressinstruction";
        case .REGISTER_COALESCER; return "register-coalescer";
        case .MACHINE_SCHEDULER; return "machine-scheduler";
        case .GREEDY; return "greedy";
        case .VIRT_REG_REWRITER; return "virtregrewriter";
        case .STACK_SLOT_COLORING; return "stack-slot-coloring";
        case .X86_FP_STACKIFIER; return "x86-codegen";
        case .REG_ALLOC_FAST; return "regallocfast";
        case .PROLOG_EPILOG; return "prolog-epilog";
        case .POST_RA_PSEUDO; return "postrapseudos";
        case .X86_PSEUDO; return "x86-pseudo";
        case .CFI_INSTR_INSERTER; return "cfi-instr-inserter";
        case .PR_MACHINE_CP; return "machine-cp";
        case .PR_MACHINE_LICM; return "machinelicm";
        case .PR_POSTRA_SINK; return "postra-machine-sink";
        case .PR_SHRINK_WRAP; return "shrink-wrap";
        case .PR_LATE_CLEANUP; return "machine-latecleanup";
        case .PR_BRANCH_FOLDER; return "branch-folder";
        case .PR_TAIL_DUP; return "tailduplication";
        case .PR_MACHINE_CP2; return "machine-cp,1";
        case .PR_POST_RA_SCHED; return "post-RA-sched";
        case .PR_BLOCK_PLACEMENT; return "block-placement";
        case .PR_EXEC_DOMAIN_FIX; return "x86-execution-domain-fix";
        case .PR_BREAK_FALSE_DEPS; return "break-false-deps";
        case .PR_FIXUP_BW; return "x86-fixup-bw-insts";
        case .PR_FIXUP_LEA; return "x86-fixup-leas";
        case .PR_FIXUP_VECTOR_CONSTANTS; return "x86-fixup-vector-constants";
    }
    return "";
}

mi_llc: struct {
    stop_after: string;         // -stop-after=<pass> (a machine pass): print MIR after it
    stop_before: string;        // -stop-before=<pass> other than x86-isel
    fast_isel := -1;            // -fast-isel=<bool> (-1 = default: on at -O0)
    global_isel := -1;          // -global-isel=<bool>
    mir_selftest: bool;         // -jai-mir-selftest: build a placeholder MachineFunction per function, print MIR
    mir_text: String_Builder;
    fast_isel_stats: bool;      // -jai-fast-isel-stats: print FastISel's statistics (fi_driver.jai)
    isel_o0: bool;              // -jai-isel-o0: SelectionDAG isel at OptLevel None even for -O1+ (the old behaviour)
    machine_ssa := -1;          // -jai-machine-ssa=<bool>: the SSA machine passes (default: on at -O1+)
    run_pass: string;           // -jai-run-pass=<pass>: with -jai-ra-mir, run only this machine pass and print MIR
    phi_no_split: bool;         // -jai-phi-no-split: PHI elimination splits no critical edges (debugging)
    ra_full := -1;              // -jai-regalloc-o2-full=<bool> (default: on with greedy): also the register coalescer and the machine scheduler
                                // (off by default until the greedy allocator replaces regallocfast: with
                                // regallocfast, coalesced/scheduled code spills more and runs slower)
    ra_disabled: string;        // -jai-ra-disable=<pass,...>: skip single passes of the -jai-regalloc-o2 group (debugging)
    regalloc_o2 := -1;          // -jai-regalloc-o2=<bool>: LiveVariables-mode PHI elimination / two-address and the
                                // passes around them (default: on at -O1+; jai_l5_liveness)
    greedy := -1;               // -jai-greedy=<bool>: greedy register allocation instead of regallocfast at -O1+
                                // (default: on at -O1+; jai_l5_greedy)
    ms_disabled: string;        // -jai-ms-disable=<pass,pass,...>: skip single SSA machine passes (debugging)
    asm_selftest: bool;         // -jai-asm-selftest: every function becomes `return 42` (exercises the AsmPrinter)   // MIR output being built (-stop-after)
};

// llc option parsing for the backend switches; returns true when `a` was consumed
mi_llc_parse_option :: (a: string) -> bool {
    value_of :: (a: string) -> string { e := find_index_from_left(a, #char "="); return slice(a, e + 1, a.count - e - 1); }
    parse_bool :: (v: string, name: string) -> s32 {
        if v == "true" || v == "1" || v == "TRUE" || v == "True" return 1;
        if v == "false" || v == "0" || v == "FALSE" || v == "False" return 0;
        fatal("invalid boolean value '%' for option -%", v, name);
        return 0;
    }
    b := a;
    if begins_with(b, "--") b = slice(b, 1, b.count - 1);
    if ra_llc_parse_option(b) return true;   // the -O0 machine passes' test driver (ra_*.jai)
    if pr_llc_parse_option(b) return true;   // post-RA passes (pr_driver.jai)
    if begins_with(b, "-stop-after=") { mi_llc.stop_after = value_of(b); return true; }
    if b == "-fast-isel" { mi_llc.fast_isel = 1; return true; }
    if begins_with(b, "-fast-isel=") { mi_llc.fast_isel = parse_bool(value_of(b), "fast-isel"); return true; }
    if b == "-global-isel" { mi_llc.global_isel = 1; return true; }
    if begins_with(b, "-global-isel=") { mi_llc.global_isel = parse_bool(value_of(b), "global-isel"); return true; }
    if b == "-jai-mir-selftest" { mi_llc.mir_selftest = true; return true; }
    if b == "-jai-asm-selftest" { mi_llc.asm_selftest = true; return true; }
    if b == "-jai-isel-o0" { mi_llc.isel_o0 = true; return true; }
    if b == "-jai-fast-isel-stats" { mi_llc.fast_isel_stats = true; return true; }
    if begins_with(b, "-jai-machine-ssa=") { mi_llc.machine_ssa = parse_bool(value_of(b), "jai-machine-ssa"); return true; }
    if begins_with(b, "-jai-run-pass=") { mi_llc.run_pass = value_of(b); return true; }
    if b == "-jai-ra-debug" { ra_l5_debug = true; return true; }
    if b == "-jai-phi-no-split" { mi_llc.phi_no_split = true; return true; }
    if begins_with(b, "-jai-regalloc-o2-full=") { mi_llc.ra_full = parse_bool(value_of(b), "jai-regalloc-o2-full"); return true; }
    if begins_with(b, "-jai-ra-disable=") { mi_llc.ra_disabled = value_of(b); return true; }
    if begins_with(b, "-jai-greedy=") { mi_llc.greedy = parse_bool(value_of(b), "jai-greedy"); return true; }
    if begins_with(b, "-jai-regalloc-o2=") { mi_llc.regalloc_o2 = parse_bool(value_of(b), "jai-regalloc-o2"); return true; }
    if begins_with(b, "-jai-ms-disable=") { mi_llc.ms_disabled = value_of(b); return true; }
    if b == "-jai-no-legal-dag-combine" { xl_combine_after_legalize_dag = false; return true; }
    if b == "-jai-fold-table-selftest" { x86_fold_table_selftest(); exit(0); }
    if b == "-jai-no-preschedule" { isel_no_preschedule = true; return true; }
    if b == "-jai-sched-burr" { isel_sched_burr = true; return true; }
    if begins_with(b, "-filetype=") {
        if value_of(b) != "asm" fatal("-filetype=% is not supported (only asm)", value_of(b));
        return true;
    }
    return false;
}

// TM.Options.EnableFastISel: llc -O0 (getO0WantsFastISel) unless -fast-isel=false. (-fast-isel at -O1+ and
// optnone functions at -O1+, which LLVM also selects with FastISel, still use the SelectionDAG here.)
mi_llc_fast_isel_enabled :: () -> bool { return llc_opts.opt_level == 0 && mi_llc.fast_isel != 0 && !mi_llc.isel_o0; }

// After the IR pipeline: code generation of the whole module, written to `output` ("-" = stdout).
mi_llc_codegen :: (output: string) {
    if ra_llc_codegen(output, mi_llc.stop_after) return;   // -jai-ra-mir=<file>: MIR input driver (ra_*.jai)
    if mi_llc.global_isel == 1 fatal("unsupported: -global-isel (only SelectionDAG instruction selection)");
    if mi_llc.mir_selftest { mi_llc_selftest(output); return; }
    // -O0 selects with FastISel (fi_*.jai) unless -fast-isel=false; FastISel falls back to the SelectionDAG for
    // what it can't handle.
    stop_after_pass := -1;
    if mi_llc.stop_after.count {
        for p: enum_values_as_s64(Mi_Pass) if mi_pass_name(cast(Mi_Pass) p) == mi_llc.stop_after stop_after_pass = p;
        if stop_after_pass < 0 fatal("-stop-after=% is not supported", mi_llc.stop_after);
    }
    if stop_after_pass >= 0 { sb: String_Builder; mi_print_module_header(*sb); mi_llc.mir_text = sb; }
    else { asm_begin_module(); asm_open_output(output); }
    fn_number: s32 = 0;
    for f: ir.m_functions {
        if is_declaration(f) || glob(f).linkage == .AVAILABLE_EXTERNALLY continue;
        // Everything a function's codegen allocates in temp (both kinds: ptemp and Basic's tprint storage) is
        // released after the function is printed: module-level state (asm text, symbol tables, .Ltmp labels) is
        // on the heap. (Without this llc's peak RSS grew with the module: 14x LLVM's on SPASS.)
        fn_ptemp_mark := ptemp_get_mark();
        fn_temp_mark := get_temporary_storage_mark();
        defer { ptemp_set_mark(fn_ptemp_mark); set_temporary_storage_mark(fn_temp_mark); }
        mf_reset(f, vname(f), fn_number);
        fn_number += 1;
        stopped := mi_run_machine_pipeline(cast(Mi_Pass) ifx stop_after_pass >= 0 then stop_after_pass else 255);
        if stopped { mi_print_function(*mi_llc.mir_text); continue; }
        if time_passes tp_begin("(asm-printer)");
        asm_emit_function();
        asm_flush();
        if time_passes tp_end();
    }
    if stop_after_pass >= 0 { mi_write_output(output, builder_to_string(*mi_llc.mir_text)); return; }
    if time_passes tp_begin("(asm-printer)");
    asm_end_module_emit();   // the functions were streamed by asm_flush
    asm_close_output();
    if mi_llc.fast_isel_stats fi_print_stats();
    if time_passes tp_end();
}

// The per-function machine pipeline (TargetPassConfig order at -O0); returns true when it stopped after
// `stop_after` (then mfn is printed as MIR instead of emitted).
mi_run_machine_pipeline :: (stop_after: Mi_Pass) -> bool {
    for p: enum_values_as_s64(Mi_Pass) {
        pass := cast(Mi_Pass) p;
        if !mi_pass_enabled(pass) { if pass == stop_after return true; continue; }
        if time_passes tp_begin(mi_pass_name(pass));
        mi_run_machine_pass(pass);
        if time_passes tp_end();
        pr_after_pass(pass);
        if pass == stop_after return true;
    }
    return false;
}

// Whether llc runs pass `p` at this optimization level (TargetPassConfig's getOptLevel() checks), and the
// fall-back flags that switch a group of ported passes off.
mi_pass_enabled :: (p: Mi_Pass) -> bool {
    // greedy register allocation (jai_l5_greedy)
    if (p >= .GREEDY && p <= .STACK_SLOT_COLORING) || p == .X86_FP_STACKIFIER return mi_greedy_enabled();
    if p == .REG_ALLOC_FAST return !mi_greedy_enabled();
    if p >= .PROCESS_IMP_DEFS && p <= .LIVE_VARIABLES return mi_regalloc_o2_enabled();
    if p == .REGISTER_COALESCER return mi_regalloc_o2_full_enabled() && !mi_llc_ra_disabled("register-coalescer");
    // (the scheduler only on request until it is loaded: cgt_x86_pressure.jai)
    if p == .MACHINE_SCHEDULER return mi_regalloc_o2_full_enabled() && !mi_llc_ra_disabled("machine-scheduler");
    // X86FlagsCopyLowering runs at every level (X86PassConfig::addPreRegAlloc adds it unconditionally)
    if p == .X86_FLAGS_COPY_LOWERING return !mi_llc.asm_selftest && !(mi_llc.ms_disabled.count && mi_llc.ms_disabled == "x86-flags-copy-lowering");
    // StackColoring removes the LIFETIME markers isel emits at -O1+ even when the SSA passes are switched off
    if p == .STACK_COLORING return llc_opts.opt_level != 0 && !mi_llc.isel_o0 && !mi_llc.asm_selftest;
    if p >= .EARLY_TAILDUP && p <= .X86_FLAGS_COPY_LOWERING {
        if llc_opts.opt_level == 0 || mi_llc.machine_ssa == 0 || mi_llc.asm_selftest return false;
        if mi_llc.ms_disabled.count {
            for split(mi_llc.ms_disabled, ",",, temp) if it == mi_pass_name(p) return false;
        }
        return true;
    }
    return true;
}

mi_ms_disabled :: (name: string) -> bool {
    if !mi_llc.ms_disabled.count return false;
    for split(mi_llc.ms_disabled, ",",, temp) if it == name return true;
    return false;
}

mi_run_machine_pass :: (p: Mi_Pass) {
    if mi_llc.asm_selftest {
        if p != .X86_ISEL return;
        // a post-RA function body: movl $42, %eax; retq (with a frame-less CFI-free body)
        b := mbb_create(ir.globals[ir.v_aux[mfn.ir_func]].first_block);
        mf_push_block(b);
        m := mi_build(b, MI_NONE, X86.MOV32ri);
        mi_add_reg(m, X86.EAX, MO_DEF);
        mi_add_imm(m, 42);
        r := mi_build(b, MI_NONE, X86.RET64);
        mi_add_reg(r, X86.EAX, MO_IMPLICIT);
        mfn.properties = MFP_NO_VREGS | MFP_NO_PHIS | MFP_TRACKS_LIVENESS;
        return;
    }
    mca_before_pass(p);   // where LLVM's pipeline recomputes the machine CFG analyses (mc_loops.jai)
    if pr_run_pass(p) return;   // the post-RA passes of -O1+ (pr_driver.jai)
    if p == {
        // TODO(jai_cg_isel / jai_cg_sdag / jai_cg_lower): SelectionDAGISel::runOnMachineFunction
        case .X86_ISEL;
            // SelectionDAGISel (isel_function.jai): FunctionLoweringInfo, SelectionDAGBuilder, legalizers, matcher
            ctx: X86_Pattern_Pred_Ctx; ctx.st = *tti_get(mfn.ir_func).xl;
            // the TargetMachine/MachineFunction facts the pattern predicates read (x86_64 ELF, small code model)
            ctx.code_model = CodeModel.Small;
            ctx.position_independent = xl_reloc_model != .Static;
            ctx.reloc_static = xl_reloc_model == .Static;
            ctx.min_size = fn_has_fn_attr(mfn.ir_func, .MinSize);
            ctx.opt_for_size = ctx.min_size || fn_has_fn_attr(mfn.ir_func, .OptimizeForSize);
            ctx.calling_conv = cast(u32) glob(mfn.ir_func).cc;
            // isel runs at the requested level (load folding, the BURR scheduler); the machine passes after it are
            // the -O0 ones at every level (NOTES "Backend at -O2").
            isel_opt: s32 = ifx mi_llc.isel_o0 then cast(s32) 0 else cast(s32) llc_opts.opt_level;
            if mi_llc_fast_isel_enabled() && !fi_dont_use_fast_isel_for(mfn.ir_func) fi_select_all_basic_blocks(mfn.ir_func, *ctx);   // fi_driver.jai
            else isel_select_all_basic_blocks(mfn.ir_func, *ctx, isel_opt);
        // the -O0 machine passes (ra_*.jai)
        case .FINALIZE_ISEL; ra_used_phys_reg_mask.count = 0; lv_clear(); lis.valid = false; ra_finalize_isel_run();
        // SSA machine passes (ms_*.jai)
        case .EARLY_TAILDUP; ms_early_tail_dup_run();
        case .OPT_PHIS; ms_opt_phis_run();
        case .STACK_COLORING; ms_stack_coloring_run(only_remove_markers = mi_llc.machine_ssa == 0 || mi_ms_disabled("stack-coloring"));
        case .DEAD_MI_ELIM; ms_dead_mi_elim_run();
        case .MACHINE_COMBINER; tsm_init(); ms_machine_combiner_run();
        case .X86_CMOV_CONVERSION; tsm_init(); ms_cmov_conversion_run();
        case .EARLY_MACHINE_LICM; ms_licm_run();
        case .MACHINE_CSE; ms_machine_cse_run();
        case .MACHINE_SINK; ms_sink_run();
        case .PEEPHOLE_OPT; ms_peephole_run();
        case .DEAD_MI_ELIM_2; ms_dead_mi_elim_run();
        case .LRSHRINK; ms_live_range_shrink_run();
        case .X86_FIXUP_SETCC; ms_fixup_setcc_run();
        case .X86_OPTIMIZE_LEAS; ms_optimize_leas_run();
        case .X86_CF_OPT; ms_call_frame_opt_run();
        case .X86_FLAGS_COPY_LOWERING; ms_flags_copy_lowering_run();
        case .PROCESS_IMP_DEFS; ra_process_implicit_defs_run();
        case .UNREACHABLE_MBB_ELIM; ra_unreachable_mbb_elim_run();
        case .LIVE_VARIABLES; lv_analyze();
        case .PHI_ELIM; if lv.valid ra_phi_elimination_lv_run(); else ra_phi_elimination_run();
        case .TWO_ADDRESS; if lv.valid { ra_two_address_lv_run(); lv_clear(); } else ra_two_address_run();
        case .REGISTER_COALESCER; lis_analyze(); ra_register_coalescer_run();
        case .MACHINE_SCHEDULER; if !lis_is_current() lis_analyze(); ra_machine_scheduler_run();
        case .GREEDY;
            // LiveIntervals come from the register coalescer / machine scheduler (kept up to date) when they ran
            if !lis_is_current() lis_analyze();
            mbfi_compute();   // + MachineDominatorTree, MachineLoopInfo
            ra_greedy_run();
        case .VIRT_REG_REWRITER; ra_virt_reg_rewriter_run();
        case .STACK_SLOT_COLORING; ra_stack_slot_coloring_run();
        case .X86_FP_STACKIFIER; ra_fp_stackifier_run();
        case .REG_ALLOC_FAST; ra_regalloc_fast_run(); ra_fp_stackifier_run();   // + X86 FP Stackifier
        case .PROLOG_EPILOG; ra_pei_run();
        case .POST_RA_PSEUDO; ra_expand_post_ra_pseudos_run();
        case .X86_PSEUDO; ra_x86_expand_pseudo_run();
        case .CFI_INSTR_INSERTER; ra_cfi_instr_inserter_run();   // ra_cfi_inserter.jai
        case; fatal("unsupported: machine pass % is not implemented yet", mi_pass_name(p));
    }
}

mi_write_output :: (output: string, text: string) {
    if output == "-" write_string(text);
    else if !write_entire_file(output, text) fatal("could not write '%'", output);
}

// -jai-mir-selftest: one machine block per IR block holding placeholder instructions that exercise the tables and
// the MIR printer (a compile check for the mi_* layer until instruction selection produces real MachineFunctions).
mi_llc_selftest :: (output: string) {
    sb: String_Builder;
    mi_print_module_header(*sb);
    fn_number: s32 = 0;
    for f: ir.m_functions {
        if is_declaration(f) continue;
        mf_reset(f, vname(f), fn_number);
        fn_number += 1;
        map: Table(Value_Id, Mbb);
        map.allocator = temp;
        for blk: fn_blocks(f) {
            b := mbb_create(blk);
            mf_push_block(b);
            table_add(*map, blk, b);
        }
        for blk: fn_blocks(f) {
            found, b := table_find(*map, blk);
            prev := MREG_NONE;
            for inst: block_insts(blk) {
                if vtype(inst) == ir.t_void continue;
                r := mri_create_vreg(0);
                m := mi_build(b, MI_NONE, MI_TARGET_COPY);
                mi_add_reg(m, r, MO_DEF);
                if prev mi_add_reg(m, prev, MO_KILL);
                else mi_add_imm(m, 0);
                prev = r;
            }
            t := block_terminator(blk);
            if t != NONE {
                for s: 0..cast(s64) num_successors(t)-1 {
                    found2, sb2 := table_find(*map, get_successor(t, cast(u32) s));
                    mbb_add_successor(b, sb2);
                }
            }
        }
        fi := mfi_create_stack_object(4, 2);
        _ = fi;
        mi_print_function(*sb);
    }
    mi_write_output(output, builder_to_string(*sb));
}

// the register coalescer and the machine scheduler run (with greedy, or -jai-regalloc-o2-full=1)
mi_regalloc_o2_full_enabled :: () -> bool {
    if !mi_regalloc_o2_enabled() return false;
    if mi_llc.ra_full >= 0 return mi_llc.ra_full == 1;
    return mi_greedy_enabled();
}

// greedy register allocation replaces regallocfast (needs the optimized register allocation pipeline)
mi_greedy_enabled :: () -> bool {
    if !mi_regalloc_o2_enabled() return false;
    return mi_llc.greedy != 0;
}

// the optimized register allocation pipeline (TargetPassConfig::addOptimizedRegAlloc) is on
mi_regalloc_o2_enabled :: () -> bool {
    if mi_llc.asm_selftest return false;
    if mi_llc.regalloc_o2 >= 0 return mi_llc.regalloc_o2 == 1;
    return llc_opts.opt_level > 0;
}

mi_llc_ra_disabled :: (name: string) -> bool {
    if !mi_llc.ra_disabled.count return false;
    for split(mi_llc.ra_disabled, ",",, temp) if it == name return true;
    return false;
}
