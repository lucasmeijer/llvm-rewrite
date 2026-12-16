// DWARF exception handling for the machine function and the AsmPrinter (Itanium / GNU C++ EH on x86-64 ELF).
// Ports the exception-handling part of llvm/lib/CodeGen/MachineFunction.cpp (LandingPadInfo, addInvoke,
// addLandingPad, getTypeIDFor, getFilterIDFor), llvm/lib/CodeGen/AsmPrinter/DwarfCFIException.cpp (beginFunction /
// beginBasicBlockSection personality + LSDA directives, endFunction) and llvm/lib/CodeGen/AsmPrinter/EHStreamer.cpp
// (computeActionsTable, computePadMap, computeCallSiteTable, emitExceptionTable, emitTypeInfos), for the static
// relocation model without basic-block sections: personality / LSDA / TType encoding udata4 (3), call sites uleb128.
// Not ported (fail loudly): funclet personalities (MSVC, CoreCLR, Wasm), SjLj, basic-block sections.

// LandingPadInfo
Mf_Landing_Pad :: struct {
    mbb: Mbb;
    begin_labels: [..] string;
    end_labels: [..] string;
    lp_label: string;          // empty until PrepareEHLandingPad ran for the block
    type_ids: [..] s32;
}
// the EH tables of the current machine function (MachineFunction::LandingPads / TypeInfos / FilterIds)
Mf_Eh :: struct {
    landing_pads: [..] Mf_Landing_Pad;
    type_infos: [..] Value_Id;   // NONE = catch-all (null typeinfo)
    filter_ids: [..] u32;
    filter_ends: [..] u32;
}
mf_eh: Mf_Eh;

mf_eh_reset :: () { new_eh: Mf_Eh; mf_eh = new_eh; }

// MCContext::createTempSymbol: .Ltmp<N>, numbered module-wide (shared with the AsmPrinter's block-address labels)
mi_create_temp_symbol :: () -> string { return asm_create_temp_symbol(); }

// MachineFunction::getOrCreateLandingPadInfo
mf_eh_landing_pad_info :: (lp: Mbb) -> *Mf_Landing_Pad {
    for * mf_eh.landing_pads if it.mbb == lp return it;
    n: Mf_Landing_Pad;
    n.mbb = lp;
    array_add(*mf_eh.landing_pads, n);
    return *mf_eh.landing_pads[mf_eh.landing_pads.count - 1];
}

// MachineFunction::addInvoke
mf_eh_add_invoke :: (lp: Mbb, begin_label: string, end_label: string) {
    p := mf_eh_landing_pad_info(lp);
    array_add(*p.begin_labels, begin_label);
    array_add(*p.end_labels, end_label);
}

// MachineFunction::getTypeIDFor
mf_eh_type_id_for :: (ti: Value_Id) -> u32 {
    for mf_eh.type_infos if it == ti return cast(u32) it_index + 1;
    array_add(*mf_eh.type_infos, ti);
    return cast(u32) mf_eh.type_infos.count;
}

// MachineFunction::getFilterIDFor
mf_eh_filter_id_for :: (ty_ids: [] u32) -> s32 {
    for e: mf_eh.filter_ends {
        i := cast(s64) e;
        j := ty_ids.count;
        match := true;
        while i && j {
            i -= 1; j -= 1;
            if mf_eh.filter_ids[i] != ty_ids[j] { match = false; break; }
        }
        if match && j == 0 return cast(s32) (-(1 + i));
    }
    id := cast(s32) (-(1 + mf_eh.filter_ids.count));
    for ty_ids array_add(*mf_eh.filter_ids, it);
    array_add(*mf_eh.filter_ends, cast(u32) mf_eh.filter_ids.count);
    array_add(*mf_eh.filter_ids, 0);   // terminator
    return id;
}

// the global a landingpad clause refers to (stripPointerCasts; a null clause is the catch-all)
mf_eh_clause_global :: (v: Value_Id) -> Value_Id {
    s := strip_pointer_casts(v);
    k := vkind(s);
    if k == .C_NULL return NONE;
    if !is_global_value(k) fatal("unsupported: landingpad clause that is not a global (%)", k);
    return s;
}

