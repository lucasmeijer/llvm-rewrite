// Passes whose only effect depends on optimization remarks being enabled. Ported from
// llvm/lib/Transforms/IPO/Annotation2Metadata.cpp (convertAnnotation2Metadata does nothing unless
// OptimizationRemarkEmitter::allowExtraAnalysis(Ctx, "annotation-remarks")) and
// llvm/lib/Transforms/Scalar/AnnotationRemarks.cpp (runImpl returns at once without allowExtraAnalysis; it never
// changes the IR). The detailed remarks of Utils/MemoryOpRemark.cpp (AutoInitRemark, for "auto-init" annotated
// instructions with a debug location) are not ported: they fail loudly.

// Annotation2MetadataPass::run
annotation2metadata_run :: () -> Preserved {
    if !remarks_any_enabled("annotation-remarks") return PRESERVE_ALL;
    annotations := module_get_global_variable("llvm.global.annotations", true);
    if annotations == NONE || nops(annotations) != 1 return PRESERVE_ALL;
    c := op(annotations, 0);
    if c == NONE return PRESERVE_ALL;
    n := nops(c);
    for k: 0..cast(s64) n - 1 {
        e := op(c, cast(u32) k);
        if vkind(e) != .C_STRUCT || nops(e) != 4 continue;
        str_c := strip_pointer_casts(op(e, 1));
        if !is_global_value(vkind(str_c)) continue;
        data := op(str_c, 0);
        if data == NONE || vkind(data) != .C_DATA continue;   // ConstantDataSequential
        fnv := strip_pointer_casts(op(e, 0));
        if vkind(fnv) != .FUNCTION continue;
        // getAsCString (the bytes without the last one)
        cnt := cast(s64) const_data_count(data);
        bytes := NewArray(max(cnt - 1, 0), u8,, temp);
        for i: 0..cnt - 2 bytes[i] = cast(u8) const_data_elt(data, cast(u64) i);
        name := string.{bytes.count, bytes.data};
        for i: fn_insts(fnv) inst_add_annotation_metadata(i, name);
    }
    printer_note_ir_changed();
    return PRESERVE_NONE;
}
// Instruction::addAnnotationMetadata(StringRef)
inst_add_annotation_metadata :: (i: Value_Id, name: string) {
    kind := md_fixed("annotation");
    names: [..] Md_Id; names.allocator = temp;
    existing := get_metadata(i, kind);
    if existing != NONE {
        for k: 0..cast(s64) md_nops(existing) - 1 {
            m := md_op(existing, cast(u32) k);
            if md_is_string(m) && md_str_of(m) == name return;
            array_add(*names, m);
        }
    }
    array_add(*names, md_string(name));
    set_metadata(i, kind, md_tuple(names, false));
}

// AnnotationRemarksPass::run
annotation_remarks_run :: (f: Value_Id) -> Preserved {
    if !remarks_any_enabled("annotation-remarks") return PRESERVE_ALL;
    kind := md_fixed("annotation");
    keys: [..] string; keys.allocator = temp;     // MapVector<StringRef, unsigned> Mapping
    counts: [..] u32; counts.allocator = temp;
    for i: fn_insts(f) {
        a := get_metadata(i, kind);
        if a == NONE continue;
        for k: 0..cast(s64) md_nops(a) - 1 {
            m := md_op(a, cast(u32) k);
            s := ifx md_is_string(m) then md_str_of(m) else md_str_of(md_op(m, 0));
            found := -1;
            for keys if it == s { found = it_index; break; }
            if found < 0 { array_add(*keys, s); array_add(*counts, 1); }
            else counts[found] += 1;
            // tryEmitAutoInitRemark: the MemoryOpRemark remarks of an instruction with a debug location
            if md_is_string(m) && s == "auto-init" && get_metadata(i, MDK_DBG) != NONE
                fatal("annotation-remarks: the auto-init remarks (MemoryOpRemark) are not ported yet");
        }
    }
    for keys {
        // OptimizationRemarkAnalysis(REMARK_PASS, "AnnotationSummary", F.getSubprogram(), &F.front())
        r := rem_at_fn(.ANALYSIS, "annotation-remarks", "AnnotationSummary", f);
        rem_add(*r, tprint("Annotated % instructions with %", counts[it_index], it));
        rem_emit(*r);
    }
    return PRESERVE_ALL;
}
