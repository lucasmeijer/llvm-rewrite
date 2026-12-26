// StackSafetyGlobalInfo: a port of llvm/lib/Analysis/StackSafetyAnalysis.cpp (StackSafetyLocalAnalysis:
// getSCEVAsPointer, offsetFrom, getAccessRange, getMemIntrinsicAccessRange, isSafeAccess, analyzeAllUses, run;
// StackSafetyDataFlowAnalysis; findCalleeInModule, resolveAllCalls, createGlobalStackSafetyInfo;
// StackSafetyGlobalInfo::getInfo / isSafe / stackAccessIsSafe) without a ModuleSummaryIndex, as AddressSanitizer
// uses it. StackLifetime (LivenessType::Must) is safe_stack.goose's sl_* with sl_must.
// The global info is computed lazily on the first query (as getInfo() is), over every defined function of the
// module as it is at that moment, each with a fresh ScalarEvolution. std::map<const GlobalValue *, ...> keyed
// by pointers is ordered by value id here; only the order of the fixpoint iteration depends on it.
// The printers: operator<<(UseInfo), FunctionInfo::print, StackSafetyInfo::print, StackSafetyGlobalInfo::print,
// StackSafetyPrinterPass, StackSafetyGlobalPrinterPass; StackLifetime::print / StackLifetimePrinterPass
// (llvm/lib/Analysis/StackLifetime.cpp: LifetimeAnnotationWriter).
// Not ported (fail loudly): the order of calls to auto-upgraded intrinsic declarations in the printout.
import std;
import ir;
import irutil;
import calls;
import instinfo;
import flags;
import gen_attrs;
import gen_iids;
import datalayout;
import apint;
import constrange;
import overflow;
import scev;
import scev_create;
import scev_range;
import scev_update;
import domtree;
import loopinfo;
import safe_stack;
import ipoutil;
import ipo_globals;
import memloc;
import vt;
import inline_function;
import autoupgrade;
import printer;
import memoryssa;
import lcg;
import subtarget;

fn stk_fail(what: const u8[:]) { fatal(str("opt: stack-safety: ", what, " is not supported by the Goose opt")); }

// UseInfo: Range, UnsafeAccesses (stk_unsafe_*), Calls (a run of stk_calls)
struct StkUi { range: CRange, cb: i64, ce: i64, rcb: i64, rce: i64 }
// CallInfo + its offset range
struct StkCall { callee: i32, param: i64, range: CRange }

var stk_m: i32 = -1;
var stk_computed: bool = false;
var stk_ps: i64 = 64;                 // PointerSize
var stk_uis: StkUi[>..<];
var stk_calls: StkCall[>..<];         // the local calls of every UseInfo
var stk_rcalls: StkCall[>..<];        // resolved calls (resolveAllCalls)
var stk_fns: i32[>..<];               // the defined functions, by value id
var stk_fn_ui_b: i64[>..<];           // their UseInfos: allocas first, then params
var stk_fn_ui_p: i64[>..<];           // first param UseInfo
var stk_fn_ui_e: i64[>..<];
var stk_ui_key: i32[>..<];            // the alloca, or the parameter number
var stk_fn_update_count: i64[>..<];
var stk_unsafe_ui: i64[>..<];
var stk_unsafe_inst: i32[>..<];
var stk_safe: u8[>..];                // SafeAllocas by value id
var stk_unsafe: u8[>..];              // UnsafeAccesses by value id

fn stk_reset(m: i32) {
    stk_m = m;
    stk_computed = false;
    for k in stk_safe.len { stk_safe[k] = 0; }
    for k in stk_unsafe.len { stk_unsafe[k] = 0; }
}

// StackSafetyGlobalInfo::isSafe(AI)
fn stk_is_safe(ai: i32) -> bool {
    stk_get_info();
    return (ai as i64) < stk_safe.len && stk_safe[ai] != 0;
}
// StackSafetyGlobalInfo::stackAccessIsSafe(I)
fn stk_access_is_safe(i: i32) -> bool {
    stk_get_info();
    return !((i as i64) < stk_unsafe.len && stk_unsafe[i] != 0);
}

// ---------------------------------------------------------------------------------------------
// ConstantRange helpers

