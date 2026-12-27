// AAIndirectCallInfo (AAIndirectCallInfoCallSite) and AAGlobalValueInfo (AAGlobalValueInfoFloating) of
// llvm/lib/Transforms/IPO/AttributorAttributes.cpp, with the IndirectCalleeSpecializationCallback of
// llvm/lib/Transforms/IPO/Attributor.cpp (runAttributorOnFunctions). promoteCall / isLegalToPromote are the
// pgo_icp.goose ports (CallPromotionUtils.cpp), SplitBlockAndInsertIfThen the simplifycfg.goose one.
// The dispatch is attributor_aas.goose.
import std;
import ir;
import irutil;
import calls;
import instinfo;
import gen_attrs;
import attributor;
import attributor_query;
import attributor_aas;
import attributor_pv;
import attributor_cleanup;
import capture;
import cfgutil;
import simplifycfg;
import pgo_icp;
import jt;

// ---------------------------------------------------------------------------------------------
// AAGlobalValueInfoFloating: u1 = the set of (transitive) uses, u0 = its size

fn gvi_construct(i: i32) { aas[i].u1 = ah_new_map() as u64; aas[i].u0 = 0; }
fn gvi_add_use(i: i32, u: i32) { if ah_add(aas[i].u1 as u32, u as u64) { aas[i].u0 += 1; } }
// isPotentialUse
fn gvi_is_potential_use(i: i32, u: i32) -> bool { !aa_is_valid(i) || ah_has(aas[i].u1 as u32, u as u64) }

// checkUse: 0 (false), 1 (true) or 2 (true, follow)
recursive fn gvi_check_use(i: i32, u: i32, work: i32) -> i64 {
    let ui = uses[u].user;
    if !is_inst(ui) { return 2; }
    let o = iop(ui);
    if o == OP_ICMP {
        let idx: i64 = if use_op_no(u) == 0 { 1 } else { 0 };
        if is_constant(op(ui, idx)) { return 1; }
        return if uses[u].val == irp_anchor(aas[i].pos) { 1 } else { 0 };
    }
    if o == OP_RET {
        var uai = false;
        let ok = atr_check_call_sites_of(inst_func(ui), true, i, uai, false) { a => gvi_push(work, a.cb) };
        return if ok { 1 } else { 0 };
    }
    if !is_callbase(ui) { return 0; }
    let no = use_op_no(u);
    if no == nops(ui) - 1 { return 1; }               // CB->isCallee(&U)
    if no >= cb_nargs(ui) { return 0; }                // !CB->isArgOperand(&U)
    let f = cb_callee(ui);
    if vals[f].kind != VK_FUNC || !atr_is_ipo_amendable(f) { return 0; }
    if no >= func_nargs(f) { atr_not_ported("AAGlobalValueInfo of a use as a variadic argument"); }
    av_push(work, func_arg(f, no) as i64);
    return 1;
}
fn gvi_push(work: i32, v: i32) -> bool { av_push(work, v as i64); return true; }

recursive fn gvi_update(i: i32) -> bool {
    let before = aas[i].u0;
    let visited = ah_new_map();
    let work = av_new();
    av_push(work, irp_anchor(aas[i].pos) as i64);
    while av_len(work) > 0 {
        let v = av_pop(work) as i32;
        if !ah_add(visited, v as u64) { continue; }
        let ok = atr_check_uses(i, v, true, DEP_OPTIONAL, true, EQU_GLOBAL_VALUE_INFO) { u => gvi_use_pred(i, u, work) };
        if !ok { return aa_pessimistic(i); }
    }
    return aas[i].u0 != before;
}
recursive fn gvi_use_pred(i: i32, u: i32, work: i32) -> i64 {
    gvi_add_use(i, u);
    let ci = ct_use_capture_kind(u, -1);
    if ci.use_cc == CC_NONE && ci.result_cc != CC_NONE { return 2; }   // isPassthrough
    return gvi_check_use(i, u, work);
}

// ---------------------------------------------------------------------------------------------
// AAIndirectCallInfoCallSite: h0 = PotentialCallees, h1 = AssumedCallees (set vectors), b0 = AllCalleesKnown,
// u1 = FilterResults (function -> 0 / 1)

