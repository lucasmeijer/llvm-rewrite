// tsan / tsan-module: port of llvm/lib/Transforms/Instrumentation/ThreadSanitizer.cpp (ThreadSanitizerPass::run,
// ModuleThreadSanitizerPass::run with insertModuleCtor, ThreadSanitizer: initialize, sanitizeFunction,
// chooseInstructionsToInstrument, shouldInstrumentReadWriteFromAddress, addrPointsToConstantData, isVtableAccess,
// isTsanAtomic, InsertRuntimeIgnores, instrumentLoadOrStore, instrumentAtomic, instrumentMemIntrinsic,
// createOrdering, getMemoryAccessFuncIndex and all -tsan-* cl::opts) with the helpers it calls:
// llvm/lib/Transforms/Utils/EscapeEnumerator.cpp (EscapeEnumerator::Next, getDefaultPersonalityFn),
// llvm/lib/Transforms/Utils/Instrumentation.cpp (checkIfAlreadyInstrumented, InstrumentationIRBuilder),
// llvm/lib/Transforms/Utils/ModuleUtils.cpp (getOrCreateSanitizerCtorAndInitFunctions),
// llvm/lib/Transforms/Utils/Local.cpp (maybeMarkSanitizerLibraryCallNoBuiltin) and
// llvm/lib/Analysis/TypeBasedAliasAnalysis.cpp (MDNode::isTBAAVtableAccess).
// Not ported (fail loudly): the consume ordering (never produced by the parser), named sync scopes on atomics are
// treated like LLVM (only "singlethread" is special).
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
import analyses;
import ipoutil;
import ipo_globals;
import build_libcalls;
import sancov;
import sanmd;
import capture;
import gcov;
import inline_function;
import code_extractor;
import cfi;
import ic_calls;
import ic_combining;
import tbaa;
import pm;
import vt;
import simplify_libcalls;
import mem2reg;
import loop_unroll;

// ---------------------------------------------------------------------------------------------
// cl::opts

fn tsn_opt(name: const u8[:], dflt: bool) -> bool { flag_bool(name, dflt) }
fn tsn_cl_memory_accesses() -> bool { tsn_opt("tsan-instrument-memory-accesses", true) }
fn tsn_cl_func_entry_exit() -> bool { tsn_opt("tsan-instrument-func-entry-exit", true) }
fn tsn_cl_handle_cxx_exceptions() -> bool { tsn_opt("tsan-handle-cxx-exceptions", true) }
fn tsn_cl_atomics() -> bool { tsn_opt("tsan-instrument-atomics", true) }
fn tsn_cl_memintrinsics() -> bool { tsn_opt("tsan-instrument-memintrinsics", true) }
fn tsn_cl_distinguish_volatile() -> bool { tsn_opt("tsan-distinguish-volatile", false) }
fn tsn_cl_read_before_write() -> bool { tsn_opt("tsan-instrument-read-before-write", false) }
fn tsn_cl_compound_rbw() -> bool { tsn_opt("tsan-compound-read-before-write", false) }
fn tsn_cl_omit_non_captured() -> bool { tsn_opt("tsan-omit-by-pointer-capturing", true) }

// The option values, read once per sanitizeFunction
var tsn_o_volatile: bool = false;
var tsn_o_rbw: bool = false;
var tsn_o_compound: bool = false;
var tsn_o_omit: bool = true;

// ---------------------------------------------------------------------------------------------
// The runtime callbacks (FunctionCallee: the callee and the requested function type)

let TSN_FUNC_ENTRY = 0;
let TSN_FUNC_EXIT = 1;
let TSN_IGNORE_BEGIN = 2;
let TSN_IGNORE_END = 3;
let TSN_READ = 4;                 // + size index (5 sizes: 1, 2, 4, 8, 16 bytes)
let TSN_WRITE = 9;
let TSN_UREAD = 14;
let TSN_UWRITE = 19;
let TSN_VREAD = 24;
let TSN_VWRITE = 29;
let TSN_UVREAD = 34;
let TSN_UVWRITE = 39;
let TSN_CRW = 44;
let TSN_UCRW = 49;
let TSN_ALOAD = 54;
let TSN_ASTORE = 59;
let TSN_RMW = 64;                 // + op * 5 + size index, op = AtomicRMWInst::BinOp 0 (xchg) .. 6 (xor)
let TSN_CAS = 99;
let TSN_VPTR_UPDATE = 104;
let TSN_VPTR_LOAD = 105;
let TSN_THREAD_FENCE = 106;
let TSN_SIGNAL_FENCE = 107;
let TSN_MEMMOVE = 108;
let TSN_MEMCPY = 109;
let TSN_MEMSET = 110;
let TSN_NFNS = 111;

