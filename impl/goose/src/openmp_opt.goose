// OpenMPOpt: a port of llvm/lib/Transforms/IPO/OpenMPOpt.cpp: OpenMPOptPass::run (openmp-opt, openmp-opt-postlink),
// OpenMPOptCGSCCPass::run (openmp-opt-cgscc), OMPInformationCache (the runtime function table and its uses, the
// ICVs of llvm/include/llvm/Frontend/OpenMP/OMPKinds.def in gen_omp_kinds.goose), OpenMPOpt::run with the host
// transformations (deleteParallelRegions, deduplicateRuntimeCalls, collectGlobalThreadIdArguments,
// hideMemTransfersLatency with OffloadArray, removeRuntimeSymbols), getUniqueKernelFor,
// rewriteDeviceCodeStateMachine, registerAAs / registerAAsForFunction, and the pieces of
// llvm/lib/Frontend/OpenMP/OMPIRBuilder.cpp it uses (addAttributes, getOrCreateRuntimeFunction, getOrCreateSrcLocStr,
// getOrCreateIdent). The abstract attributes are in openmp_aas.goose (and the files it imports), parallel region
// merging in openmp_merge.goose. Remarks fail loudly.
import std;
import ir;
import irutil;
import calls;
import instinfo;
import gen_attrs;
import gen_omp_kinds;
import datalayout;
import flags;
import vt;
import domtree;
import ipoutil;
import ipo_args;
import ipo_globals;
import build_libcalls;
import coro_clone;
import value_mapper;
import autoupgrade;
import o2_small;
import remarks;
import passmgr;
import lcg;
import cgscc;
import ic;
import dse;
import capture;
import intrinsics;
import attributor;
import attributor_query;
import attributor_aas;
import attributor_cleanup;
import openmp_aas;

fn omp_fail(what: const u8[:]) { fatal(str("openmp-opt: ", what, " is not ported yet")); }

// ---------------------------------------------------------------------------------------------
// cl::opts (read once per pass run)

var omp_opt_disable = false;
var omp_enable_merging = false;
var omp_disable_internalization = false;
var omp_deduce_icv_values = false;
var omp_hide_memory_transfer_latency = false;
var omp_disable_deglobalization = false;
var omp_disable_spmdization = false;
var omp_disable_folding = false;
var omp_disable_state_machine_rewrite = false;
var omp_disable_barrier_elimination = false;
var omp_inline_device = false;
var omp_max_iterations: i64 = 256;
var omp_shared_limit: u64 = 4294967295;
var omp_optimistic_attributes = false;   // -openmp-ir-builder-optimistic-attributes

fn omp_read_options() {
    omp_opt_disable = flag_bool("openmp-opt-disable", false);
    omp_enable_merging = flag_bool("openmp-opt-enable-merging", false);
    omp_disable_internalization = flag_bool("openmp-opt-disable-internalization", false);
    omp_deduce_icv_values = flag_bool("openmp-deduce-icv-values", false);
    omp_hide_memory_transfer_latency = flag_bool("openmp-hide-memory-transfer-latency", false);
    omp_disable_deglobalization = flag_bool("openmp-opt-disable-deglobalization", false);
    omp_disable_spmdization = flag_bool("openmp-opt-disable-spmdization", false);
    omp_disable_folding = flag_bool("openmp-opt-disable-folding", false);
    omp_disable_state_machine_rewrite = flag_bool("openmp-opt-disable-state-machine-rewrite", false);
    omp_disable_barrier_elimination = flag_bool("openmp-opt-disable-barrier-elimination", false);
    omp_inline_device = flag_bool("openmp-opt-inline-device", false);
    omp_max_iterations = flag_int("openmp-opt-max-iterations", 256);
    omp_shared_limit = flag_u64("openmp-opt-shared-limit", 4294967295);
    omp_optimistic_attributes = flag_bool("openmp-ir-builder-optimistic-attributes", false);
    if flag_bool("openmp-print-icv-values", false) { omp_fail("-openmp-print-icv-values (remarks)"); }
    if flag_bool("openmp-print-gpu-kernels", false) { omp_fail("-openmp-print-gpu-kernels (remarks)"); }
    if flag_bool("openmp-opt-verbose-remarks", false) { omp_fail("-openmp-opt-verbose-remarks"); }
}

// ---------------------------------------------------------------------------------------------
// Module queries

var omp_m: i32 = 0;
// containsOpenMP / isOpenMPDevice: the module flags
fn omp_contains_openmp(m: i32) -> bool { tli_module_flag_present(m, "openmp") }
fn omp_is_device() -> bool { tli_module_flag_present(omp_m, "openmp-device") }
// isOpenMPKernel
fn omp_is_kernel(f: i32) -> bool { func_has_fn_str_attr_at(f, "kernel") }
// Function::hasKernelCallingConv: amdgpu_kernel (91), ptx_kernel (71), spir_kernel (76)
fn omp_has_kernel_cc(f: i32) -> bool { let cc = globs[glob_of(f)].cc; return cc == 91 || cc == 71 || cc == 76; }
// getDeviceKernels (a SetVector in module order)
var omp_kernels: i32[>..];
fn omp_collect_device_kernels() {
    omp_kernels.clear();
    var f = modules[omp_m].first_func;
    while f >= 0 { if omp_has_kernel_cc(f) && omp_is_kernel(f) { omp_kernels.push(f); } f = globs[glob_of(f)].next; }
}
fn omp_is_device_kernel(f: i32) -> bool { for k in omp_kernels { if k == f { return true; } } return false; }
fn omp_get_function(name: const u8[:]) -> i32 { os_module_get_function(omp_m, name) }

// ---------------------------------------------------------------------------------------------
// Types of the runtime function table

