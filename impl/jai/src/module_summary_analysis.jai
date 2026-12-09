// ModuleSummaryAnalysis: the per-module summary index (buildModuleSummaryIndex) and opt -module-summary.
// Ported from llvm/lib/Analysis/ModuleSummaryAnalysis.cpp (findRefEdges, findImplicitRefEdges, getHotness,
// addVCallToSet, addIntrinsicToSummary, mustBeUnreachableFunction, computeFunctionSummary, findFuncPointers,
// computeVTableFuncs, recordTypeIdCompatibleVtableReferences, computeVariableSummary, computeAliasSummary,
// setLiveRoot, buildModuleSummaryIndex, mayHaveMemprofSummary), the index construction helpers of
// llvm/include/llvm/IR/ModuleSummaryIndex.h (getOrInsertValueInfo, addGlobalValueSummary, addOrGetStackIdIndex,
// getOrInsertTypeIdCompatibleVtableSummary) and llvm/lib/IR/ModuleSummaryIndex.cpp (getFlags).
// The printer (AssemblyWriter::printModuleSummaryIndex) is summary_printer.jai.
//
// opt -module-summary -S (tools/opt/NewPMDriver.cpp): AssignGUIDPass, then PrintModulePass with EmitSummaryIndex,
// which prints the module, computes ModuleSummaryIndexAnalysis and, after `addModule("")` when the index has no
// module paths (always: buildModuleSummaryIndex never adds one), prints the index after the module.
// Also here: StackSafetyInfo::getParamAccesses (llvm/lib/Analysis/StackSafetyAnalysis.cpp, on stack_safety.jai's
// local analysis) and ModuleSummaryIndex::exportToDot (-module-summary-dot-file).
// Fails loudly: module asm that defines symbols in ways other than labels, assignments (.set/.equ/=), .comm,
// .globl / .weak / .symver
// (ModuleSymbolTable::CollectAsmSymbols runs the MC parser with a RecordStreamer; msa_asm_local_symbols
// approximates llvm/lib/Object/ModuleSymbolTable.cpp and llvm/lib/Object/RecordStreamer.cpp by scanning the text),
// references to an ifunc (it has no GUID: LLVM dereferences an empty optional) and unnamed functions (an assertion).
// Writing the index as bitcode (opt -module-summary without -S, -thinlto-bc) is not possible: jai writes no bitcode.

msa_opts: struct {
    emit_summary_index: bool;      // opt -module-summary
    force_edges_cold: u8;          // -force-summary-edges-cold: 0 none, 1 all-non-critical, 2 all
    dot_file: string;              // -module-summary-dot-file
    memprof_indirect_calls := true;   // -enable-memprof-indirect-call-support
    max_indirect_edges: u32;       // -module-summary-max-indirect-edges
    stack_safety_run: bool;        // -stack-safety-run (StackSafetyAnalysis.cpp)
    thinlto_bc: bool;              // opt -thinlto-bc
    split_lto_unit: bool;          // opt -thinlto-split-lto-unit
    unified_lto: bool;             // opt -unified-lto
}

// optdriver.cpp: with -thinlto-bc the module gets the EnableSplitLTOUnit (and with -unified-lto the UnifiedLTO)
// module flag before the pipeline runs, whatever the output kind. -unified-lto also sets
// PipelineTuningOptions::UnifiedLTO, which the pipelines read: not supported.
msa_opt_startup :: () {
    if msa_opts.unified_lto fatal("unsupported option '-unified-lto' (PipelineTuningOptions::UnifiedLTO)");
    if !msa_opts.thinlto_bc return;
    san_add_module_flag_int(1, "EnableSplitLTOUnit", ifx msa_opts.split_lto_unit then cast(u64) 1 else 0);
}

msa_parse_cl_opt :: (name: string, value: string, has_value: bool) -> bool {
    bool_opt :: (name: string, value: string, has_value: bool) -> bool {
        if !has_value || value == "true" || value == "1" || value == "TRUE" || value == "True" return true;
        if value == "false" || value == "0" || value == "FALSE" || value == "False" return false;
        fatal("invalid boolean value '%' for option -%", value, name);
        return false;
    }
    if name == {
        case "module-summary"; msa_opts.emit_summary_index = bool_opt(name, value, has_value); return true;
        // Only used when opt writes bitcode (NewPMDriver.cpp: OK_OutputBitcode / OK_OutputThinLTOBitcode); with -S
        // opt prints assembly and ignores them. jai always prints assembly.
        case "module-hash"; bool_opt(name, value, has_value); return true;
        case "thinlto-bc"; msa_opts.thinlto_bc = bool_opt(name, value, has_value); return true;
        case "thinlto-split-lto-unit"; msa_opts.split_lto_unit = bool_opt(name, value, has_value); return true;
        case "unified-lto"; msa_opts.unified_lto = bool_opt(name, value, has_value); return true;
        case "force-summary-edges-cold";
            if value == "none" msa_opts.force_edges_cold = 0;
            else if value == "all-non-critical" msa_opts.force_edges_cold = 1;
            else if value == "all" msa_opts.force_edges_cold = 2;
            else fatal("opt: for the --force-summary-edges-cold option: Cannot find option named '%'!", value);
            return true;
        case "module-summary-dot-file";
            if !has_value fatal("option -% needs a value", name);
            msa_opts.dot_file = copy_string(value);
            return true;
        case "enable-memprof-indirect-call-support"; msa_opts.memprof_indirect_calls = bool_opt(name, value, has_value); return true;
        case "module-summary-max-indirect-edges";
            if !has_value fatal("option -% needs a value", name);
            v, ok, rest := string_to_int(value);
            if !ok || rest.count || v < 0 fatal("invalid unsigned value '%' for option -%", value, name);
            msa_opts.max_indirect_edges = cast(u32) v;
            return true;
        case "disable-upgrade-debug-info"; parse_no_upgrade_debug_info = bool_opt(name, value, has_value); return true;
        case "stack-safety-run"; msa_opts.stack_safety_run = bool_opt(name, value, has_value); return true;
    }
    return false;
}

// ---------------------------------------------------------------- index construction helpers

// GlobalValue::getGUID: the !guid attachment, else (declarations, aliases, llvm.*) the GUID of the global identifier
msa_gv_guid :: (g: Value_Id) -> u64 {
    if vkind(g) == .GLOBAL_VAR || vkind(g) == .FUNCTION || vkind(g) == .IFUNC {
        m := get_metadata(g, MDK_UNIQUE_ID);
        if m != NONE return const_int_zext(strip_pointer_casts(ir.mds[md_op(m, 0)].value));
    }
    if !(is_declaration(g) || vkind(g) == .ALIAS || begins_with(vname(g), "llvm."))
        fatal("module summary: the GUID of @% was not assigned (LLVM reads Module::getGUID's lazy GUID table here)", vname(g));
    return md5_hash_u64(gv_global_identifier(g));
}

