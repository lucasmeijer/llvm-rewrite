// The query side of llvm/lib/Transforms/IPO/Attributor.cpp: the isAssumedDead overloads, checkForAllUses /
// CallSites / Callees / Instructions / ReadWriteInstructions, getAssumedSimplified(Values), getAssumedConstant,
// translateArgumentToCallSiteContent, the AA:: helpers (isNoSyncInst, isValidInScope, isValidAtPosition,
// getWithType, combineOptionalValuesInAAValueLatice, isAssumedReadOnly / ReadNone) and
// llvm/lib/IR/AbstractCallSite.cpp (AbstractCallSite as `Acs`). The framework is attributor.goose.
//
// The checkForAll* helpers are generic functions taking a trailing block (the predicate, returning bool); they keep
// LLVM's interleaving of liveness checks and predicate calls. `uai` is UsedAssumedInformation.
import std;
import ir;
import irutil;
import calls;
import instinfo;
import gen_attrs;
import gen_iids;
import vt;
import pm;
import ipoutil;
import attributor;
import openmp_ki;
import attributor_aas;
import attributor_pi;
import simplifycfg;

let AA_INTRA: u8 = 1;
let AA_INTER: u8 = 2;
let AA_ANY: u8 = 3;

// ---------------------------------------------------------------------------------------------
// Liveness

// Attributor::isAssumedDead(const AbstractAttribute &AA, ...)
recursive fn atr_is_assumed_dead_aa(i: i32, lv: i32, uai: bool&, bb_only: bool, dep: u8) -> bool {
    if !at_use_liveness { return false; }
    let p = aas[i].pos;
    if !atr_fn_in_set(irp_anchor_scope(p)) { return false; }
    return atr_is_assumed_dead_irp(p, i, lv, uai, bb_only, dep);
}

// Attributor::isAssumedDead(const Use &U, ...)
recursive fn atr_is_assumed_dead_use(u: i32, q: i32, lv: i32, uai: bool&, bb_only: bool, dep: u8) -> bool {
    if !at_use_liveness { return false; }
    let user = uses[u].user;
    if !is_inst(user) { return atr_is_assumed_dead_irp(irp_value(uses[u].val), q, lv, uai, bb_only, dep); }
    let o = iop(user);
    if is_callbase(user) {
        if use_op_no(u) < cb_nargs(user) { return atr_is_assumed_dead_irp(irp_cs_argument(user, use_op_no(u)), q, lv, uai, bb_only, dep); }
    } else if o == OP_RET {
        return atr_is_assumed_dead_irp(irp_returned(inst_func(user)), q, lv, uai, bb_only, dep);
    } else if o == OP_PHI {
        let inc = phi_block(user, use_op_no(u));
        return atr_is_assumed_dead_inst(block_terminator(inc), q, lv, uai, bb_only, dep, false);
    } else if o == OP_STORE {
        if !bb_only && op(user, 1) != uses[u].val {
            let d = atr_get_aa(AAK_IS_DEAD, irp_inst(user), q, DEP_NONE);
            if d >= 0 && dead_is_removable_store(d) {
                if q >= 0 { atr_record_dependence(d, q, dep); }
                if !dead_is_known_removable_store(d) { uai = true; }
                return true;
            }
        }
    }
    return atr_is_assumed_dead_irp(irp_inst(user), q, lv, uai, bb_only, dep);
}

