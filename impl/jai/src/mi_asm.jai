// AsmPrinter for x86-64 ELF, AT&T syntax: the module-level .s structure llc emits (header, per-function
// header/body/footer, globals, aliases, weak references, idents, the GNU-stack note) through a text streamer that
// lays out comments like MCAsmStreamer (column 40, "# ").
// Ported from llvm/lib/CodeGen/AsmPrinter/AsmPrinter.cpp (doInitialization, emitFunctionHeader, emitFunctionBody,
// emitBasicBlockStart, emitConstantPool, emitJumpTableInfo, emitGlobalVariable, emitGlobalConstant*,
// lowerConstant, emitGlobalAlias, doFinalization), llvm/lib/Target/TargetLoweringObjectFile.cpp (getKindForGlobal),
// llvm/lib/CodeGen/TargetLoweringObjectFileImpl.cpp (ELF section selection), llvm/lib/MC/MCAsmStreamer.cpp
// (directive spelling, PrintQuotedString, comment layout) and llvm/lib/Target/X86/X86AsmPrinter.cpp /
// X86MCInstLower.cpp (operand lowering; instruction text comes from jai_cg_tables' AT&T printer).
//
// Relocation model: static (llc's default for x86_64-linux without -relocation-model).
//
// Use: asm_begin_module(); per defined function (in module order) build `mfn`, then asm_emit_function();
// finally asm_end_module() -> the text.

#scope_file

Asm_State :: struct {
    sb: String_Builder;
    column: s64;
    comments: [..] string;        // pending comments for the next line (MCAsmStreamer::CommentStream)
    section: string;              // the current section directive ("" = none yet)
    fn_number: s32;               // MachineFunction::getFunctionNumber of the next function
    anon_ids: Table(Value_Id, s64);
    next_anon: s64;
    addr_labels: Table(Value_Id, string);   // IR block -> its blockaddress symbol (MMI AddrLabelSymbols)
    tmp_counter: s64;                       // MCContext temp symbol numbering (.Ltmp<N>)
}

A: Asm_State;

#scope_export

