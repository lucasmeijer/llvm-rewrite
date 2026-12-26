// AddressSanitizer's FunctionStackPoisoner: a port of llvm/lib/Transforms/Instrumentation/AddressSanitizer.cpp
// (FunctionStackPoisoner: runOnFunction, the visitors, initializeCallbacks, copyToShadowInline, copyToShadow,
// StackMallocSizeClass, copyArgsPassedByValToAllocas, createPHI, createAllocaForLayout,
// createDynamicAllocasInitStorage, processDynamicAllocas, findStoresToUninstrumentedArgAllocas, getAllocaName,
// processStaticAllocas, poisonAlloca, handleDynamicAllocaCall, unpoisonDynamicAllocas*) and of
// llvm/lib/Transforms/Utils/ASanStackFrameLayout.cpp (ComputeASanStackFrameLayout,
// ComputeASanStackFrameDescription, GetShadowBytes, GetShadowBytesAfterScope), with replaceDbgDeclare
// (llvm/lib/Transforms/Utils/Local.cpp) and IRBuilderBase::CreateAllocationSize (tysan.goose).
import std;
import ir;
import irutil;
import calls;
import instinfo;
import gen_attrs;
import gen_iids;
import datalayout;
import constfold;
import sroa;
import simplifycfg;
import instsimplify;
import inline_function;
import loopsimplify;
import loop_unroll;
import mem2reg;
import dinfo;
import globalopt;
import salvage;
import vt;
import tysan;
import memloc;
import asan_common;
import asan;

// ---------------------------------------------------------------------------------------------
// ASanStackFrameLayout

// ASanStackVariableDescription
struct AsnVar { name: i32, size: u64, lifetime_size: u64, align: u64, ai: i32, offset: u64, line: u64 }
var asn_svd: AsnVar[>..<];
var asn_frame_size: u64 = 0;
var asn_frame_align: u64 = 0;
var asn_frame_gran: u64 = 8;

fn asn_align_to(x: u64, a: u64) -> u64 { (x + a - 1) / a * a }

// VarAndRedzoneSize(Size, Granularity, Alignment)
fn asn_var_and_redzone_size(size: u64, gran: u64, align: u64) -> u64 {
    var r: u64 = 0;
    if size <= 4 { r = 16; }
    else if size <= 16 { r = 32; }
    else if size <= 128 { r = size + 32; }
    else if size <= 512 { r = size + 64; }
    else if size <= 4096 { r = size + 128; }
    else { r = size + 256; }
    let m = if r > 2 * gran { r } else { 2 * gran };
    return asn_align_to(m, align);
}

fn asn_maxu(a: u64, b: u64) -> u64 { if a > b { a } else { b } }

// ComputeASanStackFrameLayout(Vars, Granularity, MinHeaderSize)
fn asn_compute_frame_layout(gran: u64, min_header: u64) {
    let n = asn_svd.len;
    for k in n { asn_svd[k].align = asn_maxu(asn_svd[k].align, 16); }
    // llvm::stable_sort by alignment, largest first
    var k: i64 = 1;
    while k < n {
        let x = asn_svd[k];
        var j = k - 1;
        while j >= 0 && asn_svd[j].align < x.align { asn_svd[j + 1] = asn_svd[j]; j--; }
        asn_svd[j + 1] = x;
        k++;
    }
    asn_frame_gran = gran;
    asn_frame_align = asn_maxu(gran, asn_svd[0].align);
    var off = asn_maxu(asn_maxu(min_header, gran), asn_svd[0].align);
    for i in n {
        let last = i == n - 1;
        let size = asn_svd[i].size;
        let next_align = if last { gran } else { asn_maxu(gran, asn_svd[i + 1].align) };
        let swr = asn_var_and_redzone_size(size, gran, next_align);
        asn_svd[i].offset = off;
        off += swr;
    }
    if off % min_header != 0 { off += min_header - (off % min_header); }
    asn_frame_size = off;
}

// ComputeASanStackFrameDescription(Vars)
fn asn_frame_description(out: u8[>..]&) {
    out.clear();
    out.append(str(asn_svd.len));
    for v in asn_svd {
        var name: u8[>..] = [];
        name.append(sbytes(v.name));
        if v.line != 0 { name.append(str(":", v.line)); }
        out.append(str(" ", v.offset, " ", v.size, " ", name.len, " "));
        out.append(name);
    }
}

