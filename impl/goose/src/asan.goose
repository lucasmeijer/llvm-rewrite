// AddressSanitizer (asan): a port of llvm/lib/Transforms/Instrumentation/AddressSanitizer.cpp's AddressSanitizer
// (initializeCallbacks, isInterestingAlloca, ignoreAccess, getInterestingMemoryOperands, isSafeAccess,
// instrumentMop, doInstrumentAddress, instrumentMaskedLoadOrStore, instrumentAddress, createSlowPathCmp,
// generateCrashCode, instrumentUnusualSizeOrAlignment, instrumentMemIntrinsic,
// instrumentPointerComparisonOrSubtraction, maybeInsertAsanInitAtFunctionEntry,
// maybeInsertDynamicShadowAtFunctionEntry, markEscapedLocalAllocas, markCatchParametersAsUninteresting,
// instrumentFunction) and AddressSanitizerPass::run, with llvm/lib/Analysis/ValueTracking.cpp
// (findAllocaForValue, via sanmd.goose) and the ObjectSizeOffsetVisitor of memorybuiltins.goose.
// Shared state and options: asan_common.goose; the stack: asan_stack.goose; globals: asan_globals.goose.
import std;
import ir;
import irutil;
import calls;
import instinfo;
import flags;
import gen_attrs;
import gen_iids;
import datalayout;
import triple;
import gen_triple;
import tli;
import constfold;
import sroa;
import simplifycfg;
import ipoutil;
import ipo_globals;
import build_libcalls;
import sancov;
import sanmd;
import tsan;
import mem2reg;
import instsimplify;
import inline_function;
import memorybuiltins;
import apint;
import vt;
import knownbits;
import loop_unroll;
import asan_common;
import asan_stack;
import asan_globals;
import stack_safety;

// ---------------------------------------------------------------------------------------------
// Runtime callbacks (AddressSanitizer::initializeCallbacks)

// AsanErrorCallback[IsWrite][Exp][SizeIndex], AsanMemoryAccessCallback[...]: index (w * 2 + exp) * 5 + size
var asn_err_cb: AsnCallee[>..<];
var asn_mac_cb: AsnCallee[>..<];
var asn_err_n_cb: AsnCallee[>..<];   // [IsWrite * 2 + Exp]
var asn_mac_n_cb: AsnCallee[>..<];
var asn_memmove: AsnCallee;
var asn_memcpy: AsnCallee;
var asn_memset: AsnCallee;
var asn_no_return_cb: AsnCallee;
var asn_ptr_cmp_cb: AsnCallee;
var asn_ptr_sub_cb: AsnCallee;

fn asn_initialize_callbacks() {
    asn_err_cb.clear(); asn_mac_cb.clear(); asn_err_n_cb.clear(); asn_mac_n_cb.clear();
    let z = AsnCallee { f: -1, fty: -1 };
    asn_err_cb.resize(20, z); asn_mac_cb.resize(20, z); asn_err_n_cb.resize(4, z); asn_mac_n_cb.resize(4, z);
    let ip = asn_intptr;
    let ending: const u8[:] = if asn_recover { "_noabort" } else { "" };
    for exp in 2 {
        for w in 2 {
            let ts: const u8[:] = if w == 1 { "store" } else { "load" };
            let es: const u8[:] = if exp == 1 { "exp_" } else { "" };
            var al2: i32 = 0;
            var al1: i32 = 0;
            var ps2: i32[>..<] = [ip, ip];
            var ps1: i32[>..<] = [ip];
            if exp == 1 {
                ps2.push(T_I32);
                ps1.push(T_I32);
                let ak = gcv_ext_param(false);
                if ak >= 0 {
                    let s = aset_get([attr_enum(ak)]);
                    let z: i32 = 0;
                    al2 = alist_get([z, z, z, z, s]);
                    al1 = alist_get([z, z, z, s]);
                }
            }
            let k2 = w * 2 + exp;
            asn_err_n_cb[k2] = asn_insert_fn(str("__asan_report_", es, ts, "_n", ending), T_VOID, ps2, al2);
            asn_mac_n_cb[k2] = asn_insert_fn(str(asn_cl_callback_prefix, es, ts, "N", ending), T_VOID, ps2, al2);
            for si in 5 {
                let suffix = str(ts, (1 as i64) << (si as i64));
                asn_err_cb[k2 * 5 + si] = asn_insert_fn(str("__asan_report_", es, suffix, ending), T_VOID, ps1, al1);
                asn_mac_cb[k2 * 5 + si] = asn_insert_fn(str(asn_cl_callback_prefix, es, suffix, ending), T_VOID, ps1, al1);
            }
        }
    }
    var prefix: u8[>..] = [];
    if !(asn_kernel && !asn_cl_kasan_mem_intrin_prefix) { prefix.append(asn_cl_callback_prefix); }
    let pt = ty_ptr(0);
    asn_memmove = asn_insert_fn3(str(prefix, "memmove"), pt, pt, pt, ip);
    asn_memcpy = asn_insert_fn3(str(prefix, "memcpy"), pt, pt, pt, ip);
    // TLI->getAttrList(C, {1}, /*Signed=*/false)
    let a1: i64[1] = [1];
    let msal = gcv_attr_list(3, a1[..], false, false);
    let msps: i32[3] = [pt, T_I32, ip];
    asn_memset = asn_insert_fn(str(prefix, "memset"), pt, msps[..], msal);
    asn_no_return_cb = asn_insert_fn0("__asan_handle_no_return", T_VOID);
    asn_ptr_cmp_cb = asn_insert_fn2("__sanitizer_ptr_cmp", T_VOID, ip, ip);
    asn_ptr_sub_cb = asn_insert_fn2("__sanitizer_ptr_sub", T_VOID, ip, ip);
    // Mapping.InGlobal is only set for Android ARM
    asn_insert_fn1("llvm.amdgcn.is.shared", T_I1, pt);
    asn_insert_fn1("llvm.amdgcn.is.private", T_I1, pt);
}

