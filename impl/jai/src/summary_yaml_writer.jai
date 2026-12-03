// Writing a summary as YAML (-lowertypetests-write-summary, -wholeprogramdevirt-write-summary).
// Ported from llvm/lib/Support/YAMLTraits.cpp (yaml::Output: the state stack, newLineCheck, paddedKey, flow
// sequences with the wrap column 70, needsQuotes / isNumeric / isNull / isBool of YAMLTraits.h) and the output side of
// llvm/include/llvm/IR/ModuleSummaryIndexYAML.h (MappingTraits<ModuleSummaryIndex>, CustomMappingTraits of the
// GlobalValueSummaryMap / TypeIdSummaryMap / WPD resolution maps, GlobalValueSummaryYaml). Only what these traits
// emit is here: block mappings and sequences, flow sequences of integers, scalars. A file name ending in ".bc" asks
// for bitcode, which fails loudly.

Yo_State :: enum u8 { SEQ_FIRST; SEQ_OTHER; FLOW_SEQ_FIRST; FLOW_SEQ_OTHER; MAP_FIRST; MAP_OTHER; }

Yaml_Out :: struct {
    sb: String_Builder;
    column: s64;
    padding: string;                  // "\n" is the special "new line" padding (Output::Padding)
    padding_before_container: string;
    stack: [..] Yo_State;
    need_flow_comma: bool;
    column_at_flow_start: s64;
}
YO_WRAP_COLUMN :: 70;
YO_NL :: "\n";

yo_in_seq :: (s: Yo_State) -> bool { return s == .SEQ_FIRST || s == .SEQ_OTHER; }
yo_in_flow_seq :: (s: Yo_State) -> bool { return s == .FLOW_SEQ_FIRST || s == .FLOW_SEQ_OTHER; }
yo_top :: (y: *Yaml_Out) -> Yo_State { return y.stack[y.stack.count - 1]; }
yo_set_top :: (y: *Yaml_Out, s: Yo_State) { y.stack[y.stack.count - 1] = s; }

yo_output :: (y: *Yaml_Out, s: string) { y.column += s.count; append(*y.sb, s); }

// Output::output(S, MustQuote): 0 none, 1 single, 2 double
yo_output_quoted :: (y: *Yaml_Out, s: string, q: int) {
    if q == 0 { yo_output(y, s); return; }
    if q == 2 fatal("summary YAML: a string that needs double quotes (yaml::escape) is not supported: '%'", s);
    yo_output(y, "'");
    i := 0;
    for j: 0..s.count-1 {
        if s[j] == #char "'" { yo_output(y, slice(s, i, j - i)); yo_output(y, "''"); i = j + 1; }
    }
    yo_output(y, slice(s, i, s.count - i));
    yo_output(y, "'");
}

// outputUpToEndOfLine
yo_up_to_eol :: (y: *Yaml_Out, s: string) {
    yo_output(y, s);
    if y.stack.count == 0 || !yo_in_flow_seq(yo_top(y)) y.padding = YO_NL;
}

// newLineCheck
yo_newline_check :: (y: *Yaml_Out, empty_sequence := false) {
    if y.padding != YO_NL {
        yo_output(y, y.padding);
        y.padding = "";
        return;
    }
    append(*y.sb, "\n");
    y.column = 0;
    y.padding = "";
    if y.stack.count == 0 || empty_sequence return;
    indent := y.stack.count - 1;
    possibly_nested := false;
    i := y.stack.count - 1;
    if yo_in_seq(y.stack[i]) { possibly_nested = true; indent += 1; }
    else if y.stack[i] == .MAP_FIRST || yo_in_flow_seq(y.stack[i]) { possibly_nested = true; i -= 1; }
    dashes := 0;
    if possibly_nested {
        while i >= 0 {
            if !yo_in_seq(y.stack[i]) break;
            dashes += 1;
            st := y.stack[i];
            i -= 1;
            if st != .SEQ_FIRST break;
        }
    }
    for dashes..indent-1 yo_output(y, "  ");
    for 0..dashes-1 yo_output(y, "- ");
}

