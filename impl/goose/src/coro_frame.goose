// Building the coroutine frame. Ports llvm/lib/Transforms/Coroutines/CoroFrame.cpp (normalizeCoroutine with
// splitAround, cleanupSinglePredPHIs, rewritePHIs / rewritePHIsForCleanupPad, the swifterror elimination,
// sinkLifetimeStartMarkers, lowerLocalAllocas, FrameTypeBuilder + buildFrameLayout, insertSpills,
// coro::salvageDebugInfo, BaseABI::buildCoroutineFrame), with ehAwareSplitEdge / setUnwindEdgeTo /
// updatePhiNodes / SplitEdge / splitBlockBefore from llvm/lib/Transforms/Utils/BasicBlockUtils.cpp and
// performOptimizedStructLayout from llvm/lib/Support/OptimizedStructLayout.cpp.
// The frame debug info (buildFrameDebugInfo) is coro_frame_dbg.goose.
import std;
import ir;
import irutil;
import instinfo;
import calls;
import gen_iids;
import gen_attrs;
import dinfo;
import datalayout;
import domtree;
import sroa;
import cfgutil;
import mem2reg;
import breakcrit;
import profdata;
import loopsimplify;
import build_libcalls;
import coro_base;
import coro_shape;
import coro_sci;
import coro_clone;

fn cor_take_name(dst: i32, src: i32) {
    if vals[src].name < 0 { return; }
    var nm: u8[>..] = [];
    nm.append(val_name(src));
    set_name(src, "");
    set_name(dst, nm);
}

// ---------------------------------------------------------------------------------------------
// Block splitting helpers

// splitBlockIfNotFirst(I, Name)
fn cf_split_block_if_not_first(i: i32, name: const u8[:]) -> i32 {
    let bb = inst_parent(i);
    if block_first(bb) == i && single_pred(bb) >= 0 {
        set_name(bb, name);
        return bb;
    }
    return split_block(bb, i, name);
}
// splitAround(I, Name)
fn cf_split_around(i: i32, name: const u8[:]) {
    let _ = cf_split_block_if_not_first(i, name);
    let _ = cf_split_block_if_not_first(inst_next(i), str("After", name));
}

// BasicBlock::splitBasicBlockBefore(I, Name) for splitBlockBefore (no analyses)
fn cf_split_block_before(old: i32, at0: i32, name: const u8[:]) -> i32 {
    let fv = block_func(old);
    var at = at0;
    while iop(at) == OP_PHI || inst_is_eh_pad(at) { at = inst_next(at); }
    var preds: i32[>..<] = [];
    each_pred(old) { p => preds.push(p); };
    let nb = create_block_after(fv, block_prev(old), "");
    if name.len > 0 { set_name(nb, name); } else { set_name(nb, str(val_name(old), ".split")); }
    let loc = di_loc_without_atom(inst_get_md(at, 0));
    if block_first(old) != at { block_splice(nb, -1, false, old, block_first(old), true, at, false); }
    for p in preds {
        term_replace_successor_with(block_terminator(p), old, nb);
        block_replace_phi_uses_with(old, p, nb);
    }
    let br = create_inst(OP_BR, T_VOID, [old]);
    block_append_inst(nb, br);
    if loc >= 0 { inst_set_md(br, 0, loc); }
    return nb;
}

// SplitEdge(BB, Succ) without analyses
fn cf_split_edge(bb: i32, succ: i32) -> i32 {
    let t = block_terminator(bb);
    var k: i64 = 0;
    while term_succ(t, k) != succ { k++; }
    var o = ces_opts(false, false, false);
    o.preserve_lcssa = true;
    if is_critical_edge(t, k, o.merge_identical) {
        let nb = split_known_critical_edge(t, k, o, "");
        if nb < 0 { cor_not_ported("SplitEdge of an edge that SplitKnownCriticalEdge refuses"); }
        return nb;
    }
    if single_pred(succ) >= 0 { return cf_split_block_before(succ, block_first(succ), ""); }
    return split_block(bb, t, str(val_name(bb), ".split"));
}

