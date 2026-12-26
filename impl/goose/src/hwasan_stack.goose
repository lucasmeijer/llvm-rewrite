// HWAddressSanitizer stack tagging: a port of llvm/lib/Transforms/Instrumentation/HWAddressSanitizer.cpp's
// instrumentStack, tagAlloca, retagMask, getAllocaTag, with memtag:: from llvm/lib/Transforms/Utils/
// MemoryTaggingSupport.cpp (StackInfoBuilder::visit / getAllocaInterestingness, getUntagLocationIfFunctionExit,
// isSupportedLifetime, forAllReachableExits, annotateDebugRecords, alignAndPadAlloca) and isReachableImpl from
// llvm/lib/Analysis/CFG.cpp (a stop set, an exclusion set, DominatorTree and LoopInfo; no CycleInfo).
import std;
import ir;
import irutil;
import instinfo;
import gen_iids;
import datalayout;
import sroa;
import domtree;
import loopinfo;
import aautil;
import dinfo;
import salvage;
import globalopt;
import mem2reg;
import instsimplify;
import cfgutil;
import ic_builder;
import asan_common;
import asan;
import stack_safety;
import scev;
import hwasan;
import hwasan_fn;

// ---------------------------------------------------------------------------------------------
// memtag::StackInfo: AllocasToInstrument (a MapVector: entries in first-touch order), RetVec, CallsReturnTwice

var hws_ai: i32[>..<];          // AllocaInfo::AI per entry
var hws_map: HMap;              // alloca -> entry
var hws_lt_e: i32[>..<];        // lifetime markers in order: entry,
var hws_lt_i: i32[>..<];        //   the intrinsic,
var hws_lt_s: bool[>..<];       //   start (LifetimeStart) or end (LifetimeEnd)
var hws_dv_e: i32[>..<];        // DbgVariableRecords: entry, record
var hws_dv_r: i32[>..<];
var hws_bi_e: i32[>..<];        // BBInfos (MapVector<BasicBlock *, BBInfo> per entry): entry, block, First, Last
var hws_bi_bb: i32[>..<];
var hws_bi_first: i64[>..<];    // 0 = not_intrinsic, IID_lifetime_start / IID_lifetime_end
var hws_bi_last: i64[>..<];
var hws_rets: i32[>..<];        // RetVec
var hws_returns_twice: bool = false;

fn hws_reset() {
    hws_ai.clear(); hm_clear(hws_map);
    hws_lt_e.clear(); hws_lt_i.clear(); hws_lt_s.clear();
    hws_dv_e.clear(); hws_dv_r.clear();
    hws_bi_e.clear(); hws_bi_bb.clear(); hws_bi_first.clear(); hws_bi_last.clear();
    hws_rets.clear();
    hws_returns_twice = false;
}
fn hws_nallocas() -> i64 { hws_ai.len }

// Info.AllocasToInstrument[AI]
fn hws_entry(ai: i32) -> i64 {
    let k = (ai as i64) as u64;
    let e = hm_get(hws_map, k, -1);
    if e >= 0 { return e; }
    hws_ai.push(ai);
    hm_put(hws_map, k, hws_ai.len - 1);
    return hws_ai.len - 1;
}

let HWS_UNINTERESTING = 0;
let HWS_INTERESTING = 1;
let HWS_SAFE = 2;

// StackInfoBuilder::getAllocaInterestingness(AI)
fn hws_interestingness(ai: i32) -> i64 {
    let known, size, scalable = asn_alloca_size(ai);
    let bits = insts[inst_of(ai)].bits;
    if known && !scalable && is_static_alloca(ai) && size != 0 && !is_alloca_promotable(ai) && (bits & 1) == 0 && (bits & 2) == 0 {
        if !(hwa_ssi && stk_is_safe(ai)) { return HWS_INTERESTING; }
        return HWS_SAFE;
    }
    return HWS_UNINTERESTING;
}

fn hws_add_dvr_if_interesting(v: i32, r: i32) {
    if v < 0 || !is_inst_op(v, OP_ALLOCA) { return; }
    if hws_interestingness(v) != HWS_INTERESTING { return; }
    let e = hws_entry(v);
    var last: i32 = -1;
    for x, k in hws_dv_e { if x as i64 == e { last = hws_dv_r[k]; } }
    if last != r { hws_dv_e.push(e as i32); hws_dv_r.push(r); }
}

