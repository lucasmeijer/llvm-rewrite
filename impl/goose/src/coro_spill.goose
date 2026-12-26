// Spill collection for CoroSplit. Ports llvm/lib/Transforms/Coroutines/SpillUtils.cpp (whole: AllocaUseVisitor,
// collectFrameAlloca, collectSpillsFromArgs, collectSpillsAndAllocasFromInsts, collectSpillsFromDbgInfo,
// sinkSpillUsesAfterCoroBegin, getSpillInsertionPt, isLocalAlloca, lowerNonLocalAlloca, splitBeforeCatchSwitch)
// and isManyPotentiallyReachableFromMany (llvm/lib/Analysis/CFG.cpp, the no-DT path it takes here).
//
// SpillInfo (a MapVector<Value *, SmallVector<Instruction *>>) is sp_defs (insertion order) plus a pool of
// (def index, user) pairs in push order. AllocaInfo is ai_* with the aliases in a pool (insertion order; LLVM
// iterates a DenseMap, pointer order, which only matters with two or more aliases).
import std;
import ir;
import irutil;
import instinfo;
import calls;
import gen_iids;
import gen_attrs;
import domtree;
import memloc;
import vt;
import dinfo;
import stdsort;
import coro_base;
import coro_shape;
import coro_sci;
import coro_frame;

var sp_defs: i32[>..<];
var sp_idx = hm_new();
var sp_u_def: i32[>..<];
var sp_u_inst: i32[>..<];

fn sp_clear() { sp_defs.clear(); hm_clear(sp_idx); sp_u_def.clear(); sp_u_inst.clear(); }
fn sp_add(def: i32, user: i32) {
    var k = hm_get(sp_idx, (def as i64) as u64, -1);
    if k < 0 { k = sp_defs.len; hm_put(sp_idx, (def as i64) as u64, k); sp_defs.push(def); }
    sp_u_def.push(k as i32);
    sp_u_inst.push(user);
}
// the users of sp_defs[k] in push order
fn sp_users(k: i64, out: i32[>..<]&) {
    out.clear();
    for j in sp_u_def.len { if sp_u_def[j] as i64 == k { out.push(sp_u_inst[j]); } }
}

var ai_allocas: i32[>..<];
var ai_maywrite: bool[>..<];
var ai_alias_owner: i32[>..<];
var ai_alias_inst: i32[>..<];
var ai_alias_off: i64[>..<];

fn ai_clear() { ai_allocas.clear(); ai_maywrite.clear(); ai_alias_owner.clear(); ai_alias_inst.clear(); ai_alias_off.clear(); }

// ---------------------------------------------------------------------------------------------
// AllocaUseVisitor

var av_wl_use: i32[>..<];
var av_wl_known: bool[>..<];
var av_wl_off: i64[>..<];
var av_visited = hm_new();
var av_users: i32[>..<];
var av_users_set = hm_new();
var av_lt_starts: i32[>..<];
var av_lt_start_bbs: i32[>..<];
var av_lt_end_bbs: i32[>..<];
var av_susp_bbs: i32[>..<];
var av_al_inst: i32[>..<];
var av_al_known: bool[>..<];
var av_al_off: i64[>..<];
var av_escaped: i32 = -1;
var av_maywrite: bool = false;
var av_use_lifetime: bool = true;
var av_live_set: bool = false;     // ShouldLiveOnFrame has a value
var av_live: bool = false;
var av_cur_use: i32 = -1;
var av_known: bool = true;
var av_off: i64 = 0;

