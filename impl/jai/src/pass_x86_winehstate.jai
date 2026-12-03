// x86-winehstate: a port of llvm/lib/Target/X86/X86WinEHState.cpp (X86WinEHStatePass::run, WinEHStateFnPassImpl:
// runOnFunction, emitExceptionRegistrationRecord, generateLSDAInEAXThunk, link/unlinkExceptionRegistration,
// rewriteSetJmpCall, getBaseStateForBB, getStateForCall, getPredState, getSuccState, isStateStoreNeeded,
// addStateStores, insertStateNumberStore, updateEspForInAllocas) and the EH state numbering it uses from
// llvm/lib/CodeGen/WinEHPrepare.cpp (calculateWinCXXEHStateNumbers, calculateSEHStateNumbers,
// calculateCXXStateNumbers, calculateSEHStateNumbers (recursive), calculateStateNumbersForInvokes,
// getEHPadFromPredecessor, getCleanupRetUnwindDest, isTopLevelPadForMSVC). Only the maps this pass reads are kept
// (EHPadStateMap, FuncletBaseStateMap, InvokeStateMap) plus the unwind-map sizes that number the states; the
// asynchronous-EH block states ("eh-asynch") feed only the MachineFunction, so they are not computed.

WEHS_OVERDEFINED :: -2147483648;   // INT_MIN

CC_X86_STDCALL :: 64;

Wehs_State :: struct {
    // per module
    link_ty: Type_Id = NONE;
    cxx_ty: Type_Id = NONE;
    seh_ty: Type_Id = NONE;
    setjmp3: Value_Id = NONE;
    cxx_longjmp_unwind: Value_Id = NONE;
    seh_longjmp_unwind: Value_Id = NONE;
    cookie: Value_Id = NONE;
    // per function
    personality: Eh_Personality;
    personality_fn: Value_Id = NONE;
    use_stack_guard: bool;
    parent_base_state: s32;
    reg_node: Value_Id = NONE;
    reg_node_ty: Type_Id = NONE;
    eh_guard_node: Value_Id = NONE;
    state_field_index: u64;
    link: Value_Id = NONE;
}
wehs: Wehs_State;

// WinEHFuncInfo (the parts used here)
Win_Eh_Info :: struct {
    ehpad_state: Table(Value_Id, s32);
    funclet_base_state: Table(Value_Id, s32);
    invoke_state: Table(Value_Id, s32);
    num_states: s32;   // CxxUnwindMap.size() / SEHUnwindMap.size()
}

wehs_named_struct :: (name: string, fields: [] Type_Id) -> Type_Id {
    // StructType::create(Fields, Name): a name that is taken would get a numeric suffix
    for ir.types if it.kind == .STRUCT && it.name == name fatal("x86-winehstate: the module already has a type named %%; renaming is not supported yet", "%", name);
    t := type_named_struct(name);
    set_struct_body(t, fields, false);
    return t;
}
wehs_link_ty :: () -> Type_Id {
    if wehs.link_ty == NONE wehs.link_ty = wehs_named_struct("EHRegistrationNode", .[ir.t_ptr, ir.t_ptr]);
    return wehs.link_ty;
}
wehs_cxx_ty :: () -> Type_Id {
    if wehs.cxx_ty == NONE {
        l := wehs_link_ty();
        wehs.cxx_ty = wehs_named_struct("CXXExceptionRegistration", .[ir.t_ptr, l, ir.t_i32]);
    }
    return wehs.cxx_ty;
}
wehs_seh_ty :: () -> Type_Id {
    if wehs.seh_ty == NONE {
        l := wehs_link_ty();
        wehs.seh_ty = wehs_named_struct("SEHExceptionRegistration", .[ir.t_ptr, ir.t_ptr, l, ir.t_i32, ir.t_i32]);
    }
    return wehs.seh_ty;
}

// X86WinEHStatePass::run
x86_winehstate_run :: () -> Preserved {
    wehs = .{};
    changed := false;
    i := 0;
    while i < ir.m_functions.count {   // functions created on the way (the thunks) are visited too, like LLVM
        f := ir.m_functions[i];
        i += 1;
        if wehs_run_on_function(f) changed = true;
    }
    wehs = .{};
    if !changed return PRESERVE_ALL;
    return preserved_cfg();
}