fn stk_unknown() -> CRange { rg_full(stk_ps) }
// isUnsafe(R)
fn stk_is_unsafe(r: CRange) -> bool { rg_is_empty(r) || rg_is_full(r) || rg_is_upper_sign_wrapped(r) }
// addOverflowNever(L, R)
fn stk_add_overflow_never(l: CRange, r: CRange) -> CRange {
    if rg_signed_add_may_overflow(l, r) != OF_NEVER { return rg_full(rg_w(l)); }
    return rg_add(l, r);
}
// unionNoWrap(L, R)
fn stk_union_no_wrap(l: CRange, r: CRange) -> CRange {
    let u = rg_union(l, r);
    if rg_is_sign_wrapped(u) { return rg_full(rg_w(u)); }
    return u;
}
// UseInfo::addRange(I, R, IsSafe)
fn stk_add_range(ui: i64, i: i32, r: CRange, safe: bool) {
    if !safe { stk_unsafe_ui.push(ui); stk_unsafe_inst.push(i); }
    stk_uis[ui].range = stk_union_no_wrap(stk_uis[ui].range, r);
}

// getStaticAllocaSizeRange(AI)
fn stk_static_alloca_size_range(ai: i32) -> CRange {
    let ps = dl_ptr(ptr_as(vals[ai].ty)).bits;
    let r = rg_empty(ps);
    let t = insts[inst_of(ai)].ty2;
    if dl_ty_scalable(t) { return r; }
    var size = ap_u64(dl_alloc_size(t) as u64, ps);
    if ap_is_neg(size) || ap_is_zero(size) { return r; }
    let n = op(ai, 0);
    let is_one = vals[n].kind == VK_CINT && ty_bits(vals[n].ty) <= 64 && cint_lo(n) == 1;
    if !is_one {
        if vals[n].kind != VK_CINT { return r; }
        var mul = ap_from_cint(n);
        if ap_is_neg(mul) || ap_is_zero(mul) { return r; }
        mul = ap_sext_or_trunc(mul, ps);
        let p, ov = ap_smul_ov(size, mul);
        if ov { return r; }
        size = p;
    }
    return rg_new(ap_zero(ps), size);
}

// ---------------------------------------------------------------------------------------------
// StackSafetyLocalAnalysis

// getSCEVAsPointer(Val): -1 = nullptr
fn stk_scev_as_pointer(v: i32) -> i32 {
    let t = vals[v].ty;
    if ty_kind(t) != TK_PTR {
        // SE.getTruncateOrZeroExtend(SE.getSCEV(Val), ptr): to the pointer's effective SCEV type (an integer), so
        // the getMinusSCEV from a pointer base gives CouldNotCompute
        return sc_get_truncate_or_zero_extend(sc_get_scev(v), ty_int(dl_ptr(0).bits), 0);
    }
    if ptr_as(t) != 0 { return -1; }
    return sc_get_scev(v);
}

// offsetFrom(Addr, Base)
fn stk_offset_from(addr: i32, base: i32) -> CRange {
    if !sc_is_scevable(vals[addr].ty) || !sc_is_scevable(vals[base].ty) { return stk_unknown(); }
    let ae = stk_scev_as_pointer(addr);
    let be = stk_scev_as_pointer(base);
    if ae < 0 || be < 0 { return stk_unknown(); }
    let diff = sc_get_minus(ae, be, 0, 0);
    if sc_is_cnc(diff) { return stk_unknown(); }
    let off = sc_get_signed_range(diff);
    if stk_is_unsafe(off) { return stk_unknown(); }
    return rg_sext_or_trunc(off, stk_ps);
}

// getAccessRange(Addr, Base, SizeRange)
fn stk_access_range(addr: i32, base: i32, size_range: CRange) -> CRange {
    if rg_is_empty(size_range) { return rg_empty(stk_ps); }
    var offs = stk_offset_from(addr, base);
    if stk_is_unsafe(offs) { return stk_unknown(); }
    offs = stk_add_overflow_never(offs, size_range);
    if stk_is_unsafe(offs) { return stk_unknown(); }
    return offs;
}
// getAccessRange(Addr, Base, TypeSize)
fn stk_access_range_ts(addr: i32, base: i32, size: u64, scalable: bool) -> CRange {
    if scalable { return stk_unknown(); }
    let aps = ap_u64(size, stk_ps);
    if ap_is_neg(aps) { return stk_unknown(); }
    return stk_access_range(addr, base, rg_new(ap_zero(stk_ps), aps));
}

fn stk_is_mem_transfer(id: i32) -> bool { id == IID_memcpy || id == IID_memcpy_inline || id == IID_memmove }

