// ObjCARCOpts (objc-arc): port of llvm/lib/Transforms/ObjCARC/ObjCARCOpts.cpp (ObjCARCOpt::run:
// OptimizeIndividualCalls with OptimizeRetainRVCall, OptimizeAutoreleaseRVCall, OptimizeInlinedAutoreleaseRVCall and
// OptimizeIndividualCallImpl; OptimizeWeakCalls; OptimizeSequences: ComputePostOrders, VisitBottomUp, VisitTopDown,
// CheckForCFGHazards, PerformCodePlacement, PairUpRetainsAndReleases, MoveCalls; OptimizeReturns;
// OptimizeAutoreleasePools with MayAutorelease), llvm/lib/Transforms/ObjCARC/PtrState.cpp (RRInfo, PtrState,
// BottomUpPtrState, TopDownPtrState), llvm/lib/Transforms/ObjCARC/BlotMapVector.h, BundledRetainClaimRVs::eraseInst
// (llvm/lib/Transforms/ObjCARC/ObjCARC.h) and llvm/lib/Transforms/ObjCARC/ProvenanceAnalysisEvaluator.cpp (pa-eval).
// The utilities (ARCInstKind, ProvenanceAnalysis, DependencyAnalysis) are objcarc_util.goose; the RV calls of
// "clang.arc.attachedcall" bundles reuse objcarc_contract.goose's BundledRetainClaimRVs.
//
// The RRInfo instruction sets (SmallPtrSet<Instruction *, 2>) are immutable lists in a pool (an insert makes a new
// list), so PtrStates copy by value. Their order never decides anything: every use either inserts at distinct
// points or computes an order-independent result.
import std;
import ir;
import irutil;
import instinfo;
import calls;
import cfgutil;
import flags;
import scev;
import aa;
import memloc;
import autoupgrade;
import objcarc_util;
import objcarc_contract;
import printer;
import inline_function;
import remarks;
import local;
import mustexec;

fn oao_np(what: const u8[:]) { fatal(str("objc-arc: ", what, " is not ported yet")); }

// ---------------------------------------------------------------------------------------------
// Instruction sets (immutable)

var ss_off: i64[>..<];
var ss_n: i64[>..<];
var ss_items: i32[>..<];

fn ss_reset() { ss_off.clear(); ss_n.clear(); ss_items.clear(); ss_off.push(0); ss_n.push(0); }
fn ss_has(s: i32, x: i32) -> bool { for k in ss_n[s] { if ss_items[ss_off[s] + k] == x { return true; } } return false; }
fn ss_size(s: i32) -> i64 { ss_n[s] }
fn ss_at(s: i32, k: i64) -> i32 { ss_items[ss_off[s] + k] }
// insert: (the set with x, inserted)
fn ss_insert(s: i32, x: i32) -> i32, bool {
    if ss_has(s, x) { return s, false; }
    let off = ss_items.len;
    for k in ss_n[s] { ss_items.push(ss_items[ss_off[s] + k]); }
    ss_items.push(x);
    ss_off.push(off);
    ss_n.push(ss_n[s] + 1);
    return (ss_off.len - 1) as i32, true;
}

// ---------------------------------------------------------------------------------------------
// RRInfo and PtrState (PtrState.cpp)

let S_NONE: u8 = 0;
let S_RETAIN: u8 = 1;
let S_CAN_RELEASE: u8 = 2;
let S_USE: u8 = 3;
let S_STOP: u8 = 4;
let S_MOVABLE_RELEASE: u8 = 5;

// PtrState with its RRInfo (an RRInfo alone is a PS whose seq / kpr / partial are unused)
struct PS { seq: u8, kpr: bool, partial: bool, known_safe: bool, tail_rel: bool, rel_md: i32, hazard: bool, calls: i32, rip: i32 }
fn ps_new() -> PS { PS { seq: S_NONE, kpr: false, partial: false, known_safe: false, tail_rel: false, rel_md: -1, hazard: false, calls: 0, rip: 0 } }

// RRInfo::clear
fn rr_clear(p: PS&) { p.known_safe = false; p.tail_rel = false; p.rel_md = -1; p.calls = 0; p.rip = 0; p.hazard = false; }
// RRInfo::Merge: Partial
fn rr_merge(p: PS&, o: PS) -> bool {
    if p.rel_md != o.rel_md { p.rel_md = -1; }
    p.known_safe = p.known_safe && o.known_safe;
    p.tail_rel = p.tail_rel && o.tail_rel;
    p.hazard = p.hazard || o.hazard;
    for k in ss_size(o.calls) { let s, ins = ss_insert(p.calls, ss_at(o.calls, k)); p.calls = s; }
    var partial = ss_size(p.rip) != ss_size(o.rip);
    for k in ss_size(o.rip) {
        let s, ins = ss_insert(p.rip, ss_at(o.rip, k));
        p.rip = s;
        if ins { partial = true; }
    }
    return partial;
}
// MergeSeqs
fn oao_merge_seqs(a0: u8, b0: u8, top_down: bool) -> u8 {
    var a = a0;
    var b = b0;
    if a == b { return a; }
    if a == S_NONE || b == S_NONE { return S_NONE; }
    if a > b { let t = a; a = b; b = t; }
    if top_down {
        if (a == S_RETAIN || a == S_CAN_RELEASE) && (b == S_CAN_RELEASE || b == S_USE) { return b; }
    } else {
        if (a == S_USE || a == S_CAN_RELEASE) && (b == S_USE || b == S_STOP || b == S_MOVABLE_RELEASE) { return a; }
        if a == S_STOP && b == S_MOVABLE_RELEASE { return a; }
    }
    return S_NONE;
}
// PtrState::ResetSequenceProgress / ClearSequenceProgress
fn ps_reset(p: PS&, s: u8) { p.seq = s; p.partial = false; rr_clear(p); }
// PtrState::Merge
fn ps_merge(p: PS&, o: PS, top_down: bool) {
    p.seq = oao_merge_seqs(p.seq, o.seq, top_down);
    p.kpr = p.kpr && o.kpr;
    if p.seq == S_NONE { p.partial = false; rr_clear(p); }
    else if p.partial || o.partial { ps_reset(p, S_NONE); }
    else { p.partial = rr_merge(p, o); }
}
fn ps_insert_call(p: PS&, i: i32) { let s, ins = ss_insert(p.calls, i); p.calls = s; }
fn ps_insert_rip(p: PS&, i: i32) { let s, ins = ss_insert(p.rip, i); p.rip = s; }

var oao_imprecise_kind: i32 = -1;   // ARCMDKindCache: clang.imprecise_release

fn oao_is_tail_call(c: i32) -> bool { let t = insts[inst_of(c)].pred; t == 1 || t == 2 }

// BottomUpPtrState::InitBottomUp
fn bu_init(p: PS&, i: i32) -> bool {
    let nesting = p.seq == S_MOVABLE_RELEASE;
    let md = inst_get_md(i, oao_imprecise_kind);
    let ns = if md >= 0 { S_MOVABLE_RELEASE } else { S_STOP };
    ps_reset(p, ns);
    if ns == S_STOP { ps_insert_rip(p, i); }
    p.rel_md = md;
    p.known_safe = p.kpr;
    p.tail_rel = oao_is_tail_call(i);
    ps_insert_call(p, i);
    p.kpr = true;
    return nesting;
}
// BottomUpPtrState::MatchWithRetain
fn bu_match_with_retain(p: PS&) -> bool {
    p.kpr = true;
    let old = p.seq;
    if old == S_STOP || old == S_MOVABLE_RELEASE || old == S_USE {
        if old != S_USE || p.rel_md >= 0 { p.rip = 0; }
        return true;
    }
    if old == S_CAN_RELEASE { return true; }
    if old == S_NONE { return false; }
    fatal("internal: objc-arc: bottom-up pointer in retain state");
    return false;
}
// BottomUpPtrState::HandlePotentialAlterRefCount
fn bu_handle_alter(p: PS&, i: i32, ptr: i32, k: i64) -> bool {
    let s = p.seq;
    if !arc_can_decrement_ref_count(i, ptr, k) { return false; }
    if s == S_USE { p.seq = S_CAN_RELEASE; return true; }
    if s == S_RETAIN { fatal("internal: objc-arc: bottom-up pointer in retain state"); }
    return false;
}
// skipDebugIntrinsics: debug records are not instructions
// BottomUpPtrState::HandlePotentialUse's SetSeqAndInsertReverseInsertPt
fn bu_set_seq_and_rip(p: PS&, bb: i32, i: i32, ns: u8) {
    p.seq = ns;
    var after: i32 = -1;
    if iop(i) == OP_INVOKE {
        let ip = occ_first_insertion_pt(bb);
        after = if ip < 0 { block_last(bb) } else { ip };
        if iop(after) == OP_CATCHSWITCH { p.hazard = true; }
    } else {
        after = inst_next(i);
    }
    if after < 0 { oao_np("a reverse insertion point at the end of a block"); }
    ps_insert_rip(p, after);
    if is_callbase(i) && arc_has_attached_call(i) { p.hazard = true; }
}
// getreturnRVOperand
fn oao_return_rv_operand(i: i32, k: i64) -> i32 {
    if k != ARC_RETAIN_RV { return -1; }
    let o = strip_ptr_casts(op(i, 0));
    if is_inst(o) && (iop(o) == OP_CALL || iop(o) == OP_INVOKE) { return o; }
    return -1;
}
// BottomUpPtrState::HandlePotentialUse
fn bu_handle_use(p: PS&, bb: i32, i: i32, ptr: i32, k: i64) {
    let s = p.seq;
    if s == S_MOVABLE_RELEASE {
        if arc_can_use(i, ptr, k) { bu_set_seq_and_rip(p, bb, i, S_USE); }
        else {
            let c = oao_return_rv_operand(i, k);
            if c >= 0 && arc_can_use(c, ptr, arc_basic_kind(c)) { bu_set_seq_and_rip(p, bb, i, S_STOP); }
        }
        return;
    }
    if s == S_STOP {
        if arc_can_use(i, ptr, k) { p.seq = S_USE; }
        return;
    }
    if s == S_RETAIN { fatal("internal: objc-arc: bottom-up pointer in retain state"); }
}
// TopDownPtrState::InitTopDown
fn td_init(p: PS&, k: i64, i: i32) -> bool {
    var nesting = false;
    if k != ARC_RETAIN_RV {
        if p.seq == S_RETAIN { nesting = true; }
        ps_reset(p, S_RETAIN);
        p.known_safe = p.kpr;
        ps_insert_call(p, i);
    }
    p.kpr = true;
    return nesting;
}
// TopDownPtrState::MatchWithRelease
fn td_match_with_release(p: PS&, rel: i32) -> bool {
    p.kpr = false;
    let old = p.seq;
    let md = inst_get_md(rel, oao_imprecise_kind);
    if old == S_RETAIN || old == S_CAN_RELEASE || old == S_USE {
        if old != S_USE && (old == S_RETAIN || md >= 0) { p.rip = 0; }
        p.rel_md = md;
        p.tail_rel = oao_is_tail_call(rel);
        return true;
    }
    if old == S_NONE { return false; }
    fatal("internal: objc-arc: top-down pointer in bottom up state");
    return false;
}
// TopDownPtrState::HandlePotentialAlterRefCount
fn td_handle_alter(p: PS&, i: i32, ptr: i32, k: i64) -> bool {
    if !arc_can_decrement_ref_count(i, ptr, k) && k != ARC_INTRINSIC_USER { return false; }
    p.kpr = false;
    let s = p.seq;
    if s == S_RETAIN {
        p.seq = S_CAN_RELEASE;
        ps_insert_rip(p, i);
        if occ_rv_contains(i) { p.hazard = true; }
        return true;
    }
    if s == S_STOP || s == S_MOVABLE_RELEASE { fatal("internal: objc-arc: top-down pointer in release state"); }
    return false;
}
// TopDownPtrState::HandlePotentialUse
fn td_handle_use(p: PS&, i: i32, ptr: i32, k: i64) {
    let s = p.seq;
    if s == S_CAN_RELEASE {
        if !arc_can_use(i, ptr, k) { return; }
        p.seq = S_USE;
        return;
    }
    if s == S_STOP || s == S_MOVABLE_RELEASE { fatal("internal: objc-arc: top-down pointer in release state"); }
}