var tsn_fn: i32[>..<];
var tsn_fty: i32[>..<];
var tsn_intptr: i32 = -1;

// TLI.getAttrList(&Ctx, ArgNos, Signed = true, Ret, Attr) with Attr = { fn: nounwind }
fn tsn_attr_list(nparams: i64, argnos: const i64[:], ret: bool) -> i32 {
    let nu = aset_get([attr_enum(AK_NoUnwind)]);
    let ap = gcv_ext_param(true);
    let ar = if ret { gcv_ext_ret(true) } else { -1 };
    var sets: i32[>..<] = [];
    sets.push(nu);
    sets.push(if ar >= 0 { aset_get([attr_enum(ar)]) } else { 0 });
    for k in nparams {
        var s: i32 = 0;
        if ap >= 0 { for x in argnos { if x == k { s = aset_get([attr_enum(ap)]); } } }
        sets.push(s);
    }
    return alist_get(sets);
}

fn tsn_def(k: i64, name: const u8[:], ret: i32, ps: const i32[:], al: i32) {
    let f, fty = san_get_or_insert_fn(name, ret, ps, al);
    tsn_fn[k] = f;
    tsn_fty[k] = fty;
}
fn tsn_def_sized(k: i64, prefix: const u8[:], bytes: i64, al: i32) {
    let pt = ty_ptr(0);
    tsn_def(k, str(prefix, bytes), T_VOID, [pt], al);
}

// ThreadSanitizer::initialize(M, TLI)
fn tsn_initialize(m: i32) {
    tsn_fn.clear(); tsn_fty.clear();
    tsn_fn.resize(TSN_NFNS, -1);
    tsn_fty.resize(TSN_NFNS, -1);
    tsn_intptr = ty_int(dl_ptr(0).bits);
    let none: i32[0] = [];
    let noi: i64[0] = [];
    let attr = tsn_attr_list(0, noi[..], false);
    let pt = ty_ptr(0);
    let v = T_VOID;
    let ord = T_I32;
    tsn_def(TSN_FUNC_ENTRY, "__tsan_func_entry", v, [pt], attr);
    tsn_def(TSN_FUNC_EXIT, "__tsan_func_exit", v, none[..], attr);
    tsn_def(TSN_IGNORE_BEGIN, "__tsan_ignore_thread_begin", v, none[..], attr);
    tsn_def(TSN_IGNORE_END, "__tsan_ignore_thread_end", v, none[..], attr);
    let rmw_names: const u8[:][7] = ["_exchange", "_fetch_add", "_fetch_sub", "_fetch_and", "_fetch_nand", "_fetch_or", "_fetch_xor"];
    for i in 5 {
        let bytes: i64 = 1 << i;
        let bits = bytes * 8;
        tsn_def_sized(TSN_READ + i, "__tsan_read", bytes, attr);
        tsn_def_sized(TSN_WRITE + i, "__tsan_write", bytes, attr);
        tsn_def_sized(TSN_UREAD + i, "__tsan_unaligned_read", bytes, attr);
        tsn_def_sized(TSN_UWRITE + i, "__tsan_unaligned_write", bytes, attr);
        tsn_def_sized(TSN_VREAD + i, "__tsan_volatile_read", bytes, attr);
        tsn_def_sized(TSN_VWRITE + i, "__tsan_volatile_write", bytes, attr);
        tsn_def_sized(TSN_UVREAD + i, "__tsan_unaligned_volatile_read", bytes, attr);
        tsn_def_sized(TSN_UVWRITE + i, "__tsan_unaligned_volatile_write", bytes, attr);
        tsn_def_sized(TSN_CRW + i, "__tsan_read_write", bytes, attr);
        tsn_def_sized(TSN_UCRW + i, "__tsan_unaligned_read_write", bytes, attr);
        let ty = ty_int(bits);
        let small = bits <= 32;
        let a1: i64[1] = [1];
        let al_load = tsn_attr_list(2, a1[..], small);
        tsn_def(TSN_ALOAD + i, str("__tsan_atomic", bits, "_load"), ty, [pt, ord], al_load);
        let a12: i64[2] = [1, 2];
        let a2: i64[1] = [2];
        let a1234: i64[4] = [1, 2, 3, 4];
        let a34: i64[2] = [3, 4];
        let al_store = if small { tsn_attr_list(3, a12[..], false) } else { tsn_attr_list(3, a2[..], false) };
        tsn_def(TSN_ASTORE + i, str("__tsan_atomic", bits, "_store"), v, [pt, ty, ord], al_store);
        let al_rmw = if small { tsn_attr_list(3, a12[..], small) } else { tsn_attr_list(3, a2[..], small) };
        for o in 7 {
            tsn_def(TSN_RMW + o * 5 + i, str("__tsan_atomic", bits, rmw_names[o]), ty, [pt, ty, ord], al_rmw);
        }
        let al_cas = if small { tsn_attr_list(5, a1234[..], small) } else { tsn_attr_list(5, a34[..], small) };
        tsn_def(TSN_CAS + i, str("__tsan_atomic", bits, "_compare_exchange_val"), ty, [pt, ty, ty, ord, ord], al_cas);
    }
    tsn_def(TSN_VPTR_UPDATE, "__tsan_vptr_update", v, [pt, pt], attr);
    tsn_def(TSN_VPTR_LOAD, "__tsan_vptr_read", v, [pt], attr);
    let a0: i64[1] = [0];
    let al_fence = tsn_attr_list(1, a0[..], false);
    tsn_def(TSN_THREAD_FENCE, "__tsan_atomic_thread_fence", v, [ord], al_fence);
    tsn_def(TSN_SIGNAL_FENCE, "__tsan_atomic_signal_fence", v, [ord], al_fence);
    tsn_def(TSN_MEMMOVE, "__tsan_memmove", pt, [pt, pt, tsn_intptr], attr);
    tsn_def(TSN_MEMCPY, "__tsan_memcpy", pt, [pt, pt, tsn_intptr], attr);
    let a1m: i64[1] = [1];
    let al_memset = tsn_attr_list(3, a1m[..], false);
    tsn_def(TSN_MEMSET, "__tsan_memset", pt, [pt, T_I32, tsn_intptr], al_memset);
}

