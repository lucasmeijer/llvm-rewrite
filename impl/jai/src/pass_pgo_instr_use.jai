// IR PGO profile use (`pgo-instr-use`, PGOInstrumentationUse; IsCS for the context-sensitive pass of
// -cspgo-kind=cspgo-instr-use-pipeline): reads the indexed profile (instrprof_reader.jai), rebuilds the
// instrumentation MST of pass_pgo_instr_gen.jai, propagates the counters to every block and edge, and annotates
// branch weights, select weights, value profiles (!prof VP), irreducible loop header weights, the entry count and
// the hot / cold attributes; the profile summary becomes the ProfileSummary / CSProfileSummary module flag.
// Ported from llvm/lib/Transforms/Instrumentation/PGOInstrumentation.cpp (PGOUseFunc, setupBBInfoEdges,
// SelectInstVisitor::annotateOneSelectInst, annotateValueSites, populateCoverage, fixFuncEntryCount, verifyFuncBFI,
// annotateAllFunctions, PGOInstrumentationUse, setProfMetadata, setIrrLoopHeaderMetadata) and
// llvm/lib/ProfileData/InstrProf.cpp (annotateValueSite with an InstrProfRecord, createPGOFuncNameMetadata).

pgo_use_cl: struct {
    test_profile_file: string;            // -pgo-test-profile-file
    test_profile_remapping_file: string;  // -pgo-test-profile-remapping-file
    max_num_annotations: u32 = 3;         // -icp-max-annotations
    max_num_memop_annotations: u32 = 4;   // -memop-max-annotations
    warn_missing := false;                // -pgo-warn-missing-function
    no_warn_mismatch := false;            // -no-pgo-warn-mismatch
    no_warn_mismatch_comdat_weak := true; // -no-pgo-warn-mismatch-comdat-weak
    emit_branch_prob := false;            // -pgo-emit-branch-prob
    fix_entry_count := true;              // -pgo-fix-entry-count
    verify_hot_bfi := false;              // -pgo-verify-hot-bfi
    verify_bfi := false;                  // -pgo-verify-bfi
    verify_bfi_ratio: u64 = 2;            // -pgo-verify-bfi-ratio
    verify_bfi_cutoff: u64 = 5;           // -pgo-verify-bfi-cutoff
    instrument_entry_given := false;      // PGOInstrumentEntry.getNumOccurrences() > 0
    instrument_loop_entries_given := false;
};

pgo_use_parse_cl_opt :: (name: string, value: string, has_value: bool) -> bool {
    o := *pgo_use_cl;
    if name == {
        case "pgo-test-profile-file"; o.test_profile_file = copy_string(prof_str(name, value, has_value));
        case "pgo-test-profile-remapping-file"; o.test_profile_remapping_file = copy_string(prof_str(name, value, has_value));
        case "icp-max-annotations"; o.max_num_annotations = cast(u32) smisc_int(name, value, has_value);
        case "memop-max-annotations"; o.max_num_memop_annotations = cast(u32) smisc_int(name, value, has_value);
        case "pgo-warn-missing-function"; o.warn_missing = smisc_bool(name, value, has_value);
        case "no-pgo-warn-mismatch"; o.no_warn_mismatch = smisc_bool(name, value, has_value);
        case "no-pgo-warn-mismatch-comdat-weak"; o.no_warn_mismatch_comdat_weak = smisc_bool(name, value, has_value);
        case "pgo-emit-branch-prob"; o.emit_branch_prob = smisc_bool(name, value, has_value);
        case "pgo-fix-entry-count"; o.fix_entry_count = smisc_bool(name, value, has_value);
        case "pgo-verify-hot-bfi"; o.verify_hot_bfi = smisc_bool(name, value, has_value);
        case "pgo-verify-bfi"; o.verify_bfi = smisc_bool(name, value, has_value);
        case "pgo-verify-bfi-ratio"; o.verify_bfi_ratio = cast(u64) smisc_int(name, value, has_value);
        case "pgo-verify-bfi-cutoff"; o.verify_bfi_cutoff = cast(u64) smisc_int(name, value, has_value);
        case "pgo-view-counts"; #through;
        case "pgo-view-raw-counts"; #through;
        case "pgo-view-block-coverage-graph";
            if !has_value || (value != "none" && value != "false" && value != "0")
                fatal("unsupported option '-%' (CFG views and debug dumps of PGO counts are not ported)", name);
        case "pgo-trace-func-hash";   // only LLVM_DEBUG output
        case; return false;
    }
    return true;
}
pgo_use_takes_value :: (n: string) -> bool {
    for string.["pgo-test-profile-file", "pgo-test-profile-remapping-file", "icp-max-annotations", "memop-max-annotations",
                "pgo-verify-bfi-ratio", "pgo-verify-bfi-cutoff", "pgo-trace-func-hash"] if n == it return true;
    return false;
}

