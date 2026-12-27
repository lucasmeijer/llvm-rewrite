// AAPointerInfo (AA::PointerInfo::State, AAPointerInfoImpl, AAPointerInfoFloating, AAPointerInfoArgument,
// AAPointerInfoCallSiteArgument, AAPointerInfoCallSiteReturned, AAPointerInfoReturned): a port of their parts of
// llvm/lib/Transforms/IPO/AttributorAttributes.cpp, with AA::RangeTy, AAPointerInfo::OffsetInfo / RangeList / Access
// from llvm/include/llvm/Transforms/IPO/Attributor.h and GEPOperator::collectOffset from llvm/lib/IR/Operator.cpp.
//
// The offset bins are a DenseMap<RangeTy, SmallSet<unsigned, 4>> that LLVM iterates: the bins reproduce its bucket
// order (llvm/ADT/DenseMap.h: linear probing, densemap::detail::mix hashes, 64 initial buckets, growth at 3/4 load
// by rehashing in bucket order; bins are never erased).
//
// Data: an access is a row of `pias` (its ranges a vector of (offset, size) pairs); a PointerInfo AA's state is a
// row of `pies` (aas[i].x). SmallSets and OffsetInfos are vectors plus a "big" flag in `pi_big` (sorted once they
// outgrew 4 elements). The OffsetInfoMap of a floating update is a map value -> OffsetInfo vector.
import std;
import ir;
import irutil;
import calls;
import instinfo;
import gen_attrs;
import gen_iids;
import apint;
import pm;
import vt;
import datalayout;
import constfold;
import local;
import memorybuiltins;
import domtree;
import attributor;
import openmp_ed;
import openmp_ki;
import attributor_query;
import attributor_aas;
import attributor_fn;
import attributor_pv;
import attributor_pcv;
import attributor_reach;
import attributor_misc;
import attributor_memory;

let PI_UNASSIGNED: i64 = -2147483648;
let PI_UNKNOWN: i64 = 2147483647;

let PAK_MUST: u8 = 1;
let PAK_MAY: u8 = 2;
let PAK_R: u8 = 4;
let PAK_W: u8 = 8;
let PAK_RW: u8 = 12;
let PAK_ASSUMPTION: u8 = 17;

struct PR { offset: i64, size: i64 }
fn pr_unknown() -> PR { PR { offset: PI_UNKNOWN, size: PI_UNKNOWN } }
fn pr_unassigned() -> PR { PR { offset: PI_UNASSIGNED, size: PI_UNASSIGNED } }
fn pr_offset_or_size_unknown(r: PR) -> bool { r.offset == PI_UNKNOWN || r.size == PI_UNKNOWN }
fn pr_offset_and_size_unknown(r: PR) -> bool { r.offset == PI_UNKNOWN && r.size == PI_UNKNOWN }
fn pr_is_unassigned(r: PR) -> bool { r.offset == PI_UNASSIGNED }
fn pr_eq(a: PR, b: PR) -> bool { a.offset == b.offset && a.size == b.size }
fn pr_may_overlap(a: PR, r: PR) -> bool {
    if pr_offset_or_size_unknown(a) || pr_offset_or_size_unknown(r) { return true; }
    return r.offset + r.size > a.offset && r.offset < a.offset + a.size;
}
// RangeTy::operator&=
fn pr_and(a0: PR, r: PR) -> PR {
    var a = a0;
    if pr_is_unassigned(r) { return a; }
    if pr_is_unassigned(a) { return r; }
    if a.offset == PI_UNKNOWN || r.offset == PI_UNKNOWN { a.offset = PI_UNKNOWN; }
    if a.size == PI_UNKNOWN || r.size == PI_UNKNOWN { a.size = PI_UNKNOWN; }
    if pr_offset_and_size_unknown(a) { return a; }
    if a.offset == PI_UNKNOWN { a.size = max(a.size, r.size); }
    else if a.size == PI_UNKNOWN { a.offset = min(a.offset, r.offset); }
    else {
        let o = min(a.offset, r.offset);
        a.size = max(a.offset + a.size, r.offset + r.size) - o;
        a.offset = o;
    }
    return a;
}
fn pr_less(l: PR, r: PR) -> bool {
    if l.offset < r.offset { return true; }
    if l.offset == r.offset { return l.size < r.size; }
    return false;
}

// RangeList: a vector of (offset, size) pairs, sorted
fn rl_n(h: i32) -> i64 { av_len(h) / 2 }
fn rl_at(h: i32, k: i64) -> PR { PR { offset: av_get(h, 2 * k), size: av_get(h, 2 * k + 1) } }
fn rl_set_at(h: i32, k: i64, r: PR) { av_set(h, 2 * k, r.offset); av_set(h, 2 * k + 1, r.size); }
fn rl_push(h: i32, r: PR) { av_push(h, r.offset); av_push(h, r.size); }
fn rl_is_unknown(h: i32) -> bool { if rl_n(h) == 0 { return false; } return pr_offset_or_size_unknown(rl_at(h, 0)); }
fn rl_set_unknown(h: i32) { av_clear(h); rl_push(h, pr_unknown()); }
fn rl_eq(a: i32, b: i32) -> bool {
    if rl_n(a) != rl_n(b) { return false; }
    for k in rl_n(a) { if !pr_eq(rl_at(a, k), rl_at(b, k)) { return false; } }
    return true;
}
fn rl_insert_at(h: i32, pos: i64, r: PR) {
    let n = rl_n(h);
    rl_push(h, r);
    var k = n;
    while k > pos { rl_set_at(h, k, rl_at(h, k - 1)); k -= 1; }
    rl_set_at(h, pos, r);
}
// RangeList::insert(Pos, R): (position, changed)
fn rl_insert(h: i32, pos: i64, r: PR) -> i64, bool {
    if rl_is_unknown(h) { return 0, false; }
    if pr_offset_or_size_unknown(r) { rl_set_unknown(h); return 0, true; }
    var lb = pos;
    while lb < rl_n(h) && pr_less(rl_at(h, lb), r) { lb += 1; }
    if lb == rl_n(h) || rl_at(h, lb).offset != r.offset {
        rl_insert_at(h, lb, r);
        return lb, true;
    }
    let changed = !pr_eq(rl_at(h, lb), r);
    rl_set_at(h, lb, pr_and(rl_at(h, lb), r));
    if pr_offset_or_size_unknown(rl_at(h, lb)) { rl_set_unknown(h); return 0, true; }
    return lb, changed;
}
// RangeList::merge
fn rl_merge(h: i32, rhs: i32) -> bool {
    if rl_is_unknown(h) { return false; }
    if rl_is_unknown(rhs) { rl_set_unknown(h); return true; }
    if rl_n(h) == 0 { for k in av_len(rhs) { av_push(h, av_get(rhs, k)); } return true; }
    var changed = false;
    var lpos: i64 = 0;
    for k in rl_n(rhs) {
        let p, c = rl_insert(h, lpos, rl_at(rhs, k));
        if rl_is_unknown(h) { return true; }
        lpos = p;
        if c { changed = true; }
    }
    return changed;
}
// std::set_difference with RangeTy::LessThan
fn rl_set_difference(a: i32, b: i32, d: i32) {
    var i: i64 = 0;
    var j: i64 = 0;
    while i < rl_n(a) {
        if j >= rl_n(b) { rl_push(d, rl_at(a, i)); i += 1; continue; }
        if pr_less(rl_at(a, i), rl_at(b, j)) { rl_push(d, rl_at(a, i)); i += 1; }
        else if pr_less(rl_at(b, j), rl_at(a, i)) { j += 1; }
        else { i += 1; j += 1; }
    }
}