// ---------------------------------------------------------------------------------------------
// BlotMapVector<const Value *, PtrState>: map m is mk_key / mk_ps[obm_off[m] .. obm_off[m] + obm_n[m]] (moved to the
// end of the pool when it grows and is not last)

var obm_off: i64[>..<];
var obm_n: i64[>..<];
var mk_key: i32[>..<];
var mk_ps: PS[>..<];

fn obm_new() -> i32 { obm_off.push(mk_key.len); obm_n.push(0); return (obm_off.len - 1) as i32; }
fn obm_find(m: i32, key: i32) -> i64 {
    let off = obm_off[m];
    for k in obm_n[m] { if mk_key[off + k] == key { return off + k; } }
    return -1;
}
fn obm_push(m: i32, key: i32, p: PS) -> i64 {
    let off = obm_off[m];
    let n = obm_n[m];
    if off + n != mk_key.len {
        let noff = mk_key.len;
        for k in n { mk_key.push(mk_key[off + k]); mk_ps.push(mk_ps[off + k]); }
        obm_off[m] = noff;
    }
    mk_key.push(key);
    mk_ps.push(p);
    obm_n[m] = n + 1;
    return mk_key.len - 1;
}
// operator[]: the slot (an absolute pool index, valid until the map grows)
fn obm_get(m: i32, key: i32) -> i64 {
    let at = obm_find(m, key);
    if at >= 0 { return at; }
    return obm_push(m, key, ps_new());
}
// insert(pair): (slot, inserted)
fn obm_insert(m: i32, key: i32, p: PS) -> i64, bool {
    let at = obm_find(m, key);
    if at >= 0 { return at, false; }
    return obm_push(m, key, p), true;
}
fn obm_clear(m: i32) { obm_n[m] = 0; }
// copy assignment
fn obm_assign(m: i32, from: i32) {
    let n = obm_n[from];
    let off = mk_key.len;
    let fo = obm_off[from];
    for k in n { mk_key.push(mk_key[fo + k]); mk_ps.push(mk_ps[fo + k]); }
    obm_off[m] = off;
    obm_n[m] = n;
}

// ---------------------------------------------------------------------------------------------
// BBState

let OVERFLOW_PATHS: u32 = 0xFFFFFFFF;
var obs_td: i32[>..<];
var obs_bu: i32[>..<];
var obs_td_count: u32[>..<];
var obs_bu_count: u32[>..<];
var obs_pred_head: i32[>..<];
var obs_pred_tail: i32[>..<];
var obs_succ_head: i32[>..<];
var obs_succ_tail: i32[>..<];
var be_bb: i32[>..<];      // edge lists
var be_next: i32[>..<];
var obs_map = hm_new();     // DenseMap<const BasicBlock *, BBState>

// BBStates[BB]
fn obs_of(bb: i32) -> i32 {
    let j = hm_find(obs_map, bb as u64);
    if j >= 0 { return obs_map.slots[j].val as i32; }
    let s = obs_td.len as i32;
    obs_td.push(obm_new()); obs_bu.push(obm_new()); obs_td_count.push(0); obs_bu_count.push(0);
    obs_pred_head.push(-1); obs_pred_tail.push(-1); obs_succ_head.push(-1); obs_succ_tail.push(-1);
    hm_put(obs_map, bb as u64, s as i64);
    return s;
}
fn obs_find(bb: i32) -> i32 { hm_get(obs_map, bb as u64, -1) as i32 }
fn obs_add_edge(head: i32[>..<]&, tail: i32[>..<]&, s: i32, bb: i32) {
    be_bb.push(bb);
    be_next.push(-1);
    let e = (be_bb.len - 1) as i32;
    if tail[s] < 0 { head[s] = e; } else { be_next[tail[s]] = e; }
    tail[s] = e;
}
fn obs_add_succ(s: i32, bb: i32) { obs_add_edge(obs_succ_head, obs_succ_tail, s, bb); }
fn obs_add_pred(s: i32, bb: i32) { obs_add_edge(obs_pred_head, obs_pred_tail, s, bb); }
fn obs_npreds(s: i32) -> i64 { var n: i64 = 0; var e = obs_pred_head[s]; while e >= 0 { n++; e = be_next[e]; } return n; }

// GetAllPathCountWithOverflow: (overflow, PathCount)
fn obs_all_path_count(s: i32) -> bool, u32 {
    if obs_td_count[s] == OVERFLOW_PATHS || obs_bu_count[s] == OVERFLOW_PATHS { return true, 0; }
    let prod = (obs_td_count[s] as u64) * (obs_bu_count[s] as u64);
    if (prod >> 32) != 0 { return true, 0; }
    let pc = prod as u32;
    return pc == OVERFLOW_PATHS, pc;
}
// InitFromPred / InitFromSucc
fn obs_init_from_pred(s: i32, o: i32) { obm_assign(obs_td[s], obs_td[o]); obs_td_count[s] = obs_td_count[o]; }
fn obs_init_from_succ(s: i32, o: i32) { obm_assign(obs_bu[s], obs_bu[o]); obs_bu_count[s] = obs_bu_count[o]; }
// MergePred / MergeSucc
fn obs_merge(s: i32, o: i32, top_down: bool) {
    let m = if top_down { obs_td[s] } else { obs_bu[s] };
    let om = if top_down { obs_td[o] } else { obs_bu[o] };
    var c = if top_down { obs_td_count[s] } else { obs_bu_count[s] };
    let oc = if top_down { obs_td_count[o] } else { obs_bu_count[o] };
    if c == OVERFLOW_PATHS { return; }
    c = c + oc;
    if top_down { obs_td_count[s] = c; } else { obs_bu_count[s] = c; }
    if c == OVERFLOW_PATHS { obm_clear(m); return; }
    if c < oc {
        if top_down { obs_td_count[s] = OVERFLOW_PATHS; } else { obs_bu_count[s] = OVERFLOW_PATHS; }
        obm_clear(m);
        return;
    }
    for k in obm_n[om] {
        let key = mk_key[obm_off[om] + k];
        let other = mk_ps[obm_off[om] + k];
        let at, ins = obm_insert(m, key, other);
        var p = mk_ps[at];
        ps_merge(p, if ins { ps_new() } else { other }, top_down);
        mk_ps[at] = p;
    }
    for k in obm_n[m] {
        let at = obm_off[m] + k;
        if obm_find(om, mk_key[at]) < 0 {
            var p = mk_ps[at];
            ps_merge(p, ps_new(), top_down);
            mk_ps[at] = p;
        }
    }
}

// ---------------------------------------------------------------------------------------------
// Retains (BlotMapVector<Value *, RRInfo>) and Releases (DenseMap<Value *, RRInfo>)

var rt_key: i32[>..<];
var rt_rr: PS[>..<];
var rt_map = hm_new();
var rl_rr: PS[>..<];
var rl_map = hm_new();