var ici_spec_sets: u32 = 0;    // IndirectCalleeTrackingMap: (call base, callee) entries
var ici_spec_sizes: u32 = 0;   // and the size of each call base's set

fn ici_reset() { ici_spec_sets = ah_new_map(); ici_spec_sizes = ah_new_map(); }
fn ici_construct(i: i32) {
    aas[i].h0 = av_new(); aas[i].h1 = av_new(); aas[i].b0 = true; aas[i].u1 = ah_new_map() as u64;
}
fn ici_initialize(i: i32) {
    let cb = irp_ctx_i(aas[i].pos);
    let md = inst_get_md(cb, MDK_CALLEES);
    if md < 0 && !atr_is_closed_world() { return; }
    if md >= 0 {
        for k in mds[md].nops as i64 {
            let o = md_op(md, k);
            if o < 0 || mds[o].kind != MK_VALUE { continue; }
            let f = mds[o].extra;
            if f >= 0 && vals[f].kind == VK_FUNC { av_insert(aas[i].h0, f as i64); }
        }
    } else {
        atr_not_ported("AAIndirectCallInfo in a closed world module");
    }
    if av_len(aas[i].h0) == 0 { aa_optimistic(i); }
}
// CheckPotentialCalleeUse: (ok, used assumed information)
recursive fn ici_check_callee_use(i: i32, f: i32, cb: i32) -> bool, bool {
    let g = atr_get_aa(AAK_GLOBAL_VALUE_INFO, irp_value(f), i, DEP_OPTIONAL);
    if g < 0 || gvi_is_potential_use(g, vals[cb].ops + (nops(cb) - 1) as i32) { return true, false; }
    return false, !aa_is_fix(g);
}
recursive fn ici_add_potential_callees(i: i32, cb: i32, now: i32) {
    for k in av_len(aas[i].h0) {
        let f = av_geti(aas[i].h0, k);
        let ok, uai = ici_check_callee_use(i, f, cb);
        if ok { av_insert(now, f as i64); }
    }
}
// CheckPotentialCallee
recursive fn ici_check_potential_callee(i: i32, cb: i32, f: i32) -> bool {
    let pc = aas[i].h0;
    if av_len(pc) > 0 && !av_has(pc, f as i64) { return false; }
    let fr = aas[i].u1 as u32;
    let cached = ah_get(fr, f as u64, -1);
    if cached >= 0 { return cached == 1; }
    let ok, uai = ici_check_callee_use(i, f, cb);
    if !ok {
        if !uai { ah_set(fr, f as u64, 0); }
        return false;
    }
    let ncb = cb_nargs(cb);
    let nfn = func_nargs(f);
    for k in ncb..nfn {
        let a, known, x = atr_has_assumed_ir_attr(AK_NoUndef, i, irp_argument(func_arg(f, k)), DEP_OPTIONAL, false);
        if a {
            if known { ah_set(fr, f as u64, 0); }
            return false;
        }
    }
    ah_set(fr, f as u64, 1);
    return true;
}
recursive fn ici_update(i: i32) -> bool {
    let cb = irp_ctx_i(aas[i].pos);
    let fp = cb_callee(cb);
    let now = av_new();
    var all_known_now = aas[i].b0;
    var uai = false;
    let m = at_mark();
    let ok = atr_get_assumed_simplified_values(irp_value(fp), i, AA_ANY, uai, true);
    let vs = av_new();
    var j = m;
    while j < at_stk.len { av_push(vs, at_stk[j]); j += 2; }
    at_release(m);
    if !ok {
        if av_len(aas[i].h0) == 0 { return aa_pessimistic(i); }
        ici_add_potential_callees(i, cb, now);
    }
    for k in av_len(vs) {
        let v = av_geti(vs, k);
        if is_undef_or_poison(v) { continue; }
        if vals[v].kind == VK_CNULL && types[vals[v].ty].n == 0 { continue; }
        if vals[v].kind == VK_FUNC {
            if ici_check_potential_callee(i, cb, v) { av_insert(now, v as i64); }
            continue;
        }
        if av_len(aas[i].h0) > 0 { ici_add_potential_callees(i, cb, now); break; }
        all_known_now = false;
    }
    let old = aas[i].h1;
    var same = av_len(old) == av_len(now) && aas[i].b0 == all_known_now;
    if same { for k in av_len(now) { if av_get(old, k) != av_get(now, k) { same = false; } } }
    if same { return false; }
    aas[i].h1 = now;
    aas[i].b0 = all_known_now;
    return true;
}
// foreachCallee: the callees, if they are all known (else -1)
fn ici_known_callees(i: i32) -> i32 {
    if !aa_is_valid(i) || !aas[i].b0 { return -1; }
    return aas[i].h1;
}