// SmallSet<T, 4>: insertion order while small, sorted once it has outgrown the inline vector
var pi_big: u32 = 0;
fn pss_new() -> i32 { av_new() }
fn pss_contains(h: i32, v: i64) -> bool { av_has(h, v) }
fn pss_insert(h: i32, v: i64) -> bool {
    if pss_contains(h, v) { return false; }
    if !pss_is_big(h) && av_len(h) < 4 { av_push(h, v); return true; }
    ah_set(pi_big, h as u64, 1);
    av_push(h, v);
    // insertion sort
    var k = av_len(h) - 1;
    while k > 0 && av_get(h, k - 1) > av_get(h, k) { let t = av_get(h, k); av_set(h, k, av_get(h, k - 1)); av_set(h, k - 1, t); k -= 1; }
    return true;
}
fn pss_erase(h: i32, v: i64) { let k = av_find(h, v); if k >= 0 { av_erase_at(h, k); } }
fn pss_clear(h: i32) { av_clear(h); ah_set(pi_big, h as u64, 0); }
fn pss_copy(h: i32) -> i32 {
    let n = av_dup(h);
    if pss_is_big(h) { ah_set(pi_big, n as u64, 1); }
    return n;
}
fn pss_eq(a: i32, b: i32) -> bool {
    if av_len(a) != av_len(b) { return false; }
    for k in av_len(a) { if !pss_contains(b, av_get(a, k)) { return false; } }
    return true;
}
fn pss_is_big(h: i32) -> bool { ah_get(pi_big, h as u64, 0) != 0 }

// OffsetInfo
fn oi_is_unassigned(h: i32) -> bool { av_len(h) == 0 }
fn oi_is_unknown(h: i32) -> bool { av_len(h) == 1 && av_get(h, 0) == PI_UNKNOWN }
fn oi_set_unknown(h: i32) { av_clear(h); ah_set(pi_big, h as u64, 0); pss_insert(h, PI_UNKNOWN); }
// addToAll: a fresh SmallSet with every element + inc (inserted in the old order)
fn oi_add_to_all(h: i32, inc: i64) -> i32 {
    let n = pss_new();
    for k in av_len(h) { pss_insert(n, av_get(h, k) + inc); }
    return n;
}
fn oi_merge(h: i32, r: i32) -> bool {
    var changed = false;
    for k in av_len(r) { if pss_insert(h, av_get(r, k)) { changed = true; } }
    return changed;
}
fn oi_copy_into(dst: i32, src: i32) { av_clear(dst); ah_set(pi_big, dst as u64, if pss_is_big(src) { 1 } else { 0 }); for k in av_len(src) { av_push(dst, av_get(src, k)); } }

// AAPointerInfo::Access
struct PIA { local: i32, remote: i32, content: i32, kind: u8, ty: i32, ranges: i32 }
var pias: PIA[>..];
fn pa_is_read(a: i32) -> bool { (pias[a].kind & PAK_R) != 0 }
fn pa_is_write(a: i32) -> bool { (pias[a].kind & PAK_W) != 0 }
fn pa_is_assumption(a: i32) -> bool { pias[a].kind == PAK_ASSUMPTION }
fn pa_is_write_or_assumption(a: i32) -> bool { pa_is_write(a) || pa_is_assumption(a) }
fn pa_is_must(a: i32) -> bool { (pias[a].kind & PAK_MUST) != 0 }
fn pa_is_may(a: i32) -> bool { (pias[a].kind & PAK_MAY) != 0 }

// AA::PointerInfo::State: acc (vector of access ids, AccessList), bins (keys: pairs, sets: SmallSet handles,
// buckets: -1 or an index into keys), remote (RemoteIMap: remote -> vector of indices into acc), returned
// (ReturnedOffsets)
struct PIE { acc: i32, bkeys: i32, bsets: i32, buckets: i32, remote: u32, returned: i32 }
var pies: PIE[>..];

fn pi_construct(i: i32) {
    aas[i].x = pies.len as i32;
    let a = av_new(); let b = av_new(); let c = av_new(); let d = av_new(); let r = pss_new();
    pies.push(PIE { acc: a, bkeys: b, bsets: c, buckets: d, remote: ah_new_map(), returned: r });
}
fn pi_e(i: i32) -> PIE { pies[aas[i].x] }
fn pi_reaches_return(i: i32) -> bool { !oi_is_unassigned(pi_e(i).returned) }
fn pi_acc_id(i: i32, k: i64) -> i32 { av_geti(pi_e(i).acc, k) }

// the DenseMap hash of a RangeTy
fn dm_hash_i64(v: i64) -> u32 { (((v as u64) * 37) & 0xFFFFFFFF) as u32 }
fn pi_dm_mix(x0: u64) -> u64 { var x = x0 * 0xbf58476d1ce4e5b9; x ^= x >> 31; return x; }
fn pr_hash(r: PR) -> u32 { (pi_dm_mix(((dm_hash_i64(r.offset) as u64) << 32) | (dm_hash_i64(r.size) as u64)) & 0xFFFFFFFF) as u32 }
fn bins_n(i: i32) -> i64 { av_len(pi_e(i).bkeys) / 2 }
fn bins_key(i: i32, b: i64) -> PR { rl_at(pi_e(i).bkeys, b) }
fn bins_set(i: i32, b: i64) -> i32 { av_geti(pi_e(i).bsets, b) }
fn bins_find(i: i32, r: PR) -> i64 {
    let bk = pi_e(i).buckets;
    let n = av_len(bk);
    if n == 0 { return -1; }
    let mask = (n - 1) as u32;
    var k = pr_hash(r) & mask;
    loop {
        let e = av_get(bk, k as i64);
        if e < 0 { return -1; }
        if pr_eq(bins_key(i, e), r) { return e; }
        k = (k + 1) & mask;
    }
    return -1;
}
fn bins_place(i: i32, e: i64) {
    let bk = pi_e(i).buckets;
    let mask = (av_len(bk) - 1) as u32;
    var k = pr_hash(bins_key(i, e)) & mask;
    while av_get(bk, k as i64) >= 0 { k = (k + 1) & mask; }
    av_set(bk, k as i64, e);
}
// OffsetBins[Key]: the bin's SmallSet
fn bins_get(i: i32, r: PR) -> i32 {
    let e = bins_find(i, r);
    if e >= 0 { return bins_set(i, e); }
    let bk = pi_e(i).buckets;
    let n = av_len(bk);
    if (bins_n(i) + 1) * 4 >= n * 3 {
        let nn = max(64, n * 2);
        let old = av_dup(bk);
        av_clear(bk);
        for k in nn { av_push(bk, -1); }
        for k in av_len(old) { let x = av_get(old, k); if x >= 0 { bins_place(i, x); } }
    }
    rl_push(pi_e(i).bkeys, r);
    let s = pss_new();
    av_push(pi_e(i).bsets, s as i64);
    let ne = bins_n(i) - 1;
    bins_place(i, ne);
    return s;
}
// the bins in DenseMap iteration order (a vector of bin indices)
fn bins_order(i: i32) -> i32 {
    let r = av_new();
    let bk = pi_e(i).buckets;
    for k in av_len(bk) { let x = av_get(bk, k); if x >= 0 { av_push(r, x); } }
    return r;
}