fn av_enqueue_users(v: i32) {
    var u = first_use(v);
    while u >= 0 {
        if !hm_has(av_visited, (u as i64) as u64) {
            hm_put(av_visited, (u as i64) as u64, 1);
            av_wl_use.push(u); av_wl_known.push(av_known); av_wl_off.push(av_off);
        }
        u = use_next(u);
    }
}
fn av_dominated_by_begin(i: i32) -> bool { dt_value_dominates_inst(cs_begin, i) }
fn av_handle_may_write(i: i32) { if !av_dominated_by_begin(i) { av_maywrite = true; } }
fn av_used_after_begin(i: i32) -> bool {
    var u = first_use(i);
    while u >= 0 { if cor_dom_use(cs_begin, u) { return true; } u = use_next(u); }
    return false;
}
fn av_handle_alias(i: i32) {
    if av_dominated_by_begin(i) || !av_used_after_begin(i) { return; }
    var k: i64 = -1;
    for j in av_al_inst.len { if av_al_inst[j] == i { k = j; } }
    if !av_known {
        if k < 0 { av_al_inst.push(i); av_al_known.push(false); av_al_off.push(0); } else { av_al_known[k] = false; }
        return;
    }
    if k < 0 { av_al_inst.push(i); av_al_known.push(true); av_al_off.push(av_off); return; }
    if av_al_known[k] && av_al_off[k] != av_off { av_al_known[k] = false; }
}
fn av_is_mem_intrinsic(id: i64) -> bool {
    id == IID_memcpy || id == IID_memcpy_inline || id == IID_memmove || id == IID_memset || id == IID_memset_inline ||
    id == IID_experimental_memset_pattern
}
// IsSimpleStoreThenLoad
fn av_simple_store_then_load(si: i32) -> bool {
    let p = op(si, 1);
    if !is_inst(p) || iop(p) != OP_ALLOCA { return false; }
    var st: i32[>..<] = [];
    st.push(p);
    while st.len > 0 {
        let i = st.pop();
        var u = first_use(i);
        while u >= 0 {
            let us = uses[u].user;
            u = use_next(u);
            if iop(us) == OP_LOAD { av_enqueue_users(us); av_handle_alias(us); continue; }
            if iop(us) == OP_STORE && op(us, 1) == i { continue; }
            let id = cor_iid(us);
            if id == IID_lifetime_start || id == IID_lifetime_end { continue; }
            if iop(us) == OP_BITCAST { st.push(us); continue; }
            return false;
        }
    }
    return true;
}
fn av_visit_call_base(cb: i32) {
    let v = uses[av_cur_use].val;
    for k in cb_nargs(cb) {
        if cb_arg(cb, k) == v && cb_capture_info(cb, k) != 0 { av_escaped = cb; }
    }
    av_handle_may_write(cb);
}
fn av_visit(i: i32) {
    if !hm_has(av_users_set, (i as i64) as u64) { hm_put(av_users_set, (i as i64) as u64, 1); av_users.push(i); }
    let o = iop(i);
    if o == OP_PHI || o == OP_SELECT || o == OP_INSERTELEMENT || o == OP_INSERTVALUE {
        av_enqueue_users(i); av_handle_alias(i);
    } else if o == OP_CATCHPAD {
        av_live_set = true; av_live = false;
        av_wl_use.clear(); av_wl_known.clear(); av_wl_off.clear();
    } else if o == OP_STORE {
        av_handle_may_write(i);
        if op(i, 0) == uses[av_cur_use].val {
            if !av_simple_store_then_load(i) { av_escaped = i; }
        }
    } else if o == OP_BITCAST || o == OP_ADDRSPACECAST {
        av_enqueue_users(i); av_handle_alias(i);
    } else if o == OP_GEP {
        if has_uses(i) {
            if av_known {
                let ok, off = gep_accumulate_constant_offset(i);
                if ok { av_off = av_off + off; } else { av_known = false; av_off = 0; }
            }
            av_enqueue_users(i);
        }
        av_handle_alias(i);
    } else if o == OP_PTRTOINT {
        av_escaped = i;
    } else if o == OP_CALL && cor_iid(i) != 0 {
        let id = cor_iid(i);
        if av_is_mem_intrinsic(id) { av_handle_may_write(i); }
        else if id == IID_lifetime_start { av_lt_starts.push(i); av_lt_start_bbs.push(inst_parent(i)); }
        else if id == IID_lifetime_end {
            let bb = inst_parent(i);
            var seen = false;
            for x in av_lt_end_bbs { if x == bb { seen = true; } }
            if !seen { av_lt_end_bbs.push(bb); }
        } else if id == IID_fake_use { av_escaped = i; }
        else { av_visit_call_base(i); }
    } else if o == OP_CALL || o == OP_INVOKE || o == OP_CALLBR {
        av_visit_call_base(i);
    }
    if av_escaped >= 0 && !av_dominated_by_begin(av_escaped) { av_maywrite = true; }
}