// Attributor::isAssumedDead(const Instruction &I, ...)
recursive fn atr_is_assumed_dead_inst(x: i32, q: i32, lv0: i32, uai: bool&, bb_only: bool, dep: u8, check_dead_store: bool) -> bool {
    if !at_use_liveness { return false; }
    if atr_is_manifest_added_block(inst_parent(x)) { return false; }
    let f = inst_func(x);
    let cb_ctx = if q >= 0 { aas[q].pos.ctx } else { -1 };   // QueryingAA->getCallBaseContext()
    var lv = lv0;
    if lv < 0 || irp_anchor_scope(aas[lv].pos) != f { lv = atr_get_aa(AAK_IS_DEAD, irp_function_ctx(f, cb_ctx), q, DEP_NONE); }
    if lv < 0 || q == lv { return false; }
    let dead = if bb_only { dead_is_assumed_dead_bb(lv, inst_parent(x)) } else { dead_is_assumed_dead_inst(lv, x) };
    if dead {
        if q >= 0 { atr_record_dependence(lv, q, dep); }
        if !dead_is_known_dead_inst(lv, x) { uai = true; }
        return true;
    }
    if bb_only { return false; }
    let d = atr_get_aa(AAK_IS_DEAD, irp_inst_ctx(x, cb_ctx), q, DEP_NONE);
    if d < 0 || q == d { return false; }
    if dead_is_assumed_dead(d) {
        if q >= 0 { atr_record_dependence(d, q, dep); }
        if !dead_is_known_dead(d) { uai = true; }
        return true;
    }
    if check_dead_store && iop(x) == OP_STORE && dead_is_removable_store(d) {
        if q >= 0 { atr_record_dependence(d, q, dep); }
        if !dead_is_known_dead(d) { uai = true; }
        return true;
    }
    return false;
}

// Attributor::isAssumedDead(const IRPosition &IRP, ...)
recursive fn atr_is_assumed_dead_irp(p: Irp, q: i32, lv: i32, uai: bool&, bb_only: bool, dep: u8) -> bool {
    if !at_use_liveness { return false; }
    let pk = irp_kind(p);
    if pk == IPK_FLOAT && is_constant(irp_assoc_value(p)) { return false; }
    let ctx = irp_ctx_i(p);
    if ctx >= 0 && atr_is_assumed_dead_inst(ctx, q, lv, uai, true, if bb_only { dep } else { DEP_OPTIONAL }, false) { return true; }
    if bb_only { return false; }
    var d: i32 = -1;
    if pk == IPK_CALL_SITE { d = atr_get_aa(AAK_IS_DEAD, irp_cs_returned(irp_assoc_value(p)), q, DEP_NONE); }
    else { d = atr_get_aa(AAK_IS_DEAD, p, q, DEP_NONE); }
    if d < 0 || q == d { return false; }
    if dead_is_assumed_dead(d) {
        if q >= 0 { atr_record_dependence(d, q, dep); }
        if !dead_is_known_dead(d) { uai = true; }
        return true;
    }
    return false;
}

// Attributor::isAssumedDead(const BasicBlock &BB, ...)
recursive fn atr_is_assumed_dead_bb(bb: i32, q: i32, lv0: i32, dep: u8) -> bool {
    if !at_use_liveness { return false; }
    let f = block_func(bb);
    var lv = lv0;
    if lv < 0 || irp_anchor_scope(aas[lv].pos) != f { lv = atr_get_aa(AAK_IS_DEAD, irp_function(f), q, DEP_NONE); }
    if lv < 0 || q == lv { return false; }
    if dead_is_assumed_dead_bb(lv, bb) {
        if q >= 0 { atr_record_dependence(lv, q, dep); }
        return true;
    }
    return false;
}

// ---------------------------------------------------------------------------------------------
// checkForAllInstructions / ReadWriteInstructions

