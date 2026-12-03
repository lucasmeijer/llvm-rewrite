// Printing a module summary index (`^N = module: ...` entries after the module).
// Ported from llvm/lib/IR/AsmWriter.cpp: SlotTracker::processIndex, AssemblyWriter::printModuleSummaryIndex,
// printTypeTestResolution, printTypeIdSummary, printTypeIdCompatibleVtableSummary, printArgs, printWPDRes,
// printAliasSummary, printGlobalVarSummary, printFunctionSummary, printTypeIdInfo, printVFuncId,
// printNonConstVCalls, printConstVCalls, printSummary, printSummaryInfo (and getLinkageName, getVisibilityName,
// getHotnessName, FFlags::operator std::string). Writes into W.buf (printer.jai).

Sp_Slots :: struct {
    module_slot: Table(string, s64);
    guid_slot: Table(u64, s64);
    tid_compat_slot: Table(string, s64);
    tid_slot: Table(string, s64);
}

// SlotTracker::processIndex: module paths (sorted), GUIDs (sorted), TypeIdCompatibleVtables, TypeIds
sp_process_index :: (si: *Summary_Index, sl: *Sp_Slots, sorted: [] s64) -> s64 {
    paths: [..] string; paths.allocator = temp;
    for si.module_paths array_add(*paths, it);
    quick_sort(paths, (a: string, b: string) -> s64 { return compare(a, b); });
    n: s64 = 0;
    for paths { if !table_contains(*sl.module_slot, it) { table_add(*sl.module_slot, it, n); n += 1; } }
    for sorted { table_set(*sl.guid_slot, si.gvs[it].guid, n); n += 1; }
    for si.tid_compat_vtables { if !table_contains(*sl.tid_compat_slot, it.name) { table_add(*sl.tid_compat_slot, it.name, n); n += 1; } }
    for si.type_ids { if !table_contains(*sl.tid_slot, it.name) { table_add(*sl.tid_slot, it.name, n); n += 1; } }
    return n;
}

sp_guid_slot :: (sl: *Sp_Slots, guid: u64) -> s64 {
    found, k := table_find(*sl.guid_slot, guid);
    if !found return -1;
    return k;
}

sp_linkage_name :: (l: Linkage) -> string {
    if l == {
        case .EXTERNAL; return "external";
        case .PRIVATE; return "private";
        case .INTERNAL; return "internal";
        case .LINKONCE_ANY; return "linkonce";
        case .LINKONCE_ODR; return "linkonce_odr";
        case .WEAK_ANY; return "weak";
        case .WEAK_ODR; return "weak_odr";
        case .COMMON; return "common";
        case .APPENDING; return "appending";
        case .EXTERN_WEAK; return "extern_weak";
        case .AVAILABLE_EXTERNALLY; return "available_externally";
    }
    return "";
}

sp_hotness_name :: (h: Hotness) -> string {
    if h == {
        case .UNKNOWN; return "unknown";
        case .COLD; return "cold";
        case .NONE; return "none";
        case .HOT; return "hot";
        case .CRITICAL; return "critical";
    }
    return "";
}

sp_alloc_type_name :: (t: u8) -> string {
    if t == 0 return "none";
    if t == 1 return "notcold";
    if t == 2 return "cold";
    if t == 4 return "hot";
    fatal("internal: unexpected alloc type %", t);
    return "";
}