// isManyPotentiallyReachableFromMany(Worklist, StopSet, ExclusionSet (non-empty), DT): no DT shortcut
fn av_reachable_many(wl0: const i32[:], stop: const i32[:], excl: const i32[:]) -> bool {
    var wl: i32[>..<] = [];
    for b in wl0 { wl.push(b); }
    var visited = hm_new();
    var limit: i64 = 32;
    while wl.len > 0 {
        let bb = wl.pop();
        if hm_has(visited, (bb as i64) as u64) { continue; }
        hm_put(visited, (bb as i64) as u64, 1);
        for s in stop { if s == bb { return true; } }
        var ex = false;
        for e in excl { if e == bb { ex = true; } }
        if ex { continue; }
        limit--;
        if limit == 0 { return true; }
        for k in block_nsucc(bb) { wl.push(block_succ(bb, k)); }
    }
    return false;
}

fn av_compute_live() -> bool {
    if av_use_lifetime && av_lt_starts.len > 0 {
        if av_lt_end_bbs.len == 0 { return true; }
        if av_reachable_many(av_lt_start_bbs, av_susp_bbs, av_lt_end_bbs) { return true; }
        if av_escaped >= 0 {
            for a in av_lt_starts {
                for b in av_lt_starts {
                    if sci_has_path_or_loop_crossing(inst_parent(a), inst_parent(b)) { return true; }
                }
            }
        }
        return false;
    }
    if av_escaped >= 0 { return true; }
    for u1 in av_users { for u2 in av_users { if sci_across(u1, u2) { return true; } } }
    return false;
}

// DominatorTree::dominates(Def, Use)
fn cor_dom_use(def: i32, u: i32) -> bool {
    let user = uses[u].user;
    if !is_inst(user) { return false; }
    if iop(user) == OP_PHI {
        let k = (u - vals[user].ops) as i64;
        let ubb = phi_block(user, k);
        // dominates(Def, BasicBlockEdge(IncomingBB, PHI block)): the def's block dominates the incoming block's end
        if !dt_has_node(DT_DOM, ubb) { return true; }
        let dbb = inst_parent(def);
        if dbb == ubb { return true; }
        return dt_inst_dominates_block(def, ubb);
    }
    return dt_value_dominates_inst(def, user);
}

// collectFrameAlloca(AI, Shape, Checker, Allocas, DT)
fn sp_collect_frame_alloca(ai: i32) {
    if cs_suspends.len == 0 { return; }
    if ai == cs_sw_promise && cs_abi == ABI_SWITCH { return; }
    if inst_get_md(ai, MDK_CORO_OUTSIDE_FRAME_C) >= 0 { return; }
    av_use_lifetime = cs_abi != ABI_ASYNC && cs_abi != ABI_RETCON && cs_abi != ABI_RETCON_ONCE;
    av_wl_use.clear(); av_wl_known.clear(); av_wl_off.clear(); hm_clear(av_visited);
    av_users.clear(); hm_clear(av_users_set);
    av_lt_starts.clear(); av_lt_start_bbs.clear(); av_lt_end_bbs.clear();
    av_susp_bbs.clear();
    for s in cs_suspends { av_susp_bbs.push(inst_parent(s)); }
    av_al_inst.clear(); av_al_known.clear(); av_al_off.clear();
    av_escaped = -1; av_maywrite = false; av_live_set = false; av_live = false;
    av_known = true; av_off = 0;
    av_enqueue_users(ai);
    while av_wl_use.len > 0 {
        let u = av_wl_use.pop();
        av_known = av_wl_known.pop();
        let off = av_wl_off.pop();
        if av_known { av_off = off; }
        av_cur_use = u;
        av_visit(uses[u].user);
    }
    if !av_live_set { av_live = av_compute_live(); av_live_set = true; }
    if !av_live { return; }
    for k in av_al_inst.len {
        if !av_al_known[k] { cor_fatal("Unable to handle an alias with unknown offset created before CoroBegin."); }
    }
    let idx = ai_allocas.len as i32;
    ai_allocas.push(ai);
    ai_maywrite.push(av_maywrite);
    for k in av_al_inst.len { ai_alias_owner.push(ai); ai_alias_inst.push(av_al_inst[k]); ai_alias_off.push(av_al_off[k]); }
}
let MDK_CORO_OUTSIDE_FRAME_C: i32 = 39;

