// The inliners: a port of llvm/lib/Transforms/IPO/Inliner.cpp (InlinerPass::run, the CGSCC `inline` pass with
// -intra-scc-cost-multiplier and -inliner-forwarding-scan-limit, makeFunctionBodyUnreachable), of
// llvm/lib/Transforms/IPO/AlwaysInliner.cpp (`always-inline`), of the default advisor of
// llvm/lib/Analysis/InlineAdvisor.cpp (DefaultInlineAdvisor::getAdviceImpl, getDefaultInlineAdvice, shouldInline,
// shouldBeDeferred, InlineAdvisor::getAdvice / getMandatoryKind, setInlineRemark with -inline-remark-attribute,
// -inline-deferral, -inline-deferral-scale), of tryPromoteCall (CallPromotionUtils.cpp; promoteCall is atr_promote_call
// in attributor_cleanup.jai) and of filterDeadComdatFunctions (ModuleUtils.cpp).
//
// The advisor's InlineAdvice objects only emit remarks and the inline-remark attribute here (opt prints no remarks
// without -pass-remarks*), so recordUnsuccessfulInlining is the only record call with an effect.
//
// The replay advisor (-cgscc-inline-replay, ReplayInlineAdvisor.cpp: replay_inline_advice in pass_sample_profile.jai)
// wraps the default advisor of a standalone InlinerPass and of the InlineAdvisorAnalysis (tryCreate).
// Not ported (fail loudly when used): the ML / plugin advisors,
// inliner-wrapper's InlineAdvisorAnalysis printing, InlineOrder / ModuleInliner (module-inline).

inl_opts: struct {
    intra_scc_cost_multiplier: s64 = 2;    // -intra-scc-cost-multiplier
    forwarding_scan_limit: u32 = 16;       // -inliner-forwarding-scan-limit
    inline_remark_attribute := false;      // -inline-remark-attribute
    enable_inline_deferral := false;       // -inline-deferral
    inline_deferral_scale: s64 = 2;        // -inline-deferral-scale
    max_devirt_iterations: s64 = 4;        // -max-devirt-iterations (PassBuilderPipelines.cpp)
    annotate_inline_phase := false;        // -annotate-inline-phase (InlineAdvisor.cpp)
    replay_file: string;                   // -cgscc-inline-replay
    replay_scope_module := false;          // -cgscc-inline-replay-scope (Function)
    replay_fallback: u8 = 0;               // -cgscc-inline-replay-fallback: Original, AlwaysInline, NeverInline
    replay_format: u8 = 3;                 // -cgscc-inline-replay-format: Line, LineColumn, LineDiscriminator, LineColumnDiscriminator
};
// The CGSCC replay advisor (read once: the remarks file and the settings don't change during a run)
cgscc_replay: Replay_Inline;
cgscc_replay_ensure_loaded :: () {
    if !inl_opts.replay_file.count || cgscc_replay.active return;
    replay_inline_load(*cgscc_replay, inl_opts.replay_file, inl_opts.replay_scope_module, inl_opts.replay_fallback, inl_opts.replay_format);
}

inliner_parse_cl_opt :: (name: string, value: string, has_value: bool) -> bool {
    int_opt :: (name: string, value: string, has_value: bool) -> s64 {
        if !has_value fatal("option -% needs a value", name);
        v, ok, rest := string_to_int(value);
        if !ok || rest.count fatal("invalid integer value '%' for option -%", value, name);
        return v;
    }
    bool_opt :: (name: string, value: string, has_value: bool) -> bool {
        if !has_value || value == "true" || value == "1" || value == "TRUE" || value == "True" return true;
        if value == "false" || value == "0" || value == "FALSE" || value == "False" return false;
        fatal("invalid boolean value '%' for option -%", value, name);
        return false;
    }
    if name == {
        case "intra-scc-cost-multiplier"; inl_opts.intra_scc_cost_multiplier = int_opt(name, value, has_value);
        case "inliner-forwarding-scan-limit"; inl_opts.forwarding_scan_limit = cast(u32) int_opt(name, value, has_value);
        case "inline-remark-attribute"; inl_opts.inline_remark_attribute = bool_opt(name, value, has_value);
        case "annotate-inline-phase"; inl_opts.annotate_inline_phase = bool_opt(name, value, has_value);
        case "inline-deferral"; inl_opts.enable_inline_deferral = bool_opt(name, value, has_value);
        case "inline-deferral-scale"; inl_opts.inline_deferral_scale = int_opt(name, value, has_value);
        case "max-devirt-iterations"; inl_opts.max_devirt_iterations = int_opt(name, value, has_value);
        case "inline-priority-mode";
            if value == "size" io_opts.mode = .SIZE;
            else if value == "cost" io_opts.mode = .COST;
            else if value == "cost-benefit" io_opts.mode = .COST_BENEFIT;
            else if value == "ml" io_opts.mode = .ML;
            else fatal("invalid value '%' for option -inline-priority-mode", value);
        case "module-inliner-top-priority-threshold"; io_opts.top_priority_threshold = int_opt(name, value, has_value);
        // ReplayInlinerSettings of the CGSCC inliner (Inliner.cpp)
        case "cgscc-inline-replay";
            if !has_value fatal("option -% needs a value", name);
            inl_opts.replay_file = copy_string(value);
        case "cgscc-inline-replay-scope";
            if value == "Function" inl_opts.replay_scope_module = false;
            else if value == "Module" inl_opts.replay_scope_module = true;
            else fatal("invalid value '%' for option -%", value, name);
        case "cgscc-inline-replay-fallback";
            if value == "Original" inl_opts.replay_fallback = 0;
            else if value == "AlwaysInline" inl_opts.replay_fallback = 1;
            else if value == "NeverInline" inl_opts.replay_fallback = 2;
            else fatal("invalid value '%' for option -%", value, name);
        case "cgscc-inline-replay-format";
            if value == "Line" inl_opts.replay_format = 0;
            else if value == "LineColumn" inl_opts.replay_format = 1;
            else if value == "LineDiscriminator" inl_opts.replay_format = 2;
            else if value == "LineColumnDiscriminator" inl_opts.replay_format = 3;
            else fatal("invalid value '%' for option -%", value, name);
        case; return inline_cost_parse_cl_opt(name, value, has_value);
    }
    return true;
}

