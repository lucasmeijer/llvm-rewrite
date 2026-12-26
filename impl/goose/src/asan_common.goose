// AddressSanitizer, shared parts: a port of llvm/lib/Transforms/Instrumentation/AddressSanitizer.cpp (the -asan-*
// cl::opts, AddressSanitizerOptions / parseASanPassOptions of llvm/lib/Passes/PassBuilder.cpp, getShadowMapping,
// removeASanIncompatibleFnAttributes, getRedzoneSizeForScale, GetCtorAndDtorPriority, AsanFunctionInserter,
// RuntimeCallInserter, memToShadow) with llvm/lib/Transforms/Utils/Instrumentation.cpp
// (createPrivateGlobalForString, setGlobalVariableLargeSection, InstrumentationIRBuilder::ensureDebugInfo) and
// llvm/lib/Transforms/Utils/ModuleUtils.cpp (createSanitizerCtorAndInitFunctions with a version check).
// The function instrumentation is asan.goose, the stack poisoner asan_stack.goose, the module part (globals,
// constructor, destructor) asan_globals.goose, StackSafetyGlobalInfo stack_safety.goose.
// Only x86 / x86-64 and target-less modules are supported; the AMDGPU paths and other architectures' shadow
// mappings fail loudly.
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
import ipoutil;
import ipo_globals;
import build_libcalls;
import sancov;
import gcov;
import mustexec;
import inline_function;
import loop_unroll;
import mem2reg;
import memloc;

fn asn_fail(what: const u8[:]) { fatal(str("opt: asan: ", what, " is not supported by the Goose opt")); }

// ---------------------------------------------------------------------------------------------
// Options: the AddressSanitizerPass constructor arguments (asan<kernel;use-after-scope>, the defaults of
// AddressSanitizerOptions and of the pass constructor) combined with the cl::opts the way the AddressSanitizer
// and ModuleAddressSanitizer constructors combine them.

let ASN_UAR_NEVER = 0;
let ASN_UAR_RUNTIME = 1;
let ASN_UAR_ALWAYS = 2;

var asn_kernel: bool = false;          // CompileKernel
var asn_recover: bool = false;         // Recover
var asn_uas: bool = false;             // UseAfterScope
var asn_uar: i64 = 1;                  // UseAfterReturn
var asn_call_threshold: i64 = 7000;    // InstrumentationWithCallsThreshold
var asn_max_inline_poison: i64 = 64;   // MaxInlinePoisoningSize
var asn_version_check: bool = true;    // InsertVersionCheck
var asn_globals_gc: bool = true;       // UseGlobalsGC
var asn_private_alias: bool = true;    // UsePrivateAlias
var asn_odr_indicator: bool = true;    // UseOdrIndicator
var asn_ctor_comdat: bool = true;      // UseCtorComdat
var asn_dtor_global: bool = true;      // DestructorKind == Global
var asn_ctor_global: bool = true;      // ConstructorKind == Global

// cl::opts read once per pass run
var asn_cl_reads: bool = true;
var asn_cl_writes: bool = true;
var asn_cl_atomics: bool = true;
var asn_cl_byval: bool = true;
var asn_cl_always_slow_path: bool = false;
var asn_cl_stack: bool = true;
var asn_cl_redzone_byval: bool = true;
var asn_cl_globals: bool = true;
var asn_cl_initializers: bool = true;
var asn_cl_ptr_pairs: bool = false;
var asn_cl_ptr_cmp: bool = false;
var asn_cl_ptr_sub: bool = false;
var asn_cl_realign_stack: i64 = 32;
var asn_cl_dynamic_allocas: bool = true;
var asn_cl_skip_promotable: bool = true;
var asn_cl_opt: bool = true;
var asn_cl_optimize_callbacks: bool = false;
var asn_cl_opt_same_temp: bool = true;
var asn_cl_opt_globals: bool = true;
var asn_cl_opt_stack: bool = false;
var asn_cl_dynamic_alloca_stack: bool = true;
var asn_cl_force_experiment: i64 = 0;
var asn_cl_max_ins_per_bb: i64 = 10000;
var asn_cl_use_stack_safety: bool = true;
var asn_cl_shadow_as: i64 = 0;
var asn_cl_debug_min: i64 = -1;
var asn_cl_debug_max: i64 = -1;
var asn_cl_kasan_mem_intrin_prefix: bool = false;
var asn_cl_callback_prefix: u8[>..];
var asn_cl_debug_func: u8[>..];