// getMemIntrinsicAccessRange(MI, U, Base); opno = U's operand number
fn stk_mem_intrinsic_access_range(mi: i32, opno: i64, base: i32) -> CRange {
    let id = call_iid(mi);
    if stk_is_mem_transfer(id) { if opno != 1 && opno != 0 { return rg_empty(stk_ps); } }
    else { if opno != 0 { return rg_empty(stk_ps); } }
    let len = cb_arg(mi, 2);
    if !sc_is_scevable(vals[len].ty) { return stk_unknown(); }
    let e = sc_get_truncate_or_zero_extend(sc_get_scev(len), ty_int(stk_ps), 0);
    var sizes = sc_get_signed_range(e);
    if !ap_is_strictly_pos(sizes.hi) || stk_is_unsafe(sizes) { return stk_unknown(); }
    sizes = rg_sext_or_trunc(sizes, stk_ps);
    let sr = rg_new(ap_zero(stk_ps), ap_sub_u64(sizes.hi, 1));
    return stk_access_range(op(mi, opno), base, sr);
}

// isSafeAccess(U, AI, AccessSize SCEV); u = the use's value, i = its user
fn stk_is_safe_access_scev(v: i32, i: i32, ai: i32, access: i32) -> bool {
    if ai < 0 { return true; }
    if sc_is_cnc(access) { return false; }
    let ae = stk_scev_as_pointer(v);
    let be = stk_scev_as_pointer(ai);
    if ae < 0 || be < 0 { return false; }
    let diff = sc_get_minus(ae, be, 0, 0);
    if sc_is_cnc(diff) { return false; }
    let size = stk_static_alloca_size_range(ai);
    let ct = ty_int(stk_ps);
    let mn = sc_get_truncate_or_zero_extend(sc_get_constant(size.lo), ct, 0);
    let mx = sc_get_minus(sc_get_truncate_or_zero_extend(sc_get_constant(size.hi), ct, 0),
                          sc_get_truncate_or_zero_extend(access, ct, 0), 0, 0);
    return sc_evaluate_predicate_at(39, diff, mn, i) == 1 && sc_evaluate_predicate_at(41, diff, mx, i) == 1;
}
// isSafeAccess(U, AI, TypeSize)
fn stk_is_safe_access_ts(v: i32, i: i32, ai: i32, size: u64, scalable: bool) -> bool {
    if scalable { return false; }
    return stk_is_safe_access_scev(v, i, ai, sc_get_constant_ty(ty_int(stk_ps), size, false));
}

// StackLifetime::isReachable / isAliveAfter
fn stk_is_reachable(i: i32) -> bool { sl_block_index(inst_parent(i)) >= 0 }
fn stk_is_alive_after(ai: i32, i: i32) -> bool {
    let bi = sl_block_index(inst_parent(i));
    let b = sl_bstart[bi];
    let e = sl_bend[bi];
    var it = b;
    var k = b + 1;
    while k < e {
        if comes_before(i, sl_insts[k]) { break; }
        it = k;
        k++;
    }
    return ssb_test(sl_ranges[sl_alloca_no(ai)], it);
}

// UseInfo::Calls.emplace(CallInfo(Callee, ArgNo), Offsets) (+ unionWith when present) in the run of `ui`
fn stk_call_emplace(ui: i64, callee: i32, param: i64, r: CRange, union_present: bool) {
    let b = stk_uis[ui].cb;
    let e = stk_uis[ui].ce;
    for k in b..e {
        if stk_calls[k].callee == callee && stk_calls[k].param == param {
            if union_present { stk_calls[k].range = rg_union(stk_calls[k].range, r); }
            return;
        }
    }
    if e != stk_calls.len { fatal("internal: stack-safety: a call run is not the last one"); }
    stk_calls.push(StkCall { callee: callee, param: param, range: r });
    stk_uis[ui].ce = e + 1;
}

// RecordStore(StoredVal)
fn stk_record_store(ui: i64, v: i32, i: i32, ptr: i32, ai: i32, stored: i32) {
    if v == stored { stk_add_range(ui, i, stk_unknown(), false); return; }
    if ai >= 0 && !stk_is_alive_after(ai, i) { stk_add_range(ui, i, stk_unknown(), false); return; }
    let t = vals[stored].ty;
    let sz = dl_store_size(t) as u64;
    let sc = dl_ty_scalable(t);
    let r = stk_access_range_ts(v, ptr, sz, sc);
    let safe = stk_is_safe_access_ts(v, i, ai, sz, sc);
    stk_add_range(ui, i, r, safe);
}