fn tsn_call(k: i64, argsv: const i32[:]) -> i32 { san_call(tsn_fn[k], tsn_fty[k], argsv) }

// ---------------------------------------------------------------------------------------------
// Access analysis

// MDNode::isTBAAVtableAccess: the id of the tag's access type (TBAAStructTypeNode::getId) is "vtable pointer"
fn tsn_tbaa_is_vtable_access(tag: i32) -> bool {
    if tag < 0 || !md_is_node(tag) { return false; }
    if mds[tag].nops < 2 { fatal("opt: tsan: a !tbaa tag with fewer than two operands is not supported"); }
    let at = md_op(tag, 1);
    if at < 0 || !md_is_node(at) { fatal("opt: tsan: a !tbaa tag without an access type node is not supported"); }
    let idk: i64 = if tb_is_new_format_type(at) { 2 } else { 0 };
    if mds[at].nops as i64 <= idk { fatal("opt: tsan: a malformed !tbaa access type node is not supported"); }
    let id = md_op(at, idk);
    return id >= 0 && mds[id].kind == MK_STRING && sbytes(mds[id].extra) == "vtable pointer";
}
// isVtableAccess(I)
fn tsn_is_vtable_access(i: i32) -> bool { tsn_tbaa_is_vtable_access(inst_get_md(i, MDK_TBAA)) }

// The object file format of the module's triple (Triple::getObjectFormat)
var tsn_fmt: i32 = 0;

// shouldInstrumentReadWriteFromAddress(M, Addr)
fn tsn_should_instrument_addr(addr: i32) -> bool {
    let peeled = ic::strip_in_bounds_offsets(addr);
    if vals[peeled].kind == VK_GVAR {
        let sec = globs[glob_of(peeled)].section;
        if sec >= 0 {
            // getInstrProfSectionName(IPSK_cnts, OF, /*AddSegmentInfo=*/false)
            let cnts = if tsn_fmt == TOF_COFF { ".lprfc$M" } else { "__llvm_prf_cnts" };
            if ends_with(sbytes(sec), cnts) { return false; }
        }
    }
    if ptr_as(vals[addr].ty) != 0 { return false; }
    return true;
}

// ThreadSanitizer::addrPointsToConstantData(Addr)
fn tsn_addr_points_to_constant_data(addr0: i32) -> bool {
    var addr = addr0;
    if is_inst_op(addr, OP_GEP) { addr = op(addr, 0); }
    if vals[addr].kind == VK_GVAR {
        return globs[glob_of(addr)].is_const != 0;
    } else if is_inst_op(addr, OP_LOAD) {
        return tsn_is_vtable_access(addr);
    }
    return false;
}

fn tsn_ldst_addr(i: i32) -> i32 { if iop(i) == OP_STORE { op(i, 1) } else { op(i, 0) } }
fn tsn_is_volatile(i: i32) -> bool { (insts[inst_of(i)].bits & 1) != 0 }

