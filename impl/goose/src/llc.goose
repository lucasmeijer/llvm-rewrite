// llc: parse, run the IR half of the codegen pipeline (up to x86-isel), print the module.
// Port of the parts of llvm/tools/llc/llc.cpp that run before instruction selection (argument handling, the
// SetDataLayout callback, codegen::setFunctionAttributes). The pass pipeline itself is cg_pipeline.goose.
// Only `-stop-before=x86-isel` is supported: there is no Goose backend yet, so anything else fails loudly.
import std;
import os;
import ir;
import parser;
import printer;
import flags;
import passmgr;
import triple;
import datalayout;
import tli;
import cg_pipeline;

// llc.cpp's SetDataLayout callback sees the module's `target triple` before the parser reads anything that
// depends on the data layout: the first `target triple = "..."` among the leading target definitions.
fn llc_prescan_triple(src: const u8[:], out: u8[>..]&) {
    var i: i64 = 0;
    while i < src.len {
        var e = i;
        while e < src.len && src[e] != '\n' { e++; }
        var s = i;
        while s < e && (src[s] == ' ' || src[s] == '\t' || src[s] == '\r') { s++; }
        let line = src[s..e];
        i = e + 1;
        if line.len == 0 || line[0] == ';' { continue; }
        if starts_with(line, "source_filename") { continue; }
        if starts_with(line, "target") {
            let q = find(line, "triple");
            if q < 0 { continue; }
            let rest = line[q..];
            let a = find(rest, "\"");
            if a < 0 { return; }
            let r2 = rest[a + 1..];
            let b = find(r2, "\"");
            if b < 0 { return; }
            out.append(r2[..b]);
            return;
        }
        return;
    }
}

// -mattr: cl::list, CommaSeparated; SubtargetFeatures::AddFeature lowercases and adds a missing '+'
fn llc_add_mattr(v: const u8[:]) {
    var st: i64 = 0;
    for j in 0..v.len + 1 {
        if j < v.len && v[j] != ',' { continue; }
        let f = v[st..j];
        st = j + 1;
        if f.len == 0 { continue; }
        if cl_mattr.len > 0 { cl_mattr.push(','); }
        if f[0] != '+' && f[0] != '-' { cl_mattr.push('+'); }
        for c in f { cl_mattr.push(if c >= 'A' && c <= 'Z' { c + 32 } else { c }); }
    }
}

