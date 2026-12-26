// dfsan: port of llvm/lib/Transforms/Instrumentation/DataFlowSanitizer.cpp, the module-facing half: the
// -dfsan-* cl::opts, DFSanABIList (a SpecialCaseList, special_case_list.goose), DataFlowSanitizer::initializeModule
// (the memory maps), initializeRuntimeFunctions / initializeCallbackFunctions, getShadowTy / getZeroShadow /
// isZeroShadow, LibAtomicFunction, addGlobalNameSuffix (with the module asm .symver rewrite),
// buildExternWeakCheckIfNeeded, buildWrapperFunction, runImpl and DataFlowSanitizerPass::run.
// DFSanFunction and DFSanVisitor are dfsan_fn.goose.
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
import ipo_args;
import build_libcalls;
import sancov;
import tsan;
import nsan;
import gcov;
import asan_common;
import asan;
import msan;
import msan_core;
import printer;
import lcg;
import passmgr;
import analyses;
import parser;
import autoupgrade;
import special_case_list;
import dfsan_fn;

fn dfs_fail(what: const u8[:]) { fatal(str("opt: dfsan: ", what, " is not supported by the Goose opt")); }

let DFS_SHADOW_TLS_ALIGN: i64 = 2;
let DFS_MIN_ORIGIN_ALIGN: i64 = 4;
let DFS_ARG_TLS_SIZE: i64 = 800;
let DFS_RETVAL_TLS_SIZE: i64 = 800;
let DFS_ORIGIN_BYTES: i64 = 4;
let DFS_NUM_ARG_ORIGINS: i64 = 200;   // ArgTLSSize / OriginWidthBytes

// ---------------------------------------------------------------------------------------------
// cl::opts

var dfs_cl_preserve_alignment: bool = false;
var dfs_cl_ptr_on_load: bool = true;
var dfs_cl_ptr_on_store: bool = false;
var dfs_cl_offset_on_gep: bool = true;
var dfs_cl_debug_nonzero: bool = false;
var dfs_cl_event_callbacks: bool = false;
var dfs_cl_conditional_callbacks: bool = false;
var dfs_cl_reaches_callbacks: bool = false;
var dfs_cl_track_select: bool = true;
var dfs_cl_call_threshold: i64 = 3500;
var dfs_cl_track_origins: i64 = 0;
var dfs_cl_ignore_personality: bool = false;
var dfs_cl_name_suffix: bool = true;
var dfs_abilist_files: i32[>..<];
var dfs_lookup_tables: i32[>..<];

fn dfs_read_options() {
    dfs_cl_preserve_alignment = flag_bool("dfsan-preserve-alignment", false);
    dfs_cl_ptr_on_load = flag_bool("dfsan-combine-pointer-labels-on-load", true);
    dfs_cl_ptr_on_store = flag_bool("dfsan-combine-pointer-labels-on-store", false);
    dfs_cl_offset_on_gep = flag_bool("dfsan-combine-offset-labels-on-gep", true);
    dfs_cl_debug_nonzero = flag_bool("dfsan-debug-nonzero-labels", false);
    dfs_cl_event_callbacks = flag_bool("dfsan-event-callbacks", false);
    dfs_cl_conditional_callbacks = flag_bool("dfsan-conditional-callbacks", false);
    dfs_cl_reaches_callbacks = flag_bool("dfsan-reaches-function-callbacks", false);
    dfs_cl_track_select = flag_bool("dfsan-track-select-control-flow", true);
    dfs_cl_call_threshold = flag_int("dfsan-instrument-with-call-threshold", 3500);
    dfs_cl_track_origins = flag_int("dfsan-track-origins", 0);
    dfs_cl_ignore_personality = flag_bool("dfsan-ignore-personality-routine", false);
    dfs_cl_name_suffix = flag_bool("dfsan-add-global-name-suffix", true);
    dfs_abilist_files.clear();
    dfs_lookup_tables.clear();
    for f in cl_flags {
        if flag_is(f, "dfsan-abilist") { dfs_abilist_files.push(f.value); }
        if flag_is(f, "dfsan-combine-taint-lookup-table") { dfs_lookup_tables.push(f.value); }
    }
}

