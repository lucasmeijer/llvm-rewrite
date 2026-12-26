// msan: port of llvm/lib/Transforms/Instrumentation/MemorySanitizer.cpp, the module-facing half: the -msan-*
// cl::opts, MemorySanitizerOptions (with parseMSanPassOptions of llvm/lib/Passes/PassBuilder.cpp in
// extra_passes.goose), MemorySanitizerPass::run, MemorySanitizer::initializeModule (the memory map parameters),
// initializeCallbacks / createUserspaceApi / createKernelApi, getKmsanShadowOriginAccessFn, insertModuleCtor and
// sanitizeFunction. The MemorySanitizerVisitor is msan_core.goose (shadow and origin bookkeeping, checks, stores),
// msan_visit.goose (the instruction visitors, the AMD64 vararg helper, runOnFunction), msan_intr.goose (the
// intrinsic handlers) and msan_switch.goose (GENERATED: the two intrinsic switches).
// Only x86-64 (Linux, FreeBSD, NetBSD) or a custom memory map with an x86-64 target is supported: the other
// targets' vararg helpers, the SystemZ KMSAN metadata calls and the ARM SIMD intrinsic handlers fail loudly.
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
import cfold;
import sroa;
import ipoutil;
import ipo_globals;
import build_libcalls;
import sancov;
import tsan;
import nsan;
import gcov;
import wpd;
import asan_common;
import asan;
import cfgutil;
import msan_core;
import msan_visit;
import msan_intr;
import msan_switch;

fn msn_fail(what: const u8[:]) { fatal(str("opt: msan: ", what, " is not supported by the Goose opt")); }

// ---------------------------------------------------------------------------------------------
// Options

let MSN_ORIGIN_SIZE: i64 = 4;            // kOriginSize
let MSN_MIN_ORIGIN_ALIGN: i64 = 4;       // kMinOriginAlignment
let MSN_SHADOW_TLS_ALIGN: i64 = 8;       // kShadowTLSAlignment
let MSN_PARAM_TLS_SIZE: i64 = 800;       // kParamTLSSize
let MSN_RETVAL_TLS_SIZE: i64 = 800;      // kRetvalTLSSize
let MSN_NUM_ACCESS_SIZES: i64 = 4;       // kNumberOfAccessSizes

// MemorySanitizerOptions
var msn_kernel: bool = false;
var msn_track: i64 = 0;
var msn_recover: bool = false;
var msn_eager: bool = false;

// cl::opts, read once per pass run
var msn_cl_poison_stack: bool = true;
var msn_cl_poison_stack_with_call: bool = false;
var msn_cl_poison_stack_pattern: i64 = 0xff;
var msn_cl_print_stack_names: bool = true;
var msn_cl_poison_undef: bool = true;
var msn_cl_poison_undef_vectors: bool = false;
var msn_cl_precise_disjoint_or: bool = false;
var msn_cl_handle_icmp: bool = true;
var msn_cl_handle_icmp_exact: bool = true;
var msn_cl_switch_precision: i64 = 99;
var msn_cl_handle_lifetime: bool = true;
var msn_cl_handle_asm_conservative: bool = true;
var msn_cl_check_access_address: bool = true;
var msn_cl_dump_strict: bool = false;
var msn_cl_dump_heuristic: bool = false;
var msn_cl_call_threshold: i64 = 3500;
var msn_cl_disable_checks: bool = false;
var msn_cl_check_constant_shadow: bool = true;
var msn_cl_with_comdat: bool = false;
var msn_cl_disambiguate: i64 = 3;