fn omp_type(t: u8) -> i32 {
    if t == OTY_VOID { return T_VOID; }
    if t == OTY_I1 { return T_I1; }
    if t == OTY_I8 { return T_I8; }
    if t == OTY_I16 { return ty_int(16); }
    if t == OTY_I32 { return T_I32; }
    if t == OTY_I63 { return ty_int(63); }
    if t == OTY_I64 { return T_I64; }
    if t == OTY_DOUBLE { return T_DOUBLE; }
    if t == OTY_SIZE { return ty_int(dl_ptr(0).bits); }   // M.getDataLayout().getIntPtrType(Ctx)
    if t == OTY_PTR { return T_PTR; }
    fatal("internal: openmp-opt: no type for an OMPKinds.def type code");
    return -1;
}
fn omp_rtl_ret_type(r: i64) -> i32 { omp_type(OMP_RTL_SIG[OMP_RTL_SIG_OFFSET[r]]) }
fn omp_rtl_nargs(r: i64) -> i64 { var n: i64 = 0; while OMP_RTL_SIG[OMP_RTL_SIG_OFFSET[r] + 1 + n] != OTY_END { n += 1; } return n; }
fn omp_rtl_arg_type(r: i64, k: i64) -> i32 { omp_type(OMP_RTL_SIG[OMP_RTL_SIG_OFFSET[r] + 1 + k]) }
// FunctionType::get(ReturnType, {__VA_ARGS__}, IsVarArg)
fn omp_rtl_fn_type(r: i64) -> i32 {
    var ts: i32[>..<] = [];
    ts.push(omp_rtl_ret_type(r));
    let n = omp_rtl_nargs(r);
    for k in n { let t = omp_rtl_arg_type(r, k); ts.push(t); }
    let at = ints.len as i32;
    for t in ts { ints.push(t); }
    return ty_func_run(at, n + 1, OMP_RTL_VARARG[r] != 0);
}
// The named struct types of OpenMPIRBuilder::initializeTypes: StructType::getTypeByName, else StructType::create
fn omp_struct_type(name: const u8[:], elts: const i32[:]) -> i32 {
    let t = ty_struct_named(intern(name));
    if t >= 0 { return t; }
    let nt = ty_named_struct(intern(name));
    let at = ints.len as i32;
    for e in elts { ints.push(e); }
    ty_set_body(nt, at, elts.len, false);
    return nt;
}
// %struct.ident_t = type { i32, i32, i32, i32, ptr }
fn omp_ident_type() -> i32 { let e: i32[5] = [T_I32, T_I32, T_I32, T_I32, T_PTR]; return omp_struct_type("struct.ident_t", e[..]); }
// %struct.__tgt_async_info = type { ptr }
fn omp_async_info_type() -> i32 { let e: i32[1] = [T_PTR]; return omp_struct_type("struct.__tgt_async_info", e[..]); }

// ---------------------------------------------------------------------------------------------
// OpenMPIRBuilder::addAttributes

fn omp_atom_attr(a: u8) -> i32 {
    if a == OMPA_NoUnwind { return attr_enum(AK_NoUnwind); }
    if a == OMPA_NoSync { return attr_enum(AK_NoSync); }
    if a == OMPA_NoFree { return attr_enum(AK_NoFree); }
    if a == OMPA_WillReturn { return attr_enum(AK_WillReturn); }
    if a == OMPA_Convergent { return attr_enum(AK_Convergent); }
    if a == OMPA_AlwaysInline { return attr_enum(AK_AlwaysInline); }
    if a == OMPA_ReadOnly { return attr_enum(AK_ReadOnly); }
    if a == OMPA_WriteOnly { return attr_enum(AK_WriteOnly); }
    if a == OMPA_NoAlias { return attr_enum(AK_NoAlias); }
    if a == OMPA_AllocatedPointer { return attr_enum(AK_AllocatedPointer); }
    if a == OMPA_NOCAPTURE { return attr_int(AK_Captures, 0); }
    // MemoryEffects: 2 bits per location (ArgMem 0, InaccessibleMem 1), Ref 1, Mod 2, ModRef 3
    if a == OMPA_MEM_INACC_REF { return attr_int(AK_Memory, me_set(0, 1, 1)); }
    if a == OMPA_MEM_INACC_OR_ARG_REF { return attr_int(AK_Memory, me_set(me_set(0, 0, 1), 1, 1)); }
    if a == OMPA_MEM_ARG_OR_INACC_REF { return attr_int(AK_Memory, me_set(me_set(0, 0, 3), 1, 1)); }
    if a == OMPA_MEM_INACC_MOD { return attr_int(AK_Memory, me_set(0, 1, 2)); }
    if a == OMPA_MEM_INACC_OR_ARG { return attr_int(AK_Memory, me_set(me_set(0, 0, 3), 1, 3)); }
    if a == OMPA_ALLOCSIZE_0 { return attr_int(AK_AllocSize, 0xFFFFFFFF); }
    if a == OMPA_ALLOCKIND_ALLOC_UNINIT { return attr_int(AK_AllocKind, 9); }
    if a == OMPA_ALLOCKIND_FREE { return attr_int(AK_AllocKind, 4); }
    if a == OMPA_ALLOC_FAMILY_SHARED { return attr_str("alloc-family", "__kmpc_alloc_shared", true); }
    fatal("internal: openmp-opt: unexpected attribute atom");
    return -1;
}
// The first atom of attribute set `id` in OMP_ATTR_ATOMS (OptimisticAttributes selects the variant)
fn omp_attr_set_start(id: i64) -> i64 { OMP_ATTR_SET_OFFSET[2 * id + (if omp_optimistic_attributes { 1 } else { 0 })] }
fn omp_attr_set_len(id: i64) -> i64 { let s = omp_attr_set_start(id); var n: i64 = 0; while OMP_ATTR_ATOMS[s + n] != OMPA_END { n += 1; } return n; }
// AttributeSet::addAttributes(Ctx, AS) with the atoms of set `id`
fn omp_aset_add_atoms(s0: i32, id: i64) -> i32 {
    var s = s0;
    let st = omp_attr_set_start(id);
    for k in omp_attr_set_len(id) { s = aset_with_any(s, omp_atom_attr(OMP_ATTR_ATOMS[st + k])); }
    return s;
}
// addAttrSet(FnAS, AS, Param): an integer-extension set adds what TargetLibraryInfo::getExtAttrForI32Param /
// Return asks for (nothing on x86-64 or without a triple)
fn omp_add_attr_set(s: i32, id: i64, param: bool) -> i32 {
    let st = omp_attr_set_start(id);
    let n = omp_attr_set_len(id);
    var ext = false;
    for k in n {
        let a = OMP_ATTR_ATOMS[st + k];
        if a == OMPA_SExt || a == OMPA_ZExt { ext = true; }
        if a == OMPA_SIZE_TY_EXT {
            // M.getDataLayout().getIntPtrType(Ctx)->getBitWidth() < 64 ? ZExt : AttributeSet()
            if dl_ptr(0).bits < 64 { ext = true; } else { return s; }
        }
    }
    if ext {
        let t = atr_triple();
        if t.len > 0 && !starts_with(t, "x86_64") && !starts_with(t, "i386") && !starts_with(t, "i686") && !starts_with(t, "x86") {
            omp_fail("integer extension attributes of OpenMP runtime functions for this target");
        }
        return s;
    }
    return omp_aset_add_atoms(s, id);
}
fn omp_add_attributes(r: i64, f: i32) {
    let off = OMP_RTL_ATTRS_OFFSET[r];
    if off < 0 { return; }
    let np = OMP_RTL_ATTRS[off + 2];
    if np > func_nargs(f) { fatal("internal: openmp-opt: more parameter attribute sets than parameters"); }
    fn_set_aset(f, 0, omp_aset_add_atoms(fn_aset(f, 0), OMP_RTL_ATTRS[off]));
    fn_set_aset(f, 1, omp_add_attr_set(fn_aset(f, 1), OMP_RTL_ATTRS[off + 1], false));
    for k in np { fn_set_aset(f, 2 + k, omp_add_attr_set(fn_aset(f, 2 + k), OMP_RTL_ATTRS[off + 3 + k], true)); }
}

