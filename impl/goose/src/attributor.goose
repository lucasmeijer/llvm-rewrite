// The Attributor framework: a port of llvm/lib/Transforms/IPO/Attributor.cpp (runAttributorOnFunctions,
// Attributor::run, runTillFixpoint, updateAA, manifestAttributes, identifyDefaultAbstractAttributes, hasAttr /
// getAttrs / manifestAttrs / removeAttrs on the AttrsMap, SubsumingPositionIterator,
// InformationCache::initializeInformationCache, recordDependence) and of the templates in
// llvm/include/llvm/Transforms/IPO/Attributor.h (IRPosition, the integer states, getOrCreateAAFor, lookupAAFor,
// shouldInitialize / shouldUpdateAA, IRAttribute::isImpliedByIR / manifest, AA::hasAssumedIRAttr), of
// MustBeExecutedContextExplorer from llvm/lib/Analysis/MustExecute.cpp and of fillMapFromAssume /
// getKnowledgeFromUse from llvm/lib/Analysis/AssumeBundleQueries.cpp.
//
// Design (DESIGN.md: data, not objects): an abstract attribute is a row of `aas` with a kind tag (AK_* below are
// the AA kinds, `K_*`) and its IRPosition; LLVM's virtual initialize / updateImpl / manifest /
// indicatePessimisticFixpoint are switches on (kind, position kind) in attributor_aas.goose. Variable-length state
// (dependences, lists, sets) lives in the run's own pools: vectors `av_*` (runs copied when they grow) and one
// hash table `ah_*` keyed by (map id, key). Everything is reset at the start of each Attributor run (the CGSCC
// pass makes a new Attributor per SCC, as LLVM does). The AA code is one big recursive cycle (getAAFor ->
// initialize/update -> getAAFor), so it keeps no growable locals: scratch lists are runs on `at_stk` with a mark.
// The checkForAll* helpers take trailing blocks (the predicate), so the liveness checks stay interleaved with the
// predicate exactly as in LLVM.
import std;
import ir;
import irutil;
import calls;
import instinfo;
import gen_attrs;
import gen_iids;
import flags;
import analyses;
import vt;
import autoupgrade;
import build_libcalls;
import memloc;
import inline_cost;
import function_attrs;
import domtree;
import loopinfo;
import attributor_query;
import attributor_aas;
import tli;

// ---------------------------------------------------------------------------------------------
// Pools: vectors of i64 (handle -> run in avd) and a hash map keyed by (map id, key)

struct AVR { at: i32, n: i32, cap: i32 }
var avr: AVR[>..];
var avd: i64[>..];

fn av_new() -> i32 { let h = avr.len as i32; avr.push(AVR { at: 0, n: 0, cap: 0 }); return h; }
fn av_len(h: i32) -> i64 { if h < 0 { 0 } else { avr[h].n as i64 } }
fn av_get(h: i32, k: i64) -> i64 { avd[(avr[h].at as i64) + k] }
fn av_geti(h: i32, k: i64) -> i32 { avd[(avr[h].at as i64) + k] as i32 }
fn av_set(h: i32, k: i64, v: i64) { avd[(avr[h].at as i64) + k] = v; }
fn av_clear(h: i32) { if h >= 0 { avr[h].n = 0; } }
fn av_reserve(h: i32, need: i64) {
    let cap = avr[h].cap as i64;
    if need <= cap { return; }
    var ncap = cap * 2;
    if ncap < 4 { ncap = 4; }
    while ncap < need { ncap *= 2; }
    let nat = avd.len;
    let at = avr[h].at as i64;
    let n = avr[h].n as i64;
    for k in n { let e = avd[at + k]; avd.push(e); }
    for k in ncap - n { avd.push(0); }
    avr[h].at = nat as i32;
    avr[h].cap = ncap as i32;
}
fn av_push(h: i32, v: i64) {
    let n = avr[h].n as i64;
    av_reserve(h, n + 1);
    avd[(avr[h].at as i64) + n] = v;
    avr[h].n = (n + 1) as i32;
}
fn av_pop(h: i32) -> i64 { let n = avr[h].n as i64; let v = av_get(h, n - 1); avr[h].n = (n - 1) as i32; return v; }
fn av_back(h: i32) -> i64 { av_get(h, av_len(h) - 1) }
fn av_find(h: i32, v: i64) -> i64 { for k in av_len(h) { if av_get(h, k) == v { return k; } } return -1; }
fn av_has(h: i32, v: i64) -> bool { av_find(h, v) >= 0 }
// SetVector::insert on a small vector (linear)
fn av_insert(h: i32, v: i64) -> bool { if av_has(h, v) { return false; } av_push(h, v); return true; }
fn av_truncate(h: i32, n: i64) { avr[h].n = n as i32; }
// erase element k, keeping the order (shift down)
fn av_erase_at(h: i32, k: i64) {
    let n = av_len(h);
    for j in k..n - 1 { av_set(h, j, av_get(h, j + 1)); }
    avr[h].n = (n - 1) as i32;
}
fn av_copy(dst: i32, src: i32) { av_clear(dst); let n = av_len(src); for k in n { av_push(dst, av_get(src, k)); } }
// a new vector that is a copy of src
fn av_dup(src: i32) -> i32 { let h = av_new(); if src >= 0 { av_copy(h, src); } return h; }

struct AHE { m: u32, used: bool, k: u64, v: i64 }
var ah_tab: AHE[>..];
var ah_n: i64 = 0;
var ah_maps: u32 = 0;

fn ah_new_map() -> u32 { ah_maps += 1; return ah_maps; }
fn ah_hash(m: u32, k: u64) -> u64 {
    var h = k * 0x9E3779B97F4A7C15;
    h ^= (m as u64) * 0xC2B2AE3D27D4EB4F;
    h ^= h >> 29;
    return h;
}
fn ah_slot(m: u32, k: u64) -> i64 {
    let mask = ah_tab.len - 1;
    var j = (ah_hash(m, k) as i64) & mask;
    loop {
        let e = ah_tab[j];
        if !e.used || (e.m == m && e.k == k) { return j; }
        j = (j + 1) & mask;
    }
    return -1;
}
fn ah_grow() {
    var cap: i64 = 1024;
    while cap < (ah_n + 1) * 2 { cap *= 2; }
    if ah_tab.len >= cap { return; }
    var old: AHE[>..] = [];
    for e in ah_tab { if e.used { old.push(e); } }
    ah_tab.clear();
    ah_tab.resize(cap, AHE { m: 0, used: false, k: 0, v: 0 });
    for e in old { let j = ah_slot(e.m, e.k); ah_tab[j] = e; }
}
fn ah_get(m: u32, k: u64, dflt: i64) -> i64 {
    if ah_tab.len == 0 { return dflt; }
    let j = ah_slot(m, k);
    if !ah_tab[j].used { return dflt; }
    return ah_tab[j].v;
}
fn ah_has(m: u32, k: u64) -> bool {
    if ah_tab.len == 0 { return false; }
    return ah_tab[ah_slot(m, k)].used;
}
fn ah_set(m: u32, k: u64, v: i64) {
    if ah_tab.len == 0 || (ah_n + 1) * 2 > ah_tab.len { ah_grow(); }
    let j = ah_slot(m, k);
    if !ah_tab[j].used { ah_n += 1; }
    ah_tab[j] = AHE { m: m, used: true, k: k, v: v };
}
// insert if absent; true if inserted
fn ah_add(m: u32, k: u64) -> bool { if ah_has(m, k) { return false; } ah_set(m, k, 1); return true; }
fn ah_reset() { ah_tab.clear(); ah_n = 0; ah_maps = 0; }

// Scratch for the recursive AA code: runs on at_stk from a mark (truncate with at_stk.resize(mark)).
var at_stk: i64[>..<];
fn at_mark() -> i64 { at_stk.len }
fn at_release(m: i64) { at_stk.resize(m); }

fn atr_fatal(what: const u8[:]) { fatal(str("attributor: ", what)); }
fn atr_not_ported(what: const u8[:]) { fatal(str("attributor: ", what, " is not ported yet")); }

// ---------------------------------------------------------------------------------------------
// IRPosition

let OV_NOVAL: i32 = -2;      // std::optional<Value *> without a value; -1 (nullptr) is "unknown"

let IRP_ENC_VALUE: u8 = 0;
let IRP_ENC_RETURNED: u8 = 1;
let IRP_ENC_FLOATING_FUNCTION: u8 = 2;
let IRP_ENC_CSARG: u8 = 3;       // v is a use id

let IPK_INVALID: u8 = 0;
let IPK_FLOAT: u8 = 1;
let IPK_RETURNED: u8 = 2;
let IPK_CS_RETURNED: u8 = 3;
let IPK_FUNCTION: u8 = 4;
let IPK_CALL_SITE: u8 = 5;
let IPK_ARGUMENT: u8 = 6;
let IPK_CS_ARGUMENT: u8 = 7;

// ctx: IRPosition's CallBaseContext (-1: none)
struct Irp { enc: u8, v: i32, ctx: i32 }

fn irp_invalid() -> Irp { Irp { enc: IRP_ENC_VALUE, v: -1, ctx: -1 } }
fn irp_eq(a: Irp, b: Irp) -> bool { a.enc == b.enc && a.v == b.v && a.ctx == b.ctx }
fn irp_is_call(v: i32) -> bool { v >= 0 && vals[v].kind == VK_INST && is_callbase(v) }
fn irp_strip_ctx(p: Irp) -> Irp { Irp { enc: p.enc, v: p.v, ctx: -1 } }

fn irp_float(v: i32, ctx: i32) -> Irp {
    if vals[v].kind == VK_FUNC || irp_is_call(v) { return Irp { enc: IRP_ENC_FLOATING_FUNCTION, v: v, ctx: ctx }; }
    return Irp { enc: IRP_ENC_VALUE, v: v, ctx: ctx };
}
fn irp_value_ctx(v: i32, ctx: i32) -> Irp {
    if vals[v].kind == VK_ARG { return Irp { enc: IRP_ENC_VALUE, v: v, ctx: ctx }; }
    if irp_is_call(v) { return Irp { enc: IRP_ENC_RETURNED, v: v, ctx: -1 }; }
    return irp_float(v, ctx);
}
fn irp_value(v: i32) -> Irp { irp_value_ctx(v, -1) }
fn irp_inst(i: i32) -> Irp { irp_float(i, -1) }
fn irp_inst_ctx(i: i32, ctx: i32) -> Irp { irp_float(i, ctx) }
fn irp_function(f: i32) -> Irp { Irp { enc: IRP_ENC_VALUE, v: f, ctx: -1 } }
fn irp_function_ctx(f: i32, ctx: i32) -> Irp { Irp { enc: IRP_ENC_VALUE, v: f, ctx: ctx } }
fn irp_returned(f: i32) -> Irp { Irp { enc: IRP_ENC_RETURNED, v: f, ctx: -1 } }
fn irp_returned_ctx(f: i32, ctx: i32) -> Irp { Irp { enc: IRP_ENC_RETURNED, v: f, ctx: ctx } }
fn irp_argument(a: i32) -> Irp { Irp { enc: IRP_ENC_VALUE, v: a, ctx: -1 } }
fn irp_argument_ctx(a: i32, ctx: i32) -> Irp { Irp { enc: IRP_ENC_VALUE, v: a, ctx: ctx } }
fn irp_cs_function(cb: i32) -> Irp { Irp { enc: IRP_ENC_VALUE, v: cb, ctx: -1 } }
fn irp_cs_returned(cb: i32) -> Irp { Irp { enc: IRP_ENC_RETURNED, v: cb, ctx: -1 } }
fn irp_cs_argument(cb: i32, k: i64) -> Irp { Irp { enc: IRP_ENC_CSARG, v: vals[cb].ops + (k as i32), ctx: -1 } }

