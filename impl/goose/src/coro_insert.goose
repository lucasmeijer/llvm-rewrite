// Spills, reloads and the debug-info salvage of CoroSplit. Ports from llvm/lib/Transforms/Coroutines/CoroFrame.cpp:
// extractByvalIfArgument, createStoreIntoFrame, createGEPToFramePointer, findDbgRecordsThroughLoads,
// handleAccessBeforeCoroBegin, insertSpills, sinkLifetimeStartMarkers, willLeaveFunctionImmediatelyAfter,
// localAllocaNeedsStackSave, lowerLocalAllocas, salvageDebugInfoImpl, coro::salvageDebugInfo and
// BaseABI::buildCoroutineFrame (buildFrameDebugInfo is coro_frame_dbg.goose).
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
import salvage;
import dbgutil;
import mem2reg;
import autoupgrade;
import coro_base;
import coro_shape;
import coro_sci;
import coro_frame;
import coro_spill;
import coro_layout;

let COR_DW_OP_DEREF: i64 = 0x06;
let COR_DW_OP_ENTRY_VALUE: i64 = 0x1003;

// BasicBlock::splitBasicBlock(It, Name) where It carries the head bit
fn cor_split_block_head(bv: i32, at: i32, name: const u8[:]) -> i32 {
    let fv = block_func(bv);
    let nb = create_block_after(fv, bv, name);
    let loc = di_loc_without_atom(inst_get_md(at, 0));
    block_splice(nb, -1, false, bv, at, true, -1, false);
    let br = create_inst(OP_BR, T_VOID, [nb]);
    block_append_inst(bv, br);
    if loc >= 0 { inst_set_md(br, 0, loc); }
    block_replace_successors_phi_uses_with(nb, bv, nb);
    return nb;
}

// CreateInBoundsPtrAdd(Ptr, i64 Offset, Name)
fn cor_ptr_add(p: i32, off: i32, name: const u8[:]) -> i32 { irb_gep(T_I8, p, [off], GEP_INBOUNDS | GEP_NUSW, name, name.len > 0) }

// extractByvalIfArgument: the byval type or -1; drops `captures` from an argument
fn ci_extract_byval(v: i32) -> i32 {
    if !is_arg(v) { return -1; }
    let k = args_no[vals[v].sub] as i64;
    cor_fn_remove_param_attr(cs_f, k, AK_Captures);
    let bv = aset_find(alist_param(globs[glob_of(cs_f)].attrs, k), AK_ByVal);
    if bv >= 0 { return attrs[bv].ty; }
    return -1;
}

// createStoreIntoFrame(Builder, Def, ByValTy, Shape, FrameData)
fn ci_store_into_frame(def: i32, byval_ty: i32) {
    let off = fd_get(fd_off, def);
    var g = cs_frame_ptr;
    if off != 0 { g = cor_ptr_add(g, c_int(T_I64, off), str(val_name(def), ".spill.addr")); }
    let al = fd_get(fd_align, def);
    if byval_ty >= 0 {
        let size = dl_store_size(byval_ty);
        let _ = irb_memcpy(g, al, def, al, c_int(T_I64, size), false);
    } else {
        let _ = irb_store(def, g, al, false);
    }
}

// createGEPToFramePointer(FrameData, Builder, Shape, Orig)
fn ci_gep_to_frame(orig: i32) -> i32 {
    let off = fd_get(fd_off, orig);
    var p = cor_ptr_add(cs_frame_ptr, c_int(T_I64, off), "");
    if is_inst(orig) && iop(orig) == OP_ALLOCA {
        if fd_get(fd_dyn, orig) != 0 {
            let ipt = T_I64;
            let pv = irb_cast(OP_PTRTOINT, p, ipt, "", false);
            let mask = c_int(ipt, cor_alloca_align(orig) - 1);
            let added = irb_binop(OP_ADD, pv, mask, "", false);
            let anded = irb_binop(OP_AND, added, c_int(ipt, -cor_alloca_align(orig)), "", false);
            return irb_cast(OP_INTTOPTR, anded, vals[orig].ty, "", false);
        }
        if vals[p].ty != vals[orig].ty { p = irb_cast(OP_ADDRSPACECAST, p, vals[orig].ty, str(val_name(orig), ".cast"), true); }
    }
    return p;
}

