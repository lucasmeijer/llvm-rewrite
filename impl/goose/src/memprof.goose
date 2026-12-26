// memprof / memprof-module: port of llvm/lib/Transforms/Instrumentation/MemProfInstrumentation.cpp (MemProfilerPass
// and ModuleMemProfilerPass: MemProfiler::isInterestingMemoryAccess, instrumentMop, instrumentAddress,
// instrumentMaskedLoadOrStore, instrumentMemIntrinsic, memToShadow, initializeCallbacks,
// maybeInsertMemProfInitAtFunctionEntry, insertDynamicShadowAtFunctionEntry, instrumentFunction;
// ModuleMemProfiler::instrumentModule with createProfileFileNameVar, createMemprofHistogramFlagVar,
// createMemprofDefaultOptionsVar) and every -memprof-* cl::opt of that file.
// Not ported (fail loudly): masked loads / stores of scalable vectors (LLVM's cast<FixedVectorType> asserts).
import std;
import ir;
import irutil;
import calls;
import instinfo;
import flags;
import gen_iids;
import datalayout;
import triple;
import gen_triple;
import tli;
import sroa;
import ipo_globals;
import build_libcalls;
import simplifycfg;
import sancov;
import asan_common;
import code_extractor;
import instrprof;
import wpd;
import vt;
import ic;
import simplify_libcalls;

// ---------------------------------------------------------------------------------------------
// cl::opts and the shadow mapping

fn mpi_cl_prefix() -> const u8[:] { if flag_given("memprof-memory-access-callback-prefix") { flag_str("memprof-memory-access-callback-prefix") } else { "__memprof_" } }
fn mpi_cl_histogram() -> bool { flag_bool("memprof-histogram", false) }

var mpi_intptr: i32 = -1;
var mpi_scale: i64 = 3;
var mpi_mask: u64 = 0;
var mpi_dyn_shadow: i32 = -1;
var mpi_m: i32 = -1;
// MemProfMemoryAccessCallback[0/1], MemProfMemmove, MemProfMemcpy, MemProfMemset: (callee, function type)
var mpi_cb_f: i32[5];
var mpi_cb_t: i32[5];

// ShadowMapping()
fn mpi_shadow_mapping() {
    mpi_scale = flag_int("memprof-mapping-scale", 3);
    let gran: i64 = if mpi_cl_histogram() { 8 } else { flag_int("memprof-mapping-granularity", 64) };
    mpi_mask = ~((gran as! u64) - 1);
}

// The access found by isInterestingMemoryAccess
struct MpiAccess { addr: i32, is_write: bool, ty: i32, mask: i32 }

// getInstrProfSectionName(IPSK_cnts, OF, AddSegmentInfo = false)
fn mpi_cnts_section(fmt: i32) -> const u8[:] { if fmt == TOF_COFF { ".lprfc$M" } else { "__llvm_prf_cnts" } }

// MemProfiler::isInterestingMemoryAccess(I)
fn mpi_interesting(i: i32) -> MpiAccess {
    var a = MpiAccess { addr: -1, is_write: false, ty: -1, mask: -1 };
    if mpi_dyn_shadow == i { return a; }
    let o = iop(i);
    if o == OP_LOAD {
        if !flag_bool("memprof-instrument-reads", true) { return a; }
        a.is_write = false; a.ty = vals[i].ty; a.addr = op(i, 0);
    } else if o == OP_STORE {
        if !flag_bool("memprof-instrument-writes", true) { return a; }
        a.is_write = true; a.ty = vals[op(i, 0)].ty; a.addr = op(i, 1);
    } else if o == OP_ATOMICRMW {
        if !flag_bool("memprof-instrument-atomics", true) { return a; }
        a.is_write = true; a.ty = vals[op(i, 1)].ty; a.addr = op(i, 0);
    } else if o == OP_CMPXCHG {
        if !flag_bool("memprof-instrument-atomics", true) { return a; }
        a.is_write = true; a.ty = vals[op(i, 1)].ty; a.addr = op(i, 0);
    } else if o == OP_CALL {
        let f = called_function(i);
        if f >= 0 {
            let id = func_iid(f);
            if id == IID_masked_load || id == IID_masked_store {
                var off: i64 = 0;
                if id == IID_masked_store {
                    if !flag_bool("memprof-instrument-writes", true) { return a; }
                    off = 1;
                    a.ty = vals[cb_arg(i, 0)].ty;
                    a.is_write = true;
                } else {
                    if !flag_bool("memprof-instrument-reads", true) { return a; }
                    a.ty = vals[i].ty;
                    a.is_write = false;
                }
                a.mask = op(i, 1 + off);
                a.addr = op(i, 0 + off);
            }
        }
    }
    if a.addr < 0 { return a; }
    var none = MpiAccess { addr: -1, is_write: false, ty: -1, mask: -1 };
    if ptr_as(ty_scalar(vals[a.addr].ty)) != 0 { return none; }
    if ce_is_swift_error(a.addr) { return none; }
    let base = ic::strip_in_bounds_offsets(a.addr);
    if vals[base].kind == VK_GVAR {
        let sec = globs[glob_of(base)].section;
        if sec >= 0 && sbytes(sec).len > 0 {
            let fmt = triple_parse(tli_triple_str(mpi_m)).fmt;
            if ends_with(sbytes(sec), mpi_cnts_section(fmt)) { return none; }
        }
        if starts_with(val_name(base), "__llvm") || starts_with(val_name(base), "__prof") { return none; }
    }
    return a;
}

