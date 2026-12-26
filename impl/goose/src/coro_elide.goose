// Coroutine heap elision. Ports llvm/lib/Transforms/Coroutines/CoroElide.cpp (whole but the
// -coro-elide-info-output-file debug log: FunctionElideInfo, CoroIdElider, CoroElidePass) and
// llvm/lib/Transforms/Coroutines/CoroAnnotationElide.cpp (whole: processCall, CoroAnnotationElidePass).
// Optimization remarks of both passes are not emitted (they only show with -pass-remarks*, which fails loudly).
import std;
import ir;
import irutil;
import instinfo;
import calls;
import gen_iids;
import gen_attrs;
import analyses;
import domtree;
import memloc;
import aa;
import bfi;
import misc_util;
import inline_function;
import lcg;
import cgscc;
import passmgr;
import flags;
import sroa;
import coro_base;
import coro_frame;

// collectPostSplitCoroIds
var ce_ids: i32[>..<];
var ce_suspend_switches: i32[>..<];
var ce_begins: i32[>..<];
var ce_allocs: i32[>..<];
var ce_resume: i32[>..<];
var ce_destroy: i32[>..<];
var ce_dead_owner: i32[>..<];    // BeginDeadMap: (coro.begin, dead) pairs, in insertion order
var ce_dead_inst: i32[>..<];
var ce_dead_keys: i32[>..<];     // the coro.begins with an entry

fn ce_collect(f: i32) {
    ce_ids.clear();
    ce_suspend_switches.clear();
    each_inst(f) { i =>
        if cor_iid(i) == IID_coro_id && cor_id_is_post_split(i) && cor_id_coroutine(i) != f { ce_ids.push(i); }
        if cor_iid(i) == IID_coro_suspend {
            let u = first_use(i);
            if u >= 0 && use_next(u) < 0 {
                let sw = uses[u].user;
                if is_inst(sw) && iop(sw) == OP_SWITCH && (nops(sw) - 2) / 2 == 2 { ce_suspend_switches.push(sw); }
            }
        }
    };
}

// CoroIdElider(CoroId, ...)
fn ce_elider_init(id: i32) {
    ce_begins.clear(); ce_allocs.clear(); ce_resume.clear(); ce_destroy.clear();
    ce_dead_owner.clear(); ce_dead_inst.clear(); ce_dead_keys.clear();
    var u = first_use(id);
    while u >= 0 {
        let us = uses[u].user;
        if cor_is_begin(us) { ce_begins.push(us); } else if cor_iid(us) == IID_coro_alloc { ce_allocs.push(us); }
        u = use_next(u);
    }
    for cb in ce_begins {
        var u2 = first_use(cb);
        while u2 >= 0 {
            let us = uses[u2].user;
            u2 = use_next(u2);
            // auto &CoroDeads = BeginDeadMap[CB]: an entry for every user
            var has = false;
            for k in ce_dead_keys { if k == cb { has = true; } }
            if !has { ce_dead_keys.push(cb); }
            let id2 = cor_iid(us);
            if id2 == IID_coro_subfn_addr {
                let x = cor_cint_s(cor_arg(us, 1));
                if x == COR_RESUME_INDEX { ce_resume.push(us); }
                else if x == COR_DESTROY_INDEX { ce_dead_owner.push(cb); ce_dead_inst.push(us); ce_destroy.push(us); }
                else { cor_fatal("unexpected coro.subfn.addr constant"); }
            } else if id2 == IID_coro_dead { ce_dead_owner.push(cb); ce_dead_inst.push(us); }
        }
    }
}

// replaceWithConstant(Value, Users)
fn ce_replace_with_constant(v: i32, users: const i32[:]) {
    for i in users {
        if is_dead(i) { continue; }
        var unsimp: i32[>..<] = [];
        let _ = mu_replace_and_recursively_simplify(i, v, unsimp);
    }
}

// removeTailCallAttribute(Frame, AA): operandReferences via AA.isNoAlias
fn ce_remove_tail_call_attribute(frame: i32) {
    let f = inst_func(frame);
    aa_begin(f);
    each_inst(f) { i =>
        if iop(i) == OP_CALL {
            let tk = insts[inst_of(i)].pred;
            if tk == 1 || tk == 2 {
                var refs = false;
                for k in nops(i) {
                    let o = op(i, k);
                    if o < 0 || types[vals[o].ty].kind != TK_PTR { continue; }
                    if aa_alias_simple(ml_before_or_after(o), ml_before_or_after(frame)).k as i64 != AR_NO { refs = true; break; }
                }
                if refs && tk != 2 { insts[inst_of(i)].pred = 0; }
            }
        }
    };
}

fn ce_first_non_alloca(f: i32) -> i32 {
    var i = block_first(func_entry(f));
    while i >= 0 && iop(i) == OP_ALLOCA { i = inst_next(i); }
    if i < 0 { fatal("internal: coro-elide: no terminator in the entry block"); }
    return i;
}