fn hws_md_value(m: i32) -> i32 { if m >= 0 && mds[m].kind == MK_VALUE { mds[m].extra } else { -1 } }

// BasicBlock::getTerminatingMustTailCall()
fn hws_terminating_musttail(bb: i32) -> i32 {
    let t = block_terminator(bb);
    if t < 0 || iop(t) != OP_RET || t == block_first(bb) { return -1; }
    var p = inst_prev(t);
    if p < 0 { return -1; }
    if nops(t) > 0 {
        var rv = op(t, 0);
        if rv != p { return -1; }
        if iop(p) == OP_BITCAST {
            rv = op(p, 0);
            p = inst_prev(p);
            if p < 0 || rv != p { return -1; }
        }
    }
    if iop(p) == OP_CALL && insts[inst_of(p)].pred == 2 { return p; }
    return -1;
}

// StackInfoBuilder::visit(ORE, Inst)
fn hws_visit(i: i32) {
    var r = inst_first_dbg(i);
    while r >= 0 {
        let k = dbgrecs[r].kind as i64;
        if k != DR_LABEL {
            var ops: i32[>..<] = [];
            dbg_location_ops(r, ops);
            for v in ops { hws_add_dvr_if_interesting(v, r); }
            if k == DR_ASSIGN { hws_add_dvr_if_interesting(hws_md_value(dbgrecs[r].addr), r); }
        }
        r = dbgrecs[r].next;
    }
    let o = iop(i);
    if o == OP_CALL && call_has_fn_attr(i, AK_ReturnsTwice) { hws_returns_twice = true; }
    if o == OP_ALLOCA {
        if hws_interestingness(i) == HWS_INTERESTING { hws_entry(i); }
        return;
    }
    let id = inst_iid(i);
    if id == IID_lifetime_start || id == IID_lifetime_end {
        let ai = cb_arg(i, 0);
        if !is_inst_op(ai, OP_ALLOCA) || hws_interestingness(ai) != HWS_INTERESTING { return; }
        let e = hws_entry(ai) as i32;
        let bb = inst_parent(i);
        var bi: i64 = -1;
        for x, k in hws_bi_e { if x == e && hws_bi_bb[k] == bb { bi = k as i64; } }
        if bi < 0 {
            hws_bi_e.push(e); hws_bi_bb.push(bb); hws_bi_first.push(0); hws_bi_last.push(0);
            bi = hws_bi_e.len - 1;
        }
        if id == IID_lifetime_start { hws_lt_e.push(e); hws_lt_i.push(i); hws_lt_s.push(true); }
        else if hws_bi_last[bi] != IID_lifetime_end { hws_lt_e.push(e); hws_lt_i.push(i); hws_lt_s.push(false); }
        hws_bi_last[bi] = id as i64;
        if hws_bi_first[bi] == 0 { hws_bi_first[bi] = id as i64; }
        return;
    }
    // getUntagLocationIfFunctionExit(Inst)
    if o == OP_RET {
        let ci = hws_terminating_musttail(inst_parent(i));
        hws_rets.push(if ci >= 0 { ci } else { i });
    } else if o == OP_RESUME || o == OP_CLEANUPRET {
        hws_rets.push(i);
    }
}

fn hws_markers(e: i64, start: bool, out: i32[>..<]&) {
    for x, k in hws_lt_e { if x as i64 == e && hws_lt_s[k] == start { out.push(hws_lt_i[k]); } }
}

// ---------------------------------------------------------------------------------------------
// isReachableImpl(Worklist, StopSet, ExclusionSet (given), DT, LI, CI = nullptr); the worklist is consumed

fn hws_contains(xs: const i32[:], x: i32) -> bool { for y in xs { if y == x { return true; } } return false; }