// GetShadowBytes(Vars, Layout)
fn asn_shadow_bytes(out: u8[>..]&) {
    out.clear();
    let g = asn_frame_gran;
    while (out.len as u64) < asn_svd[0].offset / g { out.push(0xf1); }
    for v in asn_svd {
        while (out.len as u64) < v.offset / g { out.push(0xf2); }
        if (out.len as u64) > v.offset / g { out.resize((v.offset / g) as i64); }
        for k in v.size / g { out.push(0); }
        if v.size % g != 0 { out.push((v.size % g) as u8); }
    }
    let total = (asn_frame_size / g) as i64;
    while out.len < total { out.push(0xf3); }
    if out.len > total { out.resize(total); }
}
// GetShadowBytesAfterScope(Vars, Layout)
fn asn_shadow_bytes_after_scope(out: u8[>..]&) {
    asn_shadow_bytes(out);
    let g = asn_frame_gran;
    for v in asn_svd {
        let lss = (v.lifetime_size + g - 1) / g;
        let off = v.offset / g;
        for k in lss { out[(off + k) as i64] = 0xf8; }
    }
}

// ---------------------------------------------------------------------------------------------
// FunctionStackPoisoner state

var asn_alloca_vec: i32[>..<];
var asn_static_to_move_up: i32[>..<];
var asn_ret_vec: i32[>..<];
var asn_dyn_alloca_vec: i32[>..<];
var asn_stack_restore_vec: i32[>..<];
var asn_local_escape: i32 = -1;
var asn_has_inline_asm: bool = false;
var asn_has_returns_twice: bool = false;
var asn_dyn_alloca_layout: i32 = -1;
// AllocaPoisonCall { InsBefore, AI, Size, DoPoison }
struct AsnApc { ins: i32, ai: i32, size: u64, poison: bool }
var asn_static_apc: AsnApc[>..<];
var asn_dyn_apc: AsnApc[>..<];

var asn_stack_malloc: AsnCallee[>..<];
var asn_stack_free: AsnCallee[>..<];
var asn_set_shadow: AsnCallee[>..<];    // by shadow byte value; f = -1: none
var asn_poison_stack_mem: AsnCallee;
var asn_unpoison_stack_mem: AsnCallee;
var asn_alloca_poison: AsnCallee;
var asn_allocas_unpoison: AsnCallee;

// FunctionStackPoisoner::initializeCallbacks
fn asn_fsp_initialize_callbacks() {
    let ip = asn_intptr;
    asn_stack_malloc.clear();
    asn_stack_free.clear();
    if asn_uar == ASN_UAR_ALWAYS || asn_uar == ASN_UAR_RUNTIME {
        let tmpl: const u8[:] = if asn_uar == ASN_UAR_ALWAYS { "__asan_stack_malloc_always_" } else { "__asan_stack_malloc_" };
        for i in 11 {
            asn_stack_malloc.push(asn_insert_fn1(str(tmpl, i), ip, ip));
            asn_stack_free.push(asn_insert_fn2(str("__asan_stack_free_", i), T_VOID, ip, ip));
        }
    }
    if asn_uas {
        asn_poison_stack_mem = asn_insert_fn2("__asan_poison_stack_memory", T_VOID, ip, ip);
        asn_unpoison_stack_mem = asn_insert_fn2("__asan_unpoison_stack_memory", T_VOID, ip, ip);
    }
    asn_set_shadow.clear();
    asn_set_shadow.resize(256, AsnCallee { f: -1, fty: -1 });
    let vs: i64[13] = [0x00, 0x01, 0x02, 0x03, 0x04, 0x05, 0x06, 0x07, 0xf1, 0xf2, 0xf3, 0xf5, 0xf8];
    let hex: const u8[:] = "0123456789abcdef";
    for v in vs {
        var nm: u8[>..] = [];
        nm.append("__asan_set_shadow_");
        nm.push(hex[v >> 4]);
        nm.push(hex[v & 15]);
        asn_set_shadow[v] = asn_insert_fn2(nm, T_VOID, ip, ip);
    }
    asn_alloca_poison = asn_insert_fn2("__asan_alloca_poison", T_VOID, ip, ip);
    asn_allocas_unpoison = asn_insert_fn2("__asan_allocas_unpoison", T_VOID, ip, ip);
}