// ---------------------------------------------------------------------------------------------
// Per-function state

var asn_local_dyn_shadow: i32 = -1;   // LocalDynamicShadow
// ProcessedAllocas: value id -> 0 = not processed, 1 = not interesting, 2 = interesting
var asn_pa: u8[>..];
var asn_pa_list: i32[>..<];

fn asn_pa_get(ai: i32) -> u8 { if (ai as i64) < asn_pa.len { asn_pa[ai] } else { 0 } }
fn asn_pa_set(ai: i32, interesting: bool) {
    while asn_pa.len <= (ai as i64) { asn_pa.push(0); }
    if asn_pa[ai] == 0 { asn_pa_list.push(ai); }
    asn_pa[ai] = if interesting { 2 } else { 1 };
}
fn asn_pa_clear() {
    for a in asn_pa_list { asn_pa[a] = 0; }
    asn_pa_list.clear();
}

// AllocaInst::getAllocationSize(DL): (known, bytes, scalable)
fn asn_alloca_size(ai: i32) -> bool, u64, bool {
    let t = insts[inst_of(ai)].ty2;
    let sz = dl_alloc_size(t) as u64;
    let sc = dl_ty_scalable(t);
    let n = op(ai, 0);
    if vals[n].kind == VK_CINT && cint_lo(n) == 1 && ty_bits(vals[n].ty) <= 64 { return true, sz, sc; }
    if vals[n].kind != VK_CINT { return false, 0, sc; }
    // getZExtValue of a wider constant and an overflowing product: undefined in LLVM (the nullopt is dereferenced)
    if ty_bits(vals[n].ty) > 64 { asn_fail("an alloca whose array size is wider than 64 bits"); }
    let c = cint_lo(n);
    if c != 0 && sz > 0xFFFFFFFFFFFFFFFF / c { asn_fail("an alloca whose size overflows 64 bits"); }
    return true, sz * c, false;
}

fn asn_is_alloca(v: i32) -> bool { is_inst_op(v, OP_ALLOCA) }

// AddressSanitizer::isInterestingAlloca(AI)
fn asn_is_interesting_alloca(ai: i32) -> bool {
    let p = asn_pa_get(ai);
    if p != 0 { return p == 2; }
    // try_emplace: the entry exists (false) while the conditions are evaluated
    asn_pa_set(ai, false);
    let x = insts[inst_of(ai)];
    var r = ty_is_sized(x.ty2);
    if r && is_static_alloca(ai) {
        let ok, sz, sc = asn_alloca_size(ai);
        if sz == 0 { r = false; }
    }
    if r && asn_cl_skip_promotable && is_alloca_promotable(ai) { r = false; }
    if r && (x.bits & 1) != 0 { r = false; }
    if r && (x.bits & 2) != 0 { r = false; }
    if r && asn_cl_use_stack_safety && stk_is_safe(ai) { r = false; }
    asn_pa_set(ai, r);
    return r;
}

// isSupportedAddrspace(TargetTriple, Addr)
fn asn_is_supported_addrspace(v: i32) -> bool {
    let t = vals[v].ty;
    let pt = if ty_is_vector(t) { ty_elem(t) } else { t };
    return ptr_as(pt) == 0;
}

// AddressSanitizer::ignoreAccess(Inst, Ptr)
fn asn_ignore_access(i: i32, p: i32) -> bool {
    if !asn_is_supported_addrspace(p) { return true; }
    if ce_is_swift_error(p) { return true; }
    if asn_is_alloca(p) && asn_cl_skip_promotable && !asn_is_interesting_alloca(p) { return true; }
    if asn_cl_use_stack_safety && stk_access_is_safe(i) && sbm_find_alloca_for_value(p) >= 0 { return true; }
    return false;
}

// InterestingMemoryOperand
struct AsnMop {
    insn: i32, opno: i64, is_write: bool, op_ty: i32, store_bits: u64, scalable: bool, align: i64,
    mask: i32, evl: i32, stride: i32
}
var asn_mops: AsnMop[>..<];

fn asn_mop(i: i32, opno: i64, w: bool, t: i32, align: i64, mask: i32, evl: i32, stride: i32) -> AsnMop {
    return AsnMop { insn: i, opno: opno, is_write: w, op_ty: t, store_bits: (dl_store_size(t) * 8) as u64,
                    scalable: dl_ty_scalable(t), align: align, mask: mask, evl: evl, stride: stride };
}
fn asn_mop_ptr(m: AsnMop) -> i32 { op(m.insn, m.opno) }
fn asn_inst_align(i: i32) -> i64 { let a = insts[inst_of(i)].align; return if a == 0 { 1 } else { 1 << (a - 1) as i64 }; }