wehs_run_on_function :: (f: Value_Id) -> bool {
    if glob(f).linkage == .AVAILABLE_EXTERNALLY return false;
    if !glob(f).has_personality return false;
    p := strip_pointer_casts(fn_personality(f));
    if vkind(p) != .FUNCTION return false;
    wehs.personality_fn = p;
    wehs.personality = classify_eh_personality(p);
    if !is_funclet_eh_personality(wehs.personality) return false;
    has_pads := false;
    for b: fn_blocks(f) if block_is_eh_pad(b) { has_pads = true; break; }
    if !has_pads return false;
    if wehs.personality != .MSVC_CXX && wehs.personality != .MSVC_X86SEH
        fatal("x86-winehstate: unexpected personality function (LLVM: unreachable)");
    wehs.setjmp3 = module_get_or_insert_function("_setjmp3", type_func(ir.t_i32, .[ir.t_ptr, ir.t_i32], true));
    wehs_emit_exception_registration_record(f);
    info: Win_Eh_Info;
    info.ehpad_state.allocator = temp; info.funclet_base_state.allocator = temp; info.invoke_state.allocator = temp;
    wehs_add_state_stores(f, *info);
    wehs_update_esp_for_in_allocas(f);
    wehs.personality_fn = NONE; wehs.personality = .UNKNOWN; wehs.use_stack_guard = false;
    wehs.reg_node_ty = NONE; wehs.reg_node = NONE; wehs.eh_guard_node = NONE;
    return true;
}

wehs_stacksave :: (b: *Irb) -> Value_Id {
    return irb_intrinsic(b, "llvm.stacksave", .[type_ptr(dl.alloca_as)], .[]);
}
wehs_fs_zero :: () -> Value_Id { return const_null_value(type_ptr(X86AS_FS)); }

// emitExceptionRegistrationRecord
wehs_emit_exception_registration_record :: (f: Value_Id) {
    entry := fn_entry(f);
    first := block_first(entry);
    b: Irb; irb_set_at(*b, entry, first, true);
    if wehs.personality == .MSVC_CXX {
        wehs.reg_node_ty = wehs_cxx_ty();
        wehs.reg_node = irb_alloca(*b, wehs.reg_node_ty, NONE);
        sp := wehs_stacksave(*b);
        irb_store(*b, sp, irb_struct_gep(*b, wehs.reg_node_ty, wehs.reg_node, 0), dl_abi_align(ir.t_ptr));
        wehs.state_field_index = 2;
        wehs.parent_base_state = -1;
        wehs_insert_state_number_store(b.pt, wehs.parent_base_state);
        tramp := wehs_generate_lsda_in_eax_thunk(f);
        wehs.link = irb_struct_gep(*b, wehs.reg_node_ty, wehs.reg_node, 1);
        wehs_link_exception_registration(*b, tramp);
        wehs.cxx_longjmp_unwind = module_get_or_insert_function("__CxxLongjmpUnwind", type_func(ir.t_void, .[ir.t_ptr], false));
        c := strip_pointer_casts(wehs.cxx_longjmp_unwind);
        glob(c).cc = CC_X86_STDCALL;
    } else {
        wehs.use_stack_guard = vname(wehs.personality_fn) == "_except_handler4";
        wehs.reg_node_ty = wehs_seh_ty();
        wehs.reg_node = irb_alloca(*b, wehs.reg_node_ty, NONE);
        if wehs.use_stack_guard wehs.eh_guard_node = irb_alloca(*b, ir.t_i32, NONE);
        sp := wehs_stacksave(*b);
        irb_store(*b, sp, irb_struct_gep(*b, wehs.reg_node_ty, wehs.reg_node, 0), dl_abi_align(ir.t_ptr));
        wehs.state_field_index = 4;
        wehs.parent_base_state = ifx wehs.use_stack_guard then cast(s32) -2 else -1;
        wehs_insert_state_number_store(b.pt, wehs.parent_base_state);
        lsda := wehs_emit_lsda(*b, f);
        lsda = irb_cast(*b, .PTRTOINT, lsda, ir.t_i32);
        if wehs.use_stack_guard {
            wehs.cookie = module_get_or_insert_global("__security_cookie", ir.t_i32);
            v := irb_load(*b, ir.t_i32, wehs.cookie, dl_abi_align(ir.t_i32), name = "cookie");
            lsda = irb_binop(*b, .XOR, lsda, v);
        }
        irb_store(*b, lsda, irb_struct_gep(*b, wehs.reg_node_ty, wehs.reg_node, 3), dl_abi_align(ir.t_i32));
        if wehs.use_stack_guard {
            v := irb_load(*b, ir.t_i32, wehs.cookie, dl_abi_align(ir.t_i32));
            fa := irb_intrinsic(*b, "llvm.frameaddress", .[type_ptr(dl.alloca_as)], .[const_int(ir.t_i32, 0)]);
            set_name(fa, "frameaddr");
            fa32 := irb_cast(*b, .PTRTOINT, fa, ir.t_i32);
            fa32 = irb_binop(*b, .XOR, fa32, v);
            irb_store(*b, fa32, wehs.eh_guard_node, dl_abi_align(ir.t_i32));
        }
        wehs.link = irb_struct_gep(*b, wehs.reg_node_ty, wehs.reg_node, 2);
        wehs_link_exception_registration(*b, wehs.personality_fn);
        wehs.seh_longjmp_unwind = module_get_or_insert_function(ifx wehs.use_stack_guard then "_seh_longjmp_unwind4" else "_seh_longjmp_unwind",
                                                                type_func(ir.t_void, .[ir.t_ptr], false));
        c := strip_pointer_casts(wehs.seh_longjmp_unwind);
        glob(c).cc = CC_X86_STDCALL;
    }
    // an unlink before every return (before a musttail call that precedes it)
    for bb: fn_blocks(f) {
        t := block_terminator(bb);
        if t == NONE || inst_op(t) != .RET continue;
        mt := block_terminating_must_tail_call(bb);
        if mt != NONE t = mt;
        ub: Irb; irb_set_before(*ub, t);
        wehs_unlink_exception_registration(*ub);
    }
}