// FunctionStackPoisoner::copyToShadowInline(ShadowMask, ShadowBytes, Begin, End, IRB, ShadowBase)
fn asn_copy_to_shadow_inline(mask: const u8[:], bytes: const u8[:], begin: i64, end: i64, base: i32) {
    if begin >= end { return; }
    let largest: i64 = if asn_long_size / 8 < 8 { asn_long_size / 8 } else { 8 };
    var i = begin;
    while i < end {
        if mask[i] == 0 { i++; continue; }
        var ss = largest;
        while ss > end - i { ss = ss / 2; }
        var j = ss - 1;
        while j > 0 && mask[i + j] == 0 {
            while j <= ss / 2 { ss = ss / 2; }
            j--;
        }
        var val: u64 = 0;
        for jj in ss {
            if dl_big_endian { val = (val << 8) | (bytes[i + jj] as u64); }
            else { val |= (bytes[i + jj] as u64) << ((8 * jj) as u64); }
        }
        let p = asn_add(base, asn_ci(i as u64));
        let pv = c_int(ty_int(ss * 8), val as i64);
        irb_store(pv, asn_inttoptr(p, ty_ptr(0)), 1, false);
        i += ss;
    }
}

// FunctionStackPoisoner::copyToShadow(ShadowMask, ShadowBytes, Begin, End, IRB, ShadowBase)
fn asn_copy_to_shadow_range(mask: const u8[:], bytes: const u8[:], begin: i64, end: i64, base: i32) {
    var done = begin;
    var i = begin;
    var j = begin + 1;
    while i < end {
        if mask[i] == 0 { i = j; j++; continue; }
        let v = bytes[i];
        if asn_set_shadow[v as i64].f < 0 { i = j; j++; continue; }
        while j < end && mask[j] != 0 && v == bytes[j] { j++; }
        if j - i >= asn_max_inline_poison {
            asn_copy_to_shadow_inline(mask, bytes, done, i, base);
            asn_rt_call(asn_set_shadow[v as i64], [asn_add(base, asn_ci(i as u64)), asn_ci((j - i) as u64)]);
            done = j;
        }
        i = j;
        j++;
    }
    asn_copy_to_shadow_inline(mask, bytes, done, end, base);
}
fn asn_copy_to_shadow(mask: const u8[:], bytes: const u8[:], base: i32) { asn_copy_to_shadow_range(mask, bytes, 0, mask.len, base); }

// StackMallocSizeClass(LocalStackSize)
fn asn_stack_malloc_size_class(size: u64) -> i64 {
    var mx: u64 = 64;
    var i: i64 = 0;
    while size > mx { i++; mx *= 2; }
    return i;
}

// IRBuilder::CreateAlloca(Ty, ArraySize, Name): the DataLayout's alloca address space, Ty's preferred alignment
fn asn_create_alloca(ty: i32, n: i32, name: const u8[:]) -> i32 {
    let as_ = dl_alloca_addr_space;
    let cnt = if n >= 0 { n } else { c_int(T_I32, 1) };
    let ai = create_inst(OP_ALLOCA, ty_ptr(as_), [cnt]);
    insts[inst_of(ai)].ty2 = ty;
    insts[inst_of(ai)].as_ = as_ as i32;
    asn_set_align(ai, dl_align(ty, false) as u64);
    return irb_insert(ai, name, name.len > 0);
}
fn asn_set_align(i: i32, a: u64) { insts[inst_of(i)].align = (log2_exact(a as i64) + 1) as u8; }

// CreateSelect(C, T, F) with the ConstantFolder
fn asn_select(c: i32, t: i32, f: i32) -> i32 {
    if is_constant(c) && is_constant(t) && is_constant(f) {
        let r = cf_select(c, t, f);
        if r >= 0 { return r; }
    }
    let s = create_inst(OP_SELECT, vals[t].ty, [c, t, f]);
    return irb_insert(s, "", false);
}

// replaceDbgDeclare(Address, NewAddress, DIB, DIExprFlags, Offset) with ApplyOffset (+ DerefBefore)
fn asn_replace_dbg_declare(addr: i32, nv: i32, deref_before: bool, off: i64) {
    var all: i32[>..<] = [];
    find_dbg_users(addr, all);
    for r in all {
        if dbgrecs[r].kind as i64 != DR_DECLARE { continue; }
        var ops: i64[>..<] = [];
        if deref_before { ops.push(0x06); }
        sv_append_offset(ops, off);
        dbgrecs[r].expr = go_prepend_opcodes(dbgrecs[r].expr, ops, false);
        dbg_replace_location_op_idx(r, 0, nv);
    }
}

