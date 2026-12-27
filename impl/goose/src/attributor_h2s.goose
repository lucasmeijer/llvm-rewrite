// AAHeapToStackFunction: a port of its part of llvm/lib/Transforms/IPO/AttributorAttributes.cpp (initialize,
// updateImpl with UpdateFrees / FreeCheck / UsesCheck, isAssumedHeapToStack[RemovedFree], manifest, getSize with
// llvm::getAllocSize of llvm/lib/Analysis/MemoryBuiltins.cpp and the Attributor's constant mapper). A dynamic
// allocation size (ObjectSizeOffsetEvaluator) fails loudly.
import std;
import ir;
import irutil;
import calls;
import instinfo;
import apint;
import local;
import memorybuiltins;
import tli;
import vt;
import loopinfo;
import autoupgrade;
import gen_iids;
import gen_attrs;
import datalayout;
import ic_calls;
import attributor;
import attributor_query;
import attributor_aas;
import attributor_pv;
import attributor_pi;
import attributor_cleanup;
import argpromotion;
import pm;
import ic;

// The AllocationInfos (MapVector, insertion order): h0 = the calls, h2 = their state (status | unknown-free-use
// << 2 | move-into-entry << 3 | globalized << 4), h3 = their PotentialFreeCalls (pool set vectors).
// The DeallocationInfos: h1 = the calls, u0 = their MightFreeUnknownObjects flags, u1 = their
// PotentialAllocationCalls (pool set vectors).
let H2S_DUE_TO_USE: i64 = 0;
let H2S_DUE_TO_FREE: i64 = 1;
let H2S_INVALID: i64 = 2;

fn h2s_st(i: i32, k: i64) -> i64 { av_get(aas[i].h2, k) }
fn h2s_status(i: i32, k: i64) -> i64 { h2s_st(i, k) & 3 }
fn h2s_set_status(i: i32, k: i64, s: i64) { av_set(aas[i].h2, k, (h2s_st(i, k) & ~3) | s); }
fn h2s_flag(i: i32, k: i64, b: i64) -> bool { (h2s_st(i, k) & (1 << b)) != 0 }
fn h2s_set_flag(i: i32, k: i64, b: i64, v: bool) {
    let s = h2s_st(i, k) & ~(1 << b);
    av_set(aas[i].h2, k, if v { s | (1 << b) } else { s });
}
fn h2s_frees(i: i32, k: i64) -> i32 { av_geti(aas[i].h3, k) }
fn h2s_dealloc_index(i: i32, cb: i32) -> i64 { av_find(aas[i].h1, cb as i64) }
fn h2s_alloc_index(i: i32, cb: i32) -> i64 { av_find(aas[i].h0, cb as i64) }

// isGlobalizedLocal
fn h2s_is_globalized_local(cb: i32) -> bool {
    let s = call_fn_str_attr_value(cb, "alloc-family");
    return s >= 0 && sbytes(s) == "__kmpc_alloc_shared";
}

recursive fn h2s_initialize(i: i32) {
    let allocs = av_new();
    let deallocs = av_new();
    aas[i].h0 = allocs;
    aas[i].h1 = deallocs;
    aas[i].h2 = av_new();
    aas[i].h3 = av_new();
    let dflags = av_new();
    let dsets = av_new();
    aas[i].u0 = dflags as u64;
    aas[i].u1 = dsets as u64;
    let f = irp_anchor_scope(aas[i].pos);
    tli_cur_fn = f;
    var uai = false;
    atr_check_call_like(i, uai, false, true) { cb =>
        let fo = get_freed_operand(cb);
        if fo >= 0 {
            if av_insert(deallocs, cb as i64) { av_push(dflags, 0); av_push(dsets, av_new() as i64); }
        } else if is_removable_alloc(cb) && mb_initial_value_of_allocation(cb, T_I8) >= 0 {
            if av_insert(allocs, cb as i64) {
                var st: i64 = 1 << 3;
                if h2s_is_globalized_local(cb) { st |= 1 << 4; }
                av_push(aas[i].h2, st);
                av_push(aas[i].h3, av_new() as i64);
            }
        }
        true
    };
    for k in av_len(allocs) { atr_register_simplification_callback(irp_cs_returned(av_geti(allocs, k)), SCB_NULL, -1); }
    for k in av_len(deallocs) { atr_register_simplification_callback(irp_cs_returned(av_geti(deallocs, k)), SCB_NULL, -1); }
}