wehs_emit_lsda :: (b: *Irb, f: Value_Id) -> Value_Id {
    return irb_intrinsic(b, "llvm.x86.seh.lsda", .[], .[f]);
}

// generateLSDAInEAXThunk
wehs_generate_lsda_in_eax_thunk :: (parent: Value_Id) -> Value_Id {
    p := ir.t_ptr;
    tramp_ty := type_func(ir.t_i32, .[p, p, p, p], false);
    target_ty := type_func(ir.t_i32, .[p, p, p, p, p], false);
    n := vname(parent);
    if n.count && n[0] == 1 n = slice(n, 1, n.count - 1);   // GlobalValue::dropLLVMManglingEscape
    t := new_function(tramp_ty, "", dl.program_as);
    gv_set_linkage(t, .INTERNAL);
    array_add(*ir.m_functions, t);
    set_name(t, tconcat("__ehhandler$", n));
    glob(t).comdat = glob(parent).comdat;   // setComdat(F->getComdat()) when it has one
    entry := create_block(t, "entry");
    b: Irb; irb_set_end(*b, entry);
    lsda := wehs_emit_lsda(*b, parent);
    args: [5] Value_Id;
    args[0] = lsda;
    for k: 0..3 args[k + 1] = fn_arg(t, cast(u32) k);
    call := irb_call_ft(*b, target_ty, wehs.personality_fn, args);
    call_set_tail_kind(call, TCK_TAIL);
    call_add_param_attr_kind(call, 0, .InReg);
    ret := new_inst(.RET, ir.t_void, 1);
    set_op(ret, 0, call);
    irb_insert(*b, ret);
    return t;
}

// linkExceptionRegistration
wehs_link_exception_registration :: (b: *Irb, handler: Value_Id) {
    fn_add_fn_attr(handler, attr_str("safeseh", ""));
    lt := wehs_link_ty();
    irb_store(b, handler, irb_struct_gep(b, lt, wehs.link, 1), dl_abi_align(ir.t_ptr));
    fs := wehs_fs_zero();
    next := irb_load(b, ir.t_ptr, fs, dl_abi_align(ir.t_ptr));
    irb_store(b, next, irb_struct_gep(b, lt, wehs.link, 0), dl_abi_align(ir.t_ptr));
    irb_store(b, wehs.link, fs, dl_abi_align(ir.t_ptr));
}
// unlinkExceptionRegistration
wehs_unlink_exception_registration :: (b: *Irb) {
    if is_inst(wehs.link) && inst_op(wehs.link) == .GEP {
        g := ic_clone_inst(wehs.link);
        irb_insert(b, g);
        wehs.link = g;
    }
    lt := wehs_link_ty();
    next := irb_load(b, ir.t_ptr, irb_struct_gep(b, lt, wehs.link, 0), dl_abi_align(ir.t_ptr));
    irb_store(b, next, wehs_fs_zero(), dl_abi_align(ir.t_ptr));
}