// ---------------------------------------------------------------------------------------------
// DataFlowSanitizer state

var dfs_m: i32 = -1;
var dfs_track: bool = false;          // shouldTrackOrigins()
var dfs_intptr: i32 = -1;
var dfs_and_mask: u64 = 0;
var dfs_xor_mask: u64 = 0;
var dfs_shadow_base: u64 = 0;
var dfs_origin_base: u64 = 0;
var dfs_zero_shadow_c: i32 = -1;      // ZeroPrimitiveShadow
var dfs_zero_origin: i32 = -1;
var dfs_cold_weights: i32 = -1;
var dfs_origin_store_weights: i32 = -1;
var dfs_arg_tls: i32 = -1;
var dfs_retval_tls: i32 = -1;
var dfs_arg_origin_tls: i32 = -1;
var dfs_arg_origin_tls_ty: i32 = -1;
var dfs_retval_origin_tls: i32 = -1;
var dfs_scratch: i32[>..<];

var dfs_union_load_fn: AsnCallee;
var dfs_load_label_and_origin_fn: AsnCallee;
var dfs_unimplemented_fn: AsnCallee;
var dfs_extern_weak_null_fn: AsnCallee;
var dfs_set_label_fn: AsnCallee;
var dfs_nonzero_label_fn: AsnCallee;
var dfs_vararg_wrapper_fn: AsnCallee;
var dfs_load_callback_fn: AsnCallee;
var dfs_store_callback_fn: AsnCallee;
var dfs_mem_transfer_callback_fn: AsnCallee;
var dfs_conditional_callback_fn: AsnCallee;
var dfs_conditional_callback_origin_fn: AsnCallee;
var dfs_reaches_callback_fn: AsnCallee;
var dfs_reaches_callback_origin_fn: AsnCallee;
var dfs_cmp_callback_fn: AsnCallee;
var dfs_chain_origin_fn: AsnCallee;
var dfs_chain_origin_if_tainted_fn: AsnCallee;
var dfs_mem_origin_transfer_fn: AsnCallee;
var dfs_mem_shadow_origin_transfer_fn: AsnCallee;
var dfs_mem_shadow_origin_cond_exchange_fn: AsnCallee;
var dfs_maybe_store_origin_fn: AsnCallee;
var dfs_runtime_fns: i32[>..<];
// UnwrappedFnMap: wrapper (or F itself) -> F
var dfs_unwrapped_key: i32[>..<];
var dfs_unwrapped_val: i32[>..<];

fn dfs_unwrapped(v: i32) -> i32 {
    for k in dfs_unwrapped_key.len { if dfs_unwrapped_key[k] == v { return dfs_unwrapped_val[k]; } }
    return -1;
}
fn dfs_set_unwrapped(k0: i32, v: i32) {
    for k in dfs_unwrapped_key.len { if dfs_unwrapped_key[k] == k0 { dfs_unwrapped_val[k] = v; return; } }
    dfs_unwrapped_key.push(k0);
    dfs_unwrapped_val.push(v);
}

// ---------------------------------------------------------------------------------------------
// DFSanABIList

// getGlobalTypeString
fn dfs_global_type_string(g: i32) -> const u8[:] {
    let t = globs[glob_of(g)].vty;
    if types[t].kind == TK_STRUCT && types[t].name >= 0 { return sbytes(types[t].name); }
    return "<unknown type>";
}
fn dfs_abi_in_module(cat: const u8[:]) -> bool { scl_in_section("dataflow", "src", module_identifier(dfs_m), cat) }
fn dfs_abi_in_fn(f: i32, cat: const u8[:]) -> bool {
    return dfs_abi_in_module(cat) || scl_in_section("dataflow", "fun", val_name(f), cat);
}
fn dfs_abi_in_alias(ga: i32, cat: const u8[:]) -> bool {
    if dfs_abi_in_module(cat) { return true; }
    if types[globs[glob_of(ga)].vty].kind == TK_FUNC { return scl_in_section("dataflow", "fun", val_name(ga), cat); }
    return scl_in_section("dataflow", "global", val_name(ga), cat) || scl_in_section("dataflow", "type", dfs_global_type_string(ga), cat);
}
fn dfs_is_instrumented(f: i32) -> bool {
    if vals[f].kind == VK_ALIAS { return !dfs_abi_in_alias(f, "uninstrumented"); }
    return !dfs_abi_in_fn(f, "uninstrumented");
}
fn dfs_is_force_zero(f: i32) -> bool { dfs_abi_in_fn(f, "force_zero_labels") }
let DFS_WK_WARNING = 0;
let DFS_WK_DISCARD = 1;
let DFS_WK_FUNCTIONAL = 2;
let DFS_WK_CUSTOM = 3;
fn dfs_wrapper_kind(f: i32) -> i64 {
    if dfs_abi_in_fn(f, "functional") { return DFS_WK_FUNCTIONAL; }
    if dfs_abi_in_fn(f, "discard") { return DFS_WK_DISCARD; }
    if dfs_abi_in_fn(f, "custom") { return DFS_WK_CUSTOM; }
    return DFS_WK_WARNING;
}