fn rt_set(key: i32, rr: PS) {
    let j = hm_find(rt_map, key as u64);
    if j >= 0 { rt_rr[rt_map.slots[j].val] = rr; return; }
    rt_key.push(key);
    rt_rr.push(rr);
    hm_put(rt_map, key as u64, (rt_key.len - 1) as i64);
}
fn rt_find(key: i32) -> i64 { hm_get(rt_map, key as u64, -1) }
fn rt_blot(key: i32) {
    let j = hm_find(rt_map, key as u64);
    if j < 0 { return; }
    rt_key[rt_map.slots[j].val] = -1;
    hm_del(rt_map, key as u64);
}
fn rl_set(key: i32, rr: PS) {
    let j = hm_find(rl_map, key as u64);
    if j >= 0 { rl_rr[rl_map.slots[j].val] = rr; return; }
    rl_rr.push(rr);
    hm_put(rl_map, key as u64, (rl_rr.len - 1) as i64);
}
fn rl_find(key: i32) -> i64 { hm_get(rl_map, key as u64, -1) }

// ---------------------------------------------------------------------------------------------
// The pass state

var oao_changed = false;
var oao_used: u64 = 0;           // UsedInThisFunction
var oao_disable_pairing = false; // DisableRetainReleasePairing
var oao_max_ptr_states: i64 = 4095;
var oao_fn: i32 = -1;
var oao_has_colors = false;      // BlockEHColors is not empty

fn oao_bit(k: i64) -> u64 { (1 as u64) << (k as u64) }
fn oao_is_autorelease(k: i64) -> bool { k == ARC_AUTORELEASE || k == ARC_AUTORELEASE_RV }
fn oao_is_always_tail(k: i64) -> bool { k == ARC_RETAIN || k == ARC_RETAIN_RV || k == ARC_UNSAFE_CLAIM_RV || k == ARC_AUTORELEASE_RV }
fn oao_is_never_tail(k: i64) -> bool { k == ARC_AUTORELEASE }
fn oao_is_no_throw(k: i64) -> bool {
    k == ARC_RETAIN || k == ARC_RETAIN_RV || k == ARC_UNSAFE_CLAIM_RV || k == ARC_RELEASE || k == ARC_AUTORELEASE ||
    k == ARC_AUTORELEASE_RV || k == ARC_AUTORELEASEPOOL_PUSH || k == ARC_AUTORELEASEPOOL_POP
}
fn oao_is_noop_on_global(k: i64) -> bool {
    k == ARC_RETAIN || k == ARC_RETAIN_RV || k == ARC_UNSAFE_CLAIM_RV || k == ARC_RELEASE || k == ARC_AUTORELEASE ||
    k == ARC_AUTORELEASE_RV || k == ARC_RETAIN_BLOCK || k == ARC_FUSED_RETAIN_AUTORELEASE || k == ARC_FUSED_RETAIN_AUTORELEASE_RV
}

// CallInst::setTailCall(b) / isNoTailCall
fn oao_set_tail(c: i32, b: bool) { insts[inst_of(c)].pred = if b { 1 } else { 0 }; }
fn oao_is_no_tail(c: i32) -> bool { insts[inst_of(c)].pred == 3 }
// CallBase::setDoesNotThrow
fn oao_set_nounwind(c: i32) {
    let ii = inst_of(c);
    let l = insts[ii].attrs;
    let fs = alist_fn(l);
    if aset_has(fs, AK_NoUnwind) { return; }
    var sets: i32[>..<] = [];
    sets.push(aset_put(fs, attr_enum(AK_NoUnwind)));
    for k in 1..(alists[l].n as i64) { sets.push(alist_runs[alists[l].at + k]); }
    if alists[l].n == 0 { sets.push(0); }
    insts[ii].attrs = alist_get(sets);
}

// a call of f with args, inserted before `before` (no bundles)
fn oao_call(f: i32, args: const i32[:], before: i32) -> i32 {
    return occ_create_call(f, globs[glob_of(f)].vty, args, before);
}
// addOpBundleForFunclet(BB): the first funclet pad among the block's colors, -1
fn oao_funclet_pad(bb: i32) -> i32 {
    if !oao_has_colors { return -1; }
    let k = lsi_col_slot(bb);
    var e = lsi_col_head[k];
    if e < 0 { fatal("internal: objc-arc: uncolored block"); }
    while e >= 0 {
        let pad_bb = lsi_col_pool[e].color;
        let fnp = first_non_phi(pad_bb);
        if fnp >= 0 && (iop(fnp) == OP_CATCHPAD || iop(fnp) == OP_CLEANUPPAD) { return fnp; }
        e = lsi_col_pool[e].next;
    }
    return -1;
}
// CallInst::Create(Decl, Arg, BundleList, "", InsertPt) with the funclet bundle of InsertPt's block
fn oao_call_funclet(f: i32, arg: i32, before: i32) -> i32 {
    let fpad = oao_funclet_pad(inst_parent(before));
    if fpad < 0 { let a: i32[1] = [arg]; return oao_call(f, a[..], before); }
    let fty = globs[glob_of(f)].vty;
    let c = create_inst(OP_CALL, ty_fn_ret(fty), [arg, fpad, f]);
    insts[inst_of(c)].ty2 = fty;
    let pairs: i32[2] = [intern("funclet"), 1];
    cb_set_bundles(c, 1, pairs[..], 0);
    inst_insert_before(c, before);
    return c;
}

// ---------------------------------------------------------------------------------------------
// OptimizeIndividualCalls

// FindSingleUseIdentifiedObject
recursive fn oao_single_use_identified(a: i32) -> i32 {
    if is_constant_data(a) { return -1; }
    let u = vals[a].first_use;
    if u >= 0 && uses[u].next < 0 {
        if is_inst_op(a, OP_BITCAST) { return oao_single_use_identified(op(a, 0)); }
        if is_inst_op(a, OP_GEP) && occ_is_zero_gep(a) { return oao_single_use_identified(op(a, 0)); }
        if arc_is_forwarding(arc_basic_kind(a)) { return oao_single_use_identified(cb_arg(a, 0)); }
        if !arc_is_objc_identified_object(a) { return -1; }
        return a;
    }
    if arc_is_objc_identified_object(a) {
        var x = vals[a].first_use;
        while x >= 0 {
            let us = uses[x].user;
            x = uses[x].next;
            if vals[us].first_use >= 0 || arcu_rc_identity_root(us) != a { return -1; }
        }
        return a;
    }
    return -1;
}

// OptimizeRetainRVCall
fn oao_optimize_retain_rv(rv: i32) -> bool {
    let arg = arc_arg_rc_identity_root(rv);
    if is_callbase(arg) {
        if inst_parent(arg) == inst_parent(rv) {
            var i = inst_next(arg);
            while i >= 0 && arc_is_noop_instruction(i) { i = inst_next(i); }
            if i == rv { return false; }
        } else if iop(arg) == OP_INVOKE {
            let p = inst_parent(rv);
            if term_succ(arg, 0) == p {
                var i = block_first(p);
                while i >= 0 && arc_is_noop_instruction(i) { i = inst_next(i); }
                if i == rv { return false; }
            }
        }
    }
    oao_changed = true;
    occ_set_called_function(rv, arc_entry_point(IID_objc_retain));
    return false;
}

// OptimizeInlinedAutoreleaseRVCall: (done, Arg, AutoreleaseRVArg)
fn oao_optimize_inlined_autorelease_rv(i: i32, k: i64, arv: i32) -> bool, i32, i32 {
    if occ_rv_contains(i) { return false, -1, -1; }
    let arg = arc_arg_rc_identity_root(i);
    let arv_arg = arc_arg_rc_identity_root(arv);
    if arg != arv_arg {
        if !is_inst_op(arg, OP_PHI) { return false, arg, arv_arg; }
        var eq: i32[>..<] = [];
        arc_equivalent_phis(arg, eq);
        if position(eq, arv_arg) < 0 { return false, arg, arv_arg; }
    }
    rauw(arv, cb_arg(arv, 0));
    oao_changed = true;
    arc_erase_instruction(arv);
    if k == ARC_RETAIN_RV {
        rauw(i, cb_arg(i, 0));
        arc_erase_instruction(i);
        return true, arg, arv_arg;
    }
    let call_arg = cb_arg(i, 0);
    let a: i32[1] = [call_arg];
    let rel = oao_call(arc_entry_point(IID_objc_release), a[..], i);
    oao_set_tail(rel, true);
    rauw(i, call_arg);
    arc_erase_instruction(i);
    oao_individual_call(rel, ARC_RELEASE, arg);
    return true, arg, arv_arg;
}

// OptimizeAutoreleaseRVCall: the new class
fn oao_optimize_autorelease_rv(arv: i32, k: i64) -> i64 {
    let ptr0 = arc_arg_rc_identity_root(arv);
    if is_constant_data(ptr0) { return k; }
    var users: i32[>..<] = [];
    users.push(ptr0);
    if is_inst_op(ptr0, OP_PHI) { arc_equivalent_phis(ptr0, users); }
    while users.len > 0 {
        let ptr = users.pop();
        var u = vals[ptr].first_use;
        while u >= 0 {
            let us = uses[u].user;
            u = uses[u].next;
            if is_inst_op(us, OP_RET) || arc_basic_kind(us) == ARC_RETAIN_RV { return k; }
            if is_inst_op(us, OP_BITCAST) { users.push(us); }
        }
    }
    oao_changed = true;
    occ_set_called_function(arv, arc_entry_point(IID_objc_autorelease));
    oao_set_tail(arv, false);
    return ARC_AUTORELEASE;
}