// Attributor::shouldSpecializeCallSiteForCallee with runAttributorOnFunctions' callback
fn ici_should_specialize(cb: i32, f: i32) -> bool {
    if !at_max_spec_given { return true; }
    if at_max_spec_per_cb == 0 { return false; }
    let key = ((cb as u64) << 32) | (f as u64);
    let n = ah_get(ici_spec_sizes, cb as u64, 0);
    if n >= at_max_spec_per_cb { return ah_has(ici_spec_sets, key); }
    if ah_add(ici_spec_sets, key) { ah_set(ici_spec_sizes, cb as u64, n + 1); }
    return true;
}
// CallInst::Create(FunctionCallee(CSFT, Callee), CSArgs, Name, Before)
fn ici_new_call(fty: i32, f: i32, args: i32, name_src: i32, before: i32) -> i32 {
    var ops: i32[>..<] = [];
    for k in av_len(args) { ops.push(av_geti(args, k)); }
    ops.push(f);
    let c = create_inst(OP_CALL, ty_fn_ret(fty), ops);
    insts[inst_of(c)].ty2 = fty;
    inst_insert_before(c, before);
    if ty_fn_ret(fty) != T_VOID { set_name_from(c, name_src); }
    return c;
}
// MDBuilder::createCallees
fn ici_callees_md(fs: i32) -> i32 {
    var ops: i32[>..<] = [];
    for k in av_len(fs) { ops.push(md_value(av_geti(fs, k))); }
    return md_get(MK_TUPLE, -1, ops, false);
}
// promoteCall(CB, Callee, &RetBitCast): the bitcast of the return value, or -1
fn ici_promote(cb: i32, f: i32) -> i32 {
    let fret = ty_fn_ret(globs[glob_of(f)].vty);
    let crt = vals[cb].ty;
    let needs_cast = insts[inst_of(cb)].ty2 != globs[glob_of(f)].vty && crt != T_VOID && crt != fret;
    icp_promote_call(cb, f);
    return if needs_cast { inst_next(cb) } else { -1 };
}