// setInlineRemark
set_inline_remark :: (cb: Value_Id, msg: string) {
    if !inl_opts.inline_remark_attribute return;
    a: Attr; a.kind = .STRING_ATTR; a.ty = NONE; a.key = "inline-remark"; a.val = msg;
    call_add_fn_attr(cb, a);
}
// CallBase::addFnAttr(Attribute)
call_add_fn_attr :: (cb: Value_Id, a: Attr) {
    l := inst(cb).attrs;
    items: [..] Attr; items.allocator = temp;
    for attr_set_items(attr_list_fn(l)) {
        same := ifx a.kind == .STRING_ATTR then (it.kind == .STRING_ATTR && it.key == a.key) else it.kind == a.kind;
        if !same array_add(*items, it);
    }
    array_add(*items, a);
    inst(cb).attrs = attr_list_with_fn(l, attr_set_get(items));
}

// shouldBeDeferred
should_be_deferred :: (caller: Value_Id, ic: Inline_Cost, params: Inline_Params, total_secondary_cost: *s64) -> bool {
    if !gv_has_local_linkage(caller) && glob(caller).linkage != .LINKONCE_ODR return false;
    if ic.cost <= 0 return false;
    total_secondary_cost.* = 0;
    candidate_cost := ic.cost - 1;
    apply_last_call_bonus := gv_has_local_linkage(caller) && !value_has_one_use(caller);
    prevents := false;
    num_caller_users: s64 = 0;
    u := ir.v_first_use[caller];
    while u != NONE {
        usr := ir.u_user[u];
        u = ir.u_next[u];
        if !(vkind(usr) == .INST && is_call_base(usr)) || call_called_function(usr) != caller { apply_last_call_bonus = false; continue; }
        ic2 := get_inline_cost(usr, params, true, rem_stderr_missed_enabled("inline"));
        if !ic_bool(ic2) { apply_last_call_bonus = false; continue; }
        if ic_is_always(ic2) continue;
        if ic_cost_delta(ic2) <= candidate_cost {
            prevents = true;
            total_secondary_cost.* += ic2.cost;
            num_caller_users += 1;
        }
    }
    if !prevents return false;
    if apply_last_call_bonus total_secondary_cost.* -= IC_LAST_CALL_TO_STATIC_BONUS;
    if inl_opts.inline_deferral_scale < 0 return total_secondary_cost.* < ic.cost;
    total_cost := total_secondary_cost.* + ic.cost * num_caller_users;
    allowance := ic.cost * inl_opts.inline_deferral_scale;
    return total_cost < allowance;
}

// getDefaultInlineAdvice + shouldInline: (has advice, the cost)
default_inline_advice :: (cb: Value_Id, params: Inline_Params) -> (bool, Inline_Cost) {
    caller := inst_fn(cb);
    remark_ore_analysis(caller);   // FAM.getResult<OptimizationRemarkEmitterAnalysis>(Caller)
    ic := get_inline_cost(cb, params, true, rem_stderr_missed_enabled("inline"));
    if ic_is_always(ic) return true, ic;
    callee := call_called_function(cb);
    if !ic_bool(ic) {
        if remarks_missed_enabled("inline") {
            never := ic_is_never(ic);
            r := rem_at_inst(.MISSED, "inline", ifx never then "NeverInline" else "TooCostly", cb);
            rem_add_callee_caller(*r, "'", callee, "' not inlined into '", caller,
                                  ifx never then "' because it should never be inlined " else "' because too costly to inline ");
            rem_add_inline_cost(*r, ic);
            rem_emit(*r);
        }
        if inl_opts.inline_remark_attribute set_inline_remark(cb, inline_cost_str(ic));   // (building the message is costly)
        return false, ic;
    }
    enable_deferral := ifx params.has_enable_deferral then params.enable_deferral else inl_opts.enable_inline_deferral;
    tsc: s64 = 0;
    if enable_deferral && should_be_deferred(caller, ic, params, *tsc) {
        if remarks_missed_enabled("inline") {
            r := rem_at_inst(.MISSED, "inline", "IncreaseCostInOtherContexts", cb);
            rem_add_callee_caller(*r, "Not inlining. Cost of inlining '", callee, "' increases the cost of inlining '", caller, "' in other contexts");
            rem_emit(*r);
        }
        set_inline_remark(cb, "deferred");
        return false, ic;
    }
    return true, ic;
}

