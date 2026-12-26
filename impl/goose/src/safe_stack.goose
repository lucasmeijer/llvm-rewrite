// SafeStack: moves the allocas that may be accessed out of bounds (and unsafe byval arguments) to a separate,
// thread-local "unsafe stack". Port of llvm/lib/CodeGen/SafeStack.cpp (SafeStack::run, findInsts,
// IsSafeStackAlloca, IsAccessSafe, IsMemIntrinsicSafe, getStackGuard, checkStackGuard,
// moveStaticAllocasToUnsafeStack, createStackRestorePoints, moveDynamicAllocasToUnsafeStack,
// TryInlinePointerAddress; SafeStackLegacyPass / SafeStackPass), llvm/lib/CodeGen/SafeStackLayout.cpp
// (StackLayout::addObject, layoutObject, computeLayout) and llvm/lib/Analysis/StackLifetime.cpp
// (collectMarkers, calculateLocalLiveness, calculateLiveIntervals, run; LivenessType::May only), with
// X86TargetLowering::getSafeStackPointerLocation / TargetLoweringBase::getDefaultSafeStackPointerLocation.
import std;
import ir;
import irutil;
import instinfo;
import calls;
import flags;
import datalayout;
import analyses;
import apint;
import constrange;
import scev;
import scev_create;
import scev_range;
import gen_iids;
import gen_attrs;
import gen_triple;
import triple;
import tli;
import tti_x86;
import implied;
import memloc;
import vt;
import tailcallelim;
import instsimplify;
import cfgutil;
import simplifycfg;
import profdata;
import sroa;
import dinfo;
import salvage;
import globalopt;
import mem2reg;
import loop_unroll;
import build_libcalls;
import inline_function;
import ipo_globals;
import stack_protector;

// ---------------------------------------------------------------------------------------------
// Bit sets: a run of u64 words in ssl_words, `nbits` long (LiveRange / BitVector)

struct SsBits { at: i64, nbits: i64 }
var ssl_words: u64[>..];

fn ssb_new(nbits: i64, set: bool) -> SsBits {
    let at = ssl_words.len as i64;
    let nw = (nbits + 63) / 64;
    for k in nw { ssl_words.push(if set { 0xFFFFFFFFFFFFFFFF } else { 0 }); }
    if set && nbits % 64 != 0 { ssl_words[at + nw - 1] = ((1 as u64) << ((nbits % 64) as u64)) - 1; }
    return SsBits { at, nbits };
}
fn ssb_nw(b: SsBits) -> i64 { (b.nbits + 63) / 64 }
fn ssb_test(b: SsBits, i: i64) -> bool { i < b.nbits && (ssl_words[b.at + i / 64] & ((1 as u64) << ((i % 64) as u64))) != 0 }
fn ssb_set(b: SsBits, i: i64) { ssl_words[b.at + i / 64] |= (1 as u64) << ((i % 64) as u64); }
fn ssb_reset(b: SsBits, i: i64) { ssl_words[b.at + i / 64] &= ~((1 as u64) << ((i % 64) as u64)); }
// BitVector::set(I, E)
fn ssb_set_range(b: SsBits, s: i64, e: i64) { for i in s..e { ssb_set(b, i); } }
// BitVector::anyCommon
fn ssb_any_common(a: SsBits, b: SsBits) -> bool {
    let n = min(ssb_nw(a), ssb_nw(b));
    for k in n { if (ssl_words[a.at + k] & ssl_words[b.at + k]) != 0 { return true; } }
    return false;
}
// a |= b, growing a to b's size (a copy when it has to grow)
fn ssb_or(a: SsBits, b: SsBits) -> SsBits {
    var r = a;
    if b.nbits > a.nbits {
        r = ssb_new(b.nbits, false);
        for k in ssb_nw(a) { ssl_words[r.at + k] = ssl_words[a.at + k]; }
    }
    for k in ssb_nw(b) { ssl_words[r.at + k] |= ssl_words[b.at + k]; }
    return r;
}
fn ssb_copy(a: SsBits) -> SsBits {
    let r = ssb_new(a.nbits, false);
    for k in ssb_nw(a) { ssl_words[r.at + k] = ssl_words[a.at + k]; }
    return r;
}
// a.subsetOf(b) (same size)
fn ssb_subset(a: SsBits, b: SsBits) -> bool {
    for k in ssb_nw(a) { if (ssl_words[a.at + k] & ~ssl_words[b.at + k]) != 0 { return false; } }
    return true;
}

// ---------------------------------------------------------------------------------------------
// StackLifetime (LivenessType::May)

var sl_allocas: i32[>..<];      // the allocas, numbered by position
var sl_insts: i32[>..<];        // Instructions: -1 for a block entry, else a lifetime marker
var sl_blocks: i32[>..<];       // the blocks reachable from the entry, in depth_first order
var sl_bstart: i64[>..<];       // BlockInstRange per block (parallel to sl_blocks)
var sl_bend: i64[>..<];
var sl_begin: SsBits[>..<];     // BlockLifetimeInfo per block
var sl_end: SsBits[>..<];
var sl_livein: SsBits[>..<];
var sl_liveout: SsBits[>..<];
var sl_mk_block: i64[>..<];     // BBMarkers: (block index, inst no, alloca no, is start), in order
var sl_mk_inst: i64[>..<];
var sl_mk_alloca: i64[>..<];
var sl_mk_start: bool[>..<];
var sl_interesting: bool[>..<];
var sl_ranges: SsBits[>..<];    // LiveRanges
var sl_bidx: i32[>..];          // block pool index -> index in sl_blocks (+1; 0 = unreachable)