fn asn_uar_parse(v: const u8[:]) -> i64 {
    if v == "never" { return ASN_UAR_NEVER; }
    if v == "runtime" { return ASN_UAR_RUNTIME; }
    if v == "always" { return ASN_UAR_ALWAYS; }
    fatal(str("opt: for the --asan-use-after-return option: Cannot find option named '", v, "'!"));
    return 0;
}
// cl::opt<AsanCtorKind> / cl::opt<AsanDtorKind>: none / global
fn asn_kind_parse(name: const u8[:], v: const u8[:]) -> bool {
    if v == "none" { return false; }
    if v == "global" { return true; }
    fatal(str("opt: for the --", name, " option: Cannot find option named '", v, "'!"));
    return false;
}

// AddressSanitizerPass(Options) with Options from parseASanPassOptions (arg bit 0 = kernel, bit 1 =
// use-after-scope): the per-pass-run state of both sanitizers' constructors
fn asn_read_options(arg: i32) {
    let opt_kernel = (arg & 1) != 0;
    let opt_uas = (arg & 2) != 0;
    asn_kernel = if flag_given("asan-kernel") { flag_bool("asan-kernel", false) } else { opt_kernel };
    asn_recover = if flag_given("asan-recover") { flag_bool("asan-recover", false) } else { false };
    asn_uas = opt_uas || flag_bool("asan-use-after-scope", false);
    asn_uar = ASN_UAR_RUNTIME;
    if flag_given("asan-use-after-return") { asn_uar = asn_uar_parse(flag_str("asan-use-after-return")); }
    asn_call_threshold = flag_int("asan-instrumentation-with-call-threshold", 7000);
    asn_max_inline_poison = flag_int("asan-max-inline-poisoning-size", 64);
    if asn_max_inline_poison < 0 || asn_max_inline_poison > 0xFFFFFFFF { fatal("opt: for the --asan-max-inline-poisoning-size option: value out of range for uint"); }
    asn_version_check = flag_bool("asan-guard-against-version-mismatch", true);
    asn_globals_gc = flag_bool("asan-globals-live-support", true) && !asn_kernel;
    asn_odr_indicator = flag_bool("asan-use-odr-indicator", true);
    asn_private_alias = if flag_given("asan-use-private-alias") { flag_bool("asan-use-private-alias", true) } else { true };
    asn_ctor_comdat = flag_bool("asan-with-comdat", true) && !asn_kernel;
    asn_dtor_global = true;
    if flag_given("asan-destructor-kind") { asn_dtor_global = asn_kind_parse("asan-destructor-kind", flag_str("asan-destructor-kind")); }
    asn_ctor_global = true;
    if flag_given("asan-constructor-kind") { asn_ctor_global = asn_kind_parse("asan-constructor-kind", flag_str("asan-constructor-kind")); }

    asn_cl_reads = flag_bool("asan-instrument-reads", true);
    asn_cl_writes = flag_bool("asan-instrument-writes", true);
    asn_cl_atomics = flag_bool("asan-instrument-atomics", true);
    asn_cl_byval = flag_bool("asan-instrument-byval", true);
    asn_cl_always_slow_path = flag_bool("asan-always-slow-path", false);
    asn_cl_stack = flag_bool("asan-stack", true);
    asn_cl_redzone_byval = flag_bool("asan-redzone-byval-args", true);
    asn_cl_globals = flag_bool("asan-globals", true);
    asn_cl_initializers = flag_bool("asan-initialization-order", true);
    asn_cl_ptr_pairs = flag_bool("asan-detect-invalid-pointer-pair", false);
    asn_cl_ptr_cmp = flag_bool("asan-detect-invalid-pointer-cmp", false);
    asn_cl_ptr_sub = flag_bool("asan-detect-invalid-pointer-sub", false);
    asn_cl_realign_stack = flag_int("asan-realign-stack", 32);
    if asn_cl_realign_stack < 0 || (asn_cl_realign_stack & (asn_cl_realign_stack - 1)) != 0 { fatal("opt: -asan-realign-stack must be a power of two"); }
    asn_cl_dynamic_allocas = flag_bool("asan-instrument-dynamic-allocas", true);
    asn_cl_skip_promotable = flag_bool("asan-skip-promotable-allocas", true);
    asn_cl_opt = flag_bool("asan-opt", true);
    asn_cl_optimize_callbacks = flag_bool("asan-optimize-callbacks", false);
    asn_cl_opt_same_temp = flag_bool("asan-opt-same-temp", true);
    asn_cl_opt_globals = flag_bool("asan-opt-globals", true);
    asn_cl_opt_stack = flag_bool("asan-opt-stack", false);
    asn_cl_dynamic_alloca_stack = flag_bool("asan-stack-dynamic-alloca", true);
    asn_cl_force_experiment = flag_int("asan-force-experiment", 0);
    asn_cl_max_ins_per_bb = flag_int("asan-max-ins-per-bb", 10000);
    asn_cl_use_stack_safety = flag_bool("asan-use-stack-safety", true);
    asn_cl_shadow_as = flag_int("asan-shadow-addr-space", 0);
    asn_cl_debug_min = flag_int("asan-debug-min", -1);
    asn_cl_debug_max = flag_int("asan-debug-max", -1);
    asn_cl_kasan_mem_intrin_prefix = flag_bool("asan-kernel-mem-intrinsic-prefix", false);
    asn_cl_callback_prefix.clear();
    if flag_given("asan-memory-access-callback-prefix") { asn_cl_callback_prefix.append(flag_str("asan-memory-access-callback-prefix")); }
    else { asn_cl_callback_prefix.append("__asan_"); }
    asn_cl_debug_func.clear();
    asn_cl_debug_func.append(flag_str("asan-debug-func"));
    if flag_given("asan-instrument-address-spaces") { asn_fail("-asan-instrument-address-spaces"); }
    if flag_given("asan-with-ifunc") || flag_given("asan-with-ifunc-suppress-remat") {
        // only used for Android ARM (Mapping.InGlobal)
        flag_bool("asan-with-ifunc", true);
        flag_bool("asan-with-ifunc-suppress-remat", true);
    }
    // -asan-debug / -asan-debug-stack only print with LLVM_DEBUG
    flag_int("asan-debug", 0);
    flag_int("asan-debug-stack", 0);
}