// getAllocAlignment(CB, TLI): the alignment operand or -1
fn h2s_alloc_alignment(cb: i32) -> i32 {
    let k = mb_alloc_data(cb, MB_ANY);
    if k >= 0 && TLI_ALLOC_DATA[k + 5] >= 0 { return op(cb, TLI_ALLOC_DATA[k + 5] as i64); }
    return call_arg_with_attr(cb, AK_AllocAlign);
}
// getAPInt: (has value, value)
recursive fn h2s_get_apint(i: i32, v: i32) -> bool, AP {
    var uai = false;
    let c = atr_get_assumed_constant(irp_value(v), i, uai);
    if c == OV_NOVAL { return true, ap_zero(64); }
    if c >= 0 && vals[c].kind == VK_CINT { return true, ci_ap(c); }
    return false, ap_zero(64);
}
// the Mapper of getSize
recursive fn h2s_map(i: i32, v: i32) -> i32 {
    var uai = false;
    let c = atr_get_assumed_constant(irp_value(v), i, uai);
    if c >= 0 { return c; }
    return v;
}
// getSize: getAllocSize(AI.CB, TLI, Mapper)
recursive fn h2s_get_size(i: i32, cb: i32) -> bool, AP {
    let bits = dl_ptr(ptr_as(vals[cb].ty)).idx;
    var at: i64 = 0;
    var fst: i64 = -1;
    var snd: i64 = -1;
    let f = mb_called_function(cb);
    var k: i64 = -1;
    if f >= 0 { k = mb_alloc_data_for_function(f, MB_ANY); }
    if k >= 0 {
        at = TLI_ALLOC_DATA[k + 1] as i64;
        fst = TLI_ALLOC_DATA[k + 3] as i64;
        snd = TLI_ALLOC_DATA[k + 4] as i64;
    } else {
        var a = aset_find(alist_fn(insts[inst_of(cb)].attrs), AK_AllocSize);
        if a < 0 && called_function(cb) >= 0 { a = aset_find(alist_fn(globs[glob_of(called_function(cb))].attrs), AK_AllocSize); }
        if a < 0 { return false, ap_zero(bits); }
        let packed = attrs[a].i1;
        at = MB_MALLOC;
        fst = (packed >> 32) as i64;
        let lo = (packed & 0xFFFFFFFF) as i64;
        snd = if lo == 0xFFFFFFFF { -1 } else { lo };
    }
    if at == MB_STRDUP {
        let len = ic::get_string_length(h2s_map(i, cb_arg(cb, 0)), 8);
        var size = ap_u64(len, bits);
        if ap_is_zero(size) { return false, size; }
        if fst > 0 {
            let a = h2s_map(i, cb_arg(cb, fst));
            if vals[a].kind != VK_CINT { return false, ap_zero(bits); }
            let mx = ap_zext_or_trunc(ci_ap(a), bits);
            if ap_ugt(size, mx) { size = ap_add(mx, ap_u64(1, bits)); }
        }
        return true, size;
    }
    let a1 = h2s_map(i, cb_arg(cb, fst));
    if vals[a1].kind != VK_CINT { return false, ap_zero(bits); }
    let ok, size = os_checked_zot(ci_ap(a1), bits);
    if !ok { return false, size; }
    if snd < 0 { return true, size; }
    let a2 = h2s_map(i, cb_arg(cb, snd));
    if vals[a2].kind != VK_CINT { return false, ap_zero(bits); }
    let ok2, ne = os_checked_zot(ci_ap(a2), bits);
    if !ok2 { return false, ne; }
    let p = ap_mul(size, ne);
    if !ap_is_zero(ne) && !ap_eq(ap_udiv(p, ne), size) { return false, p; }
    return true, p;
}