// MachineFunction::addLandingPad: the landing pad label and its type ids (clauses in reverse order)
mf_eh_add_landing_pad :: (lp: Mbb, lpad: Value_Id) -> string {
    label := mi_create_temp_symbol();
    p := mf_eh_landing_pad_info(lp);
    p.lp_label = label;
    nclauses := landingpad_num_clauses(lpad);
    if landingpad_is_cleanup(lpad) && nclauses != 0 array_add(*p.type_ids, 0);
    k := nclauses;
    while k > 0 {
        k -= 1;
        c := landingpad_clause(lpad, k);
        if landingpad_is_catch(lpad, k) {
            array_add(*p.type_ids, cast(s32) mf_eh_type_id_for(mf_eh_clause_global(c)));
        } else {
            // a filter: an array of typeinfos
            ids: [..] u32; ids.allocator = temp;
            for u: 0..cast(s64) nops(c) - 1 array_add(*ids, mf_eh_type_id_for(mf_eh_clause_global(op(c, cast(u32) u))));
            array_add(*p.type_ids, mf_eh_filter_id_for(ids));
        }
    }
    return label;
}

// ---------------------------------------------------------------- AsmPrinter side (DwarfCFIException)

Asm_Eh_State :: struct {
    should_emit_personality: bool;
    should_emit_lsda: bool;
    personality: Value_Id;
    func_begin: string;          // .Lfunc_begin<N>
}
AE: Asm_Eh_State;

// DwarfCFIException::beginFunction (+ the personality / LSDA directives of beginBasicBlockSection), called right
// after the function label; emits .Lfunc_begin<N> when an exception table follows.
asm_eh_begin_function :: (needs_cfi: bool) {
    AE = .{};
    f := mfn.ir_func;
    per: Value_Id = NONE;
    pf := fn_personality(f);
    if pf != NONE {
        s := strip_pointer_casts(pf);
        if is_global_value(vkind(s)) per = s;
    }
    has_landing_pads := mf_eh.landing_pads.count != 0;
    pers := classify_eh_personality(per);
    // isNoOpWithoutInvoke is true for every known personality; F.needsUnwindTableEntry() holds with a personality
    force := pf != NONE && pers == .UNKNOWN;
    AE.should_emit_personality = (force || has_landing_pads) && per != NONE;
    AE.should_emit_lsda = AE.should_emit_personality;
    AE.personality = per;
    if !AE.should_emit_personality return;
    if pers != .GNU_CXX && pers != .GNU_C && pers != .RUST && pers != .GNU_OBJC && pers != .GNU_ADA && pers != .UNKNOWN
        fatal("unsupported: EH personality % (funclet / SjLj / Wasm EH)", pers);
    if !needs_cfi fatal("unsupported: an exception table without CFI");
    AE.func_begin = tprint(".Lfunc_begin%", mfn.function_number);
}
asm_eh_emit_function_begin_label :: () {
    if AE.should_emit_personality asm_line(tprint("%:", AE.func_begin));
}
asm_eh_emit_cfi_personality :: () {
    if !AE.should_emit_personality return;
    asm_directive(".cfi_personality", tprint("3, %", asm_symbol_name(AE.personality)));   // DW_EH_PE_udata4 (static)
    if AE.should_emit_lsda asm_directive(".cfi_lsda", tprint("3, .Lexception%", mfn.function_number));
}

// DwarfCFIException::endFunction
asm_eh_end_function :: () {
    if !AE.should_emit_personality return;
    asm_eh_emit_exception_table();
}

uleb128_size :: (v: u64) -> s64 { n := 0; x := v; while true { x >>= 7; n += 1; if x == 0 break; } return n; }
sleb128_size :: (v: s64) -> s64 {
    n := 0; x := v;
    while true {
        byte := x & 0x7f; x >>= 7; n += 1;
        if (x == 0 && (byte & 0x40) == 0) || (x == -1 && (byte & 0x40) != 0) break;
    }
    return n;
}

