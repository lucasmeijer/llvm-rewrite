// FunctionImportPass as opt runs it (llvm/lib/Transforms/IPO/FunctionImport.cpp: FunctionImportPass::run and the
// start of doImportingForModuleForTest). opt's test entry point reads -summary-file with
// getModuleSummaryIndexForFile, which only reads bitcode: a file that cannot be loaded is reported ("Error loading
// file ...") and the module is left alone (PreservedAnalyses::all()). A bitcode summary fails loudly: jai reads no
// bitcode, so the import itself (ComputeCrossModuleImportForModuleForTest, renameModuleForThinLTO,
// FunctionImporter::importFunctions, which also needs the source modules as bitcode) is not ported.

fi_cl: struct {
    summary_file: string;   // -summary-file
};

// the cl::opts of FunctionImport.cpp; only -summary-file matters before the index is loaded
fi_parse_cl_opt :: (name: string, value: string, has_value: bool) -> bool {
    if name == "summary-file" {
        if !has_value fatal("option -summary-file needs a value");
        fi_cl.summary_file = copy_string(value);
        return true;
    }
    if name == "force-import-all" || name == "import-instr-limit" || name == "import-cutoff" ||
       name == "import-instr-evolution-factor" || name == "import-hot-evolution-factor" || name == "import-hot-multiplier" ||
       name == "import-critical-multiplier" || name == "import-cold-multiplier" || name == "print-imports" ||
       name == "print-import-failures" || name == "compute-dead" || name == "enable-import-metadata" ||
       name == "import-all-index" || name == "import-declaration" || name == "thinlto-workload-def" ||
       name == "thinlto-move-ctxprof-trees" {
        return true;
    }
    return false;
}

// The error getModuleSummaryIndex(ForFile) reports for a file that is not bitcode (BitcodeReader.cpp initStream,
// hasInvalidBitcodeHeader), "" if the file is bitcode, or the error of opening it.
summary_file_load_error :: (path: string) -> string {
    data, ok := read_entire_file(path, log_errors = false);
    if !ok return "No such file or directory";
    if data.count & 3 return "Invalid bitcode signature";
    if data.count >= 4 && data[0] == 0xDE && data[1] == 0xC0 && data[2] == 0x17 && data[3] == 0x0B return "";   // wrapper
    if data.count < 4 return "file too small to contain bitcode header";
    if data[0] != #char "B" || data[1] != #char "C" || data[2] != 0xC0 || data[3] != 0xDE return "file doesn't start with bitcode header";
    return "";
}

function_import_run :: () -> Preserved {
    if fi_cl.summary_file.count == 0 {
        // report_fatal_error("error: -function-import requires -summary-file\n")
        write_string("LLVM ERROR: error: -function-import requires -summary-file\n\n", to_standard_error = true);
        exit(134);
    }
    err := summary_file_load_error(fi_cl.summary_file);
    if err.count == 0 fatal("function-import: '%' is a bitcode summary; reading bitcode is not supported", fi_cl.summary_file);
    write_string(tprint("Error loading file '%': %\n", fi_cl.summary_file, err), to_standard_error = true);
    return PRESERVE_ALL;
}