// AA::PointerInfo::State::addAccess (ranges: a range list vector)
fn pi_add_access(i: i32, ranges: i32, x: i32, content: i32, kind0: u8, ty: i32, remote0: i32) -> bool {
    let e = pi_e(i);
    let remote = if remote0 >= 0 { remote0 } else { x };
    var ll = ah_get(e.remote, remote as u64, -1) as i32;
    if ll < 0 { ll = av_new(); ah_set(e.remote, remote as u64, ll as i64); }
    var exists = false;
    var idx = av_len(e.acc);
    for j in av_len(ll) { let k = av_get(ll, j); if pias[pi_acc_id(i, k)].local == x { exists = true; idx = k; break; } }
    var kind = kind0;
    if rl_n(ranges) > 1 { kind |= PAK_MAY; kind &= ~PAK_MUST; }
    if !exists {
        let rh = av_dup(ranges);
        let a = pias.len as i32;
        pias.push(PIA { local: x, remote: remote, content: content, kind: kind, ty: ty, ranges: rh });
        av_push(e.acc, a as i64);
        av_push(ll, idx);
        for k in rl_n(rh) { pss_insert(bins_get(i, rl_at(rh, k)), idx); }
        return true;
    }
    let a = pi_acc_id(i, idx);
    let before = av_dup(pias[a].ranges);
    let before_content = pias[a].content;
    let before_kind = pias[a].kind;
    // Current &= Acc
    rl_merge(pias[a].ranges, ranges);
    pias[a].content = atr_combine_optional_values(pias[a].content, content, pias[a].ty);
    pias[a].kind |= kind;
    if (pias[a].kind & PAK_MAY) != 0 || rl_n(pias[a].ranges) > 1 { pias[a].kind |= PAK_MAY; pias[a].kind &= ~PAK_MUST; }
    if rl_eq(pias[a].ranges, before) && pias[a].content == before_content && pias[a].kind == before_kind { return false; }
    let to_remove = av_new();
    rl_set_difference(before, pias[a].ranges, to_remove);
    for k in rl_n(to_remove) { pss_erase(bins_get(i, rl_at(to_remove, k)), idx); }
    let to_add = av_new();
    rl_set_difference(pias[a].ranges, before, to_add);
    for k in rl_n(to_add) { pss_insert(bins_get(i, rl_at(to_add, k)), idx); }
    return true;
}
fn pi_add_access1(i: i32, r: PR, x: i32, content: i32, kind: u8, ty: i32, remote: i32) -> bool {
    let h = av_new();
    rl_push(h, r);
    return pi_add_access(i, h, x, content, kind, ty, remote);
}

// setReachesReturn
fn pi_set_reaches_return(i: i32, reached: i32) -> bool {
    let r = pi_e(i).returned;
    if oi_is_unknown(r) { return false; }
    if oi_is_unknown(reached) { oi_set_unknown(r); return true; }
    return oi_merge(r, reached);
}
// addReturnedOffsetsTo
fn pi_add_returned_offsets_to(i: i32, oi: i32) {
    let r = pi_e(i).returned;
    if oi_is_unknown(r) { oi_set_unknown(oi); return; }
    let merged = pss_new();
    for k in av_len(r) {
        let tmp = oi_add_to_all(oi, av_get(r, k));
        oi_merge(merged, tmp);
    }
    oi_copy_into(oi, merged);
}

// State::forallInterferingAccesses(Range): (bin access index, exact) pairs pushed on at_stk; false if invalid
fn pi_interfering_in_range(i: i32, range: PR) -> bool {
    if !aa_is_valid(i) || !oi_is_unassigned(pi_e(i).returned) { return false; }
    let order = bins_order(i);
    for j in av_len(order) {
        let b = av_get(order, j);
        let r = bins_key(i, b);
        if !pr_may_overlap(range, r) { continue; }
        let exact = pr_eq(range, r) && !pr_offset_or_size_unknown(range);
        let s = bins_set(i, b);
        for k in av_len(s) { at_stk.push(av_get(s, k)); at_stk.push(if exact { 1 } else { 0 }); }
    }
    return true;
}

// ---------------------------------------------------------------------------------------------
// getPotentialCopiesOfMemoryValue's callbacks (CheckAccess / SkipCB) on a context record

struct CPX { is_load: bool, only_exact: bool, want_origins: bool, i: i32, copies: i32, origins: i32, null_only: bool, null_required: bool }
var cpxs: CPX[>..];

// CheckForNullOnlyAndUndef
fn cp_check_null_only_and_undef(c: i32, v: i32, is_exact: bool) {
    if v == OV_NOVAL || v < 0 { cpxs[c].null_only = false; }
    else if is_undef_or_poison(v) { }
    else if is_constant(v) && is_null_value(v) { cpxs[c].null_required = !is_exact; }
    else { cpxs[c].null_only = false; }
}
// SkipCB
recursive fn cp_skip(c: i32, a: i32) -> bool {
    let x = cpxs[c];
    if (x.is_load && !pa_is_write_or_assumption(a)) || (!x.is_load && !pa_is_read(a)) { return true; }
    if x.is_load {
        let content = pias[a].content;
        if content == OV_NOVAL { return true; }
        let remote = pias[a].remote;
        if x.want_origins && !(iop(remote) == OP_CALL && call_iid(remote) == IID_assume) { return false; }
        if content >= 0 {
            let v = atr_get_with_type(content, vals[x.i].ty as i32);
            if v >= 0 && av_has(x.copies, v as i64) { av_insert(x.origins, remote as i64); return true; }
        }
        if iop(remote) == OP_STORE {
            let v = atr_get_with_type(op(remote, 0), vals[x.i].ty as i32);
            if v >= 0 && av_has(x.copies, v as i64) { av_insert(x.origins, remote as i64); return true; }
        }
    }
    return false;
}
// CheckAccess
recursive fn cp_check_access(c: i32, a: i32, is_exact: bool) -> bool {
    let x = cpxs[c];
    if (x.is_load && !pa_is_write_or_assumption(a)) || (!x.is_load && !pa_is_read(a)) { return true; }
    let content = pias[a].content;
    if x.is_load && content == OV_NOVAL { return true; }
    cp_check_null_only_and_undef(c, content, is_exact);
    let wv_undef = content != OV_NOVAL && content >= 0 && is_undef_or_poison(content);
    if x.only_exact && !is_exact && !cpxs[c].null_only && !wv_undef { return false; }
    if cpxs[c].null_required && !cpxs[c].null_only { return false; }
    let remote = pias[a].remote;
    if x.is_load {
        if content >= 0 {
            let v = atr_get_with_type(content, vals[x.i].ty as i32);
            if v < 0 { return false; }
            av_insert(x.copies, v as i64);
            if x.want_origins { av_insert(x.origins, remote as i64); }
            return true;
        }
        if iop(remote) != OP_STORE { return false; }
        let v = atr_get_with_type(op(remote, 0), vals[x.i].ty as i32);
        if v < 0 { return false; }
        av_insert(x.copies, v as i64);
        if x.want_origins { av_insert(x.origins, remote as i64); }
    } else {
        let is_li = iop(remote) == OP_LOAD;
        if !is_li && x.only_exact { return false; }
        av_insert(x.copies, remote as i64);
    }
    return true;
}

