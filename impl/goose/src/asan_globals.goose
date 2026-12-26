// AddressSanitizer, the module part: a port of llvm/lib/Transforms/Instrumentation/AddressSanitizer.cpp's
// ModuleAddressSanitizer (initializeCallbacks, GlobalWasGeneratedByCompiler, shouldInstrumentGlobal,
// ShouldUseMachOGlobalsSection, getGlobalMetadataSection, SetComdatForGlobalMetadata, CreateMetadataGlobal,
// CreateAsanModuleDtor, InstrumentGlobalsCOFF, instrumentGlobalsELF, InstrumentGlobalsMachO,
// InstrumentGlobalsWithMetadataArray, instrumentGlobals, getRedzoneSizeForGlobal, GetAsanVersion,
// getOrCreateModuleName, createInitializerPoisonCalls, poisonOneInitializer, instrumentModule), with
// MCSectionMachO::ParseSectionSpecifier (the section type only) and getUniqueModuleId (ipo_globals.goose).
import std;
import ir;
import irutil;
import calls;
import instinfo;
import flags;
import gen_attrs;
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
import wpd;
import inline_function;
import instsimplify;
import instrumentor_util;
import asan_common;

var asn_poison_globals: AsnCallee;
var asn_unpoison_globals: AsnCallee;
var asn_register_globals: AsnCallee;
var asn_unregister_globals: AsnCallee;
var asn_register_image_globals: AsnCallee;
var asn_unregister_image_globals: AsnCallee;
var asn_register_elf_globals: AsnCallee;
var asn_unregister_elf_globals: AsnCallee;
var asn_ctor_fn: i32 = -1;       // AsanCtorFunction
var asn_dtor_fn: i32 = -1;       // AsanDtorFunction
var asn_module_name: i32 = -1;   // ModuleName

// ModuleAddressSanitizer::initializeCallbacks
fn asn_module_initialize_callbacks() {
    let ip = asn_intptr;
    asn_poison_globals = asn_insert_fn1("__asan_before_dynamic_init", T_VOID, ip);
    asn_unpoison_globals = asn_insert_fn0("__asan_after_dynamic_init", T_VOID);
    asn_register_globals = asn_insert_fn2("__asan_register_globals", T_VOID, ip, ip);
    asn_unregister_globals = asn_insert_fn2("__asan_unregister_globals", T_VOID, ip, ip);
    asn_register_image_globals = asn_insert_fn1("__asan_register_image_globals", T_VOID, ip);
    asn_unregister_image_globals = asn_insert_fn1("__asan_unregister_image_globals", T_VOID, ip);
    asn_register_elf_globals = asn_insert_fn3("__asan_register_elf_globals", T_VOID, ip, ip, ip);
    asn_unregister_elf_globals = asn_insert_fn3("__asan_unregister_elf_globals", T_VOID, ip, ip, ip);
}

// GlobalWasGeneratedByCompiler(G)
fn asn_global_generated_by_compiler(g: i32) -> bool {
    let n = val_name(g);
    return starts_with(n, "llvm.") || starts_with(n, "__llvm_gcov_ctr") || starts_with(n, "__llvm_rtti_proxy") ||
        starts_with(n, "___asan_gen_") || starts_with(n, "__sancov_gen_") || starts_with(n, "__odr_asan_gen_");
}