// getOrInsertValueInfo(GUID)
msa_vi_guid :: (si: *Summary_Index, guid: u64) -> u64 {
    si_gv_get_or_insert(si, guid);
    return guid;
}
// getOrInsertValueInfo(const GlobalValue *GV): also records the GV (its name is what the printer shows)
msa_vi_gv :: (si: *Summary_Index, g: Value_Id) -> u64 {
    guid := msa_gv_guid(g);
    k := si_gv_get_or_insert(si, guid);
    si.gvs[k].name = vname(g);
    si.gvs[k].has_name = true;
    return guid;
}
// addGlobalValueSummary(GV, Summary)
msa_add_summary :: (si: *Summary_Index, g: Value_Id, s: Gv_Summary) {
    guid := msa_vi_gv(si, g);
    k := si_gv_index(si, guid);
    array_add(*si.gvs[k].sums, s);
}
// getGlobalValueSummary(GV): the single summary of a per-module index (null if none)
msa_summary_of :: (si: *Summary_Index, g: Value_Id) -> *Gv_Summary {
    k := si_gv_index(si, msa_gv_guid(g));
    if k < 0 || si.gvs[k].sums.count == 0 return null;
    return *si.gvs[k].sums[0];
}
// addOrGetStackIdIndex
msa_stack_id_index :: (si: *Summary_Index, id: u64) -> u32 {
    found, k := table_find(*si.stack_id_map, id);
    if found return k;
    k = cast(u32) si.stack_ids.count;
    array_add(*si.stack_ids, id);
    table_add(*si.stack_id_map, id, k);
    return k;
}
// getOrInsertTypeIdCompatibleVtableSummary (std::map by name)
msa_tid_compat_vtable :: (si: *Summary_Index, name: string) -> *Tid_Compat_Vtable {
    pos := si.tid_compat_vtables.count;
    for * si.tid_compat_vtables {
        if it.name == name return it;
        if compare(it.name, name) > 0 { pos = it_index; break; }
    }
    e: Tid_Compat_Vtable; e.name = copy_string(name);
    array_insert_at(*si.tid_compat_vtables, e, pos);
    return *si.tid_compat_vtables[pos];
}

// SetVector<ValueInfo>: GUIDs in insertion order
Msa_Vi_Set :: struct { list: [..] u64; set: Table(u64, bool); }
msa_set_insert :: (s: *Msa_Vi_Set, guid: u64) -> bool {
    if table_contains(*s.set, guid) return false;
    table_add(*s.set, guid, true);
    array_add(*s.list, guid);
    return true;
}
msa_set_remove :: (s: *Msa_Vi_Set, guid: u64) -> bool {
    if !table_contains(*s.set, guid) return false;
    table_remove(*s.set, guid);
    for s.list if it == guid { array_ordered_remove_by_index(*s.list, it_index); break; }
    return true;
}

// MapVector<ValueInfo, CalleeInfo>
msa_edge :: (edges: *[..] Call_Edge, guid: u64) -> *Call_Edge {
    for * edges.* if it.guid == guid return it;
    e: Call_Edge; e.guid = guid;
    array_add(edges, e);
    return *edges.*[edges.count - 1];
}
// CalleeInfo::updateHotness
msa_update_hotness :: (e: *Call_Edge, h: Hotness) { if cast(u8) h > cast(u8) e.hotness e.hotness = h; }

// GlobalValue::canBeOmittedFromSymbolTable
msa_can_be_omitted_from_symbol_table :: (g: Value_Id) -> bool {
    gr := glob(g);
    if gr.linkage != .LINKONCE_ODR return false;
    if gr.unnamed_addr == 2 return true;
    if vkind(g) == .GLOBAL_VAR && !gr.is_const return false;
    return gr.unnamed_addr >= 1;
}

// isNonRenamableLocal
msa_is_non_renamable_local :: (g: Value_Id) -> bool { return gv_section(g).count > 0 && gv_has_local_linkage(g); }   // hasSection: an alias asks its aliasee object

// GVFlags of a definition (Live = false, ImportKind::Definition, NoRenameOnPromotion = false)
msa_flags :: (s: *Gv_Summary, g: Value_Id, not_eligible: bool) {
    gr := glob(g);
    s.linkage = gr.linkage;
    s.visibility = gr.visibility;
    s.not_eligible_to_import = not_eligible;
    s.live = false;
    s.dso_local = gr.dso_local;
    s.can_auto_hide = msa_can_be_omitted_from_symbol_table(g);
}

// ---------------------------------------------------------------- findRefEdges

// Walks the operands of `cur` (an instruction, a constant or a global's initializer / function operands): every
// GlobalValue that is not a callee becomes a ref edge. Returns true if a blockaddress was found.
msa_find_ref_edges :: (si: *Summary_Index, cur: Value_Id, refs: *Msa_Vi_Set, visited: *Table(Value_Id, bool), ref_local_ifunc: *bool) -> bool {
    is_user :: (v: Value_Id) -> bool {
        k := vkind(v);
        return k == .INST || is_constant_kind(k);
    }
    has_block_address := false;
    work: [..] Value_Id; work.allocator = temp;
    if !table_contains(visited, cur) { table_add(visited, cur, true); array_add(*work, cur); }
    while work.count {
        u := pop(*work);
        cb := is_inst(u) && is_call_base(u);
        // LLVM 23's BlockAddress has no operands (jai keeps the function and the block as operands)
        n := ifx vkind(u) == .C_BLOCKADDR then cast(u32) 0 else nops(u);
        for k: 0..cast(s64) n - 1 {
            o := op(u, cast(u32) k);
            if o == NONE || !is_user(o) continue;
            if vkind(o) == .C_BLOCKADDR { has_block_address = true; continue; }
            if is_global_value(vkind(o)) {
                if !(cb && k == cast(s64) n - 1) {
                    if vkind(o) == .IFUNC && gv_has_local_linkage(o) { ref_local_ifunc.* = true; continue; }
                    msa_set_insert(refs, msa_vi_gv(si, o));
                }
                continue;
            }
            if !table_contains(visited, o) { table_add(visited, o, true); array_add(*work, o); }
        }
    }
    if is_inst(cur) {
        vds := vp_get_value_prof_data(cur, IPVK_VTABLE_TARGET, icp_cl.max_num_vtable_annotations, false);
        for vds msa_set_insert(refs, msa_vi_guid(si, it.value));
    }
    return has_block_address;
}

// findImplicitRefEdges
msa_find_implicit_ref_edges :: (si: *Summary_Index, f: Value_Id, refs: *Msa_Vi_Set) {
    kind := md_fixed("implicit.ref");
    a := ir.v_md[f];
    while a != NONE {
        defer a = ir.attaches[a].next;
        if ir.attaches[a].kind != kind continue;
        m := ir.attaches[a].md;
        for j: 0..cast(s64) md_nops(m) - 1 {
            o := md_op(m, cast(u32) j);
            if o == NONE || ir.mds[o].kind != .VALUE continue;
            v := ir.mds[o].value;
            if v != NONE && is_global_value(vkind(v)) msa_set_insert(refs, msa_vi_gv(si, v));
        }
    }
}

// getHotness (PSI is never null here)
msa_hotness :: (count: u64, p: *Psi) -> Hotness {
    if psi_is_hot_count(p, count) return .HOT;
    if psi_is_cold_count(p, count) return .COLD;
    return .NONE;
}

// addVCallToSet: (Guid, Offset) with all-constant integer arguments after "this" -> ConstVCalls, else VCalls
msa_add_vcall :: (cb: Value_Id, offset: u64, guid: u64, vcalls: *[..] Vfunc_Id, const_vcalls: *[..] Const_Vcall) {
    args: [..] u64;
    na := call_arg_count(cb);
    for a: 1..cast(s64) na - 1 {
        v := op(cb, cast(u32) a);
        if vkind(v) != .C_INT || type_int_width(vtype(v)) > 64 {
            vf := Vfunc_Id.{guid, offset};
            for vcalls.* if it.guid == vf.guid && it.offset == vf.offset return;
            array_add(vcalls, vf);
            return;
        }
        array_add(*args, const_int_zext(v));
    }
    for cv: const_vcalls.* {
        if cv.vfunc.guid != guid || cv.vfunc.offset != offset || cv.args.count != args.count continue;
        same := true;
        for args if cv.args[it_index] != it { same = false; break; }
        if same return;
    }
    cv: Const_Vcall; cv.vfunc = .{guid, offset}; cv.args = args;
    array_add(const_vcalls, cv);
}