// tryPromoteCall
try_promote_call :: (cb: Value_Id) -> bool {
    callee := call_callee(cb);
    if !(vkind(callee) == .INST && inst_op(callee) == .LOAD) return false;
    entry_ptr := op(callee, 0);
    base, voff := strip_and_accumulate_constant_offsets(entry_ptr, ap_zero(dl_index_type_size_bits(vtype(entry_ptr))), true);
    if !(vkind(base) == .INST && inst_op(base) == .LOAD) return false;
    object := op(base, 0);
    ob, ooff := strip_and_accumulate_constant_offsets(object, ap_zero(dl_index_type_size_bits(vtype(object))), true);
    if !(vkind(ob) == .INST && inst_op(ob) == .ALLOCA && ap_is_zero(ooff)) return false;
    loc := mloc_get(base);
    vtable_ptr, _ := find_available_ptr_load_store(loc, vtype(base), inst(base).ord1 != 0, inst_block(base), base, 0, null, null, null);
    if vtable_ptr == NONE || !is_ptr_type(vtype(vtable_ptr)) return false;
    gvb, gvoff := strip_and_accumulate_constant_offsets(vtable_ptr, ap_zero(dl_index_type_size_bits(vtype(vtable_ptr))), true);
    if !(vkind(gvb) == .GLOBAL_VAR && glob(gvb).is_const && gv_has_definitive_initializer(gvb)) return false;
    off := ap_add(gvoff, voff);
    if ap_active_bits(off) > 64 return false;
    direct, _ := wpd_function_at_vtable_offset(gvb, ap_zext_value(off));
    if direct == NONE return false;
    if !cp_is_legal_to_promote(cb, direct) return false;
    atr_promote_call(cb, direct);
    return true;
}
// makeFunctionBodyUnreachable
make_function_body_unreachable :: (f: Value_Id) {
    fn_drop_all_references(f);
    bb := create_block(f, "");
    block_append_inst(bb, new_inst(.UNREACHABLE, ir.t_void, 0));
}

// GlobalValue::isDiscardableIfUnused
gv_is_discardable_if_unused :: (g: Value_Id) -> bool {
    l := glob(g).linkage;
    return l == .LINKONCE_ANY || l == .LINKONCE_ODR || l == .INTERNAL || l == .PRIVATE || l == .AVAILABLE_EXTERNALLY;
}
fn_has_zero_live_uses :: (f: Value_Id) -> bool { return const_has_n_live_uses(f, 0); }

// The InlinerPass object: OwnedAdvisor's DefaultInlineAdvisor holds only the params
INLINER_NODE_PARAMS :: struct { only_mandatory: bool; }

// InlinerPass::run
// InlineAdvisor::getAnnotatedInlinePassName: "inline", or with -annotate-inline-phase AnnotateInlinePassName(IC) of the
// advisor: an inliner-wrapper's (InlineContext{} = main, AlwaysInliner), a default pipeline's (Pass_Node.inl_context),
// a standalone InlinerPass's own DefaultInlineAdvisor (main, CGSCCInliner), the ModuleInliner's (main, ModuleInliner)
inl_annotated_pass_name := "inline";
inl_in_wrapper := false;
inl_set_annotated_pass_name :: (node: *Pass_Node) {
    if !inl_opts.annotate_inline_phase { inl_annotated_pass_name = "inline"; return; }
    if inl_in_wrapper inl_annotated_pass_name = "main-always-inline";
    else if node && node.inl_context.count inl_annotated_pass_name = node.inl_context;
    else if node inl_annotated_pass_name = "main-cgscc-inline";
    else inl_annotated_pass_name = "main-module-inline";
}