// setUnwindEdgeTo(TI, Succ)
fn cf_set_unwind_edge_to(ti: i32, succ: i32) {
    let o = iop(ti);
    if o == OP_INVOKE { set_op(ti, nops(ti) - 2, succ); return; }
    if o == OP_CATCHSWITCH || o == OP_CLEANUPRET {
        // the unwind destination: catchswitch [parent, unwind?, handlers...], cleanupret [padv, unwind?]
        if o == OP_CLEANUPRET && nops(ti) >= 2 { set_op(ti, 1, succ); return; }
        if o == OP_CATCHSWITCH && (insts[inst_of(ti)].bits & 1) != 0 { set_op(ti, 1, succ); return; }
        cor_not_ported("giving an unwind destination to a catchswitch / cleanupret that unwinds to the caller");
    }
    fatal("internal: coro: unexpected terminator instruction in setUnwindEdgeTo");
}
// updatePhiNodes(DestBB, OldPred, NewPred, Until)
fn cf_update_phi_nodes(dest: i32, old_pred: i32, new_pred: i32, until: i32) {
    var idx: i64 = 0;
    var p = block_first(dest);
    while p >= 0 && iop(p) == OP_PHI {
        if p == until { break; }
        if idx >= nops(p) || phi_block(p, idx) != old_pred { idx = phi_block_index(p, old_pred); }
        phi_set_block(p, idx, new_pred);
        p = inst_next(p);
    }
}
// FuncletPadInst / CatchSwitchInst::getParentPad
fn cf_parent_pad(padv: i32) -> i32 {
    let o = iop(padv);
    if o == OP_CATCHSWITCH { return op(padv, 0); }
    if o == OP_CLEANUPPAD || o == OP_CATCHPAD { return op(padv, nops(padv) - 1); }
    fatal("internal: coro: handling for other EHPads not implemented yet");
    return -1;
}
// CleanupPadInst::Create(ParentPad, {}, Name, BB) + CleanupReturnInst::Create(Pad, UnwindBB, BB)
fn cf_new_cleanuppad(parent: i32, name: const u8[:], bb: i32) -> i32 {
    let cp = create_inst(OP_CLEANUPPAD, T_TOKEN, [parent]);
    block_append_inst(bb, cp);
    if name.len > 0 { set_name(cp, name); }
    return cp;
}
fn cf_new_cleanupret(padv: i32, unwind: i32, bb: i32) -> i32 {
    var cr: i32 = -1;
    if unwind >= 0 { cr = create_inst(OP_CLEANUPRET, T_VOID, [padv, unwind]); } else { cr = create_inst(OP_CLEANUPRET, T_VOID, [padv]); }
    block_append_inst(bb, cr);
    return cr;
}

// ehAwareSplitEdge(BB, Succ, OriginalPad, LandingPadReplacement)
fn cf_eh_aware_split_edge(bb: i32, succ: i32, orig_pad: i32, lp_repl: i32) -> i32 {
    let padv = first_non_phi(succ);
    if lp_repl < 0 && !(padv >= 0 && inst_is_eh_pad(padv)) { return cf_split_edge(bb, succ); }
    let nb = create_block_after(block_func(succ), block_prev(succ), "");
    cf_set_unwind_edge_to(block_terminator(bb), nb);
    cf_update_phi_nodes(succ, bb, nb, lp_repl);
    if lp_repl >= 0 {
        let nlp = inst_clone(orig_pad);
        let br = create_inst(OP_BR, T_VOID, [succ]);
        block_append_inst(nb, br);
        inst_insert_before(nlp, br);
        phi_add_incoming(lp_repl, nlp, nb);
    } else {
        let parent = cf_parent_pad(padv);
        let ncp = cf_new_cleanuppad(parent, "", nb);
        let _ = cf_new_cleanupret(ncp, succ, nb);
    }
    return nb;
}