// elideHeapAllocations(FrameSize, FrameAlign)
fn ce_elide_heap_allocations(f: i32, size: i64, al: i64) {
    let ip = ce_first_non_alloca(f);
    for ca in ce_allocs { rauw(ca, c_false()); inst_erase_from_parent(ca); }
    let fty = ty_array(T_I8, size);
    let frame = create_inst(OP_ALLOCA, ty_ptr(0), [c_int(T_I32, 1)]);
    insts[inst_of(frame)].ty2 = fty;
    sr_set_inst_align(frame, al);
    inst_insert_before(frame, ip);
    let vf = create_inst(OP_BITCAST, T_PTR, [frame]);
    inst_insert_before(vf, ip);
    set_name(vf, "vFrame");
    for cb in ce_begins {
        cor_elide_coro_free(cb);
        rauw(cb, vf);
        inst_erase_from_parent(cb);
    }
    ce_remove_tail_call_attribute(frame);
}

// canCoroBeginEscape(CB, TIs)
fn ce_can_begin_escape(cb: i32, tis: const i32[:]) -> bool {
    var ndead: i64 = 0;
    for o in ce_dead_owner { if o == cb { ndead++; } }
    var limit = 32 * (1 + ndead);
    var wl: i32[>..<] = [];
    wl.push(inst_parent(cb));
    var visited = hm_new();
    for k in ce_dead_owner.len { if ce_dead_owner[k] == cb { hm_put(visited, (inst_parent(ce_dead_inst[k]) as i64) as u64, 1); } }
    var escaping = hm_new();
    var u = first_use(cb);
    while u >= 0 {
        let us = uses[u].user;
        u = use_next(u);
        let id = cor_iid(us);
        if id == IID_coro_free || id == IID_coro_subfn_addr || id == IID_coro_save { continue; }
        hm_put(escaping, (inst_parent(us) as i64) as u64, 1);
    }
    var pot = false;
    while wl.len > 0 {
        let bb = wl.pop();
        if hm_has(visited, (bb as i64) as u64) { continue; }
        hm_put(visited, (bb as i64) as u64, 1);
        if hm_has(escaping, (bb as i64) as u64) { pot = true; }
        var is_ti = false;
        for t in tis { if t == bb { is_ti = true; } }
        if is_ti {
            if iop(block_terminator(bb)) == OP_RET || pot { return true; }
            continue;
        }
        limit--;
        if limit == 0 { return true; }
        let t = block_terminator(bb);
        var ss = false;
        for s in ce_suspend_switches { if s == t { ss = true; } }
        if iop(t) == OP_SWITCH && ss { wl.push(term_succ(t, 1)); wl.push(term_succ(t, 2)); }
        else { for k in term_nsucc(t) { wl.push(term_succ(t, k)); } }
    }
    return false;
}

// lifetimeEligibleForElide
fn ce_lifetime_eligible(f: i32) -> bool {
    if ce_allocs.len == 0 { return false; }
    var tis: i32[>..<] = [];
    var b = func_first_block(f);
    while b >= 0 {
        let t = block_terminator(b);
        if term_nsucc(t) == 0 && iop(t) != OP_UNREACHABLE { tis.push(b); }
        b = block_next(b);
    }
    dt_get(f, DT_DOM);
    for cb in ce_begins {
        var has = false;
        for k in ce_dead_keys { if k == cb { has = true; } }
        if !has { return false; }
        var all = true;
        for t in tis {
            var any = false;
            for k in ce_dead_owner.len {
                if ce_dead_owner[k] == cb && dt_value_dominates_inst(ce_dead_inst[k], block_terminator(t)) { any = true; break; }
            }
            if !any { all = false; break; }
        }
        if all { continue; }
        if ce_can_begin_escape(cb, tis) { return false; }
    }
    return true;
}

// attemptElide
fn ce_attempt_elide(f: i32, id: i32) -> bool {
    let res = op(cor_id_raw_info(id), 0);
    let resume_c = op(res, COR_RESUME_INDEX);
    ce_replace_with_constant(resume_c, ce_resume);
    let eligible = ce_lifetime_eligible(f);
    let destroy_c = op(res, if eligible { COR_CLEANUP_INDEX } else { COR_DESTROY_INDEX });
    ce_replace_with_constant(destroy_c, ce_destroy);
    // getFrameLayout(Resume): dereferenceable / align of parameter 0
    let rf = cor_strip_casts_and_aliases(resume_c);
    let ps = alist_param(globs[glob_of(rf)].attrs, 0);
    let dr = aset_find(ps, AK_Dereferenceable);
    if eligible && dr >= 0 && attrs[dr].i1 != 0 {
        let al = aset_find(ps, AK_Alignment);
        let a = if al >= 0 { attrs[al].i1 as i64 } else { 1 };
        ce_elide_heap_allocations(f, attrs[dr].i1 as i64, a);
    }
    return true;
}

