// Passes whose only effect depends on optimization remarks being enabled. Ported from
// llvm/lib/Transforms/IPO/Annotation2Metadata.cpp (convertAnnotation2Metadata does nothing unless
// OptimizationRemarkEmitter::allowExtraAnalysis(Ctx, "annotation-remarks")) and
// llvm/lib/Transforms/Scalar/AnnotationRemarks.cpp (runImpl returns at once without allowExtraAnalysis; it never
// changes the IR) with the AutoInitRemark of llvm/lib/Transforms/Utils/MemoryOpRemark.cpp.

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
    // DebugLoc2Annotated: a DenseMap<MDNode *, SmallVector<Instruction *>> (DILocation address order)
    loc_keys: [..] Md_Id; loc_keys.allocator = temp;
    loc_insts: [..] [..] Value_Id; loc_insts.allocator = temp;
    for i: fn_insts(f) {
        a := get_metadata(i, kind);
        if a == NONE continue;
        {
            dl := get_metadata(i, MDK_DBG);
            idx := -1;
            for loc_keys if it == dl { idx = it_index; break; }
            if idx < 0 { array_add(*loc_keys, dl); l: [..] Value_Id; l.allocator = temp; array_add(*loc_insts, l); idx = loc_keys.count - 1; }
            array_add(*loc_insts[idx], i);
        }
        for k: 0..cast(s64) md_nops(a) - 1 {
            m := md_op(a, cast(u32) k);
            s := ifx md_is_string(m) then md_str_of(m) else md_str_of(md_op(m, 0));
            found := -1;
            for keys if it == s { found = it_index; break; }
            if found < 0 { array_add(*keys, s); array_add(*counts, 1); }
            else counts[found] += 1;
        }
    }
    for keys {
        // OptimizationRemarkAnalysis(REMARK_PASS, "AnnotationSummary", F.getSubprogram(), &F.front())
        r := rem_at_fn(.ANALYSIS, "annotation-remarks", "AnnotationSummary", f);
        rem_add_parts(*r, .[S("Annotated "), NV("count", tprint("%", counts[it_index])), S(" instructions with "), NV("type", it)]);
        rem_emit(*r);
    }
    // the detailed remarks per debug location (none without one); several locations iterate in address order
    with_loc := 0;
    for loc_keys if it != NONE with_loc += 1;
    if with_loc > 1 {
        auto_init := 0;
        for l, li: loc_insts if loc_keys[li] != NONE for l if amr_can_handle_auto_init(it) auto_init += 1;
        if auto_init fatal("annotation-remarks: auto-init remarks at several debug locations come in DILocation address order (DenseMap), not reproducible");
    }
    for l, li: loc_insts {
        if loc_keys[li] == NONE continue;
        for i: l if amr_can_handle_auto_init(i) amr_visit(i);
    }
    return PRESERVE_ALL;
}

// ---------------------------------------------------------------- MemoryOpRemark.cpp (AutoInitRemark)