// findDVRDeclares / findDVRDeclareValues
fn ci_find_records(v: i32, kind: i64, out: i32[>..<]&) {
    out.clear();
    var all: i32[>..<] = [];
    find_dbg_users(v, all);
    for r in all { if dbgrecs[r].kind as i64 == kind { out.push(r); } }
}
// findDbgRecordsThroughLoads<kind>(F, Def)
fn ci_find_records_through_loads(f: i32, def: i32, kind: i64, out: i32[>..<]&) {
    ci_find_records(def, kind, out);
    if dinfo_func_subprogram(f) < 0 { return; }
    var cur = def;
    while out.len == 0 && is_inst(cur) && iop(cur) == OP_LOAD {
        if types[vals[cur].ty].kind != TK_PTR { break; }
        cur = op(cur, 0);
        if !(is_inst(cur) && (iop(cur) == OP_ALLOCA || iop(cur) == OP_LOAD)) { break; }
        ci_find_records(cur, kind, out);
    }
}

// a new #dbg record of `kind` for value v at the builder's insertion point (insertDbgRecordBefore)
fn ci_new_record_at_ip(v: i32, dvar: i32, expr: i32, dl: i32, kind: i64) {
    let r = new_dbgrec(kind);
    dbgrecs[r].dvar = dvar;
    dbgrecs[r].expr = expr;
    dbgrecs[r].dl = dl;
    dbgrecs[r].loc = md_value(v);
    dbg_track_new(r);
    marker_absorb(irb_bb, irb_pos, r, irb_head);
}

// the TBAA tag for frame slots: only when a "Simple C++ TBAA" root exists
fn ci_tbaa_tag(f: i32) -> i32 {
    let sid = intern("Simple C++ TBAA");
    var str_md: i32 = -1;
    for m, k in mds { if m.kind == MK_STRING && m.extra == sid { str_md = k as i32; break; } }
    if str_md < 0 { return -1; }
    var root: i32 = -1;
    for m, k in mds {
        if m.kind == MK_TUPLE && m.distinct == 0 && m.nops == 1 && md_ops[m.ops] == str_md { root = k as i32; break; }
    }
    // createTBAAScalarTypeNode(Name, Parent = root, Offset = 0): !{!"<f>.Frame Slot", root, i64 0}
    let zero = md_value(c_int(T_I64, 0));
    let scalar = md_get(MK_TUPLE, -1, [md_string(str(val_name(f), ".Frame Slot")), root, zero], false);
    return md_get(MK_TUPLE, -1, [scalar, scalar, zero], false);
}

// DIExpression::prepend(Expr, DerefBefore | EntryValue)
fn ci_expr_prepend(e: i32, deref: bool, entry: bool) -> i32 {
    var ops: i64[>..<] = [];
    if deref { ops.push(COR_DW_OP_DEREF); }
    if entry { ops.push(COR_DW_OP_ENTRY_VALUE); ops.push(1); }
    sv_expr_elems(e, ops);
    return sv_expr_get(ops);
}
// DIExpression::isSingleLocationExpression
fn ci_expr_single_location(e: i32) -> bool {
    var ops: i64[>..<] = [];
    sv_expr_elems(e, ops);
    if ops.len == 0 { return true; }
    var at: i64 = 0;
    if ops[0] == SV_OP_LLVM_ARG {
        if ops.len < 2 || ops[1] != 0 { return false; }
        at = diexpr_op_size(ops[0]);
    }
    while at < ops.len { if ops[at] == SV_OP_LLVM_ARG { return false; } at += diexpr_op_size(ops[at]); }
    return true;
}
fn ci_expr_is_entry_value(e: i32) -> bool { diexpr_nelems(e) > 0 && diexpr_elem(e, 0) == COR_DW_OP_ENTRY_VALUE }

// ArgToAllocaMap
var ci_a2a_arg: i32[>..<];
var ci_a2a_alloca: i32[>..<];
fn ci_a2a_clear() { ci_a2a_arg.clear(); ci_a2a_alloca.clear(); }

