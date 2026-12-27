// AAIsDead (AAIsDeadValueImpl, AAIsDeadFloating, AAIsDeadArgument, AAIsDeadCallSiteArgument,
// AAIsDeadCallSiteReturned, AAIsDeadReturned, AAIsDeadFunction with identifyAliveSuccessors) and
// AAUndefinedBehavior: a port of their parts of llvm/lib/Transforms/IPO/AttributorAttributes.cpp.
import std;
import ir;
import irutil;
import calls;
import instinfo;
import gen_attrs;
import gen_iids;
import vt;
import local;
import cfgutil;
import ipoutil;
import attributor;
import openmp_aas;
import openmp_ed;
import attributor_query;
import attributor_aas;
import attributor_fn;

let DEAD_HAS_NO_EFFECT: u64 = 1;
let DEAD_IS_REMOVABLE: u64 = 2;
let DEAD_IS_DEAD: u64 = 3;

// AAIsDeadFunction's state (aas[i].x); AAIsDeadFloating keeps PotentialCopies in h0 and
// AAIsDeadCallSiteReturned's IsAssumedSideEffectFree in b0.
struct DFE { tbe: i32, tbe_set: u32, dead_ends: i32, de_set: u32, live_edges: u32, live_blocks: u32, nlive: i64 }
var dfes: DFE[>..];

fn dead_is_fn(i: i32) -> bool { let pk = aas[i].pk; return pk == IPK_FUNCTION || pk == IPK_CALL_SITE; }
fn dead_edge_key(from: i32, to: i32) -> u64 { ((from as u64) << 32) | (to as u64) }
fn dead_live(i: i32, bb: i32) -> bool { ah_has(dfes[aas[i].x].live_blocks, bb as u64) }

// ---------------------------------------------------------------------------------------------
// The AAIsDead interface

fn dead_is_assumed_dead(i: i32) -> bool {
    if dead_is_fn(i) { return false; }
    let r = bs_is_assumed(aas[i].s, DEAD_IS_DEAD);
    if aas[i].pk == IPK_CS_RETURNED { return r && aas[i].b0; }
    return r;
}
fn dead_is_known_dead(i: i32) -> bool {
    if dead_is_fn(i) { return false; }
    return bs_is_known(aas[i].s, DEAD_IS_DEAD);
}
fn dead_is_assumed_dead_bb(i: i32, bb: i32) -> bool {
    if !dead_is_fn(i) { return false; }
    if aas[i].s.assumed == 0 { return false; }
    return !dead_live(i, bb);
}
fn dead_is_assumed_dead_inst(i: i32, x: i32) -> bool {
    if !dead_is_fn(i) { return x == irp_ctx_i(aas[i].pos) && dead_is_assumed_dead(i); }
    if aas[i].s.assumed == 0 { return false; }
    let e = dfes[aas[i].x];
    if !ah_has(e.live_blocks, inst_parent(x) as u64) { return true; }
    var p = inst_prev(x);
    while p >= 0 {
        if ah_has(e.de_set, p as u64) || ah_has(e.tbe_set, p as u64) { return true; }
        p = inst_prev(p);
    }
    return false;
}
fn dead_is_known_dead_inst(i: i32, x: i32) -> bool {
    if !dead_is_fn(i) { return dead_is_assumed_dead_inst(i, x) && dead_is_known_dead(i); }
    return aas[i].s.known != 0 && dead_is_assumed_dead_inst(i, x);
}
fn dead_is_removable_store(i: i32) -> bool {
    if dead_is_fn(i) { return false; }
    let pk = aas[i].pk;
    if pk != IPK_FLOAT && pk != IPK_ARGUMENT && pk != IPK_CS_RETURNED { return false; }
    let v = irp_assoc_value(aas[i].pos);
    return bs_is_assumed(aas[i].s, DEAD_IS_REMOVABLE) && is_inst(v) && iop(v) == OP_STORE;
}
fn dead_is_known_removable_store(i: i32) -> bool { dead_is_removable_store(i) && bs_is_known(aas[i].s, DEAD_IS_REMOVABLE) }
fn dead_is_edge_dead(i: i32, from: i32, to: i32) -> bool {
    if !dead_is_fn(i) { return false; }
    return aa_is_valid(i) && !ah_has(dfes[aas[i].x].live_edges, dead_edge_key(from, to));
}
fn dead_may_catch_asynchronous_exceptions(f: i32) -> bool {
    return globs[glob_of(f)].has_personality != 0 && !cu_can_simplify_invoke_no_unwind(f);
}

