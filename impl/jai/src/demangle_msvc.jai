// llvm::microsoftDemangle: a port of llvm/lib/Demangle/MicrosoftDemangle.cpp (the parser, Demangler) and
// llvm/lib/Demangle/MicrosoftDemangleNodes.cpp (Node::output / TypeNode::outputPre / outputPost), with the node
// classes of llvm/include/llvm/Demangle/MicrosoftDemangleNodes.h.
//
// Data layout: the arena of C++ nodes is `Msd.nodes`, rows of Msn tagged with the C++ node class (Msk, which is
// NodeKind plus THUNK_SIGNATURE / INTRINSIC_TYPE for the classes sharing a kind); children are row numbers (MS_NONE =
// nullptr). The virtual output / outputPre / outputPost / shouldOutputName are switches over the class in
// ms_output, ms_output_pre and ms_output_post. Fields shared by several classes are listed at Msn.
// The `std::string_view &MangledName` threaded through the parser is a `*string` here.

Msk :: enum u8 {
    UNKNOWN;
    MD5_SYMBOL; ENCODED_STRING_LITERAL; FUNCTION_SYMBOL; LOCAL_STATIC_GUARD_VARIABLE; SPECIAL_TABLE_SYMBOL;
    VARIABLE_SYMBOL;   // VariableSymbolNode, and TypeSymbolNode with `type_symbol` set
    CONVERSION_OPERATOR_IDENTIFIER; DYNAMIC_STRUCTOR_IDENTIFIER; INTRINSIC_FUNCTION_IDENTIFIER;
    LITERAL_OPERATOR_IDENTIFIER; LOCAL_STATIC_GUARD_IDENTIFIER; NAMED_IDENTIFIER; RTTI_BASE_CLASS_DESCRIPTOR;
    STRUCTOR_IDENTIFIER; VCALL_THUNK_IDENTIFIER;
    ARRAY_TYPE; CUSTOM; FUNCTION_SIGNATURE; THUNK_SIGNATURE; INTRINSIC_TYPE; POINTER_TYPE; PRIMITIVE_TYPE; TAG_TYPE;
    POINTER_AUTH_QUALIFIER; INTEGER_LITERAL; NODE_ARRAY; QUALIFIED_NAME; TEMPLATE_PARAMETER_REFERENCE;
}

ms_is_identifier :: (k: Msk) -> bool { return k >= .CONVERSION_OPERATOR_IDENTIFIER && k <= .VCALL_THUNK_IDENTIFIER; }

// Qualifiers
MSQ_NONE :: cast(u8) 0; MSQ_CONST :: cast(u8) 1; MSQ_VOLATILE :: cast(u8) 2; MSQ_FAR :: cast(u8) 4;
MSQ_HUGE :: cast(u8) 8; MSQ_UNALIGNED :: cast(u8) 16; MSQ_RESTRICT :: cast(u8) 32; MSQ_POINTER64 :: cast(u8) 64;

Ms_Storage :: enum u8 { NONE; PRIVATE_STATIC; PROTECTED_STATIC; PUBLIC_STATIC; GLOBAL; FUNCTION_LOCAL_STATIC; }
Ms_Affinity :: enum u8 { NONE; POINTER; REFERENCE; RVALUE_REFERENCE; }
Ms_Ref_Qual :: enum u8 { NONE; REFERENCE; RVALUE_REFERENCE; }
Ms_Cc :: enum u8 { NONE; CDECL; PASCAL; THISCALL; STDCALL; FASTCALL; CLRCALL; EABI; VECTORCALL; REGCALL; SWIFT; SWIFT_ASYNC; }

// OutputFlags
MSOF_DEFAULT :: 0; MSOF_NO_CALLING_CONVENTION :: 1; MSOF_NO_TAG_SPECIFIER :: 2; MSOF_NO_ACCESS_SPECIFIER :: 4;
MSOF_NO_MEMBER_TYPE :: 8; MSOF_NO_RETURN_TYPE :: 16; MSOF_NO_VARIABLE_TYPE :: 32; MSOF_NO_VOID_PARAMETER :: 64;
MSOF_NO_DECORATIVE_RTTI_TYPE_DESCRIPTOR :: 128;

Ms_Prim :: enum u8 {
    VOID; BOOL; CHAR; SCHAR; UCHAR; CHAR8; CHAR16; CHAR32; SHORT; USHORT; INT; UINT; LONG; ULONG; INT64; UINT64;
    WCHAR; FLOAT; DOUBLE; LDOUBLE; NULLPTR; AUTO; DECLTYPE_AUTO;
}
Ms_Char_Kind :: enum u8 { CHAR; CHAR16; CHAR32; WCHAR; }
Ms_Tag :: enum u8 { CLASS; STRUCT; UNION; ENUM; }

// IntrinsicFunctionKind, with the text IntrinsicFunctionIdentifierNode::output prints ("" for None)
MS_IFK_NAMES :: string.[
    "", "operator new", "operator delete", "operator=", "operator>>", "operator<<", "operator!", "operator==",
    "operator!=", "operator[]", "operator->", "operator*", "operator++", "operator--", "operator-", "operator+",
    "operator&", "operator->*", "operator/", "operator%", "operator<", "operator<=", "operator>", "operator>=",
    "operator,", "operator()", "operator~", "operator^", "operator|", "operator&&", "operator||", "operator*=",
    "operator+=", "operator-=", "operator/=", "operator%=", "operator>>=", "operator<<=", "operator&=", "operator|=",
    "operator^=", "`vbase dtor'", "`vector deleting dtor'", "`default ctor closure'", "`scalar deleting dtor'",
    "`vector ctor iterator'", "`vector dtor iterator'", "`vector vbase ctor iterator'", "`virtual displacement map'",
    "`eh vector ctor iterator'", "`eh vector dtor iterator'", "`eh vector vbase ctor iterator'", "`copy ctor closure'",
    "`local vftable ctor closure'", "operator new[]", "operator delete[]", "`managed vector ctor iterator'",
    "`managed vector dtor iterator'", "`EH vector copy ctor iterator'", "`EH vector vbase copy ctor iterator'",
    "`vector copy ctor iterator'", "`vector vbase copy constructor iterator'",
    "`managed vector vbase copy constructor iterator'", "operator co_await", "operator<=>",
];
MS_IFK_NONE :: 0;
// translateIntrinsicFunctionCode's tables: indices into MS_IFK_NAMES for ?0-?Z, ?_0-?_Z, ?__0-?__Z
MS_IFK_BASIC :: u8.[0, 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 0, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25,
                    26, 27, 28, 29, 30, 31, 32, 33];
MS_IFK_UNDER :: u8.[34, 35, 36, 37, 38, 39, 40, 0, 0, 0, 0, 0, 0, 41, 42, 43, 44, 45, 46, 47, 48, 49, 50, 51, 52, 0, 0,
                    0, 0, 53, 54, 55, 0, 0, 0, 0];
MS_IFK_DOUBLE_UNDER :: u8.[0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 56, 57, 58, 59, 0, 0, 60, 61, 62, 0, 0, 63, 64, 0, 0, 0, 0, 0,
                           0, 0, 0, 0, 0, 0, 0, 0];

// FuncClass
MSFC_NONE :: cast(u16) 0; MSFC_PUBLIC :: cast(u16) 1; MSFC_PROTECTED :: cast(u16) 2; MSFC_PRIVATE :: cast(u16) 4;
MSFC_GLOBAL :: cast(u16) 8; MSFC_STATIC :: cast(u16) 16; MSFC_VIRTUAL :: cast(u16) 32; MSFC_FAR :: cast(u16) 64;
MSFC_EXTERN_C :: cast(u16) 128; MSFC_NO_PARAMETER_LIST :: cast(u16) 256; MSFC_VIRTUAL_THIS_ADJUST :: cast(u16) 512;
MSFC_VIRTUAL_THIS_ADJUST_EX :: cast(u16) 1024; MSFC_STATIC_THIS_ADJUST :: cast(u16) 2048;

MS_NONE : s32 : -1;

Msn :: struct {
    kind: Msk;
    quals: u8;            // TypeNode::Quals, SpecialTableSymbolNode::Quals
    name: s32 = MS_NONE;  // SymbolNode::Name, DynamicStructorIdentifierNode::Name (a QUALIFIED_NAME)
    tparams: s32 = MS_NONE;   // IdentifierNode::TemplateParams (a NODE_ARRAY)
    // a: FunctionSignature ReturnType, Pointer Pointee, Tag QualifiedName, Array ElementType, Custom Identifier,
    //    QualifiedName / PointerAuthQualifier Components, TemplateParameterReference Symbol, Structor Class,
    //    ConversionOperator TargetType, DynamicStructor Variable, FunctionSymbol Signature, VariableSymbol Type,
    //    SpecialTableSymbol TargetNames
    // b: FunctionSignature Params, Pointer ClassParent, Array Dimensions
    // c: Pointer PointerAuthQualifier
    a: s32 = MS_NONE;
    b: s32 = MS_NONE;
    c: s32 = MS_NONE;
    nodes: [..] s32;      // NodeArrayNode
    str: string;          // NamedIdentifier / LiteralOperator Name, EncodedStringLiteral DecodedString
    prim: Ms_Prim;
    tag: Ms_Tag;
    affinity: Ms_Affinity;
    call_conv: Ms_Cc;
    ref_qual: Ms_Ref_Qual;
    func_class: u16 = MSFC_GLOBAL;
    sc: Ms_Storage;
    op: u8;               // IntrinsicFunctionKind (index into MS_IFK_NAMES)
    char_kind: Ms_Char_Kind;
    is_variadic: bool;
    is_noexcept: bool;
    is_destructor: bool;
    is_thread: bool;
    is_visible: bool;
    is_truncated: bool;
    is_negative: bool;
    is_member_pointer: bool;
    type_symbol: bool;    // TypeSymbolNode (shouldOutputName)
    value: u64;           // IntegerLiteral Value, VcallThunk OffsetInVTable
    scope_index: u32;     // LocalStaticGuardIdentifier
    thunk_offset_count: s32;
    thunk_offsets: [3] s64;
    // ThunkSignatureNode::ThisAdjust
    static_offset: u32;
    vbptr_offset: s32;
    vboffset_offset: s32;
    vtordisp_offset: s32;
    // RttiBaseClassDescriptorNode
    nv_offset: u32;
    rtti_vbptr_offset: s32;
    vbtable_offset: u32;
    rtti_flags: u32;
}

Ms_Backrefs :: struct {   // BackrefContext
    function_params: [10] s32;
    function_param_count: s64;
    names: [10] s32;
    names_count: s64;
}

Msd :: struct {   // Demangler
    nodes: [..] Msn;
    error: bool;
    backrefs: Ms_Backrefs;
}

// microsoftDemangle(MangledName, nullptr, nullptr, MSDF_None): trailing characters after a valid name are ignored
llvm_microsoft_demangle :: (mangled: string) -> (string, bool) {
    d: Msd;
    d.nodes.allocator = temp;
    name := mangled;
    ast := ms_parse(*d, *name);
    if d.error return "", false;
    ob: [..] u8; ob.allocator = temp;
    ms_output(*d, *ob, ast, MSOF_DEFAULT);
    r: string; r.data = ob.data; r.count = ob.count;
    return r, true;
}

ms_new :: (d: *Msd, k: Msk) -> s32 {
    n: Msn;
    n.kind = k;
    n.nodes.allocator = temp;
    array_add(*d.nodes, n);
    return cast(s32) (d.nodes.count - 1);
}
ms_node :: inline (d: *Msd, n: s32) -> *Msn { return *d.nodes[n]; }

// ---------------------------------------------------------------- string_view helpers

