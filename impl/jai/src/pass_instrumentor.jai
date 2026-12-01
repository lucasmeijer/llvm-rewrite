// The Instrumentor ("instrumentor"): a port of llvm/lib/Transforms/IPO/Instrumentor.cpp (InstrumentorImpl, the
// instrumentation opportunities, IRTCallDescription), InstrumentorConfigFile.cpp (the JSON configuration reader
// and writer, -instrumentor-read-config-files / -instrumentor-read-config-paths-file /
// -instrumentor-write-config-file), InstrumentorUtils.cpp (the filter expression language) and
// InstrumentorStubPrinter.cpp (the C runtime stubs and header, "runtime_stubs_file"), with
// llvm/include/llvm/Transforms/IPO/Instrumentor.h and InstrumentorUtils.h (InstrumentorIRBuilderTy).
//
// Data-oriented: an opportunity is an Ins_Io row (its kind, location, Irt_Arg list); the C++ getter/setter
// callbacks are the enums Ins_Get / Ins_Set dispatched by switch. InstrumentorIRBuilderTy's insertion callback is
// `irb_insert_hook` (ir_builder.jai): every instruction an Irb inserts while the pass runs gets the current epoch.

INS_ARG_NONE : u32 : 0; INS_ARG_STRING : u32 : 1; INS_ARG_REPLACABLE : u32 : 2; INS_ARG_REPLACABLE_CUSTOM : u32 : 4;
INS_ARG_POTENTIALLY_INDIRECT : u32 : 8; INS_ARG_INDIRECT_HAS_SIZE : u32 : 16; INS_ARG_VALUE_PACK : u32 : 32; INS_ARG_TYPEID : u32 : 64;

Ins_Loc :: enum u8 {
    MODULE_PRE; MODULE_POST; GLOBAL_PRE; GLOBAL_POST; FUNCTION_PRE; FUNCTION_POST; BASIC_BLOCK_PRE; BASIC_BLOCK_POST;
    INSTRUCTION_PRE; INSTRUCTION_POST; SPECIAL_VALUE;
}
INS_LOC_NAMES :: string.["module_pre", "module_post", "global_pre", "global_post", "function_pre", "function_post",
    "basic_block_pre", "basic_block_post", "instruction_pre", "instruction_post", "special_value"];
ins_loc_is_pre :: (l: Ins_Loc) -> bool {
    return l == .MODULE_PRE || l == .GLOBAL_PRE || l == .FUNCTION_PRE || l == .BASIC_BLOCK_PRE || l == .INSTRUCTION_PRE;
}

Ins_Io_Kind :: enum u8 { BASE_POINTER; MODULE; GLOBAL; FUNCTION; ALLOCA; UNREACHABLE; LOAD; STORE; CAST; NUMERIC; COMPARE; }

Ins_Get :: enum u8 {
    ID_PRE; ID_POST; VALUE;
    FN_ADDRESS; FN_NAME; FN_NUM_ARGS; FN_ARGS; FN_IS_MAIN;
    ALLOCA_SIZE; ALLOCA_ALIGN;
    MEM_PTR; MEM_PTR_AS; MEM_BPI; STORE_VALUE; LOAD_VALUE; MEM_VALUE_SIZE; MEM_ALIGN; MEM_TYPE_ID; MEM_SUB_TYPE_ID;
    MEM_ORDERING; MEM_SYNC_SCOPE; MEM_VOLATILE;
    BP_KIND; MOD_NAME; MOD_TRIPLE;
    GV_ADDRESS; GV_AS; GV_DECL_SIZE; GV_ALIGN; GV_NAME; GV_INIT; GV_IS_CONST; GV_IS_DEF;
    CAST_INPUT; CAST_IN_TYPE_ID; CAST_IN_SUB_TYPE_ID; CAST_IN_SIZE; CAST_RES_TYPE_ID; CAST_RES_SUB_TYPE_ID; CAST_RES_SIZE;
    OPCODE; TYPE_SIZE; LEFT; RIGHT; TYPE_ID; SUB_TYPE_ID; NUM_FLAGS;
    CMP_OP_TYPE_ID; CMP_OP_SIZE; CMP_PREDICATE; CMP_FLAGS;
}
Ins_Set :: enum u8 { NONE; REPLACE_VALUE; FN_ARGS; ALLOCA_SIZE; STORE_PTR; LOAD_PTR; BP_NOOP; GV_ADDRESS; }

Irt_Arg :: struct {
    enabled := true;
    ty: Type_Id;
    name: string;
    desc: string;
    flags: u32;
    get: Ins_Get;
    set: Ins_Set;
    no_cache: bool;
}

Ins_Io :: struct {
    kind: Ins_Io_Kind;
    loc: Ins_Loc;
    args: [..] Irt_Arg;
    enabled := true;
    filter: string;
}

ins_io_name :: (io: *Ins_Io) -> string {
    if io.kind == {
        case .BASE_POINTER; return "base_pointer_info";
        case .MODULE; return "module";
        case .GLOBAL; return "global";
        case .FUNCTION; return "function";
        case .ALLOCA; return "alloca";
        case .UNREACHABLE; return "unreachable";
        case .LOAD; return "load";
        case .STORE; return "store";
        case .CAST; return "cast";
        case .NUMERIC; return "numeric";
        case .COMPARE; return "compare";
    }
    return "";
}
// getAllOpcodes
ins_io_opcodes :: (io: *Ins_Io) -> [] Opcode {
    if io.kind == {
        case .ALLOCA; return .[.ALLOCA];
        case .UNREACHABLE; return .[.UNREACHABLE];
        case .LOAD; return .[.LOAD];
        case .STORE; return .[.STORE];
        case .CAST; return .[.PTRTOINT, .INTTOPTR, .TRUNC, .ZEXT, .SEXT, .FPTOUI, .FPTOSI, .UITOFP, .SITOFP, .FPTRUNC, .FPEXT, .ADDRSPACECAST, .BITCAST];
        case .NUMERIC; return .[.ADD, .FADD, .SUB, .FSUB, .MUL, .FMUL, .UDIV, .FDIV, .SDIV, .UREM, .SREM, .FREM, .SHL, .LSHR, .ASHR, .AND, .OR, .XOR, .FNEG];
        case .COMPARE; return .[.ICMP, .FCMP];
    }
    return .[];
}

Ins_Bco :: struct { name: string; desc: string; is_bool: bool; b: bool; s: string; }

// InstrumentationConfig (+ the InstrumentorIRBuilderTy state that lives as long as the pass run)
Ins :: struct {
    bcos: [..] Ins_Bco;                 // BaseConfigurationOptions, in registration order
    choices: [11] [..] *Ins_Io;         // IChoices: per location, a MapVector by name (insertion order)
    // caches kept across configurations
    global_strings: Table(string, Value_Id);
    constant_globals: Table(Value_Id, Value_Id);
    underlying: Table(Value_Id, Value_Id);
    bpi_map: Table(u64, Value_Id);
    // the IR builder
    b: Irb;
    epoch: u32;
    new_insts: Table(Value_Id, u32);
    alloca_map: Table(string, *[..] Value_Id);   // (function, alloc size) -> available allocas
    used_allocas: [..] Ins_Used_Alloca;           // MapVector<AllocaInst *, AllocaListTy *>
    erasable: [..] Value_Id;
    // InstrumentorImpl
    inst_pre: Table(u8, *Ins_Io);
    inst_post: Table(u8, *Ins_Io);
    fn_regex: Rx;
    fn_regex_valid: bool;
}
// a (Value, small integer) pair key
ins_pair :: (a: Value_Id, b: u64) -> u64 {
    if b >= (cast(u64) 1 << 32) fatal("instrumentor: a key out of range");
    return ((cast(u64) a) << 32) | b;
}
Ins_Used_Alloca :: struct { ai: Value_Id; list: *[..] Value_Id; }

// InstrumentationCaches
Ins_Caches :: struct {
    direct: Table(string, Value_Id);
    indirect: Table(string, Value_Id);
}
ins_cache_key :: (s: *Ins, io: *Ins_Io, arg: string) -> string { return tprint("%\x01%\x01%", s.epoch, ins_io_name(io), arg); }

ins_cl: struct {
    output_config_file: string;          // -instrumentor-write-config-file
    config_files: [..] string;           // -instrumentor-read-config-files (cl::list, CommaSeparated)
    config_paths_file: string;           // -instrumentor-read-config-paths-file
};

