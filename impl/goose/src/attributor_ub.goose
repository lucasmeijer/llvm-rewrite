// AAUndefinedBehavior (AAUndefinedBehaviorImpl / AAUndefinedBehaviorFunction): a port of its part of
// llvm/lib/Transforms/IPO/AttributorAttributes.cpp.
import std;
import ir;
import irutil;
import calls;
import instinfo;
import gen_attrs;
import vt;
import flags;
import attributor;
import attributor_query;
import attributor_aas;

let UB_NULL_PTR_ACCESS: i64 = 0;
let UB_UNDEF_PTR_ACCESS: i64 = 1;
let UB_UNDEF_BRANCH_CONDITION: i64 = 2;
let UB_UNDEF_RETURN_VALUE: i64 = 3;
let UB_NULL_RETURN_VIOLATES_NON_NULL: i64 = 4;
let UB_UNDEF_CALL_ARGUMENT: i64 = 5;
let UB_NULL_ARG_VIOLATES_NON_NULL: i64 = 6;

// KnownUBInsts (a MapVector: known = keys, info = (kind << 32) | (argno + 1)), AssumedNoUBInsts
struct UBE { known: i32, info: i32, known_set: u32, no_ub: u32, no_ub_n: i64 }
var ubes: UBE[>..];

fn ub_construct(i: i32) {
    aas[i].x = ubes.len as i32;
    let a = av_new();
    let b = av_new();
    ubes.push(UBE { known: a, info: b, known_set: ah_new_map(), no_ub: ah_new_map(), no_ub_n: 0 });
}
fn ub_add_known(i: i32, x: i32, kind: i64, argno: i64) {
    let e = aas[i].x;
    if !ah_add(ubes[e].known_set, x as u64) { return; }
    av_push(ubes[e].known, x as i64);
    av_push(ubes[e].info, (kind << 32) | (argno + 1));
}
fn ub_add_no_ub(i: i32, x: i32) { let e = aas[i].x; if ah_add(ubes[e].no_ub, x as u64) { ubes[e].no_ub_n += 1; } }
fn ub_seen(i: i32, x: i32) -> bool { let e = aas[i].x; return ah_has(ubes[e].no_ub, x as u64) || ah_has(ubes[e].known_set, x as u64); }

// stopOnUndefOrAssumed: OV_NOVAL for "known UB / not yet", -1 for unknown, else the value
recursive fn ub_stop_on_undef_or_assumed(i: i32, v0: i32, x: i32, kind: i64) -> i32 {
    var v = v0;
    var uai = false;
    let sv = atr_get_assumed_simplified(irp_value(v), i, uai, AA_INTER);
    if !uai {
        if sv == OV_NOVAL { ub_add_known(i, x, kind, -1); return OV_NOVAL; }
        if sv < 0 { return -1; }
        v = sv;
    }
    if is_undef_or_poison(v) { ub_add_known(i, x, kind, -1); return OV_NOVAL; }
    return v;
}