// AddressSanitizer::getInterestingMemoryOperands(I, Interesting, TTI)
fn asn_interesting_operands(i: i32, out: AsnMop[>..<]&) {
    if asn_local_dyn_shadow == i { return; }
    let o = iop(i);
    if o == OP_LOAD {
        if !asn_cl_reads || asn_ignore_access(i, op(i, 0)) { return; }
        out.push(asn_mop(i, 0, false, vals[i].ty, asn_inst_align(i), -1, -1, -1));
    } else if o == OP_STORE {
        if !asn_cl_writes || asn_ignore_access(i, op(i, 1)) { return; }
        out.push(asn_mop(i, 1, true, vals[op(i, 0)].ty, asn_inst_align(i), -1, -1, -1));
    } else if o == OP_ATOMICRMW {
        if !asn_cl_atomics || asn_ignore_access(i, op(i, 0)) { return; }
        out.push(asn_mop(i, 0, true, vals[op(i, 1)].ty, 0, -1, -1, -1));
    } else if o == OP_CMPXCHG {
        if !asn_cl_atomics || asn_ignore_access(i, op(i, 0)) { return; }
        out.push(asn_mop(i, 0, true, vals[op(i, 1)].ty, 0, -1, -1, -1));
    } else if o == OP_CALL {
        let id = call_iid(i);
        if id == IID_masked_load || id == IID_masked_store || id == IID_masked_gather || id == IID_masked_scatter {
            let w = vals[i].ty == T_VOID;
            let off: i64 = if w { 1 } else { 0 };
            if w && !asn_cl_writes { return; }
            if !w && !asn_cl_reads { return; }
            if asn_ignore_access(i, op(i, off)) { return; }
            let t: i32 = if w { vals[cb_arg(i, 0)].ty } else { vals[i].ty };
            let al = ic::cb_param_align(i, 0) as i64;
            out.push(asn_mop(i, off, w, t, al, op(i, 1 + off), -1, -1));
            return;
        }
        if id == IID_masked_expandload || id == IID_masked_compressstore {
            let w = id == IID_masked_compressstore;
            let off: i64 = if w { 1 } else { 0 };
            if w && !asn_cl_writes { return; }
            if !w && !asn_cl_reads { return; }
            let bp = op(i, off);
            if asn_ignore_access(i, bp) { return; }
            let al = pointer_alignment(bp);
            let t: i32 = if w { vals[cb_arg(i, 0)].ty } else { vals[i].ty };
            asn_irb_before(i);
            let mask = op(i, 1 + off);
            let ext_ty = ty_vector(asn_intptr, types[t].cnt as i64, types[t].kind == TK_SVEC);
            let ext = irb_cast(OP_ZEXT, mask, ext_ty, "", false);
            let evl = irb_intrinsic_call(IID_vector_reduce_add, [ext_ty], [ext], []);
            let tm = c_splat(vals[mask].ty, c_true());
            out.push(asn_mop(i, off, w, t, al, tm, evl, -1));
            return;
        }
        if id == IID_vp_load || id == IID_vp_store || id == IID_experimental_vp_strided_load || id == IID_experimental_vp_strided_store {
            let w = vals[i].ty == T_VOID;
            if w && !asn_cl_writes { return; }
            if !w && !asn_cl_reads { return; }
            let pos: i64 = if w { 1 } else { 0 };
            let strided = id == IID_experimental_vp_strided_load || id == IID_experimental_vp_strided_store;
            let t: i32 = if w { vals[cb_arg(i, 0)].ty } else { vals[i].ty };
            var al = pointer_alignment(op(i, pos));
            var stride: i32 = -1;
            if strided {
                stride = op(i, pos + 1);
                let pa = if al <= 0 { 1 } else { al };
                if vals[stride].kind != VK_CINT || ty_bits(vals[stride].ty) > 64 || (cint_lo(stride) % (pa as u64)) != 0 { al = 1; }
            }
            let mk = pos + (if strided { 2 } else { 1 });
            out.push(asn_mop(i, pos, w, t, al, op(i, mk), op(i, mk + 1), stride));
            return;
        }
        if id == IID_vp_gather || id == IID_vp_scatter {
            let w = id == IID_vp_scatter;
            if w && !asn_cl_writes { return; }
            if !w && !asn_cl_reads { return; }
            let pos: i64 = if w { 1 } else { 0 };
            let t: i32 = if w { vals[cb_arg(i, 0)].ty } else { vals[i].ty };
            let al = ic::cb_param_align(i, pos) as i64;
            out.push(asn_mop(i, pos, w, t, al, op(i, pos + 1), op(i, pos + 2), -1));
            return;
        }
        if is_intrinsic_inst(i) { return; }
        for k in cb_nargs(i) {
            if !asn_cl_byval || !cb_is_byval_arg(i, k) || asn_ignore_access(i, cb_arg(i, k)) { continue; }
            out.push(asn_mop(i, k, false, cb_param_byval_type(i, k), 1, -1, -1, -1));
        }
    } else if o == OP_INVOKE || o == OP_CALLBR {
        // a CallBase that is not a CallInst: not interesting
    }
}