// coro::salvageDebugInfo(ArgToAllocaMap, DVR, UseEntryValue)
fn cor_salvage_debug_info(r: i32, use_entry: bool) {
    let owner = dbgrecs[r].owner;
    if owner < 0 && owner > -2 { return; }
    let f = if owner >= 0 { inst_func(owner) } else { block_func(-2 - owner) };
    let k = dbgrecs[r].kind as i64;
    var skip_outermost = k == DR_DECLARE || k == DR_DECLARE_VALUE;
    var lops: i32[>..<] = [];
    dbg_location_ops(r, lops);
    if lops.len == 0 { return; }
    let orig = lops[0];
    var storage = orig;
    var expr = dbgrecs[r].expr;
    // salvageDebugInfoImpl
    let e = func_entry(f);
    var ip = first_insertion_pt_cor(e);
    var ip_head = true;
    while ip >= 0 && cor_iid(ip) != 0 { ip = inst_next(ip); ip_head = false; }
    var failed = false;
    while is_inst(storage) {
        if iop(storage) == OP_LOAD {
            storage = op(storage, 0);
            if !skip_outermost { expr = ci_expr_prepend(expr, true, false); }
        } else if iop(storage) == OP_STORE {
            storage = op(storage, 0);
        } else {
            var ops: i64[>..<] = [];
            var addl: i32[>..<] = [];
            let nloc = if expr >= 0 { sv_num_location_operands(expr) } else { 0 };
            let o = sv_salvage_impl(storage, nloc, ops, addl);
            if o < 0 || addl.len > 0 { break; }
            storage = o;
            expr = sv_append_ops_to_arg(expr, ops, 0, false);
        }
        skip_outermost = false;
    }
    if storage < 0 || failed { return; }
    let single = ci_expr_single_location(expr);
    let will_entry = use_entry && is_arg(storage) && cor_fn_param_has(f, args_no[vals[storage].sub] as i64, AK_SwiftAsync) &&
        !ci_expr_is_entry_value(expr) && single;
    if will_entry { expr = ci_expr_prepend(expr, false, true); }
    if is_arg(storage) && !will_entry && single {
        var cached: i32 = -1;
        for j in ci_a2a_arg.len { if ci_a2a_arg[j] == storage { cached = ci_a2a_alloca[j]; } }
        if cached < 0 {
            irb_set_at(e, ip, ip_head);
            irb_dl = -1;
            cached = cf_create_alloca(vals[storage].ty, 0, -1, str(val_name(storage), ".debug"));
            let _ = cor_store(storage, cached);
            ci_a2a_arg.push(storage);
            ci_a2a_alloca.push(cached);
        }
        storage = cached;
        expr = ci_expr_prepend(expr, true, false);
    }
    expr = sv_fold_constant_math(expr);
    dbg_replace_variable_location_op(r, orig, storage);
    dbgrecs[r].expr = expr;
    if k == DR_DECLARE || k == DR_DECLARE_VALUE {
        var ipos: i32 = -1;
        var ibb: i32 = -1;
        var have = false;
        if is_inst(storage) {
            let o = iop(storage);
            if o == OP_PHI { ibb = inst_parent(storage); ipos = first_insertion_pt_cor(ibb); have = true; }
            else if o == OP_INVOKE { ibb = invoke_normal_dest(storage); ipos = first_insertion_pt_cor(ibb); have = true; }
            else if o != OP_CALLBR { ibb = inst_parent(storage); ipos = inst_next(storage); have = true; }
            let iloc = inst_get_md(storage, 0);
            let rloc = dbgrecs[r].dl;
            if iloc >= 0 && rloc >= 0 && di_scope_subprogram(di_slot(rloc, "scope")) == di_scope_subprogram(di_slot(iloc, "scope")) {
                dbgrecs[r].dl = iloc;
            }
        } else if is_arg(storage) {
            ibb = func_entry(f); ipos = block_first(ibb); have = true;
        }
        if have {
            dbg_erase_record(r);
            if k == DR_DECLARE_VALUE {
                let l = dbgrecs[r].loc;
                if l >= 0 && mds[l].kind == MK_VALUE {
                    dbgrecs[r].kind = if types[vals[mds[l].extra].ty].kind == TK_PTR { DR_DECLARE as u8 } else { DR_VALUE as u8 };
                }
            }
            dbgrecs[r].next = -1;
            marker_absorb(ibb, ipos, r, true);
        }
    }
}