VALUE_PROF_KIND_DESCR :: string.["indirect call target", "memory intrinsic functions size", "The profiled address point of the vtable"];

// DiagnosticInfoPGOProfile: "<file>: <msg>" as a warning (opt continues) or an error (no output, exit 1)
pgo_diag_warning :: (file: string, msg: string) { print_to_stderr("warning: %: %\n", file, msg); }
pgo_diag_error :: (file: string, msg: string) { ctx_emit_error(tprint("%: %", file, msg)); }

// PGOUseEdge / PGOUseBBInfo: the use-side state, parallel to the MST's edges and BB infos
Use_Edge :: struct { has_count: bool; count: u64; }
Use_Bb :: struct {
    has_count: bool;
    count: u64;
    unknown_in: s32;
    unknown_out: s32;
    in_edges: [..] s64;
    out_edges: [..] s64;
}

Pgo_Freq_Attr :: enum u8 { NORMAL; COLD; HOT; }
Pgo_Use_Func :: struct {
    f: Value_Id;
    fp: Func_Pgo;
    is_cs: bool;
    bfi: *Bfi;
    psi: *Psi;
    record: Ipr_Record;
    program_max_count: u64;
    count_position: u32;
    profile_count_size: u32;
    freq_attr: Pgo_Freq_Attr;
    edges: [..] Use_Edge;
    bbs: [..] Use_Bb;
}

puf_bb :: (u: *Pgo_Use_Func, b: Value_Id) -> *Use_Bb {
    k := mst_find_bb_info(*u.fp.mst, b);
    assert(k >= 0, "PGO use: no BB info");
    return *u.bbs[k];
}
puf_find_bb :: (u: *Pgo_Use_Func, b: Value_Id) -> *Use_Bb {
    k := mst_find_bb_info(*u.fp.mst, b);
    if k < 0 return null;
    return *u.bbs[k];
}
// grow the parallel arrays to the MST (getInstrBB adds edges and blocks while splitting critical edges)
puf_sync :: (u: *Pgo_Use_Func) {
    while u.edges.count < u.fp.mst.edges.count array_add(*u.edges, .{});
    while u.bbs.count < u.fp.mst.bb_infos.count {
        b: Use_Bb; b.in_edges.allocator = temp; b.out_edges.allocator = temp;
        array_add(*u.bbs, b);
    }
}

// handleInstrProfError
puf_handle_error :: (u: *Pgo_Use_Func, e: Ipr_Error, mismatched_sum: u64) {
    f := u.f;
    skip := false;
    if e == .UNKNOWN_FUNCTION {
        skip = !pgo_use_cl.warn_missing;
    } else if e == .HASH_MISMATCH || e == .MALFORMED {
        l := glob(f).linkage;
        skip = pgo_use_cl.no_warn_mismatch ||
               (pgo_use_cl.no_warn_mismatch_comdat_weak && (glob(f).comdat >= 0 || l == .WEAK_ANY || l == .AVAILABLE_EXTERNALLY));
        pgo_annotate_function_with_hash_mismatch(f);
    }
    if skip return;
    msg := tprint("% % Hash = % up to % count discarded", ipr_error_string(e), vname(f), u.fp.function_hash, mismatched_sum);
    pgo_diag_warning(ir.module_id, msg);
}

// annotateFunctionWithHashMismatch
pgo_annotate_function_with_hash_mismatch :: (f: Value_Id) {
    NAME :: "instr_prof_hash_mismatch";
    kind := md_kind_id("annotation");
    names: [..] Md_Id; names.allocator = temp;
    existing := get_metadata(f, kind);
    if existing != NONE {
        for k: 0..cast(s64) md_nops(existing) - 1 {
            n := md_op(existing, cast(u32) k);
            if n != NONE && ir.mds[n].kind == .STRING && ir.mds[n].str == NAME return;
            array_add(*names, n);
        }
    }
    array_add(*names, md_string(NAME));
    set_metadata(f, kind, md_tuple(names, false));
}

// getRecord
puf_get_record :: (u: *Pgo_Use_Func, r: *Ipr_Reader) -> bool {
    rec, e, mismatched := ipr_get_instr_prof_record(r, u.fp.func_name, u.fp.function_hash, u.fp.deprecated_func_name);
    if e != .SUCCESS {
        puf_handle_error(u, e, mismatched);
        return false;
    }
    u.record = rec;
    u.program_max_count = ipr_max_function_count(r, u.is_cs);
    return true;
}