fn stk_push_unique(wl: i32[>..<]&, visited: i32[>..<]&, i: i32) {
    for x in visited { if x == i { return; } }
    visited.push(i);
    wl.push(i);
}

// analyzeAllUses(Ptr, US, SL)
fn stk_analyze_all_uses(ptr: i32, ui: i64) {
    var visited: i32[>..<] = [];
    var wl: i32[>..<] = [];
    wl.push(ptr);
    let ai = if is_inst_op(ptr, OP_ALLOCA) { ptr } else { -1 };
    while wl.len > 0 {
        let v = wl.pop();
        var us: i32[>..<] = [];
        var u = first_use(v);
        while u >= 0 { us.push(u); u = use_next(u); }
        for uu in us {
            let i = use_user(uu);
            if !is_inst(i) { stk_fail("a non-instruction user of an address"); }
            if !stk_is_reachable(i) { continue; }
            let opno = (uu - vals[i].ops) as i64;
            let o = iop(i);
            if o == OP_LOAD {
                if ai >= 0 && !stk_is_alive_after(ai, i) { stk_add_range(ui, i, stk_unknown(), false); continue; }
                let t = vals[i].ty;
                let sz = dl_store_size(t) as u64;
                let sc = dl_ty_scalable(t);
                let r = stk_access_range_ts(v, ptr, sz, sc);
                let safe = stk_is_safe_access_ts(v, i, ai, sz, sc);
                stk_add_range(ui, i, r, safe);
            } else if o == OP_VAARG {
                // "va-arg" from a pointer is safe
            } else if o == OP_STORE {
                stk_record_store(ui, v, i, ptr, ai, op(i, 0));
            } else if o == OP_CMPXCHG {
                stk_record_store(ui, v, i, ptr, ai, op(i, 2));
            } else if o == OP_ATOMICRMW {
                stk_record_store(ui, v, i, ptr, ai, op(i, 1));
            } else if o == OP_RET {
                stk_add_range(ui, i, stk_unknown(), false);
            } else if o == OP_CALL || o == OP_INVOKE {
                if inst_is_lifetime_start_or_end(i) { continue; }
                if ai >= 0 && !stk_is_alive_after(ai, i) { stk_add_range(ui, i, stk_unknown(), false); continue; }
                let id = call_iid(i);
                if o == OP_CALL && is_mem_intrinsic_id(id) {
                    let r = stk_mem_intrinsic_access_range(i, opno, ptr);
                    var safe = false;
                    if stk_is_mem_transfer(id) { if opno != 1 && opno != 0 { safe = true; } }
                    else if opno != 0 { safe = true; }
                    safe = safe || stk_is_safe_access_scev(v, i, ai, sc_get_scev(cb_arg(i, 2)));
                    stk_add_range(ui, i, r, safe);
                    continue;
                }
                if returned_arg_operand(i) == v { stk_push_unique(wl, visited, i); }
                if opno >= cb_nargs(i) { stk_add_range(ui, i, stk_unknown(), false); continue; }
                if cb_is_byval_arg(i, opno) {
                    let t = cb_param_byval_type(i, opno);
                    let sz = dl_store_size(t) as u64;
                    let sc = dl_ty_scalable(t);
                    let r = stk_access_range_ts(v, ptr, sz, sc);
                    let safe = stk_is_safe_access_ts(v, i, ai, sz, sc);
                    stk_add_range(ui, i, r, safe);
                    continue;
                }
                let callee = strip_pointer_casts(cb_callee(i));
                let k = vals[callee].kind;
                if !(k == VK_FUNC || k == VK_ALIAS || k == VK_GVAR) { stk_add_range(ui, i, stk_unknown(), false); continue; }
                let offs = stk_offset_from(v, ptr);
                stk_call_emplace(ui, callee, opno, offs, true);
            } else {
                stk_push_unique(wl, visited, i);
            }
        }
    }
}

fn stk_new_ui(f: i64, key: i32) -> i64 {
    stk_uis.push(StkUi { range: rg_empty(stk_ps), cb: stk_calls.len, ce: stk_calls.len, rcb: 0, rce: 0 });
    stk_ui_key.push(key);
    return stk_uis.len - 1;
}