// Attributor::checkForAllInstructions(Pred, Fn, QueryingAA, Opcodes, UAI, CheckBBLivenessOnly,
// CheckPotentiallyDead): false if there is no definition or the predicate failed
fn atr_check_fn_insts<F>(f: i32, q: i32, opcodes: const i64[:], uai: bool&, bb_only: bool, pot_dead: bool) -> bool {
    if f < 0 || func_is_decl(f) { return false; }
    var lv: i32 = -1;
    if pot_dead && q >= 0 { lv = atr_get_aa(AAK_IS_DEAD, irp_function(f), q, DEP_NONE); }
    for o in opcodes {
        let h = atr_op_vec(f, o);
        var j: i64 = 0;
        while j < av_len(h) {
            let x = av_geti(h, j);
            j += 1;
            if !pot_dead && atr_is_assumed_dead_irp(irp_inst(x), q, lv, uai, bb_only, DEP_OPTIONAL) { continue; }
            if !F(x) { return false; }
        }
    }
    return true;
}
// checkForAllInstructions with the querying AA's associated function
fn atr_check_insts<F>(q: i32, opcodes: const i64[:], uai: bool&, bb_only: bool, pot_dead: bool) -> bool {
    let f = irp_assoc_fn(aas[q].pos);
    if f < 0 || func_is_decl(f) { return false; }
    var lv: i32 = -1;
    if pot_dead { lv = atr_get_aa(AAK_IS_DEAD, irp_function(f), q, DEP_NONE); }
    for o in opcodes {
        let h = atr_op_vec(f, o);
        var j: i64 = 0;
        while j < av_len(h) {
            let x = av_geti(h, j);
            j += 1;
            if !pot_dead && atr_is_assumed_dead_irp(irp_inst(x), q, lv, uai, bb_only, DEP_OPTIONAL) { continue; }
            if !F(x) { return false; }
        }
    }
    return true;
}
// checkForAllCallLikeInstructions
fn atr_check_call_like<F>(q: i32, uai: bool&, bb_only: bool, pot_dead: bool) -> bool {
    let ops: i64[3] = [OP_INVOKE, OP_CALLBR, OP_CALL];
    return atr_check_insts(q, ops, uai, bb_only, pot_dead) { x => F(x) };
}
// checkForAllReadWriteInstructions
fn atr_check_rw_insts<F>(q: i32, uai: bool&) -> bool {
    let f = irp_assoc_fn(aas[q].pos);
    if f < 0 { return false; }
    let lv = atr_get_aa(AAK_IS_DEAD, irp_function(f), q, DEP_NONE);
    let fi = atr_fn_info(f);
    let h = at_fis[fi].rw;
    var j: i64 = 0;
    while j < av_len(h) {
        let x = av_geti(h, j);
        j += 1;
        if atr_is_assumed_dead_irp(irp_inst(x), q, lv, uai, false, DEP_OPTIONAL) { continue; }
        if !F(x) { return false; }
    }
    return true;
}

// ---------------------------------------------------------------------------------------------
// AbstractCallSite

