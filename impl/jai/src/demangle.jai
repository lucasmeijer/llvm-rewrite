// llvm::demangle (llvm/lib/Demangle/Demangle.cpp) and the Itanium demangler: a port of
// llvm/include/llvm/Demangle/ItaniumDemangle.h (the AbstractManglingParser grammar and the Node printLeft /
// printRight rules, OutputBuffer's pack expansion state) and llvm/lib/Demangle/ItaniumDemangle.cpp
// (itaniumDemangle, parse_discriminator), including <expression>s and their precedence-driven parenthesization. Not
// ported, failing loudly when a mangled name needs them: floating-point literals (LLVM prints them with the host's
// printf("%a")) and the Rust / D demanglers. The Microsoft demangler handles only narrow
// string literals and plain global variables (dm_msvc_*). A name LLVM's grammar rejects is returned unchanged, as
// llvm::demangle does.
//
// Data layout: AST nodes are rows of `dmp.nodes` (Dmn) tagged with the C++ node class (Dmk); children are row
// numbers, node arrays are slices of row numbers. The C++ virtual hasRHSComponent / hasArray / hasFunction /
// getSyntaxNode / printLeft / printRight are switches over the kind.

Dmk :: enum u8 {
    NAME; DOT_SUFFIX; VENDOR_EXT_QUAL; QUAL; CONV_OP; POSTFIX_QUAL; BITINT; ELAB_SPEF; TRANSFORMED; ABI_TAG;
    ENABLE_IF; OBJC_PROTO; POINTER; REFERENCE; PTR_TO_MEMBER; ARRAY; FUNCTION_TYPE; NOEXCEPT_SPEC; DYN_EXC_SPEC;
    EXPLICIT_OBJ_PARAM; FUNCTION_ENCODING; LITERAL_OP; SPECIAL_NAME; CTOR_VTABLE; NESTED; MEMBER_LIKE_FRIEND;
    MODULE_NAME; MODULE_ENTITY; LOCAL; QUALIFIED; VECTOR; PIXEL_VECTOR; BINARY_FP; SYNTH_TPARAM; TPARAM_QUAL_ARG;
    TYPE_TPARAM_DECL; CONSTRAINED_TPARAM_DECL; NONTYPE_TPARAM_DECL; TEMPLATE_TPARAM_DECL; TPARAM_PACK_DECL;
    PARAM_PACK; TEMPLATE_ARG_PACK; PACK_EXPANSION; TEMPLATE_ARGS; FWD_TEMPLATE_REF; NAME_WITH_TARGS;
    GLOBAL_QUALIFIED; EXPANDED_SPECIAL_SUB; SPECIAL_SUB; CTOR_DTOR; DTOR_NAME; UNNAMED_TYPE; CLOSURE_TYPE;
    STRUCTURED_BINDING; BOOL_EXPR; STRING_LITERAL; LAMBDA_EXPR; ENUM_LITERAL; INTEGER_LITERAL;
    FLOAT_LITERAL;   // FloatLiteralImpl<float | double | long double>: s1 = the hex digits, num = 0 | 1 | 2
    // expressions
    BINARY_EXPR; ARRAY_SUBSCRIPT; POSTFIX_EXPR; CONDITIONAL; MEMBER_EXPR; SUBOBJECT; ENCLOSING; CAST_EXPR;
    SIZEOF_PACK; CALL_EXPR; NEW_EXPR; DELETE_EXPR; PREFIX_EXPR; FUNCTION_PARAM; CONVERSION_EXPR; PTRMEM_CONV;
    INIT_LIST; BRACED; BRACED_RANGE; FOLD; THROW; NODE_ARRAY_NODE; PACK_INDEXING; REQUIRES_EXPR; EXPR_REQ;
    TYPE_REQ; NESTED_REQ;
}
// Node::Prec
DMP_PRIMARY :: cast(u8) 0; DMP_POSTFIX :: cast(u8) 1; DMP_UNARY :: cast(u8) 2; DMP_CAST :: cast(u8) 3;
DMP_PTRMEM :: cast(u8) 4; DMP_MULTIPLICATIVE :: cast(u8) 5; DMP_ADDITIVE :: cast(u8) 6; DMP_SHIFT :: cast(u8) 7;
DMP_SPACESHIP :: cast(u8) 8; DMP_RELATIONAL :: cast(u8) 9; DMP_EQUALITY :: cast(u8) 10; DMP_AND :: cast(u8) 11;
DMP_XOR :: cast(u8) 12; DMP_IOR :: cast(u8) 13; DMP_ANDIF :: cast(u8) 14; DMP_ORIF :: cast(u8) 15;
DMP_CONDITIONAL :: cast(u8) 16; DMP_ASSIGN :: cast(u8) 17; DMP_COMMA :: cast(u8) 18; DMP_DEFAULT :: cast(u8) 19;
DM_YES :: cast(u8) 0; DM_NO :: cast(u8) 1; DM_UNKNOWN :: cast(u8) 2;   // Node::Cache
DM_NONE : s32 : -1;
DM_QCONST :: cast(u8) 1; DM_QVOLATILE :: cast(u8) 2; DM_QRESTRICT :: cast(u8) 4;
DM_REF_NONE :: cast(u8) 0; DM_REF_LVALUE :: cast(u8) 1; DM_REF_RVALUE :: cast(u8) 2;
// SpecialSubKind
DM_SS_ALLOCATOR :: 0; DM_SS_BASIC_STRING :: 1; DM_SS_STRING :: 2; DM_SS_ISTREAM :: 3; DM_SS_OSTREAM :: 4; DM_SS_IOSTREAM :: 5;

Dmn :: struct {
    kind: Dmk;
    rhs: u8 = DM_NO;
    arr: u8 = DM_NO;
    fun: u8 = DM_NO;
    s1: string;
    s2: string;
    a: s32 = DM_NONE;
    b: s32 = DM_NONE;
    c: s32 = DM_NONE;
    d: s32 = DM_NONE;
    list1: [] s32;
    list2: [] s32;
    quals: u8;
    refq: u8;
    flag: bool;
    num: s64;
    printing: bool;   // ReferenceType / ForwardTemplateReference cycle guard
    prec: u8;         // Node::Prec (expressions)
    flag2: bool;
}

DM_OUTER :: -2;   // TemplateParams entry pointing at OuterTemplateParams (-1 = a null entry)
Dmp :: struct {
    s: string;
    p: s64;
    nodes: [..] Dmn;
    names: [..] s32;
    subs: [..] s32;
    outer: [..] s32;                // OuterTemplateParams
    lists: [..] [..] s32;           // the other TemplateParamLists (ScopedTemplateParamList)
    tparams: [..] s32;              // TemplateParams: DM_OUTER, -1 or a row of `lists`
    fwd_refs: [..] s32;
    try_to_parse_template_args := true;
    permit_forward_template_refs := false;
    incomplete_tparam_tracking := false;
    parsing_lambda_params_at_level: s64 = -1;
    num_synthetic: [3] u32;
    unsupported: string;            // set when the name needs an unported part of the grammar
    canon: *Ic_Canon;               // the canonicalizing allocator of ItaniumManglingCanonicalizer, if any
}

Dmo :: struct {   // OutputBuffer
    buf: [..] u8;
    pack_index: u32 = 0xFFFF_FFFF;
    pack_max: u32 = 0xFFFF_FFFF;
    paren_depth: u32;
    inside_template: bool;
}

// ---------------------------------------------------------------- llvm::demangle

llvm_demangle :: (name: string) -> string {
    r, ok := dm_non_microsoft(name, true);
    if ok return r;
    if name.count > 0 && name[0] == #char "_" {
        r2, ok2 := dm_non_microsoft(slice(name, 1, name.count - 1), false);
        if ok2 return r2;
    }
    // microsoftDemangle
    if begins_with(name, "??_C@_0") {
        m, mok := dm_msvc_string_literal(name);
        if mok return m;
    }
    if begins_with(name, "?") && !begins_with(name, "??") {
        m, mok := dm_msvc_simple_variable(name);
        if mok return m;
    }
    if begins_with(name, "?") fatal("demangle: the Microsoft mangled name '%' is not supported", name);
    return name;
}

// nonMicrosoftDemangle
dm_non_microsoft :: (name_in: string, can_have_leading_dot: bool) -> (string, bool) {
    name := name_in;
    prefix := "";
    if can_have_leading_dot && name.count > 0 && name[0] == #char "." { name = slice(name, 1, name.count - 1); prefix = "."; }
    if dm_is_itanium_encoding(name) {
        r, ok := dm_itanium_demangle(name, name_in);
        if !ok return "", false;
        return tconcat(prefix, r), true;
    }
    r: string; ok: bool;
    if begins_with(name, "_R") r, ok = llvm_rust_demangle(name);
    else if begins_with(name, "_D") r, ok = llvm_dlang_demangle(name);
    if !ok return "", false;
    return tconcat(prefix, r), true;
}

dm_is_itanium_encoding :: (s_in: string) -> bool {
    s := s_in;
    if begins_with(s, "__alloc_token_") {
        s = slice(s, 14, s.count - 14);
        if s.count && s[0] >= #char "0" && s[0] <= #char "9" {
            while s.count && s[0] >= #char "0" && s[0] <= #char "9" s = slice(s, 1, s.count - 1);
            if begins_with(s, "_") s = slice(s, 1, s.count - 1);
        }
    }
    pos := 0;
    while pos < s.count && s[pos] == #char "_" pos += 1;
    return pos > 0 && pos <= 4 && pos < s.count && s[pos] == #char "Z";
}

// itaniumDemangle
dm_itanium_demangle :: (s: string, whole: string) -> (string, bool) {
    if s.count == 0 return "", false;
    p: Dmp;
    p.s = s;
    p.nodes.allocator = temp; p.names.allocator = temp; p.subs.allocator = temp; p.outer.allocator = temp;
    p.lists.allocator = temp; p.tparams.allocator = temp; p.fwd_refs.allocator = temp;
    ast := dm_parse(*p);
    if p.unsupported.count
        fatal("demangle: the Itanium mangled name '%' needs %, which is beyond the ported part of the demangler", whole, p.unsupported);
    if ast == DM_NONE return "", false;
    o: Dmo; o.buf.allocator = temp;
    dm_print(*p, *o, ast);
    r: string; r.data = o.buf.data; r.count = o.buf.count;
    return r, true;
}

