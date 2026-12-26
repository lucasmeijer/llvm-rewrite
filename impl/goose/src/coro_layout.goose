// The coroutine frame layout and the spills. Ports from llvm/lib/Transforms/Coroutines/CoroFrame.cpp:
// FrameTypeBuilder (addField, addFieldForAlloca(s), finish), FrameDataInfo, buildFrameLayout,
// hasAccessingPromiseBeforeCB, createStoreIntoFrame, createGEPToFramePointer, findDbgRecordsThroughLoads,
// handleAccessBeforeCoroBegin, insertSpills, sinkLifetimeStartMarkers, lowerLocalAllocas,
// willLeaveFunctionImmediatelyAfter, localAllocaNeedsStackSave, salvageDebugInfoImpl, coro::salvageDebugInfo,
// BaseABI::buildCoroutineFrame; and performOptimizedStructLayout (llvm/lib/Support/OptimizedStructLayout.cpp).
// StackLifetime (May) for the frame-storage reuse is safe_stack.goose's sl_*.
import std;
import ir;
import irutil;
import instinfo;
import calls;
import gen_iids;
import gen_attrs;
import dinfo;
import datalayout;
import domtree;
import sroa;
import salvage;
import dbgutil;
import memloc;
import safe_stack;
import stack_safety;
import coro_base;
import coro_shape;
import coro_sci;
import coro_frame;
import coro_spill;

// ---------------------------------------------------------------------------------------------
// FrameTypeBuilder

var fl_size: i64[>..<];
var fl_off: i64[>..<];        // -1 = flexible
var fl_align: i64[>..<];
var fl_dyn: i64[>..<];
var fl_struct_size: i64 = 0;
var fl_struct_align: i64 = 1;
var fl_max_align: i64 = 0;    // MaxFrameAlignment (0 = none)
var fd_index = hm_new();      // FieldIndexMap
var fd_align = hm_new();
var fd_dyn = hm_new();
var fd_off = hm_new();

fn fl_reset(max_align: i64) {
    fl_size.clear(); fl_off.clear(); fl_align.clear(); fl_dyn.clear();
    fl_struct_size = 0; fl_struct_align = 1; fl_max_align = max_align;
    hm_clear(fd_index); hm_clear(fd_align); hm_clear(fd_dyn); hm_clear(fd_off);
}
fn fd_get(m: HMap&, v: i32) -> i64 {
    let r = hm_get(m, (v as i64) as u64, -1);
    if r < 0 { fatal("internal: coro: a value without a frame field"); }
    return r;
}
fn fd_set_index(v: i32, k: i64) { hm_put(fd_index, (v as i64) as u64, k); }

// addField(FieldSize, FieldAlignment, IsHeader)
fn fl_add_field_sz(size0: i64, align0: i64, header: bool) -> i64 {
    var size = size0;
    var al = align0;
    if size == 0 { return 0; }
    var dyn: i64 = 0;
    if fl_max_align > 0 && al > fl_max_align {
        dyn = align_to(fl_max_align, al) - fl_max_align;
        al = fl_max_align;
        size = size + dyn;
    }
    var off: i64 = -1;
    if header {
        off = align_to(fl_struct_size, al);
        fl_struct_size = off + size;
    }
    fl_size.push(size); fl_off.push(off); fl_align.push(al); fl_dyn.push(dyn);
    return fl_size.len - 1;
}
// addField(Ty, MaybeFieldAlignment, IsHeader, IsSpillOfValue); ma = 0: none
fn fl_add_field_ty(t: i32, ma: i64, header: bool, spill: bool) -> i64 {
    let size = dl_alloc_size(t);
    let abi = dl_align(t, true);
    var tyal = abi;
    if spill && fl_max_align > 0 && fl_max_align < abi { tyal = fl_max_align; }
    let al = if ma > 0 { ma } else { tyal };
    return fl_add_field_sz(size, al, header);
}
fn cor_alloca_align(ai: i32) -> i64 { let a = insts[inst_of(ai)].align as i64; if a == 0 { 1 } else { (1 as i64) << ((a - 1) as u64) } }
// AllocaInst::getAllocationSize (fixed only)
fn cor_alloca_size(ai: i32) -> i64 {
    let n = op(ai, 0);
    let t = insts[inst_of(ai)].ty2;
    if dl_ty_scalable(t) || !is_cint(n) { cor_fatal("Coroutines cannot handle non static or vscale allocas yet"); }
    return dl_alloc_size(t) * (cint_lo(n) as i64);
}
fn fl_add_field_alloca(ai: i32, header: bool) -> i64 { fl_add_field_sz(cor_alloca_size(ai), cor_alloca_align(ai), header) }