fn sl_alloca_no(a: i32) -> i64 { for x, k in sl_allocas { if x == a { return k as i64; } } return -1; }
fn sl_block_index(bb: i32) -> i64 {
    let b = block_of(bb);
    if b >= sl_bidx.len { return -1; }
    return sl_bidx[b] as i64 - 1;
}

// depth_first(&F): preorder, successors in order
fn sl_depth_first(fv: i32) {
    // forget the previous function's numbering
    for x in sl_blocks { if block_of(x) < sl_bidx.len { sl_bidx[block_of(x)] = 0; } }
    sl_blocks.clear();
    var stack: i32[>..<] = [];
    var next: i64[>..<] = [];
    let entry = func_entry(fv);
    sl_blocks.push(entry);
    let eb = block_of(entry);
    while sl_bidx.len <= eb { sl_bidx.push(0); }
    sl_bidx[eb] = 1;
    stack.push(entry);
    next.push(0);
    while stack.len > 0 {
        let bb = stack[stack.len - 1];
        let k = next[next.len - 1];
        if k >= block_nsucc(bb) { stack.pop(); next.pop(); continue; }
        next[next.len - 1] = k + 1;
        let s = block_succ(bb, k);
        let sb = block_of(s);
        while sl_bidx.len <= sb { sl_bidx.push(0); }
        if sl_bidx[sb] != 0 { continue; }
        sl_blocks.push(s);
        sl_bidx[sb] = sl_blocks.len as i32;
        stack.push(s);
        next.push(0);
    }
}

fn sl_is_lifetime(i: i32) -> bool { let id = inst_iid(i); id == IID_lifetime_start || id == IID_lifetime_end }

// StackLifetime(F, Allocas, May): collectMarkers
fn sl_init(fv: i32, allocas: const i32[:]) {
    sl_allocas.clear();
    for a in allocas { sl_allocas.push(a); }
    let n = sl_allocas.len as i64;
    sl_insts.clear();
    sl_bstart.clear(); sl_bend.clear();
    sl_begin.clear(); sl_end.clear(); sl_livein.clear(); sl_liveout.clear();
    sl_mk_block.clear(); sl_mk_inst.clear(); sl_mk_alloca.clear(); sl_mk_start.clear();
    sl_interesting.clear();
    for k in n { sl_interesting.push(false); }
    sl_depth_first(fv);
    for bi in sl_blocks.len {
        let bb = sl_blocks[bi];
        let bs = sl_insts.len as i64;
        sl_insts.push(-1);
        let begin = ssb_new(n, false);
        let end = ssb_new(n, false);
        sl_begin.push(begin);
        sl_end.push(end);
        sl_livein.push(ssb_new(n, false));
        sl_liveout.push(ssb_new(n, false));
        var i = block_first(bb);
        while i >= 0 {
            if sl_is_lifetime(i) {
                let a = cb_arg(i, 0);
                let no = if is_inst(a) && iop(a) == OP_ALLOCA { sl_alloca_no(a) } else { -1 };
                if no >= 0 {
                    let st = inst_iid(i) == IID_lifetime_start;
                    if st { sl_interesting[no] = true; }
                    sl_mk_block.push(bi as i64);
                    sl_mk_inst.push(sl_insts.len as i64);
                    sl_mk_alloca.push(no);
                    sl_mk_start.push(st);
                    sl_insts.push(i);
                    if st { ssb_reset(end, no); ssb_set(begin, no); } else { ssb_reset(begin, no); ssb_set(end, no); }
                }
            }
            i = inst_next(i);
        }
        sl_bstart.push(bs);
        sl_bend.push(sl_insts.len as i64);
    }
}

// getFullLiveRange()
fn sl_full_range() -> SsBits { ssb_new(sl_insts.len as i64, true) }