// ---------------------------------------------------------------------------------------------
// PHI rewriting

// movePHIValuesToInsertedBlock(SuccBB, InsertedBB, PredBB, UntilPHI)
fn cf_move_phi_values_to_inserted_block(succ: i32, inserted: i32, pred: i32, until: i32) {
    var pn = block_first(succ);
    loop {
        let idx = phi_block_index(pn, inserted);
        let v = phi_value(pn, idx);
        var nm: u8[>..] = [];
        nm.append(val_name(v));
        nm.push('.');
        nm.append(val_name(succ));
        let iv = create_inst(OP_PHI, vals[v].ty, []);
        inst_insert_before_head(iv, block_first(inserted));
        set_name(iv, nm);
        phi_add_incoming(iv, v, pred);
        set_op(pn, idx, iv);
        let nx = inst_next(pn);
        pn = if nx >= 0 && iop(nx) == OP_PHI { nx } else { -1 };
        if pn == until { break; }
    }
}

// predecessors(BB) as a list
fn cf_preds(bb: i32, out: i32[>..<]&) { out.clear(); each_pred(bb) { p => out.push(p); }; }

// rewritePHIsForCleanupPad(CleanupPadBB, CleanupPad)
fn cf_rewrite_phis_for_cleanuppad(cbb: i32, cpad: i32) {
    let fv = block_func(cbb);
    let unreach = create_block_after(fv, -1, "unreachable");
    block_append_inst(unreach, create_inst(OP_UNREACHABLE, T_VOID, []));
    let ncbb = create_block_after(fv, block_prev(cbb), str(val_name(cbb), ".corodispatch"));
    var preds: i32[>..<] = [];
    cf_preds(cbb, preds);
    let pn = create_inst(OP_PHI, T_I8, []);
    block_append_inst(ncbb, pn);
    inst_remove(cpad);
    inst_insert_after(cpad, pn);
    let sw = cor_new_switch(pn, unreach, preds.len);
    block_append_inst(ncbb, sw);
    var idx: i64 = 0;
    for p in preds {
        let cbn = create_block_after(fv, block_prev(cbb), str(val_name(cbb), ".from.", val_name(p)));
        cf_update_phi_nodes(cbb, p, cbn, -1);
        set_name(cbn, str(val_name(cbb), ".from.", val_name(p)));
        block_append_inst(cbn, create_inst(OP_BR, T_VOID, [cbb]));
        cf_move_phi_values_to_inserted_block(cbb, cbn, ncbb, -1);
        cf_set_unwind_edge_to(block_terminator(p), ncbb);
        let c = c_int(T_I8, idx);
        phi_add_incoming(pn, c, p);
        sw_add_case_raw(sw, c, cbn);
        idx++;
    }
}
// SwitchInst::Create(Cond, Default, NumCases): ReservedSpace = 2 + NumCases (our capacity 2R - 2)
fn cor_new_switch(cond: i32, def: i32, ncases: i64) -> i32 {
    let sw = create_inst(OP_SWITCH, T_VOID, [cond, def]);
    let want = 2 * (2 + ncases) - 2;
    if want > vals[sw].cap as i64 { grow_ops(sw, want); }
    return sw;
}

// cleanupSinglePredPHIs(F)
fn cf_cleanup_single_pred_phis(f: i32) {
    var wl: i32[>..<] = [];
    var b = func_first_block(f);
    while b >= 0 {
        var p = block_first(b);
        while p >= 0 && iop(p) == OP_PHI {
            if nops(p) == 1 { wl.push(p); } else { break; }
            p = inst_next(p);
        }
        b = block_next(b);
    }
    while wl.len > 0 {
        let p = wl.pop();
        rauw(p, phi_value(p, 0));
    }
}