// StackSafetyLocalAnalysis::run
fn stk_local_run(f: i32, fk: i64) {
    dt_invalidate(f, DT_DOM);
    li_invalidate(f);
    scev_invalidate(f);
    scev_get(f);
    var allocas: i32[>..<] = [];
    var bb = func_first_block(f);
    while bb >= 0 {
        var i = block_first(bb);
        while i >= 0 { if iop(i) == OP_ALLOCA { allocas.push(i); } i = inst_next(i); }
        bb = block_next(bb);
    }
    sl_must = true;
    sl_init(f, allocas);
    sl_run();
    sl_must = false;
    stk_fn_ui_b.push(stk_uis.len);
    for ai in allocas {
        let ui = stk_new_ui(fk, ai);
        stk_analyze_all_uses(ai, ui);
    }
    stk_fn_ui_p.push(stk_uis.len);
    for k in func_nargs(f) {
        let a = func_arg(f, k);
        if ty_kind(vals[a].ty) != TK_PTR || aset_has(arg_attrs(a), AK_ByVal) { continue; }
        let ui = stk_new_ui(fk, k as i32);
        stk_analyze_all_uses(a, ui);
    }
    stk_fn_ui_e.push(stk_uis.len);
    scev_invalidate(f);
}

// findCalleeInModule(GV): -1 = nullptr
fn stk_find_callee_in_module(gv0: i32) -> i32 {
    var gv = gv0;
    while gv >= 0 {
        if ig_is_declaration(gv) || gv_is_interposable(gv, true) || globs[glob_of(gv)].dso_local == 0 { return -1; }
        if vals[gv].kind == VK_FUNC { return gv; }
        if vals[gv].kind != VK_ALIAS { return -1; }
        let a = ig_aliasee_object(gv);
        if a == gv { return -1; }
        gv = a;
    }
    return -1;
}

// resolveAllCalls(Use, Index = nullptr): the resolved calls become the ui's run in stk_rcalls
fn stk_resolve_all_calls(ui: i64) {
    // the local std::map's order: (ParamNo, Callee)
    let lb = stk_uis[ui].cb;
    var q: i64 = lb + 1;
    while q < stk_uis[ui].ce {
        let x = stk_calls[q];
        var j = q - 1;
        while j >= lb && (stk_calls[j].param > x.param || (stk_calls[j].param == x.param && stk_calls[j].callee > x.callee)) {
            stk_calls[j + 1] = stk_calls[j];
            j--;
        }
        stk_calls[j + 1] = x;
        q++;
    }
    let b = stk_rcalls.len;
    stk_uis[ui].rcb = b;
    stk_uis[ui].rce = b;
    for k in stk_uis[ui].cb..stk_uis[ui].ce {
        let c = stk_calls[k];
        let f = stk_find_callee_in_module(c.callee);
        if f >= 0 {
            var present = false;
            for j in b..stk_rcalls.len { if stk_rcalls[j].callee == f && stk_rcalls[j].param == c.param { present = true; } }
            if !present { stk_rcalls.push(StkCall { callee: f, param: c.param, range: c.range }); }
            continue;
        }
        stk_uis[ui].range = stk_union_no_wrap(stk_uis[ui].range, rg_full(stk_ps));
        break;
    }
    // the std::map order: (ParamNo, Callee)
    var k: i64 = b + 1;
    while k < stk_rcalls.len {
        let x = stk_rcalls[k];
        var j = k - 1;
        while j >= b && (stk_rcalls[j].param > x.param || (stk_rcalls[j].param == x.param && stk_rcalls[j].callee > x.callee)) {
            stk_rcalls[j + 1] = stk_rcalls[j];
            j--;
        }
        stk_rcalls[j + 1] = x;
        k++;
    }
    stk_uis[ui].rce = stk_rcalls.len;
}

// ---------------------------------------------------------------------------------------------
// StackSafetyDataFlowAnalysis and createGlobalStackSafetyInfo

fn stk_fn_index(f: i32) -> i64 { for x, k in stk_fns { if x == f { return k as i64; } } return -1; }