// ---------------------------------------------------------------------------------------------
// AAIsDeadValueImpl

// areAllUsesAssumedDead
recursive fn dead_are_all_uses_assumed_dead(i: i32, v: i32) -> bool {
    if ty_kind(vals[v].ty) == TK_VOID || !has_uses(v) { return true; }
    if !is_constant(v) {
        if is_inst(v) && !atr_is_run_on(inst_func(v)) { return false; }
        var uai = false;
        let c = atr_get_assumed_constant(irp_value(v), i, uai);
        if c == OV_NOVAL || c >= 0 { return true; }
    }
    return atr_check_uses(i, v, false, DEP_REQUIRED, false, EQU_NONE) { u => 0 };
}
// isAssumedSideEffectFree
recursive fn dead_is_assumed_side_effect_free(i: i32, x: i32) -> bool {
    if x < 0 || atr_would_be_trivially_dead(x) { return true; }
    if !is_terminator(x) && !inst_may_have_side_effects(x) { return true; }
    if !is_callbase(x) || atr_is_intrinsic_inst(x) { return false; }
    let cpos = irp_cs_function(x);
    if !atr_has_assumed(AK_NoUnwind, i, cpos, DEP_OPTIONAL) { return false; }
    let ro, kn = atr_is_assumed_read_only(cpos, i);
    return ro;
}

recursive fn dead_initialize(i: i32) {
    let pk = aas[i].pk;
    if pk == IPK_FUNCTION || pk == IPK_CALL_SITE {
        if pk == IPK_CALL_SITE { atr_fatal("internal: AAIsDead for a call site"); }
        aas[i].x = dfes.len as i32;
        let a = av_new();
        let b = av_new();
        dfes.push(DFE { tbe: a, tbe_set: ah_new_map(), dead_ends: b, de_set: ah_new_map(), live_edges: ah_new_map(), live_blocks: ah_new_map(), nlive: 0 });
        dead_fn_initialize(i);
        return;
    }
    let pc = av_new();
    aas[i].h0 = pc;
    let v = irp_assoc_value(aas[i].pos);
    if pk == IPK_CS_ARGUMENT || pk == IPK_RETURNED {
        if pk == IPK_CS_ARGUMENT && is_undef_or_poison(v) { aa_pessimistic(i); }
        return;
    }
    // AAIsDeadFloating::initialize (also the argument and call site returned positions)
    if is_undef_or_poison(v) { aa_pessimistic(i); return; }
    let x = if is_inst(v) { v } else { -1 };
    if !dead_is_assumed_side_effect_free(i, x) {
        if !(x >= 0 && (iop(x) == OP_STORE || iop(x) == OP_FENCE)) { aa_pessimistic(i); }
        else { aa_remove_assumed(i, DEAD_HAS_NO_EFFECT); }
    }
    if pk == IPK_CS_RETURNED {
        aas[i].b0 = dead_is_assumed_side_effect_free(i, irp_ctx_i(aas[i].pos));
    }
}