// isPointerOperand / isInterestingPointerComparison / isInterestingPointerSubtraction
fn asn_is_pointer_operand(v: i32) -> bool { ty_kind(vals[v].ty) == TK_PTR || is_inst_op(v, OP_PTRTOINT) }
fn asn_is_interesting_ptr_cmp(i: i32) -> bool {
    if iop(i) != OP_ICMP { return false; }
    let p = insts[inst_of(i)].pred as i64;
    if p == 32 || p == 33 { return false; }
    return asn_is_pointer_operand(op(i, 0)) && asn_is_pointer_operand(op(i, 1));
}
fn asn_is_interesting_ptr_sub(i: i32) -> bool {
    if iop(i) != OP_SUB { return false; }
    return asn_is_pointer_operand(op(i, 0)) && asn_is_pointer_operand(op(i, 1));
}

// AddressSanitizer::GlobalIsLinkerInitialized(G)
fn asn_global_is_linker_initialized(g: i32) -> bool {
    if !ig_has_init(g) { return false; }
    if (globs[glob_of(g)].sanitizer & 8) != 0 { return false; }
    return true;
}

// AddressSanitizer::isSafeAccess(ObjSizeVis, Addr, TypeStoreSize)
fn asn_is_safe_access(addr: i32, bits: u64, scalable: bool) -> bool {
    if scalable { return false; }
    os_mode = OSM_EXACT_SIZE_FROM_OFFSET;
    os_round_to_align = false;
    os_null_unknown = false;
    os_use_aa = false;
    let ok, size, off = os_compute(addr);
    if !ok { return false; }
    let s = ap_zext64(size);
    let o = ap_sext64(off);
    return o >= 0 && s >= (o as u64) && s - (o as u64) >= bits / 8;
}

// ---------------------------------------------------------------------------------------------
// Instrumenting one access

// AddressSanitizer::memToShadow(Shadow, IRB)
fn asn_mem_to_shadow(v: i32) -> i32 {
    let sh = irb_binop(OP_LSHR, v, asn_ci(asn_scale as u64), "", false);
    if asn_offset == 0 { return sh; }
    let base = if asn_local_dyn_shadow >= 0 { asn_local_dyn_shadow } else { asn_ci(asn_offset) };
    if asn_or_offset { return irb_binop(OP_OR, sh, base, "", false); }
    return irb_binop(OP_ADD, sh, base, "", false);
}

fn asn_size_index(bits: u64) -> i64 { var n = bits / 8; var r: i64 = 0; while n > 1 { n = n >> 1; r++; } return r; }

// MDBuilder::createUnlikelyBranchWeights(): (1, 2^20 - 1)
fn asn_unlikely_bw() -> i32 {
    let a = md_string("branch_weights");
    let b = md_value(c_int(T_I32, 1));
    let c = md_value(c_int(T_I32, 1048575));
    return md_get(MK_TUPLE, -1, [a, b, c], false);
}

// AddressSanitizer::generateCrashCode(InsertBefore, Addr, IsWrite, AccessSizeIndex, SizeArgument, Exp)
fn asn_generate_crash_code(before: i32, addr: i32, w: bool, idx: i64, size_arg: i32, exp: i64) -> i32 {
    asn_irb_instr(before);
    let k2 = (if w { 2 } else { 0 }) + (if exp == 0 { 0 } else { 1 });
    var c: i32 = -1;
    if size_arg >= 0 {
        if exp == 0 { c = asn_rt_call(asn_err_n_cb[k2], [addr, size_arg]); }
        else { c = asn_rt_call(asn_err_n_cb[k2], [addr, size_arg, c_int(T_I32, exp)]); }
    } else {
        if exp == 0 { c = asn_rt_call(asn_err_cb[k2 * 5 + idx], [addr]); }
        else { c = asn_rt_call(asn_err_cb[k2 * 5 + idx], [addr, c_int(T_I32, exp)]); }
    }
    cb_add_fn_attr_enum(c, AK_NoMerge);
    return c;
}

// AddressSanitizer::createSlowPathCmp(IRB, AddrLong, ShadowValue, TypeStoreSize)
fn asn_slow_path_cmp(addr_long: i32, shadow: i32, bits: u64) -> i32 {
    let gran: u64 = (1 as u64) << (asn_scale as u64);
    var last = asn_and(addr_long, asn_ci(gran - 1));
    if bits / 8 > 1 { last = asn_add(last, asn_ci(bits / 8 - 1)); }
    last = asn_zext_or_trunc(last, vals[shadow].ty);
    return asn_icmp(ASN_SGE, last, shadow, "");
}