// rewritePHIs(BB)
fn cf_rewrite_phis_block(bb: i32) {
    let fnp = first_non_phi(bb);
    if fnp >= 0 && iop(fnp) == OP_CLEANUPPAD {
        var preds: i32[>..<] = [];
        cf_preds(bb, preds);
        for p in preds {
            if iop(block_terminator(p)) == OP_CATCHSWITCH {
                cf_rewrite_phis_for_cleanuppad(bb, fnp);
                return;
            }
        }
    }
    var lp: i32 = -1;
    var repl: i32 = -1;
    if fnp >= 0 && iop(fnp) == OP_LANDINGPAD {
        lp = fnp;
        repl = create_inst(OP_PHI, vals[lp].ty, []);
        inst_insert_before_head(repl, lp);
        cor_take_name(repl, lp);
        rauw(lp, repl);
    }
    var preds: i32[>..<] = [];
    cf_preds(bb, preds);
    for p in preds {
        let inc = cf_eh_aware_split_edge(p, bb, lp, repl);
        set_name(inc, str(val_name(bb), ".from.", val_name(p)));
        cf_move_phi_values_to_inserted_block(bb, inc, p, repl);
    }
    if lp >= 0 { inst_erase_from_parent(lp); }
}
fn cf_rewrite_phis(f: i32) {
    var wl: i32[>..<] = [];
    var b = func_first_block(f);
    while b >= 0 {
        let p = block_first(b);
        if p >= 0 && iop(p) == OP_PHI && nops(p) > 1 { wl.push(b); }
        b = block_next(b);
    }
    for bb in wl { cf_rewrite_phis_block(bb); }
}

// CoroIdInst::clearPromise
fn cf_clear_promise(id: i32) {
    let a = cor_arg(id, 1);
    set_op(id, 1, c_null(ty_ptr(0)));
    if is_inst(a) && iop(a) == OP_ALLOCA { return; }
    if !is_inst(a) { return; }
    if !has_uses(a) { inst_erase_from_parent(a); return; }
    inst_move_before_head(a, inst_next(cor_id_coro_begin(id)));
}

// ---------------------------------------------------------------------------------------------
// swifterror