// ---------------------------------------------------------------------------------------------
// The visitors

fn asn_is_homogeneous_scalable_struct(t: i32) -> bool {
    if !ty_is_struct(t) || types[t].cnt == 0 { return false; }
    let f0 = ty_field(t, 0);
    if types[f0].kind != TK_SVEC { return false; }
    for k in types[t].cnt { if ty_field(t, k as i64) != f0 { return false; } }
    return true;
}

// visitAllocaInst(AI)
fn asn_fsp_visit_alloca(ai: i32) {
    let t = insts[inst_of(ai)].ty2;
    if !asn_is_interesting_alloca(ai) || types[t].kind == TK_SVEC || asn_is_homogeneous_scalable_struct(t) {
        if is_static_alloca(ai) {
            if asn_alloca_vec.len == 0 { return; }
            asn_static_to_move_up.push(ai);
        }
        return;
    }
    if !is_static_alloca(ai) { asn_dyn_alloca_vec.push(ai); } else { asn_alloca_vec.push(ai); }
}

// visitIntrinsicInst(II)
fn asn_fsp_visit_intrinsic(ii: i32) {
    let id = call_iid(ii);
    if id == IID_stackrestore { asn_stack_restore_vec.push(ii); }
    if id == IID_localescape { asn_local_escape = ii; }
    if !asn_uas { return; }
    if id != IID_lifetime_start && id != IID_lifetime_end { return; }
    let ai = cb_arg(ii, 0);
    if !asn_is_alloca(ai) || !asn_is_interesting_alloca(ai) { return; }
    let ok, size, sc = asn_alloca_size(ai);
    if !ok || sc { return; }
    let apc = AsnApc { ins: ii, ai: ai, size: size, poison: id == IID_lifetime_end };
    if is_static_alloca(ai) { asn_static_apc.push(apc); }
    else if asn_cl_dynamic_allocas { asn_dyn_apc.push(apc); }
}

// for (BasicBlock *BB : depth_first(&F.getEntryBlock())) visit(*BB)
fn asn_fsp_collect(f: i32) {
    var seen: bool[>..] = [];
    var stack: i32[>..<] = [];
    var next: i64[>..<] = [];
    var order: i32[>..<] = [];
    let entry = func_entry(f);
    fn mark(seen: bool[>..]&, b: i32) { let k = block_of(b) as i64; while seen.len <= k { seen.push(false); } seen[k] = true; }
    fn is_seen(seen: bool[>..]&, b: i32) -> bool { let k = block_of(b) as i64; return k < seen.len && seen[k]; }
    mark(seen, entry);
    order.push(entry);
    stack.push(entry);
    next.push(0);
    while stack.len > 0 {
        let bb = stack[stack.len - 1];
        let k = next[next.len - 1];
        if k >= block_nsucc(bb) { stack.pop(); next.pop(); continue; }
        next[next.len - 1] = k + 1;
        let s = block_succ(bb, k);
        if is_seen(seen, s) { continue; }
        mark(seen, s);
        order.push(s);
        stack.push(s);
        next.push(0);
    }
    for bb in order {
        var i = block_first(bb);
        while i >= 0 {
            let cur = i;
            i = inst_next(i);
            let o = iop(cur);
            if o == OP_RET {
                let mt = block_terminating_musttail(bb);
                asn_ret_vec.push(if mt >= 0 { mt } else { cur });
            } else if o == OP_RESUME || o == OP_CLEANUPRET {
                asn_ret_vec.push(cur);
            } else if o == OP_ALLOCA {
                asn_fsp_visit_alloca(cur);
            } else if o == OP_CALL && is_intrinsic_inst(cur) {
                asn_fsp_visit_intrinsic(cur);
            } else if o == OP_CALL {
                if cb_is_inline_asm(cur) && cur != asn_local_dyn_shadow { asn_has_inline_asm = true; }
                if call_has_fn_attr(cur, AK_ReturnsTwice) { asn_has_returns_twice = true; }
            }
        }
    }
}