// setupBBInfoEdges
puf_setup_bb_info_edges :: (u: *Pgo_Use_Func) {
    if u.fp.has_bci return;
    for e, k: u.fp.mst.edges {
        if e.removed continue;
        s := puf_bb(u, e.src);
        array_add(*s.out_edges, k); s.unknown_out += 1;
        d := puf_bb(u, e.dest);
        array_add(*d.in_edges, k); d.unknown_in += 1;
    }
}

puf_set_edge_count_of :: (u: *Pgo_Use_Func, k: s64, v: u64) {
    u.edges[k].has_count = true; u.edges[k].count = v;
    puf_bb(u, u.fp.mst.edges[k].src).unknown_out -= 1;
    puf_bb(u, u.fp.mst.edges[k].dest).unknown_in -= 1;
}

// setInstrumentedCounts
puf_set_instrumented_counts :: (u: *Pgo_Use_Func, counts: [] u64) -> bool {
    instrument_bbs: [..] Value_Id; instrument_bbs.allocator = temp;
    fpi_get_instrument_bbs(*u.fp, *instrument_bbs);
    puf_sync(u);
    puf_setup_bb_info_edges(u);
    num_counters := cast(u64) instrument_bbs.count + u.fp.num_selects;
    if num_counters != cast(u64) counts.count return false;
    entry := fn_entry(u.f);
    i := 0;
    for b: instrument_bbs {
        v := counts[i]; i += 1;
        if b == entry && v == 0 v = 1;
        info := puf_bb(u, b);
        info.has_count = true; info.count = v;
    }
    u.profile_count_size = cast(u32) counts.count;
    u.count_position = cast(u32) i;
    for e, k: u.fp.mst.edges {
        if e.removed || e.in_mst continue;
        si := puf_bb(u, e.src);
        if si.has_count && si.out_edges.count == 1 puf_set_edge_count_of(u, k, si.count);
        else {
            di := puf_bb(u, e.dest);
            if di.has_count && di.in_edges.count == 1 puf_set_edge_count_of(u, k, di.count);
        }
        if u.edges[k].has_count continue;
        puf_set_edge_count_of(u, k, 0);
    }
    return true;
}

// PGOUseFunc::setEdgeCount(Edges, Value): the one unknown edge
puf_set_unknown_edge_count :: (u: *Pgo_Use_Func, edges: [] s64, v: u64) {
    for k: edges {
        if u.edges[k].has_count continue;
        puf_set_edge_count_of(u, k, v);
        return;
    }
    fatal("internal: pgo-instr-use: cannot find the unknown count edge");
}

// readCounters
puf_read_counters :: (u: *Pgo_Use_Func, all_zeros: *bool, pseudo: *int) -> bool {
    pseudo.* = ipr_count_pseudo_kind(*u.record);
    if pseudo.* != IPR_NOT_PSEUDO return true;
    sum: u64 = 0;
    for u.record.counts sum += it;
    all_zeros.* = sum == 0;
    // getBBInfo(nullptr): the fake node's unknown counts start at 2 (setupBBInfoEdges adds its edges on top)
    puf_sync(u);
    fake := puf_bb(u, NONE);
    fake.unknown_out = 2; fake.unknown_in = 2;
    if !puf_set_instrumented_counts(u, u.record.counts) {
        pgo_diag_warning(ir.module_id, tprint("Inconsistent number of counts in %: the profile may be stale or there is a function name collision.", vname(u.f)));
        return false;
    }
    return true;
}

sum_edge_count :: (u: *Pgo_Use_Func, edges: [] s64) -> u64 {
    total: u64 = 0;
    for k: edges {
        if u.fp.mst.edges[k].removed continue;
        if u.edges[k].has_count total += u.edges[k].count;
    }
    return total;
}