// StackLifetime::run (calculateLocalLiveness, calculateLiveIntervals)
// sl_must: LivenessType::Must (StackSafetyAnalysis), else May
var sl_must: bool = false;
fn sl_run() {
    let n = sl_allocas.len as i64;
    sl_ranges.clear();
    for k in n { sl_ranges.push(if sl_interesting[k] { ssb_new(sl_insts.len as i64, false) } else { sl_full_range() }); }
    var changed = true;
    while changed {
        changed = false;
        for bi in sl_blocks.len {
            let bb = sl_blocks[bi];
            var bits_in = ssb_new(0, false);
            var any_pred = false;
            each_pred(bb) { p =>
                let pi = sl_block_index(p);
                if pi >= 0 { bits_in = ssb_or(bits_in, sl_liveout[pi]); any_pred = true; }
            };
            // Must: everything is "may be dead" for an entry without (reachable) predecessors
            if sl_must && !any_pred { bits_in = ssb_new(n, true); }
            if bits_in.nbits < n { bits_in = ssb_or(ssb_new(n, false), bits_in); }
            if !ssb_subset(bits_in, sl_livein[bi]) { sl_livein[bi] = ssb_or(sl_livein[bi], bits_in); }
            if sl_must {
                // Must: BitsIn.reset(Begin); BitsIn |= End
                for k in ssb_nw(bits_in) {
                    ssl_words[bits_in.at + k] = (ssl_words[bits_in.at + k] & ~ssl_words[sl_begin[bi].at + k]) | ssl_words[sl_end[bi].at + k];
                }
            } else {
                // May: BitsIn.reset(End); BitsIn |= Begin
                for k in ssb_nw(bits_in) {
                    ssl_words[bits_in.at + k] = (ssl_words[bits_in.at + k] & ~ssl_words[sl_end[bi].at + k]) | ssl_words[sl_begin[bi].at + k];
                }
            }
            if !ssb_subset(bits_in, sl_liveout[bi]) {
                changed = true;
                sl_liveout[bi] = ssb_or(sl_liveout[bi], bits_in);
            }
        }
    }
    if sl_must {
        // convert from "may be dead" to "must be alive"
        for bi in sl_blocks.len {
            for k in n {
                if ssb_test(sl_livein[bi], k) { ssb_reset(sl_livein[bi], k); } else { ssb_set(sl_livein[bi], k); }
                if ssb_test(sl_liveout[bi], k) { ssb_reset(sl_liveout[bi], k); } else { ssb_set(sl_liveout[bi], k); }
            }
        }
    }
    var m: i64 = 0;
    for bi in sl_blocks.len {
        var started: bool[>..<] = [];
        var start: i64[>..<] = [];
        for k in n {
            started.push(ssb_test(sl_livein[bi], k));
            start.push(sl_bstart[bi]);
        }
        while m < sl_mk_block.len && sl_mk_block[m] == bi as i64 {
            let no = sl_mk_alloca[m];
            if sl_mk_start[m] {
                if !started[no] { started[no] = true; start[no] = sl_mk_inst[m]; }
            } else {
                if started[no] { ssb_set_range(sl_ranges[no], start[no], sl_mk_inst[m]); started[no] = false; }
            }
            m++;
        }
        for k in n { if started[k] { ssb_set_range(sl_ranges[k], start[k], sl_bend[bi]); } }
    }
}

// ---------------------------------------------------------------------------------------------
// StackLayout (SafeStackLayout.cpp; -safe-stack-layout is on)

var sly_handle: i32[>..<];      // StackObjects: value, size, alignment, live range
var sly_size: i64[>..<];
var sly_align: i64[>..<];
var sly_range: SsBits[>..<];
var sly_rstart: i64[>..<];      // Regions
var sly_rend: i64[>..<];
var sly_rrange: SsBits[>..<];
var sly_off_handle: i32[>..<];  // ObjectOffsets
var sly_off: i64[>..<];
var sly_max_align: i64 = 1;

fn sly_init(stack_align: i64) {
    sly_handle.clear(); sly_size.clear(); sly_align.clear(); sly_range.clear();
    sly_rstart.clear(); sly_rend.clear(); sly_rrange.clear();
    sly_off_handle.clear(); sly_off.clear();
    sly_max_align = stack_align;
}
fn sly_add_object(v: i32, size: i64, align: i64, r: SsBits) {
    sly_handle.push(v); sly_size.push(size); sly_align.push(align); sly_range.push(r);
    if align > sly_max_align { sly_max_align = align; }
}
fn sly_align_to(x: i64, a: i64) -> i64 { (x + a - 1) / a * a }
// AdjustStackOffset
fn sly_adjust(off: i64, size: i64, a: i64) -> i64 { sly_align_to(off + size, a) - size }

// Regions.insert(&Regions[j], R0)
fn sly_insert_region(j: i64, st: i64, en: i64, r: SsBits) {
    sly_rstart.push(0); sly_rend.push(0); sly_rrange.push(r);
    var q = sly_rstart.len - 1;
    while q > j {
        sly_rstart[q] = sly_rstart[q - 1]; sly_rend[q] = sly_rend[q - 1]; sly_rrange[q] = sly_rrange[q - 1];
        q--;
    }
    sly_rstart[j] = st; sly_rend[j] = en; sly_rrange[j] = r;
}

fn sly_layout_object(k: i64) {
    let size = sly_size[k];
    let a = sly_align[k];
    let r = sly_range[k];
    var start = sly_adjust(0, size, a);
    var end = start + size;
    for j in sly_rstart.len {
        if start >= sly_rend[j] { continue; }
        if ssb_any_common(r, sly_rrange[j]) {
            start = sly_adjust(sly_rend[j], size, a);
            end = start + size;
            continue;
        }
        if end <= sly_rend[j] { break; }
    }
    var last = if sly_rend.len == 0 { 0 } else { sly_rend[sly_rend.len - 1] };
    if end > last {
        if start > last {
            sly_rstart.push(last); sly_rend.push(start); sly_rrange.push(ssb_new(0, false));
            last = start;
        }
        sly_rstart.push(last); sly_rend.push(end); sly_rrange.push(r);
        last = end;
    }
    // split the starting and ending regions
    var j: i64 = 0;
    while j < sly_rstart.len {
        if start > sly_rstart[j] && start < sly_rend[j] {
            // R0 = R (copy, ending at Start) inserted before R, which now starts at Start
            sly_insert_region(j, sly_rstart[j], start, sly_rrange[j]);
            sly_rstart[j + 1] = start;
            j += 1;   // the loop's ++i: the next iteration looks at R (now starting at Start)
            continue;
        }
        if end > sly_rstart[j] && end < sly_rend[j] {
            sly_insert_region(j, sly_rstart[j], end, sly_rrange[j]);
            sly_rstart[j + 1] = end;
            break;
        }
        j++;
    }
    for q in sly_rstart.len {
        if start < sly_rend[q] && end > sly_rstart[q] { sly_rrange[q] = ssb_or(ssb_copy(sly_rrange[q]), r); }
        if end <= sly_rend[q] { break; }
    }
    sly_off_handle.push(sly_handle[k]);
    sly_off.push(end);
}