fn main() {
    let av = args();
    var input: u8[>..] = [];
    var output: u8[>..] = [];
    var stop_before: u8[>..] = [];
    var mtriple: u8[>..] = [];
    var i = 1;
    while i < av.len {
        var a = av[i];
        if starts_with(a, "--") && a.len > 2 { a = a[1..]; }
        if a == "-o" { i++; if i < av.len { output.clear(); output.append(av[i]); } }
        else if starts_with(a, "-o=") { output.clear(); output.append(a[3..]); }
        else if a == "-O0" { cg_opt_level = 0; }
        else if a == "-O1" { cg_opt_level = 1; }
        else if a == "-O2" { cg_opt_level = 2; }
        else if a == "-O3" { cg_opt_level = 3; }
        else if starts_with(a, "-stop-before=") {
            stop_before.clear(); stop_before.append(a[13..]);
            if stop_before != "x86-isel" {
                if !cg_set_stop(stop_before, false) { write_stderr(str("llc: unsupported -stop-before=", stop_before, "\n")); exit(1); }
                stop_before.clear(); stop_before.append("x86-isel");
            }
        }
        else if starts_with(a, "-start-after=") {
            if !cg_set_start(a[13..], true) { write_stderr(str("llc: unsupported ", a, "\n")); exit(1); }
        }
        else if starts_with(a, "-start-before=") {
            if !cg_set_start(a[14..], false) { write_stderr(str("llc: unsupported ", a, "\n")); exit(1); }
        }
        else if starts_with(a, "-stop-after=") {
            if !cg_set_stop(a[12..], true) { write_stderr(str("llc: unsupported ", a, "\n")); exit(1); }
            stop_before.clear(); stop_before.append("x86-isel");
        }
        else if starts_with(a, "-mtriple=") { mtriple.clear(); triple_normalize(a[9..], mtriple); }
        else if a == "-mtriple" { i++; if i < av.len { mtriple.clear(); triple_normalize(av[i], mtriple); } }
        else if a == "-mcpu" { i++; if i < av.len { cl_mcpu.clear(); cl_mcpu.append(av[i]); } }
        else if starts_with(a, "-mcpu=") { let v = av[i][6 + (av[i].len - a.len)..]; cl_mcpu.clear(); cl_mcpu.append(v); }
        else if starts_with(a, "-mattr=") { llc_add_mattr(a[7..]); }
        else if a == "-mattr" { i++; if i < av.len { llc_add_mattr(av[i]); } }
        else if starts_with(a, "-") && a.len > 1 {
            // cl::opt accepts one or two leading dashes
            let lead: i64 = if starts_with(a, "--") { 2 } else { 1 };
            let eq = find(a, "=");
            let name = if eq < 0 { a[lead..] } else { a[lead..eq] };
            var value = if eq < 0 { "" } else { a[eq + 1..] };
            if !cg_flag_known(name) {
                write_stderr(str("llc: unsupported option '", av[i], "'\n"));
                exit(1);
            }
            // a cl::opt whose value is required takes the next argument when there is no '='
            if eq < 0 && cg_flag_takes_value(name) {
                i++;
                if i >= av.len { write_stderr(str("llc: option '", a, "' requires a value\n")); exit(1); }
                value = av[i];
            }
            flag_set(name, value);
        }
        else { input.clear(); input.append(a); }
        i++;
    }
    if stop_before != "x86-isel" {
        write_stderr("llc: code generation is not implemented yet in the Goose llc (only -stop-before=x86-isel)\n");
        exit(1);
    }
    if input.len == 0 || input == "-" { write_stderr("llc: no input file (reading stdin is not supported)\n"); exit(1); }
    var text: u8[>..] = [];
    if !read_file(input, text) { write_stderr(str("llc: could not open input file '", input, "'\n")); exit(1); }
    // SetDataLayout: the target's data layout replaces the module's (TheTarget->createDataLayout())
    var tt: u8[>..] = [];
    if mtriple.len > 0 { tt.append(mtriple); } else { llc_prescan_triple(text, tt); }
    if tt.len == 0 { tt.append("x86_64-unknown-linux-gnu"); }
    var dl: u8[>..] = [];
    if !compute_x86_datalayout(tt, dl) { write_stderr(str("llc: target triple '", tt, "' is not supported (only x86)\n")); exit(1); }
    cl_datalayout.append(dl);
    init_ir();
    parse_module(input);
    if mtriple.len > 0 { modules[cur_module].triple = intern(mtriple); }
    var ct: u8[>..] = [];
    if modules[cur_module].triple >= 0 && sbytes(modules[cur_module].triple).len > 0 { ct.append(sbytes(modules[cur_module].triple)); }
    else { ct.append(tt); }
    if !cg_is_x86_64_elf(ct) { write_stderr(str("llc: target triple '", ct, "' is not supported (only x86-64 ELF)\n")); exit(1); }
    // a module without a triple: the TargetMachine is the default triple's (sys::getDefaultTargetTriple), the
    // module keeps its empty triple; the passes see the TM's triple through the module while they run
    let saved_triple = modules[cur_module].triple;
    let no_triple = saved_triple < 0 || sbytes(saved_triple).len == 0;
    if no_triple { modules[cur_module].triple = intern(tt); }
    cg_set_function_attributes(cur_module);
    var tli_err: u8[>..] = [];
    tli_check_cl_builtins(tli_err);
    if tli_err.len > 0 { write_stderr(str("llc: ", tli_err, "\n")); exit(1); }
    cg_run(cur_module);
    if no_triple { modules[cur_module].triple = saved_triple; }
    if errbuf.len > 0 { write_stderr(errbuf); }
    print_module(cur_module);
    if output.len == 0 || output == "-" { write_stdout(out); }
    else if !write_file(output, out) { write_stderr("llc: cannot write output\n"); exit(1); }
}