// A direct/indirect call (enc = -1) or a callback call through a broker's !callback encoding (enc: a vector,
// enc[0] the broker operand of the callback callee, enc[1 + k] the broker operand passed as argument k, -1: none).
struct Acs { cb: i32, enc: i32 }
fn acs_none() -> Acs { Acs { cb: -1, enc: -1 } }
fn acs_md_int(m: i32, k: i64) -> i64 {
    if k >= mds[m].nops as i64 { return -1; }
    let o = md_op(m, k);
    if o < 0 || mds[o].kind != MK_VALUE { return -1; }
    let v = mds[o].extra;
    if vals[v].kind != VK_CINT { return -1; }
    return cint_sext(v);
}
// AbstractCallSite::getCallbackUses: pushes the use ids on at_stk
fn acs_callback_uses(cb: i32) {
    let callee = called_function(cb);
    if callee < 0 { return; }
    let md = func_get_md(callee, MDK_CALLBACK);
    if md < 0 { return; }
    for k in mds[md].nops as i64 {
        let idx = acs_md_int(md_op(md, k), 0);
        if idx >= 0 && idx < cb_nargs(cb) { at_stk.push((vals[cb].ops as i64) + idx); }
    }
}
fn atr_is_single_use_cast_cexpr(v: i32) -> bool {
    return vals[v].kind == VK_CEXPR && atr_num_uses(v) == 1 && is_cast_op(csts[vals[v].sub].op as i64);
}
// AbstractCallSite(const Use *U)
fn acs_from_use(use0: i32) -> Acs {
    var u = use0;
    var usr = uses[u].user;
    if !irp_is_call(usr) {
        if atr_is_single_use_cast_cexpr(usr) { u = first_use(usr); usr = uses[u].user; }
        if !irp_is_call(usr) { return acs_none(); }
    }
    if use_op_no(u) == nops(usr) - 1 { return Acs { cb: usr, enc: -1 }; }
    let callee = called_function(usr);
    if callee < 0 { return acs_none(); }
    let md = func_get_md(callee, MDK_CALLBACK);
    if md < 0 { return acs_none(); }
    let use_idx = use_op_no(u);
    var enc: i32 = -1;
    for k in mds[md].nops as i64 {
        let om = md_op(md, k);
        if acs_md_int(om, 0) != use_idx { continue; }
        enc = om;
        break;
    }
    if enc < 0 { return acs_none(); }
    let h = av_new();
    let ne = mds[enc].nops as i64;
    for k in ne - 1 { av_push(h, acs_md_int(enc, k)); }
    if !ty_fn_vararg(globs[glob_of(callee)].vty) { return Acs { cb: usr, enc: h }; }
    if acs_md_int(enc, ne - 1) == 0 { return Acs { cb: usr, enc: h }; }
    let na = cb_nargs(usr);
    for k in func_nargs(callee)..na { av_push(h, k); }
    return Acs { cb: usr, enc: h };
}
fn acs_is_callback(a: Acs) -> bool { a.enc >= 0 }
fn acs_num_args(a: Acs) -> i64 { if !acs_is_callback(a) { return cb_nargs(a.cb); } return av_len(a.enc) - 1; }
fn acs_arg_no(a: Acs, k: i64) -> i64 { if !acs_is_callback(a) { return k; } return av_get(a.enc, k + 1); }
fn acs_arg(a: Acs, k: i64) -> i32 {
    if !acs_is_callback(a) { return cb_arg(a.cb, k); }
    let n = av_get(a.enc, k + 1);
    return if n >= 0 { cb_arg(a.cb, n) } else { -1 };
}
fn acs_called_operand(a: Acs) -> i32 {
    if !acs_is_callback(a) { return cb_callee(a.cb); }
    return cb_arg(a.cb, av_get(a.enc, 0));
}
fn acs_called_function(a: Acs) -> i32 {
    let v = acs_called_operand(a);
    if v < 0 { return -1; }
    let f = atr_strip_pointer_casts(v);
    return if vals[f].kind == VK_FUNC { f } else { -1 };
}
// isCallee(U)
fn acs_is_callee(a: Acs, use0: i32) -> bool {
    if !acs_is_callback(a) { return use_op_no(use0) == nops(a.cb) - 1 && uses[use0].user == a.cb; }
    var u = use0;
    let usr = uses[u].user;
    if atr_is_single_use_cast_cexpr(usr) { u = first_use(usr); }
    if uses[u].user != a.cb { return false; }
    return use_op_no(u) == av_get(a.enc, 0);
}

// ---------------------------------------------------------------------------------------------
// checkForAllCallSites

// The abstract call sites of `f`: F(acs) is the predicate. False when the walk fails (not all call sites known,
// a non-call use, an argument type mismatch) or the predicate fails.
fn atr_check_call_sites_of<F>(f: i32, require_all: bool, q: i32, uai: bool&, pot_dead: bool) -> bool {
    if f < 0 { return false; }
    if require_all && !gv_has_local_linkage(f) { return false; }
    if !atr_virtual_uses_ok(f, q) { return false; }
    // the uses to visit (a blockaddress has no operands in LLVM 23: not a use of the function)
    let work = av_new();
    var u0 = first_use(f);
    while u0 >= 0 { if vals[uses[u0].user].kind != VK_BLOCKADDR { av_push(work, u0 as i64); } u0 = use_next(u0); }
    var j: i64 = 0;
    while j < av_len(work) {
        let cu = av_geti(work, j);
        j += 1;
        if !pot_dead && atr_is_assumed_dead_use(cu, q, -1, uai, true, DEP_OPTIONAL) { continue; }
        let user = uses[cu].user;
        if vals[user].kind == VK_CEXPR && is_cast_op(csts[vals[user].sub].op as i64) && ty_is_ptr(vals[user].ty as i32) {
            var x = first_use(user);
            while x >= 0 { av_push(work, x as i64); x = use_next(x); }
            continue;
        }
        let acs = acs_from_use(cu);
        if acs.cb < 0 { return false; }
        let eu = if acs_is_callback(acs) { vals[acs.cb].ops + (av_get(acs.enc, 0) as i32) } else { cu };
        if !acs_is_callee(acs, eu) {
            if !require_all { continue; }
            return false;
        }
        let n = min(acs_num_args(acs), func_nargs(f));
        for a in n {
            let o = acs_arg(acs, a);
            if o >= 0 && vals[func_arg(f, a)].ty != vals[o].ty { return false; }
        }
        if !F(acs) { return false; }
    }
    return true;
}
// checkForAllCallSites(Pred, QueryingAA, RequireAllCallSites, UAI): the querying AA's associated function
fn atr_check_call_sites<F>(q: i32, require_all: bool, uai: bool&) -> bool {
    let f = irp_assoc_fn(aas[q].pos);
    if f < 0 { return false; }
    return atr_check_call_sites_of(f, require_all, q, uai, false) { a => F(a) };
}

