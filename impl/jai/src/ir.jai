// IR core: flat tables indexed by 32-bit ids (see DESIGN.md).
// Ported concepts from llvm/include/llvm/IR/{Type,Value,Use,User,Constants,Instruction,Metadata,Attributes}.h
// and llvm/lib/IR/{Value,Use,Constants,Type,Metadata,Attributes,ValueSymbolTable}.cpp.

Value_Id :: u32;
Type_Id  :: u32;
Use_Id   :: u32;
Md_Id    :: u32;
NONE     :: 0xFFFF_FFFF;

// ---------------------------------------------------------------- types

Type_Kind :: enum u8 {
    VOID; HALF; BFLOAT; FLOAT; DOUBLE; X86_FP80; FP128; PPC_FP128;
    LABEL; METADATA; X86_AMX; TOKEN;
    INT; BYTE; FUNC; PTR; STRUCT; ARRAY; VECTOR; SVECTOR; TARGET_EXT;
    // not IR types: APFloat's internal semPPCDoubleDoubleLegacy (an IEEE format with 106 bits of precision and
    // minExponent -969) and its variant with double's minExponent (apfloat_dd.jai)
    PPC_LEGACY; PPC_LEGACY_EXT;
}

TYF_PACKED  :: 1;
TYF_VARARG  :: 2;
TYF_OPAQUE  :: 4;   // identified struct without a body
TYF_LITERAL :: 8;   // literal (anonymous) struct
TYF_SIZED   :: 16;  // struct found sized by type_is_sized (StructType's SCDB_IsSized: cached once true)

Type_Row :: struct {
    kind:  Type_Kind;
    flags: u8;
    a:     u64;      // int width, ptr addrspace, array/vector count
    sub:   u32;      // first contained type in ir.type_list
    nsub:  u32;
    name:  string;   // identified structs ("" = numbered), target ext name
    ints:  u32;      // target ext int params: start in ir.type_list (stored as u32)
    nints: u32;
}

// ---------------------------------------------------------------- values

Value_Kind :: enum u8 {
    DEAD;
    ARGUMENT; BLOCK; INST;
    GLOBAL_VAR; FUNCTION; ALIAS; IFUNC;
    C_INT; C_FP; C_NULL; C_ZERO; C_TOKEN_NONE; C_UNDEF; C_POISON;
    C_ARRAY; C_STRUCT; C_VECTOR; C_DATA;
    C_EXPR; C_BLOCKADDR; C_DSO_EQUIV; C_NO_CFI; C_PTRAUTH; C_TARGET_NONE;
    MD_VALUE; INLINE_ASM;
    PLACEHOLDER;     // parser forward reference
}

is_constant_kind :: inline (k: Value_Kind) -> bool {
    return (k >= .GLOBAL_VAR && k <= .C_TARGET_NONE);
}
is_global_value :: inline (k: Value_Kind) -> bool {
    return k >= .GLOBAL_VAR && k <= .IFUNC;
}

Opcode :: enum u8 {
    NONE_OP :: 0;
    RET :: 1; BR :: 2; CONDBR :: 3; SWITCH :: 4; INDIRECTBR :: 5; INVOKE :: 6; RESUME :: 7; UNREACHABLE :: 8;
    CLEANUPRET :: 9; CATCHRET :: 10; CATCHSWITCH :: 11; CALLBR :: 12;
    FNEG :: 13;
    ADD :: 14; FADD :: 15; SUB :: 16; FSUB :: 17; MUL :: 18; FMUL :: 19; UDIV :: 20; SDIV :: 21; FDIV :: 22;
    UREM :: 23; SREM :: 24; FREM :: 25; SHL :: 26; LSHR :: 27; ASHR :: 28; AND :: 29; OR :: 30; XOR :: 31;
    ALLOCA :: 32; LOAD :: 33; STORE :: 34; GEP :: 35; FENCE :: 36; CMPXCHG :: 37; ATOMICRMW :: 38;
    TRUNC :: 39; ZEXT :: 40; SEXT :: 41; FPTOUI :: 42; FPTOSI :: 43; UITOFP :: 44; SITOFP :: 45;
    FPTRUNC :: 46; FPEXT :: 47; PTRTOINT :: 48; PTRTOADDR :: 49; INTTOPTR :: 50; BITCAST :: 51; ADDRSPACECAST :: 52;
    CLEANUPPAD :: 53; CATCHPAD :: 54;
    ICMP :: 55; FCMP :: 56; PHI :: 57; CALL :: 58; SELECT :: 59; USEROP1 :: 60; USEROP2 :: 61;
    VAARG :: 62; EXTRACTELEMENT :: 63; INSERTELEMENT :: 64; SHUFFLEVECTOR :: 65; EXTRACTVALUE :: 66;
    INSERTVALUE :: 67; LANDINGPAD :: 68; FREEZE :: 69;
}

opcode_name :: (op: Opcode) -> string {
    if op == {
        case .RET; return "ret"; case .BR; return "br"; case .CONDBR; return "br"; case .SWITCH; return "switch";
        case .INDIRECTBR; return "indirectbr"; case .INVOKE; return "invoke"; case .RESUME; return "resume";
        case .UNREACHABLE; return "unreachable"; case .CLEANUPRET; return "cleanupret"; case .CATCHRET; return "catchret";
        case .CATCHSWITCH; return "catchswitch"; case .CALLBR; return "callbr"; case .FNEG; return "fneg";
        case .ADD; return "add"; case .FADD; return "fadd"; case .SUB; return "sub"; case .FSUB; return "fsub";
        case .MUL; return "mul"; case .FMUL; return "fmul"; case .UDIV; return "udiv"; case .SDIV; return "sdiv";
        case .FDIV; return "fdiv"; case .UREM; return "urem"; case .SREM; return "srem"; case .FREM; return "frem";
        case .SHL; return "shl"; case .LSHR; return "lshr"; case .ASHR; return "ashr"; case .AND; return "and";
        case .OR; return "or"; case .XOR; return "xor"; case .ALLOCA; return "alloca"; case .LOAD; return "load";
        case .STORE; return "store"; case .GEP; return "getelementptr"; case .FENCE; return "fence";
        case .CMPXCHG; return "cmpxchg"; case .ATOMICRMW; return "atomicrmw"; case .TRUNC; return "trunc";
        case .ZEXT; return "zext"; case .SEXT; return "sext"; case .FPTOUI; return "fptoui"; case .FPTOSI; return "fptosi";
        case .UITOFP; return "uitofp"; case .SITOFP; return "sitofp"; case .FPTRUNC; return "fptrunc";
        case .FPEXT; return "fpext"; case .PTRTOINT; return "ptrtoint"; case .PTRTOADDR; return "ptrtoaddr";
        case .INTTOPTR; return "inttoptr"; case .BITCAST; return "bitcast"; case .ADDRSPACECAST; return "addrspacecast";
        case .CLEANUPPAD; return "cleanuppad"; case .CATCHPAD; return "catchpad"; case .ICMP; return "icmp";
        case .FCMP; return "fcmp"; case .PHI; return "phi"; case .CALL; return "call"; case .SELECT; return "select";
        case .VAARG; return "va_arg"; case .EXTRACTELEMENT; return "extractelement";
        case .INSERTELEMENT; return "insertelement"; case .SHUFFLEVECTOR; return "shufflevector";
        case .EXTRACTVALUE; return "extractvalue"; case .INSERTVALUE; return "insertvalue";
        case .LANDINGPAD; return "landingpad"; case .FREEZE; return "freeze";
    }
    return "<bad opcode>";
}

is_terminator :: inline (op: Opcode) -> bool { return op >= .RET && op <= .CALLBR; }
is_binary_op  :: inline (op: Opcode) -> bool { return op >= .ADD && op <= .XOR; }
is_cast_op    :: inline (op: Opcode) -> bool { return op >= .TRUNC && op <= .ADDRSPACECAST; }

// Instruction / constant-expression flag bits ("subclass optional data" + misc).
F_NUW      :: 0x1;
F_NSW      :: 0x2;
F_EXACT    :: 0x4;   // also: disjoint (or), nneg (zext/uitofp), samesign (icmp)
F_INBOUNDS :: 0x8;   // GEP
F_NUSW     :: 0x10;  // GEP
F_GEP_NUW  :: 0x20;  // GEP
F_VOLATILE :: 0x40;
F_WEAK     :: 0x80;  // cmpxchg weak
F_INALLOCA :: 0x100;
F_SWIFTERR :: 0x200;
F_INRANGE  :: 0x400; // GEP constant expression with inrange(...)
F_ELEMENTWISE :: 0x800; // atomicrmw elementwise
F_HAS_ALIGN :: 0x1000;
F_CLEANUP  :: 0x2000; // landingpad cleanup
F_HAS_UNWIND :: 0x4000; // catchswitch with an unwind destination
// tail kind in bits 16..17: 0 none, 1 tail, 2 musttail, 3 notail
TAIL_SHIFT :: 16;
// fast-math flags (FastMathFlags order) in bits 24..30
FMF_SHIFT :: 24;
FMF_REASSOC :: 0x01; FMF_NNAN :: 0x02; FMF_NINF :: 0x04; FMF_NSZ :: 0x08; FMF_ARCP :: 0x10; FMF_CONTRACT :: 0x20; FMF_AFN :: 0x40;
FMF_ALL :: 0x7F;

Inst_Row :: struct {
    op:      Opcode;
    pred:    u8;       // icmp/fcmp predicate (CmpInst::Predicate numbering)
    ord1:    u8;       // atomic ordering (success)
    ord2:    u8;       // atomic ordering (failure); atomicrmw: operation
    flags:   u32;
    parent:  Value_Id; // block
    prev:    Value_Id;
    next:    Value_Id;
    ty2:     Type_Id;  // alloca allocated type, GEP source type, call function type
    align:   u64;      // alignment in bytes (0 = none)
    attrs:   u32;      // call attribute list
    cc:      u32;      // calling convention
    idx:     u32;      // start in ir.u32_pool (extract/insertvalue indices, shuffle mask, bundle info)
    nidx:    u32;
    sync:    u32;      // syncscope string id (0 = system)
    records: u32;      // first debug record attached before this instruction: 1 + index into ir.dbg_records, 0 = none
    addrspace: u32;    // alloca addrspace
    order:   u32;      // Instruction::Order: position in the block, valid while the block's order_valid is set
}

Block_Row :: struct {
    parent: Value_Id;
    first:  Value_Id;
    last:   Value_Id;
    prev:   Value_Id;
    next:   Value_Id;
    number: u32 = 0xFFFF_FFFF;   // BasicBlock::Number, assigned once (domtree.jai block_number)
    order_valid: bool;           // BasicBlock::isInstrOrderValid (analysis_base.jai comes_before)
}

Linkage :: enum u8 {
    EXTERNAL; AVAILABLE_EXTERNALLY; LINKONCE_ANY; LINKONCE_ODR; WEAK_ANY; WEAK_ODR; APPENDING; INTERNAL;
    PRIVATE; EXTERN_WEAK; COMMON;
}

Global_Row :: struct {
    value_type: Type_Id;
    linkage:    Linkage;
    visibility: u8;     // 0 default, 1 hidden, 2 protected
    dll:        u8;     // 0 default, 1 dllimport, 2 dllexport
    tls:        u8;     // 0 none, 1 general dynamic, 2 local dynamic, 3 initial exec, 4 local exec
    unnamed_addr: u8;   // 0 none, 1 local, 2 global
    dso_local:  bool;
    is_const:   bool;
    ext_init:   bool;
    has_init:   bool;
    addrspace:  u32;
    section:    string;
    partition:  string;
    comdat:     s32 = -1;
    align:      u64;
    pref_align: u64;
    attrs:      u32;     // function: attribute list; global var: attribute set
    cc:         u32;
    gc:         string;
    code_model: u8;      // 0 none, 1 tiny, 2 small, 3 kernel, 4 medium, 5 large
    sanitizer:  u8;      // bits: 1 no_sanitize_address, 2 no_sanitize_hwaddress, 4 sanitize_memtag, 8 dyninit
    has_prefix: bool;
    has_prologue: bool;
    has_personality: bool;
    first_block: Value_Id = NONE;
    next_block_num: s64 = -1;   // functions: Function::NextBlockNum, -1 = not numbered yet (domtree.jai)
    last_block:  Value_Id = NONE;
    arg_start:  Value_Id;
    nargs:      u32;
    symtab:     s32 = -1;   // local symbol table index
    intrinsic:  bool;       // name starts with "llvm."
}

// ---------------------------------------------------------------- metadata

Md_Kind :: enum u8 { STRING; VALUE; TUPLE; DI; SPECIAL; }   // DI = parser temporary; SPECIAL = DI* node (debuginfo.jai)

Md_Row :: struct {
    kind:     Md_Kind;
    distinct: bool;
    ops:      u32;   // start in ir.md_ops
    nops:     u32;
    str:      string;
    value:    Value_Id;
    sub:      u8;    // SPECIAL: DI_Kind
    ints:     u32;   // SPECIAL: non-metadata fields, start in ir.md_ints
    nints:    u32;
}

Attach_Row :: struct {
    kind: u32;
    md:   Md_Id;
    next: u32;
}

Named_Md :: struct {
    name: string;
    ops:  [..] Md_Id;
}

Comdat_Row :: struct {
    name: string;
    kind: u8;   // 0 any, 1 exactmatch, 2 largest, 3 nodeduplicate, 4 samesize
}

// ---------------------------------------------------------------- attributes

// Attr_Kind and ATTR_NAMES are generated: gen_attrs.jai (tablegen order).

Attr :: struct {
    kind: Attr_Kind;
    ival: u64;          // int attrs; Range: bit width
    ty:   Type_Id;      // type attrs (NONE = no type)
    key:  string;       // string attrs
    val:  string;
    lo:   [] u64;       // Range lower / Initializes pairs (words)
    hi:   [] u64;
}