fn irp_kind(p: Irp) -> u8 {
    if p.enc == IRP_ENC_CSARG { return IPK_CS_ARGUMENT; }
    if p.enc == IRP_ENC_FLOATING_FUNCTION { return IPK_FLOAT; }
    if p.v < 0 { return IPK_INVALID; }
    let k = vals[p.v].kind;
    if k == VK_ARG { return IPK_ARGUMENT; }
    if k == VK_FUNC { return if p.enc == IRP_ENC_RETURNED { IPK_RETURNED } else { IPK_FUNCTION }; }
    if irp_is_call(p.v) { return if p.enc == IRP_ENC_RETURNED { IPK_CS_RETURNED } else { IPK_CALL_SITE }; }
    return IPK_FLOAT;
}
fn irp_anchor(p: Irp) -> i32 { if p.enc == IRP_ENC_CSARG { uses[p.v].user } else { p.v } }
fn arg_parent(a: i32) -> i32 { args_parent[vals[a].sub] }
fn arg_no(a: i32) -> i64 { args_no[vals[a].sub] as i64 }
fn use_op_no(u: i32) -> i64 { (u - vals[uses[u].user].ops) as i64 }
// getCallSiteArgNo
fn irp_cs_arg_no(p: Irp) -> i64 {
    let k = irp_kind(p);
    if k == IPK_ARGUMENT { return arg_no(p.v); }
    if k == IPK_CS_ARGUMENT { return use_op_no(p.v); }
    return -1;
}
// getAssociatedArgument: a unique callback callee argument the call site operand is passed to, else the direct
// callee's argument
fn irp_assoc_arg(p: Irp) -> i32 {
    if irp_kind(p) == IPK_ARGUMENT { return p.v; }
    let argno = irp_cs_arg_no(p);
    if argno < 0 { return -1; }
    let cb = irp_anchor(p);
    var have_cand = false;
    var cand: i32 = -1;
    let m = at_mark();
    acs_callback_uses(cb);
    let e = at_stk.len;
    var j = m;
    while j < e {
        let u = at_stk[j] as i32;
        j += 1;
        let a = acs_from_use(u);
        let cf = acs_called_function(a);
        if cf < 0 { continue; }
        let na = acs_num_args(a);
        var stop = false;
        for k in na {
            if acs_arg_no(a, k) != argno { continue; }
            if have_cand { cand = -1; stop = true; break; }
            have_cand = true;
            cand = func_arg(cf, k);
        }
        if stop { break; }
    }
    at_release(m);
    if have_cand && cand >= 0 { return cand; }
    let callee = cb_callee(cb);
    if callee >= 0 && vals[callee].kind == VK_FUNC && func_nargs(callee) > argno { return func_arg(callee, argno); }
    return -1;
}
// getCalleeArgNo
fn irp_callee_arg_no(p: Irp) -> i64 {
    let a = irp_assoc_arg(p);
    if a >= 0 { return arg_no(a); }
    return irp_cs_arg_no(p);
}
fn irp_anchor_scope(p: Irp) -> i32 {
    let v = irp_anchor(p);
    if v < 0 { return -1; }
    let k = vals[v].kind;
    if k == VK_FUNC { return v; }
    if k == VK_ARG { return arg_parent(v); }
    if k == VK_INST { return inst_func(v); }
    return -1;
}
fn irp_assoc_fn(p: Irp) -> i32 {
    let a = irp_anchor(p);
    if irp_is_call(a) {
        let arg = irp_assoc_arg(p);
        if arg >= 0 { return arg_parent(arg); }
        let c = atr_strip_pointer_casts(cb_callee(a));
        if vals[c].kind == VK_FUNC { return c; }
        return -1;
    }
    return irp_anchor_scope(p);
}
// getCtxI
fn irp_ctx_i(p: Irp) -> i32 {
    let v = irp_anchor(p);
    if v < 0 { return -1; }
    let k = vals[v].kind;
    if k == VK_INST { return v; }
    var f: i32 = -1;
    if k == VK_ARG { f = arg_parent(v); } else if k == VK_FUNC { f = v; }
    if f >= 0 && !func_is_decl(f) { return block_first(func_entry(f)); }
    return -1;
}
fn irp_assoc_value(p: Irp) -> i32 {
    let a = irp_anchor(p);
    let n = irp_cs_arg_no(p);
    if n < 0 || vals[a].kind == VK_ARG { return a; }
    return cb_arg(a, n);
}
fn irp_assoc_type(p: Irp) -> i32 {
    if irp_kind(p) == IPK_RETURNED { return ty_fn_ret(globs[glob_of(irp_assoc_fn(p))].vty); }
    return vals[irp_assoc_value(p)].ty as i32;
}
fn irp_is_fn_interface(p: Irp) -> bool { let k = irp_kind(p); return k == IPK_FUNCTION || k == IPK_RETURNED || k == IPK_ARGUMENT; }
fn irp_is_function_scope(p: Irp) -> bool { let k = irp_kind(p); return k == IPK_CALL_SITE || k == IPK_FUNCTION; }
fn irp_is_any_call_site(p: Irp) -> bool { let k = irp_kind(p); return k == IPK_CALL_SITE || k == IPK_CS_RETURNED || k == IPK_CS_ARGUMENT; }
fn irp_is_argument_position(p: Irp) -> bool { let k = irp_kind(p); return k == IPK_ARGUMENT || k == IPK_CS_ARGUMENT; }
fn irp_function_scope(p: Irp) -> Irp {
    if irp_is_any_call_site(p) { return irp_cs_function(irp_anchor(p)); }
    return irp_function(irp_assoc_fn(p));
}

// The attribute index of a position: 0 = function, 1 = return, 2 + k = parameter k (fn_aset's encoding)
fn irp_attr_idx(p: Irp) -> i64 {
    let k = irp_kind(p);
    if k == IPK_FUNCTION || k == IPK_CALL_SITE { return 0; }
    if k == IPK_RETURNED || k == IPK_CS_RETURNED { return 1; }
    if k == IPK_ARGUMENT { return 2 + irp_callee_arg_no(p); }
    if k == IPK_CS_ARGUMENT { return 2 + irp_cs_arg_no(p); }
    atr_fatal("internal: no attribute index for a floating position");
    return 0;
}
fn irp_attr_list_anchor(p: Irp) -> i32 {
    let a = irp_anchor(p);
    if irp_is_call(a) { return a; }
    return irp_assoc_fn(p);
}
fn alist_set_at(l: i32, idx: i64) -> i32 {
    if l == 0 { return 0; }
    if idx == 0 { return alist_fn(l); }
    if idx == 1 { return alist_ret(l); }
    return alist_param(l, idx - 2);
}
fn alist_with_set_at(l: i32, idx: i64, s: i32) -> i32 {
    let mark = at_mark();
    let n = if l == 0 { 0 } else { alists[l].n as i64 };
    for j in 0..max(n, idx + 1) {
        var x: i32 = 0;
        if j < n { x = alist_runs[alists[l].at + j]; }
        if j == idx { x = s; }
        at_stk.push(x as i64);
    }
    var xs: i32[>..<] = [];
    for j in mark..at_stk.len { xs.push(at_stk[j] as i32); }
    at_release(mark);
    return alist_get(xs);
}

// ---------------------------------------------------------------------------------------------
// The integer states (IntegerStateBase with BitIntegerState / BooleanState / IncIntegerState semantics)

let BS_BIT: u8 = 0;   // BitIntegerState and BooleanState
let BS_INC: u8 = 1;   // IncIntegerState
struct BS { known: u64, assumed: u64, best: u64, worst: u64, mode: u8 }

fn bs_new(best: u64) -> BS { BS { known: 0, assumed: best, best: best, worst: 0, mode: BS_BIT } }
fn bs_new_inc(best: u64, worst: u64) -> BS { BS { known: worst, assumed: best, best: best, worst: worst, mode: BS_INC } }
fn bs_is_valid(s: BS) -> bool { s.assumed != s.worst }
fn bs_is_fix(s: BS) -> bool { s.assumed == s.known }
fn bs_optimistic(s: BS) -> BS { BS { known: s.assumed, assumed: s.assumed, best: s.best, worst: s.worst, mode: s.mode } }
fn bs_pessimistic(s: BS) -> BS { BS { known: s.known, assumed: s.known, best: s.best, worst: s.worst, mode: s.mode } }
fn bs_is_known(s: BS, bits: u64) -> bool { (s.known & bits) == bits }
fn bs_is_assumed(s: BS, bits: u64) -> bool { (s.assumed & bits) == bits }
fn bs_add_known(s: BS, bits: u64) -> BS { var r = s; r.assumed |= bits; r.known |= bits; return r; }
fn bs_intersect_assumed(s: BS, bits: u64) -> BS { var r = s; r.assumed = (s.assumed & bits) | s.known; return r; }
fn bs_remove_assumed(s: BS, bits: u64) -> BS { bs_intersect_assumed(s, ~bits) }
fn bs_remove_known(s: BS, bits: u64) -> BS { var r = s; r.known &= ~bits; return r; }
// BooleanState::setKnown / setAssumed
fn bs_set_known(s: BS, v: bool) -> BS { if v { return bs_add_known(s, 1); } return s; }
fn bs_set_assumed(s: BS, v: bool) -> BS { var r = s; r.assumed &= (s.known | (if v { 1 } else { 0 })); return r; }
// IncIntegerState::takeAssumedMinimum / takeKnownMaximum
fn bs_take_assumed_min(s: BS, v: u64) -> BS { var r = s; r.assumed = max(min(s.assumed, v), s.known); return r; }
fn bs_take_known_max(s: BS, v: u64) -> BS { var r = s; r.assumed = max(v, s.assumed); r.known = max(v, s.known); return r; }
// operator^= (handleNewAssumedValue)
fn bs_clamp(s: BS, r: BS) -> BS {
    if s.mode == BS_INC { return bs_take_assumed_min(s, r.assumed); }
    return bs_intersect_assumed(s, r.assumed);
}
// operator&= (joinAND)
fn bs_join_and(s: BS, r: BS) -> BS {
    var x = s;
    if s.mode == BS_INC { x.known = min(s.known, r.known); x.assumed = min(s.assumed, r.assumed); }
    else { x.known &= r.known; x.assumed &= r.assumed; }
    return x;
}
// operator+= (handleNewKnownValue)
fn bs_add_known_of(s: BS, r: BS) -> BS {
    if s.mode == BS_INC { return bs_take_known_max(s, r.known); }
    return bs_add_known(s, r.known);
}

// ---------------------------------------------------------------------------------------------
// Abstract attributes

let AAK_NO_UNWIND: u8 = 0;
let AAK_NO_SYNC: u8 = 1;
let AAK_NO_FREE: u8 = 2;
let AAK_NON_NULL: u8 = 3;
let AAK_MUST_PROGRESS: u8 = 4;
let AAK_NO_RECURSE: u8 = 5;
let AAK_WILL_RETURN: u8 = 6;
let AAK_INTRA_REACH: u8 = 7;
let AAK_NO_RETURN: u8 = 8;
let AAK_NO_CAPTURE: u8 = 9;
let AAK_MEM_BEHAVIOR: u8 = 10;
let AAK_MEM_LOCATION: u8 = 11;
let AAK_DENORMAL_FP: u8 = 12;
let AAK_NO_FPCLASS: u8 = 13;
let AAK_CALL_EDGES: u8 = 14;
let AAK_INTER_REACH: u8 = 15;
let AAK_UNDERLYING_OBJECTS: u8 = 16;   // the last kind AttributorLight allows
let AAK_IS_DEAD: u8 = 17;
let AAK_UNDEFINED_BEHAVIOR: u8 = 18;
let AAK_HEAP_TO_STACK: u8 = 19;
let AAK_NON_CONVERGENT: u8 = 20;
let AAK_NO_ALIAS: u8 = 21;
let AAK_DEREFERENCEABLE: u8 = 22;
let AAK_ALIGN: u8 = 23;
let AAK_INSTANCE_INFO: u8 = 24;
let AAK_PRIVATIZABLE_PTR: u8 = 25;
let AAK_VALUE_CONSTANT_RANGE: u8 = 26;
let AAK_POTENTIAL_CONSTANT_VALUES: u8 = 27;
let AAK_POTENTIAL_VALUES: u8 = 28;
let AAK_NO_UNDEF: u8 = 29;
let AAK_POINTER_INFO: u8 = 30;
let AAK_ASSUMPTION_INFO: u8 = 31;
let AAK_INVARIANT_LOAD_POINTER: u8 = 32;
let AAK_ADDRESS_SPACE: u8 = 33;
let AAK_NO_ALIAS_ADDR_SPACE: u8 = 34;
let AAK_ALLOCATION_INFO: u8 = 35;
let AAK_INDIRECT_CALL_INFO: u8 = 36;
let AAK_GLOBAL_VALUE_INFO: u8 = 37;
// the AAs of OpenMPOpt.cpp (not ported yet)
let AAK_ICV_TRACKER: u8 = 38;
let AAK_EXECUTION_DOMAIN: u8 = 39;
let AAK_HEAP_TO_SHARED: u8 = 40;
let AAK_KERNEL_INFO: u8 = 41;
let AAK_FOLD_RUNTIME_CALL: u8 = 42;
let AAK_LIGHT_LAST: u8 = 16;

fn aa_kind_name(k: u8) -> const u8[:] {
    return match k as i64 {
        0 => "AANoUnwind", 1 => "AANoSync", 2 => "AANoFree", 3 => "AANonNull", 4 => "AAMustProgress",
        5 => "AANoRecurse", 6 => "AAWillReturn", 7 => "AAIntraFnReachability", 8 => "AANoReturn",
        9 => "AANoCapture", 10 => "AAMemoryBehavior", 11 => "AAMemoryLocation", 12 => "AADenormalFPMath",
        13 => "AANoFPClass", 14 => "AACallEdges", 15 => "AAInterFnReachability", 16 => "AAUnderlyingObjects",
        17 => "AAIsDead", 18 => "AAUndefinedBehavior", 19 => "AAHeapToStack", 20 => "AANonConvergent",
        21 => "AANoAlias", 22 => "AADereferenceable", 23 => "AAAlign", 24 => "AAInstanceInfo",
        25 => "AAPrivatizablePtr", 26 => "AAValueConstantRange", 27 => "AAPotentialConstantValues",
        28 => "AAPotentialValues", 29 => "AANoUndef", 30 => "AAPointerInfo", 31 => "AAAssumptionInfo",
        32 => "AAInvariantLoadPointer", 33 => "AAAddressSpace", 34 => "AANoAliasAddrSpace",
        35 => "AAAllocationInfo", 36 => "AAIndirectCallInfo", 37 => "AAGlobalValueInfo",
        38 => "AAICVTracker", 39 => "AAExecutionDomain", 40 => "AAHeapToShared", 41 => "AAKernelInfo",
        42 => "AAFoldRuntimeCall",
        _ => "AA?",
    };
}

let DEP_REQUIRED: u8 = 0;
let DEP_OPTIONAL: u8 = 1;
let DEP_NONE: u8 = 2;

// One abstract attribute. `s` is the integer / boolean state (for DerefState: DerefBytesState), `g` a second one
// (DerefState::GlobalState). `deps` is AADepGraphNode::Deps (a SetVector of (aa << 1) | dep class). `x` indexes
// the kind's extension table (see the *_ext tables of the AA files), h0..h3 are kind-specific vectors, u0/u1 and
// b0/b1 kind-specific scalars (documented where the kind uses them).
struct AA {
    kind: u8, pk: u8, pos: Irp, s: BS, g: BS, deps: i32, x: i32,
    h0: i32, h1: i32, h2: i32, h3: i32, u0: u64, u1: u64, b0: bool, b1: bool,
}
var aas: AA[>..];