msa_add_unique_u64 :: (list: *[..] u64, v: u64) { for list.* if it == v return; array_add(list, v); }

// addIntrinsicToSummary
msa_add_intrinsic :: (ci: Value_Id, s: *Gv_Summary, dt: *Dom_Tree) {
    iid := call_iid(ci);
    if iid == WPD_IID_TYPE_TEST || iid == WPD_IID_PUBLIC_TYPE_TEST {
        md := call_arg(ci, 1);
        if vkind(md) != .MD_VALUE return;
        tid := ir.v_aux[md];
        if ir.mds[tid].kind != .STRING return;
        guid := guid_of_name(ir.mds[tid].str);
        has_non_assume := false;
        u := ir.v_first_use[ci];
        while u != NONE { if !wpd_is_assume(ir.u_user[u]) has_non_assume = true; u = ir.u_next[u]; }
        if has_non_assume msa_add_unique_u64(*s.type_tests, guid);
        // findDevirtualizableCallsForTypeTest
        calls: [..] Wpd_Devirt_Call; calls.allocator = temp;
        has_assume := false;
        u = ir.v_first_use[ci];
        while u != NONE { if wpd_is_assume(ir.u_user[u]) has_assume = true; u = ir.u_next[u]; }
        if has_assume wpd_find_load_calls_at_constant_offset(*calls, strip_pointer_casts(call_arg(ci, 0)), 0, ci, dt);
        for calls msa_add_vcall(it.cb, it.offset, guid, *s.tt_assume_vcalls, *s.tt_assume_const_vcalls);
    } else if iid == WPD_IID_TYPE_CHECKED_LOAD || iid == WPD_IID_TYPE_CHECKED_LOAD_RELATIVE {
        md := call_arg(ci, 2);
        if vkind(md) != .MD_VALUE return;
        tid := ir.v_aux[md];
        if ir.mds[tid].kind != .STRING return;
        guid := guid_of_name(ir.mds[tid].str);
        // findDevirtualizableCallsForTypeCheckedLoad
        calls: [..] Wpd_Devirt_Call; calls.allocator = temp;
        loaded: [..] Value_Id; loaded.allocator = temp;
        has_non_call_uses := false;
        offset := call_arg(ci, 1);
        if vkind(offset) != .C_INT has_non_call_uses = true;
        else {
            u := ir.v_first_use[ci];
            while u != NONE {
                defer u = ir.u_next[u];
                usr := ir.u_user[u];
                if is_inst(usr) && inst_op(usr) == .EXTRACTVALUE {
                    idx := inst_indices(usr);
                    if idx.count == 1 && idx[0] == 0 { array_add(*loaded, usr); continue; }
                    if idx.count == 1 && idx[0] == 1 continue;
                }
                has_non_call_uses = true;
            }
            for loaded wpd_find_calls_at_constant_offset(*calls, *has_non_call_uses, it, const_int_zext(offset), ci, dt);
        }
        if has_non_call_uses msa_add_unique_u64(*s.type_tests, guid);
        for calls msa_add_vcall(it.cb, it.offset, guid, *s.tcl_vcalls, *s.tcl_const_vcalls);
    }
}

// Function::getImportGUIDs: a DenseSet<GUID>, iterated in bucket order (DenseMap: mix() hash, linear probing,
// 64 buckets at the first insert, doubling when 3/4 full; a rehash re-inserts in old bucket order)
msa_import_guids :: (f: Value_Id) -> [..] u64 {
    out: [..] u64; out.allocator = temp;
    m := get_metadata(f, md_fixed("prof"));
    if m == NONE || md_nops(m) < 1 return out;
    t := md_op(m, 0);
    if t == NONE || ir.mds[t].kind != .STRING || ir.mds[t].str != "function_entry_count" return out;
    buckets: [..] u64; buckets.allocator = temp;
    used: [..] bool; used.allocator = temp;
    count := 0;
    place :: (buckets: *[..] u64, used: *[..] bool, k: u64) {
        mask := cast(u64) (buckets.count - 1);
        b := cast(u64) dm_u64_hash(k) & mask;
        while used.*[b] b = (b + 1) & mask;
        used.*[b] = true; buckets.*[b] = k;
    }
    for j: 2..cast(s64) md_nops(m) - 1 {
        k := md_const_u64(md_op(m, cast(u32) j));
        if buckets.count == 0 { array_resize(*buckets, 64); array_resize(*used, 64); }
        dup := false;
        for buckets if used[it_index] && it == k { dup = true; break; }
        if dup continue;
        if (count + 1) * 4 >= buckets.count * 3 {
            ob := buckets; ou := used;
            nb: [..] u64; nb.allocator = temp; array_resize(*nb, ob.count * 2);
            nu: [..] bool; nu.allocator = temp; array_resize(*nu, ob.count * 2);
            for ob if ou[it_index] place(*nb, *nu, it);
            buckets = nb; used = nu;
        }
        place(*buckets, *used, k);
        count += 1;
    }
    for buckets if used[it_index] array_add(*out, it);
    return out;
}

// ---------------------------------------------------------------- computeFunctionSummary