// populateCounters
puf_populate_counters :: (u: *Pgo_Use_Func) {
    f := u.f;
    blocks: [..] Value_Id; blocks.allocator = temp;
    for fn_blocks(f) array_add(*blocks, it);
    changes := true;
    while changes {
        changes = false;
        for < bb: blocks {
            bi := puf_find_bb(u, bb);
            if !bi continue;
            if !bi.has_count {
                if bi.unknown_out == 0 { bi.count = sum_edge_count(u, bi.out_edges); bi.has_count = true; changes = true; }
                else if bi.unknown_in == 0 { bi.count = sum_edge_count(u, bi.in_edges); bi.has_count = true; changes = true; }
            }
            if bi.has_count {
                if bi.unknown_out == 1 {
                    total: u64 = 0;
                    out_sum := sum_edge_count(u, bi.out_edges);
                    if bi.count > out_sum total = bi.count - out_sum;
                    puf_set_unknown_edge_count(u, bi.out_edges, total);
                    changes = true;
                }
                if bi.unknown_in == 1 {
                    total: u64 = 0;
                    in_sum := sum_edge_count(u, bi.in_edges);
                    if bi.count > in_sum total = bi.count - in_sum;
                    puf_set_unknown_edge_count(u, bi.in_edges, total);
                    changes = true;
                }
            }
        }
    }
    for bb: blocks {
        bi := puf_find_bb(u, bb);
        if bi && !bi.has_count fatal("internal: pgo-instr-use: BB count is not valid");
    }
    // annotate the selects (this may fix impossible block counts)
    puf_annotate_selects(u);
    assert(u.count_position == u.profile_count_size);
    entry_count := puf_bb(u, fn_entry(f)).count;
    max_count := entry_count;
    for bb: blocks {
        bi := puf_find_bb(u, bb);
        if !bi continue;
        max_count = max(max_count, bi.count);
    }
    if max_count > 0 && entry_count == 0 entry_count = 1;
    fn_set_entry_count(f, entry_count);
    // markFunctionAttributes
    if psi_is_hot_count(u.psi, entry_count) u.freq_attr = .HOT;
    else if psi_is_cold_count(u.psi, max_count) u.freq_attr = .COLD;
}

// SelectInstVisitor in VM_annotate mode
puf_annotate_selects :: (u: *Pgo_Use_Func) {
    if !pgo_gen_cl.instr_select || pgo_gen_cl.function_entry_coverage || u.fp.has_bci return;
    for bb: fn_blocks(u.f) for si: block_insts(bb) {
        if inst_op(si) != .SELECT || is_vector_type(vtype(op(si, 0))) continue;
        counts := u.record.counts;
        assert(u.count_position < cast(u32) counts.count, "Out of bound access of counters");
        sc: [2] u64;
        sc[0] = counts[u.count_position];
        u.count_position += 1;
        total: u64 = 0;
        bi := puf_find_bb(u, inst_block(si));
        if bi {
            total = bi.count;
            if total < sc[0] bi.count = sc[0];
        }
        sc[1] = ifx total > sc[0] then total - sc[0] else 0;
        mx := max(sc[0], sc[1]);
        if mx pgo_use_set_prof_metadata(si, sc, mx);
    }
}

// getBranchCondString
pgo_branch_cond_string :: (ti: Value_Id) -> string {
    if inst_op(ti) != .CONDBR return "";
    c := op(ti, 0);
    if !is_inst(c) || inst_op(c) != .ICMP return "";
    sb: String_Builder; sb.allocator = temp;
    print_to_builder(*sb, "%_", icmp_pred_name(inst_pred(c)));
    append(*sb, type_to_string(vtype(op(c, 0))));
    rhs := op(c, 1);
    if vkind(rhs) == .C_INT {
        a := const_ap(rhs);
        if ap_is_zero(a) append(*sb, "_Zero");
        else if ap_is_one(a) append(*sb, "_One");
        else if ap_is_all_ones(a) append(*sb, "_MinusOne");
        else append(*sb, "_Const");
    }
    return builder_to_string(*sb,, allocator = temp);
}

// llvm::setProfMetadata(TI, EdgeCounts, MaxCount) with the -pgo-emit-branch-prob remark
pgo_use_set_prof_metadata :: (ti: Value_Id, counts: [] u64, max_count: u64) {
    scale := pgo_count_scale(max_count);
    w := NewArray(counts.count, u32,, allocator = temp);
    for counts w[it_index] = pgo_scale_branch_count(it, scale);
    misexpect_check_expect_annotations(ti, w, false);
    prof_set_branch_weights(ti, w, false);
    if !pgo_use_cl.emit_branch_prob return;
    cond := pgo_branch_cond_string(ti);
    if cond.count == 0 return;
    wsum: u64 = 0;
    for w wsum += it;
    total: u64 = 0;
    for counts total += it;
    s := pgo_count_scale(wsum);
    bp := bp_make(pgo_scale_branch_count(w[0], s), pgo_scale_branch_count(wsum, s));
    r := rem_at_inst(.PASSED, "pgo-instrumentation", "pgo-instrumentation", ti);
    rem_add(*r, cond);
    rem_add(*r, " is true with probability : ");
    rem_add(*r, tprint("% (total count : %)", bp_to_string(bp), total));
    rem_fix_hotness_fresh(*r, inst_fn(ti));
    rem_emit(*r);
}