// OpenMPIRBuilder::getOrCreateRuntimeFunction: (function type, callee)
fn omp_get_or_create_runtime_function(r: i64) -> i32, i32 {
    let fty = omp_rtl_fn_type(r);
    let f = omp_get_function(OMP_RTL_NAMES[r]);
    if f >= 0 { return fty, f; }
    let nf = ig_new_function(omp_m, fty, LK_EXTERNAL, dl_prog_as);
    module_append_global(nf);
    set_name(nf, OMP_RTL_NAMES[r]);
    func_update_iid(nf);
    globs[glob_of(nf)].cc = 0;   // Config.getRuntimeCC(): CallingConv::C
    if r == OMPRTL___kmpc_fork_call || r == OMPRTL___kmpc_fork_teams { omp_fail("creating a declaration of __kmpc_fork_call / __kmpc_fork_teams (!callback)"); }
    omp_add_attributes(r, nf);
    return fty, nf;
}

// ---------------------------------------------------------------------------------------------
// Source locations and idents (OpenMPIRBuilder::SrcLocStrMap / IdentMap, one per OMPInformationCache)

var omp_srcloc_keys: i32[>..];     // interned location strings
var omp_srcloc_vals: i32[>..];
var omp_ident_src: i32[>..];       // IdentMap: (SrcLocStr, flags key) -> ident
var omp_ident_key: u64[>..];
var omp_ident_val: i32[>..];

fn omp_ptr_cast(v: i32) -> i32 {
    if vals[v].ty == T_PTR { return v; }
    return c_expr(OP_ADDRSPACECAST, T_PTR, [v], 0, 0, -1, -1);
}
// getOrCreateSrcLocStr(StringRef LocStr): (constant, size)
fn omp_get_or_create_src_loc_str(loc: const u8[:]) -> i32, i64 {
    let key = intern(loc);
    for k in omp_srcloc_keys.len { if omp_srcloc_keys[k] == key { return omp_srcloc_vals[k], loc.len; } }
    var els: i32[>..<] = [];
    for b in loc { els.push(c_int(T_I8, b as i64)); }
    els.push(c_int(T_I8, 0));
    let init = c_aggregate(ty_array(T_I8, els.len), els);
    var gv = modules[omp_m].first_gvar;
    while gv >= 0 {
        let g = glob_of(gv);
        if globs[g].is_const != 0 && vals[gv].nops > 0 && op(gv, 0) == init {
            let c = omp_ptr_cast(gv);   // ConstantExpr::getPointerCast(&GV, Int8Ptr)
            omp_srcloc_keys.push(key);
            omp_srcloc_vals.push(c);
            return c, loc.len;
        }
        gv = globs[g].next;
    }
    // Builder.CreateGlobalString(LocStr, "", DefaultGlobalsAddressSpace, &M)
    let ngv = ig_new_gvar(omp_m, vals[init].ty, true, LK_PRIVATE, init, 0, dl_globals_as);
    globs[glob_of(ngv)].unnamed = 2;
    globs[glob_of(ngv)].align = 1;
    module_append_global(ngv);
    omp_srcloc_keys.push(key);
    omp_srcloc_vals.push(ngv);
    return ngv, loc.len;
}
fn omp_get_or_create_default_src_loc_str() -> i32, i64 {
    let c, n = omp_get_or_create_src_loc_str(";unknown;unknown;0;0;;");
    return c, n;
}
let OMP_IDENT_FLAG_KMPC: i64 = 2;
// getOrCreateIdent(SrcLocStr, SrcLocStrSize, LocFlags, Reserve2Flags)
fn omp_get_or_create_ident(src: i32, size: i64, loc_flags0: i64, reserve2: i64) -> i32 {
    let loc_flags = loc_flags0 | OMP_IDENT_FLAG_KMPC;
    let key = ((loc_flags as u64) << 31) | (reserve2 as u64);
    for k in omp_ident_src.len { if omp_ident_src[k] == src && omp_ident_key[k] == key { return omp_ptr_cast(omp_ident_val[k]); } }
    let ity = omp_ident_type();
    let s = omp_ptr_cast(src);
    var els: i32[>..<] = [];
    els.push(c_int(T_I32, 0));
    els.push(c_int(T_I32, loc_flags));
    els.push(c_int(T_I32, reserve2));
    els.push(c_int(T_I32, size));
    els.push(s);
    let init = c_aggregate(ity, els);
    var ident: i32 = -1;
    var gv = modules[omp_m].first_gvar;
    while gv >= 0 {
        let g = glob_of(gv);
        if globs[g].vty == ity && vals[gv].nops > 0 && op(gv, 0) == init { ident = gv; }
        gv = globs[g].next;
    }
    if ident < 0 {
        ident = ig_new_gvar(omp_m, ity, true, LK_PRIVATE, init, 0, dl_globals_as);
        globs[glob_of(ident)].unnamed = 2;
        globs[glob_of(ident)].align = 4;   // Align(8)
        module_append_global(ident);
    }
    omp_ident_src.push(src);
    omp_ident_key.push(key);
    omp_ident_val.push(ident);
    return omp_ptr_cast(ident);
}

// ---------------------------------------------------------------------------------------------
// OMPInformationCache. The UsesMap of a runtime function (DenseMap<Function *, UseVector>) is only looked up:
// omp_rfi_map[r] maps (function + 1) to a pool vector of uses (key 0: users that are not instructions).

var omp_rfi_decl: i32[>..];      // RuntimeFunctionInfo::Declaration (-1)
var omp_rfi_map: u32[>..];       // the UsesMap
var omp_rtf_id: u32 = 0;         // RuntimeFunctionIDMap: function -> runtime function + 1
var omp_rtl_functions: u32 = 0;  // RTLFunctions (M.getFunction results; key 0 is nullptr)
var omp_cgscc_set: u32 = 0;      // the CGSCC set (0 entries: the module pass)
var omp_cgscc_n: i64 = 0;
var omp_post_link = false;       // OpenMPPostLink
var omp_scc: i32[>..];           // OpenMPOpt::SCC
var omp_is_module_pass = false;
var omp_cgscc_c: i32 = -1;