inliner_run :: (node: *Pass_Node, initial_c: s32, ur: *Cgscc_Ur) -> Preserved {
    inl_set_annotated_pass_name(node);
    only_mandatory := false;
    if node.name == "inline<only-mandatory>" only_mandatory = true;
    else if node.name != "inline" fatal("invalid inline pass parameter in '%'", node.name);
    params := get_inline_params();
    // InlinerPass::getAdvisor: the replay advisor wraps the default one (built on the first SCC)
    cgscc_replay_ensure_loaded();
    replay_pass_name := inl_annotated_pass_name;
    // a standalone InlinerPass's replay advisor has InlineContext{LTOPhase, ReplayCGSCCInliner}; under an
    // InlineAdvisorAnalysis (inliner-wrapper, default pipelines) the replay advisor gets the wrapper's context
    if cgscc_replay.active && inl_opts.annotate_inline_phase && !inl_in_wrapper && !node.inl_context.count
        replay_pass_name = "main-replay-cgscc-inline";
    // InlinerPass inside a ModuleInlinerWrapperPass of a default pipeline: the wrapper's InlineAdvisor has
    // getInlineParamsFromOptLevel(Level) (pass_builder_pipelines.jai)
    if node.opt_level >= 0 params = get_inline_params_from_opt_level(cast(u32) node.opt_level);
    if node.inl_preinline {
        // addPreInlinerPasses: a default InlineParams with only these thresholds
        p: Inline_Params;
        p.default_threshold = pb_cl.preinline_threshold;
        p.hint_threshold = 325; p.has_hint = true;
        p.opt_size_hint_threshold = pb_cl.preinline_threshold; p.has_opt_size_hint = true;
        params = p;
    }
    if node.inl_hot_cs_zero { params.hot_callsite_threshold = 0; params.has_hot_callsite = true; }
    if node.inl_pgo { params.enable_deferral = pgo_opts.enable_pgo_inline_deferral; params.has_enable_deferral = true; }
    changed := false;
    calls: [..] Value_Id;
    defer array_free(calls);
    for n: lcg.sccs[initial_c].nodes {
        f := lcg_fn(n);
        remark_ore_analysis(f);   // FAM.getResult<OptimizationRemarkEmitterAnalysis>(N.getFunction())
        for i: fn_insts(f) {
            if !is_call_base(i) continue;
            callee := call_called_function(i);
            if callee == NONE continue;
            if !is_declaration(callee) array_add(*calls, i);
            else if !glob(callee).intrinsic {
                set_inline_remark(i, "unavailable definition");
                if remarks_missed_enabled("inline") {
                    r := rem_at_inst(.MISSED, "inline", "NoDefinition", i);
                    rem_add_callee_caller(*r, "", callee, " will not be inlined into ", f, " because its definition is unavailable");
                    r.verbose = true;
                    rem_emit(*r);
                }
            }
        }
    }
    c := initial_c;
    if calls.count == 0 return PRESERVE_ALL;
    inlined_callees: [..] Value_Id;
    defer array_free(inlined_callees);
    dead_functions: [..] Value_Id;
    defer array_free(dead_functions);
    dead_in_comdats: [..] Value_Id;
    defer array_free(dead_in_comdats);
    i := 0;
    while i < calls.count {
        f := inst_fn(calls[i]);
        nd := lcg_lookup(f);
        if lcg_lookup_scc(nd) != c { i += 1; continue; }
        did_inline := false;
        while i < calls.count && inst_fn(calls[i]) == f {
            defer i += 1;
            cb := calls[i];
            callee := call_called_function(cb);
            callee_n := lcg_lookup(callee);
            callee_scc := lcg_lookup_scc(callee_n);
            if callee_scc == c && table_contains(*ur.inlined_internal_edges, ie_key(nd, c)) {
                set_inline_remark(cb, "recursive SCC split");
                continue;
            }
            if did_inline {
                for k: 0..cast(s64) call_num_args(cb) - 1 {
                    li := call_arg(cb, cast(u32) k);
                    if !(vkind(li) == .INST && inst_op(li) == .LOAD && is_simple_load_store(li)) continue;
                    loc := mloc_get(li);
                    avail, _ := find_available_ptr_load_store(loc, vtype(li), inst(li).ord1 != 0, inst_block(li), li, inl_opts.forwarding_scan_limit, null, null, null);
                    if avail == NONE continue;
                    if !is_constant_kind(vkind(avail)) continue;
                    cst := avail;
                    if vtype(cst) != vtype(li) {
                        if is_null_value(cst) cst = const_null_value(vtype(li));
                        else continue;
                    }
                    rauw_with_metadata(li, cst);
                    erase_inst_with_metadata(li);
                }
            }
            // InlineAdvisor::getAdvice
            recommended: bool;
            if !only_mandatory {
                // a call site that is not inlined releases the temp storage of its cost analysis (sqlite3.ll -O2:
                // one inliner run over a large SCC kept 42 MB of temp; NOTES.md "Performance, round 3")
                advice_mark := ptemp_get_mark();
                ok: bool; ic: Inline_Cost;
                replay := Replay_Decision.NONE;
                if cgscc_replay.active {
                    // ReplayInlineAdvisor::getAdviceImpl (its ORE result first)
                    remark_ore_analysis(inst_fn(cb));
                    replay = replay_inline_advice(*cgscc_replay, cb);
                }
                if replay == .INLINE { ok = true; ic = inline_cost_always("previously inlined"); }
                else if replay == .INLINE_FALLBACK { ok = true; ic = inline_cost_always("AlwaysInline Fallback"); }
                else if replay == .NO_INLINE ok = false;   // DefaultInlineAdvice without a cost: no remark
                else ok, ic = default_inline_advice(cb, params);
                recommended = ok;
                // the advice's advisor names the remarks: the replay advisor's own decisions in a standalone pass
                saved_name := inl_annotated_pass_name;
                defer inl_annotated_pass_name = saved_name;
                if replay != .NONE && replay != .ORIGINAL inl_annotated_pass_name = replay_pass_name;
                if !recommended { if !remark_yaml.active ptemp_set_mark(advice_mark); continue; }
                ifi: Inline_Function_Info;
                ifi.use_assumption_cache = true;
                ifi.psi = psi_cached_or_null();
                ifi.caller_bfi = get_bfi(inst_fn(cb));
                ifi.callee_bfi = get_bfi(callee);
                if !inline_one(cb, callee, callee_n, callee_scc, c, *ifi, ic, ur, *calls, i, *inlined_callees, *dead_functions, *dead_in_comdats, f) continue;
                did_inline = true;
            } else {
                saved_name := inl_annotated_pass_name;
                defer inl_annotated_pass_name = saved_name;
                inl_annotated_pass_name = replay_pass_name;
                remark_ore_analysis(inst_fn(cb));   // getMandatoryKind(CB, FAM, getCallerORE(CB))
                decided, r := get_attribute_based_inlining_decision(cb, callee);
                recommended = inst_fn(cb) != callee && decided && r.ok;
                if !recommended continue;
                ifi: Inline_Function_Info;
                ifi.use_assumption_cache = true;
                ifi.psi = psi_cached_or_null();
                ifi.caller_bfi = get_bfi(inst_fn(cb));
                ifi.callee_bfi = get_bfi(callee);
                ic := inline_cost_always("always inline attribute");
                if !inline_one(cb, callee, callee_n, callee_scc, c, *ifi, ic, ur, *calls, i, *inlined_callees, *dead_functions, *dead_in_comdats, f, mandatory = true) continue;
                did_inline = true;
            }
        }
        if !did_inline continue;
        changed = true;
        printer_note_ir_changed();
        old_c := c;
        c = update_cg_and_am_for_pass(c, nd, ur, false);
        if c != old_c || pwl_count(ur.cwl, old_c) {
            any := false;
            for ic: inlined_callees if lcg_lookup_scc(lcg_lookup(ic)) == old_c { any = true; break; }
            if any table_set(*ur.inlined_internal_edges, ie_key(nd, old_c), true);
        }
        inlined_callees.count = 0;
        fam_invalidate(f, PRESERVE_NONE);
    }
    if dead_in_comdats.count {
        filter_dead_comdat_functions(*dead_in_comdats);
        for dead_in_comdats make_function_body_unreachable(it);
        for dead_in_comdats array_add(*dead_functions, it);
    }
    for df: dead_functions {
        lcg_mark_dead_function(df);
        dn := lcg_lookup(df);
        dead_c := lcg_lookup_scc(dn);
        fam_clear(df);
        table_set(*ur.invalidated, dead_c, true);
        array_add(*ur.dead_functions, df);
    }
    if !changed return PRESERVE_ALL;
    pa: Preserved;
    pa.all_fn = true;
    return pa;
}