// getArgumentAccessRange(Callee, ParamNo, Offsets)
fn stk_argument_access_range(callee: i32, param: i64, offs: CRange) -> CRange {
    let fk = stk_fn_index(callee);
    if fk < 0 { return stk_unknown(); }
    var ui: i64 = -1;
    for k in stk_fn_ui_p[fk]..stk_fn_ui_e[fk] { if stk_ui_key[k] as i64 == param { ui = k; } }
    if ui < 0 { return stk_unknown(); }
    let acc = stk_uis[ui].range;
    if rg_is_empty(acc) { return acc; }
    if rg_is_full(acc) { return stk_unknown(); }
    return stk_add_overflow_never(acc, offs);
}

// updateOneUse(US, UpdateToFullSet)
fn stk_update_one_use(ui: i64, to_full: bool) -> bool {
    var changed = false;
    for k in stk_uis[ui].rcb..stk_uis[ui].rce {
        let c = stk_rcalls[k];
        let cr = stk_argument_access_range(c.callee, c.param, c.range);
        if !rg_contains(stk_uis[ui].range, cr) {
            changed = true;
            if to_full { stk_uis[ui].range = stk_unknown(); }
            else { stk_uis[ui].range = stk_union_no_wrap(stk_uis[ui].range, cr); }
        }
    }
    return changed;
}

var stk_callers_of: i64[>..<];    // Callers: (callee fn index, caller fn index) pairs in insertion order
var stk_callers_by: i64[>..<];
var stk_worklist: i64[>..<];

// updateOneNode(Callee, FS)
fn stk_update_one_node(fk: i64) {
    let to_full = stk_fn_update_count[fk] > flag_int("stack-safety-max-iterations", 20);
    var changed = false;
    for k in stk_fn_ui_p[fk]..stk_fn_ui_e[fk] { if stk_update_one_use(k, to_full) { changed = true; } }
    if changed {
        for j in stk_callers_of.len {
            if stk_callers_of[j] != fk { continue; }
            let c = stk_callers_by[j];
            var present = false;
            for w in stk_worklist { if w == c { present = true; } }
            if !present { stk_worklist.push(c); }
        }
        stk_fn_update_count[fk] = stk_fn_update_count[fk] + 1;
    }
}

// runDataFlow
fn stk_run_dataflow() {
    stk_callers_of.clear();
    stk_callers_by.clear();
    stk_worklist.clear();
    for fk in stk_fns.len {
        var callees: i64[>..<] = [];
        for k in stk_fn_ui_p[fk]..stk_fn_ui_e[fk] {
            for j in stk_uis[k].rcb..stk_uis[k].rce {
                let ck = stk_fn_index(stk_rcalls[j].callee);
                var present = false;
                for x in callees { if x == ck { present = true; } }
                if !present { callees.push(ck); }
            }
        }
        sort(callees) { a, b => a < b };
        for c in callees { stk_callers_of.push(c); stk_callers_by.push(fk as i64); }
    }
    for fk in stk_fns.len { stk_update_one_node(fk as i64); }
    while stk_worklist.len > 0 {
        let c = stk_worklist.pop();
        stk_update_one_node(c);
    }
}

// StackSafetyGlobalInfo::getInfo
fn stk_get_info() {
    if stk_computed { return; }
    stk_computed = true;
    stk_ps = dl_ptr(0).bits;
    stk_uis.clear(); stk_calls.clear(); stk_rcalls.clear(); stk_fns.clear();
    stk_fn_ui_b.clear(); stk_fn_ui_p.clear(); stk_fn_ui_e.clear(); stk_ui_key.clear(); stk_fn_update_count.clear();
    stk_unsafe_ui.clear(); stk_unsafe_inst.clear();
    var f = modules[stk_m].first_func;
    while f >= 0 { if !func_is_decl(f) { stk_fns.push(f); } f = globs[glob_of(f)].next; }
    sort(stk_fns) { a, b => a < b };
    if stk_fns.len == 0 { return; }
    for fk in stk_fns.len { stk_local_run(stk_fns[fk], fk as i64); stk_fn_update_count.push(0); }
    // createGlobalStackSafetyInfo
    for fk in stk_fns.len {
        for k in stk_fn_ui_p[fk]..stk_fn_ui_e[fk] {
            stk_resolve_all_calls(k);
            if rg_is_full(stk_uis[k].range) { stk_uis[k].rce = stk_uis[k].rcb; }
        }
    }
    stk_run_dataflow();
    for fk in stk_fns.len {
        for k in stk_fn_ui_b[fk]..stk_fn_ui_p[fk] {
            stk_resolve_all_calls(k);
            for j in stk_uis[k].rcb..stk_uis[k].rce {
                let c = stk_rcalls[j];
                stk_uis[k].range = stk_union_no_wrap(stk_uis[k].range, stk_argument_access_range(c.callee, c.param, c.range));
            }
            let ai = stk_ui_key[k];
            if rg_contains(stk_static_alloca_size_range(ai), stk_uis[k].range) {
                while stk_safe.len <= (ai as i64) { stk_safe.push(0); }
                stk_safe[ai] = 1;
            }
        }
    }
    for j in stk_unsafe_ui.len {
        let ui = stk_unsafe_ui[j];
        // only the allocas' unsafe accesses
        var is_alloca = false;
        for fk in stk_fns.len { if ui >= stk_fn_ui_b[fk] && ui < stk_fn_ui_p[fk] { is_alloca = true; } }
        if !is_alloca { continue; }
        let i = stk_unsafe_inst[j];
        while stk_unsafe.len <= (i as i64) { stk_unsafe.push(0); }
        stk_unsafe[i] = 1;
    }
    if flag_bool("stack-safety-print", false) { stk_errs_global_info(); }
}