// MemorySanitizerPass(MemorySanitizerOptions(TO, R, K, EagerChecks)): arg bit 0 recover, bit 1 kernel,
// bit 2 eager-checks, arg >> 3 = track-origins
fn msn_read_options(arg: i32) {
    let a = arg as i64;
    let r = (a & 1) != 0;
    let k = (a & 2) != 0;
    let e = (a & 4) != 0;
    let to = a >> 3;
    msn_kernel = if flag_given("msan-kernel") { flag_bool("msan-kernel", false) } else { k };
    msn_track = if flag_given("msan-track-origins") { flag_int("msan-track-origins", 0) } else if msn_kernel { 2 } else { to };
    msn_recover = if flag_given("msan-keep-going") { flag_bool("msan-keep-going", false) } else { msn_kernel || r };
    msn_eager = if flag_given("msan-eager-checks") { flag_bool("msan-eager-checks", false) } else { e };

    msn_cl_poison_stack = flag_bool("msan-poison-stack", true);
    msn_cl_poison_stack_with_call = flag_bool("msan-poison-stack-with-call", false);
    msn_cl_poison_stack_pattern = flag_int("msan-poison-stack-pattern", 0xff);
    msn_cl_print_stack_names = flag_bool("msan-print-stack-names", true);
    msn_cl_poison_undef = flag_bool("msan-poison-undef", true);
    msn_cl_poison_undef_vectors = flag_bool("msan-poison-undef-vectors", false);
    msn_cl_precise_disjoint_or = flag_bool("msan-precise-disjoint-or", false);
    msn_cl_handle_icmp = flag_bool("msan-handle-icmp", true);
    msn_cl_handle_icmp_exact = flag_bool("msan-handle-icmp-exact", true);
    msn_cl_switch_precision = flag_int("msan-switch-precision", 99);
    msn_cl_handle_lifetime = flag_bool("msan-handle-lifetime-intrinsics", true);
    msn_cl_handle_asm_conservative = flag_bool("msan-handle-asm-conservative", true);
    msn_cl_check_access_address = flag_bool("msan-check-access-address", true);
    msn_cl_dump_strict = flag_bool("msan-dump-strict-instructions", false);
    msn_cl_dump_heuristic = flag_bool("msan-dump-heuristic-instructions", false);
    if msn_cl_dump_strict || msn_cl_dump_heuristic { msn_fail("-msan-dump-strict-instructions / -msan-dump-heuristic-instructions (stderr dumps)"); }
    msn_cl_call_threshold = flag_int("msan-instrumentation-with-call-threshold", 3500);
    msn_cl_disable_checks = flag_bool("msan-disable-checks", false);
    msn_cl_check_constant_shadow = flag_bool("msan-check-constant-shadow", true);
    msn_cl_with_comdat = flag_bool("msan-with-comdat", false);
    msn_cl_disambiguate = flag_int("msan-disambiguate-warning-threshold", 3);
}

// ---------------------------------------------------------------------------------------------
// MemorySanitizer::initializeModule: the memory map and the module-wide types

var msn_m: i32 = -1;
var msn_tt: Triple;
var msn_and_mask: u64 = 0;
var msn_xor_mask: u64 = 0;
var msn_shadow_base: u64 = 0;
var msn_origin_base: u64 = 0;
var msn_intptr: i32 = -1;
var msn_ptr_ty: i32 = -1;
var msn_cold_weights: i32 = -1;
var msn_origin_weights: i32 = -1;

fn msn_set_map(a: u64, x: u64, s: u64, o: u64) {
    msn_and_mask = a; msn_xor_mask = x; msn_shadow_base = s; msn_origin_base = o;
}