// ---------------------------------------------------------------------------------------------
// The target and the shadow mapping

var asn_m: i32 = -1;
var asn_tt: Triple;
var asn_long_size: i64 = 64;   // LongSize: the DataLayout's pointer size in bits
var asn_intptr: i32 = -1;      // IntptrTy
var asn_scale: i64 = 3;        // Mapping.Scale
var asn_offset: u64 = 0;       // Mapping.Offset
var asn_or_offset: bool = false;
let ASN_DYNAMIC_SHADOW: u64 = 0xFFFFFFFFFFFFFFFF;   // kDynamicShadowSentinel

fn asn_is_coff() -> bool { asn_tt.fmt == TOF_COFF }
fn asn_is_elf() -> bool { asn_tt.fmt == TOF_ELF }
fn asn_is_macho() -> bool { asn_tt.fmt == TOF_MachO }
fn asn_is_wasm() -> bool { asn_tt.fmt == TOF_Wasm }

// getShadowMapping(TargetTriple, LongSize, IsKasan)
fn asn_shadow_mapping(is_kasan: bool) {
    let t = asn_tt;
    let a = t.arch;
    if a != TA_x86_64 && a != TA_x86 && a != TA_UnknownArch { asn_fail("the shadow mapping of a non-x86 target"); }
    let is_x86_64 = a == TA_x86_64;
    let is_android = tt_is_android(t);
    let is_ios = tt_is_ios(t) || tt_is_watchos(t) || t.os == TOS_DriverKit;
    let is_freebsd = t.os == TOS_FreeBSD;
    let is_netbsd = t.os == TOS_NetBSD;
    let is_ps = tt_is_ps(t);
    let is_linux = t.os == TOS_Linux;
    let is_windows = t.os == TOS_Win32;
    let is_fuchsia = t.os == TOS_Fuchsia;
    let is_haiku = t.os == TOS_Haiku;
    let is_wasm = false;
    asn_scale = 3;
    if flag_given("asan-mapping-scale") { asn_scale = flag_int("asan-mapping-scale", 0); }
    if asn_scale < 0 || asn_scale > 63 { asn_fail("an -asan-mapping-scale outside 0..63"); }
    if asn_long_size == 32 {
        if is_android { asn_offset = ASN_DYNAMIC_SHADOW; }
        else if is_freebsd { asn_offset = 1 << 30; }
        else if is_netbsd { asn_offset = 1 << 30; }
        else if is_ios { asn_offset = ASN_DYNAMIC_SHADOW; }
        else if is_windows { asn_offset = 3 << 28; }
        else if is_wasm { asn_offset = 0; }
        else { asn_offset = 1 << 29; }
    } else {
        let small: u64 = 0x7FFFFFFF & (0xFFFFFFFFFFFFF000 << (asn_scale as u64));
        if is_fuchsia { asn_offset = ASN_DYNAMIC_SHADOW; }
        else if is_freebsd { asn_offset = if is_kasan { 0xdffff7c000000000 } else { 1 << 46 }; }
        else if is_netbsd { asn_offset = if is_kasan { 0xdfff900000000000 } else { 1 << 46 }; }
        else if is_ps { asn_offset = 1 << 40; }
        else if is_linux && is_x86_64 { asn_offset = if is_kasan { 0xdffffc0000000000 } else { small }; }
        else if is_windows && is_x86_64 { asn_offset = ASN_DYNAMIC_SHADOW; }
        else if is_ios { asn_offset = ASN_DYNAMIC_SHADOW; }
        else if is_haiku && is_x86_64 { asn_offset = small; }
        else { asn_offset = 1 << 44; }
    }
    if flag_bool("asan-force-dynamic-shadow", false) { asn_offset = ASN_DYNAMIC_SHADOW; }
    if flag_given("asan-mapping-offset") { asn_offset = flag_u64("asan-mapping-offset", 0); }
    asn_or_offset = !is_ps && (asn_offset & (asn_offset - 1)) == 0 && asn_offset != ASN_DYNAMIC_SHADOW;
}