// copyArgsPassedByValToAllocas
fn asn_copy_args_passed_by_val(f: i32) {
    var ip = block_first(func_entry(f));
    if ip == asn_local_dyn_shadow { ip = inst_next(ip); }
    asn_irb_before(ip);
    for k in func_nargs(f) {
        let a = func_arg(f, k);
        if !aset_has(arg_attrs(a), AK_ByVal) { continue; }
        let ty = attrs[aset_find(arg_attrs(a), AK_ByVal)].ty;
        let pa = aset_find(arg_attrs(a), AK_Alignment);
        let al: u64 = if pa >= 0 { attrs[pa].i1 } else { dl_align(ty, true) as u64 };
        var nm: u8[>..] = [];
        if vals[a].name >= 0 && val_name(a).len > 0 { nm.append(val_name(a)); } else { nm.append(str("Arg", k)); }
        nm.append(".byval");
        let ai = asn_create_alloca(ty, -1, nm);
        asn_set_align(ai, al);
        rauw(a, ai);
        let size = dl_alloc_size(ty);
        irb_memcpy(ai, al as i64, a, al as i64, c_int(T_I64, size), false);
    }
}

// poisonAlloca(V, Size, IRB, DoPoison)
fn asn_poison_alloca(v: i32, size: u64, poison: bool) {
    let a = asn_ptrtoint(v);
    asn_rt_call(if poison { asn_poison_stack_mem } else { asn_unpoison_stack_mem }, [a, asn_ci(size)]);
}

// erase the lifetime markers among V's users
fn asn_erase_lifetime_users(v: i32) {
    var us: i32[>..<] = [];
    var u = first_use(v);
    while u >= 0 { us.push(use_user(u)); u = use_next(u); }
    for x in us { if is_inst(x) && !is_dead(x) && inst_is_lifetime_start_or_end(x) { inst_erase_from_parent(x); } }
}

// handleDynamicAllocaCall(AI)
fn asn_handle_dynamic_alloca(ai: i32) {
    asn_irb_before(ai);
    let aal = asn_inst_align(ai) as u64;
    let al: u64 = if aal > 32 { aal } else { 32 };
    let zero = asn_ci(0);
    let rz = asn_ci(32);
    let old = tys_allocation_size(asn_intptr, ai);
    let partial = asn_and(old, asn_ci(31));
    let misalign = asn_sub(rz, partial);
    let cond = asn_icmp(ASN_NE, misalign, rz, "");
    let ppad = asn_select(cond, misalign, zero);
    let extra = asn_add(asn_ci(al + 32), ppad);
    let nsize = asn_add(old, extra);
    let na = asn_create_alloca(T_I8, nsize, "");
    asn_set_align(na, al);
    let naddr = asn_add(asn_ptrtoint(na), asn_ci(al));
    asn_rt_call(asn_alloca_poison, [naddr, old]);
    irb_store(asn_ptrtoint(na), asn_dyn_alloca_layout, dl_align(asn_intptr, true), false);
    let nptr = asn_inttoptr(naddr, vals[ai].ty);
    asn_erase_lifetime_users(ai);
    rauw(ai, nptr);
    inst_erase_from_parent(ai);
}

// unpoisonDynamicAllocasBeforeInst(InstBefore, SavedStack)
fn asn_unpoison_dynamic_before(before: i32, saved: i32) {
    asn_irb_before(before);
    var area = asn_ptrtoint(saved);
    if iop(before) != OP_RET {
        let none: i32[0] = [];
        let off = irb_intrinsic_call(IID_get_dynamic_area_offset, [asn_intptr], none[..], []);
        area = asn_add(asn_ptrtoint(saved), off);
    }
    let ld = irb_load(asn_intptr, asn_dyn_alloca_layout, dl_align(asn_intptr, true), false, "", false);
    asn_rt_call(asn_allocas_unpoison, [ld, area]);
}

