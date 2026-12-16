// A test driver for the -O0 machine passes (not an LLVM tool): reads the MIR that
// `llc -O0 -fast-isel=false -stop-after=finalize-isel` prints for the same .ll file, builds `mfn` from it, runs our
// passes up to -stop-after=<pass> and prints MIR. Comparing that with llc's own -stop-after output checks this layer
// independently of instruction selection. Subset of llvm/lib/CodeGen/MIRParser (MIParser.cpp): registers, liveins,
// frameInfo flags, fixedStack/stack objects, blocks (successors, liveins), instructions with register flags,
// immediates, frame indices, blocks, globals, external symbols, target flags, regmasks and tied defs. Memory
// operands are skipped (the comparison strips them).
//
//   llc -O0 in.ll -jai-ra-mir=<finalize-isel output> -stop-after=<pass> -o -

ra_llc: struct {
    mir_file: string;
}

ra_llc_parse_option :: (a: string) -> bool {
    b := a;
    if begins_with(b, "--") b = slice(b, 1, b.count - 1);
    if begins_with(b, "-jai-ra-mir=") { ra_llc.mir_file = slice(b, 12, b.count - 12); return true; }
    return false;
}

// returns true when the -jai-ra-mir test driver handled the output
ra_llc_codegen :: (output: string, stop_after: string) -> bool {
    if !ra_llc.mir_file.count return false;
    text, ok := read_entire_file(ra_llc.mir_file);
    if !ok ra_fatal(tprint("could not read '%'", ra_llc.mir_file));
    docs := split(text, "\n---\n");
    // without -stop-after: the whole -O0 machine pipeline, then the AsmPrinter (an end-to-end check)
    emit_asm := stop_after.count == 0 && mi_llc.run_pass.count == 0;
    sb: String_Builder;
    if emit_asm asm_begin_module();
    else mi_print_module_header(*sb);
    fn_number: s32 = 0;
    for d, di: docs {
        if di == 0 continue;   // the IR module
        doc := d;
        e := find_index_from_left(doc, "\n...");
        if e >= 0 doc = slice(doc, 0, e + 1);
        ra_mir_parse_function(doc, fn_number);
        fn_number += 1;
        if pr_mir_print_analyses() {   // -jai-mc-print=<analysis> (pr_driver.jai)
        } else if mi_llc.run_pass.count {
            // -jai-run-pass=<p1,p2,...>: only those machine passes (input = llc -stop-before=<p1>); names that are
            // not Mi_Pass entries go to the L5 test driver (ra_l5_driver.jai: print<live-intervals>, livevars, ...)
            printed := false;
            // llc's instance suffix: "machine-cp,1" is one pass name (a token of digits joins the previous one)
            names: [..] string; names.allocator = temp;
            for split(mi_llc.run_pass, ",") {
                all_digits := it.count > 0;
                for ch: cast([] u8) it if ch < #char "0" || ch > #char "9" all_digits = false;
                if all_digits && names.count names[names.count - 1] = tprint("%,%", names[names.count - 1], it);
                else array_add(*names, it);
            }
            for name: names {
                found := false;
                for p: enum_values_as_s64(Mi_Pass) if mi_pass_name(cast(Mi_Pass) p) == name {
                    mi_run_machine_pass(cast(Mi_Pass) p); found = true; break;
                }
                if !found printed |= ra_l5_run_pass(name, *sb);
            }
            if printed continue;
        } else ra_run_o0_machine_passes(stop_after);
        if emit_asm asm_emit_function();
        else mi_print_function(*sb);
    }
    text_out := ifx emit_asm then asm_end_module() else builder_to_string(*sb);
    if output == "-" write_string(text_out);
    else if !write_entire_file(output, text_out) ra_fatal(tprint("could not write '%'", output));
    return true;
}

// ---------------------------------------------------------------- lookups
ra_lookup_reg :: (name: string) -> u32 {
    if name == "noreg" return 0;
    for r: 1..X86.NUM_TARGET_REGS-1 if equal_nocase(x86_reg_name(cast(u32) r), name) return cast(u32) r;
    ra_fatal(tprint("MIR: unknown register $%", name));
    return 0;
}
ra_lookup_rc :: (name: string) -> u32 {
    for c: 0..X86.NUM_REG_CLASSES-1 if equal_nocase(x86_rc_name(cast(u32) c), name) return cast(u32) c;
    ra_fatal(tprint("MIR: unknown register class %", name));
    return 0;
}
ra_lookup_opcode :: (name: string) -> u32 {
    for X86_INSTR_NAMES if it == name return cast(u32) it_index;
    ra_fatal(tprint("MIR: unknown opcode %", name));
    return 0;
}
ra_lookup_subreg :: (name: string) -> u32 {
    for i: 1..X86.NUM_TARGET_SUBREGS-1 if x86_sub_reg_idx_name(cast(u32) i) == name return cast(u32) i;
    ra_fatal(tprint("MIR: unknown subregister index %", name));
    return 0;
}
ra_lookup_target_flag :: (name: string) -> u32 {
    for f: 1..30 if mi_target_flag_name(cast(u32) f) == name return cast(u32) f;
    ra_fatal(tprint("MIR: unknown target flag %", name));
    return 0;
}
ra_lookup_regmask :: (name: string) -> s64 {
    for X86_REG_MASK_NAMES if equal_nocase(it, name) return mf_add_reg_mask(x86_reg_mask_by_index(it_index));
    ra_fatal(tprint("MIR: unknown register mask %", name));
    return 0;
}