// ---------------------------------------------------------------------------------------------
// Printing: operator<<(UseInfo), FunctionInfo::print, StackSafetyPrinterPass (print<stack-safety-local>),
// StackSafetyGlobalPrinterPass (print-stack-safety)

// the run of `ui`'s local calls in std::map order (ParamNo, Callee)
fn stk_sort_calls(ui: i64) {
    let lb = stk_uis[ui].cb;
    var q: i64 = lb + 1;
    while q < stk_uis[ui].ce {
        let x = stk_calls[q];
        var j = q - 1;
        while j >= lb && (stk_calls[j].param > x.param || (stk_calls[j].param == x.param && stk_calls[j].callee > x.callee)) {
            stk_calls[j + 1] = stk_calls[j];
            j--;
        }
        stk_calls[j + 1] = x;
        q++;
    }
}

// operator<<(raw_ostream &, const UseInfo &)
fn stk_errs_use_info(ui: i64) {
    sc_errs_range(stk_uis[ui].range);
    stk_sort_calls(ui);
    // std::map<CallInfo> orders callees by their Function's address: value-id order for the parsed functions,
    // unknown for a declaration AutoUpgrade created (malloc reuses the freed old declarations)
    for k in stk_uis[ui].cb + 1..stk_uis[ui].ce {
        let a = stk_calls[k - 1];
        let b = stk_calls[k];
        if a.param == b.param && (au_is_new_decl(a.callee) || au_is_new_decl(b.callee)) {
            stk_fail("printing the calls of an address passed to an auto-upgraded intrinsic and another function as the same argument (the order is by Function address)");
        }
    }
    for k in stk_uis[ui].cb..stk_uis[ui].ce {
        let c = stk_calls[k];
        errs(str(", @", val_name(c.callee), "(arg", c.param, ", "));
        sc_errs_range(c.range);
        errs(")");
    }
}

// FunctionInfo::print(O, F->getName(), F) for the function `fk`
fn stk_errs_function_info(f: i32, fk: i64) {
    errs(str("  @", val_name(f)));
    if globs[glob_of(f)].dso_local == 0 { errs(" dso_preemptable"); }
    if gv_is_interposable(f, true) { errs(" interposable"); }
    errs("\n    args uses:\n");
    for k in stk_fn_ui_p[fk]..stk_fn_ui_e[fk] {
        errs(str("      ", val_name(func_arg(f, stk_ui_key[k] as i64)), "[]: "));
        stk_errs_use_info(k);
        errs("\n");
    }
    errs("    allocas uses:\n");
    // the allocas in instruction order (the order stk_local_run numbered them in)
    for k in stk_fn_ui_b[fk]..stk_fn_ui_p[fk] {
        let ai = stk_ui_key[k];
        errs(str("      ", val_name(ai), "["));
        sc_errs_ap_signed(stk_static_alloca_size_range(ai).hi);
        errs("]: ");
        stk_errs_use_info(k);
        errs("\n");
    }
}

fn stk_clear_all() {
    stk_uis.clear(); stk_calls.clear(); stk_rcalls.clear(); stk_fns.clear();
    stk_fn_ui_b.clear(); stk_fn_ui_p.clear(); stk_fn_ui_e.clear(); stk_ui_key.clear(); stk_fn_update_count.clear();
    stk_unsafe_ui.clear(); stk_unsafe_inst.clear();
}