let PH_SEEDING: u8 = 0;
let PH_UPDATE: u8 = 1;
let PH_MANIFEST: u8 = 2;
let PH_CLEANUP: u8 = 3;

// The Attributor and its AttributorConfig
var at_functions: i32[>..];        // Functions (a SetVector)
var at_fn_set: u32 = 0;            // map: function -> 1
var at_is_module_pass = false;
var at_cached_only = false;        // AnalysisGetter(FAM, CachedOnly)
var at_light = false;              // AC.Allowed = the AttributorLight set
var at_use_liveness = true;
var at_delete_fns = false;
var at_rewrite_signatures = true;
var at_closed_world = false;
var at_default_init_live_internals = true;
var at_omp_init_callback = false;     // AC.InitializationCallback = OpenMPOpt::registerAAsForFunction
var at_ipo_amendable_kernels = false;  // AC.IPOAmendableCB: functions with the "kernel" attribute
var at_phase: u8 = 0;
var at_aa_map: u32 = 0;            // AAMap: aa_key -> aa
var at_ctx_map: u32 = 0;           // call base contexts interned for the AA map keys
var at_ctx_n: i64 = 0;
var at_root: i32 = -1;             // DG.SyntheticRoot.Deps (vector of aa)
var at_dep_stack: i32 = -1;        // DependenceStack: a vector of vectors of (from, to, class) packed
var at_init_chain: i64 = 0;
var at_query_awaiting: i32 = -1;   // QueryAAsAwaitingUpdate (SetVector)
var at_attrs_map: u32 = 0;         // AttrsMap: anchor -> attribute list
var at_attrs_anchors: i32 = -1;    // the anchors in the AttrsMap (to write them back)
var at_visited_fns: u32 = 0;

// cl::opts
var at_max_iterations: i64 = 32;
var at_max_init_chain: i64 = 1024;
var at_annotate_decl_cs = false;
var at_enable_heap_to_stack = true;
var at_allow_shallow_wrappers = false;
var at_allow_deep_wrappers = false;
var at_print_dep = false;
var at_call_site_specific = false;
var at_simplify_all_loads = true;
var at_closed_world_given = false;
var at_closed_world_opt = false;
var at_max_spec_per_cb: i64 = 4294967295;
var at_max_spec_given = false;
var at_manifest_internal = false;
var at_max_heap_to_stack_size: i64 = 128;
var at_max_potential_values: i64 = 7;
var at_max_potential_values_iterations: i64 = 64;

fn atr_read_options() {
    at_max_iterations = flag_int("attributor-max-iterations", 32);
    at_max_init_chain = flag_int("attributor-max-initialization-chain-length", 1024);
    at_annotate_decl_cs = flag_bool("attributor-annotate-decl-cs", false);
    at_enable_heap_to_stack = flag_bool("enable-heap-to-stack-conversion", true);
    at_allow_shallow_wrappers = flag_bool("attributor-allow-shallow-wrappers", false);
    at_allow_deep_wrappers = flag_bool("attributor-allow-deep-wrappers", false);
    at_print_dep = flag_bool("attributor-print-dep", false);
    at_call_site_specific = flag_bool("attributor-enable-call-site-specific-deduction", false);
    at_simplify_all_loads = flag_bool("attributor-simplify-all-loads", true);
    at_closed_world_given = flag_given("attributor-assume-closed-world");
    at_closed_world_opt = flag_bool("attributor-assume-closed-world", false);
    at_max_spec_per_cb = flag_int("attributor-max-specializations-per-call-base", 4294967295);
    at_max_spec_given = flag_given("attributor-max-specializations-per-call-base");
    at_manifest_internal = flag_bool("attributor-manifest-internal", false);
    at_max_heap_to_stack_size = flag_int("max-heap-to-stack-size", 128);
    at_max_potential_values = flag_int("attributor-max-potential-values", 7);
    at_max_potential_values_iterations = flag_int("attributor-max-potential-values-iterations", 64);
    if flag_bool("attributor-print-call-graph", false) { atr_fatal("-attributor-print-call-graph (pointer-valued output) is not supported"); }
    if flag_bool("attributor-dump-dep-graph", false) { atr_fatal("-attributor-dump-dep-graph (pointer-valued output) is not supported"); }
    if flag_bool("attributor-view-dep-graph", false) { atr_fatal("-attributor-view-dep-graph is not supported"); }
    if flag_given("attributor-seed-allow-list") || flag_given("attributor-function-seed-allow-list") { atr_not_ported("-attributor-seed-allow-list"); }
    if flag_given("attributor-depgraph-dot-filename-prefix") { }
}

fn atr_ctx_index(ctx: i32) -> u64 {
    if ctx < 0 { return 0; }
    let k = ah_get(at_ctx_map, ctx as u64, -1);
    if k >= 0 { return k as u64; }
    at_ctx_n += 1;
    if at_ctx_n >= 4194303 { atr_fatal("too many call base contexts"); }
    ah_set(at_ctx_map, ctx as u64, at_ctx_n);
    return at_ctx_n as u64;
}
fn aa_key(k: u8, p: Irp) -> u64 { ((k as u64) << 56) | ((p.enc as u64) << 54) | (atr_ctx_index(p.ctx) << 32) | (p.v as u64) }
fn atr_is_run_on(f: i32) -> bool { at_functions.len == 0 || ah_has(at_fn_set, f as u64) }
fn atr_fn_in_set(f: i32) -> bool { f >= 0 && ah_has(at_fn_set, f as u64) }

fn aa_state(i: i32) -> BS { aas[i].s }
fn aa_set_state(i: i32, s: BS) { aas[i].s = s; }
fn aa_is_assumed(i: i32, bits: u64) -> bool { bs_is_assumed(aas[i].s, bits) }
fn aa_is_known(i: i32, bits: u64) -> bool { bs_is_known(aas[i].s, bits) }
fn aa_add_known(i: i32, bits: u64) { aas[i].s = bs_add_known(aas[i].s, bits); }
fn aa_remove_assumed(i: i32, bits: u64) { aas[i].s = bs_remove_assumed(aas[i].s, bits); }
fn aa_remove_known(i: i32, bits: u64) { aas[i].s = bs_remove_known(aas[i].s, bits); }
fn aa_intersect_assumed(i: i32, bits: u64) { aas[i].s = bs_intersect_assumed(aas[i].s, bits); }
fn aa_assumed(i: i32) -> u64 { aas[i].s.assumed }
fn aa_known(i: i32) -> u64 { aas[i].s.known }
fn aa_pos(i: i32) -> Irp { aas[i].pos }
fn aa_pk(i: i32) -> u8 { aas[i].pk }
// BooleanState-style accessors (getAssumed / getKnown of a one-bit state)
fn aa_is_assumed_bool(i: i32) -> bool { aas[i].s.assumed != 0 }
fn aa_is_known_bool(i: i32) -> bool { aas[i].s.known != 0 }
// clampStateAndIndicateChange(S, R) for the integer state of aa i
fn aa_clamp(i: i32, r: BS) -> bool { let old = aas[i].s.assumed; aas[i].s = bs_clamp(aas[i].s, r); return old != aas[i].s.assumed; }

// The AbstractAttribute static properties per kind
fn aa_initial_state(k: u8) -> BS {
    if k == AAK_NO_CAPTURE { return bs_new(7); }
    if k == AAK_MEM_BEHAVIOR { return bs_new(3); }
    if k == AAK_MEM_LOCATION { return bs_new(511); }
    if k == AAK_NO_FPCLASS { return bs_new(1023); }
    if k == AAK_IS_DEAD { return bs_new(3); }
    if k == AAK_INVARIANT_LOAD_POINTER { return bs_new(15); }
    if k == AAK_ALIGN { return bs_new_inc((1 as u64) << 32, 1); }
    if k == AAK_DEREFERENCEABLE { return bs_new_inc(4294967295, 0); }
    return bs_new(1);
}
// IRAttribute::hasTrivialInitializer (isEnumAttrKind(AK)) and the overrides
fn aa_has_trivial_initializer(k: u8) -> bool {
    return k == AAK_NO_UNWIND || k == AAK_NO_SYNC || k == AAK_NO_FREE || k == AAK_MUST_PROGRESS || k == AAK_NO_RECURSE ||
        k == AAK_WILL_RETURN || k == AAK_NO_RETURN || k == AAK_NO_ALIAS || k == AAK_NO_UNDEF;
}
fn aa_is_query(k: u8) -> bool { k == AAK_INTRA_REACH || k == AAK_INTER_REACH }
fn aa_requires_callers_for_arg_or_function(k: u8) -> bool {
    return k == AAK_NO_ALIAS || k == AAK_PRIVATIZABLE_PTR || k == AAK_VALUE_CONSTANT_RANGE || k == AAK_POTENTIAL_CONSTANT_VALUES ||
        k == AAK_POTENTIAL_VALUES || k == AAK_UNDERLYING_OBJECTS || k == AAK_ADDRESS_SPACE || k == AAK_NO_ALIAS_ADDR_SPACE;
}
fn ty_is_ptr_or_ptr_vector(t: i32) -> bool { ty_kind(ty_scalar(t)) == TK_PTR }
fn ty_is_ptr(t: i32) -> bool { ty_kind(t) == TK_PTR }
// AttributeFuncs / FPMathOperator::isSupportedFloatingPointType: FP, FP vectors, arrays of them, literal structs of
// one repeated FP type
fn ty_is_fp_math(t0: i32) -> bool {
    var t = t0;
    while ty_kind(t) == TK_ARRAY { t = ty_elem(t); }
    if ty_kind(t) == TK_STRUCT {
        if (types[t].flags & TF_NAMED) != 0 { return false; }
        let n = ty_count(t);
        if n == 0 { return false; }
        let e0 = ty_index(t, 0);
        for k in 1..n { if ty_index(t, k) != e0 { return false; } }
        if ty_is_vector(e0) { return ty_is_fp(ty_scalar(e0)); }
        return ty_is_fp(e0);
    }
    return ty_is_fp(ty_scalar(t));
}
fn aa_is_valid_for_init(k: u8, p: Irp) -> bool {
    let t = irp_assoc_type(p);
    if k == AAK_NO_SYNC || k == AAK_NO_FREE || k == AAK_MEM_LOCATION {
        if !irp_is_function_scope(p) && !ty_is_ptr_or_ptr_vector(t) { return false; }
    } else if k == AAK_MEM_BEHAVIOR {
        if !irp_is_function_scope(p) && !ty_is_ptr(t) { return false; }
    } else if k == AAK_NON_NULL || k == AAK_ALIGN || k == AAK_PRIVATIZABLE_PTR || k == AAK_POINTER_INFO ||
              k == AAK_UNDERLYING_OBJECTS || k == AAK_ADDRESS_SPACE || k == AAK_NO_ALIAS_ADDR_SPACE || k == AAK_ALLOCATION_INFO {
        if !ty_is_ptr_or_ptr_vector(t) { return false; }
    } else if k == AAK_NO_ALIAS || k == AAK_DEREFERENCEABLE || k == AAK_NO_CAPTURE || k == AAK_INVARIANT_LOAD_POINTER {
        if !ty_is_ptr(t) { return false; }
    } else if k == AAK_NO_FPCLASS {
        return ty_is_fp_math(t);
    } else if k == AAK_VALUE_CONSTANT_RANGE || k == AAK_POTENTIAL_CONSTANT_VALUES {
        if !ty_is_int(t) { return false; }
    } else if k == AAK_IS_DEAD {
        if irp_kind(p) == IPK_FUNCTION { let a = irp_anchor(p); return vals[a].kind == VK_FUNC && !func_is_decl(a); }
    } else if k == AAK_GLOBAL_VALUE_INFO {
        if irp_kind(p) != IPK_FLOAT { return false; }
        let v = irp_anchor(p);
        if !is_global(v) { return false; }
        return gv_has_local_linkage(v);
    } else if k == AAK_INDIRECT_CALL_INFO {
        if irp_kind(p) != IPK_CALL_SITE { return false; }
        let cb = irp_ctx_i(p);
        return iop(cb) == OP_CALL && atr_call_is_indirect(cb) && insts[inst_of(cb)].pred != 2;
    }
    return true;
}
// CallBase::isIndirectCall
fn atr_call_is_indirect(cb: i32) -> bool {
    let c = cb_callee(cb);
    let k = vals[c].kind;
    if k == VK_FUNC || k == VK_INLINEASM { return false; }
    return !is_constant(c);
}
var at_inlineable: u32 = 0;    // InformationCache::InlineableFunctions
// Attributor::isFunctionIPOAmendable
fn atr_is_ipo_amendable(f: i32) -> bool {
    return (!func_is_decl(f) && gv_has_exact_definition(f)) || ah_has(at_inlineable, f as u64) ||
        (at_ipo_amendable_kernels && func_has_fn_str_attr_at(f, "kernel"));
}
// Attributor::shouldUpdateAA
fn atr_should_update(k: u8, p: Irp) -> bool {
    if at_phase == PH_MANIFEST || at_phase == PH_CLEANUP { return false; }
    let afn = irp_assoc_fn(p);
    if irp_is_any_call_site(p) {
        if afn < 0 && k == AAK_MEM_LOCATION { return false; }                                       // requiresCalleeForCallBase
        if k != AAK_CALL_EDGES && vals[cb_callee(irp_anchor(p))].kind == VK_INLINEASM { return false; }   // requiresNonAsmForCallBase
    }
    if aa_requires_callers_for_arg_or_function(k) {
        let pk = irp_kind(p);
        if (pk == IPK_FUNCTION || pk == IPK_ARGUMENT) && !gv_has_local_linkage(afn) { return false; }
    }
    // isValidIRPositionForUpdate
    if irp_is_fn_interface(p) && !atr_is_ipo_amendable(afn) { return false; }
    return afn < 0 || at_is_module_pass || atr_is_run_on(afn) || atr_is_run_on(irp_anchor_scope(p));
}
fn atr_is_allowed(k: u8) -> bool { !at_light || k <= AAK_LIGHT_LAST }
// Attributor::shouldInitialize: (initialize, should update)
fn atr_should_initialize(k: u8, p: Irp) -> bool, bool {
    if !aa_is_valid_for_init(k, p) { return false, false; }
    if !atr_is_allowed(k) { return false, false; }
    let anchor_fn = irp_anchor_scope(p);
    if anchor_fn >= 0 && (func_has_fn_attr(anchor_fn, AK_Naked) || func_has_fn_attr(anchor_fn, AK_OptimizeNone)) { return false, false; }
    if at_init_chain > at_max_init_chain { return false, false; }
    let su = atr_should_update(k, p);
    return !aa_has_trivial_initializer(k) || su, su;
}