// isInertARCValue
recursive fn oao_is_inert(v0: i32, visited: i32[>..<]&) -> bool {
    let v = strip_ptr_casts(v0);
    if arc_is_null_or_undef(v) { return true; }
    if vals[v].kind == VK_GVAR && gvar_has_str_attr(v, "objc_arc_inert") { return true; }
    if is_inst_op(v, OP_PHI) {
        if position(visited, v) >= 0 { return true; }
        visited.push(v);
        for k in nops(v) { if !oao_is_inert(op(v, k), visited) { return false; } }
        return true;
    }
    return false;
}
fn gvar_has_str_attr(g: i32, key: const u8[:]) -> bool {
    let s = globs[glob_of(g)].attrs;
    if s <= 0 { return false; }
    return aset_find_str(s, key) >= 0;
}

// OptimizeIndividualCallImpl
fn oao_individual_call(inst0: i32, class0: i64, arg0: i32) {
    var inst = inst0;
    var k = class0;
    var arg = arg0;
    if occ_rv_contains(inst) { oao_used |= oao_bit(k); return; }
    if oao_is_noop_on_global(k) {
        var visited: i32[>..<] = [];
        if oao_is_inert(op(inst, 0), visited) {
            if vals[inst].ty != T_VOID { rauw(inst, op(inst, 0)); }
            inst_erase_from_parent(inst);
            oao_changed = true;
            return;
        }
    }
    if k == ARC_NOOP_CAST {
        oao_changed = true;
        arc_erase_instruction(inst);
        return;
    }
    if k == ARC_STORE_WEAK || k == ARC_LOAD_WEAK || k == ARC_LOAD_WEAK_RETAINED || k == ARC_INIT_WEAK || k == ARC_DESTROY_WEAK ||
       k == ARC_COPY_WEAK || k == ARC_MOVE_WEAK {
        let two = k == ARC_COPY_WEAK || k == ARC_MOVE_WEAK;
        if arc_is_null_or_undef(cb_arg(inst, 0)) || (two && arc_is_null_or_undef(cb_arg(inst, 1))) {
            oao_changed = true;
            let st = create_inst(OP_STORE, T_VOID, [c_true(), c_poison(ty_ptr(0))]);
            insts[inst_of(st)].align = 0;
            inst_insert_before(st, inst);
            rauw(inst, c_poison(vals[inst].ty));
            inst_erase_from_parent(inst);
            return;
        }
    }
    if k == ARC_RETAIN_RV {
        if oao_optimize_retain_rv(inst) { return; }
    } else if k == ARC_AUTORELEASE_RV {
        k = oao_optimize_autorelease_rv(inst, k);
    }
    if oao_is_autorelease(k) && vals[inst].first_use < 0 {
        let a = oao_single_use_identified(cb_arg(inst, 0));
        if a >= 0 {
            oao_changed = true;
            let args: i32[1] = [cb_arg(inst, 0)];
            let nc = oao_call(arc_entry_point(IID_objc_release), args[..], inst);
            inst_set_md(nc, oao_imprecise_kind, md_get(MK_TUPLE, -1, [], false));
            arc_erase_instruction(inst);
            inst = nc;
            k = ARC_RELEASE;
        }
    }
    if oao_is_always_tail(k) && !oao_is_no_tail(inst) { oao_changed = true; oao_set_tail(inst, true); }
    if oao_is_never_tail(k) { oao_changed = true; oao_set_tail(inst, false); }
    if oao_is_no_throw(k) { oao_changed = true; oao_set_nounwind(inst); }
    if !arc_is_noop_on_null(k) { oao_used |= oao_bit(k); return; }
    if arg < 0 { arg = arc_arg_rc_identity_root(inst); }
    if arc_is_null_or_undef(arg) {
        oao_changed = true;
        arc_erase_instruction(inst);
        return;
    }
    oao_used |= oao_bit(k);
    if k == ARC_RELEASE && inst_get_md(inst, oao_imprecise_kind) < 0 { return; }
    // phis with null incoming values: clone the call into the non-null predecessors
    var wl_i: i32[>..<] = [];
    var wl_a: i32[>..<] = [];
    wl_i.push(inst);
    wl_a.push(arg);
    while wl_i.len > 0 {
        let ci = wl_i.pop();
        let a = wl_a.pop();
        if !is_inst_op(a, OP_PHI) { continue; }
        var has_null = false;
        var critical = false;
        for j in nops(a) {
            let inc = arcu_rc_identity_root(op(a, j));
            if arc_is_null_or_undef(inc) { has_null = true; }
            else if block_nsucc(phi_block(a, j)) != 1 { critical = true; break; }
        }
        if critical || !has_null { continue; }
        var dep: i32 = -1;
        if k == ARC_RETAIN || k == ARC_RETAIN_BLOCK {
        } else if k == ARC_RELEASE {
            dep = arc_find_single_dependency(ARC_DEP_NEEDS_POSITIVE_RETAIN_COUNT, a, inst_parent(ci), ci);
        } else if k == ARC_AUTORELEASE {
            dep = arc_find_single_dependency(ARC_DEP_AUTORELEASE_POOL_BOUNDARY, a, inst_parent(ci), ci);
        } else if k == ARC_UNSAFE_CLAIM_RV || k == ARC_RETAIN_RV || k == ARC_AUTORELEASE_RV {
            continue;
        } else {
            fatal("internal: objc-arc: invalid dependence flavor");
        }
        if dep != a { continue; }
        oao_changed = true;
        let pty = vals[cb_arg(ci, 0)].ty;
        for j in nops(a) {
            let inc = arcu_rc_identity_root(op(a, j));
            if arc_is_null_or_undef(inc) { continue; }
            var o = op(a, j);
            let pos = block_last(phi_block(a, j));
            let clone = oao_clone_call(ci, oao_funclet_pad(phi_block(a, j)));
            if vals[o].ty != pty {
                let bc = create_inst(OP_BITCAST, pty, [o]);
                inst_insert_before(bc, pos);
                o = bc;
            }
            set_op(clone, 0, o);
            inst_insert_before(clone, pos);
            // the name was given before the insertion: it is uniquified against the original's
            if vals[ci].name >= 0 { var nm: u8[>..] = []; nm.append(val_name(ci)); set_name(clone, nm); }
            wl_i.push(clone);
            wl_a.push(inc);
        }
        arc_erase_instruction(ci);
    }
}

// CallInst::Create(CI, OpBundles) with CI's bundles (none is a funclet: those fail loudly above): the operands,
// tail kind, calling convention, flags, attributes and debug location; no other metadata; not inserted, unnamed
// here (the caller names it after inserting)
fn oao_clone_call(ci: i32, fpad: i32) -> i32 {
    var opsv: i32[>..<] = [];
    let na = cb_nargs(ci);
    for k in na { opsv.push(cb_arg(ci, k)); }
    var pairs: i32[>..<] = [];
    for k in cb_nbundles(ci) {
        if sbytes(cb_bundle_tag(ci, k)) == "funclet" { continue; }
        let b = cb_bundle_begin(ci, k);
        let n = cb_bundle_count(ci, k);
        for j in n { opsv.push(op(ci, b + j)); }
        pairs.push(cb_bundle_tag(ci, k));
        pairs.push(n as i32);
    }
    if fpad >= 0 { opsv.push(fpad); pairs.push(intern("funclet")); pairs.push(1); }
    opsv.push(cb_callee(ci));
    let nc = create_inst(OP_CALL, vals[ci].ty, opsv);
    let ni = inst_of(nc);
    let oi = inst_of(ci);
    insts[ni].ty2 = insts[oi].ty2;
    insts[ni].pred = insts[oi].pred;
    insts[ni].cc = insts[oi].cc;
    insts[ni].fmf = insts[oi].fmf;
    insts[ni].flags = insts[oi].flags;
    insts[ni].attrs = insts[oi].attrs;
    if pairs.len > 0 { cb_set_bundles(nc, na, pairs, 0); }
    let dl = inst_get_md(ci, 0);
    if dl >= 0 { inst_set_md(nc, 0, dl); }
    return nc;
}

// inst_iterator ++
fn oao_next_inst(i: i32) -> i32 { occ_next_inst(i) }
fn oao_first_inst(fv: i32) -> i32 {
    var b = func_first_block(fv);
    while b >= 0 { let i = block_first(b); if i >= 0 { return i; } b = block_next(b); }
    return -1;
}

// OptimizeIndividualCalls
fn oao_individual_calls(fv: i32) {
    oao_used = 0;
    var delayed: i32 = -1;
    var delayed_arg: i32 = -1;
    var it = oao_first_inst(fv);
    while it >= 0 {
        let inst = it;
        it = oao_next_inst(it);
        if iop(inst) == OP_CALL && arc_has_attached_call(inst) {
            if it < 0 { oao_np("an attached-call bundle on the last instruction"); }
            occ_insert_rv_call(it, inst);
            oao_changed = true;
        }
        let k = arc_basic_kind(inst);
        var arg: i32 = -1;
        if k == ARC_CALL_OR_USER || k == ARC_USER || k == ARC_NONE {
            // shouldDelayAutoreleaseRV
            var delay = true;
            if delayed >= 0 {
                if is_terminator(inst) { delay = false; }
                else if is_callbase(inst) { delay = call_iid(inst) != 0; }
            }
            if !delay && delayed >= 0 { oao_individual_call(delayed, ARC_AUTORELEASE_RV, delayed_arg); delayed = -1; delayed_arg = -1; }
            continue;
        }
        if k == ARC_AUTORELEASE_RV {
            if delayed >= 0 { oao_individual_call(delayed, ARC_AUTORELEASE_RV, delayed_arg); }
            delayed = inst;
            delayed_arg = -1;
            continue;
        }
        if k == ARC_RETAIN_RV || k == ARC_UNSAFE_CLAIM_RV {
            if delayed >= 0 {
                let done, a, da = oao_optimize_inlined_autorelease_rv(inst, k, delayed);
                arg = a;
                delayed_arg = da;
                if done { delayed = -1; delayed_arg = -1; continue; }
                oao_individual_call(delayed, ARC_AUTORELEASE_RV, delayed_arg);
                delayed = -1;
                delayed_arg = -1;
            }
        } else if delayed >= 0 {
            oao_individual_call(delayed, ARC_AUTORELEASE_RV, delayed_arg);
            delayed = -1;
            delayed_arg = -1;
        }
        oao_individual_call(inst, k, arg);
    }
    if delayed >= 0 { oao_individual_call(delayed, ARC_AUTORELEASE_RV, delayed_arg); }
}