// paddedKey
yo_padded_key :: (y: *Yaml_Out, key: string) {
    yo_output_quoted(y, key, yaml_needs_quotes(key, false));
    yo_output(y, ":");
    SPACES :: "                ";
    if key.count < SPACES.count y.padding = slice(SPACES, key.count, SPACES.count - key.count);
    else y.padding = " ";
}

yo_begin_mapping :: (y: *Yaml_Out) { array_add(*y.stack, .MAP_FIRST); y.padding_before_container = y.padding; y.padding = YO_NL; }
yo_end_mapping :: (y: *Yaml_Out) {
    if yo_top(y) == .MAP_FIRST {
        y.padding = y.padding_before_container;
        yo_newline_check(y);
        yo_output(y, "{}");
        y.padding = YO_NL;
    }
    pop(*y.stack);
}
// preflightKey (a key that is written) ... postflightKey
yo_key :: (y: *Yaml_Out, key: string) { yo_newline_check(y); yo_padded_key(y, key); }
yo_end_key :: (y: *Yaml_Out) { if yo_top(y) == .MAP_FIRST yo_set_top(y, .MAP_OTHER); }

yo_begin_sequence :: (y: *Yaml_Out) { array_add(*y.stack, .SEQ_FIRST); y.padding_before_container = y.padding; y.padding = YO_NL; }
yo_end_sequence :: (y: *Yaml_Out) {
    if yo_top(y) == .SEQ_FIRST {
        y.padding = y.padding_before_container;
        yo_newline_check(y, true);
        yo_output(y, "[]");
        y.padding = YO_NL;
    }
    pop(*y.stack);
}
// postflightElement
yo_end_element :: (y: *Yaml_Out) {
    if yo_top(y) == .SEQ_FIRST yo_set_top(y, .SEQ_OTHER);
    else if yo_top(y) == .FLOW_SEQ_FIRST yo_set_top(y, .FLOW_SEQ_OTHER);
}

// canElideEmptySequence
yo_can_elide_empty_sequence :: (y: *Yaml_Out) -> bool {
    if y.stack.count < 2 return true;
    if yo_top(y) != .MAP_FIRST return true;
    return !yo_in_seq(y.stack[y.stack.count - 2]);
}

// scalarString
yo_scalar :: (y: *Yaml_Out, s: string, q: int) {
    yo_newline_check(y);
    if s.count == 0 { yo_up_to_eol(y, "''"); return; }
    yo_output_quoted(y, s, q);
    yo_up_to_eol(y, "");
}
yo_u64 :: (y: *Yaml_Out, v: u64) { yo_scalar(y, tprint("%", v), 0); }
yo_bool :: (y: *Yaml_Out, b: bool) { yo_scalar(y, ifx b then "true" else "false", 0); }

// mapOptional / mapRequired of a scalar
yo_key_u64 :: (y: *Yaml_Out, key: string, v: u64) { yo_key(y, key); yo_u64(y, v); yo_end_key(y); }
yo_key_bool :: (y: *Yaml_Out, key: string, b: bool) { yo_key(y, key); yo_bool(y, b); yo_end_key(y); }
yo_key_string :: (y: *Yaml_Out, key: string, s: string) { yo_key(y, key); yo_scalar(y, s, yaml_needs_quotes(s, true)); yo_end_key(y); }
// an enumeration: matchEnumScalar
yo_key_enum :: (y: *Yaml_Out, key: string, name: string) { yo_key(y, key); yo_newline_check(y); yo_up_to_eol(y, name); yo_end_key(y); }

// mapOptional of a std::vector<uint64_t> (a flow sequence)
yo_key_flow_u64s :: (y: *Yaml_Out, key: string, vals: [] u64) {
    if vals.count == 0 && yo_can_elide_empty_sequence(y) return;
    yo_key(y, key);
    // beginFlowSequence
    array_add(*y.stack, .FLOW_SEQ_FIRST);
    yo_newline_check(y);
    y.column_at_flow_start = y.column;
    yo_output(y, "[ ");
    y.need_flow_comma = false;
    for vals {
        // preflightFlowElement
        if y.need_flow_comma yo_output(y, ", ");
        if y.column > YO_WRAP_COLUMN {
            yo_output(y, "\n");
            for 0..y.column_at_flow_start-1 yo_output(y, " ");
            y.column = y.column_at_flow_start;
            yo_output(y, "  ");
        }
        yo_u64(y, it);
        y.need_flow_comma = true;   // postflightFlowElement
        yo_end_element(y);
    }
    // endFlowSequence
    pop(*y.stack);
    yo_up_to_eol(y, " ]");
    yo_end_key(y);
}

