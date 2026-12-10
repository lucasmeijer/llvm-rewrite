// StripNonLineTableDebugInfoPass (`strip-nonlinetable-debuginfo`): llvm/lib/Transforms/Utils/StripNonLineTableDebugInfo.cpp
// and llvm::stripNonLineTableDebugInfo with its DebugTypeInfoRemoval helper (llvm/lib/IR/DebugInfo.cpp), plus
// updateLoopMetadataDebugLocations(Impl, Recursive) from the same file.
// StripDebugDeclarePass (`strip-debug-declare`): stripDebugDeclareImpl of llvm/lib/Transforms/IPO/StripSymbols.cpp.
//
// DebugTypeInfoRemoval is a struct of two tables (Replacements, NewToLinkageName) and the (void)() type; its
// methods are plain procedures on it. DI operand indices are LLVM's operand order (debuginfo.jai).

Dtir :: struct {
    repl: Table(Md_Id, Md_Id);              // Replacements (a present key may map to NONE = nullptr)
    new_to_linkage: Table(Md_Id, Md_Id);    // NewToLinkageName: new DISubprogram -> old linkage name (MDString or NONE)
    empty_subroutine_type: Md_Id;
}

dtir_map :: (d: *Dtir, m: Md_Id) -> Md_Id {
    if m == NONE return NONE;
    found, r := table_find(*d.repl, m);
    if found return r;
    return m;
}
dtir_has :: (d: *Dtir, m: Md_Id) -> bool { return table_contains(*d.repl, m); }

// getReplacementSubprogram
dtir_replacement_subprogram :: (d: *Dtir, mds: Md_Id) -> Md_Id {
    file_and_scope := dtir_map(d, di_op(mds, 0));
    name := di_op(mds, 2);
    old_linkage := di_op(mds, 3);
    linkage := ifx name == NONE then old_linkage else NONE;
    ty := dtir_map(d, di_op(mds, 4));
    containing := dtir_map(d, di_op(mds, 8));
    unit := dtir_map(d, di_op(mds, 5));
    // ops: file, scope, name, linkageName, type, unit, declaration, retainedNodes, containingType, templateParams,
    // thrownTypes, annotations, targetFuncName; ints: line, scopeLine, virtualIndex, thisAdjustment, flags,
    // spFlags, keyInstructions (UsesKeyInstructions defaults to false)
    ops := Md_Id.[file_and_scope, file_and_scope, name, linkage, ty, unit, NONE, NONE, containing, NONE, NONE, NONE, NONE];
    ints := u64.[di_int(mds, 0), di_int(mds, 1), di_int(mds, 2), di_int(mds, 3), di_int(mds, 4), di_int(mds, 5), 0];
    if ir.mds[mds].distinct return di_get(.SUBPROGRAM, true, ops, ints);
    new := di_get(.SUBPROGRAM, false, ops, ints);
    found, orig := table_find(*d.new_to_linkage, new);
    if found {
        if orig == old_linkage return new;
        return di_get(.SUBPROGRAM, true, ops, ints);
    }
    table_add(*d.new_to_linkage, new, old_linkage);
    return new;
}

// getReplacementCU
dtir_replacement_cu :: (d: *Dtir, cu: Md_Id) -> Md_Id {
    if di_int(cu, 7) != 0 return NONE;   // drop skeleton CUs (DWOId)
    file := dtir_map(d, di_op(cu, 0));
    // ops: file, producer, flags, splitDebugFilename, enums, retainedTypes, globals, imports, macros, sysroot, sdk
    ops := Md_Id.[file, di_op(cu, 1), di_op(cu, 2), di_op(cu, 3), NONE, NONE, NONE, NONE, di_op(cu, 8), di_op(cu, 9), di_op(cu, 10)];
    ints: [12] u64;
    for k: 0..11 ints[k] = di_int(cu, cast(u32) k);
    ints[6] = 2;   // DICompileUnit::LineTablesOnly
    return di_get(.COMPILE_UNIT, true, ops, ints);
}

// getReplacementMDLocation
dtir_replacement_location :: (d: *Dtir, mld: Md_Id) -> Md_Id {
    scope := dtir_map(d, diloc_scope(mld));
    ia := dtir_map(d, diloc_inlined_at(mld));
    return di_get(.LOCATION, ir.mds[mld].distinct, .[scope, ia], .[diloc_line(mld), diloc_col(mld), 0, 0, 0]);
}