// AllLoadsAndStores: InstructionInfo { Inst, Flags } (kCompoundRW = 1)
var tsn_all: i32[>..<];
var tsn_all_flags: i32[>..<];
var tsn_local: i32[>..<];
var tsn_wt_key: i32[>..<];     // WriteTargets: address -> index in tsn_all
var tsn_wt_idx: i64[>..<];

fn tsn_wt_find(addr: i32) -> i64 {
    for k in tsn_wt_key.len { if tsn_wt_key[k] == addr { return tsn_wt_idx[k]; } }
    return -1;
}
fn tsn_wt_set(addr: i32, idx: i64) {
    for k in tsn_wt_key.len { if tsn_wt_key[k] == addr { tsn_wt_idx[k] = idx; return; } }
    tsn_wt_key.push(addr);
    tsn_wt_idx.push(idx);
}

// ThreadSanitizer::chooseInstructionsToInstrument(Local, All, DL)
fn tsn_choose_instructions() {
    tsn_wt_key.clear();
    tsn_wt_idx.clear();
    var k = tsn_local.len;
    while k > 0 {
        k--;
        let i = tsn_local[k];
        let is_write = iop(i) == OP_STORE;
        let addr = tsn_ldst_addr(i);
        if !tsn_should_instrument_addr(addr) { continue; }
        if !is_write {
            let we = tsn_wt_find(addr);
            if !tsn_o_rbw && we >= 0 {
                let any_volatile = tsn_o_volatile && (tsn_is_volatile(i) || tsn_is_volatile(tsn_all[we]));
                if !any_volatile {
                    tsn_all_flags[we] = tsn_all_flags[we] | 1;
                    continue;
                }
            }
            if tsn_addr_points_to_constant_data(addr) { continue; }
        }
        let ai = sbm_find_alloca_for_value(addr);
        if ai >= 0 && !ct_may_be_captured_bool(ai, true) && tsn_o_omit { continue; }
        tsn_all.push(i);
        tsn_all_flags.push(0);
        if is_write { tsn_wt_set(addr, tsn_all.len - 1); }
    }
    tsn_local.clear();
}

// isTsanAtomic(I): getAtomicSyncScopeID (only atomic instructions have one)
fn tsn_is_atomic(i: i32) -> bool {
    let o = iop(i);
    if o == OP_LOAD || o == OP_STORE {
        if insts[inst_of(i)].ord == 0 { return false; }
        let ss = insts[inst_of(i)].ss;
        return !(ss >= 0 && sbytes(ss) == "singlethread");
    }
    return o == OP_FENCE || o == OP_CMPXCHG || o == OP_ATOMICRMW;
}

// getMemoryAccessFuncIndex(OrigTy, Addr, DL)
fn tsn_access_index(t: i32) -> i64 {
    if dl_ty_scalable(t) { return -1; }
    let ts = dl_store_size(t) * 8;
    if ts != 8 && ts != 16 && ts != 32 && ts != 64 && ts != 128 { return -1; }
    var n = ts / 8;
    var r: i64 = 0;
    while n > 1 { n = n >> 1; r++; }
    return r;
}

// createOrdering(IRB, Ord)
fn tsn_ordering(o: u8) -> i32 {
    var v: i64 = 0;
    if o == 1 || o == 2 { v = 0; }
    else if o == 4 { v = 2; }
    else if o == 5 { v = 3; }
    else if o == 6 { v = 4; }
    else if o == 7 { v = 5; }
    else { fatal("opt: tsan: unexpected atomic ordering!"); }
    return c_int(T_I32, v);
}

// IRBuilder::CreateBitOrPointerCast(V, DestTy)
fn tsn_bit_or_pointer_cast(v: i32, t: i32) -> i32 {
    let st = vals[v].ty;
    if st == t { return v; }
    let ss = if ty_is_vector(st) { ty_elem(st) } else { st };
    let ds = if ty_is_vector(t) { ty_elem(t) } else { t };
    if ty_kind(ss) == TK_PTR && ty_kind(ds) == TK_INT { return irb_cast(OP_PTRTOINT, v, t, "", false); }
    if ty_kind(ss) == TK_INT && ty_kind(ds) == TK_PTR { return irb_cast(OP_INTTOPTR, v, t, "", false); }
    return irb_cast(OP_BITCAST, v, t, "", false);
}