msa_compute_function_summary :: (si: *Summary_Index, f: Value_Id, p: *Psi, has_locals_in_used_or_asm: bool, cant_be_promoted: *Table(u64, bool), is_thin_lto: bool, need_ssi: bool) {
    // "Summary not currently supported for anonymous functions, they should have been named." (an assertion)
    if vname(f).count == 0 fatal("module summary: unnamed function (LLVM asserts F.hasName(); run name-anon-globals first)");
    s: Gv_Summary;
    s.kind = .FUNCTION;
    num_insts: u32 = 0;
    edges: [..] Call_Edge;
    refs, load_refs, store_refs: Msa_Vi_Set;
    refs.list.allocator = temp; load_refs.list.allocator = temp; store_refs.list.allocator = temp;
    visited: Table(Value_Id, bool);
    visited.allocator = temp;

    has_local_ifunc_call_or_ref := false;
    msa_find_ref_edges(si, f, *refs, *visited, *has_local_ifunc_call_or_ref);
    msa_find_implicit_ref_edges(si, f, *refs);

    nv_loads: [..] Value_Id; nv_loads.allocator = temp;
    nv_stores: [..] Value_Id; nv_stores.allocator = temp;

    has_inline_asm_maybe_referencing_internal := false;
    has_indir_branch_to_block_address := false;
    has_unknown_call := false;
    may_throw_ := false;
    bfi: *Bfi = null;
    bfi_done := false;
    dt: *Dom_Tree = null;
    for bb: fn_blocks(f) {
        // blockaddress users other than callbr
        u := ir.v_first_use[bb];
        while u != NONE && !has_indir_branch_to_block_address {
            ba := ir.u_user[u];
            u = ir.u_next[u];
            if vkind(ba) != .C_BLOCKADDR continue;
            w := ir.v_first_use[ba];
            while w != NONE {
                usr := ir.u_user[w];
                if !(is_inst(usr) && inst_op(usr) == .CALLBR) { has_indir_branch_to_block_address = true; break; }
                w = ir.u_next[w];
            }
        }
        for i: block_insts(bb) {
            if is_debug_or_pseudo_inst(i) continue;
            num_insts += 1;
            o := inst_op(i);
            if is_thin_lto {
                if o == .LOAD && !(inst(i).flags & F_VOLATILE) {
                    table_set(*visited, i, true);
                    array_add(*nv_loads, i);
                    continue;
                } else if o == .STORE && !(inst(i).flags & F_VOLATILE) {
                    table_set(*visited, i, true);
                    array_add(*nv_stores, i);
                    stored := op(i, 0);
                    if is_global_value(vkind(stored)) msa_set_insert(*refs, msa_vi_gv(si, stored));
                    else if vkind(stored) == .INST || is_constant_kind(vkind(stored))
                        msa_find_ref_edges(si, stored, *refs, *visited, *has_local_ifunc_call_or_ref);
                    continue;
                }
            }
            msa_find_ref_edges(si, i, *refs, *visited, *has_local_ifunc_call_or_ref);
            if !is_call_base(i) {
                if may_throw(i) may_throw_ = true;
                continue;
            }
            is_ci := o == .CALL;
            callee_op := call_callee(i);
            if has_locals_in_used_or_asm && is_ci && vkind(callee_op) == .INLINE_ASM has_inline_asm_maybe_referencing_internal = true;

            candidates: [..] Vp_Data;
            called_value := callee_op;
            called_function := call_called_function(i);
            if called_function == NONE {
                called_value = strip_pointer_casts(called_value);
                if vkind(called_value) == .FUNCTION called_function = called_value;
            }
            if vkind(called_value) == .ALIAS {
                ao := gv_aliasee_object(called_value);
                called_function = ifx ao != NONE && vkind(ao) == .FUNCTION then ao else NONE;
            }
            if called_function != NONE {
                if is_ci && glob(called_function).intrinsic {
                    if !dt dt = get_domtree(f);
                    msa_add_intrinsic(i, *s, dt);
                    continue;
                }
                if !bfi_done {
                    // the analysis always has a BFI; getBlockProfileCount reads it only with an entry count
                    ok, _ := function_entry_count(f);
                    if ok bfi = get_bfi(f);
                    bfi_done = true;
                }
                hot := Hotness.UNKNOWN;
                if o == .CALL || o == .INVOKE {
                    okc, cnt := psi_profile_count(p, i, bfi);
                    if okc hot = msa_hotness(cnt, p);
                }
                if msa_opts.force_edges_cold != 0 hot = .COLD;
                e := msa_edge(*edges, msa_vi_gv(si, called_value));
                msa_update_hotness(e, hot);
                if is_ci && (call_tail_kind(i) == 1 || call_tail_kind(i) == 2) e.tail = true;
            } else {
                has_unknown_call = true;
                if vkind(called_value) == .IFUNC && gv_has_local_linkage(called_value) has_local_ifunc_call_or_ref = true;
                if is_ci && vkind(callee_op) == .INLINE_ASM continue;
                if is_constant_kind(vkind(called_value)) continue;
                cm := get_metadata(i, md_fixed("callees"));
                if cm != NONE {
                    for j: 0..cast(s64) md_nops(cm) - 1 {
                        mo := md_op(cm, cast(u32) j);
                        if mo == NONE || ir.mds[mo].kind != .VALUE continue;
                        cv := ir.mds[mo].value;
                        if cv != NONE && vkind(cv) == .FUNCTION msa_edge(*edges, msa_vi_gv(si, cv));
                    }
                }
                // ICallPromotionAnalysis::getPromotionCandidatesForInstruction: all of the value data
                maxn := max(icp_cl.max_num_promotions, msa_opts.max_indirect_edges);
                candidates = vp_get_value_prof_data(i, IPVK_INDIRECT_CALL_TARGET, maxn, false);
                for candidates msa_update_hotness(msa_edge(*edges, msa_vi_guid(si, it.value)), msa_hotness(it.count, p));
            }

            if !is_thin_lto continue;
            if called_function == NONE && !msa_opts.memprof_indirect_calls continue;
            msa_summarize_memprof(si, *s, i, called_function, called_value, candidates);
        }
    }

    if psi_has_partial_sample_profile(p) && psi_opts.scale_partial_wss {
        n: u64 = 0;
        for fn_blocks(f) n += 1;
        si.block_count += n;
    }

    ref_flags: [..] u8;
    if is_thin_lto {
        add_ref_edges :: (si: *Summary_Index, instrs: [] Value_Id, edges: *Msa_Vi_Set, cache: *Table(Value_Id, bool), lif: *bool) {
            for instrs {
                table_remove(cache, it);
                msa_find_ref_edges(si, it, edges, cache, lif);
            }
        }
        add_ref_edges(si, nv_loads, *load_refs, *visited, *has_local_ifunc_call_or_ref);
        store_cache: Table(Value_Id, bool); store_cache.allocator = temp;
        add_ref_edges(si, nv_stores, *store_refs, *store_cache, *has_local_ifunc_call_or_ref);
        for store_refs.list if msa_set_remove(*load_refs, it) msa_set_insert(*refs, it);
        ref_cnt := refs.list.count;
        for load_refs.list msa_set_insert(*refs, it);
        first_wo := refs.list.count;
        for store_refs.list msa_set_insert(*refs, it);
        for refs.list {
            array_add(*s.refs, it);
            array_add(*ref_flags, cast(u8) (ifx it_index >= first_wo then REF_WRITE_ONLY else ifx it_index >= ref_cnt then REF_READ_ONLY else 0));
        }
    } else {
        for refs.list { array_add(*s.refs, it); array_add(*ref_flags, 0); }
    }
    s.ref_flags = ref_flags;
    for msa_import_guids(f)
        msa_update_hotness(msa_edge(*edges, msa_vi_guid(si, it)), ifx msa_opts.force_edges_cold == 2 then Hotness.COLD else .CRITICAL);

    non_renamable_local := msa_is_non_renamable_local(f);
    not_eligible := non_renamable_local || has_inline_asm_maybe_referencing_internal || has_indir_branch_to_block_address || has_local_ifunc_call_or_ref;
    msa_flags(*s, f, not_eligible);
    me := fn_memory(f);
    ff: u32 = 0;
    if me == ME_NONE ff |= FF_READ_NONE;
    if mem_only_reads(me) && me != ME_NONE ff |= FF_READ_ONLY;
    if fn_has_fn_attr(f, .NoRecurse) ff |= FF_NO_RECURSE;
    if attr_set_has(attr_list_ret(glob(f).attrs), .NoAlias) ff |= FF_RETURN_DOES_NOT_ALIAS;
    if fn_has_fn_attr(f, .NoInline) ff |= FF_NO_INLINE;
    if fn_has_fn_attr(f, .AlwaysInline) ff |= FF_ALWAYS_INLINE;
    if fn_has_fn_attr(f, .NoUnwind) ff |= FF_NO_UNWIND;
    if may_throw_ ff |= FF_MAY_THROW;
    if has_unknown_call ff |= FF_HAS_UNKNOWN_CALL;
    // mustBeUnreachableFunction
    term := block_terminator(glob(f).first_block);
    if term != NONE && inst_op(term) == .UNREACHABLE ff |= FF_MUST_BE_UNREACHABLE;
    s.fflags = ff;
    s.inst_count = num_insts;
    s.calls = edges;
    if need_ssi s.params = msa_param_accesses(si, f);
    if non_renamable_local table_set(cant_be_promoted, msa_gv_guid(f), true);
    msa_add_summary(si, f, s);
}