// getReplacementMDNode: MDNode::get of the mapped non-null operands
dtir_replacement_node :: (d: *Dtir, n: Md_Id) -> Md_Id {
    ops: [..] Md_Id; ops.allocator = temp;
    for k: 0..cast(s64) md_nops(n) - 1 {
        o := md_op(n, cast(u32) k);
        if o != NONE array_add(*ops, dtir_map(d, o));
    }
    return md_tuple(ops, false);
}

// isa<DINode>
dtir_is_dinode :: (n: Md_Id) -> bool {
    if ir.mds[n].kind != .SPECIAL return false;
    k := di_kind(n);
    return !(k == .LOCATION || k == .EXPRESSION || k == .GLOBAL_VARIABLE_EXPRESSION || k == .ASSIGN_ID ||
             k == .MACRO || k == .MACRO_FILE || k == .ARG_LIST);
}

// remap
dtir_remap :: (d: *Dtir, n: Md_Id) {
    if dtir_has(d, n) return;
    value: Md_Id = NONE;
    if n != NONE {
        if is_di(n, .SUBPROGRAM) {
            dtir_remap(d, di_op(n, 5));
            value = dtir_replacement_subprogram(d, n);
        } else if is_di(n, .SUBROUTINE_TYPE) value = d.empty_subroutine_type;
        else if is_di(n, .COMPILE_UNIT) value = dtir_replacement_cu(d, n);
        else if is_di(n, .FILE) value = n;
        else if is_di(n, .LEXICAL_BLOCK) || is_di(n, .LEXICAL_BLOCK_FILE) value = dtir_map(d, di_op(n, 1));
        else if is_di(n, .LOCATION) value = dtir_replacement_location(d, n);
        else if dtir_is_dinode(n) value = NONE;
        else value = dtir_replacement_node(d, n);
    }
    table_set(*d.repl, n, value);
}

// traverse: depth-first post order from n, pruning a subprogram's retainedNodes and compile units below the root
dtir_traverse :: (d: *Dtir, root: Md_Id) {
    if root == NONE || dtir_has(d, root) return;
    to_visit: [..] Md_Id; to_visit.allocator = temp;
    opened: Table(Md_Id, bool); opened.allocator = temp;
    array_add(*to_visit, root);
    while to_visit.count {
        n := to_visit[to_visit.count - 1];
        if table_contains(*opened, n) {
            dtir_remap(d, n);
            to_visit.count -= 1;
            continue;
        }
        table_set(*opened, n, true);
        retained := ifx is_di(n, .SUBPROGRAM) then di_op(n, 7) else NONE;
        for k: 0..cast(s64) md_nops(n) - 1 {
            c := md_op(n, cast(u32) k);
            if !is_md_node(c) continue;
            if table_contains(*opened, c) || dtir_has(d, c) continue;
            if retained != NONE && c == retained continue;
            if is_di(c, .COMPILE_UNIT) continue;
            array_add(*to_visit, c);
        }
    }
}
dtir_map_node :: (d: *Dtir, n: Md_Id) -> Md_Id {
    if n == NONE return NONE;
    dtir_traverse(d, n);
    return dtir_map(d, n);
}

// updateLoopMetadataDebugLocationsRecursive with stripNonLineTableDebugInfo's updater
snltdi_loop_recursive :: (d: *Dtir, m: Md_Id, changed: *bool) -> Md_Id {
    if m == NONE || ir.mds[m].kind != .TUPLE || md_nops(m) < 1 return m;
    o0 := md_op(m, 0);
    if o0 == NONE || ir.mds[o0].kind != .STRING return m;
    updated := false;
    ops: [..] Md_Id; ops.allocator = temp;
    array_add(*ops, o0);
    for k: 1..cast(s64) md_nops(m) - 1 {
        x := md_op(m, cast(u32) k);
        if x == NONE { array_add(*ops, NONE); continue; }
        nx := snltdi_loop_updater(d, snltdi_loop_recursive(d, x, changed), changed);
        if nx != NONE array_add(*ops, nx);
        updated |= nx != x;
    }
    if updated return md_tuple(ops, false);
    return m;
}
snltdi_loop_updater :: (d: *Dtir, m: Md_Id, changed: *bool) -> Md_Id {
    if is_di(m, .LOCATION) return snltdi_remap_debug_loc(d, m, changed);
    return m;
}
// remapDebugLoc
snltdi_remap_debug_loc :: (d: *Dtir, dl: Md_Id, changed: *bool) -> Md_Id {
    remap :: (d: *Dtir, n: Md_Id, changed: *bool) -> Md_Id {
        if n == NONE return NONE;
        nn := dtir_map_node(d, n);
        changed.* |= nn != n;
        return nn;
    }
    scope := remap(d, diloc_scope(dl), changed);
    ia := remap(d, diloc_inlined_at(dl), changed);
    if scope == NONE fatal("strip-nonlinetable-debuginfo: a debug location's scope was dropped (DILocation without scope)");
    return di_location_get(diloc_line(dl), diloc_col(dl), scope, ia);
}