// computeLayout: the objects after the first are stable-sorted by size, largest first
fn sly_compute_layout() {
    if sly_handle.len > 2 {
        var idx: i64[>..<] = [];
        for k in 1..sly_handle.len { idx.push(k as i64); }
        // insertion sort: stable
        for a in 1..idx.len {
            var b = a;
            while b > 0 && sly_size[idx[b - 1]] < sly_size[idx[b]] { let t = idx[b - 1]; idx[b - 1] = idx[b]; idx[b] = t; b--; }
        }
        var h: i32[>..<] = [sly_handle[0]];
        var s: i64[>..<] = [sly_size[0]];
        var al: i64[>..<] = [sly_align[0]];
        var r: SsBits[>..<] = [sly_range[0]];
        for k in idx { h.push(sly_handle[k]); s.push(sly_size[k]); al.push(sly_align[k]); r.push(sly_range[k]); }
        sly_handle.clear(); sly_size.clear(); sly_align.clear(); sly_range.clear();
        for k in h.len { sly_handle.push(h[k]); sly_size.push(s[k]); sly_align.push(al[k]); sly_range.push(r[k]); }
    }
    for k in sly_handle.len { sly_layout_object(k as i64); }
}
fn sly_object_offset(v: i32) -> i64 { for x, k in sly_off_handle { if x == v { return sly_off[k]; } } fatal("internal: safe-stack: no offset"); return 0; }
fn sly_object_align(v: i32) -> i64 { for x, k in sly_handle { if x == v { return sly_align[k]; } } return 1; }
// getFrameSize(): the end of the last region
fn sly_frame_size() -> i64 { if sly_rend.len == 0 { 0 } else { sly_rend[sly_rend.len - 1] } }

// ---------------------------------------------------------------------------------------------
// SafeStack

let SS_STACK_ALIGN: i64 = 16;   // SafeStack::StackAlignment

fn ss_np(what: const u8[:]) { fatal(str("safe-stack: ", what, " is not ported yet")); }

var ss_fn: i32 = -1;
var ss_usp: i32 = -1;           // UnsafeStackPtr

// getStaticAllocaAllocationSize: AllocaInst::getAllocationSize, 0 if unknown or scalable
fn ss_alloca_size(ai: i32) -> i64 {
    let t = insts[inst_of(ai)].ty2;
    if dl_ty_scalable(t) { return 0; }
    let sz = dl_alloc_size(t);
    let n = op(ai, 0);
    if !is_cint(n) { return 0; }
    if ap_is_one(ci_ap(n)) { return sz; }
    if ty_bits(vals[n].ty) > 64 { return 0; }
    let c = cint_lo(n);
    if c != 0 && (sz as u64) > (0xFFFFFFFFFFFFFFFF / c) { return 0; }
    return ((sz as u64) * c) as i64;
}

// IsAccessSafe(Addr, AccessSize, AllocaPtr, AllocaSize)
fn ss_is_access_safe(addr: i32, size: i64, aptr: i32, asize: i64) -> bool {
    let e = sc_get_scev(addr);
    let b = sc_get_pointer_base(e);
    if !sc_is_unknown(b) || sc_value(b) != aptr { return false; }
    let x = sc_remove_pointer_base(e);
    let bw = sc_type_bits(sc_ty(x));
    let start = sc_get_unsigned_range(x);
    let sr = rg_new(ap_zero(bw), ap_u64(size as u64, bw));
    let acc = rg_add(start, sr);
    let ar = rg_new(ap_zero(bw), ap_u64(asize as u64, bw));
    return rg_contains(ar, acc);
}
// IsAccessSafe(Addr, TypeSize, ...): a scalable access is unsafe
fn ss_is_access_safe_ty(addr: i32, t: i32, aptr: i32, asize: i64) -> bool {
    if dl_ty_scalable(t) { return false; }
    return ss_is_access_safe(addr, dl_store_size(t), aptr, asize);
}

// MemIntrinsic: memcpy, memmove, memset and their .inline forms
fn ss_is_mem_intrinsic(i: i32) -> bool {
    let id = inst_iid(i);
    id == IID_memcpy || id == IID_memmove || id == IID_memset || id == IID_memset_inline || id == IID_memcpy_inline
}
fn ss_is_mem_transfer(i: i32) -> bool { let id = inst_iid(i); id == IID_memcpy || id == IID_memmove || id == IID_memcpy_inline }

// IsMemIntrinsicSafe(MI, U, AllocaPtr, AllocaSize): v is the used value
fn ss_is_mem_intrinsic_safe(mi: i32, v: i32, aptr: i32, asize: i64) -> bool {
    if ss_is_mem_transfer(mi) {
        if cb_arg(mi, 1) != v && cb_arg(mi, 0) != v { return true; }
    } else {
        if cb_arg(mi, 0) != v { return true; }
    }
    let len = cb_arg(mi, 2);
    if !is_cint(len) { return false; }
    return ss_is_access_safe(v, cint_lo(len) as! i64, aptr, asize);
}