// handleAccessBeforeCoroBegin
fn ci_access_before_begin(a: i32) {
    let size = c_int(T_I64, cor_alloca_size(a));
    let g = ci_gep_to_frame(a);
    let _ = irb_memcpy(g, fd_get(fd_align, a), a, cor_alloca_align(a), size, false);
}

// insertSpills(FrameData, Shape)
fn ci_insert_spills(f: i32) {
    dt_recalculate(f, DT_DOM);
    ci_a2a_clear();
    let tbaa = ci_tbaa_tag(f);
    var users: i32[>..<] = [];
    var recs: i32[>..<] = [];
    for k in sp_defs.len {
        let def = sp_defs[k];
        let bvt = ci_extract_byval(def);
        let ibb, ipos, ihead = sp_spill_insertion_pt(def);
        irb_set_at(ibb, ipos, ihead);
        ci_store_into_frame(def, bvt);
        var cur_bb: i32 = -1;
        var reload: i32 = -1;
        sp_users(k as i64, users);
        for u in users {
            if is_dead(u) { continue; }
            if cur_bb != inst_parent(u) {
                cur_bb = inst_parent(u);
                irb_set_at(cur_bb, first_insertion_pt_cor(cur_bb), true);
                let gep = ci_gep_to_frame(def);
                set_name(gep, str(val_name(def), ".reload.addr"));
                if bvt >= 0 { reload = gep; }
                else {
                    let li = irb_load(vals[def].ty, gep, fd_get(fd_align, def), false, str(val_name(def), ".reload"), true);
                    if tbaa >= 0 { inst_set_md(li, 1, tbaa); }
                    reload = li;
                }
                ci_find_records_through_loads(f, def, DR_DECLARE, recs);
                for d in recs {
                    ci_new_record_at_ip(reload, dbgrecs[d].dvar, dbgrecs[d].expr, dbgrecs[d].dl, DR_DECLARE);
                    cor_salvage_debug_info(d, false);
                }
            }
            ci_find_records_through_loads(f, def, DR_DECLARE_VALUE, recs);
            for d in recs {
                let kk = if types[vals[reload].ty].kind == TK_PTR { DR_DECLARE } else { DR_VALUE };
                ci_new_record_at_ip(reload, dbgrecs[d].dvar, dbgrecs[d].expr, dbgrecs[d].dl, kk);
                cor_salvage_debug_info(d, false);
            }
            if iop(u) == OP_PHI {
                rauw(u, reload);
                inst_erase_from_parent(u);
                continue;
            }
            inst_replace_uses_of_with(u, def, reload);
            var r = inst_first_dbg(u);
            while r >= 0 {
                let nr = dbgrecs[r].next;
                let rk = dbgrecs[r].kind as i64;
                if rk != DR_LABEL { dbg_replace_variable_location_op(r, def, reload); }
                r = nr;
            }
        }
    }
    let fbb, fpos, fhead = cs_insert_pt_after_frame_ptr();
    let spill_bb = cor_split_block_head(fbb, fpos, "AllocaSpillBB");
    let _ = split_block(spill_bb, block_first(spill_bb), "PostSpill");
    cs_alloca_spill_bb = spill_bb;
    if cs_abi == ABI_RETCON || cs_abi == ABI_RETCON_ONCE || cs_abi == ABI_ASYNC {
        irb_set_at(spill_bb, block_first(spill_bb), true);
        for a in ai_allocas {
            let g = ci_gep_to_frame(a);
            var lts: i32[>..<] = [];
            var u = first_use(a);
            while u >= 0 { let us = uses[u].user; let id = cor_iid(us); if id == IID_lifetime_start || id == IID_lifetime_end { lts.push(us); } u = use_next(u); }
            for x in lts { inst_erase_from_parent(x); }
            cor_take_name(g, a);
            rauw(a, g);
            inst_erase_from_parent(a);
        }
        return;
    }
    irb_set_at(spill_bb, block_first(spill_bb), true);
    var upd: i32[>..<] = [];
    for a in ai_allocas {
        upd.clear();
        var us: i32[>..<] = [];
        var u = first_use(a);
        while u >= 0 { us.push(uses[u].user); u = use_next(u); }
        for x in us {
            let id = cor_iid(x);
            if id == IID_lifetime_start || id == IID_lifetime_end { inst_erase_from_parent(x); }
            else if dt_value_dominates_inst(cs_begin, x) { upd.push(x); }
        }
        if upd.len == 0 { continue; }
        let g = ci_gep_to_frame(a);
        set_name(g, str(val_name(a), ".reload.addr"));
        var drs: i32[>..<] = [];
        find_dbg_users(a, drs);
        for d in drs { dbg_replace_variable_location_op(d, a, g); }
        for x in upd { inst_replace_uses_of_with(x, a, g); }
        if !has_uses(a) { inst_erase_from_parent(a); }
    }
    irb_set_before(inst_next(cs_frame_ptr));
    for k in ai_allocas.len {
        let a = ai_allocas[k];
        if ai_maywrite[k] { ci_access_before_begin(a); }
        for j in ai_alias_owner.len {
            if ai_alias_owner[j] != a { continue; }
            let fp = ci_gep_to_frame(a);
            let ap = cor_ptr_add(fp, c_int(T_I64, ai_alias_off[j]), "");
            let al = ai_alias_inst[j];
            var aus: i32[>..<] = [];
            var u = first_use(al);
            while u >= 0 { aus.push(u); u = use_next(u); }
            for uu in aus { if cor_dom_use(cs_begin, uu) { use_set(uu, ap); } }
        }
    }
}