// The body of the inner loop of InlinerPass::run after the advice: returns whether the call was inlined
inline_one :: (cb: Value_Id, callee: Value_Id, callee_n: s32, callee_scc: s32, c: s32, ifi: *Inline_Function_Info, ic: Inline_Cost,
               ur: *Cgscc_Ur, calls: *[..] Value_Id, i: s64, inlined_callees: *[..] Value_Id,
               dead_functions: *[..] Value_Id, dead_in_comdats: *[..] Value_Id, f: Value_Id, mandatory := false) -> bool {
    ok, mult := call_str_fn_attr_as_int(cb, "function-inline-cost-multiplier");
    cb_cost_mult: s64 = ifx ok then mult else 1;
    track := lcg.sccs[callee_scc].nodes.count != 1 || lcg.rcs[lcg.sccs[callee_scc].rc].sccs.count != 1 || lcg_seq_lookup(lcg_seq(callee_n), callee_n) >= 0;
    caller := inst_fn(cb);
    aar := aa_results_for(caller);
    // InlineAdvice: DLoc and Block of the call, taken before inlining
    adv_dl := get_metadata(cb, 0);
    adv_block := inst_block(cb);
    remark_ore_analysis(caller);   // InlineFunction's FAM.getResult<OptimizationRemarkEmitterAnalysis>(Caller)
    inline_function_with_ore = true;
    r := inline_function(cb, ifi, true, *aar, true, track);
    inline_function_with_ore = false;
    if !r.ok {
        if mandatory {
            // MandatoryInlineAdvice::recordUnsuccessfulInliningImpl
            rem_emit_not_inlined(inl_annotated_pass_name, "NotInlined", adv_dl, adv_block, callee, "' is not AlwaysInline into '", caller, "': ", r.reason);
        } else {
            // DefaultInlineAdvice::recordUnsuccessfulInliningImpl
            if inl_opts.inline_remark_attribute set_inline_remark(cb, tprint("%; %", r.reason, inline_cost_str(ic)));   // (building the message is costly)
            rem_emit_not_inlined(inl_annotated_pass_name, "NotInlined", adv_dl, adv_block, callee, "' is not inlined into '", caller, "': ", r.reason);
        }
        return false;
    }
    // recordInlining / recordInliningWithCalleeDeleted (emitted after the bookkeeping below in LLVM; nothing else
    // that prints remarks runs in between)
    defer {
        if mandatory rem_emit_inlined_into("inline", adv_dl, adv_block, callee, caller, true, .ALWAYS_ATTRIBUTE);
        else rem_emit_inlined_into_based_on_cost(inl_annotated_pass_name, adv_dl, adv_block, callee, caller, ic);
    }
    eph_clear(f);
    found := false;
    for inlined_callees.* if it == callee found = true;
    if !found array_add(inlined_callees, callee);
    if ifi.inlined_call_sites.count {
        for < icb: ifi.inlined_call_sites {
            new_callee := call_called_function(icb);
            if new_callee == NONE {
                if try_promote_call(icb) new_callee = call_called_function(icb);
            }
            if new_callee != NONE && !is_declaration(new_callee) {
                array_add(calls, icb);
                if callee_scc != c && callee_scc == lcg_lookup_scc(lcg_get_node(new_callee)) {
                    a: Attr; a.kind = .STRING_ATTR; a.ty = NONE; a.key = "function-inline-cost-multiplier";
                    a.val = tprint("%", cb_cost_mult * inl_opts.intra_scc_cost_multiplier);
                    call_add_fn_attr(icb, a);
                }
            }
        }
    }
    if gv_is_discardable_if_unused(callee) && fn_has_zero_live_uses(callee) && !lcg_is_lib_function(callee) {
        if gv_has_local_linkage(callee) || glob(callee).comdat < 0 {
            k := i + 1;
            while k < calls.count {
                if inst_fn(calls.*[k]) == callee array_ordered_remove_by_index(calls, k);
                else k += 1;
            }
            make_function_body_unreachable(callee);
            array_add(dead_functions, callee);
        } else array_add(dead_in_comdats, callee);
    }
    return true;
}