// UpdateFrees
recursive fn h2s_update_frees(i: i32, lv: i32) {
    let ds = aas[i].h1;
    let dflags = aas[i].u0 as i32;
    let dsets = aas[i].u1 as i32;
    for k in av_len(ds) {
        if av_get(dflags, k) != 0 { continue; }
        let cb = av_geti(ds, k);
        var uai = false;
        if atr_is_assumed_dead_inst(cb, i, lv, uai, true, DEP_OPTIONAL, false) { continue; }
        let obj = get_underlying_object(get_freed_operand(cb), 6);
        if vals[obj].kind == VK_CNULL || is_undef_or_poison(obj) { continue; }
        if !is_inst(obj) || !is_callbase(obj) { av_set(dflags, k, 1); continue; }
        if h2s_alloc_index(i, obj) < 0 { av_set(dflags, k, 1); continue; }
        av_insert(av_geti(dsets, k), obj as i64);
    }
}
// FreeCheck
recursive fn h2s_free_check(i: i32, k: i64, lv: i32, updated: bool&) -> bool {
    if !atr_stack_is_accessible_by_other_threads() {
        if !atr_has_assumed(AK_NoSync, i, aas[i].pos, DEP_OPTIONAL) { return false; }
    }
    if !updated { updated = true; h2s_update_frees(i, lv); }
    let fs = h2s_frees(i, k);
    if av_len(fs) != 1 { return false; }
    let uf = av_geti(fs, 0);
    let d = h2s_dealloc_index(i, uf);
    if d < 0 { return false; }
    if av_get(aas[i].u0 as i32, d) != 0 { return false; }
    let pa = av_geti(aas[i].u1 as i32, d);
    if av_len(pa) == 0 { return true; }
    if av_len(pa) > 1 { return false; }
    let cb = av_geti(aas[i].h0, k);
    if av_geti(pa, 0) != cb { return false; }
    if !h2s_flag(i, k, 4) {
        let ctx = if iop(cb) == OP_INVOKE { cb } else { inst_next(cb) };
        if !mbe_find_in_context_of_pp(uf, ctx) { return false; }
    }
    return true;
}
// UsesCheck
recursive fn h2s_uses_check(i: i32, k: i64) -> bool {
    let cb = av_geti(aas[i].h0, k);
    var valid = true;
    let ok = atr_check_uses(i, cb, false, DEP_OPTIONAL, true, EQU_HEAP_TO_STACK) { u => h2s_use_pred(i, k, u, valid) };
    if !ok { return false; }
    return valid;
}
recursive fn h2s_use_pred(i: i32, k: i64, u: i32, valid: bool&) -> i64 {
    let ui = uses[u].user;
    let o = iop(ui);
    if o == OP_LOAD { return 1; }
    if o == OP_STORE {
        if op(ui, 0) == uses[u].val { valid = false; }
        return 1;
    }
    if is_callbase(ui) {
        let no = use_op_no(u);
        if no >= cb_nargs(ui) || inst_is_lifetime_start_or_end(ui) { return 1; }
        if h2s_dealloc_index(i, ui) >= 0 { av_insert(h2s_frees(i, k), ui as i64); return 1; }
        let p = irp_cs_argument(ui, no);
        let nc = atr_has_assumed(AK_Captures, i, p, DEP_OPTIONAL);
        let nf = atr_has_assumed(AK_NoFree, i, p, DEP_OPTIONAL);
        if !nc || (!h2s_flag(i, k, 4) && !nf) {
            if !nf { h2s_set_flag(i, k, 2, true); }
            valid = false;
        }
        return 1;
    }
    if o == OP_GEP || o == OP_BITCAST || o == OP_PHI || o == OP_SELECT { return 2; }
    valid = false;
    return 1;
}
// the EquivalentUseCB of UsesCheck
recursive fn h2s_equivalent_use(q: i32, old: i32) -> bool {
    let si = uses[old].user;
    if !is_inst(si) || iop(si) != OP_STORE { return true; }
    return atr_stack_is_accessible_by_other_threads() || atr_is_assumed_thread_local_object(op(si, 1), q);
}