fn omp_rfi_key(f: i32) -> u64 { (f + 1) as u64 }
// getOrCreateUseVector
fn omp_get_or_create_use_vector(r: i64, f: i32) -> i32 {
    let m = omp_rfi_map[r];
    let h = ah_get(m, omp_rfi_key(f), -1) as i32;
    if h >= 0 { return h; }
    let nh = av_new();
    ah_set(m, omp_rfi_key(f), nh as i64);
    return nh;
}
// getUseVector: -1 if there is none
fn omp_get_use_vector(r: i64, f: i32) -> i32 { ah_get(omp_rfi_map[r], omp_rfi_key(f), -1) as i32 }
fn omp_cgscc_contains(f: i32) -> bool { ah_has(omp_cgscc_set, f as u64) }

// collectUses
fn omp_collect_uses(r: i64) -> i64 {
    var n: i64 = 0;
    let d = omp_rfi_decl[r];
    if d < 0 { return n; }
    omp_add_attributes(r, d);
    var u = first_use(d);
    while u >= 0 {
        let usr = uses[u].user;
        if is_inst(usr) {
            let uf = inst_func(usr);
            if omp_cgscc_n == 0 || omp_cgscc_contains(uf) { av_push(omp_get_or_create_use_vector(r, uf), u as i64); n += 1; }
        } else {
            av_push(omp_get_or_create_use_vector(r, -1), u as i64);
            n += 1;
        }
        u = use_next(u);
    }
    return n;
}
// recollectUsesForFunction / recollectUses
fn omp_recollect_uses_for_function(r: i64) { omp_rfi_map[r] = ah_new_map(); omp_collect_uses(r); }
fn omp_recollect_uses() { for r in OMP_RTL_COUNT { omp_recollect_uses_for_function(r); } }

// foreachUse(CB, F): forget the uses for which the callback returns true (UV[Idx] = UV.back(), in reverse order)
fn omp_foreach_use_in<F>(r: i64, f: i32) {
    let uv = omp_get_or_create_use_vector(r, f);
    let mk = at_mark();
    let n = av_len(uv);
    for k in n {
        let u = av_geti(uv, k);
        if F(u, f) { at_stk.push(k); }
    }
    while at_stk.len > mk {
        let idx = at_stk[at_stk.len - 1];
        at_stk.resize(at_stk.len - 1);
        av_set(uv, idx, av_back(uv));
        av_pop(uv);
    }
}
// foreachUse(SCC, CB)
fn omp_foreach_use<F>(r: i64) {
    for k in omp_scc.len { let f = omp_scc[k]; omp_foreach_use_in(r, f) { u, uf => F(u, uf) }; }
}
// OMPInformationCache::foreachUse(F, CB): every use of a function
fn omp_runtime_fns_available(fns: const i64[:]) -> bool {
    if !omp_post_link { return true; }
    for r in fns { let d = omp_rfi_decl[r]; if d < 0 || func_is_decl(d) { return false; } }
    return true;
}
// setCallingConvention: inherit the callee's calling convention
fn omp_set_calling_convention(callee: i32, ci: i32) { if vals[callee].kind == VK_FUNC { insts[inst_of(ci)].cc = globs[glob_of(callee)].cc; } }

// declMatchesRTFTypes
fn omp_decl_matches_rtf_types(f: i32, r: i64) -> bool {
    if f < 0 { return false; }
    let fty = globs[glob_of(f)].vty;
    if ty_fn_ret(fty) != omp_rtl_ret_type(r) { return false; }
    let n = omp_rtl_nargs(r);
    if func_nargs(f) != n { return false; }
    for k in n { if vals[func_arg(f, k)].ty as i32 != omp_rtl_arg_type(r, k) { return false; } }
    return true;
}

fn omp_aset_without(s: i32, kind: i64) -> i32 {
    var xs: i32[>..<] = [];
    for k in aset_n(s) { let x = aset_attr(s, k); if attrs[x].kind as i64 != kind { xs.push(x); } }
    return aset_get(xs);
}

// The OMPInformationCache constructor (initializeRuntimeFunctions; the ICVs are the constant tables of
// gen_omp_kinds.goose). The Attributor's pools must be reset before (atr_reset).
fn omp_info_cache_init(cgscc: const i32[:], post_link: bool) {
    omp_rfi_decl.clear();
    omp_rfi_map.clear();
    for r in OMP_RTL_COUNT { omp_rfi_decl.push(-1); omp_rfi_map.push(ah_new_map()); }
    omp_rtf_id = ah_new_map();
    omp_rtl_functions = ah_new_map();
    omp_cgscc_set = ah_new_map();
    omp_cgscc_n = cgscc.len;
    for f in cgscc { ah_set(omp_cgscc_set, f as u64, 1); }
    omp_post_link = post_link;
    omp_srcloc_keys.clear(); omp_srcloc_vals.clear();
    omp_ident_src.clear(); omp_ident_key.clear(); omp_ident_val.clear();
    // Triple arch nvptx / nvptx64 / amdgpu: Config.IsGPU (the GPU targets are not supported here)
    let t = atr_triple();
    if starts_with(t, "nvptx") || starts_with(t, "amdgcn") || starts_with(t, "r600") { omp_fail("OpenMPOpt for GPU targets"); }
    for r in OMP_RTL_COUNT {
        let f = omp_get_function(OMP_RTL_NAMES[r]);
        ah_set(omp_rtl_functions, (f + 1) as u64, 1);
        if !omp_decl_matches_rtf_types(f, r) { continue; }
        if r == OMPRTL___last { omp_fail("a function named __last (OMPRTL___last)"); }
        ah_set(omp_rtf_id, f as u64, r + 1);
        omp_rfi_decl[r] = f;
        omp_collect_uses(r);
    }
    if omp_is_device() {
        var f = modules[omp_m].first_func;
        while f >= 0 {
            let nm = val_name(f);
            if func_has_fn_attr(f, AK_NoInline) && !func_has_fn_attr(f, AK_OptimizeNone) &&
               (starts_with(nm, "__kmpc") || starts_with(nm, "_ZN4ompx") || starts_with(nm, "omp_")) {
                fn_set_aset(f, 0, omp_aset_without(fn_aset(f, 0), AK_NoInline));
            }
            f = globs[glob_of(f)].next;
        }
    }
}
fn omp_is_rtl_function(f: i32) -> bool { ah_has(omp_rtl_functions, (f + 1) as u64) }

// ---------------------------------------------------------------------------------------------
// OpenMPOpt

