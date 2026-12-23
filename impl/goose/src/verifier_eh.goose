// The IR Verifier: the funclet EH instructions. Port of visitEHPadPredecessors (the catchpad / cleanuppad /
// catchswitch part), visitCatchPadInst, visitCatchReturnInst, visitCleanupPadInst, visitFuncletPadInst,
// visitCatchSwitchInst, visitCleanupReturnInst and verifySiblingFuncletUnwinds (llvm/lib/IR/Verifier.cpp).
// Operand layout: catchswitch [parent, (unwind), handlers...] (bits & 1: has an unwind dest); catchpad and
// cleanuppad [args..., parent]; catchret [pad, dest]; cleanupret [pad, (unwind)].
import std;
import ir;
import irutil;
import calls;
import intrinsics;
import gen_attrs;
import gen_iids;
import verifier;
import verifier_calls;

let VE_NONE: i32 = -2;   // ConstantTokenNone (any `none` token is the same constant)

// SiblingFuncletInfo (a MapVector), per function
var ve_sib_pad: i32[>..];
var ve_sib_term: i32[>..];

fn vf_eh_reset_fn() { ve_sib_pad.clear(); ve_sib_term.clear(); }

fn ve_norm(v: i32) -> i32 { if v >= 0 && vals[v].kind == VK_CTOKENNONE { VE_NONE } else { v } }
fn ve_is_op(v: i32, o: i64) -> bool { v >= 0 && vals[v].kind == VK_INST && iop(v) == o }
fn ve_is_funclet_pad(v: i32) -> bool { ve_is_op(v, OP_CATCHPAD) || ve_is_op(v, OP_CLEANUPPAD) }
fn ve_is_eh_pad(v: i32) -> bool { ve_is_funclet_pad(v) || ve_is_op(v, OP_CATCHSWITCH) || ve_is_op(v, OP_LANDINGPAD) }
fn ve_cs_has_unwind(cs: i32) -> bool { (insts[inst_of(cs)].bits & 1) != 0 }
fn ve_cs_unwind(cs: i32) -> i32 { if ve_cs_has_unwind(cs) { op(cs, 1) } else { -1 } }
fn ve_cs_first_handler(cs: i32) -> i64 { if ve_cs_has_unwind(cs) { 2 } else { 1 } }
fn ve_cr_unwind(cr: i32) -> i32 { if nops(cr) > 1 { op(cr, 1) } else { -1 } }

// getParentPad: a FuncletPadInst's last operand, a catchswitch's operand 0
fn ve_parent_pad(p: i32) -> i32 {
    if p == VE_NONE { return VE_NONE; }
    if ve_is_funclet_pad(p) { return ve_norm(op(p, nops(p) - 1)); }
    if ve_is_op(p, OP_CATCHSWITCH) { return ve_norm(op(p, 0)); }
    fatal("verifier: getParentPad of a value that is not a funclet pad or catchswitch");
    return VE_NONE;
}
fn ve_first_non_phi(bv: i32) -> i32 { first_non_phi(bv) }
fn ve_wpad(p: i32) { if p == VE_NONE { errs("token none\n"); } else { vf_wv(p); } }