fn hws_reachable(wl: i32[>..<]&, stop: const i32[:], excl: const i32[:]) -> bool {
    var use_dt = true;
    for b in stop { if !dt_has_node(DT_DOM, b) { use_dt = false; break; } }
    if excl.len > 0 { use_dt = false; }
    var holes: i32[>..<] = [];
    for b in excl { let l = cfr_outermost_loop(b); if l >= 0 { holes.push(l); } }
    var stop_loops: i32[>..<] = [];
    for b in stop { let l = cfr_outermost_loop(b); if l >= 0 { stop_loops.push(l); } }
    var limit = CFG_MAX_BBS_TO_EXPLORE;
    ss_clear(SS_REACH);
    while wl.len > 0 {
        let bb = wl.pop();
        if !ss_add(SS_REACH, bb) { continue; }
        if hws_contains(stop, bb) { return true; }
        if hws_contains(excl, bb) { continue; }
        if use_dt { for s in stop { if dt_dominates_block(DT_DOM, bb, s) { return true; } } }
        var outer = cfr_outermost_loop(bb);
        if outer >= 0 {
            if hws_contains(holes, outer) { outer = -1; }
            else if hws_contains(stop_loops, outer) { return true; }
        }
        limit--;
        if limit == 0 { return true; }
        if outer >= 0 { loop_exit_blocks_into(outer, wl); }
        else { for k in block_nsucc(bb) { wl.push(block_succ(bb, k)); } }
    }
    return false;
}

// PostDominatorTree::dominates(I1, I2)
fn hws_pdt_dominates(i1: i32, i2: i32) -> bool {
    let b1 = inst_parent(i1);
    let b2 = inst_parent(i2);
    if b1 != b2 { return dt_dominates_block(DT_POST, b1, b2); }
    if iop(i1) == OP_PHI && iop(i2) == OP_PHI { return false; }
    var i = block_first(b1);
    while i != i1 && i != i2 { i = inst_next(i); }
    return i == i2;
}

// memtag::isSupportedLifetime(AInfo, DT, LI)
fn hws_is_supported_lifetime(e: i64) -> bool {
    var starts: i32[>..<] = [];
    hws_markers(e, true, starts);
    if starts.len == 0 { return false; }
    var last_end: i32[>..<] = [];
    var first_end: i32[>..<] = [];
    var start_blocks: i32[>..<] = [];
    for x, k in hws_bi_e {
        if x as i64 != e { continue; }
        let bb = hws_bi_bb[k];
        if hws_bi_last[k] == IID_lifetime_end { for j in block_nsucc(bb) { last_end.push(block_succ(bb, j)); } }
        else if !hws_contains(start_blocks, bb) { start_blocks.push(bb); }
        if hws_bi_first[k] == IID_lifetime_end && !hws_contains(first_end, bb) { first_end.push(bb); }
    }
    if last_end.len == 0 || first_end.len == 0 { return true; }
    return !hws_reachable(last_end, first_end, start_blocks);
}

// memtag::forAllReachableExits(DT, PDT, LI, AInfo, RetVec, Callback): the callback's instructions, in order
fn hws_reachable_exits(e: i64, out: i32[>..<]&) {
    var starts: i32[>..<] = [];
    var ends: i32[>..<] = [];
    hws_markers(e, true, starts);
    hws_markers(e, false, ends);
    if ends.len == 1 && starts.len == 1 && hws_pdt_dominates(ends[0], starts[0]) { out.push(ends[0]); return; }
    var end_blocks: i32[>..<] = [];
    var start_blocks: i32[>..<] = [];
    for x, k in hws_bi_e {
        if x as i64 != e { continue; }
        if hws_bi_last[k] == IID_lifetime_end { if !hws_contains(end_blocks, hws_bi_bb[k]) { end_blocks.push(hws_bi_bb[k]); } }
        else { start_blocks.push(hws_bi_bb[k]); }
    }
    if start_blocks.len > 0 {
        for ri in hws_rets {
            var wl: i32[>..<] = [];
            for b in start_blocks { wl.push(b); }
            let rb = inst_parent(ri);
            if !hws_contains(end_blocks, rb) {
                let stop: i32[1] = [rb];
                if hws_reachable(wl, stop[..], end_blocks) { out.push(ri); }
            }
        }
    }
    for x in ends { out.push(x); }
}

// ---------------------------------------------------------------------------------------------
// Tagging