ins_parse_cl_opt :: (name: string, value: string, has_value: bool) -> bool {
    if name == {
      case "instrumentor-write-config-file"; ins_cl.output_config_file = copy_string(value);
      case "instrumentor-read-config-files";
        // CommaSeparated: every comma-separated piece is one element
        rest := value;
        while true {
            found, l, r := split_from_left(rest, #char ",");
            array_add(*ins_cl.config_files, copy_string(ifx found then l else rest));
            if !found break;
            rest = r;
        }
      case "instrumentor-read-config-paths-file"; ins_cl.config_paths_file = copy_string(value);
      case; return false;
    }
    return true;
}

// getIdFromEpoch: a static EpochIdMap / GlobalId (process-wide)
ins_epoch_ids: Table(u32, s32);
ins_global_id: s32 = 0;
ins_id_from_epoch :: (e: u32) -> s32 {
    found, id := table_find(*ins_epoch_ids, e);
    if found && id != 0 return id;
    ins_global_id += 1;
    table_set(*ins_epoch_ids, e, ins_global_id);
    return ins_global_id;
}

// DiagnosticInfoInstrumentation under opt's handler
ins_warn :: (msg: string) { print_to_stderr("warning: %\n", msg); }
ins_error :: (msg: string) { ctx_emit_error(msg); }

// ---------------------------------------------------------------- the configuration

ins_add_bco_string :: (s: *Ins, name: string, desc: string, def: string) { array_add(*s.bcos, .{name, desc, false, false, def}); }
ins_add_bco_bool :: (s: *Ins, name: string, desc: string, def: bool) { array_add(*s.bcos, .{name, desc, true, def, ""}); }
ins_bco :: (s: *Ins, name: string) -> *Ins_Bco { for * s.bcos if it.name == name return it; return null; }
ins_rt_prefix :: (s: *Ins) -> string { return ins_bco(s, "runtime_prefix").s; }
ins_rt_name :: (s: *Ins, prefix: string, name: string, s1 := "", s2 := "") -> string { return tconcat(ins_rt_prefix(s), prefix, name, s1, s2); }

// InstrumentationConfig::init
ins_config_init :: (s: *Ins) {
    s.bcos.count = 0;
    for * s.choices it.count = 0;
    ins_add_bco_string(s, "runtime_prefix", "The runtime API prefix.", "__instrumentor_");
    ins_add_bco_string(s, "runtime_stubs_file", "The file into which runtime stubs should be written.", "");
    ins_add_bco_string(s, "target_regex", "Regular expression to be matched against the module target. Only targets that match this regex will be instrumented.", "");
    ins_add_bco_string(s, "function_regex", "Regular expression to be matched against a function name. Only functions that match this regex will be instrumented.", "");
    ins_add_bco_bool(s, "demangle_function_names", "Demangle functions names passed to the runtime.", true);
    ins_add_bco_bool(s, "host_enabled", "Instrument non-GPU targets", true);
    ins_add_bco_bool(s, "gpu_enabled", "Instrument GPU targets", true);
    // populate
    for k: Ins_Io_Kind.[.BASE_POINTER, .MODULE, .GLOBAL, .FUNCTION, .ALLOCA, .UNREACHABLE, .LOAD, .STORE, .CAST, .NUMERIC, .COMPARE] {
        if k == .BASE_POINTER || k == .UNREACHABLE {
            ins_io_init(s, k, ifx k == .BASE_POINTER then Ins_Loc.SPECIAL_VALUE else .INSTRUCTION_PRE);
            continue;
        }
        pre, post: Ins_Loc;
        if k == .MODULE { pre = .MODULE_PRE; post = .MODULE_POST; }
        else if k == .GLOBAL { pre = .GLOBAL_PRE; post = .GLOBAL_POST; }
        else if k == .FUNCTION { pre = .FUNCTION_PRE; post = .FUNCTION_POST; }
        else { pre = .INSTRUCTION_PRE; post = .INSTRUCTION_POST; }
        ins_io_init(s, k, pre);
        ins_io_init(s, k, post);
    }
}

ins_arg :: (io: *Ins_Io, ty: Type_Id, name: string, desc: string, flags: u32, get: Ins_Get, set := Ins_Set.NONE, no_cache := false) {
    a: Irt_Arg; a.ty = ty; a.name = name; a.desc = desc; a.flags = flags; a.get = get; a.set = set; a.no_cache = no_cache;
    array_add(*io.args, a);
}

// The init() of every opportunity (the default ConfigTy: every option set)
ins_io_init :: (s: *Ins, kind: Ins_Io_Kind, loc: Ins_Loc) {
    io := New(Ins_Io);
    io.kind = kind; io.loc = loc;
    is_pre := ins_loc_is_pre(loc);
    ptr := ir.t_ptr; i8 := ir.t_i8; i32 := ir.t_i32; i64 := ir.t_i64;
    if kind == {
      case .FUNCTION;
        ins_arg(io, ptr, "address", "The function address.", INS_ARG_NONE, .FN_ADDRESS);
        ins_arg(io, ptr, "name", "The function name.", INS_ARG_STRING, .FN_NAME);
        ins_arg(io, i32, "num_arguments", "Number of function arguments (without varargs).", INS_ARG_NONE, .FN_NUM_ARGS);
        ins_arg(io, ptr, "arguments", "Description of the arguments.",
                (ifx is_pre then cast(u32) INS_ARG_REPLACABLE_CUSTOM else INS_ARG_NONE) | INS_ARG_VALUE_PACK, .FN_ARGS, .FN_ARGS);
        ins_arg(io, i8, "is_main", "Flag to indicate it is the main function.", INS_ARG_NONE, .FN_IS_MAIN);
      case .UNREACHABLE;
      case .ALLOCA;
        if !is_pre ins_arg(io, ptr, "address", "The allocated memory address.", INS_ARG_REPLACABLE, .VALUE, .REPLACE_VALUE);
        ins_arg(io, i64, "size", "The allocation size.", ifx is_pre then cast(u32) INS_ARG_REPLACABLE else INS_ARG_NONE, .ALLOCA_SIZE, .ALLOCA_SIZE);
        ins_arg(io, i64, "alignment", "The allocation alignment.", INS_ARG_NONE, .ALLOCA_ALIGN);
      case .STORE;
        ins_arg(io, ptr, "pointer", "The accessed pointer.", ifx is_pre then cast(u32) INS_ARG_REPLACABLE else INS_ARG_NONE, .MEM_PTR, .STORE_PTR);
        ins_arg(io, i32, "pointer_as", "The address space of the accessed pointer.", INS_ARG_NONE, .MEM_PTR_AS);
        ins_arg(io, ptr, "base_pointer_info", "The runtime provided base pointer info.", INS_ARG_NONE, .MEM_BPI);
        ins_arg(io, i64, "value", "The stored value.", INS_ARG_POTENTIALLY_INDIRECT | INS_ARG_INDIRECT_HAS_SIZE, .STORE_VALUE);
        ins_arg(io, i64, "value_size", "The size of the stored value.", INS_ARG_NONE, .MEM_VALUE_SIZE);
        ins_arg(io, i64, "alignment", "The known access alignment.", INS_ARG_NONE, .MEM_ALIGN);
        ins_arg(io, i32, "value_type_id", "The type id of the stored value.", INS_ARG_TYPEID, .MEM_TYPE_ID);
        ins_arg(io, i32, "value_sub_type_id", "The type id of the stored value (for arrays and vectors, or -1).", INS_ARG_TYPEID, .MEM_SUB_TYPE_ID);
        ins_arg(io, i32, "atomicity_ordering", "The atomicity ordering of the store.", INS_ARG_NONE, .MEM_ORDERING);
        ins_arg(io, i8, "sync_scope_id", "The sync scope id of the store.", INS_ARG_NONE, .MEM_SYNC_SCOPE);
        ins_arg(io, i8, "is_volatile", "Flag indicating a volatile store.", INS_ARG_NONE, .MEM_VOLATILE);
      case .LOAD;
        ins_arg(io, ptr, "pointer", "The accessed pointer.", ifx is_pre then cast(u32) INS_ARG_REPLACABLE else INS_ARG_NONE, .MEM_PTR, .LOAD_PTR);
        ins_arg(io, i32, "pointer_as", "The address space of the accessed pointer.", INS_ARG_NONE, .MEM_PTR_AS);
        ins_arg(io, ptr, "base_pointer_info", "The runtime provided base pointer info.", INS_ARG_NONE, .MEM_BPI);
        if !is_pre ins_arg(io, i64, "value", "The loaded value.", INS_ARG_REPLACABLE | INS_ARG_POTENTIALLY_INDIRECT | INS_ARG_INDIRECT_HAS_SIZE, .LOAD_VALUE, .REPLACE_VALUE);
        ins_arg(io, i64, "value_size", "The size of the loaded value.", INS_ARG_NONE, .MEM_VALUE_SIZE);
        ins_arg(io, i64, "alignment", "The known access alignment.", INS_ARG_NONE, .MEM_ALIGN);
        ins_arg(io, i32, "value_type_id", "The type id of the loaded value.", INS_ARG_TYPEID, .MEM_TYPE_ID);
        ins_arg(io, i32, "value_sub_type_id", "The sub type id of the loaded value (for arrays and vectors, or -1).", INS_ARG_TYPEID, .MEM_SUB_TYPE_ID);
        ins_arg(io, i32, "atomicity_ordering", "The atomicity ordering of the load.", INS_ARG_NONE, .MEM_ORDERING);
        ins_arg(io, i8, "sync_scope_id", "The sync scope id of the load.", INS_ARG_NONE, .MEM_SYNC_SCOPE);
        ins_arg(io, i8, "is_volatile", "Flag indicating a volatile load.", INS_ARG_NONE, .MEM_VOLATILE);
      case .BASE_POINTER;
        ins_arg(io, ptr, "base_pointer", "The base pointer in question.", INS_ARG_REPLACABLE, .VALUE, .BP_NOOP);
        ins_arg(io, i32, "base_pointer_kind", "The base pointer kind (argument, global, instruction, unknown).", INS_ARG_NONE, .BP_KIND);
      case .MODULE;
        ins_arg(io, ptr, "module_name", "The module/translation unit name.", INS_ARG_STRING, .MOD_NAME);
        ins_arg(io, ptr, "target_triple", "The target triple.", INS_ARG_STRING, .MOD_TRIPLE);
      case .GLOBAL;
        ins_arg(io, ptr, "address", "The address of the global (replaceable for definitions).", ifx is_pre then cast(u32) INS_ARG_REPLACABLE else INS_ARG_NONE, .GV_ADDRESS, .GV_ADDRESS);
        ins_arg(io, i32, "address_space", "The address space of the global.", INS_ARG_NONE, .GV_AS);
        ins_arg(io, i64, "declared_size", "The size of the declared type of the global.", INS_ARG_NONE, .GV_DECL_SIZE);
        ins_arg(io, i64, "alignment", "The allocation alignment.", INS_ARG_NONE, .GV_ALIGN);
        ins_arg(io, ptr, "name", "The name of the global.", INS_ARG_STRING, .GV_NAME);
        ins_arg(io, i64, "initial_value", "The initial value of the global.", INS_ARG_POTENTIALLY_INDIRECT | INS_ARG_INDIRECT_HAS_SIZE, .GV_INIT);
        ins_arg(io, i8, "is_constant", "Flag to indicate constant globals.", INS_ARG_NONE, .GV_IS_CONST);
        ins_arg(io, i8, "is_definition", "Flag to indicate global definitions.", INS_ARG_NONE, .GV_IS_DEF);
      case .CAST;
        ins_arg(io, i64, "input", "Input value of the cast.", INS_ARG_POTENTIALLY_INDIRECT | INS_ARG_INDIRECT_HAS_SIZE, .CAST_INPUT);
        ins_arg(io, i32, "input_type_id", "The type id of the input value.", INS_ARG_TYPEID, .CAST_IN_TYPE_ID);
        ins_arg(io, i32, "input_sub_type_id", "The sub type id of the input value (for arrays and vectors, or -1).", INS_ARG_TYPEID, .CAST_IN_SUB_TYPE_ID);
        ins_arg(io, i32, "input_size", "The size of the input value.", INS_ARG_NONE, .CAST_IN_SIZE);
        if !is_pre ins_arg(io, i64, "result", "Result of the cast.", INS_ARG_REPLACABLE | INS_ARG_POTENTIALLY_INDIRECT | INS_ARG_INDIRECT_HAS_SIZE, .VALUE, .REPLACE_VALUE);
        ins_arg(io, i32, "result_type_id", "The type id of the result value.", INS_ARG_TYPEID, .CAST_RES_TYPE_ID);
        ins_arg(io, i32, "result_sub_type_id", "The sub type id of the result value (for arrays and vectors, or -1).", INS_ARG_TYPEID, .CAST_RES_SUB_TYPE_ID);
        ins_arg(io, i32, "result_size", "The size of the result value.", INS_ARG_NONE, .CAST_RES_SIZE);
        ins_arg(io, i32, "opcode", "The opcode of the cast instruction.", INS_ARG_NONE, .OPCODE);
      case .NUMERIC;
        val_opts := INS_ARG_POTENTIALLY_INDIRECT | INS_ARG_INDIRECT_HAS_SIZE;
        ins_arg(io, i32, "type_id", "The operation's type id.", INS_ARG_TYPEID, .TYPE_ID);
        ins_arg(io, i32, "sub_type_id", "The operation's sub type id (for arrays and vectors, or -1).", INS_ARG_TYPEID, .SUB_TYPE_ID);
        ins_arg(io, i32, "size", "The operation's type size.", INS_ARG_NONE, .TYPE_SIZE);
        ins_arg(io, i32, "opcode", "The instruction opcode.", INS_ARG_NONE, .OPCODE);
        ins_arg(io, i64, "left", "The operation's left operand.", val_opts, .LEFT);
        ins_arg(io, i64, "right", "The operation's right operand. This value is poison for unary operations.", val_opts, .RIGHT);
        if !is_pre ins_arg(io, i64, "result", "Result of the operation.", INS_ARG_REPLACABLE | val_opts, .VALUE, .REPLACE_VALUE);
        ins_arg(io, i64, "flags", "A bitmask value signaling which instruction flags are present.", INS_ARG_NONE, .NUM_FLAGS);
      case .COMPARE;
        op_opts := INS_ARG_POTENTIALLY_INDIRECT | INS_ARG_INDIRECT_HAS_SIZE;
        ins_arg(io, i32, "operand_type_id", "The operand type id.", INS_ARG_NONE, .CMP_OP_TYPE_ID);
        ins_arg(io, i32, "operand_size", "The operand type size.", INS_ARG_NONE, .CMP_OP_SIZE);
        ins_arg(io, i32, "opcode", "The instruction opcode.", INS_ARG_NONE, .OPCODE);
        ins_arg(io, i32, "predicate", "The comparison predicate ID.", INS_ARG_NONE, .CMP_PREDICATE);
        ins_arg(io, i64, "left", "The comparison's left operand.", op_opts, .LEFT);
        ins_arg(io, i64, "right", "The comparison's right operand.", op_opts, .RIGHT);
        if !is_pre {
            ins_arg(io, i32, "result_type_id", "The result value's type ID.", INS_ARG_NONE, .TYPE_ID);
            ins_arg(io, i32, "result_size", "Size of the result value.", INS_ARG_NONE, .TYPE_SIZE);
            ins_arg(io, i64, "result", "Result of the operation.", INS_ARG_REPLACABLE | INS_ARG_POTENTIALLY_INDIRECT | INS_ARG_INDIRECT_HAS_SIZE, .VALUE, .REPLACE_VALUE);
        }
        ins_arg(io, i64, "flags", "A bitmask value signaling which instruction flags are present.", INS_ARG_NONE, .CMP_FLAGS);
    }
    // addCommonArgs(PassId)
    ins_arg(io, i32, "id", "A unique ID associated with the given instrumentor call", INS_ARG_NONE, ifx is_pre then Ins_Get.ID_PRE else .ID_POST, .NONE, true);
    // addChoice
    list := *s.choices[cast(s64) loc];
    for list.* if ins_io_name(it) == ins_io_name(io) {
        ins_warn(tprint("registered two instrumentation opportunities for the same location (% vs %)", ins_io_name(it), ins_io_name(io)));
        list.*[it_index] = io;
        return;
    }
    array_add(list, io);
}

ins_choice :: (s: *Ins, loc: Ins_Loc, name: string) -> *Ins_Io {
    for s.choices[cast(s64) loc] if ins_io_name(it) == name return it;
    return null;
}

// ---------------------------------------------------------------- IR helpers

INS_IID_EH_TYPEID_FOR :: #run iid_by_name("llvm.eh.typeid.for");

// Type::getTypeID
ins_type_id :: (t: Type_Id) -> u64 {
    if type_kind(t) == {
        case .HALF; return 0; case .BFLOAT; return 1; case .FLOAT; return 2; case .DOUBLE; return 3;
        case .X86_FP80; return 4; case .FP128; return 5; case .PPC_FP128; return 6; case .VOID; return 7;
        case .LABEL; return 8; case .METADATA; return 9; case .X86_AMX; return 10; case .TOKEN; return 11;
        case .INT; return 12; case .BYTE; return 13; case .FUNC; return 14; case .PTR; return 15;
        case .STRUCT; return 16; case .ARRAY; return 17; case .VECTOR; return 18; case .SVECTOR; return 19;
        case .TARGET_EXT; return 21;
    }
    fatal("instrumentor: unexpected type kind");
    return 0;
}
// getCI(IT, Val, IsSigned)
ins_ci :: (t: Type_Id, v: s64) -> Value_Id { return const_int(t, trunc_to_width(cast,no_check(u64) v, type_int_width(t))); }
trunc_to_width :: (v: u64, w: u32) -> u64 { if w >= 64 return v; return v & ((cast(u64) 1 << w) - 1); }
// getSubTypeID
ins_sub_type_id :: (op_ty: Type_Id, req: Type_Id) -> Value_Id {
    k := type_kind(op_ty);
    if k == .ARRAY || k == .VECTOR || k == .SVECTOR return ins_ci(req, cast(s64) ins_type_id(type_elem(op_ty)));
    return ins_ci(req, -1);
}

ins_is_aggregate_or_vector :: (t: Type_Id) -> bool {
    k := type_kind(t);
    return k == .STRUCT || k == .ARRAY || k == .VECTOR || k == .SVECTOR;
}

// tryToCast
ins_try_to_cast :: (s: *Ins, v: Value_Id, ty: Type_Id, allow_truncate := false) -> Value_Id {
    b := *s.b;
    if v == NONE return cf_all_ones(ty);
    vty := vtype(v);
    if vty == ty return v;
    if ins_is_aggregate_or_vector(vty) return v;
    req := dl_type_size_bits(ty);
    val := dl_type_size_bits(vty);
    should_truncate := req < val;
    if should_truncate && !allow_truncate return v;
    if should_truncate && allow_truncate {
        iv := v;
        if is_fp_type(vty) iv = irb_bitcast(b, v, type_int(val));
        return ins_try_to_cast(s, irb_int_cast(b, iv, type_int(req), false), ty, allow_truncate);
    }
    if is_ptr_type(vty) && is_ptr_type(ty) return irb_pointer_bitcast_or_addrspacecast(b, v, ty);
    if is_int_type(vty) && is_int_type(ty) return irb_int_cast(b, v, ty, false);
    if is_fp_type(vty) && (is_int_type(ty) || is_ptr_type(ty))
        return ins_try_to_cast(s, irb_bitcast(b, v, type_int(val)), ty, allow_truncate);
    if is_int_type(vty) && is_fp_type(ty) {
        if val == req return irb_bitcast(b, v, ty);
        return ins_try_to_cast(s, irb_int_cast(b, v, type_int(req), false), ty, allow_truncate);
    }
    return irb_bit_or_pointer_cast(b, v, ty);
}

ins_set_before :: (s: *Ins, i: Value_Id) { irb_set_before(*s.b, i); }
ins_ensure_dbg_loc :: (s: *Ins) { san_ensure_debug_info(*s.b, block_fn(s.b.bb)); }
ins_fn :: (s: *Ins) -> Value_Id { return block_fn(s.b.bb); }

// SetInsertPointPastAllocas(F)
ins_set_past_allocas :: (s: *Ins, f: Value_Id) {
    entry := fn_entry(f);
    pt := block_first_non_phi_or_dbg_or_alloca(entry);
    // (the debug location is left alone)
    s.b.bb = entry; s.b.pt = pt; s.b.head = false;
}

// IRBuilder::InsertPointGuard
Ins_Ip :: struct { bb: Value_Id; pt: Value_Id; head: bool; dbg: Md_Id; }
ins_save_ip :: (s: *Ins) -> Ins_Ip { return .{s.b.bb, s.b.pt, s.b.head, s.b.dbg}; }
ins_restore_ip :: (s: *Ins, ip: Ins_Ip) { s.b.bb = ip.bb; s.b.pt = ip.pt; s.b.head = ip.head; s.b.dbg = ip.dbg; }

// InstrumentorIRBuilderTy::getAlloca(Fn, Ty, MatchType = false)
ins_get_alloca :: (s: *Ins, f: Value_Id, ty: Type_Id) -> Value_Id {
    key := tprint("%:%", f, dl_type_alloc_size(ty));
    lp := table_find_pointer(*s.alloca_map, key);
    list: *[..] Value_Id;
    if lp list = lp.*;
    else { list = New([..] Value_Id); table_add(*s.alloca_map, key, list); }
    ai: Value_Id = NONE;
    if list.count {
        ai = list.*[0];
        list.*[0] = list.*[list.count - 1];
        list.count -= 1;
    }
    if ai == NONE {
        // new AllocaInst(Ty, AllocaAS, "", Fn->getEntryBlock().begin()): not through the IR builder
        as := dl.alloca_as;
        ai = new_inst(.ALLOCA, type_ptr(as), 1);
        set_op(ai, 0, const_int(ir.t_i32, 1));
        inst(ai).ty2 = ty;
        inst(ai).addrspace = as;
        inst(ai).align = dl_pref_align(ty);
        entry := fn_entry(f);
        first := block(entry).first;
        if first == NONE block_append_inst(entry, ai);
        else inst_insert_before(ai, first);
    }
    found := false;
    for * s.used_allocas if it.ai == ai { it.list = list; found = true; break; }
    if !found array_add(*s.used_allocas, .{ai, list});
    return ai;
}
ins_return_allocas :: (s: *Ins) {
    for s.used_allocas array_add(it.list, it.ai);
    s.used_allocas.count = 0;
}

// getGlobalString
ins_global_string :: (s: *Ins, str: string) -> Value_Id {
    found, v := table_find(*s.global_strings, str);
    if found return v;
    g := irb_create_global_string(str, tconcat(ins_rt_prefix(s), ".str"), dl_default_globals_as());
    v = g;
    if vtype(v) != ir.t_ptr v = san_ce_pointer_cast(v, ir.t_ptr);
    table_add(*s.global_strings, copy_string(str), v);
    return v;
}

// User::isDroppable
ins_is_droppable :: (u: Value_Id) -> bool {
    if !is_inst(u) || inst_op(u) != .CALL return false;
    id := call_iid(u);
    return id == IID_ASSUME || id == IID_PSEUDOPROBE;
}
ins_is_lifetime :: (u: Value_Id) -> bool {
    if !is_inst(u) || inst_op(u) != .CALL return false;
    id := call_iid(u);
    return id == IID_LIFETIME_START || id == IID_LIFETIME_END;
}

// V.replaceUsesWithIf(New, ...) excluding users of the current epoch (and, with `strict`, lifetime markers and
// droppable users)
ins_replace_uses :: (s: *Ins, v: Value_Id, nv: Value_Id, strict: bool) {
    uses: [..] Use_Id; uses.allocator = temp;
    u := ir.v_first_use[v];
    while u != NONE { array_add(*uses, u); u = ir.u_next[u]; }
    for u: uses {
        user := ir.u_user[u];
        if !is_inst(user) fatal("instrumentor: replacing a value used by a constant (LLVM casts the user to an Instruction)");
        found, e := table_find(*s.new_insts, user);
        if found && e == s.epoch continue;
        if strict && (ins_is_lifetime(user) || ins_is_droppable(user)) continue;
        use_set(u, nv);
    }
}

// ---------------------------------------------------------------- getters and setters

ins_get :: (s: *Ins, io: *Ins_Io, a: *Irt_Arg, v: Value_Id) -> Value_Id {
    ty := a.ty;
    if a.get == {
      case .ID_PRE; return ins_ci(ty, ins_id_from_epoch(s.epoch));
      case .ID_POST; return ins_ci(ty, -ins_id_from_epoch(s.epoch));
      case .VALUE; return ins_force_cast(s, v, ty);
      case .FN_ADDRESS; if glob(v).intrinsic return const_null_value(ty); return v;
      case .FN_NAME;
        name := vname(v);
        if ins_bco(s, "demangle_function_names").b name = llvm_demangle(name);
        return ins_global_string(s, name);
      case .FN_NUM_ARGS; return ins_ci(ty, glob(v).nargs);
      case .FN_ARGS; return ins_create_value_pack(s, v);
      case .FN_IS_MAIN; return ins_ci(ty, ifx vname(v) == "main" then 1 else 0);
      case .ALLOCA_SIZE;
        at := inst(v).ty2;
        size: Value_Id;
        if type_has_scalable(at) {
            np := const_null(vtype(v));
            g := irb_gep(*s.b, at, np, .[const_int(ir.t_i32, 1)]);
            size = irb_cast(*s.b, .PTRTOINT, g, ty);
        } else size = ins_ci(ty, cast(s64) dl_type_alloc_size(at));
        if alloca_is_array_allocation(v) && type_int_width(vtype(op(v, 0))) > type_int_width(ty)
            fatal("instrumentor: an alloca array size wider than i64 (LLVM's CreateZExtOrBitCast makes an invalid zext)");
        if alloca_is_array_allocation(v) size = irb_binop(*s.b, .MUL, size, irb_zext_or_bitcast(*s.b, op(v, 0), ty));
        return size;
      case .ALLOCA_ALIGN; return ins_ci(ty, cast(s64) inst(v).align);
      case .MEM_PTR; return op(v, ifx inst_op(v) == .STORE then cast(u32) 1 else 0);
      case .MEM_PTR_AS; return ins_ci(ty, type_addrspace(vtype(op(v, ifx inst_op(v) == .STORE then cast(u32) 1 else 0))));
      case .MEM_BPI; return ins_base_pointer_info(s, op(v, ifx inst_op(v) == .STORE then cast(u32) 1 else 0));
      case .STORE_VALUE; return op(v, 0);
      case .LOAD_VALUE; return v;
      case .MEM_VALUE_SIZE; return ins_ci(ty, cast(s64) dl_type_store_size(ins_mem_type(v)));
      case .MEM_ALIGN; return ins_ci(ty, cast(s64) inst(v).align);
      case .MEM_TYPE_ID; return ins_ci(ty, cast(s64) ins_type_id(ins_mem_type(v)));
      case .MEM_SUB_TYPE_ID; return ins_sub_type_id(ins_mem_type(v), ty);
      case .MEM_ORDERING; return ins_ci(ty, inst(v).ord1);
      case .MEM_SYNC_SCOPE;
        // SyncScope::ID: LLVMContext registers "singlethread" = 0 and "" (system) = 1, then the named scopes in order
        sc := inst(v).sync;
        return ins_ci(ty, ifx sc == 0 then 1 else ifx sc == 1 then 0 else cast(s64) sc);
      case .MEM_VOLATILE; return ins_ci(ty, ifx is_volatile(v) then 1 else 0);
      case .BP_KIND;
        k := vkind(v);
        if k == .ARGUMENT return ins_ci(ty, 0);
        if is_global_value(k) return ins_ci(ty, 1);
        if k == .INST return ins_ci(ty, 2);
        return ins_ci(ty, 3);
      case .MOD_NAME; return ins_global_string(s, ir.module_id);
      case .MOD_TRIPLE; return ins_global_string(s, ir.triple);
      case .GV_ADDRESS;
        if glob(v).addrspace return ce_cast(.ADDRSPACECAST, v, ir.t_ptr);
        return v;
      case .GV_AS; return ins_ci(ty, glob(v).addrspace);
      case .GV_DECL_SIZE; return ins_ci(ty, cast(s64) dl_type_alloc_size(glob(v).value_type));
      case .GV_ALIGN; return ins_ci(ty, cast(s64) glob(v).align);
      case .GV_NAME; return ins_global_string(s, vname(v));
      case .GV_INIT; if glob(v).has_init return gv_initializer(v); return const_null_value(ty);
      case .GV_IS_CONST; return ins_ci(ty, ifx glob(v).is_const then 1 else 0);
      case .GV_IS_DEF; return ins_ci(ty, ifx is_declaration(v) then 0 else 1);
      case .CAST_INPUT; return op(v, 0);
      case .CAST_IN_TYPE_ID; return ins_ci(ty, cast(s64) ins_type_id(vtype(op(v, 0))));
      case .CAST_IN_SUB_TYPE_ID; return ins_sub_type_id(vtype(op(v, 0)), ty);
      case .CAST_IN_SIZE; return ins_ci(ty, cast(s64) dl_type_store_size(vtype(op(v, 0))));
      case .CAST_RES_TYPE_ID; return ins_ci(ty, cast(s64) ins_type_id(vtype(v)));
      case .CAST_RES_SUB_TYPE_ID; return ins_sub_type_id(vtype(v), ty);
      case .CAST_RES_SIZE; return ins_ci(ty, cast(s64) dl_type_store_size(vtype(v)));
      case .OPCODE; return ins_ci(ty, cast(s64) inst_op(v));
      case .TYPE_SIZE; return ins_ci(ty, cast(s64) dl_type_store_size(vtype(v)));
      case .LEFT; return op(v, 0);
      case .RIGHT; if nops(v) > 1 return op(v, 1); return const_poison(ty);
      case .TYPE_ID; return ins_ci(ty, cast(s64) ins_type_id(vtype(v)));
      case .SUB_TYPE_ID; return ins_sub_type_id(vtype(v), ty);
      case .NUM_FLAGS; return ins_ci(ty, ins_numeric_flags(v));
      case .CMP_OP_TYPE_ID; return ins_ci(ty, cast(s64) ins_type_id(vtype(op(v, 0))));
      case .CMP_OP_SIZE; return ins_ci(ty, cast(s64) dl_type_store_size(vtype(op(v, 0))));
      case .CMP_PREDICATE; return ins_ci(ty, cast(s64) inst_pred(v));
      case .CMP_FLAGS; return ins_ci(ty, ins_compare_flags(v));
    }
    return NONE;
}

ins_mem_type :: (v: Value_Id) -> Type_Id { return ifx inst_op(v) == .STORE then vtype(op(v, 0)) else vtype(v); }

// forceCast
ins_force_cast :: (s: *Ins, v: Value_Id, ty: Type_Id) -> Value_Id {
    if vtype(v) == ir.t_void return ifx ty == ir.t_void then v else const_null_value(ty);
    return ins_try_to_cast(s, v, ty);
}

NUMERIC_FLAG_NO_SIGNED_WRAP :: 1; NUMERIC_FLAG_NO_UNSIGNED_WRAP :: 2; NUMERIC_FLAG_HAS_NO_NANS :: 4;
NUMERIC_FLAG_HAS_NO_INFS :: 8; NUMERIC_FLAG_HAS_NO_SIGNED_ZEROS :: 16; NUMERIC_FLAG_IS_DISJOINT :: 32; NUMERIC_FLAG_IS_EXACT :: 64;
COMPARE_FLAG_SAMESIGN :: 1; COMPARE_FLAG_HAS_NO_NANS :: 2; COMPARE_FLAG_HAS_NO_INFS :: 4; COMPARE_FLAG_HAS_NO_SIGNED_ZEROS :: 8;

ins_numeric_flags :: (i: Value_Id) -> s64 {
    f: s64 = 0;
    o := inst_op(i);
    fl := inst(i).flags;
    if o == .ADD || o == .SUB || o == .MUL || o == .SHL {
        if fl & F_NSW f |= NUMERIC_FLAG_NO_SIGNED_WRAP;
        if fl & F_NUW f |= NUMERIC_FLAG_NO_UNSIGNED_WRAP;
    } else if o == .FADD || o == .FSUB || o == .FMUL || o == .FDIV || o == .FNEG {
        fmf := fl >> FMF_SHIFT;
        if fmf & FMF_NNAN f |= NUMERIC_FLAG_HAS_NO_NANS;
        if fmf & FMF_NINF f |= NUMERIC_FLAG_HAS_NO_INFS;
        if fmf & FMF_NSZ f |= NUMERIC_FLAG_HAS_NO_SIGNED_ZEROS;
    } else if o == .ASHR || o == .LSHR || o == .SDIV || o == .UDIV {
        if fl & F_EXACT f |= NUMERIC_FLAG_IS_EXACT;
    }
    if o == .OR && (fl & F_EXACT) f |= NUMERIC_FLAG_IS_DISJOINT;
    return f;
}
ins_compare_flags :: (i: Value_Id) -> s64 {
    f: s64 = 0;
    fl := inst(i).flags;
    if inst_op(i) == .ICMP { if fl & F_EXACT f |= COMPARE_FLAG_SAMESIGN; }
    else {
        fmf := fl >> FMF_SHIFT;
        if fmf & FMF_NNAN f |= COMPARE_FLAG_HAS_NO_NANS;
        if fmf & FMF_NINF f |= COMPARE_FLAG_HAS_NO_INFS;
        if fmf & FMF_NSZ f |= COMPARE_FLAG_HAS_NO_SIGNED_ZEROS;
    }
    return f;
}

// createValuePack(Fn.args())
ins_create_value_pack :: (s: *Ins, f: Value_Id) -> Value_Id {
    fnc := ins_fn(s);
    i32 := ir.t_i32;
    consts: [..] Value_Id; consts.allocator = temp;
    types: [..] Type_Id; types.allocator = temp;
    Pv :: struct { v: Value_Id; idx: s64; }
    values: [..] Pv; values.allocator = temp;
    for k: 0..cast(s64) glob(f).nargs - 1 {
        v := fn_arg(f, cast(u32) k);
        if !type_is_sized(vtype(v)) continue;
        vsize := dl_type_alloc_size(vtype(v));
        array_add(*consts, ins_ci(i32, cast(s64) vsize)); array_add(*types, i32);
        array_add(*consts, ins_ci(i32, cast(s64) ins_type_id(vtype(v)))); array_add(*types, i32);
        mis := vsize % 8;
        if mis {
            at := type_array(8 - mis, ir.t_i8);
            array_add(*types, at);
            array_add(*consts, const_null_value(at));
        }
        array_add(*types, vtype(v));
        if is_constant_kind(vkind(v)) { array_add(*consts, v); continue; }
        array_add(*values, .{v, consts.count});
        array_add(*consts, const_null_value(vtype(v)));
    }
    if types.count == 0 return const_null(ir.t_ptr);
    sty := type_literal_struct(types, true);
    init := const_aggregate(.C_STRUCT, sty, consts);
    found, gv := table_find(*s.constant_globals, init);
    if !found {
        gv = gv_create(sty, false, .INTERNAL, init, ins_rt_name(s, "", "value_pack"), NONE, 0, dl_default_globals_as());
        table_add(*s.constant_globals, init, gv);
    }
    ai := ins_get_alloca(s, fnc, sty);
    irb_memcpy(*s.b, ai, inst(ai).align, gv, glob(gv).align, const_int(ir.t_i64, dl_type_alloc_size(sty)), false);
    for values {
        p := irb_struct_gep(*s.b, sty, ai, cast(u64) it.idx);
        irb_store(*s.b, it.v, p, dl_abi_align(vtype(it.v)));
    }
    return ai;
}

// readValuePack(Fn.args(), Pack, SetterCB) + FunctionIO::setArguments' callback
ins_set_arguments :: (s: *Ins, f: Value_Id, pack: Value_Id) -> Value_Id {
    offset: u64 = 0;
    for k: 0..cast(s64) glob(f).nargs - 1 {
        v := fn_arg(f, cast(u32) k);
        if !type_is_sized(vtype(v)) continue;
        offset += 8;
        vsize := dl_type_alloc_size(vtype(v));
        offset += ((vsize + 7) / 8) * 8 - vsize;
        p := irb_gep(*s.b, ir.t_i8, pack, .[const_int(ir.t_i32, offset)], "", F_INBOUNDS);
        nv := irb_load(*s.b, vtype(v), p, dl_abi_align(vtype(v)));
        ins_replace_uses(s, fn_arg(f, cast(u32) k), nv, false);
        offset += vsize;
    }
    return f;
}

ins_set :: (s: *Ins, a: *Irt_Arg, v: Value_Id, nv: Value_Id) -> Value_Id {
    if a.set == {
      case .NONE; fatal("instrumentor: the argument '%' is replaceable but has no setter (LLVM calls a null std::function)", a.name);
      case .REPLACE_VALUE; return ins_replace_value(s, v, nv);
      case .FN_ARGS; return ins_set_arguments(s, v, nv);
      case .ALLOCA_SIZE;
        // AllocaIO::setSize
        nai := irb_alloca(*s.b, ir.t_i8, nv, "", dl.alloca_as);
        inst(nai).align = inst(v).align;
        rauw_with_metadata(v, nai);
        array_add(*s.erasable, v);
        return nai;
      case .STORE_PTR; set_op(v, 1, nv); return v;
      case .LOAD_PTR; set_op(v, 0, nv); return v;
      case .BP_NOOP; return nv;
      case .GV_ADDRESS; return ins_gv_set_address(s, v, nv);
    }
    return v;
}

// replaceValue
ins_replace_value :: (s: *Ins, v: Value_Id, nv: Value_Id) -> Value_Id {
    if vtype(v) == ir.t_void return v;
    casted := nv;
    if is_inst(nv) {
        ip := ins_save_ip(s);
        irb_set_before(*s.b, inst(nv).next);
        ins_ensure_dbg_loc(s);
        casted = ins_try_to_cast(s, nv, vtype(v), true);
        ins_restore_ip(s, ip);
    }
    ins_replace_uses(s, v, casted, true);
    return v;
}

// GlobalVarIO::setAddress
ins_gv_set_address :: (s: *Ins, gv: Value_Id, nv: Value_Id) -> Value_Id {
    shadow_name := ins_rt_name(s, "shadow.", vname(gv));
    shadow: Value_Id;
    if is_declaration(gv) {
        shadow = gv_create(vtype(gv), false, .WEAK_ODR, gv, shadow_name, gv, glob(gv).tls, dl_default_globals_as());
    } else {
        shadow = gv_create(vtype(nv), false, glob(gv).linkage, const_poison(vtype(nv)), shadow_name, gv, 0, dl_default_globals_as());
        irb_store(*s.b, nv, shadow, dl_abi_align(vtype(nv)));
    }
    worklist: [..] Use_Id; worklist.allocator = temp;
    push_uses :: (worklist: *[..] Use_Id, v: Value_Id) {
        u := ir.v_first_use[v];
        while u != NONE { array_add(worklist, u); u = ir.u_next[u]; }
    }
    push_uses(*worklist, gv);
    done: Table(Use_Id, bool); done.allocator = temp;
    const_to_inst: Table(Value_Id, Value_Id); const_to_inst.allocator = temp;
    reload_map: Table(Value_Id, Value_Id); reload_map.allocator = temp;
    templates: [..] Value_Id; templates.allocator = temp;
    make_inst_for_const :: (const_to_inst: *Table(Value_Id, Value_Id), templates: *[..] Value_Id, c: Value_Id, gv: Value_Id) {
        if table_contains(const_to_inst, c) && table_find_pointer(const_to_inst, c).* != NONE return;
        i: Value_Id = NONE;
        if c != gv && vkind(c) == .C_EXPR { i = ce_get_as_instruction(c); array_add(templates, i); }
        table_set(const_to_inst, c, i);
    }
    while worklist.count {
        u := pop(*worklist);
        if table_contains(*done, u) continue;
        table_add(*done, u, true);
        make_inst_for_const(*const_to_inst, *templates, ir.u_val[u], gv);
        user := ir.u_user[u];
        if !is_inst(user) { push_uses(*worklist, user); continue; }
        found, e := table_find(*s.new_insts, user);
        if found && e == s.epoch continue;
        if inst_op(user) == .LANDINGPAD continue;
        if inst_op(user) == .CALL && call_iid(user) == INS_IID_EH_TYPEID_FOR continue;
        if inst(user).parent == NONE continue;
        // InsertConsts(UserI, UserU)
        fnc := block_fn(inst(user).parent);
        if !table_contains(*reload_map, fnc) {
            entry := fn_entry(fnc);
            pt := block_first_non_phi_or_dbg_or_alloca(entry);
            ld := new_inst(.LOAD, vtype(gv), 1);
            set_op(ld, 0, shadow);
            inst(ld).align = dl_abi_align(vtype(gv));
            // new LoadInst(..., InsertBefore = getFirstNonPHIOrDbgOrAlloca()): no head bit, adopts the debug records
            insert_at_position(ld, entry, pt, false);
            set_name(ld, tconcat(vname(gv), ".shadow_load"));
            table_set(*s.new_insts, ld, s.epoch);
            table_set(*reload_map, fnc, ld);
        }
        Wi :: struct { i: Value_Id; u: Use_Id; }
        work: [..] Wi; work.allocator = temp;
        array_add(*work, .{user, u});
        while work.count {
            w := pop(*work);
            val := ir.u_val[w.u];
            if val == gv {
                _, rl := table_find(*reload_map, block_fn(inst(w.i).parent));
                use_set(w.u, rl);
                continue;
            }
            found_c, ci := table_find(*const_to_inst, val);
            if !found_c table_set(*const_to_inst, val, NONE);   // operator[] inserts
            if found_c && ci != NONE {
                clone := ic_clone_inst(ci);
                table_set(*s.new_insts, clone, s.epoch);
                if inst_op(w.i) == .PHI {
                    opno := cast(u32) (w.u - ir.v_ops[w.i]);
                    bb := phi_block(w.i, opno);
                    insert_at_position(clone, bb, block_terminator(bb), false);
                } else insert_at_position(clone, inst(w.i).parent, w.i, false);
                use_set(w.u, clone);
                for k: 0..cast(s64) nops(clone) - 1 array_add(*work, .{clone, ir.v_ops[clone] + cast(u32) k});
            }
        }
    }
    // deleteValue: the templates were never inserted; drop their operand uses
    for t: templates for k: 0..cast(s64) nops(t) - 1 set_op(t, cast(u32) k, NONE);
    return gv;
}

// InstrumentationConfig::getBasePointerInfo
ins_base_pointer_info :: (s: *Ins, v: Value_Id) -> Value_Id {
    fnc := ins_fn(s);
    found, obj := table_find(*s.underlying, v);
    if !found || obj == NONE {
        obj = get_underlying_object_aggressive(v);
        table_set(*s.underlying, v, obj);
    }
    key := ins_pair(obj, cast(u64) fnc);
    fb, bpi := table_find(*s.bpi_map, key);
    if fb && bpi != NONE return bpi;
    bpio := ins_choice(s, .SPECIAL_VALUE, "base_pointer_info");
    if !bpio || !bpio.enabled {
        ins_warn("Base pointer info disabled but required, passing nullptr.");
        fatal("instrumentor: base pointer info is disabled but required (LLVM makes a null value of a null type)");
    }
    ip := ins_save_ip(s);
    if vkind(obj) == .INST {
        pt, bb, head := inst_insertion_point_after_def(obj);
        if pt == NONE {
            ins_warn("Base pointer info could not be placed, passing nullptr.");
            fatal("instrumentor: base pointer info could not be placed (LLVM makes a null value of a null type)");
        }
        irb_set_at(*s.b, bb, pt, head);
    } else if is_constant_kind(vkind(obj)) || vkind(obj) == .ARGUMENT {
        ins_set_past_allocas(s, fnc);
    } else fatal("instrumentor: unexpected base pointer");
    ins_ensure_dbg_loc(s);
    changed: bool;
    caches: Ins_Caches; caches.direct.allocator = temp; caches.indirect.allocator = temp;
    obj_v := obj;
    bpi = ins_io_instrument(s, bpio, *obj_v, *changed, *caches);
    ins_return_allocas(s);
    ins_restore_ip(s, ip);
    if bpi == NONE fatal("instrumentor: no base pointer info call (LLVM makes a null value of a null type)");
    table_set(*s.bpi_map, key, bpi);
    return bpi;
}

// ---------------------------------------------------------------- IRTCallDescription

Ins_Call_Desc :: struct {
    io: *Ins_Io;
    ret_ty: Type_Id = NONE;
    requires_indirection: bool;
    might_require_indirection: bool;
    num_replaceable: u32;
}
ins_call_desc :: (io: *Ins_Io) -> Ins_Call_Desc {
    d: Ins_Call_Desc; d.io = io;
    for io.args {
        if !it.enabled continue;
        if it.flags & INS_ARG_REPLACABLE d.num_replaceable += 1;
        if it.flags & INS_ARG_POTENTIALLY_INDIRECT d.might_require_indirection = true;
    }
    if d.num_replaceable > 1 { d.might_require_indirection = true; d.requires_indirection = true; }
    return d;
}
ins_is_replacable :: (a: *Irt_Arg) -> bool { return (a.flags & (INS_ARG_REPLACABLE | INS_ARG_REPLACABLE_CUSTOM)) != 0; }
ins_is_potentially_indirect :: (d: *Ins_Call_Desc, a: *Irt_Arg) -> bool {
    return (a.flags & INS_ARG_POTENTIALLY_INDIRECT) != 0 || ((a.flags & INS_ARG_REPLACABLE) != 0 && d.num_replaceable > 1);
}

// createLLVMSignature
ins_llvm_signature :: (d: *Ins_Call_Desc, force: bool) -> Type_Id {
    params: [..] Type_Id; params.allocator = temp;
    for * a: d.io.args {
        if !a.enabled continue;
        if !force || !ins_is_potentially_indirect(d, a) {
            array_add(*params, a.ty);
            if d.ret_ty == NONE && d.num_replaceable == 1 && (a.flags & INS_ARG_REPLACABLE) d.ret_ty = a.ty;
            continue;
        }
        array_add(*params, ir.t_ptr);
        if !(a.flags & INS_ARG_INDIRECT_HAS_SIZE) array_add(*params, ir.t_i32);
    }
    if d.ret_ty == NONE d.ret_ty = ir.t_void;
    return type_func(d.ret_ty, params, false);
}

// createLLVMCall
ins_llvm_call :: (s: *Ins, d: *Ins_Call_Desc, vp: *Value_Id, caches: *Ins_Caches) -> Value_Id {
    io := d.io;
    params: [..] Value_Id; params.allocator = temp;
    guard := ins_save_ip(s);
    ip := ins_save_ip(s);
    force := d.requires_indirection;
    for * a: io.args {
        if !a.enabled continue;
        key := ins_cache_key(s, io, a.name);
        found, param := table_find(*caches.direct, key);
        if !found || param == NONE || a.no_cache param = ins_get(s, io, a, vp.*);
        assert(param != NONE);
        pt := vtype(param);
        if pt == ir.t_void param = const_null_value(a.ty);
        else if ins_is_aggregate_or_vector(pt) || dl_type_size_bits(pt) > dl_type_size_bits(a.ty) {
            if !ins_is_potentially_indirect(d, a) {
                table_set(*caches.direct, key, param);
                ins_warn(tprint("indirection needed for % in %, but not indicated. Instrumentation is skipped", a.name, ins_io_name(io)));
                ins_restore_ip(s, guard);
                return NONE;
            }
            force = true;
        } else param = ins_try_to_cast(s, param, a.ty);
        table_set(*caches.direct, key, param);
        array_add(*params, param);
    }
    if force {
        fnc := ins_fn(s);
        offset := 0;
        for * a: io.args {
            if !a.enabled continue;
            if !ins_is_potentially_indirect(d, a) { offset += 1; continue; }
            cpi := offset;
            offset += 1;
            if !(a.flags & INS_ARG_INDIRECT_HAS_SIZE) {
                array_insert_at(*params, const_int(ir.t_i32, dl_type_store_size(vtype(params[cpi]))), offset);
                offset += 1;
            }
            key := ins_cache_key(s, io, a.name);
            found, cached := table_find(*caches.indirect, key);
            if found && cached != NONE { params[cpi] = cached; continue; }
            ai := ins_get_alloca(s, fnc, vtype(params[cpi]));
            irb_store(*s.b, params[cpi], ai, dl_abi_align(vtype(params[cpi])));
            params[cpi] = ai;
            table_set(*caches.indirect, key, ai);
        }
    }
    if !force {
        // SetInsertPoint(IP): the debug location of the instruction at IP
        if ip.pt == NONE fatal("instrumentor: an instrumentation call at the end of a block (LLVM dereferences end())");
        irb_set_at(*s.b, ip.bb, ip.pt, ip.head);
    }
    ins_ensure_dbg_loc(s);
    fty := ins_llvm_signature(d, force);
    name := ins_rt_name(s, ifx ins_loc_is_pre(io.loc) then "pre_" else "post_", ins_io_name(io), ifx force then "_ind" else "");
    callee: San_Callee; callee.fty = fty; callee.callee = san_get_or_insert_function(name, fty);
    ci := san_call(*s.b, callee, params);
    call_add_fn_attr(ci, Attr_Kind.WillReturn);
    for * a: io.args {
        if !a.enabled || !ins_is_replacable(a) continue;
        custom := (a.flags & INS_ARG_REPLACABLE_CUSTOM) != 0;
        key := ins_cache_key(s, io, a.name);
        nv := ci;
        if func_ret(fty) == ir.t_void || custom { _, nv = table_find(*caches.direct, key); }
        assert(nv != NONE);
        if force && !custom && ins_is_potentially_indirect(d, a) {
            _, q := table_find(*caches.indirect, key);
            nv = irb_load(*s.b, vtype(vp.*), q, dl_abi_align(vtype(vp.*)));
        }
        vp.* = ins_set(s, a, vp.*, nv);
    }
    ins_restore_ip(s, guard);
    return ci;
}

// InstrumentationOpportunity::instrument
ins_io_instrument :: (s: *Ins, io: *Ins_Io, vp: *Value_Id, changed: *bool, caches: *Ins_Caches) -> Value_Id {
    if !ins_evaluate_filter(s, io, vp.*, changed) return NONE;
    changed.* = true;
    d := ins_call_desc(io);
    return ins_llvm_call(s, *d, vp, caches);
}

// ---------------------------------------------------------------- filters (InstrumentorUtils.cpp)

Ins_Prop_Kind :: enum u8 { INT; STRING; POINTER; UNKNOWN; }
Ins_Filter :: struct {
    expr: string;
    pos: s64;
    ints: Table(string, s64);
    strs: Table(string, string);
    ptrs: Table(string, Value_Id);
    dyn: Table(string, Ins_Prop_Kind);
    err: string;
}

ins_evaluate_filter :: (s: *Ins, io: *Ins_Io, v: Value_Id, changed: *bool) -> bool {
    if io.filter.count == 0 return true;
    fe: Ins_Filter;
    fe.expr = io.filter;
    fe.ints.allocator = temp; fe.strs.allocator = temp; fe.ptrs.allocator = temp; fe.dyn.allocator = temp;
    for * a: io.args {
        if !a.enabled continue;
        av := ins_get(s, io, a, v);
        if av == NONE continue;
        changed.* = true;
        if vkind(av) == .C_INT {
            table_set(*fe.ints, a.name, const_int_sext(av));
        } else if (a.flags & INS_ARG_STRING) && is_constant_kind(vkind(av)) {
            if vkind(av) == .GLOBAL_VAR && glob(av).is_const && glob(av).has_init {
                ok, str := const_data_c_string(gv_initializer(av));
                if ok table_set(*fe.strs, a.name, str);
            }
        } else if is_ptr_type(vtype(av)) {
            table_set(*fe.ptrs, a.name, av);
        } else {
            k: Ins_Prop_Kind = ifx is_int_type(a.ty) then .INT else ifx a.flags & INS_ARG_STRING then .STRING else ifx is_ptr_type(a.ty) then .POINTER else .UNKNOWN;
            table_set(*fe.dyn, a.name, k);
        }
    }
    ok, r := ins_filter_evaluate(*fe);
    if !ok {
        ins_error(tprint("malformed filter expression for instrumentation opportunity '%': %\nFilter: %", ins_io_name(io), fe.err, io.filter));
        return false;
    }
    return r;
}

// ConstantDataArray::isCString / getAsCString
const_data_c_string :: (c: Value_Id) -> bool, string {
    t := vtype(c);
    if type_kind(t) != .ARRAY || type_elem(t) != ir.t_i8 return false, "";
    n := type_count(t);
    if n == 0 return false, "";
    k := vkind(c);
    bytes := NewArray(cast(s64) n, u8,, temp);
    if k == .C_ZERO {
        if n != 1 return false, "";
        return true, "";
    }
    if k != .C_DATA return false, "";
    for i: 0..cast(s64) n - 1 bytes[i] = cast(u8) const_data_elt(c, cast(u64) i);
    if bytes[n - 1] != 0 return false, "";
    for i: 0..cast(s64) n - 2 if bytes[i] == 0 return false, "";
    return true, string.{cast(s64) n - 1, bytes.data};
}

ins_fe_ws :: (f: *Ins_Filter) { while f.pos < f.expr.count && is_c_space(f.expr[f.pos]) f.pos += 1; }
is_c_space :: (c: u8) -> bool { return c == #char " " || c == #char "\t" || c == #char "\n" || c == 0x0B || c == 0x0C || c == #char "\r"; }
ins_fe_fail :: (f: *Ins_Filter, msg: string) { f.err = msg; }

ins_filter_evaluate :: (f: *Ins_Filter) -> bool, bool {
    if f.expr.count == 0 return true, true;
    ok, r := ins_fe_or(f);
    ins_fe_ws(f);
    if f.pos < f.expr.count && ok {
        n := min(10, f.expr.count - f.pos);
        { ins_fe_fail(f, tprint("unexpected characters at position %: '%'", f.pos, slice(f.expr, f.pos, n))); return false, false; }
    }
    return ok, r;
}
ins_fe_or :: (f: *Ins_Filter) -> bool, bool {
    ok, r := ins_fe_and(f);
    while ok {
        ins_fe_ws(f);
        if f.pos + 1 < f.expr.count && f.expr[f.pos] == #char "|" && f.expr[f.pos + 1] == #char "|" {
            f.pos += 2;
            ok2, r2 := ins_fe_and(f);
            if !ok2 return false, false;
            r = r || r2;
        } else break;
    }
    return ok, r;
}
ins_fe_and :: (f: *Ins_Filter) -> bool, bool {
    ok, r := ins_fe_primary(f);
    while ok {
        ins_fe_ws(f);
        if f.pos + 1 < f.expr.count && f.expr[f.pos] == #char "&" && f.expr[f.pos + 1] == #char "&" {
            f.pos += 2;
            ok2, r2 := ins_fe_primary(f);
            if !ok2 return false, false;
            r = r && r2;
        } else break;
    }
    return ok, r;
}
ins_fe_primary :: (f: *Ins_Filter) -> bool, bool {
    ins_fe_ws(f);
    if f.pos < f.expr.count && f.expr[f.pos] == #char "(" {
        f.pos += 1;
        ok, r := ins_fe_or(f);
        ins_fe_ws(f);
        if ok && (f.pos >= f.expr.count || f.expr[f.pos] != #char ")") { ins_fe_fail(f, tprint("expected ')' at position %", f.pos)); return false, false; }
        f.pos += 1;
        return ok, r;
    }
    okc, rc := ins_fe_comparison(f);
    return okc, rc;
}
ins_fe_string_literal :: (f: *Ins_Filter) -> bool, string {
    ins_fe_ws(f);
    if f.pos >= f.expr.count || f.expr[f.pos] != #char "\"" { f.err = tprint("expected string literal at position %", f.pos); return false, ""; }
    f.pos += 1;
    start := f.pos;
    while f.pos < f.expr.count && f.expr[f.pos] != #char "\"" f.pos += 1;
    if f.pos >= f.expr.count { f.err = tprint("unclosed string literal starting at position %", start - 1); return false, ""; }
    r := slice(f.expr, start, f.pos - start);
    f.pos += 1;
    return true, r;
}
is_c_alnum :: (c: u8) -> bool { return (c >= #char "0" && c <= #char "9") || rx_isalpha(c); }
ins_fe_comparison :: (f: *Ins_Filter) -> bool, bool {
    ins_fe_ws(f);
    start := f.pos;
    while f.pos < f.expr.count && (is_c_alnum(f.expr[f.pos]) || f.expr[f.pos] == #char "_") f.pos += 1;
    prop := slice(f.expr, start, f.pos - start);
    if prop.count == 0 { ins_fe_fail(f, tprint("expected property name at position %", f.pos)); return false, false; }
    ins_fe_ws(f);
    if f.pos < f.expr.count && f.expr[f.pos] == #char "." {
        f.pos += 1;
        ins_fe_ws(f);
        start = f.pos;
        while f.pos < f.expr.count && rx_isalpha(f.expr[f.pos]) f.pos += 1;
        method := slice(f.expr, start, f.pos - start);
        ins_fe_ws(f);
        if method == "startswith" {
            if f.pos >= f.expr.count || f.expr[f.pos] != #char "(" { ins_fe_fail(f, tprint("expected '(' after 'startswith' at position %", f.pos)); return false, false; }
            f.pos += 1;
            okp, prefix := ins_fe_string_literal(f);
            if !okp return false, false;
            ins_fe_ws(f);
            if f.pos >= f.expr.count || f.expr[f.pos] != #char ")" { ins_fe_fail(f, tprint("expected ')' to close 'startswith' call at position %", f.pos)); return false, false; }
            f.pos += 1;
            found, sv := table_find(*f.strs, prop);
            if found return true, begins_with(sv, prefix);
            fd, dk := table_find(*f.dyn, prop);
            if fd && dk == .STRING return true, true;
            { ins_fe_fail(f, tprint("startswith is only valid on string properties not '%'", prop)); return false, false; }
        }
        { ins_fe_fail(f, tprint("unknown method '%' on property '%'", method, prop)); return false, false; }
    }
    two :: (f: *Ins_Filter, a: u8, b: u8) -> bool { return f.expr[f.pos] == a && f.pos + 1 < f.expr.count && f.expr[f.pos + 1] == b; }
    fi, lhs := table_find(*f.ints, prop);
    if fi {
        Op :: enum { EQ; NE; LT; GT; LE; GE; }
        o: Op;
        if f.pos < f.expr.count {
            if two(f, #char "=", #char "=") { o = .EQ; f.pos += 2; }
            else if two(f, #char "!", #char "=") { o = .NE; f.pos += 2; }
            else if two(f, #char "<", #char "=") { o = .LE; f.pos += 2; }
            else if two(f, #char ">", #char "=") { o = .GE; f.pos += 2; }
            else if f.expr[f.pos] == #char "<" { o = .LT; f.pos += 1; }
            else if f.expr[f.pos] == #char ">" { o = .GT; f.pos += 1; }
            else { ins_fe_fail(f, tprint("expected comparison operator (==, !=, <, >, <=, >=) at position %", f.pos)); return false, false; }
        } else { ins_fe_fail(f, tprint("expected comparison operator after property '%'", prop)); return false, false; }
        ins_fe_ws(f);
        start = f.pos;
        negative := false;
        if f.pos < f.expr.count && f.expr[f.pos] == #char "-" { negative = true; f.pos += 1; }
        ds := f.pos;
        while f.pos < f.expr.count && rx_isdigit(f.expr[f.pos]) f.pos += 1;
        if f.pos == ds { ins_fe_fail(f, tprint("expected integer value at position %", f.pos)); return false, false; }
        vs := slice(f.expr, start, f.pos - start);
        // StringRef::getAsInteger(10, int64_t): the text includes the '-'
        okn, rhs := ins_parse_s64(vs);
        if !okn { ins_fe_fail(f, tprint("invalid integer value '%'", vs)); return false, false; }
        if negative rhs = -rhs;
        if o == {
            case .EQ; return true, lhs == rhs;
            case .NE; return true, lhs != rhs;
            case .LT; return true, lhs < rhs;
            case .GT; return true, lhs > rhs;
            case .LE; return true, lhs <= rhs;
            case .GE; return true, lhs >= rhs;
        }
        return true, true;
    }
    fs, lhs_s := table_find(*f.strs, prop);
    if fs {
        eq := true;
        if f.pos < f.expr.count {
            if two(f, #char "=", #char "=") { eq = true; f.pos += 2; }
            else if two(f, #char "!", #char "=") { eq = false; f.pos += 2; }
            else { ins_fe_fail(f, tprint("string property '%' only supports == and != operators", prop)); return false, false; }
        } else { ins_fe_fail(f, tprint("expected comparison operator after string property '%'", prop)); return false, false; }
        ins_fe_ws(f);
        okr, rhs := ins_fe_string_literal(f);
        if !okr return false, false;
        return true, ifx eq then lhs_s == rhs else lhs_s != rhs;
    }
    fp, lhs_p := table_find(*f.ptrs, prop);
    if fp {
        eq := true;
        if f.pos < f.expr.count {
            if two(f, #char "=", #char "=") { eq = true; f.pos += 2; }
            else if two(f, #char "!", #char "=") { eq = false; f.pos += 2; }
            else { ins_fe_fail(f, tprint("pointer property '%' only supports == and != operators", prop)); return false, false; }
        } else { ins_fe_fail(f, tprint("expected comparison operator after pointer property '%'", prop)); return false, false; }
        ins_fe_ws(f);
        start = f.pos;
        while f.pos < f.expr.count && rx_isalpha(f.expr[f.pos]) f.pos += 1;
        rhs := slice(f.expr, start, f.pos - start);
        if rhs != "null" { ins_fe_fail(f, tprint("pointer comparisons only support 'null' as right-hand side, got '%'", rhs)); return false, false; }
        if !is_constant_kind(vkind(lhs_p)) return true, true;
        is_null := is_null_value(lhs_p);
        return true, ifx eq then is_null else !is_null;
    }
    if table_contains(*f.dyn, prop) return true, true;
    { ins_fe_fail(f, tprint("expected enabled property name, got '%'", prop)); return false, false; }
}
// StringRef::getAsInteger(10, int64_t) on "-?[0-9]+" (the caller guarantees the shape)
ins_parse_s64 :: (s: string) -> bool, s64 {
    neg := s.count && s[0] == #char "-";
    v: u64 = 0;
    for i: (ifx neg then 1 else 0)..s.count-1 {
        d := cast(u64) (s[i] - #char "0");
        if v > (0xFFFF_FFFF_FFFF_FFFF - d) / 10 return false, 0;
        v = v * 10 + d;
    }
    if neg { if v > 0x8000_0000_0000_0000 return false, 0; return true, -cast,no_check(s64) v; }
    if v > 0x7FFF_FFFF_FFFF_FFFF return false, 0;
    return true, cast(s64) v;
}

// ---------------------------------------------------------------- InstrumentorImpl

// createRegex
ins_create_regex :: (str: string, name: string) -> Rx, bool {
    if str.count == 0 { r: Rx; return r, false; }
    rx := rx_compile(str);
    if rx.error {
        ins_error(tprint("failed to parse % regex: %", name, rx_error_message(rx.error)));
        return rx, false;
    }
    return rx, true;
}

ins_should_instrument_target :: (s: *Ins) -> bool {
    t := triple_parse(ir.triple);
    is_gpu := t.arch == .amdgpu || t.arch == .r600 || t.arch == .nvptx || t.arch == .nvptx64;
    matches := true;
    rx, valid := ins_create_regex(ins_bco(s, "target_regex").s, "target");
    if valid matches = rx_match(*rx, ir.triple);
    return ((is_gpu && ins_bco(s, "gpu_enabled").b) || (!is_gpu && ins_bco(s, "host_enabled").b)) && matches;
}

ins_should_instrument_function :: (s: *Ins, f: Value_Id) -> bool {
    if is_declaration(f) return false;
    matches := true;
    if s.fn_regex_valid matches = rx_match(*s.fn_regex, vname(f));
    return (matches && !begins_with(vname(f), ins_rt_prefix(s))) || fn_has_str_attr(f, "instrument");
}

ins_instrument_instruction :: (s: *Ins, i: Value_Id, caches: *Ins_Caches) -> bool {
    changed := false;
    if table_contains(*s.new_insts, i) return changed;
    s.epoch += 1;
    ip := i;
    found, io := table_find(*s.inst_pre, cast(u8) inst_op(i));
    if found {
        irb_set_before(*s.b, i);
        ins_ensure_dbg_loc(s);
        ins_io_instrument(s, io, *ip, *changed, caches);
    }
    found2, io2 := table_find(*s.inst_post, cast(u8) inst_op(i));
    if found2 {
        irb_set_before(*s.b, inst(i).next);
        ins_ensure_dbg_loc(s);
        ins_io_instrument(s, io2, *ip, *changed, caches);
    }
    ins_return_allocas(s);
    return changed;
}

ins_instrument_function :: (s: *Ins, f: Value_Id) -> bool {
    changed := false;
    if !ins_should_instrument_function(s, f) return changed;
    caches: Ins_Caches; caches.direct.allocator = temp; caches.indirect.allocator = temp;
    final_tis: [..] Value_Id; final_tis.allocator = temp;
    for bb: vf_reverse_post_order(f) {
        i := block(bb).first;
        while i != NONE {
            if ins_instrument_instruction(s, i, *caches) changed = true;
            i = inst(i).next;
        }
        t := block_terminator(bb);
        if num_successors(t) == 0 array_add(*final_tis, t);
    }
    fp := f;
    for io: s.choices[cast(s64) Ins_Loc.FUNCTION_PRE] {
        if !io.enabled continue;
        s.epoch += 1;
        entry := fn_entry(f);
        irb_set_before(*s.b, block_first_non_phi_or_dbg_or_alloca(entry));
        ins_ensure_dbg_loc(s);
        ins_io_instrument(s, io, *fp, *changed, *caches);
        ins_return_allocas(s);
    }
    for io: s.choices[cast(s64) Ins_Loc.FUNCTION_POST] {
        if !io.enabled continue;
        s.epoch += 1;
        for t: final_tis {
            irb_set_before(*s.b, t);
            ins_ensure_dbg_loc(s);
            ins_io_instrument(s, io, *fp, *changed, *caches);
            ins_return_allocas(s);
        }
    }
    return changed;
}

ins_instrument_module :: (s: *Ins) -> bool {
    globals: [..] Value_Id; globals.allocator = temp;
    for gv: ir.m_globals {
        if glob(gv).section == "llvm.metadata" || vname(gv) == "llvm.global_dtors" || vname(gv) == "llvm.global_ctors" continue;
        array_add(*globals, gv);
    }
    create_ytor :: (s: *Ins, ctor: bool) -> Value_Id {
        // Function::Create(Ty, Linkage, Name, M): the module's program address space
        f := new_function(type_func(ir.t_void, .[], false), "", dl.program_as);
        gv_set_linkage(f, .PRIVATE);
        array_add(*ir.m_functions, f);
        set_name(f, ins_rt_name(s, ifx ctor then "ctor" else "dtor", ""));
        entry := create_block(f, "entry");
        irb_set_at(*s.b, entry, NONE, false);
        s.b.dbg = NONE;
        ins_ensure_dbg_loc(s);
        irb_insert(*s.b, new_inst(.RET, ir.t_void, 0));
        if ctor append_to_global_ctors(f, 1000); else append_to_global_dtors(f, 1000);
        return f;
    }
    caches: Ins_Caches; caches.direct.allocator = temp; caches.indirect.allocator = temp;
    ctor_fn: Value_Id = NONE; dtor_fn: Value_Id = NONE;
    changed := false;
    for loc: Ins_Loc.[.MODULE_PRE, .MODULE_POST] {
        is_pre := ins_loc_is_pre(loc);
        for io: s.choices[cast(s64) loc] {
            if !io.enabled continue;
            y := ifx is_pre then *ctor_fn else *dtor_fn;
            if y.* == NONE { y.* = create_ytor(s, is_pre); changed = true; }
            ins_set_past_allocas(s, y.*);
            ins_ensure_dbg_loc(s);
            yp := y.*;
            s.epoch += 1;
            ins_io_instrument(s, io, *yp, *changed, *caches);
            ins_return_allocas(s);
        }
    }
    for loc: Ins_Loc.[.GLOBAL_PRE, .GLOBAL_POST] {
        is_pre := ins_loc_is_pre(loc);
        for io: s.choices[cast(s64) loc] {
            if !io.enabled continue;
            y := ifx is_pre then *ctor_fn else *dtor_fn;
            if y.* == NONE { y.* = create_ytor(s, is_pre); changed = true; }
            for gv: globals {
                if begins_with(vname(gv), "llvm.") || begins_with(vname(gv), ins_rt_prefix(s)) continue;
                if is_pre irb_set_before(*s.b, block_terminator(fn_entry(y.*)));
                else ins_set_past_allocas(s, y.*);
                ins_ensure_dbg_loc(s);
                gp := gv;
                s.epoch += 1;
                ins_io_instrument(s, io, *gp, *changed, *caches);
                ins_return_allocas(s);
            }
        }
    }
    return changed;
}

// InstrumentorImpl::instrument
ins_instrument :: (s: *Ins) -> bool {
    changed := false;
    if !ins_should_instrument_target(s) return changed;
    s.fn_regex, s.fn_regex_valid = ins_create_regex(ins_bco(s, "function_regex").s, "function");
    for io: s.choices[cast(s64) Ins_Loc.INSTRUCTION_PRE] if io.enabled for ins_io_opcodes(io) table_set(*s.inst_pre, cast(u8) it, io);
    for io: s.choices[cast(s64) Ins_Loc.INSTRUCTION_POST] if io.enabled for ins_io_opcodes(io) table_set(*s.inst_post, cast(u8) it, io);
    if ins_instrument_module(s) changed = true;
    fns: [..] Value_Id; fns.allocator = temp;
    for ir.m_functions array_add(*fns, it);
    for f: fns if ins_instrument_function(s, f) changed = true;
    return changed;
}

// InstrumentorPass::run
instrumentor_run :: () -> Preserved {
    s := New(Ins,, temp);
    s.global_strings.allocator = temp; s.constant_globals.allocator = temp; s.underlying.allocator = temp;
    s.bpi_map.allocator = temp; s.new_insts.allocator = temp; s.alloca_map.allocator = temp;
    s.used_allocas.allocator = temp; s.erasable.allocator = temp; s.inst_pre.allocator = temp; s.inst_post.allocator = temp;
    s.bcos.allocator = temp;
    for * s.choices it.allocator = temp;
    irb_insert_hook = *s.new_insts;
    irb_insert_hook_epoch = *s.epoch;
    defer { irb_insert_hook = null; irb_insert_hook_epoch = null; }
    changed := false;
    ins_read_config_paths_file(ins_cl.config_paths_file);
    multiple := ins_cl.config_files.count > 1;
    idx := 0;
    while true {
        config_file := ifx ins_cl.config_files.count then ins_cl.config_files[idx] else "";
        table_reset(*s.inst_pre); table_reset(*s.inst_post);
        s.fn_regex_valid = false;
        ins_config_init(s);
        if ins_read_config_from_json(s, config_file) {
            ins_write_config_to_json(s, ifx multiple then tprint("%.%", ins_cl.output_config_file, idx) else ins_cl.output_config_file);
            ins_print_runtime_stub(s, ins_bco(s, "runtime_stubs_file").s);
            if ins_instrument(s) changed = true;
        }
        idx += 1;
        if idx >= ins_cl.config_files.count break;
    }
    // ~InstrumentorIRBuilderTy: erase the erasable instructions
    for s.erasable {
        if vtype(it) != ir.t_void rauw_with_metadata(it, const_poison(vtype(it)));
        erase_inst_with_metadata(it);
    }
    if !changed return PRESERVE_ALL;
    printer_note_ir_changed();
    return PRESERVE_NONE;
}

// ---------------------------------------------------------------- InstrumentorConfigFile.cpp

// setupMemoryBuffer: (ok, contents, error message)
ins_read_file :: (name: string) -> bool, string, string {
    if name == "-" fatal("instrumentor: reading a configuration from stdin ('-') is not supported");
    text, ok := read_entire_file(name, log_errors = false);
    if ok return true, text, "";
    // errorCodeToError(EC) -> EC.message()
    errno := gcov_c_errno().*;
    fd := gcov_c_open(temp_c_string(name), 0, 0);
    if fd >= 0 { gcov_c_close(fd); return false, "", "Is a directory"; }
    return false, "", to_string(gcov_c_strerror(gcov_c_errno().*));
}

ins_closest :: (keys: [] string, missing: string) -> string {
    max_edit: u32 = 5;
    closest := "";
    for keys {
        d := edit_distance_insensitive(missing, it, true, max_edit);
        if d < max_edit { closest = it; max_edit = d; }
    }
    return closest;
}

// readConfigFromJSON
ins_read_config_from_json :: (s: *Ins, file: string) -> bool {
    if file.count == 0 return true;
    ok, text, err := ins_read_file(file);
    if !ok { ins_warn(tconcat("failed to open instrumentor configuration file for reading: ", err)); return false; }
    root, perr := lj_parse(text);
    if !root { ins_warn(tconcat("failed to parse instrumentor configuration file: ", perr)); return false; }
    config := lj_get_as_object(root);
    if !config { ins_warn("failed to parse instrumentor configuration file, expected an object '{ ... }'"); return false; }
    seen: Table(*Ins_Io, bool); seen.allocator = temp;
    for ci: lj_object_order(config) {
        key := config.keys[ci];
        obj := lj_get_as_object(config.vals[ci]);
        if !obj { ins_warn("malformed JSON configuration, expected an object"); continue; }
        if key == "configuration" {
            names: [..] string; names.allocator = temp;
            for s.bcos array_add(*names, it.name);
            // StringMap<BaseConfigurationOption *> BCOMap: closestOption iterates its keys (StringMap order)
            for oi: lj_object_order(obj) {
                k := obj.keys[oi];
                bo := ins_bco(s, k);
                if bo {
                    if !bo.is_bool {
                        okv, v := lj_get_as_string(obj.vals[oi]);
                        if okv bo.s = copy_string(v);
                        else ins_warn(tprint("configuration key '%' expects a string, value ignored", k));
                    } else {
                        okv, v := lj_get_as_boolean(obj.vals[oi]);
                        if okv bo.b = v;
                        else ins_warn(tprint("configuration key '%' expects a boolean, value ignored", k));
                    }
                } else if !ends_with(k, ".description") {
                    diag := tprint("configuration key '%' not found and ignored", k);
                    closest := ins_closest(string_map_order(names), k);
                    if closest.count diag = tprint("%; did you mean '%'?", diag, closest);
                    ins_warn(diag);
                }
            }
            continue;
        }
        loc := -1;
        for INS_LOC_NAMES if it == key { loc = it_index; break; }
        if loc < 0 {
            // getKindFromStr: Default(Last) = SPECIAL_VALUE
            loc = cast(s64) Ins_Loc.SPECIAL_VALUE;
        }
        for oi: lj_object_order(obj) {
            k := obj.keys[oi];
            inner := lj_get_as_object(obj.vals[oi]);
            if !inner { ins_warn("malformed JSON configuration, expected an object"); continue; }
            io := ins_choice(s, cast(Ins_Loc) loc, k);
            if !io {
                diag := tprint("malformed JSON configuration, expected an object matching an instrumentor choice, got '%'", k);
                names: [..] string; names.allocator = temp;
                for s.choices[loc] array_add(*names, ins_io_name(it));
                // MapVector::keys(): insertion order
                closest := ins_closest(names, k);
                if closest.count diag = tprint("%; did you mean '%'?", diag, closest);
                ins_warn(diag);
                continue;
            }
            table_set(*seen, io, true);
            value_map: Table(string, bool); value_map.allocator = temp;
            replace_map: Table(string, bool); replace_map.allocator = temp;
            filter := "";
            opts: [..] string; opts.allocator = temp;
            add_opt :: (opts: *[..] string, n: string) { for opts.* if it == n return; array_add(opts, n); }
            add_opt(*opts, "enabled"); add_opt(*opts, "filter");
            for io.args add_opt(*opts, it.name);
            for ii: lj_object_order(inner) {
                name := inner.keys[ii];
                if name == "filter" {
                    okv, v := lj_get_as_string(inner.vals[ii]);
                    if okv filter = copy_string(v);
                } else if ends_with(name, ".replace") {
                    name = slice(name, 0, name.count - ".replace".count);
                    okv, v := lj_get_as_boolean(inner.vals[ii]);
                    table_set(*replace_map, name, okv && v);
                } else {
                    okv, v := lj_get_as_boolean(inner.vals[ii]);
                    table_set(*value_map, name, okv && v);
                }
                known := false;
                for opts if it == name { known = true; break; }
                if !known {
                    diag := tprint("unrecognized JSON property '%' in configuration for '%'", name, ins_io_name(io));
                    // StringSet<> IOOpts: closestOption iterates its keys (StringMap order)
                    closest := ins_closest(string_map_order(opts), name);
                    if closest.count diag = tprint("%; did you mean '%'?", diag, closest);
                    ins_warn(diag);
                }
            }
            _, en := table_find(*value_map, "enabled");
            io.enabled = en;
            io.filter = filter;
            for * a: io.args {
                _, e := table_find(*value_map, a.name);
                a.enabled = e;
                _, r := table_find(*replace_map, a.name);
                if !r a.flags &= ~cast(u32) (INS_ARG_REPLACABLE | INS_ARG_REPLACABLE_CUSTOM);
            }
        }
    }
    for l: s.choices for l if !table_contains(*seen, it) it.enabled = false;
    return true;
}

// readConfigPathsFile: appends to the -instrumentor-read-config-files list
ins_read_config_paths_file :: (file: string) -> bool {
    if file.count == 0 return true;
    ok, text, err := ins_read_file(file);
    if !ok { ins_warn(tconcat("failed to open instrumentor configuration paths file for reading: ", err)); return false; }
    dir := slice(file, 0, max(sp_parent_path_end(file, false), 0));
    // StringRef::detectEOL
    eol := "\n";
    p := find_index_from_left(text, #char "\r");
    if p >= 0 {
        if p + 1 < text.count && text[p + 1] == #char "\n" eol = "\r\n";
        else if p > 0 && text[p - 1] == #char "\n" eol = "\n\r";
        else eol = "\r";
    }
    content := text;
    while true {
        lhs, rhs := content, "";
        q := find_index_from_left(content, eol);
        if q >= 0 { lhs = slice(content, 0, q); rhs = slice(content, q + eol.count, content.count - q - eol.count); }
        path := trim(lhs);
        if !(path.count && path[0] == #char "/") path = sp_append(dir, path, false);
        array_add(*ins_cl.config_files, copy_string(path));
        content = trim(rhs);
        if content.count == 0 break;
    }
    return true;
}

// writeConfigToJSON
ins_write_config_to_json :: (s: *Ins, file: string) {
    if file.count == 0 return;
    j: Lj_OStream; lj_os_init(*j, 2);
    lj_object_begin(*j);
    lj_attribute_begin(*j, "configuration");
    lj_object_begin(*j);
    for s.bcos {
        if it.is_bool lj_attribute_bool(*j, it.name, it.b);
        else lj_attribute_string(*j, it.name, it.s);
        if it.desc.count lj_attribute_string(*j, tconcat(it.name, ".description"), it.desc);
    }
    lj_object_end(*j);
    lj_attribute_end(*j);
    for l: 0..INS_LOC_NAMES.count-1 {
        if s.choices[l].count == 0 continue;
        lj_attribute_begin(*j, INS_LOC_NAMES[l]);
        lj_object_begin(*j);
        for io: s.choices[l] {
            lj_attribute_begin(*j, ins_io_name(io));
            lj_object_begin(*j);
            lj_attribute_bool(*j, "enabled", io.enabled);
            lj_attribute_string(*j, "filter", io.filter);
            lj_attribute_string(*j, "filter.description", "Static property filter to exclude instrumentation.");
            for a: io.args {
                lj_attribute_bool(*j, a.name, a.enabled);
                if (a.flags & INS_ARG_REPLACABLE) || (a.flags & INS_ARG_REPLACABLE_CUSTOM) lj_attribute_bool(*j, tconcat(a.name, ".replace"), true);
                if a.desc.count lj_attribute_string(*j, tconcat(a.name, ".description"), a.desc);
            }
            lj_object_end(*j);
            lj_attribute_end(*j);
        }
        lj_object_end(*j);
        lj_attribute_end(*j);
    }
    lj_object_end(*j);
    text := builder_to_string(*j.out,, temp);
    ok, err := ins_write_file(file, text);
    if !ok ins_warn(tconcat("failed to open instrumentor configuration file for writing: ", err));
}

// raw_fd_ostream(Filename, EC): (ok, EC.message())
ins_write_file :: (name: string, text: string) -> bool, string {
    if name == "-" fatal("instrumentor: writing to stdout ('-') is not supported");
    fd := gcov_c_open(temp_c_string(name), 1 | 0x40 | 0x200 | 0x80000, 0x1b6);
    if fd < 0 return false, to_string(gcov_c_strerror(gcov_c_errno().*));
    written: s64 = 0;
    while written < text.count {
        w := gcov_c_write(fd, text.data + written, cast(u64) (text.count - written));
        if w <= 0 fatal("instrumentor: writing % failed", name);
        written += w;
    }
    gcov_c_close(fd);
    return true, "";
}

// The order a StringMap iterates its keys (llvm/lib/Support/StringMap.cpp): xxh3-based djbHash? StringMap uses
// xxh3_64bits (StringMapImpl::hash), quadratic probing, 16 buckets at first, grown at 3/4 load.
string_map_order :: (keys: [] string) -> [] string {
    nb: u32 = 0;
    buckets: [] s64;
    count: u32 = 0;
    insert :: (buckets: [] s64, nb: u32, keys: [] string, k: s64) {
        h := cast,no_check(u32) xxh3_64bits(cast([] u8) keys[k]);
        b := h & (nb - 1);
        probe: u32 = 1;
        while buckets[b] >= 0 { b = (b + probe) & (nb - 1); probe += 1; }
        buckets[b] = k;
    }
    for k: 0..keys.count-1 {
        if nb == 0 { nb = 16; buckets = NewArray(nb, s64,, temp); for * buckets it.* = -1; }
        insert(buckets, nb, keys, k);
        count += 1;
        if count * 4 > nb * 3 {
            old := buckets;
            nb *= 2;
            buckets = NewArray(nb, s64,, temp);
            for * buckets it.* = -1;
            for old if it >= 0 insert(buckets, nb, keys, it);
        }
    }
    out: [..] string; out.allocator = temp;
    for buckets if it >= 0 array_add(*out, keys[it]);
    return out;
}

// StringRef::edit_distance_insensitive(Other, AllowReplacements, MaxEditDistance)
edit_distance_insensitive :: (from: string, to: string, allow_replacements: bool, max_edit: u32) -> u32 {
    lower :: (c: u8) -> u8 { if c >= #char "A" && c <= #char "Z" return c + 32; return c; }
    m := from.count; n := to.count;
    if max_edit {
        if (ifx m > n then m - n else n - m) > cast(s64) max_edit return max_edit + 1;
    }
    row := NewArray(n + 1, u32,, temp);
    for i: 0..n row[i] = cast(u32) i;
    for y: 1..m {
        row[0] = cast(u32) y;
        best_this_row := row[0];
        previous := cast(u32) (y - 1);
        cur_item := lower(from[y - 1]);
        for x: 1..n {
            old_row := row[x];
            if allow_replacements {
                row[x] = min(previous + ifx cur_item == lower(to[x - 1]) then cast(u32) 0 else 1, min(row[x - 1], row[x]) + 1);
            } else {
                if cur_item == lower(to[x - 1]) row[x] = previous;
                else row[x] = min(row[x - 1], row[x]) + 1;
            }
            previous = old_row;
            best_this_row = min(best_this_row, row[x]);
        }
        if max_edit && best_this_row > max_edit return max_edit + 1;
    }
    return row[n];
}

// ---------------------------------------------------------------- InstrumentorStubPrinter.cpp

ins_c_type :: (t: Type_Id, flags: u32) -> string, string {
    if is_int_type(t) {
        bw := type_int_width(t);
        if bw == 1 return "bool ", "bool *";
        s := tprint("int%_t ", bw);
        return s, tconcat(s, "*");
    }
    if is_ptr_type(t) return ifx flags & INS_ARG_STRING then "char *" else "void *", "void **";
    if type_kind(t) == .FLOAT return "float ", "float *";
    if type_kind(t) == .DOUBLE return "double ", "double *";
    return "<>", "<>";
}
ins_printf_format :: (t: Type_Id, flags: u32) -> string {
    if flags & INS_ARG_TYPEID return "%s";
    if is_int_type(t) {
        if type_int_width(t) > 32 return "%\" PRId64 \"";
        return "%\" PRId32 \"";
    }
    if is_ptr_type(t) return ifx flags & INS_ARG_STRING then "%s" else "%p";
    if type_kind(t) == .FLOAT return "%f";
    if type_kind(t) == .DOUBLE return "%lf";
    return "<>";
}

// createCBodies
ins_c_bodies :: (s: *Ins, d: *Ins_Call_Desc) -> string, string {
    io := d.io;
    head := tprint("printf(\"% % -- ", ins_io_name(io), ifx ins_loc_is_pre(io.loc) then "pre" else "post");
    dfmt: String_Builder; dfmt.allocator = temp; append(*dfmt, head);
    ifmt: String_Builder; ifmt.allocator = temp; append(*ifmt, head);
    darg: String_Builder; darg.allocator = temp;
    iarg: String_Builder; iarg.allocator = temp;
    dret := ""; iret := "";
    first := true;
    for * a: io.args {
        if !a.enabled continue;
        if !first { append(*dfmt, ", "); append(*ifmt, ", "); }
        first = false;
        argtxt := ifx !(a.flags & INS_ARG_TYPEID) then tconcat(", ", a.name) else tprint(", getLLVMTypeIDName(%)", a.name);
        append(*darg, argtxt); append(*iarg, argtxt);
        append(*dfmt, tconcat(a.name, ": ")); append(*ifmt, tconcat(a.name, ": "));
        if d.num_replaceable == 1 && (a.flags & INS_ARG_REPLACABLE) {
            dret = a.name;
            if !ins_is_potentially_indirect(d, a) iret = a.name;
        }
        if a.flags & INS_ARG_VALUE_PACK {
            append(*dfmt, "[value pack at %p]"); append(*ifmt, "[value pack at %p]");
            continue;
        }
        if !ins_is_potentially_indirect(d, a) {
            f := ins_printf_format(a.ty, a.flags);
            append(*dfmt, f); append(*ifmt, f);
        } else {
            append(*dfmt, ins_printf_format(a.ty, a.flags));
            append(*ifmt, "%p");
            append(*iarg, "_ptr");
            if !(a.flags & INS_ARG_INDIRECT_HAS_SIZE) {
                append(*ifmt, tconcat(", ", a.name, "_size: %\" PRId32 \""));
                append(*iarg, tprint(", %_size", a.name));
            }
        }
    }
    dbody: String_Builder; dbody.allocator = temp;
    ibody: String_Builder; ibody.allocator = temp;
    append(*dbody, builder_to_string(*dfmt,, temp)); append(*dbody, "\\n\""); append(*dbody, builder_to_string(*darg,, temp)); append(*dbody, ");\n");
    append(*ibody, builder_to_string(*ifmt,, temp)); append(*ibody, "\\n\""); append(*ibody, builder_to_string(*iarg,, temp)); append(*ibody, ");\n");
    for ai: 0..io.args.count-1 {
        a := *io.args[ai];
        if !a.enabled || !(a.flags & INS_ARG_VALUE_PACK) continue;
        count_param := "";
        prev := ai - 1;
        while prev >= 0 {
            pa := *io.args[prev];
            if pa.enabled && ascii_equal_insensitive(pa.name, tconcat("num_", a.name)) { count_param = pa.name; break; }
            prev -= 1;
        }
        if count_param.count == 0 count_param = "0 /* count not enabled! */";
        n := a.name;
        t := tconcat(
            "  ValuePackIterator iter_", n, ";\n",
            "  initValuePackIterator(&iter_", n, ", ", n, ", ", count_param, ");\n",
            "  while (iter_", n, ".index < iter_", n, ".count) {\n",
            "    ValuePackHeader header_", n, " = getValuePackHeader(&iter_", n, ");\n",
            "    const void *data_", n, " = getValuePackData(&iter_", n, ");\n",
            "    printf(\"  [%u] type=%s size=%u data=%p\\n\", iter_", n, ".index, getLLVMTypeIDName(header_", n,
            ".type_id), header_", n, ".size, data_", n, ");\n",
            "    nextValuePack(&iter_", n, ");\n",
            "  }\n");
        append(*dbody, t); append(*ibody, t);
    }
    if d.ret_ty != NONE { dret = "0"; iret = "0"; }
    if dret.count append(*dbody, tprint("  return %;\n", dret));
    if iret.count append(*ibody, tprint("  return %;\n", iret));
    return builder_to_string(*dbody,, temp), builder_to_string(*ibody,, temp);
}

ascii_equal_insensitive :: (a: string, b: string) -> bool {
    if a.count != b.count return false;
    lower :: (c: u8) -> u8 { if c >= #char "A" && c <= #char "Z" return c + 32; return c; }
    for i: 0..a.count-1 if lower(a[i]) != lower(b[i]) return false;
    return true;
}

// createCSignature
ins_c_signature :: (s: *Ins, d: *Ins_Call_Desc) -> string, string {
    io := d.io;
    dargs: [..] string; dargs.allocator = temp;
    iargs: [..] string; iargs.allocator = temp;
    dret := "void "; iret := "void ";
    for * a: io.args {
        if !a.enabled continue;
        dty, ity := ins_c_type(a.ty, a.flags);
        darg := tconcat(dty, a.name);
        array_add(*dargs, darg);
        if d.num_replaceable == 1 && (a.flags & INS_ARG_REPLACABLE) {
            dret = dty;
            if !ins_is_potentially_indirect(d, a) iret = dty;
        }
        if !ins_is_potentially_indirect(d, a) array_add(*iargs, darg);
        else {
            array_add(*iargs, tconcat(ity, a.name, "_ptr"));
            if !(a.flags & INS_ARG_INDIRECT_HAS_SIZE) array_add(*iargs, tconcat("int32_t ", a.name, "_size"));
        }
    }
    dname := ins_rt_name(s, ifx ins_loc_is_pre(io.loc) then "pre_" else "post_", ins_io_name(io), "");
    iname := ins_rt_name(s, ifx ins_loc_is_pre(io.loc) then "pre_" else "post_", ins_io_name(io), "_ind");
    sig :: (ret: string, name: string, args: [] string) -> string { return tprint("%1%2(%3)", ret, name, join(..args, ", ",, temp)); }
    if d.ret_ty != NONE { u := ins_c_type(d.ret_ty, 0); dret = u; iret = u; }
    if d.requires_indirection return "", sig(iret, iname, iargs);
    if !d.might_require_indirection return sig(dret, dname, dargs), "";
    return sig(dret, dname, dargs), sig(iret, iname, iargs);
}

// printRuntimeStub (and printRuntimeHeader)
ins_print_runtime_stub :: (s: *Ins, name: string) {
    if name.count == 0 return;
    if name == "-" fatal("instrumentor: writing the runtime stubs to stdout ('-') is not supported");
    // raw_fd_ostream OS(StubRuntimeName): opened first
    fd := gcov_c_open(temp_c_string(name), 1 | 0x40 | 0x200 | 0x80000, 0x1b6);
    if fd < 0 {
        ctx_emit_error(tconcat("failed to open instrumentor stub runtime file for writing: ", to_string(gcov_c_strerror(gcov_c_errno().*))));
        return;
    }
    prefix := ins_rt_prefix(s);
    header := name;
    dot := -1;
    for i: 0..name.count-1 if name[i] == #char "." dot = i;
    if dot >= 0 header = slice(name, 0, dot);
    header = tconcat(header, ".h");
    hok, herr := ins_write_file(header, tconcat(INSTRUMENTOR_RUNTIME_HELPER, "\n// Generated with runtime prefix: ", prefix, "\n"));
    if !hok ctx_emit_error(tconcat("failed to open instrumentor runtime header file for writing: ", herr));
    sb: String_Builder; sb.allocator = temp;
    append(*sb, "//===-- Instrumentor Runtime Stub -----------------------------------------===//\n");
    append(*sb, "//\n");
    append(*sb, "// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.\n");
    append(*sb, "// See https://llvm.org/LICENSE.txt for license information.\n");
    append(*sb, "// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception\n");
    append(*sb, "//\n");
    append(*sb, "//===----------------------------------------------------------------------===//\n");
    append(*sb, "//\n");
    append(*sb, "// This file is auto-generated by the LLVM Instrumentor pass.\n");
    append(*sb, "// It provides stub implementations of instrumentation runtime functions\n");
    append(*sb, "// that print human-readable information about instrumentation events.\n");
    append(*sb, "//\n");
    append(*sb, tprint("// Generated with runtime prefix: %\n", prefix));
    append(*sb, "//\n");
    append(*sb, "//===----------------------------------------------------------------------===//\n\n");
    append(*sb, "#include <inttypes.h>\n");
    append(*sb, "#include <stdint.h>\n");
    append(*sb, "#include <stdio.h>\n");
    append(*sb, tprint("#include \"%\"\n\n", sp_filename(header, false)));
    append(*sb, "#ifdef __cplusplus\n");
    append(*sb, "extern \"C\" {\n");
    append(*sb, "#endif\n\n");
    for l: s.choices for io: l {
        if !io.enabled continue;
        d := ins_call_desc(io);
        s1, s2 := ins_c_signature(s, *d);
        b1, b2 := ins_c_bodies(s, *d);
        if s1.count { append(*sb, s1); append(*sb, " {\n  "); append(*sb, b1); append(*sb, "}\n\n"); }
        if s2.count { append(*sb, s2); append(*sb, " {\n  "); append(*sb, b2); append(*sb, "}\n\n"); }
    }
    append(*sb, "#ifdef __cplusplus\n");
    append(*sb, "}\n");
    append(*sb, "#endif\n");
    text := builder_to_string(*sb,, temp);
    written: s64 = 0;
    while written < text.count {
        w := gcov_c_write(fd, text.data + written, cast(u64) (text.count - written));
        if w <= 0 fatal("instrumentor: writing % failed", name);
        written += w;
    }
    gcov_c_close(fd);
}