// IsSafeStackAlloca(AllocaPtr, AllocaSize)
fn ss_is_safe_stack_alloca(aptr: i32, asize: i64) -> bool {
    var visited: i32[>..<] = [];
    var work: i32[>..<] = [aptr];
    while work.len > 0 {
        let v = work.pop();
        var u = vals[v].first_use;
        while u >= 0 {
            let i = uses[u].user;
            u = uses[u].next;
            let o = iop(i);
            if o == OP_LOAD {
                if !ss_is_access_safe_ty(v, vals[i].ty, aptr, asize) { return false; }
            } else if o == OP_VAARG {
            } else if o == OP_STORE {
                if v == op(i, 0) { return false; }
                if !ss_is_access_safe_ty(v, vals[op(i, 0)].ty, aptr, asize) { return false; }
            } else if o == OP_RET {
                return false;
            } else if o == OP_CALL || o == OP_INVOKE {
                if inst_is_lifetime_start_or_end(i) { continue; }
                if ss_is_mem_intrinsic(i) {
                    if !ss_is_mem_intrinsic_safe(i, v, aptr, asize) { return false; }
                    continue;
                }
                // a 'nocapture readnone' argument is safe
                for k in cb_nargs(i) {
                    if cb_arg(i, k) != v { continue; }
                    let nocap = cb_capture_info(i, k) == 0;
                    let rn = cb_param_has_attr(i, k, AK_ReadNone) || call_does_not_access_memory(i);
                    if !(nocap && rn) { return false; }
                }
            } else {
                if position(visited, i) < 0 { visited.push(i); work.push(i); }
            }
        }
    }
    return true;
}

// Argument::getParamByValType
fn ss_byval_type(a: i32) -> i32 { attrs[aset_find(arg_attrs(a), AK_ByVal)].ty }

var ss_static: i32[>..<];
var ss_dynamic: i32[>..<];
var ss_byval: i32[>..<];
var ss_returns: i32[>..<];
var ss_restore: i32[>..<];

// findInsts
fn ss_find_insts(fv: i32) {
    ss_static.clear(); ss_dynamic.clear(); ss_byval.clear(); ss_returns.clear(); ss_restore.clear();
    var b = func_first_block(fv);
    while b >= 0 {
        var i = block_first(b);
        while i >= 0 {
            let o = iop(i);
            if o == OP_ALLOCA {
                let size = ss_alloca_size(i);
                if !ss_is_safe_stack_alloca(i, size) {
                    if is_static_alloca(i) { ss_static.push(i); } else { ss_dynamic.push(i); }
                }
            } else if o == OP_RET {
                let ci = block_terminating_musttail(b);
                ss_returns.push(if ci >= 0 { ci } else { i });
            } else if o == OP_CALL {
                // setjmps require stack restore (the IntrinsicInst gcroot check after this is unreachable)
                if called_function(i) >= 0 && call_has_fn_attr(i, AK_ReturnsTwice) { ss_restore.push(i); }
            } else if o == OP_LANDINGPAD {
                ss_restore.push(i);
            }
            i = inst_next(i);
        }
        b = block_next(b);
    }
    for k in func_nargs(fv) {
        let a = func_arg(fv, k);
        if !arg_has_attr(a, AK_ByVal) { continue; }
        let size = dl_store_size(ss_byval_type(a));
        if ss_is_safe_stack_alloca(a, size) { continue; }
        ss_byval.push(a);
    }
}

// the IRBuilder's state, for a nested builder
struct SsIrb { bb: i32, pos: i32, head: bool, dl: i32 }
fn ss_irb_save() -> SsIrb { SsIrb { bb: irb_bb, pos: irb_pos, head: irb_head, dl: irb_dl } }
fn ss_irb_restore(s: SsIrb) { irb_bb = s.bb; irb_pos = s.pos; irb_head = s.head; irb_dl = s.dl; }
// IRBuilder::SetInsertPoint(I)
fn ss_set_before(i: i32) { irb_set_before(i); }

// CreatePtrAdd(Ptr, ConstantInt(i32, off), Name)
fn ss_ptr_add(p: i32, off: i64, name: const u8[:]) -> i32 {
    let c = c_int(T_I32, off);
    let ix: i32[1] = [c];
    return irb_gep(T_I8, p, ix[..], 0, name, name.len > 0);
}
// CreateIntrinsic(ptr, Intrinsic::ptrmask, {P, Mask}) (never folded here)
fn ss_ptrmask(p: i32, mask: i64) -> i32 {
    let ov: i32[2] = [ss_sptr(), ss_addr_ty()];
    let m = c_int(ss_addr_ty(), mask);
    let av: i32[2] = [p, m];
    let none: i32[0] = [];
    return irb_intrinsic_call(IID_ptrmask, ov[..], av[..], none[..]);
}
// CreateAlloca(Ty, nullptr, Name): the preferred alignment, array size i32 1
fn ss_create_alloca(t: i32, name: const u8[:]) -> i32 {
    let ai = create_inst(OP_ALLOCA, ty_ptr(dl_alloca_addr_space as i64), [c_int(T_I32, 1)]);
    insts[inst_of(ai)].ty2 = t;
    sr_set_inst_align(ai, dl_align(t, false));
    return irb_insert(ai, name, name.len > 0);
}
// StackPtrTy: DL.getAllocaPtrType; AddrTy: DL.getAddressType(StackPtrTy)
fn ss_sptr() -> i32 { ty_ptr(dl_alloca_addr_space) }
fn ss_addr_ty() -> i32 { ty_int(dl_ptr(dl_alloca_addr_space).idx) }
fn ss_load_ptr(p: i32, name: const u8[:]) -> i32 { irb_load(ss_sptr(), p, dl_align(ss_sptr(), true), false, name, name.len > 0) }
fn ss_store(v: i32, p: i32) -> i32 { irb_store(v, p, dl_align(vals[v].ty, true), false) }
// a call of a FunctionCallee (getOrInsertFunction: an existing global of that name is the callee as it is)
fn ss_call_fn(name: const u8[:], fty: i32, args: const i32[:]) -> i32 {
    let m = globs[glob_of(ss_fn)].module;
    let ex = symtab_lookup(modules[m].symtab, intern(name));
    let f = if ex >= 0 { ex } else { module_get_or_insert_function(name, fty, 0) };
    var opsv: i32[>..<] = [];
    for a in args { opsv.push(a); }
    opsv.push(f);
    let rt = ints[types[fty].a];   // the function type's return type
    let c = create_inst(OP_CALL, rt, opsv);
    insts[inst_of(c)].ty2 = fty;
    return irb_insert(c, "", false);
}