// CanIgnoreThreadingForInst (an AAExecutionDomain exists only if OpenMPOpt created it)
fn pi_can_ignore_threading_for_inst(y: i32, q: i32, scope: i32, ed: i32, is_thread_local_obj: bool, all_in_same: bool, in_aligned: bool, in_initial: bool, find_writes: bool) -> bool {
    if is_thread_local_obj || all_in_same { return true; }
    let fed = if inst_func(y) == scope { ed } else { atr_lookup(AAK_EXECUTION_DOMAIN, irp_function(inst_func(y)), q, DEP_NONE, false) };
    if fed < 0 { return false; }
    if in_aligned || (find_writes && ed_is_executed_in_aligned_region(fed, y)) { atr_record_dependence(fed, q, DEP_OPTIONAL); return true; }
    if in_initial && ed_is_executed_by_initial_thread_only(fed, inst_parent(y)) { atr_record_dependence(fed, q, DEP_OPTIONAL); return true; }
    return false;
}

// AAPointerInfoImpl::forallInterferingAccesses(A, QueryingAA, I, FindInterferingWrites, FindInterferingReads, CB,
// HasBeenWrittenTo, Range, SkipCB) with the callbacks of context c: (ok, written, range)
recursive fn pi_forall_interfering_accesses_for_inst(i: i32, q: i32, x: i32, find_writes: bool, find_reads: bool, c: i32, range0: PR) -> bool, bool, PR {
    var range = range0;
    var written = false;
    let scope = inst_func(x);
    let no_sync = atr_has_assumed(AK_NoSync, q, irp_function(scope), DEP_OPTIONAL);
    let ed = atr_lookup(AAK_EXECUTION_DOMAIN, irp_function(scope), q, DEP_NONE, false);
    var all_in_same_no_sync_fn = no_sync;
    let in_initial = ed >= 0 && ed_is_executed_by_initial_thread_only(ed, inst_parent(x));
    let in_aligned = find_reads && ed >= 0 && ed_is_executed_in_aligned_region(ed, x);
    if in_aligned || in_initial { atr_record_dependence(ed, q, DEP_OPTIONAL); }
    let av = irp_assoc_value(aas[i].pos);
    let is_thread_local_obj = atr_is_assumed_thread_local_object(av, i);
    let nrk, known_no_recurse, nrx = atr_has_assumed_ir_attr(AK_NoRecurse, i, irp_function(scope), DEP_OPTIONAL, false);
    let inst_in_kernel = atr_is_kernel(scope);
    var obj_has_kernel_lifetime = false;
    let use_dominance = find_writes && known_no_recurse;
    let have_dt = atr_dt(scope);
    var go_back: i32 = -2;
    if is_inst(av) && iop(av) == OP_ALLOCA {
        let aifn = inst_func(av);
        obj_has_kernel_lifetime = atr_is_kernel(aifn);
        if atr_has_assumed(AK_NoRecurse, i, irp_function(aifn), DEP_OPTIONAL) { go_back = aifn; }
    } else if is_global(av) {
        if atr_is_target_gpu() { atr_not_ported("GPU address spaces"); }
    }
    let exclusion = av_new();
    let dominating = av_new();
    let interfering = av_new();    // (access index, exact) pairs
    let e = pi_e(i);
    // State::forallInterferingAccesses(I, AccessCB, Range)
    if !aa_is_valid(i) || !oi_is_unassigned(e.returned) { return false, false, range; }
    let ll = ah_get(e.remote, x as u64, -1) as i32;
    if ll >= 0 {
        for j in av_len(ll) {
            let a = pi_acc_id(i, av_get(ll, j));
            let rh = pias[a].ranges;
            var brk = false;
            for k in rl_n(rh) {
                range = pr_and(range, rl_at(rh, k));
                if pr_offset_and_size_unknown(range) { brk = true; break; }
            }
            if brk { break; }
        }
        let m = at_mark();
        if !pi_interfering_in_range(i, range) { at_release(m); return false, false, range; }
        let cands = av_new();
        for j in m..at_stk.len { av_push(cands, at_stk[j]); }
        at_release(m);
        for k in av_len(cands) / 2 {
            let idx = av_get(cands, 2 * k);
            let exact = av_get(cands, 2 * k + 1) != 0;
            let a = pi_acc_id(i, idx);
            let acc_scope = inst_func(pias[a].remote);
            let in_same = acc_scope == scope;
            if inst_in_kernel && obj_has_kernel_lifetime && !in_same && atr_is_kernel(acc_scope) { continue; }
            if exact && pa_is_must(a) && pias[a].remote != x {
                if pa_is_write(a) || (iop(x) == OP_LOAD && pa_is_write_or_assumption(a)) { av_insert(exclusion, pias[a].remote as i64); }
            }
            if (!find_writes || !pa_is_write_or_assumption(a)) && (!find_reads || !pa_is_read(a)) { continue; }
            let dominates = find_writes && have_dt && exact && pa_is_must(a) && in_same && atr_dominates_inst(pias[a].remote, x, scope);
            if dominates { av_insert(dominating, idx); }
            all_in_same_no_sync_fn = all_in_same_no_sync_fn && acc_scope == scope;
            av_push(interfering, idx);
            av_push(interfering, if exact { 1 } else { 0 });
        }
    }
    written = av_len(dominating) != 0;
    var least: i32 = -1;
    for k in av_len(dominating) {
        let rem = pias[pi_acc_id(i, av_get(dominating, k))].remote;
        if least < 0 { least = rem; }
        else if atr_dominates_inst(least, rem, scope) { least = rem; }
    }
    for k in av_len(interfering) / 2 {
        let idx = av_get(interfering, 2 * k);
        let exact = av_get(interfering, 2 * k + 1) != 0;
        let a = pi_acc_id(i, idx);
        var skip = false;
        if all_in_same_no_sync_fn || is_thread_local_obj || ed >= 0 {
            // CanSkipAccess
            if cp_skip(c, a) { skip = true; }
            else if !(pi_can_ignore_threading_for_inst(pias[a].remote, q, scope, ed, is_thread_local_obj, all_in_same_no_sync_fn, in_aligned, in_initial, find_writes) ||
                      (pias[a].remote != pias[a].local && pi_can_ignore_threading_for_inst(pias[a].local, q, scope, ed, is_thread_local_obj, all_in_same_no_sync_fn, in_aligned, in_initial, find_writes))) { skip = false; }
            else {
                var read_checked = !find_reads;
                var write_checked = !find_writes;
                if !read_checked {
                    if !atr_is_potentially_reachable_es(x, pias[a].remote, q, exclusion, go_back) { read_checked = true; }
                }
                if !write_checked {
                    if !atr_is_potentially_reachable_es(pias[a].remote, x, q, exclusion, go_back) { write_checked = true; }
                }
                if !write_checked && written && inst_func(pias[a].remote) != scope {
                    let fra = atr_get_aa(AAK_INTER_REACH, irp_function(scope), q, DEP_OPTIONAL);
                    if fra >= 0 {
                        let inserted = av_insert(exclusion, x as i64);
                        let m = at_mark();
                        for j in av_len(exclusion) { at_stk.push(av_get(exclusion, j)); }
                        let es = rq_exclusion_set(m);
                        at_release(m);
                        if !inter_instruction_can_reach(fra, least, inst_func(pias[a].remote), es) { write_checked = true; }
                        if inserted { let p = av_find(exclusion, x as i64); if p >= 0 { av_erase_at(exclusion, p); } }
                    }
                }
                if read_checked && write_checked { skip = true; }
                else if !have_dt || !use_dominance { skip = false; }
                else { skip = av_has(dominating, idx) && least != pias[a].remote; }
            }
        }
        if !skip {
            if !cp_check_access(c, a, exact) { return false, written, range; }
        }
    }
    return true, written, range;
}
// DominatorTree::dominates(Instruction *, Instruction *) of the function's tree
fn atr_dominates_inst(a: i32, b: i32, f: i32) -> bool { dt_get(f, DT_DOM); return dt_value_dominates_inst(a, b); }
// isPotentiallyReachable with an exclusion set vector (the unique set)
recursive fn atr_is_potentially_reachable_es(from_i: i32, to_i: i32, q: i32, exclusion: i32, go_back: i32) -> bool {
    let m = at_mark();
    for j in av_len(exclusion) { at_stk.push(av_get(exclusion, j)); }
    let es = rq_exclusion_set(m);
    at_release(m);
    return atr_is_potentially_reachable_impl(from_i, to_i, inst_func(to_i), q, es, true, go_back);
}