recursive fn h2s_update(i: i32) -> bool {
    var changed = false;
    let f = irp_anchor_scope(aas[i].pos);
    tli_cur_fn = f;
    let lv = atr_get_aa(AAK_IS_DEAD, irp_function(f), i, DEP_NONE);
    var irr: i64 = -1;    // MayContainIrreducibleControl (unknown / no / yes)
    var updated = false;
    for k in av_len(aas[i].h0) {
        if h2s_status(i, k) == H2S_INVALID { continue; }
        let cb = av_geti(aas[i].h0, k);
        let al = h2s_alloc_alignment(cb);
        if al >= 0 {
            let has, a = h2s_get_apint(i, al);
            if !has || ap_ugt_u64(a, (1 as u64) << 32) || !ap_is_pow2(a) {
                h2s_set_status(i, k, H2S_INVALID);
                changed = true;
                continue;
            }
        }
        let has_size, size = h2s_get_size(i, cb);
        let glob = h2s_flag(i, k, 4);
        if !glob && at_max_heap_to_stack_size != -1 {
            if !has_size || ap_ugt_u64(size, at_max_heap_to_stack_size as u64) {
                h2s_set_status(i, k, H2S_INVALID);
                changed = true;
                continue;
            }
        }
        var st = h2s_status(i, k);
        var fall = false;
        if st == H2S_DUE_TO_USE {
            if !h2s_uses_check(i, k) { h2s_set_status(i, k, H2S_DUE_TO_FREE); fall = true; }
        }
        if st == H2S_DUE_TO_FREE || fall {
            if !h2s_free_check(i, k, lv, updated) { h2s_set_status(i, k, H2S_INVALID); changed = true; }
        }
        if h2s_flag(i, k, 3) {
            var no_move = !has_size;
            if !no_move && !glob {
                // IsInLoop
                let bb = inst_parent(cb);
                if bb != func_entry(f) {
                    if irr < 0 { irr = if mbe_may_contain_irreducible_control(f) { 1 } else { 0 }; }
                    if irr == 1 { no_move = true; }
                    else if !atr_li(f) { no_move = true; }
                    else { no_move = li_loop_for(bb) >= 0; }
                }
            }
            if no_move { h2s_set_flag(i, k, 3, false); }
        }
    }
    return changed;
}

// isAssumedHeapToStack / isAssumedHeapToStackRemovedFree
fn h2s_is_assumed_heap_to_stack(i: i32, cb: i32) -> bool {
    if !aa_is_valid(i) { return false; }
    let k = h2s_alloc_index(i, cb);
    return k >= 0 && h2s_status(i, k) != H2S_INVALID;
}
fn h2s_is_assumed_removed_free(i: i32, cb: i32) -> bool {
    if !aa_is_valid(i) { return false; }
    for k in av_len(aas[i].h0) {
        if h2s_status(i, k) == H2S_INVALID { continue; }
        if av_has(h2s_frees(i, k), cb as i64) { return true; }
    }
    return false;
}

recursive fn h2s_manifest(i: i32) -> bool {
    var changed = false;
    let f = irp_anchor_scope(aas[i].pos);
    tli_cur_fn = f;
    for k in av_len(aas[i].h0) {
        if h2s_status(i, k) == H2S_INVALID { continue; }
        let cb = av_geti(aas[i].h0, k);
        let fs = h2s_frees(i, k);
        for j in av_len(fs) { atr_delete_inst_after_manifest(av_geti(fs, j)); changed = true; }
        let has_size, size = h2s_get_size(i, cb);
        let sz = if has_size { c_int_ap(ty_int(size.w as i64), size) } else { h2s_evaluate_size(cb) };
        var alignment: u64 = 1;
        let ra = ic::icx_ret_align(cb);
        if ra > alignment { alignment = ra; }
        let al = h2s_alloc_alignment(cb);
        if al >= 0 {
            let has, a = h2s_get_apint(i, al);
            var av = ap_zext64(a);
            if av == 0 { av = 1; }
            if av > alignment { alignment = av; }
        }
        let ai = create_inst(OP_ALLOCA, ty_ptr(dl_alloca_addr_space), [sz]);
        insts[inst_of(ai)].ty2 = T_I8;
        insts[inst_of(ai)].align = ap_log2a(alignment as i64);
        insts[inst_of(ai)].as_ = dl_alloca_addr_space as i32;
        if h2s_flag(i, k, 3) { inst_insert_before_head(ai, block_first(func_entry(f))); }
        else { inst_insert_before(ai, cb); }
        var nm: u8[>..] = [];
        nm.append(val_name(cb));
        nm.append(".h2s");
        set_name(ai, nm);
        var alloca = ai;
        if vals[ai].ty != vals[cb].ty {
            alloca = create_inst(OP_ADDRSPACECAST, vals[cb].ty, [ai]);
            inst_insert_before(alloca, cb);
            set_name(alloca, "malloc_cast");
        }
        let init = mb_initial_value_of_allocation(cb, T_I8);
        atr_change_after_manifest(irp_inst(cb), alloca, true);
        if iop(cb) == OP_INVOKE {
            block_append_inst(inst_parent(cb), create_inst(OP_BR, T_VOID, [invoke_normal_dest(cb)]));
        }
        atr_delete_inst_after_manifest(cb);
        if !is_undef_or_poison(init) {
            // IRBuilder<>(Alloca->getNextNode()).CreateMemSet(Alloca, InitVal, Size, std::nullopt)
            let ip = inst_next(alloca);
            let ovt: i32[2] = [vals[alloca].ty as i32, vals[sz].ty as i32];
            let decl = au_get_declaration(IID_memset, ovt);
            let ms = create_inst(OP_CALL, T_VOID, [alloca, init, sz, get_false(T_I1), decl]);
            insts[inst_of(ms)].ty2 = globs[glob_of(decl)].vty;
            inst_insert_before(ms, ip);
            let d = inst_get_md(ip, 0);
            if d >= 0 { inst_set_md(ms, 0, d); }
        }
        changed = true;
    }
    return changed;
}