fn msn_initialize_module(m: i32) {
    msn_m = m;
    msn_tt = triple_parse(tli_triple_str(m));
    let arch = msn_tt.arch;
    if flag_given("msan-shadow-base") || flag_given("msan-origin-base") {
        msn_set_map(flag_u64("msan-and-mask", 0), flag_u64("msan-xor-mask", 0), flag_u64("msan-shadow-base", 0),
                    flag_u64("msan-origin-base", 0));
    } else if msn_tt.os == TOS_FreeBSD {
        if arch == TA_aarch64 { msn_set_map(0x1800000000000, 0x0400000000000, 0x0200000000000, 0x0700000000000); }
        else if arch == TA_x86_64 { msn_set_map(0xc00000000000, 0x200000000000, 0x100000000000, 0x380000000000); }
        else if arch == TA_x86 { msn_set_map(0x000180000000, 0x000040000000, 0x000020000000, 0x000700000000); }
        else { fatal("LLVM ERROR: unsupported architecture"); }
    } else if msn_tt.os == TOS_NetBSD {
        if arch == TA_x86_64 { msn_set_map(0, 0x500000000000, 0, 0x100000000000); }
        else { fatal("LLVM ERROR: unsupported architecture"); }
    } else if msn_tt.os == TOS_Linux {
        if arch == TA_x86_64 { msn_set_map(0, 0x500000000000, 0, 0x100000000000); }
        else if arch == TA_x86 { msn_set_map(0x000080000000, 0, 0, 0x000040000000); }
        else if arch == TA_mips64 || arch == TA_mips64el { msn_set_map(0, 0x008000000000, 0, 0x002000000000); }
        else if arch == TA_ppc64 || arch == TA_ppc64le { msn_set_map(0xE00000000000, 0x100000000000, 0x080000000000, 0x1C0000000000); }
        else if arch == TA_systemz { msn_set_map(0xC00000000000, 0, 0x080000000000, 0x1C0000000000); }
        else if arch == TA_aarch64 || arch == TA_aarch64_be { msn_set_map(0, 0x0B00000000000, 0, 0x0200000000000); }
        else if arch == TA_loongarch64 { msn_set_map(0, 0x500000000000, 0, 0x100000000000); }
        else if arch == TA_hexagon { msn_set_map(0, 0x20000000, 0, 0x50000000); }
        else { fatal("LLVM ERROR: unsupported architecture"); }
    } else {
        fatal("LLVM ERROR: unsupported operating system");
    }
    if arch != TA_x86_64 { msn_fail(str("instrumentation for the target '", tli_triple_str(m), "' (only x86-64 is ported)")); }
    msn_intptr = ty_int(dl_ptr(0).bits);
    msn_ptr_ty = ty_ptr(0);
    msn_cold_weights = asn_unlikely_bw();
    msn_origin_weights = msn_cold_weights;
    if !msn_kernel {
        if msn_track != 0 { msn_get_or_insert_const_i32(m, "__msan_track_origins", msn_track); }
        if msn_recover { msn_get_or_insert_const_i32(m, "__msan_keep_going", 1); }
    }
}

// M.getOrInsertGlobal(Name, i32, [] { new GlobalVariable(M, i32, true, WeakODR, i32 V, Name) })
fn msn_get_or_insert_const_i32(m: i32, name: const u8[:], v: i64) {
    let ex = symtab_lookup(modules[m].symtab, intern(name));
    if ex >= 0 {
        if vals[ex].kind != VK_GVAR { msn_fail(str("a module with a non-variable named ", name)); }
        return;
    }
    san_new_gvar(m, T_I32, true, LK_WEAK_ODR, c_int(T_I32, v), name);
}

// ---------------------------------------------------------------------------------------------
// The runtime: FunctionCallees (callee, requested type) and the TLS globals