sp_bool :: (b: bool) { if b outc(#char "1"); else outc(#char "0"); }

// printTypeTestResolution
sp_print_tt_res :: (t: *Tt_Res) {
    names :: string.["unsat", "byteArray", "inline", "single", "allOnes", "unknown"];
    out("typeTestRes: (kind: "); out(names[cast(s64) t.kind]);
    out(", sizeM1BitWidth: "); out_u64(t.size_m1_bit_width);
    if t.align_log2 { out(", alignLog2: "); out_u64(t.align_log2); }
    if t.size_m1 { out(", sizeM1: "); out_u64(t.size_m1); }
    if t.bit_mask { out(", bitMask: "); out_u64(t.bit_mask); }
    if t.inline_bits { out(", inlineBits: "); out_u64(t.inline_bits); }
    out(")");
}

sp_print_args :: (args: [] u64) {
    out("args: (");
    for args { if it_index out(", "); out_u64(it); }
    out(")");
}

// printWPDRes
sp_print_wpd_res :: (w: *Wpd_Res) {
    kinds :: string.["indir", "singleImpl", "branchFunnel"];
    by_arg_kinds :: string.["indir", "uniformRetVal", "uniqueRetVal", "virtualConstProp"];
    out("wpdRes: (kind: "); out(kinds[cast(s64) w.kind]);
    if w.kind == .SingleImpl { out(", singleImplName: \""); out(w.single_impl_name); out("\""); }
    if w.res_by_arg.count {
        out(", resByArg: (");
        for * w.res_by_arg {
            if it_index out(", ");
            sp_print_args(it.args);
            out(", byArg: (kind: "); out(by_arg_kinds[cast(s64) it.res.kind]);
            if it.res.kind == .UniformRetVal || it.res.kind == .UniqueRetVal { out(", info: "); out_u64(it.res.info); }
            if it.res.byte || it.res.bit { out(", byte: "); out_u64(it.res.byte); out(", bit: "); out_u64(it.res.bit); }
            out(")");
        }
        out(")");
    }
    out(")");
}

// printVFuncId: all type ids with the GUID, or the raw GUID
sp_print_vfunc_id :: (si: *Summary_Index, sl: *Sp_Slots, vf: Vfunc_Id) {
    any := false;
    for * si.type_ids if it.guid == vf.guid { any = true; break; }
    if !any {
        out("vFuncId: (guid: "); out_u64(vf.guid); out(", offset: "); out_u64(vf.offset); out(")");
        return;
    }
    first := true;
    for * si.type_ids {
        if it.guid != vf.guid continue;
        if !first out(", ");
        first = false;
        _, slot := table_find(*sl.tid_slot, it.name);
        out("vFuncId: (^"); out_s64(slot); out(", offset: "); out_u64(vf.offset); out(")");
    }
}

// printTypeIdInfo
sp_print_type_id_info :: (si: *Summary_Index, sl: *Sp_Slots, s: *Gv_Summary) {
    out(", typeIdInfo: (");
    sep := false;
    if s.type_tests.count {
        sep = true;
        out("typeTests: (");
        first := true;
        for g: s.type_tests {
            any := false;
            for * si.type_ids if it.guid == g { any = true; break; }
            if !any { if !first out(", "); first = false; out_u64(g); continue; }
            for * si.type_ids {
                if it.guid != g continue;
                if !first out(", ");
                first = false;
                _, slot := table_find(*sl.tid_slot, it.name);
                outc(#char "^"); out_s64(slot);
            }
        }
        out(")");
    }
    non_const :: (si: *Summary_Index, sl: *Sp_Slots, list: [] Vfunc_Id, tag: string) {
        out(tag); out(": (");
        for list { if it_index out(", "); sp_print_vfunc_id(si, sl, it); }
        out(")");
    }
    const_ :: (si: *Summary_Index, sl: *Sp_Slots, list: [] Const_Vcall, tag: string) {
        out(tag); out(": (");
        for list {
            if it_index out(", ");
            out("(");
            sp_print_vfunc_id(si, sl, it.vfunc);
            if it.args.count { out(", "); sp_print_args(it.args); }
            out(")");
        }
        out(")");
    }
    if s.tt_assume_vcalls.count { if sep out(", "); sep = true; non_const(si, sl, s.tt_assume_vcalls, "typeTestAssumeVCalls"); }
    if s.tcl_vcalls.count { if sep out(", "); sep = true; non_const(si, sl, s.tcl_vcalls, "typeCheckedLoadVCalls"); }
    if s.tt_assume_const_vcalls.count { if sep out(", "); sep = true; const_(si, sl, s.tt_assume_const_vcalls, "typeTestAssumeConstVCalls"); }
    if s.tcl_const_vcalls.count { if sep out(", "); sep = true; const_(si, sl, s.tcl_const_vcalls, "typeCheckedLoadConstVCalls"); }
    out(")");
}

// printFunctionSummary
sp_print_function_summary :: (si: *Summary_Index, sl: *Sp_Slots, s: *Gv_Summary) {
    out(", insts: "); out_u64(s.inst_count);
    if s.fflags {
        f := s.fflags;
        out(", funcFlags: (readNone: "); sp_bool((f & FF_READ_NONE) != 0);
        out(", readOnly: "); sp_bool((f & FF_READ_ONLY) != 0);
        out(", noRecurse: "); sp_bool((f & FF_NO_RECURSE) != 0);
        out(", returnDoesNotAlias: "); sp_bool((f & FF_RETURN_DOES_NOT_ALIAS) != 0);
        out(", noInline: "); sp_bool((f & FF_NO_INLINE) != 0);
        out(", alwaysInline: "); sp_bool((f & FF_ALWAYS_INLINE) != 0);
        out(", noUnwind: "); sp_bool((f & FF_NO_UNWIND) != 0);
        out(", mayThrow: "); sp_bool((f & FF_MAY_THROW) != 0);
        out(", hasUnknownCall: "); sp_bool((f & FF_HAS_UNKNOWN_CALL) != 0);
        out(", mustBeUnreachable: "); sp_bool((f & FF_MUST_BE_UNREACHABLE) != 0);
        out(")");
    }
    if s.calls.count {
        out(", calls: (");
        for s.calls {
            if it_index out(", ");
            out("(callee: ^"); out_s64(sp_guid_slot(sl, it.guid));
            if it.hotness != .UNKNOWN { out(", hotness: "); out(sp_hotness_name(it.hotness)); }
            if it.tail out(", tail: 1");
            out(")");
        }
        out(")");
    }
    if s.type_tests.count || s.tt_assume_vcalls.count || s.tcl_vcalls.count || s.tt_assume_const_vcalls.count || s.tcl_const_vcalls.count
        sp_print_type_id_info(si, sl, s);
    if s.allocs.count {
        out(", allocs: (");
        for * ai: s.allocs {
            if it_index out(", ");
            out("(versions: (");
            for ai.versions { if it_index out(", "); out(sp_alloc_type_name(it)); }
            out("), memProf: (");
            for * mib: ai.mibs {
                if it_index out(", ");
                out("(type: "); out(sp_alloc_type_name(mib.alloc_type));
                out(", stackIds: (");
                for mib.stack_ids { if it_index out(", "); out_u64(si.stack_ids[it]); }
                out("))");
            }
            out("))");
        }
        out(")");
    }
    print_range :: (r: Const_Range) {
        outc(#char "["); out(ap_to_string_signed(cr_smin(r))); out(", "); out(ap_to_string_signed(cr_smax(r))); outc(#char "]");
    }
    defer if s.params.count {
        out(", params: (");
        for * pa: s.params {
            if it_index out(", ");
            out("(param: "); out_u64(pa.param);
            out(", offset: "); print_range(pa.use);
            if pa.calls.count {
                out(", calls: (");
                for pa.calls {
                    if it_index out(", ");
                    out("(callee: ^"); out_s64(sp_guid_slot(sl, it.callee));
                    out(", param: "); out_u64(it.param);
                    out(", offset: "); print_range(it.offsets); out(")");
                }
                out(")");
            }
            out(")");
        }
        out(")");
    }
    if s.callsites.count {
        out(", callsites: (");
        for * c: s.callsites {
            if it_index out(", ");
            if c.has_callee { out("(callee: ^"); out_s64(sp_guid_slot(sl, c.callee)); }
            else out("(callee: null");
            out(", clones: (");
            for c.clones { if it_index out(", "); out_u64(it); }
            out("), stackIds: (");
            for c.stack_ids { if it_index out(", "); out_u64(si.stack_ids[it]); }
            out("))");
        }
        out(")");
    }
}

// printSummary
sp_print_summary :: (si: *Summary_Index, sl: *Sp_Slots, s: *Gv_Summary) {
    if s.kind == {
        case .ALIAS; out("alias: ");
        case .FUNCTION; out("function: ");
        case .VARIABLE; out("variable: ");
    }
    _, mslot := table_find(*sl.module_slot, s.module_path);
    out("(module: ^"); out_s64(mslot);
    out(", flags: (linkage: "); out(sp_linkage_name(s.linkage));
    out(", visibility: "); out(ifx s.visibility == 0 then "default" else ifx s.visibility == 1 then "hidden" else "protected");
    out(", notEligibleToImport: "); sp_bool(s.not_eligible_to_import);
    out(", live: "); sp_bool(s.live);
    out(", dsoLocal: "); sp_bool(s.dso_local);
    out(", canAutoHide: "); sp_bool(s.can_auto_hide);
    out(", importType: "); out(ifx s.import_declaration then "declaration" else "definition");
    out(", noRenameOnPromotion: "); sp_bool(s.no_rename_on_promotion);
    out(")");
    if s.kind == {
        case .ALIAS;
            // printAliasSummary
            out(", aliasee: ");
            if s.aliasee_has_summary { outc(#char "^"); out_s64(sp_guid_slot(sl, s.aliasee_guid)); }
            else out("null");
        case .FUNCTION;
            sp_print_function_summary(si, sl, s);
        case .VARIABLE;
            // printGlobalVarSummary
            out(", varFlags: (readonly: "); sp_bool(s.var_read_only);
            out(", writeonly: "); sp_bool(s.var_write_only);
            out(", constant: "); sp_bool(s.var_constant);
            if s.vtable_funcs.count { out(", vcall_visibility: "); out_u64(s.vcall_visibility); }
            out(")");
            if s.vtable_funcs.count {
                out(", vTableFuncs: (");
                for s.vtable_funcs {
                    if it_index out(", ");
                    out("(virtFunc: ^"); out_s64(sp_guid_slot(sl, it.guid));
                    out(", offset: "); out_u64(it.offset); out(")");
                }
                out(")");
            }
    }
    if s.refs.count {
        out(", refs: (");
        for s.refs {
            if it_index out(", ");
            fl := ifx it_index < s.ref_flags.count then s.ref_flags[it_index] else 0;
            if fl & REF_READ_ONLY out("readonly ");
            else if fl & REF_WRITE_ONLY out("writeonly ");
            outc(#char "^"); out_s64(sp_guid_slot(sl, it));
        }
        out(")");
    }
    out(")");
}

// AssemblyWriter::printModuleSummaryIndex
print_summary_index :: (si: *Summary_Index) {
    sl: Sp_Slots;
    sl.module_slot.allocator = temp; sl.guid_slot.allocator = temp; sl.tid_compat_slot.allocator = temp; sl.tid_slot.allocator = temp;
    // sortedGlobalValueSummariesRange
    sorted: [..] s64; sorted.allocator = temp;
    for si.gvs array_add(*sorted, it_index);
    sort_key :: (a: s64, b: s64) -> s64 {
        ga := sp_sort_gvs[a].guid; gb := sp_sort_gvs[b].guid;
        if ga < gb return -1;
        if ga > gb return 1;
        return 0;
    }
    sp_sort_gvs = si.gvs;
    quick_sort(sorted, sort_key);
    num_slots := sp_process_index(si, *sl, sorted);

    outc(#char "\n");
    // module paths, in slot order; the empty path is the regular LTO module
    mods: [..] string; mods.allocator = temp;
    array_resize(*mods, si.module_paths.count);
    for si.module_paths { _, k := table_find(*sl.module_slot, it); mods[k] = it; }
    for mods {
        outc(#char "^"); out_s64(it_index); out(" = module: (path: \"");
        print_escaped_string(ifx it.count == 0 then "[Regular LTO]" else it);
        out("\", hash: (0, 0, 0, 0, 0))\n");
    }
    // printSummaryInfo per GUID
    for k: sorted {
        gi := *si.gvs[k];
        outc(#char "^"); out_s64(sp_guid_slot(*sl, gi.guid)); out(" = gv: (");
        named := (!si.have_gvs || gi.has_name) && gi.name.count > 0;
        if named { out("name: \""); out(gi.name); out("\""); }
        else { out("guid: "); out_u64(gi.guid); }
        if gi.sums.count {
            out(", summaries: (");
            for * gi.sums { if it_index out(", "); sp_print_summary(si, *sl, it); }
            out(")");
        }
        out(")");
        if named { out(" ; guid = "); out_u64(gi.guid); }
        outc(#char "\n");
    }
    // TypeIdMap
    for * t: si.type_ids {
        _, slot := table_find(*sl.tid_slot, t.name);
        outc(#char "^"); out_s64(slot); out(" = typeid: (name: \""); out(t.name); out("\"");
        // printTypeIdSummary
        out(", summary: (");
        sp_print_tt_res(*t.tt);
        if t.wpd.count {
            out(", wpdResolutions: (");
            for * t.wpd {
                if it_index out(", ");
                out("(offset: "); out_u64(it.offset); out(", ");
                sp_print_wpd_res(*it.res);
                out(")");
            }
            out(")");
        }
        out(")");
        out(") ; guid = "); out_u64(t.guid); outc(#char "\n");
    }
    // TypeIdCompatibleVtableMap
    for * t: si.tid_compat_vtables {
        _, slot := table_find(*sl.tid_compat_slot, t.name);
        outc(#char "^"); out_s64(slot); out(" = typeidCompatibleVTable: (name: \""); out(t.name); out("\"");
        out(", summary: (");
        for t.vtables {
            if it_index out(", ");
            out("(offset: "); out_u64(it.offset); out(", ^"); out_s64(sp_guid_slot(*sl, it.vtable_guid)); out(")");
        }
        out(")");
        out(") ; guid = "); out_u64(guid_of_name(t.name)); outc(#char "\n");
    }
    flags := si_flags(si);
    if flags { outc(#char "^"); out_s64(num_slots); out(" = flags: "); out_u64(flags); outc(#char "\n"); num_slots += 1; }
    outc(#char "^"); out_s64(num_slots); out(" = blockcount: "); out_u64(si.block_count); outc(#char "\n");
}
sp_sort_gvs: [] Gv_Info;