strip_nonlinetable_debuginfo_run :: () -> Preserved {
    changed := false;
    for g: ir.m_globals set_metadata(g, 0, NONE);   // drop the !dbg attachments of global variables
    d: Dtir;
    d.repl.allocator = temp; d.new_to_linkage.allocator = temp;
    d.empty_subroutine_type = di_get(.SUBROUTINE_TYPE, false, .[NONE, NONE, NONE, NONE, NONE, md_tuple(.[], false)], .[0, 0]);
    k_loop := md_fixed("llvm.loop");
    k_heap := md_kind_id("heapallocsite");
    for fn: ir.m_functions {
        sp := get_metadata(fn, 0);
        if sp != NONE {
            nsp := dtir_map_node(*d, sp);
            changed |= nsp != sp;
            set_metadata(fn, 0, nsp);
        }
        if is_declaration(fn) continue;
        for i: fn_insts(fn) {
            dl := get_metadata(i, 0);
            if dl != NONE set_metadata(i, 0, snltdi_remap_debug_loc(*d, dl, *changed));
            // updateLoopMetadataDebugLocations: always a fresh distinct loop ID
            lid := get_metadata(i, k_loop);
            if lid != NONE {
                ops: [..] Md_Id; ops.allocator = temp;
                array_add(*ops, NONE);
                // LLVM's operand count: a DILocation has its inlinedAt operand only when there is one
                n := cast(s64) md_nops(lid);
                if is_di(lid, .LOCATION) { if diloc_inlined_at(lid) == NONE n = 1; }
                else if ir.mds[lid].kind != .TUPLE fatal("strip-nonlinetable-debuginfo: a debug-info node other than a DILocation as !llvm.loop is not supported");
                for k: 1..n - 1 {
                    x := md_op(lid, cast(u32) k);
                    if x == NONE { array_add(*ops, NONE); continue; }
                    nx := snltdi_loop_updater(*d, snltdi_loop_recursive(*d, x, *changed), *changed);
                    if nx != NONE array_add(*ops, nx);
                }
                nl := md_tuple(ops, true);
                ir.md_ops[ir.mds[nl].ops] = nl;
                set_metadata(i, k_loop, nl);
            }
            set_metadata(i, k_heap, NONE);   // heapallocsite points into the DIType system
            inst(i).records = 0;             // dropDbgRecords
        }
    }
    // rebuild every named metadata node (llvm.dbg.cu becomes the -gline-tables-only one)
    for * nmd: ir.named_md {
        ops: [..] Md_Id; ops.allocator = temp;
        for nmd.ops {
            n := dtir_map_node(*d, it);
            changed |= n != it;
            array_add(*ops, n);
        }
        if !changed continue;
        nmd.ops.count = 0;
        for ops if it != NONE array_add(*nmd.ops, it);
    }
    printer_note_ir_changed();
    return preserved_cfg();
}

// stripDebugDeclareImpl. The parser upgrades every llvm.dbg.declare call to a #dbg_declare record and drops the
// declaration, so in LLVM 23 the intrinsic only exists here if something still uses it in a way we don't model.
strip_debug_declare_run :: () -> Preserved {
    decl := module_get_function("llvm.dbg.declare");
    if decl != NONE {
        if ir.v_first_use[decl] != NONE fatal("internal: strip-debug-declare: llvm.dbg.declare still has uses (the parser upgrades every call; an intrinsic's address cannot be taken)");
        erase_function(decl);
        printer_note_ir_changed();
    }
    return preserved_cfg();
}