// StackSafetyPrinterPass::run
fn stk_print_local(f: i32) {
    errs(str("'Stack Safety Local Analysis' for function '", val_name(f), "'\n"));
    st_touch(f);   // the AssumptionCache SCEV needs gets TTI: the subtarget's feature warnings
    stk_clear_all();
    stk_ps = dl_ptr(0).bits;
    stk_local_run(f, 0);
    stk_errs_function_info(f, 0);
    errs("\n");
    stk_clear_all();
    stk_computed = false;
}

// CallBase::hasByValArgument: the call site's own attributes only
fn stk_call_has_byval_argument(i: i32) -> bool {
    for k in cb_nargs(i) { if aset_has(alist_param(insts[inst_of(i)].attrs, k), AK_ByVal) { return true; } }
    return false;
}

// StackSafetyGlobalPrinterPass::run
fn stk_print_global(m: i32) {
    errs(str("'Stack Safety Analysis' for module '", module_identifier(m), "'\n"));
    var g = modules[m].first_func;
    while g >= 0 { if !func_is_decl(g) { st_touch(g); } g = globs[glob_of(g)].next; }
    stk_reset(m);
    stk_get_info();
    stk_errs_global_info();
    // the next query (another pass) recomputes the info over the module as it is then
    stk_computed = false;
}

// StackSafetyGlobalInfo::print
fn stk_errs_global_info() {
    for fk in stk_fns.len {
        let f = stk_fns[fk];
        stk_errs_function_info(f, fk as i64);
        errs("    safe accesses:\n");
        var bb = func_first_block(f);
        while bb >= 0 {
            var i = block_first(bb);
            while i >= 0 {
                let o = iop(i);
                var acc = o == OP_STORE || o == OP_LOAD || o == OP_CMPXCHG || o == OP_ATOMICRMW;
                if o == OP_CALL && (is_mem_intrinsic_id(call_iid(i)) || stk_call_has_byval_argument(i)) { acc = true; }
                if acc && !((i as i64) < stk_unsafe.len && stk_unsafe[i] != 0) {
                    errs("     ");
                    errs_inst(i, f);
                    errs("\n");
                }
                i = inst_next(i);
            }
            bb = block_next(bb);
        }
        errs("\n");
    }
}

// ---------------------------------------------------------------------------------------------
// StackLifetimePrinterPass (print<stack-lifetime><may|must>): StackLifetime::print with the
// LifetimeAnnotationWriter (emitBasicBlockStartAnnot, printInfoComment)

// "  ; Alive: <names>\n" for the allocas `alive` (sorted by name, joined by spaces)
fn stk_alive_line(alive: const i32[:], line: u8[>..]&) {
    var names: i32[>..<] = [];
    for a in alive { names.push(a); }
    sort(names) { a, b => bytes_cmp(val_name(a), val_name(b)) < 0 };
    line.append("  ; Alive: <");
    for a, k in names {
        if k > 0 { line.push(' '); }
        line.append(val_name(a));
    }
    line.append(">\n");
}

fn stk_print_lifetime(f: i32, must: bool) {
    var allocas: i32[>..<] = [];
    var bb = func_first_block(f);
    while bb >= 0 {
        var i = block_first(bb);
        while i >= 0 { if iop(i) == OP_ALLOCA { allocas.push(i); } i = inst_next(i); }
        bb = block_next(bb);
    }
    sl_must = must;
    sl_init(f, allocas);
    sl_run();
    sl_must = false;
    pr_annot_reset();
    var alive: i32[>..<] = [];
    var line: u8[>..] = [];
    bb = func_first_block(f);
    while bb >= 0 {
        let bi = sl_block_index(bb);
        if bi >= 0 {
            // printInstrAlive(BlockInstRange[BB].first)
            alive.clear();
            for a, k in sl_allocas { if ssb_test(sl_ranges[k], sl_bstart[bi]) { alive.push(a); } }
            line.clear();
            stk_alive_line(alive, line);
            pr_annot_set(bb, line);
            var i = block_first(bb);
            while i >= 0 {
                alive.clear();
                for a in sl_allocas { if stk_is_alive_after(a, i) { alive.push(a); } }
                line.clear();
                line.push('\n');
                stk_alive_line(alive, line);
                pr_info_set(i, line);
                i = inst_next(i);
            }
        }
        bb = block_next(bb);
    }
    mssa_print_function(f);
}