// ---------------------------------------------------------------------------------------------
// Shadow types

recursive fn dfs_shadow_ty(t: i32) -> i32 {
    if !msn_is_sized(t) { return T_I8; }
    let k = types[t].kind;
    if k == TK_ARRAY { return ty_array(dfs_shadow_ty(types[t].a), types[t].cnt); }
    if k == TK_STRUCT {
        let mark = dfs_scratch.len;
        for i in types[t].cnt { let e = dfs_shadow_ty(ty_field(t, i)); dfs_scratch.push(e); }
        let at = ints.len as i32;
        for j in mark..dfs_scratch.len { ints.push(dfs_scratch[j]); }
        dfs_scratch.resize(mark, -1);
        return ty_struct_run(at, types[t].cnt, false);
    }
    return T_I8;
}
fn dfs_is_agg_ty(t: i32) -> bool { ty_is_aggregate(t) }
// getZeroShadow(OrigTy)
fn dfs_zero_shadow_ty(t: i32) -> i32 {
    if !dfs_is_agg_ty(t) { return dfs_zero_shadow_c; }
    return c_null(dfs_shadow_ty(t));
}
fn dfs_zero_shadow(v: i32) -> i32 { dfs_zero_shadow_ty(vals[v].ty) }
// isZeroShadow
fn dfs_is_zero_shadow(v: i32) -> bool {
    if !dfs_is_agg_ty(vals[v].ty) { return vals[v].kind == VK_CINT && cint_is_zero(v); }
    return vals[v].kind == VK_AGGZERO;
}
fn dfs_has_load_size_for_fast_path(size: i64) -> bool { size % 8 == 0 || size == 4 }

// ---------------------------------------------------------------------------------------------
// initializeModule / the runtime functions

fn dfs_set_map(a: u64, x: u64, s: u64, o: u64) { dfs_and_mask = a; dfs_xor_mask = x; dfs_shadow_base = s; dfs_origin_base = o; }

fn dfs_initialize_module(m: i32) {
    dfs_m = m;
    let tt = triple_parse(tli_triple_str(m));
    if tt.os != TOS_Linux { fatal("LLVM ERROR: unsupported operating system"); }
    let arch = tt.arch;
    if arch == TA_aarch64 { dfs_set_map(0, 0x0B00000000000, 0, 0x0200000000000); }
    else if arch == TA_x86_64 { dfs_set_map(0, 0x500000000000, 0, 0x100000000000); }
    else if arch == TA_loongarch64 { dfs_set_map(0, 0x500000000000, 0, 0x100000000000); }
    else if arch == TA_systemz { dfs_set_map(0xC00000000000, 0, 0x080000000000, 0x1C0000000000); }
    else { fatal("LLVM ERROR: unsupported architecture"); }
    dfs_intptr = ty_int(dl_ptr(0).bits);
    dfs_zero_shadow_c = c_int(T_I8, 0);
    dfs_zero_origin = c_int(T_I32, 0);
    dfs_cold_weights = asn_unlikely_bw();
    dfs_origin_store_weights = asn_unlikely_bw();
}