// getCallIfRegularCall(Use &U, RFI): r < 0 for no RFI
fn omp_call_if_regular_call_use(u: i32, r: i64) -> i32 {
    let ci = uses[u].user;
    if !is_inst(ci) || iop(ci) != OP_CALL { return -1; }
    if use_op_no(u) != nops(ci) - 1 || cb_nbundles(ci) != 0 { return -1; }
    if r >= 0 && (omp_rfi_decl[r] < 0 || called_function(ci) != omp_rfi_decl[r]) { return -1; }
    return ci;
}
// getCallIfRegularCall(Value &V, RFI)
fn omp_call_if_regular_call(v: i32, r: i64) -> i32 {
    if !is_inst(v) || iop(v) != OP_CALL || cb_nbundles(v) != 0 { return -1; }
    if r >= 0 && (omp_rfi_decl[r] < 0 || called_function(v) != omp_rfi_decl[r]) { return -1; }
    return v;
}

fn omp_remarks_enabled() -> bool { rm_enabled(RK_PASSED, "openmp-opt") || rm_enabled(RK_MISSED, "openmp-opt") || rm_enabled(RK_ANALYSIS, "openmp-opt") }
fn omp_remark(kind: i64) { if rm_enabled(kind, "openmp-opt") { omp_fail("OpenMPOpt remarks"); } }

// OpenMPOpt::run
fn omp_opt_run(is_module_pass: bool) -> bool {
    if omp_scc.len == 0 { return false; }
    var changed = false;
    if is_module_pass {
        if omp_run_attributor(true) { changed = true; }
        omp_recollect_uses();
        if omp_rewrite_device_code_state_machine() { changed = true; }
        if omp_remarks_enabled() { omp_analysis_globalization(); }
    } else {
        if omp_run_attributor(false) { changed = true; }
        omp_recollect_uses();
        if omp_delete_parallel_regions() { changed = true; }
        if omp_hide_memory_transfer_latency { if omp_hide_mem_transfers_latency() { changed = true; } }
        if omp_deduplicate_runtime_calls() { changed = true; }
        if omp_enable_merging {
            if omp_merge_parallel_regions() { omp_deduplicate_runtime_calls(); changed = true; }
        }
    }
    if omp_post_link { if omp_remove_runtime_symbols() { changed = true; } }
    return changed;
}

// runAttributor
fn omp_run_attributor(is_module_pass: bool) -> bool {
    if omp_scc.len == 0 { return false; }
    omp_register_aas(is_module_pass);
    let changed = atr_run();
    // the CallGraphUpdater calls of cleanupIR (reanalyzeFunction) take effect now in the CGSCC pass
    if !is_module_pass { atr_cgscc_update(omp_cgscc_c); }
    if changed {
        // OMPInfoCache.invalidateAnalyses(): FAM->clear()
        var f = modules[omp_m].first_func;
        while f >= 0 { fam_clear(f); f = globs[glob_of(f)].next; }
    }
    return changed;
}

// analysisGlobalization (only with remarks)
fn omp_analysis_globalization() { omp_fail("OpenMPOpt remarks (analysisGlobalization)"); }

// deleteParallelRegions
fn omp_delete_parallel_regions() -> bool {
    let r = OMPRTL___kmpc_fork_call;
    if omp_rfi_decl[r] < 0 { return false; }
    var changed = false;
    omp_foreach_use(r) { u, f =>
        var del = false;
        let ci = omp_call_if_regular_call_use(u, -1);
        if ci >= 0 {
            let fnv = atr_strip_pointer_casts(cb_arg(ci, 2));
            if vals[fnv].kind == VK_FUNC && me_only_reads(fn_memory_effects(fnv)) && func_has_fn_attr(fnv, AK_WillReturn) {
                omp_remark(RK_PASSED);
                inst_erase_from_parent(ci);
                changed = true;
                del = true;
            }
        }
        del
    };
    return changed;
}

// deduplicateRuntimeCalls()
let OMP_DEDUP_IDS: i64[15] = [
    OMPRTL_omp_get_num_threads, OMPRTL_omp_in_parallel, OMPRTL_omp_get_cancellation, OMPRTL_omp_get_supported_active_levels,
    OMPRTL_omp_get_level, OMPRTL_omp_get_ancestor_thread_num, OMPRTL_omp_get_team_size, OMPRTL_omp_get_active_level,
    OMPRTL_omp_in_final, OMPRTL_omp_get_proc_bind, OMPRTL_omp_get_num_places, OMPRTL_omp_get_num_procs,
    OMPRTL_omp_get_place_num, OMPRTL_omp_get_partition_num_places, OMPRTL_omp_get_partition_place_nums];
fn omp_deduplicate_runtime_calls() -> bool {
    var changed = false;
    let gtid_args = av_new();
    omp_collect_global_thread_id_arguments(gtid_args);
    for k in omp_scc.len {
        let f = omp_scc[k];
        for id in OMP_DEDUP_IDS { if omp_deduplicate_runtime_calls_in(f, id, -1) { changed = true; } }
        var gtid_arg: i32 = -1;
        for j in func_nargs(f) { let a = func_arg(f, j); if av_has(gtid_args, a as i64) { gtid_arg = a; break; } }
        if omp_deduplicate_runtime_calls_in(f, OMPRTL___kmpc_global_thread_num, gtid_arg) { changed = true; }
    }
    return changed;
}
// getCombinedIdentFromCallUsesIn (combinedIdentStruct with GlobalOnly)
fn omp_get_combined_ident_from_call_uses_in(r: i64, f: i32) -> i32 {
    var single_choice = true;
    var ident: i32 = -1;
    omp_foreach_use(r) { u, caller =>
        let ci = omp_call_if_regular_call_use(u, r);
        if ci >= 0 && caller == f {
            let next = cb_arg(ci, 0);
            if ident == next { }
            else if is_global(next) { single_choice = ident < 0; ident = next; }
            else { ident = -1; }
        }
        false
    };
    if ident < 0 || !single_choice {
        let loc, size = omp_get_or_create_default_src_loc_str();
        ident = omp_get_or_create_ident(loc, size, 0, 0);
    }
    return ident;
}
// deduplicateRuntimeCalls(F, RFI, ReplVal)
fn omp_deduplicate_runtime_calls_in(f: i32, r: i64, repl0: i32) -> bool {
    var repl = repl0;
    let uv = omp_get_use_vector(r, f);
    let extra: i64 = if repl >= 0 { 1 } else { 0 };
    if uv < 0 || av_len(uv) + extra < 2 { return false; }
    if repl < 0 {
        if func_is_decl(f) { return false; }
        dt_get(f, DT_DOM);
        var ip: i32 = -1;
        for k in av_len(uv) {
            let ci = omp_call_if_regular_call_use(av_geti(uv, k), r);
            if ci < 0 { continue; }
            if ip >= 0 { dt_get(f, DT_DOM); ip = ct_ncd_inst(ip, ci); } else { ip = ci; }
            if !omp_can_be_moved(ci) { continue; }
            if repl < 0 { repl = ci; }
        }
        if repl < 0 { return false; }
        if repl != ip { inst_move_before(repl, ip); }
    }
    if is_inst(repl) && is_callbase(repl) {
        if cb_nargs(repl) > 0 && vals[cb_arg(repl, 0)].ty as i32 == T_PTR {
            let ident = omp_get_combined_ident_from_call_uses_in(r, f);
            set_op(repl, 0, ident);
        }
    }
    var changed = false;
    omp_foreach_use(r) { u, caller =>
        var del = false;
        let ci = omp_call_if_regular_call_use(u, r);
        if ci >= 0 && ci != repl && caller == f {
            omp_remark(RK_PASSED);
            rauw(ci, repl);
            inst_erase_from_parent(ci);
            changed = true;
            del = true;
        }
        del
    };
    return changed;
}
// CanBeMoved
fn omp_can_be_moved(cb: i32) -> bool {
    let n = cb_nargs(cb);
    if n == 0 { return true; }
    if vals[cb_arg(cb, 0)].ty as i32 != T_PTR { return false; }   // IdentPtr
    for k in 1..n { if is_inst(cb_arg(cb, k)) { return false; } }
    return true;
}