// ---------------------------------------------------------------------------------------------
// OptimizeWeakCalls

fn oao_alias(a: i32, b: i32) -> i64 { aa_alias_simple(ml_before_or_after(a), ml_before_or_after(b)).k as i64 }

fn oao_weak_calls(fv: i32) {
    var it = oao_first_inst(fv);
    while it >= 0 {
        let inst = it;
        it = oao_next_inst(it);
        let k = arc_basic_kind(inst);
        if k != ARC_LOAD_WEAK && k != ARC_LOAD_WEAK_RETAINED { continue; }
        if k == ARC_LOAD_WEAK && vals[inst].first_use < 0 {
            inst_erase_from_parent(inst);
            oao_changed = true;
            continue;
        }
        var e = inst_prev(inst);
        while e >= 0 {
            let ek = arc_inst_kind(e);
            var stop = false;
            if ek == ARC_LOAD_WEAK || ek == ARC_LOAD_WEAK_RETAINED || ek == ARC_STORE_WEAK || ek == ARC_INIT_WEAK {
                let r = oao_alias(cb_arg(inst, 0), cb_arg(e, 0));
                if r == AR_MUST {
                    oao_changed = true;
                    if k == ARC_LOAD_WEAK_RETAINED {
                        let a: i32[1] = [e];
                        let ci = oao_call(arc_entry_point(IID_objc_retain), a[..], inst);
                        oao_set_tail(ci, true);
                    }
                    let repl = if ek == ARC_STORE_WEAK || ek == ARC_INIT_WEAK { cb_arg(e, 1) } else { e };
                    if it == inst { it = oao_next_inst(inst); }
                    rauw(inst, repl);
                    inst_erase_from_parent(inst);
                    stop = true;
                } else if r == AR_MAY || r == AR_PARTIAL {
                    stop = true;
                }
            } else if ek == ARC_MOVE_WEAK || ek == ARC_COPY_WEAK {
                stop = true;
            } else if ek == ARC_AUTORELEASEPOOL_PUSH || ek == ARC_NONE || ek == ARC_INTRINSIC_USER || ek == ARC_USER {
            } else {
                stop = true;
            }
            if stop { break; }
            e = inst_prev(e);
        }
    }
    // dead weak allocas
    it = oao_first_inst(fv);
    while it >= 0 {
        let inst = it;
        it = oao_next_inst(it);
        if arc_basic_kind(inst) != ARC_DESTROY_WEAK { continue; }
        let a = cb_arg(inst, 0);
        if !is_inst_op(a, OP_ALLOCA) { continue; }
        var ok = true;
        var u = vals[a].first_use;
        while u >= 0 {
            let uk = arc_basic_kind(uses[u].user);
            if uk != ARC_INIT_WEAK && uk != ARC_STORE_WEAK && uk != ARC_DESTROY_WEAK { ok = false; break; }
            u = uses[u].next;
        }
        if !ok { continue; }
        oao_changed = true;
        u = vals[a].first_use;
        while u >= 0 {
            let us = uses[u].user;
            u = uses[u].next;
            let uk = arc_basic_kind(us);
            if uk == ARC_INIT_WEAK || uk == ARC_STORE_WEAK { rauw(us, cb_arg(us, 1)); }
            if us == it { it = oao_next_inst(it); }
            inst_erase_from_parent(us);
        }
        if a == it { it = oao_next_inst(it); }
        inst_erase_from_parent(a);
    }
}

// ---------------------------------------------------------------------------------------------
// OptimizeSequences

// CheckForCFGHazards
fn oao_check_cfg_hazards(bb: i32, s: i32) {
    let m = obs_td[s];
    for idx in obm_n[m] {
        let at = obm_off[m] + idx;
        let seq = mk_ps[at].seq;
        if seq == S_NONE { continue; }
        let arg = mk_key[at];
        var some_same = false;
        var all_same = true;
        var not_all_but_safe = false;
        let t = block_terminator(bb);
        for si in term_nsucc(t) {
            let succ = term_succ(t, si);
            let ss = obs_find(succ);
            if ss < 0 { fatal("internal: objc-arc: a successor without a state"); }
            // getPtrBottomUpState: inserts a default state into the successor's map
            let sat = obm_get(obs_bu[ss], arg);
            let sseq = mk_ps[sat].seq;
            let at2 = obm_off[m] + idx;
            if sseq == S_NONE {
                var p = mk_ps[at2];
                ps_reset(p, S_NONE);
                mk_ps[at2] = p;
                continue;
            }
            let ssafe = mk_ps[sat].known_safe;
            let cur = mk_ps[at2].seq;
            if cur == S_USE {
                // CheckForUseCFGHazard
                if sseq == S_CAN_RELEASE {
                    var p = mk_ps[at2];
                    if !p.known_safe && !ssafe { ps_reset(p, S_NONE); mk_ps[at2] = p; }
                    else { p.hazard = true; mk_ps[at2] = p; continue; }
                } else if sseq == S_USE {
                    some_same = true;
                } else if sseq == S_STOP || sseq == S_MOVABLE_RELEASE {
                    if !mk_ps[at2].known_safe && !ssafe { all_same = false; } else { not_all_but_safe = true; }
                } else {
                    fatal("internal: objc-arc: bottom-up pointer in retain state");
                }
            } else if cur == S_CAN_RELEASE {
                // CheckForCanReleaseCFGHazard
                if sseq == S_CAN_RELEASE { some_same = true; }
                else if sseq == S_STOP || sseq == S_MOVABLE_RELEASE || sseq == S_USE {
                    if !mk_ps[at2].known_safe && !ssafe { all_same = false; } else { not_all_but_safe = true; }
                } else {
                    fatal("internal: objc-arc: bottom-up pointer in retain state");
                }
            }
        }
        let at3 = obm_off[m] + idx;
        var p = mk_ps[at3];
        if some_same && !all_same { ps_reset(p, S_NONE); }
        else if not_all_but_safe { p.hazard = true; }
        mk_ps[at3] = p;
    }
}

// VisitInstructionBottomUp
fn oao_visit_inst_bottom_up(i: i32, bb: i32, s: i32) -> bool {
    var nesting = false;
    let k = arc_inst_kind(i);
    var arg: i32 = -1;
    let m = obs_bu[s];
    if k == ARC_RELEASE {
        arg = arc_arg_rc_identity_root(i);
        let at = obm_get(m, arg);
        var p = mk_ps[at];
        nesting = bu_init(p, i) || nesting;
        mk_ps[at] = p;
    } else if k == ARC_RETAIN_BLOCK {
    } else if k == ARC_RETAIN || k == ARC_RETAIN_RV {
        arg = arc_arg_rc_identity_root(i);
        let at = obm_get(m, arg);
        var p = mk_ps[at];
        if bu_match_with_retain(p) {
            if k != ARC_RETAIN_RV { rt_set(i, p); }
            ps_reset(p, S_NONE);
        }
        mk_ps[at] = p;
    } else if k == ARC_AUTORELEASEPOOL_POP {
        obm_clear(m);
        return nesting;
    } else if k == ARC_AUTORELEASEPOOL_PUSH || k == ARC_NONE {
        return nesting;
    }
    for idx in obm_n[m] {
        let at = obm_off[m] + idx;
        let ptr = mk_key[at];
        if ptr == arg { continue; }
        var p = mk_ps[at];
        if !bu_handle_alter(p, i, ptr, k) { bu_handle_use(p, bb, i, ptr, k); }
        mk_ps[obm_off[m] + idx] = p;
    }
    return nesting;
}

// VisitBottomUp
fn oao_visit_bottom_up(bb: i32) -> bool {
    var nesting = false;
    let s = obs_of(bb);
    var e = obs_succ_head[s];
    if e >= 0 {
        let first = obs_find(be_bb[e]);
        obs_init_from_succ(s, first);
        e = be_next[e];
        while e >= 0 { obs_merge(s, obs_find(be_bb[e]), false); e = be_next[e]; }
    }
    var i = block_last(bb);
    while i >= 0 {
        let prev = inst_prev(i);
        if iop(i) != OP_INVOKE {
            if oao_visit_inst_bottom_up(i, bb, s) { nesting = true; }
            if obm_n[obs_bu[s]] > oao_max_ptr_states { oao_disable_pairing = true; return false; }
        }
        i = prev;
    }
    var pe = obs_pred_head[s];
    while pe >= 0 {
        let t = block_last(be_bb[pe]);
        if t >= 0 && iop(t) == OP_INVOKE { if oao_visit_inst_bottom_up(t, bb, s) { nesting = true; } }
        pe = be_next[pe];
    }
    return nesting;
}