// getPotentialCopiesOfMemoryValue<IsLoad>: copies / origins are vectors (origins -1: not wanted)
recursive fn atr_get_potential_copies_of_memory_value(is_load: bool, x: i32, copies: i32, origins: i32, q: i32, uai: bool&, only_exact: bool) -> bool {
    let ptr = if is_load { op(x, 0) } else { op(x, 1) };
    let pis = av_new();
    let new_copies = av_new();
    let new_origins = av_new();
    let uo = atr_get_aa(AAK_UNDERLYING_OBJECTS, irp_value(ptr), q, DEP_OPTIONAL);
    if uo < 0 { return false; }
    let objs = av_new();
    uo_objects(uo, false, objs);
    for k in av_len(objs) {
        let obj = av_geti(objs, k);
        if is_undef_or_poison(obj) { continue; }
        if vals[obj].kind == VK_CNULL {
            if !null_pointer_is_defined(inst_func(x), ptr_as(vals[ptr].ty as i32)) && atr_get_assumed_simplified(irp_value(ptr), q, uai, AA_INTER) == obj { continue; }
            return false;
        }
        let is_alloca = is_inst(obj) && iop(obj) == OP_ALLOCA;
        if !is_alloca && vals[obj].kind != VK_GVAR {
            let supported = if is_load { atr_is_allocation_fn(obj) } else { atr_is_no_alias_call(obj) };
            if !supported { return false; }
        }
        if vals[obj].kind == VK_GVAR && !gv_has_local_linkage(obj) && !(globs[glob_of(obj)].is_const != 0 && nops(obj) > 0) { return false; }
        let c = cpxs.len as i32;
        cpxs.push(CPX { is_load: is_load, only_exact: only_exact, want_origins: origins >= 0, i: x, copies: new_copies, origins: new_origins, null_only: true, null_required: false });
        let pi = atr_get_aa(AAK_POINTER_INFO, irp_value(obj), q, DEP_NONE);
        if pi < 0 { return false; }
        let ok, written, range = pi_forall_interfering_accesses_for_inst(pi, q, x, is_load, !is_load, c, pr_unassigned());
        if !ok { return false; }
        if is_load && !written && !pr_is_unassigned(range) {
            let iv = atr_get_initial_value_for_obj(q, obj, vals[x].ty as i32, range);
            if iv < 0 { return false; }
            cp_check_null_only_and_undef(c, iv, true);
            if cpxs[c].null_required && !cpxs[c].null_only { return false; }
            av_insert(new_copies, iv as i64);
            if origins >= 0 { av_insert(new_origins, -1); }
        }
        av_push(pis, pi as i64);
    }
    for k in av_len(pis) {
        let pi = av_geti(pis, k);
        if !aa_is_fix(pi) { uai = true; }
        atr_record_dependence(pi, q, DEP_OPTIONAL);
    }
    for k in av_len(new_copies) { av_insert(copies, av_get(new_copies, k)); }
    if origins >= 0 { for k in av_len(new_origins) { av_insert(origins, av_get(new_origins, k)); } }
    return true;
}
// isAllocationFn(V, TLI): an allocation-like library function or an allockind
fn atr_is_allocation_fn(v: i32) -> bool {
    if !irp_is_call(v) { return false; }
    let f = mb_called_function(v);
    if f >= 0 && tli_alloc_like(f) { return true; }
    return (call_alloc_kind(v) & (AFK_ALLOC | AFK_REALLOC)) != 0;
}
// AA::getPotentiallyLoadedValues
recursive fn atr_get_potentially_loaded_values(li: i32, copies: i32, origins: i32, q: i32, uai: bool&, only_exact: bool) -> bool {
    return atr_get_potential_copies_of_memory_value(true, li, copies, origins, q, uai, only_exact);
}
// AA::getPotentialCopiesOfStoredValue: pushes the copies on at_stk
recursive fn atr_get_potential_copies_of_stored_value(si: i32, q: i32, uai: bool&, only_exact: bool) -> bool {
    let copies = av_new();
    let ok = atr_get_potential_copies_of_memory_value(false, si, copies, -1, q, uai, only_exact);
    if ok { for k in av_len(copies) { at_stk.push(av_get(copies, k)); } }
    return ok;
}

// AA::isAssumedThreadLocalObject
recursive fn atr_is_assumed_thread_local_object(obj: i32, q: i32) -> bool {
    if is_undef_or_poison(obj) { return true; }
    if is_inst(obj) && iop(obj) == OP_ALLOCA {
        if !atr_stack_is_accessible_by_other_threads() { return true; }
        return atr_has_assumed(AK_Captures, q, irp_value(obj), DEP_OPTIONAL);
    }
    if vals[obj].kind == VK_GVAR {
        if globs[glob_of(obj)].is_const != 0 { return true; }
        if globs[glob_of(obj)].tls != 0 { return true; }
    }
    if atr_is_target_gpu() { atr_not_ported("GPU address spaces"); }
    return false;
}

// AA::getInitialValueForObj with a range (offset, size) or unassigned
recursive fn atr_get_initial_value_for_obj(q: i32, obj: i32, ty: i32, range: PR) -> i32 {
    if is_callbase(obj) || (is_inst(obj) && iop(obj) == OP_ALLOCA) {
        let iv = mb_initial_value_of_allocation(obj, ty);
        if iv >= 0 { return iv; }
    }
    if vals[obj].kind != VK_GVAR { return -1; }
    // a GlobalVariableSimplificationCallback (AAKernelInfoFunction's kernel environment)
    var initializer = ki_gv_simplified_initializer(obj, q);
    if initializer == -1 { return -1; }
    if initializer == -2 {
        if !gv_has_local_linkage(obj) {
            if !gv_has_definitive_initializer(obj) || globs[glob_of(obj)].is_const == 0 { return -1; }
        }
        if nops(obj) == 0 { return -1; }
        initializer = op(obj, 0);
    }
    if !pr_offset_or_size_unknown(range) {
        let storage = dl_store_size(ty);
        if storage != range.size { return -1; }
        return cf_fold_load_from_const(initializer, ty, range.offset);
    }
    return cf_fold_load_from_uniform(initializer, ty);
}

