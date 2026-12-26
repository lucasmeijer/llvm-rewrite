// HWAddressSanitizer (hwasan): a port of llvm/lib/Transforms/Instrumentation/HWAddressSanitizer.cpp: the options,
// ShadowMapping::init, initializeModule (removeASanIncompatibleFnAttributes with ReadsArgMem, the ctor and comdat,
// createHwasanNote, instrumentGlobals / instrumentGlobal, instrumentPersonalityFunctions, __hwasan_tls),
// initializeCallbacks and HWAddressSanitizerPass::run. The per-function part is hwasan_fn.goose, the memtag::
// helpers (llvm/lib/Transforms/Utils/MemoryTaggingSupport.cpp) memtag.goose.
// Scope: x86-64 targets (the callback mode, inline checks with the int3 trap, kernel mode, globals, personality
// thunks, stack tagging). Other architectures fail loudly.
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
import wpd;
import md5;
import globalopt;
import inline_function;
import memloc;
import asan_common;
import stack_safety;
import hwasan_fn;

fn hwa_fail(what: const u8[:]) { fatal(str("opt: hwasan: ", what, " is not supported by the Goose opt")); }

// ---------------------------------------------------------------------------------------------
// Options (the cl::opts; `optOr(Opt, Other)` = flag_given ? flag : Other)

var hwa_cl_prefix: u8[>..];
var hwa_cl_kasan_mem_intrin_prefix: bool = false;
var hwa_cl_reads: bool = true;
var hwa_cl_writes: bool = true;
var hwa_cl_atomics: bool = true;
var hwa_cl_byval: bool = true;
var hwa_cl_stack: bool = true;
var hwa_cl_use_after_scope: bool = true;
var hwa_cl_strict_use_after_scope: bool = true;
var hwa_cl_tags_with_calls: bool = false;
var hwa_cl_all_globals: bool = false;
var hwa_cl_static_linking: bool = false;
var hwa_cl_record_history: i64 = 1;      // 0 none, 1 instr, 2 libcall
var hwa_cl_mem_intrinsics: bool = true;
var hwa_cl_page_aliases: bool = false;
var hwa_cl_tag_bits: u64 = 0;

fn hwa_bool_or(name: const u8[:], other: bool) -> bool { if flag_given(name) { flag_bool(name, false) } else { other } }

// the position of the last occurrence of a flag on the command line (cl::Option::getPosition), -1 if absent
fn hwa_flag_pos(name: const u8[:]) -> i64 {
    var r: i64 = -1;
    for f, k in cl_flags { if flag_is(f, name) { r = k as i64; } }
    return r;
}

fn hwa_read_options() {
    hwa_cl_prefix.clear();
    if flag_given("hwasan-memory-access-callback-prefix") { hwa_cl_prefix.append(flag_str("hwasan-memory-access-callback-prefix")); }
    else { hwa_cl_prefix.append("__hwasan_"); }
    hwa_cl_kasan_mem_intrin_prefix = flag_bool("hwasan-kernel-mem-intrinsic-prefix", false);
    hwa_cl_reads = flag_bool("hwasan-instrument-reads", true);
    hwa_cl_writes = flag_bool("hwasan-instrument-writes", true);
    hwa_cl_atomics = flag_bool("hwasan-instrument-atomics", true);
    hwa_cl_byval = flag_bool("hwasan-instrument-byval", true);
    hwa_cl_stack = flag_bool("hwasan-instrument-stack", true);
    flag_int("hwasan-max-lifetimes-for-alloca", 3);   // declared, unused in LLVM 23
    hwa_cl_use_after_scope = flag_bool("hwasan-use-after-scope", true);
    hwa_cl_strict_use_after_scope = flag_bool("hwasan-strict-use-after-scope", true);
    hwa_cl_tags_with_calls = flag_bool("hwasan-generate-tags-with-calls", false);
    hwa_cl_all_globals = flag_bool("hwasan-all-globals", false);
    hwa_cl_static_linking = flag_bool("hwasan-static-linking", false);
    hwa_cl_record_history = 1;
    if flag_given("hwasan-record-stack-history") {
        let v = flag_str("hwasan-record-stack-history");
        if v == "none" { hwa_cl_record_history = 0; }
        else if v == "instr" { hwa_cl_record_history = 1; }
        else if v == "libcall" { hwa_cl_record_history = 2; }
        else { fatal(str("opt: for the --hwasan-record-stack-history option: Cannot find option named '", v, "'!")); }
    }
    hwa_cl_mem_intrinsics = flag_bool("hwasan-instrument-mem-intrinsics", true);
    hwa_cl_page_aliases = flag_bool("hwasan-experimental-use-page-aliases", false);
    hwa_cl_tag_bits = flag_u64("hwasan-tag-bits", 0);
    if flag_given("hwasan-mapping-offset-dynamic") {
        let v = flag_str("hwasan-mapping-offset-dynamic");
        if v != "global" && v != "ifunc" && v != "tls" {
            fatal(str("opt: for the --hwasan-mapping-offset-dynamic option: Cannot find option named '", v, "'!"));
        }
    }
}