// Attributor::recordDependence
fn atr_record_dependence(from: i32, to: i32, cls: u8) {
    if cls == DEP_NONE { return; }
    if from < 0 || to < 0 { return; }
    let n = av_len(at_dep_stack);
    if n == 0 { return; }
    if aa_is_fix(from) { return; }
    let top = av_geti(at_dep_stack, n - 1);
    av_push(top, ((from as i64) << 33) | ((to as i64) << 2) | (cls as i64));
}
fn aa_add_dep(from: i32, dep: i64) {
    if aas[from].deps < 0 { let h = av_new(); aas[from].deps = h; }
    av_insert(aas[from].deps, dep);
}

// Attributor::lookupAAFor
fn atr_lookup(k: u8, p: Irp, q: i32, cls: u8, allow_invalid: bool) -> i32 {
    let i = ah_get(at_aa_map, aa_key(k, p), -1) as i32;
    if i < 0 { return -1; }
    if cls != DEP_NONE && q >= 0 && aa_is_valid(i) { atr_record_dependence(i, q, cls); }
    if !allow_invalid && !aa_is_valid(i) { return -1; }
    return i;
}

// createForPosition: the positions each AA class exists for (llvm_unreachable otherwise)
fn aa_check_position(k: u8, pk: u8) {
    var ok = true;
    if k == AAK_NO_UNWIND || k == AAK_NO_SYNC || k == AAK_NO_RECURSE || k == AAK_WILL_RETURN || k == AAK_NO_RETURN ||
       k == AAK_MEM_LOCATION || k == AAK_CALL_EDGES || k == AAK_ASSUMPTION_INFO || k == AAK_MUST_PROGRESS {
        ok = pk == IPK_FUNCTION || pk == IPK_CALL_SITE;
    } else if k == AAK_HEAP_TO_STACK || k == AAK_UNDEFINED_BEHAVIOR || k == AAK_NON_CONVERGENT || k == AAK_INTRA_REACH ||
              k == AAK_INTER_REACH || k == AAK_DENORMAL_FP || k == AAK_EXECUTION_DOMAIN || k == AAK_HEAP_TO_SHARED {
        ok = pk == IPK_FUNCTION;
    } else if k == AAK_INDIRECT_CALL_INFO { ok = pk == IPK_CALL_SITE; }
    else if k == AAK_GLOBAL_VALUE_INFO { ok = pk == IPK_FLOAT; }
    else if k == AAK_ICV_TRACKER { ok = pk == IPK_RETURNED || pk == IPK_CS_RETURNED || pk == IPK_CALL_SITE || pk == IPK_FUNCTION; }
    else if k == AAK_KERNEL_INFO { ok = pk == IPK_CALL_SITE || pk == IPK_FUNCTION; }
    else if k == AAK_FOLD_RUNTIME_CALL { ok = pk == IPK_CS_RETURNED; }
    else if k == AAK_MEM_BEHAVIOR { ok = pk != IPK_INVALID && pk != IPK_RETURNED; }
    else if k == AAK_NO_FREE || k == AAK_IS_DEAD || k == AAK_UNDERLYING_OBJECTS { ok = pk != IPK_INVALID; }
    else { ok = pk != IPK_INVALID && pk != IPK_FUNCTION && pk != IPK_CALL_SITE; }
    if !ok { fatal(str("attributor: internal: cannot create ", aa_kind_name(k), " for position kind ", pk as i64)); }
}

// Attributor::getOrCreateAAFor (getAAFor is the same with a querying AA)
recursive fn atr_get_aa_x(k: u8, p0: Irp, q: i32, cls: u8, force_update: bool, update_after_init: bool) -> i32 {
    var p = p0;
    if !at_call_site_specific { p.ctx = -1; }   // shouldPropagateCallBaseContext
    let existing = atr_lookup(k, p, q, cls, true);
    if existing >= 0 {
        if force_update && at_phase == PH_UPDATE { atr_update_aa(existing); }
        return existing;
    }
    let ok, should_update = atr_should_initialize(k, p);
    if !ok { return -1; }
    let pk = irp_kind(p);
    aa_check_position(k, pk);
    let i = aas.len as i32;
    aas.push(AA { kind: k, pk: pk, pos: p, s: aa_initial_state(k), g: bs_new(1), deps: -1, x: -1,
                  h0: -1, h1: -1, h2: -1, h3: -1, u0: 0, u1: 0, b0: false, b1: false });
    ah_set(at_aa_map, aa_key(k, p), i as i64);
    if at_phase == PH_SEEDING || at_phase == PH_UPDATE { av_push(at_root, i as i64); }
    aa_construct(i);
    at_init_chain += 1;
    aa_initialize(i);
    at_init_chain -= 1;
    if !should_update { aa_pessimistic(i); return i; }
    if update_after_init {
        let old = at_phase;
        at_phase = PH_UPDATE;
        atr_update_aa(i);
        at_phase = old;
    }
    if q >= 0 && aa_is_valid(i) { atr_record_dependence(i, q, cls); }
    return i;
}
recursive fn atr_get_aa(k: u8, p: Irp, q: i32, cls: u8) -> i32 { return atr_get_aa_x(k, p, q, cls, false, true); }

// AbstractAttribute::update
recursive fn aa_update(i: i32) -> bool {
    if aa_is_fix(i) { return false; }
    return aa_update_impl(i);
}

// Attributor::updateAA. The dependence vectors of the DependenceStack are packed (from << 33 | to << 2 | class).
recursive fn atr_update_aa(i: i32) -> bool {
    let dv = av_new();
    av_push(at_dep_stack, dv as i64);
    var cs = false;
    var uai = false;
    if !atr_is_assumed_dead_aa(i, -1, uai, true, DEP_OPTIONAL) { cs = aa_update(i); }
    if !aa_is_query(aas[i].kind) && av_len(dv) == 0 && !aa_is_fix(i) {
        var rerun = false;
        if cs { rerun = aa_update(i); }
        if !rerun && av_len(dv) == 0 { aa_optimistic(i); }
    }
    if !aa_is_fix(i) {
        // rememberDependences
        let n = av_len(dv);
        for k in n {
            let d = av_get(dv, k);
            let from = (d >> 33) as i32;
            let to = (d >> 2) & 0x7FFFFFFF;
            aa_add_dep(from, (to << 1) | (d & 3));
        }
    }
    av_pop(at_dep_stack);
    return cs;
}

fn atr_register_for_update(i: i32) { av_insert(at_query_awaiting, i as i64); }

// Attributor::runTillFixpoint. Worklist and InvalidAAs are SetVectors (vector + membership map).
fn atr_run_till_fixpoint() {
    var iteration: i64 = 1;
    let changed = av_new();
    let worklist = av_new();
    var wl_set = ah_new_map();
    let invalid = av_new();
    var inv_set = ah_new_map();
    for k in av_len(at_root) { let a = av_get(at_root, k); if ah_add(wl_set, a as u64) { av_push(worklist, a); } }
    let max_iterations = at_max_iterations;
    loop {
        let num_aas = av_len(at_root);
        var u: i64 = 0;
        while u < av_len(invalid) {
            let inv = av_geti(invalid, u);
            u += 1;
            let deps = aas[inv].deps;
            let nd = av_len(deps);
            for j in nd {
                let d = av_get(deps, j);
                let dep = (d >> 1) as i32;
                if (d & 1) == (DEP_OPTIONAL as i64) { if ah_add(wl_set, dep as u64) { av_push(worklist, dep as i64); } continue; }
                aa_pessimistic(dep);
                if !aa_is_valid(dep) { if ah_add(inv_set, dep as u64) { av_push(invalid, dep as i64); } }
                else { av_push(changed, dep as i64); }
            }
            av_clear(deps);
        }
        for j in av_len(changed) {
            let c = av_geti(changed, j);
            let deps = aas[c].deps;
            for x in av_len(deps) { let d = av_get(deps, x) >> 1; if ah_add(wl_set, d as u64) { av_push(worklist, d); } }
            av_clear(deps);
        }
        av_clear(changed);
        av_clear(invalid);
        inv_set = ah_new_map();
        var w: i64 = 0;
        while w < av_len(worklist) {
            let a = av_geti(worklist, w);
            w += 1;
            if !aa_is_fix(a) { if atr_update_aa(a) { av_push(changed, a as i64); } }
            if !aa_is_valid(a) { if ah_add(inv_set, a as u64) { av_push(invalid, a as i64); } }
        }
        for j in num_aas..av_len(at_root) { av_push(changed, av_get(at_root, j)); }
        av_clear(worklist);
        wl_set = ah_new_map();
        for j in av_len(changed) { let a = av_get(changed, j); if ah_add(wl_set, a as u64) { av_push(worklist, a); } }
        for j in av_len(at_query_awaiting) { let a = av_get(at_query_awaiting, j); if ah_add(wl_set, a as u64) { av_push(worklist, a); } }
        av_clear(at_query_awaiting);
        if av_len(worklist) == 0 { break; }
        iteration += 1;
        if !(iteration - 1 < max_iterations) { break; }
    }
    if iteration > max_iterations && at_functions.len > 0 {
        atr_remark_fixpoint(max_iterations);
    }
    // Hitting the iteration limit resets the unsettled AAs pessimistically, so the result depends on the exact
    // number of iterations; ours can take a different number than LLVM's on the same input (seen: 33 vs 32 on
    // O0 loops with allocas), so fail loudly rather than give a different answer.
    if iteration > max_iterations && av_len(changed) > 0 {
        atr_not_ported("an Attributor fixpoint that does not converge within -attributor-max-iterations");
    }
    // Reset abstract attributes not settled in a sound fixpoint by now.
    let visited = ah_new_map();
    var u: i64 = 0;
    while u < av_len(changed) {
        let c = av_geti(changed, u);
        u += 1;
        if !ah_add(visited, c as u64) { continue; }
        if !aa_is_fix(c) { aa_pessimistic(c); }
        let deps = aas[c].deps;
        for j in av_len(deps) { av_push(changed, av_get(deps, j) >> 1); }
        av_clear(deps);
    }
}

// The "FixedPoint" missed remark (-pass-remarks-missed=attributor)
fn atr_remark_fixpoint(n: i64) {
    if flag_given("pass-remarks-missed") || flag_given("pass-remarks") || flag_given("pass-remarks-analysis") { atr_not_ported("attributor remarks"); }
}

// Attributor::manifestAttributes
fn atr_manifest_attributes() -> bool {
    let num_final = av_len(at_root);
    var change = false;
    for r in num_final {
        let i = av_geti(at_root, r);
        if !aa_is_fix(i) { aa_optimistic(i); }
        let p = aas[i].pos;
        if p.ctx >= 0 { continue; }   // never manifest call-base-specific information
        if !aa_is_valid(i) { continue; }
        if irp_ctx_i(p) >= 0 && !atr_is_run_on(irp_anchor_scope(p)) { continue; }
        var uai = false;
        if atr_is_assumed_dead_aa(i, -1, uai, true, DEP_OPTIONAL) { continue; }
        if aa_manifest(i) { change = true; }
    }
    if num_final != av_len(at_root) { atr_fatal("internal: abstract attributes were created during the manifest"); }
    for k in av_len(at_attrs_anchors) {
        let anchor = av_geti(at_attrs_anchors, k);
        let l = ah_get(at_attrs_map, anchor as u64, 0) as i32;
        if vals[anchor].kind == VK_FUNC { globs[glob_of(anchor)].attrs = l; }
        else { insts[inst_of(anchor)].attrs = l; }
    }
    return change;
}

// ---------------------------------------------------------------------------------------------
// Attributes through the AttrsMap

// The attribute set of `p` as the Attributor currently sees it (updateAttrMap's lookup; inserts into the map).
fn atr_attr_set(p: Irp) -> bool, i32 {
    let k = irp_kind(p);
    if k == IPK_FLOAT || k == IPK_INVALID { return false, 0; }
    let anchor = irp_attr_list_anchor(p);
    var l: i32 = 0;
    if ah_has(at_attrs_map, anchor as u64) { l = ah_get(at_attrs_map, anchor as u64, 0) as i32; }
    else {
        if irp_is_call(anchor) { l = insts[inst_of(anchor)].attrs; } else { l = globs[glob_of(anchor)].attrs; }
        ah_set(at_attrs_map, anchor as u64, l as i64);
        av_push(at_attrs_anchors, anchor as i64);
    }
    return true, alist_set_at(l, irp_attr_idx(p));
}
fn atr_set_attr_set(p: Irp, s: i32) {
    let anchor = irp_attr_list_anchor(p);
    let l = ah_get(at_attrs_map, anchor as u64, 0) as i32;
    ah_set(at_attrs_map, anchor as u64, alist_with_set_at(l, irp_attr_idx(p), s) as i64);
}