// AAIsDeadFloating::isDeadStore; with assume_only (a vector) collects the assume-only users of the copies
recursive fn dead_is_dead_store(i: i32, si: i32, assume_only: i32) -> bool {
    if inst_is_volatile(si) { return false; }
    var uai = false;
    let pc = aas[i].h0;
    if assume_only < 0 {
        av_clear(pc);
        let m = at_mark();
        let ok = atr_get_potential_copies_of_stored_value(si, i, uai, false);
        for j in m..at_stk.len { av_insert(pc, at_stk[j]); }
        at_release(m);
        if !ok { return false; }
    }
    var j: i64 = 0;
    while j < av_len(pc) {
        let v = av_geti(pc, j);
        j += 1;
        if atr_is_assumed_dead_irp(irp_value(v), i, -1, uai, false, DEP_OPTIONAL) { continue; }
        if is_inst(v) && iop(v) == OP_LOAD {
            var all = true;
            var u = first_use(v);
            while u >= 0 {
                let user = uses[u].user;
                if atr_is_only_used_by_assume(user) {
                    if assume_only >= 0 { av_insert(assume_only, user as i64); }
                } else if !atr_is_assumed_dead_use(u, i, -1, uai, false, DEP_OPTIONAL) { all = false; break; }
                u = use_next(u);
            }
            if all { continue; }
        }
        return false;
    }
    return true;
}

recursive fn dead_update(i: i32) -> bool {
    let pk = aas[i].pk;
    if pk == IPK_FUNCTION { return dead_fn_update(i); }
    if pk == IPK_CALL_SITE { return aa_pessimistic(i); }
    let p = aas[i].pos;
    if pk == IPK_CS_ARGUMENT {
        let arg = irp_assoc_arg(p);
        if arg < 0 { return aa_pessimistic(i); }
        let o = atr_get_aa(AAK_IS_DEAD, irp_argument(arg), i, DEP_REQUIRED);
        if o < 0 { return aa_pessimistic(i); }
        return aa_clamp(i, aas[o].s);
    }
    if pk == IPK_RETURNED {
        var uai = false;
        let rops: i64[1] = [OP_RET];
        atr_check_insts(i, rops, uai, false, false) { x => true };
        let ok = atr_check_call_sites(i, true, uai) { acs => !acs_is_callback(acs) && dead_are_all_uses_assumed_dead(i, acs.cb) };
        if !ok { return aa_pessimistic(i); }
        return false;
    }
    if pk == IPK_CS_RETURNED {
        var changed = false;
        if aas[i].b0 && !dead_is_assumed_side_effect_free(i, irp_ctx_i(p)) { aas[i].b0 = false; changed = true; }
        if !dead_are_all_uses_assumed_dead(i, irp_assoc_value(p)) { return aa_pessimistic(i); }
        return changed;
    }
    // AAIsDeadFloating::updateImpl (also arguments)
    let v = irp_assoc_value(p);
    let x = if is_inst(v) { v } else { -1 };
    if x >= 0 && iop(x) == OP_STORE {
        if !dead_is_dead_store(i, x, -1) { return aa_pessimistic(i); }
    } else if x >= 0 && iop(x) == OP_FENCE {
        // isDeadFence: an AAExecutionDomain exists only if OpenMPOpt created it
        let ed = atr_lookup(AAK_EXECUTION_DOMAIN, irp_function(inst_func(x)), i, DEP_NONE, false);
        if ed < 0 || !ed_is_no_op_fence(ed, x) { return aa_pessimistic(i); }
        atr_record_dependence(ed, i, DEP_OPTIONAL);
    } else {
        if !dead_is_assumed_side_effect_free(i, x) { return aa_pessimistic(i); }
        if !dead_are_all_uses_assumed_dead(i, v) { return aa_pessimistic(i); }
    }
    return false;
}