// retagMask(AllocaNo)
fn hws_retag_mask(n: i64) -> u64 {
    if hwa_tt.arch == TA_x86_64 { return (n as u64) & hwa_tag_mask; }
    let fast: u64[36] = [0, 128, 64, 192, 32, 96, 224, 112, 240, 48, 16, 120, 248, 56, 24, 8, 124, 252, 60, 28, 12, 4,
                         126, 254, 62, 30, 14, 6, 2, 127, 63, 31, 15, 7, 3, 1];
    return fast[n % 36];
}

// tagAlloca(IRB, AI, Tag, Size)
fn hws_tag_alloca(ai: i32, tag0: i32, size0: u64) {
    let oa = hwa_object_align() as u64;
    let aligned = (size0 + oa - 1) / oa * oa;
    var size = size0;
    if !hwa_short_granules { size = aligned; }
    let tag = irb_cast(OP_TRUNC, tag0, T_I8, "", false);
    if hwa_with_calls {
        let p = irb_ptr_cast(ai, ty_ptr(0), "");
        hwa_call(hwa_tag_memory, [p, tag, hwa_ci(aligned)]);
        return;
    }
    let shadow_size = size >> (hwa_map_scale as u64);
    let addr_long = hwa_untag_pointer(hwa_ptrtoint(ai));
    let sp = hwa_mem_to_shadow(addr_long);
    if shadow_size != 0 { irb_memset(sp, tag, c_int(T_I64, shadow_size as! i64), 1, false); }
    if size != aligned {
        let rem = c_int(T_I8, (size % oa) as! i64);
        let g1 = irb_gep(T_I8, sp, [c_int(T_I32, shadow_size as! i64)], 0, "", false);
        irb_store(rem, g1, 1, false);
        let p = irb_ptr_cast(ai, ty_ptr(0), "");
        let g2 = irb_gep(T_I8, p, [c_int(T_I32, (aligned - 1) as! i64)], 0, "", false);
        irb_store(tag, g2, 1, false);
    }
}

fn hws_alloca_size(ai: i32) -> u64 { let k, s, sc = asn_alloca_size(ai); return s; }

// memtag::annotateDebugRecords(Info, Tag)
fn hws_annotate_debug_records(e: i64, tag: u64) {
    let ai = hws_ai[e];
    for x, k in hws_dv_e {
        if x as i64 != e { continue; }
        let r = hws_dv_r[k];
        let ops: i64[2] = [0x1002, tag as! i64];   // DW_OP_LLVM_tag_offset, Tag
        let l = dbgrecs[r].loc;
        let is_list = l >= 0 && mds[l].kind == MK_DIARGLIST;
        let n: i64 = if is_list { mds[l].nops as i64 } else { 1 };
        for j in n {
            let lv = if is_list { hws_md_value(md_op(dbgrecs[r].loc, j)) } else { hws_md_value(dbgrecs[r].loc) };
            if lv == ai { dbgrecs[r].expr = sv_append_ops_to_arg(dbgrecs[r].expr, ops[..], j, false); }
        }
        if dbgrecs[r].kind as i64 == DR_ASSIGN && hws_md_value(dbgrecs[r].addr) == ai {
            var pops: i64[>..<] = [];
            pops.push(0x1002);
            pops.push(tag as! i64);
            dbgrecs[r].aexpr = go_prepend_opcodes(dbgrecs[r].aexpr, pops, false);
        }
    }
}

fn hws_inst_align(i: i32) -> i64 { let a = insts[inst_of(i)].align; return if a == 0 { 1 } else { (1 as i64) << (a - 1) as i64 }; }