// ---------------------------------------------------------------------------------------------
// The module-wide state (class HWAddressSanitizer)

var hwa_m: i32 = -1;
var hwa_tt: Triple;
var hwa_intptr: i32 = -1;
var hwa_ssi: bool = false;            // SSI != nullptr
var hwa_kernel: bool = false;         // CompileKernel
var hwa_recover: bool = false;        // Recover
var hwa_outlined: bool = false;       // OutlinedChecks
var hwa_inline_fast_path: bool = false;
var hwa_short_granules: bool = false;
var hwa_landing_pads: bool = false;
var hwa_with_calls: bool = false;     // InstrumentWithCalls
var hwa_stack: bool = false;          // InstrumentStack
var hwa_globals: bool = false;        // InstrumentGlobals
var hwa_uas: bool = false;            // DetectUseAfterScope
var hwa_page_aliases: bool = false;   // UsePageAliases
var hwa_match_all_cb: bool = false;   // UseMatchAllCallback
var hwa_has_match_all: bool = false;  // MatchAllTag.has_value()
var hwa_match_all: i64 = 0;
var hwa_tag_shift: i64 = 57;          // PointerTagShift
var hwa_tag_mask: u64 = 0x3F;         // TagMaskByte
var hwa_ctor: i32 = -1;               // HwasanCtorFunction
var hwa_thread_ptr: i32 = -1;         // ThreadPtrGlobal

// ShadowMapping: kind 0 fixed, 1 global, 2 ifunc, 3 tls
let HWA_FIXED = 0;
let HWA_GLOBAL = 1;
let HWA_IFUNC = 2;
let HWA_TLS = 3;
var hwa_map_kind: i64 = 3;
var hwa_map_offset: u64 = 0;
var hwa_map_scale: i64 = 4;
var hwa_map_frame_record: bool = true;

fn hwa_is_aarch64() -> bool { hwa_tt.arch == TA_aarch64 || hwa_tt.arch == TA_aarch64_be || hwa_tt.arch == TA_aarch64_32 }
fn hwa_is_riscv64() -> bool { hwa_tt.arch == TA_riscv64 || hwa_tt.arch == TA_riscv64be }

fn hwa_object_align() -> i64 { (1 as i64) << hwa_map_scale }

// ShadowMapping::init(TargetTriple, InstrumentWithCalls, CompileKernel)
fn hwa_mapping_init() {
    hwa_map_scale = 4;
    hwa_map_kind = HWA_TLS;
    hwa_map_frame_record = true;
    if hwa_tt.os == TOS_Fuchsia {
        hwa_map_kind = HWA_GLOBAL;
    } else if hwa_kernel || hwa_with_calls {
        hwa_map_kind = HWA_FIXED;
        hwa_map_offset = 0;
        hwa_map_frame_record = false;
    }
    hwa_map_frame_record = hwa_bool_or("hwasan-with-frame-record", hwa_map_frame_record);
    let pd = hwa_flag_pos("hwasan-mapping-offset-dynamic");
    if pd >= 0 {
        let v = flag_str("hwasan-mapping-offset-dynamic");
        hwa_map_kind = if v == "global" { HWA_GLOBAL } else if v == "ifunc" { HWA_IFUNC } else { HWA_TLS };
    }
    let po = hwa_flag_pos("hwasan-mapping-offset");
    if po >= 0 && !(pd >= 0 && pd > po) {
        hwa_map_kind = HWA_FIXED;
        hwa_map_offset = flag_u64("hwasan-mapping-offset", 0);
    }
}

