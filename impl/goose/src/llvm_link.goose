// llvm-link: port of llvm/tools/llvm-link/llvm-link.cpp (main, linkFiles, loadFile). opt.goose's main calls
// llvm_link_main when the binary is invoked as llvm-link (build.sh links bin/llvm-link to bin/opt).
//
// Not ported (fail loudly): -override, -import / -summary-index (FunctionImport), archives, bitcode input and
// output (only -S), the verifier (llvm-link verifies its inputs and output; goose has no verifier yet).
import std;
import os;
import ir;
import parser;
import printer;
import linker;
import lexer;

fn llvm_link_main() {
    let av = args();
    var files: u8[][>..] = [];
    var output: u8[>..] = [];
    output.append("-");
    var emit_text = false;
    var only_needed = false;
    var internalize = false;
    var i = 1;
    while i < av.len {
        var a = av[i];
        if starts_with(a, "--") && a.len > 2 { a = a[1..]; }
        if a == "-S" { emit_text = true; }
        else if a == "-o" { i++; if i < av.len { output.clear(); output.append(av[i]); } }
        else if starts_with(a, "-o=") { output.clear(); output.append(a[3..]); }
        else if a == "-only-needed" { only_needed = true; }
        else if a == "-internalize" { internalize = true; }
        else if a == "-suppress-warnings" { lk_suppress_warnings = true; }
        else if a == "-f" || a == "-disable-lazy-loading" || a == "-disable-verify" || a == "-v" { }
        else if a == "-disable-debug-info-type-map" { write_stderr("llvm-link: -disable-debug-info-type-map is not supported yet\n"); exit(1); }
        else if starts_with(a, "-") && a.len > 1 {
            write_stderr(str("llvm-link: unsupported option '", av[i], "'\n"));
            exit(1);
        }
        else { files.push(a); }
        i++;
    }
    if !emit_text { write_stderr("llvm-link: only textual output (-S) is supported\n"); exit(1); }
    if files.len == 0 { write_stderr("llvm-link: Not enough positional command line arguments specified!\n"); exit(1); }
    init_ir();
    // llvm-link.cpp: Context.enableDebugTypeODRUniquing() (-disable-debug-info-type-map fails loudly above)
    odr_uniquing_types = true;
    perr_prog.append("llvm-link");
    parse_infer_datalayout = false;
    // the composite: Module("llvm-link", Context)
    let composite = new_module();
    modules[composite].module_id = intern("llvm-link");
    modules[composite].source_filename = intern("llvm-link");
    lk_dst = composite;
    lk_note_comdats(composite, 0);
    var flags: i64 = 0;
    if only_needed { flags |= LKF_LINK_ONLY_NEEDED; }
    // linkFiles: the first file gets only OverrideFromSrc; internalization starts with the second
    var applicable = flags & LKF_OVERRIDE_FROM_SRC;
    var internalize_linked = false;
    for f in files {
        var probe: u8[>..] = [];
        if !read_file(f, probe) {
            write_stderr(str(av[0], ": No such file or directory: '", f, "'\n"));
            exit(1);
        }
        let c0 = comdats.len;
        parse_module(f);
        let m = cur_module;
        lk_note_comdats(m, c0);
        ml_flags = applicable;
        ml_internalize_cb = internalize_linked;
        lk_has_error = false;
        if ml_run(m) {
            write_stderr(str("error: ", lk_error_text, "\n"));
            exit(1);
        }
        internalize_linked = internalize;
        applicable = flags;
    }
    cur_module = composite;
    print_module(composite);
    if output == "-" { write_stdout(out); }
    else if !write_file(output, out) { write_stderr("llvm-link: cannot write output\n"); exit(1); }
}