// checkForAllCallees: the possible callees of `cb` pushed on at_stk (false: unknown)
recursive fn atr_callees(q: i32, cb: i32) -> bool {
    let c = cb_callee(cb);
    if vals[c].kind == VK_FUNC { at_stk.push(c as i64); return true; }
    let e = atr_get_aa(AAK_CALL_EDGES, irp_cs_function(cb), q, DEP_OPTIONAL);
    if e < 0 || ce_has_unknown_callee(e) { return false; }
    let h = aas[e].h0;
    for k in av_len(h) { at_stk.push(av_get(h, k)); }
    return true;
}

// VirtualUseCallbacks (AAKernelInfoFunction's; OpenMPOpt is not ported, so there are none)
fn atr_virtual_uses_ok(v: i32, q: i32) -> bool { ki_virtual_uses_ok(v, q) }

// ---------------------------------------------------------------------------------------------
// AA:: helpers

// Value::stripPointerCasts (stripPointerCastsAndOffsets<PSK_ZeroIndices>)
fn atr_strip_pointer_casts(v0: i32) -> i32 {
    var v = v0;
    if !ty_is_ptr(vals[v].ty as i32) { return v; }
    let m = at_mark();
    at_stk.push(v as i64);
    loop {
        let o = opcode_of(v);
        if o == OP_GEP {
            var allz = true;
            for j in 1..nops(v) { let x = op(v, j); if !(vals[x].kind == VK_CINT && cint_is_zero(x)) { allz = false; break; } }
            if !allz { break; }
            v = op(v, 0);
        } else if o == OP_BITCAST || o == OP_ADDRSPACECAST {
            let nv = op(v, 0);
            if !ty_is_ptr(vals[nv].ty as i32) { break; }
            v = nv;
        } else if is_inst(v) && is_callbase(v) {
            let rv = returned_arg_operand(v);
            if rv < 0 { break; }
            v = rv;
        } else { break; }
        var seen = false;
        for j in m..at_stk.len { if at_stk[j] as i32 == v { seen = true; } }
        if seen { break; }
        at_stk.push(v as i64);
    }
    at_release(m);
    return v;
}

// AA::isValidInScope
fn atr_is_valid_in_scope(v: i32, scope: i32) -> bool {
    if is_constant(v) { return true; }
    if vals[v].kind == VK_INST { return inst_func(v) == scope; }
    if vals[v].kind == VK_ARG { return arg_parent(v) == scope; }
    return false;
}

// AA::isNoSyncInst
recursive fn atr_is_no_sync_inst(i: i32, q: i32) -> bool {
    if is_callbase(i) {
        if call_has_fn_attr(i, AK_NoSync) { return true; }
        if !call_has_fn_attr(i, AK_Convergent) && !inst_may_read_or_write_memory(i) { return true; }
        return atr_has_assumed(AK_NoSync, q, irp_cs_function(i), DEP_OPTIONAL);
    }
    if !inst_may_read_or_write_memory(i) { return true; }
    return !aa_is_non_relaxed_atomic(i);
}
// AANoSync::isNonRelaxedAtomic
fn aa_is_non_relaxed_atomic(i: i32) -> bool {
    let o = iop(i);
    let r = insts[inst_of(i)];
    if o == OP_FENCE { return !(r.ss >= 0 && sbytes(r.ss) == "singlethread"); }
    if o == OP_CMPXCHG { return r.ord != 2 || r.ord2 != 2; }
    if o == OP_ATOMICRMW || o == OP_STORE || o == OP_LOAD {
        if r.ord == 0 { return false; }   // not atomic
        return r.ord != 1 && r.ord != 2;
    }
    return false;
}