// isNumeric (YAMLTraits.h)
yaml_is_numeric :: (s_in: string) -> bool {
    s := s_in;
    skip_digits :: (x: string) -> string { k := 0; while k < x.count && c_isdigit(x[k]) k += 1; return slice(x, k, x.count - k); }
    if s.count == 0 || s == "+" || s == "-" return false;
    if s == ".nan" || s == ".NaN" || s == ".NAN" return true;
    tail := ifx s[0] == #char "-" || s[0] == #char "+" then slice(s, 1, s.count - 1) else s;
    if tail == ".inf" || tail == ".Inf" || tail == ".INF" return true;
    if begins_with(s, "0o") {
        if s.count <= 2 return false;
        for i: 2..s.count-1 if s[i] < #char "0" || s[i] > #char "7" return false;
        return true;
    }
    if begins_with(s, "0x") {
        if s.count <= 2 return false;
        for i: 2..s.count-1 if !c_isxdigit(s[i]) return false;
        return true;
    }
    s = tail;
    if begins_with(s, ".") && (s == "." || (s.count > 1 && !c_isdigit(s[1]))) return false;
    if begins_with(s, "E") || begins_with(s, "e") return false;
    s = skip_digits(s);
    if s.count == 0 return true;
    found_dot := false;
    if s[0] == #char "." { found_dot = true; s = slice(s, 1, s.count - 1); }
    else if s[0] == #char "e" || s[0] == #char "E" { s = slice(s, 1, s.count - 1); }
    else return false;
    if found_dot {
        s = skip_digits(s);
        if s.count == 0 return true;
        if s[0] == #char "e" || s[0] == #char "E" s = slice(s, 1, s.count - 1);
        else return false;
    }
    if s.count == 0 return false;
    if s[0] == #char "+" || s[0] == #char "-" { s = slice(s, 1, s.count - 1); if s.count == 0 return false; }
    return skip_digits(s).count == 0;
}