// visitEHPadPredecessors for catchpad, cleanuppad and catchswitch. Returns false when a check failed.
fn vf_visit_eh_pad_preds_funclet(iv: i32) -> bool {
    let bv = inst_parent(iv);
    if bv == func_entry(vf_cur_fn) { vf_fail("EH pad cannot be in entry block."); vf_wv(iv); return false; }
    if ve_is_op(iv, OP_CATCHPAD) {
        let cs = ve_norm(op(iv, nops(iv) - 1));
        var has_pred = false;
        each_pred(bv) { p => has_pred = true; };
        let csb = if ve_is_op(cs, OP_CATCHSWITCH) { inst_parent(cs) } else { -1 };
        if has_pred {
            if vf_unique_pred_eh(bv) != csb { vf_fail("Block containg CatchPadInst must be jumped to only by its catchswitch."); vf_wv(iv); return false; }
        }
        if bv == ve_cs_unwind(cs) { vf_fail("Catchswitch cannot unwind to one of its catchpads"); vf_wv(cs); vf_wv(iv); return false; }
        return true;
    }
    let to_pad = iv;
    let to_parent = ve_parent_pad(to_pad);
    var ok = true;
    each_pred(bv) { pb =>
        if ok {
            let ti = block_terminator(pb);
            var from: i32 = VE_NONE;
            var skip = false;
            if ve_is_op(ti, OP_INVOKE) {
                if !(invoke_unwind_dest(ti) == bv && invoke_normal_dest(ti) != bv) { vf_fail("EH pad must be jumped to via an unwind edge"); vf_wv(to_pad); vf_wv(ti); ok = false; }
                else {
                    let cf = vf_strip_casts(cb_callee(ti), false);
                    // an intrinsic that doesn't throw and can't lower to a function call (mayLowerToFunctionCall:
                    // the ObjC ARC runtime intrinsics)
                    if vals[cf].kind == VK_FUNC && vf_is_intrinsic(cf) && vf_fn_has_attr(ti, AK_NoUnwind) && !ve_may_lower_to_call(func_iid(cf)) { skip = true; }
                    else {
                        var found = -1;
                        for k in cb_nbundles(ti) { if found < 0 && sbytes(cb_bundle_tag(ti, k)) == "funclet" { found = k; } }
                        from = if found >= 0 { ve_norm(op(ti, cb_bundle_begin(ti, found))) } else { VE_NONE };
                    }
                }
            } else if ve_is_op(ti, OP_CLEANUPRET) {
                from = ve_norm(op(ti, 0));
                if from == to_parent { vf_fail("A cleanupret must exit its cleanup"); vf_wv(ti); ok = false; }
            } else if ve_is_op(ti, OP_CATCHSWITCH) {
                from = ti;
            } else {
                vf_fail("EH pad must be jumped to via an unwind edge"); vf_wv(to_pad); vf_wv(ti); ok = false;
            }
            if ok && !skip {
                var seen: i32[>..<] = [];
                loop {
                    if from == to_pad { vf_fail("EH pad cannot handle exceptions raised within it"); ve_wpad(from); vf_wv(ti); ok = false; break; }
                    if from == to_parent { break; }
                    if from == VE_NONE { vf_fail("A single unwind edge may only enter one EH pad"); vf_wv(ti); ok = false; break; }
                    var dup = false;
                    for x in seen { if x == from { dup = true; } }
                    if dup { vf_fail("EH pad jumps through a cycle of pads"); vf_wv(from); ok = false; break; }
                    seen.push(from);
                    if !(ve_is_funclet_pad(from) || ve_is_op(from, OP_CATCHSWITCH)) { vf_fail("Parent pad must be catchpad/cleanuppad/catchswitch"); vf_wv(ti); ok = false; break; }
                    from = ve_parent_pad(from);
                }
            }
        }
    };
    return ok;
}

// BasicBlock::getUniquePredecessor
fn vf_unique_pred_eh(bv: i32) -> i32 {
    var r: i32 = -1;
    var bad = false;
    each_pred(bv) { p => if r < 0 { r = p; } else if p != r { bad = true; } };
    return if bad { -1 } else { r };
}

// IntrinsicInst::mayLowerToFunctionCall: the ObjC ARC runtime intrinsics
fn ve_may_lower_to_call(id: i64) -> bool {
    return id == IID_objc_autorelease || id == IID_objc_autoreleasePoolPop || id == IID_objc_autoreleasePoolPush ||
        id == IID_objc_autoreleaseReturnValue || id == IID_objc_claimAutoreleasedReturnValue || id == IID_objc_copyWeak ||
        id == IID_objc_destroyWeak || id == IID_objc_initWeak || id == IID_objc_loadWeak || id == IID_objc_loadWeakRetained ||
        id == IID_objc_moveWeak || id == IID_objc_release || id == IID_objc_retain || id == IID_objc_retainAutorelease ||
        id == IID_objc_retainAutoreleaseReturnValue || id == IID_objc_retainAutoreleasedReturnValue || id == IID_objc_retainBlock ||
        id == IID_objc_storeStrong || id == IID_objc_storeWeak || id == IID_objc_unsafeClaimAutoreleasedReturnValue ||
        id == IID_objc_retainedObject || id == IID_objc_unretainedObject || id == IID_objc_unretainedPointer ||
        id == IID_objc_retain_autorelease || id == IID_objc_sync_enter || id == IID_objc_sync_exit;
}

fn vf_visit_catchpad(iv: i32) {
    let bv = inst_parent(iv);
    if globs[glob_of(vf_cur_fn)].has_personality == 0 { vf_fail("CatchPadInst needs to be in a function with a personality."); vf_wv(iv); return; }
    let pp = ve_norm(op(iv, nops(iv) - 1));
    if !ve_is_op(pp, OP_CATCHSWITCH) { vf_fail("CatchPadInst needs to be directly nested in a CatchSwitchInst."); ve_wpad(pp); return; }
    if ve_first_non_phi(bv) != iv { vf_fail("CatchPadInst not the first non-PHI instruction in the block."); vf_wv(iv); return; }
    for k in nops(iv) - 1 {
        let a = op(iv, k);
        if !(is_constant(a) || ve_is_op(a, OP_ALLOCA)) { vf_fail("Argument operand must be alloca or constant."); vf_wv(iv); return; }
    }
    if !vf_visit_eh_pad_preds_funclet(iv) { return; }
    vf_visit_funclet_pad(iv);
}