// ---------------------------------------------------------------------------------------------
// checkForAllUses

// The EquivalentUseCB kinds
let EQU_NONE: u8 = 0;
let EQU_POINTER_INFO: u8 = 1;      // AAPointerInfoFloating
let EQU_INSTANCE_INFO: u8 = 2;     // AAInstanceInfoImpl
let EQU_GLOBAL_VALUE_INFO: u8 = 3; // AAGlobalValueInfoFloating
let EQU_HEAP_TO_STACK: u8 = 4;     // AAHeapToStackFunction's UsesCheck

// Value::isDroppable (users that are llvm.assume / llvm.pseudoprobe)
fn atr_is_droppable(u: i32) -> bool {
    if !is_inst(u) { return false; }
    let id = inst_iid(u);
    return id == IID_assume || id == IID_pseudoprobe;
}

// Attributor::checkForAllUses. F(u) returns 0 (the predicate failed), 1 (ok) or 2 (ok, follow the user).
fn atr_check_uses<F>(q: i32, v: i32, bb_only: bool, dep: u8, ignore_droppable: bool, equiv: u8) -> bool {
    if !atr_virtual_uses_ok(v, q) { return false; }
    if is_constant_data(v) { return false; }
    if !has_uses(v) { return true; }
    let work = av_new();
    var x = first_use(v);
    while x >= 0 { av_push(work, x as i64); x = use_next(x); }
    let scope = irp_anchor_scope(aas[q].pos);
    let lv = if scope >= 0 { atr_get_aa(AAK_IS_DEAD, irp_function(scope), q, DEP_NONE) } else { -1 };
    let visited = ah_new_map();
    while av_len(work) > 0 {
        let u = av_pop(work) as i32;
        let user = uses[u].user;
        if (!is_inst(user) || iop(user) == OP_PHI) && !ah_add(visited, u as u64) { continue; }
        var uai = false;
        if atr_is_assumed_dead_use(u, q, lv, uai, bb_only, dep) { continue; }
        if ignore_droppable && atr_is_droppable(user) { continue; }
        if is_inst(user) && iop(user) == OP_STORE && use_op_no(u) == 0 {
            if !ah_add(visited, u as u64) { continue; }
            let m = at_mark();
            if atr_get_potential_copies_of_stored_value(user, q, uai, true) {
                let e = at_stk.len;
                for j in m..e {
                    let c = at_stk[j] as i32;
                    var y = first_use(c);
                    while y >= 0 {
                        if equiv != EQU_NONE && !atr_equivalent_use(equiv, q, u, y) { at_release(m); return false; }
                        av_push(work, y as i64);
                        y = use_next(y);
                    }
                }
                at_release(m);
                continue;
            }
            at_release(m);
        }
        let r = F(u);
        if r == 0 { return false; }
        if r == 2 {
            var y = first_use(user);
            while y >= 0 { av_push(work, y as i64); y = use_next(y); }
        }
    }
    return true;
}

recursive fn atr_equivalent_use(kind: u8, q: i32, old: i32, nu: i32) -> bool {
    if kind == EQU_INSTANCE_INFO {
        let si = uses[old].user;
        if is_inst(si) && iop(si) == OP_STORE {
            let ptr = atr_strip_pointer_casts(op(si, 1));
            if ((is_inst(ptr) && iop(ptr) == OP_ALLOCA) || atr_is_no_alias_call(ptr)) && atr_is_dynamically_unique(q, ptr) { return true; }
        }
        return false;
    }
    if kind == EQU_POINTER_INFO { return pi_equivalent_use(old, nu); }
    if kind == EQU_GLOBAL_VALUE_INFO { gvi_add_use(q, old); return true; }
    if kind == EQU_HEAP_TO_STACK { return h2s_equivalent_use(q, old); }
    atr_not_ported("checkForAllUses equivalence callbacks");
    return true;
}
// isNoAliasCall
fn atr_is_no_alias_call(v: i32) -> bool {
    if !irp_is_call(v) { return false; }
    if aset_has(alist_ret(insts[inst_of(v)].attrs), AK_NoAlias) { return true; }
    let f = called_function(v);
    return f >= 0 && aset_has(alist_ret(globs[glob_of(f)].attrs), AK_NoAlias);
}