// ---------------------------------------------------------------------------------------------
// translateAndAddStateFromCallee / translateAndAddState

recursive fn pi_translate_and_add_state_from_callee(i: i32, o: i32, cb: i32) -> bool {
    if !aa_is_valid(o) || !aa_is_valid(i) { return aa_pessimistic(i); }
    var changed = false;
    let is_byval = arg_has_attr(irp_assoc_arg(aas[o].pos), AK_ByVal);
    if pi_set_reaches_return(i, pi_e(o).returned) { changed = true; }
    let order = bins_order(o);
    for j in av_len(order) {
        let idxs = av_dup(bins_set(o, av_get(order, j)));
        for k in av_len(idxs) {
            let racc = pi_acc_id(o, av_get(idxs, k));
            if is_byval && !pa_is_read(racc) { continue; }
            var uai = false;
            var ak = pias[racc].kind;
            let content = atr_translate_argument_to_call_site_content(pias[racc].content, cb, i, uai);
            ak = ak & (if is_byval { PAK_R } else { PAK_RW });
            ak = ak | (if pa_is_may(racc) { PAK_MAY } else { PAK_MUST });
            let ranges = av_dup(pias[racc].ranges);
            if pi_add_access(i, ranges, cb, content, ak, pias[racc].ty, pias[racc].remote) { changed = true; }
        }
    }
    return changed;
}
recursive fn pi_translate_and_add_state(i: i32, o: i32, offsets: i32, cb: i32, is_must: bool) -> bool {
    if !aa_is_valid(o) || !aa_is_valid(i) { return aa_pessimistic(i); }
    var changed = false;
    let offs = av_dup(offsets);
    let order = bins_order(o);
    for j in av_len(order) {
        let idxs = av_dup(bins_set(o, av_get(order, j)));
        for k in av_len(idxs) {
            let racc = pi_acc_id(o, av_get(idxs, k));
            if !is_must && pa_is_assumption(racc) { continue; }
            for x in av_len(offs) {
                let off = av_get(offs, x);
                let nr = av_new();
                if off == PI_UNKNOWN { rl_push(nr, pr_unknown()); }
                else { for y in av_len(pias[racc].ranges) { av_push(nr, av_get(pias[racc].ranges, y)); } }
                if !rl_is_unknown(nr) { for y in rl_n(nr) { let r = rl_at(nr, y); rl_set_at(nr, y, PR { offset: r.offset + off, size: r.size }); } }
                var ak = pias[racc].kind;
                if !is_must { ak = (ak & ~PAK_MUST) | PAK_MAY; }
                if pi_add_access(i, nr, cb, pias[racc].content, ak, pias[racc].ty, pias[racc].remote) { changed = true; }
            }
        }
    }
    return changed;
}

// ---------------------------------------------------------------------------------------------
// AAPointerInfoFloating

// The OffsetInfoMap of the running floating update (value -> OffsetInfo vector); saved around nested updates.
var at_pom: u32 = 0;
fn pom_contains(m: u32, v: i32) -> bool { ah_has(m, v as u64) }
fn pom_get(m: u32, v: i32) -> i32 {
    var h = ah_get(m, v as u64, -1) as i32;
    if h < 0 { h = pss_new(); ah_set(m, v as u64, h as i64); }
    return h;
}
// HandlePassthroughUser
fn pom_passthrough(m: u32, usr: i32, cur: i32) {
    let uk = pom_get(m, usr);
    let pk = pom_get(m, cur);
    oi_merge(uk, pk);
}
// EquivalentUseCB
fn pi_equivalent_use(old: i32, nu: i32) -> bool {
    let m = at_pom;
    let nv = uses[nu].val;
    let ov = uses[old].val;
    if pom_contains(m, nv) { return pss_eq(pom_get(m, nv), pom_get(m, ov)); }
    pom_passthrough(m, nv, ov);
    return true;
}

// handleAccess
recursive fn pi_handle_access(i: i32, x: i32, content: i32, kind: u8, offsets: i32, changed: bool&, ty: i32) -> bool {
    var size = PI_UNKNOWN;
    if !vt_is_scalable_ty(ty) { size = dl_store_size(ty); }
    let sorted = av_dup(offsets);
    let n = av_len(sorted);
    for a in 1..n {
        let v = av_get(sorted, a);
        var b = a - 1;
        while b >= 0 && av_get(sorted, b) > v { av_set(sorted, b + 1, av_get(sorted, b)); b -= 1; }
        av_set(sorted, b + 1, v);
    }
    let vt0 = if ty_kind(ty) == TK_FVEC { ty } else { -1 };
    if vt0 < 0 || content == OV_NOVAL || content < 0 || !is_constant(content) || vals[content].ty as i32 != vt0 || vt_is_scalable_ty(ty_elem(vt0)) {
        let ranges = av_new();
        for k in n { rl_push(ranges, PR { offset: av_get(sorted, k), size: size }); }
        if pi_add_access(i, ranges, x, content, kind, ty, -1) { changed = true; }
    } else {
        let et = ty_elem(vt0);
        let esize = dl_store_size(et);
        let eoffs = av_dup(offsets);
        let ne = ty_count(vt0);
        for k in ne {
            let idx = c_int(T_I32, k);
            let ec = ce_extractelement(content, idx);
            let ranges = av_new();
            for j in av_len(eoffs) { rl_push(ranges, PR { offset: av_get(eoffs, j), size: esize }); }
            if pi_add_access(i, ranges, x, ec, kind, et, -1) { changed = true; }
            for j in av_len(eoffs) { av_set(eoffs, j, av_get(eoffs, j) + esize); }
        }
    }
    return true;
}

// GEPOperator::collectOffset: (ok, constant offset); the variable offsets (value, scale) go to vars (pairs)
fn gep_collect_offset(g: i32, bw: i64, vars: i32) -> bool, AP {
    var off = ap_zero(bw);
    let src = gep_src_ty(g);
    var t = src;
    for k in 1..nops(g) {
        let ix = op(g, k);
        var indexed = t;
        var is_struct = false;
        var stride: i64 = 0;
        if k == 1 { indexed = src; stride = dl_alloc_size(src); }
        else if ty_is_struct(t) {
            is_struct = true;
            if vals[ix].kind != VK_CINT || ty_kind(vals[ix].ty) != TK_INT { return false, off; }
            indexed = ty_field(t, ci_val(ix) as i64);
        } else { indexed = types[t].a; stride = dl_gep_stride(t, indexed); }
        let scalable = vt_is_scalable_ty(indexed);
        if vals[ix].kind == VK_CINT && ty_kind(vals[ix].ty) == TK_INT {
            if cint_is_zero(ix) { t = indexed; continue; }
            if scalable { return false, off; }
            if is_struct { off = ap_add(off, ap_small(dl_struct_offset(t, ci_val(ix) as i64) as u64, bw)); t = indexed; continue; }
            off = ap_add(off, ap_mul(ap_sext_or_trunc(ap_from_cint(ix), bw), ap_small(stride as u64, bw)));
            t = indexed;
            continue;
        }
        if is_struct || scalable { return false, off; }
        if stride != 0 {
            var found = false;
            for j in av_len(vars) / 2 {
                if av_geti(vars, 2 * j) == ix { av_set(vars, 2 * j + 1, av_get(vars, 2 * j + 1) + stride); found = true; break; }
            }
            if !found { av_push(vars, ix as i64); av_push(vars, stride); }
        }
        t = indexed;
    }
    return true, off;
}