// setBranchWeights
puf_set_branch_weights :: (u: *Pgo_Use_Func) {
    for bb: fn_blocks(u.f) {
        ti := block_terminator(bb);
        n := num_successors(ti);
        if n < 2 continue;
        o := inst_op(ti);
        if !(o == .CONDBR || o == .SWITCH || o == .INDIRECTBR || o == .INVOKE || o == .CALLBR) continue;
        info := puf_bb(u, bb);
        if !info.count continue;
        counts := NewArray(n, u64,, temp);
        mx: u64 = 0;
        for k: info.out_edges {
            e := u.fp.mst.edges[k];
            if e.dest == NONE continue;
            sn: u32 = 0;
            for j: 0..n-1 if get_successor(ti, j) == e.dest { sn = j; break; }
            c := u.edges[k].count;
            if c > mx mx = c;
            counts[sn] = c;
        }
        if mx pgo_use_set_prof_metadata(ti, counts, mx);
        else pgo_diag_warning(ir.module_id, tprint("Profile in % partially ignored, possibly due to the lack of a return path.", vname(u.f)));
    }
}

// annotateIrrLoopHeaderWeights
puf_annotate_irr_loop_header_weights :: (u: *Pgo_Use_Func) {
    for bb: fn_blocks(u.f) {
        is_ibr_target := false;
        preds: [..] Value_Id; preds.allocator = temp;
        block_predecessors(bb, *preds);
        for p: preds if inst_op(block_terminator(p)) == .INDIRECTBR { is_ibr_target = true; break; }
        if bfi_is_irr_loop_header(u.bfi, bb) || is_ibr_target {
            ti := block_terminator(bb);
            c := puf_bb(u, bb).count;
            set_metadata(ti, md_kind_id("irr_loop"), md_tuple(.[md_string("loop_header_weight"), md_value(const_int(ir.t_i64, c))], false));
        }
    }
}

// setBlockUniformityAttribute (offload profiling: only profiles with uniformity bits)
puf_set_block_uniformity :: (u: *Pgo_Use_Func) {
    if u.record.uniformity.count == 0 return;
    bbs: [..] Value_Id; bbs.allocator = temp;
    fpi_get_instrument_bbs(*u.fp, *bbs);
    puf_sync(u);
    for bb, i: bbs {
        if bb == NONE || block_terminator(bb) == NONE continue;
        uni := ipr_is_block_uniform(*u.record, cast(u64) i);
        set_metadata(block_terminator(bb), md_kind_id("block_uniformity_profile"), md_tuple(.[md_value(const_int(ir.t_i1, ifx uni then cast(u64) 1 else 0))], false));
    }
}

// createPGOFuncNameMetadata / createPGONameMetadata
pgo_create_name_metadata :: (g: Value_Id, md_name: string, pgo_name: string) {
    if vname(g) == pgo_name return;
    kind := md_kind_id(md_name);
    if get_metadata(g, kind) != NONE return;
    set_metadata(g, kind, md_tuple(.[md_string(pgo_name)], false));
}

pgo_max_num_annotations :: (kind: u32) -> u32 {
    if kind == IPVK_MEMOP_SIZE return pgo_use_cl.max_num_memop_annotations;
    if kind == IPVK_VTABLE_TARGET return icp_cl.max_num_vtable_annotations;
    return pgo_use_cl.max_num_annotations;
}

// annotateValueSites
puf_annotate_value_sites :: (u: *Pgo_Use_Func) {
    if pgo_gen_cl.disable_vp return;
    pgo_create_name_metadata(u.f, "PGOFuncName", u.fp.func_name);
    for kind: 0..cast(u32) IPVK_LAST {
        num_sites := u.record.sites[kind].count;
        sites := *u.fp.value_sites[kind];
        if num_sites > 0 && kind == IPVK_VTABLE_TARGET && num_sites != sites.count && icp_cl.max_num_vtable_annotations != 0 {
            sites.count = 0;
            vp_collect(u.f, IPVK_VTABLE_TARGET, sites);
        }
        if num_sites != sites.count {
            pgo_diag_warning(ir.module_id, tprint("Inconsistent number of value sites for % profiling in \"%\", possibly due to the use of a stale profile.", VALUE_PROF_KIND_DESCR[kind], vname(u.f)));
            continue;
        }
        for cand, idx: sites.* {
            // annotateValueSite(M, Inst, InstrProfR, Kind, Index, MaxMDCount)
            vds := u.record.sites[kind][idx];
            if vds.count == 0 continue;
            sum: u64 = 0;
            for vds { s := sum + it.count; sum = ifx s < sum then 0xFFFF_FFFF_FFFF_FFFF else s; }
            vp_annotate_value_site(cand.annotated, vds, sum, kind, pgo_max_num_annotations(kind));
        }
    }
}

