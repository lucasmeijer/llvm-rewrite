// LowerEmuTLS: adds the __emutls_v.<name> control variable (and the __emutls_t.<name> initial-value template) of
// every thread-local global, for targets that use emulated TLS. Port of llvm/lib/CodeGen/LowerEmuTLS.cpp
// (runOnModule / LowerEmuTLSPass::run, addEmuTlsVar, copyLinkageVisibility) and TargetMachine::useEmulatedTLS
// (CommandFlags.cpp: -emulated-tls, else Triple::hasDefaultEmulatedTLS).
import std;
import ir;
import irutil;
import triple;
import flags;
import knownbits;
import ipo_globals;
import datalayout;
import instsimplify;

// TM.Options.EmulatedTLS
fn emutls_enabled(m: i32) -> bool {
    if flag_given("emulated-tls") { return flag_bool("emulated-tls", true); }
    let t = triple_parse(if modules[m].triple >= 0 { sbytes(modules[m].triple) } else { "" });
    // Triple::hasDefaultEmulatedTLS
    return (tt_is_android(t) && tt_android_version_lt(t, 29)) || t.os == TOS_OpenBSD || tt_is_windows_cygwin(t) ||
        t.env == TENV_OpenHOS || t.os == TOS_LiteOS;
}

fn emutls_named_global(m: i32, name: const u8[:]) -> i32 {
    let v = symtab_lookup(modules[m].symtab, intern(name));
    return if v >= 0 && vals[v].kind == VK_GVAR { v } else { -1 };
}

// Module::getOrInsertGlobal(Name, Ty): an existing global of any kind is returned as is
fn emutls_get_or_insert_global(m: i32, name: const u8[:], ty: i32) -> i32 {
    let ex = symtab_lookup(modules[m].symtab, intern(name));
    if ex >= 0 {
        if vals[ex].kind != VK_GVAR { fatal(str("llc: lower-emutls: '", name, "' is not a global variable")); }
        return ex;
    }
    let gv = ig_new_gvar(m, ty, false, LK_EXTERNAL, -1, 0, 0);
    globs[glob_of(gv)].is_decl = 1;
    module_append_global(gv);
    set_name(gv, name);
    return gv;
}

fn emutls_comdat_in_module(m: i32, c: i32) -> bool {
    var lists: i32[3] = [modules[m].first_func, modules[m].first_gvar, modules[m].first_ifunc];
    for l in 3 {
        var go = lists[l];
        while go >= 0 { if globs[glob_of(go)].comdat == c { return true; } go = globs[glob_of(go)].next; }
    }
    return false;
}

// copyLinkageVisibility (setLinkage, setVisibility, setDSOLocal, getOrInsertComdat(to's name))
fn emutls_copy_linkage_visibility(m: i32, from: i32, to: i32) {
    let fg = glob_of(from);
    let tg = glob_of(to);
    globs[tg].linkage = globs[fg].linkage;
    globs[tg].vis = globs[fg].vis;
    globs[tg].dso_local = globs[fg].dso_local;
    let fc = globs[fg].comdat;
    if fc >= 0 {
        let nm = intern(val_name(to));
        var nc: i32 = -1;
        for x, k in comdats { if x.name == nm && emutls_comdat_in_module(m, k as i32) { nc = k as i32; } }
        if nc < 0 {
            nc = comdats.len as i32;
            comdats.push(Comdat { name: nm, kind: 0 });
        }
        globs[tg].comdat = nc;
        comdats[nc].kind = comdats[fc].kind;
    }
}

// Value::getPointerAlignment of a global variable
fn emutls_gv_pointer_align(v: i32) -> i64 {
    let g = globs[glob_of(v)];
    if g.align != 0 { return 1 << (g.align - 1); }
    if ty_is_sized(g.vty) {
        if gv_is_strong_definition(v) { return gv_preferred_align(v); }
        return dl_align(g.vty, true);
    }
    return 1;
}

fn emutls_log2_align(a: i64) -> u8 {
    var k: u8 = 1;
    while (1 << (k - 1)) < a { k++; }
    return k;
}

// addEmuTlsVar
fn emutls_add_var(m: i32, gv: i32) -> bool {
    let name = val_name(gv);
    var vname: u8[>..] = [];
    vname.append("__emutls_v.");
    vname.append(name);
    if emutls_named_global(m, vname) >= 0 { return false; }
    var init: i32 = -1;
    let has_init = nops(gv) > 0;
    if has_init {
        init = op(gv, 0);
        // an all-zero initializer: no template, the runtime zeroes new TLS variables
        if vals[init].kind == VK_AGGZERO || (vals[init].kind == VK_CINT && cint_is_zero(init)) { init = -1; }
    }
    // { word size, word align, ptr (per-thread, set at run time), ptr templ }: an unnamed identified struct
    let word = T_I64;
    let st = ty_named_struct(-1);
    let at = ints.len as i32;
    ints.push(word);
    ints.push(word);
    ints.push(T_PTR);
    ints.push(T_PTR);
    ty_set_body(st, at, 4, false);
    let ev = emutls_get_or_insert_global(m, vname, st);
    emutls_copy_linkage_visibility(m, gv, ev);
    if !has_init { return true; }
    let gvty = globs[glob_of(gv)].vty;
    let gva = emutls_gv_pointer_align(gv);
    var tmpl: i32 = -1;
    if init >= 0 {
        var tname: u8[>..] = [];
        tname.append("__emutls_t.");
        tname.append(name);
        tmpl = emutls_get_or_insert_global(m, tname, gvty);
        globs[glob_of(tmpl)].is_const = 1;
        ig_set_initializer(tmpl, init);
        globs[glob_of(tmpl)].align = emutls_log2_align(gva);
        emutls_copy_linkage_visibility(m, gv, tmpl);
    }
    let c_size = c_int(word, dl_store_size(gvty));
    let c_align = c_int(word, gva);
    let c_np = c_null(T_PTR);
    let c_tmpl = if tmpl >= 0 { tmpl } else { c_np };
    let elems: i32[4] = [c_size, c_align, c_np, c_tmpl];
    ig_set_initializer(ev, c_aggregate(st, elems[..]));
    // max(ABI align of the word type, ABI align of ptr)
    globs[glob_of(ev)].align = emutls_log2_align(max(dl_align(word, true), dl_align(T_PTR, true)));
    return true;
}

// LowerEmuTLS::runOnModule (llc: only when TM.useEmulatedTLS(); opt's lower-emutls always runs)
fn lower_emu_tls_run(m: i32) -> bool {
    var tls: i32[>..<] = [];
    var g = modules[m].first_gvar;
    while g >= 0 {
        if globs[glob_of(g)].tls != 0 { tls.push(g); }
        g = globs[glob_of(g)].next;
    }
    var changed = false;
    for v in tls { if emutls_add_var(m, v) { changed = true; } }
    return changed;
}