// getRedzoneSizeForScale(MappingScale)
fn asn_redzone_for_scale(scale: i64) -> u64 { let s: u64 = (1 as u64) << (scale as u64); return if s > 32 { s } else { 32 }; }
// GetCtorAndDtorPriority(TargetTriple)
fn asn_ctor_priority() -> i64 { if asn_tt.os == TOS_Emscripten { 50 } else { 1 } }

// The module-wide state, set at the start of AddressSanitizerPass::run
fn asn_init_module(m: i32, arg: i32) {
    asn_m = m;
    asn_read_options(arg);
    asn_tt = triple_parse(tli_triple_str(m));
    if asn_tt.arch == TA_amdgpu || asn_tt.arch == TA_r600 { asn_fail("AMDGPU instrumentation"); }
    asn_long_size = dl_ptr(0).bits;
    asn_intptr = ty_int(asn_long_size);
    asn_shadow_mapping(asn_kernel);
}

// ---------------------------------------------------------------------------------------------
// Runtime functions: FunctionCallee = (callee, requested function type), AsanFunctionInserter::insertFunction
// = Module::getOrInsertFunction(Name, Ty, AttributeList)

struct AsnCallee { f: i32, fty: i32 }

fn asn_insert_fn(name: const u8[:], ret: i32, ps: const i32[:], al: i32) -> AsnCallee {
    let f, fty = san_get_or_insert_fn(name, ret, ps, al);
    return AsnCallee { f: f, fty: fty };
}
fn asn_insert_fn0(name: const u8[:], ret: i32) -> AsnCallee {
    let none: i32[0] = [];
    return asn_insert_fn(name, ret, none[..], 0);
}
fn asn_insert_fn1(name: const u8[:], ret: i32, p0: i32) -> AsnCallee {
    let ps: i32[1] = [p0];
    return asn_insert_fn(name, ret, ps[..], 0);
}
fn asn_insert_fn2(name: const u8[:], ret: i32, p0: i32, p1: i32) -> AsnCallee {
    let ps: i32[2] = [p0, p1];
    return asn_insert_fn(name, ret, ps[..], 0);
}
fn asn_insert_fn3(name: const u8[:], ret: i32, p0: i32, p1: i32, p2: i32) -> AsnCallee {
    let ps: i32[3] = [p0, p1, p2];
    return asn_insert_fn(name, ret, ps[..], 0);
}

// ---------------------------------------------------------------------------------------------
// RuntimeCallInserter: in a function with a scoped EH personality the inserted runtime calls are tracked and,
// when the function is done, get the "funclet" bundle of their block's (single) funclet colour