// replaceDbgDeclare(Address, NewAddress, DIB, DIExpression::ApplyOffset, Offset)
fn ss_replace_dbg_declare(addr: i32, nv: i32, off: i64) {
    var all: i32[>..<] = [];
    find_dbg_users(addr, all);
    for r in all {
        if dbgrecs[r].kind as i64 != DR_DECLARE { continue; }
        var ops: i64[>..<] = [];
        sv_append_offset(ops, off);
        dbgrecs[r].expr = go_prepend_opcodes(dbgrecs[r].expr, ops, false);
        dbg_replace_location_op_idx(r, 0, nv);
    }
}
// replaceDbgValueForAlloca(AI, NewAllocaAddress, DIB, Offset)
fn ss_replace_dbg_value_for_alloca(ai: i32, nv: i32, off: i64) {
    var rs: i32[>..<] = [];
    find_dbg_values(ai, rs);
    for r in rs {
        let e = dbgrecs[r].expr;
        if e < 0 || diexpr_nelems(e) < 1 || diexpr_elem(e, 0) != 0x06 { continue; }   // DW_OP_deref
        if off != 0 {
            var ops: i64[>..<] = [];
            sv_append_offset(ops, off);
            dbgrecs[r].expr = go_prepend_opcodes(e, ops, false);
        }
        dbg_replace_location_op_idx(r, 0, nv);
    }
}

// getStackGuard(IRB, F)
fn ss_get_stack_guard(m: i32) -> i32 {
    let g = sp_ir_stack_guard(m);
    if g < 0 {
        sp_insert_ssp_declarations(m);
        let none: i32[0] = [];
        return irb_intrinsic_call(IID_stackguard, none[..], none[..], none[..]);
    }
    return ss_load_ptr(g, "StackGuard");
}

// checkStackGuard(IRB at RI, F, RI, StackGuardSlot, StackGuard)
fn ss_check_stack_guard(ri: i32, slot: i32, sguard: i32) {
    irb_set_prefix("");
    ss_set_before(ri);
    let v = ss_load_ptr(slot, "");
    let cmp = create_inst(OP_ICMP, T_I1, [sguard, v]);
    insts[inst_of(cmp)].pred = P_NE as u8;
    irb_insert(cmp, "", false);
    // createBranchWeights(SuccessProb, FailureProb) of getBranchProbStackProtector
    let ws: u64[2] = [2147481600, 2048];
    let term = split_block_and_insert_if_then(cmp, ri, true, pd_create(ws[..], false));
    if sp_tt.os == TOS_OpenBSD { ss_np("OpenBSD (no __stack_chk_fail libcall)"); }
    irb_set_before(term);
    let fty = ty_func_of(T_VOID, [], false);
    let none: i32[0] = [];
    ss_call_fn("__stack_chk_fail", fty, none[..]);
}

// getSafeStackPointerLocation (X86, then TargetLoweringBase's default: __safestack_unsafe_stack_ptr)
fn ss_safe_stack_pointer_location(m: i32) -> i32 {
    let as_: i64 = if x86_code_model == CM_KERNEL { 256 } else { 257 };
    if tt_is_android(sp_tt) { return ce_cast(OP_INTTOPTR, c_int(T_I32, 0x48), ty_ptr(as_)); }
    if sp_tt.os == TOS_Fuchsia { return ce_cast(OP_INTTOPTR, c_int(T_I32, 0x18), ty_ptr(as_)); }
    let name = "__safestack_unsafe_stack_ptr";
    let ex = symtab_lookup(modules[m].symtab, intern(name));
    if ex >= 0 {
        if vals[ex].kind != VK_GVAR { ss_np("a non-variable named __safestack_unsafe_stack_ptr"); }
        if globs[glob_of(ex)].vty != ss_sptr() { fatal("__safestack_unsafe_stack_ptr must have void* type"); }
        if globs[glob_of(ex)].tls == 0 { fatal("__safestack_unsafe_stack_ptr must be thread-local"); }
        return ex;
    }
    // new GlobalVariable(M, ptr, false, External, nullptr, Name, nullptr, InitialExecTLSModel)
    let gv = ig_new_gvar(m, ss_sptr(), false, LK_EXTERNAL, -1, 3, 0);
    globs[glob_of(gv)].is_decl = 1;
    module_append_global(gv);
    set_name(gv, name);
    return gv;
}