var msn_warning_fn: AsnCallee;
var msn_maybe_warning_fn: AsnCallee[>..<];       // [kNumberOfAccessSizes]
var msn_maybe_warning_var_size_fn: AsnCallee;
var msn_maybe_store_origin_fn: AsnCallee[>..<];  // [kNumberOfAccessSizes]
var msn_set_alloca_origin_descr_fn: AsnCallee;
var msn_set_alloca_origin_no_descr_fn: AsnCallee;
var msn_poison_stack_fn: AsnCallee;
var msn_chain_origin_fn: AsnCallee;
var msn_set_origin_fn: AsnCallee;
var msn_memmove_fn: AsnCallee;
var msn_memcpy_fn: AsnCallee;
var msn_memset_fn: AsnCallee;
var msn_asm_store_fn: AsnCallee;
var msn_get_context_state_fn: AsnCallee;
var msn_poison_alloca_fn: AsnCallee;
var msn_unpoison_alloca_fn: AsnCallee;
var msn_md_load_fn: AsnCallee[>..<];             // MsanMetadataPtrForLoad_1_8
var msn_md_store_fn: AsnCallee[>..<];            // MsanMetadataPtrForStore_1_8
var msn_md_load_n_fn: AsnCallee;
var msn_md_store_n_fn: AsnCallee;
var msn_context_state_ty: i32 = -1;
var msn_metadata_ty: i32 = -1;

var msn_param_tls: i32 = -1;
var msn_param_origin_tls: i32 = -1;
var msn_retval_tls: i32 = -1;
var msn_retval_origin_tls: i32 = -1;
var msn_va_arg_tls: i32 = -1;
var msn_va_arg_origin_tls: i32 = -1;
var msn_va_arg_overflow_size_tls: i32 = -1;

fn msn_callee(name: const u8[:], ret: i32, ps: const i32[:], al: i32) -> AsnCallee { asn_insert_fn(name, ret, ps, al) }

// TLI.getAttrList(C, ArgNos, Signed, Ret)
fn msn_attrs(nparams: i64, argnos: const i64[:], signed: bool, ret: bool) -> i32 { gcv_attr_list(nparams, argnos, signed, ret) }

// MemorySanitizer::createKernelApi
fn msn_create_kernel_api() {
    let pt = msn_ptr_ty;
    let ip = msn_intptr;
    let none: i64[0] = [];
    msn_retval_tls = -1; msn_retval_origin_tls = -1; msn_param_tls = -1; msn_param_origin_tls = -1;
    msn_va_arg_tls = -1; msn_va_arg_origin_tls = -1; msn_va_arg_overflow_size_tls = -1;
    let wal = msn_attrs(1, [0], false, false);
    msn_warning_fn = msn_callee("__msan_warning", T_VOID, [T_I32], wal);
    let p8 = ty_array(T_I64, MSN_PARAM_TLS_SIZE / 8);
    let r8 = ty_array(T_I64, MSN_RETVAL_TLS_SIZE / 8);
    let o4 = ty_array(T_I32, MSN_PARAM_TLS_SIZE / 4);
    msn_context_state_ty = msn_ty_struct([p8, r8, p8, p8, T_I64, o4, T_I32, T_I32]);
    msn_get_context_state_fn = msn_callee("__msan_get_context_state", pt, [], 0);
    msn_metadata_ty = msn_ty_struct([pt, pt]);
    msn_md_load_fn.clear();
    msn_md_store_fn.clear();
    var size: i64 = 1;
    for ind in 4 {
        msn_md_load_fn.push(msn_callee(str("__msan_metadata_ptr_for_load_", size), msn_metadata_ty, [pt], 0));
        msn_md_store_fn.push(msn_callee(str("__msan_metadata_ptr_for_store_", size), msn_metadata_ty, [pt], 0));
        size = size * 2;
    }
    msn_md_load_n_fn = msn_callee("__msan_metadata_ptr_for_load_n", msn_metadata_ty, [pt, T_I64], 0);
    msn_md_store_n_fn = msn_callee("__msan_metadata_ptr_for_store_n", msn_metadata_ty, [pt, T_I64], 0);
    msn_poison_alloca_fn = msn_callee("__msan_poison_alloca", T_VOID, [pt, ip, pt], 0);
    msn_unpoison_alloca_fn = msn_callee("__msan_unpoison_alloca", T_VOID, [pt, ip], 0);
}