// populateCoverage (-pgo-block-coverage profiles)
puf_populate_coverage :: (u: *Pgo_Use_Func) {
    f := u.f;
    counts := u.record.counts;
    coverage: Table(Value_Id, bool); coverage.allocator = temp;
    index := 0;
    for bb: fn_blocks(f) if bci_should_instrument_block(*u.fp.bci, bb) {
        table_set(*coverage, bb, counts[index] != 0);
        index += 1;
    }
    assert(index == counts.count);
    // InverseDependencies: B in Inv[A] if A covered => B covered
    inv: Table(Value_Id, [..] Value_Id); inv.allocator = temp;
    for bb: fn_blocks(f) {
        k := bci_idx(*u.fp.bci, bb);
        deps: [..] Value_Id; deps.allocator = temp;
        for u.fp.bci.pred_deps[k] bci_set_insert(*deps, it);
        for u.fp.bci.succ_deps[k] bci_set_insert(*deps, it);
        for dep: deps {
            l := table_find_pointer(*inv, dep);
            if !l { e: [..] Value_Id; e.allocator = temp; l = table_add(*inv, dep, e); }
            array_add(l, bb);
        }
    }
    cov :: (t: *Table(Value_Id, bool), b: Value_Id) -> bool { found, c := table_find(t, b); return found && c; }
    stack: [..] Value_Id; stack.allocator = temp;
    for c, b: coverage if c array_add(*stack, b);
    while stack.count {
        cb := pop(*stack);
        l := table_find_pointer(*inv, cb);
        if !l continue;
        for b: l.* {
            if cov(*coverage, b) continue;
            table_set(*coverage, b, true);
            array_add(*stack, b);
        }
    }
    fn_set_entry_count(f, ifx cov(*coverage, fn_entry(f)) then cast(u64) 10000 else 0);
    succs: [..] Value_Id; succs.allocator = temp;
    for bb: fn_blocks(f) {
        succs.count = 0;
        block_successors(bb, *succs);
        if succs.count < 2 continue;
        w := NewArray(succs.count, u32,, temp);
        for s, k: succs w[k] = ifx cov(*coverage, s) || !cov(*coverage, bb) then cast(u32) 1 else 0;
        prof_set_branch_weights(block_terminator(bb), w, false);
    }
    if !pgo_use_cl.verify_bfi return;
    // count the blocks whose coverage disagrees with a fresh BFI (only reported with -pgo-verify-bfi)
    dt := dt_new(false); dt_recalculate(dt, f); defer dt_free(dt);
    li := li_new(f); li_analyze(li, dt); defer li_free(li);
    bpi := bpi_calculate(f, li, null, null, no_tli = true); defer bpi_free(bpi);
    bfi := bfi_calculate(f, bpi, li); defer bfi_free(bfi);
    corrupt := 0;
    for bb: fn_blocks(f) {
        ok, c := bfi_profile_count_from_freq(bfi, f, bfi_get_block_freq(bfi, bb));
        dead := ok && c == 0;
        if cov(*coverage, bb) == dead corrupt += 1;
    }
    if corrupt pgo_diag_warning(ir.module_id, tprint("Found inconsistent block coverage for function % in % blocks.", vname(f), corrupt));
}

// a fresh LoopInfo / BranchProbabilityInfo (no TLI) / BlockFrequencyInfo of the annotated function
Pgo_Fresh_Bfi :: struct { dt: *Dom_Tree; li: *Loop_Info; bpi: *Bpi; bfi: *Bfi; }
pgo_fresh_bfi :: (f: Value_Id) -> Pgo_Fresh_Bfi {
    r: Pgo_Fresh_Bfi;
    r.dt = dt_new(false); dt_recalculate(r.dt, f);
    r.li = li_new(f); li_analyze(r.li, r.dt);
    r.bpi = bpi_calculate(f, r.li, null, null, no_tli = true);
    r.bfi = bfi_calculate(f, r.bpi, r.li);
    return r;
}
pgo_fresh_bfi_free :: (r: *Pgo_Fresh_Bfi) { bfi_free(r.bfi); bpi_free(r.bpi); li_free(r.li); dt_free(r.dt); }

// fixFuncEntryCount
pgo_fix_func_entry_count :: (u: *Pgo_Use_Func) {
    f := u.f;
    nb := pgo_fresh_bfi(f);
    defer pgo_fresh_bfi_free(*nb);
    sum_count: float64 = 0;
    sum_bfi: float64 = 0;
    for bb: fn_blocks(f) {
        bi := puf_find_bb(u, bb);
        if !bi continue;
        _, bc := bfi_profile_count_from_freq(nb.bfi, f, bfi_get_block_freq(nb.bfi, bb));
        sum_count += cast(float64) bi.count;
        sum_bfi += cast(float64) bc;
    }
    if sum_count == 0 return;
    if sum_bfi == sum_count return;
    scale := sum_count / sum_bfi;
    if scale < 1.001 && scale > 0.999 return;
    entry := puf_bb(u, fn_entry(f)).count;
    new_entry := cast(u64) (0.5 + cast(float64) entry * scale);
    if new_entry == 0 new_entry = 1;
    if new_entry != entry fn_set_entry_count(f, new_entry);
}