recursive fn ub_update(i: i32) -> bool {
    let e = aas[i].x;
    let ub_prev = av_len(ubes[e].known);
    let noub_prev = ubes[e].no_ub_n;
    var uai = false;
    let mops: i64[4] = [OP_LOAD, OP_STORE, OP_CMPXCHG, OP_ATOMICRMW];
    atr_check_insts(i, mops, uai, true, false) { x =>
        if !inst_is_volatile(x) && !ub_seen(i, x) {
            let ptr = if iop(x) == OP_STORE { op(x, 1) } else { op(x, 0) };
            let sp = ub_stop_on_undef_or_assumed(i, ptr, x, UB_UNDEF_PTR_ACCESS);
            if sp != OV_NOVAL && sp >= 0 {
                if vals[sp].kind != VK_CNULL { ub_add_no_ub(i, x); }
                else if null_pointer_is_defined(inst_func(x), ptr_as(vals[sp].ty as i32)) { ub_add_no_ub(i, x); }
                else { ub_add_known(i, x, UB_NULL_PTR_ACCESS, -1); }
            }
        }
        true
    };
    let bops: i64[1] = [OP_CONDBR];
    atr_check_insts(i, bops, uai, true, false) { x =>
        if !ub_seen(i, x) {
            let sc = ub_stop_on_undef_or_assumed(i, op(x, 0), x, UB_UNDEF_BRANCH_CONDITION);
            if sc != OV_NOVAL && sc >= 0 { ub_add_no_ub(i, x); }
        }
        true
    };
    atr_check_call_like(i, uai, false, false) { cb =>
        if !ub_seen(i, cb) {
            let callee = cb_callee(cb);
            if vals[callee].kind == VK_FUNC { ub_check_call(i, cb, callee); }
        }
        true
    };
    let f = irp_anchor_scope(aas[i].pos);
    if ty_kind(ty_fn_ret(globs[glob_of(f)].vty)) != TK_VOID {
        let rpos = irp_returned(f);
        if !atr_is_assumed_dead_irp(rpos, i, -1, uai, false, DEP_OPTIONAL) {
            let a, known_nu, x = atr_has_assumed_ir_attr(AK_NoUndef, i, rpos, DEP_NONE, false);
            if known_nu {
                let rops: i64[1] = [OP_RET];
                atr_check_insts(i, rops, uai, true, false) { ri => ub_check_ret(i, ri, rpos) };
            }
        }
    }
    return noub_prev != ubes[e].no_ub_n || ub_prev != av_len(ubes[e].known);
}
recursive fn ub_check_ret(i: i32, ri: i32, rpos: Irp) -> bool {
    let sv = ub_stop_on_undef_or_assumed(i, op(ri, 0), ri, UB_UNDEF_RETURN_VALUE);
    if sv != OV_NOVAL && sv >= 0 && vals[sv].kind == VK_CNULL {
        let b, known_nn, y = atr_has_assumed_ir_attr(AK_NonNull, i, rpos, DEP_NONE, false);
        if known_nn { ub_add_known(i, ri, UB_NULL_RETURN_VIOLATES_NON_NULL, -1); }
    }
    return true;
}
recursive fn ub_check_call(i: i32, cb: i32, callee: i32) {
    let n = cb_nargs(cb);
    for idx in n {
        if idx >= func_nargs(callee) { break; }
        let av = cb_arg(cb, idx);
        let cpos = irp_cs_argument(cb, idx);
        let a, known_nu, x = atr_has_assumed_ir_attr(AK_NoUndef, i, cpos, DEP_NONE, false);
        if !known_nu { continue; }
        var uai2 = false;
        let sv = atr_get_assumed_simplified(irp_value(av), i, uai2, AA_INTER);
        if uai2 { continue; }
        if sv == -1 { return; }
        if sv == OV_NOVAL || is_undef_or_poison(sv) { ub_add_known(i, cb, UB_UNDEF_CALL_ARGUMENT, idx); continue; }
        if !ty_is_ptr(vals[av].ty as i32) || vals[sv].kind != VK_CNULL { continue; }
        let b, known_nn, y = atr_has_assumed_ir_attr(AK_NonNull, i, cpos, DEP_NONE, false);
        if known_nn { ub_add_known(i, cb, UB_NULL_ARG_VIOLATES_NON_NULL, idx); }
    }
}
// isKnownToCauseUB / isAssumedToCauseUB
fn ub_is_known_to_cause_ub(i: i32, x: i32) -> bool { ah_has(ubes[aas[i].x].known_set, x as u64) }
fn ub_is_assumed_to_cause_ub(i: i32, x: i32) -> bool {
    let o = iop(x);
    if o == OP_LOAD || o == OP_STORE || o == OP_CMPXCHG || o == OP_ATOMICRMW || o == OP_CONDBR { return !ah_has(ubes[aas[i].x].no_ub, x as u64); }
    return false;
}
fn ub_manifest(i: i32) -> bool {
    let e = aas[i].x;
    let h = ubes[e].known;
    if av_len(h) == 0 { return false; }
    if flag_given("pass-remarks") || flag_given("pass-remarks-missed") || flag_given("pass-remarks-analysis") { atr_not_ported("attributor remarks"); }
    for k in av_len(h) { atr_change_to_unreachable_after_manifest(av_geti(h, k)); }
    return true;
}