// MemorySanitizer::createUserspaceApi
fn msn_create_userspace_api() {
    let pt = msn_ptr_ty;
    let ip = msn_intptr;
    let none: i32[0] = [];
    if msn_track != 0 {
        let nm = if msn_recover { "__msan_warning_with_origin" } else { "__msan_warning_with_origin_noreturn" };
        let wal = msn_attrs(1, [0], false, false);
        msn_warning_fn = msn_callee(nm, T_VOID, [T_I32], wal);
    } else {
        let nm = if msn_recover { "__msan_warning" } else { "__msan_warning_noreturn" };
        msn_warning_fn = msn_callee(nm, T_VOID, none[..], 0);
    }
    msn_retval_tls = nsn_tls_gv(msn_m, "__msan_retval_tls", ty_array(T_I64, MSN_RETVAL_TLS_SIZE / 8));
    msn_retval_origin_tls = nsn_tls_gv(msn_m, "__msan_retval_origin_tls", T_I32);
    msn_param_tls = nsn_tls_gv(msn_m, "__msan_param_tls", ty_array(T_I64, MSN_PARAM_TLS_SIZE / 8));
    msn_param_origin_tls = nsn_tls_gv(msn_m, "__msan_param_origin_tls", ty_array(T_I32, MSN_PARAM_TLS_SIZE / 4));
    msn_va_arg_tls = nsn_tls_gv(msn_m, "__msan_va_arg_tls", ty_array(T_I64, MSN_PARAM_TLS_SIZE / 8));
    msn_va_arg_origin_tls = nsn_tls_gv(msn_m, "__msan_va_arg_origin_tls", ty_array(T_I32, MSN_PARAM_TLS_SIZE / 4));
    msn_va_arg_overflow_size_tls = nsn_tls_gv(msn_m, "__msan_va_arg_overflow_size_tls", ip);
    msn_maybe_warning_fn.clear();
    msn_maybe_store_origin_fn.clear();
    let noargs: i64[0] = [];
    for k in MSN_NUM_ACCESS_SIZES {
        let sz = (1 as i64) << (k as u64);
        let it = ty_int(sz * 8);
        let a1 = msn_attrs(2, [0, 1], false, false);
        let c1 = msn_callee(str("__msan_maybe_warning_", sz), T_VOID, [it, T_I32], a1);
        msn_maybe_warning_fn.push(c1);
        let a2 = msn_attrs(3, noargs[..], false, false);
        msn_maybe_warning_var_size_fn = msn_callee("__msan_maybe_warning_N", T_VOID, [pt, T_I64, T_I32], a2);
        let a3 = msn_attrs(3, [0, 2], false, false);
        let c3 = msn_callee(str("__msan_maybe_store_origin_", sz), T_VOID, [it, pt, T_I32], a3);
        msn_maybe_store_origin_fn.push(c3);
    }
    msn_set_alloca_origin_descr_fn = msn_callee("__msan_set_alloca_origin_with_descr", T_VOID, [pt, ip, pt, pt], 0);
    msn_set_alloca_origin_no_descr_fn = msn_callee("__msan_set_alloca_origin_no_descr", T_VOID, [pt, ip, pt], 0);
    msn_poison_stack_fn = msn_callee("__msan_poison_stack", T_VOID, [pt, ip], 0);
}

// MemorySanitizer::initializeCallbacks (once per MemorySanitizer, i.e. per function)
fn msn_initialize_callbacks() {
    let pt = msn_ptr_ty;
    let ip = msn_intptr;
    let a1 = msn_attrs(1, [0], false, true);
    msn_chain_origin_fn = msn_callee("__msan_chain_origin", T_I32, [T_I32], a1);
    let a2 = msn_attrs(3, [2], false, false);
    msn_set_origin_fn = msn_callee("__msan_set_origin", T_VOID, [pt, ip, T_I32], a2);
    msn_memmove_fn = msn_callee("__msan_memmove", pt, [pt, pt, ip], 0);
    msn_memcpy_fn = msn_callee("__msan_memcpy", pt, [pt, pt, ip], 0);
    let a3 = msn_attrs(3, [1], true, false);
    msn_memset_fn = msn_callee("__msan_memset", pt, [pt, T_I32, ip], a3);
    msn_asm_store_fn = msn_callee("__msan_instrument_asm_store", T_VOID, [pt, ip], 0);
    if msn_kernel { msn_create_kernel_api(); } else { msn_create_userspace_api(); }
}