// ReleaseInsertPtToRCIdentityRoots
var rip_roots = hm_new();   // insertion point -> first root entry
var rr_root: i32[>..<];
var rr_next: i32[>..<];

fn oao_collect_release_insert_pts() {
    hm_clear(rip_roots);
    rr_root.clear();
    rr_next.clear();
    for idx in rt_key.len {
        let r = rt_key[idx];
        if r < 0 { continue; }
        let root = arcu_rc_identity_root(op(r, 0));
        let rr = rt_rr[idx];
        for k in ss_size(rr.rip) {
            let ip = ss_at(rr.rip, k);
            var e = hm_get(rip_roots, ip as u64, -1) as i32;
            var have = false;
            var x = e;
            while x >= 0 { if rr_root[x] == root { have = true; } x = rr_next[x]; }
            if have { continue; }
            rr_root.push(root);
            rr_next.push(e);
            hm_put(rip_roots, ip as u64, (rr_root.len - 1) as i64);
        }
    }
}

// VisitInstructionTopDown
fn oao_visit_inst_top_down(i: i32, s: i32) -> bool {
    var nesting = false;
    let k = arc_inst_kind(i);
    var arg: i32 = -1;
    let m = obs_td[s];
    var x = hm_get(rip_roots, i as u64, -1) as i32;
    while x >= 0 {
        let at = obm_get(m, rr_root[x]);
        if mk_ps[at].seq == S_RETAIN { mk_ps[at].hazard = true; }
        x = rr_next[x];
    }
    if k == ARC_RETAIN_BLOCK {
    } else if k == ARC_RETAIN || k == ARC_RETAIN_RV {
        arg = arc_arg_rc_identity_root(i);
        let at = obm_get(m, arg);
        var p = mk_ps[at];
        nesting = td_init(p, k, i) || nesting;
        mk_ps[at] = p;
    } else if k == ARC_RELEASE {
        arg = arc_arg_rc_identity_root(i);
        let at = obm_get(m, arg);
        var p = mk_ps[at];
        if td_match_with_release(p, i) {
            rl_set(i, p);
            ps_reset(p, S_NONE);
        }
        mk_ps[at] = p;
    } else if k == ARC_AUTORELEASEPOOL_POP {
        obm_clear(m);
        return false;
    } else if k == ARC_AUTORELEASEPOOL_PUSH || k == ARC_NONE {
        return false;
    }
    for idx in obm_n[m] {
        let at = obm_off[m] + idx;
        let ptr = mk_key[at];
        if ptr == arg { continue; }
        var p = mk_ps[at];
        if !td_handle_alter(p, i, ptr, k) { td_handle_use(p, i, ptr, k); }
        mk_ps[obm_off[m] + idx] = p;
    }
    return nesting;
}

// VisitTopDown
fn oao_visit_top_down(bb: i32) -> bool {
    var nesting = false;
    let s = obs_of(bb);
    var e = obs_pred_head[s];
    if e >= 0 {
        obs_init_from_pred(s, obs_find(be_bb[e]));
        e = be_next[e];
        while e >= 0 { obs_merge(s, obs_find(be_bb[e]), true); e = be_next[e]; }
    }
    if pred_count(bb) != obs_npreds(s) {
        let m = obs_td[s];
        for idx in obm_n[m] { mk_ps[obm_off[m] + idx].hazard = true; }
    }
    var i = block_first(bb);
    while i >= 0 {
        if oao_visit_inst_top_down(i, s) { nesting = true; }
        if obm_n[obs_td[s]] > oao_max_ptr_states { oao_disable_pairing = true; return false; }
        i = inst_next(i);
    }
    oao_check_cfg_hazards(bb, s);
    return nesting;
}

// ComputePostOrders
fn oao_compute_post_orders(fv: i32, post: i32[>..<]&, rpost: i32[>..<]&) {
    let entry = func_entry(fv);
    let es = obs_of(entry);
    obs_td_count[es] = 1;
    var visited: i32[>..<] = [];
    var onstack: i32[>..<] = [];
    var st_bb: i32[>..<] = [];
    var st_k: i64[>..<] = [];
    st_bb.push(entry);
    st_k.push(0);
    visited.push(entry);
    onstack.push(entry);
    while st_bb.len > 0 {
        let cur = st_bb[st_bb.len - 1];
        let t = block_terminator(cur);
        let ns = if t < 0 { 0 } else { term_nsucc(t) };
        var pushed = false;
        while st_k[st_k.len - 1] < ns {
            let succ = term_succ(t, st_k[st_k.len - 1]);
            st_k[st_k.len - 1] += 1;
            if position(visited, succ) < 0 {
                visited.push(succ);
                obs_add_succ(obs_of(cur), succ);
                obs_add_pred(obs_of(succ), cur);
                onstack.push(succ);
                st_bb.push(succ);
                st_k.push(0);
                pushed = true;
                break;
            }
            if position(onstack, succ) < 0 {
                obs_add_succ(obs_of(cur), succ);
                obs_add_pred(obs_of(succ), cur);
            }
        }
        if pushed { continue; }
        let p = position(onstack, cur);
        if p >= 0 { onstack[p] = onstack[onstack.len - 1]; onstack.pop(); }
        post.push(cur);
        st_bb.pop();
        st_k.pop();
    }
    visited.clear();
    var b = func_first_block(fv);
    while b >= 0 {
        let s = obs_of(b);
        if obs_succ_head[s] >= 0 { b = block_next(b); continue; }
        obs_bu_count[s] = 1;
        var ps_bb: i32[>..<] = [];
        var ps_e: i32[>..<] = [];
        ps_bb.push(b);
        ps_e.push(obs_pred_head[s]);
        visited.push(b);
        while ps_bb.len > 0 {
            var pushed = false;
            while ps_e[ps_e.len - 1] >= 0 {
                let e = ps_e[ps_e.len - 1];
                ps_e[ps_e.len - 1] = be_next[e];
                let pb = be_bb[e];
                if position(visited, pb) < 0 {
                    visited.push(pb);
                    ps_bb.push(pb);
                    ps_e.push(obs_pred_head[obs_of(pb)]);
                    pushed = true;
                    break;
                }
            }
            if pushed { continue; }
            rpost.push(ps_bb.pop());
            ps_e.pop();
        }
        b = block_next(b);
    }
}

// Visit
fn oao_visit(fv: i32) -> bool {
    var post: i32[>..<] = [];
    var rpost: i32[>..<] = [];
    oao_compute_post_orders(fv, post, rpost);
    var bu_nesting = false;
    var k = rpost.len - 1;
    while k >= 0 {
        if oao_visit_bottom_up(rpost[k]) { bu_nesting = true; }
        if oao_disable_pairing { return false; }
        k--;
    }
    oao_collect_release_insert_pts();
    var td_nesting = false;
    k = post.len - 1;
    while k >= 0 {
        if oao_visit_top_down(post[k]) { td_nesting = true; }
        if oao_disable_pairing { return false; }
        k--;
    }
    return td_nesting && bu_nesting;
}

// MoveCalls
fn oao_move_calls(arg: i32, rtm: PS, rlm: PS, dead: i32[>..<]&) {
    for k in ss_size(rlm.rip) {
        let ip = ss_at(rlm.rip, k);
        let c = oao_call_funclet(arc_entry_point(IID_objc_retain), arg, ip);
        oao_set_nounwind(c);
        oao_set_tail(c, true);
    }
    for k in ss_size(rtm.rip) {
        let ip = ss_at(rtm.rip, k);
        let c = oao_call_funclet(arc_entry_point(IID_objc_release), arg, ip);
        if rlm.rel_md >= 0 { inst_set_md(c, oao_imprecise_kind, rlm.rel_md); }
        oao_set_nounwind(c);
        if rlm.tail_rel { oao_set_tail(c, true); }
    }
    for k in ss_size(rtm.calls) {
        let r = ss_at(rtm.calls, k);
        rt_blot(r);
        dead.push(r);
    }
    for k in ss_size(rlm.calls) {
        let r = ss_at(rlm.calls, k);
        hm_del(rl_map, r as u64);
        dead.push(r);
    }
}