Eh_Action :: struct { value_for_type_id: s32; next_action: s32; previous: s32; }
Eh_Call_Site :: struct { begin_label: string; end_label: string; lpad: s64 = -1; action: u32; }

// EHStreamer::emitExceptionTable (Itanium LSDA, one call-site range)
asm_eh_emit_exception_table :: () {
    // landing pads whose label was emitted, sorted by type ids (stable, like llvm::sort on equal keys? LLVM uses
    // a non-stable sort; equal type-id lists only share actions, so the order among them doesn't change the output
    // beyond call-site landing pads, which are looked up by index)
    pads: [..] s64; pads.allocator = temp;
    for mf_eh.landing_pads if it.lp_label.count array_add(*pads, it_index);
    less :: (a: s64, b: s64) -> bool {
        x := mf_eh.landing_pads[a].type_ids; y := mf_eh.landing_pads[b].type_ids;
        for k: 0..min(x.count, y.count) - 1 if x[k] != y[k] return x[k] < y[k];
        return x.count < y.count;
    }
    for i: 1..pads.count - 1 {   // insertion sort (stable)
        j := i;
        while j > 0 && less(pads[j], pads[j - 1]) { t := pads[j]; pads[j] = pads[j - 1]; pads[j - 1] = t; j -= 1; }
    }

    // computeActionsTable
    actions: [..] Eh_Action; actions.allocator = temp;
    first_actions: [..] u32; first_actions.allocator = temp;
    filter_offsets: [..] s32; filter_offsets.allocator = temp;
    {
        off: s32 = -1;
        for mf_eh.filter_ids { array_add(*filter_offsets, off); off -= cast(s32) uleb128_size(it); }
    }
    first_action: s64 = 0;
    size_actions: s64 = 0;
    prev: s64 = -1;
    for pi: pads {
        ids := mf_eh.landing_pads[pi].type_ids;
        num_shared: s64 = 0;
        if prev >= 0 {
            pids := mf_eh.landing_pads[prev].type_ids;
            while num_shared < ids.count && num_shared < pids.count && ids[num_shared] == pids[num_shared] num_shared += 1;
        }
        size_site_actions: s64 = 0;
        if num_shared < ids.count {
            size_action_entry: s64 = 0;
            prev_action: s32 = -1;
            if num_shared {
                size_prev_ids := mf_eh.landing_pads[prev].type_ids.count;
                prev_action = cast(s32) actions.count - 1;
                size_action_entry = sleb128_size(actions[prev_action].next_action) + sleb128_size(actions[prev_action].value_for_type_id);
                for j: num_shared..size_prev_ids - 1 {
                    size_action_entry -= sleb128_size(actions[prev_action].value_for_type_id);
                    size_action_entry += -actions[prev_action].next_action;
                    prev_action = actions[prev_action].previous;
                }
            }
            for j: num_shared..ids.count - 1 {
                type_id := ids[j];
                value := ifx type_id < 0 then filter_offsets[-1 - type_id] else type_id;
                size_type_id := sleb128_size(value);
                next_action: s64 = ifx size_action_entry then -(size_action_entry + size_type_id) else 0;
                size_action_entry = size_type_id + sleb128_size(next_action);
                size_site_actions += size_action_entry;
                array_add(*actions, .{value, cast(s32) next_action, prev_action});
                prev_action = cast(s32) actions.count - 1;
            }
            first_action = size_actions + size_site_actions - size_action_entry + 1;
        }
        array_add(*first_actions, cast(u32) first_action);
        size_actions += size_site_actions;
        prev = pi;
    }

    // computePadMap + computeCallSiteTable
    Pad_Range :: struct { pad: s64; range: s64; }
    pad_map: Table(string, Pad_Range); pad_map.allocator = temp;
    for pi, k: pads {
        lp := *mf_eh.landing_pads[pi];
        for bl, r: lp.begin_labels table_set(*pad_map, bl, .{k, r});
    }
    call_sites: [..] Eh_Call_Site; call_sites.allocator = temp;
    last_label := "";
    saw_potentially_throwing := false;
    previous_is_invoke := false;
    b := mfn.first_block;
    while b != MI_NONE {
        i := mbb(b).first;
        while i != MI_NONE {
            opc := mi(i).opcode;
            if opc != MI_TARGET_EH_LABEL {
                if mcid_is_call(opc) saw_potentially_throwing |= !asm_eh_call_to_no_unwind_function(i);
                i = mi(i).next;
                continue;
            }
            begin_label := mi_op(i, 0).sym;
            if begin_label == last_label saw_potentially_throwing = false;
            found, pr := table_find(*pad_map, begin_label);
            if !found { i = mi(i).next; continue; }
            lp := *mf_eh.landing_pads[pads[pr.pad]];
            if saw_potentially_throwing {
                array_add(*call_sites, .{last_label, begin_label, -1, 0});
                previous_is_invoke = false;
            }
            last_label = lp.end_labels[pr.range];
            if !lp.lp_label.count {
                previous_is_invoke = false;
            } else {
                site := Eh_Call_Site.{begin_label, last_label, pr.pad, first_actions[pr.pad]};
                merged := false;
                if previous_is_invoke {
                    p := *call_sites[call_sites.count - 1];
                    if p.lpad == site.lpad && p.action == site.action { p.end_label = site.end_label; merged = true; }
                }
                if !merged array_add(*call_sites, site);
                previous_is_invoke = true;
            }
            i = mi(i).next;
        }
        if mbb(b).next == MI_NONE && saw_potentially_throwing {
            array_add(*call_sites, .{last_label, "", -1, 0});
            saw_potentially_throwing = false;
        }
        b = mbb(b).next;
    }

    // the LSDA
    have_tt := mf_eh.type_infos.count != 0 || mf_eh.filter_ids.count != 0;
    asm_switch_section(asm_eh_lsda_section());
    asm_emit_alignment(4);
    n := mfn.function_number;
    asm_line(tprint("GCC_except_table%:", n));
    asm_line(tprint(".Lexception%:", n));
    cst_end := mi_create_named_temp("cst_end");
    tt_base := ifx have_tt then mi_create_named_temp("ttbase") else "";
    asm_comment("@LPStart Encoding = omit");
    asm_directive(".byte", "255");
    if have_tt {
        asm_comment("@TType Encoding = udata4");
        asm_directive(".byte", "3");
        tt_ref := mi_create_named_temp("ttbaseref");
        asm_directive(".uleb128", tprint("%-%", tt_base, tt_ref));
        asm_line(tprint("%:", tt_ref));
    } else {
        asm_comment("@TType Encoding = omit");
        asm_directive(".byte", "255");
    }
    cst_begin := mi_create_named_temp("cst_begin");
    asm_comment("Call site Encoding = uleb128");
    asm_directive(".byte", "1");
    asm_directive(".uleb128", tprint("%-%", cst_end, cst_begin));
    asm_line(tprint("%:", cst_begin));
    fn_begin := AE.func_begin;
    fn_end := tprint(".Lfunc_end%", n);
    for s, k: call_sites {
        bl := ifx s.begin_label.count then s.begin_label else fn_begin;
        el := ifx s.end_label.count then s.end_label else fn_end;
        asm_comment(tprint(">> Call Site % <<", k + 1));
        asm_directive(".uleb128", tprint("%-%", bl, fn_begin));
        asm_comment(tprint("  Call between % and %", bl, el));
        asm_directive(".uleb128", tprint("%-%", el, bl));
        if s.lpad < 0 {
            asm_comment("    has no landing pad");
            asm_directive(".byte", "0");
        } else {
            lpl := mf_eh.landing_pads[pads[s.lpad]].lp_label;
            asm_comment(tprint("    jumps to %", lpl));
            asm_directive(".uleb128", tprint("%-%", lpl, fn_begin));
        }
        if s.action == 0 asm_comment("  On action: cleanup");
        else asm_comment(tprint("  On action: %", (s.action - 1) / 2 + 1));
        asm_eh_uleb(s.action);
    }
    asm_line(tprint("%:", cst_end));
    for a, k: actions {
        asm_comment(tprint(">> Action Record % <<", k + 1));
        if a.value_for_type_id > 0 asm_comment(tprint("  Catch TypeInfo %", a.value_for_type_id));
        else if a.value_for_type_id < 0 asm_comment(tprint("  Filter TypeInfo %", a.value_for_type_id));
        else asm_comment("  Cleanup");
        asm_eh_sleb(a.value_for_type_id);
        if a.previous == -1 asm_comment("  No further actions");
        else asm_comment(tprint("  Continue to action %", a.previous + 1));
        asm_eh_sleb(a.next_action);
    }
    if have_tt {
        asm_emit_alignment(4);
        // emitTypeInfos: the catch typeinfos in reverse order, then the filter id lists (uleb128)
        entry := mf_eh.type_infos.count;
        if entry asm_comment(">> Catch TypeInfos <<");
        k := mf_eh.type_infos.count;
        while k > 0 {
            k -= 1;
            gv := mf_eh.type_infos[k];
            asm_comment(tprint("TypeInfo %", entry)); entry -= 1;
            asm_directive(".long", ifx gv == NONE then "0" else asm_symbol_name(gv));   // emitTTypeReference, udata4
        }
        asm_line(tprint("%:", tt_base));
        fe := 0;
        if mf_eh.filter_ids.count asm_comment(">> Filter TypeInfos <<");
        for id: mf_eh.filter_ids {
            fe -= 1;
            asm_comment(tprint("FilterInfo %", fe));
            asm_eh_uleb(id);
        }
    }
    asm_emit_alignment(4);
}

