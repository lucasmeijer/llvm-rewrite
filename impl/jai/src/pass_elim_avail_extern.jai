// EliminateAvailableExternally: turn available_externally definitions into declarations.
// Ported from llvm/lib/Transforms/IPO/ElimAvailExtern.cpp.

eae_opts: struct {
    convert_to_local := false;            // -avail-extern-to-local
    gv_in_addrspace_to_local: s64 = -1;   // -avail-extern-gv-in-addrspace-to-local (-1 = not given)
};

// getUniqueModuleId (ModuleUtils.cpp)
get_unique_module_id :: () -> string {
    m: Md5;
    usfi := module_flag("Unique Source File Identifier");
    if usfi != NONE && ir.mds[usfi].kind == .TUPLE {
        md5_update_str(*m, ir.mds[md_op(usfi, 0)].str);
    } else {
        exports := false;
        // global_values(): functions, globals, aliases, ifuncs
        lists: [4] *[..] Value_Id;
        lists[0] = *ir.m_functions; lists[1] = *ir.m_globals; lists[2] = *ir.m_aliases; lists[3] = *ir.m_ifuncs;
        for list: lists for gv: list.* {
            if is_declaration(gv) || begins_with(vname(gv), "llvm.") || glob(gv).linkage != .EXTERNAL || gv_comdat(gv) >= 0 continue;
            exports = true;
            md5_update_str(*m, vname(gv));
            zero: [1] u8;
            z: [] u8; z.data = zero.data; z.count = 1;
            md5_update(*m, z);
        }
        if !exports return "";
    }
    r := md5_final(*m);
    return tconcat(".", md5_hex(r));
}

// convertToLocalCopy(M, F): a local copy for the direct calls (any call user), a declaration under the old name for
// every other use; without a call user the body is just dropped
eae_convert_to_local_copy :: (f: Value_Id) {
    has_call_user := false;
    u := ir.v_first_use[f];
    while u != NONE { usr := ir.u_user[u]; if is_inst(usr) && is_call_base(usr) { has_call_user = true; break; } u = ir.u_next[u]; }
    if !has_call_user { fn_delete_body(f); return; }
    orig_name := copy_string(vname(f),, temp);
    new_name := tconcat(orig_name, ".__uniq", get_unique_module_id());
    set_name(f, new_name);
    sp := get_metadata(f, MDK_DBG);
    if sp != NONE && is_di(sp, .SUBPROGRAM) ir.md_ops[ir.mds[sp].ops + 3] = md_string(vname(f));   // replaceLinkageName
    gv_set_linkage(f, .INTERNAL);
    // Function::Create(F.getFunctionType(), ExternalLinkage, F.getAddressSpace(), OrigName, M)
    decl := new_function(glob(f).value_type, orig_name, glob(f).addrspace);
    array_add(*ir.m_functions, decl);
    // F.replaceUsesWithIf(Decl, not a call): constant users are re-uniqued after the walk, last seen first
    consts: [..] Value_Id; consts.allocator = temp;
    u = ir.v_first_use[f];
    while u != NONE {
        nx := ir.u_next[u];
        usr := ir.u_user[u];
        if !(is_inst(usr) && is_call_base(usr)) && vkind(usr) != .MD_VALUE {
            if is_constant_kind(vkind(usr)) && !is_global_value(vkind(usr)) {
                found := false;
                for consts if it == usr { found = true; break; }
                if !found array_add(*consts, usr);
            } else {
                use_set(u, decl);
            }
        }
        u = nx;
    }
    while consts.count { c := pop(*consts); constant_handle_operand_change(c, f, decl); }
}

elim_avail_extern_run :: () -> Preserved {
    changed := false;
    for gv: ir.m_globals {
        if glob(gv).linkage != .AVAILABLE_EXTERNALLY continue;
        if eae_opts.gv_in_addrspace_to_local >= 0 && glob(gv).addrspace == cast(u32) eae_opts.gv_in_addrspace_to_local && has_uses(gv) {
            // convertToLocalCopy(M, GV)
            set_name(gv, tconcat(vname(gv), ".__uniq", get_unique_module_id()));
            gv_set_linkage(gv, .INTERNAL);
            changed = true;
            continue;
        }
        if glob(gv).has_init {
            init := gv_initializer(gv);
            gv_set_initializer(gv, NONE);
            if is_safe_to_destroy_constant(init) constant_destroy(init);
        }
        remove_dead_constant_users(gv);
        gv_set_linkage(gv, .EXTERNAL);
        changed = true;
    }
    i := 0;
    while i < ir.m_functions.count {
        f := ir.m_functions[i];
        i += 1;
        if is_declaration(f) || glob(f).linkage != .AVAILABLE_EXTERNALLY continue;
        if eae_opts.convert_to_local eae_convert_to_local_copy(f);
        else fn_delete_body(f);
        remove_dead_constant_users(f);
        changed = true;
    }
    if changed { printer_note_ir_changed(); return PRESERVE_NONE; }
    return PRESERVE_ALL;
}