// IRBuilder<> IRB(I)
fn mpi_irb_before(i: i32) {
    irb_set_before(i);
    irb_set_prefix("");
    irb_prefixed = false;
}

fn mpi_call(k: i64, argsv: const i32[:]) -> i32 { san_call(mpi_cb_f[k], mpi_cb_t[k], argsv) }

// MemProfiler::memToShadow(Shadow, IRB)
fn mpi_mem_to_shadow(s0: i32) -> i32 {
    let mk = c_int_words(mpi_intptr, mpi_mask, 0);
    var s = irb_binop(OP_AND, s0, mk, "", false);
    let sc = c_int(mpi_intptr, mpi_scale);
    s = irb_binop(OP_LSHR, s, sc, "", false);
    return irb_binop(OP_ADD, s, mpi_dyn_shadow, "", false);
}

// MemProfiler::instrumentAddress(OrigIns, InsertBefore, Addr, IsWrite)
fn mpi_instrument_address(before: i32, addr: i32, is_write: bool) {
    mpi_irb_before(before);
    let along = irb_cast(OP_PTRTOINT, addr, mpi_intptr, "", false);
    if flag_bool("memprof-use-callbacks", false) {
        let av: i32[1] = [along];
        mpi_call(if is_write { 1 } else { 0 }, av[..]);
        return;
    }
    let hist = mpi_cl_histogram();
    let sty = if hist { T_I8 } else { T_I64 };
    let sptr = mpi_mem_to_shadow(along);
    let saddr = irb_cast(OP_INTTOPTR, sptr, ty_ptr(0), "", false);
    var sv = irb_load(sty, saddr, dl_align(sty, true), false, "", false);
    if hist {
        let maxc = c_int(T_I8, 255);
        let cmp = asn_icmp(36, sv, maxc, "");   // ICMP_ULT
        let inc = split_block_and_insert_if_then(cmp, before, false, -1);
        irb_set_before(inc);
    }
    let one = c_int(sty, 1);
    sv = irb_binop(OP_ADD, sv, one, "", false);
    irb_store(sv, saddr, dl_align(sty, true), false);
}

// MemProfiler::instrumentMaskedLoadOrStore(DL, Mask, I, Addr, AccessTy, IsWrite)
fn mpi_instrument_masked(mask: i32, i: i32, addr: i32, aty: i32, is_write: bool) {
    if types[aty].kind != TK_FVEC { fatal("opt: memprof: a masked load or store of a scalable vector is not supported (LLVM asserts)"); }
    let n = types[aty].cnt;
    let zero = c_int(mpi_intptr, 0);
    for idx in n {
        var before = i;
        if vals[mask].kind == VK_CVECTOR {
            let e = op(mask, idx);
            if vals[e].kind == VK_CINT && cint_is_zero(e) { continue; }
        } else {
            mpi_irb_before(i);
            let ci = c_int(T_I64, idx);
            let me = irb_extractelement(mask, ci, "");
            before = split_block_and_insert_if_then(me, i, false, -1);
        }
        mpi_irb_before(before);
        let ci2 = c_int(mpi_intptr, idx);
        let ix: i32[2] = [zero, ci2];
        let g = irb_gep(aty, addr, ix[..], 0, "", false);
        mpi_instrument_address(before, g, is_write);
    }
}

// MemProfiler::instrumentMop(I, DL, Access)
fn mpi_instrument_mop(i: i32, a: MpiAccess) {
    if !flag_bool("memprof-instrument-stack", false) {
        let u = get_underlying_object(a.addr, 10);
        if is_inst(u) && iop(u) == OP_ALLOCA { return; }
    }
    if a.mask >= 0 { mpi_instrument_masked(a.mask, i, a.addr, a.ty, a.is_write); }
    else { mpi_instrument_address(i, a.addr, a.is_write); }
}