// ---------------------------------------------------------------------------------------------
// coro.alloca.*

// isSuspendReachableFrom(From, VisitedOrFreeBBs)
fn sp_suspend_reachable_from(from: i32, visited: HMap&) -> bool {
    var st: i32[>..<] = [];
    var si: i64[>..<] = [];
    if hm_has(visited, (from as i64) as u64) { return false; }
    hm_put(visited, (from as i64) as u64, 1);
    if cor_is_suspend_block(from) { return true; }
    st.push(from); si.push(0);
    while st.len > 0 {
        let top = st.len - 1;
        let bb = st[top];
        if si[top] >= block_nsucc(bb) { st.pop(); si.pop(); continue; }
        let s = block_succ(bb, si[top]);
        si[top] = si[top] + 1;
        if hm_has(visited, (s as i64) as u64) { continue; }
        hm_put(visited, (s as i64) as u64, 1);
        if cor_is_suspend_block(s) { return true; }
        st.push(s); si.push(0);
    }
    return false;
}
// isLocalAlloca(AI)
fn sp_is_local_alloca(ai: i32) -> bool {
    var visited = hm_new();
    var u = first_use(ai);
    while u >= 0 {
        let us = uses[u].user;
        if cor_iid(us) == IID_coro_alloca_free { hm_put(visited, (inst_parent(us) as i64) as u64, 1); }
        u = use_next(u);
    }
    return !sp_suspend_reachable_from(inst_parent(ai), visited);
}
// lowerNonLocalAlloca(AI, Shape, DeadInsts)
fn sp_lower_non_local_alloca(ai: i32, dead: i32[>..<]&) -> i32 {
    irb_set_before(ai);
    let alloc = cs_emit_alloc(cor_arg(ai, 0));
    var us: i32[>..<] = [];
    var u = first_use(ai);
    while u >= 0 { us.push(uses[u].user); u = use_next(u); }
    for x in us {
        if cor_iid(x) == IID_coro_alloca_get { rauw(x, alloc); }
        else { irb_set_before(x); cs_emit_dealloc(alloc); }
        dead.push(x);
    }
    dead.push(ai);
    return alloc;
}

// ---------------------------------------------------------------------------------------------
// Spill collection

// collectSpillsFromArgs
fn sp_collect_from_args(f: i32) {
    for k in func_nargs(f) {
        let a = func_arg(f, k);
        var u = first_use(a);
        while u >= 0 {
            let us = uses[u].user;
            if sci_across(a, us) { sp_add(a, us); }
            u = use_next(u);
        }
    }
}

// collectSpillsAndAllocasFromInsts
fn sp_collect_from_insts(f: i32, dead: i32[>..<]&, local_allocas: i32[>..<]&) {
    var b = func_first_block(f);
    while b >= 0 {
        var i = block_first(b);
        while i >= 0 {
            let ni = inst_next(i);
            let id = cor_iid(i);
            if id == IID_coro_id || id == IID_coro_save || i == cs_begin { i = ni; continue; }
            if id == IID_coro_alloca_alloc {
                if sp_is_local_alloca(i) { local_allocas.push(i); i = ni; continue; }
                let alloc = sp_lower_non_local_alloca(i, dead);
                var u = first_use(alloc);
                while u >= 0 { let us = uses[u].user; if sci_across(alloc, us) { sp_add(alloc, us); } u = use_next(u); }
                i = ni;
                continue;
            }
            if id == IID_coro_alloca_get { i = ni; continue; }
            if iop(i) == OP_ALLOCA { sp_collect_frame_alloca(i); i = ni; continue; }
            var u = first_use(i);
            while u >= 0 {
                let us = uses[u].user;
                if sci_across(i, us) {
                    if vals[i].ty == T_TOKEN { cor_fatal("token definition is separated from the use by a suspend point"); }
                    sp_add(i, us);
                }
                u = use_next(u);
            }
            i = ni;
        }
        b = block_next(b);
    }
}