// filterDeadComdatFunctions (ModuleUtils.cpp): keep the functions whose comdat has no other live members
filter_dead_comdat_functions :: (dead: *[..] Value_Id) {
    in_list :: (l: [] Value_Id, v: Value_Id) -> bool { for l if it == v return true; return false; }
    comdats: [..] s32; comdats.allocator = temp;
    for f: dead.* { c := glob(f).comdat; if c >= 0 { found := false; for comdats if it == c found = true; if !found array_add(*comdats, c); } }
    dead_comdats: [..] s32; dead_comdats.allocator = temp;
    for c: comdats {
        all_dead := true;
        // Comdat::getUsers: every global object with this comdat
        for g: ir.m_functions if glob(g).comdat == c && !in_list(dead.*, g) { all_dead = false; break; }
        if all_dead for g: ir.m_globals if glob(g).comdat == c { all_dead = false; break; }
        if all_dead for g: ir.m_ifuncs if glob(g).comdat == c { all_dead = false; break; }
        if all_dead array_add(*dead_comdats, c);
    }
    k := 0;
    while k < dead.count {
        c := glob(dead.*[k]).comdat;
        keep := c < 0;
        if !keep for dead_comdats if it == c keep = true;
        if keep k += 1; else array_ordered_remove_by_index(dead, k);
    }
}

// ---------------------------------------------------------------- AlwaysInlinerPass

always_inline_insert_lifetime := true;   // AlwaysInlinerPass(InsertLifetimeIntrinsics) of the running pass
always_inliner_run :: (insert_lifetime := true) -> Preserved {
    always_inline_insert_lifetime = insert_lifetime;
    psi_require();
    changed := false;
    calls: [..] Value_Id; calls.allocator = temp;
    need_flattening: [..] Value_Id; need_flattening.allocator = temp;
    inlined_comdat: [..] Value_Id; inlined_comdat.allocator = temp;
    try_inline :: (cb: Value_Id, callee: Value_Id, new_call_sites: *[..] Value_Id, reason: string) -> bool {
        caller := inst_fn(cb);
        dl := get_metadata(cb, 0);
        block := inst_block(cb);
        decided, r := get_attribute_based_inlining_decision(cb, callee);
        if !decided || !r.ok {
            why := ifx decided then r.reason else "due to incompatible function attributes";
            rem_emit_not_inlined("inline", "NotInlined", dl, block, callee, ", is not inlined into", caller, "': ", why);
            return false;
        }
        ifi: Inline_Function_Info;
        ifi.use_assumption_cache = true;
        ifi.psi = psi_get();   // the AlwaysInliner's MAM.getResult<ProfileSummaryAnalysis>(M) (always_inliner_run)
        aar := aa_results_for(callee);
        res := inline_function(cb, *ifi, true, *aar, always_inline_insert_lifetime, new_call_sites != null);
        if !res.ok {
            rem_emit_not_inlined("inline", "NotInlined", dl, block, callee, "' is not inlined into '", caller, "': ", res.reason);
            return false;
        }
        rem_emit_inlined_into_based_on_cost("inline", dl, block, callee, caller, inline_cost_always(reason));
        printer_note_ir_changed();
        fam_invalidate(caller, PRESERVE_NONE);
        if new_call_sites { new_call_sites.count = 0; for ifi.inlined_call_sites array_add(new_call_sites, it); }
        return true;
    }
    fns: [..] Value_Id; fns.allocator = temp;
    for ir.m_functions array_add(*fns, it);
    for f: fns {
        if vkind(f) == .DEAD continue;
        if fn_has_fn_attr(f, .Flatten) array_add(*need_flattening, f);
        if fn_has_fn_attr(f, .PresplitCoroutine) continue;
        if is_declaration(f) || !is_inline_viable(f).ok continue;
        calls.count = 0;
        u := ir.v_first_use[f];
        while u != NONE {
            usr := ir.u_user[u];
            u = ir.u_next[u];
            if !(vkind(usr) == .INST && is_call_base(usr)) continue;
            if call_called_function(usr) == f && call_has_fn_attr(usr, .AlwaysInline) && !attr_set_has(call_fn_attrs(usr), .NoInline) {
                found := false;
                for calls if it == usr found = true;
                if !found array_add(*calls, usr);
            }
        }
        for cb: calls changed |= try_inline(cb, f, null, "always inline attribute");
        remove_dead_constant_users(f);
        if fn_has_fn_attr(f, .AlwaysInline) && fn_is_def_trivially_dead(f) {
            if glob(f).comdat >= 0 array_add(*inlined_comdat, f);
            else {
                fam_clear(f);
                erase_function(f);
                changed = true;
            }
        }
    }
    for f: need_flattening {
        Item :: struct { cb: Value_Id; hist: s64; }
        worklist: [..] Item; worklist.allocator = temp;
        Hist :: struct { f: Value_Id; parent: s64; }
        history: [..] Hist; history.allocator = temp;
        new_sites: [..] Value_Id; new_sites.allocator = temp;
        for i: fn_insts(f) {
            if !is_call_base(i) continue;
            callee := call_called_function(i);
            if callee == NONE || is_declaration(callee) continue;
            array_add(*worklist, .{i, -1});
        }
        while worklist.count {
            item := pop(*worklist);
            cb := item.cb;
            callee := call_called_function(cb);
            if callee == NONE continue;
            if callee == f {
                rem_emit_not_inlined("inline", "NotInlined", get_metadata(cb, 0), inst_block(cb), callee, "' is not inlined into '", inst_fn(cb),
                                     "': recursive call during flattening", "", has_reason = false);
                continue;
            }
            decided, r := get_attribute_based_inlining_decision(cb, callee);
            if !decided || !r.ok continue;
            if !try_inline(cb, callee, *new_sites, "flatten attribute") continue;
            changed = true;
            if new_sites.count {
                hid := history.count;
                array_add(*history, .{callee, item.hist});
                for ncb: new_sites {
                    nc := call_called_function(ncb);
                    if nc != NONE && !is_declaration(nc) array_add(*worklist, .{ncb, hid});
                }
            }
        }
    }
    if inlined_comdat.count {
        filter_dead_comdat_functions(*inlined_comdat);
        for f: inlined_comdat { fam_clear(f); erase_function(f); changed = true; }
    }
    if !changed return PRESERVE_ALL;
    pa: Preserved;
    pa.all_fn = true;
    return pa;
}
// Function::isDefTriviallyDead
fn_is_def_trivially_dead :: (f: Value_Id) -> bool {
    l := glob(f).linkage;
    if !(l == .LINKONCE_ANY || l == .LINKONCE_ODR) && !gv_has_local_linkage(f) && l != .AVAILABLE_EXTERNALLY return false;
    return fn_use_empty(f);
}