// CreateIntCast(V, DestTy, isSigned = false)
fn mpi_int_cast(v: i32, t: i32) -> i32 {
    if vals[v].ty == t { return v; }
    let vb = ty_bits(vals[v].ty);
    let tb = ty_bits(t);
    let o = if vb > tb { OP_TRUNC } else if vb < tb { OP_ZEXT } else { OP_BITCAST };
    return irb_cast(o, v, t, "", false);
}

// MemProfiler::instrumentMemIntrinsic(MI)
fn mpi_instrument_mem_intrinsic(mi: i32) {
    mpi_irb_before(mi);
    let id = call_iid(mi);
    if id == IID_memcpy || id == IID_memcpy_inline || id == IID_memmove {
        let c2 = mpi_int_cast(op(mi, 2), mpi_intptr);
        let av: i32[3] = [op(mi, 0), op(mi, 1), c2];
        mpi_call(if id == IID_memmove { 2 } else { 3 }, av[..]);
    } else if id == IID_memset || id == IID_memset_inline {
        let c1 = mpi_int_cast(op(mi, 1), T_I32);
        let c2 = mpi_int_cast(op(mi, 2), mpi_intptr);
        let av: i32[3] = [op(mi, 0), c1, c2];
        mpi_call(4, av[..]);
    }
    inst_erase_from_parent(mi);
}

fn mpi_def(k: i64, name: const u8[:], ret: i32, ps: const i32[:]) {
    let f, fty = san_get_or_insert_fn(name, ret, ps, 0);
    mpi_cb_f[k] = f;
    mpi_cb_t[k] = fty;
}

// MemProfiler::initializeCallbacks(M)
fn mpi_initialize_callbacks() {
    let pre = mpi_cl_prefix();
    let hist: const u8[:] = if mpi_cl_histogram() { "hist_" } else { "" };
    let p1: i32[1] = [mpi_intptr];
    mpi_def(0, str(pre, hist, "load"), T_VOID, p1[..]);
    mpi_def(1, str(pre, hist, "store"), T_VOID, p1[..]);
    let pt = ty_ptr(0);
    let p3: i32[3] = [pt, pt, mpi_intptr];
    mpi_def(2, str(pre, "memmove"), pt, p3[..]);
    mpi_def(3, str(pre, "memcpy"), pt, p3[..]);
    let p3s: i32[3] = [pt, T_I32, mpi_intptr];
    mpi_def(4, str(pre, "memset"), pt, p3s[..]);
}

// Module::getOrInsertGlobal(Name, Ty)
fn mpi_get_or_insert_global(name: const u8[:], ty: i32) -> i32 {
    let v = symtab_lookup(modules[mpi_m].symtab, intern(name));
    if v >= 0 {
        if vals[v].kind != VK_GVAR { fatal(str("opt: memprof: ", name, " names a non-variable (not supported)")); }
        return v;
    }
    let gv = ig_new_gvar(mpi_m, ty, false, LK_EXTERNAL, -1, 0, dl_globals_as);
    module_append_global(gv);
    set_name(gv, name);
    return gv;
}

fn mpi_contains(s: const u8[:], sub: const u8[:]) -> bool {
    if sub.len > s.len { return false; }
    for k in s.len - sub.len + 1 { if s[k..k + sub.len] == sub { return true; } }
    return false;
}

// MemProfiler::instrumentFunction(F)
fn mpi_instrument_function(f: i32) -> bool {
    if gv_linkage(f) == LK_AVAILABLE_EXTERNALLY { return false; }
    if flag_str("memprof-debug-func") == val_name(f) { return false; }
    if starts_with(val_name(f), "__memprof_") { return false; }
    var modified = false;
    let none: i32[0] = [];
    // maybeInsertMemProfInitAtFunctionEntry
    if mpi_contains(val_name(f), " load]") {
        let initf, initty = san_declare_init_function("__memprof_init", none[..], false);
        let entry = func_entry(f);
        mpi_irb_before(block_first(entry));
        irb_head = true;
        san_call(initf, initty, none[..]);
        modified = true;
    }
    mpi_initialize_callbacks();
    var todo: i32[>..<] = [];
    var bb = func_entry(f);
    while bb >= 0 {
        var i = block_first(bb);
        while i >= 0 {
            if mpi_interesting(i).addr >= 0 || (is_call(i) && is_mem_intrinsic_id(call_iid(i))) { todo.push(i); }
            i = inst_next(i);
        }
        bb = block_next(bb);
    }
    if todo.len == 0 { return modified; }
    // insertDynamicShadowAtFunctionEntry
    mpi_irb_before(block_first(func_entry(f)));
    let g = mpi_get_or_insert_global("__memprof_shadow_memory_dynamic_address", mpi_intptr);
    if module_flag_int(mpi_m, "PIC Level") <= 0 { globs[glob_of(g)].dso_local = 1; }
    mpi_dyn_shadow = irb_load(mpi_intptr, g, dl_align(mpi_intptr, true), false, "", false);
    let dmin = flag_int("memprof-debug-min", -1);
    let dmax = flag_int("memprof-debug-max", -1);
    var n: i64 = 0;
    for i in todo {
        if dmin < 0 || dmax < 0 || (n >= dmin && n <= dmax) {
            let a = mpi_interesting(i);
            if a.addr >= 0 { mpi_instrument_mop(i, a); } else { mpi_instrument_mem_intrinsic(i); }
        }
        n++;
    }
    return true;
}