// collectGlobalThreadIdArguments (gtid_args: a pool set vector)
fn omp_call_arg_op_is_gtid(f: i32, argno: i64, ref_ci: i32, gtid_args: i32) -> bool {
    if !gv_has_local_linkage(f) { return false; }
    var u = first_use(f);
    while u >= 0 {
        let ci = omp_call_if_regular_call_use(u, -1);
        u = use_next(u);
        if ci >= 0 {
            if argno >= cb_nargs(ci) { omp_fail("a global thread id argument beyond the arguments of a call"); }
            let a = cb_arg(ci, argno);
            if ci == ref_ci || av_has(gtid_args, a as i64) || omp_call_if_regular_call(a, OMPRTL___kmpc_global_thread_num) >= 0 { continue; }
        }
        return false;
    }
    return true;
}
fn omp_add_user_args(gtid: i32, gtid_args: i32) {
    var u = first_use(gtid);
    while u >= 0 {
        let ci = uses[u].user;
        let opno = use_op_no(u);
        u = use_next(u);
        if !is_inst(ci) || iop(ci) != OP_CALL { continue; }
        if opno >= cb_nargs(ci) { continue; }   // isArgOperand
        let callee = called_function(ci);
        if callee < 0 { continue; }
        if !omp_call_arg_op_is_gtid(callee, opno, ci, gtid_args) { continue; }
        if opno >= func_nargs(callee) { omp_fail("a global thread id passed as a variadic argument"); }
        av_insert(gtid_args, func_arg(callee, opno) as i64);
    }
}
fn omp_collect_global_thread_id_arguments(gtid_args: i32) {
    let r = OMPRTL___kmpc_global_thread_num;
    omp_foreach_use(r) { u, f =>
        let ci = omp_call_if_regular_call_use(u, r);
        if ci >= 0 { omp_add_user_args(ci, gtid_args); }
        false
    };
    var k: i64 = 0;
    while k < av_len(gtid_args) { omp_add_user_args(av_geti(gtid_args, k), gtid_args); k += 1; }
}

// removeRuntimeSymbols
fn omp_remove_runtime_symbols() -> bool {
    let gv = symtab_lookup(modules[omp_m].symtab, intern("__llvm_rpc_client"));
    if gv < 0 || vals[gv].kind != VK_GVAR { return false; }
    if first_use(gv) >= 0 { return false; }
    ig_rauw(gv, c_poison(vals[gv].ty as i32));
    ig_erase_global(gv, false);
    return true;
}

// ---------------------------------------------------------------------------------------------
// hideMemTransfersLatency

let OA_DEVICE_ID_ARG_NUM: i64 = 1;
let OA_BASE_PTRS_ARG_NUM: i64 = 3;
let OA_PTRS_ARG_NUM: i64 = 4;
let OA_SIZES_ARG_NUM: i64 = 5;
// OffloadArray::initialize / getValues / isFilled (only success matters: the values are LLVM_DEBUG output)
fn omp_offload_array_initialize(array: i32, before: i32) -> bool {
    let at = insts[inst_of(array)].ty2;
    let cnt = op(array, 0);
    if vals[cnt].kind != VK_CINT || dl_ty_scalable(at) { return false; }   // getAllocationSize
    let size = dl_alloc_size(at) * (cint_lo(cnt) as i64);
    let psz = dl_ptr(0).bits / 8;
    let nv = size / psz;
    let bb = inst_parent(array);
    if bb != inst_parent(before) { return false; }
    let filled = av_new();
    for k in nv { av_push(filled, 0); }
    var x = block_first(bb);
    while x >= 0 && x != before {
        if iop(x) == OP_STORE {
            let dst, off = ds_base_offset(op(x, 1));
            if dst == array {
                let idx = off / psz;
                if idx >= 0 && idx < nv { av_set(filled, idx, 1); }
            }
        }
        x = inst_next(x);
    }
    for k in nv { if av_get(filled, k) == 0 { return false; } }
    return true;
}
fn omp_is_alloca(v: i32) -> bool { is_inst(v) && iop(v) == OP_ALLOCA }
// getValuesInOffloadArrays
fn omp_get_values_in_offload_arrays(rc: i32) -> bool {
    var v = get_underlying_object(cb_arg(rc, OA_BASE_PTRS_ARG_NUM), 6);
    if !omp_is_alloca(v) || !omp_offload_array_initialize(v, rc) { return false; }
    v = get_underlying_object(cb_arg(rc, OA_PTRS_ARG_NUM), 6);
    if !omp_is_alloca(v) || !omp_offload_array_initialize(v, rc) { return false; }
    v = get_underlying_object(cb_arg(rc, OA_SIZES_ARG_NUM), 6);
    if is_global(v) { return is_constant(v); }
    if !omp_is_alloca(v) || !omp_offload_array_initialize(v, rc) { return false; }
    return true;
}
// canBeMovedDownwards
fn omp_can_be_moved_downwards(rc: i32) -> i32 {
    var cur = inst_next(rc);
    var worth = false;
    while cur >= 0 {
        if inst_may_have_side_effects(cur) || inst_may_read_memory(cur) {
            if worth { return cur; }
            return -1;
        }
        worth = true;
        cur = inst_next(cur);
    }
    return block_terminator(inst_parent(rc));
}
// splitTargetDataBeginRTC
fn omp_split_target_data_begin_rtc(rc: i32, wait_point: i32) -> bool {
    let f = inst_func(rc);
    let entry = func_entry(f);
    let aty = omp_async_info_type();
    let ip = ic::first_non_phi_or_dbg_or_alloca(entry);
    var cnt: i32[1] = [c_int(T_I32, 1)];
    let al = create_inst(OP_ALLOCA, ty_ptr(dl_alloca_addr_space), cnt[..]);
    insts[inst_of(al)].ty2 = aty;
    insts[inst_of(al)].align = (log2_exact(dl_align(aty, false)) + 1) as u8;
    insts[inst_of(al)].as_ = dl_alloca_addr_space as i32;
    // IRBuilder::SetInsertPoint(&Entry, It) also sets the debug location of It
    if ip >= 0 { inst_insert_before(al, ip); } else { block_append_inst(entry, al); }
    if ip >= 0 { inst_set_md(al, MDK_DBG, inst_get_md(ip, MDK_DBG)); }
    set_name(al, "handle");
    var handle = al;
    if vals[al].ty as i32 != T_PTR {
        let one: i32[1] = [al];
        let c = create_inst(OP_ADDRSPACECAST, T_PTR, one[..]);
        inst_insert_after(c, al);
        if ip >= 0 { inst_set_md(c, MDK_DBG, inst_get_md(ip, MDK_DBG)); }
        handle = c;
    }
    let ity, issue = omp_get_or_create_runtime_function(OMPRTL___tgt_target_data_begin_mapper_issue);
    var opsv: i32[>..<] = [];
    for k in cb_nargs(rc) { opsv.push(cb_arg(rc, k)); }
    opsv.push(handle);
    opsv.push(issue);
    let ics = create_inst(OP_CALL, ty_fn_ret(ity), opsv);
    insts[inst_of(ics)].ty2 = ity;
    inst_insert_before(ics, rc);
    omp_set_calling_convention(issue, ics);
    inst_erase_from_parent(rc);
    let wty, wait = omp_get_or_create_runtime_function(OMPRTL___tgt_target_data_begin_mapper_wait);
    var wops: i32[>..<] = [];
    wops.push(cb_arg(ics, OA_DEVICE_ID_ARG_NUM));
    wops.push(handle);
    wops.push(wait);
    let wcs = create_inst(OP_CALL, ty_fn_ret(wty), wops);
    insts[inst_of(wcs)].ty2 = wty;
    inst_insert_before(wcs, wait_point);
    omp_set_calling_convention(wait, wcs);
    return true;
}
fn omp_hide_mem_transfers_latency() -> bool {
    let r = OMPRTL___tgt_target_data_begin_mapper;
    var changed = false;
    let need: i64[2] = [OMPRTL___tgt_target_data_begin_mapper_issue, OMPRTL___tgt_target_data_begin_mapper_wait];
    if omp_runtime_fns_available(need[..]) {
        omp_foreach_use(r) { u, f =>
            var split = false;
            let rc = omp_call_if_regular_call_use(u, r);
            if rc >= 0 && omp_get_values_in_offload_arrays(rc) {
                let wp = omp_can_be_moved_downwards(rc);
                if wp >= 0 { split = omp_split_target_data_begin_rtc(rc, wp); }
            }
            if split { changed = true; }
            split
        };
    }
    return changed;
}