// InstrumentationIRBuilder(I): IRBuilder(I) + ensureDebugInfo(*this, F)
fn tsn_irb_before(i: i32, f: i32) {
    irb_set_before(i);
    irb_set_prefix("");
    irb_prefixed = false;
    tsn_ensure_debug_info(f);
}
// InstrumentationIRBuilder::ensureDebugInfo(IRB, F)
fn tsn_ensure_debug_info(f: i32) {
    if irb_dl >= 0 { return; }
    let sp = func_subprogram(f);
    if sp >= 0 { irb_dl = di_location_get(0, 0, sp, -1, false); }
}

// ---------------------------------------------------------------------------------------------
// Instrumentation

// ThreadSanitizer::instrumentLoadOrStore(II, DL)
fn tsn_instrument_load_or_store(f: i32, i: i32, flags: i32) -> bool {
    tsn_irb_before(i, f);
    let is_write = iop(i) == OP_STORE;
    let addr = tsn_ldst_addr(i);
    let orig_ty = if is_write { vals[op(i, 0)].ty } else { vals[i].ty };
    if ce_is_swift_error(addr) { return false; }
    let idx = tsn_access_index(orig_ty);
    if idx < 0 { return false; }
    if is_write && tsn_is_vtable_access(i) {
        var sv = op(i, 0);
        if ty_is_vector(vals[sv].ty) { sv = irb_extractelement(sv, c_int(T_I32, 0), ""); }
        if ty_kind(vals[sv].ty) == TK_INT { sv = irb_cast(OP_INTTOPTR, sv, ty_ptr(0), "", false); }
        tsn_call(TSN_VPTR_UPDATE, [addr, sv]);
        return true;
    }
    if !is_write && tsn_is_vtable_access(i) {
        tsn_call(TSN_VPTR_LOAD, [addr]);
        return true;
    }
    let a = insts[inst_of(i)].align;
    let alignment: i64 = if a == 0 { 1 } else { 1 << (a - 1) as i64 };
    let is_compound = tsn_o_compound && (flags & 1) != 0;
    let is_volatile = tsn_o_volatile && tsn_is_volatile(i);
    let bytes = dl_store_size(orig_ty);
    var k: i64 = 0;
    if alignment >= 8 || alignment % bytes == 0 {
        if is_compound { k = TSN_CRW; }
        else if is_volatile { k = if is_write { TSN_VWRITE } else { TSN_VREAD }; }
        else { k = if is_write { TSN_WRITE } else { TSN_READ }; }
    } else {
        if is_compound { k = TSN_UCRW; }
        else if is_volatile { k = if is_write { TSN_UVWRITE } else { TSN_UVREAD }; }
        else { k = if is_write { TSN_UWRITE } else { TSN_UREAD }; }
    }
    tsn_call(k + idx, [addr]);
    return true;
}

// CreateIntCast(V, DestTy, isSigned = false)
fn tsn_int_cast(v: i32, t: i32) -> i32 {
    let vb = ty_bits(vals[v].ty);
    let tb = ty_bits(t);
    if vals[v].ty == t { return v; }
    let o = if vb > tb { OP_TRUNC } else if vb < tb { OP_ZEXT } else { OP_BITCAST };
    return irb_cast(o, v, t, "", false);
}

// ThreadSanitizer::instrumentMemIntrinsic(I)
fn tsn_instrument_mem_intrinsic(f: i32, i: i32) -> bool {
    tsn_irb_before(i, f);
    let id = call_iid(i);
    if id == IID_memset || id == IID_memset_inline {
        let c1 = tsn_int_cast(cb_arg(i, 1), T_I32);
        let c2 = tsn_int_cast(cb_arg(i, 2), tsn_intptr);
        tsn_call(TSN_MEMSET, [cb_arg(i, 0), c1, c2]);
        inst_erase_from_parent(i);
    } else if id == IID_memcpy || id == IID_memcpy_inline || id == IID_memmove {
        let k = if id == IID_memmove { TSN_MEMMOVE } else { TSN_MEMCPY };
        let c2 = tsn_int_cast(cb_arg(i, 2), tsn_intptr);
        tsn_call(k, [cb_arg(i, 0), cb_arg(i, 1), c2]);
        inst_erase_from_parent(i);
    }
    return false;
}