// MemProfilerPass::run(F, AM)
fn memprof_run(f: i32) -> u32 {
    mpi_m = globs[glob_of(f)].module;
    cur_module = mpi_m;
    mpi_shadow_mapping();
    mpi_intptr = ty_int(dl_ptr(0).bits);
    mpi_dyn_shadow = -1;
    irb_dl = -1;
    let r = mpi_instrument_function(f);
    irb_dl = -1;
    if r { return PA_NONE; }
    return PA_ALL;
}

// ---------------------------------------------------------------------------------------------
// ModuleMemProfilerPass

// M.getModuleFlag(Key) as an MDString (-1 if absent or not a string)
fn mpi_module_flag_str(m: i32, key: const u8[:]) -> i32 {
    for &nm in named_mds {
        if nm.module != m || sbytes(nm.name) != "llvm.module.flags" { continue; }
        for i in nm.nops {
            let e = md_ops[nm.ops + i];
            if e < 0 || mds[e].kind != MK_TUPLE || mds[e].nops < 3 { continue; }
            let kk = md_op(e, 1);
            if kk < 0 || mds[kk].kind != MK_STRING || sbytes(mds[kk].extra) != key { continue; }
            let v = md_op(e, 2);
            if v >= 0 && mds[v].kind == MK_STRING { return v; }
            return -1;
        }
    }
    return -1;
}

fn mpi_comdat_var(m: i32, gv: i32, comdat_ok: bool) {
    if comdat_ok {
        ig_set_linkage(gv, LK_EXTERNAL);
        globs[glob_of(gv)].comdat = wpd_get_or_insert_comdat(m, val_name(gv));
    }
}

// ModuleMemProfiler::instrumentModule(M)
fn memprof_module_run(m: i32) -> u32 {
    cur_module = m;
    irb_dl = -1;
    let vc: const u8[:] = if flag_bool("memprof-guard-against-version-mismatch", true) { "__memprof_version_mismatch_check_v1" } else { "" };
    let ctor = asn_create_ctor_and_init(m, "memprof.module_ctor", "__memprof_init", vc);
    let t = triple_parse(tli_triple_str(m));
    san_append_to_global_array(m, "llvm.global_ctors", ctor, if t.os == TOS_Emscripten { 50 } else { 1 }, -1);
    let comdat_ok = !(t.fmt == TOF_MachO || t.fmt == TOF_XCOFF || t.fmt == TOF_DXContainer);
    // createProfileFileNameVar
    let fnm = mpi_module_flag_str(m, "MemProfProfileFilename");
    if fnm >= 0 {
        let init = ipl_c_string(sbytes(mds[fnm].extra), true);
        let gv = san_new_gvar(m, vals[init].ty, true, LK_WEAK_ANY, init, "__memprof_profile_filename");
        mpi_comdat_var(m, gv, comdat_ok);
    }
    // createMemprofHistogramFlagVar
    let hv = c_int(T_I1, if mpi_cl_histogram() { 1 } else { 0 });
    let hg = san_new_gvar(m, T_I1, true, LK_WEAK_ANY, hv, "__memprof_histogram");
    mpi_comdat_var(m, hg, comdat_ok);
    let used: i32[1] = [hg];
    san_append_to_used_list(m, "llvm.compiler.used", used[..]);
    // createMemprofDefaultOptionsVar
    let opts = ipl_c_string(flag_str("memprof-runtime-default-options"), true);
    let og = san_new_gvar(m, vals[opts].ty, true, LK_WEAK_ANY, opts, "__memprof_default_options_str");
    mpi_comdat_var(m, og, comdat_ok);
    irb_dl = -1;
    return PA_NONE;
}