// ---------------------------------------------------------------------------------------------
// Module helpers

// removeASanIncompatibleFnAttributes(F, ReadsArgMem = true)
fn hwa_remove_incompatible_fn_attributes(f: i32) {
    var changed = false;
    let me = fn_memory_effects(f);
    if me_without(me, LOC_INACCESSIBLE) != 0 && me_get(me, LOC_OTHER) != MR_MODREF {
        fn_add_attr(f, 0, attr_int(AK_Memory, me | me_set(0, LOC_OTHER, MR_MODREF)));
        changed = true;
    }
    let me2 = fn_memory_effects(f);
    if me_get(me2, LOC_ARG) == MR_MOD {
        fn_add_attr(f, 0, attr_int(AK_Memory, me2 | me_set(0, LOC_ARG, MR_REF)));
        changed = true;
    }
    for k in func_nargs(f) {
        let s = fn_aset(f, 2 + k);
        if aset_has(s, AK_WriteOnly) {
            fn_set_aset(f, 2 + k, aset_without(s, [AK_WriteOnly]));
            changed = true;
        }
    }
    if changed { fn_add_attr(f, 0, attr_enum(AK_NoBuiltin)); }
}

// StructType::get(Elements): a literal, unpacked struct
fn hwa_struct_of(es: const i32[:]) -> i32 {
    let at = ints.len as i32;
    for e in es { ints.push(e); }
    return ty_struct_run(at, es.len, false);
}

fn hwa_comdat(name: const u8[:]) -> i32 { wpd_get_or_insert_comdat(hwa_m, name) }

// new GlobalVariable(M, Ty, isConstant, Linkage, Init, Name): appended, the default globals address space
fn hwa_new_gvar(ty: i32, is_const: bool, linkage: i64, init: i32, name: const u8[:]) -> i32 {
    return san_new_gvar(hwa_m, ty, is_const, linkage, init, name);
}

fn hwa_ci(v: u64) -> i32 { c_int(hwa_intptr, v as! i64) }
fn hwa_c32(v: i64) -> i32 { c_int(T_I32, v) }
fn hwa_c64(v: u64) -> i32 { c_int(T_I64, v as! i64) }
fn hwa_ce_ptrtoint64(c: i32) -> i32 { ce_cast(OP_PTRTOINT, c, T_I64) }

// Module::getOrInsertGlobal(Name, Ty): the existing global as is, else an external declaration (in the default
// globals address space); no cast to Ty's pointer type either way
fn hwa_get_or_insert_global(name: const u8[:], ty: i32) -> i32 {
    let v = symtab_lookup(modules[hwa_m].symtab, intern(name));
    if v >= 0 {
        if vals[v].kind != VK_GVAR { hwa_fail(str("a non-variable named ", name)); }
        return v;
    }
    return hwa_new_gvar(ty, false, LK_EXTERNAL, -1, name);
}

// createHwasanNote()
fn hwa_create_note() {
    let cd = hwa_comdat("hwasan.module_ctor");
    let a0 = ty_array(T_I8, 0);
    let start = hwa_new_gvar(a0, true, LK_EXTERNAL, -1, "__start_hwasan_globals");
    ig_set_visibility(start, 1);
    let stop = hwa_new_gvar(a0, true, LK_EXTERNAL, -1, "__stop_hwasan_globals");
    ig_set_visibility(stop, 1);
    var els: i32[>..<] = [];
    for b in "LLVM" { els.push(c_int(T_I8, b as i64)); }
    for k in 4 { els.push(c_int(T_I8, 0)); }
    let nty = ty_array(T_I8, 8);
    let name_c = c_aggregate(nty, els);
    let note_ty = hwa_struct_of([T_I32, T_I32, T_I32, nty, T_I32, T_I32]);
    let note = hwa_new_gvar(note_ty, true, LK_PRIVATE, -1, "hwasan.note");
    globs[glob_of(note)].section = intern(".note.hwasan.globals");
    globs[glob_of(note)].comdat = cd;
    globs[glob_of(note)].align = 3;   // Align(4)
    let np = hwa_ce_ptrtoint64(note);
    let r1 = ce_cast(OP_TRUNC, ce_binop(OP_SUB, hwa_ce_ptrtoint64(start), np, 0), T_I32);
    let r2 = ce_cast(OP_TRUNC, ce_binop(OP_SUB, hwa_ce_ptrtoint64(stop), np, 0), T_I32);
    let c8 = hwa_c32(8);
    let c3 = hwa_c32(3);   // ELF::NT_LLVM_HWASAN_GLOBALS
    let init = c_aggregate(note_ty, [c8, c8, c3, name_c, r1, r2]);
    ig_set_initializer(note, init);
    san_append_to_used_list(hwa_m, "llvm.compiler.used", [note]);
    let dummy = hwa_new_gvar(a0, true, LK_PRIVATE, c_null(a0), "hwasan.dummy.global");
    globs[glob_of(dummy)].section = intern("hwasan_globals");
    globs[glob_of(dummy)].comdat = cd;
    glob_add_md(dummy, MDK_ASSOCIATED, md_get(MK_TUPLE, -1, [md_value(note)], false));
    san_append_to_used_list(hwa_m, "llvm.compiler.used", [dummy]);
}