// SubsumingPositionIterator: the positions are pushed on at_stk as 3 entries each (enc, v, ctx)
fn atr_push_irp(p: Irp) { at_stk.push(p.enc as i64); at_stk.push(p.v as i64); at_stk.push(p.ctx as i64); }
fn atr_irp_at(j: i64) -> Irp { Irp { enc: at_stk[j] as u8, v: at_stk[j + 1] as i32, ctx: at_stk[j + 2] as i32 } }
fn atr_can_ignore_bundles(cb: i32) -> bool { cb_nbundles(cb) == 0 || call_iid(cb) == IID_assume }
fn atr_subsuming_positions(p: Irp) {
    atr_push_irp(p);
    let k = irp_kind(p);
    if k == IPK_ARGUMENT || k == IPK_RETURNED {
        atr_push_irp(irp_function(irp_anchor_scope(p)));
    } else if k == IPK_CALL_SITE {
        let cb = irp_anchor(p);
        if atr_can_ignore_bundles(cb) {
            let callee = cb_callee(cb);
            if vals[callee].kind == VK_FUNC { atr_push_irp(irp_function(callee)); }
        }
    } else if k == IPK_CS_RETURNED {
        let cb = irp_anchor(p);
        if atr_can_ignore_bundles(cb) {
            let callee = cb_callee(cb);
            if vals[callee].kind == VK_FUNC {
                atr_push_irp(irp_returned(callee));
                atr_push_irp(irp_function(callee));
                for j in func_nargs(callee) {
                    let a = func_arg(callee, j);
                    if arg_has_attr(a, AK_Returned) {
                        atr_push_irp(irp_cs_argument(cb, j));
                        atr_push_irp(irp_value(cb_arg(cb, j)));
                        atr_push_irp(irp_argument(a));
                    }
                }
            }
        }
        atr_push_irp(irp_cs_function(cb));
    } else if k == IPK_CS_ARGUMENT {
        let cb = irp_anchor(p);
        if atr_can_ignore_bundles(cb) {
            let callee = cb_callee(cb);
            if vals[callee].kind == VK_FUNC {
                let a = irp_assoc_arg(p);
                if a >= 0 { atr_push_irp(irp_argument(a)); }
                atr_push_irp(irp_function(callee));
            }
        }
        atr_push_irp(irp_value(irp_assoc_value(p)));
    }
}

// The llvm.assume knowledge map: (value, attribute kind) -> vector of (assume, min, max)
var at_knowledge: u32 = 0;
fn atr_knowledge_key(v: i32, k: i64) -> u64 { (((v + 1) as u64) << 8) | (k as u64) }

// Attributor::getAttrsFromAssumes: pushes enum attributes (kind, max) as attribute ids on at_stk
fn atr_attrs_from_assumes(p: Irp, k: i64) -> bool {
    let v = irp_assoc_value(p);
    let h = ah_get(at_knowledge, atr_knowledge_key(v, k), -1) as i32;
    if h < 0 || av_len(h) == 0 { return false; }
    let n = at_stk.len;
    let it = mbe_begin(irp_ctx_i(p));
    let ne = av_len(h) / 3;
    for e in ne {
        let assume = av_geti(h, 3 * e);
        if mbe_find_in_context_of(assume, it) {
            let mx = av_get(h, 3 * e + 2) as u64;
            let at = if ATTR_CLASSES[k] == 2 { attr_int(k, mx) } else { attr_enum(k) };
            at_stk.push(at as i64);
        }
    }
    mbe_end(it);
    return n != at_stk.len;
}

// Attributor::hasAttr
fn atr_has_attr(p: Irp, kinds: const i64[:], ignore_subsuming: bool, implied_kind: i64) -> bool {
    var implied = false;
    var has = false;
    let m = at_mark();
    atr_subsuming_positions(p);
    var j = m;
    while j < at_stk.len {
        let q = atr_irp_at(j);
        j += 3;
        let ok, s = atr_attr_set(q);
        if ok { for k in kinds { if aset_has(s, k) { if k != implied_kind { implied = true; } has = true; } } }
        if has { break; }
        if ignore_subsuming { break; }
        implied = true;
    }
    at_release(m);
    if !has {
        implied = true;
        for k in kinds {
            let m2 = at_mark();
            let r = atr_attrs_from_assumes(p, k);
            at_release(m2);
            if r { has = true; break; }
        }
    }
    if implied_kind != 0 && has && implied { atr_manifest_attr1(p, attr_enum(implied_kind), false); }
    return has;
}
fn atr_has_attr1(p: Irp, kind: i64) -> bool { let ks: i64[1] = [kind]; return atr_has_attr(p, ks, false, 0); }
// Attributor::getAttrs: pushes the attribute ids found on at_stk (caller owns the mark)
fn atr_get_attrs(p: Irp, kinds: const i64[:], ignore_subsuming: bool) {
    let m = at_mark();
    atr_subsuming_positions(p);
    let e = at_stk.len;
    var j = m;
    while j < e {
        let q = atr_irp_at(j);
        j += 3;
        let ok, s = atr_attr_set(q);
        if ok { for k in kinds { let a = aset_find(s, k); if a >= 0 { at_stk.push(a as i64); } } }
        if ignore_subsuming { break; }
    }
    // drop the positions, keep the attributes
    let na = at_stk.len - e;
    for x in na { at_stk[m + x] = at_stk[e + x]; }
    at_stk.resize(m + na);
    for k in kinds { atr_attrs_from_assumes(p, k); }
}
// Attributor::removeAttrs
fn atr_remove_attrs(p: Irp, kinds: const i64[:]) -> bool {
    let ok, s = atr_attr_set(p);
    if !ok { return false; }
    var changed = false;
    for k in kinds { if aset_has(s, k) { changed = true; } }
    if !changed { return false; }
    let ns = aset_without(s, kinds);
    atr_set_attr_set(p, ns);
    return true;
}
fn atr_remove_attr1(p: Irp, kind: i64) -> bool { let ks: i64[1] = [kind]; return atr_remove_attrs(p, ks); }
// Attributor::removeAttrs (string attributes)
fn atr_remove_str_attr(p: Irp, key: const u8[:]) -> bool {
    let ok, s = atr_attr_set(p);
    if !ok { return false; }
    if aset_find_str(s, key) < 0 { return false; }
    var xs: i32[>..<] = [];
    for k in aset_n(s) { let x = aset_attr(s, k); if aset_find_str(s, key) != x { xs.push(x); } }
    atr_set_attr_set(p, aset_get(xs));
    return true;
}
// Attributor::manifestAttrs with addIfNotExistent, one attribute (attribute id)
fn atr_manifest_attr1(p: Irp, at: i32, force_replace: bool) -> bool {
    let ok, s = atr_attr_set(p);
    if !ok { return false; }
    let a = atr_attr_to_add(s, at, force_replace);
    if a < 0 { return false; }
    atr_set_attr_set(p, aset_with_any(s, a));
    return true;
}
// Attributor::manifestAttrs for a list of attribute ids
fn atr_manifest_attrs(p: Irp, ats: const i32[:], force_replace: bool) -> bool {
    if ats.len == 0 { return false; }
    let ok, s = atr_attr_set(p);
    if !ok { return false; }
    var ns = s;
    var changed = false;
    for at in ats {
        let a = atr_attr_to_add(s, at, force_replace);
        if a < 0 { continue; }
        ns = aset_with_any(ns, a);
        changed = true;
    }
    if !changed { return false; }
    atr_set_attr_set(p, ns);
    return true;
}
// addIfNotExistent: the attribute to add (-1: none)
fn atr_attr_to_add(s: i32, at: i32, force_replace: bool) -> i32 {
    let k = attrs[at].kind as i64;
    if k == 0 {
        let key = sbytes(attrs[at].skey);
        if aset_find_str(s, key) >= 0 && !force_replace { return -1; }
        return at;
    }
    let cls = ATTR_CLASSES[k];
    if cls == 0 {
        if aset_has(s, k) { return -1; }
        return at;
    }
    if cls == 2 {
        if !force_replace && k == AK_Memory {
            let old = aset_memory(s);
            let me = attrs[at].i1 & old;
            if me == old { return -1; }
            return attr_int(AK_Memory, me);
        }
        let old = aset_find(s, k);
        if old >= 0 && !force_replace && attrs[old].i1 >= attrs[at].i1 { return -1; }   // isEqualOrWorse
        return at;
    }
    if k == AK_Range {
        if !force_replace && aset_has(s, k) { return -1; }
        return at;
    }
    atr_fatal("internal: unexpected attribute kind in manifestAttrs");
    return -1;
}
// AttributeSet::addAttribute: replaces an attribute of the same kind (string attributes by key)
fn aset_with_any(s: i32, a: i32) -> i32 {
    var xs: i32[>..<] = [];
    let k = attrs[a].kind;
    for j in aset_n(s) {
        let x = aset_attr(s, j);
        if k != 0 && attrs[x].kind == k { continue; }
        if k == 0 && attrs[x].kind == 0 && attrs[x].skey == attrs[a].skey { continue; }
        xs.push(x);
    }
    xs.push(a);
    return aset_get(xs);
}

// ---------------------------------------------------------------------------------------------
// InformationCache

struct FI { f: i32, rw: i32, called_via_must_tail: bool, contains_must_tail: bool, is_kernel: bool }
var at_fis: FI[>..];
var at_fi_map: u32 = 0;        // function -> index in at_fis
var at_opmap: u32 = 0;         // (function, opcode) -> vector of instructions (OpcodeInstMap)
var at_assume_only: u32 = 0;   // AssumeOnlyValues
var at_indirectly_callable: i32 = -1;
fn atr_opkey(f: i32, o: i64) -> u64 { ((f as u64) << 8) | (o as u64) }
fn atr_op_vec(f: i32, o: i64) -> i32 { atr_fn_info(f); return ah_get(at_opmap, atr_opkey(f, o), -1) as i32; }

fn atr_is_interesting_opcode(o: i64) -> bool {
    return o == OP_CALL || o == OP_CALLBR || o == OP_INVOKE || o == OP_CLEANUPRET || o == OP_CATCHSWITCH ||
        o == OP_ATOMICRMW || o == OP_CMPXCHG || o == OP_BR || o == OP_CONDBR || o == OP_RESUME || o == OP_RET ||
        o == OP_LOAD || o == OP_STORE || o == OP_ALLOCA || o == OP_ADDRSPACECAST;
}

// InformationCache::getFunctionInfo (lazily runs initializeInformationCache)
recursive fn atr_fn_info(f: i32) -> i32 {
    let e = ah_get(at_fi_map, f as u64, -1);
    if e >= 0 { return e as i32; }
    let fi = at_fis.len as i32;
    let rw = av_new();
    at_fis.push(FI { f: f, rw: rw, called_via_must_tail: false, contains_must_tail: false, is_kernel: false });
    ah_set(at_fi_map, f as u64, fi as i64);
    atr_initialize_information_cache(f, fi);
    return fi;
}

recursive fn atr_initialize_information_cache(f: i32, fi: i32) {
    at_fis[fi].is_kernel = func_has_fn_str_attr_at(f, "kernel");
    let assume_uses = ah_new_map();
    var b = func_first_block(f);
    while b >= 0 {
        var i = block_first(b);
        while i >= 0 {
            let o = iop(i);
            if o == OP_CALL {
                if call_iid(i) == IID_assume {
                    ah_set(at_assume_only, i as u64, 1);
                    atr_fill_map_from_assume(i);
                    atr_add_to_assume_uses_map(cb_arg(i, 0), assume_uses);
                } else if insts[inst_of(i)].pred == 2 {
                    at_fis[fi].contains_must_tail = true;
                    let callee = cb_callee(i);
                    if vals[callee].kind == VK_FUNC { let cfi = atr_fn_info(callee); at_fis[cfi].called_via_must_tail = true; }
                }
            }
            if atr_is_interesting_opcode(o) {
                let key = atr_opkey(f, o);
                var h = ah_get(at_opmap, key, -1) as i32;
                if h < 0 { h = av_new(); ah_set(at_opmap, key, h as i64); }
                av_push(h, i as i64);
            }
            if inst_may_read_or_write_memory(i) { av_push(at_fis[fi].rw, i as i64); }
            i = inst_next(i);
        }
        b = block_next(b);
    }
    if func_has_fn_attr(f, AK_AlwaysInline) {
        let ok, why = is_inline_viable(f);
        if ok { ah_set(at_inlineable, f as u64, 1); }
    }
}
fn func_has_fn_str_attr_at(f: i32, key: const u8[:]) -> bool { aset_find_str(fn_aset(f, 0), key) >= 0 }

// AddToAssumeUsesMap
fn atr_add_to_assume_uses_map(v: i32, map: u32) {
    let m = at_mark();
    if is_inst(v) { at_stk.push(v as i64); }
    while at_stk.len > m {
        let i = at_stk[at_stk.len - 1] as i32;
        at_stk.pop();
        var n = ah_get(map, i as u64, -1);
        if n < 0 { n = atr_num_uses(i); }
        n -= 1;
        ah_set(map, i as u64, n);
        if n != 0 { continue; }
        ah_set(at_assume_only, i as u64, 1);
        for k in nops(i) { let o = op(i, k); if is_inst(o) { at_stk.push(o as i64); } }
    }
    at_release(m);
}
fn atr_num_uses(v: i32) -> i64 { var n: i64 = 0; var u = first_use(v); while u >= 0 { n += 1; u = use_next(u); } return n; }