// ThreadSanitizer::instrumentAtomic(I, DL)
fn tsn_instrument_atomic(f: i32, i: i32) -> bool {
    tsn_irb_before(i, f);
    let o = iop(i);
    let x = insts[inst_of(i)];
    if o == OP_LOAD {
        let addr = op(i, 0);
        let orig = vals[i].ty;
        let idx = tsn_access_index(orig);
        if idx < 0 { return false; }
        let c = tsn_call(TSN_ALOAD + idx, [addr, tsn_ordering(x.ord)]);
        let cast = tsn_bit_or_pointer_cast(c, orig);
        rauw(i, cast);
        inst_erase_from_parent(i);
    } else if o == OP_STORE {
        let addr = op(i, 1);
        let idx = tsn_access_index(vals[op(i, 0)].ty);
        if idx < 0 { return false; }
        let ty = ty_int((1 << idx) * 8);
        let v = tsn_bit_or_pointer_cast(op(i, 0), ty);
        tsn_call(TSN_ASTORE + idx, [addr, v, tsn_ordering(x.ord)]);
        inst_erase_from_parent(i);
    } else if o == OP_ATOMICRMW {
        let addr = op(i, 0);
        let val = op(i, 1);
        let idx = tsn_access_index(vals[val].ty);
        if idx < 0 { return false; }
        let rop = x.pred as i64;
        if rop > 6 { return false; }
        let ty = ty_int((1 << idx) * 8);
        let v = tsn_bit_or_pointer_cast(val, ty);
        let c = tsn_call(TSN_RMW + rop * 5 + idx, [addr, v, tsn_ordering(x.ord)]);
        let r = tsn_bit_or_pointer_cast(c, vals[val].ty);
        rauw(i, r);
        inst_erase_from_parent(i);
    } else if o == OP_CMPXCHG {
        let addr = op(i, 0);
        let orig = vals[op(i, 2)].ty;
        let idx = tsn_access_index(orig);
        if idx < 0 { return false; }
        let ty = ty_int((1 << idx) * 8);
        let cmp = tsn_bit_or_pointer_cast(op(i, 1), ty);
        let nv = tsn_bit_or_pointer_cast(op(i, 2), ty);
        let c = tsn_call(TSN_CAS + idx, [addr, cmp, nv, tsn_ordering(x.ord), tsn_ordering(x.ord2)]);
        let ic_ = create_inst(OP_ICMP, T_I1, [c, cmp]);
        insts[inst_of(ic_)].pred = 32;   // ICMP_EQ
        let success = irb_insert(ic_, "", false);
        var old = c;
        if ty != orig { old = irb_cast(OP_INTTOPTR, c, orig, "", false); }
        var res = irb_insertvalue(c_poison(vals[i].ty), old, [0], "");
        res = irb_insertvalue(res, success, [1], "");
        rauw(i, res);
        inst_erase_from_parent(i);
    } else if o == OP_FENCE {
        let single = x.ss >= 0 && sbytes(x.ss) == "singlethread";
        tsn_call(if single { TSN_SIGNAL_FENCE } else { TSN_THREAD_FENCE }, [tsn_ordering(x.ord)]);
        inst_erase_from_parent(i);
    }
    return true;
}

// ---------------------------------------------------------------------------------------------
// EscapeEnumerator(F, CleanupBBName, HandleExceptions)

// The first phase of Next(): every block ending in a return or resume, the musttail call before it if any
fn tsn_escape_returns(f: i32, out: i32[>..<]&) {
    var bb = func_first_block(f);
    while bb >= 0 {
        let t = block_terminator(bb);
        if t >= 0 && (iop(t) == OP_RET || iop(t) == OP_RESUME) {
            let mt = block_terminating_musttail(bb);
            out.push(if mt >= 0 { mt } else { t });
        }
        bb = block_next(bb);
    }
}

// The last call of Next() with HandleExceptions: the cleanup block's resume, or -1
fn tsn_escape_cleanup(f: i32, name: const u8[:]) -> i32 {
    if func_has_fn_attr(f, AK_NoUnwind) { return -1; }
    var cs: i32[>..<] = [];
    var bb = func_first_block(f);
    while bb >= 0 {
        var i = block_first(bb);
        while i >= 0 {
            if iop(i) == OP_CALL && !call_has_fn_attr(i, AK_NoUnwind) && !ic::call_is_musttail(i) { cs.push(i); }
            i = inst_next(i);
        }
        bb = block_next(bb);
    }
    if cs.len == 0 { return -1; }
    let cb = create_block_after(f, -1, name);
    let at = ints.len as i32;
    ints.push(ty_ptr(0)); ints.push(T_I32);
    let exn_ty = ty_struct_run(at, 2, false);
    if globs[glob_of(f)].has_personality == 0 {
        // getDefaultPersonalityFn: getDefaultEHPersonality is GNU_CXX on PS5, GNU_C elsewhere
        let t = triple_parse(tli_triple_str(globs[glob_of(f)].module));
        let pname = if t.os == TOS_PS5 { "__gxx_personality_v0" } else { "__gcc_personality_v0" };
        let pf, pty = san_get_or_insert_fn_va(pname, T_I32);
        if_set_personality(f, pf);
    }
    let ep = ic::classify_eh_personality(f);
    if ep == ic::EHP_MSVC_X86SEH || ep == ic::EHP_MSVC_TABLESEH || ep == ic::EHP_MSVC_CXX || ep == ic::EHP_CORECLR || ep >= ic::EHP_WASM_CXX {
        write_stderr("LLVM ERROR: Scoped EH not supported\n");
        exit(1);
    }
    let lp = new_inst(OP_LANDINGPAD, exn_ty, 0);
    insts[inst_of(lp)].bits = 1;
    block_append_inst(cb, lp);
    set_name(lp, "cleanup.lpad");
    let ri = create_inst(OP_RESUME, T_VOID, [lp]);
    block_append_inst(cb, ri);
    var k = cs.len;
    while k > 0 { k--; change_to_invoke_and_split(cs[k], cb); }
    return ri;
}