fn dfs_callee(name: const u8[:], ret: i32, ps: const i32[:], al: i32) -> AsnCallee { asn_insert_fn(name, ret, ps, al) }

// an AttributeList: fn nounwind memory(read) (ro), ret zeroext, zeroext on the parameters listed
fn dfs_al(ro: bool, ret_zext: bool, zparams: const i64[:]) -> i32 {
    let z = aset_get([attr_enum(AK_ZExt)]);
    var sets: i32[>..<] = [];
    if ro {
        let nu = attr_enum(AK_NoUnwind);
        let me = attr_int(AK_Memory, me_all(MR_REF));
        sets.push(aset_get([nu, me]));
    } else { sets.push(0); }
    sets.push(if ret_zext { z } else { 0 });
    var n: i64 = 0;
    for k in zparams { if k + 1 > n { n = k + 1; } }
    for j in n {
        var s: i32 = 0;
        for k in zparams { if k == j { s = z; } }
        sets.push(s);
    }
    return alist_get(sets);
}

// initializeCallbackFunctions
fn dfs_initialize_callback_functions() {
    let p = T_PTR;
    let ip = dfs_intptr;
    let z0: i64[1] = [0];
    let none: i64[0] = [];
    let a = dfs_al(false, false, z0[..]);
    dfs_load_callback_fn = dfs_callee("__dfsan_load_callback", T_VOID, [T_I8, p], a);
    dfs_store_callback_fn = dfs_callee("__dfsan_store_callback", T_VOID, [T_I8, p], a);
    dfs_mem_transfer_callback_fn = dfs_callee("__dfsan_mem_transfer_callback", T_VOID, [p, ip], 0);
    dfs_cmp_callback_fn = dfs_callee("__dfsan_cmp_callback", T_VOID, [T_I8], a);
    dfs_conditional_callback_fn = dfs_callee("__dfsan_conditional_callback", T_VOID, [T_I8], a);
    dfs_conditional_callback_origin_fn = dfs_callee("__dfsan_conditional_callback_origin", T_VOID, [T_I8, T_I32], a);
    dfs_reaches_callback_fn = dfs_callee("__dfsan_reaches_function_callback", T_VOID, [T_I8, p, T_I32, p], a);
    dfs_reaches_callback_origin_fn = dfs_callee("__dfsan_reaches_function_callback_origin", T_VOID, [T_I8, T_I32, p, T_I32, p], a);
}

fn dfs_push_runtime(c: AsnCallee) { dfs_runtime_fns.push(strip_pointer_casts(c.f)); }