// AddressSanitizer::instrumentAddress(OrigIns, InsertBefore, Addr, Alignment, TypeStoreSize, IsWrite,
// SizeArgument, UseCalls, Exp)
fn asn_instrument_address(orig: i32, before: i32, addr: i32, align: i64, bits: u64, w: bool, size_arg: i32, use_calls: bool, exp: i64) {
    asn_irb_instr(before);
    let idx = asn_size_index(bits);
    if use_calls && asn_cl_optimize_callbacks {
        let packed = (if w { 32 } else { 0 }) + (if asn_kernel { 1 } else { 0 }) + (idx << 1);
        let p0 = irb_ptr_cast(addr, ty_ptr(0), "");
        let none: i32[0] = [];
        irb_intrinsic_call(IID_asan_check_memaccess, none[..], [p0, c_int(T_I32, packed)], []);
        return;
    }
    let addr_long = asn_ptrtoint(addr);
    let k2 = (if w { 2 } else { 0 }) + (if exp == 0 { 0 } else { 1 });
    if use_calls {
        if exp == 0 { asn_rt_call(asn_mac_cb[k2 * 5 + idx], [addr_long]); }
        else { asn_rt_call(asn_mac_cb[k2 * 5 + idx], [addr_long, c_int(T_I32, exp)]); }
        return;
    }
    let sbits = bits >> (asn_scale as u64);
    let shadow_ty = ty_int(if sbits > 8 { sbits as i64 } else { 8 });
    let shadow_ptr_ty = ty_ptr(asn_cl_shadow_as);
    let sp = asn_mem_to_shadow(addr_long);
    let a1: i64 = if align <= 0 { 1 } else { align };
    var salign = a1 >> asn_scale;
    if salign < 1 { salign = 1; }
    let sv = irb_load(shadow_ty, asn_inttoptr(sp, shadow_ptr_ty), salign, false, "", false);
    let cmp = asn_is_not_null(sv);
    let gran: u64 = (1 as u64) << (asn_scale as u64);
    var crash_term: i32 = -1;
    let slow = asn_cl_always_slow_path || bits < 8 * gran;
    if slow {
        let check_term = split_block_and_insert_if_then(cmp, before, false, asn_unlikely_bw());
        let next_bb = term_succ(check_term, 0);
        asn_irb_before(check_term);
        let cmp2 = asn_slow_path_cmp(addr_long, sv, bits);
        if asn_recover {
            crash_term = split_block_and_insert_if_then(cmp2, check_term, false, -1);
        } else {
            let fv = block_func(next_bb);
            let crash_bb = create_block_before(fv, next_bb, "");
            crash_term = create_inst(OP_UNREACHABLE, T_VOID, []);
            block_append_inst(crash_bb, crash_term);
            let nt = create_inst(OP_CONDBR, T_VOID, [cmp2, crash_bb, next_bb]);
            let odl = inst_get_md(check_term, 0);
            inst_insert_before(nt, check_term);
            if odl >= 0 { inst_set_md(nt, 0, odl); }
            inst_erase_from_parent(check_term);
        }
    } else {
        crash_term = split_block_and_insert_if_then(cmp, before, !asan_recover_flag(), -1);
    }
    let crash = asn_generate_crash_code(crash_term, addr_long, w, idx, size_arg, exp);
    let odl = inst_get_md(orig, 0);
    if odl >= 0 { inst_set_md(crash, 0, odl); }
}
fn asan_recover_flag() -> bool { asn_recover }

// AddressSanitizer::instrumentUnusualSizeOrAlignment(I, InsertBefore, Addr, TypeStoreSize, IsWrite,
// SizeArgument, UseCalls, Exp)
fn asn_instrument_unusual(i: i32, before: i32, addr: i32, bits: u64, scalable: bool, w: bool, use_calls: bool, exp: i64) {
    asn_irb_instr(before);
    var nbits = asn_ci(bits);
    if scalable && bits != 0 {
        let none: i32[0] = [];
        let vs = irb_intrinsic_call(IID_vscale, [asn_intptr], none[..], []);
        nbits = vs;
        if bits != 1 {
            let mul = create_inst(OP_MUL, asn_intptr, [vs, asn_ci(bits)]);
            insts[inst_of(mul)].flags = FL_NUW;
            nbits = irb_insert(mul, "", false);
        }
    }
    let size = irb_binop(OP_LSHR, nbits, asn_ci(3), "", false);
    let addr_long = asn_ptrtoint(addr);
    let k2 = (if w { 2 } else { 0 }) + (if exp == 0 { 0 } else { 1 });
    if use_calls {
        if exp == 0 { asn_rt_call(asn_mac_n_cb[k2], [addr_long, size]); }
        else { asn_rt_call(asn_mac_n_cb[k2], [addr_long, size, c_int(T_I32, exp)]); }
        return;
    }
    let smo = asn_sub(size, asn_ci(1));
    let last = asn_inttoptr(asn_add(addr_long, smo), vals[addr].ty);
    asn_instrument_address(i, before, addr, 0, 8, w, size, false, exp);
    asn_instrument_address(i, before, last, 0, 8, w, size, false, exp);
}

// doInstrumentAddress(Pass, I, InsertBefore, Addr, Alignment, Granularity, TypeStoreSize, IsWrite, SizeArgument,
// UseCalls, Exp)
fn asn_do_instrument_address(i: i32, before: i32, addr: i32, align: i64, bits: u64, scalable: bool, w: bool, use_calls: bool, exp: i64) {
    let gran: i64 = 1 << asn_scale;
    if !scalable && (bits == 8 || bits == 16 || bits == 32 || bits == 64 || bits == 128) {
        if align <= 0 || align >= gran || align >= (bits / 8) as i64 {
            asn_instrument_address(i, before, addr, align, bits, w, -1, use_calls, exp);
            return;
        }
    }
    asn_instrument_unusual(i, before, addr, bits, scalable, w, use_calls, exp);
}