// one line: text (already including its leading tab) and the pending comments, MCAsmStreamer::EmitEOL
asm_line :: (text: string) {
    append(*A.sb, text);
    if A.comments.count == 0 { append(*A.sb, #char "\n"); return; }
    // formatted_raw_ostream::UpdatePosition: a tab advances to the next multiple of 8, and not at all on one
    col := 0;
    for i: 0..text.count-1 { if text[i] == #char "\t" col += (8 - (col & 7)) & 7; else col += 1; }
    for c, k: A.comments {
        if k > 0 col = 0;
        if col < 40 append(*A.sb, slice(ASM_SPACES, 0, 40 - col)); else append(*A.sb, " ");
        append(*A.sb, "# ");
        append(*A.sb, c);
        append(*A.sb, "\n");
    }
    A.comments.count = 0;
}

ASM_SPACES :: "                                        ";   // 40
asm_comment :: (c: string) { array_add(*A.comments, copy_string(c,, allocator = temp)); }

asm_directive :: (name: string, args: string = "") {
    if args.count asm_line(str_join("\t", name, "\t", args)); else asm_line(str_join("\t", name));
}

asm_blank_line :: () { append(*A.sb, "\n"); }

// switchSection: prints only when the section changes
asm_switch_section :: (directive: string) {
    if A.section == directive return;
    A.section = copy_string(directive);
    // MCAsmStreamer::changeSection prints straight to the stream: pending comments stay for the next line
    append(*A.sb, directive);
    append(*A.sb, "\n");
}

// ---------------------------------------------------------------- symbols (Mangler::getNameWithPrefix)

asm_symbol_name :: (g: Value_Id) -> string {
    name := vname(g);
    if name.count == 0 {
        found, id := table_find(*A.anon_ids, g);
        if !found { id = A.next_anon; A.next_anon += 1; table_add(*A.anon_ids, g, id); }
        name = tprint("__unnamed_%", id + 1);
    }
    if name[0] == 1 return asm_quote_symbol(slice(name, 1, name.count - 1));
    is_private := glob(g).linkage == .PRIVATE;
    if is_private return asm_quote_symbol(tprint(".L%", name));
    return asm_quote_symbol(name);
}

// MCSymbol::print: names the assembler can't take bare are quoted
asm_quote_symbol :: (s: string) -> string {
    ok := s.count > 0 && !(s[0] >= #char "0" && s[0] <= #char "9");
    for i: 0..s.count-1 {
        c := s[i];
        if (c >= #char "a" && c <= #char "z") || (c >= #char "A" && c <= #char "Z") || (c >= #char "0" && c <= #char "9") continue;
        if c == #char "_" || c == #char "." || c == #char "$" || c == #char "@" continue;
        ok = false;
    }
    if ok return s;
    sb: String_Builder;
    sb.allocator = temp;
    append(*sb, "\"");
    for i: 0..s.count-1 {
        c := s[i];
        if c == #char "\"" append(*sb, "\\\""); else if c == #char "\\" append(*sb, "\\\\"); else if c == #char "\n" append(*sb, "\\n"); else append(*sb, c);
    }
    append(*sb, "\"");
    return builder_to_string(*sb,, allocator = temp);
}

asm_fn_label_prefix :: () -> string { return tprint(".LBB%_", mfn.function_number); }
asm_block_label :: (b: Mbb) -> string {   // ".LBB<function number>_<block number>"
    p := cast(*u8) ptemp_alloc(48);
    memcpy(p, ".LBB".data, 4);
    n := 4 + fmt_int_to(p + 4, mfn.function_number);
    p[n] = #char "_"; n += 1;
    n += fmt_int_to(p + n, mbb(b).number);
    return string.{n, p};
}

// ---------------------------------------------------------------- module begin / end

asm_begin_module :: () {
    A = .{};   // A.sb on the heap: llc releases temp after every function (mi_llc_codegen)
    asm_directive(".att_syntax");
    // AsmPrinter::doInitialization: .file with the source file name (ELF)
    asm_directive(".file", asm_quoted_string(ir.source_filename));
}

// Streaming the assembly to the output file function by function (asm_flush), instead of keeping the whole .s
// in A.sb plus a final copy of it (2x the .s size of RSS: 22 MB on SPASS -O0). asm_open_output("-") streams to
// stdout. On a fatal error the partial file is removed (fatal_cleanup_path), as LLVM's ToolOutputFile does.
asm_out: struct { file: File; is_open: bool; to_stdout: bool; };
asm_open_output :: (output: string) {
    if output == "-" { asm_out.to_stdout = true; return; }
    f, ok := file_open(output, for_writing = true, keep_existing_content = false, log_errors = false);
    if !ok fatal("could not write '%'", output);
    asm_out.file = f;
    asm_out.is_open = true;
    fatal_cleanup_path = copy_string(output);
}
asm_flush :: () {
    if asm_out.to_stdout { write_builder(*A.sb); return; }
    if asm_out.is_open && !file_write(*asm_out.file, *A.sb) fatal("could not write the output file");
}
asm_close_output :: () {
    asm_flush();
    if asm_out.is_open { file_close(*asm_out.file); asm_out.is_open = false; }
    fatal_cleanup_path = "";
}

// the rest of the module's text (after the functions), as a string
asm_end_module :: () -> string {
    asm_end_module_emit();
    return builder_to_string(*A.sb);
}
// the same, left in A.sb (llc streams it with asm_close_output)
asm_end_module_emit :: () {
    // doFinalization: global variables in module order
    for g: ir.m_globals asm_emit_global_variable(g);
    // hidden/protected declarations of functions
    for f: ir.m_functions {
        if !asm_is_declaration_for_linker(f) continue;
        asm_emit_visibility(f, false);
    }
    // aliases
    for a: ir.m_aliases asm_emit_global_alias(a);
    if ir.m_ifuncs.count fatal("unsupported: ifunc");
    // weak references (global_objects: functions, then variables)
    for f: ir.m_functions if glob(f).linkage == .EXTERN_WEAK && !is_intrinsic_fn(f) asm_directive(".weak", asm_symbol_name(f));
    for g: ir.m_globals if glob(g).linkage == .EXTERN_WEAK asm_directive(".weak", asm_symbol_name(g));
    // emitModuleIdents
    k := named_md_find("llvm.ident");
    if k >= 0 {
        for m: ir.named_md[k].ops {
            if ir.mds[m].nops == 0 continue;
            s := md_op(m, 0);
            asm_directive(".ident", asm_quoted_string(ir.mds[s].str));
        }
    }
    // the GNU-stack note (TargetLoweringObjectFileELF / AsmPrinter: non-executable stack)
    A.section = "";
    asm_line("\t.section\t\".note.GNU-stack\",\"\",@progbits");
}

is_intrinsic_fn :: (f: Value_Id) -> bool { return begins_with(vname(f), "llvm."); }

asm_is_declaration_for_linker :: (g: Value_Id) -> bool {
    return glob(g).linkage == .AVAILABLE_EXTERNALLY || is_declaration(g);
}

asm_emit_visibility :: (g: Value_Id, is_definition: bool) {
    v := glob(g).visibility;
    if v == 1 asm_directive(".hidden", asm_symbol_name(g));
    else if v == 2 asm_directive(".protected", asm_symbol_name(g));
}

// AsmPrinter::emitLinkage (ELF)
asm_emit_linkage :: (g: Value_Id) {
    l := glob(g).linkage;
    if l == {
        case .COMMON; #through;
        case .LINKONCE_ANY; #through;
        case .LINKONCE_ODR; #through;
        case .WEAK_ANY; #through;
        case .WEAK_ODR; asm_directive(".weak", asm_symbol_name(g));
        case .EXTERNAL; asm_directive(".globl", asm_symbol_name(g));
        case .PRIVATE; #through;
        case .INTERNAL; // nothing
        case; fatal("unsupported: linkage of '%' in the asm printer", vname(g));
    }
}

// ---------------------------------------------------------------- sections

Section_Kind :: enum u8 {
    TEXT; DATA; BSS; BSS_LOCAL; BSS_EXTERN; COMMON; READ_ONLY; READ_ONLY_WITH_REL; MERGEABLE_CSTRING1;
    MERGEABLE_CSTRING2; MERGEABLE_CSTRING4; MERGEABLE_CONST4; MERGEABLE_CONST8; MERGEABLE_CONST16;
    MERGEABLE_CONST32; THREAD_DATA; THREAD_BSS; THREAD_BSS_LOCAL;
}

is_null_or_undef_const :: (c: Value_Id) -> bool {
    k := vkind(c);
    if k == .C_UNDEF || k == .C_ZERO || k == .C_NULL return true;
    if k == .C_INT { w := const_int_value(c); for w if it != 0 return false; return true; }
    if k == .C_FP { w := const_fp_value(c); for w if it != 0 return false; return true; }
    if k == .C_DATA { n := const_data_count(c); for i: 0..cast(s64)n-1 if const_data_elt(c, cast(u64) i) != 0 return false; return true; }
    if k == .C_ARRAY || k == .C_STRUCT || k == .C_VECTOR { for i: 0..cast(s64)nops(c)-1 if !is_null_or_undef_const(op(c, cast(u32) i)) return false; return true; }
    return false;
}

// Constant::needsRelocation: refers to a global (or block address)
const_needs_relocation :: (c: Value_Id) -> bool {
    k := vkind(c);
    if is_global_value(k) || k == .C_BLOCKADDR || k == .C_DSO_EQUIV || k == .C_NO_CFI return true;
    if k == .C_ARRAY || k == .C_STRUCT || k == .C_VECTOR || k == .C_EXPR {
        // a - b of two addresses in the same section folds without a relocation; not modelled (rare)
        for i: 0..cast(s64)nops(c)-1 if const_needs_relocation(op(c, cast(u32) i)) return true;
    }
    return false;
}

is_null_terminated_string :: (c: Value_Id) -> bool {
    if vkind(c) == .C_DATA {
        n := const_data_count(c);
        if n == 0 || const_data_elt(c, n - 1) != 0 return false;
        for i: 0..cast(s64)n-2 if const_data_elt(c, cast(u64) i) == 0 return false;
        return true;
    }
    if vkind(c) == .C_ZERO return type_count(vtype(c)) == 1;
    return false;
}

// TargetLoweringObjectFile::getKindForGlobal (static relocation model)
asm_kind_for_global :: (g: Value_Id) -> Section_Kind {
    gr := glob(g);
    init := gv_initializer(g);
    suitable_for_bss := is_null_or_undef_const(init) && !gr.is_const && gr.section.count == 0;
    if gr.tls != 0 {
        if suitable_for_bss return ifx gr.linkage == .INTERNAL || gr.linkage == .PRIVATE then .THREAD_BSS_LOCAL else .THREAD_BSS;
        return .THREAD_DATA;
    }
    if gr.linkage == .COMMON return .COMMON;
    if suitable_for_bss {
        if gr.linkage == .INTERNAL || gr.linkage == .PRIVATE return .BSS_LOCAL;
        if gr.linkage == .EXTERNAL return .BSS_EXTERN;
        return .BSS;
    }
    if gr.is_const {
        if !const_needs_relocation(init) {
            if gr.unnamed_addr != 2 return .READ_ONLY;
            t := vtype(init);
            if type_kind(t) == .ARRAY && type_kind(type_elem(t)) == .INT {
                w := type_int_width(type_elem(t));
                if (w == 8 || w == 16 || w == 32) && is_null_terminated_string(init) {
                    if w == 8 return .MERGEABLE_CSTRING1;
                    if w == 16 return .MERGEABLE_CSTRING2;
                    return .MERGEABLE_CSTRING4;
                }
            }
            sz := dl_type_alloc_size(t);
            if sz == 4 return .MERGEABLE_CONST4;
            if sz == 8 return .MERGEABLE_CONST8;
            if sz == 16 return .MERGEABLE_CONST16;
            if sz == 32 return .MERGEABLE_CONST32;
            return .READ_ONLY;
        }
        return .READ_ONLY;   // static relocation model
    }
    return .DATA;
}

asm_kind_is_bss :: (k: Section_Kind) -> bool { return k == .BSS || k == .BSS_LOCAL || k == .BSS_EXTERN || k == .THREAD_BSS || k == .THREAD_BSS_LOCAL; }

// TargetLoweringObjectFileELF::SelectSectionForGlobal / getExplicitSectionGlobal: the section directive
asm_section_for_global :: (g: Value_Id, kind: Section_Kind, align: u64) -> string {
    gr := glob(g);
    if gr.section.count {
        name := gr.section;
        flags := "a";
        if kind == .TEXT flags = "ax";
        else if kind == .THREAD_DATA || kind == .THREAD_BSS || kind == .THREAD_BSS_LOCAL flags = "awT";
        else if !(kind == .READ_ONLY || (kind >= .MERGEABLE_CSTRING1 && kind <= .MERGEABLE_CONST32)) flags = "aw";
        type := ifx asm_kind_is_bss(kind) || begins_with(name, ".bss") || begins_with(name, ".tbss") then "@nobits" else "@progbits";
        if gr.comdat >= 0 {
            c := ir.comdats[gr.comdat].name;
            return tprint("\t.section\t%,\"%G\",%,%,comdat", name, flags, type, c);
        }
        return tprint("\t.section\t%,\"%\",%", name, flags, type);
    }
    if gr.comdat >= 0 {
        // a unique section per comdat group: .<kind prefix>.<name>
        c := ir.comdats[gr.comdat].name;
        prefix, flags, type := ".data", "aw", "@progbits";
        if kind == {
            case .TEXT; prefix, flags = ".text", "ax";
            case .BSS; #through; case .BSS_LOCAL; #through; case .BSS_EXTERN; prefix, type = ".bss", "@nobits";
            case .THREAD_DATA; prefix, flags = ".tdata", "awT";
            case .THREAD_BSS; #through; case .THREAD_BSS_LOCAL; prefix, flags, type = ".tbss", "awT", "@nobits";
            case .READ_ONLY; prefix, flags = ".rodata", "a";
            case .READ_ONLY_WITH_REL; prefix = ".data.rel.ro";
            case .MERGEABLE_CSTRING1; #through; case .MERGEABLE_CSTRING2; #through; case .MERGEABLE_CSTRING4; #through;
            case .MERGEABLE_CONST4; #through; case .MERGEABLE_CONST8; #through; case .MERGEABLE_CONST16; #through;
            case .MERGEABLE_CONST32; prefix, flags = ".rodata", "a";
        }
        return tprint("\t.section\t%.%,\"%G\",%,%,comdat", prefix, vname(g), flags, type, c);
    }
    if kind == {
        case .TEXT; return "\t.text";
        case .DATA; return "\t.data";
        case .BSS; #through; case .BSS_LOCAL; #through; case .BSS_EXTERN; return "\t.bss";
        case .READ_ONLY; return "\t.section\t.rodata,\"a\",@progbits";
        case .READ_ONLY_WITH_REL; return "\t.section\t.data.rel.ro,\"aw\",@progbits";
        case .THREAD_DATA; return "\t.section\t.tdata,\"awT\",@progbits";
        case .THREAD_BSS; #through; case .THREAD_BSS_LOCAL; return "\t.section\t.tbss,\"awT\",@nobits";
        case .MERGEABLE_CSTRING1; return tprint("\t.section\t.rodata.str1.%,\"aMS\",@progbits,1", align);
        case .MERGEABLE_CSTRING2; return tprint("\t.section\t.rodata.str2.%,\"aMS\",@progbits,2", align);
        case .MERGEABLE_CSTRING4; return tprint("\t.section\t.rodata.str4.%,\"aMS\",@progbits,4", align);
        case .MERGEABLE_CONST4; return "\t.section\t.rodata.cst4,\"aM\",@progbits,4";
        case .MERGEABLE_CONST8; return "\t.section\t.rodata.cst8,\"aM\",@progbits,8";
        case .MERGEABLE_CONST16; return "\t.section\t.rodata.cst16,\"aM\",@progbits,16";
        case .MERGEABLE_CONST32; return "\t.section\t.rodata.cst32,\"aM\",@progbits,32";
    }
    return "\t.data";
}

asm_emit_alignment :: (align: u64) {
    if align <= 1 return;
    asm_directive(".p2align", tprint("%, 0x0", log2_of_align(align)));
}

// ---------------------------------------------------------------- global variables

asm_emit_global_variable :: (g: Value_Id) {
    gr := glob(g);
    name := vname(g);
    if gr.has_init {
        if name == "llvm.used" || name == "llvm.compiler.used" || name == "llvm.metadata" return;
        if name == "llvm.global_ctors" { asm_emit_xxstructor_list(g, true); return; }
        if name == "llvm.global_dtors" { asm_emit_xxstructor_list(g, false); return; }
        if begins_with(name, "llvm.") return;   // emitSpecialLLVMGlobal: other llvm.* with metadata section
        if gr.linkage == .AVAILABLE_EXTERNALLY return;
        asm_comment(value_as_operand(g));
    }
    sym := asm_symbol_name(g);
    asm_emit_visibility(g, gr.has_init);
    if !gr.has_init return;
    if gr.addrspace != 0 fatal("unsupported: global '%' in address space %", name, gr.addrspace);
    asm_directive(".type", tprint("%,@object", sym));
    kind := asm_kind_for_global(g);
    init := gv_initializer(g);
    size := dl_type_alloc_size(gr.value_type);
    align := dl_preferred_align_gv(g);
    if gr.align > align || (gr.align != 0 && gr.section.count) align = gr.align;
    if kind == .COMMON {
        if size == 0 size = 1;
        asm_directive(".comm", tprint("%,%,%", sym, size, align));
        return;
    }
    section := asm_section_for_global(g, kind, align);
    if kind == .BSS_LOCAL && section == "\t.bss" {
        if size == 0 size = 1;
        asm_directive(".local", sym);
        asm_directive(".comm", tprint("%,%,%", sym, size, align));
        return;
    }
    asm_switch_section(section);
    asm_emit_linkage(g);
    asm_emit_alignment(align);
    asm_line(tprint("%:", sym));
    if size asm_emit_global_constant(init, 0);
    asm_directive(".size", tprint("%, %", sym, size));
    asm_blank_line();
}

// llvm.global_ctors / dtors -> .init_array / .fini_array entries (emitXXStructorList, ELF with init_array)
asm_emit_xxstructor_list :: (g: Value_Id, is_ctor: bool) {
    init := gv_initializer(g);
    if vkind(init) == .C_ZERO return;
    Entry :: struct { prio: u64; fn: Value_Id; }
    entries: [..] Entry;
    entries.allocator = temp;
    for i: 0..cast(s64)nops(init)-1 {
        e := op(init, cast(u32) i);
        if vkind(e) != .C_STRUCT continue;
        fnv := op(e, 1);
        if vkind(fnv) == .C_NULL continue;
        array_add(*entries, .{const_int_zext(op(e, 0)), fnv});
    }
    // stable sort by priority
    for i: 1..entries.count-1 {
        j := i;
        while j > 0 && entries[j-1].prio > entries[j].prio { t := entries[j]; entries[j] = entries[j-1]; entries[j-1] = t; j -= 1; }
    }
    for entries {
        base := ifx is_ctor then ".init_array" else ".fini_array";
        type := ifx is_ctor then "@init_array" else "@fini_array";
        name := ifx it.prio == 65535 then base else tprint("%.%", base, formatInt(it.prio, minimum_digits = 5));
        asm_switch_section(tprint("\t.section\t%,\"aw\",%", name, type));
        asm_emit_alignment(8);
        asm_directive(".quad", asm_lower_constant(it.fn));
    }
}

asm_emit_global_alias :: (a: Value_Id) {
    gr := glob(a);
    if gr.linkage == .AVAILABLE_EXTERNALLY return;
    sym := asm_symbol_name(a);
    aliasee := op(a, 0);
    base := aliasee;
    while true {
        k := vkind(base);
        if k == .C_EXPR { base = op(base, 0); continue; }
        if k == .ALIAS { base = op(base, 0); continue; }
        break;
    }
    is_function := type_kind(gr.value_type) == .FUNC || vkind(base) == .FUNCTION;
    if gr.linkage == .EXTERNAL asm_directive(".globl", sym);
    else if gr.linkage == .WEAK_ANY || gr.linkage == .WEAK_ODR || gr.linkage == .LINKONCE_ANY || gr.linkage == .LINKONCE_ODR asm_directive(".weak", sym);
    if is_function asm_directive(".type", tprint("%,@function", sym));
    asm_emit_visibility(a, true);
    asm_line(tprint("% = %", sym, asm_lower_constant(aliasee)));
    if !is_function || true {
        base_private := !is_global_value(vkind(base)) || glob(base).linkage == .PRIVATE;
        if base_private && type_kind(gr.value_type) != .FUNC asm_directive(".size", tprint("%, %", sym, dl_type_alloc_size(gr.value_type)));
    }
}

// ---------------------------------------------------------------- constants (emitGlobalConstantImpl)

asm_int_directive :: (size: u64) -> string {
    if size == {
        case 1; return ".byte"; case 2; return ".short"; case 4; return ".long"; case 8; return ".quad";
    }
    fatal("internal: no data directive for % bytes", size);
    return "";
}

asm_emit_int :: (v: u64, size: u64, comment := true) {
    if comment asm_comment(tprint("0x%", formatInt(v, base = 16)));
    asm_directive(asm_int_directive(size), tprint("%", cast,no_check(s64) v));
}

asm_emit_zeros :: (n: u64) { if n asm_directive(".zero", tprint("%", n)); }

asm_emit_fill :: (n: u64, v: u64) {
    if v == 0 asm_directive(".zero", tprint("%", n));
    else asm_directive(".zero", tprint("%,%", n, v));
}

asm_hex_padded :: (v: u64, bytes: u64) -> string {
    return tprint("0x%", formatInt(v, base = 16, minimum_digits = cast(s64) bytes * 2));
}

// emitGlobalConstantFP: the comment, then the bits in little-endian 8-byte chunks
asm_emit_fp :: (t: Type_Id, words: [] u64) {
    k := type_kind(t);
    asm_comment(tprint("% %", asm_type_name(t), fp_to_string_default(k, words)));
    if k == {
        case .HALF; #through; case .BFLOAT; asm_directive(".short", asm_hex_padded(words[0] & 0xFFFF, 2));
        case .FLOAT; asm_directive(".long", asm_hex_padded(words[0] & 0xFFFF_FFFF, 4));
        case .DOUBLE; asm_directive(".quad", asm_hex_padded(words[0], 8));
        case .X86_FP80;
            asm_directive(".quad", asm_hex_padded(words[0], 8));
            asm_directive(".short", asm_hex_padded(words[1] & 0xFFFF, 2));
        case .FP128;
            asm_directive(".quad", asm_hex_padded(words[0], 8));
            asm_directive(".quad", asm_hex_padded(words[1], 8));
        case; fatal("unsupported: floating-point type in a global initializer");
    }
    asm_emit_zeros(dl_type_alloc_size(t) - dl_type_store_size(t));
}

asm_type_name :: (t: Type_Id) -> string {
    k := type_kind(t);
    if k == {
        case .HALF; return "half"; case .BFLOAT; return "bfloat"; case .FLOAT; return "float"; case .DOUBLE; return "double";
        case .X86_FP80; return "x86_fp80"; case .FP128; return "fp128";
    }
    return "?";
}

// isRepeatedByteSequence; -1 = not repeated
asm_repeated_byte :: (c: Value_Id) -> s64 {
    k := vkind(c);
    if k == .C_INT {
        t := vtype(c);
        bits := dl_type_alloc_size(t) * 8;
        w := const_int_value(c);
        if bits > 64 { if w.count < 2 return -1; }
        b := w[0] & 0xFF;
        for i: 0..cast(s64) bits/8 - 1 {
            word := w[i / 8];
            if ((word >> cast(u64) ((i % 8) * 8)) & 0xFF) != b return -1;
        }
        return cast(s64) b;
    }
    if k == .C_ARRAY {
        if nops(c) == 0 return -1;
        op0 := op(c, 0);
        b := asm_repeated_byte(op0);
        if b < 0 return -1;
        for i: 1..cast(s64)nops(c)-1 if op(c, cast(u32) i) != op0 return -1;
        return b;
    }
    if k == .C_DATA {
        et := type_elem(vtype(c));
        esz := dl_type_store_size(et);
        n := const_data_count(c);
        first := const_data_elt(c, 0) & 0xFF;
        for i: 0..cast(s64)n-1 {
            e := const_data_elt(c, cast(u64) i);
            for j: 0..cast(s64)esz-1 if ((e >> cast(u64) (j * 8)) & 0xFF) != first return -1;
        }
        return cast(s64) first;
    }
    return -1;
}

asm_emit_global_constant :: (c: Value_Id, offset: u64) {
    t := vtype(c);
    size := dl_type_alloc_size(t);
    k := vkind(c);
    if k == .C_ZERO || k == .C_UNDEF || k == .C_POISON { asm_emit_zeros(size); return; }
    if k == .C_INT {
        if is_vector_type(t) { asm_emit_vector(c); return; }
        store := dl_type_store_size(t);
        if store <= 8 asm_emit_int(const_int_zext(c), store);
        else {
            // emitGlobalConstantLargeAPInt: 8-byte chunks, then the remaining bytes
            w := const_int_value(c);
            n := store / 8;
            for i: 0..cast(s64)n-1 asm_directive(".quad", tprint("%", cast,no_check(s64) (ifx i < w.count then w[i] else 0)));
            rest := store - n * 8;
            if rest {
                v := ifx cast(s64) n < w.count then w[n] else 0;
                if rest == 1 || rest == 2 || rest == 4 || rest == 8 asm_directive(asm_int_directive(rest), tprint("%", cast,no_check(s64) (v & (((cast(u64) 1) << (rest * 8)) - 1))));
                else fatal("unsupported: integer global of % bytes", store);
            }
        }
        asm_emit_zeros(size - store);
        return;
    }
    if k == .C_FP {
        if is_vector_type(t) { asm_emit_vector(c); return; }
        asm_emit_fp(t, const_fp_value(c));
        return;
    }
    if k == .C_NULL { asm_emit_int(0, size, false); return; }
    if k == .C_DATA {
        if is_vector_type(t) { asm_emit_vector(c); return; }
        rb := asm_repeated_byte(c);
        if rb >= 0 && size > 1 { asm_emit_fill(size, cast(u64) rb); return; }
        et := type_elem(t);
        n := const_data_count(c);
        if type_kind(et) == .INT && type_int_width(et) == 8 {
            bytes: [..] u8;
            bytes.allocator = temp;
            for i: 0..cast(s64)n-1 array_add(*bytes, cast(u8) const_data_elt(c, cast(u64) i));
            asm_emit_bytes(bytes);
        } else if type_kind(et) == .INT {
            esz := dl_type_alloc_size(et);
            for i: 0..cast(s64)n-1 asm_emit_int(const_data_elt(c, cast(u64) i), esz);
        } else {
            for i: 0..cast(s64)n-1 { w: [2] u64; w[0] = const_data_elt(c, cast(u64) i); asm_emit_fp(et, w); }
        }
        asm_emit_zeros(size - dl_type_alloc_size(et) * n);
        return;
    }
    if k == .C_ARRAY {
        rb := asm_repeated_byte(c);
        if rb >= 0 { asm_emit_fill(size, cast(u64) rb); return; }
        off := offset;
        for i: 0..cast(s64)nops(c)-1 {
            e := op(c, cast(u32) i);
            asm_emit_global_constant(e, off);
            off += dl_type_alloc_size(vtype(e));
        }
        return;
    }
    if k == .C_STRUCT {
        so_far: u64 = 0;
        n := nops(c);
        for i: 0..cast(s64)n-1 {
            e := op(c, cast(u32) i);
            asm_emit_global_constant(e, offset + so_far);
            fsz := dl_type_alloc_size(vtype(e));
            next := ifx i == cast(s64) n - 1 then size else dl_struct_offset(t, cast(u32) (i + 1));
            pad := next - dl_struct_offset(t, cast(u32) i) - fsz;
            so_far += fsz + pad;
            asm_emit_zeros(pad);
        }
        return;
    }
    if k == .C_VECTOR { asm_emit_vector(c); return; }
    if k == .C_EXPR && cexpr(c).op == .BITCAST { asm_emit_global_constant(op(c, 0), offset); return; }
    if size > 8 fatal("unsupported: constant expression of % bytes in a global initializer", size);
    asm_directive(asm_int_directive(size), asm_lower_constant(c));
}

asm_emit_vector :: (c: Value_Id) {
    t := vtype(c);
    size := dl_type_alloc_size(t);
    if is_null_or_undef_const(c) && vkind(c) != .C_UNDEF { asm_emit_zeros(size); return; }
    et := type_elem(t);
    if dl_type_size_bits(et) != dl_type_alloc_size(et) * 8 fatal("unsupported: vector global with unusual element type");
    n := type_count(t);
    for i: 0..cast(s64)n-1 {
        k := vkind(c);
        if k == .C_DATA {
            if type_kind(et) == .INT asm_emit_int(const_data_elt(c, cast(u64) i), dl_type_alloc_size(et));
            else { w: [2] u64; w[0] = const_data_elt(c, cast(u64) i); asm_emit_fp(et, w); }
        } else if k == .C_VECTOR {
            asm_emit_global_constant(op(c, cast(u32) i), 0);
        } else if k == .C_INT {
            asm_emit_int(const_int_zext(c), dl_type_alloc_size(et));   // splat
        } else if k == .C_FP {
            asm_emit_fp(et, const_fp_value(c));
        } else asm_emit_zeros(dl_type_alloc_size(et));
    }
    asm_emit_zeros(size - dl_type_alloc_size(et) * n);
}

// MCAsmStreamer::emitBytes: .byte for one byte, .asciz when the data ends in a NUL, else .ascii
asm_emit_bytes :: (b: [] u8) {
    if b.count == 1 { asm_directive(".byte", tprint("%", b[0])); return; }
    if b.count > 0 && b[b.count - 1] == 0 {
        s: [] u8 = b; s.count -= 1;
        asm_directive(".asciz", asm_quoted_bytes(s));
        return;
    }
    asm_directive(".ascii", asm_quoted_bytes(b));
}

asm_quoted_string :: (s: string) -> string { b: [] u8; b.data = s.data; b.count = s.count; return asm_quoted_bytes(b); }

// MCAsmStreamer PrintQuotedString
asm_quoted_bytes :: (b: [] u8) -> string {
    sb: String_Builder;
    sb.allocator = temp;
    append(*sb, "\"");
    for c: b {
        if c == #char "\"" || c == #char "\\" { append(*sb, "\\"); append(*sb, c); continue; }
        if c >= 0x20 && c < 0x7F { append(*sb, c); continue; }
        if c == 8 { append(*sb, "\\b"); continue; }
        if c == 12 { append(*sb, "\\f"); continue; }
        if c == 10 { append(*sb, "\\n"); continue; }
        if c == 13 { append(*sb, "\\r"); continue; }
        if c == 9 { append(*sb, "\\t"); continue; }
        append(*sb, "\\");
        append(*sb, cast(u8) (#char "0" + ((c >> 6) & 7)));
        append(*sb, cast(u8) (#char "0" + ((c >> 3) & 7)));
        append(*sb, cast(u8) (#char "0" + (c & 7)));
    }
    append(*sb, "\"");
    return builder_to_string(*sb,, allocator = temp);
}

// AsmPrinter::lowerConstant -> MCExpr text
asm_lower_constant :: (c: Value_Id) -> string {
    k := vkind(c);
    if k == .C_NULL || k == .C_ZERO || k == .C_UNDEF || k == .C_POISON return "0";
    if k == .C_INT return tprint("%", const_int_sext(c));
    if is_global_value(k) return asm_symbol_name(c);
    if k == .C_DSO_EQUIV || k == .C_NO_CFI return asm_symbol_name(op(c, 0));
    if k == .C_BLOCKADDR return asm_block_address_symbol(op(c, 1));
    if k != .C_EXPR fatal("unsupported: constant in a global initializer");
    e := cexpr(c);
    if e.op == {
        case .GEP;
            off: u64 = 0;
            if !sv_gep_accumulate_of(c, *off, 64) fatal("unsupported: non-constant GEP in a global initializer");
            base := asm_lower_constant(op(c, 0));
            return asm_add_offset(base, cast,no_check(s64) off);
        case .BITCAST; #through;
        case .ADDRSPACECAST; return asm_lower_constant(op(c, 0));
        case .INTTOPTR; return asm_lower_constant(op(c, 0));   // (zext/trunc to pointer width: identity at 64 bits)
        case .PTRTOINT; #through;
        case .PTRTOADDR; return asm_lower_constant(op(c, 0));
        case .TRUNC; return asm_lower_constant(op(c, 0));
        case .SUB; return tprint("%-%", asm_lower_constant(op(c, 0)), asm_paren(asm_lower_constant(op(c, 1))));
        case .ADD; return tprint("%+%", asm_lower_constant(op(c, 0)), asm_paren(asm_lower_constant(op(c, 1))));
    }
    fatal("unsupported: constant expression '%' in a global initializer", opcode_name(e.op));
    return "";
}

asm_paren :: (s: string) -> string {
    for i: 1..s.count-1 if s[i] == #char "+" || s[i] == #char "-" return tprint("(%)", s);
    return s;
}

asm_add_offset :: (base: string, off: s64) -> string {
    if off == 0 return base;
    if off > 0 return str_join(base, "+", int_to_tstr(off));
    return str_join(base, "-", int_to_tstr(-off));
}

// ---------------------------------------------------------------- functions

// AsmPrinter::emitFunctionHeader .. emitFunctionBody's end for the current machine function `mfn`
asm_emit_function :: () {
    f := mfn.ir_func;
    sym := asm_symbol_name(f);
    gr := glob(f);
    asm_comment(tprint("-- Begin function %", ifx vname(f).count && vname(f)[0] == 1 then slice(vname(f), 1, vname(f).count - 1) else vname(f)));
    asm_emit_constant_pool();
    asm_switch_section(asm_section_for_global(f, .TEXT, 16));
    asm_emit_visibility(f, true);
    asm_emit_linkage(f);
    // MF->getAlignment (the align attribute or 1), then .prefalign to the preferred function alignment (16)
    min_align := (cast(u64) 1) << mfn.align_log2;
    if gr.align > min_align min_align = gr.align;
    asm_emit_alignment(min_align);
    fn_end := tprint(".Lfunc_end%", mfn.function_number);
    if min_align < 16 asm_directive(".prefalign", tprint("4, %, nop", fn_end));
    asm_directive(".type", tprint("%,@function", sym));
    asm_comment(value_as_operand(f));
    asm_line(tprint("%:", sym));
    needs_cfi := asm_needs_cfi(f);
    asm_eh_begin_function(needs_cfi);   // mi_eh.jai: DwarfCFIException
    asm_eh_emit_function_begin_label();
    if needs_cfi asm_directive(".cfi_startproc");
    asm_eh_emit_cfi_personality();
    b := mfn.first_block;
    while b != MI_NONE {
        asm_emit_block_start(b);
        i := mbb(b).first;
        while i != MI_NONE {
            asm_emit_instruction(i);
            i = mi(i).next;
        }
        b = mbb(b).next;
    }
    // blockaddress targets whose machine block was removed (AsmPrinter::emitFunctionBody: "Address of block that
    // was removed by CodeGen")
    for blk: fn_blocks(f) {
        if !block_has_address_taken(blk) continue;
        defined := false;
        for mfn.blocks if !it.erased && it.number >= 0 && it.address_taken_ir_block == blk { defined = true; break; }
        if defined continue;
        asm_comment("Address of block that was removed by CodeGen");
        asm_line(tprint("%:", asm_block_address_symbol(blk)));
    }
    asm_line(tprint("%:", fn_end));
    asm_directive(".size", tprint("%, %-%", sym, fn_end, sym));
    if needs_cfi asm_directive(".cfi_endproc");
    asm_eh_end_function();
    asm_emit_jump_table_info();
    asm_comment("-- End function");
    asm_line("");
}

// needsCFIForDebug / X86: CFI moves are emitted unless the function is nounwind without uwtable... llc emits
// .cfi_startproc for every function on x86-64 Linux (the default uwtable/async unwind tables of the target).
asm_needs_cfi :: (f: Value_Id) -> bool { return true; }

// AsmPrinter::emitBasicBlockStart
asm_emit_block_start :: (b: Mbb) {
    bb := mbb(b);
    if bb.align_log2 asm_directive(".p2align", int_to_tstr(bb.align_log2));
    if bb.address_taken_ir_block != NONE {
        // the block's blockaddress label (AsmPrinter::emitBasicBlockStart, isIRBlockAddressTaken)
        asm_comment("Block address taken");
        asm_line(tprint("%:", asm_block_address_symbol(bb.address_taken_ir_block)));
    }
    if bb.ir_block != NONE && vname(bb.ir_block).count asm_comment(str_join("%", mi_ir_name_without_prefix(vname(bb.ir_block))));
    if bb.preds.count == 0 || (asm_only_reachable_by_fallthrough(b) && !bb.label_must_be_emitted) {
        if A.comments.count || true asm_line(str_join("# %bb.", int_to_tstr(bb.number), ":"));
    } else {
        asm_line(str_join(asm_block_label(b), ":"));
    }
}

// AsmPrinter::isBlockOnlyReachableByFallthrough
asm_only_reachable_by_fallthrough :: (b: Mbb) -> bool {
    bb := mbb(b);
    if bb.is_eh_pad || bb.machine_block_address_taken || bb.address_taken_ir_block != NONE return false;
    if bb.preds.count != 1 return false;
    pred := bb.preds[0];
    if mbb(pred).next != b return false;
    if mbb(pred).last == MI_NONE return true;
    // the predecessor's terminators must not branch to b
    t := mbb_first_terminator(pred);
    while t != MI_NONE {
        for k: 0..mi_num_operands(t)-1 {
            o := mi_op(t, k);
            if o.kind == .MBB && cast(Mbb) o.index == b return false;
        }
        if mcid_has(mi(t).opcode, MCID.IndirectBranch) return false;
        t = mi(t).next;
    }
    return true;
}

// AsmPrinter::emitConstantPool: the entries are grouped by section (in the order each section is first used), each
// section is aligned once to its largest entry alignment, and entries inside it are padded with zeros
// (labels .LCPI<fn>_<i>)
asm_emit_constant_pool :: () {
    if mfn.constant_pool.count == 0 return;
    // Calculate sections for constant pool entries. We collect entries to go into the same section together to
    // reduce amount of section switch statements.
    Section_Cps :: struct { section: string; align: u64; cpes: [..] s64; }
    cp_sections: [..] Section_Cps; cp_sections.allocator = temp;
    for e, idx: mfn.constant_pool {
        size := dl_type_alloc_size(vtype(e.value));
        section := "\t.section\t.rodata,\"a\",@progbits";
        if !const_needs_relocation(e.value) {
            if size == 4 section = "\t.section\t.rodata.cst4,\"aM\",@progbits,4";
            else if size == 8 section = "\t.section\t.rodata.cst8,\"aM\",@progbits,8";
            else if size == 16 section = "\t.section\t.rodata.cst16,\"aM\",@progbits,16";
            else if size == 32 section = "\t.section\t.rodata.cst32,\"aM\",@progbits,32";
        }
        align := (cast(u64) 1) << e.align_log2;
        // The number of sections are small, just do a linear search from the last section to the first.
        sec_idx := cp_sections.count - 1;
        while sec_idx >= 0 && cp_sections[sec_idx].section != section sec_idx -= 1;
        if sec_idx < 0 {
            sec_idx = cp_sections.count;
            ns := array_add(*cp_sections);
            ns.section = section; ns.align = align; ns.cpes.allocator = temp;
        }
        if align > cp_sections[sec_idx].align cp_sections[sec_idx].align = align;
        array_add(*cp_sections[sec_idx].cpes, idx);
    }
    // Now print stuff into the calculated sections.
    for cs: cp_sections {
        asm_switch_section(cs.section);
        asm_emit_alignment(cs.align);
        offset: u64 = 0;
        for cpi: cs.cpes {
            e := mfn.constant_pool[cpi];
            align := (cast(u64) 1) << e.align_log2;
            // Emit inter-object padding for alignment.
            new_offset := (offset + align - 1) & ~(align - 1);
            asm_emit_zeros(new_offset - offset);
            offset = new_offset + dl_type_alloc_size(vtype(e.value));
            asm_line(tprint(".LCPI%_%:", mfn.function_number, cpi));
            asm_emit_global_constant(e.value, 0);
        }
    }
}

// emitJumpTableInfo for EK_BlockAddress (static, non-PIC)
asm_emit_jump_table_info :: () {
    if mfn.jump_tables.count == 0 return;
    if mfn.jt_entry_kind != .BLOCK_ADDRESS fatal("unsupported: jump table entry kind %", mfn.jt_entry_kind);
    asm_switch_section("\t.section\t.rodata,\"a\",@progbits");
    asm_emit_alignment(8);
    for jt, idx: mfn.jump_tables {
        if jt.blocks.count == 0 continue;   // removed by BranchFolder (MachineJumpTableInfo::RemoveJumpTable)
        asm_line(tprint(".LJTI%_%:", mfn.function_number, idx));
        for b: jt.blocks asm_directive(".quad", asm_block_label(b));
    }
}

// AsmPrinter::emitFunctionBody's per-instruction switch, then X86AsmPrinter::emitInstruction
asm_emit_instruction :: (i: Mi) {
    m := mi(i);
    opc := m.opcode;
    if opc == {
        case MI_TARGET_CFI_INSTRUCTION;
            asm_emit_cfi(*mfn.frame_insts[mi_op(i, 0).index]);
            return;
        case MI_TARGET_EH_LABEL; #through;
        case MI_TARGET_GC_LABEL; #through;
        case MI_TARGET_ANNOTATION_LABEL;
            asm_line(tprint("%:", mi_op(i, 0).sym));
            return;
        case MI_TARGET_INLINEASM;
            asm_emit_inline_asm(i);
            return;
        case MI_TARGET_INLINEASM_BR;
            fatal("unsupported: asm goto (INLINEASM_BR)");
        case MI_TARGET_DBG_VALUE; #through; case MI_TARGET_DBG_VALUE_LIST; #through; case MI_TARGET_DBG_INSTR_REF; #through;
        case MI_TARGET_DBG_PHI; #through; case MI_TARGET_DBG_LABEL;
            return;
        case X86.MEMBARRIER;
            asm_line("#MEMBARRIER");   // emitRawComment
            return;
        case MI_TARGET_IMPLICIT_DEF;
            // emitImplicitDef (verbose): "# implicit-def: $eax"
            asm_line(tprint("# implicit-def: %", mi_reg_to_string(mi_op(i, 0).reg)));
            return;
        case MI_TARGET_KILL;
            // emitKill: "# kill: <operands>"
            sb: String_Builder = ---; sb_init_fast(*sb, temp);
            append(*sb, "# kill:");
            for k: 0..mi_num_operands(i)-1 {
                o := mi_op(i, k);
                append(*sb, " ");
                if o.flags & MO_DEF append(*sb, "def ");
                if o.flags & MO_KILL append(*sb, "killed ");
                append(*sb, mi_reg_to_string(o.reg));
            }
            asm_line(builder_to_string(*sb,, allocator = temp));
            return;
    }
    asm_emit_target_instruction(i);
}

// AsmPrinter::emitInlineAsm(const MachineInstr *) with EmitGCCInlineAsmStr (AsmPrinterInlineAsm.cpp) for AT&T:
// "#APP", the string with $N / ${N} operands (X86AsmPrinter::PrintAsmOperand / PrintAsmMemoryOperand without
// modifiers), "#NO_APP". The text is emitted raw (LLVM re-parses it with the integrated assembler and prints the
// instructions; the assembled result is the same). Operand modifiers, '{|}' dialect alternatives and intel dialect
// fail loudly.
asm_emit_inline_asm :: (i: Mi) {
    str := mi_op(i, 0).sym;
    if str.count == 0 { asm_line("\t#APP"); asm_line("\t#NO_APP"); return; }
    if mi_op(i, 1).imm & IA_EXTRA_ASM_DIALECT fatal("unsupported: intel-dialect inline asm");
    asm_line("\t#APP");
    sb: String_Builder = ---; sb_init_fast(*sb, temp);
    append(*sb, "\t");
    k := 0;
    while k < str.count {
        c := str[k];
        if c == #char "\n" { append(*sb, "\n\t"); k += 1; continue; }
        if c != #char "$" { append(*sb, c); k += 1; continue; }
        k += 1;
        if k >= str.count fatal("bad inline asm string: trailing '$'");
        d := str[k];
        if d == #char "$" { append(*sb, "$"); k += 1; continue; }
        if d == #char "(" || d == #char "|" || d == #char ")" fatal("unsupported: inline asm dialect alternatives");
        braced := d == #char "{";
        if braced k += 1;
        start := k;
        while k < str.count && str[k] >= #char "0" && str[k] <= #char "9" k += 1;
        if k == start fatal("bad inline asm operand reference in '%'", str);
        val := string_to_int(slice(str, start, k - start));
        modifier: u8 = 0;
        if braced {
            if k < str.count && str[k] == #char ":" && k + 1 < str.count { modifier = str[k + 1]; k += 2; }
            if k >= str.count || str[k] != #char "}" fatal("unsupported: inline asm operand modifier in '%'", str);
            k += 1;
        }
        // find the operand group
        op_no := 2;   // InlineAsm::MIOp_FirstOperand
        for 1..val {
            if op_no >= mi_num_operands(i) fatal("inline asm operand number out of range");
            op_no += cast(s64) ia_flag_num_operands(cast(u32) mi_op(i, op_no).imm) + 1;
        }
        flags := cast(u32) mi_op(i, op_no).imm;
        op_no += 1;
        if ia_flag_kind(flags) == IA_KIND_MEM {
            if modifier != 0 fatal("unsupported: inline asm memory operand modifier '%'", modifier);
            base := mi_op(i, op_no); scale := mi_op(i, op_no + 1).imm; index := mi_op(i, op_no + 2); disp := mi_op(i, op_no + 3); seg := mi_op(i, op_no + 4);
            if seg.reg != 0 append(*sb, tprint("%%:", PCT, to_lower_copy(mi_target_reg_name(seg.reg),, allocator = temp)));
            if disp.kind != .IMMEDIATE fatal("unsupported: symbolic inline asm memory displacement");
            if disp.imm != 0 || (base.reg == 0 && index.reg == 0) append(*sb, tprint("%", disp.imm));
            if base.reg != 0 || index.reg != 0 {
                append(*sb, "(");
                if base.reg != 0 append(*sb, tprint("%%", PCT, to_lower_copy(mi_target_reg_name(base.reg),, allocator = temp)));
                if index.reg != 0 append(*sb, tprint(",%%,%", PCT, to_lower_copy(mi_target_reg_name(index.reg),, allocator = temp), scale));
                append(*sb, ")");
            }
        } else {
            o := mi_op(i, op_no);
            if o.kind == .REGISTER {
                r := o.reg;
                // X86AsmPrinter::PrintAsmOperand's size modifiers (getX86SubSuperRegister)
                if modifier == #char "b" || modifier == #char "w" || modifier == #char "k" || modifier == #char "q" {
                    r64 := r;
                    if !x86_rc_contains(X86.GR64RegClassID, r64) for s: x86_reg_superregs(r) if x86_rc_contains(X86.GR64RegClassID, s) { r64 = s; break; }
                    if !x86_rc_contains(X86.GR64RegClassID, r64) fatal("unsupported: inline asm modifier on a non-GPR");
                    if modifier == #char "b" r = x86_get_sub_reg(r64, X86.sub_8bit);
                    else if modifier == #char "w" r = x86_get_sub_reg(r64, X86.sub_16bit);
                    else if modifier == #char "k" r = x86_get_sub_reg(r64, X86.sub_32bit);
                    else r = r64;
                } else if modifier != 0 fatal("unsupported: inline asm register modifier '%'", modifier);
                append(*sb, tprint("%%", PCT, to_lower_copy(mi_target_reg_name(r),, allocator = temp)));
            } else if o.kind == .GLOBAL_ADDRESS {
                if modifier != 0 && modifier != #char "c" && modifier != #char "P" fatal("unsupported: inline asm global modifier '%'", modifier);
                if modifier == 0 append(*sb, "$");
                append(*sb, asm_add_offset(asm_symbol_name(o.value), o.imm));
            } else if o.kind == .IMMEDIATE {
                if modifier == #char "c" || modifier == #char "n" { append(*sb, tprint("%", ifx modifier == #char "n" then -o.imm else o.imm)); }
                else if modifier != 0 fatal("unsupported: inline asm immediate modifier '%'", modifier);
                else append(*sb, tprint("$%", o.imm));
            }
            else fatal("unsupported: inline asm operand of kind %", o.kind);
        }
    }
    asm_line(builder_to_string(*sb,, allocator = temp));
    asm_line("\t#NO_APP");
}

// AsmPrinter::emitCFIInstruction -> MCAsmStreamer .cfi_* directives (registers by DWARF number -> name)
asm_emit_cfi :: (c: *Mc_Cfi) {
    reg :: (r: u32) -> string {
        m := mi_target_dwarf_to_reg(r);
        if m == 0 return tprint("%", r);
        return tprint("%%", PCT, to_lower_copy(mi_target_reg_name(m),, allocator = temp));
    }
    if c.op == {
        case .DEF_CFA_OFFSET; asm_directive(".cfi_def_cfa_offset", tprint("%", c.offset));
        case .DEF_CFA; asm_directive(".cfi_def_cfa", tprint("%, %", reg(c.reg), c.offset));
        case .DEF_CFA_REGISTER; asm_directive(".cfi_def_cfa_register", reg(c.reg));
        case .OFFSET; asm_directive(".cfi_offset", tprint("%, %", reg(c.reg), c.offset));
        case .REL_OFFSET; asm_directive(".cfi_rel_offset", tprint("%, %", reg(c.reg), c.offset));
        case .ADJUST_CFA_OFFSET; asm_directive(".cfi_adjust_cfa_offset", tprint("%", c.offset));
        case .RESTORE; asm_directive(".cfi_restore", reg(c.reg));
        case .SAME_VALUE; asm_directive(".cfi_same_value", reg(c.reg));
        case .UNDEFINED; asm_directive(".cfi_undefined", reg(c.reg));
        case .REGISTER; asm_directive(".cfi_register", tprint("%, %", reg(c.reg), reg(c.reg2)));
        case .REMEMBER_STATE; asm_directive(".cfi_remember_state");
        case .RESTORE_STATE; asm_directive(".cfi_restore_state");
        case .ESCAPE;
            sb: String_Builder = ---; sb_init_fast(*sb, temp);
            for i: 0..c.values.count-1 { if i > 0 append(*sb, ", "); print_to_builder(*sb, "0x%", formatInt(c.values[i], base = 16, minimum_digits = 2)); }
            asm_directive(".cfi_escape", builder_to_string(*sb,, allocator = temp));
        case .GNU_ARGS_SIZE; asm_directive(".cfi_escape", tprint("0x2e, 0x%", formatInt(c.offset, base = 16, minimum_digits = 2)));
        case; fatal("unsupported: CFI instruction %", c.op);
    }
}

// llc without -stop-*: the whole module's assembly (functions must already be lowered by the caller)
asm_print_module :: () -> string {
    asm_begin_module();
    return asm_end_module();
}

// APFloat::toString(Str) with its defaults (FormatPrecision 0, FormatMaxPadding 3, TruncateZero true): the value
// text of AsmPrinter's FP data comments. IEEEFloat::toString + toStringImpl (APFloat.cpp), on apfloat.jai's
// decoding and big-integer helpers.
fp_to_string_default :: (k: Type_Kind, w: [] u64) -> string {
    d := fp_decode(k, w);
    sb: String_Builder = ---; sb_init_fast(*sb, temp);
    if d.cat == .INF return ifx d.neg then "-Inf" else "+Inf";
    if d.cat == .NAN return "NaN";
    if d.neg append(*sb, "-");
    if d.cat == .ZERO { append(*sb, "0"); return builder_to_string(*sb,, allocator = temp); }
    p, emax, emin, bits := fp_semantics(k);
    prec := 2 + p * 59 / 196;
    max_padding := 3;
    exp := d.exp - (p - 1);
    sig := big_copy(d.sig);
    tz := 0;
    while !big_bit(sig, tz) tz += 1;
    exp += tz;
    sig = big_shr(sig, tz);
    if exp > 0 { sig = big_shl(sig, exp); exp = 0; }
    else if exp < 0 { sig = big_mul(sig, big_pow(5, -exp)); }
    adjust_to_precision_big(*sig, *exp, prec);
    buffer: [..] u8; buffer.allocator = temp;
    in_trail := true;
    while !big_is_zero(sig) {
        dg := big_divmod_small(*sig, 10);
        if in_trail && dg == 0 exp += 1;
        else { array_add(*buffer, cast(u8)(#char "0" + dg)); in_trail = false; }
    }
    adjust_to_precision_digits(*buffer, *exp, prec);
    nd := buffer.count;
    scientific: bool;
    if exp >= 0 scientific = exp > max_padding || nd + exp > prec;
    else {
        msd := exp + nd - 1;
        scientific = ifx msd >= 0 then false else -msd > max_padding;
    }
    if scientific {
        exp += nd - 1;
        append(*sb, buffer[nd - 1]);
        append(*sb, #char ".");
        if nd == 1 append(*sb, #char "0");
        else for i: 1..nd-1 append(*sb, buffer[nd - 1 - i]);
        append(*sb, #char "E");
        append(*sb, ifx exp >= 0 then "+" else "-");
        if exp < 0 exp = -exp;
        append_u64(*sb, cast(u64) exp);
        return builder_to_string(*sb,, allocator = temp);
    }
    if exp >= 0 {
        for i: 0..nd-1 append(*sb, buffer[nd - 1 - i]);
        for 1..exp append(*sb, #char "0");
        return builder_to_string(*sb,, allocator = temp);
    }
    whole := exp + nd;
    i := 0;
    if whole > 0 {
        while i < whole { append(*sb, buffer[nd - i - 1]); i += 1; }
        append(*sb, #char ".");
    } else {
        append(*sb, "0.");
        for 1..-whole append(*sb, #char "0");
    }
    while i < nd { append(*sb, buffer[nd - i - 1]); i += 1; }
    return builder_to_string(*sb,, allocator = temp);
}

// MCContext::createTempSymbol(): the next .Ltmp<N> (also used by mi_eh.jai / sd_eh.jai for EH labels)
asm_create_temp_symbol :: () -> string {
    s := copy_string(tprint(".Ltmp%", A.tmp_counter));
    A.tmp_counter += 1;
    return s;
}

// AsmPrinter::GetBlockAddressSymbol: one temporary label per address-taken IR block, created on first use
asm_block_address_symbol :: (blk: Value_Id) -> string {
    found, s := table_find(*A.addr_labels, blk);
    if found return s;
    s = copy_string(tprint(".Ltmp%", A.tmp_counter));
    A.tmp_counter += 1;
    table_add(*A.addr_labels, blk, s);
    return s;
}