// moveStaticAllocasToUnsafeStack: the unsafe stack top after the static allocas
fn ss_move_static_allocas(fv: i32, bp0: i32, slot: i32) -> i32 {
    var bp = bp0;
    if ss_static.len == 0 && ss_byval.len == 0 { return bp; }
    sl_init(fv, ss_static);
    let coloring = flag_bool("safe-stack-coloring", true);
    if coloring { sl_run(); }
    // drop the lifetime markers of these allocas (the operand bitcast is gone with typed pointers)
    for mk in sl_insts { if mk >= 0 { inst_erase_from_parent(mk); } }
    if !flag_bool("safe-stack-layout", true) { ss_np("-safe-stack-layout=0"); }
    sly_init(SS_STACK_ALIGN);
    if slot >= 0 { sly_add_object(slot, ss_alloca_size(slot), sr_inst_align(slot), sl_full_range()); }
    for a in ss_byval {
        let t = ss_byval_type(a);
        var size = dl_store_size(t);
        if size == 0 { size = 1; }
        var al = dl_align(t, false);
        let pa = aset_int_misc(arg_attrs(a), AK_Alignment) as i64;
        if pa > al { al = pa; }
        sly_add_object(a, size, al, sl_full_range());
    }
    for ai in ss_static {
        var size = ss_alloca_size(ai);
        if size == 0 { size = 1; }
        let r = if coloring { sl_ranges[sl_alloca_no(ai)] } else { ssb_new(1, true) };
        sly_add_object(ai, size, sr_inst_align(ai), r);
    }
    sly_compute_layout();
    let fa = sly_max_align;
    irb_set_prefix("");
    if fa > SS_STACK_ALIGN {
        irb_set_before(inst_next(bp));
        bp = ss_ptrmask(bp, ~(fa - 1));
    }
    irb_set_before(inst_next(bp));
    if slot >= 0 {
        let off = sly_object_offset(slot);
        let na = ss_ptr_add(bp, -off, "");
        rauw(slot, na);
        inst_erase_from_parent(slot);
    }
    for a in ss_byval {
        let off = sly_object_offset(a);
        let al = sly_object_align(a);
        let t = ss_byval_type(a);
        var size = dl_store_size(t);
        if size == 0 { size = 1; }
        let o = ss_ptr_add(bp, -off, "");
        if vals[o].ty != vals[a].ty { ss_np("a byval argument outside the alloca address space"); }
        ss_replace_dbg_declare(a, bp, -off);
        rauw(a, o);
        irb_set_before(inst_next(o));
        let pa = aset_int_misc(arg_attrs(a), AK_Alignment) as i64;
        irb_memcpy(o, al, a, pa, c_int(T_I64, size), false);
    }
    for ai in ss_static {
        irb_set_before(ai);
        let off = sly_object_offset(ai);
        ss_replace_dbg_declare(ai, bp, -off);
        ss_replace_dbg_value_for_alloca(ai, bp, -off);
        while vals[ai].first_use >= 0 {
            let u = vals[ai].first_use;
            let user = uses[u].user;
            if inst_is_lifetime_start_or_end(user) { inst_erase_from_parent(user); continue; }
            let is_phi = iop(user) == OP_PHI;
            var ib = user;
            var inc: i32 = -1;
            if is_phi {
                inc = phi_block(user, (u - vals[user].ops) as i64);
                ib = block_terminator(inc);
            }
            let save = ss_irb_save();
            irb_set_before(ib);
            let off_v = ss_ptr_add(bp, -off, "");
            // CreateAddrSpaceCast(Off, AI->getType(), AI->getName() + ".unsafe"): a no-op for the same type
            var nm: u8[>..] = [];
            nm.append(val_name(ai));
            nm.append(".unsafe");
            let o = irb_cast(OP_ADDRSPACECAST, off_v, vals[ai].ty, nm, true);
            ss_irb_restore(save);
            if is_phi {
                // setIncomingValueForBlock: every entry of that block
                for k in phi_nincoming(user) { if phi_block(user, k) == inc { set_op(user, k, o); } }
            } else {
                use_set(u, o);
            }
        }
        inst_erase_from_parent(ai);
    }
    let frame = sly_align_to(sly_frame_size(), SS_STACK_ALIGN);
    let mdo: i32[2] = [md_string("unsafe-stack-size"), md_value(c_int(T_I32, frame))];
    glob_set_md(fv, MDK_ANNOTATION, md_get(MK_TUPLE, -1, mdo[..], false));
    irb_set_before(inst_next(bp));
    let top = ss_ptr_add(bp, -frame, "unsafe_stack_static_top");
    ss_store(top, ss_usp);
    return top;
}

// createStackRestorePoints
fn ss_create_stack_restore_points(static_top: i32, need_dynamic_top: bool) -> i32 {
    if ss_restore.len == 0 { return -1; }
    var dtop: i32 = -1;
    if need_dynamic_top {
        dtop = ss_create_alloca(ss_sptr(), "unsafe_stack_dynamic_ptr");
        ss_store(static_top, dtop);
    }
    for i in ss_restore {
        irb_set_before(inst_next(i));
        let cur = if dtop >= 0 { ss_load_ptr(dtop, "") } else { static_top };
        ss_store(cur, ss_usp);
    }
    return dtop;
}