// getKmsanShadowOriginAccessFn(isStore, size): the index into the _1_8 tables, -1 for none
fn msn_kmsan_access_fn_index(size: i64) -> i64 {
    if size == 1 { return 0; }
    if size == 2 { return 1; }
    if size == 4 { return 2; }
    if size == 8 { return 3; }
    return -1;
}

// ---------------------------------------------------------------------------------------------
// insertModuleCtor: getOrCreateSanitizerCtorAndInitFunctions(M, "msan.module_ctor", "__msan_init", {}, {}, cb)
fn msn_insert_module_ctor(m: i32) {
    let none: i32[0] = [];
    let ex = symtab_lookup(modules[m].symtab, intern("msan.module_ctor"));
    if ex >= 0 && vals[ex].kind == VK_FUNC {
        let fty = globs[glob_of(ex)].vty;
        if ty_fn_nparams(fty) == 0 || ty_fn_ret(fty) == T_VOID {
            san_declare_init_function("__msan_init", none[..], false);
            return;
        }
    }
    let ctor = san_create_ctor_and_init(m, "msan.module_ctor", "__msan_init", none[..], none[..], false);
    if !msn_cl_with_comdat {
        san_append_to_global_array(m, "llvm.global_ctors", ctor, 0, -1);
        return;
    }
    globs[glob_of(ctor)].comdat = wpd_get_or_insert_comdat(m, "msan.module_ctor");
    san_append_to_global_array(m, "llvm.global_ctors", ctor, 0, ctor);
}

// ---------------------------------------------------------------------------------------------
// MemorySanitizerPass::run(M, MAM)
fn msan_run(m: i32, arg: i32) -> u32 {
    msn_read_options(arg);
    if tsn_check_if_already_instrumented(m, "nosanitize_memory") { return PA_ALL; }
    var modified = false;
    if !msn_kernel {
        msn_insert_module_ctor(m);
        modified = true;
    }
    var f = modules[m].first_func;
    while f >= 0 {
        let cur = f;
        f = globs[glob_of(f)].next;
        if func_first_block(cur) < 0 { continue; }
        tli_cur_fn = cur;
        tli_init(m);
        // MemorySanitizer Msan(M, Options): the constructor runs initializeModule
        msn_initialize_module(m);
        if msn_sanitize_function(cur) { modified = true; }
    }
    irb_dl = -1;
    if !modified { return PA_ALL; }
    globals_aa_invalidate(m);
    return PA_NONE;
}

// MemorySanitizer::sanitizeFunction(F, TLI)
fn msn_sanitize_function(f: i32) -> bool {
    if !msn_kernel && val_name(f) == "msan.module_ctor" { return false; }
    if func_has_fn_attr(f, AK_DisableSanitizerInstrumentation) { return false; }
    msn_visitor_init(f);
    // F.removeFnAttrs({Memory, Speculatable})
    let s = fn_aset(f, 0);
    if aset_has(s, AK_Memory) || aset_has(s, AK_Speculatable) { fn_set_aset(f, 0, aset_without(s, [AK_Memory, AK_Speculatable])); }
    return msn_run_on_function();
}

// StructType::get(Ctx, Elts) (literal, not packed)
fn msn_ty_struct(es: const i32[:]) -> i32 {
    let at = ints.len as i32;
    for e in es { ints.push(e); }
    return ty_struct_run(at, es.len, false);
}