// createHwasanCtorComdat(): getOrCreateSanitizerCtorAndInitFunctions with the comdat / global ctors callback
fn hwa_create_ctor_comdat() {
    let none: i32[0] = [];
    let ex = symtab_lookup(modules[hwa_m].symtab, intern("hwasan.module_ctor"));
    if ex >= 0 && vals[ex].kind == VK_FUNC {
        hwa_ctor = ex;
        san_declare_init_function("__hwasan_init", none[..], false);
    } else {
        if ex >= 0 { hwa_fail("a non-function named hwasan.module_ctor"); }
        let ctor = san_create_ctor_and_init(hwa_m, "hwasan.module_ctor", "__hwasan_init", none[..], none[..], false);
        globs[glob_of(ctor)].comdat = hwa_comdat("hwasan.module_ctor");
        san_append_to_global_array(hwa_m, "llvm.global_ctors", ctor, 0, ctor);
        hwa_ctor = ctor;
    }
    if !hwa_cl_static_linking { hwa_create_note(); }
}

// ---------------------------------------------------------------------------------------------
// Globals

fn hwa_has_str(s: const u8[:], prefix: const u8[:]) -> bool { starts_with(s, prefix) }

// instrumentGlobal(GV, Tag)
fn hwa_instrument_global(gv: i32, tag: u64) {
    let gx = globs[glob_of(gv)];
    var init = ig_init(gv);
    let size = dl_alloc_size(vals[init].ty) as u64;
    let oa = hwa_object_align() as u64;
    let new_size = (size + oa - 1) / oa * oa;
    if size != new_size {
        var pad_els: i32[>..<] = [];
        let np = new_size - size;
        for k in np { pad_els.push(c_int(T_I8, if k + 1 == np { tag as i64 } else { 0 })); }
        let pty = ty_array(T_I8, np as i64);
        let padding = c_aggregate(pty, pad_els);
        let it: i32 = vals[init].ty;
        let sty = hwa_struct_of([it, pty]);
        init = c_aggregate(sty, [init, padding]);
    }
    var nm: u8[>..] = [];
    nm.append(val_name(gv));
    nm.append(".hwasan");
    let ng = hwa_new_gvar(vals[init].ty, gx.is_const != 0, LK_EXTERNAL, init, nm);
    ig_copy_attributes_from(ng, gv);
    ig_set_linkage(ng, LK_PRIVATE);
    for k in gx.nmd { glob_add_md(ng, md_att[gx.md + 2 * k], md_att[gx.md + 2 * k + 1]); }
    // max(GV->getAlign().valueOrOne(), Mapping.getObjectAlignment())
    let ga: i64 = if gx.align == 0 { 1 } else { (1 as i64) << (gx.align - 1) as i64 };
    let na = if ga > hwa_object_align() { ga } else { hwa_object_align() };
    globs[glob_of(ng)].align = (log2_exact(na) + 1) as u8;
    globs[glob_of(ng)].unnamed = 0;
    let dty = hwa_struct_of([T_I32, T_I32]);
    let max_desc: u64 = 0xfffff0;
    var pos: u64 = 0;
    var dname: u8[>..] = [];
    dname.append(val_name(gv));
    dname.append(".hwasan.descriptor");
    while pos < size {
        let d = hwa_new_gvar(dty, true, LK_PRIVATE, -1, dname);
        let sub = ce_binop(OP_SUB, hwa_ce_ptrtoint64(ng), hwa_ce_ptrtoint64(d), 0);
        let rel = ce_cast(OP_TRUNC, ce_binop(OP_ADD, sub, hwa_c64(pos), 0), T_I32);
        let sz = if size - pos < max_desc { size - pos } else { max_desc };
        let st = hwa_c32(((sz | (tag << 24)) & 0xFFFFFFFF) as! i64);
        globs[glob_of(d)].comdat = globs[glob_of(ng)].comdat;
        ig_set_initializer(d, c_aggregate(dty, [rel, st]));
        globs[glob_of(d)].section = intern("hwasan_globals");
        glob_add_md(d, MDK_ASSOCIATED, md_get(MK_TUPLE, -1, [md_value(ng)], false));
        san_append_to_used_list(hwa_m, "llvm.compiler.used", [d]);
        pos += max_desc;
    }
    let tagc = hwa_c64(tag << (hwa_tag_shift as u64));
    let aliasee = ce_cast(OP_INTTOPTR, ce_binop(OP_ADD, hwa_ce_ptrtoint64(ng), tagc, 0), vals[gv].ty);
    let ga2 = new_glob(VK_ALIAS, ty_ptr(gx.addrspace as i64), -1, 1);
    let ag = glob_of(ga2);
    globs[ag].module = hwa_m;
    globs[ag].vty = gx.vty;
    globs[ag].addrspace = gx.addrspace;
    ig_set_linkage(ga2, gx.linkage as i64);
    set_op(ga2, 0, aliasee);
    module_append_global(ga2);
    ig_set_visibility(ga2, gx.vis);
    ig_take_name(ga2, gv);
    ig_rauw(gv, ga2);
    ig_erase_global(gv, false);
}