// ---------------------------------------------------------------- InlineOrder.cpp (PriorityInlineOrder) and ModuleInliner.cpp

Inline_Priority_Mode :: enum u8 { SIZE; COST; COST_BENEFIT; ML; }
io_opts: struct {
    mode := Inline_Priority_Mode.SIZE;     // -inline-priority-mode
    top_priority_threshold: s64 = 0;       // -module-inliner-top-priority-threshold
};
// The priority of one call (SizePriority / CostPriority / CostBenefitPriority / MLPriority)
Inline_Priority :: struct { size: u32 = 0xFFFF_FFFF; cost: s64 = INT_MAX32; static_bonus: s64; }
io_priority :: (cb: Value_Id, params: Inline_Params) -> Inline_Priority {
    p: Inline_Priority;
    if io_opts.mode == .SIZE {
        n: u32 = 0;
        for i: fn_insts(call_called_function(cb)) n += 1;   // Function::getInstructionCount
        p.size = n;
        return p;
    }
    // getInlineCostWrapper (no ephemeral-values cache; the ORE when missed remarks of "inline-order" are enabled)
    remark_ore_analysis(inst_fn(cb));
    ic := get_inline_cost(cb, params, false, rem_stderr_missed_enabled("inline-order"));
    if !ic_is_always(ic) && !ic_is_never(ic) { p.cost = ic.cost; p.static_bonus = ic.static_bonus; }
    else p.cost = ifx ic_is_never(ic) then cast(s64) INT_MAX32 else INT_MIN32;
    return p;
}
io_is_more_desirable :: (a: Inline_Priority, b: Inline_Priority) -> bool {
    if io_opts.mode == .SIZE return a.size < b.size;
    if io_opts.mode == .COST_BENEFIT {
        ar := a.cost + a.static_bonus < io_opts.top_priority_threshold;
        br := b.cost + b.static_bonus < io_opts.top_priority_threshold;
        if ar || br {
            if ar != br return ar;
            return a.cost < b.cost;
        }
        // no CostBenefit without a profile
        return a.cost < b.cost;
    }
    return a.cost < b.cost;
}
Inline_Order :: struct {
    heap: [..] Value_Id;
    priorities: Table(Value_Id, Inline_Priority);
    params: Inline_Params;
}
io_less :: (o: *Inline_Order, l: Value_Id, r: Value_Id) -> bool {   // hasLowerPriority(L, R)
    p1 := table_find_pointer(*o.priorities, l);
    p2 := table_find_pointer(*o.priorities, r);
    return io_is_more_desirable(p2.*, p1.*);
}
// libstdc++ __push_heap / __adjust_heap / push_heap / pop_heap / make_heap
io_push_heap_impl :: (o: *Inline_Order, hole_in: s64, top: s64, value: Value_Id) {
    hole := hole_in;
    parent := (hole - 1) / 2;
    while hole > top && io_less(o, o.heap[parent], value) {
        o.heap[hole] = o.heap[parent];
        hole = parent;
        parent = (hole - 1) / 2;
    }
    o.heap[hole] = value;
}
io_adjust_heap :: (o: *Inline_Order, hole_in: s64, len: s64, value: Value_Id) {
    hole := hole_in;
    top := hole;
    second := hole;
    while second < (len - 1) / 2 {
        second = 2 * (second + 1);
        if io_less(o, o.heap[second], o.heap[second - 1]) second -= 1;
        o.heap[hole] = o.heap[second];
        hole = second;
    }
    if (len & 1) == 0 && second == (len - 2) / 2 {
        second = 2 * (second + 1);
        o.heap[hole] = o.heap[second - 1];
        hole = second - 1;
    }
    io_push_heap_impl(o, hole, top, value);
}
io_push_heap :: (o: *Inline_Order) {
    n := o.heap.count;
    io_push_heap_impl(o, n - 1, 0, o.heap[n - 1]);
}
io_pop_heap :: (o: *Inline_Order) {
    n := o.heap.count;
    if n <= 1 return;
    last := n - 1;
    value := o.heap[last];
    o.heap[last] = o.heap[0];
    io_adjust_heap(o, 0, last, value);
}
io_make_heap :: (o: *Inline_Order) {
    len := o.heap.count;
    if len < 2 return;
    parent := (len - 2) / 2;
    while true {
        io_adjust_heap(o, parent, len, o.heap[parent]);
        if parent == 0 return;
        parent -= 1;
    }
}
io_push :: (o: *Inline_Order, cb: Value_Id) {
    array_add(*o.heap, cb);
    table_set(*o.priorities, cb, io_priority(cb, o.params));
    io_push_heap(o);
}
io_pop :: (o: *Inline_Order) -> Value_Id {
    io_pop_heap(o);
    while true {
        cb := o.heap[o.heap.count - 1];
        p := table_find_pointer(*o.priorities, cb);
        old := p.*;
        p.* = io_priority(cb, o.params);
        if !io_is_more_desirable(old, p.*) break;
        io_push_heap(o);
        io_pop_heap(o);
    }
    return pop(*o.heap);
}