// collectConstantsForGEP: false means "do not follow"
recursive fn pi_collect_constants_for_gep(i: i32, usr_oi: i32, ptr_oi: i32, g: i32) -> bool {
    let bw = dl_ptr(ptr_as(vals[g].ty as i32)).idx;
    if bw > 64 { atr_not_ported("index widths over 64 bits"); }
    let vars = av_new();
    let ok, coff = gep_collect_offset(g, bw, vars);
    if !ok { oi_set_unknown(usr_oi); return true; }
    var uni = oi_add_to_all(ptr_oi, sext64(coff.lo, bw));
    for j in av_len(vars) / 2 {
        let v = av_geti(vars, 2 * j);
        let scale = av_get(vars, 2 * j + 1);
        let pc = atr_get_aa(AAK_POTENTIAL_CONSTANT_VALUES, irp_value(v), i, DEP_OPTIONAL);
        if pc < 0 || !aa_is_valid(pc) { oi_set_unknown(usr_oi); return true; }
        if pcv_undef(pc) { continue; }
        if pcv_n(pc) == 0 { return false; }
        let product = pss_new();
        for k in pcv_n(pc) {
            let c = pcv_at(aas[pc].h0, k);
            let cs = sext64(c.lo, c.w as i64);
            let cp = oi_add_to_all(uni, cs * scale);
            oi_merge(product, cp);
        }
        uni = product;
    }
    oi_copy_into(usr_oi, uni);
    return true;
}

recursive fn pi_floating_update(i: i32) -> bool {
    var changed = false;
    let av = irp_assoc_value(aas[i].pos);
    let m = ah_new_map();
    pss_insert(pom_get(m, av), 0);
    let afn = irp_assoc_fn(aas[i].pos);
    let saved = at_pom;
    at_pom = m;
    let ok = atr_check_uses(i, av, true, DEP_OPTIONAL, true, EQU_POINTER_INFO) { u => pi_use_pred(i, m, u, av, afn, changed) };
    at_pom = saved;
    if !ok { return aa_pessimistic(i); }
    return changed;
}