// SplitBlockAndInsertSimpleForLoop(End, SplitBefore): (the body's insertion point, the induction variable)
fn asn_split_simple_for_loop(end: i32, before: i32) -> i32, i32 {
    let pred = inst_parent(before);
    let body = split_block(pred, before, str(val_name(pred), ".split"));
    let exit = split_block(body, before, str(val_name(body), ".split"));
    let ty = vals[end].ty;
    let bw = ty_bits(ty) as i64;
    let bt = block_terminator(body);
    asn_irb_before(bt);
    let iv = irb_phi(ty, 2, "iv");
    var ivname: u8[>..] = [];
    ivname.append(val_name(iv));
    let ivn = irb_binop(OP_ADD, iv, c_int(ty, 1), str(ivname, ".next"), true);
    if is_inst(ivn) { insts[inst_of(ivn)].flags = if bw != 2 { FL_NUW | FL_NSW } else { FL_NUW }; }
    let chk = asn_icmp(ASN_EQ, ivn, end, str(ivname, ".check"));
    irb_insert(create_inst(OP_CONDBR, T_VOID, [chk, exit, body]), "", false);
    inst_erase_from_parent(bt);
    phi_add_incoming(iv, c_int(ty, 0), pred);
    phi_add_incoming(iv, ivn, body);
    return first_non_phi(body), iv;
}

// CreateElementCount(IntptrTy, EC)
fn asn_element_count(vty: i32) -> i32 {
    let n = types[vty].cnt as u64;
    if types[vty].kind != TK_SVEC || n == 0 { return asn_ci(n); }
    let none: i32[0] = [];
    let vs = irb_intrinsic_call(IID_vscale, [asn_intptr], none[..], []);
    if n == 1 { return vs; }
    let mul = create_inst(OP_MUL, asn_intptr, [vs, asn_ci(n)]);
    insts[inst_of(mul)].flags = FL_NUW;
    return irb_insert(mul, "", false);
}

// One lane of SplitBlockAndInsertForEachLane's callback in instrumentMaskedLoadOrStore
fn asn_masked_lane(m: AsnMop, addr: i32, stride: i32, index0: i32, ebits: u64, use_calls: bool, exp: i64) {
    var index = index0;
    let me = irb_extractelement(m.mask, index, "");
    if vals[me].kind == VK_CINT {
        if cint_lo(me) == 0 { return; }
    } else {
        let then_term = split_block_and_insert_if_then(me, irb_pos, false, -1);
        asn_irb_before(then_term);
    }
    var ia: i32 = -1;
    if ty_is_vector(vals[addr].ty) {
        ia = irb_extractelement(addr, index, "");
    } else if stride >= 0 {
        index = irb_binop(OP_MUL, index, stride, "", false);
        ia = asn_ptr_add(addr, index);
    } else {
        ia = irb_gep(m.op_ty, addr, [asn_ci(0), index], 0, "", false);
    }
    asn_do_instrument_address(m.insn, irb_pos, ia, m.align, ebits, false, m.is_write, use_calls, exp);
}

// AddressSanitizer::instrumentMaskedLoadOrStore(Mask, EVL, Stride, I, Addr, Alignment, ...)
fn asn_instrument_masked(m: AsnMop, addr: i32, use_calls: bool, exp: i64) {
    let vty = m.op_ty;
    let ebits = (dl_store_size(ty_elem(vty)) * 8) as u64;
    let i = m.insn;
    asn_irb_before(i);
    var loop_before = i;
    var evl = m.evl;
    if evl >= 0 {
        let ne = asn_icmp(ASN_NE, evl, c_int(vals[evl].ty, 0), "");
        loop_before = split_block_and_insert_if_then(ne, i, false, -1);
        asn_irb_before(loop_before);
        evl = asn_zext_or_trunc(evl, asn_intptr);
        let ec = asn_element_count(vty);
        evl = irb_intrinsic_call(IID_umin, [asn_intptr], [evl, ec], []);
    } else {
        evl = asn_element_count(vty);
    }
    var stride = m.stride;
    if stride >= 0 { stride = asn_zext_or_trunc(stride, asn_intptr); }
    if vals[evl].kind != VK_CINT {
        let bp, iv = asn_split_simple_for_loop(evl, loop_before);
        asn_irb_before(bp);
        asn_masked_lane(m, addr, stride, iv, ebits, use_calls, exp);
        return;
    }
    let n = cint_lo(evl);
    for idx in n {
        asn_irb_before(loop_before);
        asn_masked_lane(m, addr, stride, c_int(vals[evl].ty, idx as i64), ebits, use_calls, exp);
    }
}

// AddressSanitizer::instrumentMop(ObjSizeVis, O, UseCalls, DL)
fn asn_instrument_mop(m: AsnMop, use_calls: bool) {
    let addr = asn_mop_ptr(m);
    let exp = asn_cl_force_experiment;
    if asn_cl_opt && asn_cl_opt_globals {
        let g = get_underlying_object(addr, 6);
        if vals[g].kind == VK_GVAR && (!asn_cl_initializers || asn_global_is_linker_initialized(g)) &&
           asn_is_safe_access(addr, m.store_bits, m.scalable) {
            return;
        }
    }
    if asn_cl_opt && asn_cl_opt_stack {
        if asn_is_alloca(get_underlying_object(addr, 6)) && asn_is_safe_access(addr, m.store_bits, m.scalable) { return; }
    }
    if m.mask >= 0 {
        asn_instrument_masked(m, addr, use_calls, exp);
    } else {
        asn_do_instrument_address(m.insn, m.insn, addr, m.align, m.store_bits, m.scalable, m.is_write, use_calls, exp);
    }
}