// insertStateNumberStore
wehs_insert_state_number_store :: (ip: Value_Id, state: s32) {
    b: Irb; irb_set_before(*b, ip);
    field := irb_struct_gep(*b, wehs.reg_node_ty, wehs.reg_node, wehs.state_field_index);
    irb_store(*b, const_int(ir.t_i32, cast,no_check(u64) cast(s64) state), field, dl_abi_align(ir.t_i32));
}

// CreateCall(FTy, Callee, Args)
irb_call_ft :: (b: *Irb, fty: Type_Id, callee: Value_Id, args: [] Value_Id, name: string = "") -> Value_Id {
    i := new_inst(.CALL, func_ret(fty), cast(u32)(args.count + 1));
    inst(i).ty2 = fty;
    for args set_op(i, cast(u32) it_index, it);
    set_op(i, cast(u32) args.count, callee);
    return irb_insert(b, i, name);
}

// ---------------------------------------------------------------- state numbering (WinEHPrepare.cpp)

wehs_first_non_phi :: (bb: Value_Id) -> Value_Id {
    i := block_first(bb);
    while i != NONE && inst_op(i) == .PHI i = inst_next(i);
    return i;
}
// getCleanupRetUnwindDest
wehs_cleanupret_unwind_dest :: (cp: Value_Id) -> Value_Id {
    u := ir.v_first_use[cp];
    while u != NONE {
        usr := ir.u_user[u];
        if is_inst(usr) && inst_op(usr) == .CLEANUPRET return cleanupret_unwind_dest(usr);
        u = ir.u_next[u];
    }
    return NONE;
}
// getEHPadFromPredecessor
wehs_eh_pad_from_predecessor :: (bb: Value_Id, parent_pad: Value_Id) -> Value_Id {
    ti := block_terminator(bb);
    o := inst_op(ti);
    if o == .INVOKE return NONE;
    if o == .CATCHSWITCH {
        if op(ti, 0) != parent_pad return NONE;
        return bb;
    }
    if o != .CLEANUPRET fatal("x86-winehstate: unexpected EH predecessor (LLVM: cast<CleanupReturnInst> fails)");
    cp := op(ti, 0);
    if funclet_parent_pad(cp) != parent_pad return NONE;
    return inst_block(cp);
}
funclet_parent_pad :: (pad: Value_Id) -> Value_Id {
    // FuncletPadInst::getParentPad (CleanupPadInst / CatchPadInst: the last operand); CatchSwitchInst: operand 0
    if inst_op(pad) == .CATCHSWITCH return op(pad, 0);
    return op(pad, nops(pad) - 1);
}
wehs_preds :: (bb: Value_Id) -> [..] Value_Id {
    out: [..] Value_Id; out.allocator = temp;
    block_predecessors(bb, *out);
    return out;
}
// calculateCXXStateNumbers
wehs_calc_cxx :: (info: *Win_Eh_Info, first_non_phi: Value_Id, parent_state: s32) {
    bb := inst_block(first_non_phi);
    if inst_op(first_non_phi) == .CATCHSWITCH {
        cs := first_non_phi;
        handlers: [..] Value_Id; handlers.allocator = temp;
        for h: catchswitch_handlers(cs) array_add(*handlers, wehs_first_non_phi(h));
        try_low := info.num_states; info.num_states += 1;   // addUnwindMapEntry
        table_set(*info.ehpad_state, cs, try_low);
        for p: wehs_preds(bb) {
            pb := wehs_eh_pad_from_predecessor(p, funclet_parent_pad(cs));
            if pb != NONE wehs_calc_cxx(info, wehs_first_non_phi(pb), try_low);
        }
        catch_low := info.num_states; info.num_states += 1;
        for cp: handlers {
            table_set(*info.funclet_base_state, cp, catch_low);
            table_set(*info.ehpad_state, cp, catch_low);
            u := ir.v_first_use[cp];
            while u != NONE {
                usr := ir.u_user[u];
                if inst_op(usr) == .CATCHSWITCH {
                    ud := catchswitch_unwind_dest(usr);
                    if ud == NONE || ud == catchswitch_unwind_dest(cs) wehs_calc_cxx(info, usr, catch_low);
                }
                if inst_op(usr) == .CLEANUPPAD {
                    ud := wehs_cleanupret_unwind_dest(usr);
                    if ud == NONE || ud == catchswitch_unwind_dest(cs) wehs_calc_cxx(info, usr, catch_low);
                }
                u = ir.u_next[u];
            }
        }
    } else {
        cp := first_non_phi;
        if table_contains(*info.ehpad_state, cp) return;
        cleanup_state := info.num_states; info.num_states += 1;
        table_set(*info.ehpad_state, cp, cleanup_state);
        for p: wehs_preds(bb) {
            pb := wehs_eh_pad_from_predecessor(p, funclet_parent_pad(cp));
            if pb != NONE wehs_calc_cxx(info, wehs_first_non_phi(pb), cleanup_state);
        }
        u := ir.v_first_use[cp];
        while u != NONE {
            if is_eh_pad(ir.u_user[u]) fatal("Cleanup funclets for the MSVC++ personality cannot contain exceptional actions");
            u = ir.u_next[u];
        }
    }
}
// calculateSEHStateNumbers (recursive)
wehs_calc_seh :: (info: *Win_Eh_Info, first_non_phi: Value_Id, parent_state: s32) {
    bb := inst_block(first_non_phi);
    if inst_op(first_non_phi) == .CATCHSWITCH {
        cs := first_non_phi;
        hs := catchswitch_handlers(cs);
        // assert(getNumHandlers() == 1) is compiled out in the oracle: the first handler is used
        if hs.count == 0 fatal("x86-winehstate: a catchswitch without handlers");
        cp := wehs_first_non_phi(hs[0]);
        try_state := info.num_states; info.num_states += 1;   // addSEHExcept
        table_set(*info.ehpad_state, cs, try_state);
        table_set(*info.ehpad_state, cp, try_state);
        for p: wehs_preds(bb) {
            pb := wehs_eh_pad_from_predecessor(p, funclet_parent_pad(cs));
            if pb != NONE wehs_calc_seh(info, wehs_first_non_phi(pb), try_state);
        }
        u := ir.v_first_use[cp];
        while u != NONE {
            usr := ir.u_user[u];
            if inst_op(usr) == .CATCHSWITCH {
                ud := catchswitch_unwind_dest(usr);
                if ud == NONE || ud == catchswitch_unwind_dest(cs) wehs_calc_seh(info, usr, parent_state);
            }
            if inst_op(usr) == .CLEANUPPAD {
                ud := wehs_cleanupret_unwind_dest(usr);
                if ud == NONE || ud == catchswitch_unwind_dest(cs) wehs_calc_seh(info, usr, parent_state);
            }
            u = ir.u_next[u];
        }
    } else {
        cp := first_non_phi;
        if table_contains(*info.ehpad_state, cp) return;
        cleanup_state := info.num_states; info.num_states += 1;   // addSEHFinally
        table_set(*info.ehpad_state, cp, cleanup_state);
        for p: wehs_preds(bb) {
            pb := wehs_eh_pad_from_predecessor(p, funclet_parent_pad(cp));
            if pb != NONE wehs_calc_seh(info, wehs_first_non_phi(pb), cleanup_state);
        }
        u := ir.v_first_use[cp];
        while u != NONE {
            if is_eh_pad(ir.u_user[u]) fatal("Cleanup funclets for the SEH personality cannot contain exceptional actions");
            u = ir.u_next[u];
        }
    }
}
// isTopLevelPadForMSVC
wehs_is_top_level_pad :: (pad: Value_Id) -> bool {
    o := inst_op(pad);
    if o == .CATCHSWITCH return vkind(op(pad, 0)) == .C_TOKEN_NONE && catchswitch_unwind_dest(pad) == NONE;
    if o == .CLEANUPPAD return vkind(funclet_parent_pad(pad)) == .C_TOKEN_NONE && wehs_cleanupret_unwind_dest(pad) == NONE;
    if o == .CATCHPAD return false;
    fatal("x86-winehstate: unexpected EH pad (LLVM: unreachable)");
    return false;
}
// calculateStateNumbersForInvokes
wehs_state_numbers_for_invokes :: (f: Value_Id, info: *Win_Eh_Info, colors: *Table(Value_Id, [..] Value_Id)) {
    for bb: fn_blocks(f) {
        ii := block_terminator(bb);
        if ii == NONE || inst_op(ii) != .INVOKE continue;
        _, cv := table_find(colors, bb);
        // assert(BBColors.size() == 1) is compiled out in the oracle: BBColors.front()
        if cv.count == 0 fatal("x86-winehstate: a block without funclet colors (LLVM: front() of an empty vector)");
        fe := cv[0];
        pad := wehs_first_non_phi(fe);
        unwind: Value_Id = NONE;
        is_pad := pad != NONE && (inst_op(pad) == .CATCHPAD || inst_op(pad) == .CLEANUPPAD);
        if !is_pad unwind = NONE;
        else if inst_op(pad) == .CATCHPAD unwind = catchswitch_unwind_dest(op(pad, nops(pad) - 1));
        else unwind = wehs_cleanupret_unwind_dest(pad);
        inv_unwind := invoke_unwind_dest(ii);
        base_state: s32 = -1;
        if unwind == inv_unwind {
            found, s := table_find(*info.funclet_base_state, ifx is_pad then pad else NONE);
            if found base_state = s;
        }
        if base_state != -1 table_set(*info.invoke_state, ii, base_state);
        else {
            found, s := table_find(*info.ehpad_state, wehs_first_non_phi(inv_unwind));
            // assert(EHPadStateMap.count(PadInst)) is compiled out: operator[] inserts 0
            if !found table_set(*info.ehpad_state, wehs_first_non_phi(inv_unwind), 0);
            table_set(*info.invoke_state, ii, s);
        }
    }
}
wehs_calculate_state_numbers :: (f: Value_Id, info: *Win_Eh_Info, colors: *Table(Value_Id, [..] Value_Id)) {
    for bb: fn_blocks(f) {
        if !block_is_eh_pad(bb) continue;
        fnp := wehs_first_non_phi(bb);
        if !wehs_is_top_level_pad(fnp) continue;
        if is_asynchronous_eh_personality(wehs.personality) wehs_calc_seh(info, fnp, -1);
        else wehs_calc_cxx(info, fnp, -1);
    }
    wehs_state_numbers_for_invokes(f, info, colors);
}