recursive fn dead_manifest(i: i32) -> bool {
    let pk = aas[i].pk;
    let p = aas[i].pos;
    if pk == IPK_FUNCTION { return dead_fn_manifest(i); }
    if pk == IPK_CS_ARGUMENT {
        let u = p.v;
        let uv = c_undef(vals[uses[u].val].ty as i32);
        return atr_change_use_after_manifest(u, uv);
    }
    if pk == IPK_RETURNED {
        var any = false;
        let uv = c_undef(ty_fn_ret(globs[glob_of(irp_assoc_fn(p))].vty));
        var uai = false;
        let rops: i64[1] = [OP_RET];
        atr_check_insts(i, rops, uai, false, false) { ri =>
            if !is_undef_or_poison(op(ri, 0)) { if atr_change_use_after_manifest(vals[ri].ops, uv) { any = true; } }
            true
        };
        return any;
    }
    if pk == IPK_ARGUMENT {
        // AAIsDeadArgument::manifest
        let arg = irp_assoc_arg(p);
        if atr_is_valid_function_signature_rewrite(arg, -1) {
            if atr_register_function_signature_rewrite(arg, -1, ARI_NONE, i, -1, -1) { return true; }
        }
        return false;
    }
    // AAIsDeadFloating::manifest (also the call site returned position)
    let v = irp_assoc_value(p);
    if is_inst(v) {
        if iop(v) == OP_STORE {
            let assume_only = av_new();
            if !dead_is_dead_store(i, v, assume_only) { atr_fatal("internal: store was assumed to be dead"); }
            atr_delete_inst_after_manifest(v);
            var k: i64 = 0;
            while k < av_len(assume_only) {
                let aoi = av_geti(assume_only, k);
                k += 1;
                var u = first_use(aoi);
                while u >= 0 { av_insert(assume_only, uses[u].user as i64); u = use_next(u); }
                atr_delete_inst_after_manifest(aoi);
            }
            return true;
        }
        if iop(v) == OP_FENCE { atr_delete_inst_after_manifest(v); return true; }
        if dead_is_assumed_side_effect_free(i, v) && !is_terminator(v) { atr_delete_inst_after_manifest(v); return true; }
    }
    return false;
}

// ---------------------------------------------------------------------------------------------
// AAIsDeadFunction

recursive fn dead_fn_initialize(i: i32) {
    let f = irp_anchor_scope(aas[i].pos);
    if !dead_fn_is_assumed_dead_internal_function(i) {
        dead_fn_insert_explore(i, block_first(func_entry(f)));
        dead_fn_assume_live(i, func_entry(f));
    }
}
fn dead_fn_insert_explore(i: i32, x: i32) -> bool {
    let e = aas[i].x;
    if !ah_add(dfes[e].tbe_set, x as u64) { return false; }
    av_push(dfes[e].tbe, x as i64);
    return true;
}
fn dead_fn_insert_dead_end(i: i32, x: i32) -> bool {
    let e = aas[i].x;
    if !ah_add(dfes[e].de_set, x as u64) { return false; }
    av_push(dfes[e].dead_ends, x as i64);
    return true;
}
// isAssumedDeadInternalFunction
recursive fn dead_fn_is_assumed_dead_internal_function(i: i32) -> bool {
    if !gv_has_local_linkage(irp_anchor_scope(aas[i].pos)) { return false; }
    var uai = false;
    return atr_check_call_sites(i, true, uai) { acs => false };
}
// assumeLive
recursive fn dead_fn_assume_live(i: i32, bb: i32) -> bool {
    let e = aas[i].x;
    if !ah_add(dfes[e].live_blocks, bb as u64) { return false; }
    dfes[e].nlive += 1;
    var x = block_first(bb);
    while x >= 0 {
        if is_callbase(x) {
            let f = cb_callee(x);
            if vals[f].kind == VK_FUNC && gv_has_local_linkage(f) { atr_mark_live_internal_function(f); }
        }
        x = inst_next(x);
    }
    return true;
}
// Attributor::markLiveInternalFunction
recursive fn atr_mark_live_internal_function(f: i32) {
    if at_default_init_live_internals { atr_identify_default_abstract_attributes(f); }
    if at_omp_init_callback { omp_register_aas_for_function(f); }
}