// instrumentGlobals()
fn hwa_instrument_globals() {
    var gs: i32[>..<] = [];
    var g = modules[hwa_m].first_gvar;
    while g >= 0 {
        let x = globs[glob_of(g)];
        let nx = x.next;
        var skip = false;
        if (x.sanitizer & 2) != 0 { skip = true; }   // NoHWAddress
        if !skip && (!ig_has_init(g) || gv_linkage(g) == LK_AVAILABLE_EXTERNALLY || starts_with(val_name(g), "llvm.") || x.tls != 0) { skip = true; }
        if !skip && gv_linkage(g) == LK_COMMON { skip = true; }
        if !skip {
            if hwa_cl_all_globals { if x.section >= 0 && sbytes(x.section) == "llvm.metadata" { skip = true; } }
            else if x.section >= 0 { skip = true; }
        }
        if !skip { gs.push(g); }
        g = nx;
    }
    md5_init();
    let sf = modules[hwa_m].source_filename;
    if sf >= 0 { md5_update(sbytes(sf)); }
    md5_final();
    var tag = md5_res[0] as u64;
    for gv in gs {
        if tag < 16 || tag > hwa_tag_mask { tag = 16; }
        hwa_instrument_global(gv, tag);
        tag = (tag + 1) & 0xFF;
    }
}

// ---------------------------------------------------------------------------------------------
// instrumentPersonalityFunctions()