// InformationCache::isInvolvedInMustTailCall
fn atr_is_involved_in_must_tail_call(a: i32) -> bool {
    let fi = atr_fn_info(arg_parent(a));
    return at_fis[fi].called_via_must_tail || at_fis[fi].contains_must_tail;
}
fn atr_is_kernel(f: i32) -> bool { let fi = atr_fn_info(f); return at_fis[fi].is_kernel; }
fn atr_is_only_used_by_assume(i: i32) -> bool { ah_has(at_assume_only, i as u64) }
// InformationCache::IsTargetGPU
fn atr_is_target_gpu() -> bool {
    let t = atr_triple();
    return starts_with(t, "amdgcn") || starts_with(t, "nvptx") || starts_with(t, "spirv") || starts_with(t, "r600");
}
fn atr_stack_is_accessible_by_other_threads() -> bool { !atr_is_target_gpu() }

// fillMapFromAssume
fn atr_fill_map_from_assume(assume: i32) {
    let nb = cb_nbundles(assume);
    for b in nb {
        let tag = sbytes(cb_bundle_tag(assume, b));
        var kind: i64 = 0;
        for j in 1..AK_COUNT { if ATTR_NAMES[j] == tag { kind = j; } }
        let beg = cb_bundle_begin(assume, b);
        let cnt = cb_bundle_count(assume, b);
        var was_on: i32 = -1;
        if cnt > 0 { was_on = op(assume, beg); }
        if was_on < 0 && kind == 0 { continue; }
        let key = atr_knowledge_key(was_on, kind);
        var h = ah_get(at_knowledge, key, -1) as i32;
        if h < 0 { h = av_new(); ah_set(at_knowledge, key, h as i64); }
        var idx: i64 = -1;
        for e in av_len(h) / 3 { if av_geti(h, 3 * e) == assume { idx = e; break; } }
        if cnt <= 1 {
            if idx < 0 { av_push(h, assume as i64); av_push(h, 0); av_push(h, 0); }
            else { av_set(h, 3 * idx + 1, 0); av_set(h, 3 * idx + 2, 0); }
            continue;
        }
        let c = op(assume, beg + 1);
        if vals[c].kind != VK_CINT || ty_is_vector(vals[c].ty) { continue; }
        let val = cint_lo(c) as i64;
        if idx < 0 { av_push(h, assume as i64); av_push(h, val); av_push(h, val); continue; }
        if (val as u64) < (av_get(h, 3 * idx + 1) as u64) { av_set(h, 3 * idx + 1, val); }
        if (val as u64) > (av_get(h, 3 * idx + 2) as u64) { av_set(h, 3 * idx + 2, val); }
    }
}

// getKnowledgeFromUse(U, {NonNull, Dereferenceable}): (found, kind, argument) of the assume bundle using U
fn atr_knowledge_from_use(u: i32) -> bool, i64, u64 {
    let user = uses[u].user;
    if !is_inst(user) || iop(user) != OP_CALL || call_iid(user) != IID_assume { return false, 0, 0; }
    if cb_arg(user, 0) == uses[u].val { return false, 0, 0; }
    let opno = use_op_no(u);
    let nb = cb_nbundles(user);
    for b in nb {
        let beg = cb_bundle_begin(user, b);
        let end = beg + cb_bundle_count(user, b);
        if opno < beg || opno >= end { continue; }
        let kind, on, arg = kn_from_bundle(user, b);
        if kind == AK_NonNull || kind == AK_Dereferenceable { return true, kind, arg; }
        return false, 0, 0;
    }
    return false, 0, 0;
}

// AnalysisGetter: the module and CGSCC passes compute DT / PDT / LI on demand; AttributorLight's module pass
// only uses cached results (then none are available, opt starts with nothing cached).
fn atr_have_analyses() -> bool { !at_cached_only }
fn atr_dt(f: i32) -> bool { if at_cached_only || func_is_decl(f) { return false; } dt_get(f, DT_DOM); return true; }
fn atr_pdt(f: i32) -> bool { if at_cached_only || func_is_decl(f) { return false; } dt_get(f, DT_POST); return true; }
fn atr_li(f: i32) -> bool { if at_cached_only || func_is_decl(f) { return false; } dt_get(f, DT_DOM); li_get(f); return true; }

// ---------------------------------------------------------------------------------------------
// MustBeExecutedContextExplorer (llvm/lib/Analysis/MustExecute.cpp). An iterator's visited set is a map.

struct MbeIt { cur: i32, head: i32, tail: i32, vis: u32 }
var at_block_transfer: u32 = 0;   // BlockTransferMap: block -> 1 + transfers
var at_irreducible: u32 = 0;      // IrreducibleControlMap: function -> 1 + irreducible

fn mbe_key(i: i32, fwd: bool) -> u64 { ((i as u64) << 1) | (if fwd { 1 } else { 0 }) }
fn mbe_begin(pp: i32) -> MbeIt {
    let vis = ah_new_map();
    if pp >= 0 { ah_set(vis, mbe_key(pp, true), 1); ah_set(vis, mbe_key(pp, false), 1); }
    return MbeIt { cur: pp, head: pp, tail: pp, vis: vis };
}
fn mbe_end(it: MbeIt) { }
fn mbe_at_end(it: MbeIt) -> bool { it.cur < 0 && it.head < 0 && it.tail < 0 }
fn mbe_count(it: MbeIt, i: i32) -> bool { ah_has(it.vis, mbe_key(i, true)) || ah_has(it.vis, mbe_key(i, false)) }
// MustBeExecutedIterator::advance
fn mbe_advance(it: MbeIt&) {
    it.head = mbe_next_instruction(it.head);
    if it.head >= 0 && ah_add(it.vis, mbe_key(it.head, true)) { it.cur = it.head; return; }
    it.head = -1;
    it.tail = mbe_prev_instruction(it.tail);
    if it.tail >= 0 && ah_add(it.vis, mbe_key(it.tail, false)) { it.cur = it.tail; return; }
    it.tail = -1;
    it.cur = -1;
}
// findInContextOf(I, EIt, EEnd)
fn mbe_find_in_context_of(i: i32, it: MbeIt&) -> bool {
    var found = mbe_count(it, i);
    while !found && !mbe_at_end(it) {
        mbe_advance(it);
        found = it.cur == i;
    }
    return found;
}
// findInContextOf(I, PP)
fn mbe_find_in_context_of_pp(i: i32, pp: i32) -> bool { var it = mbe_begin(pp); return mbe_find_in_context_of(i, it); }

fn mbe_maybe_endless_loop(f: i32) -> bool { !func_has_fn_attr(f, AK_WillReturn) }

// MustBeExecutedContextExplorer::findForwardJoinPoint
fn mbe_find_forward_join_point(init_bb: i32) -> i32 {
    let f = block_func(init_bb);
    let have_li = atr_li(f);
    var l: i32 = -1;
    if have_li { l = li_loop_for(init_bb); }
    let header_bb = if l >= 0 { loop_header(l) } else { init_bb };
    let will_return_and_no_throw = (func_has_fn_attr(f, AK_WillReturn) || (l >= 0 && !mbe_maybe_endless_loop(f))) && func_has_fn_attr(f, AK_NoUnwind);
    let m = at_mark();
    let ns = block_nsucc(init_bb);
    for k in ns {
        let s = block_succ(init_bb, k);
        let is_latch = s == header_bb;
        if !will_return_and_no_throw || !is_latch { at_stk.push(s as i64); }
    }
    let nw = at_stk.len - m;
    if nw == 0 { at_release(m); return -1; }
    if nw == 1 { let r = at_stk[m] as i32; at_release(m); return r; }
    var join: i32 = -1;
    if atr_pdt(f) {
        let id = dt_idom(DT_POST, init_bb);
        if id >= 0 && id != DT_VROOT { join = id; }
    }
    if join < 0 && nw == 2 {
        let s0 = at_stk[m] as i32;
        let s1 = at_stk[m + 1] as i32;
        let s0u = block_unique_successor(s0);
        let s1u = block_unique_successor(s1);
        if s0u == init_bb { join = s1; }
        else if s1u == init_bb { join = s0; }
        else if s0 == s1u { join = s0; }
        else if s1 == s0u { join = s1; }
        else if s0u == s1u { join = s0u; }
    }
    if join < 0 && l >= 0 { join = lu_unique_exit_block(l); }
    if join < 0 { at_release(m); return -1; }
    if !func_has_fn_attr(f, AK_WillReturn) || !func_has_fn_attr(f, AK_NoUnwind) {
        let visited = ah_new_map();
        while at_stk.len > m {
            let to_bb = at_stk[at_stk.len - 1] as i32;
            at_stk.pop();
            if to_bb == join { continue; }
            if !ah_add(visited, to_bb as u64) {
                if !func_has_fn_attr(f, AK_WillReturn) {
                    if !have_li { at_release(m); return -1; }
                    var irr = ah_get(at_irreducible, f as u64, 0);
                    if irr == 0 { irr = if mbe_may_contain_irreducible_control(f) { 2 } else { 1 }; ah_set(at_irreducible, f as u64, irr); }
                    if irr == 2 { at_release(m); return -1; }
                    let tl = li_loop_for(to_bb);
                    if tl >= 0 && mbe_maybe_endless_loop(f) { at_release(m); return -1; }
                }
                continue;
            }
            var tr = ah_get(at_block_transfer, to_bb as u64, 0);
            if tr == 0 { tr = if mbe_block_transfers(to_bb) { 2 } else { 1 }; ah_set(at_block_transfer, to_bb as u64, tr); }
            if tr == 1 { at_release(m); return -1; }
            let n2 = block_nsucc(to_bb);
            for k in n2 { at_stk.push(block_succ(to_bb, k) as i64); }
        }
    }
    at_release(m);
    return join;
}
// isGuaranteedToTransferExecutionToSuccessor(const BasicBlock *)
fn mbe_block_transfers(bb: i32) -> bool {
    var i = block_first(bb);
    while i >= 0 { if !guaranteed_to_transfer(i) { return false; } i = inst_next(i); }
    return true;
}
fn block_unique_successor(bb: i32) -> i32 {
    let n = block_nsucc(bb);
    if n == 0 { return -1; }
    let s0 = block_succ(bb, 0);
    for k in 1..n { if block_succ(bb, k) != s0 { return -1; } }
    return s0;
}
fn block_unique_predecessor(bb: i32) -> i32 {
    var r: i32 = -1;
    var bad = false;
    each_pred(bb) { p => if r < 0 { r = p; } else if r != p { bad = true; } };
    return if bad { -1 } else { r };
}
// mayContainIrreducibleControl
fn mbe_may_contain_irreducible_control(f: i32) -> bool {
    var po: i32[>..<] = [];
    fa_post_order(f, po);
    var rpo: i32[>..<] = [];
    var k = po.len - 1;
    while k >= 0 { rpo.push(po[k]); k -= 1; }
    return lu_contains_irreducible(rpo);
}

// MustBeExecutedContextExplorer::findBackwardJoinPoint
fn mbe_find_backward_join_point(init_bb: i32) -> i32 {
    let f = block_func(init_bb);
    if atr_dt(f) {
        let id = dt_idom(DT_DOM, init_bb);
        if id >= 0 && id != DT_VROOT { return id; }
    }
    let have_li = atr_li(f);
    var l: i32 = -1;
    if have_li { l = li_loop_for(init_bb); }
    let header_bb = if l >= 0 { loop_header(l) } else { -1 };
    let m = at_mark();
    each_pred(init_bb) { p =>
        let is_backedge = p == init_bb || (header_bb == init_bb && loop_contains(l, p));
        if !is_backedge { at_stk.push(p as i64); }
    };
    let nw = at_stk.len - m;
    if nw == 0 { at_release(m); return -1; }
    if nw == 1 { let r = at_stk[m] as i32; at_release(m); return r; }
    var join: i32 = -1;
    if nw == 2 {
        let p0 = at_stk[m] as i32;
        let p1 = at_stk[m + 1] as i32;
        let p0u = block_unique_predecessor(p0);
        let p1u = block_unique_predecessor(p1);
        if p0 == p1u { join = p0; }
        else if p1 == p0u { join = p1; }
        else if p0u == p1u { join = p0u; }
    }
    if join < 0 && l >= 0 { join = loop_header(l); }
    at_release(m);
    return join;
}

// getMustBeExecutedNextInstruction
fn mbe_next_instruction(pp: i32) -> i32 {
    if pp < 0 { return -1; }
    if !guaranteed_to_transfer(pp) { return -1; }
    if !is_terminator(pp) { return inst_next(pp); }
    let n = term_nsucc(pp);
    if n == 0 { return -1; }
    if n == 1 { return block_first(term_succ(pp, 0)); }
    let join = mbe_find_forward_join_point(inst_parent(pp));
    if join >= 0 { return block_first(join); }
    return -1;
}
// getMustBeExecutedPrevInstruction
fn mbe_prev_instruction(pp: i32) -> i32 {
    if pp < 0 { return -1; }
    let prev = inst_prev(pp);
    if prev >= 0 { return prev; }
    let join = mbe_find_backward_join_point(inst_parent(pp));
    if join >= 0 { return block_last(join); }
    return -1;
}

// ---------------------------------------------------------------------------------------------
// AA::hasAssumedIRAttr and IRAttribute::isImpliedByIR

let MB_NO_READS: u64 = 1;
let MB_NO_WRITES: u64 = 2;
let MB_NO_ACCESSES: u64 = 3;