// ---------------------------------------------------------------------------------------------
// Device code (not ported yet: fails loudly)

// getUniqueKernelFor (UniqueKernelMap: function -> kernel + 2, 1 for nullptr; a recursion sees the cached nullptr)
var omp_unique_kernel_map: u32 = 0;
recursive fn omp_get_unique_kernel_for(f: i32) -> i32 {
    if omp_cgscc_n > 0 && !omp_cgscc_contains(f) { return -1; }
    let c = ah_get(omp_unique_kernel_map, f as u64, 0);
    if c >= 2 { return (c - 2) as i32; }
    if c == 1 { return -1; }   // the cached optional holds nullptr (set before the uses are visited)
    if omp_is_kernel(f) { ah_set(omp_unique_kernel_map, f as u64, (f + 2) as i64); return f; }
    ah_set(omp_unique_kernel_map, f as u64, 1);
    if !gv_has_local_linkage(f) { omp_remark(RK_ANALYSIS); return -1; }
    // PotentialKernels (a SmallPtrSet: only its size and single element are used)
    let pk = av_new();
    var u = first_use(f);
    while u >= 0 {
        let usr = uses[u].user;
        let opno = use_op_no(u);
        u = use_next(u);
        var k: i32 = -1;
        if is_inst(usr) && iop(usr) == OP_ICMP {
            let p = insts[inst_of(usr)].pred as i64;
            if p == 32 || p == 33 { k = omp_get_unique_kernel_for(inst_func(usr)); }
        } else if is_inst(usr) && is_callbase(usr) {
            if opno == nops(usr) - 1 { k = omp_get_unique_kernel_for(inst_func(usr)); }
            else if omp_call_if_regular_call(usr, OMPRTL___kmpc_parallel_60) >= 0 { k = omp_get_unique_kernel_for(inst_func(usr)); }
        }
        av_insert(pk, k as i64);
    }
    var kk: i32 = -1;
    if av_len(pk) == 1 { kk = av_geti(pk, 0); }
    ah_set(omp_unique_kernel_map, f as u64, if kk >= 0 { (kk + 2) as i64 } else { 1 });
    return kk;
}

// rewriteDeviceCodeStateMachine
fn omp_rewrite_device_code_state_machine() -> bool {
    let pr = OMPRTL___kmpc_parallel_60;
    var changed = false;
    if omp_rfi_decl[pr] < 0 { return changed; }
    if omp_disable_state_machine_rewrite { return changed; }
    for si in omp_scc.len {
        let f = omp_scc[si];
        var unknown_use = false;
        var kp_use = false;
        var ndirect: i64 = 0;
        let to_replace = av_new();
        var u = first_use(f);
        while u >= 0 {
            let usr = uses[u].user;
            let opno = use_op_no(u);
            let cu = u;
            u = use_next(u);
            if is_inst(usr) && is_callbase(usr) && opno == nops(usr) - 1 { ndirect += 1; continue; }
            if is_inst(usr) && iop(usr) == OP_ICMP { av_push(to_replace, cu as i64); continue; }
            let ci = omp_call_if_regular_call(usr, pr);
            if !kp_use && ci >= 0 && opno == 6 { kp_use = true; av_push(to_replace, cu as i64); continue; }
            unknown_use = true;
        }
        if !kp_use { continue; }
        if unknown_use || ndirect != 1 || av_len(to_replace) > 2 { omp_remark(RK_ANALYSIS); continue; }
        let k = omp_get_unique_kernel_for(f);
        if k < 0 { omp_remark(RK_ANALYSIS); continue; }
        // new GlobalVariable(M, i8, constant, private, undef, F->getName() + ".ID")
        let id = ig_new_gvar(omp_m, T_I8, true, LK_PRIVATE, c_undef(T_I8), 0, 0);
        module_append_global(id);
        var nm: u8[>..] = [];
        nm.append(val_name(f));
        nm.append(".ID");
        set_name(id, nm);
        for j in av_len(to_replace) {
            let x = av_geti(to_replace, j);
            let t = vals[uses[x].val].ty as i32;
            var c = id;
            if vals[id].ty as i32 != t { c = c_expr(OP_ADDRSPACECAST, t, [id], 0, 0, -1, -1); }
            use_set(x, c);
        }
        changed = true;
    }
    return changed;
}
// mergeParallelRegions
fn omp_merge_parallel_regions() -> bool {
    if omp_rfi_decl[OMPRTL___kmpc_fork_call] < 0 { return false; }
    omp_fail("-openmp-opt-enable-merging (mergeParallelRegions)");
    return false;
}