// AddressSanitizer::instrumentMemIntrinsic(MI)
fn asn_instrument_mem_intrinsic(mi: i32) {
    asn_irb_instr(mi);
    let pt = ty_ptr(0);
    let id = call_iid(mi);
    if id == IID_memcpy || id == IID_memcpy_inline || id == IID_memmove {
        let d = asn_addrspace_cast(cb_arg(mi, 0), pt);
        let s = asn_addrspace_cast(cb_arg(mi, 1), pt);
        let n = asn_zext_or_trunc(cb_arg(mi, 2), asn_intptr);
        asn_rt_call(if id == IID_memmove { asn_memmove } else { asn_memcpy }, [d, s, n]);
    } else {
        let d = asn_addrspace_cast(cb_arg(mi, 0), pt);
        let v = asn_zext_or_trunc(cb_arg(mi, 1), T_I32);
        let n = asn_zext_or_trunc(cb_arg(mi, 2), asn_intptr);
        asn_rt_call(asn_memset, [d, v, n]);
    }
    inst_erase_from_parent(mi);
}

// AddressSanitizer::instrumentPointerComparisonOrSubtraction(I)
fn asn_instrument_ptr_cmp_or_sub(i: i32) {
    asn_irb_before(i);
    var a = op(i, 0);
    var b = op(i, 1);
    if ty_kind(vals[a].ty) == TK_PTR { a = asn_ptrtoint(a); }
    if ty_kind(vals[b].ty) == TK_PTR { b = asn_ptrtoint(b); }
    asn_rt_call(if iop(i) == OP_ICMP { asn_ptr_cmp_cb } else { asn_ptr_sub_cb }, [a, b]);
}

// ---------------------------------------------------------------------------------------------
// The function

// Module::getOrInsertGlobal(Name, Ty)
fn asn_get_or_insert_global(name: const u8[:], ty: i32) -> i32 {
    let v = symtab_lookup(modules[asn_m].symtab, intern(name));
    if v >= 0 {
        if vals[v].kind != VK_GVAR { asn_fail(str("a non-variable named ", name)); }
        return v;
    }
    let gv = ig_new_gvar(asn_m, ty, false, LK_EXTERNAL, -1, 0, dl_globals_as);
    module_append_global(gv);
    set_name(gv, name);
    return gv;
}

fn asn_contains(s: const u8[:], sub: const u8[:]) -> bool {
    if sub.len > s.len { return false; }
    for k in s.len - sub.len + 1 { if s[k..k + sub.len] == sub { return true; } }
    return false;
}

// AddressSanitizer::maybeInsertAsanInitAtFunctionEntry(F)
fn asn_maybe_insert_init(f: i32) -> bool {
    if !asn_contains(val_name(f), " load]") { return false; }
    let none: i32[0] = [];
    let initf, initty = san_declare_init_function("__asan_init", none[..], false);
    let entry = func_entry(f);
    asn_irb_before(block_first(entry));
    irb_head = true;
    san_call(initf, initty, none[..]);
    return true;
}

// AddressSanitizer::maybeInsertDynamicShadowAtFunctionEntry(F)
fn asn_maybe_insert_dynamic_shadow(f: i32) -> bool {
    if asn_offset != ASN_DYNAMIC_SHADOW { return false; }
    asn_irb_before(block_first(func_entry(f)));
    let g = asn_get_or_insert_global("__asan_shadow_memory_dynamic_address", asn_intptr);
    asn_local_dyn_shadow = irb_load(asn_intptr, g, dl_align(asn_intptr, true), false, "", false);
    return true;
}

// AddressSanitizer::markEscapedLocalAllocas(F)
fn asn_mark_escaped_local_allocas(f: i32) {
    let le = symtab_lookup(modules[asn_m].symtab, intern("llvm.localescape"));
    if le < 0 || vals[le].kind != VK_FUNC { return; }
    var i = block_first(func_entry(f));
    while i >= 0 {
        if is_call(i) && call_iid(i) == IID_localescape {
            for k in cb_nargs(i) {
                let a = strip_pointer_casts(cb_arg(i, k));
                if asn_is_alloca(a) { asn_pa_set(a, false); }
            }
            break;
        }
        i = inst_next(i);
    }
}

// AddressSanitizer::markCatchParametersAsUninteresting(F)
fn asn_mark_catch_parameters(f: i32) {
    var bb = func_first_block(f);
    while bb >= 0 {
        var i = block_first(bb);
        while i >= 0 {
            if iop(i) == OP_CATCHPAD {
                for k in nops(i) - 1 { let a = op(i, k); if asn_is_alloca(a) { asn_pa_set(a, false); } }
            }
            i = inst_next(i);
        }
        bb = block_next(bb);
    }
}

// AddressSanitizer::suppressInstrumentationSiteForDebug(Instrumented)
var asn_num_instrumented: i64 = 0;
fn asn_suppress_for_debug() -> bool {
    let n = asn_num_instrumented;
    let should = asn_cl_debug_min < 0 || asn_cl_debug_max < 0 || (n >= asn_cl_debug_min && n <= asn_cl_debug_max);
    asn_num_instrumented++;
    return !should;
}