// processDynamicAllocas
fn asn_process_dynamic_allocas(f: i32) {
    if !asn_cl_dynamic_allocas || asn_dyn_alloca_vec.len == 0 { return; }
    for apc in asn_dyn_apc {
        asn_irb_before(apc.ins);
        asn_poison_alloca(apc.ai, apc.size, apc.poison);
    }
    // createDynamicAllocasInitStorage
    asn_irb_before(block_first(func_entry(f)));
    asn_dyn_alloca_layout = asn_create_alloca(asn_intptr, -1, "");
    irb_store(asn_ci(0), asn_dyn_alloca_layout, dl_align(asn_intptr, true), false);
    asn_set_align(asn_dyn_alloca_layout, 32);
    for ai in asn_dyn_alloca_vec { asn_handle_dynamic_alloca(ai); }
    for r in asn_ret_vec { asn_unpoison_dynamic_before(r, asn_dyn_alloca_layout); }
    for sr in asn_stack_restore_vec { asn_unpoison_dynamic_before(sr, op(sr, 0)); }
}

// FunctionStackPoisoner::runOnFunction
fn asn_fsp_run(f: i32) -> bool {
    if !asn_cl_stack { return false; }
    asn_alloca_vec.clear(); asn_static_to_move_up.clear(); asn_ret_vec.clear(); asn_dyn_alloca_vec.clear();
    asn_stack_restore_vec.clear(); asn_static_apc.clear(); asn_dyn_apc.clear();
    asn_local_escape = -1;
    asn_has_inline_asm = false;
    asn_has_returns_twice = false;
    asn_dyn_alloca_layout = -1;
    if asn_cl_redzone_byval { asn_copy_args_passed_by_val(f); }
    asn_fsp_collect(f);
    if asn_alloca_vec.len == 0 && asn_dyn_alloca_vec.len == 0 { return false; }
    asn_fsp_initialize_callbacks();
    asn_process_dynamic_allocas(f);
    asn_process_static_allocas(f);
    return true;
}

// ---------------------------------------------------------------------------------------------
// Static allocas

// findStoresToUninstrumentedArgAllocas(ASan, InsBefore, InitInsts)
fn asn_find_arg_init_stores(ins_before: i32, out: i32[>..<]&) {
    var it = inst_next(ins_before);
    while it >= 0 {
        let o = iop(it);
        if o == OP_ALLOCA || is_cast_op(o) { it = inst_next(it); continue; }
        if o == OP_STORE {
            let p = op(it, 1);
            if !asn_is_alloca(p) || asn_is_interesting_alloca(p) { it = inst_next(it); continue; }
            let v = op(it, 0);
            let direct = vals[v].kind == VK_ARG;
            let via_cast = is_inst(v) && is_cast_op(iop(v)) && vals[op(v, 0)].kind == VK_ARG && v == inst_prev(it);
            if !direct && !via_cast { it = inst_next(it); continue; }
            if via_cast { out.push(v); }
            out.push(it);
            it = inst_next(it);
            continue;
        }
        return;
    }
}

// getAllocaName(AI)
fn asn_alloca_name(ai: i32) -> i32 {
    let an = inst_get_md(ai, MDK_ANNOTATION);
    if an >= 0 {
        for k in mds[an].nops {
            let t = md_op(an, k as i64);
            if t < 0 || mds[t].kind != MK_TUPLE { continue; }
            var j: i64 = 0;
            while j < mds[t].nops as i64 {
                let s = md_op(t, j);
                if s >= 0 && mds[s].kind == MK_STRING && sbytes(mds[s].extra) == "alloca_name_altered" {
                    return mds[md_op(t, j + 1)].extra;
                }
                j++;
            }
        }
    }
    if vals[ai].name < 0 { return intern(""); }
    return vals[ai].name;
}

// DIScope::getFile
fn asn_scope_file(s: i32) -> i32 { if s < 0 { -1 } else if di_kind(s) == DIK_FILE { s } else { di_slot(s, "file") } }

// createAllocaForLayout(IRB, L, Dynamic)
fn asn_create_alloca_for_layout(dynamic: bool) -> i32 {
    var a: i32 = -1;
    if dynamic { a = asn_create_alloca(T_I8, c_int(T_I64, asn_frame_size as i64), "MyAlloca"); }
    else { a = asn_create_alloca(ty_array(T_I8, asn_frame_size as i64), -1, "MyAlloca"); }
    let fa = asn_maxu(asn_frame_align, asn_cl_realign_stack as u64);
    asn_set_align(a, fa);
    return a;
}

// createPHI(IRB, Cond, ValueIfTrue, ThenTerm, ValueIfFalse)
fn asn_create_phi(cond: i32, if_true: i32, then_term: i32, if_false: i32) -> i32 {
    let pn = irb_phi(vals[if_true].ty, 2, "");
    phi_add_incoming(pn, if_false, inst_parent(cond));
    phi_add_incoming(pn, if_true, inst_parent(then_term));
    return pn;
}