Attr_Set_Row :: struct {
    start: u32;     // in ir.attr_pool
    count: u32;
    kinds: [2] u64; // bit k: an attribute of kind k (STRING_ATTR: any string attribute) is in the set (AvailableAttrs)
    mem: u64 = 0xFFF;   // the memory(...) attribute's value, 0xFFF (MEM_UNKNOWN) without one (attr_set_memory)
}
#run assert(cast(s64) Attr_Kind.STRING_ATTR < 128);

Attr_List_Row :: struct {
    fn:  u32;
    ret: u32;
    params: [] u32;
}

// ---------------------------------------------------------------- the world

IR :: struct {
    // types
    types:      [..] Type_Row;
    type_list:  [..] u32;
    type_map:   Table(string, Type_Id);
    named_types: Table(string, Type_Id);     // identified struct names in the context (parser.jai ctx_set_struct_name)
    named_struct_uid: u32;                   // LLVMContextImpl::NamedStructTypesUniqueID
    next_atom_group: u64 = 1;                // LLVMContextImpl::NextAtomGroup (key-instruction atom groups)
    t_void, t_label, t_metadata, t_i1, t_i8, t_i32, t_i64, t_ptr, t_token: Type_Id;

    // values (struct of arrays)
    v_kind:  [..] Value_Kind;
    v_type:  [..] Type_Id;
    v_name:  [..] u32;      // slot in name_pool, 0 = no name (vname / vname_set)
    name_pool: [..] string;
    name_pool_free: [..] u32;
    v_first_use: [..] Use_Id;
    v_ops:   [..] Use_Id;
    v_nops:  [..] u32;
    v_cap:   [..] u32;
    v_aux:   [..] u32;
    v_md:    [..] u32;      // first attachment row (NONE = none)

    // uses (struct of arrays)
    u_val:   [..] Value_Id;
    u_user:  [..] Value_Id;
    u_next:  [..] Use_Id;
    u_prev:  [..] Use_Id;
    u_aux:   [..] Value_Id;   // phi incoming block

    insts:   [..] Inst_Row;
    blocks:  [..] Block_Row;
    globals: [..] Global_Row;

    // constant payloads
    words:   [..] u64;        // APInt / APFloat words, data-array elements
    cexpr:   [..] Inst_Row;   // constant expression info (op, flags, ty2, idx)
    u32_pool: [..] u32;
    const_map: Table(string, Value_Id);

    // module
    module_id:     string;
    source_filename: string;
    datalayout:    string;
    triple:        string;
    module_asm:    [..] string;    // Module::GlobalAsmFragment: Asm, and its properties in the two arrays below
    module_asm_features: [..] string;
    module_asm_cpu: [..] string;
    m_globals:   [..] Value_Id;
    m_functions: [..] Value_Id;
    m_aliases:   [..] Value_Id;
    m_ifuncs:    [..] Value_Id;
    m_symtab:    Table(string, Value_Id);
    m_last_unique: u32;
    comdats:     [..] Comdat_Row;
    comdat_map:  Table(string, s32);
    named_md:    [..] Named_Md;
    sync_scopes: [..] string;

    // local symbol tables
    symtabs:     [..] Local_Symtab;
    symtab_last: [..] u32;

    // metadata
    mds:      [..] Md_Row;
    md_ops:   [..] Md_Id;
    md_map:   Table(string, Md_Id);
    attaches: [..] Attach_Row;
    md_ints:  [..] u64;           // integer fields of DI* nodes (debuginfo.jai)
    dbg_records: [..] Dbg_Record; // debug records (#dbg_value ...), see debuginfo.jai
    md_kind_names: [..] string;
    md_kind_map:   Table(string, u32);

    // attributes
    attr_pool:  [..] Attr;
    attr_sets:  [..] Attr_Set_Row;     // 0 = empty
    attr_set_map: Table(string, u32);
    attr_lists: [..] Attr_List_Row;    // 0 = empty
    attr_list_map: Table(string, u32);
}

ir: IR;

// ---------------------------------------------------------------- key building

Key :: struct {
    buf: [..] u8;
}
key_reset :: inline (k: *Key) { k.buf.count = 0; }
// The key bytes are the little-endian encoding of each field. Written directly into the buffer (a byte-wise
// array_add was ~12% of parsing; see NOTES.md "Performance").
key_grow :: inline (k: *Key, n: s64) {
    if k.buf.count + n > k.buf.allocated {
        want := k.buf.allocated * 2;
        if want < k.buf.count + n want = k.buf.count + n;
        if want < 64 want = 64;
        array_reserve(*k.buf, want);
    }
}
key_u8 :: inline (k: *Key, x: u8) { key_grow(k, 1); k.buf.data[k.buf.count] = x; k.buf.count += 1; }
key_u32 :: inline (k: *Key, x: u32) {
    key_grow(k, 4); (cast(*u32) (k.buf.data + k.buf.count)).* = x; k.buf.count += 4;
}
key_u64 :: inline (k: *Key, x: u64) {
    key_grow(k, 8); (cast(*u64) (k.buf.data + k.buf.count)).* = x; k.buf.count += 8;
}
key_str :: (k: *Key, s: string) {
    key_u32(k, cast(u32) s.count);
    key_grow(k, s.count);
    if s.count > 0 memcpy(k.buf.data + k.buf.count, s.data, s.count);
    k.buf.count += s.count;
}
key_view :: inline (k: *Key) -> string { s: string; s.data = k.buf.data; s.count = k.buf.count; return s; }
key_copy :: inline (k: *Key) -> string { return copy_string(key_view(k)); }

tmp_key: Key;     // constants
type_key: Key;    // types
md_key: Key;      // metadata
attr_key_buf: Key; // attributes

// ---------------------------------------------------------------- strings

intern_str :: (s: string) -> string { return copy_string(s,, allocator = context.default_allocator); }