// collectSpillsFromDbgInfo: dbg.value records of spilled values whose instruction is across a suspend
fn sp_collect_from_dbg_info() {
    let n = sp_defs.len;
    for k in n {
        let v = sp_defs[k];
        var rs: i32[>..<] = [];
        find_dbg_values(v, rs);
        for r in rs {
            let mi = dbgrecs[r].owner;
            if mi >= 0 && sci_across(v, mi) { sp_add(v, mi); }
        }
    }
}

// sinkSpillUsesAfterCoroBegin
fn sp_sink_spill_uses_after_begin() {
    var to_move: i32[>..<] = [];
    var in_set = hm_new();
    var wl: i32[>..<] = [];
    let bb = inst_parent(cs_begin);
    fn collect(def: i32) {
        var u = first_use(def);
        while u >= 0 {
            let us = uses[u].user;
            u = use_next(u);
            if inst_parent(us) != bb || dt_value_dominates_inst(cs_begin, us) { continue; }
            if !hm_has(in_set, (us as i64) as u64) { hm_put(in_set, (us as i64) as u64, 1); to_move.push(us); wl.push(us); }
        }
    }
    for d in sp_defs { collect(d); }
    for a in ai_allocas { collect(a); }
    while wl.len > 0 {
        let d = wl.pop();
        var u = first_use(d);
        while u >= 0 {
            let us = uses[u].user;
            u = use_next(u);
            if dt_value_dominates_inst(cs_begin, us) { continue; }
            if !hm_has(in_set, (us as i64) as u64) { hm_put(in_set, (us as i64) as u64, 1); to_move.push(us); wl.push(us); }
        }
    }
    if to_move.len > 1 { cor_sort_by_dominance(to_move); }
    let ip = inst_next(cs_begin);
    for x in to_move { inst_move_before(x, ip); }
}
// llvm::sort(InsertionList, dominates): libstdc++ std::sort with a non-strict-weak comparator
fn cor_sort_by_dominance(xs: i32[>..<]&) {
    std_sort(xs, 0, xs.len) { a, b => dt_value_dominates_inst(a, b) };
}

// splitBeforeCatchSwitch(CatchSwitch)
fn sp_split_before_catchswitch(cs: i32) -> i32 {
    let cur = inst_parent(cs);
    let nb = split_block(cur, cs, "");
    inst_erase_from_parent(block_terminator(cur));
    let cp = cf_new_cleanuppad(cf_parent_pad(cs), "", cur);
    return cf_new_cleanupret(cp, nb, cur);
}

// getSpillInsertionPt(Shape, Def, DT): (block, position or -1 = end, head bit)
fn sp_spill_insertion_pt(def: i32) -> i32, i32, bool {
    if is_arg(def) {
        cor_fn_remove_param_attr(cs_f, args_no[vals[def].sub] as i64, AK_Captures);
        return cs_insert_pt_after_frame_ptr();
    }
    if cor_is_any_suspend(def) {
        let s = cor_single_succ(inst_parent(def));
        return s, first_non_phi(s), true;
    }
    if !dt_value_dominates_inst(cs_begin, def) { return cs_insert_pt_after_frame_ptr(); }
    if iop(def) == OP_INVOKE {
        let nb = cf_split_edge(inst_parent(def), invoke_normal_dest(def));
        return nb, block_terminator(nb), false;
    }
    if iop(def) == OP_PHI {
        let db = inst_parent(def);
        let t = block_terminator(db);
        if iop(t) == OP_CATCHSWITCH {
            let cr = sp_split_before_catchswitch(t);
            return inst_parent(cr), cr, false;
        }
        return db, first_insertion_pt_cor(db), true;
    }
    return inst_parent(def), inst_next(def), false;
}