fn asn_svd_index(ai: i32) -> i64 { for v, k in asn_svd { if v.ai == ai { return k as i64; } } return -1; }

// processStaticAllocas
fn asn_process_static_allocas(f: i32) {
    if asn_alloca_vec.len == 0 { return; }
    var malloc_idx: i64 = -1;
    let sp = func_subprogram(f);
    let ins_before = asn_alloca_vec[0];
    let ins_bb = inst_parent(ins_before);
    for ai in asn_static_to_move_up { if inst_parent(ai) == ins_bb { inst_move_before(ai, ins_before); } }
    var arg_inits: i32[>..<] = [];
    asn_find_arg_init_stores(ins_before, arg_inits);
    for x in arg_inits { inst_move_before(x, ins_before); }
    if asn_local_escape >= 0 { inst_move_before(asn_local_escape, ins_before); }
    asn_irb_before(ins_before);
    asn_svd.clear();
    for ai in asn_alloca_vec {
        let ok, size, sc = asn_alloca_size(ai);
        asn_svd.push(AsnVar { name: asn_alloca_name(ai), size: size, lifetime_size: 0, align: asn_inst_align(ai) as u64, ai: ai, offset: 0, line: 0 });
    }
    let gran: u64 = (1 as u64) << (asn_scale as u64);
    let min_header = asn_maxu((asn_long_size / 2) as u64, gran);
    asn_compute_frame_layout(gran, min_header);
    for apc in asn_static_apc {
        let k = asn_svd_index(apc.ai);
        asn_svd[k].lifetime_size = asn_svd[k].size;
        if sp >= 0 {
            let ll = inst_get_md(apc.ins, 0);
            if ll >= 0 && asn_scope_file(di_slot(ll, "scope")) == asn_scope_file(sp) {
                let line = di_int(ll, "line") as u64;
                if line != 0 {
                    let cur = asn_svd[k].line;
                    let base = if cur != 0 { cur } else { line };
                    asn_svd[k].line = if base < line { base } else { line };
                }
            }
        }
    }
    var desc: u8[>..] = [];
    asn_frame_description(desc);
    let size = asn_frame_size;
    var do_malloc = asn_uar != ASN_UAR_NEVER && !asn_kernel && size <= 65536;
    var do_dynamic = asn_cl_dynamic_alloca_stack;
    do_dynamic = do_dynamic && !asn_has_inline_asm && !asn_has_returns_twice;
    do_malloc = do_malloc && !asn_has_inline_asm && !asn_has_returns_twice;
    let pty = ty_ptr(dl_alloca_addr_space);
    var static_alloca: i32 = -1;
    if !do_dynamic { static_alloca = asn_create_alloca_for_layout(false); }
    var fake_ptr: i32 = -1;
    var fake_int: i32 = -1;
    var base: i32 = -1;
    var base_alloca: i32 = -1;
    if do_malloc {
        base_alloca = asn_create_alloca(asn_intptr, -1, "asan_local_stack_base");
        if asn_uar == ASN_UAR_RUNTIME {
            let opt = asn_get_or_insert_global("__asan_option_detect_stack_use_after_return", T_I32);
            let ld = irb_load(T_I32, opt, dl_align(T_I32, true), false, "", false);
            let enabled = asn_icmp(ASN_NE, ld, c_int(T_I32, 0), "");
            let term = split_block_and_insert_if_then(enabled, ins_before, false, -1);
            asn_irb_before(term);
            malloc_idx = asn_stack_malloc_size_class(size);
            let fsv = asn_rt_call(asn_stack_malloc[malloc_idx], [asn_ci(size)]);
            asn_irb_before(ins_before);
            fake_int = asn_create_phi(enabled, fsv, term, asn_ci(0));
        } else {
            malloc_idx = asn_stack_malloc_size_class(size);
            fake_int = asn_rt_call(asn_stack_malloc[malloc_idx], [asn_ci(size)]);
        }
        fake_ptr = asn_inttoptr(fake_int, pty);
        let no_fake = asn_icmp(ASN_EQ, fake_int, asn_ci(0), "");
        let term = split_block_and_insert_if_then(no_fake, ins_before, false, -1);
        asn_irb_before(term);
        let av = if do_dynamic { asn_create_alloca_for_layout(true) } else { static_alloca };
        asn_irb_before(ins_before);
        base = asn_create_phi(no_fake, av, term, fake_ptr);
        irb_store(base, base_alloca, dl_align(vals[base].ty, true), false);
    } else {
        fake_int = asn_ci(0);
        fake_ptr = c_null(pty);
        base = if do_dynamic { asn_create_alloca_for_layout(true) } else { static_alloca };
        base_alloca = base;
    }
    asn_process_static_allocas_tail(f, base, base_alloca, fake_int, fake_ptr, do_malloc, malloc_idx, desc);
}