// verifyFuncBFI
pgo_verify_func_bfi :: (u: *Pgo_Use_Func, hot_threshold: u64, cold_threshold: u64) {
    f := u.f;
    nb := pgo_fresh_bfi(f);
    defer pgo_fresh_bfi_free(*nb);
    hot_only := pgo_use_cl.verify_hot_bfi;
    bb_num: u64 = 0; mismatch: u64 = 0; nonzero: u64 = 0;
    for bb: fn_blocks(f) {
        bi := puf_find_bb(u, bb);
        if !bi continue;
        count := bi.count;
        bfi_count: u64 = 0;
        bb_num += 1;
        if count nonzero += 1;
        ok, c := bfi_profile_count_from_freq(nb.bfi, f, bfi_get_block_freq(nb.bfi, bb));
        if ok bfi_count = c;
        msg := "";
        if hot_only {
            raw_hot := count >= hot_threshold;
            bfi_hot := bfi_count >= hot_threshold;
            raw_cold := count <= cold_threshold;
            if raw_hot && !bfi_hot msg = "raw-Hot to BFI-nonHot";
            else if raw_cold && bfi_hot msg = "raw-Cold to BFI-Hot";
            else continue;
        } else {
            if count < pgo_use_cl.verify_bfi_cutoff && bfi_count < pgo_use_cl.verify_bfi_cutoff continue;
            diff := ifx bfi_count >= count then bfi_count - count else count - bfi_count;
            if diff <= count / 100 * pgo_use_cl.verify_bfi_ratio continue;
        }
        mismatch += 1;
        r := rem_at_fn(.ANALYSIS, "pgo-instrumentation", "bfi-verify", f);   // DiagnosticLocation(F.getSubprogram())
        r.region = bb;
        rem_add(*r, "BB ");
        rem_nv(*r, "Block", vname(bb));
        rem_add(*r, " Count=");
        rem_nv(*r, "Count", tprint("%", count));
        rem_add(*r, " BFI_Count=");
        rem_nv(*r, "Count", tprint("%", bfi_count));
        if msg.count { rem_add(*r, " ("); rem_add(*r, msg); rem_add(*r, ")"); }
        rem_fix_hotness_fresh(*r, f);
        rem_emit(*r);
    }
    if mismatch {
        r := rem_at_fn(.ANALYSIS, "pgo-instrumentation", "bfi-verify", f);
        rem_add(*r, "In Func ");
        rem_nv(*r, "Function", vname(f));
        rem_add(*r, ": Num_of_BB=");
        rem_nv(*r, "Count", tprint("%", bb_num));
        rem_add(*r, ", Num_of_non_zerovalue_BB=");
        rem_nv(*r, "Count", tprint("%", nonzero));
        rem_add(*r, ", Num_of_mis_matching_BB=");
        rem_nv(*r, "Count", tprint("%", mismatch));
        rem_fix_hotness_fresh(*r, f);
        rem_emit(*r);
    }
}

pgo_use_reader: Ipr_Reader;