// performOptimizedStructLayout over the fields; fl_off gets the offsets
var osl_next: i64[>..<];
var osl_q_min: i64[>..<];
var osl_q_head: i64[>..<];
var osl_q_align: i64[>..<];
var osl_last_end: i64 = 0;

fn osl_splice(q: i64, last: i64, cur: i64) {
    if last >= 0 {
        osl_next[last] = osl_next[cur];
        if osl_next[cur] < 0 { osl_q_min[q] = fl_size[last]; }
    } else {
        let nh = osl_next[cur];
        if nh >= 0 { osl_q_head[q] = nh; }
        else {
            var j = q;
            while j + 1 < osl_q_head.len {
                osl_q_min[j] = osl_q_min[j + 1]; osl_q_head[j] = osl_q_head[j + 1]; osl_q_align[j] = osl_q_align[j + 1];
                j++;
            }
            osl_q_min.pop(); osl_q_head.pop(); osl_q_align.pop();
        }
    }
}
// tryAddFillerFromQueue; end_off < 0: none
fn osl_try_filler(q: i64, start: i64, end_off: i64) -> bool {
    let max_viable: u64 = if end_off >= 0 { (end_off - start) as u64 } else { 0xFFFFFFFFFFFFFFFF };
    if (osl_q_min[q] as u64) > max_viable { return false; }
    var cur = osl_q_head[q];
    var last: i64 = -1;
    loop {
        if cur < 0 { fatal("internal: performOptimizedStructLayout: no match in queue"); }
        if (fl_size[cur] as u64) <= max_viable {
            osl_splice(q, last, cur);
            fl_off[cur] = start;
            osl_last_end = start + fl_size[cur];
            return true;
        }
        last = cur;
        cur = osl_next[cur];
    }
    return false;
}
fn osl_is_aligned(a: i64, x: i64) -> bool { x % a == 0 }
// tryAddBestField(BeforeOffset)
fn osl_try_best(before: i64) -> bool {
    let qb: i64 = 0;
    var qe = osl_q_head.len;
    var first = qb;
    while first != qe { if osl_is_aligned(osl_q_align[first], osl_last_end) { break; } first++; }
    var off = osl_last_end;
    loop {
        var q = first;
        while q != qe {
            if osl_try_filler(q, off, before) { return true; }
            q++;
        }
        qe = first;
        if first == qb { return false; }
        first--;
        off = align_to(osl_last_end, osl_q_align[first]);
        if before >= 0 && off >= before { return false; }
        while first != qb && off == align_to(osl_last_end, osl_q_align[first - 1]) { first--; }
    }
    return false;
}
// FrameTypeBuilder::finish
fn fl_finish() {
    let n = fl_size.len;
    var max_align: i64 = 1;
    var ff: i64 = 0;
    while ff < n && fl_off[ff] >= 0 { if fl_align[ff] > max_align { max_align = fl_align[ff]; } ff++; }
    if ff == n {
        fl_struct_size = if n > 0 { fl_off[n - 1] + fl_size[n - 1] } else { 0 };
        fl_struct_align = max_align;
        return;
    }
    // the flexible fields sorted by alignment desc, size desc, original order
    var order: i64[>..<] = [];
    for k in ff..n { order.push(k); if fl_align[k] > max_align { max_align = fl_align[k]; } }
    for i in 1..order.len {
        let x = order[i];
        var j = i;
        while j > 0 {
            let y = order[j - 1];
            let before = fl_align[x] > fl_align[y] || (fl_align[x] == fl_align[y] && fl_size[x] > fl_size[y]);
            if !before { break; }
            order[j] = y;
            j--;
        }
        order[j] = x;
    }
    var has_padding = false;
    var last_end: i64 = 0;
    for k in ff {
        if last_end != fl_off[k] { has_padding = true; break; }
        last_end = fl_off[k] + fl_size[k];
    }
    if !has_padding {
        var tmp: i64[>..<] = [];
        for x in order {
            let o = align_to(last_end, fl_align[x]);
            if last_end != o { has_padding = true; break; }
            tmp.push(o);
            last_end = o + fl_size[x];
        }
        if !has_padding {
            for k in order.len { fl_off[order[k]] = tmp[k]; }
            fl_struct_size = last_end;
            fl_struct_align = max_align;
            return;
        }
    }
    // alignment queues
    osl_next.clear(); osl_next.resize(n, -1);
    osl_q_min.clear(); osl_q_head.clear(); osl_q_align.clear();
    var i: i64 = 0;
    while i < order.len {
        let head = order[i];
        let al = fl_align[head];
        var mn = fl_size[head];
        var last = head;
        i++;
        while i < order.len && fl_align[order[i]] == al {
            osl_next[last] = order[i];
            last = order[i];
            if fl_size[order[i]] < mn { mn = fl_size[order[i]]; }
            i++;
        }
        osl_next[last] = -1;
        osl_q_min.push(mn); osl_q_head.push(head); osl_q_align.push(al);
    }
    osl_last_end = 0;
    for k in ff {
        while osl_last_end != fl_off[k] { if !osl_try_best(fl_off[k]) { break; } }
        osl_last_end = fl_off[k] + fl_size[k];
    }
    while osl_q_head.len > 0 {
        if !osl_try_best(-1) { fatal("internal: performOptimizedStructLayout: no field with no fixed limit"); }
    }
    fl_struct_size = osl_last_end;
    fl_struct_align = max_align;
}