// PairUpRetainsAndReleases: (move calls, RetainsToMove, ReleasesToMove, AnyPairsCompletelyEliminated)
fn oao_pair_up(retain: i32, known_safe: bool) -> bool, PS, PS, bool {
    var rtm = ps_new();
    var rlm = ps_new();
    var safe_td = true;
    var safe_bu = true;
    var hazard = false;
    var old_delta: u32 = 0;
    var new_delta: u32 = 0;
    var old_count: u32 = 0;
    var new_count: u32 = 0;
    var first_release = true;
    var new_retains: i32[>..<] = [];
    new_retains.push(retain);
    loop {
        var new_releases: i32[>..<] = [];
        for nr in new_retains {
            let ri = rt_find(nr);
            if ri < 0 { fatal("internal: objc-arc: a retain without RRInfo"); }
            let rr = rt_rr[ri];
            safe_td = safe_td && rr.known_safe;
            hazard = hazard || rr.hazard;
            for c in ss_size(rr.calls) {
                let rel = ss_at(rr.calls, c);
                let ji = rl_find(rel);
                if ji < 0 { return false, rtm, rlm, false; }
                let rel_rr = rl_rr[ji];
                if !ss_has(rel_rr.calls, nr) { return false, rtm, rlm, false; }
                let s2, ins = ss_insert(rlm.calls, rel);
                rlm.calls = s2;
                if !ins { continue; }
                let ovf, pc = obs_all_path_count(obs_of(inst_parent(rel)));
                if ovf { return false, rtm, rlm, false; }
                old_delta = old_delta - pc;
                if first_release {
                    rlm.rel_md = rel_rr.rel_md;
                    rlm.tail_rel = rel_rr.tail_rel;
                    first_release = false;
                } else {
                    if rlm.rel_md != rel_rr.rel_md { rlm.rel_md = -1; }
                    if rlm.tail_rel != rel_rr.tail_rel { rlm.tail_rel = false; }
                }
                if !known_safe {
                    for q in ss_size(rel_rr.rip) {
                        let rip = ss_at(rel_rr.rip, q);
                        let s3, ins3 = ss_insert(rlm.rip, rip);
                        rlm.rip = s3;
                        if ins3 {
                            let ovf2, pc2 = obs_all_path_count(obs_of(inst_parent(rip)));
                            if ovf2 { return false, rtm, rlm, false; }
                            new_delta = new_delta - pc2;
                        }
                    }
                }
                new_releases.push(rel);
            }
        }
        new_retains.clear();
        if new_releases.len == 0 { break; }
        for nl in new_releases {
            let li = rl_find(nl);
            if li < 0 { fatal("internal: objc-arc: a release without RRInfo"); }
            let lr = rl_rr[li];
            safe_bu = safe_bu && lr.known_safe;
            hazard = hazard || lr.hazard;
            for c in ss_size(lr.calls) {
                let ret = ss_at(lr.calls, c);
                let ji = rt_find(ret);
                if ji < 0 { return false, rtm, rlm, false; }
                let ret_rr = rt_rr[ji];
                if !ss_has(ret_rr.calls, nl) { return false, rtm, rlm, false; }
                let s2, ins = ss_insert(rtm.calls, ret);
                rtm.calls = s2;
                if !ins { continue; }
                let ovf, pc = obs_all_path_count(obs_of(inst_parent(ret)));
                if ovf { return false, rtm, rlm, false; }
                old_delta = old_delta + pc;
                old_count = old_count + pc;
                if !known_safe {
                    for q in ss_size(ret_rr.rip) {
                        let rip = ss_at(ret_rr.rip, q);
                        let s3, ins3 = ss_insert(rtm.rip, rip);
                        rtm.rip = s3;
                        if ins3 {
                            let ovf2, pc2 = obs_all_path_count(obs_of(inst_parent(rip)));
                            if ovf2 { return false, rtm, rlm, false; }
                            new_delta = new_delta + pc2;
                            new_count = new_count + pc2;
                        }
                    }
                }
                new_retains.push(ret);
            }
        }
        if new_retains.len == 0 { break; }
    }
    if safe_td && safe_bu {
        rtm.rip = 0;
        rlm.rip = 0;
        new_count = 0;
    } else {
        if new_delta != 0 { return false, rtm, rlm, false; }
        let motion = ss_size(rtm.rip) > 0 || ss_size(rlm.rip) > 0;
        if hazard && motion { return false, rtm, rlm, false; }
    }
    if old_delta != 0 { return false, rtm, rlm, false; }
    oao_changed = true;
    if old_count == 0 { fatal("internal: objc-arc: unreachable code?"); }
    return true, rtm, rlm, new_count == 0;
}

// PerformCodePlacement
fn oao_perform_code_placement() -> bool {
    var any = false;
    var dead: i32[>..<] = [];
    var idx: i64 = 0;
    while idx < rt_key.len {
        let r = rt_key[idx];
        idx++;
        if r < 0 { continue; }
        let arg = arc_arg_rc_identity_root(r);
        var known_safe = is_constant(arg) || is_inst_op(arg, OP_ALLOCA);
        if is_inst_op(arg, OP_LOAD) {
            let g = arcu_rc_identity_root(op(arg, 0));
            if vals[g].kind == VK_GVAR && globs[glob_of(g)].is_const != 0 { known_safe = true; }
        }
        let ok, rtm, rlm, any_elim = oao_pair_up(r, known_safe);
        if ok {
            any = any_elim;
            oao_move_calls(arg, rtm, rlm, dead);
        }
    }
    while dead.len > 0 { arc_erase_instruction(dead.pop()); }
    return any;
}

fn oao_seq_reset() {
    ss_reset();
    obm_off.clear(); obm_n.clear(); mk_key.clear(); mk_ps.clear();
    obs_td.clear(); obs_bu.clear(); obs_td_count.clear(); obs_bu_count.clear();
    obs_pred_head.clear(); obs_pred_tail.clear(); obs_succ_head.clear(); obs_succ_tail.clear();
    be_bb.clear(); be_next.clear();
    hm_clear(obs_map);
    rt_key.clear(); rt_rr.clear(); hm_clear(rt_map);
    rl_rr.clear(); hm_clear(rl_map);
}

// OptimizeSequences
fn oao_optimize_sequences(fv: i32) -> bool {
    oao_seq_reset();
    let nesting = oao_visit(fv);
    if oao_disable_pairing { return false; }
    let any = oao_perform_code_placement();
    return any && nesting;
}

// ---------------------------------------------------------------------------------------------
// OptimizeReturns

fn oao_optimize_returns(fv: i32) {
    if types[ty_fn_ret(globs[glob_of(fv)].vty)].kind != TK_PTR { return; }
    var bb = func_first_block(fv);
    while bb >= 0 {
        let next_bb = block_next(bb);
        let ret = block_last(bb);
        if ret < 0 || iop(ret) != OP_RET { bb = next_bb; continue; }
        let arg = arcu_rc_identity_root(op(ret, 0));
        // FindPredecessorAutoreleaseWithSafePath
        let ar = arc_find_single_dependency(ARC_DEP_NEEDS_POSITIVE_RETAIN_COUNT, arg, bb, ret);
        if ar < 0 || !is_inst_op(ar, OP_CALL) || !oao_is_autorelease(arc_basic_kind(ar)) || arc_arg_rc_identity_root(ar) != arg {
            bb = next_bb; continue;
        }
        // FindPredecessorRetainWithSafePath
        let rt = arc_find_single_dependency(ARC_DEP_CAN_CHANGE_RETAIN_COUNT, arg, inst_parent(ar), ar);
        if rt < 0 || !is_inst_op(rt, OP_CALL) || !arc_is_retain(arc_basic_kind(rt)) || arc_arg_rc_identity_root(rt) != arg {
            bb = next_bb; continue;
        }
        // HasSafePathToPredecessorCall
        let c = arc_find_single_dependency(ARC_DEP_CAN_CHANGE_RETAIN_COUNT, arg, inst_parent(rt), rt);
        var call: i32 = -1;
        if c >= 0 && is_inst_op(c, OP_CALL) && arg == c {
            let ck = arc_basic_kind(c);
            if ck == ARC_CALL_OR_USER || ck == ARC_CALL { call = c; }
        }
        if call < 0 || (!oao_is_tail_call(call) && arc_basic_kind(rt) == ARC_RETAIN_RV && arc_basic_kind(ar) == ARC_AUTORELEASE_RV) {
            bb = next_bb; continue;
        }
        oao_changed = true;
        oao_rv_erase_inst(rt);
        arc_erase_instruction(ar);
        bb = next_bb;
    }
}

// BundledRetainClaimRVs::eraseInst(CI)
fn oao_rv_erase_inst(ci: i32) {
    let p = position(occ_rv_calls, ci);
    if p >= 0 {
        let ann = occ_rv_annotated[p];
        // the llvm.objc.clang.arc.noop.use user
        var u = vals[ann].first_use;
        while u >= 0 {
            let us = uses[u].user;
            if is_inst_op(us, OP_CALL) && call_iid(us) == IID_objc_clang_arc_noop_use { inst_erase_from_parent(us); break; }
            u = uses[u].next;
        }
        let nc = oao_remove_attached_bundle(ann);
        rauw(ann, nc);
        inst_erase_from_parent(ann);
        occ_rv_calls[p] = occ_rv_calls[occ_rv_calls.len - 1];
        occ_rv_annotated[p] = occ_rv_annotated[occ_rv_annotated.len - 1];
        occ_rv_calls.pop();
        occ_rv_annotated.pop();
    }
    arc_erase_instruction(ci);
}

// CallBase::removeOperandBundle(CB, OB_clang_arc_attachedcall, CB->getIterator()) + copyMetadata: the new call
// is inserted while the old one still has its name, so the name is uniquified
fn oao_remove_attached_bundle(ci: i32) -> i32 {
    if iop(ci) != OP_CALL { oao_np("removing the attached-call bundle of an invoke"); }
    let idx = arc_attached_call_bundle(ci);
    let na = cb_nargs(ci);
    var opsv: i32[>..<] = [];
    for k in na { opsv.push(cb_arg(ci, k)); }
    var pairs: i32[>..<] = [];
    for k in cb_nbundles(ci) {
        if k == idx { continue; }
        let b = cb_bundle_begin(ci, k);
        let n = cb_bundle_count(ci, k);
        for j in n { opsv.push(op(ci, b + j)); }
        pairs.push(cb_bundle_tag(ci, k));
        pairs.push(n as i32);
    }
    opsv.push(cb_callee(ci));
    let nc = create_inst(OP_CALL, vals[ci].ty, opsv);
    let ni = inst_of(nc);
    let oi = inst_of(ci);
    insts[ni].ty2 = insts[oi].ty2;
    insts[ni].pred = insts[oi].pred;
    insts[ni].cc = insts[oi].cc;
    insts[ni].fmf = insts[oi].fmf;
    insts[ni].flags = insts[oi].flags;
    insts[ni].attrs = insts[oi].attrs;
    cb_set_bundles(nc, na, pairs, 0);
    inst_insert_before(nc, ci);
    if vals[ci].name >= 0 { var nm: u8[>..] = []; nm.append(val_name(ci)); set_name(nc, nm); }
    inst_copy_all_md(nc, ci);
    return nc;
}
fn inst_copy_all_md(to: i32, from: i32) {
    let fi = inst_of(from);
    var kinds: i32[>..<] = [];
    var nodes: i32[>..<] = [];
    for k in insts[fi].nmd as i64 { kinds.push(md_att[insts[fi].md + 2 * k]); nodes.push(md_att[insts[fi].md + 2 * k + 1]); }
    for k in kinds.len { inst_set_md(to, kinds[k], nodes[k]); }
}