// initializeRuntimeFunctions
fn dfs_initialize_runtime_functions() {
    let p = T_PTR;
    let ip = dfs_intptr;
    let none: i64[0] = [];
    let z01: i64[2] = [0, 1];
    let z0: i64[1] = [0];
    let z03: i64[2] = [0, 3];
    let ro = dfs_al(true, true, none[..]);
    dfs_union_load_fn = dfs_callee("__dfsan_union_load", T_I8, [p, ip], ro);
    dfs_load_label_and_origin_fn = dfs_callee("__dfsan_load_label_and_origin", T_I64, [p, ip], ro);
    dfs_unimplemented_fn = dfs_callee("__dfsan_unimplemented", T_VOID, [p], 0);
    dfs_extern_weak_null_fn = dfs_callee("__dfsan_wrapper_extern_weak_null", T_VOID, [p, p], 0);
    let sl = dfs_al(false, false, z01[..]);
    dfs_set_label_fn = dfs_callee("__dfsan_set_label", T_VOID, [T_I8, T_I32, p, ip], sl);
    let noargs: i32[0] = [];
    dfs_nonzero_label_fn = dfs_callee("__dfsan_nonzero_label", T_VOID, noargs[..], 0);
    dfs_vararg_wrapper_fn = dfs_callee("__dfsan_vararg_wrapper", T_VOID, [p], 0);
    let co = dfs_al(false, true, z0[..]);
    dfs_chain_origin_fn = dfs_callee("__dfsan_chain_origin", T_I32, [T_I32], co);
    let cot = dfs_al(false, true, z01[..]);
    dfs_chain_origin_if_tainted_fn = dfs_callee("__dfsan_chain_origin_if_tainted", T_I32, [T_I8, T_I32], cot);
    dfs_mem_origin_transfer_fn = dfs_callee("__dfsan_mem_origin_transfer", T_VOID, [p, p, ip], 0);
    dfs_mem_shadow_origin_transfer_fn = dfs_callee("__dfsan_mem_shadow_origin_transfer", T_VOID, [p, p, ip], 0);
    dfs_mem_shadow_origin_cond_exchange_fn = dfs_callee("__dfsan_mem_shadow_origin_conditional_exchange", T_VOID, [T_I8, p, p, p, ip], 0);
    let mso = dfs_al(false, false, z03[..]);
    dfs_maybe_store_origin_fn = dfs_callee("__dfsan_maybe_store_origin", T_VOID, [T_I8, p, ip, T_I32], mso);
    dfs_runtime_fns.clear();
    dfs_push_runtime(dfs_union_load_fn);
    dfs_push_runtime(dfs_load_label_and_origin_fn);
    dfs_push_runtime(dfs_unimplemented_fn);
    dfs_push_runtime(dfs_extern_weak_null_fn);
    dfs_push_runtime(dfs_set_label_fn);
    dfs_push_runtime(dfs_nonzero_label_fn);
    dfs_push_runtime(dfs_vararg_wrapper_fn);
    dfs_push_runtime(dfs_load_callback_fn);
    dfs_push_runtime(dfs_store_callback_fn);
    dfs_push_runtime(dfs_mem_transfer_callback_fn);
    dfs_push_runtime(dfs_conditional_callback_fn);
    dfs_push_runtime(dfs_conditional_callback_origin_fn);
    dfs_push_runtime(dfs_reaches_callback_fn);
    dfs_push_runtime(dfs_reaches_callback_origin_fn);
    dfs_push_runtime(dfs_cmp_callback_fn);
    dfs_push_runtime(dfs_chain_origin_fn);
    dfs_push_runtime(dfs_chain_origin_if_tainted_fn);
    dfs_push_runtime(dfs_mem_origin_transfer_fn);
    dfs_push_runtime(dfs_mem_shadow_origin_transfer_fn);
    dfs_push_runtime(dfs_mem_shadow_origin_cond_exchange_fn);
    dfs_push_runtime(dfs_maybe_store_origin_fn);
}
fn dfs_is_runtime_fn(f: i32) -> bool { for x in dfs_runtime_fns { if x == f { return true; } } return false; }

// LibAtomicFunction
fn dfs_lib_atomic_function(f: i32) -> bool {
    if vals[f].name < 0 || ty_fn_vararg(globs[glob_of(f)].vty) { return false; }
    let n = val_name(f);
    let na = func_nargs(f);
    if na == 4 { return n == "__atomic_load" || n == "__atomic_store"; }
    if na == 5 { return n == "__atomic_exchange"; }
    if na == 6 { return n == "__atomic_compare_exchange"; }
    return false;
}

// addGlobalNameSuffix
fn dfs_add_global_name_suffix(gv: i32) {
    if !dfs_cl_name_suffix { return; }
    var name: u8[>..] = [];
    name.append(val_name(gv));
    set_name(gv, str(name, ".dfsan"));
    let search = str(".symver ", name, ",");
    var changed = false;
    for k in masm_mod.len {
        if masm_mod[k] != dfs_m { continue; }
        var s: u8[>..] = [];
        s.append(sbytes(masm_text[k]));
        let pos = find(s[..], search[..]);
        if pos < 0 { continue; }
        var r: u8[>..] = [];
        r.append(s[..pos]);
        r.append(".symver ");
        r.append(name);
        r.append(".dfsan,");
        r.append(s[pos + search.len..]);
        let at = find(r[..], "@");
        if at < 0 { fatal(str("LLVM ERROR: unsupported .symver: ", r)); }
        var r2: u8[>..] = [];
        r2.append(r[..at]);
        r2.append(".dfsan@");
        r2.append(r[at + 1..]);
        masm_text[k] = intern(r2);
        changed = true;
    }
    if changed {
        var all: u8[>..] = [];
        for k in masm_mod.len { if masm_mod[k] == dfs_m { all.append(sbytes(masm_text[k])); } }
        modules[dfs_m].asm_ = intern(all);
    }
}