// ObjectSizeOffsetEvaluator(DL, TLI, Ctx).compute(CB).Size for an allocation call (visitCallBase): the size
// operands zext / trunc'ed to the index type, multiplied, built before the call with its debug location
fn h2s_evaluate_size(cb: i32) -> i32 {
    let it = ty_int(dl_ptr(ptr_as(vals[cb].ty)).idx);
    var fst: i64 = -1;
    var snd: i64 = -1;
    let f = mb_called_function(cb);
    var k: i64 = -1;
    if f >= 0 { k = mb_alloc_data_for_function(f, MB_ANY); }
    if k >= 0 {
        if TLI_ALLOC_DATA[k + 1] as i64 == MB_STRDUP { atr_fatal("internal: AAHeapToStack: unknown allocation size"); }
        fst = TLI_ALLOC_DATA[k + 3] as i64;
        snd = TLI_ALLOC_DATA[k + 4] as i64;
    } else {
        var a = aset_find(alist_fn(insts[inst_of(cb)].attrs), AK_AllocSize);
        if a < 0 && called_function(cb) >= 0 { a = aset_find(alist_fn(globs[glob_of(called_function(cb))].attrs), AK_AllocSize); }
        if a < 0 { atr_fatal("internal: AAHeapToStack: unknown allocation size"); }
        let packed = attrs[a].i1;
        fst = (packed >> 32) as i64;
        let lo = (packed & 0xFFFFFFFF) as i64;
        snd = if lo == 0xFFFFFFFF { -1 } else { lo };
    }
    let a1 = h2s_zext_or_trunc(cb_arg(cb, fst), it, cb);
    if snd < 0 { return a1; }
    let a2 = h2s_zext_or_trunc(cb_arg(cb, snd), it, cb);
    if is_constant(a1) && is_constant(a2) { atr_not_ported("AAHeapToStack: folding a constant allocation size"); }
    let m = create_inst(OP_MUL, it, [a1, a2]);
    h2s_builder_insert(m, cb);
    return m;
}
fn h2s_builder_insert(x: i32, pos: i32) {
    inst_insert_before(x, pos);
    let d = inst_get_md(pos, 0);
    if d >= 0 { inst_set_md(x, 0, d); }
}
fn h2s_zext_or_trunc(v: i32, t: i32, pos: i32) -> i32 {
    let vt = vals[v].ty as i32;
    if vt == t { return v; }
    if is_constant(v) { atr_not_ported("AAHeapToStack: folding a constant allocation size cast"); }
    let c = create_inst(if ty_bits(vt) < ty_bits(t) { OP_ZEXT } else { OP_TRUNC }, t, [v]);
    h2s_builder_insert(c, pos);
    return c;
}