// AA::hasAssumedIRAttr: (assumed, known, the AA queried or -1)
recursive fn atr_has_assumed_ir_attr(ak: i64, q: i32, p: Irp, cls: u8, ign: bool) -> bool, bool, i32 {
    var k: u8 = 0;
    var bits: u64 = 1;
    var implied = false;
    if ak == AK_NoUnwind { k = AAK_NO_UNWIND; implied = atr_default_implied_by_ir(p, ak, ign); }
    else if ak == AK_WillReturn { k = AAK_WILL_RETURN; implied = aa_will_return_implied_by_ir(p, ign); }
    else if ak == AK_NoFree { k = AAK_NO_FREE; let ks: i64[3] = [AK_ReadNone, AK_ReadOnly, AK_NoFree]; implied = atr_has_attr(p, ks, ign, AK_NoFree); }
    else if ak == AK_Captures { k = AAK_NO_CAPTURE; bits = 7; implied = aa_no_capture_implied_by_ir(p, ign); }
    else if ak == AK_NoRecurse { k = AAK_NO_RECURSE; implied = atr_default_implied_by_ir(p, ak, ign); }
    else if ak == AK_NoReturn { k = AAK_NO_RETURN; implied = atr_default_implied_by_ir(p, ak, ign); }
    else if ak == AK_NoSync { k = AAK_NO_SYNC; implied = aa_no_sync_implied_by_ir(p, ign); }
    else if ak == AK_NoAlias { k = AAK_NO_ALIAS; implied = aa_no_alias_implied_by_ir(p, ign); }
    else if ak == AK_NonNull { k = AAK_NON_NULL; implied = aa_non_null_implied_by_ir(p, ign); }
    else if ak == AK_MustProgress { k = AAK_MUST_PROGRESS; let ks: i64[2] = [AK_MustProgress, AK_WillReturn]; implied = atr_has_attr(p, ks, ign, AK_MustProgress); }
    else if ak == AK_NoUndef { k = AAK_NO_UNDEF; implied = aa_no_undef_implied_by_ir(p, ign); }
    else if ak == AK_ReadNone { k = AAK_MEM_BEHAVIOR; bits = MB_NO_ACCESSES; implied = atr_default_implied_by_ir(p, ak, ign); }
    else if ak == AK_ReadOnly { k = AAK_MEM_BEHAVIOR; bits = MB_NO_WRITES; implied = atr_default_implied_by_ir(p, ak, ign); }
    else if ak == AK_WriteOnly { k = AAK_MEM_BEHAVIOR; bits = MB_NO_READS; implied = atr_default_implied_by_ir(p, ak, ign); }
    else { atr_fatal("internal: hasAssumedIRAttr not available for this attribute kind"); }
    if implied { return true, true, -1; }
    if q < 0 { return false, false, -1; }
    let i = atr_get_aa(k, p, q, cls);
    if i < 0 || !bs_is_assumed(aas[i].s, bits) { return false, false, i; }
    return true, bs_is_known(aas[i].s, bits), i;
}
recursive fn atr_has_assumed(ak: i64, q: i32, p: Irp, cls: u8) -> bool { let a, kn, i = atr_has_assumed_ir_attr(ak, q, p, cls, false); return a; }
// IRAttribute::isImpliedByIR
fn atr_default_implied_by_ir(p: Irp, ak: i64, ign: bool) -> bool {
    let v = irp_assoc_value(p);
    if is_undef_or_poison(v) { return true; }
    let ks: i64[1] = [ak];
    return atr_has_attr(p, ks, ign, ak);
}

// checkAndQueryIRAttr
recursive fn atr_check_and_query(ak: i64, k: u8, p: Irp, s: i32, skip_has_attr_check: bool) {
    if skip_has_attr_check || !aset_has(s, ak) {
        if atr_is_allowed(k) {
            let ok, kn, i = atr_has_assumed_ir_attr(ak, -1, p, DEP_NONE, false);
            if !ok { atr_get_aa(k, p, -1, DEP_NONE); }
        }
    }
}

// ---------------------------------------------------------------------------------------------
// The driver

// Attributor::identifyDefaultAbstractAttributes
recursive fn atr_identify_default_abstract_attributes(f: i32) {
    if !ah_add(at_visited_fns, f as u64) { return; }
    let fi = atr_fn_info(f);
    if !at_is_module_pass && !at_fis[fi].called_via_must_tail {
        var u = first_use(f);
        while u >= 0 {
            let usr = uses[u].user;
            if irp_is_call(usr) && use_op_no(u) == nops(usr) - 1 && insts[inst_of(usr)].pred == 2 { at_fis[fi].called_via_must_tail = true; }
            u = use_next(u);
        }
    }
    let fpos = irp_function(f);
    let ipo = atr_is_ipo_amendable(f);
    let attrs = globs[glob_of(f)].attrs;
    let fn_attrs = alist_set_at(attrs, 0);
    var uai = false;
    atr_get_aa(AAK_IS_DEAD, fpos, -1, DEP_NONE);
    atr_get_aa(AAK_UNDEFINED_BEHAVIOR, fpos, -1, DEP_NONE);
    if at_enable_heap_to_stack { atr_get_aa(AAK_HEAP_TO_STACK, fpos, -1, DEP_NONE); }
    atr_check_and_query(AK_MustProgress, AAK_MUST_PROGRESS, fpos, fn_attrs, false);
    atr_check_and_query(AK_NoFree, AAK_NO_FREE, fpos, fn_attrs, false);
    atr_check_and_query(AK_WillReturn, AAK_WILL_RETURN, fpos, fn_attrs, false);
    atr_check_and_query(AK_NoSync, AAK_NO_SYNC, fpos, fn_attrs, false);
    if ipo {
        atr_check_and_query(AK_NoUnwind, AAK_NO_UNWIND, fpos, fn_attrs, false);
        atr_check_and_query(AK_NoReturn, AAK_NO_RETURN, fpos, fn_attrs, false);
        atr_check_and_query(AK_NoRecurse, AAK_NO_RECURSE, fpos, fn_attrs, false);
        if aset_has(fn_attrs, AK_Convergent) { atr_get_aa(AAK_NON_CONVERGENT, fpos, -1, DEP_NONE); }
        atr_get_aa(AAK_MEM_BEHAVIOR, fpos, -1, DEP_NONE);
        atr_get_aa(AAK_MEM_LOCATION, fpos, -1, DEP_NONE);
        atr_get_aa(AAK_ASSUMPTION_INFO, fpos, -1, DEP_NONE);
        if dn_f32_mode_is_dynamic(f) { atr_get_aa(AAK_DENORMAL_FP, fpos, -1, DEP_NONE); }
        let rt = ty_fn_ret(globs[glob_of(f)].vty);
        if ty_kind(rt) != TK_VOID {
            let rpos = irp_returned(f);
            let ret_attrs = alist_set_at(attrs, 1);
            atr_get_aa(AAK_IS_DEAD, rpos, -1, DEP_NONE);
            atr_get_assumed_simplified(rpos, -1, uai, AA_INTRA);
            atr_check_and_query(AK_NoUndef, AAK_NO_UNDEF, rpos, ret_attrs, false);
            if ty_is_ptr(rt) {
                atr_get_aa(AAK_ALIGN, rpos, -1, DEP_NONE);
                atr_check_and_query(AK_NonNull, AAK_NON_NULL, rpos, ret_attrs, false);
                atr_check_and_query(AK_NoAlias, AAK_NO_ALIAS, rpos, ret_attrs, false);
                atr_get_aa(AAK_DEREFERENCEABLE, rpos, -1, DEP_NONE);
            } else if ty_is_fp_math(rt) {
                atr_get_aa(AAK_NO_FPCLASS, rpos, -1, DEP_NONE);
            }
        }
    }
    for k in func_nargs(f) {
        let a = func_arg(f, k);
        let apos = irp_argument(a);
        let arg_attrs = alist_set_at(attrs, 2 + k);
        let at = vals[a].ty as i32;
        if !ipo {
            if ty_is_ptr(at) { atr_check_and_query(AK_NoFree, AAK_NO_FREE, apos, arg_attrs, false); }
            continue;
        }
        atr_get_assumed_simplified(apos, -1, uai, AA_INTRA);
        atr_get_aa(AAK_IS_DEAD, apos, -1, DEP_NONE);
        atr_check_and_query(AK_NoUndef, AAK_NO_UNDEF, apos, arg_attrs, false);
        if ty_is_ptr(at) {
            atr_check_and_query(AK_NonNull, AAK_NON_NULL, apos, arg_attrs, false);
            atr_check_and_query(AK_NoAlias, AAK_NO_ALIAS, apos, arg_attrs, false);
            atr_get_aa(AAK_DEREFERENCEABLE, apos, -1, DEP_NONE);
            atr_get_aa(AAK_ALIGN, apos, -1, DEP_NONE);
            atr_check_and_query(AK_Captures, AAK_NO_CAPTURE, apos, arg_attrs, true);
            atr_get_aa(AAK_MEM_BEHAVIOR, apos, -1, DEP_NONE);
            atr_check_and_query(AK_NoFree, AAK_NO_FREE, apos, arg_attrs, false);
            atr_get_aa(AAK_PRIVATIZABLE_PTR, apos, -1, DEP_NONE);
        } else if ty_is_fp_math(at) {
            atr_get_aa(AAK_NO_FPCLASS, apos, -1, DEP_NONE);
        }
    }
    // the call sites, opcode by opcode as the OpcodeInstMap is walked
    let call_ops: i64[3] = [OP_INVOKE, OP_CALLBR, OP_CALL];
    for o in call_ops {
        let h = atr_op_vec(f, o);
        var j: i64 = 0;
        while j < av_len(h) {
            let cb = av_geti(h, j);
            j += 1;
            atr_seed_call_site(cb);
        }
    }
    let mem_ops: i64[2] = [OP_LOAD, OP_STORE];
    for o in mem_ops {
        let h = atr_op_vec(f, o);
        var j: i64 = 0;
        while j < av_len(h) {
            let x = av_geti(h, j);
            j += 1;
            if o == OP_LOAD {
                let pv = irp_value(op(x, 0));
                atr_get_aa(AAK_ALIGN, pv, -1, DEP_NONE);
                if at_simplify_all_loads { atr_get_assumed_simplified(irp_value(x), -1, uai, AA_INTRA); }
                atr_get_aa(AAK_INVARIANT_LOAD_POINTER, pv, -1, DEP_NONE);
                atr_get_aa(AAK_ADDRESS_SPACE, pv, -1, DEP_NONE);
            } else {
                atr_get_aa(AAK_IS_DEAD, irp_inst(x), -1, DEP_NONE);
                atr_get_assumed_simplified(irp_value(op(x, 0)), -1, uai, AA_INTRA);
                atr_get_aa(AAK_ALIGN, irp_value(op(x, 1)), -1, DEP_NONE);
                atr_get_aa(AAK_ADDRESS_SPACE, irp_value(op(x, 1)), -1, DEP_NONE);
            }
        }
    }
    let ha = atr_op_vec(f, OP_ALLOCA);
    var j: i64 = 0;
    while j < av_len(ha) { let x = av_geti(ha, j); j += 1; atr_get_aa(AAK_ALLOCATION_INFO, irp_value(x), -1, DEP_NONE); }
}

recursive fn atr_seed_call_site(cb: i32) {
    var uai = false;
    let ipos = irp_inst(cb);
    let cbfpos = irp_cs_function(cb);
    atr_get_aa(AAK_IS_DEAD, ipos, -1, DEP_NONE);
    let callee = cb_callee(cb);
    if vals[callee].kind != VK_FUNC { atr_get_aa(AAK_INDIRECT_CALL_INFO, cbfpos, -1, DEP_NONE); return; }
    atr_get_aa(AAK_ASSUMPTION_INFO, cbfpos, -1, DEP_NONE);
    if !at_annotate_decl_cs && func_is_decl(callee) && func_get_md(callee, MDK_CALLBACK) < 0 { return; }
    let crt = ty_fn_ret(globs[glob_of(callee)].vty);
    if ty_kind(crt) != TK_VOID && has_uses(cb) {
        atr_get_assumed_simplified(irp_cs_returned(cb), -1, uai, AA_INTRA);
        if ty_is_fp_math(crt) { atr_get_aa(AAK_NO_FPCLASS, ipos, -1, DEP_NONE); }
    }
    // CBFnPos.getAttrList() is read before the loop: attributes manifested while seeding go to the AttrsMap
    let cb_attrs = insts[inst_of(cb)].attrs;
    for k in cb_nargs(cb) {
        let cpos = irp_cs_argument(cb, k);
        let cs_attrs = alist_set_at(cb_attrs, 2 + k);
        atr_get_aa(AAK_IS_DEAD, cpos, -1, DEP_NONE);
        atr_get_assumed_simplified(cpos, -1, uai, AA_INTRA);
        atr_check_and_query(AK_NoUndef, AAK_NO_UNDEF, cpos, cs_attrs, false);
        let at = vals[cb_arg(cb, k)].ty as i32;
        if !ty_is_ptr(at) {
            if ty_is_fp_math(at) { atr_get_aa(AAK_NO_FPCLASS, cpos, -1, DEP_NONE); }
            continue;
        }
        atr_check_and_query(AK_NonNull, AAK_NON_NULL, cpos, cs_attrs, false);
        atr_check_and_query(AK_Captures, AAK_NO_CAPTURE, cpos, cs_attrs, true);
        atr_check_and_query(AK_NoAlias, AAK_NO_ALIAS, cpos, cs_attrs, false);
        atr_get_aa(AAK_DEREFERENCEABLE, cpos, -1, DEP_NONE);
        atr_get_aa(AAK_ALIGN, cpos, -1, DEP_NONE);
        if !aset_has(cs_attrs, AK_ReadNone) { atr_get_aa(AAK_MEM_BEHAVIOR, cpos, -1, DEP_NONE); }
        atr_check_and_query(AK_NoFree, AAK_NO_FREE, cpos, cs_attrs, false);
    }
}