// while (IRBuilder<> *AtExit = EE.Next()) { InstrumentationIRBuilder::ensureDebugInfo(*AtExit, F); AtExit->CreateCall(Fn, {}); }
fn tsn_call_at_exits(f: i32, name: const u8[:], k: i64) {
    let none: i32[0] = [];
    var pts: i32[>..<] = [];
    tsn_escape_returns(f, pts);
    for p in pts {
        tsn_irb_before(p, f);
        tsn_call(k, none[..]);
    }
    if !tsn_cl_handle_cxx_exceptions() { return; }
    let ri = tsn_escape_cleanup(f, name);
    if ri < 0 { return; }
    tsn_irb_before(ri, f);
    tsn_call(k, none[..]);
}

// InstrumentationIRBuilder IRB(&F.getEntryBlock(), F.getEntryBlock().getFirstNonPHIIt())
fn tsn_irb_entry(f: i32) {
    let entry = func_entry(f);
    irb_dl = -1;
    irb_set_at(entry, first_non_phi(entry), true);
    irb_set_prefix("");
    irb_prefixed = false;
    tsn_ensure_debug_info(f);
}

// ThreadSanitizer::InsertRuntimeIgnores(F)
fn tsn_insert_runtime_ignores(f: i32) {
    let none: i32[0] = [];
    tsn_irb_entry(f);
    tsn_call(TSN_IGNORE_BEGIN, none[..]);
    tsn_call_at_exits(f, "tsan_ignore_cleanup", TSN_IGNORE_END);
}

// maybeMarkSanitizerLibraryCallNoBuiltin(CI, TLI)
fn tsn_maybe_mark_nobuiltin(ci: i32) {
    let fc = called_function(ci);
    if fc < 0 || gv_has_local_linkage(fc) || vals[fc].name < 0 { return; }
    // sanitizeFunctionName: no NUL bytes, the \1 mangling escape dropped
    var nm = val_name(fc);
    for b in nm { if b == 0 { return; } }
    if nm.len > 0 && nm[0] == 1 { nm = nm[1..]; }
    let lf = tli_lookup_name(nm);
    if lf < 0 || !tli_has_optimized_codegen(lf) { return; }
    if fn_memory_effects(fc) == 0 { return; }
    cb_add_fn_attr_enum(ci, AK_NoBuiltin);
}