// ---------------------------------------------------------------- a tiny scanner over one instruction line
Ra_Scan :: struct { s: string; p: s64; }
ra_skip_ws :: (c: *Ra_Scan) { while c.p < c.s.count && (c.s[c.p] == #char " " || c.s[c.p] == #char "\t") c.p += 1; }
ra_at_end :: (c: *Ra_Scan) -> bool { ra_skip_ws(c); return c.p >= c.s.count; }
ra_peek :: (c: *Ra_Scan) -> u8 { ra_skip_ws(c); return ifx c.p < c.s.count then c.s[c.p] else 0; }
ra_is_word_char :: (ch: u8) -> bool {
    return (ch >= #char "a" && ch <= #char "z") || (ch >= #char "A" && ch <= #char "Z") || (ch >= #char "0" && ch <= #char "9") ||
           ch == #char "_" || ch == #char "." || ch == #char "-" || ch == #char "$" || ch == #char "%" || ch == #char "@" || ch == #char "&";
}
ra_word :: (c: *Ra_Scan) -> string {
    ra_skip_ws(c);
    st := c.p;
    if c.p < c.s.count && c.s[c.p] == #char "@" && c.p + 1 < c.s.count && c.s[c.p + 1] == #char "\"" {
        c.p += 2;
        while c.p < c.s.count && c.s[c.p] != #char "\"" c.p += 1;
        c.p += 1;
        return slice(c.s, st, c.p - st);
    }
    while c.p < c.s.count && ra_is_word_char(c.s[c.p]) c.p += 1;
    return slice(c.s, st, c.p - st);
}
ra_expect :: (c: *Ra_Scan, ch: u8) {
    if ra_peek(c) != ch ra_fatal(tprint("MIR: expected '%' at '%'", string.{1, *ch}, slice(c.s, c.p, c.s.count - c.p)));
    c.p += 1;
}
ra_accept :: (c: *Ra_Scan, ch: u8) -> bool {
    if ra_peek(c) != ch return false;
    c.p += 1;
    return true;
}

ra_parse_int :: (w: string) -> s64 {
    v, ok := string_to_int(w, 10, s64);
    if !ok ra_fatal(tprint("MIR: bad integer %", w));
    return v;
}

// %N / %name -> virtual register (created on first sight with no class)
ra_vreg_by_name :: (names: *Table(string, Mreg), w: string) -> Mreg {
    s := slice(w, 1, w.count - 1);
    idx, ok := string_to_int(s, 10, s64);
    if ok {
        while mfn.vregs.count <= idx mri_create_vreg(NONE);
        return mreg_from_virt_index(cast(u32) idx);
    }
    found, r := table_find(names, s);
    if found return r;
    r = mri_create_vreg(NONE, copy_string(s));
    table_add(names, copy_string(s), r);
    return r;
}

// printed bb.N of each block (by Mbb); the MIR parser numbers blocks in layout order (MIParser.cpp:828
// CreateMachineBasicBlock), so the printed numbers are only names
ra_printed_block_number: [..] s64;
ra_block_by_number :: (n: s64) -> Mbb {
    for ra_printed_block_number if it == n return cast(Mbb) it_index;
    ra_fatal(tprint("MIR: unknown block %bb.%", n));
    return MI_NONE;
}

ra_stack_slot_fi: [..] s32;
ra_fi_from_ref :: (w: string) -> s32 {
    // %stack.N[.name] / %fixed-stack.N
    if begins_with(w, "%stack.") {
        rest := slice(w, 7, w.count - 7);
        e := find_index_from_left(rest, #char ".");
        if e >= 0 rest = slice(rest, 0, e);
        id := ra_parse_int(rest);
        if id >= ra_stack_slot_fi.count || ra_stack_slot_fi[id] < 0 ra_fatal(tprint("MIR: unknown stack object %", w));
        return ra_stack_slot_fi[id];
    }
    if begins_with(w, "%fixed-stack.") {
        id := ra_parse_int(slice(w, 13, w.count - 13));
        return cast(s32) (-id - 1);
    }
    ra_fatal(tprint("MIR: bad frame index %", w));
    return 0;
}

ra_find_global :: (name: string) -> Value_Id {
    n := name;
    if n.count >= 2 && n[0] == #char "\"" n = slice(n, 1, n.count - 2);
    for ir.m_functions if vname(it) == n return it;
    for ir.m_globals if vname(it) == n return it;
    ra_fatal(tprint("MIR: unknown global @%", n));
    return NONE;
}

// ---------------------------------------------------------------- one instruction
ra_mir_parse_instr :: (line: string, b: Mbb, names: *Table(string, Mreg)) {
    // strip memory operands and debug locations
    l := line;
    mm := find_index_from_left(l, " :: ");
    mem_text := "";
    if mm >= 0 { mem_text = slice(l, mm + 4, l.count - mm - 4); l = slice(l, 0, mm); }
    dl := find_index_from_left(l, ", debug-location");
    if dl < 0 dl = find_index_from_left(l, " debug-location ");
    if dl >= 0 l = slice(l, 0, dl);
    if begins_with(trim(l), "DBG_") ra_fatal("unsupported: debug instructions in the MIR test driver");
    c := Ra_Scan.{s = l};
    Op :: struct { mo: Mach_Operand; tied_def: s64 = -1; vclass: u32 = NONE; }
    defs: [..] Op; defs.allocator = temp;
    uses: [..] Op; uses.allocator = temp;
    eq := find_index_from_left(l, " = ");
    parse_operand :: (c: *Ra_Scan, names: *Table(string, Mreg), is_def_list: bool) -> Op {
        o: Op;
        o.mo.kind = .REGISTER;
        flags: u16 = 0;
        if is_def_list flags |= MO_DEF;
        tf: u32 = 0;
        while true {
            save := c.p;
            w := ra_word(c);
            if w == "implicit" { flags |= MO_IMPLICIT; continue; }
            if w == "implicit-def" { flags |= MO_IMPLICIT | MO_DEF; continue; }
            if w == "def" { flags |= MO_DEF; continue; }
            if w == "dead" { flags |= MO_DEAD; continue; }
            if w == "killed" { flags |= MO_KILL; continue; }
            if w == "undef" { flags |= MO_UNDEF; continue; }
            if w == "internal" { flags |= MO_INTERNAL_READ; continue; }
            if w == "early-clobber" { flags |= MO_EARLY_CLOBBER; continue; }
            if w == "debug-use" { flags |= MO_DEBUG; continue; }
            if w == "renamable" { flags |= MO_RENAMABLE; continue; }
            if w == "target-flags" {
                ra_expect(c, #char "(");
                tf = ra_lookup_target_flag(ra_word(c));
                ra_expect(c, #char ")");
                continue;
            }
            c.p = save;
            break;
        }
        if ra_peek(c) == #char "<" && begins_with(slice(c.s, c.p, c.s.count - c.p), "<mcsymbol ") {
            // <mcsymbol NAME> (EH_LABEL / pre- and post-instr symbols; temporary symbols print without a name)
            c.p += 10;
            e := c.p;
            while e < c.s.count && c.s[e] != #char ">" e += 1;
            o.mo.kind = .MC_SYMBOL; o.mo.sym = copy_string(slice(c.s, c.p, e - c.p)); o.mo.target_flags = tf;
            c.p = min(e + 1, c.s.count);
            return o;
        }
        w := ra_word(c);
        if w.count == 0 && ra_peek(c) == #char "-" { c.p += 1; w = tprint("-%", ra_word(c)); }
        o.mo.target_flags = tf;
        if begins_with(w, "$") {
            o.mo.reg = ra_lookup_reg(slice(w, 1, w.count - 1));
            o.mo.flags = flags;
        } else if begins_with(w, "%stack.") || begins_with(w, "%fixed-stack.") {
            o.mo.kind = .FRAME_INDEX; o.mo.index = ra_fi_from_ref(w);
        } else if begins_with(w, "%bb.") {
            o.mo.kind = .MBB; o.mo.index = ra_block_by_number(ra_parse_int(slice(w, 4, w.count - 4)));
        } else if begins_with(w, "%const.") {
            o.mo.kind = .CONSTANT_POOL_INDEX; o.mo.index = ra_parse_int(slice(w, 7, w.count - 7));
        } else if begins_with(w, "%jump-table.") {
            o.mo.kind = .JUMP_TABLE_INDEX; o.mo.index = ra_parse_int(slice(w, 12, w.count - 12));
        } else if begins_with(w, "%subreg.") {
            o.mo.kind = .IMMEDIATE; o.mo.imm = ra_lookup_subreg(slice(w, 8, w.count - 8));
        } else if begins_with(w, "%") {
            // virtual register, maybe .subreg and :class
            name := w;
            sub: u32 = 0;
            dot := find_index_from_left(slice(w, 1, w.count - 1), #char ".");
            if dot >= 0 {
                name = slice(w, 0, dot + 1);
                sub = ra_lookup_subreg(slice(w, dot + 2, w.count - dot - 2));
            }
            o.mo.reg = ra_vreg_by_name(names, name);
            o.mo.sub_reg = cast(u16) sub;
            o.mo.flags = flags;
            if ra_accept(c, #char ":") o.vclass = ra_lookup_rc(ra_word(c));
        } else if begins_with(w, "@") {
            o.mo.kind = .GLOBAL_ADDRESS; o.mo.value = ra_find_global(slice(w, 1, w.count - 1));
        } else if begins_with(w, "&") {
            o.mo.kind = .EXTERNAL_SYMBOL; o.mo.sym = copy_string(slice(w, 1, w.count - 1));
        } else if w.count && (w[0] == #char "-" || (w[0] >= #char "0" && w[0] <= #char "9")) {
            o.mo.kind = .IMMEDIATE; o.mo.imm = ra_parse_int(w);
        } else if begins_with(w, "csr_") || begins_with(w, "CSR_") {
            o.mo.kind = .REGISTER_MASK; o.mo.index = ra_lookup_regmask(w);
        } else if ra_parse_cfi_operand(c, w, *o.mo) {
        } else {
            ra_fatal(tprint("MIR: unsupported operand '%' in '%'", w, c.s));
        }
        // offsets of globals / symbols: " + N" / " - N"
        if o.mo.kind == .GLOBAL_ADDRESS || o.mo.kind == .EXTERNAL_SYMBOL || o.mo.kind == .CONSTANT_POOL_INDEX {
            save := c.p;
            if ra_accept(c, #char "+") o.mo.imm = ra_parse_int(ra_word(c));
            else if ra_accept(c, #char "-") o.mo.imm = -ra_parse_int(ra_word(c));
            else c.p = save;
        }
        if o.mo.kind == .REGISTER && ra_peek(c) == #char "(" {
            c.p += 1;
            w2 := ra_word(c);
            if w2 == "tied-def" o.tied_def = ra_parse_int(ra_word(c));
            ra_expect(c, #char ")");
        }
        return o;
    }
    if eq >= 0 {
        while c.p < eq {
            array_add(*defs, parse_operand(*c, names, true));
            if !ra_accept(*c, #char ",") break;
        }
        ra_skip_ws(*c);
        ra_expect(*c, #char "=");
    }
    // instruction flags, then the opcode
    iflags: u32 = 0;
    opc_name: string;
    while true {
        w := ra_word(*c);
        if w == {
            case "frame-setup"; iflags |= MIF_FRAME_SETUP;
            case "frame-destroy"; iflags |= MIF_FRAME_DESTROY;
            case "nnan"; iflags |= MIF_FM_NO_NANS;
            case "ninf"; iflags |= MIF_FM_NO_INFS;
            case "nsz"; iflags |= MIF_FM_NSZ;
            case "arcp"; iflags |= MIF_FM_ARCP;
            case "contract"; iflags |= MIF_FM_CONTRACT;
            case "afn"; iflags |= MIF_FM_AFN;
            case "reassoc"; iflags |= MIF_FM_REASSOC;
            case "nuw"; iflags |= MIF_NO_UWRAP;
            case "nsw"; iflags |= MIF_NO_SWRAP;
            case "exact"; iflags |= MIF_IS_EXACT;
            case "nofpexcept"; iflags |= MIF_NO_FP_EXCEPT;
            case "nomerge"; iflags |= MIF_NO_MERGE;
            case "unpredictable"; iflags |= MIF_UNPREDICTABLE;
            case "noconvergent"; iflags |= MIF_NO_CONVERGENT;
            case "nneg"; iflags |= MIF_NON_NEG;
            case "disjoint"; iflags |= MIF_DISJOINT;
            case "samesign"; iflags |= MIF_SAME_SIGN;
            case "inbounds"; iflags |= MIF_IN_BOUNDS;
            case "lr-split"; iflags |= MIF_LRSPLIT;
            case; opc_name = w; break;
        }
    }
    opc := ra_lookup_opcode(opc_name);
    while !ra_at_end(*c) {
        array_add(*uses, parse_operand(*c, names, false));
        if !ra_accept(*c, #char ",") break;
    }
    i := mi_build(b, MI_NONE, opc);
    mi(i).flags = iflags;
    all: [..] Op; all.allocator = temp;
    for defs array_add(*all, it);
    for uses array_add(*all, it);
    for all {
        if it.vclass != NONE && mreg_is_virtual(it.mo.reg) mri_set_reg_class(it.mo.reg, it.vclass);
        // operands are appended in order (mi_add_operand would move explicit operands before implicit ones, which
        // the printed order already respects)
        mi_add_operand(i, it.mo);
    }
    if mem_text.count ra_mir_parse_mem_operands(i, mem_text);
    any_tied := false;
    for all if it.tied_def >= 0 { mi_tie_operands(i, it.tied_def, it_index); any_tied = true; }
    // MIParser::assignRegisterTies: without explicit annotations the MCInstrDesc's TIED_TO constraints apply
    if !any_tied {
        nd := mcid_operands(opc).count;
        for k: 0..min(nd, all.count)-1 {
            t := mcid_tied_to(opc, cast(u32) k);
            if t >= 0 && mf_op_is_reg(i, k) && mf_op_is_reg(i, t) mi_tie_operands(i, t, k);
        }
    }
}

// MIParser::parseMachineMemoryOperand (the forms llc prints for x86): "(flags load|store [ordering] (type) from|into
// ptr [+ off], align N, basealign N, !tbaa ...)", comma separated. IR values are resolved by their printed name;
// metadata (!tbaa, !alias.scope, ...) is skipped.
ra_mir_parse_mem_operands :: (i: Mi, text: string) {
    t := text;
    dl := find_index_from_left(t, ", debug-location");
    if dl >= 0 t = slice(t, 0, dl);
    p := 0;
    while p < t.count {
        while p < t.count && t[p] != #char "(" p += 1;
        if p >= t.count break;
        depth := 0; q := p;
        while q < t.count {
            if t[q] == #char "(" depth += 1;
            if t[q] == #char ")" { depth -= 1; if depth == 0 break; }
            q += 1;
        }
        body := slice(t, p + 1, q - p - 1);
        p = q + 1;
        m: Mach_Mem_Operand;
        c := Ra_Scan.{s = body};
        while true {
            save := c.p;
            w := ra_word(*c);
            if w == {
                case "volatile"; m.flags |= MMO_VOLATILE;
                case "non-temporal"; m.flags |= MMO_NON_TEMPORAL;
                case "dereferenceable"; m.flags |= MMO_DEREFERENCEABLE;
                case "invariant"; m.flags |= MMO_INVARIANT;
                case "load"; m.flags |= MMO_LOAD;
                case "store"; m.flags |= MMO_STORE;
                case "unordered"; if m.ordering m.failure_ordering = 1; else m.ordering = 1;
                case "monotonic"; if m.ordering m.failure_ordering = 2; else m.ordering = 2;
                case "acquire"; if m.ordering m.failure_ordering = 4; else m.ordering = 4;
                case "release"; if m.ordering m.failure_ordering = 5; else m.ordering = 5;
                case "acq_rel"; if m.ordering m.failure_ordering = 6; else m.ordering = 6;
                case "seq_cst"; if m.ordering m.failure_ordering = 7; else m.ordering = 7;
                case "syncscope";
                    ra_expect(*c, #char "("); while c.p < c.s.count && c.s[c.p] != #char ")" c.p += 1; c.p += 1;
                    m.sync_scope = 0;
                    continue;
                case "unknown-size"; m.size_unknown = true; break;
                case;
                    c.p = save;
                    break;
            }
        }
        if (m.flags & (MMO_LOAD | MMO_STORE)) == 0 ra_fatal(tprint("MIR: bad memory operand (%)", body));
        if m.ordering != 0 && body.count && find_index_from_left(body, "syncscope") < 0 m.sync_scope = 1;
        if !m.size_unknown {
            ra_expect(*c, #char "(");
            st := c.p;
            while c.p < c.s.count && c.s[c.p] != #char ")" c.p += 1;
            ty := slice(c.s, st, c.p - st);
            c.p += 1;
            if begins_with(ty, "s") m.mem_ty = llt_scalar(cast(u32) ra_parse_int(slice(ty, 1, ty.count - 1)));
            else if begins_with(ty, "p") m.mem_ty = llt_pointer(cast(u32) ra_parse_int(slice(ty, 1, ty.count - 1)), 64);
            else if begins_with(ty, "<") {
                // <N x sB>
                parts := split(slice(ty, 1, ty.count - 2), " x ",, temp);
                m.mem_ty.kind = .VECTOR_SCALAR;
                m.mem_ty.elems = cast(u32) ra_parse_int(trim(parts[0]));
                e := trim(parts[1]);
                if begins_with(e, "p") { m.mem_ty.kind = .VECTOR_POINTER; m.mem_ty.bits = 64; m.mem_ty.addrspace = cast(u32) ra_parse_int(slice(e, 1, e.count - 1)); }
                else m.mem_ty.bits = cast(u32) ra_parse_int(slice(e, 1, e.count - 1));
            } else ra_fatal(tprint("MIR: memory type %", ty));
        }
        w := ra_word(*c);
        if w == "from" || w == "into" || w == "on" {
            if ra_peek(*c) == #char "`" {
                // a constant expression pointer (MIParser::parseIRValue on a quoted constant): through the IR parser
                c.p += 1;
                st := c.p;
                while c.p < c.s.count && c.s[c.p] != #char "`" c.p += 1;
                m.ptr_kind = .IR_VALUE;
                m.ptr_value = ra_parse_ir_constant(slice(c.s, st, c.p - st));
                c.p += 1;
                w = "";
            }
        }
        if w == "from" || w == "into" || w == "on" {
            w2 := ra_word(*c);
            if w2 == "constant-pool" m.ptr_kind = .CONSTANT_POOL;
            else if w2 == "stack" m.ptr_kind = .STACK;
            else if w2 == "got" m.ptr_kind = .GOT;
            else if w2 == "jump-table" m.ptr_kind = .JUMP_TABLE;
            else if w2 == "unknown-address" m.ptr_kind = .NONE;
            else if begins_with(w2, "%fixed-stack.") || begins_with(w2, "%stack.") { m.ptr_kind = .FIXED_STACK; m.ptr_fi = ra_fi_from_ref(w2); }
            else if begins_with(w2, "@") { m.ptr_kind = .IR_VALUE; m.ptr_value = ra_find_global(slice(w2, 1, w2.count - 1)); }
            else if w2 == "call-entry" {
                w3 := ra_word(*c);
                if begins_with(w3, "@") { m.ptr_kind = .GLOBAL_VALUE_CALL_ENTRY; m.ptr_value = ra_find_global(slice(w3, 1, w3.count - 1)); }
                else { m.ptr_kind = .EXTERNAL_SYMBOL_CALL_ENTRY; m.ptr_sym = copy_string(slice(w3, 1, w3.count - 1)); }
            } else if begins_with(w2, "%ir.") {
                m.ptr_kind = .NONE;
                for blk: fn_blocks(mfn.ir_func) for inst: block_insts(blk) if mi_ir_value_ref(inst) == w2 { m.ptr_kind = .IR_VALUE; m.ptr_value = inst; }
                if m.ptr_kind == .NONE for k: 0..cast(s64) fn_nargs(mfn.ir_func) - 1 { a := fn_arg(mfn.ir_func, cast(u32) k); if mi_ir_value_ref(a) == w2 { m.ptr_kind = .IR_VALUE; m.ptr_value = a; } }
                if m.ptr_kind == .NONE ra_fatal(tprint("MIR: unknown IR value %", w2));
            } else ra_fatal(tprint("MIR: memory operand pointer %", w2));
            if ra_accept(*c, #char "+") m.offset = ra_parse_int(ra_word(*c));
            else if ra_accept(*c, #char "-") m.offset = -ra_parse_int(ra_word(*c));
        } else if w.count == 0 {
            // no pointer (or a quoted constant expression): an offset may still follow, "(store (s128) + 16)"
            if ra_accept(*c, #char "+") m.offset = ra_parse_int(ra_word(*c));
            else if ra_accept(*c, #char "-") m.offset = -ra_parse_int(ra_word(*c));
        }
        // alignment: llc prints it only when it differs from the size; basealign when the offset lowers it
        align: s64 = -1; basealign: s64 = -1;
        while ra_accept(*c, #char ",") {
            if ra_peek(*c) == #char "!" {   // !tbaa !N, !alias.scope !N, ... (metadata not resolved)
                while c.p < c.s.count && c.s[c.p] != #char "," c.p += 1;
                continue;
            }
            k := ra_word(*c);
            if k == "align" align = ra_parse_int(ra_word(*c));
            else if k == "basealign" basealign = ra_parse_int(ra_word(*c));
            else if k == "addrspace" m.addrspace = cast(u32) ra_parse_int(ra_word(*c));
            else if begins_with(k, "!") { ra_word(*c); }   // !tbaa !N etc. (metadata not resolved)
            else ra_fatal(tprint("MIR: memory operand field % in (%)", k, body));
        }
        if basealign >= 0 m.base_align_log2 = log2_of_align(cast(u64) basealign);
        else if align >= 0 m.base_align_log2 = log2_of_align(cast(u64) align);
        else {
            bits := cast(u64) m.mem_ty.bits;
            if m.mem_ty.kind == .VECTOR_SCALAR || m.mem_ty.kind == .VECTOR_POINTER bits *= m.mem_ty.elems;
            m.base_align_log2 = log2_of_align((bits + 7) / 8);
        }
        mi_add_mem_operand(i, m);
    }
}

// ---------------------------------------------------------------- one function document
ra_yaml_field :: (item: string, key: string) -> string {
    k := tprint("% ", key);
    p := find_index_from_left(item, tprint("%:", key));
    while p > 0 && ra_is_word_char(item[p - 1]) p = find_index_from_left(item, tprint("%:", key), p + 1);
    if p < 0 return "";
    v := slice(item, p + key.count + 1, item.count - p - key.count - 1);
    v = trim_left(v);
    e := 0;
    if v.count && v[0] == #char "'" {
        e = find_index_from_left(slice(v, 1, v.count - 1), #char "'");
        return slice(v, 1, e);
    }
    while e < v.count && v[e] != #char "," && v[e] != #char "}" e += 1;
    return trim(slice(v, 0, e));
}

ra_mir_parse_function :: (doc: string, fn_number: s32) {
    lines := split(doc, "\n");
    name := "";
    for lines if begins_with(it, "name:") { name = trim(slice(it, 5, it.count - 5)); break; }
    f := ra_find_global(name);
    mf_reset(f, vname(f), fn_number);
    mfn.properties = MFP_IS_SSA | MFP_TRACKS_LIVENESS;
    names: Table(string, Mreg);
    names.allocator = temp;
    section := "";
    item: String_Builder; item.allocator = temp;
    fixed_items: [..] string; fixed_items.allocator = temp;
    ra_stack_slot_fi.count = 0;
    jt_lines: [..] string; jt_lines.allocator = temp;
    flush_item :: (section: string, it_text: string) #expand {
        if !it_text.count return;
        if section == "registers" {
            id := ra_parse_int(ra_yaml_field(it_text, "id"));
            while mfn.vregs.count <= id mri_create_vreg(NONE);
            cls := ra_yaml_field(it_text, "class");
            if cls != "_" mri_set_reg_class(mreg_from_virt_index(cast(u32) id), ra_lookup_rc(cls));
        } else if section == "liveins" {
            r := ra_yaml_field(it_text, "reg");
            v := ra_yaml_field(it_text, "virtual-reg");
            vr: Mreg = 0;
            if v.count vr = mreg_from_virt_index(cast(u32) ra_parse_int(slice(v, 1, v.count - 1)));
            mri_add_live_in(ra_lookup_reg(slice(r, 1, r.count - 1)), vr);
        } else if section == "fixedStack" {
            array_add(*fixed_items, copy_string(it_text,, allocator = temp));
        } else if section == "fixedStackCreate" {
            size := ra_parse_int(ra_yaml_field(it_text, "size"));
            off := ra_parse_int(ra_yaml_field(it_text, "offset"));
            immutable := ra_yaml_field(it_text, "isImmutable") == "true";
            aliased := ra_yaml_field(it_text, "isAliased") == "true";
            t := ra_yaml_field(it_text, "type");
            fi: s32;
            if t == "spill-slot" fi = mfi_create_fixed_spill_stack_object(size, off, immutable);
            else fi = mfi_create_fixed_object(size, off, immutable, aliased);
            mfi_object(fi).align_log2 = log2_of_align(cast(u64) ra_parse_int(ra_yaml_field(it_text, "alignment")));
        } else if section == "constants" {
            v := ra_yaml_field(it_text, "value");
            cut := find_index_from_left(v, " alignment:");
            if cut >= 0 v = slice(v, 0, cut);
            al := log2_of_align(cast(u64) ra_parse_int(ra_yaml_field(it_text, "alignment")));
            c := ra_parse_fp_constant(v);
            array_add(*mfn.constant_pool, .{c, al});
        } else if section == "stack" {
            sz := ra_yaml_field(it_text, "size");
            size := ifx sz.count then ra_parse_int(sz) else 0;
            al := log2_of_align(cast(u64) ra_parse_int(ra_yaml_field(it_text, "alignment")));
            t := ra_yaml_field(it_text, "type");
            nm := ra_yaml_field(it_text, "name");
            alloca: Value_Id = NONE;
            if nm.count for blk: fn_blocks(mfn.ir_func) for inst: block_insts(blk) if vname(inst) == nm alloca = inst;
            fi: s32;
            if t == "spill-slot" fi = mfi_create_spill_stack_object(size, al);
            else if t == "variable-sized" fi = mfi_create_variable_sized_object(al, alloca);
            else fi = mfi_create_stack_object(size, al, false, alloca);
            mfi_object(fi).alloca = alloca;
            id := ra_parse_int(ra_yaml_field(it_text, "id"));
            while ra_stack_slot_fi.count <= id array_add(*ra_stack_slot_fi, -1);
            ra_stack_slot_fi[id] = fi;   // MIRParser StackObjectSlots: yaml ids may have holes
        }
    }
    sr_pending := 0; save_num: s64 = -1; restore_num: s64 = -1;   // frameInfo savePoint / restorePoint
    li := 0;
    while li < lines.count {
        line := lines[li];
        li += 1;
        if begins_with(line, "body:") break;
        if line.count && line[0] != #char " " {
            flush_item(section, builder_to_string(*item,, allocator = temp));
            colon := find_index_from_left(line, #char ":");
            section = ifx colon > 0 then slice(line, 0, colon) else "";
            continue;
        }
        t := trim(line);
        if section == "jumpTable" { array_add(*jt_lines, t); continue; }
        if section == "frameInfo" {
            k := find_index_from_left(t, #char ":");
            if k < 0 continue;
            key := slice(t, 0, k); val := trim(slice(t, k + 1, t.count - k - 1));
            if key == "savePoint" { sr_pending = 1; continue; }
            if key == "restorePoint" { sr_pending = 2; continue; }
            if key == "- point" && sr_pending {
                v := val;
                if v.count >= 2 && v[0] == #char "'" v = slice(v, 1, v.count - 2);
                if begins_with(v, "%bb.") {
                    n := ra_parse_int(slice(v, 4, v.count - 4));
                    if sr_pending == 1 save_num = n; else restore_num = n;
                }
                sr_pending = 0;
                continue;
            }
            if key == "adjustsStack" mfn.frame.adjusts_stack = val == "true";
            else if key == "hasCalls" mfn.frame.has_calls = val == "true";
            else if key == "isFrameAddressTaken" mfn.frame.frame_address_taken = val == "true";
            else if key == "isReturnAddressTaken" mfn.frame.return_address_taken = val == "true";
            else if key == "hasOpaqueSPAdjustment" mfn.frame.has_opaque_sp_adjustment = val == "true";
            else if key == "hasVAStart" mfn.frame.has_va_start = val == "true";
            else if key == "hasTailCall" mfn.frame.has_tail_call = val == "true";
            else if key == "maxCallFrameSize" mfn.frame.max_call_frame_size = cast(u32) ra_parse_int(val);
            continue;
        }
        if begins_with(t, "- ") {
            flush_item(section, builder_to_string(*item,, allocator = temp));
            append(*item, slice(t, 2, t.count - 2));
        } else {
            append(*item, " ");
            append(*item, t);
        }
    }
    flush_item(section, builder_to_string(*item,, allocator = temp));
    // fixed objects are created in yaml order like MIRParser::initializeFrameInfo, so yaml id k is FI -(k+1)
    // (and llc prints it back as fixed-stack.(n-1-k))
    for fixed_items flush_item("fixedStackCreate", it);
    // body: first pass creates the blocks, second pass the instructions
    body_start := li;
    ra_printed_block_number.count = 0;
    for k: body_start..lines.count-1 {
        t := trim(lines[k]);
        if begins_with(t, "bb.") && t[t.count - 1] == #char ":" {
            b := mbb_create();
            mf_push_block(b);
            num_end := 3;
            while num_end < t.count && t[num_end] >= #char "0" && t[num_end] <= #char "9" num_end += 1;
            while ra_printed_block_number.count <= b array_add(*ra_printed_block_number, -1);
            ra_printed_block_number[b] = ra_parse_int(slice(t, 3, num_end - 3));
            mbb(b).number = cast(s32) b;
            hdr := slice(t, num_end, t.count - num_end - 1);
            mbb(b).ir_block = ra_find_ir_block(hdr);
            // block attributes (MIPrinter::printName / printBasicBlock attributes)
            if contains(hdr, "landing-pad") mbb(b).is_eh_pad = true;
            if contains(hdr, "machine-block-address-taken") mbb(b).machine_block_address_taken = true;
            if contains(hdr, "inlineasm-br-indirect-target") mbb(b).is_inline_asm_br_indirect_target = true;
            at := find_index_from_left(hdr, "ir-block-address-taken ");
            if at >= 0 {
                ref := slice(hdr, at + 23, hdr.count - at - 23);   // %ir-block.N or %ir-block.NAME
                e := 0;
                while e < ref.count && ref[e] != #char "," && ref[e] != #char ")" e += 1;
                ref = slice(ref, 0, e);
                nm := ifx begins_with(ref, "%ir-block.") then slice(ref, 10, ref.count - 10) else ref;
                num_ok := nm.count > 0;
                for ch: cast([] u8) nm if ch < #char "0" || ch > #char "9" num_ok = false;
                mbb(b).address_taken_ir_block = ra_find_ir_block(ifx num_ok then ref else tprint(".%", nm));
            }
            al := find_index_from_left(hdr, "align ");
            if al >= 0 { c := Ra_Scan.{s = slice(hdr, al + 6, hdr.count - al - 6)}; mbb(b).align_log2 = log2_of_align(cast(u64) ra_parse_int(ra_word(*c))); }
            cf := find_index_from_left(hdr, "call-frame-size ");
            if cf >= 0 { c := Ra_Scan.{s = slice(hdr, cf + 16, hdr.count - cf - 16)}; mbb(b).call_frame_size = xx ra_parse_int(ra_word(*c)); }
        }
    }
    if save_num >= 0 mfn.frame.save_point = ra_block_by_number(save_num);
    if restore_num >= 0 mfn.frame.restore_point = ra_block_by_number(restore_num);
    mfn.numbering.count = 0;
    for b, bi: mfn.blocks {
        while mfn.numbering.count <= b.number array_add(*mfn.numbering, MI_NONE);
        mfn.numbering[b.number] = cast(Mbb) bi;
    }
    // jump tables: "kind: block-address", entries "- id: N" / "blocks: [ '%bb.1', ... ]" (possibly wrapped)
    if jt_lines.count {
        all := join(..jt_lines, " ",, allocator = temp);
        if find_index_from_left(all, "kind: block-address") < 0 && find_index_from_left(all, "kind:            block-address") < 0
            ra_fatal("unsupported: jump table kind in the MIR driver");
        mfn.jt_entry_kind = .BLOCK_ADDRESS;
        p := 0;
        while true {
            q := find_index_from_left(all, "blocks:", p);
            if q < 0 break;
            lb := find_index_from_left(all, "[", q);
            rb := find_index_from_left(all, "]", lb);
            blocks: [..] Mbb; blocks.allocator = temp;
            for w: split(slice(all, lb + 1, rb - lb - 1), ",") {
                n := trim(trim(w), "'");
                if n.count blocks.count += 0;
                if n.count array_add(*blocks, ra_block_by_number(ra_parse_int(slice(n, 4, n.count - 4))));
            }
            mf_create_jump_table(blocks);
            p = rb;
        }
    }
    cur := MI_NONE;
    for k: body_start..lines.count-1 {
        t := trim(lines[k]);
        if !t.count || t == "..." continue;
        if begins_with(t, "bb.") && t[t.count - 1] == #char ":" {
            num_end := 3;
            while num_end < t.count && t[num_end] >= #char "0" && t[num_end] <= #char "9" num_end += 1;
            cur = ra_block_by_number(ra_parse_int(slice(t, 3, num_end - 3)));
            continue;
        }
        if begins_with(t, "successors:") {
            c := Ra_Scan.{s = slice(t, 11, t.count - 11)};
            while !ra_at_end(*c) {
                w := ra_word(*c);
                s := ra_block_by_number(ra_parse_int(slice(w, 4, w.count - 4)));
                prob := MBB_PROB_UNKNOWN;
                if ra_accept(*c, #char "(") {
                    pw := ra_word(*c);
                    v, ok := string_to_int(slice(pw, 2, pw.count - 2), 16, s64);
                    prob = cast(u32) v;
                    ra_expect(*c, #char ")");
                }
                mbb_add_successor(cur, s, prob);
                if !ra_accept(*c, #char ",") break;
            }
            mbb_normalize_succ_probs(cur);   // MIParser::parseBasicBlockSuccessors
            continue;
        }
        if begins_with(t, "liveins:") {
            for w: split(slice(t, 8, t.count - 8), ",") {
                n := trim(w);
                if n.count mbb_add_live_in(cur, ra_lookup_reg(slice(n, 1, n.count - 1)));
            }
            continue;
        }
        if t[0] == #char ";" continue;
        ra_mir_parse_instr(t, cur, *names);
    }
}

// " (%ir-block.N)" / ".name" after the block number
ra_find_ir_block :: (s: string) -> Value_Id {
    f := mfn.ir_func;
    if begins_with(s, ".") {
        n := slice(s, 1, s.count - 1);
        sp := find_index_from_left(n, #char " ");
        if sp >= 0 n = slice(n, 0, sp);
        for fn_blocks(f) if vname(it) == n return it;
        return NONE;
    }
    p := find_index_from_left(s, "%ir-block.");
    if p < 0 return NONE;
    rest := slice(s, p + 10, s.count - p - 10);
    e := 0;
    while e < rest.count && ra_is_word_char(rest[e]) && rest[e] != #char "." e += 1;
    rest = slice(rest, 0, e);
    num, ok := string_to_int(rest, 10, s64);
    printer_begin_function(f);
    for fn_blocks(f) {
        if ok && !vname(it).count && it < W.fslot.count && W.fslot[it] == num return it;
        if !ok && vname(it) == rest return it;
    }
    return NONE;
}

mf_op_is_reg :: (i: Mi, k: s64) -> bool { return k < mi_num_operands(i) && mi_op(i, k).kind == .REGISTER; }

// a constant-pool value as MIR prints it: "<type> <literal>" (decimal, or hex bits with an f0x / 0x prefix;
// x86_fp80 as f0x / 0xK + 20 hex digits)
ra_parse_fp_constant :: (v: string) -> Value_Id {
    sp := find_index_from_left(v, #char " ");
    if sp < 0 ra_fatal(tprint("MIR: bad constant '%'", v));
    ty := slice(v, 0, sp);
    lit := trim(slice(v, sp + 1, v.count - sp - 1));
    hex := "";
    if begins_with(lit, "f0x") hex = slice(lit, 3, lit.count - 3);
    else if begins_with(lit, "0xK") hex = slice(lit, 3, lit.count - 3);
    else if begins_with(lit, "0x") hex = slice(lit, 2, lit.count - 2);
    // APFloat's special values as the MIR constant pool prints them
    special :: (lit: string, is_double: bool) -> bool, u64 {
        neg := lit.count && lit[0] == #char "-";
        body := ifx lit.count && (lit[0] == #char "-" || lit[0] == #char "+") then slice(lit, 1, lit.count - 1) else lit;
        sign: u64 = 0;
        if neg sign = ifx is_double then cast(u64) 0x8000_0000_0000_0000 else cast(u64) 0x8000_0000;
        if body == "inf" return true, sign | (ifx is_double then cast(u64) 0x7FF0_0000_0000_0000 else cast(u64) 0x7F80_0000);
        if body == "qnan" return true, sign | (ifx is_double then cast(u64) 0x7FF8_0000_0000_0000 else cast(u64) 0x7FC0_0000);
        return false, 0;
    }
    hexval :: (h: string) -> u64 { r: u64 = 0; for c: cast([] u8) h { d: u64 = ifx c <= #char "9" then cast(u64) (c - #char "0") else cast(u64) ((c | 0x20) - #char "a" + 10); r = (r << 4) | d; } return r; }
    // decimal / special literals (+qnan, decimal x86_fp80) go through the IR parser below
    if hex.count if ty == {
        case "double";
            bits: u64;
            is_special, sbits := special(lit, true);
            if is_special bits = sbits;
            else if hex.count bits = hexval(hex);
            else { d, ok := string_to_float64(lit); if !ok ra_fatal(tprint("MIR: bad constant '%'", v)); bits = (cast(*u64) *d).*; }
            return const_fp_words(type_simple(.DOUBLE), .[bits]);
        case "float";
            bits: u64;
            is_special, sbits := special(lit, false);
            if is_special bits = sbits;
            else if hex.count == 8 bits = hexval(hex);
            else {
                d: float64;
                if hex.count { b64 := hexval(hex); d = (cast(*float64) *b64).*; }
                else { ok: bool; d, ok = string_to_float64(lit); if !ok ra_fatal(tprint("MIR: bad constant '%'", v)); }
                f := cast(float32) d;
                bits = (cast(*u32) *f).*;
            }
            return const_fp_words(type_simple(.FLOAT), .[bits]);
        case "x86_fp80";
            if !hex.count {
                // decimal (the value is exact as a double): widen the double's bits to the 80-bit format
                d, ok := string_to_float64(lit);
                if !ok ra_fatal(tprint("MIR: bad x86_fp80 constant '%'", v));
                b := (cast(*u64) *d).*;
                sgn := b >> 63; ex := cast(s64) ((b >> 52) & 0x7FF); fr := b & 0xF_FFFF_FFFF_FFFF;
                if ex == 0 && fr == 0 return const_fp_words(type_simple(.X86_FP80), .[0, sgn << 15]);
                if ex == 0 || ex == 0x7FF ra_fatal(tprint("unsupported: x86_fp80 constant '%' in the MIR driver", v));
                mant := (cast(u64) 1 << 63) | (fr << 11);
                se := (sgn << 15) | cast(u64) (ex - 1023 + 16383);
                return const_fp_words(type_simple(.X86_FP80), .[mant, se]);
            }
            if hex.count != 20 ra_fatal(tprint("MIR: bad x86_fp80 constant '%'", v));
            se := hexval(slice(hex, 0, 4));
            mant := hexval(slice(hex, 4, 16));
            return const_fp_words(type_simple(.X86_FP80), .[mant, se]);
    }
    // anything else (vectors, splats, integers): the IR parser's constant syntax, as MIParser does
    // (parseIRConstant). Global references are not resolved here.
    if contains(v, "@") ra_fatal(tprint("unsupported: constant '%' in the MIR driver", v));
    return ra_parse_ir_constant(v);
}
ra_parse_ir_constant :: (v: string) -> Value_Id {
    saved_lx := P.lx; saved_tok := P.tok; saved_fnv := P.fnv;
    P.lx = .{}; P.lx.src = v; P.lx.file = "<MIR constant>"; P.fnv = NONE;
    next();
    c := parse_type_and_value();
    if P.tok.kind != .EOF ra_fatal(tprint("unsupported: constant '%' in the MIR driver", v));
    P.lx = saved_lx; P.tok = saved_tok; P.fnv = saved_fnv;
    return c;
}

// CFI_INSTRUCTION operands (MIParser::parseCFIOperand): adds the frame instruction, the operand is its index
ra_parse_cfi_operand :: (c: *Ra_Scan, w: string, mo: *Mach_Operand) -> bool {
    cfi: Mc_Cfi;
    reg :: (c: *Ra_Scan) -> u32 {
        rw := ra_word(c);
        if !begins_with(rw, "$") ra_fatal(tprint("MIR: expected a register in CFI operand '%'", c.s));
        return cast(u32) mi_target_reg_to_dwarf(ra_lookup_reg(slice(rw, 1, rw.count - 1)));
    }
    num :: (c: *Ra_Scan) -> s64 {
        iw := ra_word(c);
        if iw.count == 0 && ra_peek(c) == #char "-" { c.p += 1; iw = tprint("-%", ra_word(c)); }
        return ra_parse_int(iw);
    }
    if w == {
        case "same_value"; cfi.op = .SAME_VALUE; cfi.reg = reg(c);
        case "remember_state"; cfi.op = .REMEMBER_STATE;
        case "restore_state"; cfi.op = .RESTORE_STATE;
        case "offset"; cfi.op = .OFFSET; cfi.reg = reg(c); ra_expect(c, #char ","); cfi.offset = num(c);
        case "rel_offset"; cfi.op = .REL_OFFSET; cfi.reg = reg(c); ra_expect(c, #char ","); cfi.offset = num(c);
        case "def_cfa_register"; cfi.op = .DEF_CFA_REGISTER; cfi.reg = reg(c);
        case "def_cfa_offset"; cfi.op = .DEF_CFA_OFFSET; cfi.offset = num(c);
        case "adjust_cfa_offset"; cfi.op = .ADJUST_CFA_OFFSET; cfi.offset = num(c);
        case "def_cfa"; cfi.op = .DEF_CFA; cfi.reg = reg(c); ra_expect(c, #char ","); cfi.offset = num(c);
        case "restore"; cfi.op = .RESTORE; cfi.reg = reg(c);
        case "undefined"; cfi.op = .UNDEFINED; cfi.reg = reg(c);
        case; return false;
    }
    mo.kind = .CFI_INDEX;
    mo.index = mf_add_frame_inst(cfi);
    return true;
}

ra_mir_block_with_number :: (n: s64) -> Mbb {
    b := mfn.first_block;
    while b != MI_NONE { if mbb(b).number == n return b; b = mbb(b).next; }
    ra_fatal(tprint("MIR: no block bb.%", n));
    return MI_NONE;
}