// Attributor::isClosedWorldModule
fn atr_is_closed_world() -> bool {
    if at_closed_world_given { return at_closed_world_opt; }
    return at_is_module_pass && at_closed_world;
}

var at_module: i32 = 0;
fn atr_triple() -> const u8[:] { let t = modules[at_module].triple; if t < 0 { return ""; } return sbytes(t); }

// Everything of one Attributor run is reset here (the AAs, pools, maps and the InformationCache).
fn atr_reset(fns: const i32[:], is_module_pass: bool, cached_only: bool, light: bool) {
    aas.clear();
    avr.clear();
    avd.clear();
    ah_reset();
    at_stk.clear();
    at_fis.clear();
    atr_reset_ext_tables();
    at_functions.clear();
    at_fn_set = ah_new_map();
    for f in fns { at_functions.push(f); ah_set(at_fn_set, f as u64, 1); }
    if fns.len > 0 { at_module = globs[glob_of(fns[0])].module; tli_cur_fn = fns[0]; }
    at_is_module_pass = is_module_pass;
    at_cached_only = cached_only;
    at_light = light;
    at_use_liveness = !light;
    at_delete_fns = false;
    at_rewrite_signatures = true;
    at_closed_world = false;
    at_default_init_live_internals = true;
    at_phase = PH_SEEDING;
    at_aa_map = ah_new_map();
    at_ctx_map = ah_new_map();
    at_ctx_n = 0;
    at_root = av_new();
    at_dep_stack = av_new();
    at_init_chain = 0;
    at_query_awaiting = av_new();
    at_attrs_map = ah_new_map();
    at_attrs_anchors = av_new();
    at_visited_fns = ah_new_map();
    at_inlineable = ah_new_map();
    at_fi_map = ah_new_map();
    at_opmap = ah_new_map();
    at_assume_only = ah_new_map();
    at_knowledge = ah_new_map();
    at_block_transfer = ah_new_map();
    at_irreducible = ah_new_map();
    at_indirectly_callable = av_new();
    at_simpl_cbs = ah_new_map();
    atr_read_options();
    atr_reset_cleanup_state();
}

// runAttributorOnFunctions
fn attributor_run_on(fns: const i32[:], delete_fns: bool, is_module_pass: bool) -> bool {
    if fns.len == 0 { return false; }
    atr_reset(fns, is_module_pass, false, false);
    at_delete_fns = delete_fns;
    // the Attributor constructor: the indirectly callable functions of a closed world module
    if atr_is_closed_world() { atr_not_ported("-attributor-assume-closed-world"); }
    at_phase = PH_SEEDING;
    if at_allow_shallow_wrappers {
        let n0 = at_functions.len;
        for k in n0 { let f = at_functions[k]; if !atr_is_ipo_amendable(f) { atr_create_shallow_wrapper(f); } }
    }
    if at_allow_deep_wrappers {
        let n0 = at_functions.len;
        for k in n0 {
            let f = at_functions[k];
            if !func_is_decl(f) && gv_may_be_derefined(f) && !fn_use_empty(f) && !gv_interposable_linkage(f) {
                let nf = atr_internalize_function(f);
                if nf < 0 { atr_fatal("internal: Attributor: could not internalize a function"); }
                at_functions.push(nf);
                ah_set(at_fn_set, nf as u64, 1);
                if !is_module_pass { atr_not_ported("-attributor-allow-deep-wrappers in the CGSCC pass"); }
                // CGUpdater.replaceFunctionWith(*F, *NewF)
                ig_remove_dead_constant_users(f);
                at_cg_replaced.push(f);
                atr_cg_remove_function(f);
            }
        }
    }
    for k in at_functions.len {
        let f = at_functions[k];
        if func_is_decl(f) { continue; }
        if gv_has_local_linkage(f) {
            var all_direct = true;
            var u = first_use(f);
            while u >= 0 {
                let usr = uses[u].user;
                if vals[usr].kind == VK_BLOCKADDR { u = use_next(u); continue; }
                if !irp_is_call(usr) || use_op_no(u) != nops(usr) - 1 || !atr_fn_in_set(inst_func(usr)) { all_direct = false; break; }
                u = use_next(u);
            }
            if all_direct { continue; }
        }
        atr_identify_default_abstract_attributes(f);
    }
    return atr_run();
}

// Attributor::createShallowWrapper
fn atr_create_shallow_wrapper(f: i32) {
    if func_is_decl(f) { atr_not_ported("-attributor-allow-shallow-wrappers with a declaration (LLVM asserts)"); }
    let g = glob_of(f);
    let m = globs[g].module;
    let fty = globs[g].vty;
    let w = ig_new_function(m, fty, gv_linkage(f), ptr_as(vals[f].ty));
    ig_insert_global_before(w, f);
    ig_take_name(w, f);
    ig_set_linkage(f, LK_INTERNAL);
    ig_rauw(f, w);
    globs[glob_of(w)].comdat = globs[g].comdat;
    globs[g].comdat = -1;
    ig_copy_all_md(w, f);
    globs[glob_of(w)].attrs = globs[g].attrs;
    let entry = create_block_after(w, -1, "entry");
    globs[glob_of(w)].is_decl = 0;
    var args: i32[>..<] = [];
    for k in func_nargs(w) {
        let a = func_arg(w, k);
        args.push(a);
        let fa = func_arg(f, k);
        if vals[fa].name >= 0 { var nm: u8[>..] = []; nm.append(sbytes(vals[fa].name)); set_name(a, nm); }
    }
    var ops: i32[>..<] = [];
    for a in args { ops.push(a); }
    ops.push(f);
    let rt = ty_fn_ret(fty);
    let ci = create_inst(OP_CALL, rt, ops);
    insts[inst_of(ci)].ty2 = fty;
    insts[inst_of(ci)].pred = 1;   // tail
    var sets: i32[>..<] = [];
    sets.push(aset_get([attr_enum(AK_NoInline)]));
    insts[inst_of(ci)].attrs = alist_get(sets);
    block_append_inst(entry, ci);
    let r = if rt == T_VOID { create_inst(OP_RET, T_VOID, []) } else { create_inst(OP_RET, T_VOID, [ci]) };
    block_append_inst(entry, r);
}
// Attributor::internalizeFunction(F) (internalizeFunctions of {F}): -1 if F is not internalizable
fn atr_internalize_function(f: i32) -> i32 {
    if func_is_decl(f) || gv_has_local_linkage(f) || gv_interposable_linkage(f) { return -1; }
    let g = glob_of(f);
    let m = globs[g].module;
    let fty = globs[g].vty;
    var b = func_first_block(f);
    while b >= 0 { if sc_block_address_taken_cor(b) { atr_not_ported("-attributor-allow-deep-wrappers of a function whose block addresses are taken"); } b = block_next(b); }
    let nf = ig_new_function(m, fty, gv_linkage(f), ptr_as(vals[f].ty));
    cl_vm = vmm_new_tracking();
    cl_returns.clear();
    for k in func_nargs(f) {
        let a = func_arg(f, k);
        let na = func_arg(nf, k);
        if vals[a].name >= 0 { var nm: u8[>..] = []; nm.append(sbytes(vals[a].name)); set_name(na, nm); }
        vmm_set(cl_vm, a, na);
    }
    cl_clone_function_into(nf, f);
    globs[glob_of(nf)].vis = 0;
    ig_set_linkage(nf, LK_PRIVATE);
    ig_insert_global_before(nf, f);
    var nm: u8[>..] = [];
    nm.append(val_name(f));
    nm.append(".internalized");
    set_name(nf, nm);
    globs[glob_of(nf)].dso_local = 1;
    // replaceUsesWithIf: the call uses whose caller was not internalized (F itself was)
    var us: i32[>..<] = [];
    var u = first_use(f);
    while u >= 0 {
        let usr = uses[u].user;
        if is_inst(usr) && is_callbase(usr) && inst_func(usr) != f { us.push(u); }
        u = use_next(u);
    }
    for x in us { use_set(x, nf); }
    return nf;
}
// Attributor::run
fn atr_run() -> bool {
    at_phase = PH_UPDATE;
    atr_run_till_fixpoint();
    if at_print_dep { atr_not_ported("-attributor-print-dep"); }
    if flag_bool("goose-atr-trace", false) { atr_trace(); }
    at_phase = PH_MANIFEST;
    let changed = atr_manifest_attributes();
    at_phase = PH_CLEANUP;
    let cleanup = atr_cleanup_ir();
    return changed || cleanup;
}

// runAttributorLightOnFunctions (DeleteFns = false, the Allowed set, UseLiveness = false; no wrappers)
fn attributor_light_run_on(fns: const i32[:], is_module_pass: bool) -> bool {
    if fns.len == 0 { return false; }
    // AttributorLightPass's AnalysisGetter is CachedOnly: the results a previous pass left in the FAM would be used
    if is_module_pass {
        for f in fns {
            if func_is_decl(f) { continue; }
            if dt_valid(f, DT_DOM) || dt_valid(f, DT_POST) || li_valid(f) || ci_valid(f) || scev_archived(f) || lvi_valid(f) {
                atr_not_ported("attributor-light with function analyses cached by an earlier pass");
            }
        }
    }
    atr_reset(fns, is_module_pass, is_module_pass, true);
    at_delete_fns = false;
    if atr_is_closed_world() { atr_not_ported("-attributor-assume-closed-world"); }
    at_phase = PH_SEEDING;
    for k in at_functions.len {
        let f = at_functions[k];
        if func_is_decl(f) { continue; }
        atr_identify_default_abstract_attributes(f);
    }
    return atr_run();
}
// FAM.invalidate(F, CFGAnalyses) of the modified functions and of their direct callers
fn atr_light_invalidate_modified() {
    for k in av_len(at_cg_modified) {
        let f = av_geti(at_cg_modified, k);
        invalidate_function(f, PA_CFG);
        var u = first_use(f);
        while u >= 0 {
            let usr = uses[u].user;
            if is_inst(usr) && is_callbase(usr) && called_function(usr) == f { invalidate_function(inst_func(usr), PA_CFG); }
            u = use_next(u);
        }
    }
}
// AttributorLightPass::run
fn attributor_light_module_run(m: i32) -> u32 {
    var fns: i32[>..] = [];
    var f = modules[m].first_func;
    while f >= 0 { fns.push(f); f = globs[glob_of(f)].next; }
    let changed = attributor_light_run_on(fns, true);
    atr_finish_deleted_functions();
    if !changed { return PA_ALL; }
    atr_light_invalidate_modified();
    // AllAnalysesOn<Function> and FunctionAnalysisManagerCGSCCProxy (FunctionAnalysisManagerModuleProxy is not
    // preserved: the FAM is cleared)
    return PA_FN | ((1 as u32) << A_FAMPROXY);
}
// AttributorLightCGSCCPass::run
fn attributor_light_cgscc_run(c: i32) -> u32 {
    var fns: i32[>..] = [];
    let n = lcg_scc_size(c);
    for k in n { fns.push(lcg_fn(lcg_scc_node(c, k))); }
    if fns.len == 0 { return PA_ALL; }
    let changed = attributor_light_run_on(fns, false);
    if !changed { return PA_ALL; }
    atr_cgscc_update(c);
    atr_light_invalidate_modified();
    return PA_FN | ((1 as u32) << A_FAMPROXY);
}
// AttributorPass::run
fn attributor_module_run(m: i32) -> u32 {
    var fns: i32[>..] = [];
    var f = modules[m].first_func;
    while f >= 0 { fns.push(f); f = globs[glob_of(f)].next; }
    let changed = attributor_run_on(fns, true, true);
    atr_finish_deleted_functions();
    if !changed { return PA_ALL; }
    return PA_NONE;
}
// AttributorCGSCCPass::run
fn attributor_cgscc_run(c: i32) -> u32 {
    var fns: i32[>..] = [];
    let n = lcg_scc_size(c);
    for k in n { fns.push(lcg_fn(lcg_scc_node(c, k))); }
    if fns.len == 0 { return PA_ALL; }
    let changed = attributor_run_on(fns, false, false);
    if !changed { return PA_ALL; }
    atr_cgscc_update(c);
    return PA_NONE;
}

// development: the AAs in creation order with their position (the shape of -attributor-print-dep's lines)
fn atr_trace() {
    var out: u8[>..] = [];
    for k in av_len(at_root) {
        let i = av_geti(at_root, k);
        let p = aas[i].pos;
        let pk = aas[i].pk;
        let pn = match pk as i64 { 0 => "inv", 1 => "flt", 2 => "fn_ret", 3 => "cs_ret", 4 => "fn", 5 => "cs", 6 => "arg", _ => "cs_arg" };
        let av = irp_assoc_value(p);
        let an = irp_anchor(p);
        out.append("[");
        out.append(aa_kind_name(aas[i].kind));
        out.append("] @ {");
        out.append(pn);
        out.append(":");
        if pk == IPK_FUNCTION || pk == IPK_RETURNED || vals[av].kind == VK_ARG { out.append(val_name(av)); }
        out.append(" [");
        if vals[an].kind == VK_FUNC { out.append(val_name(an)); }
        out.append("@");
        let n = irp_cs_arg_no(p);
        format(out, n);
        out.append("]} valid=");
        out.append(if aa_is_valid(i) { "1" } else { "0" });
        out.append(" fix=");
        out.append(if aa_is_fix(i) { "1" } else { "0" });
        out.append(" a=");
        format(out, aas[i].s.assumed as i64);
        out.append("\n");
    }
    write_stderr(out);
}