// the use predicate: 0 fail, 1 ok, 2 ok and follow
recursive fn pi_use_pred(i: i32, m: u32, u: i32, av: i32, afn: i32, changed: bool&) -> i64 {
    let saved = at_pom;
    at_pom = m;
    let r = pi_use_pred_impl(i, m, u, av, afn, changed);
    at_pom = saved;
    return r;
}
recursive fn pi_use_pred_impl(i: i32, m: u32, u: i32, av: i32, afn: i32, changed: bool&) -> i64 {
    let cur = uses[u].val;
    let usr = uses[u].user;
    if vals[usr].kind == VK_CEXPR {
        let co = csts[vals[usr].sub].op as i64;
        if is_cast_op(co) { pom_passthrough(m, usr, cur); return 2; }
        if co != OP_GEP { return 0; }
    }
    if opcode_of(usr) == OP_GEP {
        let uo = pom_get(m, usr);
        let po = pom_get(m, cur);
        if oi_is_unknown(uo) { return 1; }
        if oi_is_unknown(po) { oi_set_unknown(uo); return 2; }
        if pi_collect_constants_for_gep(i, uo, po, usr) { return 2; }
        return 1;
    }
    if !is_inst(usr) { return 0; }
    let o = iop(usr);
    if o == OP_PTRTOINT { return 0; }
    if is_cast_op(o) || o == OP_SELECT { pom_passthrough(m, usr, cur); return 2; }
    if o == OP_RET {
        if inst_func(usr) == afn {
            if pi_set_reaches_return(i, pom_get(m, cur)) { changed = true; }
            return 1;
        }
        return 0;
    }
    if o == OP_PHI {
        let first = !pom_contains(m, usr);
        let uo = pom_get(m, usr);
        let po = pom_get(m, cur);
        if oi_is_unknown(po) {
            let f = !oi_is_unknown(uo);
            oi_set_unknown(uo);
            return if f { 2 } else { 1 };
        }
        if pss_eq(uo, po) { return 1; }
        let base = strip_and_accumulate_offsets(cur, true, false, false);
        let bw = dl_ptr(ptr_as(vals[cur].ty as i32)).idx;
        let off2 = ((vt_off as u64) & wmask64(bw)) as i64;
        if !pom_contains(m, base) { oi_set_unknown(uo); return 2; }
        var c: i32 = -1;
        if atr_may_be_in_cycle(atr_ci(inst_func(usr)), usr, true, c) {
            let base_oi = oi_add_to_all(pom_get(m, base), off2);
            if first || pss_eq(base_oi, uo) { pom_passthrough(m, usr, cur); return 2; }
            oi_set_unknown(uo);
            return 2;
        }
        oi_merge(uo, po);
        return 2;
    }
    if o == OP_LOAD {
        var ak = PAK_R;
        if get_underlying_object(cur, 10) == av { ak |= PAK_MUST; } else { ak |= PAK_MAY; }
        if !pi_handle_access(i, usr, -1, ak, pom_get(m, cur), changed, vals[usr].ty as i32) { return 0; }
        return pi_handle_load_assume(i, m, usr, cur, changed);
    }
    if o == OP_STORE {
        if op(usr, 0) == cur { return 0; }
        return pi_handle_store_like(i, m, usr, op(usr, 0), vals[op(usr, 0)].ty as i32, PAK_W, cur, av, changed);
    }
    if o == OP_ATOMICRMW {
        if op(usr, 1) == cur { return 0; }
        return pi_handle_store_like(i, m, usr, -1, vals[op(usr, 1)].ty as i32, PAK_RW, cur, av, changed);
    }
    if o == OP_CMPXCHG {
        if op(usr, 1) == cur || op(usr, 2) == cur { return 0; }
        return pi_handle_store_like(i, m, usr, -1, vals[op(usr, 2)].ty as i32, PAK_RW, cur, av, changed);
    }
    if is_callbase(usr) {
        if inst_is_lifetime_start_or_end(usr) { return 1; }
        let fo = get_freed_operand(usr);
        if fo >= 0 && fo == cur && atr_freed_operand_no(usr) == use_op_no(u) { return 1; }
        if use_op_no(u) < cb_nargs(usr) {
            let argno = use_op_no(u);
            let csa = atr_get_aa(AAK_POINTER_INFO, irp_cs_argument(usr, argno), i, DEP_REQUIRED);
            if csa < 0 { return 0; }
            let is_arg_must = get_underlying_object(cur, 10) == av;
            if pi_translate_and_add_state(i, csa, pom_get(m, cur), usr, is_arg_must) { changed = true; }
            if !pi_reaches_return(csa) { return if aa_is_valid(i) { 1 } else { 0 }; }
            let callee = called_function(usr);
            if callee < 0 || func_nargs(callee) <= argno { return 0; }
            var uai = false;
            let rv = atr_get_assumed_simplified(irp_returned(callee), i, uai, AA_INTRA);
            var rarg: i32 = -1;
            if rv != OV_NOVAL && rv >= 0 && vals[rv].kind == VK_ARG { rarg = rv; }
            let arg = func_arg(callee, argno);
            if rarg >= 0 && arg != rarg { return 1; }
            let is_ret_must = is_arg_must && rarg == arg;
            let csr = atr_get_aa(AAK_POINTER_INFO, irp_cs_returned(usr), i, DEP_REQUIRED);
            if csr < 0 { return 0; }
            let oi = pss_copy(pom_get(m, cur));
            pi_add_returned_offsets_to(csa, oi);
            if pi_translate_and_add_state(i, csr, oi, usr, is_ret_must) { changed = true; }
            return if aa_is_valid(i) { 1 } else { 0 };
        }
        return 0;
    }
    return 0;
}
fn atr_freed_operand_no(cb: i32) -> i64 {
    let fo = get_freed_operand(cb);
    for k in cb_nargs(cb) { if cb_arg(cb, k) == fo { return k; } }
    return -1;
}
recursive fn pi_handle_store_like(i: i32, m: u32, x: i32, value_op: i32, value_ty: i32, ak0: u8, cur: i32, av: i32, changed: bool&) -> i64 {
    var ak = ak0;
    if get_underlying_object(cur, 10) == av { ak |= PAK_MUST; } else { ak |= PAK_MAY; }
    var uai = false;
    var content: i32 = -1;
    if value_op >= 0 { content = atr_get_assumed_simplified(irp_value(value_op), i, uai, AA_INTER); }
    if !pi_handle_access(i, x, content, ak, pom_get(m, cur), changed, value_ty) { return 0; }
    return 1;
}
fn atr_is_assume_like(i: i32) -> bool {
    let id = inst_iid(i);
    return id == IID_assume || id == IID_sideeffect || id == IID_pseudoprobe || id == IID_dbg_assign || id == IID_dbg_declare ||
           id == IID_dbg_value || id == IID_dbg_label || id == IID_invariant_start || id == IID_invariant_end ||
           id == IID_lifetime_start || id == IID_lifetime_end || id == IID_experimental_noalias_scope_decl ||
           id == IID_objectsize || id == IID_ptr_annotation || id == IID_var_annotation;
}
fn pi_is_impacted_in_range(from: i32, to: i32) -> bool {
    var f = from;
    loop {
        if inst_may_write_memory(f) && !(is_callbase(f) && atr_is_intrinsic_inst(f) && atr_is_assume_like(f)) { return true; }
        f = inst_next(f);
        if f < 0 || f == to { break; }
    }
    return false;
}
fn pi_is_valid_assume(intr: i32, li: i32, bb: i32) -> bool {
    if call_iid(intr) != IID_assume { return false; }
    let ibb = inst_parent(intr);
    if ibb == bb {
        if pi_is_impacted_in_range(inst_next(li), intr) { return false; }
    } else {
        var np: i64 = 0;
        var first: i32 = -1;
        each_pred(ibb) { p => if np == 0 { first = p; } np += 1; };
        if np == 0 || first != bb || np != 1 { return false; }
        let ns = block_nsucc(bb);
        for k in ns {
            let s = block_succ(bb, k);
            if s == ibb { continue; }
            if iop(block_terminator(s)) == OP_UNREACHABLE { continue; }
            return false;
        }
        if pi_is_impacted_in_range(inst_next(li), block_terminator(bb)) { return false; }
        if pi_is_impacted_in_range(block_first(ibb), intr) { return false; }
    }
    return true;
}
// an llvm.assume(icmp eq (load), V) gives the loaded value
recursive fn pi_handle_load_assume(i: i32, m: u32, usr: i32, cur: i32, changed: bool&) -> i64 {
    let bb = inst_parent(usr);
    var a_val: i32 = -1;
    var a_intr: i32 = -1;
    var lu = first_use(usr);
    while lu >= 0 {
        let cmp = uses[lu].user;
        if is_inst(cmp) && (iop(cmp) == OP_ICMP || iop(cmp) == OP_FCMP) {
            let pred = insts[inst_of(cmp)].pred as i64;
            if (pred == 32 || pred == 33 || pred == 1 || pred == 6 || pred == 9 || pred == 14) && cmp_is_true_when_equal(pred) {
                var cu = first_use(cmp);
                while cu >= 0 {
                    let intr = uses[cu].user;
                    if is_inst(intr) && is_callbase(intr) && atr_is_intrinsic_inst(intr) {
                        if pi_is_valid_assume(intr, usr, bb) {
                            let idx: i64 = if vals[cmp].ops == lu { 1 } else { 0 };
                            a_val = op(cmp, idx);
                            a_intr = intr;
                            break;
                        }
                    }
                    cu = use_next(cu);
                }
            }
        }
        if a_val >= 0 { break; }
        lu = use_next(lu);
    }
    if a_val < 0 || a_intr < 0 { return 1; }
    var uai = false;
    let content = atr_get_assumed_simplified(irp_value(a_val), i, uai, AA_INTER);
    if !pi_handle_access(i, a_intr, content, PAK_ASSUMPTION, pom_get(m, cur), changed, vals[usr].ty as i32) { return 0; }
    return 1;
}

// AAPointerInfoCallSiteArgument::updateImpl
recursive fn pi_cs_argument_update(i: i32) -> bool {
    let p = aas[i].pos;
    let cb = irp_ctx_i(p);
    let id = inst_iid(cb);
    if id != 0 && is_mem_intrinsic_id(id) {
        var lv = PI_UNKNOWN;
        let len = cb_arg(cb, 2);
        if vals[len].kind == VK_CINT { lv = cint_sext(len); }
        let argno = irp_cs_arg_no(p);
        if argno > 1 { return aa_pessimistic(i); }
        let kind = if argno == 0 { PAK_MUST | PAK_W } else { PAK_MUST | PAK_R };
        return pi_add_access1(i, PR { offset: 0, size: lv }, cb, -1, kind, -1, -1);
    }
    let arg = irp_assoc_arg(p);
    if arg >= 0 {
        let o = atr_get_aa(AAK_POINTER_INFO, irp_argument(arg), i, DEP_REQUIRED);
        if o >= 0 && aa_is_valid(o) { return pi_translate_and_add_state_from_callee(i, o, cb); }
        if !func_is_decl(arg_parent(arg)) { return aa_pessimistic(i); }
    }
    if !atr_has_assumed(AK_Captures, i, p, DEP_OPTIONAL) { return aa_pessimistic(i); }
    let rn, kn = atr_is_assumed_read_none(p, i);
    if rn { return false; }
    let ro, kn2 = atr_is_assumed_read_only(p, i);
    let kind = if ro { PAK_MAY | PAK_R } else { PAK_MAY | PAK_R | PAK_W };
    return pi_add_access1(i, pr_unknown(), cb, -1, kind, -1, -1);
}
recursive fn pi_update(i: i32) -> bool {
    let pk = aas[i].pk;
    if pk == IPK_RETURNED { return aa_pessimistic(i); }
    if pk == IPK_CS_ARGUMENT { return pi_cs_argument_update(i); }
    return pi_floating_update(i);
}