// needsQuotes: 0 none, 1 single, 2 double
yaml_needs_quotes :: (s: string, force_preserve_as_string: bool) -> int {
    if s.count == 0 return 1;
    is_space :: (c: u8) -> bool { return c == #char " " || c == #char "\t" || c == #char "\n" || c == #char "\r" || c == 0x0B || c == 0x0C; }
    q := 0;
    if is_space(s[0]) || is_space(s[s.count - 1]) q = 1;
    if force_preserve_as_string {
        if s == "null" || s == "Null" || s == "NULL" || s == "~" q = 1;
        if s == "true" || s == "True" || s == "TRUE" || s == "false" || s == "False" || s == "FALSE" q = 1;
        if yaml_is_numeric(s) q = 1;
    }
    INDICATORS :: "-?:\\,[]{}#&*!|>'\"%@`";
    for c: cast([] u8) INDICATORS if s[0] == c q = 1;
    for c: cast([] u8) s {
        if c_isalnum(c) continue;
        if c == #char "_" || c == #char "-" || c == #char "^" || c == #char "." || c == #char "," || c == #char " " || c == 0x9 continue;
        if c == 0xA || c == 0xD || c == 0x7F return 2;
        if c <= 0x1F return 2;
        if c & 0x80 return 2;
        q = 1;
    }
    return q;
}

// yaml::Output << ModuleSummaryIndex
write_summary_yaml :: (path: string, si: *Summary_Index, option: string) {
    y: Yaml_Out;
    y.padding = "";
    yo_up_to_eol(*y, "---");   // beginDocuments
    yo_begin_mapping(*y);

    // GlobalValueMap: GlobalValueSummaryYaml per function summary and per alias with an aliasee, sorted by GUID
    yo_key(*y, "GlobalValueMap");
    yo_begin_mapping(*y);
    order: [..] s64; order.allocator = temp;
    for si.gvs array_add(*order, it_index);
    sp_sort_gvs = si.gvs;
    quick_sort(order, (a: s64, b: s64) -> s64 {
        ga := sp_sort_gvs[a].guid; gb := sp_sort_gvs[b].guid;
        if ga < gb return -1; if ga > gb return 1; return 0;
    });
    for k: order {
        gi := *si.gvs[k];
        any := false;
        for * gi.sums if it.kind == .FUNCTION || (it.kind == .ALIAS && it.aliasee_has_summary) any = true;
        if !any continue;
        yo_key(*y, tprint("%", gi.guid));
        yo_begin_sequence(*y);
        for * s: gi.sums {
            if !(s.kind == .FUNCTION || (s.kind == .ALIAS && s.aliasee_has_summary)) continue;
            yo_begin_mapping(*y);
            yo_key_u64(*y, "Linkage", cast(u64) s.linkage);
            yo_key_u64(*y, "Visibility", s.visibility);
            yo_key_bool(*y, "NotEligibleToImport", s.not_eligible_to_import);
            yo_key_bool(*y, "Live", s.live);
            yo_key_bool(*y, "Local", s.dso_local);
            yo_key_bool(*y, "CanAutoHide", s.can_auto_hide);
            yo_key_u64(*y, "ImportType", ifx s.import_declaration then cast(u64) 1 else 0);
            yo_key_bool(*y, "NoRenameOnPromotion", s.no_rename_on_promotion);
            if s.kind == .ALIAS yo_key_u64(*y, "Aliasee", s.aliasee_guid);
            else {
                yo_key_flow_u64s(*y, "Refs", s.refs);
                yo_key_flow_u64s(*y, "TypeTests", s.type_tests);
                vcalls :: (y: *Yaml_Out, key: string, list: [] Vfunc_Id) {
                    if list.count == 0 && yo_can_elide_empty_sequence(y) return;
                    yo_key(y, key);
                    yo_begin_sequence(y);
                    for list {
                        yo_begin_mapping(y);
                        yo_key_u64(y, "GUID", it.guid);
                        yo_key_u64(y, "Offset", it.offset);
                        yo_end_mapping(y);
                        yo_end_element(y);
                    }
                    yo_end_sequence(y);
                    yo_end_key(y);
                }
                const_vcalls :: (y: *Yaml_Out, key: string, list: [] Const_Vcall) {
                    if list.count == 0 && yo_can_elide_empty_sequence(y) return;
                    yo_key(y, key);
                    yo_begin_sequence(y);
                    for list {
                        yo_begin_mapping(y);
                        yo_key(y, "VFunc");
                        yo_begin_mapping(y);
                        yo_key_u64(y, "GUID", it.vfunc.guid);
                        yo_key_u64(y, "Offset", it.vfunc.offset);
                        yo_end_mapping(y);
                        yo_end_key(y);
                        yo_key_flow_u64s(y, "Args", it.args);
                        yo_end_mapping(y);
                        yo_end_element(y);
                    }
                    yo_end_sequence(y);
                    yo_end_key(y);
                }
                vcalls(*y, "TypeTestAssumeVCalls", s.tt_assume_vcalls);
                vcalls(*y, "TypeCheckedLoadVCalls", s.tcl_vcalls);
                const_vcalls(*y, "TypeTestAssumeConstVCalls", s.tt_assume_const_vcalls);
                const_vcalls(*y, "TypeCheckedLoadConstVCalls", s.tcl_const_vcalls);
            }
            yo_end_mapping(*y);
            yo_end_element(*y);
        }
        yo_end_sequence(*y);
        yo_end_key(*y);
    }
    yo_end_mapping(*y);
    yo_end_key(*y);

    // TypeIdMap (multimap order)
    yo_key(*y, "TypeIdMap");
    yo_begin_mapping(*y);
    tt_kinds :: string.["Unsat", "ByteArray", "Inline", "Single", "AllOnes", "Unknown"];
    wpd_kinds :: string.["Indir", "SingleImpl", "BranchFunnel"];
    by_arg_kinds :: string.["Indir", "UniformRetVal", "UniqueRetVal", "VirtualConstProp"];
    for * t: si.type_ids {
        yo_key(*y, t.name);
        yo_begin_mapping(*y);
        yo_key(*y, "TTRes");
        yo_begin_mapping(*y);
        yo_key_enum(*y, "Kind", tt_kinds[cast(s64) t.tt.kind]);
        yo_key_u64(*y, "SizeM1BitWidth", t.tt.size_m1_bit_width);
        yo_key_u64(*y, "AlignLog2", t.tt.align_log2);
        yo_key_u64(*y, "SizeM1", t.tt.size_m1);
        yo_key_u64(*y, "BitMask", t.tt.bit_mask);
        yo_key_u64(*y, "InlineBits", t.tt.inline_bits);
        yo_end_mapping(*y);
        yo_end_key(*y);
        yo_key(*y, "WPDRes");
        yo_begin_mapping(*y);
        for * w: t.wpd {
            yo_key(*y, tprint("%", w.offset));
            yo_begin_mapping(*y);
            yo_key_enum(*y, "Kind", wpd_kinds[cast(s64) w.res.kind]);
            yo_key_string(*y, "SingleImplName", w.res.single_impl_name);
            yo_key(*y, "ResByArg");
            yo_begin_mapping(*y);
            for * b: w.res.res_by_arg {
                sb: String_Builder; sb.allocator = temp;
                for b.args { if it_index append(*sb, ","); print_to_builder(*sb, "%", it); }
                yo_key(*y, builder_to_string(*sb,, allocator = temp));
                yo_begin_mapping(*y);
                yo_key_enum(*y, "Kind", by_arg_kinds[cast(s64) b.res.kind]);
                yo_key_u64(*y, "Info", b.res.info);
                yo_key_u64(*y, "Byte", b.res.byte);
                yo_key_u64(*y, "Bit", b.res.bit);
                yo_end_mapping(*y);
                yo_end_key(*y);
            }
            yo_end_mapping(*y);
            yo_end_key(*y);
            yo_end_mapping(*y);
            yo_end_key(*y);
        }
        yo_end_mapping(*y);
        yo_end_key(*y);
        yo_end_mapping(*y);
        yo_end_key(*y);
    }
    yo_end_mapping(*y);
    yo_end_key(*y);

    yo_key_bool(*y, "WithGlobalValueDeadStripping", si.with_dead_stripping);

    // CfiFunctionDefs / CfiFunctionDecls: getSortedSymbols, (name, GUID) pairs sorted
    for pass: 0..1 {
        names := ifx pass == 0 then si.cfi_defs else si.cfi_decls;
        guids := ifx pass == 0 then si.cfi_def_guids else si.cfi_decl_guids;
        key := ifx pass == 0 then "CfiFunctionDefs" else "CfiFunctionDecls";
        if names.count == 0 && yo_can_elide_empty_sequence(*y) continue;
        idx: [..] s64; idx.allocator = temp;
        for names array_add(*idx, it_index);
        sp_cfi_names = names; sp_cfi_guids = guids;
        quick_sort(idx, (a: s64, b: s64) -> s64 {
            c := compare(sp_cfi_names[a], sp_cfi_names[b]);
            if c != 0 return c;
            if sp_cfi_guids[a] < sp_cfi_guids[b] return -1;
            if sp_cfi_guids[a] > sp_cfi_guids[b] return 1;
            return 0;
        });
        yo_key(*y, key);
        yo_begin_sequence(*y);
        for idx {
            yo_begin_mapping(*y);
            yo_key_string(*y, "Name", names[it]);
            yo_key_u64(*y, "GUID", guids[it]);
            yo_end_mapping(*y);
            yo_end_element(*y);
        }
        yo_end_sequence(*y);
        yo_end_key(*y);
    }
    yo_end_mapping(*y);
    yo_output(*y, "\n...\n");   // endDocuments
    if !write_entire_file(path, *y.sb) fatal("%: %: could not open the file for writing", option, path);
}
sp_cfi_names: [] string;
sp_cfi_guids: [] u64;