// IRBuilder::CreateGlobalString(Str): private unnamed_addr constant, align 1, unnamed
fn dfs_global_string(s: const u8[:]) -> i32 {
    var els: i32[>..<] = [];
    for b in s { els.push(c_int(T_I8, b as i64)); }
    els.push(c_int(T_I8, 0));
    let init = c_aggregate(ty_array(T_I8, els.len), els);
    let gv = ig_new_gvar(dfs_m, vals[init].ty, true, LK_PRIVATE, init, 0, dl_globals_as);
    globs[glob_of(gv)].unnamed = 2;
    globs[glob_of(gv)].align = 1;
    module_append_global(gv);
    return gv;
}

// buildExternWeakCheckIfNeeded(IRB, F)
fn dfs_build_extern_weak_check(f: i32) {
    if gv_linkage(f) != LK_EXTERN_WEAK { return; }
    let s = dfs_global_string(val_name(f));
    let a: i32[2] = [f, s];
    msn_call(dfs_extern_weak_null_fn, a[..]);
}

// buildWrapperFunction(F, NewFName, NewFLink, NewFT)
fn dfs_build_wrapper_function(f: i32, name: const u8[:], linkage: i64, nft: i32) -> i32 {
    let ft = globs[glob_of(f)].vty;
    let nf = ig_new_function(dfs_m, nft, linkage, globs[glob_of(f)].addrspace as i64);
    module_append_global(nf);
    if name.len > 0 { set_name(nf, name); }
    ig_fn_copy_attributes_from(nf, f);
    let rs = fn_aset(nf, 1);
    let nrs = ic::aset_remove_incompatible(ty_fn_ret(nft), rs, 3);
    if nrs != rs { fn_set_aset(nf, 1, nrs); }
    let bb = create_block_after(nf, -1, "entry");
    globs[glob_of(nf)].is_decl = 0;
    if ty_fn_vararg(ft) {
        dfs_remove_fn_str_attr(nf, "split-stack");
        let s = dfs_global_string(val_name(f));
        let c = create_inst(OP_CALL, T_VOID, [s, dfs_vararg_wrapper_fn.f]);
        insts[inst_of(c)].ty2 = dfs_vararg_wrapper_fn.fty;
        block_append_inst(bb, c);
        block_append_inst(bb, create_inst(OP_UNREACHABLE, T_VOID, []));
    } else {
        var opsv: i32[>..<] = [];
        for k in ty_fn_nparams(ft) { opsv.push(func_arg(nf, k)); }
        opsv.push(f);
        let rt = ty_fn_ret(ft);
        let c = create_inst(OP_CALL, rt, opsv);
        insts[inst_of(c)].ty2 = ft;
        block_append_inst(bb, c);
        if rt == T_VOID { block_append_inst(bb, create_inst(OP_RET, T_VOID, [])); }
        else { block_append_inst(bb, create_inst(OP_RET, T_VOID, [c])); }
    }
    return nf;
}

// Function::removeFnAttr(Kind string)
fn dfs_remove_fn_str_attr(f: i32, key: const u8[:]) {
    let fs = fn_aset(f, 0);
    var xs: i32[>..<] = [];
    var hit = false;
    for j in aset_n(fs) {
        let a = aset_attr(fs, j);
        if attrs[a].skey >= 0 && sbytes(attrs[a].skey) == key { hit = true; } else { xs.push(a); }
    }
    if hit { fn_set_aset(f, 0, aset_get(xs)); }
}

// F.replaceUsesWithIf(NewF, IsNotCmpUse)
fn dfs_replace_uses_not_cmp(old: i32, nv: i32) {
    var consts: i32[>..<] = [];
    var u = first_use(old);
    while u >= 0 {
        let nx = use_next(u);
        let user = uses[u].user;
        let k = vals[user].kind;
        if k == VK_INST && iop(user) == OP_ICMP { u = nx; continue; }
        if k == VK_CEXPR && cexpr_op(user) == OP_ICMP { u = nx; continue; }
        if k == VK_BLOCKADDR { u = nx; continue; }
        if is_constant(user) && !is_global(user) {
            var seen = false;
            for c in consts { if c == user { seen = true; } }
            if !seen { consts.push(user); }
            u = nx;
            continue;
        }
        use_set(u, nv);
        u = nx;
    }
    while consts.len > 0 {
        let c = consts.pop();
        if vals[c].kind == VK_DEAD { continue; }
        const_handle_operand_change(c, old, nv);
    }
}