fn asn_has_sub(s: const u8[:], sub: const u8[:]) -> bool {
    if sub.len > s.len { return false; }
    for k in s.len - sub.len + 1 { if s[k..k + sub.len] == sub { return true; } }
    return false;
}
fn asn_trim(s: const u8[:]) -> const u8[:] {
    var a: i64 = 0;
    var b = s.len;
    while a < b && (s[a] == ' ' || s[a] == '\t') { a++; }
    while b > a && (s[b - 1] == ' ' || s[b - 1] == '\t') { b--; }
    return s[a..b];
}
// MCSectionMachO::ParseSectionSpecifier: (segment, section, the section type)
fn asn_parse_macho_section(spec: const u8[:]) -> const u8[:], const u8[:], i64 {
    var parts: i64[>..<] = [];
    parts.push(0);
    for k in spec.len { if spec[k] == ',' { parts.push(k as i64); } }
    var ends: i64[>..<] = [];
    for k in parts.len { ends.push(if k + 1 < parts.len { parts[k + 1] } else { spec.len as i64 }); }
    let seg = asn_trim(spec[0..ends[0]]);
    if parts.len < 2 { asn_fail(str("the Mach-O section specifier \"", spec, "\" without a section")); }
    let sec = asn_trim(spec[parts[1] + 1..ends[1]]);
    var ty: i64 = 0;
    if parts.len >= 3 {
        let t = asn_trim(spec[parts[2] + 1..ends[2]]);
        let names: const u8[:][22] = ["regular", "zerofill", "cstring_literals", "4byte_literals", "8byte_literals",
            "literal_pointers", "non_lazy_symbol_pointers", "lazy_symbol_pointers", "symbol_stubs", "mod_init_funcs",
            "mod_term_funcs", "coalesced", "", "interposing", "16byte_literals", "dtrace_dof", "lazy_dylib_symbol_pointers",
            "thread_local_regular", "thread_local_zerofill", "thread_local_variables", "thread_local_variable_pointers",
            "thread_local_init_function_pointers"];
        var found = false;
        for n, k in names { if n.len > 0 && n == t { ty = k as i64; found = true; } }
        if !found { asn_fail(str("the Mach-O section type \"", t, "\"")); }
    }
    return seg, sec, ty;
}