// sinkLifetimeStartMarkers(F, Shape, Checker, DT)
fn ci_is_lifetime_start(i: i32) -> bool { cor_iid(i) == IID_lifetime_start }
fn ci_sink_lifetime_start_markers(f: i32) {
    if func_has_fn_attr(f, AK_OptimizeNone) { return; }
    var dom_set: i32[>..<] = [];
    dom_set.push(func_entry(f));
    for s in cs_suspends {
        let sb = cor_single_succ(inst_parent(s));
        var seen = false;
        for x in dom_set { if x == sb { seen = true; } }
        if !seen { dom_set.push(sb); }
    }
    var lts: i32[>..<] = [];
    var b = func_first_block(f);
    while b >= 0 {
        var i = block_first(b);
        while i >= 0 {
            let ni = inst_next(i);
            if iop(i) == OP_ALLOCA {
                var nvalid = 0;
                var chosen: i32 = -1;
                for dbb in dom_set {
                    var valid = true;
                    lts.clear();
                    var u = first_use(i);
                    while u >= 0 {
                        let ui = uses[u].user;
                        u = use_next(u);
                        if !dt_dominates_block(DT_DOM, dbb, inst_parent(ui)) || sci_across_bb(dbb, ui) {
                            if ci_is_lifetime_start(ui) { lts.push(ui); continue; }
                            if vals[ui].first_use >= 0 && uses[vals[ui].first_use].next < 0 && strip_pointer_casts(ui) == i &&
                               ci_is_lifetime_start(uses[vals[ui].first_use].user) {
                                lts.push(uses[vals[ui].first_use].user);
                                continue;
                            }
                            valid = false;
                            break;
                        }
                    }
                    if valid && lts.len > 0 {
                        nvalid++;
                        if chosen < 0 { chosen = dbb; }
                        if dom_set.len <= 4 { break; }
                    }
                }
                if nvalid > 1 && dom_set.len > 4 {
                    cor_not_ported("sinkLifetimeStartMarkers with more than four candidate blocks (SmallPtrSet pointer order)");
                }
                if chosen >= 0 {
                    // recollect the lifetimes of the chosen block
                    lts.clear();
                    var u = first_use(i);
                    while u >= 0 {
                        let ui = uses[u].user;
                        u = use_next(u);
                        if !dt_dominates_block(DT_DOM, chosen, inst_parent(ui)) || sci_across_bb(chosen, ui) {
                            if ci_is_lifetime_start(ui) { lts.push(ui); continue; }
                            lts.push(uses[vals[ui].first_use].user);
                        }
                    }
                    let nl = inst_clone(lts[0]);
                    set_op(nl, 0, i);
                    inst_insert_before(nl, block_terminator(chosen));
                    for s in lts { if !is_dead(s) { inst_erase_from_parent(s); } }
                }
            }
            i = ni;
        }
        b = block_next(b);
    }
}