// LLVM prints single-byte ULEB/SLEB values as .byte, longer ones as .uleb128 / .sleb128
asm_eh_uleb :: (v: u64) {
    if v < 128 asm_directive(".byte", tprint("%", v));
    else asm_directive(".uleb128", tprint("%", v));
}
asm_eh_sleb :: (v: s64) {
    if v >= -64 && v < 64 asm_directive(".byte", tprint("%", v & 0x7f));
    else asm_directive(".sleb128", tprint("%", v));
}

// MCContext::createTempSymbol(Name): .L<name><N> (one module-wide counter; LLVM numbers per name, only uniqueness
// matters)
mi_eh_named_counter: s64;
mi_create_named_temp :: (name: string) -> string {
    s := copy_string(tprint(".L%_%", name, mi_eh_named_counter));
    mi_eh_named_counter += 1;
    return s;
}

// LandingPadInst accessors (clauses are the operands; u32_pool[idx + k] != 0 marks a filter)
landingpad_num_clauses :: (lp: Value_Id) -> u32 { return nops(lp); }
landingpad_is_cleanup :: (lp: Value_Id) -> bool { return (inst(lp).flags & F_CLEANUP) != 0; }
landingpad_clause :: (lp: Value_Id, k: u32) -> Value_Id { return op(lp, k); }
landingpad_is_catch :: (lp: Value_Id, k: u32) -> bool { return ir.u32_pool[inst(lp).idx + k] == 0; }

// TargetLoweringObjectFileELF::getSectionForLSDA (no function sections): the comdat group's own section
asm_eh_lsda_section :: () -> string {
    gr := glob(mfn.ir_func);
    if gr.comdat >= 0 {
        c := ir.comdats[gr.comdat].name;
        return tprint("\t.section\t.gcc_except_table.%,\"aG\",@progbits,%,comdat", vname(mfn.ir_func), c);
    }
    return "\t.section\t.gcc_except_table,\"a\",@progbits";
}

// EHStreamer::callToNoUnwindFunction: the call's only global operand is a nounwind function
asm_eh_call_to_no_unwind_function :: (i: Mi) -> bool {
    marked := false;
    saw := false;
    for k: 0..mi_num_operands(i) - 1 {
        o := mi_op(i, k);
        if o.kind != .GLOBAL_ADDRESS continue;
        f := o.value;
        if f == NONE || vkind(f) != .FUNCTION continue;
        if saw { marked = false; break; }
        marked = fn_has_fn_attr(f, .NoUnwind);
        saw = true;
    }
    return marked;
}