ms_advance :: (s: *string, n: s64) { s.data += n; s.count -= n; }
ms_starts_with :: (s: string, p: string) -> bool { return s.count >= p.count && slice(s, 0, p.count) == p; }
ms_starts_with_c :: (s: string, c: u8) -> bool { return s.count > 0 && s[0] == c; }
ms_consume_front_c :: (s: *string, c: u8) -> bool { if !ms_starts_with_c(s.*, c) return false; ms_advance(s, 1); return true; }
ms_consume_front :: (s: *string, p: string) -> bool { if !ms_starts_with(s.*, p) return false; ms_advance(s, p.count); return true; }
ms_consume_front2 :: (s: *string, a: string, b: string, use_a: bool) -> bool { return ms_consume_front(s, ifx use_a then a else b); }
ms_starts_with2 :: (s: string, a: string, b: string, use_a: bool) -> bool { return ms_starts_with(s, ifx use_a then a else b); }
ms_starts_with_digit :: (s: string) -> bool { return s.count > 0 && s[0] >= #char "0" && s[0] <= #char "9"; }
ms_find :: (s: string, c: u8, from := 0) -> s64 { for i: from..s.count - 1 if s[i] == c return i; return -1; }
ms_front :: (s: *string) -> u8 { c := s.*[0]; ms_advance(s, 1); return c; }

// ---------------------------------------------------------------- parser

ms_is_member_pointer :: (d: *Msd, mangled: string, error: *bool) -> bool {
    m := mangled;
    error.* = false;
    f := ms_front(*m);
    if f == {
      case #char "$"; return false;   // probably an rvalue reference ($$Q): no rvalue reference to a member
      case #char "A"; return false;   // a reference
      case #char "P"; #through; case #char "Q"; #through; case #char "R"; #through; case #char "S";
      case; fatal("internal: demangle: isMemberPointer of a non-pointer type");
    }
    // 6 is a non-member function pointer, 8 a member function pointer
    if ms_starts_with_digit(m) {
        if m[0] != #char "6" && m[0] != #char "8" { error.* = true; return false; }
        return m[0] == #char "8";
    }
    ms_consume_front_c(*m, #char "E");
    ms_consume_front_c(*m, #char "I");
    ms_consume_front_c(*m, #char "F");
    ms_demangle_pointer_auth_qualifier(d, *m);
    if m.count == 0 { error.* = true; return false; }
    if m[0] == {
      case #char "A"; #through; case #char "B"; #through; case #char "C"; #through; case #char "D"; return false;
      case #char "Q"; #through; case #char "R"; #through; case #char "S"; #through; case #char "T"; return true;
    }
    error.* = true;
    return false;
}

Ms_Sik :: enum u8 {
    NONE; VFTABLE; VBTABLE; TYPEOF; VCALL_THUNK; LOCAL_STATIC_GUARD; STRING_LITERAL_SYMBOL; UDT_RETURNING; UNKNOWN;
    DYNAMIC_INITIALIZER; DYNAMIC_ATEXIT_DESTRUCTOR; RTTI_TYPE_DESCRIPTOR; RTTI_BASE_CLASS_DESCRIPTOR;
    RTTI_BASE_CLASS_ARRAY; RTTI_CLASS_HIERARCHY_DESCRIPTOR; RTTI_COMPLETE_OBJ_LOCATOR; LOCAL_VFTABLE;
    LOCAL_STATIC_THREAD_GUARD;
}

ms_consume_special_intrinsic_kind :: (m: *string) -> Ms_Sik {
    if ms_consume_front(m, "?_7") return .VFTABLE;
    if ms_consume_front(m, "?_8") return .VBTABLE;
    if ms_consume_front(m, "?_9") return .VCALL_THUNK;
    if ms_consume_front(m, "?_A") return .TYPEOF;
    if ms_consume_front(m, "?_B") return .LOCAL_STATIC_GUARD;
    if ms_consume_front(m, "?_C") return .STRING_LITERAL_SYMBOL;
    if ms_consume_front(m, "?_P") return .UDT_RETURNING;
    if ms_consume_front(m, "?_R0") return .RTTI_TYPE_DESCRIPTOR;
    if ms_consume_front(m, "?_R1") return .RTTI_BASE_CLASS_DESCRIPTOR;
    if ms_consume_front(m, "?_R2") return .RTTI_BASE_CLASS_ARRAY;
    if ms_consume_front(m, "?_R3") return .RTTI_CLASS_HIERARCHY_DESCRIPTOR;
    if ms_consume_front(m, "?_R4") return .RTTI_COMPLETE_OBJ_LOCATOR;
    if ms_consume_front(m, "?_S") return .LOCAL_VFTABLE;
    if ms_consume_front(m, "?__E") return .DYNAMIC_INITIALIZER;
    if ms_consume_front(m, "?__F") return .DYNAMIC_ATEXIT_DESTRUCTOR;
    if ms_consume_front(m, "?__J") return .LOCAL_STATIC_THREAD_GUARD;
    return .NONE;
}

// \?[0-9]\? or \?<encoded number>@\?
ms_starts_with_local_scope_pattern :: (s_in: string) -> bool {
    s := s_in;
    if !ms_consume_front_c(*s, #char "?") return false;
    e := ms_find(s, #char "?");
    if e < 0 return false;
    candidate := slice(s, 0, e);
    if candidate.count == 0 return false;
    if candidate.count == 1 return candidate[0] == #char "@" || (candidate[0] >= #char "0" && candidate[0] <= #char "9");
    if candidate[candidate.count - 1] != #char "@" return false;
    candidate.count -= 1;
    if candidate[0] < #char "B" || candidate[0] > #char "P" return false;
    for i: 1..candidate.count - 1 if candidate[i] < #char "A" || candidate[i] > #char "P" return false;
    return true;
}

ms_is_tag_type :: (s: string) -> bool { c := s[0]; return c == #char "T" || c == #char "U" || c == #char "V" || c == #char "W"; }
ms_is_custom_type :: (s: string) -> bool { return s[0] == #char "?"; }
ms_is_pointer_type :: (s: string) -> bool {
    if ms_starts_with(s, "$$Q") return true;
    c := s[0];
    return c == #char "A" || c == #char "P" || c == #char "Q" || c == #char "R" || c == #char "S";
}
ms_is_array_type :: (s: string) -> bool { return s[0] == #char "Y"; }
ms_is_function_type :: (s: string) -> bool { return ms_starts_with(s, "$$A8@@") || ms_starts_with(s, "$$A6"); }

ms_demangle_function_ref_qualifier :: (m: *string) -> Ms_Ref_Qual {
    if ms_consume_front_c(m, #char "G") return .REFERENCE;
    if ms_consume_front_c(m, #char "H") return .RVALUE_REFERENCE;
    return .NONE;
}

ms_demangle_pointer_cv_qualifiers :: (m: *string) -> (u8, Ms_Affinity) {
    if ms_consume_front(m, "$$Q") return MSQ_NONE, .RVALUE_REFERENCE;
    f := ms_front(m);
    if f == {
      case #char "A"; return MSQ_NONE, .REFERENCE;
      case #char "P"; return MSQ_NONE, .POINTER;
      case #char "Q"; return MSQ_CONST, .POINTER;
      case #char "R"; return MSQ_VOLATILE, .POINTER;
      case #char "S"; return MSQ_CONST | MSQ_VOLATILE, .POINTER;
    }
    fatal("internal: demangle: demanglePointerCVQualifiers of a non-pointer type");
    return MSQ_NONE, .NONE;
}

ms_node_array :: (d: *Msd, list: [] s32) -> s32 {
    n := ms_new(d, .NODE_ARRAY);
    for list array_add(*ms_node(d, n).nodes, it);
    return n;
}

ms_demangle_special_table_symbol_node :: (d: *Msd, m: *string, k: Ms_Sik) -> s32 {
    ni := ms_new(d, .NAMED_IDENTIFIER);
    if k == {
      case .VFTABLE; ms_node(d, ni).str = "`vftable'";
      case .VBTABLE; ms_node(d, ni).str = "`vbtable'";
      case .LOCAL_VFTABLE; ms_node(d, ni).str = "`local vftable'";
      case .RTTI_COMPLETE_OBJ_LOCATOR; ms_node(d, ni).str = "`RTTI Complete Object Locator'";
      case; fatal("internal: demangle: demangleSpecialTableSymbolNode");
    }
    qn := ms_demangle_name_scope_chain(d, m, ni);
    stsn := ms_new(d, .SPECIAL_TABLE_SYMBOL);
    ms_node(d, stsn).name = qn;
    if m.count == 0 { d.error = true; return MS_NONE; }
    front := ms_front(m);
    if front != #char "6" && front != #char "7" { d.error = true; return MS_NONE; }
    q, _ := ms_demangle_qualifiers(d, m);
    ms_node(d, stsn).quals = q;
    targets: [..] s32; targets.allocator = temp;
    while !ms_consume_front_c(m, #char "@") {
        tqn := ms_demangle_fully_qualified_type_name(d, m);
        if d.error return MS_NONE;
        array_add(*targets, tqn);
    }
    if targets.count > 0 { na := ms_node_array(d, targets); ms_node(d, stsn).a = na; }
    return stsn;
}

ms_demangle_local_static_guard :: (d: *Msd, m: *string, is_thread: bool) -> s32 {
    lsgi := ms_new(d, .LOCAL_STATIC_GUARD_IDENTIFIER);
    ms_node(d, lsgi).is_thread = is_thread;
    qn := ms_demangle_name_scope_chain(d, m, lsgi);
    lsgvn := ms_new(d, .LOCAL_STATIC_GUARD_VARIABLE);
    ms_node(d, lsgvn).name = qn;
    if ms_consume_front(m, "4IA") ms_node(d, lsgvn).is_visible = false;
    else if ms_consume_front(m, "5") ms_node(d, lsgvn).is_visible = true;
    else { d.error = true; return MS_NONE; }
    if m.count > 0 ms_node(d, lsgi).scope_index = cast,trunc(u32) ms_demangle_unsigned(d, m);
    return lsgvn;
}

ms_synthesize_named_identifier :: (d: *Msd, name: string) -> s32 {
    id := ms_new(d, .NAMED_IDENTIFIER);
    ms_node(d, id).str = name;
    return id;
}

ms_synthesize_qualified_name :: (d: *Msd, identifier: s32) -> s32 {
    qn := ms_new(d, .QUALIFIED_NAME);
    comps := ms_new(d, .NODE_ARRAY);
    array_add(*ms_node(d, comps).nodes, identifier);
    ms_node(d, qn).a = comps;
    return qn;
}

ms_synthesize_type :: (d: *Msd, type: s32, description: string) -> s32 {
    vsn := ms_new(d, .VARIABLE_SYMBOL);
    ms_node(d, vsn).type_symbol = true;
    ms_node(d, vsn).a = type;
    qn := ms_synthesize_qualified_name(d, ms_synthesize_named_identifier(d, description));
    ms_node(d, vsn).name = qn;
    return vsn;
}

ms_demangle_untyped_variable :: (d: *Msd, m: *string, variable_name: string) -> s32 {
    ni := ms_synthesize_named_identifier(d, variable_name);
    qn := ms_demangle_name_scope_chain(d, m, ni);
    vsn := ms_new(d, .VARIABLE_SYMBOL);
    ms_node(d, vsn).name = qn;
    if ms_consume_front(m, "8") return vsn;
    d.error = true;
    return MS_NONE;
}

ms_demangle_rtti_base_class_descriptor_node :: (d: *Msd, m: *string) -> s32 {
    rb := ms_new(d, .RTTI_BASE_CLASS_DESCRIPTOR);
    ms_node(d, rb).nv_offset = cast,trunc(u32) ms_demangle_unsigned(d, m);
    ms_node(d, rb).rtti_vbptr_offset = cast,trunc(s32) ms_demangle_signed(d, m);
    ms_node(d, rb).vbtable_offset = cast,trunc(u32) ms_demangle_unsigned(d, m);
    ms_node(d, rb).rtti_flags = cast,trunc(u32) ms_demangle_unsigned(d, m);
    if d.error return MS_NONE;
    vsn := ms_new(d, .VARIABLE_SYMBOL);
    qn := ms_demangle_name_scope_chain(d, m, rb);
    ms_node(d, vsn).name = qn;
    ms_consume_front_c(m, #char "8");
    return vsn;
}

ms_demangle_init_fini_stub :: (d: *Msd, m: *string, is_destructor: bool) -> s32 {
    dsin := ms_new(d, .DYNAMIC_STRUCTOR_IDENTIFIER);
    ms_node(d, dsin).is_destructor = is_destructor;
    is_known_static_data_member := false;
    if ms_consume_front_c(m, #char "?") is_known_static_data_member = true;
    symbol := ms_demangle_declarator(d, m);
    if d.error return MS_NONE;
    fsn := MS_NONE;
    if ms_node(d, symbol).kind == .VARIABLE_SYMBOL {
        ms_node(d, dsin).a = symbol;
        // older clangs omitted the leading ? and emitted a single trailing @
        at_count := ifx is_known_static_data_member then 2 else 1;
        for 1..at_count {
            if ms_consume_front_c(m, #char "@") continue;
            d.error = true;
            return MS_NONE;
        }
        fsn = ms_demangle_function_encoding(d, m);
        if fsn != MS_NONE { qn := ms_synthesize_qualified_name(d, dsin); ms_node(d, fsn).name = qn; }
    } else {
        if is_known_static_data_member { d.error = true; return MS_NONE; }
        fsn = symbol;
        ms_node(d, dsin).name = ms_node(d, symbol).name;
        qn := ms_synthesize_qualified_name(d, dsin);
        ms_node(d, fsn).name = qn;
    }
    return fsn;
}

ms_demangle_special_intrinsic :: (d: *Msd, m: *string) -> s32 {
    sik := ms_consume_special_intrinsic_kind(m);
    if #complete sik == {
      case .NONE; return MS_NONE;
      case .STRING_LITERAL_SYMBOL; return ms_demangle_string_literal(d, m);
      case .VFTABLE; #through; case .VBTABLE; #through; case .LOCAL_VFTABLE; #through; case .RTTI_COMPLETE_OBJ_LOCATOR;
        return ms_demangle_special_table_symbol_node(d, m, sik);
      case .VCALL_THUNK; return ms_demangle_vcall_thunk_node(d, m);
      case .LOCAL_STATIC_GUARD; return ms_demangle_local_static_guard(d, m, false);
      case .LOCAL_STATIC_THREAD_GUARD; return ms_demangle_local_static_guard(d, m, true);
      case .RTTI_TYPE_DESCRIPTOR;
        t := ms_demangle_type(d, m, .RESULT);
        if d.error {}
        else if !ms_consume_front(m, "@8") {}
        else if m.count != 0 {}
        else return ms_synthesize_type(d, t, "`RTTI Type Descriptor'");
      case .RTTI_BASE_CLASS_ARRAY; return ms_demangle_untyped_variable(d, m, "`RTTI Base Class Array'");
      case .RTTI_CLASS_HIERARCHY_DESCRIPTOR; return ms_demangle_untyped_variable(d, m, "`RTTI Class Hierarchy Descriptor'");
      case .RTTI_BASE_CLASS_DESCRIPTOR; return ms_demangle_rtti_base_class_descriptor_node(d, m);
      case .DYNAMIC_INITIALIZER; return ms_demangle_init_fini_stub(d, m, false);
      case .DYNAMIC_ATEXIT_DESTRUCTOR; return ms_demangle_init_fini_stub(d, m, true);
      case .TYPEOF; #through; case .UDT_RETURNING;   // not supported by LLVM either
      case .UNKNOWN; fatal("internal: demangle: SpecialIntrinsicKind::Unknown");
    }
    d.error = true;
    return MS_NONE;
}

Ms_Fic_Group :: enum u8 { BASIC; UNDER; DOUBLE_UNDER; }

ms_demangle_function_identifier_code :: (d: *Msd, m: *string) -> s32 {
    ms_advance(m, 1);   // '?'
    if m.count == 0 { d.error = true; return MS_NONE; }
    if ms_consume_front(m, "__") return ms_demangle_function_identifier_code_group(d, m, .DOUBLE_UNDER);
    if ms_consume_front(m, "_") return ms_demangle_function_identifier_code_group(d, m, .UNDER);
    return ms_demangle_function_identifier_code_group(d, m, .BASIC);
}

ms_translate_intrinsic_function_code :: (d: *Msd, ch: u8, group: Ms_Fic_Group) -> u8 {
    if !(ch >= #char "0" && ch <= #char "9") && !(ch >= #char "A" && ch <= #char "Z") { d.error = true; return MS_IFK_NONE; }
    index := ifx ch >= #char "0" && ch <= #char "9" then cast(s64) (ch - #char "0") else cast(s64) (ch - #char "A") + 10;
    if #complete group == {
      case .BASIC; return MS_IFK_BASIC[index];
      case .UNDER; return MS_IFK_UNDER[index];
      case .DOUBLE_UNDER; return MS_IFK_DOUBLE_UNDER[index];
    }
    return MS_IFK_NONE;
}

ms_intrinsic_function_identifier :: (d: *Msd, op: u8) -> s32 {
    n := ms_new(d, .INTRINSIC_FUNCTION_IDENTIFIER);
    ms_node(d, n).op = op;
    return n;
}

ms_demangle_function_identifier_code_group :: (d: *Msd, m: *string, group: Ms_Fic_Group) -> s32 {
    if m.count == 0 { d.error = true; return MS_NONE; }
    ch := m.*[0];
    ms_advance(m, 1);
    if #complete group == {
      case .BASIC;
        if ch == #char "0" || ch == #char "1" {
            n := ms_new(d, .STRUCTOR_IDENTIFIER);
            ms_node(d, n).is_destructor = ch == #char "1";
            return n;
        }
        if ch == #char "B" return ms_new(d, .CONVERSION_OPERATOR_IDENTIFIER);
        op := ms_translate_intrinsic_function_code(d, ch, group);
        return ms_intrinsic_function_identifier(d, op);
      case .UNDER;
        op := ms_translate_intrinsic_function_code(d, ch, group);
        return ms_intrinsic_function_identifier(d, op);
      case .DOUBLE_UNDER;
        if ch == #char "K" {
            n := ms_new(d, .LITERAL_OPERATOR_IDENTIFIER);
            s := ms_demangle_simple_string(d, m, false);
            ms_node(d, n).str = s;
            return n;
        }
        op := ms_translate_intrinsic_function_code(d, ch, group);
        return ms_intrinsic_function_identifier(d, op);
    }
    return MS_NONE;
}

ms_unqualified_identifier :: (d: *Msd, qn: s32) -> s32 {
    comps := ms_node(d, qn).a;
    nodes := ms_node(d, comps).nodes;
    return nodes[nodes.count - 1];
}

ms_demangle_encoded_symbol :: (d: *Msd, m: *string, name: s32) -> s32 {
    if m.count == 0 { d.error = true; return MS_NONE; }
    c := m.*[0];
    if c >= #char "0" && c <= #char "4" {
        sc := ms_demangle_variable_storage_class(m);
        return ms_demangle_variable_encoding(d, m, sc);
    }
    fsn := ms_demangle_function_encoding(d, m);
    uqn := ms_unqualified_identifier(d, name);
    if ms_node(d, uqn).kind == .CONVERSION_OPERATOR_IDENTIFIER {
        if fsn != MS_NONE ms_node(d, uqn).a = ms_node(d, ms_node(d, fsn).a).a;
    }
    return fsn;
}

ms_demangle_declarator :: (d: *Msd, m: *string) -> s32 {
    qn := ms_demangle_fully_qualified_symbol_name(d, m);
    if d.error return MS_NONE;
    symbol := ms_demangle_encoded_symbol(d, m, qn);
    if d.error return MS_NONE;
    ms_node(d, symbol).name = qn;
    uqn := ms_unqualified_identifier(d, qn);
    if ms_node(d, uqn).kind == .CONVERSION_OPERATOR_IDENTIFIER {
        if ms_node(d, uqn).a == MS_NONE { d.error = true; return MS_NONE; }
    }
    return symbol;
}

// ??@<32 characters>@, kept as is (plus a trailing ??_R4@ of a complete object locator)
ms_demangle_md5_name :: (d: *Msd, m: *string) -> s32 {
    md5_last := ms_find(m.*, #char "@", 3);
    if md5_last < 0 { d.error = true; return MS_NONE; }
    start := m.*;
    ms_advance(m, md5_last + 1);
    ms_consume_front(m, "??_R4@");
    md5 := slice(start, 0, start.count - m.count);
    s := ms_new(d, .MD5_SYMBOL);
    qn := ms_synthesize_qualified_name(d, ms_synthesize_named_identifier(d, md5));
    ms_node(d, s).name = qn;
    return s;
}

ms_demangle_typeinfo_name :: (d: *Msd, m: *string) -> s32 {
    ms_consume_front_c(m, #char ".");
    t := ms_demangle_type(d, m, .RESULT);
    if d.error || m.count != 0 { d.error = true; return MS_NONE; }
    return ms_synthesize_type(d, t, "`RTTI Type Descriptor Name'");
}

ms_parse :: (d: *Msd, m: *string) -> s32 {
    // typeinfo names (RTTI strings) start with '.'
    if ms_starts_with_c(m.*, #char ".") return ms_demangle_typeinfo_name(d, m);
    if ms_starts_with(m.*, "??@") return ms_demangle_md5_name(d, m);
    if !ms_starts_with_c(m.*, #char "?") { d.error = true; return MS_NONE; }
    ms_consume_front_c(m, #char "?");
    si := ms_demangle_special_intrinsic(d, m);
    if si != MS_NONE return si;
    return ms_demangle_declarator(d, m);
}

ms_demangle_variable_encoding :: (d: *Msd, m: *string, sc: Ms_Storage) -> s32 {
    vsn := ms_new(d, .VARIABLE_SYMBOL);
    t := ms_demangle_type(d, m, .DROP);
    ms_node(d, vsn).a = t;
    ms_node(d, vsn).sc = sc;
    if d.error return MS_NONE;
    if ms_node(d, t).kind == .POINTER_TYPE {
        ms_node(d, t).quals = ms_node(d, t).quals | ms_demangle_pointer_ext_qualifiers(m);
        extra_child_quals, _ := ms_demangle_qualifiers(d, m);
        if ms_node(d, t).b != MS_NONE ms_demangle_fully_qualified_type_name(d, m);   // the class back reference
        pointee := ms_node(d, t).a;
        ms_node(d, pointee).quals = ms_node(d, pointee).quals | extra_child_quals;
    } else {
        q, _ := ms_demangle_qualifiers(d, m);
        ms_node(d, t).quals = q;
    }
    return vsn;
}

// <number> ::= [?] <non-negative integer>; a decimal digit 0-9 is 1-10, otherwise hex digits A-P ending in @
ms_demangle_number :: (d: *Msd, m: *string) -> (u64, bool) {
    is_negative := ms_consume_front_c(m, #char "?");
    if ms_starts_with_digit(m.*) {
        ret := cast(u64) (m.*[0] - #char "0") + 1;
        ms_advance(m, 1);
        return ret, is_negative;
    }
    ret: u64 = 0;
    for i: 0..m.count - 1 {
        c := m.*[i];
        if c == #char "@" { ms_advance(m, i + 1); return ret, is_negative; }
        if #char "A" <= c && c <= #char "P" { ret = (ret << 4) + cast(u64) (c - #char "A"); continue; }
        break;
    }
    d.error = true;
    return 0, false;
}

ms_demangle_unsigned :: (d: *Msd, m: *string) -> u64 {
    n, neg := ms_demangle_number(d, m);
    if neg d.error = true;
    return n;
}

ms_demangle_signed :: (d: *Msd, m: *string) -> s64 {
    n, neg := ms_demangle_number(d, m);
    if n > 0x7FFF_FFFF_FFFF_FFFF d.error = true;
    i := cast,no_check(s64) n;
    return ifx neg then -i else i;
}

ms_memorize_string :: (d: *Msd, s: string) {
    if d.backrefs.names_count >= 10 return;
    for i: 0..d.backrefs.names_count - 1 if s == ms_node(d, d.backrefs.names[i]).str return;
    n := ms_new(d, .NAMED_IDENTIFIER);
    ms_node(d, n).str = s;
    d.backrefs.names[d.backrefs.names_count] = n;
    d.backrefs.names_count += 1;
}

ms_demangle_back_ref_name :: (d: *Msd, m: *string) -> s32 {
    i := cast(s64) (m.*[0] - #char "0");
    if i >= d.backrefs.names_count { d.error = true; return MS_NONE; }
    ms_advance(m, 1);
    return d.backrefs.names[i];
}

ms_memorize_identifier :: (d: *Msd, identifier: s32) {
    ob: [..] u8; ob.allocator = temp;
    ms_output(d, *ob, identifier, MSOF_DEFAULT);
    s: string; s.data = ob.data; s.count = ob.count;
    ms_memorize_string(d, s);
}

MS_NBB_NONE :: 0; MS_NBB_TEMPLATE :: 1; MS_NBB_SIMPLE :: 2;

ms_demangle_template_instantiation_name :: (d: *Msd, m: *string, nbb: s64) -> s32 {
    ms_consume_front(m, "?$");
    outer := d.backrefs;
    d.backrefs = .{};
    identifier := ms_demangle_unqualified_symbol_name(d, m, MS_NBB_SIMPLE);
    if !d.error {
        tp := ms_demangle_template_parameter_list(d, m);
        ms_node(d, identifier).tparams = tp;
    }
    d.backrefs = outer;
    if d.error return MS_NONE;
    if nbb & MS_NBB_TEMPLATE {
        // structors and conversion operators need context to print: they are not remembered
        k := ms_node(d, identifier).kind;
        if k == .CONVERSION_OPERATOR_IDENTIFIER || k == .STRUCTOR_IDENTIFIER { d.error = true; return MS_NONE; }
        ms_memorize_identifier(d, identifier);
    }
    return identifier;
}

ms_demangle_simple_name :: (d: *Msd, m: *string, memorize: bool) -> s32 {
    s := ms_demangle_simple_string(d, m, memorize);
    if d.error return MS_NONE;
    n := ms_new(d, .NAMED_IDENTIFIER);
    ms_node(d, n).str = s;
    return n;
}

ms_is_rebased_hex_digit :: (c: u8) -> bool { return c >= #char "A" && c <= #char "P"; }
ms_rebased_hex_digit_to_number :: (c: u8) -> u8 { return ifx c <= #char "J" then c - #char "A" else 10 + c - #char "K"; }

ms_demangle_char_literal :: (d: *Msd, m: *string) -> u8 {
    if !ms_starts_with_c(m.*, #char "?") return ms_front(m);
    ms_advance(m, 1);
    if m.count == 0 { d.error = true; return 0; }
    if ms_consume_front_c(m, #char "$") {
        if m.count < 2 { d.error = true; return 0; }
        n0 := m.*[0]; n1 := m.*[1];
        if !ms_is_rebased_hex_digit(n0) || !ms_is_rebased_hex_digit(n1) { d.error = true; return 0; }
        c1 := ms_rebased_hex_digit_to_number(n0);
        c2 := ms_rebased_hex_digit_to_number(n1);
        ms_advance(m, 2);
        return (c1 << 4) | c2;
    }
    if ms_starts_with_digit(m.*) {
        LOOKUP :: ",/\\:. \n\t'-";
        c := LOOKUP[m.*[0] - #char "0"];
        ms_advance(m, 1);
        return c;
    }
    if m.*[0] >= #char "a" && m.*[0] <= #char "z" {
        c := 0xE1 + (m.*[0] - #char "a");
        ms_advance(m, 1);
        return c;
    }
    if m.*[0] >= #char "A" && m.*[0] <= #char "Z" {
        c := 0xC1 + (m.*[0] - #char "A");
        ms_advance(m, 1);
        return c;
    }
    d.error = true;
    return 0;
}

ms_demangle_wchar_literal :: (d: *Msd, m: *string) -> u32 {
    c1 := ms_demangle_char_literal(d, m);
    if d.error || m.count == 0 { d.error = true; return 0; }
    c2 := ms_demangle_char_literal(d, m);
    if d.error { d.error = true; return 0; }
    w1 := cast(u32) c1; w2 := cast(u32) c2;
    return (w1 << 8) | w2;
}

ms_output_hex :: (ob: *[..] u8, c_in: u32) {
    c := c_in;
    buf: [17] u8;
    pos := 15;
    while c != 0 {
        for 1..2 {
            dg := cast(u8) (c % 16);
            buf[pos] = ifx dg < 10 then #char "0" + dg else #char "A" + dg - 10;
            pos -= 1;
            c /= 16;
        }
    }
    buf[pos] = #char "x"; pos -= 1;
    buf[pos] = #char "\\"; pos -= 1;
    for i: pos + 1..15 array_add(ob, buf[i]);
}

ms_output_escaped_char :: (ob: *[..] u8, c: u32) {
    if c == {
      case 0; ms_put(ob, "\\0"); return;
      case #char "'"; ms_put(ob, "\\'"); return;
      case #char "\""; ms_put(ob, "\\\""); return;
      case #char "\\"; ms_put(ob, "\\\\"); return;
      case 7; ms_put(ob, "\\a"); return;
      case 8; ms_put(ob, "\\b"); return;
      case 12; ms_put(ob, "\\f"); return;
      case 10; ms_put(ob, "\\n"); return;
      case 13; ms_put(ob, "\\r"); return;
      case 9; ms_put(ob, "\\t"); return;
      case 11; ms_put(ob, "\\v"); return;
    }
    if c > 0x1F && c < 0x7F { array_add(ob, cast(u8) c); return; }
    ms_output_hex(ob, c);
}

ms_count_trailing_null_bytes :: (bytes: [] u8, length_in: s64) -> u32 {
    length := length_in;
    count: u32 = 0;
    while length > 0 && bytes[length - 1] == 0 { length -= 1; count += 1; }
    return count;
}

ms_count_embedded_nulls :: (bytes: [] u8, length: s64) -> u32 {
    r: u32 = 0;
    for i: 0..length - 1 if bytes[i] == 0 r += 1;
    return r;
}

// a guess from the byte count and the embedded / trailing NULs
ms_guess_char_byte_size :: (bytes: [] u8, num_chars: u32, num_bytes: u64) -> u32 {
    if num_bytes % 2 == 1 return 1;
    if num_bytes < 32 {
        trailing := ms_count_trailing_null_bytes(bytes, num_chars);
        if trailing >= 4 && num_bytes % 4 == 0 return 4;
        if trailing >= 2 return 2;
        return 1;
    }
    nulls := ms_count_embedded_nulls(bytes, num_chars);
    if nulls >= 2 * num_chars / 3 && num_bytes % 4 == 0 return 4;
    if nulls >= num_chars / 3 return 2;
    return 1;
}

ms_decode_multi_byte_char :: (bytes: [] u8, char_index: u32, char_bytes: u32) -> u32 {
    offset := char_index * char_bytes;
    r: u32 = 0;
    for i: 0..char_bytes - 1 { b := cast(u32) bytes[offset + i]; r |= b << (8 * i); }
    return r;
}

ms_demangle_vcall_thunk_node :: (d: *Msd, m: *string) -> s32 {
    fsn := ms_new(d, .FUNCTION_SYMBOL);
    vtin := ms_new(d, .VCALL_THUNK_IDENTIFIER);
    sig := ms_new(d, .THUNK_SIGNATURE);
    ms_node(d, fsn).a = sig;
    ms_node(d, sig).func_class = MSFC_NO_PARAMETER_LIST;
    qn := ms_demangle_name_scope_chain(d, m, vtin);
    ms_node(d, fsn).name = qn;
    if !d.error d.error = !ms_consume_front(m, "$B");
    if !d.error ms_node(d, vtin).value = ms_demangle_unsigned(d, m);
    if !d.error d.error = !ms_consume_front_c(m, #char "A");
    if !d.error ms_node(d, sig).call_conv = ms_demangle_calling_convention(d, m);
    return ifx d.error then MS_NONE else fsn;
}

// ??_C@_<char type><size><crc>@<chars>@
ms_demangle_string_literal :: (d: *Msd, m: *string) -> s32 {
    ob: [..] u8; ob.allocator = temp;
    result := ms_new(d, .ENCODED_STRING_LITERAL);
    fail :: () #expand { `d.error = true; `return MS_NONE; }
    if !ms_consume_front(m, "@_") fail();
    if m.count == 0 fail();
    f := ms_front(m);
    is_wchar := false;
    if f == #char "1" is_wchar = true;
    else if f != #char "0" fail();
    string_byte_size, is_negative := ms_demangle_number(d, m);
    if d.error || is_negative || string_byte_size < cast(u64) (ifx is_wchar then 2 else 1) fail();
    crc_end := ms_find(m.*, #char "@");
    if crc_end < 0 fail();
    ms_advance(m, crc_end + 1);
    if m.count == 0 fail();
    if is_wchar {
        ms_node(d, result).char_kind = .WCHAR;
        if string_byte_size > 64 ms_node(d, result).is_truncated = true;
        while !ms_consume_front_c(m, #char "@") {
            if string_byte_size % 2 != 0 fail();
            if string_byte_size == 0 fail();
            if m.count < 2 fail();
            w := ms_demangle_wchar_literal(d, m);
            if string_byte_size != 2 || ms_node(d, result).is_truncated ms_output_escaped_char(*ob, w);
            string_byte_size -= 2;
            if d.error fail();
        }
    } else {
        MAX_STRING_BYTE_LENGTH :: 32 * 4;
        bytes: [MAX_STRING_BYTE_LENGTH] u8;
        decoded: u32 = 0;
        while !ms_consume_front_c(m, #char "@") {
            if m.count < 1 || decoded >= MAX_STRING_BYTE_LENGTH fail();
            bytes[decoded] = ms_demangle_char_literal(d, m);
            decoded += 1;
        }
        if string_byte_size > decoded ms_node(d, result).is_truncated = true;
        char_bytes := ms_guess_char_byte_size(bytes, decoded, string_byte_size);
        if char_bytes == {
          case 1; ms_node(d, result).char_kind = .CHAR;
          case 2; ms_node(d, result).char_kind = .CHAR16;
          case 4; ms_node(d, result).char_kind = .CHAR32;
        }
        num_chars := decoded / char_bytes;
        for ci: 0..cast(s64) num_chars - 1 {
            next := ms_decode_multi_byte_char(bytes, cast(u32) ci, char_bytes);
            if ci + 1 < cast(s64) num_chars || ms_node(d, result).is_truncated ms_output_escaped_char(*ob, next);
        }
    }
    s: string; s.data = ob.data; s.count = ob.count;
    ms_node(d, result).str = s;
    return result;
}

ms_demangle_simple_string :: (d: *Msd, m: *string, memorize: bool) -> string {
    for i: 0..m.count - 1 {
        if m.*[i] != #char "@" continue;
        if i == 0 break;
        s := slice(m.*, 0, i);
        ms_advance(m, i + 1);
        if memorize ms_memorize_string(d, s);
        return s;
    }
    d.error = true;
    return "";
}

ms_demangle_anonymous_namespace_name :: (d: *Msd, m: *string) -> s32 {
    ms_consume_front(m, "?A");
    n := ms_new(d, .NAMED_IDENTIFIER);
    ms_node(d, n).str = "`anonymous namespace'";
    e := ms_find(m.*, #char "@");
    if e < 0 { d.error = true; return MS_NONE; }
    ms_memorize_string(d, slice(m.*, 0, e));
    ms_advance(m, e + 1);
    return n;
}

ms_demangle_locally_scoped_name_piece :: (d: *Msd, m: *string) -> s32 {
    identifier := ms_new(d, .NAMED_IDENTIFIER);
    ms_consume_front_c(m, #char "?");
    number, _ := ms_demangle_number(d, m);
    ms_consume_front_c(m, #char "?");
    scope := ms_parse(d, m);
    if d.error return MS_NONE;
    ob: [..] u8; ob.allocator = temp;
    array_add(*ob, #char "`");
    ms_output(d, *ob, scope, MSOF_DEFAULT);
    array_add(*ob, #char "'");
    ms_put(*ob, "::`"); ms_put(*ob, tprint("%", number)); array_add(*ob, #char "'");
    s: string; s.data = ob.data; s.count = ob.count;
    ms_node(d, identifier).str = s;
    return identifier;
}

ms_demangle_fully_qualified_type_name :: (d: *Msd, m: *string) -> s32 {
    identifier := ms_demangle_unqualified_type_name(d, m, true);
    if d.error return MS_NONE;
    qn := ms_demangle_name_scope_chain(d, m, identifier);
    if d.error return MS_NONE;
    return qn;
}

ms_demangle_fully_qualified_symbol_name :: (d: *Msd, m: *string) -> s32 {
    identifier := ms_demangle_unqualified_symbol_name(d, m, MS_NBB_SIMPLE);
    if d.error return MS_NONE;
    qn := ms_demangle_name_scope_chain(d, m, identifier);
    if d.error return MS_NONE;
    if ms_node(d, identifier).kind == .STRUCTOR_IDENTIFIER {
        comps := ms_node(d, ms_node(d, qn).a).nodes;
        if comps.count < 2 { d.error = true; return MS_NONE; }
        ms_node(d, identifier).a = comps[comps.count - 2];
    }
    return qn;
}

ms_demangle_unqualified_type_name :: (d: *Msd, m: *string, memorize: bool) -> s32 {
    if ms_starts_with_digit(m.*) return ms_demangle_back_ref_name(d, m);
    if ms_starts_with(m.*, "?$") return ms_demangle_template_instantiation_name(d, m, MS_NBB_TEMPLATE);
    return ms_demangle_simple_name(d, m, memorize);
}

ms_demangle_unqualified_symbol_name :: (d: *Msd, m: *string, nbb: s64) -> s32 {
    if ms_starts_with_digit(m.*) return ms_demangle_back_ref_name(d, m);
    if ms_starts_with(m.*, "?$") return ms_demangle_template_instantiation_name(d, m, nbb);
    if ms_starts_with_c(m.*, #char "?") return ms_demangle_function_identifier_code(d, m);
    return ms_demangle_simple_name(d, m, (nbb & MS_NBB_SIMPLE) != 0);
}

ms_demangle_name_scope_piece :: (d: *Msd, m: *string) -> s32 {
    if ms_starts_with_digit(m.*) return ms_demangle_back_ref_name(d, m);
    if ms_starts_with(m.*, "?$") return ms_demangle_template_instantiation_name(d, m, MS_NBB_TEMPLATE);
    if ms_starts_with(m.*, "?A") return ms_demangle_anonymous_namespace_name(d, m);
    if ms_starts_with_local_scope_pattern(m.*) return ms_demangle_locally_scoped_name_piece(d, m);
    return ms_demangle_simple_name(d, m, true);
}

// the scope pieces come innermost first: the components are collected in reverse
ms_demangle_name_scope_chain :: (d: *Msd, m: *string, unqualified_name: s32) -> s32 {
    rev: [..] s32; rev.allocator = temp;
    array_add(*rev, unqualified_name);
    while !ms_consume_front(m, "@") {
        if m.count == 0 { d.error = true; return MS_NONE; }
        elem := ms_demangle_name_scope_piece(d, m);
        if d.error return MS_NONE;
        array_add(*rev, elem);
    }
    qn := ms_new(d, .QUALIFIED_NAME);
    comps := ms_new(d, .NODE_ARRAY);
    for < rev array_add(*ms_node(d, comps).nodes, it);
    ms_node(d, qn).a = comps;
    return qn;
}

ms_demangle_function_class :: (d: *Msd, m: *string) -> u16 {
    f := ms_front(m);
    if f == {
      case #char "9"; return MSFC_EXTERN_C | MSFC_NO_PARAMETER_LIST;
      case #char "A"; return MSFC_PRIVATE;
      case #char "B"; return MSFC_PRIVATE | MSFC_FAR;
      case #char "C"; return MSFC_PRIVATE | MSFC_STATIC;
      case #char "D"; return MSFC_PRIVATE | MSFC_STATIC | MSFC_FAR;
      case #char "E"; return MSFC_PRIVATE | MSFC_VIRTUAL;
      case #char "F"; return MSFC_PRIVATE | MSFC_VIRTUAL | MSFC_FAR;
      case #char "G"; return MSFC_PRIVATE | MSFC_STATIC_THIS_ADJUST;
      case #char "H"; return MSFC_PRIVATE | MSFC_STATIC_THIS_ADJUST | MSFC_FAR;
      case #char "I"; return MSFC_PROTECTED;
      case #char "J"; return MSFC_PROTECTED | MSFC_FAR;
      case #char "K"; return MSFC_PROTECTED | MSFC_STATIC;
      case #char "L"; return MSFC_PROTECTED | MSFC_STATIC | MSFC_FAR;
      case #char "M"; return MSFC_PROTECTED | MSFC_VIRTUAL;
      case #char "N"; return MSFC_PROTECTED | MSFC_VIRTUAL | MSFC_FAR;
      case #char "O"; return MSFC_PROTECTED | MSFC_VIRTUAL | MSFC_STATIC_THIS_ADJUST;
      case #char "P"; return MSFC_PROTECTED | MSFC_VIRTUAL | MSFC_STATIC_THIS_ADJUST | MSFC_FAR;
      case #char "Q"; return MSFC_PUBLIC;
      case #char "R"; return MSFC_PUBLIC | MSFC_FAR;
      case #char "S"; return MSFC_PUBLIC | MSFC_STATIC;
      case #char "T"; return MSFC_PUBLIC | MSFC_STATIC | MSFC_FAR;
      case #char "U"; return MSFC_PUBLIC | MSFC_VIRTUAL;
      case #char "V"; return MSFC_PUBLIC | MSFC_VIRTUAL | MSFC_FAR;
      case #char "W"; return MSFC_PUBLIC | MSFC_VIRTUAL | MSFC_STATIC_THIS_ADJUST;
      case #char "X"; return MSFC_PUBLIC | MSFC_VIRTUAL | MSFC_STATIC_THIS_ADJUST | MSFC_FAR;
      case #char "Y"; return MSFC_GLOBAL;
      case #char "Z"; return MSFC_GLOBAL | MSFC_FAR;
      case #char "$";
        vflag := MSFC_VIRTUAL_THIS_ADJUST;
        if ms_consume_front_c(m, #char "R") vflag |= MSFC_VIRTUAL_THIS_ADJUST_EX;
        if m.count == 0 { d.error = true; return MSFC_PUBLIC; }
        f2 := ms_front(m);
        if f2 == {
          case #char "0"; return MSFC_PRIVATE | MSFC_VIRTUAL | vflag;
          case #char "1"; return MSFC_PRIVATE | MSFC_VIRTUAL | vflag | MSFC_FAR;
          case #char "2"; return MSFC_PROTECTED | MSFC_VIRTUAL | vflag;
          case #char "3"; return MSFC_PROTECTED | MSFC_VIRTUAL | vflag | MSFC_FAR;
          case #char "4"; return MSFC_PUBLIC | MSFC_VIRTUAL | vflag;
          case #char "5"; return MSFC_PUBLIC | MSFC_VIRTUAL | vflag | MSFC_FAR;
        }
    }
    d.error = true;
    return MSFC_PUBLIC;
}

ms_demangle_calling_convention :: (d: *Msd, m: *string) -> Ms_Cc {
    if m.count == 0 { d.error = true; return .NONE; }
    f := ms_front(m);
    if f == {
      case #char "A"; #through; case #char "B"; return .CDECL;
      case #char "C"; #through; case #char "D"; return .PASCAL;
      case #char "E"; #through; case #char "F"; return .THISCALL;
      case #char "G"; #through; case #char "H"; return .STDCALL;
      case #char "I"; #through; case #char "J"; return .FASTCALL;
      case #char "M"; #through; case #char "N"; return .CLRCALL;
      case #char "O"; #through; case #char "P"; return .EABI;
      case #char "Q"; return .VECTORCALL;
      case #char "S"; return .SWIFT;
      case #char "W"; return .SWIFT_ASYNC;
    }
    return .NONE;
}

ms_demangle_variable_storage_class :: (m: *string) -> Ms_Storage {
    f := ms_front(m);
    if f == {
      case #char "0"; return .PRIVATE_STATIC;
      case #char "1"; return .PROTECTED_STATIC;
      case #char "2"; return .PUBLIC_STATIC;
      case #char "3"; return .GLOBAL;
      case #char "4"; return .FUNCTION_LOCAL_STATIC;
    }
    fatal("internal: demangle: demangleVariableStorageClass");
    return .NONE;
}

ms_demangle_qualifiers :: (d: *Msd, m: *string) -> (u8, bool) {
    if m.count == 0 { d.error = true; return MSQ_NONE, false; }
    f := ms_front(m);
    if f == {
      // member qualifiers
      case #char "Q"; return MSQ_NONE, true;
      case #char "R"; return MSQ_CONST, true;
      case #char "S"; return MSQ_VOLATILE, true;
      case #char "T"; return MSQ_CONST | MSQ_VOLATILE, true;
      // non-member qualifiers
      case #char "A"; return MSQ_NONE, false;
      case #char "B"; return MSQ_CONST, false;
      case #char "C"; return MSQ_VOLATILE, false;
      case #char "D"; return MSQ_CONST | MSQ_VOLATILE, false;
    }
    d.error = true;
    return MSQ_NONE, false;
}

Ms_Qmm :: enum u8 { DROP; MANGLE; RESULT; }   // QualifierMangleMode

ms_demangle_type :: (d: *Msd, m: *string, qmm: Ms_Qmm) -> s32 {
    quals := MSQ_NONE;
    if qmm == .MANGLE {
        quals = ms_demangle_qualifiers(d, m);
    } else if qmm == .RESULT {
        if ms_consume_front_c(m, #char "?") quals = ms_demangle_qualifiers(d, m);
    }
    if m.count == 0 { d.error = true; return MS_NONE; }
    ty := MS_NONE;
    if ms_is_tag_type(m.*) ty = ms_demangle_class_type(d, m);
    else if ms_is_pointer_type(m.*) {
        if ms_is_member_pointer(d, m.*, *d.error) ty = ms_demangle_member_pointer_type(d, m);
        else if !d.error ty = ms_demangle_pointer_type(d, m);
        else return MS_NONE;
    } else if ms_is_array_type(m.*) ty = ms_demangle_array_type(d, m);
    else if ms_is_function_type(m.*) {
        if ms_consume_front(m, "$$A8@@") ty = ms_demangle_function_type(d, m, true);
        else { ms_consume_front(m, "$$A6"); ty = ms_demangle_function_type(d, m, false); }
    } else if ms_is_custom_type(m.*) {
        ty = ms_demangle_custom_type(d, m);
    } else {
        ty = ms_demangle_primitive_type(d, m);
    }
    if ty == MS_NONE || d.error return ty;
    ms_node(d, ty).quals |= quals;
    return ty;
}

ms_demangle_throw_specification :: (d: *Msd, m: *string) -> bool {
    if ms_consume_front(m, "_E") return true;
    if ms_consume_front_c(m, #char "Z") return false;
    d.error = true;
    return false;
}

ms_demangle_function_type :: (d: *Msd, m: *string, has_this_quals: bool) -> s32 {
    fty := ms_new(d, .FUNCTION_SIGNATURE);
    if has_this_quals {
        ms_node(d, fty).quals = ms_demangle_pointer_ext_qualifiers(m);
        ms_node(d, fty).ref_qual = ms_demangle_function_ref_qualifier(m);
        q := ms_demangle_qualifiers(d, m);
        ms_node(d, fty).quals |= q;
    }
    ms_node(d, fty).call_conv = ms_demangle_calling_convention(d, m);
    // structors have no return type
    is_structor := ms_consume_front_c(m, #char "@");
    if !is_structor {
        rt := ms_demangle_type(d, m, .RESULT);
        ms_node(d, fty).a = rt;
    }
    variadic := false;
    params := ms_demangle_function_parameter_list(d, m, *variadic);
    ms_node(d, fty).b = params;
    ms_node(d, fty).is_variadic = variadic;
    noexc := ms_demangle_throw_specification(d, m);
    ms_node(d, fty).is_noexcept = noexc;
    return fty;
}

ms_demangle_function_encoding :: (d: *Msd, m: *string) -> s32 {
    extra_flags := MSFC_NONE;
    if ms_consume_front(m, "$$J0") extra_flags = MSFC_EXTERN_C;
    if m.count == 0 { d.error = true; return MS_NONE; }
    fc := ms_demangle_function_class(d, m);
    fc = extra_flags | fc;
    fsn := MS_NONE;
    ttn := MS_NONE;
    if fc & MSFC_STATIC_THIS_ADJUST {
        ttn = ms_new(d, .THUNK_SIGNATURE);
        ms_node(d, ttn).static_offset = cast,trunc(u32) ms_demangle_signed(d, m);
    } else if fc & MSFC_VIRTUAL_THIS_ADJUST {
        ttn = ms_new(d, .THUNK_SIGNATURE);
        if fc & MSFC_VIRTUAL_THIS_ADJUST_EX {
            ms_node(d, ttn).vbptr_offset = cast,trunc(s32) ms_demangle_signed(d, m);
            ms_node(d, ttn).vboffset_offset = cast,trunc(s32) ms_demangle_signed(d, m);
        }
        ms_node(d, ttn).vtordisp_offset = cast,trunc(s32) ms_demangle_signed(d, m);
        ms_node(d, ttn).static_offset = cast,trunc(u32) ms_demangle_signed(d, m);
    }
    if fc & MSFC_NO_PARAMETER_LIST {
        // a global variable that is a function pointer, e.g. extern "C"
        fsn = ms_new(d, .FUNCTION_SIGNATURE);
    } else {
        has_this_quals := !(fc & (MSFC_GLOBAL | MSFC_STATIC));
        fsn = ms_demangle_function_type(d, m, has_this_quals);
    }
    if d.error return MS_NONE;
    if ttn != MS_NONE {
        // *static_cast<FunctionSignatureNode *>(TTN) = *FSN: the FunctionSignatureNode part is copied
        src := ms_node(d, fsn);
        dst := ms_node(d, ttn);
        dst.quals = src.quals; dst.affinity = src.affinity; dst.call_conv = src.call_conv;
        dst.func_class = src.func_class; dst.ref_qual = src.ref_qual; dst.a = src.a; dst.is_variadic = src.is_variadic;
        dst.b = src.b; dst.is_noexcept = src.is_noexcept;
        fsn = ttn;
    }
    ms_node(d, fsn).func_class = fc;
    symbol := ms_new(d, .FUNCTION_SYMBOL);
    ms_node(d, symbol).a = fsn;
    return symbol;
}

ms_demangle_custom_type :: (d: *Msd, m: *string) -> s32 {
    ms_advance(m, 1);   // '?'
    ctn := ms_new(d, .CUSTOM);
    id := ms_demangle_unqualified_type_name(d, m, true);
    ms_node(d, ctn).a = id;
    if !ms_consume_front_c(m, #char "@") d.error = true;
    if d.error return MS_NONE;
    return ctn;
}

ms_primitive :: (d: *Msd, k: Ms_Prim) -> s32 { n := ms_new(d, .PRIMITIVE_TYPE); ms_node(d, n).prim = k; return n; }

ms_demangle_primitive_type :: (d: *Msd, m: *string) -> s32 {
    if ms_consume_front(m, "$$T") return ms_primitive(d, .NULLPTR);
    f := ms_front(m);
    if f == {
      case #char "X"; return ms_primitive(d, .VOID);
      case #char "D"; return ms_primitive(d, .CHAR);
      case #char "C"; return ms_primitive(d, .SCHAR);
      case #char "E"; return ms_primitive(d, .UCHAR);
      case #char "F"; return ms_primitive(d, .SHORT);
      case #char "G"; return ms_primitive(d, .USHORT);
      case #char "H"; return ms_primitive(d, .INT);
      case #char "I"; return ms_primitive(d, .UINT);
      case #char "J"; return ms_primitive(d, .LONG);
      case #char "K"; return ms_primitive(d, .ULONG);
      case #char "M"; return ms_primitive(d, .FLOAT);
      case #char "N"; return ms_primitive(d, .DOUBLE);
      case #char "O"; return ms_primitive(d, .LDOUBLE);
      case #char "_";
        if m.count == 0 { d.error = true; return MS_NONE; }
        f2 := ms_front(m);
        if f2 == {
          case #char "N"; return ms_primitive(d, .BOOL);
          case #char "J"; return ms_primitive(d, .INT64);
          case #char "K"; return ms_primitive(d, .UINT64);
          case #char "W"; return ms_primitive(d, .WCHAR);
          case #char "Q"; return ms_primitive(d, .CHAR8);
          case #char "S"; return ms_primitive(d, .CHAR16);
          case #char "U"; return ms_primitive(d, .CHAR32);
          case #char "P"; return ms_primitive(d, .AUTO);
          case #char "T"; return ms_primitive(d, .DECLTYPE_AUTO);
        }
    }
    d.error = true;
    return MS_NONE;
}

ms_demangle_class_type :: (d: *Msd, m: *string) -> s32 {
    tt := MS_NONE;
    f := ms_front(m);
    if f == {
      case #char "T"; tt = ms_new(d, .TAG_TYPE); ms_node(d, tt).tag = .UNION;
      case #char "U"; tt = ms_new(d, .TAG_TYPE); ms_node(d, tt).tag = .STRUCT;
      case #char "V"; tt = ms_new(d, .TAG_TYPE); ms_node(d, tt).tag = .CLASS;
      case #char "W";
        if !ms_consume_front_c(m, #char "4") { d.error = true; return MS_NONE; }
        tt = ms_new(d, .TAG_TYPE); ms_node(d, tt).tag = .ENUM;
      case; fatal("internal: demangle: demangleClassType of a non-tag type");
    }
    qn := ms_demangle_fully_qualified_type_name(d, m);
    ms_node(d, tt).a = qn;
    return tt;
}

// <pointer-type> ::= E? <pointer-cvr-qualifiers> <ext-qualifiers> <type>
ms_demangle_pointer_type :: (d: *Msd, m: *string) -> s32 {
    pointer := ms_new(d, .POINTER_TYPE);
    q, aff := ms_demangle_pointer_cv_qualifiers(m);
    ms_node(d, pointer).quals = q; ms_node(d, pointer).affinity = aff;
    if ms_consume_front(m, "6") {
        ft := ms_demangle_function_type(d, m, false);
        ms_node(d, pointer).a = ft;
        return pointer;
    }
    ext := ms_demangle_pointer_ext_qualifiers(m);
    ms_node(d, pointer).quals |= ext;
    paq := ms_create_pointer_auth_qualifier(d, m);
    ms_node(d, pointer).c = paq;
    pointee := ms_demangle_type(d, m, .MANGLE);
    ms_node(d, pointer).a = pointee;
    return pointer;
}

ms_demangle_member_pointer_type :: (d: *Msd, m: *string) -> s32 {
    pointer := ms_new(d, .POINTER_TYPE);
    q, aff := ms_demangle_pointer_cv_qualifiers(m);
    ms_node(d, pointer).quals = q; ms_node(d, pointer).affinity = aff;
    ext := ms_demangle_pointer_ext_qualifiers(m);
    ms_node(d, pointer).quals |= ext;
    // 8 is a member function pointer
    if ms_consume_front(m, "8") {
        cp := ms_demangle_fully_qualified_type_name(d, m);
        ms_node(d, pointer).b = cp;
        ft := ms_demangle_function_type(d, m, true);
        ms_node(d, pointer).a = ft;
    } else {
        pointee_quals, _ := ms_demangle_qualifiers(d, m);
        cp := ms_demangle_fully_qualified_type_name(d, m);
        ms_node(d, pointer).b = cp;
        pointee := ms_demangle_type(d, m, .DROP);
        ms_node(d, pointer).a = pointee;
        if pointee != MS_NONE ms_node(d, pointee).quals = pointee_quals;
    }
    return pointer;
}

ms_demangle_pointer_ext_qualifiers :: (m: *string) -> u8 {
    quals := MSQ_NONE;
    if ms_consume_front_c(m, #char "E") quals |= MSQ_POINTER64;
    if ms_consume_front_c(m, #char "I") quals |= MSQ_RESTRICT;
    if ms_consume_front_c(m, #char "F") quals |= MSQ_UNALIGNED;
    return quals;
}

ms_demangle_pointer_auth_qualifier :: (d: *Msd, m: *string) -> (bool, [3] u64) {
    vals: [3] u64;
    if !ms_consume_front(m, "__ptrauth") return false, vals;
    for i: 0..2 {
        v, neg := ms_demangle_number(d, m);
        if neg return false, vals;
        vals[i] = v;
    }
    return true, vals;
}

ms_create_pointer_auth_qualifier :: (d: *Msd, m: *string) -> s32 {
    ok, vals := ms_demangle_pointer_auth_qualifier(d, m);
    if !ok return MS_NONE;
    paq := ms_new(d, .POINTER_AUTH_QUALIFIER);
    arr := ms_new(d, .NODE_ARRAY);
    ms_node(d, paq).a = arr;
    for i: 0..2 {
        il := ms_new(d, .INTEGER_LITERAL);
        ms_node(d, il).value = vals[i];
        array_add(*ms_node(d, arr).nodes, il);
    }
    return paq;
}

ms_demangle_array_type :: (d: *Msd, m: *string) -> s32 {
    ms_advance(m, 1);   // 'Y'
    rank, is_negative := ms_demangle_number(d, m);
    if is_negative || rank == 0 { d.error = true; return MS_NONE; }
    aty := ms_new(d, .ARRAY_TYPE);
    dims: [..] s32; dims.allocator = temp;
    for i: 0..rank - 1 {
        dim, neg := ms_demangle_number(d, m);
        if d.error || neg { d.error = true; return MS_NONE; }
        il := ms_new(d, .INTEGER_LITERAL);
        ms_node(d, il).value = dim; ms_node(d, il).is_negative = neg;
        array_add(*dims, il);
    }
    na := ms_node_array(d, dims);
    ms_node(d, aty).b = na;
    if ms_consume_front(m, "$$C") {
        q, is_member := ms_demangle_qualifiers(d, m);
        ms_node(d, aty).quals = q;
        if is_member { d.error = true; return MS_NONE; }
    }
    et := ms_demangle_type(d, m, .DROP);
    ms_node(d, aty).a = et;
    return aty;
}

// <arg-list> ::= X (void) | <type>+ @ | <type>+ Z (variadic); a back reference 0-9 names a multi-character type
ms_demangle_function_parameter_list :: (d: *Msd, m: *string, is_variadic: *bool) -> s32 {
    if ms_consume_front_c(m, #char "X") return MS_NONE;
    list: [..] s32; list.allocator = temp;
    while !d.error && !ms_starts_with_c(m.*, #char "@") && !ms_starts_with_c(m.*, #char "Z") {
        if ms_starts_with_digit(m.*) {
            n := cast(s64) (m.*[0] - #char "0");
            if n >= d.backrefs.function_param_count { d.error = true; return MS_NONE; }
            ms_advance(m, 1);
            array_add(*list, d.backrefs.function_params[n]);
            continue;
        }
        old_size := m.count;
        tn := ms_demangle_type(d, m, .DROP);
        if tn == MS_NONE || d.error return MS_NONE;
        array_add(*list, tn);
        chars_consumed := old_size - m.count;
        // single-letter types are not remembered
        if d.backrefs.function_param_count <= 9 && chars_consumed > 1 {
            d.backrefs.function_params[d.backrefs.function_param_count] = tn;
            d.backrefs.function_param_count += 1;
        }
    }
    if d.error return MS_NONE;
    na := ms_node_array(d, list);
    if ms_consume_front_c(m, #char "@") return na;
    if ms_consume_front_c(m, #char "Z") { is_variadic.* = true; return na; }
    // the loop ends at '@' or 'Z' unless the name ran out: LLVM's DEMANGLE_UNREACHABLE
    fatal("internal: demangle: demangleFunctionParameterList ran out of input");
    return MS_NONE;
}

ms_demangle_template_parameter_list :: (d: *Msd, m: *string) -> s32 {
    list: [..] s32; list.allocator = temp;
    while !ms_starts_with_c(m.*, #char "@") {
        if ms_consume_front(m, "$S") || ms_consume_front(m, "$$V") || ms_consume_front(m, "$$$V") || ms_consume_front(m, "$$Z")
            continue;   // empty parameter pack
        tp := MS_NONE;
        is_auto_nttp := ms_consume_front(m, "$M");
        if is_auto_nttp {
            // the type of the auto non-type template parameter: parsed and not printed
            ms_demangle_type(d, m, .DROP);
            if d.error return MS_NONE;
        }
        if ms_consume_front(m, "$$Y") {
            tp = ms_demangle_fully_qualified_type_name(d, m);   // template alias
        } else if ms_consume_front(m, "$$B") {
            tp = ms_demangle_type(d, m, .DROP);   // array
        } else if ms_consume_front(m, "$$C") {
            tp = ms_demangle_type(d, m, .MANGLE);   // type with qualifiers
        } else if ms_starts_with2(m.*, "$1", "1", !is_auto_nttp) || ms_starts_with2(m.*, "$H", "H", !is_auto_nttp) ||
                  ms_starts_with2(m.*, "$I", "I", !is_auto_nttp) || ms_starts_with2(m.*, "$J", "J", !is_auto_nttp) {
            // pointer to member
            tp = ms_new(d, .TEMPLATE_PARAMETER_REFERENCE);
            ms_node(d, tp).is_member_pointer = true;
            if !is_auto_nttp ms_advance(m, 1);   // '$'
            inheritance_specifier := ms_front(m);
            s := MS_NONE;
            if ms_starts_with_c(m.*, #char "?") {
                s = ms_parse(d, m);
                if d.error || ms_node(d, s).name == MS_NONE { d.error = true; return MS_NONE; }
                ms_memorize_identifier(d, ms_unqualified_identifier(d, ms_node(d, s).name));
            }
            if inheritance_specifier == {
              case #char "J";
                ms_tprn_add_offset(d, tp, ms_demangle_signed(d, m));
                ms_tprn_add_offset(d, tp, ms_demangle_signed(d, m));
                ms_tprn_add_offset(d, tp, ms_demangle_signed(d, m));
              case #char "I";
                ms_tprn_add_offset(d, tp, ms_demangle_signed(d, m));
                ms_tprn_add_offset(d, tp, ms_demangle_signed(d, m));
              case #char "H";
                ms_tprn_add_offset(d, tp, ms_demangle_signed(d, m));
              case #char "1";
              case; fatal("internal: demangle: template parameter inheritance specifier");
            }
            ms_node(d, tp).affinity = .POINTER;
            ms_node(d, tp).a = s;
        } else if ms_starts_with(m.*, "$E?") {
            ms_consume_front(m, "$E");
            // reference to symbol
            tp = ms_new(d, .TEMPLATE_PARAMETER_REFERENCE);
            s := ms_parse(d, m);
            ms_node(d, tp).a = s;
            ms_node(d, tp).affinity = .REFERENCE;
        } else if ms_starts_with2(m.*, "$F", "F", !is_auto_nttp) || ms_starts_with2(m.*, "$G", "G", !is_auto_nttp) {
            tp = ms_new(d, .TEMPLATE_PARAMETER_REFERENCE);
            // data member pointer
            if !is_auto_nttp ms_advance(m, 1);   // '$'
            inheritance_specifier := ms_front(m);
            if inheritance_specifier == {
              case #char "G";
                ms_tprn_add_offset(d, tp, ms_demangle_signed(d, m));
                ms_tprn_add_offset(d, tp, ms_demangle_signed(d, m));
                ms_tprn_add_offset(d, tp, ms_demangle_signed(d, m));
              case #char "F";
                ms_tprn_add_offset(d, tp, ms_demangle_signed(d, m));
                ms_tprn_add_offset(d, tp, ms_demangle_signed(d, m));
              case; fatal("internal: demangle: template parameter inheritance specifier");
            }
            ms_node(d, tp).is_member_pointer = true;
        } else if ms_consume_front2(m, "$0", "0", !is_auto_nttp) {
            // integral non-type template parameter
            value, neg := ms_demangle_number(d, m);
            tp = ms_new(d, .INTEGER_LITERAL);
            ms_node(d, tp).value = value; ms_node(d, tp).is_negative = neg;
        } else {
            tp = ms_demangle_type(d, m, .DROP);
        }
        if d.error return MS_NONE;
        array_add(*list, tp);
    }
    ms_consume_front_c(m, #char "@");
    return ms_node_array(d, list);
}

ms_tprn_add_offset :: (d: *Msd, tp: s32, v: s64) {
    n := ms_node(d, tp);
    n.thunk_offsets[n.thunk_offset_count] = v;
    n.thunk_offset_count += 1;
}

// ---------------------------------------------------------------- output (MicrosoftDemangleNodes.cpp)

ms_put :: (ob: *[..] u8, s: string) { for i: 0..s.count - 1 array_add(ob, s[i]); }
ms_put_u64 :: (ob: *[..] u8, v: u64) { ms_put(ob, tprint("%", v)); }
ms_put_s64 :: (ob: *[..] u8, v: s64) { ms_put(ob, tprint("%", v)); }

ms_output_space_if_necessary :: (ob: *[..] u8) {
    if ob.count == 0 return;
    c := ob.*[ob.count - 1];
    if (c >= #char "0" && c <= #char "9") || (c >= #char "a" && c <= #char "z") || (c >= #char "A" && c <= #char "Z") || c == #char ">"
        ms_put(ob, " ");
}

ms_output_qualifier_if_present :: (ob: *[..] u8, q: u8, mask: u8, need_space: bool) -> bool {
    if !(q & mask) return need_space;
    if need_space ms_put(ob, " ");
    if mask == {
      case MSQ_CONST; ms_put(ob, "const");
      case MSQ_VOLATILE; ms_put(ob, "volatile");
      case MSQ_RESTRICT; ms_put(ob, "__restrict");
    }
    return true;
}

ms_output_qualifiers :: (ob: *[..] u8, q: u8, space_before_in: bool, space_after: bool) {
    if q == MSQ_NONE return;
    space_before := space_before_in;
    pos1 := ob.count;
    space_before = ms_output_qualifier_if_present(ob, q, MSQ_CONST, space_before);
    space_before = ms_output_qualifier_if_present(ob, q, MSQ_VOLATILE, space_before);
    space_before = ms_output_qualifier_if_present(ob, q, MSQ_RESTRICT, space_before);
    if space_after && ob.count > pos1 ms_put(ob, " ");
}

ms_output_calling_convention :: (ob: *[..] u8, cc: Ms_Cc) {
    ms_output_space_if_necessary(ob);
    if cc == {
      case .CDECL; ms_put(ob, "__cdecl");
      case .FASTCALL; ms_put(ob, "__fastcall");
      case .PASCAL; ms_put(ob, "__pascal");
      case .REGCALL; ms_put(ob, "__regcall");
      case .STDCALL; ms_put(ob, "__stdcall");
      case .THISCALL; ms_put(ob, "__thiscall");
      case .EABI; ms_put(ob, "__eabi");
      case .VECTORCALL; ms_put(ob, "__vectorcall");
      case .CLRCALL; ms_put(ob, "__clrcall");
      case .SWIFT; ms_put(ob, "__attribute__((__swiftcall__)) ");
      case .SWIFT_ASYNC; ms_put(ob, "__attribute__((__swiftasynccall__)) ");
    }
}

MS_PRIM_NAMES :: string.[
    "void", "bool", "char", "signed char", "unsigned char", "char8_t", "char16_t", "char32_t", "short",
    "unsigned short", "int", "unsigned int", "long", "unsigned long", "__int64", "unsigned __int64", "wchar_t", "float",
    "double", "long double", "std::nullptr_t", "auto", "decltype(auto)",
];

ms_output_template_parameters :: (d: *Msd, ob: *[..] u8, n: s32, flags: s64) {
    tp := ms_node(d, n).tparams;
    if tp == MS_NONE return;
    ms_put(ob, "<");
    ms_output(d, ob, tp, flags);
    ms_put(ob, ">");
}

ms_output_node_array :: (d: *Msd, ob: *[..] u8, n: s32, flags: s64, separator: string) {
    nodes := ms_node(d, n).nodes;
    if nodes.count == 0 return;
    if nodes[0] != MS_NONE ms_output(d, ob, nodes[0], flags);
    for i: 1..nodes.count - 1 {
        ms_put(ob, separator);
        ms_output(d, ob, nodes[i], flags);
    }
}

// Node::output
ms_output :: (d: *Msd, ob: *[..] u8, n: s32, flags: s64) {
    nd := ms_node(d, n);
    if #complete nd.kind == {
      case .UNKNOWN; fatal("internal: demangle: output of an unknown Microsoft demangler node");
      case .ARRAY_TYPE; #through; case .CUSTOM; #through; case .FUNCTION_SIGNATURE; #through;
      case .THUNK_SIGNATURE; #through; case .POINTER_TYPE; #through; case .PRIMITIVE_TYPE; #through; case .TAG_TYPE;
        ms_output_pre(d, ob, n, flags);
        ms_output_post(d, ob, n, flags);
      case .INTRINSIC_TYPE;
      case .MD5_SYMBOL; ms_output(d, ob, nd.name, flags);
      case .LOCAL_STATIC_GUARD_VARIABLE; ms_output(d, ob, nd.name, flags);
      case .ENCODED_STRING_LITERAL;
        if #complete nd.char_kind == {
          case .WCHAR; ms_put(ob, "L\"");
          case .CHAR; ms_put(ob, "\"");
          case .CHAR16; ms_put(ob, "u\"");
          case .CHAR32; ms_put(ob, "U\"");
        }
        ms_put(ob, nd.str); ms_put(ob, "\"");
        if nd.is_truncated ms_put(ob, "...");
      case .FUNCTION_SYMBOL;
        ms_output_pre(d, ob, nd.a, flags);
        ms_output_space_if_necessary(ob);
        ms_output(d, ob, nd.name, flags);
        ms_output_post(d, ob, nd.a, flags);
      case .SPECIAL_TABLE_SYMBOL;
        ms_output_qualifiers(ob, nd.quals, false, true);
        ms_output(d, ob, nd.name, flags);
        if nd.a != MS_NONE {
            ms_put(ob, "{for `");
            ms_output_node_array(d, ob, nd.a, flags, "'s `");
            ms_put(ob, "'}");
        }
      case .VARIABLE_SYMBOL;
        access_spec := "";
        is_static := true;
        if nd.sc == {
          case .PRIVATE_STATIC; access_spec = "private";
          case .PUBLIC_STATIC; access_spec = "public";
          case .PROTECTED_STATIC; access_spec = "protected";
          case; is_static = false;
        }
        if !(flags & MSOF_NO_ACCESS_SPECIFIER) && access_spec.count { ms_put(ob, access_spec); ms_put(ob, ": "); }
        if !(flags & MSOF_NO_MEMBER_TYPE) && is_static ms_put(ob, "static ");
        if !(flags & MSOF_NO_VARIABLE_TYPE) && nd.a != MS_NONE ms_output_pre(d, ob, nd.a, flags);
        // shouldOutputName: TypeSymbolNode hides a decorative RTTI type descriptor name on request
        should_output_name := !nd.type_symbol || !(flags & MSOF_NO_DECORATIVE_RTTI_TYPE_DESCRIPTOR);
        if should_output_name {
            ms_output_space_if_necessary(ob);
            ms_output(d, ob, nd.name, flags);
        }
        if !(flags & MSOF_NO_VARIABLE_TYPE) && nd.a != MS_NONE ms_output_post(d, ob, nd.a, flags);
      case .CONVERSION_OPERATOR_IDENTIFIER;
        ms_put(ob, "operator");
        ms_output_template_parameters(d, ob, n, flags);
        ms_put(ob, " ");
        ms_output(d, ob, nd.a, flags);
      case .DYNAMIC_STRUCTOR_IDENTIFIER;
        if nd.is_destructor ms_put(ob, "`dynamic atexit destructor for ");
        else ms_put(ob, "`dynamic initializer for ");
        if nd.a != MS_NONE {
            ms_put(ob, "`");
            ms_output(d, ob, nd.a, flags);
            ms_put(ob, "''");
        } else {
            ms_put(ob, "'");
            ms_output(d, ob, nd.name, flags);
            ms_put(ob, "''");
        }
      case .INTRINSIC_FUNCTION_IDENTIFIER;
        ms_put(ob, MS_IFK_NAMES[nd.op]);
        ms_output_template_parameters(d, ob, n, flags);
      case .LITERAL_OPERATOR_IDENTIFIER;
        ms_put(ob, "operator \"\"");
        ms_put(ob, nd.str);
        ms_output_template_parameters(d, ob, n, flags);
      case .LOCAL_STATIC_GUARD_IDENTIFIER;
        if nd.is_thread ms_put(ob, "`local static thread guard'");
        else ms_put(ob, "`local static guard'");
        if nd.scope_index > 0 { ms_put(ob, "{"); ms_put_u64(ob, nd.scope_index); ms_put(ob, "}"); }
      case .NAMED_IDENTIFIER;
        ms_put(ob, nd.str);
        ms_output_template_parameters(d, ob, n, flags);
      case .RTTI_BASE_CLASS_DESCRIPTOR;
        ms_put(ob, "`RTTI Base Class Descriptor at (");
        ms_put_u64(ob, nd.nv_offset); ms_put(ob, ", "); ms_put_s64(ob, nd.rtti_vbptr_offset); ms_put(ob, ", ");
        ms_put_u64(ob, nd.vbtable_offset); ms_put(ob, ", "); ms_put_u64(ob, nd.rtti_flags);
        ms_put(ob, ")'");
      case .STRUCTOR_IDENTIFIER;
        if nd.is_destructor ms_put(ob, "~");
        ms_output(d, ob, nd.a, flags);
        ms_output_template_parameters(d, ob, n, flags);
      case .VCALL_THUNK_IDENTIFIER;
        ms_put(ob, "`vcall'{"); ms_put_u64(ob, nd.value); ms_put(ob, ", {flat}}");
      case .POINTER_AUTH_QUALIFIER;
        ms_put(ob, "__ptrauth(");
        ms_output_node_array(d, ob, nd.a, flags, ", ");
        ms_put(ob, ")");
      case .INTEGER_LITERAL;
        if nd.is_negative ms_put(ob, "-");
        ms_put_u64(ob, nd.value);
      case .NODE_ARRAY; ms_output_node_array(d, ob, n, flags, ", ");
      case .QUALIFIED_NAME; ms_output_node_array(d, ob, nd.a, flags, "::");
      case .TEMPLATE_PARAMETER_REFERENCE;
        if nd.thunk_offset_count > 0 ms_put(ob, "{");
        else if nd.affinity == .POINTER ms_put(ob, "&");
        if nd.a != MS_NONE {
            ms_output(d, ob, nd.a, flags);
            if nd.thunk_offset_count > 0 ms_put(ob, ", ");
        }
        if nd.thunk_offset_count > 0 ms_put_s64(ob, nd.thunk_offsets[0]);
        for i: 1..nd.thunk_offset_count - 1 { ms_put(ob, ", "); ms_put_s64(ob, nd.thunk_offsets[i]); }
        if nd.thunk_offset_count > 0 ms_put(ob, "}");
    }
}

// TypeNode::outputPre
ms_output_pre :: (d: *Msd, ob: *[..] u8, n: s32, flags: s64) {
    nd := ms_node(d, n);
    if nd.kind == {
      case .PRIMITIVE_TYPE;
        ms_put(ob, MS_PRIM_NAMES[nd.prim]);
        ms_output_qualifiers(ob, nd.quals, true, false);
      case .THUNK_SIGNATURE;
        ms_put(ob, "[thunk]: ");
        ms_output_function_signature_pre(d, ob, n, flags);
      case .FUNCTION_SIGNATURE;
        ms_output_function_signature_pre(d, ob, n, flags);
      case .POINTER_TYPE;
        pointee := nd.a;
        pk := ms_node(d, pointee).kind;
        if pk == .FUNCTION_SIGNATURE ms_output_pre(d, ob, pointee, MSOF_NO_CALLING_CONVENTION);
        else ms_output_pre(d, ob, pointee, flags);
        ms_output_space_if_necessary(ob);
        if nd.quals & MSQ_UNALIGNED ms_put(ob, "__unaligned ");
        if pk == .ARRAY_TYPE {
            ms_put(ob, "(");
        } else if pk == .FUNCTION_SIGNATURE {
            ms_put(ob, "(");
            ms_output_calling_convention(ob, ms_node(d, pointee).call_conv);
            ms_put(ob, " ");
        }
        if nd.b != MS_NONE {
            ms_output(d, ob, nd.b, flags);
            ms_put(ob, "::");
        }
        if nd.affinity == {
          case .POINTER; ms_put(ob, "*");
          case .REFERENCE; ms_put(ob, "&");
          case .RVALUE_REFERENCE; ms_put(ob, "&&");
        }
        ms_output_qualifiers(ob, nd.quals, false, false);
        if nd.c != MS_NONE ms_output(d, ob, nd.c, flags);
      case .TAG_TYPE;
        if !(flags & MSOF_NO_TAG_SPECIFIER) {
            if #complete nd.tag == {
              case .CLASS; ms_put(ob, "class");
              case .STRUCT; ms_put(ob, "struct");
              case .UNION; ms_put(ob, "union");
              case .ENUM; ms_put(ob, "enum");
            }
            ms_put(ob, " ");
        }
        ms_output(d, ob, nd.a, flags);
        ms_output_qualifiers(ob, nd.quals, true, false);
      case .ARRAY_TYPE;
        ms_output_pre(d, ob, nd.a, flags);
        ms_output_qualifiers(ob, nd.quals, true, false);
      case .CUSTOM;
        ms_output(d, ob, nd.a, flags);
      case .INTRINSIC_TYPE;
      case; fatal("internal: demangle: outputPre of a non-type Microsoft demangler node");
    }
}

// TypeNode::outputPost
ms_output_post :: (d: *Msd, ob: *[..] u8, n: s32, flags: s64) {
    nd := ms_node(d, n);
    if nd.kind == {
      case .PRIMITIVE_TYPE; #through; case .TAG_TYPE; #through; case .CUSTOM; #through; case .INTRINSIC_TYPE;
      case .THUNK_SIGNATURE;
        if nd.func_class & MSFC_STATIC_THIS_ADJUST {
            ms_put(ob, "`adjustor{"); ms_put_u64(ob, nd.static_offset); ms_put(ob, "}'");
        } else if nd.func_class & MSFC_VIRTUAL_THIS_ADJUST {
            if nd.func_class & MSFC_VIRTUAL_THIS_ADJUST_EX {
                ms_put(ob, "`vtordispex{"); ms_put_s64(ob, nd.vbptr_offset); ms_put(ob, ", ");
                ms_put_s64(ob, nd.vboffset_offset); ms_put(ob, ", "); ms_put_s64(ob, nd.vtordisp_offset);
                ms_put(ob, ", "); ms_put_u64(ob, nd.static_offset); ms_put(ob, "}'");
            } else {
                ms_put(ob, "`vtordisp{"); ms_put_s64(ob, nd.vtordisp_offset); ms_put(ob, ", ");
                ms_put_u64(ob, nd.static_offset); ms_put(ob, "}'");
            }
        }
        ms_output_function_signature_post(d, ob, n, flags);
      case .FUNCTION_SIGNATURE;
        ms_output_function_signature_post(d, ob, n, flags);
      case .POINTER_TYPE;
        pk := ms_node(d, nd.a).kind;
        if pk == .ARRAY_TYPE || pk == .FUNCTION_SIGNATURE ms_put(ob, ")");
        ms_output_post(d, ob, nd.a, flags);
      case .ARRAY_TYPE;
        ms_put(ob, "[");
        dims := ms_node(d, nd.b).nodes;
        for dims {
            if it_index > 0 ms_put(ob, "][");
            if ms_node(d, it).value != 0 ms_output(d, ob, it, flags);
        }
        ms_put(ob, "]");
        ms_output_post(d, ob, nd.a, flags);
      case; fatal("internal: demangle: outputPost of a non-type Microsoft demangler node");
    }
}

ms_output_function_signature_pre :: (d: *Msd, ob: *[..] u8, n: s32, flags: s64) {
    nd := ms_node(d, n);
    fc := nd.func_class;
    if !(flags & MSOF_NO_ACCESS_SPECIFIER) {
        if fc & MSFC_PUBLIC ms_put(ob, "public: ");
        if fc & MSFC_PROTECTED ms_put(ob, "protected: ");
        if fc & MSFC_PRIVATE ms_put(ob, "private: ");
    }
    if !(flags & MSOF_NO_MEMBER_TYPE) {
        if !(fc & MSFC_GLOBAL) {
            if fc & MSFC_STATIC ms_put(ob, "static ");
        }
        if fc & MSFC_VIRTUAL ms_put(ob, "virtual ");
        if fc & MSFC_EXTERN_C ms_put(ob, "extern \"C\" ");
    }
    if !(flags & MSOF_NO_RETURN_TYPE) && nd.a != MS_NONE {
        ms_output_pre(d, ob, nd.a, flags);
        ms_put(ob, " ");
    }
    if !(flags & MSOF_NO_CALLING_CONVENTION) ms_output_calling_convention(ob, nd.call_conv);
}

ms_output_function_signature_post :: (d: *Msd, ob: *[..] u8, n: s32, flags: s64) {
    nd := ms_node(d, n);
    if !(nd.func_class & MSFC_NO_PARAMETER_LIST) {
        ms_put(ob, "(");
        if nd.b != MS_NONE ms_output(d, ob, nd.b, flags);
        else if !(flags & MSOF_NO_VOID_PARAMETER) ms_put(ob, "void");
        if nd.is_variadic {
            if ob.*[ob.count - 1] != #char "(" ms_put(ob, ", ");
            ms_put(ob, "...");
        }
        ms_put(ob, ")");
    }
    if nd.quals & MSQ_CONST ms_put(ob, " const");
    if nd.quals & MSQ_VOLATILE ms_put(ob, " volatile");
    if nd.quals & MSQ_RESTRICT ms_put(ob, " __restrict");
    if nd.quals & MSQ_UNALIGNED ms_put(ob, " __unaligned");
    if nd.is_noexcept ms_put(ob, " noexcept");
    if nd.ref_qual == .REFERENCE ms_put(ob, " &");
    else if nd.ref_qual == .RVALUE_REFERENCE ms_put(ob, " &&");
    if !(flags & MSOF_NO_RETURN_TYPE) && nd.a != MS_NONE ms_output_post(d, ob, nd.a, flags);
}