// CoroElidePass::run
fn coro_elide_run(fv: i32) -> u32 {
    cor_irb_reset();
    let m = cor_module_of(fv);
    if cor_module_fn(m, "llvm.coro.id") < 0 { return PA_ALL; }
    ce_collect(fv);
    if ce_ids.len == 0 { return PA_ALL; }
    cur_module = m;
    var ids: i32[>..<] = [];
    for x in ce_ids { ids.push(x); }
    var changed = false;
    for id in ids {
        ce_elider_init(id);
        if ce_attempt_elide(fv, id) { changed = true; }
    }
    return if changed { PA_NONE } else { PA_ALL };
}

// ---------------------------------------------------------------------------------------------
// CoroAnnotationElide

// processCall(CB, Caller, NewCallee, FrameSize, FrameAlign)
fn cae_process_call(cb: i32, caller: i32, ncallee: i32, size: i64, al: i64) {
    let ip = ce_first_non_alloca(caller);
    let fty = ty_array(T_I8, size);
    let frame = create_inst(OP_ALLOCA, ty_ptr(0), [c_int(T_I32, 1)]);
    insts[inst_of(frame)].ty2 = fty;
    sr_set_inst_align(frame, al);
    inst_insert_before(frame, ip);
    var opsv: i32[>..<] = [];
    for k in cb_nargs(cb) { opsv.push(cb_arg(cb, k)); }
    opsv.push(frame);
    let nfty = globs[glob_of(ncallee)].vty;
    var nc: i32 = -1;
    if cb_nbundles(cb) > 0 { cor_not_ported("coro-annotation-elide of a call with operand bundles"); }
    if iop(cb) == OP_CALL {
        opsv.push(ncallee);
        nc = create_inst(OP_CALL, ty_fn_ret(nfty), opsv);
        insts[inst_of(nc)].pred = insts[inst_of(cb)].pred;
    } else {
        opsv.push(invoke_normal_dest(cb));
        opsv.push(invoke_unwind_dest(cb));
        opsv.push(ncallee);
        nc = create_inst(OP_INVOKE, ty_fn_ret(nfty), opsv);
    }
    insts[inst_of(nc)].ty2 = nfty;
    inst_insert_before(nc, cb);
    insts[inst_of(nc)].cc = insts[inst_of(cb)].cc;
    insts[inst_of(nc)].attrs = insts[inst_of(cb)].attrs;
    inst_set_md(nc, 0, inst_get_md(cb, 0));
    cor_call_remove_fn_attr(nc, AK_CoroElideSafe);
    rauw(cb, nc);
    if inline_function(nc, false, true, false, false, false, -1) {
        inst_erase_from_parent(cb);
    } else {
        rauw(nc, cb);
        inst_erase_from_parent(nc);
    }
}

fn coro_annotation_elide_run_scc(c: i32) -> u32 {
    cor_irb_reset();
    if flag_given("coro-elide-branch-ratio") { cor_not_ported("-coro-elide-branch-ratio"); }
    var changed = false;
    var nodes: i32[>..<] = [];
    for k in lcg_scc_size(c) { nodes.push(lcg_scc_node(c, k)); }
    for n in nodes {
        let callee = lcg_fn(n);
        let m = cor_module_of(callee);
        cur_module = m;
        let ncallee = cor_module_fn(m, str(val_name(callee), ".noalloc"));
        if ncallee < 0 { continue; }
        var users: i32[>..<] = [];
        var u = first_use(callee);
        while u >= 0 {
            let us = uses[u].user;
            if is_callbase(us) && called_function(us) == callee { users.push(us); }
            u = use_next(u);
        }
        let pos = func_nargs(ncallee) - 1;
        let ps = alist_param(globs[glob_of(ncallee)].attrs, pos);
        let dr = aset_find(ps, AK_Dereferenceable);
        let size = if dr >= 0 { attrs[dr].i1 as i64 } else { 0 };
        let al = aset_find(ps, AK_Alignment);
        let fal = if al >= 0 { attrs[al].i1 as i64 } else { 1 };
        for cb in users {
            if is_dead(cb) { continue; }
            let caller = inst_func(cb);
            if cor_is_presplit(caller) && call_has_fn_attr(cb, AK_CoroElideSafe) {
                bfi_get(caller);
                let bf = bfi_freq(inst_parent(cb));
                let ef = bfi_freq(func_entry(caller));
                let ratio: f32 = 0.55;
                let minf = ((ef as f32) * ratio) as u64;
                if bf < minf { continue; }
                let cn = lcg_lookup(caller);
                let cc = if cn >= 0 { lcg_lookup_scc(cn) } else { -1 };
                cae_process_call(cb, caller, ncallee, size, fal);
                invalidate_function(caller, PA_NONE);
                changed = true;
                if cc >= 0 { let _ = cg_update_for_pass(cc, cn, false); }
            }
        }
    }
    return if changed { PA_NONE } else { PA_ALL };
}