// identifyAliveSuccessors for calls (pushes the alive instructions on at_stk): true if assumed information was used
recursive fn dead_alive_successors_call(i: i32, cb: i32) -> bool {
    let nr, known, x = atr_has_assumed_ir_attr(AK_NoReturn, i, irp_cs_function(cb), DEP_OPTIONAL, false);
    if nr { return !known; }
    if is_terminator(cb) { at_stk.push(block_first(term_succ(cb, 0)) as i64); }
    else { at_stk.push(inst_next(cb) as i64); }
    return false;
}
recursive fn dead_alive_successors_invoke(i: i32, ii: i32) -> bool {
    var uai = dead_alive_successors_call(i, ii);
    if dead_may_catch_asynchronous_exceptions(inst_func(ii)) {
        at_stk.push(block_first(invoke_unwind_dest(ii)) as i64);
    } else {
        let nu, known, x = atr_has_assumed_ir_attr(AK_NoUnwind, i, irp_cs_function(ii), DEP_OPTIONAL, false);
        if nu { if !known { uai = true; } }
        else { at_stk.push(block_first(invoke_unwind_dest(ii)) as i64); }
    }
    return uai;
}
recursive fn dead_alive_successors_condbr(i: i32, br: i32) -> bool {
    var uai = false;
    let c = atr_get_assumed_constant(irp_value(op(br, 0)), i, uai);
    if c == OV_NOVAL || (c >= 0 && is_undef_or_poison(c)) {
        // no value yet: assume no successor is alive
    } else if c >= 0 && vals[c].kind == VK_CINT {
        at_stk.push(block_first(term_succ(br, (1 - (cint_lo(c) as i64)))) as i64);
    } else {
        at_stk.push(block_first(term_succ(br, 0)) as i64);
        at_stk.push(block_first(term_succ(br, 1)) as i64);
        uai = false;
    }
    return uai;
}
fn dead_push_all_succs(x: i32) {
    let n = term_nsucc(x);
    for k in n { at_stk.push(block_first(term_succ(x, k)) as i64); }
}
recursive fn dead_alive_successors_switch(i: i32, sw: i32) -> bool {
    var uai = false;
    let m = at_mark();
    if !atr_get_assumed_simplified_values(irp_value(op(sw, 0)), i, AA_ANY, uai, true) {
        at_release(m);
        dead_push_all_succs(sw);
        return false;
    }
    let nv = (at_stk.len - m) / 2;
    if nv == 0 || (nv == 1 && is_undef_or_poison(at_stk[m] as i32)) { at_release(m); return uai; }
    let ty = vals[op(sw, 0)].ty as i32;
    let consts = av_new();
    for j in nv {
        let c = atr_get_with_type(at_stk[m + 2 * j] as i32, ty);
        if c < 0 || vals[c].kind != VK_CINT { at_release(m); dead_push_all_succs(sw); return uai; }
        av_insert(consts, c as i64);
    }
    at_release(m);
    var matched: i64 = 0;
    let nc = (nops(sw) - 2) / 2;
    for k in nc {
        let cv = op(sw, 2 + 2 * k);
        if av_has(consts, cv as i64) {
            matched += 1;
            at_stk.push(block_first(term_succ(sw, k + 1)) as i64);
        }
    }
    if matched < av_len(consts) { at_stk.push(block_first(term_succ(sw, 0)) as i64); }
    return uai;
}