// ---------------------------------------------------------------------------------------------
// OptimizeAutoreleasePools

// MayAutorelease(CB, Depth)
recursive fn oao_may_autorelease(cb: i32, depth0: i64) -> bool {
    if arc_call_only_reads(cb) { return false; }
    if depth0 > 5 { return true; }
    let f = called_function(cb);
    if f < 0 { return true; }
    if !fn_has_exact_definition(f) { return true; }
    var bb = func_first_block(f);
    while bb >= 0 {
        // PoolStack: depth entries, bit d set when entry d saw an autorelease
        var depth: i64 = 0;
        var bits: u64 = 0;
        var i = block_first(bb);
        while i >= 0 {
            let k = arc_basic_kind(i);
            var hit = false;
            if k == ARC_AUTORELEASEPOOL_PUSH {
                if depth >= 63 { oao_np("autorelease pools nested 64 deep"); }
                bits &= ~((1 as u64) << (depth as u64));
                depth++;
            } else if k == ARC_AUTORELEASEPOOL_POP {
                if depth > 0 { depth--; }
            } else if k == ARC_AUTORELEASE || k == ARC_AUTORELEASE_RV || k == ARC_FUSED_RETAIN_AUTORELEASE ||
                      k == ARC_FUSED_RETAIN_AUTORELEASE_RV || k == ARC_LOAD_WEAK {
                hit = true;
            } else if k == ARC_CALL_OR_USER || k == ARC_CALL {
                hit = oao_may_autorelease(i, depth0 + 1);
            }
            if hit {
                if depth == 0 { return true; }
                bits |= (1 as u64) << ((depth - 1) as u64);
            }
            i = inst_next(i);
        }
        if depth > 0 && (bits & (((1 as u64) << (depth as u64)) - 1)) != 0 { return true; }
        bb = block_next(bb);
    }
    return false;
}
// GlobalValue::hasExactDefinition: a definition that is not mayBeDerefined-overridable
fn fn_has_exact_definition(f: i32) -> bool {
    if func_is_decl(f) { return false; }
    let l = globs[glob_of(f)].linkage as i64;
    return !(l == LK_LINKONCE_ANY || l == LK_LINKONCE_ODR || l == LK_WEAK_ANY || l == LK_WEAK_ODR ||
             l == LK_AVAILABLE_EXTERNALLY || l == LK_EXTERN_WEAK || l == LK_COMMON);
}

fn oao_optimize_autorelease_pools(fv: i32) {
    var bb = func_first_block(fv);
    while bb >= 0 {
        var pool_push: i32[>..<] = [];
        var pool_had: bool[>..<] = [];
        var i = block_first(bb);
        while i >= 0 {
            let next = inst_next(i);
            let k = arc_basic_kind(i);
            if k == ARC_AUTORELEASEPOOL_PUSH {
                pool_push.push(i);
                pool_had.push(false);
            } else if k == ARC_AUTORELEASEPOOL_POP {
                if pool_push.len > 0 {
                    let push = pool_push[pool_push.len - 1];
                    let had = pool_had[pool_had.len - 1];
                    if strip_ptr_casts(cb_arg(i, 0)) != push {
                        pool_push.clear();
                        pool_had.clear();
                    } else {
                        pool_push.pop();
                        pool_had.pop();
                        if !had {
                            if rm_enabled(RK_PASSED, "objc-arc-opts") { oao_np("the AutoreleasePoolElimination remark"); }
                            rauw(push, c_poison(vals[push].ty));
                            var nx = next;
                            if nx == push { nx = inst_next(push); }
                            inst_erase_from_parent(push);
                            inst_erase_from_parent(i);
                            oao_changed = true;
                            i = nx;
                            continue;
                        }
                    }
                }
            } else if k == ARC_CALL_OR_USER || k == ARC_CALL || k == ARC_AUTORELEASE || k == ARC_AUTORELEASE_RV ||
                      k == ARC_FUSED_RETAIN_AUTORELEASE || k == ARC_FUSED_RETAIN_AUTORELEASE_RV || k == ARC_LOAD_WEAK {
                var counts = true;
                if k == ARC_CALL_OR_USER || k == ARC_CALL { counts = oao_may_autorelease(i, 0); }
                if counts && pool_had.len > 0 { pool_had[pool_had.len - 1] = true; }
            }
            i = next;
        }
        bb = block_next(bb);
    }
}

// ---------------------------------------------------------------------------------------------
// ObjCARCOptPass::run

fn objcarc_opts_run(fv: i32) -> u32 {
    if func_is_decl(fv) { return PA_ALL; }
    oao_fn = fv;
    oao_changed = false;
    oao_disable_pairing = false;
    oao_max_ptr_states = flag_int("arc-opt-max-ptr-states", 4095);
    oao_imprecise_kind = md_kind_id("clang.imprecise_release");
    // init: BlockEHColors for scoped EH personalities
    oao_has_colors = false;
    if lsi_scoped_personality(fv) {
        // BlockEHColors = colorEHFunclets(F)
        lsi_col_epoch++;
        lsi_col_pool.clear();
        lsi_color_eh_funclets(fv);
        oao_has_colors = true;
    }
    occ_rv_calls.clear();
    occ_rv_annotated.clear();
    occ_changed = false;
    occ_cfg_changed = false;
    occ_insert_after_invokes(fv);
    if occ_changed { oao_changed = true; }
    let cfg_changed = occ_cfg_changed;
    aa_begin(fv);
    arc_pa_reset();
    oao_individual_calls(fv);
    let weak = oao_bit(ARC_LOAD_WEAK) | oao_bit(ARC_LOAD_WEAK_RETAINED) | oao_bit(ARC_STORE_WEAK) | oao_bit(ARC_INIT_WEAK) |
               oao_bit(ARC_COPY_WEAK) | oao_bit(ARC_MOVE_WEAK) | oao_bit(ARC_DESTROY_WEAK);
    if (oao_used & weak) != 0 { oao_weak_calls(fv); }
    if (oao_used & (oao_bit(ARC_RETAIN) | oao_bit(ARC_RETAIN_RV) | oao_bit(ARC_RETAIN_BLOCK))) != 0 &&
       (oao_used & oao_bit(ARC_RELEASE)) != 0 {
        while oao_optimize_sequences(fv) { }
    }
    if (oao_used & (oao_bit(ARC_AUTORELEASE) | oao_bit(ARC_AUTORELEASE_RV))) != 0 { oao_optimize_returns(fv); }
    if (oao_used & (oao_bit(ARC_AUTORELEASEPOOL_PUSH) | oao_bit(ARC_AUTORELEASEPOOL_POP))) != 0 { oao_optimize_autorelease_pools(fv); }
    // ~BundledRetainClaimRVs (ContractPass = false): the inserted RV calls go again
    for c in occ_rv_calls { arc_erase_instruction(c); }
    occ_rv_calls.clear();
    occ_rv_annotated.clear();
    if !oao_changed { return PA_ALL; }
    return if cfg_changed { PA_NONE } else { PA_CFG };
}

// ---------------------------------------------------------------------------------------------
// PAEvalPass (ProvenanceAnalysisEvaluator.cpp)

fn pae_insert_if_named(values: i32[>..<]&, v: i32) {
    if v < 0 || vals[v].name < 0 || val_name(v).len == 0 { return; }
    if types[vals[v].ty].kind != TK_PTR { return; }
    if position(values, v) < 0 { values.push(v); }
}
// getName: without a leading \1
fn pae_name(v: i32) -> const u8[:] {
    let n = val_name(v);
    if n.len > 0 && n[0] == 1 { return n[1..]; }
    return n;
}
// StringRef::compare
fn pae_cmp(a: const u8[:], b: const u8[:]) -> i64 {
    var k: i64 = 0;
    while k < a.len && k < b.len {
        if a[k] != b[k] { return if a[k] < b[k] { -1 } else { 1 }; }
        k++;
    }
    if a.len == b.len { return 0; }
    return if a.len < b.len { -1 } else { 1 };
}
fn pa_eval_run(fv: i32) {
    var values: i32[>..<] = [];
    for k in func_nargs(fv) { pae_insert_if_named(values, func_arg(fv, k)); }
    var bb = func_first_block(fv);
    while bb >= 0 {
        var i = block_first(bb);
        while i >= 0 {
            pae_insert_if_named(values, i);
            for k in nops(i) { pae_insert_if_named(values, op(i, k)); }
            if iop(i) == OP_PHI { }
            i = inst_next(i);
        }
        bb = block_next(bb);
    }
    aa_begin(fv);
    arc_pa_reset();
    for v1 in values {
        for v2 in values {
            if pae_cmp(pae_name(v1), pae_name(v2)) >= 0 { continue; }
            errs(pae_name(v1));
            errs(" and ");
            errs(pae_name(v2));
            if arc_pa_related(v1, v2) { errs(" are related.\n"); } else { errs(" are not related.\n"); }
        }
    }
}