fn vf_visit_catchret(iv: i32) {
    if !ve_is_op(op(iv, 0), OP_CATCHPAD) { vf_fail("CatchReturnInst needs to be provided a CatchPad"); vf_wv(iv); vf_wv(op(iv, 0)); return; }
    vf_visit_terminator(iv);
}

fn vf_visit_cleanuppad(iv: i32) {
    let bv = inst_parent(iv);
    if globs[glob_of(vf_cur_fn)].has_personality == 0 { vf_fail("CleanupPadInst needs to be in a function with a personality."); vf_wv(iv); return; }
    if ve_first_non_phi(bv) != iv { vf_fail("CleanupPadInst not the first non-PHI instruction in the block."); vf_wv(iv); return; }
    let pp = ve_norm(op(iv, nops(iv) - 1));
    if !(pp == VE_NONE || ve_is_funclet_pad(pp)) { vf_fail("CleanupPadInst has an invalid parent."); vf_wv(iv); return; }
    if !vf_visit_eh_pad_preds_funclet(iv) { return; }
    vf_visit_funclet_pad(iv);
}

// visitFuncletPadInst
fn vf_visit_funclet_pad(fpi: i32) {
    var first_user: i32 = -1;
    var first_unwind: i32 = -1;    // -1 = not set
    var worklist: i32[>..<] = [];
    worklist.push(fpi);
    var seen: i32[>..<] = [];
    while worklist.len > 0 {
        let cur = worklist[worklist.len - 1];
        worklist.resize(worklist.len - 1);
        var dup = false;
        for x in seen { if x == cur { dup = true; } }
        if dup { vf_fail("FuncletPadInst must not be nested within itself"); vf_wv(cur); return; }
        seen.push(cur);
        var unresolved: i32 = -1;   // -1 = nullptr
        var u = vals[cur].first_use;
        while u >= 0 {
            let user = uses[u].user;
            u = uses[u].next;
            var ud: i32 = -1;
            if ve_is_op(user, OP_CLEANUPRET) { ud = ve_cr_unwind(user); }
            else if ve_is_op(user, OP_CATCHSWITCH) {
                if !ve_cs_has_unwind(user) { continue; }
                ud = ve_cs_unwind(user);
            }
            else if ve_is_op(user, OP_INVOKE) { ud = invoke_unwind_dest(user); }
            else if ve_is_op(user, OP_CALL) { continue; }
            else if ve_is_op(user, OP_CLEANUPPAD) { worklist.push(user); continue; }
            else {
                if !ve_is_op(user, OP_CATCHRET) { vf_fail("Bogus funclet pad use"); vf_wv(user); return; }
                continue;
            }
            var unwind_pad: i32 = VE_NONE;
            var exits = false;
            if ud >= 0 {
                unwind_pad = ve_first_non_phi(ud);
                if !ve_is_eh_pad(unwind_pad) { continue; }
                let unwind_parent = ve_parent_pad(unwind_pad);
                if unwind_parent == cur { continue; }
                var exited = cur;
                exits = false;
                loop {
                    if exited == fpi { exits = true; unresolved = fpi; break; }
                    let ep = ve_parent_pad(exited);
                    if ep == unwind_parent { unresolved = ep; break; }
                    exited = ep;
                    if exited == VE_NONE { break; }
                }
            } else {
                unwind_pad = VE_NONE;
                exits = true;
                unresolved = fpi;
            }
            if exits {
                if first_user >= 0 {
                    if unwind_pad != first_unwind {
                        vf_fail("Unwind edges out of a funclet pad must have the same unwind dest"); vf_wv(fpi); vf_wv(user); vf_wv(first_user); return;
                    }
                } else {
                    first_user = user;
                    first_unwind = unwind_pad;
                    if ve_is_op(fpi, OP_CLEANUPPAD) && unwind_pad != VE_NONE && ve_parent_pad(unwind_pad) == ve_parent_pad(fpi) {
                        ve_sib_set(fpi, user);
                    }
                }
            }
            if cur != fpi { break; }
        }
        if unresolved != -1 {
            if cur == unresolved { continue; }
            var resolved = cur;
            while worklist.len > 0 {
                let uncle = worklist[worklist.len - 1];
                let ancestor = ve_parent_pad(uncle);
                while resolved != ancestor {
                    let rp = ve_parent_pad(resolved);
                    if rp == unresolved { break; }
                    resolved = rp;
                }
                if resolved != ancestor { break; }
                worklist.resize(worklist.len - 1);
            }
        }
    }
    if first_unwind != -1 {
        let pp = ve_parent_pad(fpi);
        if ve_is_op(pp, OP_CATCHSWITCH) {
            let sud = ve_cs_unwind(pp);
            let sup = if sud >= 0 { ve_first_non_phi(sud) } else { VE_NONE };
            if sup != first_unwind {
                vf_fail("Unwind edges out of a catch must have the same unwind dest as the parent catchswitch"); vf_wv(fpi); vf_wv(first_user); vf_wv(pp); return;
            }
        }
    }
    vf_visit_instruction(fpi);
}