fn hwa_instrument_personality_functions() {
    var keys: i32[>..<] = [];     // the MapVector's keys in insertion order (-1 = nullptr)
    var kfn: i32[>..<] = [];      // (key index, function) pairs in order
    var kix: i32[>..<] = [];
    var f = modules[hwa_m].first_func;
    while f >= 0 {
        if !func_is_decl(f) && func_has_fn_attr(f, AK_SanitizeHWAddress) {
            var key: i32 = -2;
            if globs[glob_of(f)].has_personality != 0 { key = strip_pointer_casts(op(f, 0)); }
            else if !func_has_fn_attr(f, AK_NoUnwind) { key = -1; }
            if key != -2 {
                var ki: i64 = -1;
                for x, k in keys { if x == key { ki = k as i64; } }
                if ki < 0 { keys.push(key); ki = keys.len - 1; }
                kix.push(ki as i32);
                kfn.push(f);
            }
        }
        f = globs[glob_of(f)].next;
    }
    if keys.len == 0 { return; }
    let pt = ty_ptr(0);
    let wrapper = asn_insert_fn("__hwasan_personality_wrapper", T_I32, [T_I32, T_I32, T_I64, pt, pt, pt, pt, pt], 0);
    let get_gr = asn_insert_fn0("_Unwind_GetGR", T_VOID);
    let get_cfa = asn_insert_fn0("_Unwind_GetCFA", T_VOID);
    for key, ki in keys {
        var tn: u8[>..] = [];
        tn.append("__hwasan_personality_thunk");
        if key >= 0 { tn.append("."); tn.append(val_name(key)); }
        let tfty = ty_func_of(T_I32, [T_I32, T_I32, T_I64, pt, pt], false);
        let is_local = key >= 0 && (!ig_is_gv(key) || gv_has_local_linkage(key));
        let thunk = ig_new_function(hwa_m, tfty, if is_local { LK_INTERNAL } else { LK_LINKONCE_ODR }, dl_prog_as);
        module_append_global(thunk);
        set_name(thunk, tn);
        func_update_iid(thunk);
        var bti = false;
        for x, j in kfn { if kix[j] == ki as i32 && aset_find_str(alist_fn(func_attrs(x)), "branch-target-enforcement") >= 0 { bti = true; } }
        if bti { fn_add_attr(thunk, 0, attr_str("branch-target-enforcement", "", false)); }
        if !is_local {
            ig_set_visibility(thunk, 1);
            globs[glob_of(thunk)].comdat = hwa_comdat(sbytes(vals[thunk].name));
        }
        let bb = create_block_after(thunk, -1, "entry");
        globs[glob_of(thunk)].is_decl = 0;
        irb_set_end(bb);
        irb_dl = -1;
        irb_set_prefix("");
        let pers = if key >= 0 { key } else { c_null(pt) };
        let a0 = func_arg(thunk, 0);
        let a1 = func_arg(thunk, 1);
        let a2 = func_arg(thunk, 2);
        let a3 = func_arg(thunk, 3);
        let a4 = func_arg(thunk, 4);
        let call = san_call(wrapper.f, wrapper.fty, [a0, a1, a2, a3, a4, pers, get_gr.f, get_cfa.f]);
        insts[inst_of(call)].pred = 1;   // setTailCall()
        irb_insert(create_inst(OP_RET, T_VOID, [call]), "", false);
        for x, j in kfn { if kix[j] == ki as i32 { if_set_personality(x, thunk); } }
    }
}

// ---------------------------------------------------------------------------------------------
// initializeModule()