// ItaniumPartialDemangler::partialDemangle + getFunctionBaseName (as used by SampleProfileMatcher's
// getDemangledBaseName, which trims trailing blanks / NULs): "" when the name does not parse to a function encoding
llvm_partial_demangle_function_base_name :: (name: string) -> string {
    // parse() of anything but an (alloc-token prefixed) _Z / __Z name gives a type or a block literal, never a
    // FunctionEncoding
    if !(begins_with(name, "_Z") || begins_with(name, "__Z") || begins_with(name, "__alloc_token_")) return "";
    if name.count == 0 return "";
    p: Dmp;
    p.s = name;
    p.nodes.allocator = temp; p.names.allocator = temp; p.subs.allocator = temp; p.outer.allocator = temp;
    p.lists.allocator = temp; p.tparams.allocator = temp; p.fwd_refs.allocator = temp;
    ast := dm_parse(*p);
    if p.unsupported.count
        fatal("demangle: the Itanium mangled name '%' needs %, which is beyond the ported part of the demangler", name, p.unsupported);
    if ast == DM_NONE || p.nodes[ast].kind != .FUNCTION_ENCODING return "";
    n := p.nodes[ast].b;
    while true {
        k := p.nodes[n].kind;
        if k == .ABI_TAG || k == .NAME_WITH_TARGS { n = p.nodes[n].a; continue; }
        if k == .MODULE_ENTITY || k == .NESTED || k == .LOCAL { n = p.nodes[n].b; continue; }
        break;
    }
    o: Dmo; o.buf.allocator = temp;
    dm_print(*p, *o, n);
    while o.buf.count && (o.buf[o.buf.count - 1] == #char " " || o.buf[o.buf.count - 1] == 0) o.buf.count -= 1;
    r: string; r.data = o.buf.data; r.count = o.buf.count;
    return r;
}

// ---------------------------------------------------------------- nodes

dm_make :: (p: *Dmp, k: Dmk) -> s32 {
    n: Dmn; n.kind = k;
    array_add(*p.nodes, n);
    return cast(s32) (p.nodes.count - 1);
}
dm_nd :: inline (p: *Dmp, n: s32) -> *Dmn { return *p.nodes[n]; }
dm_name_node :: (p: *Dmp, name: string) -> s32 { n := dm_make(p, .NAME); p.nodes[n].s1 = name; return dm_finish(p, n); }
// unfinished rows (the caller sets more fields, then calls dm_finish)
dm_raw1 :: (p: *Dmp, k: Dmk, a: s32, s1 := "") -> s32 { n := dm_make(p, k); p.nodes[n].a = a; p.nodes[n].s1 = s1; return n; }
dm_raw2 :: (p: *Dmp, k: Dmk, a: s32, b: s32) -> s32 { n := dm_make(p, k); p.nodes[n].a = a; p.nodes[n].b = b; return n; }
dm_node1 :: (p: *Dmp, k: Dmk, a: s32, s1 := "") -> s32 { return dm_finish(p, dm_raw1(p, k, a, s1)); }
dm_node2 :: (p: *Dmp, k: Dmk, a: s32, b: s32) -> s32 { return dm_finish(p, dm_raw2(p, k, a, b)); }

// AbstractManglingParser::make: with a canonicalizer (itanium_canonicalizer.jai), the finished row is uniqued
// (FoldingNodeAllocator / CanonicalizerAllocator::makeNodeSimple); otherwise it is kept as is
dm_finish :: (p: *Dmp, n: s32) -> s32 {
    if !p.canon return n;
    return ic_make(p.canon, p, n);
}
dm_copy_caches :: (p: *Dmp, n: s32, from: s32) { p.nodes[n].rhs = p.nodes[from].rhs; p.nodes[n].arr = p.nodes[from].arr; p.nodes[n].fun = p.nodes[from].fun; }

dm_pop_trailing :: (p: *Dmp, from: s64) -> [] s32 {
    // a canonicalizer keeps its nodes across parses: their arrays must outlive the temporary storage
    r := ifx p.canon then NewArray(p.names.count - from, s32) else NewArray(p.names.count - from, s32,, temp);
    for k: from..p.names.count - 1 r[k - from] = p.names[k];
    p.names.count = from;
    return r;
}

dm_qual_type :: (p: *Dmp, child: s32, q: u8) -> s32 { n := dm_make(p, .QUAL); p.nodes[n].a = child; p.nodes[n].quals = q; dm_copy_caches(p, n, child); return dm_finish(p, n); }
dm_abi_tag :: (p: *Dmp, base: s32, tag: string) -> s32 { n := dm_raw1(p, .ABI_TAG, base, tag); dm_copy_caches(p, n, base); return dm_finish(p, n); }
dm_pointer :: (p: *Dmp, pointee: s32) -> s32 { n := dm_raw1(p, .POINTER, pointee); p.nodes[n].rhs = p.nodes[pointee].rhs; return dm_finish(p, n); }
dm_reference :: (p: *Dmp, pointee: s32, rvalue: bool) -> s32 { n := dm_raw1(p, .REFERENCE, pointee); p.nodes[n].flag = rvalue; p.nodes[n].rhs = p.nodes[pointee].rhs; return dm_finish(p, n); }
dm_ptr_to_member :: (p: *Dmp, cls: s32, mem: s32) -> s32 { n := dm_raw2(p, .PTR_TO_MEMBER, cls, mem); p.nodes[n].rhs = p.nodes[mem].rhs; return dm_finish(p, n); }
dm_array_type :: (p: *Dmp, base: s32, dim: s32) -> s32 { n := dm_raw2(p, .ARRAY, base, dim); p.nodes[n].rhs = DM_YES; p.nodes[n].arr = DM_YES; return dm_finish(p, n); }
dm_param_pack :: (p: *Dmp, data: [] s32) -> s32 {
    n := dm_make(p, .PARAM_PACK);
    p.nodes[n].list1 = data;
    all_no :: (p: *Dmp, data: [] s32, which: int) -> bool {
        for data {
            c := ifx which == 0 then p.nodes[it].arr else ifx which == 1 then p.nodes[it].fun else p.nodes[it].rhs;
            if c != DM_NO return false;
        }
        return true;
    }
    p.nodes[n].arr = ifx all_no(p, data, 0) then DM_NO else DM_UNKNOWN;
    p.nodes[n].fun = ifx all_no(p, data, 1) then DM_NO else DM_UNKNOWN;
    p.nodes[n].rhs = ifx all_no(p, data, 2) then DM_NO else DM_UNKNOWN;
    return dm_finish(p, n);
}

// Node::getBaseName
dm_base_name :: (p: *Dmp, n: s32) -> string {
    nd := *p.nodes[n];
    if nd.kind == {
        case .NAME; return nd.s1;
        case .ABI_TAG; #through;
        case .NESTED; #through;
        case .MEMBER_LIKE_FRIEND; #through;
        case .MODULE_ENTITY; #through;
        case .QUALIFIED; #through;
        case .NAME_WITH_TARGS; return dm_base_name(p, ifx nd.kind == .ABI_TAG || nd.kind == .NAME_WITH_TARGS then nd.a else nd.b);
        case .GLOBAL_QUALIFIED; return dm_base_name(p, nd.a);
        case .EXPANDED_SPECIAL_SUB; return dm_expanded_base_name(nd.num);
        case .SPECIAL_SUB;
            s := dm_expanded_base_name(nd.num);
            if nd.num >= DM_SS_STRING s = slice(s, 6, s.count - 6);
            return s;
    }
    return "";
}
dm_expanded_base_name :: (k: s64) -> string {
    if k == {
        case DM_SS_ALLOCATOR; return "allocator";
        case DM_SS_BASIC_STRING; return "basic_string";
        case DM_SS_STRING; return "basic_string";
        case DM_SS_ISTREAM; return "basic_istream";
        case DM_SS_OSTREAM; return "basic_ostream";
    }
    return "basic_iostream";
}

// ---------------------------------------------------------------- printing

dmo_add :: (o: *Dmo, s: string) { for i: 0..s.count - 1 array_add(*o.buf, s[i]); }
dmo_addc :: (o: *Dmo, c: u8) { array_add(*o.buf, c); }
dmo_back :: (o: *Dmo) -> u8 { if o.buf.count == 0 return 0; return o.buf[o.buf.count - 1]; }
dmo_open :: (o: *Dmo, c: u8 = #char "(") { if o.inside_template o.paren_depth += 1; dmo_addc(o, c); }
dmo_close :: (o: *Dmo, c: u8 = #char ")") { if o.inside_template o.paren_depth -= 1; dmo_addc(o, c); }

dm_init_pack_expansion :: (o: *Dmo, count: s64) {
    if o.pack_max == 0xFFFF_FFFF { o.pack_max = cast(u32) count; o.pack_index = 0; }
}

dm_has_rhs :: (p: *Dmp, o: *Dmo, n: s32) -> bool {
    nd := *p.nodes[n];
    if nd.rhs != DM_UNKNOWN return nd.rhs == DM_YES;
    if nd.kind == {
        case .QUAL; return dm_has_rhs(p, o, nd.a);
        case .POINTER; return dm_has_rhs(p, o, nd.a);
        case .REFERENCE; return dm_has_rhs(p, o, nd.a);
        case .PTR_TO_MEMBER; return dm_has_rhs(p, o, nd.b);
        case .ARRAY; return true;
        case .FUNCTION_TYPE; return true;
        case .FUNCTION_ENCODING; return true;
        case .PARAM_PACK;
            dm_init_pack_expansion(o, nd.list1.count);
            idx := o.pack_index;
            return idx < nd.list1.count && dm_has_rhs(p, o, nd.list1[idx]);
        case .FWD_TEMPLATE_REF;
            if nd.printing return false;
            nd.printing = true;
            r := dm_has_rhs(p, o, nd.a);
            p.nodes[n].printing = false;
            return r;
    }
    return false;
}
dm_has_array :: (p: *Dmp, o: *Dmo, n: s32) -> bool {
    nd := *p.nodes[n];
    if nd.arr != DM_UNKNOWN return nd.arr == DM_YES;
    if nd.kind == {
        case .QUAL; return dm_has_array(p, o, nd.a);
        case .ARRAY; return true;
        case .PARAM_PACK;
            dm_init_pack_expansion(o, nd.list1.count);
            idx := o.pack_index;
            return idx < nd.list1.count && dm_has_array(p, o, nd.list1[idx]);
        case .FWD_TEMPLATE_REF;
            if nd.printing return false;
            nd.printing = true;
            r := dm_has_array(p, o, nd.a);
            p.nodes[n].printing = false;
            return r;
    }
    return false;
}
dm_has_function :: (p: *Dmp, o: *Dmo, n: s32) -> bool {
    nd := *p.nodes[n];
    if nd.fun != DM_UNKNOWN return nd.fun == DM_YES;
    if nd.kind == {
        case .QUAL; return dm_has_function(p, o, nd.a);
        case .FUNCTION_TYPE; return true;
        case .FUNCTION_ENCODING; return true;
        case .PARAM_PACK;
            dm_init_pack_expansion(o, nd.list1.count);
            idx := o.pack_index;
            return idx < nd.list1.count && dm_has_function(p, o, nd.list1[idx]);
        case .FWD_TEMPLATE_REF;
            if nd.printing return false;
            nd.printing = true;
            r := dm_has_function(p, o, nd.a);
            p.nodes[n].printing = false;
            return r;
    }
    return false;
}
dm_syntax_node :: (p: *Dmp, o: *Dmo, n: s32) -> s32 {
    nd := *p.nodes[n];
    if nd.kind == .PARAM_PACK {
        dm_init_pack_expansion(o, nd.list1.count);
        idx := o.pack_index;
        if idx < nd.list1.count return dm_syntax_node(p, o, nd.list1[idx]);
        return n;
    }
    if nd.kind == .FWD_TEMPLATE_REF {
        if nd.printing return n;
        nd.printing = true;
        r := dm_syntax_node(p, o, nd.a);
        p.nodes[n].printing = false;
        return r;
    }
    return n;
}

// Node::print
dm_print :: (p: *Dmp, o: *Dmo, n: s32) {
    dm_print_left(p, o, n);
    if p.nodes[n].rhs != DM_NO dm_print_right(p, o, n);
}
// Node::printAsOperand
dm_print_as_operand :: (p: *Dmp, o: *Dmo, n: s32, prec := DMP_DEFAULT, strictly_worse := false) {
    paren := cast(u32) p.nodes[n].prec >= cast(u32) prec + cast(u32) strictly_worse;
    if paren dmo_open(o);
    dm_print(p, o, n);
    if paren dmo_close(o);
}
// NodeArray::printWithComma
dm_print_with_comma :: (p: *Dmp, o: *Dmo, list: [] s32) {
    first := true;
    for list {
        before := o.buf.count;
        if !first dmo_add(o, ", ");
        after := o.buf.count;
        dm_print_as_operand(p, o, it, DMP_COMMA);
        if after == o.buf.count { o.buf.count = before; continue; }
        first = false;
    }
}
dm_print_quals :: (o: *Dmo, q: u8) {
    if q & DM_QCONST dmo_add(o, " const");
    if q & DM_QVOLATILE dmo_add(o, " volatile");
    if q & DM_QRESTRICT dmo_add(o, " restrict");
}
// ReferenceType::collapse
dm_collapse :: (p: *Dmp, o: *Dmo, n: s32) -> (rvalue: bool, node: s32) {
    rk := p.nodes[n].flag;      // true: rvalue
    cur := p.nodes[n].a;
    prev: [..] s32; prev.allocator = temp;
    while true {
        sn := dm_syntax_node(p, o, cur);
        if p.nodes[sn].kind != .REFERENCE break;
        cur = p.nodes[sn].a;
        rk = rk && p.nodes[sn].flag;   // min(LValue, RValue) = LValue
        array_add(*prev, cur);
        if prev.count > 1 && cur == prev[(prev.count - 1) / 2] return rk, DM_NONE;
    }
    return rk, cur;
}

dm_print_left :: (p: *Dmp, o: *Dmo, n: s32) {
    nd := p.nodes[n];
    if nd.kind == {
      case .NAME; dmo_add(o, nd.s1);
      case .DOT_SUFFIX; dm_print(p, o, nd.a); dmo_add(o, " ("); dmo_add(o, nd.s1); dmo_add(o, ")");
      case .VENDOR_EXT_QUAL; dm_print(p, o, nd.a); dmo_add(o, " "); dmo_add(o, nd.s1); if nd.b != DM_NONE dm_print(p, o, nd.b);
      case .QUAL; dm_print_left(p, o, nd.a); dm_print_quals(o, nd.quals);
      case .CONV_OP; dmo_add(o, "operator "); dm_print(p, o, nd.a);
      case .POSTFIX_QUAL; dm_print_left(p, o, nd.a); dmo_add(o, nd.s1);
      case .BITINT; if !nd.flag dmo_add(o, "unsigned "); dmo_add(o, "_BitInt"); dmo_open(o); dm_print(p, o, nd.a); dmo_close(o);
      case .ELAB_SPEF; dmo_add(o, nd.s1); dmo_addc(o, #char " "); dm_print(p, o, nd.a);
      case .TRANSFORMED; dmo_add(o, nd.s1); dmo_addc(o, #char "("); dm_print(p, o, nd.a); dmo_addc(o, #char ")");
      case .ABI_TAG; dm_print_left(p, o, nd.a); dmo_add(o, "[abi:"); dmo_add(o, nd.s1); dmo_add(o, "]");
      case .ENABLE_IF; dmo_add(o, " [enable_if:"); dm_print_with_comma(p, o, nd.list1); dmo_addc(o, #char "]");
      case .OBJC_PROTO; dm_print(p, o, nd.a); dmo_add(o, "<"); dmo_add(o, nd.s1); dmo_add(o, ">");
      case .POINTER;
        pe := nd.a;
        if !dm_is_objc_object_proto(p, pe) {
            dm_print_left(p, o, pe);
            if dm_has_array(p, o, pe) dmo_add(o, " ");
            if dm_has_array(p, o, pe) || dm_has_function(p, o, pe) dmo_add(o, "(");
            dmo_add(o, "*");
        } else {
            dmo_add(o, "id<"); dmo_add(o, p.nodes[pe].s1); dmo_add(o, ">");
        }
      case .REFERENCE;
        if nd.printing return;
        p.nodes[n].printing = true;
        rv, c := dm_collapse(p, o, n);
        if c != DM_NONE {
            dm_print_left(p, o, c);
            if dm_has_array(p, o, c) dmo_add(o, " ");
            if dm_has_array(p, o, c) || dm_has_function(p, o, c) dmo_add(o, "(");
            dmo_add(o, ifx rv then "&&" else "&");
        }
        p.nodes[n].printing = false;
      case .PTR_TO_MEMBER;
        dm_print_left(p, o, nd.b);
        if dm_has_array(p, o, nd.b) || dm_has_function(p, o, nd.b) dmo_add(o, "("); else dmo_add(o, " ");
        dm_print(p, o, nd.a);
        dmo_add(o, "::*");
      case .ARRAY; dm_print_left(p, o, nd.a);
      case .FUNCTION_TYPE; dm_print_left(p, o, nd.a); dmo_add(o, " ");
      case .DYN_EXC_SPEC; dmo_add(o, "throw"); dmo_open(o); dm_print_with_comma(p, o, nd.list1); dmo_close(o);
      case .EXPLICIT_OBJ_PARAM; dmo_add(o, "this "); dm_print(p, o, nd.a);
      case .FUNCTION_ENCODING;
        if nd.a != DM_NONE {
            dm_print_left(p, o, nd.a);
            if !dm_has_rhs(p, o, nd.a) dmo_add(o, " ");
        }
        dm_print(p, o, nd.b);
      case .LITERAL_OP; dmo_add(o, "operator\"\" "); dm_print(p, o, nd.a);
      case .SPECIAL_NAME; dmo_add(o, nd.s1); dm_print(p, o, nd.a);
      case .CTOR_VTABLE; dmo_add(o, "construction vtable for "); dm_print(p, o, nd.a); dmo_add(o, "-in-"); dm_print(p, o, nd.b);
      case .NESTED; dm_print(p, o, nd.a); dmo_add(o, "::"); dm_print(p, o, nd.b);
      case .MEMBER_LIKE_FRIEND; dm_print(p, o, nd.a); dmo_add(o, "::friend "); dm_print(p, o, nd.b);
      case .MODULE_NAME;
        if nd.a != DM_NONE dm_print(p, o, nd.a);
        if nd.a != DM_NONE || nd.flag dmo_addc(o, ifx nd.flag then cast(u8) #char ":" else cast(u8) #char ".");
        dm_print(p, o, nd.b);
      case .MODULE_ENTITY; dm_print(p, o, nd.b); dmo_addc(o, #char "@"); dm_print(p, o, nd.a);
      case .LOCAL; dm_print(p, o, nd.a); dmo_add(o, "::"); dm_print(p, o, nd.b);
      case .QUALIFIED; dm_print(p, o, nd.a); dmo_add(o, "::"); dm_print(p, o, nd.b);
      case .VECTOR; dm_print(p, o, nd.a); dmo_add(o, " vector["); if nd.b != DM_NONE dm_print(p, o, nd.b); dmo_add(o, "]");
      case .PIXEL_VECTOR; dmo_add(o, "pixel vector["); dm_print(p, o, nd.a); dmo_add(o, "]");
      case .BINARY_FP; dmo_add(o, "_Float"); dm_print(p, o, nd.a);
      case .SYNTH_TPARAM;
        if nd.num == 0 dmo_add(o, "$T"); else if nd.num == 1 dmo_add(o, "$N"); else dmo_add(o, "$TT");
        if nd.b > 0 dmo_add(o, tprint("%", nd.b - 1));
      case .TPARAM_QUAL_ARG; dm_print(p, o, nd.b);
      case .TYPE_TPARAM_DECL; dmo_add(o, "typename ");
      case .CONSTRAINED_TPARAM_DECL; dm_print(p, o, nd.a); dmo_add(o, " ");
      case .NONTYPE_TPARAM_DECL; dm_print_left(p, o, nd.b); if !dm_has_rhs(p, o, nd.b) dmo_add(o, " ");
      case .TEMPLATE_TPARAM_DECL;
        saved := o.inside_template; o.inside_template = true;
        dmo_add(o, "template<"); dm_print_with_comma(p, o, nd.list1); dmo_add(o, "> typename ");
        o.inside_template = saved;
      case .TPARAM_PACK_DECL; dm_print_left(p, o, nd.a); dmo_add(o, "...");
      case .PARAM_PACK;
        dm_init_pack_expansion(o, nd.list1.count);
        idx := o.pack_index;
        if idx < nd.list1.count dm_print_left(p, o, nd.list1[idx]);
      case .TEMPLATE_ARG_PACK; dm_print_with_comma(p, o, nd.list1);
      case .PACK_EXPANSION; dm_print_pack_expansion(p, o, nd.a);
      case .TEMPLATE_ARGS;
        saved := o.inside_template; o.inside_template = true;
        dmo_add(o, "<"); dm_print_with_comma(p, o, nd.list1); dmo_add(o, ">");
        o.inside_template = saved;
      case .FWD_TEMPLATE_REF;
        if nd.printing return;
        p.nodes[n].printing = true;
        dm_print_left(p, o, nd.a);
        p.nodes[n].printing = false;
      case .NAME_WITH_TARGS; dm_print(p, o, nd.a); dm_print(p, o, nd.b);
      case .GLOBAL_QUALIFIED; dmo_add(o, "::"); dm_print(p, o, nd.a);
      case .EXPANDED_SPECIAL_SUB;
        dmo_add(o, "std::"); dmo_add(o, dm_base_name(p, n));
        if nd.num >= DM_SS_STRING {
            dmo_add(o, "<char, std::char_traits<char>");
            if nd.num == DM_SS_STRING dmo_add(o, ", std::allocator<char>");
            dmo_add(o, ">");
        }
      case .SPECIAL_SUB; dmo_add(o, "std::"); dmo_add(o, dm_base_name(p, n));
      case .CTOR_DTOR; if nd.flag dmo_add(o, "~"); dmo_add(o, dm_base_name(p, nd.a));
      case .DTOR_NAME; dmo_add(o, "~"); dm_print_left(p, o, nd.a);
      case .UNNAMED_TYPE; dmo_add(o, "'unnamed"); dmo_add(o, nd.s1); dmo_add(o, "'");
      case .CLOSURE_TYPE; dmo_add(o, "'lambda"); dmo_add(o, nd.s1); dmo_add(o, "'"); dm_closure_declarator(p, o, n);
      case .STRUCTURED_BINDING; dmo_open(o, #char "["); dm_print_with_comma(p, o, nd.list1); dmo_close(o, #char "]");
      case .BOOL_EXPR; dmo_add(o, ifx nd.flag then "true" else "false");
      case .STRING_LITERAL; dmo_add(o, "\"<"); dm_print(p, o, nd.a); dmo_add(o, ">\"");
      case .LAMBDA_EXPR;
        dmo_add(o, "[]");
        if p.nodes[nd.a].kind == .CLOSURE_TYPE dm_closure_declarator(p, o, nd.a);
        dmo_add(o, "{...}");
      case .ENUM_LITERAL;
        dmo_open(o); dm_print(p, o, nd.a); dmo_close(o);
        if nd.s1[0] == #char "n" { dmo_addc(o, #char "-"); dmo_add(o, slice(nd.s1, 1, nd.s1.count - 1)); }
        else dmo_add(o, nd.s1);
      case .FLOAT_LITERAL; dm_print_float_literal(o, nd.s1, nd.num);
      case .INTEGER_LITERAL;
        if nd.s1.count > 3 { dmo_open(o); dmo_add(o, nd.s1); dmo_close(o); }
        if nd.s2[0] == #char "n" { dmo_addc(o, #char "-"); dmo_add(o, slice(nd.s2, 1, nd.s2.count - 1)); }
        else dmo_add(o, nd.s2);
        if nd.s1.count <= 3 dmo_add(o, nd.s1);
      case .BINARY_EXPR;
        paren_all := !(o.paren_depth > 0) && (nd.s1 == ">" || nd.s1 == ">>");
        if paren_all dmo_open(o);
        is_assign := nd.prec == DMP_ASSIGN;
        dm_print_as_operand(p, o, nd.a, ifx is_assign then DMP_ORIF else nd.prec, !is_assign);
        if nd.s1 != "," dmo_add(o, " ");
        dmo_add(o, nd.s1);
        dmo_add(o, " ");
        dm_print_as_operand(p, o, nd.b, nd.prec, is_assign);
        if paren_all dmo_close(o);
      case .ARRAY_SUBSCRIPT;
        dm_print_as_operand(p, o, nd.a, nd.prec);
        dmo_open(o, #char "["); dm_print_as_operand(p, o, nd.b); dmo_close(o, #char "]");
      case .POSTFIX_EXPR; dm_print_as_operand(p, o, nd.a, nd.prec, true); dmo_add(o, nd.s1);
      case .CONDITIONAL;
        dm_print_as_operand(p, o, nd.a, nd.prec);
        dmo_add(o, " ? ");
        dm_print_as_operand(p, o, nd.b);
        dmo_add(o, " : ");
        dm_print_as_operand(p, o, nd.c, DMP_ASSIGN, true);
      case .MEMBER_EXPR;
        dm_print_as_operand(p, o, nd.a, nd.prec, true);
        dmo_add(o, nd.s1);
        dm_print_as_operand(p, o, nd.b, nd.prec, false);
      case .SUBOBJECT;
        dm_print(p, o, nd.b);
        dmo_add(o, ".<");
        dm_print(p, o, nd.a);
        dmo_add(o, " at offset ");
        if nd.s1.count == 0 dmo_add(o, "0");
        else if nd.s1[0] == #char "n" { dmo_add(o, "-"); dmo_add(o, slice(nd.s1, 1, nd.s1.count - 1)); }
        else dmo_add(o, nd.s1);
        dmo_add(o, ">");
      case .ENCLOSING; dmo_add(o, nd.s1); dmo_open(o); dm_print(p, o, nd.a); dmo_close(o);
      case .CAST_EXPR;
        dmo_add(o, nd.s1);
        saved := o.inside_template; o.inside_template = true;
        dmo_add(o, "<"); dm_print_left(p, o, nd.a); dmo_add(o, ">");
        o.inside_template = saved;
        dmo_open(o); dm_print_as_operand(p, o, nd.b); dmo_close(o);
      case .SIZEOF_PACK; dmo_add(o, "sizeof..."); dmo_open(o); dm_print_pack_expansion(p, o, nd.a); dmo_close(o);
      case .CALL_EXPR;
        if nd.flag dmo_open(o);
        dm_print(p, o, nd.a);
        if nd.flag dmo_close(o);
        dmo_open(o); dm_print_with_comma(p, o, nd.list1); dmo_close(o);
      case .NEW_EXPR;
        if nd.flag dmo_add(o, "::");
        dmo_add(o, "new");
        if nd.flag2 dmo_add(o, "[]");
        if nd.list1.count { dmo_open(o); dm_print_with_comma(p, o, nd.list1); dmo_close(o); }
        dmo_add(o, " ");
        dm_print(p, o, nd.a);
        if nd.list2.count { dmo_open(o); dm_print_with_comma(p, o, nd.list2); dmo_close(o); }
      case .DELETE_EXPR;
        if nd.flag dmo_add(o, "::");
        dmo_add(o, "delete");
        if nd.flag2 dmo_add(o, "[]");
        dmo_addc(o, #char " ");
        dm_print(p, o, nd.a);
      case .PREFIX_EXPR; dmo_add(o, nd.s1); dm_print_as_operand(p, o, nd.a, nd.prec);
      case .FUNCTION_PARAM; dmo_add(o, "fp"); dmo_add(o, nd.s1);
      case .CONVERSION_EXPR;
        dmo_open(o); dm_print(p, o, nd.a); dmo_close(o);
        dmo_open(o); dm_print_with_comma(p, o, nd.list1); dmo_close(o);
      case .PTRMEM_CONV;
        dmo_open(o); dm_print(p, o, nd.a); dmo_close(o);
        dmo_open(o); dm_print(p, o, nd.b); dmo_close(o);
      case .INIT_LIST;
        if nd.a != DM_NONE {
            if dm_print_init_list_as_type(p, o, nd.a, nd.list1) return;
            dm_print(p, o, nd.a);
        }
        dmo_addc(o, #char "{"); dm_print_with_comma(p, o, nd.list1); dmo_addc(o, #char "}");
      case .BRACED;
        if nd.flag { dmo_addc(o, #char "["); dm_print(p, o, nd.a); dmo_addc(o, #char "]"); }
        else { dmo_addc(o, #char "."); dm_print(p, o, nd.a); }
        k := p.nodes[nd.b].kind;
        if k != .BRACED && k != .BRACED_RANGE dmo_add(o, " = ");
        dm_print(p, o, nd.b);
      case .BRACED_RANGE;
        dmo_addc(o, #char "["); dm_print(p, o, nd.a); dmo_add(o, " ... "); dm_print(p, o, nd.b); dmo_addc(o, #char "]");
        k := p.nodes[nd.c].kind;
        if k != .BRACED && k != .BRACED_RANGE dmo_add(o, " = ");
        dm_print(p, o, nd.c);
      case .FOLD;
        print_pack :: (p: *Dmp, o: *Dmo, pack: s32) { dmo_open(o); dm_print_pack_expansion(p, o, pack); dmo_close(o); }
        dmo_open(o);
        if !nd.flag || nd.b != DM_NONE {
            if nd.flag dm_print_as_operand(p, o, nd.b, DMP_CAST, true);
            else print_pack(p, o, nd.a);
            dmo_add(o, " "); dmo_add(o, nd.s1); dmo_add(o, " ");
        }
        dmo_add(o, "...");
        if nd.flag || nd.b != DM_NONE {
            dmo_add(o, " "); dmo_add(o, nd.s1); dmo_add(o, " ");
            if nd.flag print_pack(p, o, nd.a);
            else dm_print_as_operand(p, o, nd.b, DMP_CAST, true);
        }
        dmo_close(o);
      case .THROW; dmo_add(o, "throw "); dm_print(p, o, nd.a);
      case .NODE_ARRAY_NODE; dm_print_with_comma(p, o, nd.list1);
      case .PACK_INDEXING;
        dmo_open(o, #char "("); dm_print_pack_expansion(p, o, nd.a); dmo_close(o, #char ")");
        dmo_open(o, #char "["); dm_print_left(p, o, nd.b); dmo_close(o, #char "]");
      case .NOEXCEPT_SPEC; dmo_add(o, "noexcept"); dmo_open(o); dm_print_as_operand(p, o, nd.a); dmo_close(o);
      case .REQUIRES_EXPR;
        dmo_add(o, "requires");
        if nd.list1.count { dmo_addc(o, #char " "); dmo_open(o); dm_print_with_comma(p, o, nd.list1); dmo_close(o); }
        dmo_addc(o, #char " ");
        dmo_open(o, #char "{");
        for nd.list2 dm_print(p, o, it);
        dmo_addc(o, #char " ");
        dmo_close(o, #char "}");
      case .EXPR_REQ;
        dmo_add(o, " ");
        braces := nd.flag || nd.b != DM_NONE;
        if braces dmo_open(o, #char "{");
        dm_print(p, o, nd.a);
        if braces dmo_close(o, #char "}");
        if nd.flag dmo_add(o, " noexcept");
        if nd.b != DM_NONE { dmo_add(o, " -> "); dm_print(p, o, nd.b); }
        dmo_addc(o, #char ";");
      case .TYPE_REQ; dmo_add(o, " typename "); dm_print(p, o, nd.a); dmo_addc(o, #char ";");
      case .NESTED_REQ; dmo_add(o, " requires "); dm_print(p, o, nd.a); dmo_addc(o, #char ";");
      case; fatal("internal: demangle: printLeft of node kind %", nd.kind);
    }
}

dm_print_right :: (p: *Dmp, o: *Dmo, n: s32) {
    nd := p.nodes[n];
    if nd.kind == {
      case .QUAL; dm_print_right(p, o, nd.a);
      case .POINTER;
        pe := nd.a;
        if !dm_is_objc_object_proto(p, pe) {
            if dm_has_array(p, o, pe) || dm_has_function(p, o, pe) dmo_add(o, ")");
            dm_print_right(p, o, pe);
        }
      case .REFERENCE;
        if nd.printing return;
        p.nodes[n].printing = true;
        rv, c := dm_collapse(p, o, n);
        if c != DM_NONE {
            if dm_has_array(p, o, c) || dm_has_function(p, o, c) dmo_add(o, ")");
            dm_print_right(p, o, c);
        }
        p.nodes[n].printing = false;
      case .PTR_TO_MEMBER;
        if dm_has_array(p, o, nd.b) || dm_has_function(p, o, nd.b) dmo_add(o, ")");
        dm_print_right(p, o, nd.b);
      case .ARRAY;
        if dmo_back(o) != #char "]" dmo_add(o, " ");
        dmo_add(o, "[");
        if nd.b != DM_NONE dm_print(p, o, nd.b);
        dmo_add(o, "]");
        dm_print_right(p, o, nd.a);
      case .FUNCTION_TYPE;
        dmo_open(o); dm_print_with_comma(p, o, nd.list1); dmo_close(o);
        dm_print_right(p, o, nd.a);
        dm_print_quals(o, nd.quals);
        if nd.refq == DM_REF_LVALUE dmo_add(o, " &"); else if nd.refq == DM_REF_RVALUE dmo_add(o, " &&");
        if nd.b != DM_NONE { dmo_addc(o, #char " "); dm_print(p, o, nd.b); }
      case .FUNCTION_ENCODING;
        dmo_open(o); dm_print_with_comma(p, o, nd.list1); dmo_close(o);
        if nd.a != DM_NONE dm_print_right(p, o, nd.a);
        dm_print_quals(o, nd.quals);
        if nd.refq == DM_REF_LVALUE dmo_add(o, " &"); else if nd.refq == DM_REF_RVALUE dmo_add(o, " &&");
        if nd.c != DM_NONE dm_print(p, o, nd.c);
        if nd.d != DM_NONE { dmo_add(o, " requires "); dm_print(p, o, nd.d); }
      case .TYPE_TPARAM_DECL; dm_print(p, o, nd.a);
      case .CONSTRAINED_TPARAM_DECL; dm_print(p, o, nd.b);
      case .NONTYPE_TPARAM_DECL; dm_print(p, o, nd.a); dm_print_right(p, o, nd.b);
      case .TEMPLATE_TPARAM_DECL; dm_print(p, o, nd.a); if nd.c != DM_NONE { dmo_add(o, " requires "); dm_print(p, o, nd.c); }
      case .TPARAM_PACK_DECL; dm_print_right(p, o, nd.a);
      case .PARAM_PACK;
        dm_init_pack_expansion(o, nd.list1.count);
        idx := o.pack_index;
        if idx < nd.list1.count dm_print_right(p, o, nd.list1[idx]);
      case .FWD_TEMPLATE_REF;
        if nd.printing return;
        p.nodes[n].printing = true;
        dm_print_right(p, o, nd.a);
        p.nodes[n].printing = false;
    }
}

// ParameterPackExpansion::printLeft
dm_print_pack_expansion :: (p: *Dmp, o: *Dmo, child: s32) {
    save_idx := o.pack_index; save_max := o.pack_max;
    o.pack_index = 0xFFFF_FFFF; o.pack_max = 0xFFFF_FFFF;
    pos := o.buf.count;
    dm_print(p, o, child);
    if o.pack_max == 0xFFFF_FFFF { dmo_add(o, "..."); }
    else if o.pack_max == 0 { o.buf.count = pos; }
    else {
        e := o.pack_max;
        for i: 1..cast(s64) e - 1 { dmo_add(o, ", "); o.pack_index = cast(u32) i; dm_print(p, o, child); }
    }
    o.pack_index = save_idx; o.pack_max = save_max;
}

// Node::printInitListAsType: only ArrayType overrides it (an array of char prints as a string literal)
dm_print_init_list_as_type :: (p: *Dmp, o: *Dmo, ty: s32, elems: [] s32) -> bool {
    if p.nodes[ty].kind != .ARRAY return false;
    base := p.nodes[ty].a;
    if !(p.nodes[base].kind == .NAME && p.nodes[base].s1 == "char") return false;
    // NodeArray::printAsString
    start := o.buf.count;
    dmo_addc(o, #char "\"");
    last_was_numeric_escape := false;
    for elems {
        if p.nodes[it].kind != .INTEGER_LITERAL { o.buf.count = start; return false; }
        v := 0;
        for c: cast([] u8) p.nodes[it].s2 {
            if c < #char "0" || c > #char "9" || v > 25 { o.buf.count = start; return false; }
            v = v * 10 + cast(s64) (c - #char "0");
        }
        if v > 255 { o.buf.count = start; return false; }
        if last_was_numeric_escape {
            if (v >= #char "0" && v <= #char "9") || (v >= #char "a" && v <= #char "f") || (v >= #char "A" && v <= #char "F") dmo_add(o, "\"\"");
        }
        last_was_numeric_escape = false;
        if v == {
          case 7; dmo_add(o, "\\a");
          case 8; dmo_add(o, "\\b");
          case 12; dmo_add(o, "\\f");
          case 10; dmo_add(o, "\\n");
          case 13; dmo_add(o, "\\r");
          case 9; dmo_add(o, "\\t");
          case 11; dmo_add(o, "\\v");
          case 34; dmo_add(o, "\\\"");
          case 92; dmo_add(o, "\\\\");
          case;
            if v < 32 || v == 127 {
                HEX :: "0123456789ABCDEF";
                dmo_addc(o, #char "\\");
                if v > 7 dmo_addc(o, #char "x");
                if v >= 16 dmo_addc(o, HEX[v >> 4]);
                dmo_addc(o, HEX[v & 0xF]);
                last_was_numeric_escape = true;
            } else dmo_addc(o, cast(u8) v);
        }
    }
    dmo_addc(o, #char "\"");
    return true;
}

dm_is_objc_object_proto :: (p: *Dmp, n: s32) -> bool {
    if p.nodes[n].kind != .OBJC_PROTO return false;
    t := p.nodes[n].a;
    return p.nodes[t].kind == .NAME && p.nodes[t].s1 == "objc_object";
}

// ClosureTypeName::printDeclarator
dm_closure_declarator :: (p: *Dmp, o: *Dmo, n: s32) {
    nd := p.nodes[n];
    if nd.list1.count {
        saved := o.inside_template; o.inside_template = true;
        dmo_add(o, "<"); dm_print_with_comma(p, o, nd.list1); dmo_add(o, ">");
        o.inside_template = saved;
    }
    if nd.c != DM_NONE { dmo_add(o, " requires "); dm_print(p, o, nd.c); dmo_add(o, " "); }
    dmo_open(o); dm_print_with_comma(p, o, nd.list2); dmo_close(o);
    if nd.d != DM_NONE { dmo_add(o, " requires "); dm_print(p, o, nd.d); }
}

// ---------------------------------------------------------------- the parser

dm_look :: inline (p: *Dmp, k: s64 = 0) -> u8 { if p.p + k < p.s.count return p.s[p.p + k]; return 0; }
dm_num_left :: inline (p: *Dmp) -> s64 { return p.s.count - p.p; }
dm_consume_if :: (p: *Dmp, c: u8) -> bool { if p.p < p.s.count && p.s[p.p] == c { p.p += 1; return true; } return false; }
dm_consume_str :: (p: *Dmp, s: string) -> bool {
    if p.s.count - p.p >= s.count && slice(p.s, p.p, s.count) == s { p.p += s.count; return true; }
    return false;
}
dm_is_digit :: inline (c: u8) -> bool { return c >= #char "0" && c <= #char "9"; }
dm_unsupported :: (p: *Dmp, what: string) -> s32 { if !p.unsupported.count p.unsupported = what; return DM_NONE; }

dm_parse :: (p: *Dmp) -> s32 {
    alloc_token := dm_consume_str(p, "__alloc_token_");
    if alloc_token {
        saved := p.p;
        if dm_parse_number(p).count == 0 || !dm_consume_if(p, #char "_") p.p = saved;
    }
    if dm_consume_str(p, "_Z") || dm_consume_str(p, "__Z") {
        enc := dm_parse_encoding(p, true);
        if enc == DM_NONE return DM_NONE;
        if dm_look(p) == #char "." {
            enc = dm_node1(p, .DOT_SUFFIX, enc, slice(p.s, p.p, p.s.count - p.p));
            p.p = p.s.count;
        }
        if alloc_token enc = dm_node1(p, .DOT_SUFFIX, enc, ".alloc_token");
        if dm_num_left(p) != 0 return DM_NONE;
        return enc;
    }
    if dm_consume_str(p, "___Z") || dm_consume_str(p, "____Z") {
        enc := dm_parse_encoding(p, true);
        if enc == DM_NONE || !dm_consume_str(p, "_block_invoke") return DM_NONE;
        require_number := dm_consume_if(p, #char "_");
        if dm_parse_number(p).count == 0 && require_number return DM_NONE;
        if dm_look(p) == #char "." p.p = p.s.count;
        if dm_num_left(p) != 0 return DM_NONE;
        return dm_node1(p, .SPECIAL_NAME, enc, "invocation function for block in ");
    }
    ty := dm_parse_type(p);
    if dm_num_left(p) != 0 return DM_NONE;
    return ty;
}

// SaveTemplateParams
Dm_Saved_Tparams :: struct { tparams: [..] s32; outer: [..] s32; }
dm_save_tparams :: (p: *Dmp) -> Dm_Saved_Tparams {
    s: Dm_Saved_Tparams;
    s.tparams = p.tparams; s.outer = p.outer;
    empty1: [..] s32; empty1.allocator = temp; empty2: [..] s32; empty2.allocator = temp;
    p.tparams = empty1; p.outer = empty2;
    return s;
}
dm_restore_tparams :: (p: *Dmp, s: Dm_Saved_Tparams) { p.tparams = s.tparams; p.outer = s.outer; }

Dm_Name_State :: struct {
    ctor_dtor_conversion: bool;
    ends_with_template_args: bool;
    cv: u8;
    ref: u8;
    fwd_refs_begin: s64;
    has_explicit_object_parameter: bool;
}

dm_tparam_list :: (p: *Dmp, level: s64) -> *[..] s32 {
    id := p.tparams[level];
    if id == DM_OUTER return *p.outer;
    if id < 0 return null;
    return *p.lists[id];
}

dm_resolve_forward_template_refs :: (p: *Dmp, st: *Dm_Name_State) -> bool {
    for i: st.fwd_refs_begin..p.fwd_refs.count - 1 {
        idx := p.nodes[p.fwd_refs[i]].num;
        if p.tparams.count == 0 return true;
        l := dm_tparam_list(p, 0);
        if !l || idx >= l.count return true;
        p.nodes[p.fwd_refs[i]].a = l.*[idx];
    }
    p.fwd_refs.count = st.fwd_refs_begin;
    return false;
}

dm_parse_encoding :: (p: *Dmp, parse_params: bool) -> s32 {
    saved := dm_save_tparams(p);
    defer dm_restore_tparams(p, saved);
    if dm_look(p) == #char "G" || dm_look(p) == #char "T" return dm_parse_special_name(p);
    is_end :: (p: *Dmp) -> bool { c := dm_look(p); return dm_num_left(p) == 0 || c == #char "E" || c == #char "." || c == #char "_"; }
    st: Dm_Name_State; st.fwd_refs_begin = p.fwd_refs.count;
    name := dm_parse_name(p, *st);
    if name == DM_NONE return DM_NONE;
    if dm_resolve_forward_template_refs(p, *st) return DM_NONE;
    if is_end(p) return name;
    if !parse_params { p.p = p.s.count; return name; }
    attrs := DM_NONE;
    if dm_consume_str(p, "Ua9enable_ifI") {
        before := p.names.count;
        while !dm_consume_if(p, #char "E") {
            arg := dm_parse_template_arg(p);
            if arg == DM_NONE return DM_NONE;
            array_add(*p.names, arg);
        }
        attrs = dm_make(p, .ENABLE_IF);
        p.nodes[attrs].list1 = dm_pop_trailing(p, before);
        attrs = dm_finish(p, attrs);
        if attrs == DM_NONE return DM_NONE;
    }
    ret := DM_NONE;
    if !st.ctor_dtor_conversion && st.ends_with_template_args {
        ret = dm_parse_type(p);
        if ret == DM_NONE return DM_NONE;
    }
    params: [] s32;
    if !dm_consume_if(p, #char "v") {
        begin := p.names.count;
        while true {
            ty := dm_parse_type(p);
            if ty == DM_NONE return DM_NONE;
            if st.has_explicit_object_parameter && begin == p.names.count ty = dm_node1(p, .EXPLICIT_OBJ_PARAM, ty);
            array_add(*p.names, ty);
            if is_end(p) || dm_look(p) == #char "Q" break;
        }
        params = dm_pop_trailing(p, begin);
    }
    requires := DM_NONE;
    if dm_consume_if(p, #char "Q") {
        requires = dm_parse_constraint_expr(p);
        if requires == DM_NONE return DM_NONE;
    }
    n := dm_make(p, .FUNCTION_ENCODING);
    nd := *p.nodes[n];
    nd.a = ret; nd.b = name; nd.list1 = params; nd.c = attrs; nd.d = requires; nd.quals = st.cv; nd.refq = st.ref;
    nd.rhs = DM_YES; nd.fun = DM_YES;
    return dm_finish(p, n);
}

dm_parse_call_offset :: (p: *Dmp) -> bool {
    if dm_consume_if(p, #char "h") return dm_parse_number(p, true).count == 0 || !dm_consume_if(p, #char "_");
    if dm_consume_if(p, #char "v") return dm_parse_number(p, true).count == 0 || !dm_consume_if(p, #char "_") || dm_parse_number(p, true).count == 0 || !dm_consume_if(p, #char "_");
    return true;
}

dm_parse_special_name :: (p: *Dmp) -> s32 {
    special :: (p: *Dmp, s: string, child: s32) -> s32 { if child == DM_NONE return DM_NONE; return dm_node1(p, .SPECIAL_NAME, child, s); }
    if dm_look(p) == #char "T" {
        c := dm_look(p, 1);
        if c == {
            case #char "A"; p.p += 2; return special(p, "template parameter object for ", dm_parse_template_arg(p));
            case #char "V"; p.p += 2; return special(p, "vtable for ", dm_parse_type(p));
            case #char "T"; p.p += 2; return special(p, "VTT for ", dm_parse_type(p));
            case #char "I"; p.p += 2; return special(p, "typeinfo for ", dm_parse_type(p));
            case #char "S"; p.p += 2; return special(p, "typeinfo name for ", dm_parse_type(p));
            case #char "c";
                p.p += 2;
                if dm_parse_call_offset(p) || dm_parse_call_offset(p) return DM_NONE;
                return special(p, "covariant return thunk to ", dm_parse_encoding(p, true));
            case #char "C";
                p.p += 2;
                first := dm_parse_type(p);
                if first == DM_NONE return DM_NONE;
                if dm_parse_number(p, true).count == 0 || !dm_consume_if(p, #char "_") return DM_NONE;
                second := dm_parse_type(p);
                if second == DM_NONE return DM_NONE;
                return dm_node2(p, .CTOR_VTABLE, second, first);
            case #char "W"; p.p += 2; return special(p, "thread-local wrapper routine for ", dm_parse_name(p, null));
            case #char "H"; p.p += 2; return special(p, "thread-local initialization routine for ", dm_parse_name(p, null));
            case;
                p.p += 1;
                is_virt := dm_look(p) == #char "v";
                if dm_parse_call_offset(p) return DM_NONE;
                base := dm_parse_encoding(p, true);
                if base == DM_NONE return DM_NONE;
                return special(p, ifx is_virt then "virtual thunk to " else "non-virtual thunk to ", base);
        }
    }
    if dm_look(p) == #char "G" {
        c := dm_look(p, 1);
        if c == #char "V" { p.p += 2; return special(p, "guard variable for ", dm_parse_name(p, null)); }
        if c == #char "R" {
            p.p += 2;
            name := dm_parse_name(p, null);
            if name == DM_NONE return DM_NONE;
            count: s64;
            parsed_seq := !dm_parse_seq_id(p, *count);
            if !dm_consume_if(p, #char "_") && parsed_seq return DM_NONE;
            return dm_node1(p, .SPECIAL_NAME, name, "reference temporary for ");
        }
        if c == #char "I" {
            p.p += 2;
            module := DM_NONE;
            if dm_parse_module_name_opt(p, *module) return DM_NONE;
            if module == DM_NONE return DM_NONE;
            return dm_node1(p, .SPECIAL_NAME, module, "initializer for module ");
        }
    }
    return DM_NONE;
}

dm_parse_name :: (p: *Dmp, st: *Dm_Name_State) -> s32 {
    if dm_look(p) == #char "N" return dm_parse_nested_name(p, st);
    if dm_look(p) == #char "Z" return dm_parse_local_name(p, st);
    is_subst := false;
    result := dm_parse_unscoped_name(p, st, *is_subst);
    if result == DM_NONE return DM_NONE;
    if dm_look(p) == #char "I" {
        if !is_subst array_add(*p.subs, result);
        ta := dm_parse_template_args(p, st != null);
        if ta == DM_NONE return DM_NONE;
        if st st.ends_with_template_args = true;
        result = dm_node2(p, .NAME_WITH_TARGS, result, ta);
    } else if is_subst return DM_NONE;
    return result;
}

// parse_discriminator
dm_parse_discriminator :: (p: *Dmp) {
    if p.p >= p.s.count return;
    if p.s[p.p] == #char "_" {
        t1 := p.p + 1;
        if t1 < p.s.count {
            if dm_is_digit(p.s[t1]) p.p = t1 + 1;
            else if p.s[t1] == #char "_" {
                t1 += 1;
                while t1 < p.s.count && dm_is_digit(p.s[t1]) t1 += 1;
                if t1 < p.s.count && p.s[t1] == #char "_" p.p = t1 + 1;
            }
        }
    } else if dm_is_digit(p.s[p.p]) {
        t1 := p.p + 1;
        while t1 < p.s.count && dm_is_digit(p.s[t1]) t1 += 1;
        if t1 == p.s.count p.p = p.s.count;
    }
}

dm_parse_local_name :: (p: *Dmp, st: *Dm_Name_State) -> s32 {
    if !dm_consume_if(p, #char "Z") return DM_NONE;
    enc := dm_parse_encoding(p, true);
    if enc == DM_NONE || !dm_consume_if(p, #char "E") return DM_NONE;
    if dm_consume_if(p, #char "s") {
        dm_parse_discriminator(p);
        lit := dm_name_node(p, "string literal");
        if lit == DM_NONE return DM_NONE;
        return dm_node2(p, .LOCAL, enc, lit);
    }
    saved := dm_save_tparams(p);
    defer dm_restore_tparams(p, saved);
    if dm_consume_if(p, #char "d") {
        dm_parse_number(p, true);
        if !dm_consume_if(p, #char "_") return DM_NONE;
        n := dm_parse_name(p, st);
        if n == DM_NONE return DM_NONE;
        return dm_node2(p, .LOCAL, enc, n);
    }
    entity := dm_parse_name(p, st);
    if entity == DM_NONE return DM_NONE;
    dm_parse_discriminator(p);
    return dm_node2(p, .LOCAL, enc, entity);
}

dm_parse_unscoped_name :: (p: *Dmp, st: *Dm_Name_State, is_subst: *bool) -> s32 {
    std := DM_NONE;
    if dm_consume_str(p, "St") {
        std = dm_name_node(p, "std");
        if std == DM_NONE return DM_NONE;
    }
    res := DM_NONE;
    module := DM_NONE;
    if dm_look(p) == #char "S" {
        s := dm_parse_substitution(p);
        if s == DM_NONE return DM_NONE;
        if p.nodes[s].kind == .MODULE_NAME module = s;
        else if is_subst && std == DM_NONE { res = s; is_subst.* = true; }
        else return DM_NONE;
    }
    if res == DM_NONE || std != DM_NONE res = dm_parse_unqualified_name(p, st, std, module);
    return res;
}

dm_parse_unqualified_name :: (p: *Dmp, st: *Dm_Name_State, scope_in: s32, module_in: s32) -> s32 {
    scope := scope_in;
    module := module_in;
    if dm_parse_module_name_opt(p, *module) return DM_NONE;
    is_member_like_friend := scope != DM_NONE && dm_consume_if(p, #char "F");
    dm_consume_if(p, #char "L");
    result: s32;
    c := dm_look(p);
    if c >= #char "1" && c <= #char "9" {
        result = dm_parse_source_name(p);
    } else if c == #char "U" {
        result = dm_parse_unnamed_type_name(p, st);
    } else if dm_consume_str(p, "DC") {
        begin := p.names.count;
        while true {
            b := dm_parse_source_name(p);
            if b == DM_NONE return DM_NONE;
            array_add(*p.names, b);
            if dm_consume_if(p, #char "E") break;
        }
        result = dm_make(p, .STRUCTURED_BINDING);
        p.nodes[result].list1 = dm_pop_trailing(p, begin);
        result = dm_finish(p, result);
    } else if c == #char "C" || c == #char "D" {
        if scope == DM_NONE || module != DM_NONE return DM_NONE;
        result = dm_parse_ctor_dtor_name(p, *scope, st);
    } else {
        result = dm_parse_operator_name(p, st);
    }
    if result != DM_NONE && module != DM_NONE result = dm_node2(p, .MODULE_ENTITY, module, result);
    if result != DM_NONE result = dm_parse_abi_tags(p, result);
    if result != DM_NONE && is_member_like_friend result = dm_node2(p, .MEMBER_LIKE_FRIEND, scope, result);
    else if result != DM_NONE && scope != DM_NONE result = dm_node2(p, .NESTED, scope, result);
    return result;
}

dm_parse_module_name_opt :: (p: *Dmp, module: *s32) -> bool {
    while dm_consume_if(p, #char "W") {
        is_partition := dm_consume_if(p, #char "P");
        sub := dm_parse_source_name(p);
        if sub == DM_NONE return true;
        m := dm_raw2(p, .MODULE_NAME, module.*, sub);
        p.nodes[m].flag = is_partition;
        m = dm_finish(p, m);
        if m == DM_NONE return true;
        module.* = m;
        array_add(*p.subs, m);
    }
    return false;
}

dm_parse_unnamed_type_name :: (p: *Dmp, st: *Dm_Name_State) -> s32 {
    if st p.tparams.count = 0;
    if dm_consume_str(p, "Ut") {
        count := dm_parse_number(p);
        if !dm_consume_if(p, #char "_") return DM_NONE;
        n := dm_make(p, .UNNAMED_TYPE); p.nodes[n].s1 = count;
        return dm_finish(p, n);
    }
    if dm_consume_str(p, "Ul") {
        saved_level := p.parsing_lambda_params_at_level;
        p.parsing_lambda_params_at_level = p.tparams.count;
        defer p.parsing_lambda_params_at_level = saved_level;
        // ScopedTemplateParamList
        old_count := p.tparams.count;
        lid := cast(s32) p.lists.count;
        nl: [..] s32; nl.allocator = temp;
        array_add(*p.lists, nl);
        array_add(*p.tparams, lid);
        defer if p.tparams.count > old_count p.tparams.count = old_count;
        begin := p.names.count;
        while dm_is_template_param_decl(p) {
            t := dm_parse_template_param_decl(p, lid);
            if t == DM_NONE return DM_NONE;
            array_add(*p.names, t);
        }
        temp_params := dm_pop_trailing(p, begin);
        if temp_params.count == 0 p.tparams.count -= 1;
        requires1 := DM_NONE;
        if dm_consume_if(p, #char "Q") {
            requires1 = dm_parse_constraint_expr(p);
            if requires1 == DM_NONE return DM_NONE;
        }
        if !dm_consume_if(p, #char "v") {
            while true {
                ty := dm_parse_type(p);
                if ty == DM_NONE return DM_NONE;
                array_add(*p.names, ty);
                if dm_look(p) == #char "E" || dm_look(p) == #char "Q" break;
            }
        }
        params := dm_pop_trailing(p, begin);
        requires2 := DM_NONE;
        if dm_consume_if(p, #char "Q") {
            requires2 = dm_parse_constraint_expr(p);
            if requires2 == DM_NONE return DM_NONE;
        }
        if !dm_consume_if(p, #char "E") return DM_NONE;
        count := dm_parse_number(p);
        if !dm_consume_if(p, #char "_") return DM_NONE;
        n := dm_make(p, .CLOSURE_TYPE);
        p.nodes[n].list1 = temp_params; p.nodes[n].list2 = params; p.nodes[n].s1 = count;
        p.nodes[n].c = requires1; p.nodes[n].d = requires2;
        return dm_finish(p, n);
    }
    if dm_consume_str(p, "Ub") {
        dm_parse_number(p);
        if !dm_consume_if(p, #char "_") return DM_NONE;
        return dm_name_node(p, "'block-literal'");
    }
    return DM_NONE;
}

dm_parse_source_name :: (p: *Dmp) -> s32 {
    len: s64;
    if dm_parse_positive_integer(p, *len) return DM_NONE;
    if dm_num_left(p) < len || len == 0 return DM_NONE;
    name := slice(p.s, p.p, len);
    p.p += len;
    if begins_with(name, "_GLOBAL__N") return dm_name_node(p, "(anonymous namespace)");
    return dm_name_node(p, name);
}

// OperatorInfo kinds
DM_OP_PREFIX :: 0; DM_OP_POSTFIX :: 1; DM_OP_BINARY :: 2; DM_OP_ARRAY :: 3; DM_OP_MEMBER :: 4; DM_OP_NEW :: 5;
DM_OP_DEL :: 6; DM_OP_CALL :: 7; DM_OP_CCAST :: 8; DM_OP_CONDITIONAL :: 9; DM_OP_NAME_ONLY :: 10; DM_OP_NAMED_CAST :: 11;
DM_OP_OF_ID :: 12;
Dm_Op :: struct { enc: string; kind: s32; flag: bool; name: string; prec: u8; }
DM_OPS :: Dm_Op.[
    .{"aN", DM_OP_BINARY, false, "operator&=", DMP_ASSIGN}, .{"aS", DM_OP_BINARY, false, "operator=", DMP_ASSIGN},
    .{"aa", DM_OP_BINARY, false, "operator&&", DMP_ANDIF}, .{"ad", DM_OP_PREFIX, false, "operator&", DMP_UNARY},
    .{"an", DM_OP_BINARY, false, "operator&", DMP_AND}, .{"at", DM_OP_OF_ID, true, "alignof ", DMP_UNARY},
    .{"aw", DM_OP_NAME_ONLY, false, "operator co_await", DMP_PRIMARY}, .{"az", DM_OP_OF_ID, false, "alignof ", DMP_UNARY},
    .{"cc", DM_OP_NAMED_CAST, false, "const_cast", DMP_POSTFIX}, .{"cl", DM_OP_CALL, false, "operator()", DMP_POSTFIX},
    .{"cm", DM_OP_BINARY, false, "operator,", DMP_COMMA}, .{"co", DM_OP_PREFIX, false, "operator~", DMP_UNARY},
    .{"cp", DM_OP_CALL, true, "operator()", DMP_POSTFIX}, .{"cv", DM_OP_CCAST, false, "operator", DMP_CAST},
    .{"dV", DM_OP_BINARY, false, "operator/=", DMP_ASSIGN}, .{"da", DM_OP_DEL, true, "operator delete[]", DMP_UNARY},
    .{"dc", DM_OP_NAMED_CAST, false, "dynamic_cast", DMP_POSTFIX}, .{"de", DM_OP_PREFIX, false, "operator*", DMP_UNARY},
    .{"dl", DM_OP_DEL, false, "operator delete", DMP_UNARY}, .{"ds", DM_OP_MEMBER, false, "operator.*", DMP_PTRMEM},
    .{"dt", DM_OP_MEMBER, false, "operator.", DMP_POSTFIX}, .{"dv", DM_OP_BINARY, false, "operator/", DMP_ASSIGN},
    .{"eO", DM_OP_BINARY, false, "operator^=", DMP_ASSIGN}, .{"eo", DM_OP_BINARY, false, "operator^", DMP_XOR},
    .{"eq", DM_OP_BINARY, false, "operator==", DMP_EQUALITY}, .{"ge", DM_OP_BINARY, false, "operator>=", DMP_RELATIONAL},
    .{"gt", DM_OP_BINARY, false, "operator>", DMP_RELATIONAL}, .{"ix", DM_OP_ARRAY, false, "operator[]", DMP_POSTFIX},
    .{"lS", DM_OP_BINARY, false, "operator<<=", DMP_ASSIGN}, .{"le", DM_OP_BINARY, false, "operator<=", DMP_RELATIONAL},
    .{"ls", DM_OP_BINARY, false, "operator<<", DMP_SHIFT}, .{"lt", DM_OP_BINARY, false, "operator<", DMP_RELATIONAL},
    .{"mI", DM_OP_BINARY, false, "operator-=", DMP_ASSIGN}, .{"mL", DM_OP_BINARY, false, "operator*=", DMP_ASSIGN},
    .{"mi", DM_OP_BINARY, false, "operator-", DMP_ADDITIVE}, .{"ml", DM_OP_BINARY, false, "operator*", DMP_MULTIPLICATIVE},
    .{"mm", DM_OP_POSTFIX, false, "operator--", DMP_POSTFIX}, .{"na", DM_OP_NEW, true, "operator new[]", DMP_UNARY},
    .{"ne", DM_OP_BINARY, false, "operator!=", DMP_EQUALITY}, .{"ng", DM_OP_PREFIX, false, "operator-", DMP_UNARY},
    .{"nt", DM_OP_PREFIX, false, "operator!", DMP_UNARY}, .{"nw", DM_OP_NEW, false, "operator new", DMP_UNARY},
    .{"oR", DM_OP_BINARY, false, "operator|=", DMP_ASSIGN}, .{"oo", DM_OP_BINARY, false, "operator||", DMP_ORIF},
    .{"or", DM_OP_BINARY, false, "operator|", DMP_IOR}, .{"pL", DM_OP_BINARY, false, "operator+=", DMP_ASSIGN},
    .{"pl", DM_OP_BINARY, false, "operator+", DMP_ADDITIVE}, .{"pm", DM_OP_MEMBER, true, "operator->*", DMP_PTRMEM},
    .{"pp", DM_OP_POSTFIX, false, "operator++", DMP_POSTFIX}, .{"ps", DM_OP_PREFIX, false, "operator+", DMP_UNARY},
    .{"pt", DM_OP_MEMBER, true, "operator->", DMP_POSTFIX}, .{"qu", DM_OP_CONDITIONAL, false, "operator?", DMP_CONDITIONAL},
    .{"rM", DM_OP_BINARY, false, "operator%=", DMP_ASSIGN}, .{"rS", DM_OP_BINARY, false, "operator>>=", DMP_ASSIGN},
    .{"rc", DM_OP_NAMED_CAST, false, "reinterpret_cast", DMP_POSTFIX}, .{"rm", DM_OP_BINARY, false, "operator%", DMP_MULTIPLICATIVE},
    .{"rs", DM_OP_BINARY, false, "operator>>", DMP_SHIFT}, .{"sc", DM_OP_NAMED_CAST, false, "static_cast", DMP_POSTFIX},
    .{"ss", DM_OP_BINARY, false, "operator<=>", DMP_SPACESHIP}, .{"st", DM_OP_OF_ID, true, "sizeof ", DMP_UNARY},
    .{"sz", DM_OP_OF_ID, false, "sizeof ", DMP_UNARY}, .{"te", DM_OP_OF_ID, false, "typeid ", DMP_POSTFIX},
    .{"ti", DM_OP_OF_ID, true, "typeid ", DMP_POSTFIX},
];
// parseOperatorEncoding (the table is sorted, so an exact match is what the binary search finds)
dm_parse_operator_encoding :: (p: *Dmp) -> *Dm_Op {
    if dm_num_left(p) < 2 return null;
    two := slice(p.s, p.p, 2);
    for * DM_OPS if it.enc == two { p.p += 2; return it; }
    return null;
}

dm_parse_operator_name :: (p: *Dmp, st: *Dm_Name_State) -> s32 {
    op := dm_parse_operator_encoding(p);
    if op {
        if op.kind == DM_OP_CCAST {
            save_t := p.try_to_parse_template_args; p.try_to_parse_template_args = false;
            save_f := p.permit_forward_template_refs; p.permit_forward_template_refs = save_f || st != null;
            ty := dm_parse_type(p);
            p.try_to_parse_template_args = save_t; p.permit_forward_template_refs = save_f;
            if ty == DM_NONE return DM_NONE;
            if st st.ctor_dtor_conversion = true;
            return dm_node1(p, .CONV_OP, ty);
        }
        if op.kind >= DM_OP_NAMED_CAST return DM_NONE;
        if op.kind == DM_OP_MEMBER && !op.flag return DM_NONE;
        return dm_name_node(p, op.name);
    }
    if dm_consume_str(p, "li") {
        sn := dm_parse_source_name(p);
        if sn == DM_NONE return DM_NONE;
        return dm_node1(p, .LITERAL_OP, sn);
    }
    if dm_consume_if(p, #char "v") {
        if dm_is_digit(dm_look(p)) {
            p.p += 1;
            sn := dm_parse_source_name(p);
            if sn == DM_NONE return DM_NONE;
            return dm_node1(p, .CONV_OP, sn);
        }
        return DM_NONE;
    }
    return DM_NONE;
}

dm_parse_ctor_dtor_name :: (p: *Dmp, so_far: *s32, st: *Dm_Name_State) -> s32 {
    if p.nodes[so_far.*].kind == .SPECIAL_SUB {
        e := dm_make(p, .EXPANDED_SPECIAL_SUB);
        p.nodes[e].num = p.nodes[so_far.*].num;
        e = dm_finish(p, e);
        if e == DM_NONE return DM_NONE;
        so_far.* = e;
    }
    if dm_consume_if(p, #char "C") {
        inherited := dm_consume_if(p, #char "I");
        c := dm_look(p);
        if c < #char "1" || c > #char "5" return DM_NONE;
        p.p += 1;
        if st st.ctor_dtor_conversion = true;
        if inherited && dm_parse_name(p, st) == DM_NONE return DM_NONE;
        n := dm_raw1(p, .CTOR_DTOR, so_far.*);
        p.nodes[n].num = c - #char "0";
        return dm_finish(p, n);
    }
    c1 := dm_look(p, 1);
    if dm_look(p) == #char "D" && (c1 == #char "0" || c1 == #char "1" || c1 == #char "2" || c1 == #char "4" || c1 == #char "5") {
        p.p += 2;
        if st st.ctor_dtor_conversion = true;
        n := dm_raw1(p, .CTOR_DTOR, so_far.*);
        p.nodes[n].flag = true;
        p.nodes[n].num = c1 - #char "0";
        return dm_finish(p, n);
    }
    return DM_NONE;
}

dm_parse_nested_name :: (p: *Dmp, st: *Dm_Name_State) -> s32 {
    if !dm_consume_if(p, #char "N") return DM_NONE;
    if !dm_consume_if(p, #char "H") {
        cv := dm_parse_cv_qualifiers(p);
        if st st.cv = cv;
        if dm_consume_if(p, #char "O") { if st st.ref = DM_REF_RVALUE; }
        else if dm_consume_if(p, #char "R") { if st st.ref = DM_REF_LVALUE; }
        else { if st st.ref = DM_REF_NONE; }
    } else if st st.has_explicit_object_parameter = true;
    so_far := DM_NONE;
    while !dm_consume_if(p, #char "E") {
        if st st.ends_with_template_args = false;
        c := dm_look(p);
        if c == #char "T" {
            if so_far != DM_NONE return DM_NONE;
            so_far = dm_parse_template_param(p);
        } else if c == #char "I" {
            if so_far == DM_NONE return DM_NONE;
            ta := dm_parse_template_args(p, st != null);
            if ta == DM_NONE return DM_NONE;
            if p.nodes[so_far].kind == .NAME_WITH_TARGS return DM_NONE;
            if st st.ends_with_template_args = true;
            so_far = dm_node2(p, .NAME_WITH_TARGS, so_far, ta);
        } else if c == #char "D" && (dm_look(p, 1) == #char "t" || dm_look(p, 1) == #char "T") {
            if so_far != DM_NONE return DM_NONE;
            so_far = dm_parse_decltype(p);
        } else {
            module := DM_NONE;
            if c == #char "S" {
                s := DM_NONE;
                if dm_look(p, 1) == #char "t" { p.p += 2; s = dm_name_node(p, "std"); }
                else s = dm_parse_substitution(p);
                if s == DM_NONE return DM_NONE;
                if p.nodes[s].kind == .MODULE_NAME module = s;
                else if so_far != DM_NONE return DM_NONE;
                else { so_far = s; continue; }
            }
            so_far = dm_parse_unqualified_name(p, st, so_far, module);
        }
        if so_far == DM_NONE return DM_NONE;
        array_add(*p.subs, so_far);
        dm_consume_if(p, #char "M");
    }
    if so_far == DM_NONE || p.subs.count == 0 return DM_NONE;
    p.subs.count -= 1;
    return so_far;
}

dm_parse_abi_tags :: (p: *Dmp, n_in: s32) -> s32 {
    n := n_in;
    while dm_consume_if(p, #char "B") {
        sn := dm_parse_bare_source_name(p);
        if sn.count == 0 return DM_NONE;
        n = dm_abi_tag(p, n, sn);
    }
    return n;
}

dm_parse_number :: (p: *Dmp, allow_negative := false) -> string {
    tmp := p.p;
    if allow_negative dm_consume_if(p, #char "n");
    if dm_num_left(p) == 0 || !dm_is_digit(p.s[p.p]) return "";
    while dm_num_left(p) != 0 && dm_is_digit(p.s[p.p]) p.p += 1;
    return slice(p.s, tmp, p.p - tmp);
}
dm_parse_positive_integer :: (p: *Dmp, out: *s64) -> bool {
    out.* = 0;
    if !dm_is_digit(dm_look(p)) return true;
    while dm_is_digit(dm_look(p)) {
        out.* = out.* * 10 + cast(s64) (p.s[p.p] - #char "0");
        if out.* > 0x3FFF_FFFF_FFFF out.* = 0x3FFF_FFFF_FFFF;   // size_t overflow: any such length fails below
        p.p += 1;
    }
    return false;
}
dm_parse_bare_source_name :: (p: *Dmp) -> string {
    n: s64;
    if dm_parse_positive_integer(p, *n) || dm_num_left(p) < n return "";
    r := slice(p.s, p.p, n);
    p.p += n;
    return r;
}

dm_parse_cv_qualifiers :: (p: *Dmp) -> u8 {
    q: u8 = 0;
    if dm_consume_if(p, #char "r") q |= DM_QRESTRICT;
    if dm_consume_if(p, #char "V") q |= DM_QVOLATILE;
    if dm_consume_if(p, #char "K") q |= DM_QCONST;
    return q;
}

dm_parse_function_type :: (p: *Dmp) -> s32 {
    cv := dm_parse_cv_qualifiers(p);
    exc := DM_NONE;
    if dm_consume_str(p, "Do") {
        exc = dm_name_node(p, "noexcept");
        if exc == DM_NONE return DM_NONE;
    }
    else if dm_consume_str(p, "DO") {
        e := dm_parse_expr(p);
        if e == DM_NONE || !dm_consume_if(p, #char "E") return DM_NONE;
        exc = dm_node1(p, .NOEXCEPT_SPEC, e);
        if exc == DM_NONE return DM_NONE;
    }
    else if dm_consume_str(p, "Dw") {
        begin := p.names.count;
        while !dm_consume_if(p, #char "E") {
            t := dm_parse_type(p);
            if t == DM_NONE return DM_NONE;
            array_add(*p.names, t);
        }
        exc = dm_make(p, .DYN_EXC_SPEC);
        p.nodes[exc].list1 = dm_pop_trailing(p, begin);
        exc = dm_finish(p, exc);
        if exc == DM_NONE return DM_NONE;
    }
    dm_consume_str(p, "Dx");
    if !dm_consume_if(p, #char "F") return DM_NONE;
    dm_consume_if(p, #char "Y");
    ret := dm_parse_type(p);
    if ret == DM_NONE return DM_NONE;
    ref := DM_REF_NONE;
    begin := p.names.count;
    while true {
        if dm_consume_if(p, #char "E") break;
        if dm_consume_if(p, #char "v") continue;
        if dm_consume_str(p, "RE") { ref = DM_REF_LVALUE; break; }
        if dm_consume_str(p, "OE") { ref = DM_REF_RVALUE; break; }
        t := dm_parse_type(p);
        if t == DM_NONE return DM_NONE;
        array_add(*p.names, t);
    }
    n := dm_make(p, .FUNCTION_TYPE);
    nd := *p.nodes[n];
    nd.a = ret; nd.list1 = dm_pop_trailing(p, begin); nd.quals = cv; nd.refq = ref; nd.b = exc;
    nd.rhs = DM_YES; nd.fun = DM_YES;
    return dm_finish(p, n);
}

dm_parse_vector_type :: (p: *Dmp) -> s32 {
    if !dm_consume_str(p, "Dv") return DM_NONE;
    c := dm_look(p);
    if c >= #char "1" && c <= #char "9" {
        dim := dm_name_node(p, dm_parse_number(p));
        if dim == DM_NONE return DM_NONE;
        if !dm_consume_if(p, #char "_") return DM_NONE;
        if dm_consume_if(p, #char "p") return dm_node1(p, .PIXEL_VECTOR, dim);
        elem := dm_parse_type(p);
        if elem == DM_NONE return DM_NONE;
        return dm_node2(p, .VECTOR, elem, dim);
    }
    if !dm_consume_if(p, #char "_") {
        dim_expr := dm_parse_expr(p);
        if dim_expr == DM_NONE return DM_NONE;
        if !dm_consume_if(p, #char "_") return DM_NONE;
        elem := dm_parse_type(p);
        if elem == DM_NONE return DM_NONE;
        return dm_node2(p, .VECTOR, elem, dim_expr);
    }
    elem := dm_parse_type(p);
    if elem == DM_NONE return DM_NONE;
    return dm_node2(p, .VECTOR, elem, DM_NONE);
}

dm_parse_array_type :: (p: *Dmp) -> s32 {
    if !dm_consume_if(p, #char "A") return DM_NONE;
    dim := DM_NONE;
    if dm_is_digit(dm_look(p)) {
        dim = dm_name_node(p, dm_parse_number(p));
        if dim == DM_NONE return DM_NONE;
        if !dm_consume_if(p, #char "_") return DM_NONE;
    } else if !dm_consume_if(p, #char "_") {
        dim = dm_parse_expr(p);
        if dim == DM_NONE return DM_NONE;
        if !dm_consume_if(p, #char "_") return DM_NONE;
    }
    ty := dm_parse_type(p);
    if ty == DM_NONE return DM_NONE;
    return dm_array_type(p, ty, dim);
}

dm_parse_pointer_to_member_type :: (p: *Dmp) -> s32 {
    if !dm_consume_if(p, #char "M") return DM_NONE;
    cls := dm_parse_type(p);
    if cls == DM_NONE return DM_NONE;
    mem := dm_parse_type(p);
    if mem == DM_NONE return DM_NONE;
    return dm_ptr_to_member(p, cls, mem);
}

dm_parse_class_enum_type :: (p: *Dmp) -> s32 {
    elab := "";
    if dm_consume_str(p, "Ts") elab = "struct";
    else if dm_consume_str(p, "Tu") elab = "union";
    else if dm_consume_str(p, "Te") elab = "enum";
    name := dm_parse_name(p, null);
    if name == DM_NONE return DM_NONE;
    if elab.count return dm_node1(p, .ELAB_SPEF, name, elab);
    return name;
}

dm_parse_qualified_type :: (p: *Dmp) -> s32 {
    if dm_consume_if(p, #char "U") {
        qual := dm_parse_bare_source_name(p);
        if qual.count == 0 return DM_NONE;
        if begins_with(qual, "objcproto") {
            sub := slice(qual, 9, qual.count - 9);
            save_s := p.s; save_p := p.p;
            p.s = sub; p.p = 0;
            proto := dm_parse_bare_source_name(p);
            p.s = save_s; p.p = save_p;
            if proto.count == 0 return DM_NONE;
            child := dm_parse_qualified_type(p);
            if child == DM_NONE return DM_NONE;
            return dm_node1(p, .OBJC_PROTO, child, proto);
        }
        ta := DM_NONE;
        if dm_look(p) == #char "I" {
            ta = dm_parse_template_args(p, false);
            if ta == DM_NONE return DM_NONE;
        }
        child := dm_parse_qualified_type(p);
        if child == DM_NONE return DM_NONE;
        n := dm_raw2(p, .VENDOR_EXT_QUAL, child, ta);
        p.nodes[n].s1 = qual;
        return dm_finish(p, n);
    }
    q := dm_parse_cv_qualifiers(p);
    ty := dm_parse_type(p);
    if ty == DM_NONE return DM_NONE;
    if q != 0 ty = dm_qual_type(p, ty, q);
    return ty;
}

DM_BUILTINS :: struct { c: u8; name: string; }.[
    .{#char "v", "void"}, .{#char "w", "wchar_t"}, .{#char "b", "bool"}, .{#char "c", "char"}, .{#char "a", "signed char"},
    .{#char "h", "unsigned char"}, .{#char "s", "short"}, .{#char "t", "unsigned short"}, .{#char "i", "int"},
    .{#char "j", "unsigned int"}, .{#char "l", "long"}, .{#char "m", "unsigned long"}, .{#char "x", "long long"},
    .{#char "y", "unsigned long long"}, .{#char "n", "__int128"}, .{#char "o", "unsigned __int128"}, .{#char "f", "float"},
    .{#char "d", "double"}, .{#char "e", "long double"}, .{#char "g", "__float128"}, .{#char "z", "..."},
];
DM_D_BUILTINS :: struct { c: u8; name: string; }.[
    .{#char "d", "decimal64"}, .{#char "e", "decimal128"}, .{#char "f", "decimal32"}, .{#char "h", "half"},
    .{#char "i", "char32_t"}, .{#char "s", "char16_t"}, .{#char "u", "char8_t"}, .{#char "a", "auto"},
    .{#char "c", "decltype(auto)"}, .{#char "n", "std::nullptr_t"},
];
DM_FIXED_POINT :: struct { c: u8; name: string; }.[
    .{#char "s", "short "}, .{#char "t", "unsigned short "}, .{#char "i", ""}, .{#char "j", "unsigned "},
    .{#char "l", "long "}, .{#char "m", "unsigned long "},
];

dm_parse_type :: (p: *Dmp) -> s32 {
    result := DM_NONE;
    c := dm_look(p);
    if c == #char "r" || c == #char "V" || c == #char "K" || c == #char "U" {
        if c != #char "U" {
            after := 0;
            if dm_look(p, after) == #char "r" after += 1;
            if dm_look(p, after) == #char "V" after += 1;
            if dm_look(p, after) == #char "K" after += 1;
            n1 := dm_look(p, after + 1);
            if dm_look(p, after) == #char "F" || (dm_look(p, after) == #char "D" && (n1 == #char "o" || n1 == #char "O" || n1 == #char "w" || n1 == #char "x")) {
                result = dm_parse_function_type(p);
                if result != DM_NONE array_add(*p.subs, result);
                return result;
            }
        }
        result = dm_parse_qualified_type(p);
    } else if c == #char "u" {
        p.p += 1;
        res := dm_parse_bare_source_name(p);
        if res.count == 0 return DM_NONE;
        if dm_consume_if(p, #char "I") {
            base := dm_parse_type(p);
            if base == DM_NONE return DM_NONE;
            if !dm_consume_if(p, #char "E") return DM_NONE;
            result = dm_node1(p, .TRANSFORMED, base, res);
        } else result = dm_name_node(p, res);
    } else if c == #char "D" {
        c1 := dm_look(p, 1);
        for DM_D_BUILTINS if it.c == c1 { p.p += 2; return dm_name_node(p, it.name); }
        if c1 == {
          case #char "F";
            p.p += 2;
            if dm_consume_str(p, "16b") return dm_name_node(p, "std::bfloat16_t");
            dim := dm_name_node(p, dm_parse_number(p));
            if dim == DM_NONE return DM_NONE;
            if !dm_consume_if(p, #char "_") return DM_NONE;
            return dm_node1(p, .BINARY_FP, dim);
          case #char "A"; #through;
          case #char "R";
            c2 := dm_look(p, 2);
            p.p += 3;
            for DM_FIXED_POINT if it.c == c2 return dm_name_node(p, tconcat(it.name, ifx c1 == #char "A" then "_Accum" else "_Fract"));
            return DM_NONE;
          case #char "S";
            p.p += 2;
            if dm_look(p) != #char "D" return DM_NONE;
            k := dm_look(p, 1);
            if k == #char "A" || k == #char "R" {
                c2 := dm_look(p, 2);
                p.p += 3;
                for DM_FIXED_POINT if it.c == c2 return dm_name_node(p, tconcat("_Sat ", it.name, ifx k == #char "A" then "_Accum" else "_Fract"));
                return DM_NONE;
            }
            return DM_NONE;
          case #char "B"; #through;
          case #char "U";
            signed := c1 == #char "B";
            p.p += 2;
            size := ifx dm_is_digit(dm_look(p)) then dm_name_node(p, dm_parse_number(p)) else dm_parse_expr(p);
            if size == DM_NONE return DM_NONE;
            if !dm_consume_if(p, #char "_") return DM_NONE;
            result = dm_raw1(p, .BITINT, size);
            p.nodes[result].flag = signed;
            result = dm_finish(p, result);
          case #char "k"; #through;
          case #char "K";
            kind := ifx c1 == #char "k" then " auto" else " decltype(auto)";
            p.p += 2;
            constraint := dm_parse_name(p, null);
            if constraint == DM_NONE return DM_NONE;
            return dm_node1(p, .POSTFIX_QUAL, constraint, kind);
          case #char "t"; #through;
          case #char "T"; result = dm_parse_decltype(p);
          case #char "v"; result = dm_parse_vector_type(p);
          case #char "p";
            p.p += 2;
            child := dm_parse_type(p);
            if child == DM_NONE return DM_NONE;
            result = dm_node1(p, .PACK_EXPANSION, child);
          case #char "y";
            p.p += 2;
            pattern := dm_parse_type(p);
            if pattern == DM_NONE return DM_NONE;
            index := dm_parse_expr(p);
            if index == DM_NONE return DM_NONE;
            result = dm_node2(p, .PACK_INDEXING, pattern, index);
          case #char "o"; #through;
          case #char "O"; #through;
          case #char "w"; #through;
          case #char "x"; result = dm_parse_function_type(p);
          // any other D...: LLVM's switch falls out with a null Result
        }
    } else if c == #char "F" {
        result = dm_parse_function_type(p);
    } else if c == #char "A" {
        result = dm_parse_array_type(p);
    } else if c == #char "M" {
        result = dm_parse_pointer_to_member_type(p);
    } else if c == #char "T" {
        c1 := dm_look(p, 1);
        if c1 == #char "s" || c1 == #char "u" || c1 == #char "e" {
            result = dm_parse_class_enum_type(p);
        } else {
            result = dm_parse_template_param(p);
            if result == DM_NONE return DM_NONE;
            if p.try_to_parse_template_args && dm_look(p) == #char "I" {
                array_add(*p.subs, result);
                ta := dm_parse_template_args(p, false);
                if ta == DM_NONE return DM_NONE;
                result = dm_node2(p, .NAME_WITH_TARGS, result, ta);
            }
        }
    } else if c == #char "P" {
        p.p += 1;
        ptr := dm_parse_type(p);
        if ptr == DM_NONE return DM_NONE;
        result = dm_pointer(p, ptr);
    } else if c == #char "R" || c == #char "O" {
        p.p += 1;
        r := dm_parse_type(p);
        if r == DM_NONE return DM_NONE;
        result = dm_reference(p, r, c == #char "O");
    } else if c == #char "C" || c == #char "G" {
        p.p += 1;
        t := dm_parse_type(p);
        if t == DM_NONE return DM_NONE;
        result = dm_node1(p, .POSTFIX_QUAL, t, ifx c == #char "C" then " complex" else " imaginary");
    } else if c == #char "S" && dm_look(p, 1) != #char "t" {
        is_subst := false;
        result = dm_parse_unscoped_name(p, null, *is_subst);
        if result == DM_NONE return DM_NONE;
        if dm_look(p) == #char "I" && (!is_subst || p.try_to_parse_template_args) {
            if !is_subst array_add(*p.subs, result);
            ta := dm_parse_template_args(p, false);
            if ta == DM_NONE return DM_NONE;
            result = dm_node2(p, .NAME_WITH_TARGS, result, ta);
        } else if is_subst return result;
    } else {
        for DM_BUILTINS if it.c == c { p.p += 1; return dm_name_node(p, it.name); }
        result = dm_parse_class_enum_type(p);
    }
    if result != DM_NONE array_add(*p.subs, result);
    return result;
}

// parseFloatingLiteral<float | double | long double> (FloatData::mangled_size 8, 16, 20 on x86-64)
dm_parse_floating_literal :: (p: *Dmp, which: s64) -> s32 {
    n := ifx which == 0 then 8 else ifx which == 1 then 16 else 20;
    if p.s.count - p.p <= n return DM_NONE;
    data := slice(p.s, p.p, n);
    for i: 0..n - 1 {
        c := data[i];
        if !(c >= #char "0" && c <= #char "9") && !(c >= #char "a" && c <= #char "f") return DM_NONE;
    }
    p.p += n;
    if !dm_consume_if(p, #char "E") return DM_NONE;
    r := dm_make(p, .FLOAT_LITERAL); p.nodes[r].s1 = data; p.nodes[r].num = which;
    return dm_finish(p, r);
}

// FloatLiteralImpl::printLeft: snprintf(FloatData::spec = "%af" | "%a" | "%LaL") of the value, as glibc's
// printf_fphex prints it (the float is promoted to double; the x87 long double prints its explicit integer bit as part
// of a full leading nibble, so 1.0L is 0x8p-3).
dm_print_float_literal :: (o: *Dmo, data: string, which: s64) {
    hexv :: (c: u8) -> u64 { if c >= #char "0" && c <= #char "9" return cast(u64) (c - #char "0"); return cast(u64) (c - #char "a" + 10); }
    HEX :: "0123456789abcdef";
    // the fraction digits (most significant first) without trailing zeros, behind a '.'
    frac :: (o: *Dmo, f: u64, ndigits: s64) {
        digits: [16] u8;
        cnt := ndigits;
        for i: 0..ndigits - 1 digits[i] = HEX[(f >> cast(u64) (4 * (ndigits - 1 - i))) & 15];
        while cnt > 0 && digits[cnt - 1] == #char "0" cnt -= 1;
        if cnt { dmo_addc(o, #char "."); for i: 0..cnt - 1 dmo_addc(o, digits[i]); }
    }
    exp_out :: (o: *Dmo, neg: bool, e: s64) {
        dmo_addc(o, #char "p"); dmo_addc(o, cast(u8) ifx neg then #char "-" else #char "+"); dmo_add(o, tprint("%", e));
    }
    if which == 2 {
        se: u64 = 0;
        for i: 0..3 se = (se << 4) | hexv(data[i]);
        m: u64 = 0;
        for i: 4..19 m = (m << 4) | hexv(data[i]);
        neg := (se & 0x8000) != 0;
        e := cast(s64) (se & 0x7fff);
        // isnan / isinf of an x87 value: invalid encodings (pseudo-NaN / -infinity, unnormals) compare unordered
        if (e == 0x7fff && m != 0x8000_0000_0000_0000) || (e != 0 && (m >> 63) == 0) {
            dmo_add(o, ifx neg then "-nan" else "nan");
        } else if e == 0x7fff {
            dmo_add(o, ifx neg then "-inf" else "inf");
        } else {
            if neg dmo_addc(o, #char "-");
            dmo_add(o, "0x"); dmo_addc(o, HEX[m >> 60]);
            frac(o, m & 0x0fff_ffff_ffff_ffff, 15);
            if e == 0 {
                if m == 0 exp_out(o, false, 0);
                else exp_out(o, true, 16385);
            } else if e >= 16383 + 3 exp_out(o, false, e - (16383 + 3));
            else exp_out(o, true, (16383 + 3) - e);
        }
        dmo_addc(o, #char "L");
        return;
    }
    bits: u64 = 0;
    if which == 0 {
        f: u32 = 0;
        for i: 0..7 f = (f << 4) | cast(u32) hexv(data[i]);
        fv := (cast(*float32) *f).*;
        dv := cast(float64) fv;
        bits = (cast(*u64) *dv).*;
    } else {
        for i: 0..15 bits = (bits << 4) | hexv(data[i]);
    }
    neg := (bits >> 63) != 0;
    e := cast(s64) ((bits >> 52) & 0x7ff);
    m := bits & 0x000f_ffff_ffff_ffff;
    if e == 0x7ff {
        if m dmo_add(o, ifx neg then "-nan" else "nan");
        else dmo_add(o, ifx neg then "-inf" else "inf");
    } else {
        if neg dmo_addc(o, #char "-");
        dmo_add(o, ifx e == 0 then "0x0" else "0x1");
        frac(o, m, 13);
        if e == 0 && m == 0 exp_out(o, false, 0);
        else if e == 0 exp_out(o, true, 1022);
        else if e >= 1023 exp_out(o, false, e - 1023);
        else exp_out(o, true, 1023 - e);
    }
    if which == 0 dmo_addc(o, #char "f");
}

dm_parse_integer_literal :: (p: *Dmp, lit: string) -> s32 {
    tmp := dm_parse_number(p, true);
    if tmp.count && dm_consume_if(p, #char "E") {
        n := dm_make(p, .INTEGER_LITERAL); p.nodes[n].s1 = lit; p.nodes[n].s2 = tmp;
        return dm_finish(p, n);
    }
    return DM_NONE;
}

dm_parse_expr_primary :: (p: *Dmp) -> s32 {
    if !dm_consume_if(p, #char "L") return DM_NONE;
    c := dm_look(p);
    if c == {
      case #char "w"; p.p += 1; return dm_parse_integer_literal(p, "wchar_t");
      case #char "b";
        if dm_consume_str(p, "b0E") { n := dm_make(p, .BOOL_EXPR); return dm_finish(p, n); }
        if dm_consume_str(p, "b1E") { n := dm_make(p, .BOOL_EXPR); p.nodes[n].flag = true; return dm_finish(p, n); }
        return DM_NONE;
      case #char "c"; p.p += 1; return dm_parse_integer_literal(p, "char");
      case #char "a"; p.p += 1; return dm_parse_integer_literal(p, "signed char");
      case #char "h"; p.p += 1; return dm_parse_integer_literal(p, "unsigned char");
      case #char "s"; p.p += 1; return dm_parse_integer_literal(p, "short");
      case #char "t"; p.p += 1; return dm_parse_integer_literal(p, "unsigned short");
      case #char "i"; p.p += 1; return dm_parse_integer_literal(p, "");
      case #char "j"; p.p += 1; return dm_parse_integer_literal(p, "u");
      case #char "l"; p.p += 1; return dm_parse_integer_literal(p, "l");
      case #char "m"; p.p += 1; return dm_parse_integer_literal(p, "ul");
      case #char "x"; p.p += 1; return dm_parse_integer_literal(p, "ll");
      case #char "y"; p.p += 1; return dm_parse_integer_literal(p, "ull");
      case #char "n"; p.p += 1; return dm_parse_integer_literal(p, "__int128");
      case #char "o"; p.p += 1; return dm_parse_integer_literal(p, "unsigned __int128");
      case #char "f"; p.p += 1; return dm_parse_floating_literal(p, 0);
      case #char "d"; p.p += 1; return dm_parse_floating_literal(p, 1);
      case #char "e"; p.p += 1; return dm_parse_floating_literal(p, 2);   // x86-64: long double is x87 80-bit
      case #char "_";
        if dm_consume_str(p, "_Z") {
            r := dm_parse_encoding(p, true);
            if r != DM_NONE && dm_consume_if(p, #char "E") return r;
        }
        return DM_NONE;
      case #char "A";
        t := dm_parse_type(p);
        if t == DM_NONE return DM_NONE;
        if dm_consume_if(p, #char "E") return dm_node1(p, .STRING_LITERAL, t);
        return DM_NONE;
      case #char "D";
        if dm_consume_str(p, "Dn") { dm_consume_if(p, #char "0"); if dm_consume_if(p, #char "E") return dm_name_node(p, "nullptr"); }
        return DM_NONE;
      case #char "T"; return DM_NONE;
      case #char "U";
        if dm_look(p, 1) != #char "l" return DM_NONE;
        t := dm_parse_unnamed_type_name(p, null);
        if t == DM_NONE || !dm_consume_if(p, #char "E") return DM_NONE;
        return dm_node1(p, .LAMBDA_EXPR, t);
      case;
        t := dm_parse_type(p);
        if t == DM_NONE return DM_NONE;
        num := dm_parse_number(p, true);
        if num.count == 0 return DM_NONE;
        if !dm_consume_if(p, #char "E") return DM_NONE;
        return dm_node1(p, .ENUM_LITERAL, t, num);
    }
}

// parseSeqId: false when a <seq-id> was parsed
dm_parse_seq_id :: (p: *Dmp, out: *s64) -> bool {
    c := dm_look(p);
    if !dm_is_digit(c) && !(c >= #char "A" && c <= #char "Z") return true;
    id: s64 = 0;
    while true {
        c = dm_look(p);
        if dm_is_digit(c) id = id * 36 + cast(s64) (c - #char "0");
        else if c >= #char "A" && c <= #char "Z" id = id * 36 + cast(s64) (c - #char "A") + 10;
        else { out.* = id; return false; }
        if id > 0x3FFF_FFFF_FFFF id = 0x3FFF_FFFF_FFFF;
        p.p += 1;
    }
    return false;
}

dm_parse_substitution :: (p: *Dmp) -> s32 {
    if !dm_consume_if(p, #char "S") return DM_NONE;
    c := dm_look(p);
    if c >= #char "a" && c <= #char "z" {
        kind: s64;
        if c == {
            case #char "a"; kind = DM_SS_ALLOCATOR;
            case #char "b"; kind = DM_SS_BASIC_STRING;
            case #char "d"; kind = DM_SS_IOSTREAM;
            case #char "i"; kind = DM_SS_ISTREAM;
            case #char "o"; kind = DM_SS_OSTREAM;
            case #char "s"; kind = DM_SS_STRING;
            case; return DM_NONE;
        }
        p.p += 1;
        ss := dm_make(p, .SPECIAL_SUB);
        p.nodes[ss].num = kind;
        ss = dm_finish(p, ss);
        if ss == DM_NONE return DM_NONE;
        with_tags := dm_parse_abi_tags(p, ss);
        if with_tags != ss {
            if with_tags == DM_NONE return DM_NONE;
            array_add(*p.subs, with_tags);
            ss = with_tags;
        }
        return ss;
    }
    if dm_consume_if(p, #char "_") {
        if p.subs.count == 0 return DM_NONE;
        return p.subs[0];
    }
    index: s64;
    if dm_parse_seq_id(p, *index) return DM_NONE;
    index += 1;
    if !dm_consume_if(p, #char "_") || index >= p.subs.count return DM_NONE;
    return p.subs[index];
}

dm_parse_template_param :: (p: *Dmp) -> s32 {
    begin := p.p;
    if !dm_consume_if(p, #char "T") return DM_NONE;
    level: s64 = 0;
    if dm_consume_if(p, #char "L") {
        if dm_parse_positive_integer(p, *level) return DM_NONE;
        level += 1;
        if !dm_consume_if(p, #char "_") return DM_NONE;
    }
    index: s64 = 0;
    if !dm_consume_if(p, #char "_") {
        if dm_parse_positive_integer(p, *index) return DM_NONE;
        index += 1;
        if !dm_consume_if(p, #char "_") return DM_NONE;
    }
    if p.incomplete_tparam_tracking return dm_name_node(p, slice(p.s, begin, p.p - 1 - begin));
    if p.permit_forward_template_refs && level == 0 {
        n := dm_make(p, .FWD_TEMPLATE_REF);
        p.nodes[n].num = index;
        p.nodes[n].rhs = DM_UNKNOWN; p.nodes[n].arr = DM_UNKNOWN; p.nodes[n].fun = DM_UNKNOWN;
        n = dm_finish(p, n);
        array_add(*p.fwd_refs, n);
        return n;
    }
    l: *[..] s32 = null;
    if level < p.tparams.count l = dm_tparam_list(p, level);
    if level >= p.tparams.count || !l || index >= l.count {
        if p.parsing_lambda_params_at_level == level && level <= p.tparams.count {
            if level == p.tparams.count array_add(*p.tparams, -1);
            return dm_name_node(p, "auto");
        }
        return DM_NONE;
    }
    return l.*[index];
}

dm_is_template_param_decl :: (p: *Dmp) -> bool {
    if dm_look(p) != #char "T" return false;
    c := dm_look(p, 1);
    return c == #char "y" || c == #char "p" || c == #char "t" || c == #char "n" || c == #char "k";
}

// parseTemplateParamDecl (`list`: the TemplateParamList row to add invented names to, or -1)
dm_parse_template_param_decl :: (p: *Dmp, list: s32) -> s32 {
    invent :: (p: *Dmp, kind: s64, list: s32) -> s32 {
        index := p.num_synthetic[kind];
        p.num_synthetic[kind] += 1;
        n := dm_make(p, .SYNTH_TPARAM);
        p.nodes[n].num = kind; p.nodes[n].b = cast(s32) index;
        n = dm_finish(p, n);
        if n == DM_NONE return DM_NONE;
        if list >= 0 array_add(*p.lists[list], n);
        return n;
    }
    if dm_consume_str(p, "Ty") {
        name := invent(p, 0, list);
        n := dm_raw1(p, .TYPE_TPARAM_DECL, name); p.nodes[n].rhs = DM_YES;
        return dm_finish(p, n);
    }
    if dm_consume_str(p, "Tk") {
        saved := p.incomplete_tparam_tracking; p.incomplete_tparam_tracking = true;
        constraint := dm_parse_name(p, null);
        p.incomplete_tparam_tracking = saved;
        if constraint == DM_NONE return DM_NONE;
        name := invent(p, 0, list);
        n := dm_raw2(p, .CONSTRAINED_TPARAM_DECL, constraint, name); p.nodes[n].rhs = DM_YES;
        return dm_finish(p, n);
    }
    if dm_consume_str(p, "Tn") {
        name := invent(p, 1, list);
        ty := dm_parse_type(p);
        if ty == DM_NONE return DM_NONE;
        n := dm_raw2(p, .NONTYPE_TPARAM_DECL, name, ty); p.nodes[n].rhs = DM_YES;
        return dm_finish(p, n);
    }
    if dm_consume_str(p, "Tt") {
        name := invent(p, 2, list);
        begin := p.names.count;
        old_count := p.tparams.count;
        lid := cast(s32) p.lists.count;
        nl: [..] s32; nl.allocator = temp;
        array_add(*p.lists, nl);
        array_add(*p.tparams, lid);
        defer if p.tparams.count > old_count p.tparams.count = old_count;
        requires := DM_NONE;
        while !dm_consume_if(p, #char "E") {
            q := dm_parse_template_param_decl(p, lid);
            if q == DM_NONE return DM_NONE;
            array_add(*p.names, q);
            if dm_consume_if(p, #char "Q") {
                requires = dm_parse_constraint_expr(p);
                if requires == DM_NONE || !dm_consume_if(p, #char "E") return DM_NONE;
                break;
            }
        }
        n := dm_raw1(p, .TEMPLATE_TPARAM_DECL, name);
        p.nodes[n].c = requires;
        p.nodes[n].list1 = dm_pop_trailing(p, begin);
        p.nodes[n].rhs = DM_YES;
        return dm_finish(p, n);
    }
    if dm_consume_str(p, "Tp") {
        q := dm_parse_template_param_decl(p, list);
        if q == DM_NONE return DM_NONE;
        n := dm_raw1(p, .TPARAM_PACK_DECL, q); p.nodes[n].rhs = DM_YES;
        return dm_finish(p, n);
    }
    return DM_NONE;
}

dm_parse_template_arg :: (p: *Dmp) -> s32 {
    c := dm_look(p);
    if c == #char "X" {
        p.p += 1;
        arg := dm_parse_expr(p);
        if arg == DM_NONE || !dm_consume_if(p, #char "E") return DM_NONE;
        return arg;
    }
    if c == #char "J" {
        p.p += 1;
        begin := p.names.count;
        while !dm_consume_if(p, #char "E") {
            arg := dm_parse_template_arg(p);
            if arg == DM_NONE return DM_NONE;
            array_add(*p.names, arg);
        }
        n := dm_make(p, .TEMPLATE_ARG_PACK);
        p.nodes[n].list1 = dm_pop_trailing(p, begin);
        return dm_finish(p, n);
    }
    if c == #char "L" {
        if dm_look(p, 1) == #char "Z" {
            p.p += 2;
            arg := dm_parse_encoding(p, true);
            if arg == DM_NONE || !dm_consume_if(p, #char "E") return DM_NONE;
            return arg;
        }
        return dm_parse_expr_primary(p);
    }
    if c == #char "T" {
        if !dm_is_template_param_decl(p) return dm_parse_type(p);
        param := dm_parse_template_param_decl(p, -1);
        if param == DM_NONE return DM_NONE;
        arg := dm_parse_template_arg(p);
        if arg == DM_NONE return DM_NONE;
        return dm_node2(p, .TPARAM_QUAL_ARG, param, arg);
    }
    return dm_parse_type(p);
}

dm_parse_template_args :: (p: *Dmp, tag_templates: bool) -> s32 {
    if !dm_consume_if(p, #char "I") return DM_NONE;
    if tag_templates {
        p.tparams.count = 0;
        array_add(*p.tparams, DM_OUTER);
        p.outer.count = 0;
    }
    begin := p.names.count;
    while !dm_consume_if(p, #char "E") {
        arg := dm_parse_template_arg(p);
        if arg == DM_NONE return DM_NONE;
        array_add(*p.names, arg);
        if tag_templates {
            entry := arg;
            if p.nodes[arg].kind == .TPARAM_QUAL_ARG entry = p.nodes[entry].b;
            if p.nodes[arg].kind == .TEMPLATE_ARG_PACK {
                entry = dm_param_pack(p, p.nodes[entry].list1);
                if entry == DM_NONE return DM_NONE;
            }
            array_add(*p.outer, entry);
        }
        if dm_consume_if(p, #char "Q") {
            requires := dm_parse_constraint_expr(p);
            if requires == DM_NONE || !dm_consume_if(p, #char "E") return DM_NONE;
            break;
        }
    }
    n := dm_make(p, .TEMPLATE_ARGS);
    p.nodes[n].list1 = dm_pop_trailing(p, begin);
    return dm_finish(p, n);
}

// ---------------------------------------------------------------- expressions

dm_expr_raw :: (p: *Dmp, k: Dmk, prec: u8, a: s32 = DM_NONE, b: s32 = DM_NONE, s1 := "") -> s32 {
    n := dm_make(p, k);
    p.nodes[n].a = a; p.nodes[n].b = b; p.nodes[n].s1 = s1; p.nodes[n].prec = prec;
    return n;
}
dm_expr_node :: (p: *Dmp, k: Dmk, prec: u8, a: s32 = DM_NONE, b: s32 = DM_NONE, s1 := "") -> s32 {
    return dm_finish(p, dm_expr_raw(p, k, prec, a, b, s1));
}
// OperatorInfo::getSymbol
dm_op_symbol :: (op: *Dm_Op) -> string {
    r := op.name;
    if op.kind < DM_OP_NAMED_CAST {
        r = slice(r, 8, r.count - 8);
        if begins_with(r, " ") r = slice(r, 1, r.count - 1);
    }
    return r;
}

// parseDecltype
dm_parse_decltype :: (p: *Dmp) -> s32 {
    if !dm_consume_if(p, #char "D") return DM_NONE;
    if !dm_consume_if(p, #char "t") && !dm_consume_if(p, #char "T") return DM_NONE;
    e := dm_parse_expr(p);
    if e == DM_NONE return DM_NONE;
    if !dm_consume_if(p, #char "E") return DM_NONE;
    return dm_expr_node(p, .ENCLOSING, DMP_PRIMARY, e, s1 = "decltype");
}

// parseConstraintExpr
dm_parse_constraint_expr :: (p: *Dmp) -> s32 {
    saved := p.incomplete_tparam_tracking;
    p.incomplete_tparam_tracking = true;
    defer p.incomplete_tparam_tracking = saved;
    return dm_parse_expr(p);
}

// parseFunctionParam
dm_parse_function_param :: (p: *Dmp) -> s32 {
    if dm_consume_str(p, "fpT") return dm_name_node(p, "this");
    if dm_consume_str(p, "fp") {
        dm_parse_cv_qualifiers(p);
        num := dm_parse_number(p);
        if !dm_consume_if(p, #char "_") return DM_NONE;
        n := dm_make(p, .FUNCTION_PARAM); p.nodes[n].s1 = num;
        return dm_finish(p, n);
    }
    if dm_consume_str(p, "fL") {
        if dm_parse_number(p).count == 0 return DM_NONE;
        if !dm_consume_if(p, #char "p") return DM_NONE;
        dm_parse_cv_qualifiers(p);
        num := dm_parse_number(p);
        if !dm_consume_if(p, #char "_") return DM_NONE;
        n := dm_make(p, .FUNCTION_PARAM); p.nodes[n].s1 = num;
        return dm_finish(p, n);
    }
    return DM_NONE;
}

// parseSimpleId
dm_parse_simple_id :: (p: *Dmp) -> s32 {
    sn := dm_parse_source_name(p);
    if sn == DM_NONE return DM_NONE;
    if dm_look(p) == #char "I" {
        ta := dm_parse_template_args(p, false);
        if ta == DM_NONE return DM_NONE;
        return dm_node2(p, .NAME_WITH_TARGS, sn, ta);
    }
    return sn;
}
// parseDestructorName
dm_parse_destructor_name :: (p: *Dmp) -> s32 {
    r := ifx dm_is_digit(dm_look(p)) then dm_parse_simple_id(p) else dm_parse_unresolved_type(p);
    if r == DM_NONE return DM_NONE;
    return dm_node1(p, .DTOR_NAME, r);
}
// parseUnresolvedType
dm_parse_unresolved_type :: (p: *Dmp) -> s32 {
    if dm_look(p) == #char "T" {
        tp := dm_parse_template_param(p);
        if tp == DM_NONE return DM_NONE;
        array_add(*p.subs, tp);
        return tp;
    }
    if dm_look(p) == #char "D" {
        dt := dm_parse_decltype(p);
        if dt == DM_NONE return DM_NONE;
        array_add(*p.subs, dt);
        return dt;
    }
    return dm_parse_substitution(p);
}
// parseBaseUnresolvedName
dm_parse_base_unresolved_name :: (p: *Dmp) -> s32 {
    if dm_is_digit(dm_look(p)) return dm_parse_simple_id(p);
    if dm_consume_str(p, "dn") return dm_parse_destructor_name(p);
    dm_consume_str(p, "on");
    oper := dm_parse_operator_name(p, null);
    if oper == DM_NONE return DM_NONE;
    if dm_look(p) == #char "I" {
        ta := dm_parse_template_args(p, false);
        if ta == DM_NONE return DM_NONE;
        return dm_node2(p, .NAME_WITH_TARGS, oper, ta);
    }
    return oper;
}
// parseUnresolvedName
dm_parse_unresolved_name :: (p: *Dmp, global: bool) -> s32 {
    so_far := DM_NONE;
    if dm_consume_str(p, "srN") {
        so_far = dm_parse_unresolved_type(p);
        if so_far == DM_NONE return DM_NONE;
        if dm_look(p) == #char "I" {
            ta := dm_parse_template_args(p, false);
            if ta == DM_NONE return DM_NONE;
            so_far = dm_node2(p, .NAME_WITH_TARGS, so_far, ta);
        }
        while !dm_consume_if(p, #char "E") {
            qual := dm_parse_simple_id(p);
            if qual == DM_NONE return DM_NONE;
            so_far = dm_node2(p, .QUALIFIED, so_far, qual);
        }
        base := dm_parse_base_unresolved_name(p);
        if base == DM_NONE return DM_NONE;
        return dm_node2(p, .QUALIFIED, so_far, base);
    }
    if !dm_consume_str(p, "sr") {
        so_far = dm_parse_base_unresolved_name(p);
        if so_far == DM_NONE return DM_NONE;
        if global so_far = dm_node1(p, .GLOBAL_QUALIFIED, so_far);
        return so_far;
    }
    if dm_is_digit(dm_look(p)) {
        while true {
            qual := dm_parse_simple_id(p);
            if qual == DM_NONE return DM_NONE;
            if so_far != DM_NONE so_far = dm_node2(p, .QUALIFIED, so_far, qual);
            else if global so_far = dm_node1(p, .GLOBAL_QUALIFIED, qual);
            else so_far = qual;
            if dm_consume_if(p, #char "E") break;
        }
    } else {
        so_far = dm_parse_unresolved_type(p);
        if so_far == DM_NONE return DM_NONE;
        if dm_look(p) == #char "I" {
            ta := dm_parse_template_args(p, false);
            if ta == DM_NONE return DM_NONE;
            so_far = dm_node2(p, .NAME_WITH_TARGS, so_far, ta);
        }
    }
    base := dm_parse_base_unresolved_name(p);
    if base == DM_NONE return DM_NONE;
    return dm_node2(p, .QUALIFIED, so_far, base);
}

// parseBracedExpr
dm_parse_braced_expr :: (p: *Dmp) -> s32 {
    if dm_look(p) == #char "d" {
        c := dm_look(p, 1);
        if c == #char "i" {
            p.p += 2;
            field := dm_parse_source_name(p);
            if field == DM_NONE return DM_NONE;
            init := dm_parse_braced_expr(p);
            if init == DM_NONE return DM_NONE;
            return dm_node2(p, .BRACED, field, init);
        }
        if c == #char "x" {
            p.p += 2;
            index := dm_parse_expr(p);
            if index == DM_NONE return DM_NONE;
            init := dm_parse_braced_expr(p);
            if init == DM_NONE return DM_NONE;
            n := dm_raw2(p, .BRACED, index, init); p.nodes[n].flag = true;
            return dm_finish(p, n);
        }
        if c == #char "X" {
            p.p += 2;
            b := dm_parse_expr(p);
            if b == DM_NONE return DM_NONE;
            e := dm_parse_expr(p);
            if e == DM_NONE return DM_NONE;
            init := dm_parse_braced_expr(p);
            if init == DM_NONE return DM_NONE;
            n := dm_raw2(p, .BRACED_RANGE, b, e); p.nodes[n].c = init;
            return dm_finish(p, n);
        }
    }
    return dm_parse_expr(p);
}

// parseFoldExpr
dm_parse_fold_expr :: (p: *Dmp) -> s32 {
    if !dm_consume_if(p, #char "f") return DM_NONE;
    is_left := false; has_init := false;
    c := dm_look(p);
    if c == #char "L" { is_left = true; has_init = true; }
    else if c == #char "R" has_init = true;
    else if c == #char "l" is_left = true;
    else if c != #char "r" return DM_NONE;
    p.p += 1;
    op := dm_parse_operator_encoding(p);
    if !op return DM_NONE;
    if !(op.kind == DM_OP_BINARY || (op.kind == DM_OP_MEMBER && op.name[op.name.count - 1] == #char "*")) return DM_NONE;
    pack := dm_parse_expr(p);
    if pack == DM_NONE return DM_NONE;
    init := DM_NONE;
    if has_init {
        init = dm_parse_expr(p);
        if init == DM_NONE return DM_NONE;
    }
    if is_left && init != DM_NONE { t := pack; pack = init; init = t; }
    n := dm_raw2(p, .FOLD, pack, init);
    p.nodes[n].flag = is_left; p.nodes[n].s1 = dm_op_symbol(op);
    return dm_finish(p, n);
}

// parseRequiresExpr
dm_parse_requires_expr :: (p: *Dmp) -> s32 {
    params: [] s32;
    if dm_consume_str(p, "rQ") {
        begin := p.names.count;
        while !dm_consume_if(p, #char "_") {
            t := dm_parse_type(p);
            if t == DM_NONE return DM_NONE;
            array_add(*p.names, t);
        }
        params = dm_pop_trailing(p, begin);
    } else if !dm_consume_str(p, "rq") return DM_NONE;
    begin := p.names.count;
    while true {
        constraint := DM_NONE;
        if dm_consume_if(p, #char "X") {
            e := dm_parse_expr(p);
            if e == DM_NONE return DM_NONE;
            nx := dm_consume_if(p, #char "N");
            type_req := DM_NONE;
            if dm_consume_if(p, #char "R") {
                type_req = dm_parse_name(p, null);
                if type_req == DM_NONE return DM_NONE;
            }
            constraint = dm_raw2(p, .EXPR_REQ, e, type_req);
            p.nodes[constraint].flag = nx;
            constraint = dm_finish(p, constraint);
        } else if dm_consume_if(p, #char "T") {
            t := dm_parse_type(p);
            if t == DM_NONE return DM_NONE;
            constraint = dm_node1(p, .TYPE_REQ, t);
        } else if dm_consume_if(p, #char "Q") {
            nested := dm_parse_expr(p);
            if nested == DM_NONE return DM_NONE;
            constraint = dm_node1(p, .NESTED_REQ, nested);
        }
        if constraint == DM_NONE return DM_NONE;
        array_add(*p.names, constraint);
        if dm_consume_if(p, #char "E") break;
    }
    n := dm_make(p, .REQUIRES_EXPR);
    p.nodes[n].list1 = params;
    p.nodes[n].list2 = dm_pop_trailing(p, begin);
    return dm_finish(p, n);
}

// parseExpr
dm_parse_expr :: (p: *Dmp) -> s32 {
    global := dm_consume_str(p, "gs");
    op := dm_parse_operator_encoding(p);
    if op {
        sym := dm_op_symbol(op);
        if op.kind == {
          case DM_OP_BINARY;
            lhs := dm_parse_expr(p);
            if lhs == DM_NONE return DM_NONE;
            rhs := dm_parse_expr(p);
            if rhs == DM_NONE return DM_NONE;
            return dm_expr_node(p, .BINARY_EXPR, op.prec, lhs, rhs, sym);
          case DM_OP_PREFIX;
            e := dm_parse_expr(p);
            if e == DM_NONE return DM_NONE;
            return dm_expr_node(p, .PREFIX_EXPR, op.prec, e, s1 = sym);
          case DM_OP_POSTFIX;
            if dm_consume_if(p, #char "_") {
                e := dm_parse_expr(p);
                if e == DM_NONE return DM_NONE;
                return dm_expr_node(p, .PREFIX_EXPR, op.prec, e, s1 = sym);
            }
            ex := dm_parse_expr(p);
            if ex == DM_NONE return DM_NONE;
            return dm_expr_node(p, .POSTFIX_EXPR, op.prec, ex, s1 = sym);
          case DM_OP_ARRAY;
            base := dm_parse_expr(p);
            if base == DM_NONE return DM_NONE;
            index := dm_parse_expr(p);
            if index == DM_NONE return DM_NONE;
            return dm_expr_node(p, .ARRAY_SUBSCRIPT, op.prec, base, index);
          case DM_OP_MEMBER;
            lhs := dm_parse_expr(p);
            if lhs == DM_NONE return DM_NONE;
            rhs := dm_parse_expr(p);
            if rhs == DM_NONE return DM_NONE;
            return dm_expr_node(p, .MEMBER_EXPR, op.prec, lhs, rhs, sym);
          case DM_OP_NEW;
            exprs := p.names.count;
            while !dm_consume_if(p, #char "_") {
                ex := dm_parse_expr(p);
                if ex == DM_NONE return DM_NONE;
                array_add(*p.names, ex);
            }
            expr_list := dm_pop_trailing(p, exprs);
            ty := dm_parse_type(p);
            if ty == DM_NONE return DM_NONE;
            have_inits := dm_consume_str(p, "pi");
            inits_begin := p.names.count;
            while !dm_consume_if(p, #char "E") {
                if !have_inits return DM_NONE;
                init := dm_parse_expr(p);
                if init == DM_NONE return DM_NONE;
                array_add(*p.names, init);
            }
            n := dm_expr_raw(p, .NEW_EXPR, op.prec, ty);
            p.nodes[n].list1 = expr_list; p.nodes[n].list2 = dm_pop_trailing(p, inits_begin);
            p.nodes[n].flag = global; p.nodes[n].flag2 = op.flag;
            return dm_finish(p, n);
          case DM_OP_DEL;
            ex := dm_parse_expr(p);
            if ex == DM_NONE return DM_NONE;
            n := dm_expr_raw(p, .DELETE_EXPR, op.prec, ex);
            p.nodes[n].flag = global; p.nodes[n].flag2 = op.flag;
            return dm_finish(p, n);
          case DM_OP_CALL;
            callee := dm_parse_expr(p);
            if callee == DM_NONE return DM_NONE;
            begin := p.names.count;
            while !dm_consume_if(p, #char "E") {
                e := dm_parse_expr(p);
                if e == DM_NONE return DM_NONE;
                array_add(*p.names, e);
            }
            n := dm_expr_raw(p, .CALL_EXPR, op.prec, callee);
            p.nodes[n].list1 = dm_pop_trailing(p, begin); p.nodes[n].flag = op.flag;
            return dm_finish(p, n);
          case DM_OP_CCAST;
            save_t := p.try_to_parse_template_args; p.try_to_parse_template_args = false;
            ty := dm_parse_type(p);
            p.try_to_parse_template_args = save_t;
            if ty == DM_NONE return DM_NONE;
            begin := p.names.count;
            is_many := dm_consume_if(p, #char "_");
            while !dm_consume_if(p, #char "E") {
                e := dm_parse_expr(p);
                if e == DM_NONE return DM_NONE;
                array_add(*p.names, e);
                if !is_many break;
            }
            exprs := dm_pop_trailing(p, begin);
            if !is_many && exprs.count != 1 return DM_NONE;
            n := dm_expr_raw(p, .CONVERSION_EXPR, op.prec, ty);
            p.nodes[n].list1 = exprs;
            return dm_finish(p, n);
          case DM_OP_CONDITIONAL;
            cond := dm_parse_expr(p);
            if cond == DM_NONE return DM_NONE;
            lhs := dm_parse_expr(p);
            if lhs == DM_NONE return DM_NONE;
            rhs := dm_parse_expr(p);
            if rhs == DM_NONE return DM_NONE;
            n := dm_expr_raw(p, .CONDITIONAL, op.prec, cond, lhs);
            p.nodes[n].c = rhs;
            return dm_finish(p, n);
          case DM_OP_NAMED_CAST;
            ty := dm_parse_type(p);
            if ty == DM_NONE return DM_NONE;
            ex := dm_parse_expr(p);
            if ex == DM_NONE return DM_NONE;
            return dm_expr_node(p, .CAST_EXPR, op.prec, ty, ex, sym);
          case DM_OP_OF_ID;
            arg := ifx op.flag then dm_parse_type(p) else dm_parse_expr(p);
            if arg == DM_NONE return DM_NONE;
            return dm_expr_node(p, .ENCLOSING, op.prec, arg, s1 = sym);
        }
        return DM_NONE;   // NameOnly
    }
    if dm_num_left(p) < 2 return DM_NONE;
    c := dm_look(p);
    if c == #char "L" return dm_parse_expr_primary(p);
    if c == #char "T" return dm_parse_template_param(p);
    if c == #char "f" {
        c1 := dm_look(p, 1);
        if c1 == #char "p" || (c1 == #char "L" && dm_is_digit(dm_look(p, 2))) return dm_parse_function_param(p);
        return dm_parse_fold_expr(p);
    }
    if dm_consume_str(p, "il") {
        begin := p.names.count;
        while !dm_consume_if(p, #char "E") {
            e := dm_parse_braced_expr(p);
            if e == DM_NONE return DM_NONE;
            array_add(*p.names, e);
        }
        n := dm_make(p, .INIT_LIST);
        p.nodes[n].list1 = dm_pop_trailing(p, begin);
        return dm_finish(p, n);
    }
    if dm_consume_str(p, "mc") {
        ty := dm_parse_type(p);
        if ty == DM_NONE return DM_NONE;
        e := dm_parse_expr(p);
        if e == DM_NONE return DM_NONE;
        offset := dm_parse_number(p, true);
        if !dm_consume_if(p, #char "E") return DM_NONE;
        return dm_expr_node(p, .PTRMEM_CONV, DMP_UNARY, ty, e, offset);
    }
    if dm_consume_str(p, "nx") {
        e := dm_parse_expr(p);
        if e == DM_NONE return DM_NONE;
        return dm_expr_node(p, .ENCLOSING, DMP_UNARY, e, s1 = "noexcept ");
    }
    if c == #char "r" && (dm_look(p, 1) == #char "q" || dm_look(p, 1) == #char "Q") return dm_parse_requires_expr(p);
    if dm_consume_str(p, "so") {
        ty := dm_parse_type(p);
        if ty == DM_NONE return DM_NONE;
        e := dm_parse_expr(p);
        if e == DM_NONE return DM_NONE;
        offset := dm_parse_number(p, true);
        begin := p.names.count;
        while dm_consume_if(p, #char "_") {
            selector := dm_name_node(p, dm_parse_number(p));
            if selector == DM_NONE return DM_NONE;
            array_add(*p.names, selector);
        }
        one_past := dm_consume_if(p, #char "p");
        if !dm_consume_if(p, #char "E") return DM_NONE;
        n := dm_expr_raw(p, .SUBOBJECT, DMP_PRIMARY, ty, e, offset);
        p.nodes[n].list1 = dm_pop_trailing(p, begin); p.nodes[n].flag = one_past;
        return dm_finish(p, n);
    }
    if dm_consume_str(p, "sp") {
        child := dm_parse_expr(p);
        if child == DM_NONE return DM_NONE;
        return dm_node1(p, .PACK_EXPANSION, child);
    }
    if dm_consume_str(p, "sy") {
        pattern := ifx dm_look(p) == #char "T" then dm_parse_template_param(p) else dm_parse_function_param(p);
        if pattern == DM_NONE return DM_NONE;
        index := dm_parse_expr(p);
        if index == DM_NONE return DM_NONE;
        return dm_node2(p, .PACK_INDEXING, pattern, index);
    }
    if dm_consume_str(p, "sZ") {
        if dm_look(p) == #char "T" {
            r := dm_parse_template_param(p);
            if r == DM_NONE return DM_NONE;
            return dm_node1(p, .SIZEOF_PACK, r);
        }
        fp := dm_parse_function_param(p);
        if fp == DM_NONE return DM_NONE;
        return dm_expr_node(p, .ENCLOSING, DMP_PRIMARY, fp, s1 = "sizeof... ");
    }
    if dm_consume_str(p, "sP") {
        begin := p.names.count;
        while !dm_consume_if(p, #char "E") {
            arg := dm_parse_template_arg(p);
            if arg == DM_NONE return DM_NONE;
            array_add(*p.names, arg);
        }
        pack := dm_make(p, .NODE_ARRAY_NODE);
        p.nodes[pack].list1 = dm_pop_trailing(p, begin);
        pack = dm_finish(p, pack);
        if pack == DM_NONE return DM_NONE;
        return dm_expr_node(p, .ENCLOSING, DMP_PRIMARY, pack, s1 = "sizeof... ");
    }
    if dm_consume_str(p, "tl") {
        ty := dm_parse_type(p);
        if ty == DM_NONE return DM_NONE;
        begin := p.names.count;
        while !dm_consume_if(p, #char "E") {
            e := dm_parse_braced_expr(p);
            if e == DM_NONE return DM_NONE;
            array_add(*p.names, e);
        }
        n := dm_raw1(p, .INIT_LIST, ty);
        p.nodes[n].list1 = dm_pop_trailing(p, begin);
        return dm_finish(p, n);
    }
    if dm_consume_str(p, "tr") return dm_name_node(p, "throw");
    if dm_consume_str(p, "tw") {
        e := dm_parse_expr(p);
        if e == DM_NONE return DM_NONE;
        return dm_node1(p, .THROW, e);
    }
    if dm_consume_if(p, #char "u") {
        name := dm_parse_source_name(p);
        if name == DM_NONE return DM_NONE;
        is_uuid := false;
        uuid := DM_NONE;
        if dm_base_name(p, name) == "__uuidof" {
            if dm_consume_if(p, #char "t") { uuid = dm_parse_type(p); is_uuid = true; }
            else if dm_consume_if(p, #char "z") { uuid = dm_parse_expr(p); is_uuid = true; }
        }
        begin := p.names.count;
        if is_uuid {
            if uuid == DM_NONE return DM_NONE;
            array_add(*p.names, uuid);
        } else {
            while !dm_consume_if(p, #char "E") {
                e := dm_parse_template_arg(p);
                if e == DM_NONE return DM_NONE;
                array_add(*p.names, e);
            }
        }
        n := dm_expr_raw(p, .CALL_EXPR, DMP_POSTFIX, name);
        p.nodes[n].list1 = dm_pop_trailing(p, begin);
        return dm_finish(p, n);
    }
    return dm_parse_unresolved_name(p, global);
}

// MicrosoftDemangle's demangleStringLiteral for narrow (??_C@_0) literals that are not truncated: "<chars>"
dm_msvc_string_literal :: (s: string) -> (string, bool) {
    p := 7;   // after ??_C@_0
    // the length: a digit d is d + 1, otherwise hex digits A..P terminated by '@'
    len: u64;
    if p < s.count && s[p] >= #char "0" && s[p] <= #char "9" { len = cast(u64)(s[p] - #char "0") + 1; p += 1; }
    else {
        while p < s.count && s[p] != #char "@" {
            if s[p] < #char "A" || s[p] > #char "P" return "", false;
            len = len * 16 + cast(u64)(s[p] - #char "A");
            p += 1;
        }
        p += 1;
    }
    // the hash
    while p < s.count && s[p] != #char "@" p += 1;
    p += 1;
    out: [..] u8; out.allocator = temp;
    while p < s.count && s[p] != #char "@" {
        c := s[p];
        if c == #char "?" {
            if p + 1 < s.count && s[p + 1] >= #char "0" && s[p + 1] <= #char "9" {
                array_add(*out, (",/\\:. \n\t'-")[s[p + 1] - #char "0"]);
                p += 2;
                continue;
            }
            if p + 3 < s.count && s[p + 1] == #char "$" {
                hi := s[p + 2]; lo := s[p + 3];
                if hi < #char "A" || hi > #char "P" || lo < #char "A" || lo > #char "P" return "", false;
                array_add(*out, cast(u8)((hi - #char "A") * 16 + (lo - #char "A")));
                p += 4;
                continue;
            }
            return "", false;
        }
        array_add(*out, c);
        p += 1;
    }
    if cast(u64) out.count != len return "", false;
    if out.count == 0 || out[out.count - 1] != 0 return "", false;
    sb: String_Builder; sb.allocator = temp;
    append(*sb, "\"");
    for k: 0..out.count-2 {
        c := out[k];
        if c == #char "\n" { append(*sb, "\\n"); continue; }
        if c == #char "\t" { append(*sb, "\\t"); continue; }
        if c < 0x20 || c >= 0x7f || c == #char "\\" || c == #char "\"" return "", false;
        append(*sb, c);
    }
    append(*sb, "\"");
    return builder_to_string(*sb,, allocator = temp), true;
}

// MicrosoftDemangle for a plain global variable "?<name>@@3<type>A" of a builtin or pointer-to-builtin type
dm_msvc_simple_variable :: (s: string) -> (string, bool) {
    at := find_index_from_left(s, "@@3");
    if at < 2 return "", false;
    name := slice(s, 1, at - 1);
    for c: cast([] u8) name if !(c_isalnum(c) || c == #char "_") return "", false;
    rest := slice(s, at + 3, s.count - at - 3);
    BUILTIN :: struct { c: u8; n: string; }.[
        .{#char "C", "signed char"}, .{#char "D", "char"}, .{#char "E", "unsigned char"}, .{#char "F", "short"},
        .{#char "G", "unsigned short"}, .{#char "H", "int"}, .{#char "I", "unsigned int"}, .{#char "J", "long"},
        .{#char "K", "unsigned long"}, .{#char "M", "float"}, .{#char "N", "double"},
    ];
    ptr := false;
    if begins_with(rest, "PA") { ptr = true; rest = slice(rest, 2, rest.count - 2); }
    if rest.count != 2 || rest[1] != #char "A" return "", false;
    for BUILTIN if it.c == rest[0] {
        if ptr return tprint("% *%", it.n, name), true;
        return tprint("% %", it.n, name), true;
    }
    return "", false;
}