// ---------------------------------------------------------------- the state stores

wehs_is_intrinsic :: (c: Value_Id, name: string) -> bool {
    cf := call_called_function(c);
    return cf != NONE && glob(cf).intrinsic && vname(cf) == name;
}
// getBaseStateForBB
wehs_base_state_for_bb :: (colors: *Table(Value_Id, [..] Value_Id), info: *Win_Eh_Info, bb: Value_Id) -> s32 {
    base := wehs.parent_base_state;
    _, cv := table_find(colors, bb);
    // assert(BBColors.size() == 1) is compiled out in the oracle: BBColors.front()
    if cv.count == 0 fatal("x86-winehstate: a block without funclet colors (LLVM: front() of an empty vector)");
    pad := wehs_first_non_phi(cv[0]);
    if pad != NONE && (inst_op(pad) == .CATCHPAD || inst_op(pad) == .CLEANUPPAD) {
        found, s := table_find(*info.funclet_base_state, pad);
        if found base = s;
    }
    return base;
}
// getStateForCall
wehs_state_for_call :: (colors: *Table(Value_Id, [..] Value_Id), info: *Win_Eh_Info, c: Value_Id) -> s32 {
    if inst_op(c) == .INVOKE {
        if wehs_is_intrinsic(c, "llvm.seh.scope.end") return wehs_base_state_for_bb(colors, info, invoke_normal_dest(c));
        found, s := table_find(*info.invoke_state, c);
        // assert(InvokeStateMap.count(II)) is compiled out: operator[] inserts 0
        if !found { table_set(*info.invoke_state, c, 0); return 0; }
        return s;
    }
    return wehs_base_state_for_bb(colors, info, inst_block(c));
}
// getPredState
wehs_pred_state :: (final: *Table(Value_Id, s32), f: Value_Id, bb: Value_Id) -> s32 {
    if fn_entry(f) == bb return wehs.parent_base_state;
    if block_is_eh_pad(bb) return WEHS_OVERDEFINED;
    common: s32 = WEHS_OVERDEFINED;
    for p: wehs_preds(bb) {
        found, ps := table_find(final, p);
        if !found return WEHS_OVERDEFINED;
        if inst_op(block_terminator(p)) == .CATCHRET return WEHS_OVERDEFINED;
        if common == WEHS_OVERDEFINED common = ps;
        if common != ps return WEHS_OVERDEFINED;
    }
    return common;
}
// getSuccState
wehs_succ_state :: (initial: *Table(Value_Id, s32), bb: Value_Id) -> s32 {
    if inst_op(block_terminator(bb)) == .CATCHRET return WEHS_OVERDEFINED;
    common: s32 = WEHS_OVERDEFINED;
    succs: [..] Value_Id; succs.allocator = temp;
    block_successors(bb, *succs);
    for s: succs {
        found, ss := table_find(initial, s);
        if !found return WEHS_OVERDEFINED;
        if block_is_eh_pad(s) return WEHS_OVERDEFINED;
        if common == WEHS_OVERDEFINED common = ss;
        if common != ss return WEHS_OVERDEFINED;
    }
    return common;
}
// isStateStoreNeeded
wehs_is_state_store_needed :: (c: Value_Id) -> bool {
    if wehs_is_intrinsic(c, "llvm.seh.scope.begin") || wehs_is_intrinsic(c, "llvm.seh.scope.end") return true;
    if is_asynchronous_eh_personality(wehs.personality) return !call_does_not_access_memory(c);
    return !call_does_not_throw(c);
}
wehs_is_call_base :: (i: Value_Id) -> bool { o := inst_op(i); return o == .CALL || o == .INVOKE || o == .CALLBR; }