var asn_rtci_track: bool = false;
var asn_rtci_calls: i32[>..<];

fn asn_rtci_begin(f: i32) {
    asn_rtci_calls.clear();
    asn_rtci_track = false;
    if globs[glob_of(f)].has_personality != 0 {
        let p = ic::classify_eh_personality(f);
        if p == ic::EHP_MSVC_X86SEH || p == ic::EHP_MSVC_TABLESEH || p == ic::EHP_MSVC_CXX || p == ic::EHP_CORECLR || p == ic::EHP_WASM_CXX {
            asn_rtci_track = true;
        }
    }
}

// RuntimeCallInserter::createRuntimeCall(IRB, Callee, Args)
fn asn_rt_call(c: AsnCallee, argsv: const i32[:]) -> i32 {
    let ci = san_call(c.f, c.fty, argsv);
    if asn_rtci_track { asn_rtci_calls.push(ci); }
    return ci;
}

// ~RuntimeCallInserter
fn asn_rtci_finish(f: i32) {
    if asn_rtci_calls.len == 0 { return; }
    lsi_col_epoch++;
    lsi_col_pool.clear();
    lsi_color_eh_funclets(f);
    var calls: i32[>..<] = [];
    for c in asn_rtci_calls { calls.push(c); }
    asn_rtci_calls.clear();
    for ci in calls {
        let bb = inst_parent(ci);
        let n = lsi_ncolors(bb);
        if n == 0 { continue; }
        if n != 1 {
            write_stderr("error: Instruction's BasicBlock is not monochromatic\n");
            exit(1);
        }
        let color = lsi_first_color(bb);
        let ehpad = first_non_phi(color);
        if ehpad < 0 || !inst_is_eh_pad(ehpad) { continue; }
        // CallBase::addOperandBundle(CI, OB_funclet, OB, CI): nothing to do if it already has one
        var has = false;
        for k in cb_nbundles(ci) { if sbytes(cb_bundle_tag(ci, k)) == "funclet" { has = true; } }
        if has { continue; }
        var pairs: i32[>..<] = [];
        var bops: i32[>..<] = [];
        for k in cb_nbundles(ci) {
            let b0 = cb_bundle_begin(ci, k);
            for j in cb_bundle_count(ci, k) { bops.push(op(ci, b0 + j)); }
            pairs.push(cb_bundle_tag(ci, k));
            pairs.push(cb_bundle_count(ci, k) as i32);
        }
        pairs.push(intern("funclet"));
        pairs.push(1);
        bops.push(ehpad);
        let nc = if_recreate_with_bundles(ci, pairs, bops);
        ic::inst_copy_metadata(nc, ci);
        rauw(ci, nc);
        inst_erase_from_parent(ci);
    }
}

// ---------------------------------------------------------------------------------------------
// IRBuilder helpers (IRBuilder<> with the ConstantFolder, no name prefix)

// IRBuilder<> IRB(I)
fn asn_irb_before(i: i32) {
    irb_set_before(i);
    irb_set_prefix("");
    irb_prefixed = false;
}
// InstrumentationIRBuilder IRB(I): IRBuilder(I) + ensureDebugInfo(*this, *I->getFunction())
fn asn_irb_instr(i: i32) {
    asn_irb_before(i);
    if irb_dl < 0 {
        let sp = func_subprogram(inst_func(i));
        if sp >= 0 { irb_dl = di_location_get(0, 0, sp, -1, false); }
    }
}
// IRBuilder<> IRB(*C): no insertion point, no debug location
fn asn_irb_detached() {
    irb_bb = -1;
    irb_pos = -1;
    irb_dl = -1;
    irb_set_prefix("");
    irb_prefixed = false;
}