// annotateAllFunctions; false = nothing changed (PreservedAnalyses::all)
pgo_annotate_all_functions :: (file: string, remap_file: string, is_cs: bool) -> bool {
    r := *pgo_use_reader;
    err := ipr_open(r, file, remap_file);
    if err.count { pgo_diag_error(file, err); return false; }
    if !ipr_has_cs_ir_level_profile(r) && is_cs return false;
    if !ipr_is_ir_level_profile(r) { pgo_diag_error(file, "Not an IR level instrumentation profile"); return false; }
    if ipr_function_entry_only(r) { pgo_diag_error(file, "Function entry profiles are not yet supported for optimization"); return false; }
    if icp_cl.enable_vtable_profile_use {
        for g: ir.m_globals {
            if vname(g).count == 0 || get_metadata(g, md_fixed("type")) == NONE continue;
            pgo_create_name_metadata(g, "PGOName", irpgo_object_name(g));
        }
    }
    // M.setProfileSummary(getSummary(IsCS).getMD(), PSK_(CS)Instr); PSI->refresh()
    sm := ifx is_cs then *r.cs_summary.s else *r.summary.s;
    module_set_flag(1, ifx is_cs then "CSProfileSummary" else "ProfileSummary", sp_summary_md(sm, ifx is_cs then "CSInstrProf" else "InstrProf"));
    psi := psi_require();
    psi_refresh();
    psi = psi_get();
    members: Table(s32, [..] Value_Id); members.allocator = temp;
    if pgo_gen_cl.do_comdat_renaming {
        add :: (members: *Table(s32, [..] Value_Id), g: Value_Id) {
            c := glob(g).comdat;
            if c < 0 return;
            l := table_find_pointer(members, c);
            if !l { e: [..] Value_Id; e.allocator = temp; l = table_add(members, c, e); }
            array_add(l, g);
        }
        for ir.m_functions add(*members, it);
        for ir.m_globals add(*members, it);
        for ir.m_aliases add(*members, it);
    }
    hot_fns: [..] Value_Id; hot_fns.allocator = temp;
    cold_fns: [..] Value_Id; cold_fns.allocator = temp;
    instrument_func_entry := ipr_instr_entry_bb_enabled(r);
    if pgo_use_cl.instrument_entry_given instrument_func_entry = pgo_gen_cl.instrument_entry;
    instrument_loop_entries := ipr_instr_loop_entries_enabled(r);
    if pgo_use_cl.instrument_loop_entries_given instrument_loop_entries = pgo_gen_cl.instrument_loop_entries;
    has_sbc := ipr_has_single_byte_coverage(r);
    fns: [..] Value_Id; fns.allocator = temp;
    for ir.m_functions array_add(*fns, it);
    for f: fns {
        if pgo_skip_use(f) continue;
        bpi := get_bpi(f);
        bfi := get_bfi(f);
        li := get_loop_info(f);
        if !has_sbc split_indirectbr_critical_edges(f, false, bpi, bfi);
        u: Pgo_Use_Func;
        u.f = f; u.is_cs = is_cs; u.bfi = bfi; u.psi = psi;
        u.edges.allocator = temp; u.bbs.allocator = temp;
        fpi_init(*u.fp, f, *members, false, bpi, bfi, li, is_cs, instrument_func_entry, instrument_loop_entries, has_sbc);
        if !puf_get_record(*u, r) continue;
        if has_sbc { puf_populate_coverage(*u); continue; }
        pseudo := IPR_NOT_PSEUDO;
        all_zeros := false;
        if !puf_read_counters(*u, *all_zeros, *pseudo) continue;
        if all_zeros {
            fn_set_entry_count(f, 0);
            if u.program_max_count != 0 array_add(*cold_fns, f);
            continue;
        }
        if pseudo != IPR_NOT_PSEUDO {
            if fn_has_fn_attr(f, .Cold) coro_fn_remove_fn_attr(f, .Cold);
            if pseudo == IPR_PSEUDO_HOT fn_add_fn_attr_kind(f, .Hot);
            continue;
        }
        puf_populate_counters(*u);
        puf_set_branch_weights(*u);
        puf_annotate_value_sites(*u);
        puf_annotate_irr_loop_header_weights(*u);
        puf_set_block_uniformity(*u);
        if u.freq_attr == .COLD array_add(*cold_fns, f);
        else if u.freq_attr == .HOT array_add(*hot_fns, f);
        if pgo_use_cl.verify_bfi || pgo_use_cl.verify_hot_bfi || pgo_use_cl.fix_entry_count {
            if pgo_use_cl.fix_entry_count pgo_fix_func_entry_count(*u);
            hot_t: u64 = 0; cold_t: u64 = 0;
            if pgo_use_cl.verify_hot_bfi {
                hot_t = psi_or_comp_hot_count_threshold(psi);
                cold_t = psi_or_comp_cold_count_threshold(psi);
            }
            pgo_verify_func_bfi(*u, hot_t, cold_t);
        }
    }
    for hot_fns fn_add_fn_attr_kind(it, .InlineHint);
    for f: cold_fns {
        if fn_has_fn_attr(f, .Hot) {
            pgo_diag_warning(ir.module_id, tprint("Function % is annotated as a hot function but the profile is cold", vname(f)));
            continue;
        }
        fn_add_fn_attr_kind(f, .Cold);
    }
    return true;
}

// PGOInstrumentationUse::run (the file: -pgo-test-profile-file overrides the pass's own)
pgo_instr_use_run :: (file_in: string, remap_in: string, is_cs: bool) -> Preserved {
    file := file_in;
    remap := remap_in;
    if pgo_use_cl.test_profile_file.count file = pgo_use_cl.test_profile_file;
    if pgo_use_cl.test_profile_remapping_file.count remap = pgo_use_cl.test_profile_remapping_file;
    psi_require();   // MAM.getResult<ProfileSummaryAnalysis>(M)
    if !pgo_annotate_all_functions(file, remap, is_cs) return PRESERVE_ALL;
    printer_note_ir_changed();
    return PRESERVE_NONE;
}