// willLeaveFunctionImmediatelyAfter(BB, depth)
recursive fn ci_will_leave(bb: i32, depth: i64) -> bool {
    if depth == 0 { return false; }
    if cor_is_suspend_block(bb) { return true; }
    for k in block_nsucc(bb) { if !ci_will_leave(block_succ(bb, k), depth - 1) { return false; } }
    return true;
}
// lowerLocalAllocas(LocalAllocas, DeadInsts)
fn ci_lower_local_allocas(locals: const i32[:], dead: i32[>..<]&) {
    for ai in locals {
        irb_set_before(ai);
        var need_save = false;
        var u = first_use(ai);
        while u >= 0 {
            let us = uses[u].user;
            if cor_iid(us) == IID_coro_alloca_free && !ci_will_leave(inst_parent(us), 3) { need_save = true; }
            u = use_next(u);
        }
        var ss: i32 = -1;
        if need_save { ss = irb_intrinsic_call(IID_stacksave, [T_PTR], [], []); }
        let al = cf_create_alloca(T_I8, 0, cor_arg(ai, 0), "");
        sr_set_inst_align(al, cor_cint(cor_arg(ai, 1)) as i64);
        var us: i32[>..<] = [];
        u = first_use(ai);
        while u >= 0 { us.push(uses[u].user); u = use_next(u); }
        for x in us {
            if cor_iid(x) == IID_coro_alloca_get { rauw(x, al); }
            else if ss >= 0 { irb_set_before(x); let _ = irb_intrinsic_call(IID_stackrestore, [T_PTR], [ss], []); }
            dead.push(x);
        }
        dead.push(ai);
    }
}

// BaseABI::buildCoroutineFrame(OptimizeFrame)
fn cor_build_coroutine_frame(f: i32, optimize: bool) {
    sci_build(f);
    cor_do_rematerializations(f);
    dt_recalculate(f, DT_DOM);
    if cs_abi == ABI_SWITCH { ci_sink_lifetime_start_markers(f); }
    sp_clear();
    ai_clear();
    sp_collect_from_args(f);
    var dead: i32[>..<] = [];
    var locals: i32[>..<] = [];
    sp_collect_from_insts(f, dead, locals);
    sp_collect_from_dbg_info();
    if cs_abi != ABI_SWITCH { sp_sink_spill_uses_after_begin(); }
    fl_build_frame_layout(f, optimize);
    cs_frame_ptr = cs_begin;
    cor_build_frame_debug_info(f);
    ci_insert_spills(f);
    ci_lower_local_allocas(locals, dead);
    for d in dead { if !is_dead(d) { inst_erase_from_parent(d); } }
}

// buildFrameDebugInfo: only C++ compile units with full debug info get a frame type
fn cor_build_frame_debug_info(f: i32) {
    let sp = dinfo_func_subprogram(f);
    if sp < 0 { return; }
    let cu = di_slot(sp, "unit");
    if cu < 0 { return; }
    cor_not_ported_frame_dbg(f, sp, cu);
}
fn cor_not_ported_frame_dbg(f: i32, sp: i32, cu: i32) {
    let lang0 = di_int(cu, "language");
    let lang = if lang0 == 0 && di_int(cu, "sourceLanguageName") == 4 { 4 } else { lang0 };   // DW_LNAME_C_plus_plus
    let kind = di_int(cu, "emissionKind");
    // DW_LANG_C_plus_plus (4), _03 (0x19), _11 (0x1a), _14 (0x21); FullDebug = 1
    let cpp = lang == 4 || lang == 0x19 || lang == 0x1a || lang == 0x21 || lang == 0x2a || lang == 0x2b;
    if cpp && kind == 1 { cor_not_ported("the coroutine frame debug info (buildFrameDebugInfo)"); }
}
