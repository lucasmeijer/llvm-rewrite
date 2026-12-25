// The small module passes the LTO pipelines add (PassBuilder::addRequiredLTOPreLinkPasses and friends).
// Ports of:
//   llvm/lib/Transforms/Utils/CanonicalizeAliases.cpp   (canonicalize-aliases)
//   llvm/lib/Transforms/Utils/NameAnonGlobals.cpp       (name-anon-globals)
// misc_passes.goose registers and dispatches them (MP_CANONICALIZE_ALIASES, MP_NAME_ANON_GLOBALS).
import std;
import psi;
import ir;
import md5;
import ipoutil;
import ipo_globals;
import irutil;
import instinfo;
import gen_iids;
import flags;
import os;
import cfi;
import ltt;
import wpd;
import summary_yaml;
import gen_attrs;
import parser;

// canonicalizeAlias: an alias's aliasee with every alias inside it replaced by that alias's own canonical aliasee
recursive fn ca_canonicalize(c: i32, changed: bool&) -> i32 {
    if c < 0 { return c; }
    let k = vals[c].kind as i64;
    if k == VK_ALIAS {
        let old = op(c, 0);
        let na = ca_canonicalize(old, changed);
        if na != old {
            set_op(c, 0, na);
            changed = true;
        }
        return na;
    }
    if k != VK_CEXPR { return c; }
    // CE->getWithOperands(Ops): the same expression when no operand changed
    let n = nops(c);
    let mark = ca_stack.len;
    var same = true;
    for j in n {
        let o = op(c, j);
        let no = ca_canonicalize(o, changed);
        if no != o { same = false; }
        ca_stack.push(no);
    }
    var r = c;
    if !same { r = cst_get(VK_CEXPR, vals[c].ty as i32, csts[vals[c].sub], ca_stack[mark..]); }
    ca_stack.resize(mark);
    return r;
}
var ca_stack: i32[>..<];

// CanonicalizeAliasesPass::run
fn canonicalize_aliases_run(m: i32) -> bool {
    var changed = false;
    var ga = modules[m].first_alias;
    while ga >= 0 {
        ca_canonicalize(ga, changed);
        ga = globs[glob_of(ga)].next;
    }
    return changed;
}

fn na_has_name(v: i32) -> bool { vals[v].name >= 0 && strs[vals[v].name].len > 0 }

// ModuleHasher::get: the MD5 of the names of the defined, non-local named functions then variables
fn na_module_hash(m: i32, out: u8[>..]&) {
    md5_init();
    var f = modules[m].first_func;
    while f >= 0 {
        if !ig_is_declaration(f) && !gv_has_local_linkage(f) && na_has_name(f) { md5_update(sbytes(vals[f].name)); }
        f = globs[glob_of(f)].next;
    }
    var g = modules[m].first_gvar;
    while g >= 0 {
        if !ig_is_declaration(g) && !gv_has_local_linkage(g) && na_has_name(g) { md5_update(sbytes(vals[g].name)); }
        g = globs[glob_of(g)].next;
    }
    md5_final();
    md5_hex(out);
}

// nameUnamedGlobals: "anon.<module hash>.<n>" for every unnamed global object (functions, variables, ifuncs),
// then every unnamed alias
fn name_anon_globals_run(m: i32) -> bool {
    var hash: u8[>..] = [];
    var count: i64 = 0;
    var changed = false;
    var lists: i32[4] = [modules[m].first_func, modules[m].first_gvar, modules[m].first_ifunc, modules[m].first_alias];
    for l in 4 {
        var v = lists[l];
        while v >= 0 {
            if !na_has_name(v) {
                if hash.len == 0 { na_module_hash(m, hash); }
                set_name(v, str("anon.", hash, ".", count));
                count++;
                changed = true;
            }
            v = globs[glob_of(v)].next;
        }
    }
    return changed;
}

// ---------------------------------------------------------------------------------------------
// The LTO post-link module passes that only act on CFI type tests, devirtualization intrinsics, value profiles
// or variadic lowering for GPU targets. Ported up to their early exit; they fail loudly when the module has what
// they would transform.
//   (cross-dso-cfi and globalsplit are full ports in cfi.goose, wholeprogramdevirt in wpd.goose)
//   llvm/lib/Transforms/IPO/LowerTypeTests.cpp                       (lowertypetests: lower(); drop-type-tests)
//   llvm/lib/Transforms/IPO/ExpandVariadics.cpp                      (expand-variadics)
//   llvm/lib/Transforms/Instrumentation/IndirectCallPromotion.cpp    (pgo-icall-prom)