fn asn_ptr_set_has(s: i32[>..<]&, v: i32) -> bool { for x in s { if x == v { return true; } } return false; }

// AddressSanitizer::instrumentFunction(F, TLI, TTI)
fn asn_instrument_function(f: i32) -> bool {
    var modified = false;
    if func_has_fn_attr(f, AK_Naked) { return false; }
    if asn_maybe_insert_init(f) { modified = true; }
    if !func_has_fn_attr(f, AK_SanitizeAddress) { return modified; }
    if func_has_fn_attr(f, AK_DisableSanitizerInstrumentation) { return modified; }
    asn_initialize_callbacks();
    asn_pa_clear();
    asn_local_dyn_shadow = -1;
    asn_rtci_begin(f);
    let r = asn_instrument_function_body(f, modified);
    asn_rtci_finish(f);
    asn_local_dyn_shadow = -1;
    asn_pa_clear();
    irb_dl = -1;
    return r;
}

fn asn_instrument_function_body(f: i32, modified0: bool) -> bool {
    var modified = modified0;
    if asn_maybe_insert_dynamic_shadow(f) { modified = true; }
    asn_mark_escaped_local_allocas(f);
    if asn_tt.os == TOS_Win32 { asn_mark_catch_parameters(f); }
    var temps: i32[>..<] = [];
    asn_mops.clear();
    var intrins: i32[>..<] = [];
    var no_returns: i32[>..<] = [];
    var ptr_cmps: i32[>..<] = [];
    var ops: AsnMop[>..<] = [];
    var bb = func_first_block(f);
    while bb >= 0 {
        temps.clear();
        var n: i64 = 0;
        var i = block_first(bb);
        while i >= 0 {
            let cur = i;
            i = inst_next(i);
            if asn_long_size == 32 && is_call(cur) && cb_is_inline_asm(cur) && cb_nargs(cur) > 5 { return false; }
            if inst_get_md(cur, MDK_NOSANITIZE) >= 0 { continue; }
            ops.clear();
            asn_interesting_operands(cur, ops);
            if ops.len > 0 {
                for o in ops {
                    if asn_cl_opt && asn_cl_opt_same_temp {
                        let p = asn_mop_ptr(o);
                        if o.mask >= 0 {
                            if asn_ptr_set_has(temps, p) { continue; }
                        } else {
                            if asn_ptr_set_has(temps, p) { continue; }
                            temps.push(p);
                        }
                    }
                    asn_mops.push(o);
                    n++;
                }
            } else if ((asn_cl_ptr_pairs || asn_cl_ptr_cmp) && asn_is_interesting_ptr_cmp(cur)) ||
                      ((asn_cl_ptr_pairs || asn_cl_ptr_sub) && asn_is_interesting_ptr_sub(cur)) {
                ptr_cmps.push(cur);
            } else if is_call(cur) && is_mem_intrinsic_id(call_iid(cur)) {
                intrins.push(cur);
                n++;
            } else {
                if is_callbase(cur) {
                    temps.clear();
                    if call_has_fn_attr(cur, AK_NoReturn) { no_returns.push(cur); }
                }
                if is_call(cur) { tsn_maybe_mark_nobuiltin(cur); }
            }
            if n >= asn_cl_max_ins_per_bb { break; }
        }
        bb = block_next(bb);
    }
    let total = asn_mops.len + intrins.len;
    let use_calls = asn_call_threshold >= 0 && total > asn_call_threshold;
    asn_num_instrumented = 0;
    var mops: AsnMop[>..<] = [];
    for o in asn_mops { mops.push(o); }
    for o in mops {
        if !asn_suppress_for_debug() { asn_instrument_mop(o, use_calls); }
        modified = true;
    }
    for mi in intrins {
        if !asn_suppress_for_debug() { asn_instrument_mem_intrinsic(mi); }
        modified = true;
    }
    let changed_stack = asn_fsp_run(f);
    for ci in no_returns {
        asn_irb_before(ci);
        let none: i32[0] = [];
        asn_rt_call(asn_no_return_cb, none[..]);
    }
    for pc in ptr_cmps {
        asn_instrument_ptr_cmp_or_sub(pc);
        modified = true;
    }
    if changed_stack || no_returns.len > 0 { modified = true; }
    return modified;
}

// ---------------------------------------------------------------------------------------------
// AddressSanitizerPass::run(M, MAM)
fn asan_run(m: i32, arg: i32) -> u32 {
    if tsn_check_if_already_instrumented(m, "nosanitize_address") { return PA_ALL; }
    asn_init_module(m, arg);
    stk_reset(m);
    var modified = false;
    var f = modules[m].first_func;
    while f >= 0 {
        let cur = f;
        f = globs[glob_of(f)].next;
        if func_is_decl(cur) { continue; }
        if gv_linkage(cur) == LK_AVAILABLE_EXTERNALLY { continue; }
        let nm = val_name(cur);
        if asn_cl_debug_func.len > 0 && nm == asn_cl_debug_func { continue; }
        if starts_with(nm, "__asan_") { continue; }
        if func_has_fn_attr(cur, AK_PresplitCoroutine) { continue; }
        tli_cur_fn = cur;
        tli_init(m);
        if asn_instrument_function(cur) { modified = true; }
    }
    if asn_instrument_module(m) { modified = true; }
    if !modified { return PA_ALL; }
    return PA_NONE;
}