// addStateStores
wehs_add_state_stores :: (f: Value_Id, info: *Win_Eh_Info) {
    {
        b: Irb; irb_set_before(*b, inst_next(wehs.reg_node));
        irb_intrinsic(*b, "llvm.x86.seh.ehregnode", .[], .[wehs.reg_node]);
    }
    if wehs.eh_guard_node != NONE {
        b: Irb; irb_set_before(*b, inst_next(wehs.eh_guard_node));
        irb_intrinsic(*b, "llvm.x86.seh.ehguard", .[], .[wehs.eh_guard_node]);
    }
    colors: Table(Value_Id, [..] Value_Id); colors.allocator = temp;
    color_eh_funclets(f, *colors);
    wehs_calculate_state_numbers(f, info, *colors);
    rpot: [..] Value_Id; rpot.allocator = temp;
    {
        po: [..] Value_Id; po.allocator = temp;
        cfg_post_order(fn_entry(f), *po);
        k := po.count - 1;
        while k >= 0 { array_add(*rpot, po[k]); k -= 1; }
    }
    initial: Table(Value_Id, s32); initial.allocator = temp;
    final: Table(Value_Id, s32); final.allocator = temp;
    work: [..] Value_Id; work.allocator = temp;   // std::deque
    for bb: rpot {
        is: s32 = WEHS_OVERDEFINED;
        fs: s32;
        if fn_entry(f) == bb { is = wehs.parent_base_state; fs = is; }
        for i: block_insts(bb) {
            if !wehs_is_call_base(i) || !wehs_is_state_store_needed(i) continue;
            s := wehs_state_for_call(*colors, info, i);
            if is == WEHS_OVERDEFINED is = s;
            fs = s;
        }
        if is == WEHS_OVERDEFINED { array_add(*work, bb); continue; }
        if !table_contains(*initial, bb) table_set(*initial, bb, is);
        if !table_contains(*final, bb) table_set(*final, bb, fs);
    }
    head := 0;
    while head < work.count {
        bb := work[head]; head += 1;
        if table_contains(*initial, bb) continue;
        ps := wehs_pred_state(*final, f, bb);
        if ps == WEHS_OVERDEFINED continue;
        table_set(*initial, bb, ps);
        if !table_contains(*final, bb) table_set(*final, bb, ps);
        succs: [..] Value_Id; succs.allocator = temp;
        block_successors(bb, *succs);
        for succs array_add(*work, it);
    }
    for bb: rpot {
        ss := wehs_succ_state(*initial, bb);
        if ss == WEHS_OVERDEFINED continue;
        if !table_contains(*final, bb) table_set(*final, bb, ss);   // DenseMap::insert keeps an existing entry
    }
    for bb: rpot {
        _, cv := table_find(*colors, bb);
        fe_pad := wehs_first_non_phi(cv[0]);
        if fe_pad != NONE && inst_op(fe_pad) == .CLEANUPPAD continue;
        prev := wehs_pred_state(*final, f, bb);
        i := block_first(bb);
        while i != NONE {
            nx := inst_next(i);
            if wehs_is_call_base(i) && wehs_is_state_store_needed(i) {
                s := wehs_state_for_call(*colors, info, i);
                if s != prev wehs_insert_state_number_store(i, s);
                prev = s;
            }
            i = nx;
        }
        found, es := table_find(*final, bb);
        if found && es != prev wehs_insert_state_number_store(block_terminator(bb), es);
    }
    setjmp_calls: [..] Value_Id; setjmp_calls.allocator = temp;
    sj := strip_pointer_casts(wehs.setjmp3);
    for bb: rpot for i: block_insts(bb) {
        if !wehs_is_call_base(i) continue;
        if strip_pointer_casts(call_callee(i)) != sj continue;
        array_add(*setjmp_calls, i);
    }
    for c: setjmp_calls {
        _, cv := table_find(*colors, inst_block(c));
        fe_pad := wehs_first_non_phi(cv[0]);
        in_cleanup := fe_pad != NONE && inst_op(fe_pad) == .CLEANUPPAD;
        b: Irb; irb_set_before(*b, c);
        state: Value_Id;
        if in_cleanup {
            field := irb_struct_gep(*b, wehs.reg_node_ty, wehs.reg_node, wehs.state_field_index);
            state = irb_load(*b, ir.t_i32, field, dl_abi_align(ir.t_i32));
        } else {
            state = const_int(ir.t_i32, cast,no_check(u64) cast(s64) wehs_state_for_call(*colors, info, c));
        }
        wehs_rewrite_setjmp_call(*b, f, c, state);
    }
}