fn ve_sib_set(p: i32, term: i32) {
    for x, i in ve_sib_pad { if x == p { ve_sib_term[i] = term; return; } }
    ve_sib_pad.push(p); ve_sib_term.push(term);
}
fn ve_sib_get(p: i32) -> i32 {
    for x, i in ve_sib_pad { if x == p { return ve_sib_term[i]; } }
    return -1;
}

fn vf_visit_catchswitch(iv: i32) {
    let bv = inst_parent(iv);
    if globs[glob_of(vf_cur_fn)].has_personality == 0 { vf_fail("CatchSwitchInst needs to be in a function with a personality."); vf_wv(iv); return; }
    if ve_first_non_phi(bv) != iv { vf_fail("CatchSwitchInst not the first non-PHI instruction in the block."); vf_wv(iv); return; }
    let pp = ve_norm(op(iv, 0));
    if !(pp == VE_NONE || ve_is_funclet_pad(pp)) { vf_fail("CatchSwitchInst has an invalid parent."); ve_wpad(pp); return; }
    let ud = ve_cs_unwind(iv);
    if ud >= 0 {
        let i = ve_first_non_phi(ud);
        if !(ve_is_eh_pad(i) && !ve_is_op(i, OP_LANDINGPAD)) { vf_fail("CatchSwitchInst must unwind to an EH block which is not a landingpad."); vf_wv(iv); return; }
        if ve_parent_pad(i) == pp { ve_sib_set(iv, iv); }
    }
    let fh = ve_cs_first_handler(iv);
    if nops(iv) - fh == 0 { vf_fail("CatchSwitchInst cannot have empty handler list"); vf_wv(iv); return; }
    for k in fh..nops(iv) {
        let h = op(iv, k);
        if !ve_is_op(ve_first_non_phi(h), OP_CATCHPAD) { vf_fail("CatchSwitchInst handlers must be catchpads"); vf_wv(iv); vf_wv(h); return; }
    }
    if !vf_visit_eh_pad_preds_funclet(iv) { return; }
    vf_visit_terminator(iv);
}

fn vf_visit_cleanupret(iv: i32) {
    if !ve_is_op(op(iv, 0), OP_CLEANUPPAD) { vf_fail("CleanupReturnInst needs to be provided a CleanupPad"); vf_wv(iv); vf_wv(op(iv, 0)); return; }
    let ud = ve_cr_unwind(iv);
    if ud >= 0 {
        let i = ve_first_non_phi(ud);
        if !(ve_is_eh_pad(i) && !ve_is_op(i, OP_LANDINGPAD)) { vf_fail("CleanupReturnInst must unwind to an EH block which is not a landingpad."); vf_wv(iv); return; }
    }
    vf_visit_terminator(iv);
}

// getSuccPad
fn ve_succ_pad(t: i32) -> i32 {
    var ud: i32 = -1;
    if ve_is_op(t, OP_INVOKE) { ud = invoke_unwind_dest(t); }
    else if ve_is_op(t, OP_CATCHSWITCH) { ud = ve_cs_unwind(t); }
    else { ud = ve_cr_unwind(t); }
    return ve_first_non_phi(ud);
}

// verifySiblingFuncletUnwinds (after the function's instructions)
fn vf_verify_sibling_funclet_unwinds() {
    var visited: i32[>..<] = [];
    var active: i32[>..<] = [];
    for pad0, i in ve_sib_pad {
        var pred = pad0;
        var vis = false;
        for x in visited { if x == pred { vis = true; } }
        if vis { continue; }
        active.push(pred);
        var term = ve_sib_term[i];
        loop {
            let succ = ve_succ_pad(term);
            var act = false;
            for x in active { if x == succ { act = true; } }
            if act {
                vf_fail("EH pads can't handle each other's exceptions");
                var cp = succ;
                loop {
                    vf_wv(cp);
                    let ct = ve_sib_get(cp);
                    if ct != cp { vf_wv(ct); }
                    cp = ve_succ_pad(ct);
                    if cp == succ { break; }
                }
                return;
            }
            var vis2 = false;
            for x in visited { if x == succ { vis2 = true; } }
            if vis2 { break; }
            visited.push(succ);
            pred = succ;
            let t2 = ve_sib_get(pred);
            if t2 < 0 { break; }
            term = t2;
            active.push(pred);
        }
        active.clear();
    }
}