fn hwa_initialize_module(m: i32, arg: i32) {
    hwa_m = m;
    hwa_read_options();
    hwa_recover = hwa_bool_or("hwasan-recover", (arg & 2) != 0);
    hwa_kernel = hwa_bool_or("hwasan-kernel", (arg & 1) != 0);
    if flag_given("hwasan-random-rate") { hwa_rng_init(); }
    hwa_tt = triple_parse(tli_triple_str(m));
    hwa_intptr = ty_int(dl_ptr(0).bits);
    var f = modules[m].first_func;
    while f >= 0 { hwa_remove_incompatible_fn_attributes(f); f = globs[glob_of(f)].next; }
    let x86 = hwa_tt.arch == TA_x86_64;
    // AArch64 / RISC-V need the outlined checks, the Android slot, ...; other targets take the generic paths
    if hwa_is_aarch64() || hwa_is_riscv64() { hwa_fail("an AArch64 or RISC-V target"); }
    hwa_page_aliases = hwa_cl_page_aliases && x86;
    hwa_with_calls = hwa_bool_or("hwasan-instrument-with-calls", x86);
    hwa_stack = !hwa_page_aliases && hwa_cl_stack;
    hwa_uas = hwa_cl_use_after_scope && hwa_stack;
    hwa_tag_shift = if x86 { 57 } else { 56 };
    hwa_tag_mask = if x86 { 0x3F } else { 0xFF };
    if hwa_cl_tag_bits != 0 {
        if hwa_tag_mask < 4 { fatal("LLVM ERROR: need more than 4 bits of tag to have non-short-granule tags"); }
        if hwa_cl_tag_bits < 64 { hwa_tag_mask = hwa_tag_mask & (((1 as u64) << hwa_cl_tag_bits) - 1); }
    }
    hwa_mapping_init();
    hwa_ctor = -1;
    let new_rt = !tt_is_android(hwa_tt) || !tt_android_version_lt(hwa_tt, 30);
    hwa_short_granules = hwa_bool_or("hwasan-use-short-granules", new_rt);
    hwa_outlined = false;   // AArch64 / RISC-V ELF only
    let andr_or_fuchsia = tt_is_android(hwa_tt) || hwa_tt.os == TOS_Fuchsia;
    hwa_inline_fast_path = hwa_bool_or("hwasan-inline-fast-path-checks", !andr_or_fuchsia);
    hwa_has_match_all = false;
    if flag_given("hwasan-match-all-tag") {
        let v = flag_int("hwasan-match-all-tag", -1);
        if v != -1 { hwa_has_match_all = true; hwa_match_all = v & 0xFF; }
    } else if hwa_kernel {
        hwa_has_match_all = true;
        hwa_match_all = 0xFF;
    }
    hwa_match_all_cb = !hwa_kernel && hwa_has_match_all;
    hwa_landing_pads = hwa_bool_or("hwasan-instrument-landing-pads", !new_rt);
    hwa_globals = !hwa_kernel && !hwa_page_aliases && hwa_bool_or("hwasan-globals", new_rt);
    if !hwa_kernel {
        if hwa_globals { hwa_instrument_globals(); }
        hwa_create_ctor_comdat();
        if hwa_bool_or("hwasan-instrument-personality-functions", new_rt) { hwa_instrument_personality_functions(); }
    }
    hwa_thread_ptr = -1;
    if !tt_is_android(hwa_tt) {
        let ex = symtab_lookup(modules[m].symtab, intern("__hwasan_tls"));
        if ex >= 0 {
            if vals[ex].kind != VK_GVAR { hwa_fail("a non-variable named __hwasan_tls"); }
            hwa_thread_ptr = ex;
        } else {
            let gv = ig_new_gvar(m, hwa_intptr, false, LK_EXTERNAL, -1, 3, dl_globals_as);
            module_append_global(gv);
            set_name(gv, "__hwasan_tls");
            san_append_to_used_list(m, "llvm.compiler.used", [gv]);
            hwa_thread_ptr = gv;
        }
    }
}

// Module::createRNG("hwasan") (salt: the pass name, then the file name of the module identifier) and
// std::bernoulli_distribution, with lower_allow_check.goose's mt19937_64
fn hwa_rng_init() {
    let seed = flag_u64("rng-seed", 0);
    var v: u32[>..<] = [];
    v.push((seed & 0xFFFFFFFF) as u32);
    v.push((seed >> 32) as u32);
    var salt: u8[>..] = [];
    salt.append("hwasan");
    let mid = if modules[hwa_m].module_id >= 0 { sbytes(modules[hwa_m].module_id) } else { "" };
    var st: i64 = 0;
    for k in mid.len { if mid[k] == '/' { st = k + 1; } }
    salt.append(mid[st..]);
    for c in salt { v.push(if c >= 128 { 0xFFFFFF00 | (c as u32) } else { c as u32 }); }
    lac_seed(v[..]);
}

// ---------------------------------------------------------------------------------------------
// HWAddressSanitizerPass::run(M, MAM); arg: bit 0 = kernel, bit 1 = recover

fn hwasan_run(m: i32, arg: i32) -> u32 {
    if tsn_check_if_already_instrumented(m, "nosanitize_hwaddress") { return PA_ALL; }
    if rm_yaml { hwa_fail("remarks into a remark file"); }
    hwa_m = m;
    hwa_tt = triple_parse(tli_triple_str(m));
    let x86 = hwa_tt.arch == TA_x86_64;
    let stack = !(flag_bool("hwasan-experimental-use-page-aliases", false) && x86) && flag_bool("hwasan-instrument-stack", true);
    hwa_ssi = stack && hwa_bool_or("hwasan-use-stack-safety", true);
    stk_reset(m);
    hwa_initialize_module(m, arg);
    var f = modules[m].first_func;
    while f >= 0 {
        tli_cur_fn = f;
        tli_init(m);
        hwa_sanitize_function(f);
        f = globs[glob_of(f)].next;
    }
    irb_dl = -1;
    globals_aa_invalidate(m);
    return PA_NONE;
}