fn lto_unsupported(pass: const u8[:], what: const u8[:]) {
    write_stderr(str("opt: ", pass, ": ", what, " is not implemented yet in the Goose opt\n"));
    exit(1);
}

// Intrinsic::getDeclarationIfExists for a non-overloaded intrinsic
fn lto_get_intrinsic(m: i32, name: const u8[:]) -> i32 {
    let f = symtab_lookup(modules[m].symtab, intern(name));
    if f < 0 || vals[f].kind != VK_FUNC { return -1; }
    return f;
}
fn lto_used(f: i32) -> bool { f >= 0 && has_uses(f) }

// Module::getModuleFlag(Key) != nullptr
fn lto_has_module_flag(m: i32, key: const u8[:]) -> bool {
    for nm in named_mds {
        if nm.module != m || sbytes(nm.name) != "llvm.module.flags" { continue; }
        for j in nm.nops {
            let f = md_ops[nm.ops + j];
            if f < 0 || mds[f].nops < 3 { continue; }
            let k = md_op(f, 1);
            if k >= 0 && mds[k].kind == MK_STRING && sbytes(mds[k].extra) == key { return true; }
        }
    }
    return false;
}

// CrossDSOCFI::runOnModule (cfi.goose)
fn cross_dso_cfi_run(m: i32) -> bool { return cross_dso_cfi_port(m); }

// splitGlobals: only modules that use type tests or type-checked loads (cfi.goose splits)
fn globalsplit_run(m: i32) -> bool {
    if !lto_used(lto_get_intrinsic(m, "llvm.type.test")) && !lto_used(lto_get_intrinsic(m, "llvm.type.checked.load")) &&
       !lto_used(lto_get_intrinsic(m, "llvm.type.checked.load.relative")) {
        return false;
    }
    return globalsplit_port(m);
}

// WholeProgramDevirtPass: runForTesting from the command line (wpd.goose; the LTO pipeline's construction with no
// summaries is the same without the -wholeprogramdevirt-* summary options)
fn wholeprogramdevirt_run(m: i32) -> bool { return wpd_run(m); }

// LowerTypeTestsPass: runForTesting from the command line, LowerTypeTestsModule(M, nullptr, nullptr).lower() in
// the LTO pipeline; without summary options both are lower() with no summaries (ltt.goose)
fn lowertypetests_run(m: i32) -> bool {
    let act = flag_str("lowertypetests-summary-action");
    if act.len > 0 && act != "none" && act != "import" && act != "export" {
        sy_fatal(str("for the --lowertypetests-summary-action option: Cannot find option named '", act, "'!"));
    }
    // runForTesting: the summary read from -lowertypetests-read-summary (empty without), written afterwards
    let rd = flag_str("lowertypetests-read-summary");
    sy_reset();
    if rd.len > 0 { sy_read(rd, str("-lowertypetests-read-summary: ", rd)); }
    lt_export = act == "export";
    lt_import = act == "import";
    let changed = ltt_lower(m);
    lt_export = false;
    lt_import = false;
    let wr = flag_str("lowertypetests-write-summary");
    if wr.len > 0 { sy_write(wr, str("-lowertypetests-write-summary: ", wr)); }
    return changed;
}

// dropTypeTests(M, TypeTestFunc, ShouldDropAll)
fn dtt_drop(f: i32, drop_all: bool) {
    // make_early_inc_range(TypeTestFunc.uses())
    var calls: i32[>..<] = [];
    var u = first_use(f);
    while u >= 0 { calls.push(use_user(u)); u = use_next(u); }
    var users: i32[>..<] = [];
    for ci in calls {
        if !is_inst(ci) || iop(ci) != OP_CALL { fatal("internal: drop-type-tests: a use of llvm.type.test that is not a call"); }
        users.clear();
        var x = first_use(ci);
        while x >= 0 { users.push(use_user(x)); x = use_next(x); }
        for a in users {
            if is_inst(a) && iop(a) == OP_CALL && call_iid(a) == IID_assume { inst_erase_from_parent(a); }
        }
        if has_uses(ci) {
            if !drop_all {
                var y = first_use(ci);
                while y >= 0 {
                    let w = use_user(y);
                    if !is_inst(w) || (iop(w) != OP_PHI && iop(w) != OP_SELECT) { fatal("internal: drop-type-tests: a type test used by something other than an assume, phi or select"); }
                    y = use_next(y);
                }
            }
            rauw(ci, c_int(T_I1, 1));
        }
        inst_erase_from_parent(ci);
    }
}