// memtag::alignAndPadAlloca(Info, Alignment)
fn hws_align_and_pad(e: i64, alignment: i64) {
    let ai = hws_ai[e];
    let cur = hws_inst_align(ai);
    let na = if cur > alignment { cur } else { alignment };
    insts[inst_of(ai)].align = (log2_exact(na) + 1) as u8;
    let size = hws_alloca_size(ai);
    let a = alignment as u64;
    let aligned = (size + a - 1) / a * a;
    if size == aligned { return; }
    let n = op(ai, 0);
    let ty2 = insts[inst_of(ai)].ty2;
    let is_array = !(vals[n].kind == VK_CINT && cint_lo(n) == 1 && ty_bits(vals[n].ty) <= 64);
    let at = if is_array { ty_array(ty2, cint_lo(n) as! i64) } else { ty2 };
    let pty = ty_array(T_I8, (aligned - size) as! i64);
    let st = hwa_struct_of([at, pty]);
    let nai = create_inst(OP_ALLOCA, vals[ai].ty, [c_int(T_I32, 1)]);
    insts[inst_of(nai)].ty2 = st;
    insts[inst_of(nai)].as_ = insts[inst_of(ai)].as_;
    inst_insert_before(nai, ai);
    cu_take_name(nai, ai);
    insts[inst_of(nai)].align = insts[inst_of(ai)].align;
    insts[inst_of(nai)].bits = insts[inst_of(ai)].bits & 3;
    ic::inst_copy_metadata(nai, ai);
    rauw(ai, nai);
    inst_erase_from_parent(ai);
    hws_ai[e] = nai;
}

// instrumentStack(ORE, SInfo, StackTag, UARTag, DT, PDT, LI)
fn hws_instrument_stack(f: i32, stack_tag: i32, uar: i32) {
    dt_recalculate(f, DT_DOM);
    dt_recalculate(f, DT_POST);
    li_invalidate(f);
    li_get(f);
    let oa = hwa_object_align() as u64;
    for e in hws_ai.len {
        let ai = hws_ai[e];
        hwa_irb_before(inst_next(ai));
        var tag: i32 = -1;
        if hwa_cl_tags_with_calls {
            let none: i32[0] = [];
            tag = irb_cast(OP_ZEXT, hwa_call(hwa_generate_tag, none[..]), hwa_intptr, "", false);
        } else {
            tag = hwa_bin(OP_XOR, stack_tag, c_int(vals[stack_tag].ty, hws_retag_mask(e) as! i64));
        }
        let ai_long = hwa_ptrtoint(ai);
        let ai_notag = hwa_untag_pointer(ai_long);
        let repl = hwa_tag_pointer(vals[ai].ty, ai_notag, tag);
        var nm: u8[>..] = [];
        if vals[ai].name >= 0 { nm.append(val_name(ai)); } else { nm.append("alloca."); nm.append(str(e)); }
        nm.append(".hwasan");
        set_name(repl, nm);
        let size = hws_alloca_size(ai);
        let aligned = (size + oa - 1) / oa * oa;
        // AI->replaceUsesWithIf(Replacement, User != AILong && !isa<LifetimeIntrinsic>(User))
        var u = first_use(ai);
        while u >= 0 {
            let nx = use_next(u);
            let usr = use_user(u);
            let lid = if is_inst(usr) { inst_iid(usr) } else { 0 };
            if usr != ai_long && lid != IID_lifetime_start && lid != IID_lifetime_end { use_set(u, repl); }
            u = nx;
        }
        hws_annotate_debug_records(e, hws_retag_mask(e));
        var starts: i32[>..<] = [];
        var ends: i32[>..<] = [];
        hws_markers(e, true, starts);
        hws_markers(e, false, ends);
        if hwa_uas && !hws_returns_twice && hws_is_supported_lifetime(e) {
            for s in starts { hwa_irb_before(inst_next(s)); hws_tag_alloca(ai, tag, size); }
            var exits: i32[>..<] = [];
            hws_reachable_exits(e, exits);
            for x in exits { hwa_irb_before(x); hws_tag_alloca(ai, uar, aligned); }
        } else if hwa_uas && hwa_cl_strict_use_after_scope {
            hws_tag_alloca(ai, tag, size);
            for s in starts { hwa_irb_before(inst_next(s)); hws_tag_alloca(ai, tag, size); }
            for x in ends { hwa_irb_before(x); hws_tag_alloca(ai, uar, aligned); }
            for x in hws_rets { hwa_irb_before(x); hws_tag_alloca(ai, uar, aligned); }
            for x in starts { inst_erase_from_parent(x); }
            for x in ends { inst_erase_from_parent(x); }
        } else {
            hws_tag_alloca(ai, tag, size);
            for x in hws_rets { hwa_irb_before(x); hws_tag_alloca(ai, uar, aligned); }
            for x in starts { inst_erase_from_parent(x); }
            for x in ends { inst_erase_from_parent(x); }
        }
        hws_align_and_pad(e, hwa_object_align());
    }
}