// Concatenation / decimal formatting into temp. tprint and a String_Builder zero a 4 KB inline buffer on every
// call (~5000 instructions), so naming code on hot paths uses these (NOTES.md "Performance").
tconcat :: (parts: .. string) -> string {
    n := 0;
    for parts n += it.count;
    if n == 0 return "";
    s: string;
    s.data = alloc(n,, temp);
    s.count = n;
    p := 0;
    for parts { if it.count memcpy(s.data + p, it.data, it.count); p += it.count; }
    return s;
}
tdec :: (x: u64) -> string {
    buf: [20] u8;
    n := 0;
    if x == 0 { buf[0] = #char "0"; n = 1; }
    while x > 0 { buf[n] = cast(u8)(#char "0" + x % 10); x /= 10; n += 1; }
    s: string;
    s.data = alloc(n,, temp);
    s.count = n;
    for i: 0..n-1 s.data[i] = buf[n - 1 - i];
    return s;
}

// ---------------------------------------------------------------- types API

new_type_row :: (row: Type_Row) -> Type_Id {
    id := cast(Type_Id) ir.types.count;
    array_add(*ir.types, row);
    return id;
}

intern_type :: (kind: Type_Kind, flags: u8, a: u64, subs: [] Type_Id) -> Type_Id {
    k := *type_key; key_reset(k);
    key_u8(k, cast(u8) kind); key_u8(k, flags); key_u64(k, a);
    for subs key_u32(k, it);
    found, id := table_find(*ir.type_map, key_view(k));
    if found return id;
    row: Type_Row;
    row.kind = kind; row.flags = flags; row.a = a;
    row.sub = cast(u32) ir.type_list.count; row.nsub = cast(u32) subs.count;
    for subs array_add(*ir.type_list, it);
    id = new_type_row(row);
    table_add(*ir.type_map, key_copy(k), id);
    return id;
}

type_simple :: (kind: Type_Kind) -> Type_Id { return intern_type(kind, 0, 0, .[]); }
// type_int is hot (every APInt -> constant); the interned ids of small widths are cached (id + 1, 0 = not yet).
int_type_cache: [257] Type_Id;
type_int    :: (bits: u64) -> Type_Id {
    if bits <= 256 {
        c := int_type_cache[bits];
        if c return c - 1;
        t := intern_type(.INT, 0, bits, .[]);
        int_type_cache[bits] = t + 1;
        return t;
    }
    return intern_type(.INT, 0, bits, .[]);
}
type_byte   :: (bits: u64) -> Type_Id { return intern_type(.BYTE, 0, bits, .[]); }
type_ptr    :: (as: u64) -> Type_Id { return intern_type(.PTR, 0, as, .[]); }
type_array  :: (n: u64, elt: Type_Id) -> Type_Id { return intern_type(.ARRAY, 0, n, .[elt]); }
type_vector :: (n: u64, elt: Type_Id, scalable: bool) -> Type_Id {
    return intern_type(ifx scalable then Type_Kind.SVECTOR else .VECTOR, 0, n, .[elt]);
}
type_func :: (ret: Type_Id, params: [] Type_Id, vararg: bool) -> Type_Id {
    subs: [..] Type_Id; subs.allocator = temp;
    array_add(*subs, ret);
    for params array_add(*subs, it);
    return intern_type(.FUNC, ifx vararg then cast(u8) TYF_VARARG else 0, 0, subs);
}
type_literal_struct :: (elts: [] Type_Id, packed: bool) -> Type_Id {
    flags: u8 = TYF_LITERAL;
    if packed flags |= TYF_PACKED;
    return intern_type(.STRUCT, flags, 0, elts);
}
// Identified struct: fresh row, body set later.
type_named_struct :: (name: string) -> Type_Id {
    row: Type_Row;
    row.kind = .STRUCT; row.flags = TYF_OPAQUE; row.name = name;
    return new_type_row(row);
}
set_struct_body :: (t: Type_Id, elts: [] Type_Id, packed: bool) {
    r := *ir.types[t];
    r.flags &= ~cast(u8)(TYF_OPAQUE | TYF_PACKED | TYF_SIZED);
    if packed r.flags |= TYF_PACKED;
    r.sub = cast(u32) ir.type_list.count; r.nsub = cast(u32) elts.count;
    for elts array_add(*ir.type_list, it);
    dl_layout_gen += 1;   // cached struct layouts (datalayout.jai) may contain this type
}

type_kind :: inline (t: Type_Id) -> Type_Kind { return ir.types[t].kind; }
type_sub  :: inline (t: Type_Id, i: u32) -> Type_Id { return ir.type_list[ir.types[t].sub + i]; }
type_nsub :: inline (t: Type_Id) -> u32 { return ir.types[t].nsub; }
type_int_width :: inline (t: Type_Id) -> u32 { return cast(u32) ir.types[t].a; }
type_elem :: inline (t: Type_Id) -> Type_Id { return type_sub(t, 0); }
type_count :: inline (t: Type_Id) -> u64 { return ir.types[t].a; }
is_vector_type :: inline (t: Type_Id) -> bool { k := type_kind(t); return k == .VECTOR || k == .SVECTOR; }
scalar_type :: inline (t: Type_Id) -> Type_Id { if is_vector_type(t) return type_elem(t); return t; }
is_fp_kind :: inline (k: Type_Kind) -> bool { return k >= .HALF && k <= .PPC_FP128; }
is_fp_type :: inline (t: Type_Id) -> bool { return is_fp_kind(type_kind(t)); }
is_int_type :: inline (t: Type_Id) -> bool { return type_kind(t) == .INT; }
is_ptr_type :: inline (t: Type_Id) -> bool { return type_kind(t) == .PTR; }
is_first_class :: (t: Type_Id) -> bool { k := type_kind(t); return k != .VOID && k != .FUNC; }
func_ret :: inline (ft: Type_Id) -> Type_Id { return type_sub(ft, 0); }
func_nparams :: inline (ft: Type_Id) -> u32 { return type_nsub(ft) - 1; }
func_param :: inline (ft: Type_Id, i: u32) -> Type_Id { return type_sub(ft, i + 1); }
func_vararg :: inline (ft: Type_Id) -> bool { return (ir.types[ft].flags & TYF_VARARG) != 0; }
is_aggregate :: (t: Type_Id) -> bool { k := type_kind(t); return k == .STRUCT || k == .ARRAY; }

// Number of bits of an fp type's significand precision (APFloat semantics).
fp_semantics :: (k: Type_Kind) -> (precision: s32, max_exp: s32, min_exp: s32, bits: s32) {
    if k == {
        case .HALF;     return 11, 15, -14, 16;
        case .BFLOAT;   return 8, 127, -126, 16;
        case .FLOAT;    return 24, 127, -126, 32;
        case .DOUBLE;   return 53, 1023, -1022, 64;
        case .X86_FP80; return 64, 16383, -16382, 80;
        case .FP128;    return 113, 16383, -16382, 128;
        case .PPC_FP128; return 106, 1023, -1022, 128;
        case .PPC_LEGACY; return 106, 1023, -1022 + 53, 128;
        case .PPC_LEGACY_EXT; return 106, 1023, -1022, 128;
    }
    return 0, 0, 0, 0;
}

// Primitive size in bits (for constant word counts).
type_bits :: inline (t: Type_Id) -> u32 {
    k := type_kind(t);
    if k == .INT || k == .BYTE return cast(u32) ir.types[t].a;
    if is_fp_kind(k) { p, mx, mn, b := fp_semantics(k); return cast(u32) b; }
    return 0;
}
words_for_bits :: inline (bits: u32) -> u32 { return (bits + 63) / 64; }

// ---------------------------------------------------------------- values API

new_value :: (kind: Value_Kind, type: Type_Id, nops: u32, aux: u32 = 0) -> Value_Id {
    id := cast(Value_Id) ir.v_kind.count;
    if ir.v_kind.count >= ir.v_kind.allocated && ir.v_kind.count >= 4096 {
        // grow the value columns by 1.5x instead of array_add's 2x (memory only: erased values keep their ids, so
        // these columns get long, e.g. 1.4M values on calls/n8000 -O2, and the unused half of a doubling is RSS)
        n := ir.v_kind.count + ir.v_kind.count / 2;
        array_reserve(*ir.v_kind, n); array_reserve(*ir.v_type, n); array_reserve(*ir.v_name, n);
        array_reserve(*ir.v_first_use, n); array_reserve(*ir.v_ops, n); array_reserve(*ir.v_nops, n);
        array_reserve(*ir.v_cap, n); array_reserve(*ir.v_aux, n); array_reserve(*ir.v_md, n);
    }
    array_add(*ir.v_kind, kind);
    array_add(*ir.v_type, type);
    array_add(*ir.v_name, 0);
    array_add(*ir.v_first_use, NONE);
    start := use_rows_alloc(nops, id);
    array_add(*ir.v_ops, start);
    array_add(*ir.v_nops, nops);
    array_add(*ir.v_cap, nops);
    array_add(*ir.v_aux, aux);
    array_add(*ir.v_md, NONE);
    return id;
}

vkind :: inline (v: Value_Id) -> Value_Kind { return ir.v_kind[v]; }
vtype :: inline (v: Value_Id) -> Type_Id { return ir.v_type[v]; }
// Value names: a value's slot in ir.name_pool (0 = no name), 4 bytes per value instead of a 16-byte string
// (memory: erased values keep their ids, so the value columns get long; most values have no name)
vname :: inline (v: Value_Id) -> string { ix := ir.v_name[v]; if ix == 0 return ""; return ir.name_pool[ix]; }
vname_set :: (v: Value_Id, s: string) {
    ix := ir.v_name[v];
    if s.count == 0 {
        if ix != 0 { ir.name_pool[ix] = ""; array_add(*ir.name_pool_free, ix); ir.v_name[v] = 0; }
        return;
    }
    if ix == 0 {
        if ir.name_pool.count == 0 array_add(*ir.name_pool, "");   // slot 0: no name
        if ir.name_pool_free.count ix = pop(*ir.name_pool_free);
        else { ix = cast(u32) ir.name_pool.count; array_add(*ir.name_pool, ""); }
        ir.v_name[v] = ix;
    }
    ir.name_pool[ix] = s;
}
nops  :: inline (v: Value_Id) -> u32 { return ir.v_nops[v]; }
op_use :: inline (v: Value_Id, i: u32) -> Use_Id { return ir.v_ops[v] + i; }
op :: inline (v: Value_Id, i: u32) -> Value_Id { return ir.u_val[ir.v_ops[v] + i]; }

// Use-list primitives (llvm/include/llvm/IR/Use.h): new uses go to the FRONT of the list.
use_remove_from_list :: (u: Use_Id) {
    v := ir.u_val[u];
    if v == NONE return;
    nxt := ir.u_next[u];
    prv := ir.u_prev[u];
    if prv == NONE ir.v_first_use[v] = nxt;
    else ir.u_next[prv] = nxt;
    if nxt != NONE ir.u_prev[nxt] = prv;
    ir.u_next[u] = NONE; ir.u_prev[u] = NONE;
}
use_add_to_list :: (u: Use_Id, v: Value_Id) {
    head := ir.v_first_use[v];
    ir.u_next[u] = head;
    ir.u_prev[u] = NONE;
    if head != NONE ir.u_prev[head] = u;
    ir.v_first_use[v] = u;
}
// Use::set
use_set :: (u: Use_Id, v: Value_Id) {
    if ir.u_val[u] != NONE use_remove_from_list(u);
    ir.u_val[u] = v;
    if v != NONE use_add_to_list(u, v);
}
set_op :: inline (user: Value_Id, i: u32, v: Value_Id) { use_set(ir.v_ops[user] + i, v); }

has_uses :: inline (v: Value_Id) -> bool { return ir.v_first_use[v] != NONE; }
num_uses :: (v: Value_Id) -> int {
    n := 0; u := ir.v_first_use[v];
    while u != NONE { n += 1; u = ir.u_next[u]; }
    return n;
}

// User::growHungoffUses: allocate a new operand range at the end of the use table, copy the old operands in operand
// order with Use::operator= (which is Use::set, so each copied use goes to the FRONT of its value's use list), then
// destroy the old uses. Growing therefore reorders use lists, exactly like LLVM.
grow_ops :: (user: Value_Id, cap: u32) {
    if ir.v_cap[user] >= cap return;
    old := ir.v_ops[user];
    n := ir.v_nops[user];
    old_cap := ir.v_cap[user];
    start := use_rows_alloc(cap, user);
    for i: 0..cast(s64)n-1 {
        ou := old + cast(u32) i;
        nu := start + cast(u32) i;
        ir.u_aux[nu] = ir.u_aux[ou];
        use_set(nu, ir.u_val[ou]);
    }
    for i: 0..cast(s64)n-1 {
        ou := old + cast(u32) i;
        use_set(ou, NONE);
        ir.u_user[ou] = NONE;
    }
    ir.v_ops[user] = start;
    ir.v_cap[user] = cap;
    use_rows_release(old, old_cap);
}

// Use-row recycling (performance: calls/n8000 -O2 creates 2.8M use rows for ~150K live ones, 84 MB of columns).
// The operand range of an erased instruction, and the old range of grow_ops, are reused for a new value with
// exactly that many operands, but only after the pass (recycle_erased_inst_rows, at reset_temporary_storage): code
// may still read an erased instruction's (dropped) operands until then. Use lists are linked lists, so which rows a
// value gets doesn't change any use-list order; nothing iterates a table keyed by Use_Id or orders uses by id
// outside the parser, which runs with recycling paused (parse_module; it sorts uses by id = creation order).
USE_RANGE_RECYCLE_MAX :: 16;
use_ranges_free: [USE_RANGE_RECYCLE_MAX + 1] [..] Use_Id;
use_ranges_pending: [..] [2] u32;   // (start, cap) released this pass
use_rows_recycle_paused := 0;
use_rows_alloc :: (n: u32, user: Value_Id) -> Use_Id {
    if n == 0 return cast(Use_Id) ir.u_val.count;
    if n <= USE_RANGE_RECYCLE_MAX && use_ranges_free[n].count && !use_rows_recycle_paused {
        start := pop(*use_ranges_free[n]);
        for 0..cast(s64)n-1 {
            u := start + cast(u32) it;
            ir.u_val[u] = NONE; ir.u_user[u] = user; ir.u_next[u] = NONE; ir.u_prev[u] = NONE; ir.u_aux[u] = NONE;
        }
        return start;
    }
    start := cast(Use_Id) ir.u_val.count;
    for 0..cast(s64)n-1 {
        array_add(*ir.u_val, NONE);
        array_add(*ir.u_user, user);
        array_add(*ir.u_next, NONE);
        array_add(*ir.u_prev, NONE);
        array_add(*ir.u_aux, NONE);
    }
    return start;
}
use_rows_release :: (start: Use_Id, cap: u32) {
    if cap == 0 || cap > USE_RANGE_RECYCLE_MAX return;
    use_ranges_pending.allocator = context.default_allocator;
    array_add(*use_ranges_pending, .[start, cap]);
}
recycle_released_use_rows :: () {
    for use_ranges_pending {
        start := it[0]; cap := it[1];
        // only a range whose rows are all out of every use list (defensive: a row past nops that still holds a
        // value would be corrupted by reuse)
        clean := true;
        for k: 0..cast(s64)cap-1 if ir.u_val[start + cast(u32) k] != NONE { clean = false; break; }
        if !clean continue;
        use_ranges_free[cap].allocator = context.default_allocator;
        array_add(*use_ranges_free[cap], start);
    }
    use_ranges_pending.count = 0;
}

// Append an operand (PHINode::addIncoming, SwitchInst::addCase, IndirectBrInst::addDestination, ...), growing the
// reserved space by the owning class's growOperands policy.
add_op :: (user: Value_Id, v: Value_Id, aux: Value_Id = NONE) -> u32 {
    n := ir.v_nops[user];
    if n + 1 > ir.v_cap[user] {
        newcap: u32;
        op := ifx vkind(user) == .INST then inst_op(user) else .NONE_OP;
        if op == .PHI { newcap = n + n / 2; if newcap < 2 newcap = 2; }
        else if op == .SWITCH newcap = n * 3;
        else if op == .INDIRECTBR newcap = n * 2;
        else if op == .LANDINGPAD newcap = (max(n, 1) + 0) * 2;
        else newcap = max(n * 2, 4);
        if newcap < n + 1 newcap = n + 1;
        grow_ops(user, newcap);
    }
    ir.v_nops[user] = n + 1;
    u := ir.v_ops[user] + n;
    ir.u_aux[u] = aux;
    use_set(u, v);
    return n;
}

drop_all_references :: (user: Value_Id) {
    start := ir.v_ops[user];
    for i: 0..cast(s64)ir.v_nops[user]-1 use_set(start + cast(u32) i, NONE);
}

// Value::replaceAllUsesWith (llvm/lib/IR/Value.cpp doRAUW): take the head use each time.
// Constant users are re-uniqued like Constant::handleOperandChange.
// ValueHandleBase::ValueIsRAUWd without moving any use: every value handle (and callback handle) of `old` follows
value_is_rauwd :: (old: Value_Id, new: Value_Id) {
    ac_note_rauw(old, new);
    scev_note_rauw(old, new);
    vh_note_rauw(old, new);
    lvi_note_rauw(old);
    cg_vh_note_rauw(old, new);
    vmap_note_rauw(old, new);
}

replace_all_uses_with :: (old: Value_Id, new: Value_Id) {
    ac_note_rauw(old, new);   // AssumptionCache's AffectedValueCallbackVH::allUsesReplacedWith
    scev_note_rauw(old, new); // ScalarEvolution's SCEVCallbackVH / SCEVUnknown::allUsesReplacedWith (scev_update.jai)
    vh_note_rauw(old, new);   // WeakTrackingVH / TrackingVH (value_handles.jai)
    cg_vh_note_rauw(old, new);   // CGSCCUpdateResult::IndirectVHs (cgscc_pm.jai)
    vmap_note_rauw(old, new);    // tracking Value_Maps (value_mapper.jai)
    lvi_note_rauw(old);       // LazyValueInfo's LVIValueHandle::allUsesReplacedWith (lazy_value_info.jai)
    while ir.v_first_use[old] != NONE {
        u := ir.v_first_use[old];
        user := ir.u_user[u];
        if is_constant_kind(vkind(user)) && !is_global_value(vkind(user)) {
            constant_handle_operand_change(user, old, new);
            continue;
        }
        use_set(u, new);
    }
    // Value::replaceAllUsesWith also does ValueAsMetadata::handleRAUW (isUsedByMetadata). Not ported here (the
    // callers handle it): a constant becoming a local value, and a local moving to another function (both drop the
    // metadata, replaceAllUsesWith(nullptr)).
    if !is_constant_kind(vkind(old)) {
        fo := rauw_local_fn(old); fn := rauw_local_fn(new);
        if !(fo != NONE && fn != NONE && fo != fn) md_value_replace(old, new);
    }
}
rauw_local_fn :: (v: Value_Id) -> Value_Id {
    k := vkind(v);
    if k == .INST { p := inst(v).parent; if p == NONE return NONE; return block(p).parent; }
    if k == .ARGUMENT return arg_parent(v);
    return NONE;
}

// ---------------------------------------------------------------- names / symbol tables

// A function's symbol table: only looked up, never iterated (so its slot order doesn't matter), with a word-at-a-time
// string hash (performance: inlined names grow long, e.g. "a.i.i.i...", and fnv1a hashes them byte by byte).
Local_Symtab :: Table(string, Value_Id, given_hash_function = symtab_str_hash);
symtab_str_hash :: (s: string) -> u32 {
    h: u64 = 0x9E3779B97F4A7C15 ^ cast(u64) s.count;
    p := s.data;
    n := s.count;
    while n >= 8 {
        w := (cast(*u64) p).*;
        h = (h ^ w) * 0xFF51AFD7ED558CCD;
        h ^= h >> 32;
        p += 8; n -= 8;
    }
    if n > 0 {
        // w = the n tail bytes little-endian (two overlapping loads; the same value as a byte loop)
        w: u64 = ---;
        if n >= 4 {
            w = cast(u64) (cast(*u32) p).* | ((cast(u64) (cast(*u32) (p + n - 4)).*) << (8 * cast(u64) (n - 4)));
        } else {
            w = cast(u64) p[0] | ((cast(u64) p[n / 2]) << (8 * cast(u64) (n / 2))) | ((cast(u64) p[n - 1]) << (8 * cast(u64) (n - 1)));
        }
        h = (h ^ w) * 0xFF51AFD7ED558CCD;
        h ^= h >> 32;
    }
    h *= 0xC4CEB9FE1A85EC53;
    return cast,trunc(u32) (h >> 32);
}
new_symtab :: () -> s32 {
    t: Local_Symtab;
    array_add(*ir.symtabs, t);
    array_add(*ir.symtab_last, 0);
    return cast(s32)(ir.symtabs.count - 1);
}

value_symtab :: (v: Value_Id) -> s32 {
    k := vkind(v);
    if is_global_value(k) return -1;
    fnv := value_function(v);
    if fnv == NONE return -2;
    return ir.globals[ir.v_aux[fnv]].symtab;
}

value_function :: (v: Value_Id) -> Value_Id {
    k := vkind(v);
    if k == .ARGUMENT return arg_parent(v);
    if k == .BLOCK return ir.blocks[ir.v_aux[v]].parent;
    if k == .INST {
        b := ir.insts[ir.v_aux[v]].parent;
        if b == NONE return NONE;
        return ir.blocks[ir.v_aux[b]].parent;
    }
    return NONE;
}

// Arguments store their parent function in a side array.
arg_parents: [..] Value_Id;   // indexed by v_aux of ARGUMENT (= argument row)
arg_numbers: [..] u32;
arg_parent :: inline (v: Value_Id) -> Value_Id { return arg_parents[ir.v_aux[v]]; }

// ValueSymbolTable::makeUniqueName
make_unique_name :: (tab: *$T, last: *u32, base_in: string, v: Value_Id, is_global: bool, max_size: s64 = -1) -> string {
    base := base_in;
    while true {
        last.* += 1;
        s := tconcat(base, ifx is_global then "." else "", tdec(last.*));
        // retry with a shorter base when MaxNameSize is exceeded
        if max_size > -1 && s.count > max_size { base = slice(base, 0, base.count - (s.count - max_size)); continue; }
        if !table_contains(tab, s) {
            s = intern_str(s);
            table_add(tab, s, v);
            return s;
        }
    }
    return "";
}

// Value::setName: inserts into the symbol table, uniquing on conflict.
set_name :: (v: Value_Id, name_in: string) {
    name := name_in;
    // Value::setNameImpl: getSymTab fails for constants (other than GlobalValues), so their name never changes
    if ir.v_kind[v] >= .C_INT && ir.v_kind[v] <= .INLINE_ASM return;
    old := vname(v);
    if old == name return;
    // Function::HasLLVMReservedName follows the name
    defer if ir.v_kind[v] == .FUNCTION glob(v).intrinsic = begins_with(vname(v), "llvm.");
    st := value_symtab(v);
    remove_old :: (old: string, st: s32) {
        if old.count == 0 return;
        if st == -1 table_remove(*ir.m_symtab, old);
        else if st >= 0 {
            t := *ir.symtabs[st];
            table_remove(t, old);
            // Shrink a function's table that emptied out (Hash_Table never shrinks: on calls/n8000 every function
            // kept the capacity of its peak during inlining, ~86 MB). Local symbol tables are only looked up, never
            // iterated, so their slot layout does not matter.
            if t.allocated > 64 && t.count * 8 < t.allocated {
                n := 32;
                while n < t.count * 2 n *= 2;
                expand(t, n);
            }
            // a local name (heap, owned by the value and its symbol table entry) is freed at the next pass boundary
            // (code may still hold the string until then, e.g. take_name)
            name_free_list.allocator = context.default_allocator;
            array_add(*name_free_list, old);
        }
    }
    if name.count == 0 { remove_old(old, st); vname_set(v, ""); return; }
    if st == -2 { vname_set(v, intern_str(name)); return; }
    // ValueSymbolTable::createValueName: a function's table caps names at -non-global-value-max-name-size (1024)
    if st >= 0 && name.count > NON_GLOBAL_VALUE_MAX_NAME_SIZE name = slice(name, 0, NON_GLOBAL_VALUE_MAX_NAME_SIZE);
    // Value::setNameImpl creates the new name while the old one is still in the table (so renaming %bb1 to "bb"
    // when "bb" is taken gives "bb2", not "bb1"), then removes the old one
    insert :: (tab: *$T, last: *u32, name: string, v: Value_Id, st: s32) -> string {
        found, entry, hash := find_or_add_slot(tab, name);   // one probe walk for the lookup and the insertion
        if found return make_unique_name(tab, last, name, v, st == -1, ifx st >= 0 then NON_GLOBAL_VALUE_MAX_NAME_SIZE else -1);
        new_name := intern_str(name);
        if !entry { table_add(tab, new_name, v); return new_name; }
        entry.hash = hash; entry.key = new_name; entry.value = v;
        return new_name;
    }
    new_name: string;
    if st == -1 new_name = insert(*ir.m_symtab, *ir.m_last_unique, name, v, st);
    else new_name = insert(*ir.symtabs[st], *ir.symtab_last[st], name, v, st);
    remove_old(old, st);
    vname_set(v, new_name);
}
NON_GLOBAL_VALUE_MAX_NAME_SIZE :: 1024;   // Function.cpp -non-global-value-max-name-size
// Names of local values that left their symbol table (renamed or erased), freed by reset_temporary_storage: they
// used to be kept for the whole run (~100 MB of RSS on calls/n8000, where inlining names and drops millions).
name_free_list: [..] string;
free_dropped_names :: () {
    for name_free_list free(it.data,, allocator = context.default_allocator);
    name_free_list.count = 0;
}

lookup_global :: (name: string) -> Value_Id {
    found, v := table_find(*ir.m_symtab, name);
    if found return v;
    return NONE;
}

// ---------------------------------------------------------------- instruction / block lists

new_inst :: (op: Opcode, type: Type_Id, nops: u32) -> Value_Id {
    row: Inst_Row;
    row.op = op; row.parent = NONE; row.prev = NONE; row.next = NONE; row.ty2 = NONE;
    aux: u32 = ---;
    if inst_rows_free.count {
        aux = pop(*inst_rows_free);
        ir.insts[aux] = row;
    } else {
        aux = cast(u32) ir.insts.count;
        array_add(*ir.insts, row);
    }
    return new_value(.INST, type, nops, aux);
}
inst :: inline (v: Value_Id) -> *Inst_Row {
    #if DEAD_ROW_CHECK { if ir.v_aux[v] == inst_dead_row dead_row_read(v); }
    return *ir.insts[ir.v_aux[v]];
}
inst_op :: inline (v: Value_Id) -> Opcode {
    #if DEAD_ROW_CHECK { if ir.v_aux[v] == inst_dead_row dead_row_read(v); }
    return ir.insts[ir.v_aux[v]].op;
}

// Instruction rows are reused (values are not: ids stay unique, so no order changes). erase_inst queues the
// erased instruction; at the next pass boundary (reset_temporary_storage) its row goes to the free list and the
// dead value points at one shared dummy row (an erased instruction read in the same pass still sees its own row;
// several passes do). Before, every instruction ever created kept its 64-byte row (SPASS.ll -O2: 644K rows for
// ~150K live instructions; calls/n8000 ~2M).
DEAD_ROW_CHECK :: false;   // testing: fatal when an instruction erased in an earlier pass is read
inst_rows_pending: [..] Value_Id;
inst_rows_free: [..] u32;
inst_dead_row: u32 = NONE;
recycle_erased_inst_rows :: () {
    if inst_rows_pending.count == 0 { recycle_released_use_rows(); return; }
    if inst_dead_row == NONE {
        row: Inst_Row;
        row.op = .NONE_OP; row.parent = NONE; row.prev = NONE; row.next = NONE; row.ty2 = NONE;
        inst_dead_row = cast(u32) ir.insts.count;
        array_add(*ir.insts, row);
    }
    inst_rows_free.allocator = context.default_allocator;
    for inst_rows_pending {
        if ir.v_kind[it] != .DEAD || ir.v_aux[it] == inst_dead_row continue;
        array_add(*inst_rows_free, ir.v_aux[it]);
        ir.v_aux[it] = inst_dead_row;
        // its operand rows too (the erased value keeps no operands)
        use_rows_release(ir.v_ops[it], ir.v_cap[it]);
        ir.v_nops[it] = 0; ir.v_cap[it] = 0;
    }
    inst_rows_pending.count = 0;
    recycle_released_use_rows();
}
dead_row_read :: (v: Value_Id) {
    fatal("internal: instruction %% (erased in an earlier pass) read (DEAD_ROW_CHECK)", "%", v);
}

new_block :: (fnv: Value_Id) -> Value_Id {
    row: Block_Row;
    row.parent = fnv; row.first = NONE; row.last = NONE; row.prev = NONE; row.next = NONE;
    aux := cast(u32) ir.blocks.count;
    array_add(*ir.blocks, row);
    return new_value(.BLOCK, ir.t_label, 0, aux);
}
block :: inline (b: Value_Id) -> *Block_Row { return *ir.blocks[ir.v_aux[b]]; }

// BasicBlock trailing debug records (left by erasing the last instruction), keyed by block: 1 + record index
trailing_dbg_records: Table(Value_Id, u32);

block_append_inst :: (b: Value_Id, i: Value_Id) {
    defer if trailing_dbg_records.count {
        // Instruction::insertInto(BB, end()): adoptDbgRecords of the trailing marker
        found, first := table_find(*trailing_dbg_records, b);
        if found { table_remove(*trailing_dbg_records, b); attach_records_before(i, first); }
    }
    br := block(b);
    ir_ := inst(i);
    ir_.parent = b;
    ir_.prev = br.last;
    ir_.next = NONE;
    if br.last != NONE {
        // appending keeps a valid order valid (the new instruction is last)
        ir_.order = inst(br.last).order + 1;
        inst(br.last).next = i;
    } else {
        ir_.order = 0;
        br.first = i;
    }
    br.last = i;
}

inst_insert_before :: (i: Value_Id, pos: Value_Id) {
    b := inst(pos).parent;
    br := block(b);
    r := inst(i);
    r.parent = b;
    p := inst(pos).prev;
    r.prev = p; r.next = pos;
    inst(pos).prev = i;
    if p != NONE inst(p).next = i; else br.first = i;
    br.order_valid = false;   // BasicBlock::invalidateOrders (removal keeps the order valid: it stays monotonic)
}

inst_unlink :: (i: Value_Id) {
    r := inst(i);
    b := r.parent;
    if b == NONE return;
    br := block(b);
    if r.prev != NONE inst(r.prev).next = r.next; else br.first = r.next;
    if r.next != NONE inst(r.next).prev = r.prev; else br.last = r.prev;
    r.prev = NONE; r.next = NONE; r.parent = NONE;
}

erase_inst :: (i: Value_Id) {
    assert(!has_uses(i), "erasing an instruction that still has uses");
    // ~Value: ValueAsMetadata::handleDeletion, the records that refer to it refer to poison
    if vtype(i) != ir.t_void md_value_deleted(i);
    scev_note_erase(i);   // ScalarEvolution's value handles (scev_update.jai)
    vh_note_erase(i);     // WeakTrackingVH / TrackingVH (value_handles.jai)
    cg_vh_note_erase(i);  // CGSCCUpdateResult::IndirectVHs (cgscc_pm.jai)
    vmap_note_erase(i);   // tracking Value_Maps (value_mapper.jai)
    lvi_note_erase(i);    // LazyValueInfo's LVIValueHandle::deleted (lazy_value_info.jai)
    // Instruction::handleMarkerRemoval / DbgMarker::removeMarker: debug records move to the front of the next
    // instruction's records
    if inst(i).records {
        nx := inst(i).next;
        if nx == NONE {
            // the block's last instruction: the records become the block's trailing records
            // (BasicBlock::setTrailingDbgRecords), adopted by the next instruction inserted at the end
            b := inst(i).parent;
            if b == NONE fatal("internal: erasing an unlinked instruction that has debug records attached");
            first := inst(i).records;
            x := first;
            while x != 0 { ir.dbg_records[x - 1].owner = NONE; if ir.dbg_records[x - 1].next == 0 break; x = ir.dbg_records[x - 1].next; }
            found, old := table_find(*trailing_dbg_records, b);
            if found {
                y := old;
                while ir.dbg_records[y - 1].next != 0 y = ir.dbg_records[y - 1].next;
                ir.dbg_records[y - 1].next = first;
            } else table_set(*trailing_dbg_records, b, first);
            inst(i).records = 0;
        }
    }
    if inst(i).records {
        nx := inst(i).next;
        first := inst(i).records;
        x := first;
        ir.dbg_records[x - 1].owner = nx;
        while ir.dbg_records[x - 1].next != 0 { x = ir.dbg_records[x - 1].next; ir.dbg_records[x - 1].owner = nx; }
        ir.dbg_records[x - 1].next = inst(nx).records;
        inst(nx).records = first;
        inst(i).records = 0;
    }
    if vname(i).count set_name(i, "");
    inst_unlink(i);
    drop_all_references(i);
    ir.v_md[i] = NONE;
    ir.v_kind[i] = .DEAD;
    inst_rows_pending.allocator = context.default_allocator;
    array_add(*inst_rows_pending, i);   // its row is reused after the pass (recycle_erased_inst_rows)
}

fn_append_block :: (fnv: Value_Id, b: Value_Id) {
    g := *ir.globals[ir.v_aux[fnv]];
    br := block(b);
    br.parent = fnv;
    br.prev = g.last_block; br.next = NONE;
    if g.last_block != NONE block(g.last_block).next = b; else g.first_block = b;
    g.last_block = b;
}
fn_unlink_block :: (fnv: Value_Id, b: Value_Id) {
    g := *ir.globals[ir.v_aux[fnv]];
    br := block(b);
    if br.prev != NONE block(br.prev).next = br.next; else g.first_block = br.next;
    if br.next != NONE block(br.next).prev = br.prev; else g.last_block = br.prev;
    br.prev = NONE; br.next = NONE;
}

// ---------------------------------------------------------------- globals

new_global :: (kind: Value_Kind, value_type: Type_Id, addrspace: u32, nops: u32) -> Value_Id {
    row: Global_Row;
    row.value_type = value_type;
    row.addrspace = addrspace;
    aux := cast(u32) ir.globals.count;
    array_add(*ir.globals, row);
    return new_value(kind, type_ptr(addrspace), nops, aux);
}
glob :: inline (v: Value_Id) -> *Global_Row { return *ir.globals[ir.v_aux[v]]; }

new_function :: (ft: Type_Id, name: string, addrspace: u32) -> Value_Id {
    // operands: personality, prefix, prologue (hung off, like LLVM)
    f := new_global(.FUNCTION, ft, addrspace, 3);
    g := glob(f);
    g.symtab = new_symtab();
    np := func_nparams(ft);
    g.nargs = np;
    g.arg_start = cast(Value_Id) ir.v_kind.count;
    for i: 0..cast(s64)np-1 {
        row := cast(u32) arg_parents.count;
        array_add(*arg_parents, f);
        array_add(*arg_numbers, cast(u32) i);
        new_value(.ARGUMENT, func_param(ft, cast(u32) i), 0, row);
    }
    if name.count {
        set_name(f, name);
        if begins_with(name, "llvm.") g.intrinsic = true;
    }
    return f;
}
fn_arg :: inline (f: Value_Id, i: u32) -> Value_Id { return glob(f).arg_start + i; }
is_declaration :: (v: Value_Id) -> bool {
    k := vkind(v);
    if k == .FUNCTION return glob(v).first_block == NONE;
    if k == .GLOBAL_VAR return !glob(v).has_init;
    return false;
}

remove_from_list :: (list: *[..] Value_Id, v: Value_Id) {
    for list.* if it == v { array_ordered_remove_by_index(list, it_index); return; }
}

erase_global :: (v: Value_Id) {
    // ~GlobalValue: removeDeadConstantUsers(), so constant expressions only metadata still refers to (a
    // ptrtoint of a deleted function in a #dbg_value) are destroyed and their metadata uses become poison
    remove_dead_constant_users(v);
    k := vkind(v);
    if k == .GLOBAL_VAR remove_from_list(*ir.m_globals, v);
    else if k == .FUNCTION remove_from_list(*ir.m_functions, v);
    else if k == .ALIAS remove_from_list(*ir.m_aliases, v);
    else if k == .IFUNC remove_from_list(*ir.m_ifuncs, v);
    if vname(v).count set_name(v, "");
    drop_all_references(v);
    ir.v_kind[v] = .DEAD;
}

// ---------------------------------------------------------------- constants

// Interning key for a constant: kind, type, payload, operands.
const_key_begin :: (kind: Value_Kind, type: Type_Id) -> *Key {
    k := *tmp_key; key_reset(k);
    key_u8(k, cast(u8) kind); key_u32(k, type);
    return k;
}

const_lookup_or_create :: (k: *Key, kind: Value_Kind, type: Type_Id, ops: [] Value_Id, aux: u32) -> Value_Id, bool {
    found, v := table_find(*ir.const_map, key_view(k));
    if found return v, false;
    keycopy := key_copy(k);
    v = new_value(kind, type, cast(u32) ops.count, aux);
    for ops set_op(v, cast(u32) it_index, it);
    table_add(*ir.const_map, keycopy, v);
    const_keys_set(v, keycopy);
    return v, true;
}

const_keys: Table(Value_Id, string);
const_keys_set :: (v: Value_Id, key: string) { table_set(*const_keys, v, key); }

norm_words :: (type: Type_Id, words: [] u64) -> [] u64 {
    n := words_for_bits(type_bits(scalar_type(type)));
    if n == words.count return words;
    r := NewArray(n, u64,, allocator = temp);
    if n > 0 for i: 0..n-1 if i < words.count r[i] = words[i];
    return r;
}

const_int_words :: (type: Type_Id, words_in: [] u64) -> Value_Id {
    {
        t := *ir.types[type];
        if t.kind == .INT && t.a <= 64 return const_int_small(type, ifx words_in.count then words_in[0] else 0);
    }
    return const_int_words_slow(type, words_in);
}
const_int_words_slow :: (type: Type_Id, words_in: [] u64) -> Value_Id {
    words := norm_words(type, words_in);
    // ConstantInt::get(VectorTy, 0) is ConstantVector::getSplat of a null value: zeroinitializer
    if is_vector_type(type) && type_kind(scalar_type(type)) == .INT {
        all_zero := true;
        for words if it != 0 all_zero = false;
        if all_zero return const_zero(type);
        // fixed-length: ConstantVector::getSplat -> ConstantDataVector (ConstantInt splats only with
        // -use-constant-int-for-fixed-length-splat). Scalable int splats stay ConstantInt-style (see NOTES.md).
        if type_kind(type) == .VECTOR && !opts.use_constant_int_for_fixed_length_splat {
            elt := const_int_words(scalar_type(type), words);
            n := cast(s64) type_count(type);
            elts := NewArray(n, Value_Id,, allocator = temp);
            for * elts it.* = elt;
            return const_aggregate(.C_VECTOR, type, elts);
        }
    }
    k := const_key_begin(.C_INT, type);
    for words key_u64(k, it);
    found, v := table_find(*ir.const_map, key_view(k));
    if found return v;
    aux := cast(u32) ir.words.count;
    for words array_add(*ir.words, it);
    v = const_lookup_or_create(k, .C_INT, type, .[], aux);
    return v;
}

// Truncate words to the scalar bit width.
mask_words :: (words: [] u64, bits: u32) {
    nw := words_for_bits(bits);
    for i: nw..words.count-1 words[i] = 0;
    r := bits % 64;
    if r != 0 && nw > 0 words[nw - 1] &= ((cast(u64)1) << r) - 1;
}

// A cache in front of const_map for one-word scalar integer constants (the common case: building and hashing the
// byte key of const_map was most of ConstantInt::get; ~10% of -passes=inline on calls/*). Only a lookup cache:
// misses go through const_int_words, so value ids are assigned exactly as before. A hit is checked to be still a
// C_INT (destroy_constant marks a constant DEAD; C_INT entries are never re-keyed: they have no operands).
Small_Int_Key :: struct { type: Type_Id; w: u64; }
small_int_key_hash :: (k: Small_Int_Key) -> u32 {
    x := k.w ^ ((cast(u64) k.type) << 47) ^ (cast(u64) k.type);
    return cast(u32) ((x * 11400714819323198485) >> 32);
}
small_int_key_eq :: (a: Small_Int_Key, b: Small_Int_Key) -> bool { return a.type == b.type && a.w == b.w; }
const_int_cache: Table(Small_Int_Key, Value_Id, small_int_key_hash, small_int_key_eq);
const_int_small :: (type: Type_Id, w: u64) -> Value_Id {
    key := Small_Int_Key.{type, w};
    p := table_find_pointer(*const_int_cache, key);
    if p && ir.v_kind[p.*] == .C_INT return p.*;
    words: [1] u64; words[0] = w;
    v := const_int_words_slow(type, words);
    const_int_cache.allocator = context.default_allocator;   // (a global: never in temp)
    table_set(*const_int_cache, key, v);
    return v;
}

const_int :: (type: Type_Id, value: u64) -> Value_Id {
    {
        t := *ir.types[type];
        if t.kind == .INT && t.a <= 64 { w: u64 = value & ap_mask64(cast(u32) t.a); return const_int_small(type, w); }
    }
    bits := type_bits(scalar_type(type));
    nw := words_for_bits(bits);
    w: [..] u64; w.allocator = temp;
    array_resize(*w, nw);
    w[0] = value;
    // sign-extend negative 64-bit values into the upper words
    if (cast,no_check(s64) value) < 0 for i: 1..nw-1 w[i] = 0xFFFF_FFFF_FFFF_FFFF;
    mask_words(w, bits);
    return const_int_words(type, w);
}
const_int_value :: inline (v: Value_Id) -> [] u64 {
    bits := type_bits(scalar_type(vtype(v)));
    nw := words_for_bits(bits);
    r: [] u64;
    r.data = ir.words.data + ir.v_aux[v];
    r.count = nw;
    return r;
}
const_int_zext :: (v: Value_Id) -> u64 { return ir.words[ir.v_aux[v]]; }
const_int_sext :: (v: Value_Id) -> s64 {
    bits := type_bits(scalar_type(vtype(v)));
    x := ir.words[ir.v_aux[v]];
    if bits >= 64 return cast,no_check(s64) x;
    sh := 64 - bits;
    return (cast,no_check(s64)(x << sh)) >> sh;
}

const_fp_words :: (type: Type_Id, words_in: [] u64) -> Value_Id {
    words := norm_words(type, words_in);
    k := const_key_begin(.C_FP, type);
    for words key_u64(k, it);
    found, v := table_find(*ir.const_map, key_view(k));
    if found return v;
    aux := cast(u32) ir.words.count;
    for words array_add(*ir.words, it);
    return const_lookup_or_create(k, .C_FP, type, .[], aux);
}
const_fp_value :: (v: Value_Id) -> [] u64 {
    bits := type_bits(scalar_type(vtype(v)));
    r: [] u64;
    r.data = ir.words.data + ir.v_aux[v];
    r.count = words_for_bits(bits);
    return r;
}

const_simple :: (kind: Value_Kind, type: Type_Id) -> Value_Id {
    // dense (kind, type) front cache of const_map (performance: erase_inst asks for the poison of every erased
    // value's type, ~200 instructions of key building and hashing). A hit is checked to still be that constant
    // (destroy_constant marks it DEAD); misses go through const_map, so ids are assigned as before.
    ki := cast(s64) kind - cast(s64) Value_Kind.C_NULL;
    cache := *const_simple_cache[ki];
    if type < cast(u32) cache.count {
        c := cache.*[type];
        if c != NONE && c < cast(u32) ir.v_kind.count && ir.v_kind[c] == kind && ir.v_type[c] == type return c;
    }
    k := const_key_begin(kind, type);
    v := const_lookup_or_create(k, kind, type, .[], 0);
    if type >= cast(u32) cache.count {
        cache.allocator = context.default_allocator;
        old := cache.count;
        array_resize(cache, max(cast(s64) type + 1, 2 * old, 256), initialize = false);
        for old..cache.count-1 cache.*[it] = NONE;
    }
    cache.*[type] = v;
    return v;
}
// indexed by kind - C_NULL (C_NULL, C_ZERO, C_TOKEN_NONE, C_UNDEF, C_POISON), then by type
const_simple_cache: [5] [..] Value_Id;
const_null  :: (type: Type_Id) -> Value_Id { return const_simple(.C_NULL, type); }
const_zero  :: (type: Type_Id) -> Value_Id { return const_simple(.C_ZERO, type); }
const_undef :: (type: Type_Id) -> Value_Id { return const_simple(.C_UNDEF, type); }
const_poison :: (type: Type_Id) -> Value_Id { return const_simple(.C_POISON, type); }

// Constant::getNullValue
const_null_value :: (type: Type_Id) -> Value_Id {
    k := type_kind(type);
    if k == .INT || k == .BYTE return const_int(type, 0);
    if is_fp_kind(k) { w: [2] u64; return const_fp_words(type, w); }
    if k == .PTR return const_null(type);
    if k == .TOKEN return const_simple(.C_TOKEN_NONE, type);
    if k == .VECTOR || k == .SVECTOR {
        ek := type_kind(type_elem(type));
        if is_fp_kind(ek) { w: [2] u64; return const_fp_words(type, w); }
        if ek == .PTR return const_null(type);
    }
    return const_zero(type);
}

is_null_value :: inline (v: Value_Id) -> bool {
    k := vkind(v);
    if !is_constant_kind(k) return false;   // (performance: inline answer for instructions and arguments)
    return is_null_value_slow(v);
}
is_null_value_slow :: (v: Value_Id) -> bool {
    k := vkind(v);
    if k == .C_INT {
        // fast path for the common one-word integer
        t := ir.v_type[v];
        if ir.types[t].kind == .INT && ir.types[t].a <= 64 return ir.words[ir.v_aux[v]] == 0;
    }
    if k == .C_NULL || k == .C_ZERO || k == .C_TOKEN_NONE return true;
    if k == .C_INT || k == .C_FP {
        for const_int_value(v) if it != 0 return false;
        if k == .C_FP {
            // +0.0 only (bit pattern zero)
        }
        return true;
    }
    return false;
}

// ConstantDataSequential: element values stored in words (one u64 per element; fp as bit pattern).
const_data :: (type: Type_Id, elts: [] u64) -> Value_Id {
    k := const_key_begin(.C_DATA, type);
    for elts key_u64(k, it);
    found, v := table_find(*ir.const_map, key_view(k));
    if found return v;
    aux := cast(u32) ir.words.count;
    for elts array_add(*ir.words, it);
    return const_lookup_or_create(k, .C_DATA, type, .[], aux);
}
const_data_count :: (v: Value_Id) -> u64 { return type_count(vtype(v)); }
const_data_elt :: (v: Value_Id, i: u64) -> u64 { return ir.words[ir.v_aux[v] + i]; }

const_aggregate_raw :: (kind: Value_Kind, type: Type_Id, ops: [] Value_Id) -> Value_Id {
    k := const_key_begin(kind, type);
    for ops key_u32(k, it);
    v := const_lookup_or_create(k, kind, type, ops, 0);
    return v;
}

// Can the element be stored in a ConstantDataSequential? (ConstantDataSequential::isElementTypeCompatible)
data_compatible_elt :: (t: Type_Id) -> bool {
    k := type_kind(t);
    if k == .HALF || k == .BFLOAT || k == .FLOAT || k == .DOUBLE return true;
    if k == .INT || k == .BYTE { w := type_int_width(t); return w == 8 || w == 16 || w == 32 || w == 64; }
    return false;
}

// ConstantArray::get / ConstantVector::get / ConstantStruct::get with LLVM's canonicalizations
// (llvm/lib/IR/Constants.cpp ConstantArray::getImpl, ConstantVector::getImpl, ConstantStruct::get).
const_aggregate :: (kind: Value_Kind, type: Type_Id, ops: [] Value_Id) -> Value_Id {
    f := const_aggregate_fold(kind, type, ops);
    if f != NONE return f;
    return const_aggregate_raw(kind, type, ops);
}
// The canonicalizations of const_aggregate (ConstantArray::getImpl / ConstantVector::getImpl / ConstantStruct::get
// before creating a ConstantArray/Vector/Struct); NONE = a plain aggregate.
const_aggregate_fold :: (kind: Value_Kind, type: Type_Id, ops: [] Value_Id) -> Value_Id {
    if kind == .C_STRUCT {
        is_zero := true; is_undef := false; is_poison := false;
        if ops.count {
            is_undef = vkind(ops[0]) == .C_UNDEF || vkind(ops[0]) == .C_POISON;
            is_poison = vkind(ops[0]) == .C_POISON;
            is_zero = is_null_value(ops[0]);
            if is_undef || is_zero {
                for ops {
                    if !is_null_value(it) is_zero = false;
                    if vkind(it) != .C_POISON is_poison = false;
                    if vkind(it) == .C_POISON || vkind(it) != .C_UNDEF is_undef = false;
                }
            }
        }
        if is_zero return const_zero(type);
        if is_poison return const_poison(type);
        if is_undef return const_undef(type);
        return NONE;
    }
    if ops.count == 0 return const_zero(type);   // ConstantArray::getImpl: an empty array is ConstantAggregateZero
    c := ops[0];
    all_same := true;
    for ops if it != c { all_same = false; break; }
    ck := vkind(c);
    if kind == .C_ARRAY {
        if all_same {
            if ck == .C_POISON return const_poison(type);
            if ck == .C_UNDEF return const_undef(type);
            if is_null_value(c) return const_zero(type);
        }
    } else {
        if all_same {
            if ck == .C_NULL return const_null(type);
            if is_null_value(c) return const_zero(type);
            if ck == .C_POISON return const_poison(type);
            if ck == .C_UNDEF return const_undef(type);
            if ck == .C_FP return const_fp_words(type, const_fp_value(c));
            // ConstantVector::getImpl: isSplatInt (-use-constant-int-for-fixed-length-splat) / isSplatByte
            if ck == .C_INT && (opts.use_constant_int_for_fixed_length_splat || type_kind(vtype(c)) == .BYTE) return const_int_words(type, const_int_value(c));
        }
    }
    et := type_elem(type);
    if data_compatible_elt(et) {
        want := ifx is_fp_type(et) then Value_Kind.C_FP else .C_INT;
        all_match := true;
        for ops if vkind(it) != want { all_match = false; break; }
        if all_match {
            elts: [..] u64; elts.allocator = temp;
            for ops array_add(*elts, ir.words[ir.v_aux[it]]);
            all_zero := true;
            for elts if it != 0 all_zero = false;
            if all_zero return const_zero(type);
            return const_data(type, elts);
        }
    }
    return NONE;
}

// Constant expression (getelementptr, casts, binary ops, ...). info carries op/flags/ty2/idx.
const_expr_key :: (op: Opcode, type: Type_Id, flags: u32, ty2: Type_Id, ops: [] Value_Id, extra: [] u32) -> *Key {
    k := const_key_begin(.C_EXPR, type);
    key_u8(k, cast(u8) op); key_u32(k, flags); key_u32(k, ty2);
    key_u32(k, cast(u32) extra.count); for extra key_u32(k, it);
    for ops key_u32(k, it);
    return k;
}
const_expr :: (op: Opcode, type: Type_Id, flags_in: u32, ty2: Type_Id, ops: [] Value_Id, extra: [] u32 = .[]) -> Value_Id {
    // GEPNoWrapFlags::inBounds() is InBounds|NUSW; the parser and some folds set only F_INBOUNDS, others both. Keep one
    // spelling so that equal getelementptr constants are uniqued to one value (found by scripts/fuzz: a folded
    // `getelementptr inbounds nuw (i8, ptr @g, i64 2)` was a second constant next to the parsed one, so InstCombine's
    // store-to-load forwarding, which compares pointers by identity, missed it).
    flags := flags_in;
    if op == .GEP && (flags & F_INBOUNDS) flags |= F_NUSW;
    k := const_expr_key(op, type, flags, ty2, ops, extra);
    found, v := table_find(*ir.const_map, key_view(k));
    if found return v;
    row: Inst_Row;
    row.op = op; row.flags = flags; row.ty2 = ty2;
    row.idx = cast(u32) ir.u32_pool.count; row.nidx = cast(u32) extra.count;
    // `extra` may be a view into u32_pool itself (e.g. an instruction's shuffle mask): copy before growing the pool
    ex := array_copy(extra,, allocator = temp);
    for ex array_add(*ir.u32_pool, it);
    aux := cast(u32) ir.cexpr.count;
    array_add(*ir.cexpr, row);
    v = const_lookup_or_create(k, .C_EXPR, type, ops, aux);
    return v;
}
cexpr :: inline (v: Value_Id) -> *Inst_Row { return *ir.cexpr[ir.v_aux[v]]; }

const_blockaddr :: (fnv: Value_Id, bb: Value_Id) -> Value_Id {
    k := const_key_begin(.C_BLOCKADDR, ir.t_ptr);
    key_u32(k, fnv); key_u32(k, bb);
    v := const_lookup_or_create(k, .C_BLOCKADDR, type_ptr(glob(fnv).addrspace), .[fnv, bb], 0);
    return v;
}

// Constant::handleOperandChange with the classes' handleOperandChangeImpl (llvm/lib/IR/Constants.cpp): when the
// changed constant folds to, or already exists as, another constant, every user moves to that one (RAUW, which
// reverses the order of the moved uses) and this one is destroyed; otherwise the constant is updated in place
// (ConstantUniqueMap::replaceOperandsInPlace), keeping its identity and use list.
constant_handle_operand_change :: (c: Value_Id, from: Value_Id, to: Value_Id) {
    n := nops(c);
    newops: [..] Value_Id; newops.allocator = temp;
    num_updated := 0; operand_no: u32 = 0;
    all_same := true;
    if n > 0 for i: 0..n-1 {
        o := op(c, i);
        if o == from { o = to; num_updated += 1; operand_no = i; }
        array_add(*newops, o);
        if o != to all_same = false;
    }
    kind := vkind(c);
    type := vtype(c);
    repl: Value_Id = NONE;
    k: *Key;
    if kind == .C_EXPR {
        // getWithOperands(OnlyIfReduced = true) does not fold here (our constant expressions are built folded)
        e := cexpr(c);
        extra: [] u32; extra.data = ir.u32_pool.data + e.idx; extra.count = e.nidx;
        k = const_expr_key(e.op, type, e.flags, e.ty2, newops, extra);
    } else if kind == .C_ARRAY || kind == .C_STRUCT || kind == .C_VECTOR {
        if kind != .C_VECTOR && all_same && is_null_value(to) repl = const_zero(type);
        else if kind != .C_VECTOR && all_same && (vkind(to) == .C_UNDEF || vkind(to) == .C_POISON) repl = const_undef(type);
        else if kind != .C_STRUCT repl = const_aggregate_fold(kind, type, newops);   // getImpl
        if repl == NONE { k = const_key_begin(kind, type); for newops key_u32(k, it); }
    } else if kind == .C_BLOCKADDR {
        k = const_key_begin(.C_BLOCKADDR, ir.t_ptr); key_u32(k, newops[0]); key_u32(k, newops[1]);
    } else if kind == .C_DSO_EQUIV || kind == .C_NO_CFI {
        k = const_key_begin(kind, type); key_u32(k, newops[0]);
    } else if kind == .C_PTRAUTH {
        k = const_key_begin(kind, type); for newops key_u32(k, it);
    } else {
        // generic: just move the use
        if n > 0 for i: 0..n-1 if op(c, i) == from { set_op(c, i, to); }
        return;
    }
    if repl == NONE {
        found, existing := table_find(*ir.const_map, key_view(k));
        if found repl = existing;
    }
    if repl == NONE {
        // replaceOperandsInPlace: re-key the constant and update its operands
        found, oldkey := table_find(*const_keys, c);
        if found {
            f2, cur := table_find(*ir.const_map, oldkey);
            if f2 && cur == c table_remove(*ir.const_map, oldkey);
        }
        if num_updated == 1 set_op(c, operand_no, to);
        else if n > 0 for i: 0..n-1 if op(c, i) == from set_op(c, i, to);
        newkey := key_copy(k);
        table_add(*ir.const_map, newkey, c);
        const_keys_set(c, newkey);
        return;
    }
    if repl == c return;
    replace_all_uses_with(c, repl);
    // destroyConstant: drop from the map and its operand uses
    found, key := table_find(*const_keys, c);
    if found {
        f2, cur := table_find(*ir.const_map, key);
        if f2 && cur == c table_remove(*ir.const_map, key);
    }
    drop_all_references(c);
    ir.v_kind[c] = .DEAD;
}

// ---------------------------------------------------------------- metadata API

// A direct-mapped cache in front of md_kind_map, keyed by the string's address (callers pass literals). A hit
// is confirmed by comparing the contents with the interned name, so a reused buffer can't return a wrong id.
Md_Kind_Cache_Entry :: struct { data: *u8; count: s64; id: u32; }
md_kind_cache: [256] Md_Kind_Cache_Entry;
md_kind_id :: (name: string) -> u32 {
    h := (cast(u64) name.data) >> 2;
    h = (h ^ (h >> 9) ^ cast(u64) name.count) & 255;
    e := *md_kind_cache[h];
    if e.data == name.data && e.count == name.count && e.data != null {
        s := ir.md_kind_names[e.id];
        if s.count == name.count && memcmp(s.data, name.data, s.count) == 0 return e.id;
    }
    found, id := table_find(*ir.md_kind_map, name);
    if !found {
        id = cast(u32) ir.md_kind_names.count;
        s := intern_str(name);
        array_add(*ir.md_kind_names, s);
        table_add(*ir.md_kind_map, s, id);
    }
    e.data = name.data; e.count = name.count; e.id = id;
    return id;
}

md_string :: (s: string) -> Md_Id {
    k := *md_key; key_reset(k); key_u8(k, 0); key_str(k, s);
    found, id := table_find(*ir.md_map, key_view(k));
    if found return id;
    row: Md_Row; row.kind = .STRING; row.str = intern_str(s);
    id = cast(Md_Id) ir.mds.count;
    array_add(*ir.mds, row);
    table_add(*ir.md_map, key_copy(k), id);
    return id;
}

// Value::IsUsedByMD as a dense flag: set when a value gets a ValueAsMetadata (never cleared; a set flag only means
// "look in md_map"), so RAUW / erase skip the md_map key lookup for the values that never had one
md_value_flag: [..] bool;
md_value_maybe :: inline (v: Value_Id) -> bool { return cast(s64) v < md_value_flag.count && md_value_flag[v]; }
md_value_flag_set :: (v: Value_Id) {
    if cast(s64) v >= md_value_flag.count {
        md_value_flag.allocator = context.default_allocator;
        array_resize(*md_value_flag, max(cast(s64) v + 1, 2 * md_value_flag.count, 1024));
    }
    md_value_flag[v] = true;
}
md_value :: (v: Value_Id) -> Md_Id {
    k := *md_key; key_reset(k); key_u8(k, 1); key_u32(k, v);
    found, id := table_find(*ir.md_map, key_view(k));
    if found return id;
    md_value_flag_set(v);
    row: Md_Row; row.kind = .VALUE; row.value = v;
    id = cast(Md_Id) ir.mds.count;
    array_add(*ir.mds, row);
    table_add(*ir.md_map, key_copy(k), id);
    return id;
}

md_tuple :: (ops: [] Md_Id, distinct: bool) -> Md_Id {
    k := *md_key;
    if !distinct {
        key_reset(k); key_u8(k, 2);
        for ops key_u32(k, it);
        found, id := table_find(*ir.md_map, key_view(k));
        if found return id;
    }
    row: Md_Row; row.kind = .TUPLE; row.distinct = distinct;
    row.ops = cast(u32) ir.md_ops.count; row.nops = cast(u32) ops.count;
    for ops array_add(*ir.md_ops, it);
    id := cast(Md_Id) ir.mds.count;
    array_add(*ir.mds, row);
    if !distinct table_add(*ir.md_map, key_copy(k), id);
    return id;
}

// Placeholder node for forward references (a temporary distinct tuple; its content is replaced later).
md_temp :: () -> Md_Id {
    row: Md_Row; row.kind = .TUPLE; row.distinct = true;
    id := cast(Md_Id) ir.mds.count;
    array_add(*ir.mds, row);
    return id;
}

md_op :: inline (m: Md_Id, i: u32) -> Md_Id { return ir.md_ops[ir.mds[m].ops + i]; }

// Instruction::setMetadata / GlobalObject::setMetadata: one attachment per kind, insertion order kept.
set_metadata :: (v: Value_Id, kind: u32, md: Md_Id) {
    // Value::setMetadata: MDAttachments::set erases every attachment of the kind (a global object can have several,
    // e.g. two parsed !dbg) and adds the new one; the first one is updated in place here (the order of attachments
    // of one kind is all that is observable, and only one is left)
    a := ir.v_md[v];
    prev: u32 = NONE;
    kept := false;
    while a != NONE {
        nx := ir.attaches[a].next;
        if ir.attaches[a].kind == kind {
            if md != NONE && !kept { ir.attaches[a].md = md; kept = true; prev = a; a = nx; continue; }
            if prev == NONE ir.v_md[v] = nx; else ir.attaches[prev].next = nx;
            a = nx;
            continue;
        }
        prev = a; a = nx;
    }
    if md == NONE || kept return;
    row: Attach_Row; row.kind = kind; row.md = md; row.next = NONE;
    id := cast(u32) ir.attaches.count;
    array_add(*ir.attaches, row);
    if prev == NONE ir.v_md[v] = id; else ir.attaches[prev].next = id;
}
add_metadata :: (v: Value_Id, kind: u32, md: Md_Id) {  // GlobalObject::addMetadata (allows duplicates)
    a := ir.v_md[v]; prev: u32 = NONE;
    while a != NONE { prev = a; a = ir.attaches[a].next; }
    row: Attach_Row; row.kind = kind; row.md = md; row.next = NONE;
    id := cast(u32) ir.attaches.count;
    array_add(*ir.attaches, row);
    if prev == NONE ir.v_md[v] = id; else ir.attaches[prev].next = id;
}
get_metadata :: (v: Value_Id, kind: u32) -> Md_Id {
    a := ir.v_md[v];
    while a != NONE { if ir.attaches[a].kind == kind return ir.attaches[a].md; a = ir.attaches[a].next; }
    return NONE;
}

// getAllMetadata: stable sort by kind id (dbg = 0 first).
Kind_Md :: struct { kind: u32; md: Md_Id; }
get_all_metadata :: (v: Value_Id, out: *[..] Kind_Md) {
    out.count = 0;
    a := ir.v_md[v];
    while a != NONE {
        array_add(out, .{ir.attaches[a].kind, ir.attaches[a].md});
        a = ir.attaches[a].next;
    }
    // insertion sort (stable)
    for i: 1..out.count-1 {
        x := out.*[i];
        j := i - 1;
        while j >= 0 && out.*[j].kind > x.kind { out.*[j + 1] = out.*[j]; j -= 1; }
        out.*[j + 1] = x;
    }
}

// ---------------------------------------------------------------- attributes API

attr_less :: (a: *Attr, b: *Attr) -> bool {
    as := a.kind == .STRING_ATTR; bs := b.kind == .STRING_ATTR;
    if !as {
        if bs return true;
        if a.kind != b.kind return a.kind < b.kind;
        return a.ival < b.ival;
    }
    if !bs return false;
    c := compare(a.key, b.key);
    if c != 0 return c < 0;
    return compare(a.val, b.val) < 0;
}

attr_key :: (k: *Key, a: *Attr) {
    key_u8(k, cast(u8) a.kind); key_u64(k, a.ival); key_u32(k, a.ty);
    key_str(k, a.key); key_str(k, a.val);
    key_u32(k, cast(u32) a.lo.count); for a.lo key_u64(k, it);
    key_u32(k, cast(u32) a.hi.count); for a.hi key_u64(k, it);
}

// AttributeSet::get: sorts, dedups by kind (last one wins like AttrBuilder), interns.
attr_set_get :: (attrs_in: [] Attr) -> u32 {
    if attrs_in.count == 0 return 0;
    attrs: [..] Attr; attrs.allocator = temp;
    for attrs_in {
        // AttrBuilder semantics: adding an attribute of an existing kind replaces it
        replaced := false;
        for * a: attrs {
            same := ifx it.kind == .STRING_ATTR then (a.kind == .STRING_ATTR && a.key == it.key) else a.kind == it.kind;
            if same { a.* = it; replaced = true; break; }
        }
        if !replaced array_add(*attrs, it);
    }
    for i: 1..attrs.count-1 {
        x := attrs[i];
        j := i - 1;
        while j >= 0 && attr_less(*x, *attrs[j]) { attrs[j + 1] = attrs[j]; j -= 1; }
        attrs[j + 1] = x;
    }
    k := *attr_key_buf; key_reset(k);
    for * attrs attr_key(k, it);
    found, id := table_find(*ir.attr_set_map, key_view(k));
    if found return id;
    if ir.attr_sets.count == 0 array_add(*ir.attr_sets, .{start = 0, count = 0});
    row: Attr_Set_Row; row.start = cast(u32) ir.attr_pool.count; row.count = cast(u32) attrs.count;
    for attrs {
        a := it;
        a.key = intern_str(a.key); a.val = intern_str(a.val);
        if a.lo.count { lo := NewArray(a.lo.count, u64); for a.lo lo[it_index] = it; a.lo = lo; }
        if a.hi.count { hi := NewArray(a.hi.count, u64); for a.hi hi[it_index] = it; a.hi = hi; }
        array_add(*ir.attr_pool, a);
        { k := cast(u32) a.kind; row.kinds[k >> 6] |= (cast(u64) 1) << (k & 63); }

    }
    for attrs if it.kind == .Memory { row.mem = it.ival; break; }   // (attr_set_find's first match)
    id = cast(u32) ir.attr_sets.count;
    array_add(*ir.attr_sets, row);
    table_add(*ir.attr_set_map, key_copy(k), id);
    return id;
}

attr_set_items :: inline (s: u32) -> [] Attr {
    r: [] Attr;
    if s == 0 return r;
    row := ir.attr_sets[s];
    r.data = ir.attr_pool.data + row.start;
    r.count = row.count;
    return r;
}

attr_set_has :: inline (s: u32, kind: Attr_Kind) -> bool {
    if s == 0 return false;
    k := cast(u32) kind;
    return (ir.attr_sets[s].kinds[k >> 6] & ((cast(u64) 1) << (k & 63))) != 0;
}
attr_set_find :: inline (s: u32, kind: Attr_Kind) -> *Attr {
    if !attr_set_has(s, kind) return null;
    items := attr_set_items(s);
    for * items if it.kind == kind return it;
    return null;
}

// Merge two sets (AttrBuilder::merge: b's attributes override a's).
attr_set_merge :: (a: u32, b: u32) -> u32 {
    if b == 0 return a;
    if a == 0 return b;
    // memo of (a, b) -> merged set: attribute sets are interned and immutable, and a hit only skips the lookup
    // attr_set_get would find anyway (the inliner merges the same pair once per inlined call: ~0.5% of SPASS -O2)
    key := ((cast(u64) a) << 32) | b;
    p := table_find_pointer(*attr_set_merge_memo, key);
    if p return p.*;
    attr_set_merge_memo.allocator = context.default_allocator;   // (a global: never in temp)
    all: [..] Attr; all.allocator = temp;
    for attr_set_items(a) array_add(*all, it);
    for attr_set_items(b) array_add(*all, it);
    r := attr_set_get(all);
    table_set(*attr_set_merge_memo, key, r);
    return r;
}
attr_set_merge_memo: Table(u64, u32);

attr_set_remove :: (s: u32, kind: Attr_Kind) -> u32 {
    if !attr_set_has(s, kind) return s;
    all: [..] Attr; all.allocator = temp;
    for attr_set_items(s) if it.kind != kind array_add(*all, it);
    return attr_set_get(all);
}

// AttributeList::get: trailing empty param sets are dropped.
attr_list_get :: (fn: u32, ret: u32, params_in: [] u32) -> u32 {
    np := params_in.count;
    while np > 0 && params_in[np - 1] == 0 np -= 1;
    if fn == 0 && ret == 0 && np == 0 return 0;
    k := *attr_key_buf; key_reset(k);
    key_u32(k, fn); key_u32(k, ret);
    if np > 0 for i: 0..np-1 key_u32(k, params_in[i]);
    found, id := table_find(*ir.attr_list_map, key_view(k));
    if found return id;
    if ir.attr_lists.count == 0 { e: Attr_List_Row; array_add(*ir.attr_lists, e); }
    row: Attr_List_Row; row.fn = fn; row.ret = ret;
    row.params = NewArray(np, u32);
    if np > 0 for i: 0..np-1 row.params[i] = params_in[i];
    id = cast(u32) ir.attr_lists.count;
    array_add(*ir.attr_lists, row);
    table_add(*ir.attr_list_map, key_copy(k), id);
    return id;
}
attr_list_fn  :: inline (l: u32) -> u32 { if l == 0 return 0; return ir.attr_lists[l].fn; }
attr_list_ret :: (l: u32) -> u32 { if l == 0 return 0; return ir.attr_lists[l].ret; }
attr_list_param :: (l: u32, i: u32) -> u32 {
    if l == 0 return 0;
    p := ir.attr_lists[l].params;
    if i >= p.count return 0;
    return p[i];
}
attr_list_with_fn :: (l: u32, fn: u32) -> u32 {
    if l == 0 return attr_list_get(fn, 0, .[]);
    r := ir.attr_lists[l];
    return attr_list_get(fn, r.ret, r.params);
}

// Module::appendModuleInlineAsm: a fragment with the same properties as the last one is merged into it
append_module_asm :: (text: string, features: string, cpu: string) {
    if text.count == 0 return;
    t := text;
    if t[t.count - 1] != #char "\n" t = tconcat(t, "\n");
    n := ir.module_asm.count;
    if n && ir.module_asm_features[n - 1] == features && ir.module_asm_cpu[n - 1] == cpu {
        ir.module_asm[n - 1] = intern_str(tconcat(ir.module_asm[n - 1], t));
        return;
    }
    array_add(*ir.module_asm, intern_str(t));
    array_add(*ir.module_asm_features, intern_str(features));
    array_add(*ir.module_asm_cpu, intern_str(cpu));
}

// ---------------------------------------------------------------- init

ir_init :: () {
    // Fixed metadata kinds (llvm/include/llvm/IR/FixedMetadataKinds.def)
    for FIXED_MD_KINDS md_kind_id(it);
    ir.t_void = type_simple(.VOID);
    ir.t_label = type_simple(.LABEL);
    ir.t_metadata = type_simple(.METADATA);
    ir.t_token = type_simple(.TOKEN);
    ir.t_i1 = type_int(1);
    ir.t_i8 = type_int(8);
    ir.t_i32 = type_int(32);
    ir.t_i64 = type_int(64);
    ir.t_ptr = type_ptr(0);
    array_add(*ir.attr_sets, .{start = 0, count = 0});
    e: Attr_List_Row; array_add(*ir.attr_lists, e);
    array_add(*ir.sync_scopes, "");          // system
    array_add(*ir.sync_scopes, "singlethread");
}

// Ids of fixed kinds used on hot paths (positions in FIXED_MD_KINDS, which ir_init registers first, in order).
MDK_DBG :: 0; MDK_TBAA :: 1; MDK_TBAA_STRUCT :: 5; MDK_INVARIANT_LOAD :: 6; MDK_ALIAS_SCOPE :: 7; MDK_NOALIAS :: 8;
MDK_INVARIANT_GROUP :: 16; MDK_NOALIAS_ADDRSPACE :: 41;
#run {
    assert(FIXED_MD_KINDS[MDK_TBAA] == "tbaa" && FIXED_MD_KINDS[MDK_TBAA_STRUCT] == "tbaa.struct");
    assert(FIXED_MD_KINDS[MDK_INVARIANT_LOAD] == "invariant.load" && FIXED_MD_KINDS[MDK_ALIAS_SCOPE] == "alias.scope");
    assert(FIXED_MD_KINDS[MDK_NOALIAS] == "noalias" && FIXED_MD_KINDS[MDK_INVARIANT_GROUP] == "invariant.group");
    assert(FIXED_MD_KINDS[MDK_NOALIAS_ADDRSPACE] == "noalias.addrspace" && FIXED_MD_KINDS[MDK_DBG] == "dbg");
}
FIXED_MD_KINDS :: string.[
    "dbg", "tbaa", "prof", "fpmath", "range", "tbaa.struct", "invariant.load", "alias.scope", "noalias",
    "nontemporal", "llvm.mem.parallel_loop_access", "nonnull", "dereferenceable", "dereferenceable_or_null",
    "make.implicit", "unpredictable", "invariant.group", "align", "llvm.loop", "type", "section_prefix",
    "absolute_symbol", "associated", "callees", "irr_loop", "llvm.access.group", "callback",
    "llvm.preserve.access.index", "vcall_visibility", "noundef", "annotation", "nosanitize", "func_sanitize",
    "exclude", "memprof", "callsite", "kcfi_type", "pcsections", "DIAssignID", "coro.outside.frame", "mmra",
    "noalias.addrspace", "callee_type", "nofree", "captures", "alloc_token", "implicit.ref", "nofpclass",
    "call_target", "inline_history", "elf_section_properties", "guid", "mem.cache_hint",
    "block.uniformity.profile", "callgraph",
];

// md_kind_id of a fixed kind, resolved at compile time (md_kind_id(literal) is a cache lookup per call)
md_fixed :: ($name: string) -> u32 #expand {
    #insert #run tprint("return %;", fixed_md_kind_index(name));
}
fixed_md_kind_index :: (name: string) -> s64 {
    for FIXED_MD_KINDS if it == name return it_index;
    assert(false, "md_fixed: '%' is not a fixed metadata kind", name);
    return -1;
}

// ---------------------------------------------------------------- small helpers

append_u64 :: (sb: *String_Builder, x: u64) {
    buf: [24] u8;
    n := 0;
    if x == 0 { append(sb, #char "0"); return; }
    while x > 0 { buf[n] = cast(u8)(#char "0" + x % 10); x /= 10; n += 1; }
    while n > 0 { n -= 1; append(sb, buf[n]); }
}
append_s64 :: (sb: *String_Builder, x: s64) {
    if x < 0 { append(sb, #char "-"); append_u64(sb, cast,no_check(u64)(-x)); }
    else append_u64(sb, cast(u64) x);
}

// no_inline: inlined, its two tprints (4 KB String_Builders, their memsets) gave every caller a 4+ KB frame and
// saved registers on its hot path (lex: ~50 instructions of overhead per token).
fatal :: no_inline (fmt: string, args: .. Any) {
    s := tprint(fmt, ..args);
    write_string(tprint("%: error: %\n", tool_name, s), to_standard_error = true);
    fatal_cleanup();
    exit(1);
}
// Every fatal-error exit calls this: removes a partially written output (llc streams its .s, mi_asm.jai).
fatal_cleanup_path: string;
fatal_cleanup :: () { if fatal_cleanup_path.count ir_c_unlink(temp_c_string(fatal_cleanup_path)); }
ir_c_unlink :: (path: *u8) -> s32 #foreign ir_libc "unlink";
ir_libc :: #system_library "libc";
// overlapping moves (std::move / memmove in LLVM's SmallVector insert and erase)
c_memmove :: (dst: *void, src: *void, n: u64) -> *void #foreign ir_libc "memmove";

tool_name := "opt";

// Basic without `temp` and reset_temporary_storage: ptemp.jai redefines both (a faster scratch allocator under the
// same name; Basic's own procedures such as tprint keep using Basic's temporary storage). The other files of the
// program rely on this import; they must not `#import "Basic"` themselves (that would bring Basic's `temp` back).
Basic :: #import "Basic";
using,except(temp, reset_temporary_storage, assert, array_add, array_reserve, array_resize, array_copy, append, tprint,
             array_insert_at, array_unordered_remove_by_index, array_ordered_remove_by_index, array_ordered_remove_by_value,
             array_add_if_unique, array_view, alloc_string, copy_string) Basic;

// A String_Builder declared the usual way zero-fills its 4 KB inline buffer (~1000 instructions with memset);
// declare it `sb: String_Builder = ---;` and call this instead (same state as a fresh builder: the buffer is set
// up lazily by init_string_builder on first use).
sb_init_fast :: inline (sb: *String_Builder, allocator: Allocator) {
    sb.initialized = false;
    sb.failed = false;
    sb.subsequent_buffer_size = -1;
    sb.allocator = allocator;
    sb.current_buffer = null;
}
// Basic's tprint (same result, same storage: Basic's temporary storage) without zero-filling the builder.
tprint :: no_inline (format_string: string, args: .. Any) -> string {   // (no_inline: its 4 KB builder would become the frame of every caller it is inlined into)
    builder: String_Builder = ---;
    sb_init_fast(*builder, Basic.temp);
    print_to_builder(*builder, format_string, ..args);
    return builder_to_string(*builder,, Basic.temp);
} @PrintLike

// append replaces Basic's (same result): the common case, an initialized builder whose current buffer has room, is
// a copy here; anything else goes to Basic's append (~65 instructions per call before; ~1.3M calls for lua's .s).
append :: inline (builder: *String_Builder, s: string) {
    if builder.initialized {
        b := builder.current_buffer;
        if !b  b = cast(*String_Builder.Buffer) builder.initial_bytes.data;
        if s.count <= b.allocated - b.count {
            memcpy((cast(*u8) b) + size_of(String_Builder.Buffer) + b.count, s.data, s.count);
            b.count += s.count;
            return;
        }
    }
    no_inline Basic.append(builder, s.data, s.count);
}
append :: inline (builder: *String_Builder, byte: u8) {
    if builder.initialized {
        b := builder.current_buffer;
        if !b  b = cast(*String_Builder.Buffer) builder.initial_bytes.data;
        if b.count < b.allocated {
            ((cast(*u8) b) + size_of(String_Builder.Buffer) + b.count).* = byte;
            b.count += 1;
            return;
        }
    }
    local_byte := byte;
    no_inline Basic.append(builder, *local_byte, 1);
}
append :: inline (builder: *String_Builder, s: *u8, length: s64) { append(builder, string.{length, s}); }

slice :: inline (s: string, index: s64, count_in: s64) -> string {   // String's slice with this file's assert
    count := count_in;
    assert(index >= 0 && count >= 0);   // (no message arguments: they would be built before the test, every call)
    if index >= s.count  return "";
    if index + count > s.count  count = s.count - index;
    c: string = ---;
    c.data  = s.data + index;
    c.count = count;
    return c;
}
// Basic's alloc_string / copy_string with this file's assert (same allocation through context.allocator)
alloc_string :: (count: int) -> string {
    assert(count >= 0);
    if !count return "";
    s: string = ---;
    s.data  = alloc(count);
    s.count = count;
    return s;
}
copy_string :: (s: string) -> string {
    if !s.count return "";
    copy := alloc_string(s.count);
    memcpy(copy.data, s.data, s.count);
    return copy;
}
begins_with :: inline (s: string, prefix: string) -> bool {
    if s.count < prefix.count  return false;
    return string.{prefix.count, s.data} == prefix;
}
ends_with :: inline (s: string, suffix: string) -> bool {
    if s.count < suffix.count  return false;
    return string.{suffix.count, s.data + s.count - suffix.count} == suffix;
}

// A builder's text without builder_to_string's copy (and its reset): a view of the inline buffer when nothing
// spilled into further buffers (valid while the builder is unchanged), else builder_to_string in temp.
sb_view :: (sb: *String_Builder) -> string {
    if !sb.initialized return "";
    if sb.current_buffer == null {
        b := cast(*String_Builder.Buffer) sb.initial_bytes.data;
        return string.{b.count, (cast(*u8) b) + size_of(String_Builder.Buffer)};
    }
    return builder_to_string(sb,, allocator = temp);
}

// assert and array_add replace Basic's (performance only, same behaviour). Basic's assert is a macro whose failure
// path (assert_helper -> tprint, a 4 KB String_Builder) the LLVM backend inlines into the caller: ~1000 of our
// procedures had a 4 KB stack frame and saved every callee-saved register on entry, among them array_add (via
// array_reserve's assert), ap_eq and known_bits. Here the failure path is a call that is never inlined, and
// array_add's growth is out of line.
assert :: (arg: bool, message := "", args: .. Any, loc := #caller_location) #no_debug #expand {
    if !arg && no_inline Basic.assert_helper(message, ..args, loc) then debug_break();
}

array_add :: inline (array: *[..] $T, item: T) #no_abc {
    if array.count >= array.allocated  array_grow_for_add(cast(*Resizable_Array) array, size_of(T));
    (array.data + array.count).* = item;
    array.count += 1;
}
array_add :: inline (array: *[..] $T) -> *T #no_abc {
    if array.count >= array.allocated  array_grow_for_add(cast(*Resizable_Array) array, size_of(T));
    result := array.data + array.count;
    ini :: initializer_of(T);
    #if ini {
        ini(result);
    } else {
        memset(result, 0, size_of(T));
    }
    array.count += 1;
    return result;
}
array_add :: (array: *[..] $T, to_append: ..T) {   // the multi-argument version, as Basic's
    new_count := array.count + to_append.count;
    if new_count > array.allocated {
        reserve := max(8, 2 * new_count);
        array_grow_heap(cast(*Resizable_Array) array, reserve, size_of(T));
    }
    memcpy(array.data + array.count, to_append.data, to_append.count * size_of(T));
    array.count += to_append.count;
}
// Basic's maybe_grow, out of line. Arrays in `temp` (most scratch arrays) go straight to ptemp's bump allocation:
// through Basic.array_reserve and the allocator interface this was ~100 instructions per growth, ~6% of -O2.
// The heap path is a separate procedure without Basic.array_reserve's inlined assert (whose failure path gave this
// procedure a 4 KB frame and six saved registers: ~45 instructions of overhead per growth, 3.4% of llc -O2).
// The first growth of a fresh `temp` array (83% of the 3.5M growths of llc -O2 lua; LLVM's SmallVectors use their
// inline storage there) takes 8 elements from the current ptemp block in leaf code: no register saves, no calls.
// Everything else (same result as ptemp_alloc / ptemp_resize) is array_grow_for_add_slow.
array_grow_for_add :: no_inline (array: *Resizable_Array, element_size: s64) {
    if array.data == null && array.allocator.proc == ptemp_proc {
        size := (8 * element_size + 7) & ~7;
        p := ptemp_state.cur;
        if size <= ptemp_state.end - p {
            ptemp_state.cur = p + size;
            ptemp_state.last = p;
            ptemp_state.bytes += size;
            array.data = p;
            array.allocated = 8;
            return;
        }
    }
    no_inline array_grow_for_add_slow(array, element_size);
}
array_grow_for_add_slow :: no_inline (array: *Resizable_Array, element_size: s64) {
    reserve := max(8, 2 * array.count);
    if array.allocator.proc == ptemp_proc {
        array.data = ptemp_resize(array.data, reserve * element_size, array.allocated * element_size);
        array.allocated = reserve;
        return;
    }
    no_inline array_grow_heap(array, reserve, element_size);
}
// Basic.array_reserve(array, reserve, element_size) for reserve > array.allocated (Basic.realloc's RESIZE call).
array_grow_heap :: no_inline (array: *Resizable_Array, reserve: s64, element_size: s64) {
    if !array.allocator.proc  remember_allocators(array);
    a := array.allocator;
    data: *void = ---;
    if a.proc == ptemp_proc  data = ptemp_resize(array.data, reserve * element_size, array.allocated * element_size);
    else data = a.proc(.RESIZE, reserve * element_size, array.allocated * element_size, array.data, a.data);
    if !data  no_inline array_grow_failed();
    array.data = data;
    array.allocated = reserve;
}
array_grow_failed :: () { Basic.assert(false, "array_grow_for_add: out of memory"); }

// array_reserve, array_resize and array_copy replace Basic's (same behaviour, same capacities): Basic's inline the
// assert of array_reserve (a 4 KB String_Builder frame and its register saves in every caller); here the growth is
// array_grow_heap, out of line.
array_reserve :: inline (array: *[..] $T, desired_items: s64) {
    if desired_items > array.allocated  array_grow_heap(cast(*Resizable_Array) array, desired_items, size_of(T));
}
array_reserve :: inline (array: *Resizable_Array, desired_items: s64, element_size: s64) {
    if desired_items > array.allocated  array_grow_heap(array, desired_items, element_size);
}
array_resize :: (array: *[..] $T, new_count: s64, $initialize := true) {
    old_count := array.count;
    if old_count == new_count return;
    if new_count > array.allocated  array_grow_heap(cast(*Resizable_Array) array, new_count, size_of(T));
    array.count = new_count;
    #if initialize {
        if new_count > old_count {
            ini :: initializer_of(T);
            #if ini {
                for old_count..new_count-1  inline ini(array.data + it);
            } else {
                memset(array.data + old_count, 0, (new_count - old_count) * size_of(T));
            }
        }
    }
}
array_resize :: (array: *[] $T, new_count: s64, $initialize := true) { Basic.array_resize(array, new_count, initialize); }
array_copy :: (dest: *[..] $T, source: [] T) {
    array_reserve(dest, source.count);
    memcpy(dest.data, source.data, source.count * size_of(T));
    dest.count = source.count;
}
array_copy :: (array: [] $T) -> [] T { return Basic.array_copy(array); }

// Decimal formatting without print's format-string machinery (~600 instructions per tprint): the same text as
// print("%", v) for an s64. fmt_int_to writes at most 20 bytes and returns the count.
fmt_int_to :: (dst: *u8, v: s64) -> s64 {
    buf: [20] u8 = ---;
    u: u64 = ifx v < 0 then (~cast,no_check(u64) v) + 1 else cast(u64) v;
    n := 20;
    while true { n -= 1; buf[n] = cast(u8) (#char "0" + u % 10); u /= 10; if u == 0 break; }
    k := 0;
    if v < 0 { dst[0] = #char "-"; k = 1; }
    memcpy(dst + k, buf.data + n, 20 - n);
    return k + 20 - n;
}
sb_append_int :: (sb: *String_Builder, v: s64) {
    buf: [20] u8 = ---;
    n := fmt_int_to(buf.data, v);
    append(sb, string.{n, buf.data});
}
// tprint("%", v) / tprint("%%..", parts...) equivalents in `temp` (ptemp: released with Basic's temp storage by
// reset_temporary_storage and the per-function marks of llc)
int_to_tstr :: (v: s64) -> string {
    p := cast(*u8) ptemp_alloc(20);
    return string.{fmt_int_to(p, v), p};
}
str_join :: (parts: .. string) -> string {
    n := 0;
    for parts n += it.count;
    p := cast(*u8) ptemp_alloc(n);
    k := 0;
    for parts { memcpy(p + k, it.data, it.count); k += it.count; }
    return string.{n, p};
}

// Basic's array procedures that assert, with this file's assert (failure path out of line; Basic's inlined
// assert_helper and its 4 KB String_Builder into every caller). Same behaviour.
array_view :: inline (array: [] $T, index: int) -> [] T { return array_view(array, index, array.count - index); }
array_view :: inline (array: [] $T, index: int, count_in: int) -> [] T {
    count := count_in;
    assert(index >= 0 && count >= 0);
    if index >= array.count  return .[];
    if index + count > array.count  count = array.count - index;
    result: [] T = ---;
    result.data = array.data + index;
    result.count = count;
    return result;
}
array_add_if_unique :: (array: *[..] $T, item: T, $compare: (T, T) -> bool = null) -> bool, s64 {
    found, index := array_find(array.*, item, compare);
    if found return false, index;
    array_add(array, item);
    return true, array.count-1;
}
array_insert_at :: (array: *[..] $T, item: T, index: int) {
    assert(index >= 0);
    assert(index <= array.count);
    if array.count >= array.allocated  array_grow_for_add(cast(*Resizable_Array) array, size_of(T));
    // the tail moves up by one: memmove beyond a few elements (the element loop was 9 instructions per element,
    // 35M on sqlite3 -O2 in LiveIntervalUnion inserts alone)
    n := array.count - index;
    if n > 4 c_memmove(array.data + index + 1, array.data + index, cast(u64) (n * size_of(T)));
    else { i := array.count; while i > index { (array.data + i).* = (array.data + i - 1).*; i -= 1; } }
    array.count += 1;
    (array.data + index).* = item;
}
array_unordered_remove_by_index :: inline (array_pointer: *[] $T, index: s64) {
    assert(index >= 0);
    assert(index < array_pointer.count);
    array := array_pointer.*;
    last_index := array_pointer.count - 1;
    if index != last_index  array[index] = array[last_index];
    array_pointer.count -= 1;
}
array_ordered_remove_by_value :: inline (array_pointer: *[] $T, item: T) -> bool {
    found, index := array_find(array_pointer.*, item);
    if found array_ordered_remove_by_index(array_pointer, index);
    return found;
}
array_ordered_remove_by_index :: inline (array_pointer: *[] $T, index: s64) {
    assert(index >= 0);
    assert(index < array_pointer.count);
    array := array_pointer.*;
    tail := array.count - 1 - index;
    if tail > 4 c_memmove(array.data + index, array.data + index + 1, cast(u64) (tail * size_of(T)));
    else for i : index..array.count-2 array[i] = array[i+1];
    array_pointer.count -= 1;
}

// SmallVector<Value *, 8> (and the visited sets SmallPtrSet<Value *, 8> made of one): 8 values inline, then temp.
// For the tiny visited sets and work lists of hot queries (stripPointerCasts, getUnderlyingObjects, ...), where a
// temp [..] cost an allocation on its first add. Iterate with `for`; add with smallv_add, smallv_pop.
// Don't copy one (data may point into the struct itself).
Small_Vec :: struct {
    count: s64;
    data: *Value_Id;
    cap: s64;
    inl: [8] Value_Id = ---;
}
smallv_add :: inline (s: *Small_Vec, v: Value_Id) {
    if s.count == s.cap smallv_grow(s);
    s.data[s.count] = v;
    s.count += 1;
}
smallv_grow :: (s: *Small_Vec) {
    if s.data == null { s.data = s.inl.data; s.cap = 8; return; }
    n := s.cap * 2;
    d := cast(*Value_Id) ptemp_alloc(n * size_of(Value_Id));
    memcpy(d, s.data, s.count * size_of(Value_Id));
    s.data = d; s.cap = n;
}
smallv_pop :: inline (s: *Small_Vec) -> Value_Id { s.count -= 1; return s.data[s.count]; }
smallv_has :: inline (s: *Small_Vec, v: Value_Id) -> bool {
    for i: 0..s.count - 1 if s.data[i] == v return true;
    return false;
}
for_expansion :: (s: *Small_Vec, body: Code, flags: For_Flags) #expand {
    #assert(flags == 0);
    for i: 0..s.count - 1 {
        `it_index := i;
        `it := s.data[i];
        #insert body;
    }
}
// String without slice, begins_with, ends_with (ir.jai defines them): String's slice asserts with Basic's assert, whose
// inlined failure path (tprint, a 4 KB String_Builder) became the frame of every hot procedure using slice (lex:
// ~50 instructions per token; begins_with ~45 per call, 0.9M calls on lua -O2).
String :: #import "String";
using,except(begins_with, ends_with, slice) String;
#import "Hash_Table";