// dropTypeTests(M, ShouldDropAll)
fn drop_type_tests_run(m: i32, drop_all: bool) -> bool {
    let tt = lto_get_intrinsic(m, "llvm.type.test");
    if tt >= 0 { dtt_drop(tt, drop_all); }
    let ptt = lto_get_intrinsic(m, "llvm.public.type.test");
    if ptt >= 0 { dtt_drop(ptt, drop_all); }
    if tt < 0 && ptt < 0 { return false; }
    // GV.eraseMetadata(MD_vcall_visibility) on every global variable
    let k = md_kind_id("vcall_visibility");
    var g = modules[m].first_gvar;
    while g >= 0 {
        let gi = glob_of(g);
        let at = globs[gi].md;
        var keep: i32 = 0;
        for j in globs[gi].nmd {
            if md_att[at + 2 * j] == k { continue; }
            md_att[at + 2 * keep] = md_att[at + 2 * j];
            md_att[at + 2 * keep + 1] = md_att[at + 2 * j + 1];
            keep++;
        }
        globs[gi].nmd = keep;
        g = globs[gi].next;
    }
    return true;
}

// ExpandVariadics::runOnModule (Mode = Optimize, or -expand-variadics-override): VariadicABIInfo::create has
// nothing for x86
fn expand_variadics_run(m: i32) -> bool {
    if flag_given("expand-variadics-override") && flag_str("expand-variadics-override") == "disable" { return false; }
    let t = if modules[m].triple >= 0 { sbytes(modules[m].triple) } else { "" };
    if starts_with(t, "amdgcn") || starts_with(t, "r600") || starts_with(t, "wasm32") || starts_with(t, "nvptx") {
        lto_unsupported("expand-variadics", "targets with a VariadicABIInfo (AMDGPU, WebAssembly, NVPTX)");
    }
    return false;
}

// promoteIndirectCalls: only calls with value profile (!prof !{!"VP", ...}) metadata are promoted
fn pgo_icall_prom_run(m: i32) -> bool {
    // PGOIndirectCallPromotion::run: MAM.getResult<ProfileSummaryAnalysis>(M) first (later passes see it cached)
    psi_get(m);
    if flag_bool("disable-icp", false) { return false; }
    if flag_bool("enable-vtable-profile-use", false) { lto_unsupported("pgo-icall-prom", "-enable-vtable-profile-use"); }
    let prof = md_kind_id("prof");
    var f = modules[m].first_func;
    while f >= 0 {
        var b = func_first_block(f);
        while b >= 0 {
            var i = block_first(b);
            while i >= 0 {
                if is_callbase(i) {
                    let p = inst_get_md(i, prof);
                    if p >= 0 && mds[p].nops > 0 {
                        let s = md_op(p, 0);
                        if s >= 0 && mds[s].kind == MK_STRING && sbytes(mds[s].extra) == "VP" {
                            lto_unsupported("pgo-icall-prom", "indirect call promotion from value profiles");
                        }
                    }
                }
                i = inst_next(i);
            }
            b = block_next(b);
        }
        f = globs[glob_of(f)].next;
    }
    return false;
}

// ---------------------------------------------------------------------------------------------
// ForceFunctionAttrsPass (llvm/lib/Transforms/IPO/ForceFunctionAttrs.cpp): -force-attribute /
// -force-remove-attribute ([function:]attribute, repeatable). -forceattrs-csv-path fails loudly.

fn fa_has(f: i32, k: i64) -> bool { aset_has(alist_fn(globs[glob_of(f)].attrs), k) }

// hasConflictingFnAttr
fn fa_conflicting(k: i64, f: i32) -> bool {
    if k == AK_AlwaysInline { return fa_has(f, AK_NoInline) || fa_has(f, AK_OptimizeNone); }
    if k == AK_NoInline { return fa_has(f, AK_AlwaysInline); }
    if k == AK_OptimizeNone { return fa_has(f, AK_AlwaysInline) || fa_has(f, AK_MinSize) || fa_has(f, AK_OptimizeForSize) || fa_has(f, AK_OptimizeForDebugging); }
    if k == AK_MinSize { return fa_has(f, AK_OptimizeNone) || fa_has(f, AK_OptimizeForDebugging); }
    if k == AK_OptimizeForSize { return fa_has(f, AK_OptimizeNone) || fa_has(f, AK_OptimizeForDebugging); }
    if k == AK_OptimizeForDebugging { return fa_has(f, AK_OptimizeNone) || fa_has(f, AK_MinSize) || fa_has(f, AK_OptimizeForSize); }
    return false;
}