// FrameDataInfo::updateLayoutInfo
fn fd_update_one(v: i32) {
    let k = fd_get(fd_index, v);
    hm_put(fd_align, (v as i64) as u64, fl_align[k]);
    let dyn = if fl_dyn[k] != 0 { fl_dyn[k] + fl_align[k] } else { 0 };
    hm_put(fd_dyn, (v as i64) as u64, dyn);
    hm_put(fd_off, (v as i64) as u64, fl_off[k]);
}

// addFieldForAllocas(F, FrameData, Shape, OptimizeFrame)
fn fl_add_fields_for_allocas(f: i32, optimize: bool) {
    var set_of: i64[>..<] = [];      // per alloca position (after sorting): its set id
    var set_first: i32[>..<] = [];   // the largest alloca of each set
    if !optimize {
        for a in ai_allocas { let id = fl_add_field_alloca(a, false); fd_set_index(a, id); }
        return;
    }
    // temporarily point the suspend switches' default destination at the resume successor
    var sws: i32[>..<] = [];
    var olddef: i32[>..<] = [];
    for s in cs_suspends {
        var u = first_use(s);
        while u >= 0 {
            let us = uses[u].user;
            if is_inst(us) && iop(us) == OP_SWITCH {
                var k: i64 = -1;
                for j in sws.len { if sws[j] == us { k = j; } }
                if k < 0 { sws.push(us); olddef.push(op(us, 1)); } else { olddef[k] = op(us, 1); }
                set_op(us, 1, term_succ(us, 1));
            }
            u = use_next(u);
        }
    }
    sl_must = false;
    sl_init(f, ai_allocas);
    sl_run();
    // std::sort by allocation size, descending (an index permutation)
    var perm: i32[>..<] = [];
    for k in ai_allocas.len { perm.push(k as i32); }
    std_sort(perm, 0, perm.len) { a, b => cor_alloca_size(ai_allocas[a]) > cor_alloca_size(ai_allocas[b]) };
    var na: i32[>..<] = [];
    var nw: bool[>..<] = [];
    var rng: SsBits[>..<] = [];
    for p in perm { na.push(ai_allocas[p]); nw.push(ai_maywrite[p]); rng.push(sl_ranges[p]); }
    for k in na.len { ai_allocas[k] = na[k]; ai_maywrite[k] = nw[k]; }
    var members: i32[>..<] = [];     // alloca positions in set order (set id parallel)
    var mset: i64[>..<] = [];
    for k in na.len {
        let a = na[k];
        var merged = false;
        for s in set_first.len {
            var interfere = false;
            for j in members.len { if mset[j] == s as i64 && ssb_any_common(rng[k], rng[members[j]]) { interfere = true; } }
            let largest = set_first[s];
            let alignable = cor_alloca_align(largest) % cor_alloca_align(a) == 0;
            if !interfere && alignable { members.push(k as i32); mset.push(s as i64); merged = true; break; }
        }
        if !merged { set_first.push(a); members.push(k as i32); mset.push((set_first.len - 1) as i64); }
    }
    for j in sws.len { set_op(sws[j], 1, olddef[j]); }
    for s in set_first.len {
        let id = fl_add_field_alloca(set_first[s], false);
        for j in members.len { if mset[j] == s as i64 { fd_set_index(na[members[j]], id); } }
    }
}