// The MemProf part of computeFunctionSummary: !memprof on an allocation call -> AllocInfo, else !callsite ->
// CallsiteInfo (one per indirect-call profile candidate for an indirect call)
msa_summarize_memprof :: (si: *Summary_Index, s: *Gv_Summary, i: Value_Id, called_function: Value_Id, called_value: Value_Id, candidates: [] Vp_Data) {
    cs := get_metadata(i, md_fixed("callsite"));
    inst_callsite: [..] u64; inst_callsite.allocator = temp;
    if cs != NONE for j: 0..cast(s64) md_nops(cs) - 1 array_add(*inst_callsite, md_const_u64(md_op(cs, cast(u32) j)));
    mp := get_metadata(i, md_fixed("memprof"));
    if mp != NONE {
        ai: Alloc_Info;
        array_add(*ai.versions, 0);
        sizes: [..][..] Context_Total_Size;
        has_nonzero_sizes := false;
        for j: 0..cast(s64) md_nops(mp) - 1 {
            mib := md_op(mp, cast(u32) j);
            stack := md_op(mib, 0);
            mi: Mib_Info;
            // beginAfterSharedPrefix(InstCallsite): skip as many ids as the callsite has
            for k: inst_callsite.count..cast(s64) md_nops(stack) - 1 {
                idx := msa_stack_id_index(si, md_const_u64(md_op(stack, cast(u32) k)));
                if mi.stack_ids.count == 0 || mi.stack_ids[mi.stack_ids.count - 1] != idx array_add(*mi.stack_ids, idx);
            }
            if md_nops(mib) > 2 {
                cts: [..] Context_Total_Size;
                for k: 2..cast(s64) md_nops(mib) - 1 {
                    pair := md_op(mib, cast(u32) k);
                    array_add(*cts, .{md_const_u64(md_op(pair, 0)), md_const_u64(md_op(pair, 1))});
                }
                has_nonzero_sizes = true;
                array_add(*sizes, cts);
            } else {
                cts: [..] Context_Total_Size;
                array_add(*cts, .{0, 0});
                array_add(*sizes, cts);
            }
            // getMIBAllocType
            ts := md_op(mib, 1);
            str := ifx ts != NONE && ir.mds[ts].kind == .STRING then ir.mds[ts].str else "";
            mi.alloc_type = ifx str == "cold" then cast(u8) 2 else ifx str == "hot" then cast(u8) 4 else 1;
            array_add(*ai.mibs, mi);
        }
        if has_nonzero_sizes ai.context_sizes = sizes;
        array_add(*s.allocs, ai);
    } else if inst_callsite.count {
        ids: [..] u32;
        for inst_callsite array_add(*ids, msa_stack_id_index(si, it));
        if called_function != NONE {
            c: Callsite_Info; c.callee = msa_vi_gv(si, called_value); c.has_callee = true;
            array_add(*c.clones, 0);
            c.stack_ids = ids;
            array_add(*s.callsites, c);
        } else {
            for candidates {
                c: Callsite_Info; c.callee = msa_vi_guid(si, it.value); c.has_callee = true;
                array_add(*c.clones, 0);
                array_copy(*c.stack_ids, ids);
                array_add(*s.callsites, c);
            }
        }
    }
}

// StackSafetyInfo::getParamAccesses (llvm/lib/Analysis/StackSafetyAnalysis.cpp): the local analysis of the
// pointer parameters (stack_safety.jai); a parameter used at an unknown offset, directly or through a call, is dropped
msa_param_accesses :: (si: *Summary_Index, f: Value_Id) -> [..] Param_Access {
    out: [..] Param_Access;
    info := ss_local_run(f);
    for us, k: info.param_uses {
        if cr_is_full_set(us.range) continue;
        pa: Param_Access;
        pa.param = info.params[k];
        pa.use = us.range;
        full := false;
        for c: us.calls {
            if cr_is_full_set(c.range) { full = true; break; }
            array_add(*pa.calls, .{c.param, msa_vi_gv(si, c.callee), c.range});
        }
        if full continue;
        quick_sort(pa.calls, (a: Param_Access_Call, b: Param_Access_Call) -> s64 {
            if a.param != b.param return ifx a.param < b.param then -1 else 1;
            if a.callee != b.callee return ifx a.callee < b.callee then -1 else 1;
            return 0;
        });
        array_add(*out, pa);
    }
    return out;
}

// ---------------------------------------------------------------- variables and aliases

// findFuncPointers
msa_find_func_pointers :: (c: Value_Id, start: u64, si: *Summary_Index, out: *[..] Vtable_Func, orig: Value_Id) {
    if is_ptr_type(vtype(c)) {
        x := strip_pointer_casts(c);
        is_fn := vkind(x) == .FUNCTION || (vkind(x) == .ALIAS && vkind(op(x, 0)) == .FUNCTION);
        if is_fn {
            if vname(x) != "__cxa_pure_virtual" array_add(out, .{msa_vi_gv(si, x), start});
            return;
        }
    }
    k := vkind(c);
    if k == .C_STRUCT {
        sl := dl_cached_struct_layout(vtype(c));
        for e: 0..cast(s64) nops(c) - 1 {
            off := sl.offsets[e];
            // StructLayout::getElementContainingOffset: the last element starting at or before `off`
            idx := 0;
            for sl.offsets { if it_index >= nops(c) break; if it <= off idx = it_index; else break; }
            msa_find_func_pointers(op(c, cast(u32) idx), start + off, si, out, orig);
        }
    } else if k == .C_ARRAY {
        esz := dl_type_alloc_size(type_elem(vtype(c)));
        for e: 0..cast(s64) nops(c) - 1 msa_find_func_pointers(op(c, cast(u32) e), start + cast(u64) e * esz, si, out, orig);
    } else if k == .C_EXPR {
        if cexpr(c).op != .TRUNC return;
        ce := op(c, 0);
        if vkind(ce) != .C_EXPR return;
        if cexpr(ce).op == .SUB {
            ok1, lhs, lo := is_constant_offset_from_global(op(ce, 0));
            ok2, rhs, ro := is_constant_offset_from_global(op(ce, 1));
            if ok1 && ok2 && rhs == orig && ap_is_zero(lo) &&
               ap_sext_value(ro) <= cast(s64) dl_type_alloc_size(vtype(gv_initializer(orig)))
                msa_find_func_pointers(lhs, start, si, out, orig);
        }
    }
}

// computeVariableSummary
msa_compute_variable_summary :: (si: *Summary_Index, v: Value_Id, cant_be_promoted: *Table(u64, bool)) {
    refs: Msa_Vi_Set; refs.list.allocator = temp;
    visited: Table(Value_Id, bool); visited.allocator = temp;
    ref_local_ifunc := false;
    has_block_address := msa_find_ref_edges(si, v, *refs, *visited, *ref_local_ifunc);
    not_eligible := has_block_address || ref_local_ifunc;
    non_renamable_local := msa_is_non_renamable_local(v);
    s: Gv_Summary;
    s.kind = .VARIABLE;
    msa_flags(*s, v, non_renamable_local);

    if !si.enable_split_lto_unit {
        kt := md_fixed("type");
        types: [..] Md_Id; types.allocator = temp;
        a := ir.v_md[v];
        while a != NONE { if ir.attaches[a].kind == kt array_add(*types, ir.attaches[a].md); a = ir.attaches[a].next; }
        if types.count {
            if glob(v).is_const msa_find_func_pointers(gv_initializer(v), 0, si, *s.vtable_funcs, v);
            // recordTypeIdCompatibleVtableReferences
            for t: types {
                offset := md_const_u64(md_op(t, 0));
                tid := md_op(t, 1);
                if tid != NONE && ir.mds[tid].kind == .STRING {
                    e := msa_tid_compat_vtable(si, ir.mds[tid].str);
                    array_add(*e.vtables, .{offset, msa_vi_gv(si, v)});
                }
            }
        }
    }
    gr := glob(v);
    can_be_internalized := gr.comdat < 0 && gr.linkage != .APPENDING && !gv_is_interposable(v) &&
                           gr.linkage != .AVAILABLE_EXTERNALLY && gr.dll != 2;
    s.var_read_only = can_be_internalized;
    s.var_write_only = ifx gr.is_const then false else can_be_internalized;
    s.var_constant = gr.is_const;
    s.vcall_visibility = cast(u8) wpd_vcall_visibility(v);
    for refs.list { array_add(*s.refs, it); array_add(*s.ref_flags, 0); }
    if non_renamable_local table_set(cant_be_promoted, msa_gv_guid(v), true);
    if not_eligible s.not_eligible_to_import = true;
    msa_add_summary(si, v, s);
}

