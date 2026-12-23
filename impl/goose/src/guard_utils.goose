// Guards and widenable branches: port of llvm/lib/Analysis/GuardUtils.cpp (isGuard, isWidenableCondition,
// isWidenableBranch, isGuardAsWidenableBranch, parseWidenableBranch, parseWidenableGuard,
// extractWidenableCondition) and llvm/lib/Transforms/Utils/GuardUtils.cpp (makeGuardControlFlowExplicit,
// widenWidenableBranch, setWidenableBranchCond), plus BasicBlock::getPostdominatingDeoptimizeCall.
// A "Use *" is an operand slot (user, operand index); -1 user = nullptr.
import std;
import ir;
import irutil;
import instinfo;
import calls;
import gen_iids;
import intrinsics;
import autoupgrade;
import cfgutil;
import simplifycfg;
import profdata;
import flags;
import sroa;

// -guards-predicate-pass-branch-weight (read per use)

fn gu_is_guard(v: i32) -> bool { is_inst(v) && inst_iid(v) as i64 == IID_experimental_guard }
fn gu_is_widenable_condition(v: i32) -> bool { is_inst(v) && inst_iid(v) as i64 == IID_experimental_widenable_condition }
fn gu_is_condbr(v: i32) -> bool { is_inst(v) && iop(v) == OP_CONDBR }

// parseWidenableBranch(U, Use *&C, Use *&WC, IfTrueBB, IfFalseBB): ok, (c user, c index), (wc user, wc index)
fn gu_parse_widenable_branch_uses(u: i32) -> bool, i32, i64, i32, i64 {
    if !gu_is_condbr(u) { return false, -1, 0, -1, 0; }
    let c = op(u, 0);
    if !has_one_use(c) { return false, -1, 0, -1, 0; }
    if gu_is_widenable_condition(c) { return true, -1, 0, u, 0; }
    if !(is_inst(c) && iop(c) == OP_AND) { return false, -1, 0, -1, 0; }
    let a = op(c, 0);
    let b = op(c, 1);
    if gu_is_widenable_condition(a) && has_one_use(a) { return true, c, 1, c, 0; }
    if gu_is_widenable_condition(b) && has_one_use(b) { return true, c, 0, c, 1; }
    return false, -1, 0, -1, 0;
}
// parseWidenableBranch(U, Value *&Condition, Value *&WidenableCondition, ...): ok, condition, wc
fn gu_parse_widenable_branch(u: i32) -> bool, i32, i32 {
    let ok, cu, ck, wu, wk = gu_parse_widenable_branch_uses(u);
    if !ok { return false, -1, -1; }
    let c = if cu >= 0 { op(cu, ck) } else { c_int(T_I1, 1) };
    return true, c, op(wu, wk);
}
fn gu_is_widenable_branch(u: i32) -> bool { let ok, c, w = gu_parse_widenable_branch(u); return ok; }

// isGuardAsWidenableBranch
fn gu_is_guard_as_widenable_branch(u: i32) -> bool {
    if !gu_is_widenable_branch(u) { return false; }
    var d = term_succ(u, 1);
    var visited: i32[>..<] = [];
    visited.push(d);
    while true {
        var i = block_first(d);
        while i >= 0 {
            if inst_iid(i) as i64 == IID_experimental_deoptimize { return true; }
            if inst_may_have_side_effects(i) { return false; }
            i = inst_next(i);
        }
        d = cu_unique_succ(d);
        if d < 0 { return false; }
        for x in visited { if x == d { return false; } }
        visited.push(d);
    }
    return false;
}

// parseCondition(Condition, RecordCheckOrWidenableCond) with the parseWidenableGuard callback (kind 0: push
// every non-widenable-condition check) or the extractWidenableCondition one (kind 1: stop at the first
// one-use widenable condition and return it).
fn gu_parse_condition(cond: i32, kind: i64, checks: i32[>..<]&) -> i32 {
    var wl: i32[>..<] = [];
    var visited: i32[>..<] = [];
    wl.push(cond);
    visited.push(cond);
    fn seen(vs: i32[>..<]&, v: i32) -> bool { for x in vs { if x == v { return true; } } return false; }
    while true {
        let ch = wl[wl.len - 1];
        wl.pop();
        if is_inst(ch) && iop(ch) == OP_AND {
            let l = op(ch, 0);
            let r = op(ch, 1);
            if !seen(visited, l) { visited.push(l); wl.push(l); }
            if !seen(visited, r) { visited.push(r); wl.push(r); }
            if wl.len == 0 { break; }
            continue;
        }
        if kind == 0 {
            if !gu_is_widenable_condition(ch) { checks.push(ch); }
        } else if gu_is_widenable_condition(ch) && has_one_use(ch) {
            return ch;
        }
        if wl.len == 0 { break; }
    }
    return -1;
}
// m_And also matches a constant expression `and`; ours has no and-expressions (they are not created by
// constant folding any more), so an instruction check is enough.

// parseWidenableGuard(U, Checks)
fn gu_parse_widenable_guard(u: i32, checks: i32[>..<]&) {
    let c = if gu_is_guard(u) { cb_arg(u, 0) } else { op(u, 0) };
    gu_parse_condition(c, 0, checks);
}
// extractWidenableCondition(U)
fn gu_extract_widenable_condition(u: i32) -> i32 {
    if !gu_is_condbr(u) { return -1; }
    let c = op(u, 0);
    if !has_one_use(c) { return -1; }
    var dummy: i32[>..<] = [];
    return gu_parse_condition(c, 1, dummy);
}