// hasAccessingPromiseBeforeCB(DT, Shape)
fn fl_promise_accessed_before_begin() -> bool {
    let pa = cs_sw_promise;
    var u = first_use(pa);
    while u >= 0 {
        let us = uses[u].user;
        let uu = u;
        u = use_next(u);
        if !is_inst(us) || dt_value_dominates_inst(cs_begin, us) { continue; }
        if iop(us) == OP_CALL {
            let argno = (uu - vals[us].ops) as i64;
            if call_only_reads_memory(us) || cb_arg_only_reads(us, argno) { continue; }
            return true;
        }
        let o = iop(us);
        if o == OP_STORE || o == OP_GEP || o == OP_BITCAST { return true; }
    }
    return false;
}

// buildFrameLayout(F, DT, Shape, FrameData, OptimizeFrame)
var fl_sw_index_field: i64 = -1;
fn fl_build_frame_layout(f: i32, optimize: bool) {
    fl_reset(if cs_abi == ABI_ASYNC { cs_as_context_align } else { 0 });
    let pa = cs_promise_alloca();
    var index_ty: i32 = -1;
    if cs_abi == ABI_SWITCH {
        let _ = fl_add_field_ty(T_PTR, 0, true, false);
        let _ = fl_add_field_ty(T_PTR, 0, true, false);
        if pa >= 0 { fd_set_index(pa, fl_add_field_alloca(pa, true)); }
        var bits = cor_log2_ceil(cs_suspends.len as u64);
        if bits < 1 { bits = 1; }
        index_ty = ty_int(bits);
        fl_sw_index_field = fl_add_field_ty(index_ty, 0, false, false);
    }
    fl_add_fields_for_allocas(f, optimize);
    if cs_abi == ABI_SWITCH && pa >= 0 {
        let mw = fl_promise_accessed_before_begin();
        ai_allocas.push(pa);
        ai_maywrite.push(mw);
    }
    for d in sp_defs {
        var ft: i32 = vals[d].ty;
        var ma: i64 = 0;
        if is_arg(d) {
            let k = args_no[vals[d].sub] as i64;
            let ps = alist_param(globs[glob_of(cs_f)].attrs, k);
            let bv = aset_find(ps, AK_ByVal);
            if bv >= 0 {
                ft = attrs[bv].ty;
                let al = aset_find(ps, AK_Alignment);
                if al >= 0 { ma = attrs[al].i1 as i64; }
            }
        }
        fd_set_index(d, fl_add_field_ty(ft, ma, false, true));
    }
    fl_finish();
    for d in sp_defs { fd_update_one(d); }
    for a in ai_allocas { fd_update_one(a); }
    cs_frame_align = fl_struct_align;
    cs_frame_size = fl_struct_size;
    if cs_abi == ABI_SWITCH {
        cs_sw_destroy_off = dl_ptr(0).bits / 8;
        cs_sw_index_ty = index_ty;
        cs_sw_index_align = fl_align[fl_sw_index_field];
        cs_sw_index_off = fl_off[fl_sw_index_field];
        cs_frame_size = align_to(cs_frame_size, cs_frame_align);
    } else if cs_abi == ABI_RETCON || cs_abi == ABI_RETCON_ONCE {
        let id = cs_retcon_id();
        cs_rc_inline_storage = fl_struct_size <= (cor_cint(cor_arg(id, 0)) as i64) && fl_struct_align <= (cor_cint(cor_arg(id, 1)) as i64);
    } else {
        cs_as_frame_off = align_to(cs_as_header_size, cs_frame_align);
        cs_as_context_size = align_to(cs_as_frame_off + cs_frame_size, cs_as_context_align);
        if cs_as_context_align < cs_frame_align {
            cor_fatal("The alignment requirment of frame variables cannot be higher than the alignment of the async function context");
        }
    }
}
// Log2_64_Ceil (Log2_64_Ceil(0) = 64)
fn cor_log2_ceil(x: u64) -> i64 {
    if x == 0 { return 64; }
    var k: i64 = 0;
    while ((1 as u64) << (k as u64)) < x { k++; }
    return k;
}