// ---------------------------------------------------------------------------------------------
// The passes

// The AttributorConfig of both passes
fn omp_configure_attributor(fns: const i32[:], is_module_pass: bool) {
    atr_reset(fns, is_module_pass, false, false);
    at_default_init_live_internals = false;
    at_rewrite_signatures = false;
    at_delete_fns = true;
    at_max_iterations = if omp_is_device() { omp_max_iterations } else { 32 };
    at_omp_init_callback = true;
    at_ipo_amendable_kernels = is_module_pass;
    if atr_is_closed_world() { atr_not_ported("-attributor-assume-closed-world"); }
}

// OpenMPOptPass::run
fn openmp_opt_module_run(m: i32, post_link: bool) -> u32 {
    if !omp_contains_openmp(m) { return PA_ALL; }
    omp_read_options();
    if omp_opt_disable { return PA_ALL; }
    omp_m = m;
    omp_collect_device_kernels();
    var changed = false;
    var internalized: i32[>..] = [];
    if omp_is_device() {
        var fs: i32[>..] = [];
        var f = modules[m].first_func;
        while f >= 0 {
            if !func_is_decl(f) && !omp_is_device_kernel(f) && first_use(f) >= 0 && !omp_disable_internalization {
                if !gv_has_local_linkage(f) && !gv_interposable_linkage(f) { fs.push(f); }
                else if !gv_has_local_linkage(f) && !func_has_fn_attr(f, AK_Cold) { omp_remark(RK_ANALYSIS); }
            }
            f = globs[glob_of(f)].next;
        }
        omp_internalize_functions(fs);
        for x in fs { internalized.push(x); }
        changed = true;   // internalizeFunctions returns true for an empty set
    }
    var fns: i32[>..] = [];
    var f = modules[m].first_func;
    while f >= 0 {
        var was = false;
        for x in internalized { if x == f { was = true; } }
        if !func_is_decl(f) && !was { fns.push(f); }
        f = globs[glob_of(f)].next;
    }
    if fns.len == 0 { return if changed { PA_NONE } else { PA_ALL }; }
    omp_configure_attributor(fns, true);
    omp_info_cache_init([], post_link);
    omp_scc.clear();
    for x in fns { omp_scc.push(x); }
    omp_is_module_pass = true;
    omp_unique_kernel_map = ah_new_map();
    if omp_opt_run(true) { changed = true; }
    if omp_inline_device && omp_is_device() {
        var g = modules[m].first_func;
        while g >= 0 {
            if !func_is_decl(g) && !omp_is_device_kernel(g) && !func_has_fn_attr(g, AK_NoInline) && !func_has_fn_attr(g, AK_AlwaysInline) {
                fn_add_attr(g, 0, attr_enum(AK_AlwaysInline));
            }
            g = globs[glob_of(g)].next;
        }
    }
    atr_finish_deleted_functions();   // the CallGraphUpdater's destructor
    at_omp_init_callback = false;
    at_ipo_amendable_kernels = false;
    return if changed { PA_NONE } else { PA_ALL };
}

// OpenMPOptCGSCCPass::run
fn openmp_opt_cgscc_run(c: i32, post_link: bool) -> u32 {
    let n = lcg_scc_size(c);
    if n == 0 { return PA_ALL; }
    let m = globs[glob_of(lcg_fn(lcg_scc_node(c, 0)))].module;
    if !omp_contains_openmp(m) { return PA_ALL; }
    omp_read_options();
    if omp_opt_disable { return PA_ALL; }
    omp_m = m;
    omp_collect_device_kernels();
    var fns: i32[>..] = [];
    for k in n { fns.push(lcg_fn(lcg_scc_node(c, k))); }
    omp_configure_attributor(fns, false);
    omp_info_cache_init(fns, post_link);
    omp_scc.clear();
    for x in fns { omp_scc.push(x); }
    omp_is_module_pass = false;
    omp_unique_kernel_map = ah_new_map();
    omp_cgscc_c = c;
    let changed = omp_opt_run(false);
    at_omp_init_callback = false;
    at_ipo_amendable_kernels = false;
    return if changed { PA_NONE } else { PA_ALL };
}

// Attributor::internalizeFunctions(FnSet, FnMap)
fn omp_internalize_functions(fs: const i32[:]) {
    var copies: i32[>..] = [];
    for f in fs {
        let g = glob_of(f);
        let fty = globs[g].vty;
        var b = func_first_block(f);
        while b >= 0 { if sc_block_address_taken_cor(b) { omp_fail("internalizing a function whose block addresses are taken"); } b = block_next(b); }
        let nf = ig_new_function(globs[g].module, fty, gv_linkage(f), ptr_as(vals[f].ty));
        cl_vm = vmm_new_tracking();
        cl_returns.clear();
        for k in func_nargs(f) {
            let a = func_arg(f, k);
            let na = func_arg(nf, k);
            if vals[a].name >= 0 { var nm: u8[>..] = []; nm.append(sbytes(vals[a].name)); set_name(na, nm); }
            vmm_set(cl_vm, a, na);
        }
        cl_clone_function_into(nf, f);
        globs[glob_of(nf)].vis = 0;
        ig_set_linkage(nf, LK_PRIVATE);
        ig_insert_global_before(nf, f);
        var nm: u8[>..] = [];
        nm.append(val_name(f));
        nm.append(".internalized");
        set_name(nf, nm);
        globs[glob_of(nf)].dso_local = 1;
        copies.push(nf);
    }
    for k in fs.len {
        let f = fs[k];
        var us: i32[>..<] = [];
        var u = first_use(f);
        while u >= 0 {
            let usr = uses[u].user;
            if is_inst(usr) && is_callbase(usr) {
                let caller = inst_func(usr);
                var orig = false;
                for x in fs { if x == caller { orig = true; } }
                if !orig { us.push(u); }
            }
            u = use_next(u);
        }
        for x in us { use_set(x, copies[k]); }
    }
}