// BasicBlock::getTerminatingDeoptimizeCall
fn gu_terminating_deoptimize_call(bb: i32) -> i32 {
    let l = block_last(bb);
    if l < 0 || iop(l) != OP_RET || l == block_first(bb) { return -1; }
    let p = inst_prev(l);
    if p >= 0 && iop(p) == OP_CALL {
        let f = called_function(p);
        if f >= 0 && func_iid(f) == IID_experimental_deoptimize { return p; }
    }
    return -1;
}
// BasicBlock::getPostdominatingDeoptimizeCall
fn gu_postdominating_deoptimize_call(bb0: i32) -> i32 {
    var bb = bb0;
    var visited: i32[>..<] = [];
    visited.push(bb);
    while true {
        let s = cu_unique_succ(bb);
        if s < 0 { break; }
        for x in visited { if x == s { return -1; } }
        visited.push(s);
        bb = s;
    }
    return gu_terminating_deoptimize_call(bb);
}

// Intrinsic::getDeclarationIfExists(M, id) for a non-overloaded intrinsic
fn gu_decl_if_exists(m: i32, id: i64) -> i32 {
    let st = modules[m].symtab;
    let f = symtab_lookup(st, intern(intr_name(id)));
    if f >= 0 && vals[f].kind == VK_FUNC && func_iid(f) == id { return f; }
    return -1;
}

// The gd's "deopt" operand bundle: (first operand, count); count -1 = none.
fn gu_deopt_bundle(ci: i32) -> i64, i64 {
    for k in cb_nbundles(ci) {
        if sbytes(cb_bundle_tag(ci, k)) == "deopt" { return cb_bundle_begin(ci, k), cb_bundle_count(ci, k); }
    }
    return 0, -1;
}

// makeGuardControlFlowExplicit(DeoptIntrinsic, Guard, UseWC)
fn gu_make_guard_control_flow_explicit(deopt: i32, gd: i32, use_wc: bool) {
    let db, dn = gu_deopt_bundle(gd);
    if dn < 0 { fatal("internal: gd without a deopt bundle"); }
    var args: i32[>..<] = [];
    for k in 1..cb_nargs(gd) { args.push(cb_arg(gd, k)); }
    var bops: i32[>..<] = [];
    for j in dn { bops.push(op(gd, db + j)); }
    let check_bb = inst_parent(gd);
    let dterm = split_block_and_insert_if_then(cb_arg(gd, 0), gd, true, -1);
    let cbi = block_terminator(check_bb);
    cu_swap_successors(cbi);
    set_name(term_succ(cbi, 0), "guarded");
    set_name(term_succ(cbi, 1), "deopt");
    let mk = md_kind_id("make.implicit");
    let mi = inst_get_md(gd, mk);
    if mi >= 0 { inst_set_md(cbi, mk, mi); }
    let ws: u64[2] = [flag_int("guards-predicate-pass-branch-weight", 1 << 20) as u64, 1];
    inst_set_md(cbi, MDK_PROF, pd_create(ws, false));
    // IRBuilder<> B(DeoptBlockTerm); B.CreateCall(DeoptIntrinsic, Args, {DeoptOB}, "")
    irb_set_before(dterm);
    let fty = globs[glob_of(deopt)].vty;
    let rt = ty_fn_ret(fty);
    var opsv: i32[>..<] = [];
    for a in args { opsv.push(a); }
    for b in bops { opsv.push(b); }
    opsv.push(deopt);
    let dc = create_inst(OP_CALL, rt, opsv);
    insts[inst_of(dc)].ty2 = fty;
    let pairs: i32[2] = [intern("deopt"), dn as i32];
    cb_set_bundles(dc, args.len, pairs, 0);
    irb_insert(dc, "", false);
    if rt == T_VOID {
        irb_insert(create_inst(OP_RET, T_VOID, []), "", false);
    } else {
        set_name(dc, "deoptcall");
        irb_insert(create_inst(OP_RET, T_VOID, [dc]), "", false);
    }
    insts[inst_of(dc)].cc = insts[inst_of(gd)].cc;
    inst_erase_from_parent(dterm);
    if use_wc {
        irb_set_before(cbi);
        let wd = au_get_declaration(IID_experimental_widenable_condition, []);
        let wty = globs[glob_of(wd)].vty;
        let wc = create_inst(OP_CALL, ty_fn_ret(wty), [wd]);
        insts[inst_of(wc)].ty2 = wty;
        irb_insert(wc, "widenable_cond", true);
        let a = irb_binop(OP_AND, op(cbi, 0), wc, "exiplicit_guard_cond", true);
        set_op(cbi, 0, a);
    }
}

// IRBuilder::CreateAnd(LHS, RHS, Name) (ConstantFolder)
fn gu_create_and(l: i32, r: i32, name: const u8[:]) -> i32 { irb_binop(OP_AND, l, r, name, true) }

// widenWidenableBranch(WidenableBR, NewCond)
fn gu_widen_widenable_branch(br: i32, nc: i32) {
    let ok, cu, ck, wu, wk = gu_parse_widenable_branch_uses(br);
    irb_set_before(br);
    if cu < 0 {
        set_op(br, 0, gu_create_and(nc, op(wu, wk), ""));
    } else {
        set_op(cu, ck, gu_create_and(nc, op(cu, ck), ""));
        let wa = op(br, 0);
        inst_move_before(wa, br);
    }
}
// setWidenableBranchCond(WidenableBR, NewCond)
fn gu_set_widenable_branch_cond(br: i32, nc: i32) {
    let ok, cu, ck, wu, wk = gu_parse_widenable_branch_uses(br);
    if cu < 0 {
        irb_set_before(br);
        set_op(br, 0, gu_create_and(nc, op(wu, wk), ""));
    } else {
        let wa = op(br, 0);
        inst_move_before(wa, br);
        set_op(cu, ck, nc);
    }
}