// ModuleInlinerPass::run
module_inliner_run :: () -> Preserved {
    inl_set_annotated_pass_name(null);
    params := get_inline_params();
    changed := false;
    order: Inline_Order;
    order.heap.allocator = temp; order.priorities.allocator = temp;
    order.params = params;
    for f: ir.m_functions {
        if is_declaration(f) continue;
        for i: fn_insts(f) {
            if !is_call_base(i) continue;
            callee := call_called_function(i);
            if callee == NONE continue;
            if !is_declaration(callee) io_push(*order, i);
            else if !glob(callee).intrinsic {
                set_inline_remark(i, "unavailable definition");
                if remarks_missed_enabled("module-inline") {
                    remark_ore_analysis(f);   // FAM.getResult<OptimizationRemarkEmitterAnalysis>(F)
                    r := rem_at_inst(.MISSED, "module-inline", "NoDefinition", i);
                    rem_add_callee_caller(*r, "", callee, " will not be inlined into ", f, " because its definition is unavailable");
                    r.verbose = true;
                    rem_emit(*r);
                }
            }
        }
    }
    if order.heap.count == 0 return PRESERVE_ALL;
    dead: [..] Value_Id; dead.allocator = temp;
    while order.heap.count {
        cb := io_pop(*order);
        callee := call_called_function(cb);
        // InlineAdvice: DLoc and Block of the call, taken before inlining
        adv_dl := get_metadata(cb, 0);
        adv_block := inst_block(cb);
        caller := inst_fn(cb);
        ok, ic := default_inline_advice(cb, params);
        if !ok continue;
        ifi: Inline_Function_Info;
        ifi.use_assumption_cache = true;
        ifi.psi = psi_cached_or_null();
        ifi.caller_bfi = get_bfi(inst_fn(cb));
        ifi.callee_bfi = get_bfi(callee);
        aar := aa_results_for(inst_fn(cb));
        r := inline_function(cb, *ifi, true, *aar, true, true);
        if !r.ok {
            // DefaultInlineAdvice::recordUnsuccessfulInliningImpl
            if inl_opts.inline_remark_attribute set_inline_remark(cb, tprint("%; %", r.reason, inline_cost_str(ic)));   // (building the message is costly)
            rem_emit_not_inlined(inl_annotated_pass_name, "NotInlined", adv_dl, adv_block, callee, "' is not inlined into '", caller, "': ", r.reason);
            continue;
        }
        changed = true;
        printer_note_ir_changed();
        // recordInlining / recordInliningWithCalleeDeleted: emitted after the bookkeeping below in LLVM (nothing
        // there prints remarks)
        defer rem_emit_inlined_into_based_on_cost(inl_annotated_pass_name, adv_dl, adv_block, callee, caller, ic);
        for < icb: ifi.inlined_call_sites {
            nc := call_called_function(icb);
            if nc != NONE && !is_declaration(nc) io_push(*order, icb);
        }
        if gv_has_local_linkage(callee) {
            remove_dead_constant_users(callee);
            if fn_use_empty(callee) && !lcg_is_known_lib_function(callee) {
                k := 0;
                while k < order.heap.count {
                    if inst_fn(order.heap[k]) == callee array_ordered_remove_by_index(*order.heap, k);
                    else k += 1;
                }
                io_make_heap(*order);
                fn_drop_all_references(callee);
                array_add(*dead, callee);
            }
        }
    }
    for dead { fam_clear(it); erase_function(it); }
    if !changed return PRESERVE_ALL;
    return PRESERVE_NONE;
}

// ModuleInlinerWrapperPass (`inliner-wrapper`: MandatoryFirst, no devirt repetition): cgscc(inline<only-mandatory>,
// inline) with the InlineAdvisorAnalysis's DefaultInlineAdvisor (the same advice as the passes' own)
// ModuleInlinerWrapperPass(getInlineParams(), MandatoryFirst) (inliner-wrapper / inliner-wrapper-no-mandatory-first)
inliner_wrapper_run :: (mandatory_first := true) {
    cgscc_replay_ensure_loaded();   // InlineAdvisorAnalysis::Result::tryCreate
    inl_in_wrapper = true;
    defer inl_in_wrapper = false;
    ad := new_node(.CGSCC_ADAPTOR, null, "cgscc");
    pm := new_node(.CGSCC_PM, null, "cgscc");
    p := lookup_pass("inline");
    m := new_node(.INLINE, p, "inline<only-mandatory>");
    i := new_node(.INLINE, p, "inline");
    alast: s32 = -1; plast: s32 = -1;
    if mandatory_first link_child(pm, *plast, m);
    link_child(pm, *plast, i);
    link_child(ad, *alast, pm);
    mam_invalidate(run_cgscc_adaptor(ad));
}