// AAIsDeadFunction::updateImpl
recursive fn dead_fn_update(i: i32) -> bool {
    var change = false;
    let e = aas[i].x;
    let f = irp_anchor_scope(aas[i].pos);
    if dfes[e].nlive == 0 {
        if dead_fn_is_assumed_dead_internal_function(i) { return false; }
        dead_fn_insert_explore(i, block_first(func_entry(f)));
        dead_fn_assume_live(i, func_entry(f));
        change = true;
    }
    let work = av_dup(dfes[e].tbe);
    let new_tbe = av_new();
    let new_tbe_set = ah_new_map();
    while av_len(work) > 0 {
        var x = av_pop(work) as i32;
        while !is_terminator(x) && !is_callbase(x) { x = inst_next(x); }
        let m = at_mark();
        var uai = false;
        let o = iop(x);
        if o == OP_CALL { uai = dead_alive_successors_call(i, x); }
        else if o == OP_INVOKE { uai = dead_alive_successors_invoke(i, x); }
        else if o == OP_BR { at_stk.push(block_first(term_succ(x, 0)) as i64); }
        else if o == OP_CONDBR { uai = dead_alive_successors_condbr(i, x); }
        else if o == OP_SWITCH { uai = dead_alive_successors_switch(i, x); }
        else { dead_push_all_succs(x); }
        let nalive = at_stk.len - m;
        if uai {
            if ah_add(new_tbe_set, x as u64) { av_push(new_tbe, x as i64); }
        } else if nalive == 0 || (is_terminator(x) && nalive < term_nsucc(x)) {
            if dead_fn_insert_dead_end(i, x) { change = true; }
        }
        var j = m;
        while j < m + nalive {
            let a = at_stk[j] as i32;
            j += 1;
            if !is_terminator(x) {
                av_push(work, a as i64);
            } else {
                if ah_add(dfes[e].live_edges, dead_edge_key(inst_parent(x), inst_parent(a))) { change = true; }
                if dead_fn_assume_live(i, inst_parent(a)) { av_push(work, a as i64); }
            }
        }
        at_release(m);
    }
    var differ = av_len(new_tbe) != av_len(dfes[e].tbe);
    if !differ { for k in av_len(new_tbe) { if !ah_has(dfes[e].tbe_set, av_get(new_tbe, k) as u64) { differ = true; break; } } }
    if differ {
        change = true;
        dfes[e].tbe = new_tbe;
        dfes[e].tbe_set = new_tbe_set;
    }
    if av_len(dfes[e].tbe) == 0 && func_block_count(f) == dfes[e].nlive {
        var all = true;
        let de = dfes[e].dead_ends;
        for k in av_len(de) { let d = av_geti(de, k); if !(is_terminator(d) && term_nsucc(d) == 0) { all = false; break; } }
        if all { return aa_pessimistic(i); }
    }
    return change;
}

// AAIsDeadFunction::manifest
recursive fn dead_fn_manifest(i: i32) -> bool {
    var changed = false;
    let f = irp_anchor_scope(aas[i].pos);
    let e = aas[i].x;
    if dfes[e].nlive == 0 { atr_delete_fn_after_manifest(f); return true; }
    let invoke2call = !dead_may_catch_asynchronous_exceptions(f);
    let tbe = dfes[e].tbe;
    for k in av_len(tbe) { dead_fn_insert_dead_end(i, av_geti(tbe, k)); }
    let de = dfes[e].dead_ends;
    for k in av_len(de) {
        let d = av_geti(de, k);
        if !is_callbase(d) { continue; }
        let may_return = !atr_has_assumed(AK_NoReturn, i, irp_cs_function(d), DEP_OPTIONAL);
        if may_return && (!invoke2call || iop(d) != OP_INVOKE) { continue; }
        if iop(d) == OP_INVOKE { atr_register_invoke_with_dead_successor(d); }
        else { atr_change_to_unreachable_after_manifest(inst_next(d)); }
        changed = true;
    }
    var bb = func_first_block(f);
    while bb >= 0 {
        if !dead_live(i, bb) { atr_delete_block_after_manifest(bb); changed = true; }
        bb = block_next(bb);
    }
    return changed;
}

// isa<IntrinsicInst>: a CallInst (not an invoke) whose called function's name starts with "llvm." (Function::isIntrinsic)
fn atr_is_intrinsic_inst(x: i32) -> bool {
    if iop(x) != OP_CALL { return false; }
    let f = called_function(x);
    return f >= 0 && starts_with(val_name(f), "llvm.");
}

// wouldInstructionBeTriviallyDead(I) without a TargetLibraryInfo
fn atr_would_be_trivially_dead(x: i32) -> bool {
    let s = local_have_tli;
    local_have_tli = false;
    let r = would_be_trivially_dead(x);
    local_have_tli = s;
    return r;
}