// ModuleAddressSanitizer::shouldInstrumentGlobal(G)
fn asn_should_instrument_global(g: i32) -> bool {
    let x = globs[glob_of(g)];
    if (x.sanitizer & 1) != 0 { return false; }
    if !ty_is_sized(x.vty) { return false; }
    if !ig_has_init(g) { return false; }
    if ptr_as(vals[g].ty) != 0 { return false; }
    if asn_global_generated_by_compiler(g) { return false; }
    if x.tls != 0 { return false; }
    if x.align != 0 && ((1 as u64) << ((x.align - 1) as u64)) > asn_redzone_for_scale(asn_scale) { return false; }
    if !asn_is_coff() {
        if ig_is_declaration(g) || gv_may_be_derefined(g) || x.comdat >= 0 { return false; }
    } else {
        if gv_is_interposable(g, false) { return false; }
        if gv_linkage(g) == LK_AVAILABLE_EXTERNALLY { return false; }
    }
    if x.comdat >= 0 {
        let k = comdats[x.comdat].kind;
        if k == 2 || k == 4 { return false; }
    }
    if x.section >= 0 {
        if asn_kernel { return false; }
        let s = sbytes(x.section);
        if s == "llvm.metadata" { return false; }
        if asn_has_sub(s, "__llvm") || asn_has_sub(s, "__LLVM") { return false; }
        if starts_with(s, ".preinit_array") || starts_with(s, ".init_array") || starts_with(s, ".fini_array") { return false; }
        if asn_is_elf() {
            var all = true;
            for c in s { if !((c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || (c >= '0' && c <= '9') || c == '_') { all = false; } }
            if all { return false; }
        }
        if asn_is_coff() && asn_has_sub(s, "$") { return false; }
        if asn_is_macho() {
            let seg, sec, ty = asn_parse_macho_section(s);
            if seg == "__OBJC" || (seg == "__DATA" && starts_with(sec, "__objc_")) { return false; }
            if seg == "__DATA" && sec == "__cfstring" { return false; }
            if seg == "__TEXT" && (ty & 2) != 0 { return false; }
        }
    }
    if asn_kernel && starts_with(val_name(g), "__") { return false; }
    return true;
}

// ModuleAddressSanitizer::ShouldUseMachOGlobalsSection
fn asn_use_macho_globals_section() -> bool {
    if !asn_is_macho() { return false; }
    let t = asn_tt;
    if tt_is_macosx(t) && !tt_macosx_version_lt(t, 10, 11, 0) { return true; }
    if tt_is_ios(t) && !tt_os_version_lt(t, 9, 0, 0) { return true; }
    if tt_is_watchos(t) && !tt_os_version_lt(t, 2, 0, 0) { return true; }
    if t.os == TOS_DriverKit { return true; }
    if t.os == TOS_XROS { return true; }
    return false;
}

// ModuleAddressSanitizer::getGlobalMetadataSection
fn asn_global_metadata_section() -> const u8[:] {
    if asn_is_coff() { return ".ASAN$GL"; }
    if asn_is_elf() { return "asan_globals"; }
    if asn_is_macho() { return "__DATA,__asan_globals,regular"; }
    write_stderr("LLVM ERROR: ModuleAddressSanitizer not implemented for object file format\n");
    exit(1);
    return "";
}

// ModuleAddressSanitizer::getRedzoneSizeForGlobal(SizeInBytes)
fn asn_redzone_for_global(size: u64) -> u64 {
    let max_rz: u64 = 1 << 18;
    let min_rz = asn_redzone_for_scale(asn_scale);
    var rz: u64 = 0;
    if size <= min_rz / 2 {
        rz = min_rz - size;
    } else {
        rz = (size / min_rz / 4) * min_rz;
        if rz < min_rz { rz = min_rz; }
        if rz > max_rz { rz = max_rz; }
        if size % min_rz != 0 { rz += min_rz - (size % min_rz); }
    }
    return rz;
}

// ModuleAddressSanitizer::getOrCreateModuleName
fn asn_get_module_name() -> i32 {
    if asn_module_name < 0 {
        let mid = modules[asn_m].module_id;
        let s: const u8[:] = if mid >= 0 { sbytes(mid) } else { "" };
        asn_module_name = asn_private_global_for_string(asn_m, s, false, "___asan_gen_module");
    }
    return asn_module_name;
}

// a getOrInsertComdat(Name)
fn asn_comdat(name: const u8[:]) -> i32 { wpd_get_or_insert_comdat(asn_m, name) }

// ModuleAddressSanitizer::SetComdatForGlobalMetadata(G, Metadata, InternalSuffix)
fn asn_set_comdat_for_metadata(g: i32, md: i32, suffix: const u8[:]) {
    var c = globs[glob_of(g)].comdat;
    if c < 0 {
        if vals[g].name < 0 { set_name(g, "___asan_gen_anon_global"); }
        if suffix.len > 0 && gv_has_local_linkage(g) { c = asn_comdat(str(val_name(g), suffix)); }
        else { c = asn_comdat(val_name(g)); }
        if asn_is_coff() {
            comdats[c].kind = 3;
            if gv_linkage(g) == LK_PRIVATE { ig_set_linkage(g, LK_INTERNAL); }
        }
        globs[glob_of(g)].comdat = c;
    }
    globs[glob_of(md)].comdat = globs[glob_of(g)].comdat;
}

// GlobalValue::dropLLVMManglingEscape
fn asn_drop_escape(n: const u8[:]) -> const u8[:] { if n.len > 0 && n[0] == 1 { n[1..] } else { n } }

// ModuleAddressSanitizer::CreateMetadataGlobal(Initializer, OriginalName)
fn asn_create_metadata_global(init: i32, name: const u8[:]) -> i32 {
    let lk = if asn_is_macho() { LK_INTERNAL } else { LK_PRIVATE };
    let md = san_new_gvar(asn_m, vals[init].ty, false, lk, init, str("__asan_global_", asn_drop_escape(name)));
    globs[glob_of(md)].section = intern(asn_global_metadata_section());
    asn_set_large_section(md);
    return md;
}

// ModuleAddressSanitizer::CreateAsanModuleDtor: the insertion point (its return)
fn asn_create_module_dtor() -> i32 {
    let empty: i32[0] = [];
    let f = san_create_with_default_attr(asn_m, ty_func_of(T_VOID, empty[..], false), LK_INTERNAL, "asan.module_dtor");
    ce_add_fn_attr(f, AK_NoUnwind);
    san_append_to_used_list(asn_m, "llvm.used", [f]);
    let bb = create_block_after(f, -1, "");
    globs[glob_of(f)].is_decl = 0;
    let r = create_inst(OP_RET, T_VOID, []);
    block_append_inst(bb, r);
    asn_dtor_fn = f;
    return r;
}

fn asn_cptr(v: i32) -> i32 { ce_cast(OP_PTRTOINT, v, asn_intptr) }

// a call through the module builder (IRB at the constructor's terminator, or detached without one)
fn asn_module_call(c: AsnCallee, argsv: const i32[:]) {
    if asn_ctor_fn < 0 { return; }
    irb_set_before(block_terminator(func_entry(asn_ctor_fn)));
    irb_set_prefix("");
    irb_prefixed = false;
    irb_dl = -1;
    san_call(c.f, c.fty, argsv);
}
// IRBuilder<> IrbDtor(CreateAsanModuleDtor()); IrbDtor.CreateCall(...)
fn asn_dtor_call(c: AsnCallee, argsv: const i32[:]) {
    let r = asn_create_module_dtor();
    asn_irb_before(r);
    irb_dl = -1;
    san_call(c.f, c.fty, argsv);
}

// an associated metadata node !{ptr G}
fn asn_set_associated(md: i32, g: i32) {
    let n = md_get(MK_TUPLE, -1, [md_value(g)], false);
    glob_set_md(md, MDK_ASSOCIATED, n);
}

fn asn_struct_of(es: const i32[:]) -> i32 {
    let at = ints.len as i32;
    for e in es { ints.push(e); }
    return ty_struct_run(at, es.len, false);
}

// ModuleAddressSanitizer::InstrumentGlobalsCOFF
fn asn_instrument_globals_coff(gs: const i32[:], inits: const i32[:]) {
    var mds: i32[>..<] = [];
    for k in gs.len {
        let init = inits[k];
        let g = gs[k];
        let md = asn_create_metadata_global(init, val_name(g));
        asn_set_associated(md, g);
        mds.push(md);
        let sz = dl_alloc_size(vals[init].ty);
        if (sz & (sz - 1)) != 0 { fatal("internal: asan: global metadata will not be padded appropriately"); }
        globs[glob_of(md)].align = (log2_exact(sz) + 1) as u8;
        asn_set_comdat_for_metadata(g, md, "");
    }
    if mds.len > 0 { san_append_to_used_list(asn_m, "llvm.compiler.used", mds); }
}

// the RegisteredFlag of the ELF and Mach-O schemes
fn asn_registered_flag() -> i32 {
    let rf = san_new_gvar(asn_m, asn_intptr, false, LK_COMMON, asn_ci(0), "___asan_globals_registered");
    ig_set_visibility(rf, 1);
    return rf;
}

// ModuleAddressSanitizer::instrumentGlobalsELF
fn asn_instrument_globals_elf(gs: const i32[:], inits: const i32[:], unique_id: const u8[:]) {
    let use_comdat = asn_odr_indicator && unique_id.len > 0;
    var mds: i32[>..<] = [];
    for k in gs.len {
        let g = gs[k];
        let md = asn_create_metadata_global(inits[k], val_name(g));
        asn_set_associated(md, g);
        mds.push(md);
        if use_comdat { asn_set_comdat_for_metadata(g, md, unique_id); }
    }
    if mds.len > 0 { san_append_to_used_list(asn_m, "llvm.compiler.used", mds); }
    let rf = asn_registered_flag();
    let sec = asn_global_metadata_section();
    let start = san_new_gvar(asn_m, asn_intptr, false, LK_EXTERN_WEAK, -1, str("__start_", sec));
    ig_set_visibility(start, 1);
    let stop = san_new_gvar(asn_m, asn_intptr, false, LK_EXTERN_WEAK, -1, str("__stop_", sec));
    ig_set_visibility(stop, 1);
    if asn_ctor_global { asn_module_call(asn_register_elf_globals, [asn_cptr(rf), asn_cptr(start), asn_cptr(stop)]); }
    if asn_dtor_global && mds.len > 0 {
        asn_dtor_call(asn_unregister_elf_globals, [asn_cptr(rf), asn_cptr(start), asn_cptr(stop)]);
    }
}

// ModuleAddressSanitizer::InstrumentGlobalsMachO
fn asn_instrument_globals_macho(gs: const i32[:], inits: const i32[:]) {
    let lty = asn_struct_of([asn_intptr, asn_intptr]);
    var ls: i32[>..<] = [];
    for k in gs.len {
        let init = inits[k];
        let g = gs[k];
        let md = asn_create_metadata_global(init, val_name(g));
        let binder = c_aggregate(lty, [op(init, 0), asn_cptr(md)]);
        let l = san_new_gvar(asn_m, lty, false, LK_INTERNAL, binder, str("__asan_binder_", val_name(g)));
        globs[glob_of(l)].section = intern("__DATA,__asan_liveness,regular,live_support");
        ls.push(l);
    }
    if ls.len > 0 { san_append_to_used_list(asn_m, "llvm.compiler.used", ls); }
    let rf = asn_registered_flag();
    if asn_ctor_global { asn_module_call(asn_register_image_globals, [asn_cptr(rf)]); }
    if asn_dtor_global { asn_dtor_call(asn_unregister_image_globals, [asn_cptr(rf)]); }
}

// ModuleAddressSanitizer::InstrumentGlobalsWithMetadataArray
fn asn_instrument_globals_array(gs: const i32[:], inits: const i32[:]) {
    let n = gs.len;
    let aty = ty_array(vals[inits[0]].ty, n);
    let all = san_new_gvar(asn_m, aty, false, LK_INTERNAL, c_aggregate(aty, inits), "");
    if asn_scale > 3 { globs[glob_of(all)].align = (asn_scale + 1) as u8; }
    if asn_ctor_global { asn_module_call(asn_register_globals, [asn_cptr(all), asn_ci(n as u64)]); }
    if asn_dtor_global { asn_dtor_call(asn_unregister_globals, [asn_cptr(all), asn_ci(n as u64)]); }
}

// ModuleAddressSanitizer::poisonOneInitializer(GlobalInit)
fn asn_poison_one_initializer(f: i32) {
    if func_is_decl(f) { asn_fail("a declared function in llvm.global_ctors with dynamically initialized globals"); }
    let entry = func_entry(f);
    var ip = block_first(entry);
    while ip >= 0 && (iop(ip) == OP_PHI || inst_is_eh_pad(ip)) { ip = inst_next(ip); }
    if ip < 0 { asn_fail("a global constructor without an insertion point"); }
    asn_irb_before(ip);
    irb_head = true;
    san_call(asn_poison_globals.f, asn_poison_globals.fty, [asn_cptr(asn_get_module_name())]);
    var bb = func_first_block(f);
    let none: i32[0] = [];
    while bb >= 0 {
        let t = block_terminator(bb);
        if t >= 0 && iop(t) == OP_RET {
            let c = create_inst(OP_CALL, T_VOID, [asn_unpoison_globals.f]);
            insts[inst_of(c)].ty2 = asn_unpoison_globals.fty;
            inst_insert_before(c, t);
        }
        bb = block_next(bb);
    }
}

// ModuleAddressSanitizer::createInitializerPoisonCalls
fn asn_create_initializer_poison_calls() {
    let gv = ig_module_gvar(asn_m, "llvm.global_ctors", true);
    if gv < 0 || !ig_has_init(gv) { return; }
    let ca = ig_init(gv);
    if vals[ca].kind != VK_CARRAY { return; }
    for k in nops(ca) {
        let cs = op(ca, k);
        if vals[cs].kind == VK_AGGZERO { continue; }
        let f = op(cs, 1);
        if vals[f].kind != VK_FUNC { continue; }
        if val_name(f) == "asan.module_ctor" { continue; }
        let p = op(cs, 0);
        var prio: u64 = cint_lo(p);
        if ty_bits(vals[p].ty) > 64 && cint_hi(p) != 0 { prio = 0xFFFFFFFFFFFFFFFF; }
        if prio <= asn_ctor_priority() as u64 { continue; }
        asn_poison_one_initializer(f);
    }
}

// ModuleAddressSanitizer::instrumentGlobals(IRB, &CtorComdat)
fn asn_instrument_globals() -> bool {
    var excluded: i32[>..<] = [];
    if asn_kernel {
        var a = modules[asn_m].first_alias;
        while a >= 0 {
            if starts_with(val_name(a), "__") {
                let b = ig_aliasee_object(a);
                if b >= 0 && vals[b].kind == VK_GVAR { excluded.push(b); }
            }
            a = globs[glob_of(a)].next;
        }
    }
    var to_change: i32[>..<] = [];
    var g0 = modules[asn_m].first_gvar;
    while g0 >= 0 {
        var ex = false;
        for x in excluded { if x == g0 { ex = true; } }
        if !ex && asn_should_instrument_global(g0) { to_change.push(g0); }
        g0 = globs[glob_of(g0)].next;
    }
    let n = to_change.len;
    let ip = asn_intptr;
    let gsty = asn_struct_of([ip, ip, ip, ip, ip, ip, ip, ip]);
    var new_globals: i32[>..<] = [];
    var inits: i32[>..<] = [];
    let min_rz = asn_redzone_for_scale(asn_scale);
    for g in to_change {
        let gx = globs[glob_of(g)];
        var name_for_global: u8[>..] = [];
        name_for_global.append(val_name(g));
        let dm = inm_demangle(name_for_global);
        let name_gv = asn_private_global_for_string(asn_m, sbytes(dm), true, "___asan_gen_global");
        let ty = gx.vty;
        let size = dl_alloc_size(ty) as u64;
        let rz = asn_redzone_for_global(size);
        let rzty = ty_array(T_I8, rz as i64);
        let nty = asn_struct_of([ty, rzty]);
        let ninit = c_aggregate(nty, [ig_init(g), c_null(rzty)]);
        var lk = gv_linkage(g);
        if gx.is_const != 0 && lk == LK_PRIVATE { lk = LK_INTERNAL; }
        let ng = ig_new_gvar(asn_m, nty, gx.is_const != 0, lk, ninit, gx.tls, gx.addrspace as i64);
        ig_insert_global_before(ng, g);
        ig_copy_attributes_from(ng, g);
        globs[glob_of(ng)].comdat = gx.comdat;
        globs[glob_of(ng)].align = (log2_exact(min_rz as i64) + 1) as u8;
        globs[glob_of(ng)].unnamed = 0;
        if asn_is_macho() && gx.section < 0 && gx.is_const != 0 {
            let init = ig_init(g);
            if asn_is_cstring(init) { globs[glob_of(ng)].section = intern("__TEXT,__asan_cstring,regular"); }
        }
        // copyMetadata(G, 0)
        for k in gx.nmd { glob_add_md(ng, md_att[gx.md + 2 * k], md_att[gx.md + 2 * k + 1]); }
        ig_rauw(g, ng);
        ig_take_name(ng, g);
        ig_erase_global(g, false);
        new_globals.push(ng);
        var odr = c_null(ip);
        var instrumented = ng;
        let can_alias = asn_is_elf() || asn_is_macho() || asn_is_wasm();
        if can_alias && asn_private_alias {
            let ga = new_glob(VK_ALIAS, ty_ptr(gx.addrspace as i64), -1, 1);
            let ag = glob_of(ga);
            globs[ag].module = asn_m;
            globs[ag].vty = nty;
            globs[ag].addrspace = gx.addrspace;
            ig_set_linkage(ga, LK_PRIVATE);
            set_op(ga, 0, ng);
            module_append_global(ga);
            instrumented = ga;
        }
        if gv_has_local_linkage(ng) {
            odr = c_all_ones(ip);
        } else if asn_odr_indicator {
            let sym = ig_new_gvar(asn_m, T_I8, false, lk, c_null(T_I8), globs[glob_of(ng)].tls, dl_globals_as);
            module_append_global(sym);
            set_name(sym, str("__odr_asan_gen_", name_for_global));
            ig_set_visibility(sym, globs[glob_of(ng)].vis);
            globs[glob_of(sym)].dll = globs[glob_of(ng)].dll;
            globs[glob_of(sym)].align = 1;
            odr = asn_cptr(sym);
        }
        let dyn: u64 = if (gx.sanitizer & 8) != 0 { 1 } else { 0 };
        let init = c_aggregate(gsty, [asn_cptr(instrumented), asn_ci(size), asn_ci(size + rz), asn_cptr(name_gv),
                                      asn_cptr(asn_get_module_name()), asn_ci(dyn), c_null(ip), odr]);
        inits.push(init);
    }
    var used: i32[>..<] = [];
    for g in new_globals { if vals[g].name >= 0 && val_name(g).len > 0 { used.push(g); } }
    san_append_to_used_list(asn_m, "llvm.compiler.used", used);
    var ctor_comdat = true;
    if asn_globals_gc && asn_is_elf() {
        var uid: u8[>..] = [];
        ig_unique_module_id(asn_m, uid);
        asn_instrument_globals_elf(new_globals, inits, uid);
    } else if n == 0 {
        ctor_comdat = asn_is_elf();
    } else {
        ctor_comdat = false;
        if asn_globals_gc && asn_is_coff() { asn_instrument_globals_coff(new_globals, inits); }
        else if asn_globals_gc && asn_use_macho_globals_section() { asn_instrument_globals_macho(new_globals, inits); }
        else { asn_instrument_globals_array(new_globals, inits); }
    }
    if asn_cl_initializers { asn_create_initializer_poison_calls(); }
    return ctor_comdat;
}

// ConstantDataSequential::isCString
fn asn_is_cstring(c: i32) -> bool {
    let t = vals[c].ty;
    if !ty_is_array(t) || ty_elem(t) != T_I8 { return false; }
    let n = types[t].cnt as i64;
    if n == 0 { return false; }
    if vals[c].kind == VK_AGGZERO { return n == 1; }
    if vals[c].kind != VK_CDARRAY && vals[c].kind != VK_CARRAY { return false; }
    for k in n {
        let e = op(c, k);
        let z = vals[e].kind == VK_CINT && cint_lo(e) == 0;
        if k == n - 1 { if !z { return false; } } else if z { return false; }
    }
    return true;
}

// ModuleAddressSanitizer::GetAsanVersion
fn asn_version() -> i64 { if asn_long_size == 32 && tt_is_android(asn_tt) { 9 } else { 8 } }

// ModuleAddressSanitizer::instrumentModule
fn asn_instrument_module(m: i32) -> bool {
    asn_ctor_fn = -1;
    asn_dtor_fn = -1;
    asn_module_name = -1;
    asn_module_initialize_callbacks();
    var f = modules[m].first_func;
    while f >= 0 { asn_remove_incompatible_fn_attributes(f); f = globs[glob_of(f)].next; }
    if asn_ctor_global {
        if asn_kernel {
            asn_ctor_fn = san_create_ctor(m, "asan.module_ctor");
        } else {
            var vc: u8[>..] = [];
            if asn_version_check { vc.append(str("__asan_version_mismatch_check_v", asn_version())); }
            asn_ctor_fn = asn_create_ctor_and_init(m, "asan.module_ctor", "__asan_init", vc);
        }
    }
    var ctor_comdat = true;
    if asn_cl_globals { ctor_comdat = asn_instrument_globals(); }
    let prio = asn_ctor_priority();
    if asn_ctor_comdat && asn_is_elf() && ctor_comdat {
        if asn_ctor_fn >= 0 {
            globs[glob_of(asn_ctor_fn)].comdat = asn_comdat("asan.module_ctor");
            san_append_to_global_array(m, "llvm.global_ctors", asn_ctor_fn, prio, asn_ctor_fn);
        }
        if asn_dtor_fn >= 0 {
            globs[glob_of(asn_dtor_fn)].comdat = asn_comdat("asan.module_dtor");
            san_append_to_global_array(m, "llvm.global_dtors", asn_dtor_fn, prio, asn_dtor_fn);
        }
    } else {
        if asn_ctor_fn >= 0 { san_append_to_global_array(m, "llvm.global_ctors", asn_ctor_fn, prio, -1); }
        if asn_dtor_fn >= 0 { san_append_to_global_array(m, "llvm.global_dtors", asn_dtor_fn, prio, -1); }
    }
    return true;
}