// moveDynamicAllocasToUnsafeStack
fn ss_move_dynamic_allocas(fv: i32, dtop: i32) {
    for ai in ss_dynamic {
        irb_set_prefix("");
        irb_set_before(ai);
        // CreateAllocationSize(AddrTy, AI)
        let at = ss_addr_ty();
        var size = c_int(at, dl_alloc_size(insts[inst_of(ai)].ty2));
        if dl_ty_scalable(insts[inst_of(ai)].ty2) { ss_np("a scalable dynamic alloca"); }
        let n = op(ai, 0);
        if !(is_cint(n) && ap_is_one(ci_ap(n))) {
            var nz = n;
            let nb = ty_bits(vals[n].ty);
            if nb < ty_bits(at) { nz = irb_cast(OP_ZEXT, n, at, "", false); } else if nb > ty_bits(at) { nz = irb_cast(OP_TRUNC, n, at, "", false); }
            size = irb_binop(OP_MUL, nz, size, "", false);
        }
        var sp = ss_load_ptr(ss_usp, "");
        let neg = irb_binop(OP_SUB, c_int(at, 0), size, "", false);
        let nix: i32[1] = [neg];
        sp = irb_gep(T_I8, sp, nix[..], 0, "", false);
        var al = sr_inst_align(ai);
        if al < SS_STACK_ALIGN { al = SS_STACK_ALIGN; }
        let top = ss_ptrmask(sp, ~(al - 1));
        ss_store(top, ss_usp);
        if dtop >= 0 { ss_store(top, dtop); }
        // CreatePointerCast(NewTop, AI->getType())
        let nai = irb_ptr_cast(top, vals[ai].ty, "");
        if vals[ai].name >= 0 && is_inst(nai) { cu_take_name(nai, ai); }
        ss_replace_dbg_declare(ai, nai, 0);
        rauw(ai, nai);
        inst_erase_from_parent(ai);
    }
    if ss_dynamic.len == 0 { return; }
    var b = func_first_block(fv);
    while b >= 0 {
        var i = block_first(b);
        while i >= 0 {
            let ni = inst_next(i);
            let id = inst_iid(i);
            if id == IID_stacksave {
                irb_set_before(i);
                let l = ss_load_ptr(ss_usp, "");
                cu_take_name(l, i);
                rauw(i, l);
                inst_erase_from_parent(i);
            } else if id == IID_stackrestore {
                irb_set_before(i);
                ss_store(cb_arg(i, 0), ss_usp);
                inst_erase_from_parent(i);
            }
            i = ni;
        }
        b = block_next(b);
    }
}

// BasicBlock::getFirstInsertionPt
fn ss_first_insertion_pt(bb: i32) -> i32 {
    var i = block_first(bb);
    while i >= 0 && (iop(i) == OP_PHI || inst_is_eh_pad(i)) { i = inst_next(i); }
    return i;
}

// SafeStack::run
fn ss_run(fv: i32) -> bool {
    ss_fn = fv;
    let m = globs[glob_of(fv)].module;
    sp_tt = triple_parse(tli_triple_str(m));
    // the legacy pass builds a ScalarEvolution of its own
    scev_invalidate(fv);
    scev_get(fv);
    ss_find_insts(fv);
    if ss_static.len == 0 && ss_dynamic.len == 0 && ss_byval.len == 0 && ss_restore.len == 0 { return false; }
    let entry = func_entry(fv);
    irb_set_prefix("");
    irb_set_at(entry, ss_first_insertion_pt(entry), true);
    let sp = func_subprogram(fv);
    if sp >= 0 { irb_dl = di_location_get(di_int(sp, "scopeLine"), 0, sp, -1, false); }
    if flag_bool("safestack-use-pointer-address", false) {
        let fty = ty_func_of(T_PTR, [], false);
        let none: i32[0] = [];
        ss_usp = ss_call_fn("__safestack_pointer_address", fty, none[..]);
    } else {
        ss_usp = ss_safe_stack_pointer_location(m);
    }
    let bp = ss_load_ptr(ss_usp, "unsafe_stack_ptr");
    var slot: i32 = -1;
    if func_has_fn_attr(fv, AK_StackProtect) || func_has_fn_attr(fv, AK_StackProtectStrong) || func_has_fn_attr(fv, AK_StackProtectReq) {
        let sguard = ss_get_stack_guard(m);
        slot = ss_create_alloca(ss_sptr(), "");
        ss_store(sguard, slot);
        for ri in ss_returns {
            let save = ss_irb_save();
            ss_check_stack_guard(ri, slot, sguard);
            ss_irb_restore(save);
        }
    }
    let static_top = ss_move_static_allocas(fv, bp, slot);
    let dtop = ss_create_stack_restore_points(static_top, ss_dynamic.len > 0);
    ss_move_dynamic_allocas(fv, dtop);
    for ri in ss_returns {
        irb_set_before(ri);
        ss_store(bp, ss_usp);
    }
    // TryInlinePointerAddress
    if is_inst(ss_usp) && iop(ss_usp) == OP_CALL && !func_has_fn_attr(fv, AK_OptimizeNone) {
        let callee = called_function(ss_usp);
        if callee >= 0 && !func_is_decl(callee) { ss_np("inlining a defined __safestack_pointer_address"); }
    }
    return true;
}

// SafeStackLegacyPass::runOnFunction / SafeStackPass::run
fn safe_stack_run(fv: i32) -> bool {
    if !func_has_fn_attr(fv, AK_SafeStack) || func_is_decl(fv) { return false; }
    return ss_run(fv);
}
