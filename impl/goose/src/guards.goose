// The small guard passes: ports of llvm/lib/Transforms/Scalar/LowerGuardIntrinsic.cpp,
// llvm/lib/Transforms/Scalar/MakeGuardsExplicit.cpp and llvm/lib/Transforms/Scalar/LowerWidenableCondition.cpp.
import std;
import ir;
import irutil;
import instinfo;
import calls;
import gen_iids;
import autoupgrade;
import analyses;
import guard_utils;
import sroa;

// The calls to `decl` in function fv, in use-list order (GuardDecl->users()).
fn gd_calls_in(decl: i32, fv: i32, out: i32[>..<]&) {
    var u = vals[decl].first_use;
    while u >= 0 {
        let c = uses[u].user;
        if is_inst(c) && iop(c) == OP_CALL && inst_func(c) == fv { out.push(c); }
        u = uses[u].next;
    }
}

// Intrinsic::getOrInsertDeclaration(M, experimental_deoptimize, {F.getReturnType()}) with the guard's cc
fn gd_deopt_decl(fv: i32, gdecl: i32) -> i32 {
    let rt = ty_fn_ret(globs[glob_of(fv)].vty);
    let d = au_get_declaration(IID_experimental_deoptimize, [rt]);
    globs[glob_of(d)].cc = globs[glob_of(gdecl)].cc;
    return d;
}

// LowerGuardIntrinsicPass::run
fn lower_guard_intrinsic_run(fv: i32) -> u32 {
    let m = globs[glob_of(fv)].module;
    let gdecl = gu_decl_if_exists(m, IID_experimental_guard);
    if gdecl < 0 || vals[gdecl].first_use < 0 { return PA_ALL; }
    var to_lower: i32[>..<] = [];
    gd_calls_in(gdecl, fv, to_lower);
    if to_lower.len == 0 { return PA_ALL; }
    let d = gd_deopt_decl(fv, gdecl);
    irb_set_prefix("");
    for ci in to_lower {
        gu_make_guard_control_flow_explicit(d, ci, false);
        inst_erase_from_parent(ci);
    }
    return PA_NONE;
}

// MakeGuardsExplicitPass::run
fn make_guards_explicit_run(fv: i32) -> u32 {
    let m = globs[glob_of(fv)].module;
    let gdecl = gu_decl_if_exists(m, IID_experimental_guard);
    if gdecl < 0 || vals[gdecl].first_use < 0 { return PA_ALL; }
    var gs: i32[>..<] = [];
    var bb = func_first_block(fv);
    while bb >= 0 {
        var i = block_first(bb);
        while i >= 0 { if gu_is_guard(i) { gs.push(i); } i = inst_next(i); }
        bb = block_next(bb);
    }
    if gs.len == 0 { return PA_ALL; }
    let d = gd_deopt_decl(fv, gdecl);
    irb_set_prefix("");
    for g in gs {
        gu_make_guard_control_flow_explicit(d, g, true);
        inst_erase_from_parent(g);
    }
    return PA_NONE;
}

// LowerWidenableConditionPass::run
fn lower_widenable_condition_run(fv: i32) -> u32 {
    let m = globs[glob_of(fv)].module;
    let wdecl = gu_decl_if_exists(m, IID_experimental_widenable_condition);
    if wdecl < 0 || vals[wdecl].first_use < 0 { return PA_ALL; }
    var to_lower: i32[>..<] = [];
    gd_calls_in(wdecl, fv, to_lower);
    if to_lower.len == 0 { return PA_ALL; }
    for ci in to_lower {
        rauw(ci, c_int(T_I1, 1));
        inst_erase_from_parent(ci);
    }
    return PA_NONE;
}