// Function::addFnAttr(Kind) / removeFnAttr(Kind)
fn fa_add(f: i32, k: i64) {
    if k <= 0 || ATTR_CLASSES[k] as i64 != 0 { lto_unsupported("forceattrs", str("forcing the attribute '", ATTR_NAMES[k], "', which takes a value")); }
    let g = glob_of(f);
    let s = alist_fn(globs[g].attrs);
    var xs: i32[>..<] = [];
    for j in aset_n(s) { xs.push(aset_attr(s, j)); }
    xs.push(attr_enum(k));
    globs[g].attrs = alist_with_fn(globs[g].attrs, aset_get(xs));
}
fn fa_remove(f: i32, k: i64) {
    let g = glob_of(f);
    let s = alist_fn(globs[g].attrs);
    var xs: i32[>..<] = [];
    for j in aset_n(s) { let a = aset_attr(s, j); if attrs[a].kind as i64 != k { xs.push(a); } }
    globs[g].attrs = alist_with_fn(globs[g].attrs, aset_get(xs));
}

// ParseFunctionAndAttr: the attribute kind for f, 0 (Attribute::None) when it names another function or no
// known attribute
fn fa_parse(s: const u8[:], f: i32) -> i64 {
    var text = s;
    let c = find(s, ":");
    if c >= 0 {
        let fname = if vals[f].name >= 0 { sbytes(vals[f].name) } else { "" };
        if s[..c] != fname { return 0; }
        text = s[c + 1..];
    }
    let k = attr_kind_by_name(text);
    return if k < 0 { 0 } else { k };
}

fn forceattrs_run(m: i32) -> bool {
    if flag_given("forceattrs-csv-path") && flag_str("forceattrs-csv-path").len > 0 { lto_unsupported("forceattrs", "-forceattrs-csv-path"); }
    var adds: i32[>..<] = [];
    var removes: i32[>..<] = [];
    for x in cl_flags {
        let n = sbytes(x.name);
        if n == "force-attribute" { adds.push(x.value); }
        else if n == "force-remove-attribute" { removes.push(x.value); }
    }
    if adds.len == 0 && removes.len == 0 { return false; }
    var f = modules[m].first_func;
    while f >= 0 {
        for a in adds {
            let k = fa_parse(sbytes(a), f);
            if k == 0 || fa_has(f, k) || fa_conflicting(k, f) { continue; }
            // addRequiredFnAttrs
            if k == AK_OptimizeNone && !fa_has(f, AK_NoInline) { fa_add(f, AK_NoInline); }
            fa_add(f, k);
        }
        for r in removes {
            let k = fa_parse(sbytes(r), f);
            if k == 0 || !fa_has(f, k) { continue; }
            // wouldRemoveRequiredFnAttr
            if k == AK_NoInline && fa_has(f, AK_OptimizeNone) { continue; }
            fa_remove(f, k);
        }
        f = globs[glob_of(f)].next;
    }
    return true;
}

// ---------------------------------------------------------------------------------------------
// FunctionImportPass (llvm/lib/Transforms/IPO/FunctionImport.cpp, doImportingForModuleForTest): opt's form reads
// the index from -summary-file as bitcode (getModuleSummaryIndexForFile). The missing-file and load errors are
// ported (logAllUnhandledErrors: the module stays unchanged); importing from a bitcode index fails loudly.
fn function_import_run(m: i32) {
    let path = flag_str("summary-file");
    if path.len == 0 {
        // report_fatal_error("error: -function-import requires -summary-file\n")
        write_stderr("LLVM ERROR: error: -function-import requires -summary-file\n\n");
        exit(1);
    }
    var buf: u8[>..] = [];
    if !read_file(path, buf) {
        write_stderr(str("Error loading file '", path, "': No such file or directory\n"));
        return;
    }
    // BitcodeReader initStream / hasInvalidBitcodeHeader
    var err: const u8[:] = "";
    if (buf.len & 3) != 0 { err = "Invalid bitcode signature"; }
    else if buf.len >= 4 && buf[0] == 0xDE && buf[1] == 0xC0 && buf[2] == 0x17 && buf[3] == 0x0B { err = ""; }
    else if buf.len < 4 { err = "file too small to contain bitcode header"; }
    else if !(buf[0] == 'B' && buf[1] == 'C' && buf[2] == 0xC0 && buf[3] == 0xDE) { err = "file doesn't start with bitcode header"; }
    if err.len > 0 {
        write_stderr(str("Error loading file '", path, "': ", err, "\n"));
        return;
    }
    lto_unsupported("function-import", "reading a bitcode -summary-file");
}