// processStaticAllocas, from the replacement of the allocas on
fn asn_process_static_allocas_tail(f: i32, base: i32, base_alloca: i32, fake_int: i32, fake_ptr: i32, do_malloc: bool,
                                   malloc_idx: i64, desc: const u8[:]) {
    var new_ptrs: i32[>..<] = [];
    for v in asn_svd {
        asn_replace_dbg_declare(v.ai, base_alloca, do_malloc, v.offset as i64);
        let np = asn_ptr_add(base, asn_ci(v.offset));
        rauw(v.ai, np);
        new_ptrs.push(np);
    }
    let al = dl_align(asn_intptr, true);
    irb_store(asn_ci(0x41B58AB3), base, al, false);
    let bp1 = asn_ptr_add(base, asn_ci((asn_long_size / 8) as u64));
    let sdg = asn_private_global_for_string(asn_m, desc, true, "___asan_gen_stack");
    let d = asn_ptrtoint(sdg);
    irb_store(d, bp1, al, false);
    let bp2 = asn_ptr_add(base, asn_ci((2 * asn_long_size / 8) as u64));
    irb_store(asn_ptrtoint(f), bp2, al, false);
    var after_scope: u8[>..] = [];
    asn_shadow_bytes_after_scope(after_scope);
    let sbase = asn_mem_to_shadow(asn_ptrtoint(base));
    asn_copy_to_shadow(after_scope, after_scope, sbase);
    if asn_static_apc.len > 0 {
        var in_scope: u8[>..] = [];
        asn_shadow_bytes(in_scope);
        let g = asn_frame_gran;
        for apc in asn_static_apc {
            let k = asn_svd_index(apc.ai);
            let b = (asn_svd[k].offset / g) as i64;
            let e = b + ((apc.size + g - 1) / g) as i64;
            asn_irb_before(apc.ins);
            if apc.poison { asn_copy_to_shadow_range(after_scope, after_scope, b, e, sbase); }
            else { asn_copy_to_shadow_range(after_scope, in_scope, b, e, sbase); }
        }
    }
    for np in new_ptrs { asn_erase_lifetime_users(np); }
    var clean: u8[>..] = [];
    for x in after_scope { clean.push(0); }
    var after_return: u8[>..] = [];
    for r in asn_ret_vec {
        asn_irb_before(r);
        irb_store(asn_ci(0x45E0360E), base, al, false);
        if do_malloc {
            let cmp = asn_icmp(ASN_NE, fake_int, asn_ci(0), "");
            let then_term, else_term = tys_split_if_then_else(cmp, r, -1);
            asn_irb_before(then_term);
            if asn_max_inline_poison != 0 && malloc_idx <= 4 {
                let class_size = (64 as u64) << (malloc_idx as u64);
                let n = (class_size / asn_frame_gran) as i64;
                while after_return.len < n { after_return.push(0xf5); }
                asn_copy_to_shadow(after_return, after_return, sbase);
                let sfpp = asn_ptr_add(fake_ptr, asn_ci(class_size - (asn_long_size / 8) as u64));
                let sfp = irb_load(asn_intptr, sfpp, al, false, "", false);
                irb_store(c_int(T_I8, 0), asn_inttoptr(sfp, ty_ptr(0)), 1, false);
            } else {
                asn_rt_call(asn_stack_free[malloc_idx], [fake_int, asn_ci(asn_frame_size)]);
            }
            asn_irb_before(else_term);
            asn_copy_to_shadow(after_scope, clean, sbase);
        } else {
            asn_copy_to_shadow(after_scope, clean, sbase);
        }
    }
    for ai in asn_alloca_vec { inst_erase_from_parent(ai); }
}