// computeAliasSummary
msa_compute_alias_summary :: (si: *Summary_Index, a: Value_Id, cant_be_promoted: *Table(u64, bool)) {
    aliasee := gv_aliasee_object(a);
    if aliasee == NONE fatal("module summary: alias @% has no aliasee object", vname(a));
    if vkind(aliasee) == .IFUNC return;
    non_renamable_local := msa_is_non_renamable_local(a);
    s: Gv_Summary;
    s.kind = .ALIAS;
    s.is_alias = true;
    msa_flags(*s, a, non_renamable_local);
    s.aliasee_guid = msa_gv_guid(aliasee);
    k := si_gv_index(si, s.aliasee_guid);
    if k < 0 || si.gvs[k].sums.count != 1 fatal("module summary: Alias expects aliasee summary to be available");
    s.aliasee_has_summary = true;
    if non_renamable_local table_set(cant_be_promoted, msa_gv_guid(a), true);
    msa_add_summary(si, a, s);
}

// ---------------------------------------------------------------- module asm symbols

// The local symbols that module-level asm defines (ModuleSymbolTable::CollectAsmSymbols with RecordStreamer: a label
// is Defined; .globl / .global / .weak make it global or weak). Only labels and those directives are understood;
// directives that can define symbols otherwise fail loudly.
msa_asm_local_symbols :: () -> [..] string {
    labels: [..] string; labels.allocator = temp;
    globals: Table(string, bool); globals.allocator = temp;
    seen: Table(string, bool); seen.allocator = temp;
    symvers: [..] string; symvers.allocator = temp;   // pairs: original, alias
    for frag: ir.module_asm {
        // statements: lines, and ';' outside quotes
        stmts: [..] string; stmts.allocator = temp;
        start := 0; q := false;
        for i: 0..frag.count {
            if i < frag.count {
                c := frag[i];
                if c == #char "\"" q = !q;
                if q || (c != #char "\n" && c != #char ";") continue;
            }
            array_add(*stmts, slice(frag, start, i - start));
            start = i + 1;
        }
        for st: stmts {
            t := yaml_trim(st);
            h := find_index_from_left(t, #char "#");
            if h >= 0 t = yaml_trim(slice(t, 0, h));
            // leading labels
            while t.count {
                k := 0;
                while k < t.count && (c_isalnum(t[k]) || t[k] == #char "_" || t[k] == #char "." || t[k] == #char "$") k += 1;
                if k == 0 || k >= t.count || t[k] != #char ":" break;
                name := slice(t, 0, k);
                if !table_contains(*seen, name) { table_add(*seen, name, true); array_add(*labels, name); }
                t = yaml_trim(slice(t, k + 1, t.count - k - 1));
            }
            if !t.count continue;
            if t[0] == #char "." {
                k := 1;
                while k < t.count && t[k] != #char " " && t[k] != #char "\t" k += 1;
                dir := slice(t, 0, k);
                rest := yaml_trim(slice(t, k, t.count - k));
                if dir == ".globl" || dir == ".global" || dir == ".weak" {
                    for split(rest, ",") table_set(*globals, yaml_trim(it), true);
                } else if dir == ".symver" {
                    parts := split(rest, ",");
                    if parts.count < 2 fatal("module summary: malformed module asm directive '%'", t);
                    array_add(*symvers, yaml_trim(parts[0]));
                    array_add(*symvers, yaml_trim(parts[1]));
                } else if dir == ".set" || dir == ".equ" || dir == ".equiv" || dir == ".eqv" || dir == ".comm" {
                    // emitAssignment / emitCommonSymbol: markDefined (a .comm symbol is Defined too)
                    parts := split(rest, ",");
                    name := yaml_trim(parts[0]);
                    if parts.count < 2 || name.count == 0 fatal("module summary: malformed module asm directive '%'", t);
                    if !table_contains(*seen, name) { table_add(*seen, name, true); array_add(*labels, name); }
                } else if dir == ".lcomm" || dir == ".weakref" || dir == ".macro" || dir == ".rept" ||
                          dir == ".irp" || dir == ".irpc" || dir == ".include" || begins_with(dir, ".if") || dir == ".lto_set_conditional" {
                    fatal("module summary: module asm directive '%' is not supported (ModuleSymbolTable::CollectAsmSymbols)", dir);
                }
            } else {
                eq := find_index_from_left(t, #char "=");
                if eq > 0 && (eq + 1 >= t.count || t[eq + 1] != #char "=") {
                    lhs := yaml_trim(slice(t, 0, eq));
                    simple := lhs.count > 0;
                    for c: cast([] u8) lhs if !(c_isalnum(c) || c == #char "_" || c == #char "." || c == #char "$") simple = false;
                    // `sym = expr`: emitAssignment (markDefined)
                    if simple && !table_contains(*seen, lhs) { table_add(*seen, lhs, true); array_add(*labels, lhs); }
                }
            }
        }
    }
    // RecordStreamer::flushSymverDirectives: an alias of a defined symbol without a global / weak binding (from the
    // asm, or from the IR global of that name) is a local definition too
    k := 0;
    while k < symvers.count {
        orig := symvers[k]; alias := symvers[k + 1];
        k += 2;
        attr_global := table_contains(*globals, orig);   // MCSA_Global / MCSA_Weak
        is_defined := table_contains(*seen, orig);
        if !attr_global || !is_defined {
            g := lookup_global(orig);
            if g != NONE {
                l := glob(g).linkage;
                if !attr_global && (l == .EXTERNAL || l == .WEAK_ANY || l == .WEAK_ODR || l == .LINKONCE_ANY ||
                                    l == .LINKONCE_ODR || l == .COMMON || l == .EXTERN_WEAK) attr_global = true;
                // !isDeclarationForLinker
                is_defined = is_defined || !(is_declaration(g) || l == .AVAILABLE_EXTERNALLY);
            }
        }
        if is_defined && !attr_global && !table_contains(*seen, alias) { table_add(*seen, alias, true); array_add(*labels, alias); }
        else if is_defined && attr_global table_set(*globals, alias, true);
    }
    out: [..] string; out.allocator = temp;
    for labels if !table_contains(*globals, it) array_add(*out, it);
    return out;
}

// ---------------------------------------------------------------- buildModuleSummaryIndex

msa_build_index :: (si: *Summary_Index) {
    si.present = true;
    si.have_gvs = true;
    p := psi_require();
    si.enable_split_lto_unit = module_flag_int("EnableSplitLTOUnit", 0) != 0;
    si.unified_lto = module_flag_int("UnifiedLTO", 0) != 0;

    // needsParamAccessSummary
    need_ssi := msa_opts.stack_safety_run;
    for ir.m_functions if fn_has_fn_attr(it, .SanitizeMemTag) need_ssi = true;

    locals_used: [..] Value_Id; locals_used.allocator = temp;
    used: [..] Value_Id; used.allocator = temp;
    collect_used_global_variables(*used, false);
    collect_used_global_variables(*used, true);
    cant_be_promoted: Table(u64, bool); cant_be_promoted.allocator = temp;
    for used if gv_has_local_linkage(it) {
        dup := false;
        for l: locals_used if l == it dup = true;
        if !dup array_add(*locals_used, it);
        table_set(*cant_be_promoted, msa_gv_guid(it), true);
    }

    has_local_inline_asm_symbol := false;
    if ir.module_asm.count {
        // initializeRecordStreamer looks up the target of the module's triple; without one LLVM 23 crashes there
        if ir.triple.count == 0 fatal("module summary: module asm in a module without a target triple (LLVM crashes in ModuleSymbolTable's initializeRecordStreamer)");
        for name: msa_asm_local_symbols() {
            has_local_inline_asm_symbol = true;
            g := lookup_global(name);
            if g == NONE continue;
            if !is_declaration(g) fatal("module summary: Def in module asm already has definition");
            s: Gv_Summary;
            s.linkage = .INTERNAL;
            s.visibility = 0;
            s.not_eligible_to_import = true;
            s.live = true;
            s.dso_local = glob(g).dso_local;
            s.can_auto_hide = msa_can_be_omitted_from_symbol_table(g);
            table_set(*cant_be_promoted, msa_gv_guid(g), true);
            if vkind(g) == .FUNCTION {
                s.kind = .FUNCTION;
                ff: u32 = FF_MAY_THROW | FF_HAS_UNKNOWN_CALL;
                // ReadNone / ReadOnly as function attributes no longer exist (memory(...)); NoInline is false
                if fn_has_fn_attr(g, .NoRecurse) ff |= FF_NO_RECURSE;
                if attr_set_has(attr_list_ret(glob(g).attrs), .NoAlias) ff |= FF_RETURN_DOES_NOT_ALIAS;
                if fn_has_fn_attr(g, .AlwaysInline) ff |= FF_ALWAYS_INLINE;
                if fn_has_fn_attr(g, .NoUnwind) ff |= FF_NO_UNWIND;
                s.fflags = ff;
            } else {
                if vkind(g) != .GLOBAL_VAR fatal("module summary: module asm defines @%, which is not a function or variable", name);
                s.kind = .VARIABLE;
                s.var_constant = glob(g).is_const;
            }
            msa_add_summary(si, g, s);
        }
    }

    is_thin_lto := module_flag_int("ThinLTO", 1) != 0;

    for f: ir.m_functions {
        if is_declaration(f) continue;
        msa_compute_function_summary(si, f, p, locals_used.count > 0 || has_local_inline_asm_symbol, *cant_be_promoted, is_thin_lto, need_ssi);
    }
    for g: ir.m_globals {
        if is_declaration(g) continue;
        msa_compute_variable_summary(si, g, *cant_be_promoted);
    }
    for a: ir.m_aliases msa_compute_alias_summary(si, a, *cant_be_promoted);

    // ifuncs: everything along the resolver path is live (GlobalIFunc::applyAlongResolverPath)
    for gi: ir.m_ifuncs {
        r := strip_pointer_casts_and_aliases(op(gi, 0));
        // the aliases on the way to the resolver function, and the resolver
        x := op(gi, 0);
        while true {
            x = strip_pointer_casts(x);
            if vkind(x) == .ALIAS {
                s := msa_summary_of(si, x);
                if !s fatal("module summary: no summary for @% on an ifunc resolver path", vname(x));
                s.live = true;
                x = op(x, 0);
                continue;
            }
            break;
        }
        if vkind(r) != .FUNCTION fatal("module summary: ifunc @% has a resolver that is not a function", vname(gi));
        s := msa_summary_of(si, r);
        if !s fatal("module summary: no summary for the ifunc resolver @%", vname(r));
        s.live = true;
    }

    for locals_used {
        s := msa_summary_of(si, it);
        if !s fatal("module summary: Missing summary for global value @%", vname(it));
        s.not_eligible_to_import = true;
    }

    // setLiveRoot
    for name: string.["llvm.used", "llvm.compiler.used", "llvm.global_ctors", "llvm.global_dtors", "llvm.global.annotations"] {
        k := si_gv_index(si, guid_of_name(name));
        if k >= 0 for * si.gvs[k].sums it.live = true;
    }

    for * gi: si.gvs {
        if gi.sums.count == 0 continue;
        s := *gi.sums[0];
        if !is_thin_lto { s.not_eligible_to_import = true; continue; }
        all_refs_ok := true;
        for s.refs if table_contains(*cant_be_promoted, it) { all_refs_ok = false; break; }
        if !all_refs_ok { s.not_eligible_to_import = true; continue; }
        if s.kind == .FUNCTION {
            for s.calls if table_contains(*cant_be_promoted, it.guid) { s.not_eligible_to_import = true; break; }
        }
    }

    if msa_opts.dot_file.count {
        sb: String_Builder;
        si_export_to_dot(si, *sb);
        if !write_entire_file(msa_opts.dot_file, *sb) fatal("Failed to open dot file %", msa_opts.dot_file);
    }
}

// ModuleSummaryIndex::exportToDot (llvm/lib/IR/ModuleSummaryIndex.cpp, with Attributes, linkageToString,
// fflagsToString, getNodeLabel, defineExternalNode); GUIDPreservedSymbols is empty here
si_export_to_dot :: (si: *Summary_Index, sb: *String_Builder) {
    linkage_str :: (l: Linkage) -> string {
        if l == {
            case .EXTERNAL; return "extern";
            case .AVAILABLE_EXTERNALLY; return "av_ext";
            case .LINKONCE_ANY; return "linkonce";
            case .LINKONCE_ODR; return "linkonce_odr";
            case .WEAK_ANY; return "weak";
            case .WEAK_ODR; return "weak_odr";
            case .APPENDING; return "appending";
            case .INTERNAL; return "internal";
            case .PRIVATE; return "private";
            case .EXTERN_WEAK; return "extern_weak";
            case .COMMON; return "common";
        }
        return "<unknown>";
    }
    visual_name :: (si: *Summary_Index, guid: u64) -> string {
        k := si_gv_index(si, guid);
        if k >= 0 && si.gvs[k].name.count return si.gvs[k].name;
        return tprint("@%", guid);
    }
    node_id :: (mod: s64, guid: u64) -> string {
        if mod < 0 return tprint("%", guid);
        return tprint("M%_%", mod, guid);
    }
    edge_attrs :: string.[" [style=dotted]; // alias", " [style=dashed]; // ref", " [style=dashed,color=forestgreen]; // const-ref",
        " [style=dashed,color=violetred]; // writeOnly-ref", " // call (hotness : Unknown)", " [color=blue]; // call (hotness : Cold)",
        " // call (hotness : None)", " [color=brown]; // call (hotness : Hot)", " [style=bold,color=red]; // call (hotness : Critical)"];
    Dot_Edge :: struct { src_mod: s64; hotness: s64; src: u64; dst: u64; }
    Dot_Gvs :: struct { guid: u64; s: *Gv_Summary; }
    draw_edge :: (sb: *String_Builder, pfx: string, sm: s64, src: u64, dm: s64, dst: u64, toh: s64) {
        print_to_builder(sb, "%1%2 -> %3%4\n", pfx, node_id(sm, src), node_id(dm, dst), edge_attrs[toh + 4]);
    }
    // module path ids (sorted paths); ModuleToDefinedGVS: std::map by path of std::map by GUID
    paths: [..] string; paths.allocator = temp;
    for si.module_paths array_add(*paths, it);
    quick_sort(paths, (a: string, b: string) -> s64 { return compare(a, b); });
    mods: [..] string; mods.allocator = temp;
    for * gi: si.gvs for * gi.sums {
        dup := false;
        for m: mods if m == it.module_path dup = true;
        if !dup array_add(*mods, it.module_path);
    }
    quick_sort(mods, (a: string, b: string) -> s64 { return compare(a, b); });
    cross: [..] Dot_Edge; cross.allocator = temp;
    node_map: [..] u64; node_map.allocator = temp;          // GUIDs in NodeMap ...
    node_mods: [..][..] s64; node_mods.allocator = temp;    // ... and their module lists
    node_list :: (node_map: *[..] u64, node_mods: *[..][..] s64, guid: u64) -> *[..] s64 {
        for node_map.* if it == guid return *node_mods.*[it_index];
        array_add(node_map, guid);
        l: [..] s64; l.allocator = temp;
        array_add(node_mods, l);
        return *node_mods.*[node_mods.count - 1];
    }
    append(sb, "digraph Summary {\n");
    for mp: mods {
        mod_id: s64 = 0;
        if paths.count for paths if it == mp { mod_id = it_index; break; }
        gvs: [..] Dot_Gvs; gvs.allocator = temp;
        for * gi: si.gvs for * gi.sums if it.module_path == mp {
            found := false;
            for * g: gvs if g.guid == gi.guid { g.s = it; found = true; }
            if !found array_add(*gvs, .{gi.guid, it});
        }
        quick_sort(gvs, (a: Dot_Gvs, b: Dot_Gvs) -> s64 { if a.guid < b.guid return -1; if a.guid > b.guid return 1; return 0; });
        print_to_builder(sb, "  // Module: %\n", mp);
        print_to_builder(sb, "  subgraph cluster_% {\n", mod_id);
        append(sb, "    style = filled;\n");
        append(sb, "    color = lightgrey;\n");
        // sys::path::filename
        fname := mp;
        sl := find_index_from_right(mp, #char "/");
        if sl >= 0 fname = slice(mp, sl + 1, mp.count - sl - 1);
        print_to_builder(sb, "    label = \"%\";\n", fname);
        append(sb, "    node [style=filled,fillcolor=lightblue];\n");
        for g: gvs {
            array_add(node_list(*node_map, *node_mods, g.guid), mod_id);
            s := g.s;
            attrs: [..] string; attrs.allocator = temp;
            comments: String_Builder; comments.allocator = temp;
            ncomments := 0;
            add_comment :: (c: *String_Builder, n: *int, text: string) {
                append(c, ifx n.* == 0 then " // " else ", ");
                append(c, text);
                n.* += 1;
            }
            if s.kind == .FUNCTION {
                array_add(*attrs, "shape=\"record\""); add_comment(*comments, *ncomments, "function");
            } else if s.kind == .ALIAS {
                array_add(*attrs, "style=\"dotted,filled\""); add_comment(*comments, *ncomments, "alias");
                array_add(*attrs, "shape=\"box\"");
            } else {
                array_add(*attrs, "shape=\"Mrecord\""); add_comment(*comments, *ncomments, "variable");
                if s.live && s.var_read_only add_comment(*comments, *ncomments, "immutable");
                if s.live && s.var_write_only add_comment(*comments, *ncomments, "writeOnly");
                if s.live && s.var_constant add_comment(*comments, *ncomments, "constant");
            }
            if s.visibility add_comment(*comments, *ncomments, "visibility");
            if s.dso_local add_comment(*comments, *ncomments, "dsoLocal");
            if s.can_auto_hide add_comment(*comments, *ncomments, "canAutoHide");
            add_comment(*comments, *ncomments, ifx s.import_declaration then "declaration" else "definition");
            if s.no_rename_on_promotion add_comment(*comments, *ncomments, "noRenameOnPromotion");
            // getNodeLabel
            label: string;
            if s.kind == .ALIAS label = visual_name(si, g.guid);
            else {
                label = tprint("%|%", visual_name(si, g.guid), linkage_str(s.linkage));
                if s.kind == .FUNCTION {
                    ff: [10] u8;
                    for b: 0..9 ff[b] = ifx s.fflags & (cast(u32) 1 << cast(u32) b) then cast(u8) #char "1" else #char "0";
                    label = tprint("% (inst: %, ffl: %)", label, s.inst_count, cast(string) ff);
                }
                label = tprint("%}", label);
            }
            array_add(*attrs, tprint("label=\"%\"", label));
            if !s.live { array_add(*attrs, "fillcolor=\"red\""); add_comment(*comments, *ncomments, "dead"); }
            else if s.not_eligible_to_import { array_add(*attrs, "fillcolor=\"yellow\""); add_comment(*comments, *ncomments, "not eligible to import"); }
            print_to_builder(sb, "    % [", node_id(mod_id, g.guid));
            for attrs { if it_index append(sb, ","); append(sb, it); }
            append(sb, "];");
            append(sb, builder_to_string(*comments,, allocator = temp));
            append(sb, "\n");
        }
        append(sb, "    // Edges:\n");
        in_module :: (gvs: [] Dot_Gvs, guid: u64) -> bool { for gvs if it.guid == guid return true; return false; }
        draw :: (sb: *String_Builder, gvs: [] Dot_Gvs, cross: *[..] Dot_Edge, mod_id: s64, from: u64, to: u64, h: s64) {
            if !in_module(gvs, to) { array_add(cross, .{mod_id, h, from, to}); return; }
            draw_edge(sb, "    ", mod_id, from, mod_id, to, h);
        }
        for g: gvs {
            s := g.s;
            for r: s.refs {
                fl := ifx it_index < s.ref_flags.count then s.ref_flags[it_index] else 0;
                draw(sb, gvs, *cross, mod_id, g.guid, r, ifx fl & REF_WRITE_ONLY then -1 else ifx fl & REF_READ_ONLY then -2 else -3);
            }
            if s.kind == .ALIAS { draw(sb, gvs, *cross, mod_id, g.guid, s.aliasee_guid, -4); continue; }
            if s.kind == .FUNCTION for s.calls draw(sb, gvs, *cross, mod_id, g.guid, it.guid, cast(s64) it.hotness);
        }
        append(sb, "  }\n");
    }
    append(sb, "  // Cross-module edges:\n");
    for e: cross {
        l := node_list(*node_map, *node_mods, e.dst);
        if l.count == 0 {
            // defineExternalNode
            print_to_builder(sb, "  % [label=\"%\"]; // defined externally\n", e.dst, visual_name(si, e.dst));
            array_add(l, -1);
        }
        for dm: l.* if dm != e.src_mod draw_edge(sb, "  ", e.src_mod, e.src, dm, e.dst, e.hotness);
    }
    append(sb, "}");
}

// ModuleSummaryIndex::getFlags
si_flags :: (si: *Summary_Index) -> u64 {
    f: u64 = 0;
    if si.with_dead_stripping f |= 0x1;
    if si.enable_split_lto_unit f |= 0x8;
    if si.partially_split f |= 0x10;
    if si.unified_lto f |= 0x200;
    return f | si.other_flags;
}

// PrintModulePass with EmitSummaryIndex: the summary printed after the module
msa_print_summary_after_module :: () {
    si: Summary_Index;
    msa_build_index(*si);
    if si.module_paths.count == 0 array_add(*si.module_paths, "");
    print_summary_index(*si);
}