fn asn_ci(v: u64) -> i32 { c_int(asn_intptr, v as i64) }
// CreatePointerCast(V, IntptrTy) / CreatePtrToInt(V, IntptrTy)
fn asn_ptrtoint(v: i32) -> i32 { irb_cast(OP_PTRTOINT, v, asn_intptr, "", false) }
fn asn_inttoptr(v: i32, t: i32) -> i32 { irb_cast(OP_INTTOPTR, v, t, "", false) }
// CreateICmp(P, L, R, Name)
fn asn_icmp(p: i64, a: i32, b: i32, name: const u8[:]) -> i32 {
    if is_constant(a) && is_constant(b) {
        let r = cf_compare(p, a, b);
        if r >= 0 { return r; }
    }
    let iv = create_inst(OP_ICMP, cmp_result_ty(vals[a].ty), [a, b]);
    insts[inst_of(iv)].pred = p as u8;
    return irb_insert(iv, name, name.len > 0);
}
let ASN_EQ = 32;
let ASN_NE = 33;
let ASN_SGE = 39;
fn asn_is_not_null(v: i32) -> i32 { asn_icmp(ASN_NE, v, c_null(vals[v].ty), "") }
fn asn_add(a: i32, b: i32) -> i32 { irb_binop(OP_ADD, a, b, "", false) }
fn asn_sub(a: i32, b: i32) -> i32 { irb_binop(OP_SUB, a, b, "", false) }
fn asn_and(a: i32, b: i32) -> i32 { irb_binop(OP_AND, a, b, "", false) }
// CreateIntCast(V, DestTy, isSigned = false)
fn asn_zext_or_trunc(v: i32, t: i32) -> i32 {
    let vb = ty_scalar_bits(vals[v].ty);
    let tb = ty_scalar_bits(t);
    if vals[v].ty == t { return v; }
    if vb > tb { return irb_cast(OP_TRUNC, v, t, "", false); }
    if vb < tb { return irb_cast(OP_ZEXT, v, t, "", false); }
    return irb_cast(OP_BITCAST, v, t, "", false);
}
// CreatePtrAdd(Ptr, Offset): an i8 GEP without flags
fn asn_ptr_add(p: i32, off: i32) -> i32 { irb_gep(T_I8, p, [off], 0, "", false) }
// CreateAddrSpaceCast(V, ptr): no-op in the same address space
fn asn_addrspace_cast(v: i32, t: i32) -> i32 { irb_cast(OP_ADDRSPACECAST, v, t, "", false) }

// ---------------------------------------------------------------------------------------------
// removeASanIncompatibleFnAttributes(F, ReadsArgMem = false)
fn asn_remove_incompatible_fn_attributes(f: i32) {
    let me = fn_memory_effects(f);
    if me_without(me, LOC_INACCESSIBLE) != 0 && me_get(me, LOC_OTHER) != MR_MODREF {
        fn_add_attr(f, 0, attr_int(AK_Memory, me | me_set(0, LOC_OTHER, MR_MODREF)));
        fn_add_attr(f, 0, attr_enum(AK_NoBuiltin));
    }
}

// createPrivateGlobalForString(M, Str, AllowMerging, NamePrefix)
fn asn_private_global_for_string(m: i32, s: const u8[:], merge: bool, prefix: const u8[:]) -> i32 {
    var els: i32[>..<] = [];
    for b in s { els.push(c_int(T_I8, b as i64)); }
    els.push(c_int(T_I8, 0));
    let aty = ty_array(T_I8, els.len);
    let init = c_aggregate(aty, els);
    let gv = san_new_gvar(m, aty, true, LK_PRIVATE, init, prefix);
    if merge { globs[glob_of(gv)].unnamed = 2; }
    globs[glob_of(gv)].align = 1;   // Align(1): log2 + 1
    return gv;
}

// setGlobalVariableLargeSection(TargetTriple, GV): x86-64 ELF with the medium or large code model
fn asn_set_large_section(gv: i32) {
    if asn_tt.arch != TA_x86_64 || asn_tt.fmt != TOF_ELF { return; }
    if !lto_module_flag_present(asn_m, "Code Model") { return; }
    let cm = tli_module_flag_int(asn_m, "Code Model");
    // Module::getCodeModel: CodeModel::Medium = 3, Large = 4; the code_model field: 5 = large
    if cm == 3 || cm == 4 { globs[glob_of(gv)].code_model = 5; }
}

// createSanitizerCtorAndInitFunctions(M, CtorName, InitName, {}, {}, VersionCheckName)
fn asn_create_ctor_and_init(m: i32, ctor_name: const u8[:], init_name: const u8[:], version_check: const u8[:]) -> i32 {
    let none: i32[0] = [];
    let ctor = san_create_ctor_and_init(m, ctor_name, init_name, none[..], none[..], false);
    if version_check.len > 0 {
        let vc = asn_insert_fn0(version_check, T_VOID);
        san_call(vc.f, vc.fty, none[..]);
    }
    return ctor;
}