// isAssumedReadOnlyOrReadNone: (assumed, known)
recursive fn atr_is_assumed_read_only_or_none(p: Irp, q: i32, require_read_none: bool) -> bool, bool {
    let ak = if require_read_none { AK_ReadNone } else { AK_ReadOnly };
    let ok, known, x = atr_has_assumed_ir_attr(ak, q, p, DEP_OPTIONAL, true);
    if ok { return true, known; }
    let k = irp_kind(p);
    if k == IPK_FUNCTION || k == IPK_CALL_SITE {
        let ml = atr_get_aa(AAK_MEM_LOCATION, p, q, DEP_NONE);
        if ml >= 0 && ml_is_assumed_read_none(aas[ml].s) {
            let kn = ml_is_known_read_none(aas[ml].s);
            if !kn { atr_record_dependence(ml, q, DEP_OPTIONAL); }
            return true, kn;
        }
    }
    let mb = atr_get_aa(AAK_MEM_BEHAVIOR, p, q, DEP_NONE);
    if mb >= 0 {
        let s = aas[mb].s;
        if bs_is_assumed(s, MB_NO_ACCESSES) || (!require_read_none && bs_is_assumed(s, MB_NO_WRITES)) {
            let kn = if require_read_none { bs_is_known(s, MB_NO_ACCESSES) } else { bs_is_known(s, MB_NO_WRITES) };
            if !kn { atr_record_dependence(mb, q, DEP_OPTIONAL); }
            return true, kn;
        }
    }
    return false, false;
}
recursive fn atr_is_assumed_read_only(p: Irp, q: i32) -> bool, bool { let a, k = atr_is_assumed_read_only_or_none(p, q, false); return a, k; }
recursive fn atr_is_assumed_read_none(p: Irp, q: i32) -> bool, bool { let a, k = atr_is_assumed_read_only_or_none(p, q, true); return a, k; }

// ---------------------------------------------------------------------------------------------
// SimplificationCallbacks: the callbacks are kinds. SCB_NULL returns nullptr (AAHeapToStack's).
let SCB_NULL: u8 = 0;
let SCB_FOLD_RUNTIME_CALL: u8 = 1;   // AAFoldRuntimeCallCallSiteReturned's
var at_simpl_cbs: u32 = 0;    // irp key -> vector of (kind << 32 | aa + 1)
fn atr_irp_key(p: Irp) -> u64 { ((p.enc as u64) << 54) | (atr_ctx_index(p.ctx) << 32) | (p.v as u64) }
fn atr_has_simplification_callback(p: Irp) -> bool {
    let h = ah_get(at_simpl_cbs, atr_irp_key(p), -1) as i32;
    return h >= 0 && av_len(h) > 0;
}
fn atr_register_simplification_callback(p: Irp, kind: u8, a: i32) {
    var h = ah_get(at_simpl_cbs, atr_irp_key(p), -1) as i32;
    if h < 0 { h = av_new(); ah_set(at_simpl_cbs, atr_irp_key(p), h as i64); }
    av_push(h, ((kind as i64) << 32) | ((a + 1) as i64));
}
// CB(IRP, AA, UsedAssumedInformation): -1 is nullptr, OV_NOVAL std::nullopt
fn atr_run_simplification_cb(e: i64, q: i32, uai: bool&) -> i32 {
    let kind = (e >> 32) as u8;
    if kind == SCB_NULL { return -1; }
    if kind == SCB_FOLD_RUNTIME_CALL { return frc_simplified(((e & 0xFFFFFFFF) - 1) as i32, q, uai); }
    atr_not_ported("simplification callbacks of OpenMPOpt");
    return -1;
}