// GetOrInsertGlobal(Name, Ty) of runImpl: an initial-exec TLS global
var dfs_changed: bool = false;
fn dfs_tls_global(name: const u8[:], ty: i32) -> i32 {
    let v = symtab_lookup(modules[dfs_m].symtab, intern(name));
    if v >= 0 {
        if vals[v].kind != VK_GVAR { dfs_fail(str("a module with a non-variable named ", name)); }
        if globs[glob_of(v)].tls != 3 { dfs_changed = true; }
        globs[glob_of(v)].tls = 3;
        return v;
    }
    let gv = ig_new_gvar(dfs_m, ty, false, LK_EXTERNAL, -1, 3, dl_globals_as);
    module_append_global(gv);
    set_name(gv, name);
    return gv;
}

fn dfs_count_list(first: i32) -> i64 {
    var n: i64 = 0;
    var g = first;
    while g >= 0 { n++; g = globs[glob_of(g)].next; }
    return n;
}

// DataFlowSanitizerPass::run
fn dfsan_run(m: i32) -> u32 {
    dfs_read_options();
    if tsn_check_if_already_instrumented(m, "nosanitize_dataflow") { return PA_ALL; }
    scl_create_or_die(dfs_abilist_files);
    dfs_track = dfs_cl_track_origins != 0;
    let changed = dfs_run_impl(m);
    irb_dl = -1;
    if !changed { return PA_ALL; }
    globals_aa_invalidate(m);
    return PA_NONE;
}

