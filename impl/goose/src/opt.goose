// opt: parse, run the -passes= pipeline, print. Command line follows LLVM's opt.
import std;
import os;
import ir;
import veclib;
import remarks;
import parser;
import printer;
import flags;
import passmgr;
import layoutstats;
import tli;
import triple;
import pipelines;
import llvm_link;
import summary;
import ipo_globals;
import verifier;
import wpd;
import instrumentor_cfg;

fn main() {
    let av = args();
    // one binary for opt and llvm-link (build.sh links bin/llvm-link to bin/opt): dispatch on argv[0]'s base name
    if av.len > 0 {
        let a0 = av[0];
        var b: i64 = 0;
        for c, k in a0 { if c == '/' { b = k + 1; } }
        if a0[b..] == "llvm-link" { llvm_link_main(); return; }
    }
    var input: u8[>..] = [];
    var output: u8[>..] = [];
    var pipeline: u8[>..] = [];
    var have_pipeline = false;
    var emit_text = false;
    var disable_output = false;
    var layout_stats = false;
    var march: u8[>..] = [];
    var olevel: u8[>..] = [];
    var print_pipeline = false;
    var i = 1;
    while i < av.len {
        var a = av[i];
        // opt accepts --x as well as -x
        if starts_with(a, "--") && a.len > 2 { a = a[1..]; }
        if a == "-S" { emit_text = true; }
        else if a == "-f" { }   // -f: write binary output to a terminal (no effect on -S)
        else if a == "-disable-output" { disable_output = true; }
        else if a == "-goose-layout-stats" { layout_stats = true; }
        else if a == "-o" { i++; if i < av.len { output.clear(); output.append(av[i]); } }
        else if starts_with(a, "-o=") { output.clear(); output.append(a[3..]); }
        else if starts_with(a, "-passes=") {
            // cl::opt keeps the last occurrence (LLVM's opt runs only the last -passes)
            pipeline.clear();
            pipeline.append(a[8..]);
            have_pipeline = true;
        }
        else if a == "-passes" {
            // cl::opt<std::string> also takes its value as the next argument
            pipeline.clear();
            i++;
            if i < av.len { pipeline.append(av[i]); }
            have_pipeline = true;
        }
        else if a == "-O0" || a == "-O1" || a == "-O2" || a == "-O3" || a == "-Os" || a == "-Oz" {
            // optdriver.cpp: -O# is -passes="default<O#>"
            if olevel.len > 0 { write_stderr("Cannot specify multiple -O#\n"); exit(1); }
            olevel.append(a[1..]);
        }
        else if a == "-goose-print-pipeline" { print_pipeline = true; }
        else if starts_with(a, "-data-layout=") { cl_datalayout.append(a[13..]); }
        else if a == "-data-layout" { i++; if i < av.len { cl_datalayout.clear(); cl_datalayout.append(av[i]); } }
        // codegen's -march: only read when opt creates a TargetMachine (the module triple names an architecture)
        else if starts_with(a, "-march=") { march.clear(); march.append(a[7..]); }
        else if starts_with(a, "-mtriple=") { triple_normalize(a[9..], cl_mtriple); }
        else if a == "-mtriple" { i++; if i < av.len { triple_normalize(av[i], cl_mtriple); } }
        // cl::opt<std::string> (ValueRequired): "-aa-pipeline basic-aa" takes the next argument
        else if a == "-aa-pipeline" { i++; if i < av.len { flag_set("aa-pipeline", av[i]); } }
        // cl::list<std::string> / cl::opt<std::string>: "-x v" takes the next argument (Internalize.cpp)
        else if a == "-internalize-public-api-list" || a == "-internalize-public-api-file" { i++; if i < av.len { flag_set(a[1..], av[i]); } }
        // TargetLibraryInfo options (optdriver.cpp): cl::list, "-x=v" or "-x v"
        else if a == "-disable-simplify-libcalls" { tli_cl_disable_all = true; }
        else if starts_with(a, "-disable-builtin=") { tli_cl_disable.append(a[17..]); tli_cl_disable.push('\n'); }
        else if a == "-disable-builtin" { i++; if i < av.len { tli_cl_disable.append(av[i]); tli_cl_disable.push('\n'); } }
        else if starts_with(a, "-enable-builtin=") { tli_cl_enable.append(a[16..]); tli_cl_enable.push('\n'); }
        else if a == "-enable-builtin" { i++; if i < av.len { tli_cl_enable.append(av[i]); tli_cl_enable.push('\n'); } }
        else if starts_with(a, "-mattr=") {
            // cl::list, CommaSeparated; SubtargetFeatures::AddFeature lowercases and adds a missing '+'
            var st: i64 = 7;
            for j in 7..a.len + 1 {
                if j < a.len && a[j] != ',' { continue; }
                let f = a[st..j];
                st = j + 1;
                if f.len == 0 { continue; }
                if cl_mattr.len > 0 { cl_mattr.push(','); }
                if f[0] != '+' && f[0] != '-' { cl_mattr.push('+'); }
                for c in f { cl_mattr.push(if c >= 'A' && c <= 'Z' { c + 32 } else { c }); }
            }
        }
        else if starts_with(a, "-mcpu=") { cl_mcpu.append(a[6..]); }
        else if a == "-mcpu" { i++; if i < av.len { cl_mcpu.append(av[i]); } }
        // -pass-remarks*=<regex> (DiagnosticHandler.cpp): only the plain name of a pass whose remarks are ported
        // (remarks.goose rm_ported_pass) is accepted
        else if starts_with(a, "-pass-remarks=") || starts_with(a, "-pass-remarks-missed=") || starts_with(a, "-pass-remarks-analysis=") {
            let eq = find(a, "=");
            let kind = if eq == 13 { RK_PASSED } else if a[14] == 'm' { RK_MISSED } else { RK_ANALYSIS };
            let pat = a[eq + 1..];
            if !rm_set_filter(kind, pat) { fatal(str("opt: ", a, " (optimization remarks of other passes, or a regex) is not supported yet")); }
            // wpd.goose, loop_unroll_and_jam.goose, hot_cold_split.goose, partial_inliner.goose read them as flags
            flag_set(a[1..eq], pat);
        }
        // setupLLVMOptimizationRemarks: a YAML remark file (stdout and the bitstream format are not supported)
        else if starts_with(a, "-pass-remarks-output=") {
            let path = a[21..];
            if path.len == 0 || path == "-" { fatal(str("opt: ", a, " (remarks on stdout) is not supported yet")); }
            rm_yaml = true;
            rm_yaml_path.resize(0);
            rm_yaml_path.append(path);
            opt_remarks_enabled = true;
        }
        else if starts_with(a, "-pass-remarks-filter=") {
            // a regex on the pass name: only a plain name
            let pat = a[21..];
            for c in pat { if !((c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || (c >= '0' && c <= '9') || c == '-' || c == '_') { fatal(str("opt: ", a, " (a regex) is not supported yet")); } }
            if pat.len > 0 { rm_yaml_filter = intern(pat); }
        }
        else if starts_with(a, "-pass-remarks-format=") {
            if a[21..] != "yaml" { fatal(str("opt: ", a, " is not supported yet")); }
        }
        else if a == "-pass-remarks-with-hotness" { rm_with_hotness = true; }
        else if starts_with(a, "-pass-remarks-hotness-threshold=") {
            // HotnessThresholdParser: a number ('auto', the PSI hot-count threshold, is not supported)
            let v, ok = parse_int(a[32..]);
            if !ok || v < 0 { fatal(str("opt: ", a, " is not supported yet")); }
            rm_hotness_threshold = v as u64;
            if v != 0 { rm_with_hotness = true; }
        }
        else if starts_with(a, "-opt-bisect-limit=") {
            let v, ok = parse_int(a[18..]);
            if !ok { write_stderr("opt: invalid -opt-bisect-limit\n"); exit(1); }
            bisect_limit = v;
        }
        else if starts_with(a, "-") && a.len > 1 {
            let eq = find(a, "=");
            let name = if eq < 0 { a[1..] } else { a[1..eq] };
            let value = if eq < 0 { "" } else { a[eq + 1..] };
            if !flag_known(name) {
                write_stderr(str("opt: unsupported option '", av[i], "'\n"));
                exit(1);
            }
            // a cl::opt with a value (not a bool) also takes "-x v"
            if eq < 0 && flag_takes_value(name) && i + 1 < av.len { i++; flag_set(name, av[i]); }
            else { flag_set(name, value); }
        }
        else { input.clear(); input.append(a); }
        i++;
    }
    if olevel.len > 0 {
        if have_pipeline { write_stderr("Cannot specify -O# and --passes=/--foo-pass, use -passes='default<O#>,other-pass'\n"); exit(1); }
        pipeline.append(str("default<", olevel, ">"));
        have_pipeline = true;
    }
    if print_pipeline {
        if !have_pipeline { write_stderr("opt: -goose-print-pipeline needs -passes or -O#\n"); exit(1); }
        init_ir();
        pb_print_pipeline(parse_pass_pipeline(pipeline));
        return;
    }
    // -vector-library: only the passes that read the vector tables through veclib.goose may run
    if vl_active() { vl_check_pipeline(pipeline); }
    if !emit_text && !disable_output { write_stderr("opt: only textual output (-S) is supported\n"); exit(1); }
    if input.len == 0 { write_stderr("opt: no input file\n"); exit(1); }
    // Constants.cpp's splat cl::opts: they decide how the parser already builds splat constants
    cl_ci_fixed_splat = flag_bool("use-constant-int-for-fixed-length-splat", false);
    cl_ci_scalable_splat = flag_bool("use-constant-int-for-scalable-splat", false);
    init_ir();
    parse_no_upgrade_debug_info = flag_bool("disable-upgrade-debug-info", false);
    // optdriver.cpp: Context.enableDebugTypeODRUniquing() unless -disable-debug-info-type-map
    odr_uniquing_types = !flag_bool("disable-debug-info-type-map", false);
    parse_module(input);
    // optdriver.cpp: -strip-debug runs StripDebugInfo right after parsing
    if flag_bool("strip-debug", false) { strip_debug_info(); }
    // -mtriple overrides the module's triple (M->setTargetTriple(Triple::normalize(TargetTriple)))
    if cl_mtriple.len > 0 { modules[cur_module].triple = intern(cl_mtriple); }
    // optdriver.cpp: verify the input before running any pass (unless -disable-verify)
    if !flag_bool("disable-verify", false) { verify_input_module(input); }
    if march.len > 0 && modules[cur_module].triple >= 0 {
        let ts = sbytes(modules[cur_module].triple);
        let e = find(ts, "-");
        let arch = if e < 0 { ts } else { ts[..e] };
        if arch.len > 0 && arch != "unknown" { write_stderr("opt: -march with a target triple is not supported yet\n"); exit(1); }
    }
    // optdriver: AssignGUIDPass::runOnModule + updateVCallVisibilityInModule under -whole-program-visibility
    wpd_opt_startup(cur_module);
    if flag_bool("thinlto-bc", false) {
        // optdriver: M->addModuleFlag(Module::Error, "EnableSplitLTOUnit", SplitLTOUnit) (+ "UnifiedLTO")
        opt_add_module_flag(cur_module, "EnableSplitLTOUnit", if flag_bool("thinlto-split-lto-unit", false) { 1 } else { 0 });
        if flag_bool("unified-lto", false) { opt_add_module_flag(cur_module, "UnifiedLTO", 1); }
    }
    set_function_attributes(cur_module);
    var tli_err: u8[>..] = [];
    tli_check_cl_builtins(tli_err);
    if tli_err.len > 0 { write_stderr(str("opt: ", tli_err, "\n")); exit(1); }
    if have_pipeline {
        if rm_yaml { rm_yaml_check_pipeline(pipeline); }
        let root = parse_pass_pipeline(pipeline);
        run_pipeline(root, cur_module);
    }
    if errbuf.len > 0 { write_stderr(errbuf); }
    // NewPMDriver: a pass reported an error (DiagnosticHandler::HasErrors): fail without writing the output
    if inm_had_error { exit(1); }
    if rm_yaml && !write_file(rm_yaml_path, rm_yaml_out) { write_stderr("opt: cannot write the remark file\n"); exit(1); }
    if layout_stats { layout_stats_print(); }
    if disable_output { return; }
    if flag_bool("module-summary", false) {
        // NewPMDriver: AssignGUIDPass, then PrintModulePass(EmitSummaryIndex = true)
        assign_guid_run(cur_module);
        print_module(cur_module);
        module_summary_print(cur_module, out);
    } else {
        print_module(cur_module);
    }
    if output.len == 0 || output == "-" { write_stdout(out); }
    else if !write_file(output, out) { write_stderr("opt: cannot write output\n"); exit(1); }
}

// Module::addModuleFlag(Module::Error, Key, uint32 Val): appended to !llvm.module.flags (created if missing)
fn opt_add_module_flag(m: i32, key: const u8[:], v: i64) {
    let flag = md_get(MK_TUPLE, -1, [md_value(c_int(T_I32, 1)), md_string(key), md_value(c_int(T_I32, v))], false);
    var nm: i64 = -1;
    for x, k in named_mds { if x.module == m && sbytes(x.name) == "llvm.module.flags" { nm = k; } }
    if nm < 0 {
        named_mds.push(NamedMd { name: intern("llvm.module.flags"), ops: md_ops.len as i32, nops: 0, module: m });
        nm = named_mds.len - 1;
    }
    let x = named_mds[nm];
    if (x.ops + x.nops) as i64 != md_ops.len {
        let at = md_ops.len as i32;
        for k in x.nops { md_ops.push(md_ops[x.ops + k]); }
        named_mds[nm].ops = at;
    }
    md_ops.push(flag);
    named_mds[nm].nops = x.nops + 1;
}

// codegen::setFunctionAttributes(M, CPU, Features, TuneCPU) as opt does it after parsing: only when the module
// triple names an architecture. -mcpu becomes "target-cpu" (unless present); -mattr is appended to
// "target-features".
fn set_function_attributes(m: i32) {
    if cl_mcpu.len == 0 && cl_mattr.len == 0 { return; }
    let t = modules[m].triple;
    if t < 0 { return; }
    let ts = sbytes(t);
    var e = find(ts, "-");
    let arch = if e < 0 { ts } else { ts[..e] };
    if arch.len == 0 || arch == "unknown" { return; }
    var f = modules[m].first_func;
    while f >= 0 {
        let g = glob_of(f);
        let l = globs[g].attrs;
        let s = alist_fn(l);
        var xs: i32[>..] = [];
        for k in aset_n(s) { xs.push(aset_attr(s, k)); }
        if cl_mcpu.len > 0 && aset_find_str_opt(s, "target-cpu") < 0 { xs.push(attr_str("target-cpu", cl_mcpu, true)); }
        if cl_mattr.len > 0 {
            let old = aset_find_str_opt(s, "target-features");
            var nf: u8[>..] = [];
            if old >= 0 && attrs[old].sval >= 0 && sbytes(attrs[old].sval).len > 0 { nf.append(sbytes(attrs[old].sval)); nf.push(','); }
            nf.append(cl_mattr);
            xs.push(attr_str("target-features", nf, true));
        }
        globs[g].attrs = alist_with_fn(l, aset_get(xs));
        f = globs[g].next;
    }
}

fn aset_find_str_opt(s: i32, key: const u8[:]) -> i32 {
    for k in aset_n(s) {
        let a = aset_attr(s, k);
        if attrs[a].kind == 0 && sbytes(attrs[a].skey) == key { return a; }
    }
    return -1;
}

// With a remark file every pass's remarks go to it: only pipelines whose passes have YAML-ported remarks (or none)
// are accepted. Names: pass names and adaptors; require<...> / invalidate<...> compute analyses, which emit none.
fn rm_yaml_check_pipeline(p: const u8[:]) {
    var k: i64 = 0;
    while k < p.len {
        var e = k;
        while e < p.len && p[e] != ',' && p[e] != '(' && p[e] != ')' && p[e] != '<' && p[e] != '>' { e++; }
        let name = p[k..e];
        var skip_args = false;
        if name.len > 0 {
            // adaptors, analyses, loop-vectorize (its remarks are built for YAML) and passes whose LLVM sources emit
            // no optimization remarks
            let names: const u8[:][] = ["function", "loop", "loop-mssa", "module", "cgscc", "require", "invalidate",
                "loop-vectorize", "verify", "instcombine", "inject-tli-mappings", "indvars", "debugify", "check-debugify",
                "simplifycfg", "loop-simplify", "lcssa", "sroa", "early-cse", "dce", "adce", "loop-rotate", "instsimplify",
                "mem2reg", "loop-instsimplify", "loop-simplifycfg", "reassociate", "sccp", "correlated-propagation",
                "transform-warning"];
            var ok = false;
            for n in names { if n == name { ok = true; } }
            if !ok { fatal(str("opt: -pass-remarks-output with the pass '", name, "' (its YAML remarks are not ported) is not supported yet")); }
            skip_args = true;
        }
        if skip_args && e < p.len && p[e] == '<' {
            var d: i64 = 0;
            while e < p.len { if p[e] == '<' { d++; } if p[e] == '>' { d--; if d == 0 { break; } } e++; }
        }
        k = e + 1;
    }
}
