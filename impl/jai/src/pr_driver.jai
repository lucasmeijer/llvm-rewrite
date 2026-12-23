// The post-RA machine passes of llc -O2 (L5.post-ra): options and dispatch. The passes are Mi_Pass entries of
// mi_llc.jai in TargetPassConfig's order (`llc -O2 -debug-pass=Structure`); at -O0 they don't run (llc -O0 doesn't
// add them). Each one can be switched off with -jai-postra-disable=<name>[,<name>...] (the llc pass names) or all
// at once with -jai-postra-disable=all, which gives the old -O0-style machine pipeline.

pr_opts: struct {
    disabled: [..] string;
    disable_all: bool;
    print_mbfi: bool;
    no_tail_dup_placement: bool;   // -tail-dup-placement=0 (MachineBlockPlacement)
    no_tail_merge: bool;           // -enable-tail-merge=false (BranchFolder)
    no_hoist_common_code: bool;    // -branch-folder-hoist-common-code=false
    no_branch_fold_placement: bool; // -branch-fold-placement=0 (MachineBlockPlacement)
    mc_print: [..] string;     // -jai-mc-print=mbfi,mdt,mpdt,mloops: with -jai-ra-mir=<file> (and -stop-after=x),
                               // print these analyses of the parsed MIR to stderr like llc -passes='print<...>'
                               // (machine-block-freq, machine-dom-tree, machine-post-dom-tree, machine-loops)      // -jai-print-mbfi: print MachineBlockFrequencyInfo after finalize-isel (to stderr)
};

pr_llc_parse_option :: (b: string) -> bool {
    if begins_with(b, "-jai-postra-disable=") {
        v := slice(b, 20, b.count - 20);
        for split(v, ",") {
            if it == "all" pr_opts.disable_all = true;
            else array_add(*pr_opts.disabled, copy_string(it));
        }
        return true;
    }
    if b == "-jai-print-mbfi" { pr_opts.print_mbfi = true; return true; }
    if b == "-tail-dup-placement=0" || b == "-tail-dup-placement=false" { pr_opts.no_tail_dup_placement = true; return true; }
    if b == "-enable-tail-merge=false" || b == "-enable-tail-merge=0" { pr_opts.no_tail_merge = true; return true; }
    if b == "-branch-folder-hoist-common-code=false" || b == "-branch-folder-hoist-common-code=0" { pr_opts.no_hoist_common_code = true; return true; }
    if b == "-branch-fold-placement=0" || b == "-branch-fold-placement=false" { pr_opts.no_branch_fold_placement = true; return true; }
    if begins_with(b, "-jai-mc-print=") {
        for split(slice(b, 14, b.count - 14), ",") array_add(*pr_opts.mc_print, copy_string(it));
        return true;
    }
    return false;
}

pr_pass_enabled :: (p: Mi_Pass) -> bool {
    if llc_opts.opt_level == 0 return false;
    if pr_opts.disable_all return false;
    name := mi_pass_name(p);
    for pr_opts.disabled if it == name return false;
    return true;
}

// called by mi_run_machine_pass after every pass (debug printing)
pr_after_pass :: (p: Mi_Pass) {
    if p == .FINALIZE_ISEL && pr_opts.print_mbfi {
        mbfi_compute();
        sb: String_Builder; sb.allocator = temp;
        mbfi_print(*sb);
        write_string(builder_to_string(*sb,, allocator = temp), to_standard_error = true);
    }
}

// the post-RA passes; returns false for a pass that isn't one of them
pr_run_pass :: (p: Mi_Pass) -> bool {
    if p == {
        case .PR_X86_AVOID_SFB; #through;
        case .PR_MACHINE_CP; #through;
        case .PR_MACHINE_LICM; #through;
        case .PR_POSTRA_SINK; #through;
        case .PR_SHRINK_WRAP; #through;
        case .PR_LATE_CLEANUP; #through;
        case .PR_BRANCH_FOLDER; #through;
        case .PR_TAIL_DUP; #through;
        case .PR_MACHINE_CP2; #through;
        case .PR_POST_RA_SCHED; #through;
        case .PR_BLOCK_PLACEMENT; #through;
        case .PR_EXEC_DOMAIN_FIX; #through;
        case .PR_BREAK_FALSE_DEPS; #through;
        case .PR_FIXUP_BW; #through;
        case .PR_FIXUP_LEA; #through;
        case .PR_FIXUP_VECTOR_CONSTANTS;
        case; return false;
    }
    if !pr_pass_enabled(p) return true;
    // no_inline: one procedure per pass (profiles attribute the cost to the pass, not to this dispatcher)
    if p == {
        case .PR_MACHINE_CP; #through;
        case .PR_MACHINE_CP2; no_inline pr_machine_cp_run();   // pr_machine_cp.jai
        case .PR_LATE_CLEANUP; no_inline pr_machine_late_cleanup_run();   // pr_late_cleanup.jai
        case .PR_BRANCH_FOLDER; no_inline pr_branch_folder_run();   // pr_branch_folder.jai
        case .PR_X86_AVOID_SFB; no_inline pr_avoid_sfb_run();   // pr_avoid_sfb.jai
        case .PR_MACHINE_LICM; no_inline pr_machine_licm_run();   // pr_machine_licm.jai
        case .PR_POSTRA_SINK; no_inline pr_postra_machine_sink_run();   // pr_postra_sink.jai
        case .PR_SHRINK_WRAP; no_inline pr_shrink_wrap_run();   // pr_shrink_wrap.jai
        case .PR_TAIL_DUP; no_inline pr_tail_duplication_run();   // pr_tail_dup.jai
        case .PR_BLOCK_PLACEMENT; no_inline pr_block_placement_run();   // pr_block_placement.jai
        case .PR_EXEC_DOMAIN_FIX; no_inline pr_execution_domain_fix_run();   // pr_exec_domain.jai
        case .PR_BREAK_FALSE_DEPS; no_inline pr_break_false_deps_run();
        case .PR_FIXUP_BW; no_inline pr_fixup_bw_insts_run();   // pr_fixup_bw.jai
        case .PR_FIXUP_LEA; no_inline pr_fixup_leas_run();   // pr_fixup_lea.jai
        case .PR_FIXUP_VECTOR_CONSTANTS; no_inline pr_fixup_vector_constants_run();   // pr_fixup_vec_const.jai
    }
    return true;
}

// -jai-ra-mir + -jai-mc-print: print the analyses of the parsed MIR function; false = not requested
pr_mir_print_analyses :: () -> bool {
    if !pr_opts.mc_print.count return false;
    mf_renumber_blocks();   // LLVM's MIR parser numbers the blocks in layout order (the printed bb.N can differ)
    for name: pr_opts.mc_print {
        sb: String_Builder; sb.allocator = temp;
        if name == {
            case "mbfi"; mbfi_compute(); mbfi_print(*sb);
            case "mdt"; mdt_compute(); mdt_print(*sb, *mdt);
            case "mpdt"; mpdt_compute(); mdt_print(*sb, *mpdt);
            case "mloops"; mdt_compute(); mloop_compute(); mloop_print(*sb);
            case; fatal("-jai-mc-print: unknown analysis '%'", name);
        }
        write_string(builder_to_string(*sb,, allocator = temp), to_standard_error = true);
    }
    return true;
}