// runImpl
fn dfs_run_impl(m: i32) -> bool {
    tli_cur_fn = -1;
    tli_init(m);
    dfs_initialize_module(m);
    if dfs_abi_in_module("skip") { return false; }
    let initial_globals = dfs_count_list(modules[m].first_gvar);
    let initial_funcs = dfs_count_list(modules[m].first_func);
    dfs_changed = false;
    dfs_arg_tls = dfs_tls_global("__dfsan_arg_tls", ty_array(T_I64, DFS_ARG_TLS_SIZE / 8));
    dfs_retval_tls = dfs_tls_global("__dfsan_retval_tls", ty_array(T_I64, DFS_RETVAL_TLS_SIZE / 8));
    dfs_arg_origin_tls_ty = ty_array(T_I32, DFS_NUM_ARG_ORIGINS);
    dfs_arg_origin_tls = dfs_tls_global("__dfsan_arg_origin_tls", dfs_arg_origin_tls_ty);
    dfs_retval_origin_tls = dfs_tls_global("__dfsan_retval_origin_tls", T_I32);
    let to = symtab_lookup(modules[m].symtab, intern("__dfsan_track_origins"));
    if to < 0 {
        dfs_changed = true;
        let v = if dfs_track { dfs_cl_track_origins } else { 0 };
        san_new_gvar(m, T_I32, true, LK_WEAK_ODR, c_int(T_I32, v), "__dfsan_track_origins");
    } else if vals[to].kind != VK_GVAR {
        dfs_fail("a module with a non-variable named __dfsan_track_origins");
    }
    dfs_initialize_callback_functions();
    dfs_initialize_runtime_functions();
    dfs_unwrapped_key.clear();
    dfs_unwrapped_val.clear();

    var fns: i32[>..<] = [];          // FnsToInstrument (-1 = nullptr)
    var native: i32[>..<] = [];       // FnsWithNativeABI
    var force_zero: i32[>..<] = [];
    var personality: i32[>..<] = [];
    var snapshot: i32[>..<] = [];
    var f0 = modules[m].first_func;
    while f0 >= 0 { snapshot.push(f0); f0 = globs[glob_of(f0)].next; }
    for f in snapshot {
        if globs[glob_of(f)].intrinsic != 0 || dfs_is_runtime_fn(f) || dfs_lib_atomic_function(f) ||
           func_has_fn_attr(f, AK_DisableSanitizerInstrumentation) { continue; }
        fns.push(f);
        if globs[glob_of(f)].has_personality != 0 {
            let p = strip_pointer_casts(op(f, 0));
            var seen = false;
            for x in personality { if x == p { seen = true; } }
            if !seen { personality.push(p); }
        }
    }
    if dfs_cl_ignore_personality {
        for c in personality {
            if vals[c].kind != VK_FUNC { dfs_fail("a personality routine that is not a function"); }
            if !dfs_is_instrumented(c) {
                var k: i64 = 0;
                while k < fns.len {
                    if fns[k] == c {
                        var j = k;
                        while j + 1 < fns.len { fns[j] = fns[j + 1]; j++; }
                        fns.pop();
                    } else { k++; }
                }
            }
        }
    }

    // aliases
    var aliases: i32[>..<] = [];
    var a0 = modules[m].first_alias;
    while a0 >= 0 { aliases.push(a0); a0 = globs[glob_of(a0)].next; }
    for ga in aliases {
        let f = ig_aliasee_object(ga);
        if f < 0 || vals[f].kind != VK_FUNC { continue; }
        let gai = dfs_is_instrumented(ga);
        let fi = dfs_is_instrumented(f);
        if gai && fi {
            dfs_add_global_name_suffix(ga);
        } else if gai != fi {
            let nf = dfs_build_wrapper_function(f, "", gv_linkage(ga), globs[glob_of(f)].vty);
            ig_rauw(ga, nf);
            dfs_take_name(nf, ga);
            ig_erase_global(ga, false);
            fns.push(nf);
        }
    }

    // First, change the ABI of every function in the module.
    var fi: i64 = 0;
    let fe = fns.len;
    while fi != fe {
        let f = fns[fi];
        let ft = globs[glob_of(f)].vty;
        let zero_args_void = ty_fn_nparams(ft) == 0 && !ty_fn_vararg(ft) && ty_fn_ret(ft) == T_VOID;
        if dfs_is_instrumented(f) {
            if dfs_is_force_zero(f) { force_zero.push(f); }
            dfs_add_global_name_suffix(f);
        } else if !zero_args_void || dfs_wrapper_kind(f) == DFS_WK_CUSTOM {
            let l = gv_linkage(f);
            let wl = if l == LK_INTERNAL || l == LK_PRIVATE { l } else { LK_LINKONCE_ODR };
            var nm: u8[>..] = [];
            nm.append(if dfs_track { "dfso$" } else { "dfsw$" });
            nm.append(val_name(f));
            let nf = dfs_build_wrapper_function(f, nm, wl, ft);
            let fs = fn_aset(nf, 0);
            if aset_has(fs, AK_Memory) { fn_set_aset(nf, 0, aset_without(fs, [AK_Memory])); }
            dfs_replace_uses_not_cmp(f, nf);
            dfs_set_unwrapped(nf, f);
            fns[fi] = nf;
            if !func_is_decl(f) {
                native.push(f);
                fns.push(f);
            }
        } else if ty_fn_vararg(ft) {
            dfs_set_unwrapped(f, f);
            fns[fi] = -1;
        }
        fi++;
    }

    for f in fns {
        if f < 0 || func_is_decl(f) { continue; }
        var is_native = false;
        for x in native { if x == f { is_native = true; } }
        var is_fz = false;
        for x in force_zero { if x == f { is_fz = true; } }
        tli_cur_fn = f;
        tli_init(m);
        dfs_instrument_function(f, is_native, is_fz);
    }
    return dfs_changed || fns.len != 0 || dfs_count_list(modules[m].first_gvar) != initial_globals ||
        dfs_count_list(modules[m].first_func) != initial_funcs;
}

// Value::takeName
fn dfs_take_name(dst: i32, src: i32) {
    if vals[src].name < 0 { return; }
    var nm: u8[>..] = [];
    nm.append(val_name(src));
    set_name(src, "");
    set_name(dst, nm);
}