// rewriteSetJmpCall
wehs_rewrite_setjmp_call :: (b: *Irb, f: Value_Id, c: Value_Id, state: Value_Id) {
    if call_num_args(c) != 2 return;
    opt_args: [..] Value_Id; opt_args.allocator = temp;
    if wehs.personality == .MSVC_CXX {
        array_add(*opt_args, wehs.cxx_longjmp_unwind);
        array_add(*opt_args, state);
        array_add(*opt_args, wehs_emit_lsda(b, f));
    } else {
        array_add(*opt_args, wehs.seh_longjmp_unwind);
        array_add(*opt_args, state);
        if wehs.use_stack_guard array_add(*opt_args, wehs.cookie);
    }
    args: [..] Value_Id; args.allocator = temp;
    array_add(*args, call_arg(c, 0));   // CreateBitCast to ptr: already a ptr
    if vtype(call_arg(c, 0)) != ir.t_ptr fatal("x86-winehstate: a _setjmp3 buffer that is not a ptr");
    array_add(*args, const_int(ir.t_i32, cast(u64) opt_args.count));
    for opt_args array_add(*args, it);
    // CreateCall / CreateInvoke(SetJmp3, ..., Args, OpBundles) at the builder's position (in front of the call)
    sjt := glob(strip_pointer_casts(wehs.setjmp3)).value_type;
    if vkind(wehs.setjmp3) != .FUNCTION fatal("x86-winehstate: _setjmp3 exists with another type; not supported yet");
    nc := ipo_create_call_like(c, sjt, wehs.setjmp3, args, c);
    if inst_op(c) == .CALL call_set_tail_kind(nc, call_tail_kind(c));
    inst(nc).cc = inst(c).cc;
    inst(nc).attrs = inst(c).attrs;
    set_metadata(nc, 0, get_metadata(c, 0));
    take_name(nc, c);
    rauw_with_metadata(c, nc);
    erase_inst_with_metadata(c);
}

// updateEspForInAllocas
wehs_update_esp_for_in_allocas :: (f: Value_Id) {
    for bb: fn_blocks(f) {
        i := block_first(bb);
        while i != NONE {
            if inst_op(i) == .ALLOCA && !is_static_alloca(i) {
                b: Irb; irb_set_before(*b, inst_next(i));
                sp := wehs_stacksave(*b);
                irb_store(*b, sp, irb_struct_gep(*b, wehs.reg_node_ty, wehs.reg_node, 0), dl_abi_align(ir.t_ptr));
            }
            if inst_op(i) == .CALL && call_iid(i) != NOT_INTRINSIC && iid_name(call_iid(i)) == "llvm.stackrestore" {
                b: Irb; irb_set_before(*b, inst_next(i));
                sp := wehs_stacksave(*b);
                irb_store(*b, sp, irb_struct_gep(*b, wehs.reg_node_ty, wehs.reg_node, 0), dl_abi_align(ir.t_ptr));
            }
            i = inst_next(i);
        }
    }
}