// AutoInitRemark::canHandle
amr_can_handle_auto_init :: (i: Value_Id) -> bool {
    a := get_metadata(i, md_fixed("annotation"));
    if a == NONE return false;
    for k: 0..cast(s64) md_nops(a) - 1 {
        m := md_op(a, cast(u32) k);
        if md_is_string(m) && md_str_of(m) == "auto-init" return true;
    }
    return false;
}
// AutoInitRemark: OptimizationRemarkMissed, explainSource(Type) = Type + " inserted by -ftrivial-auto-var-init."
amr_explain :: (ty: string) -> string { return tconcat(ty, " inserted by -ftrivial-auto-var-init."); }
amr_new :: (name: string, i: Value_Id) -> Remark { return rem_at_inst(.MISSED, "annotation-remarks", name, i); }
// MemoryOpRemark::visit
amr_visit :: (i: Value_Id) {
    if !remarks_missed_enabled("annotation-remarks") return;
    o := inst_op(i);
    if o == .STORE { amr_visit_store(i); return; }
    if o == .CALL && call_iid(i) != NOT_INTRINSIC { amr_visit_intrinsic_call(i); return; }
    if o == .CALL { amr_visit_call(i); return; }
    amr_visit_unknown(i);
}
amr_visit_unknown :: (i: Value_Id) {
    r := amr_new("AutoInitUnknownInstruction", i);
    rem_add(*r, amr_explain("Initialization"));
    rem_emit(*r);
}
// inlineVolatileOrAtomicWithExtraArgs (`has_inline`: Inline is not null): the false cases are extra args
amr_flags :: (r: *Remark, has_inline: bool, is_inline: bool, volatile: bool, atomic: bool) {
    if has_inline && is_inline rem_add_parts(r, .[S(" Inlined: "), NV("StoreInlined", "true"), S(".")]);
    if volatile rem_add_parts(r, .[S(" Volatile: "), NV("StoreVolatile", "true"), S(".")]);
    if atomic rem_add_parts(r, .[S(" Atomic: "), NV("StoreAtomic", "true"), S(".")]);
    if (has_inline && !is_inline) || !volatile || !atomic rem_set_extra_args(r);
    if has_inline && !is_inline rem_add_parts(r, .[S(" Inlined: "), NV("StoreInlined", "false"), S(".")]);
    if !volatile rem_add_parts(r, .[S(" Volatile: "), NV("StoreVolatile", "false"), S(".")]);
    if !atomic rem_add_parts(r, .[S(" Atomic: "), NV("StoreAtomic", "false"), S(".")]);
}
amr_visit_store :: (i: Value_Id) {
    r := amr_new("AutoInitStore", i);
    rem_add_parts(*r, .[S(amr_explain("Store")), S("\nStore size: "), NV("StoreSize", tprint("%", dl_type_store_size(vtype(op(i, 0))))), S(" bytes.")]);
    amr_visit_ptr(*r, op(i, 1), false);
    amr_flags(*r, false, false, is_volatile(i), inst(i).ord1 != 0);
    rem_emit(*r);
}
amr_visit_size_operand :: (r: *Remark, v: Value_Id) {
    if vkind(v) == .C_INT rem_add_parts(r, .[S(" Memory operation size: "), NV("StoreSize", tprint("%", const_int_zext(v))), S(" bytes.")]);
}
amr_visit_intrinsic_call :: (i: Value_Id) {
    id := call_iid(i);
    call_to := ""; atomic := false; is_inline := false;
    if id == IID_MEMCPY_INLINE { call_to = "memcpy"; is_inline = true; }
    else if id == IID_MEMCPY call_to = "memcpy";
    else if id == IID_MEMMOVE call_to = "memmove";
    else if id == IID_MEMSET call_to = "memset";
    else if id == IID_MEMCPY_ELEMENT_UNORDERED_ATOMIC { call_to = "memcpy"; atomic = true; }
    else if id == IID_MEMMOVE_ELEMENT_UNORDERED_ATOMIC { call_to = "memmove"; atomic = true; }
    else if id == IID_MEMSET_ELEMENT_UNORDERED_ATOMIC { call_to = "memset"; atomic = true; }
    else { amr_visit_unknown(i); return; }
    r := amr_new("AutoInitIntrinsicCall", i);
    rem_add(*r, "Call to ");
    rem_nv(*r, "Callee", call_to);
    rem_add(*r, amr_explain(""));
    amr_visit_size_operand(*r, op(i, 2));
    vol := op(i, 3);
    volatile := !atomic && vkind(vol) == .C_INT && const_int_zext(vol) != 0;
    if call_to != "memset" { amr_visit_ptr(*r, op(i, 1), true); amr_visit_ptr(*r, op(i, 0), false); }
    else amr_visit_ptr(*r, op(i, 0), false);
    amr_flags(*r, true, is_inline, volatile, atomic);
    rem_emit(*r);
}
amr_visit_call :: (i: Value_Id) {
    f := call_called_function(i);
    if f == NONE { amr_visit_unknown(i); return; }
    // TLI.getLibFunc(*F, LF) && TLI.has(LF)
    ok, lf := tli_lookup_fn(f);
    known := ok && tli_func_has(tli_for(inst_fn(i)), lf);
    r := amr_new("AutoInitCall", i);
    rem_add(*r, "Call to ");
    if !known { rem_nv(*r, "UnknownLibCall", "unknown"); rem_add(*r, " function "); }
    rem_nv_value(*r, "Callee", f);
    rem_add(*r, amr_explain(""));
    if ok {
        if lf == .memset_chk || lf == .memset { amr_visit_size_operand(*r, op(i, 2)); amr_visit_ptr(*r, op(i, 0), false); }
        else if lf == .bzero { amr_visit_size_operand(*r, op(i, 1)); amr_visit_ptr(*r, op(i, 0), false); }
        else if lf == .memcpy_chk || lf == .mempcpy_chk || lf == .memmove_chk || lf == .memcpy || lf == .mempcpy ||
                lf == .memmove || lf == .bcopy {
            amr_visit_size_operand(*r, op(i, 2)); amr_visit_ptr(*r, op(i, 1), true); amr_visit_ptr(*r, op(i, 0), false);
        }
    }
    rem_emit(*r);
}
Amr_Var :: struct { has_name: bool; name: string; has_size: bool; size: u64; }
// MemoryOpRemark::visitVariable
amr_visit_variable :: (v: Value_Id, out: *[..] Amr_Var) {
    if vkind(v) == .GLOBAL_VAR {
        // DL.getTypeSizeInBits: the size in bits, printed as "bytes" (LLVM's own mix-up)
        x := Amr_Var.{vname(v).count > 0, vname(v), true, dl_type_size_bits(glob(v).value_type)};
        array_add(out, x);
        return;
    }
    found_di := false;
    if is_inst(v) {
        recs: [..] u32; recs.allocator = temp;
        find_dbg_users(inst_fn(v), v, *recs);
        for r: recs {
            rec := dbgr(r);
            if rec.kind != .DECLARE || rec.var == NONE continue;
            has_bits, bits := divar_size_bits(rec.var);
            x: Amr_Var;
            nm := di_op(rec.var, 1);
            x.has_name = true; x.name = md_str_of(nm);
            if has_bits && bits % 8 == 0 { x.has_size = true; x.size = bits / 8; }
            if x.has_name || x.has_size { array_add(out, x); found_di = true; }
        }
    } else if vkind(v) == .ARGUMENT {
        recs: [..] u32; recs.allocator = temp;
        find_dbg_users(arg_parent(v), v, *recs);
        for r: recs if dbgr(r).kind == .DECLARE fatal("annotation-remarks: a dbg.declare of an argument in an auto-init remark");
    }
    if found_di return;
    if !(is_inst(v) && inst_op(v) == .ALLOCA) return;
    ok, size := alloca_allocation_size(v);
    x := Amr_Var.{vname(v).count > 0, vname(v), ok, size};
    if x.has_name || x.has_size array_add(out, x);
}
// getUnderlyingObjectFromInt (ValueTracking.cpp)
amr_underlying_object_from_int :: (v_in: Value_Id) -> Value_Id {
    v := v_in;
    while true {
        o := opr_code(v);
        if o == .NONE_OP return v;
        if o == .PTRTOINT return op(v, 0);
        if o != .ADD return v;
        rhs := op(v, 1);
        if !(vkind(rhs) == .C_INT && !is_vector_type(vtype(rhs))) && opr_code(rhs) != .MUL && !(is_inst(rhs) && inst_op(rhs) == .PHI) return v;
        v = op(v, 0);
    }
    return v;
}
// getUnderlyingObjectsForCodeGen: empty when an object is not identified
amr_underlying_objects_for_codegen :: (v_in: Value_Id) -> [..] Value_Id {
    objects: [..] Value_Id; objects.allocator = temp;
    visited: [..] Value_Id; visited.allocator = temp;
    working: [..] Value_Id; working.allocator = temp;
    array_add(*working, v_in);
    while working.count {
        v := pop(*working);
        objs: [..] Value_Id; objs.allocator = temp;
        get_underlying_objects(v, *objs);
        for x: objs {
            seen := false;
            for visited if it == x { seen = true; break; }
            if seen continue;
            array_add(*visited, x);
            if opr_code(x) == .INTTOPTR {
                o := amr_underlying_object_from_int(op(x, 0));
                if is_ptr_type(vtype(o)) { array_add(*working, o); continue; }
            }
            if !is_identified_object(x) { objects.count = 0; return objects; }
            array_add(*objects, x);
        }
    }
    return objects;
}
// MemoryOpRemark::visitPtr
amr_visit_ptr :: (r: *Remark, ptr: Value_Id, is_read: bool) {
    objs := amr_underlying_objects_for_codegen(ptr);
    vis: [..] Amr_Var; vis.allocator = temp;
    for objs amr_visit_variable(it, *vis);
    if vis.count == 0 {
        _, size := pointer_dereferenceable_bytes(ptr);
        if size == 0 return;
        array_add(*vis, .{false, "", true, size});
    }
    rem_add(r, ifx is_read then "\n Read Variables: " else "\n Written Variables: ");
    for vis {
        if it_index != 0 rem_add(r, ", ");
        rem_nv(r, ifx is_read then "RVarName" else "WVarName", ifx it.has_name then it.name else "<unknown>");
        if it.has_size rem_add_parts(r, .[S(" ("), NV(ifx is_read then "RVarSize" else "WVarSize", tprint("%", it.size)), S(" bytes)")]);
    }
    rem_add(r, ".");
}