// ThreadSanitizer::sanitizeFunction(F, TLI)
fn tsn_sanitize_function(f: i32) -> bool {
    if val_name(f) == "tsan.module_ctor" { return false; }
    if func_has_fn_attr(f, AK_Naked) { return false; }
    if func_has_fn_attr(f, AK_DisableSanitizerInstrumentation) { return false; }
    let m = globs[glob_of(f)].module;
    tsn_fmt = triple_parse(tli_triple_str(m)).fmt;
    tsn_o_volatile = tsn_cl_distinguish_volatile();
    tsn_o_rbw = tsn_cl_read_before_write();
    tsn_o_compound = tsn_cl_compound_rbw();
    tsn_o_omit = tsn_cl_omit_non_captured();
    tsn_initialize(m);
    tsn_all.clear(); tsn_all_flags.clear(); tsn_local.clear();
    var atomics: i32[>..<] = [];
    var memintrins: i32[>..<] = [];
    var res = false;
    var has_calls = false;
    let sanitize = func_has_fn_attr(f, AK_SanitizeThread);
    var bb = func_first_block(f);
    while bb >= 0 {
        var i = block_first(bb);
        while i >= 0 {
            let o = iop(i);
            if inst_get_md(i, MDK_NOSANITIZE) >= 0 {
                // skip instructions inserted by another instrumentation
            } else if tsn_is_atomic(i) {
                atomics.push(i);
            } else if o == OP_LOAD || o == OP_STORE {
                tsn_local.push(i);
            } else if o == OP_CALL || o == OP_INVOKE {
                if o == OP_CALL {
                    tsn_maybe_mark_nobuiltin(i);
                    if is_mem_intrinsic_id(call_iid(i)) { memintrins.push(i); }
                }
                has_calls = true;
                tsn_choose_instructions();
            }
            i = inst_next(i);
        }
        tsn_choose_instructions();
        bb = block_next(bb);
    }
    if tsn_cl_memory_accesses() && sanitize {
        for k in tsn_all.len { if tsn_instrument_load_or_store(f, tsn_all[k], tsn_all_flags[k]) { res = true; } }
    }
    if tsn_cl_atomics() {
        for i in atomics { if tsn_instrument_atomic(f, i) { res = true; } }
    }
    if tsn_cl_memintrinsics() && sanitize {
        for i in memintrins { if tsn_instrument_mem_intrinsic(f, i) { res = true; } }
    }
    if aset_find_str(alist_fn(func_attrs(f)), "sanitize_thread_no_checking_at_run_time") >= 0 {
        if has_calls { tsn_insert_runtime_ignores(f); }
    }
    if (res || has_calls) && tsn_cl_func_entry_exit() {
        tsn_irb_entry(f);
        let pt = ty_ptr(dl_prog_as);
        let zero = c_int(T_I32, 0);
        let ra = irb_intrinsic_call(IID_returnaddress, [pt], [zero], []);
        tsn_call(TSN_FUNC_ENTRY, [ra]);
        tsn_call_at_exits(f, "tsan_cleanup", TSN_FUNC_EXIT);
        res = true;
    }
    irb_dl = -1;
    return res;
}

// ThreadSanitizerPass::run(F, FAM)
fn tsan_run(f: i32) -> u32 {
    // the ThreadSanitizer constructor
    if tsn_cl_read_before_write() && tsn_cl_compound_rbw() {
        write_stderr("warning: Option -tsan-compound-read-before-write has no effect when -tsan-instrument-read-before-write is set.\n");
    }
    tli_cur_fn = f;
    tli_init(globs[glob_of(f)].module);
    if tsn_sanitize_function(f) { return PA_NONE; }
    return PA_ALL;
}

// checkIfAlreadyInstrumented(M, Flag)
fn tsn_check_if_already_instrumented(m: i32, flag: const u8[:]) -> bool {
    if !lto_module_flag_present(m, flag) {
        tsn_add_module_flag(m, 4, flag, 1);   // Module::ModFlagBehavior::Override
        return false;
    }
    if flag_bool("ignore-redundant-instrumentation", false) { return true; }
    write_stderr(str("warning: Redundant instrumentation detected, with module flag: ", flag, "\n"));
    return true;
}
// Module::addModuleFlag(Behavior, Key, uint32 Val)
fn tsn_add_module_flag(m: i32, behavior: i64, key: const u8[:], v: i64) {
    var nm: i64 = -1;
    for x, k in named_mds { if x.module == m && sbytes(x.name) == "llvm.module.flags" { nm = k; } }
    if nm < 0 {
        named_mds.push(NamedMd { name: intern("llvm.module.flags"), ops: md_ops.len as i32, nops: 0, module: m });
        nm = named_mds.len - 1;
    }
    au_add_module_flag(nm, behavior, key, c_int(T_I32, v));
}

// getOrCreateSanitizerCtorAndInitFunctions(M, CtorName, InitName, {}, {}, callback appendToGlobalCtors(M, Ctor, 0))
fn tsn_get_or_create_ctor(m: i32, ctor_name: const u8[:], init_name: const u8[:]) {
    let none: i32[0] = [];
    let ex = symtab_lookup(modules[m].symtab, intern(ctor_name));
    if ex >= 0 && vals[ex].kind == VK_FUNC {
        // Ctor->arg_empty() || Ctor->getReturnType() is void: the existing constructor is used
        let fty = globs[glob_of(ex)].vty;
        if ty_fn_nparams(fty) == 0 || ty_fn_ret(fty) == T_VOID {
            san_declare_init_function(init_name, none[..], false);
            return;
        }
    }
    let ctor = san_create_ctor_and_init(m, ctor_name, init_name, none[..], none[..], false);
    san_append_to_global_array(m, "llvm.global_ctors", ctor, 0, -1);
}

// ModuleThreadSanitizerPass::run(M, MAM)
fn tsan_module_run(m: i32) -> u32 {
    if tsn_check_if_already_instrumented(m, "nosanitize_thread") { return PA_ALL; }
    tsn_get_or_create_ctor(m, "tsan.module_ctor", "__tsan_init");
    return PA_NONE;
}