recursive fn ici_manifest(i: i32) -> bool {
    let assumed = aas[i].h1;
    let all_known = aas[i].b0;
    if !all_known && av_len(assumed) == 0 { return false; }
    let cb = irp_ctx_i(aas[i].pos);
    var uai = false;
    if atr_is_assumed_dead_inst(cb, i, -1, uai, false, DEP_OPTIONAL, false) { return false; }
    var fp = cb_callee(cb);
    if types[vals[fp].ty].n != 0 {
        let c = create_inst(OP_ADDRSPACECAST, ty_ptr(0), [fp]);
        inst_insert_before(c, cb);
        var nm: u8[>..] = [];
        if vals[fp].name >= 0 { nm.append(sbytes(vals[fp].name)); }
        nm.append(".as0");
        set_name(c, nm);
        fp = c;
    }
    let is_void = vals[cb].ty == T_VOID;
    var ip = cb;
    let csft = insts[inst_of(cb)].ty2;
    let args = av_new();
    for k in cb_nargs(cb) { av_push(args, cb_arg(cb, k) as i64); }
    if av_len(assumed) == 0 {
        atr_change_to_unreachable_after_manifest(cb);
        return true;
    }
    if all_known && av_len(assumed) == 1 {
        let f = av_geti(assumed, 0);
        if icp_legal_to_promote(cb, f).len == 0 { ici_promote(cb, f); return true; }
        let nc = ici_new_call(csft, f, args, cb, cb);
        if !is_void { atr_change_after_manifest(irp_cs_returned(cb), nc, false); }
        atr_delete_inst_after_manifest(cb);
        return true;
    }
    let saved_dtu = cu_dtu;
    cu_dtu = false;
    var any = false;
    var all = all_known;
    var last_cmp: i32 = -1;
    let skipped = av_new();
    let new_calls = av_new();    // (call, return cast or -1) pairs
    for k in av_len(assumed) {
        let f = av_geti(assumed, k);
        if !ici_should_specialize(cb, f) { av_push(skipped, f as i64); all = false; continue; }
        any = true;
        last_cmp = create_inst(OP_ICMP, T_I1, [fp, f]);
        insts[inst_of(last_cmp)].pred = 32;   // ICMP_EQ
        inst_insert_before(last_cmp, ip);
        let then_ti = split_block_and_insert_if_then(last_cmp, ip, false, -1);
        let cbbb = inst_parent(cb);
        atr_register_manifest_added_block(inst_parent(then_ti));
        atr_register_manifest_added_block(inst_parent(ip));
        let split_ti = inst_next(last_cmp);
        var else_bb: i32 = -1;
        if ip == cb {
            else_bb = create_block_before(block_func(cbbb), cbbb, "");
            atr_register_manifest_added_block(else_bb);
            let br = create_inst(OP_BR, T_VOID, [cbbb]);
            block_append_inst(else_bb, br);
            ip = br;
            icp_replace_uses_of_with(split_ti, cbbb, else_bb);
        } else {
            else_bb = inst_parent(ip);
            icp_replace_uses_of_with(then_ti, else_bb, cbbb);
        }
        if icp_legal_to_promote(cb, f).len == 0 {
            let cl = inst_clone(cb);
            inst_insert_before(cl, then_ti);
            let rbc = ici_promote(cl, f);
            av_push(new_calls, cl as i64); av_push(new_calls, rbc as i64);
        } else {
            let nc = ici_new_call(csft, f, args, cb, then_ti);
            av_push(new_calls, nc as i64); av_push(new_calls, -1);
        }
    }
    cu_dtu = saved_dtu;
    if !any {
        if !all_known { return false; }
        inst_set_md(cb, MDK_CALLEES, ici_callees_md(skipped));
        return true;
    }
    if all {
        scf_rauw(last_cmp, get_true(T_I1));
        scf_erase(last_cmp);
        inst_insert_before(create_inst(OP_UNREACHABLE, T_VOID, []), ip);
        scf_erase(ip);
    } else {
        let cl = inst_clone(cb);
        inst_insert_before(cl, ip);
        set_name_from(cl, cb);
        av_push(new_calls, cl as i64); av_push(new_calls, -1);
        if all_known { inst_set_md(cl, MDK_CALLEES, ici_callees_md(skipped)); }
    }
    if !is_void {
        let n = av_len(new_calls) / 2;
        let phi = new_phi(vals[cb].ty, n);
        let fip = first_insertion_pt(inst_parent(cb));
        inst_insert_before(phi, fip);
        var nm: u8[>..] = [];
        if vals[cb].name >= 0 { nm.append(sbytes(vals[cb].name)); }
        nm.append(".phi");
        set_name(phi, nm);
        for k in n {
            let c = av_geti(new_calls, 2 * k);
            let r = av_geti(new_calls, 2 * k + 1);
            let cr = if r >= 0 { r } else { c };
            if vals[cr].ty == vals[cb].ty { phi_add_incoming(phi, cr, inst_parent(cr)); }
            else if vals[c].ty == T_VOID { phi_add_incoming(phi, c_poison(vals[cb].ty), inst_parent(c)); }
            else { atr_fatal("internal: AAIndirectCallInfo: call return should match or be void"); }
        }
        atr_change_after_manifest(irp_cs_returned(cb), phi, false);
    }
    atr_delete_inst_after_manifest(cb);
    return true;
}