// emitGetSwiftErrorValue / emitSetSwiftErrorValue: calls through a null "function"
fn cf_emit_get_swifterror(vt: i32) -> i32 {
    let fty = ty_func_of(vt, [], false);
    let c = cor_call(c_null(T_PTR), fty, [], "");
    cs_swifterr_ops.push(c);
    return c;
}
fn cf_emit_set_swifterror(v: i32) -> i32 {
    let fty = ty_func_of(T_PTR, [vals[v].ty as i32], false);
    let c = cor_call(c_null(T_PTR), fty, [v], "");
    cs_swifterr_ops.push(c);
    return c;
}
// emitSetAndGetSwiftErrorValueAround(Call, Alloca)
fn cf_set_and_get_swifterror_around(call: i32, alloca: i32) -> i32 {
    let vt = insts[inst_of(alloca)].ty2;
    irb_set_before(call);
    let before = cor_load(vt, alloca, "");
    let addr = cf_emit_set_swifterror(before);
    if iop(call) == OP_CALL { irb_set_before(inst_next(call)); }
    else { irb_set_before(cf_first_non_phi_or_dbg(invoke_normal_dest(call))); }
    let after = cf_emit_get_swifterror(vt);
    let _ = cor_store(after, alloca);
    return addr;
}
fn cf_first_non_phi_or_dbg(bb: i32) -> i32 { first_non_phi(bb) }
// eliminateSwiftErrorAlloca
fn cf_eliminate_swifterror_alloca(alloca: i32) {
    var us: i32[>..<] = [];
    var u = first_use(alloca);
    while u >= 0 { us.push(u); u = use_next(u); }
    for uu in us {
        let user = uses[uu].user;
        if iop(user) == OP_LOAD || iop(user) == OP_STORE { continue; }
        let addr = cf_set_and_get_swifterror_around(user, alloca);
        use_set(uu, addr);
    }
}
fn cf_alloca_is_swifterror(a: i32) -> bool { (insts[inst_of(a)].bits & 2) != 0 }
fn cf_alloca_set_swifterror(a: i32, on: bool) {
    if on { insts[inst_of(a)].bits |= 2; } else { insts[inst_of(a)].bits &= ~(2 as u8); }
}
// CreateAlloca(Ty, AddrSpace, ArraySize = null, Name)
fn cf_create_alloca(ty: i32, as_: i64, size: i32, name: const u8[:]) -> i32 {
    let sz = if size >= 0 { size } else { c_int(T_I32, 1) };
    let a = create_inst(OP_ALLOCA, ty_ptr(as_), [sz]);
    insts[inst_of(a)].ty2 = ty;
    sr_set_inst_align(a, dl_align(ty, false));
    return irb_insert(a, name, name.len > 0);
}
// eliminateSwiftErrorArgument
fn cf_eliminate_swifterror_argument(f: i32, arg: i32, to_promote: i32[>..<]&) {
    let e = func_entry(f);
    irb_set_at(e, first_non_phi(e), false);
    let vt = T_PTR;
    let alloca = cf_create_alloca(vt, types[vals[arg].ty].n as i64, -1, "");
    rauw(arg, alloca);
    let _ = cor_store(c_null(vt), alloca);
    for s in cs_suspends { let _ = cf_set_and_get_swifterror_around(s, alloca); }
    for en in cs_ends {
        irb_set_before(en);
        let fv = cor_load(vt, alloca, "");
        let _ = cf_emit_set_swifterror(fv);
    }
    to_promote.push(alloca);
    cf_eliminate_swifterror_alloca(alloca);
}
// eliminateSwiftError(F, Shape)
fn cf_eliminate_swifterror(f: i32) {
    var to_promote: i32[>..<] = [];
    for k in func_nargs(f) {
        if !cor_fn_param_has(f, k, AK_SwiftError) { continue; }
        cf_eliminate_swifterror_argument(f, func_arg(f, k), to_promote);
        break;
    }
    var i = block_first(func_entry(f));
    while i >= 0 {
        let ni = inst_next(i);
        if iop(i) == OP_ALLOCA && cf_alloca_is_swifterror(i) {
            cf_alloca_set_swifterror(i, false);
            to_promote.push(i);
            cf_eliminate_swifterror_alloca(i);
        }
        i = ni;
    }
    if to_promote.len > 0 {
        dt_recalculate(f, DT_DOM);
        promote_mem_to_reg(f, to_promote);
    }
}

// ---------------------------------------------------------------------------------------------
// coro::normalizeCoroutine

fn cf_normalize_coroutine(f: i32) {
    if cs_abi != ABI_ASYNC || cs_suspends.len > 0 { cf_eliminate_swifterror(f); }
    if cs_abi == ABI_SWITCH && cs_sw_promise >= 0 { cf_clear_promise(cs_switch_id()); }
    for s in cs_suspends {
        let save = cor_suspend_save(s);
        if save >= 0 { cf_split_around(save, "CoroSave"); }
        cf_split_around(s, "CoroSuspend");
    }
    for ce in cs_ends {
        cf_split_around(ce, "CoroEnd");
        if cor_iid(ce) == IID_coro_end_async && cb_nargs(ce) >= 3 {
            let mtf = strip_pointer_casts(cor_arg(ce, 2));
            irb_set_before(ce);
            var args: i32[>..<] = [];
            for k in 3..cb_nargs(ce) { args.push(cb_arg(ce, k)); }
            let call = cor_create_musttail_call(inst_get_md(ce, 0), mtf, args);
            cf_split_around(call, "MustTailCall.Before.CoroEnd");
        }
    }
    cf_cleanup_single_pred_phis(f);
    cf_rewrite_phis(f);
}
