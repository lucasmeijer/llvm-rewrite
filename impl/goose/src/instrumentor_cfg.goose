// The Instrumentor's configuration: port of InstrumentationConfig / the opportunities' init() of
// llvm/include/llvm/Transforms/IPO/Instrumentor.h and llvm/lib/Transforms/IPO/Instrumentor.cpp (the default
// ConfigTy has every option set; IRTArg flags, getters and setters), llvm/lib/Transforms/IPO/InstrumentorConfigFile.cpp
// (readConfigFromJSON, writeConfigToJSON, readConfigPathsFile) and llvm/lib/Transforms/IPO/InstrumentorStubPrinter.cpp
// (printRuntimeStub, printRuntimeHeader, IRTCallDescription::createCSignature / createCBodies).
//
// Data-oriented: an opportunity is a row of inm_ios (kind, location, its run of IRTArgs in inm_args); the C++
// getter / setter callbacks are the INMG_* / INMS_* codes dispatched in instrumentor.goose.
import std;
import os;
import ir;
import instrumentor_json;
import instrumentor_util;
import instrumentor_rt_helper;
import sys_path;
import ir2vec;

// InstrumentationLocation::KindTy
let INML_MODULE_PRE: u8 = 0;
let INML_MODULE_POST: u8 = 1;
let INML_GLOBAL_PRE: u8 = 2;
let INML_GLOBAL_POST: u8 = 3;
let INML_FUNCTION_PRE: u8 = 4;
let INML_FUNCTION_POST: u8 = 5;
let INML_BB_PRE: u8 = 6;
let INML_BB_POST: u8 = 7;
let INML_INST_PRE: u8 = 8;
let INML_INST_POST: u8 = 9;
let INML_SPECIAL: u8 = 10;
let INM_LOC_NAMES: const u8[:][] = ["module_pre", "module_post", "global_pre", "global_post", "function_pre",
    "function_post", "basic_block_pre", "basic_block_post", "instruction_pre", "instruction_post", "special_value"];
fn inm_loc_is_pre(l: u8) -> bool { l == INML_MODULE_PRE || l == INML_GLOBAL_PRE || l == INML_FUNCTION_PRE || l == INML_BB_PRE || l == INML_INST_PRE }

// opportunity kinds
let INMK_BASE_POINTER: u8 = 0;
let INMK_MODULE: u8 = 1;
let INMK_GLOBAL: u8 = 2;
let INMK_FUNCTION: u8 = 3;
let INMK_ALLOCA: u8 = 4;
let INMK_UNREACHABLE: u8 = 5;
let INMK_LOAD: u8 = 6;
let INMK_STORE: u8 = 7;
let INMK_CAST: u8 = 8;
let INMK_NUMERIC: u8 = 9;
let INMK_COMPARE: u8 = 10;
let INM_IO_NAMES: const u8[:][] = ["base_pointer_info", "module", "global", "function", "alloca", "unreachable",
    "load", "store", "cast", "numeric", "compare"];

// IRTArg::IRArgFlagTy
let INMF_STRING: u32 = 1;
let INMF_REPLACABLE: u32 = 2;
let INMF_REPLACABLE_CUSTOM: u32 = 4;
let INMF_POTENTIALLY_INDIRECT: u32 = 8;
let INMF_INDIRECT_HAS_SIZE: u32 = 16;
let INMF_VALUE_PACK: u32 = 32;
let INMF_TYPEID: u32 = 64;

// getters
let INMG_ID_PRE: u8 = 0;
let INMG_ID_POST: u8 = 1;
let INMG_VALUE: u8 = 2;            // InstrumentationOpportunity::getValue (forceCast)
let INMG_FN_ADDRESS: u8 = 3;
let INMG_FN_NAME: u8 = 4;
let INMG_FN_NUM_ARGS: u8 = 5;
let INMG_FN_ARGS: u8 = 6;
let INMG_FN_IS_MAIN: u8 = 7;
let INMG_ALLOCA_SIZE: u8 = 8;
let INMG_ALLOCA_ALIGN: u8 = 9;
let INMG_MEM_PTR: u8 = 10;
let INMG_MEM_PTR_AS: u8 = 11;
let INMG_MEM_BPI: u8 = 12;
let INMG_STORE_VALUE: u8 = 13;
let INMG_LOAD_VALUE: u8 = 14;      // LoadIO::getValue (the load itself)
let INMG_MEM_VALUE_SIZE: u8 = 15;
let INMG_MEM_ALIGN: u8 = 16;
let INMG_MEM_TYPE_ID: u8 = 17;
let INMG_MEM_SUB_TYPE_ID: u8 = 18;
let INMG_MEM_ORDERING: u8 = 19;
let INMG_MEM_SYNC_SCOPE: u8 = 20;
let INMG_MEM_VOLATILE: u8 = 21;
let INMG_BP_KIND: u8 = 22;
let INMG_MOD_NAME: u8 = 23;
let INMG_MOD_TRIPLE: u8 = 24;
let INMG_GV_ADDRESS: u8 = 25;
let INMG_GV_AS: u8 = 26;
let INMG_GV_DECL_SIZE: u8 = 27;
let INMG_GV_ALIGN: u8 = 28;
let INMG_GV_NAME: u8 = 29;
let INMG_GV_INIT: u8 = 30;
let INMG_GV_IS_CONST: u8 = 31;
let INMG_GV_IS_DEF: u8 = 32;
let INMG_CAST_INPUT: u8 = 33;
let INMG_CAST_IN_TYPE_ID: u8 = 34;
let INMG_CAST_IN_SUB_TYPE_ID: u8 = 35;
let INMG_CAST_IN_SIZE: u8 = 36;
let INMG_CAST_RES_TYPE_ID: u8 = 37;
let INMG_CAST_RES_SUB_TYPE_ID: u8 = 38;
let INMG_CAST_RES_SIZE: u8 = 39;
let INMG_OPCODE: u8 = 40;
let INMG_TYPE_SIZE: u8 = 41;
let INMG_LEFT: u8 = 42;
let INMG_RIGHT: u8 = 43;
let INMG_TYPE_ID: u8 = 44;
let INMG_SUB_TYPE_ID: u8 = 45;
let INMG_NUM_FLAGS: u8 = 46;
let INMG_CMP_OP_TYPE_ID: u8 = 47;
let INMG_CMP_OP_SIZE: u8 = 48;
let INMG_CMP_PREDICATE: u8 = 49;
let INMG_CMP_FLAGS: u8 = 50;
// setters
let INMS_NONE: u8 = 0;
let INMS_REPLACE_VALUE: u8 = 1;
let INMS_FN_ARGS: u8 = 2;
let INMS_ALLOCA_SIZE: u8 = 3;
let INMS_STORE_PTR: u8 = 4;
let INMS_LOAD_PTR: u8 = 5;
let INMS_BP_NOOP: u8 = 6;
let INMS_GV_ADDRESS: u8 = 7;

struct InmIo { kind: u8, loc: u8, enabled: bool, filter: i32, arg0: i32, nargs: i32 }
struct InmArg { name: i32, desc: i32, ty: i32, flags: u32, get: u8, set: u8, enabled: bool, no_cache: bool }
var inm_ios: InmIo[>..<];
var inm_args: InmArg[>..<];
var inm_choices: i32[>..<];        // IChoices: the io ids, each location's MapVector in insertion order

// BaseConfigurationOptions (in registration order)
let INMB_RUNTIME_PREFIX = 0;
let INMB_RUNTIME_STUBS_FILE = 1;
let INMB_TARGET_REGEX = 2;
let INMB_FUNCTION_REGEX = 3;
let INMB_DEMANGLE = 4;
let INMB_HOST_ENABLED = 5;
let INMB_GPU_ENABLED = 6;
let INM_BCO_NAMES: const u8[:][] = ["runtime_prefix", "runtime_stubs_file", "target_regex", "function_regex",
    "demangle_function_names", "host_enabled", "gpu_enabled"];
let INM_BCO_DESCS: const u8[:][] = ["The runtime API prefix.", "The file into which runtime stubs should be written.",
    "Regular expression to be matched against the module target. Only targets that match this regex will be instrumented.",
    "Regular expression to be matched against a function name. Only functions that match this regex will be instrumented.",
    "Demangle functions names passed to the runtime.", "Instrument non-GPU targets", "Instrument GPU targets"];
var inm_bco_b: bool[7] = [false; 7];
var inm_bco_s: i32[7] = [-1; 7];
fn inm_bco_is_bool(k: i64) -> bool { k >= INMB_DEMANGLE }
fn inm_bco_str(k: i64) -> const u8[:] { if inm_bco_s[k] < 0 { "" } else { sbytes(inm_bco_s[k]) } }
fn inm_rt_prefix() -> const u8[:] { inm_bco_str(INMB_RUNTIME_PREFIX) }

// DiagnosticInfoInstrumentation under opt's handler: warnings print; errors print and make opt fail at the end
var inm_had_error: bool = false;
fn inm_warn(msg: const u8[:]) { write_stderr(str("warning: ", msg, "\n")); }
fn inm_error(msg: const u8[:]) { write_stderr(str("error: ", msg, "\n")); inm_had_error = true; }

fn inm_io_name(io: i32) -> const u8[:] { INM_IO_NAMES[inm_ios[io].kind as i64] }
fn inm_choice(loc: u8, name: const u8[:]) -> i32 {
    for io in inm_choices { if inm_ios[io].loc == loc && inm_io_name(io) == name { return io; } }
    return -1;
}

fn inm_arg(ty: i32, name: const u8[:], desc: const u8[:], flags: u32, get: u8, set: u8, no_cache: bool) {
    inm_args.push(InmArg { name: intern(name), desc: intern(desc), ty: ty, flags: flags, get: get, set: set, enabled: true, no_cache: no_cache });
}

// The init() of an opportunity (the default ConfigTy) + addCommonArgs + IConf.addChoice
fn inm_io_init(kind: u8, loc: u8) {
    let io = inm_ios.len as i32;
    inm_ios.push(InmIo { kind: kind, loc: loc, enabled: true, filter: -1, arg0: inm_args.len as i32, nargs: 0 });
    let pre = inm_loc_is_pre(loc);
    let p = ty_ptr(0);
    let ti8 = T_I8;
    let i32t = T_I32;
    let i64t = T_I64;
    let none: u32 = 0;
    if kind == INMK_FUNCTION {
        inm_arg(p, "address", "The function address.", none, INMG_FN_ADDRESS, INMS_NONE, false);
        inm_arg(p, "name", "The function name.", INMF_STRING, INMG_FN_NAME, INMS_NONE, false);
        inm_arg(i32t, "num_arguments", "Number of function arguments (without varargs).", none, INMG_FN_NUM_ARGS, INMS_NONE, false);
        inm_arg(p, "arguments", "Description of the arguments.", (if pre { INMF_REPLACABLE_CUSTOM } else { none }) | INMF_VALUE_PACK, INMG_FN_ARGS, INMS_FN_ARGS, false);
        inm_arg(ti8, "is_main", "Flag to indicate it is the main function.", none, INMG_FN_IS_MAIN, INMS_NONE, false);
    } else if kind == INMK_ALLOCA {
        if !pre { inm_arg(p, "address", "The allocated memory address.", INMF_REPLACABLE, INMG_VALUE, INMS_REPLACE_VALUE, false); }
        inm_arg(i64t, "size", "The allocation size.", if pre { INMF_REPLACABLE } else { none }, INMG_ALLOCA_SIZE, INMS_ALLOCA_SIZE, false);
        inm_arg(i64t, "alignment", "The allocation alignment.", none, INMG_ALLOCA_ALIGN, INMS_NONE, false);
    } else if kind == INMK_STORE || kind == INMK_LOAD {
        let st = kind == INMK_STORE;
        let what = if st { "store" } else { "load" };
        inm_arg(p, "pointer", "The accessed pointer.", if pre { INMF_REPLACABLE } else { none }, INMG_MEM_PTR, if st { INMS_STORE_PTR } else { INMS_LOAD_PTR }, false);
        inm_arg(i32t, "pointer_as", "The address space of the accessed pointer.", none, INMG_MEM_PTR_AS, INMS_NONE, false);
        inm_arg(p, "base_pointer_info", "The runtime provided base pointer info.", none, INMG_MEM_BPI, INMS_NONE, false);
        if st {
            inm_arg(i64t, "value", "The stored value.", INMF_POTENTIALLY_INDIRECT | INMF_INDIRECT_HAS_SIZE, INMG_STORE_VALUE, INMS_NONE, false);
        } else if !pre {
            inm_arg(i64t, "value", "The loaded value.", INMF_REPLACABLE | INMF_POTENTIALLY_INDIRECT | INMF_INDIRECT_HAS_SIZE, INMG_LOAD_VALUE, INMS_REPLACE_VALUE, false);
        }
        inm_arg(i64t, "value_size", str("The size of the ", if st { "stored" } else { "loaded" }, " value."), none, INMG_MEM_VALUE_SIZE, INMS_NONE, false);
        inm_arg(i64t, "alignment", "The known access alignment.", none, INMG_MEM_ALIGN, INMS_NONE, false);
        inm_arg(i32t, "value_type_id", str("The type id of the ", if st { "stored" } else { "loaded" }, " value."), INMF_TYPEID, INMG_MEM_TYPE_ID, INMS_NONE, false);
        if st {
            inm_arg(i32t, "value_sub_type_id", "The type id of the stored value (for arrays and vectors, or -1).", INMF_TYPEID, INMG_MEM_SUB_TYPE_ID, INMS_NONE, false);
        } else {
            inm_arg(i32t, "value_sub_type_id", "The sub type id of the loaded value (for arrays and vectors, or -1).", INMF_TYPEID, INMG_MEM_SUB_TYPE_ID, INMS_NONE, false);
        }
        inm_arg(i32t, "atomicity_ordering", str("The atomicity ordering of the ", what, "."), none, INMG_MEM_ORDERING, INMS_NONE, false);
        inm_arg(ti8, "sync_scope_id", str("The sync scope id of the ", what, "."), none, INMG_MEM_SYNC_SCOPE, INMS_NONE, false);
        inm_arg(ti8, "is_volatile", str("Flag indicating a volatile ", what, "."), none, INMG_MEM_VOLATILE, INMS_NONE, false);
    } else if kind == INMK_BASE_POINTER {
        inm_arg(p, "base_pointer", "The base pointer in question.", INMF_REPLACABLE, INMG_VALUE, INMS_BP_NOOP, false);
        inm_arg(i32t, "base_pointer_kind", "The base pointer kind (argument, global, instruction, unknown).", none, INMG_BP_KIND, INMS_NONE, false);
    } else if kind == INMK_MODULE {
        inm_arg(p, "module_name", "The module/translation unit name.", INMF_STRING, INMG_MOD_NAME, INMS_NONE, false);
        inm_arg(p, "target_triple", "The target triple.", INMF_STRING, INMG_MOD_TRIPLE, INMS_NONE, false);
    } else if kind == INMK_GLOBAL {
        inm_arg(p, "address", "The address of the global (replaceable for definitions).", if pre { INMF_REPLACABLE } else { none }, INMG_GV_ADDRESS, INMS_GV_ADDRESS, false);
        inm_arg(i32t, "address_space", "The address space of the global.", none, INMG_GV_AS, INMS_NONE, false);
        inm_arg(i64t, "declared_size", "The size of the declared type of the global.", none, INMG_GV_DECL_SIZE, INMS_NONE, false);
        inm_arg(i64t, "alignment", "The allocation alignment.", none, INMG_GV_ALIGN, INMS_NONE, false);
        inm_arg(p, "name", "The name of the global.", INMF_STRING, INMG_GV_NAME, INMS_NONE, false);
        inm_arg(i64t, "initial_value", "The initial value of the global.", INMF_POTENTIALLY_INDIRECT | INMF_INDIRECT_HAS_SIZE, INMG_GV_INIT, INMS_NONE, false);
        inm_arg(ti8, "is_constant", "Flag to indicate constant globals.", none, INMG_GV_IS_CONST, INMS_NONE, false);
        inm_arg(ti8, "is_definition", "Flag to indicate global definitions.", none, INMG_GV_IS_DEF, INMS_NONE, false);
    } else if kind == INMK_CAST {
        let vo = INMF_POTENTIALLY_INDIRECT | INMF_INDIRECT_HAS_SIZE;
        inm_arg(i64t, "input", "Input value of the cast.", vo, INMG_CAST_INPUT, INMS_NONE, false);
        inm_arg(i32t, "input_type_id", "The type id of the input value.", INMF_TYPEID, INMG_CAST_IN_TYPE_ID, INMS_NONE, false);
        inm_arg(i32t, "input_sub_type_id", "The sub type id of the input value (for arrays and vectors, or -1).", INMF_TYPEID, INMG_CAST_IN_SUB_TYPE_ID, INMS_NONE, false);
        inm_arg(i32t, "input_size", "The size of the input value.", none, INMG_CAST_IN_SIZE, INMS_NONE, false);
        if !pre { inm_arg(i64t, "result", "Result of the cast.", INMF_REPLACABLE | vo, INMG_VALUE, INMS_REPLACE_VALUE, false); }
        inm_arg(i32t, "result_type_id", "The type id of the result value.", INMF_TYPEID, INMG_CAST_RES_TYPE_ID, INMS_NONE, false);
        inm_arg(i32t, "result_sub_type_id", "The sub type id of the result value (for arrays and vectors, or -1).", INMF_TYPEID, INMG_CAST_RES_SUB_TYPE_ID, INMS_NONE, false);
        inm_arg(i32t, "result_size", "The size of the result value.", none, INMG_CAST_RES_SIZE, INMS_NONE, false);
        inm_arg(i32t, "opcode", "The opcode of the cast instruction.", none, INMG_OPCODE, INMS_NONE, false);
    } else if kind == INMK_NUMERIC {
        let vo = INMF_POTENTIALLY_INDIRECT | INMF_INDIRECT_HAS_SIZE;
        inm_arg(i32t, "type_id", "The operation's type id.", INMF_TYPEID, INMG_TYPE_ID, INMS_NONE, false);
        inm_arg(i32t, "sub_type_id", "The operation's sub type id (for arrays and vectors, or -1).", INMF_TYPEID, INMG_SUB_TYPE_ID, INMS_NONE, false);
        inm_arg(i32t, "size", "The operation's type size.", none, INMG_TYPE_SIZE, INMS_NONE, false);
        inm_arg(i32t, "opcode", "The instruction opcode.", none, INMG_OPCODE, INMS_NONE, false);
        inm_arg(i64t, "left", "The operation's left operand.", vo, INMG_LEFT, INMS_NONE, false);
        inm_arg(i64t, "right", "The operation's right operand. This value is poison for unary operations.", vo, INMG_RIGHT, INMS_NONE, false);
        if !pre { inm_arg(i64t, "result", "Result of the operation.", INMF_REPLACABLE | vo, INMG_VALUE, INMS_REPLACE_VALUE, false); }
        inm_arg(i64t, "flags", "A bitmask value signaling which instruction flags are present.", none, INMG_NUM_FLAGS, INMS_NONE, false);
    } else if kind == INMK_COMPARE {
        let vo = INMF_POTENTIALLY_INDIRECT | INMF_INDIRECT_HAS_SIZE;
        inm_arg(i32t, "operand_type_id", "The operand type id.", none, INMG_CMP_OP_TYPE_ID, INMS_NONE, false);
        inm_arg(i32t, "operand_size", "The operand type size.", none, INMG_CMP_OP_SIZE, INMS_NONE, false);
        inm_arg(i32t, "opcode", "The instruction opcode.", none, INMG_OPCODE, INMS_NONE, false);
        inm_arg(i32t, "predicate", "The comparison predicate ID.", none, INMG_CMP_PREDICATE, INMS_NONE, false);
        inm_arg(i64t, "left", "The comparison's left operand.", vo, INMG_LEFT, INMS_NONE, false);
        inm_arg(i64t, "right", "The comparison's right operand.", vo, INMG_RIGHT, INMS_NONE, false);
        if !pre {
            inm_arg(i32t, "result_type_id", "The result value's type ID.", none, INMG_TYPE_ID, INMS_NONE, false);
            inm_arg(i32t, "result_size", "Size of the result value.", none, INMG_TYPE_SIZE, INMS_NONE, false);
            inm_arg(i64t, "result", "Result of the operation.", INMF_REPLACABLE | vo, INMG_VALUE, INMS_REPLACE_VALUE, false);
        }
        inm_arg(i64t, "flags", "A bitmask value signaling which instruction flags are present.", none, INMG_CMP_FLAGS, INMS_NONE, false);
    }
    // addCommonArgs(PassId)
    inm_arg(i32t, "id", "A unique ID associated with the given instrumentor call", none, if pre { INMG_ID_PRE } else { INMG_ID_POST }, INMS_NONE, true);
    inm_ios[io].nargs = inm_args.len as i32 - inm_ios[io].arg0;
    // addChoice
    for k in inm_choices.len {
        let o = inm_choices[k];
        if inm_ios[o].loc == loc && inm_io_name(o) == inm_io_name(io) {
            inm_warn(str("registered two instrumentation opportunities for the same location (", inm_io_name(o), " vs ", inm_io_name(io), ")"));
            inm_choices[k] = io;
            return;
        }
    }
    inm_choices.push(io);
}

// InstrumentationConfig::init (+ populate)
fn inm_config_init() {
    inm_ios.clear();
    inm_args.clear();
    inm_choices.clear();
    inm_bco_s[INMB_RUNTIME_PREFIX] = intern("__instrumentor_");
    inm_bco_s[INMB_RUNTIME_STUBS_FILE] = -1;
    inm_bco_s[INMB_TARGET_REGEX] = -1;
    inm_bco_s[INMB_FUNCTION_REGEX] = -1;
    inm_bco_b[INMB_DEMANGLE] = true;
    inm_bco_b[INMB_HOST_ENABLED] = true;
    inm_bco_b[INMB_GPU_ENABLED] = true;
    inm_io_init(INMK_BASE_POINTER, INML_SPECIAL);
    inm_io_init(INMK_MODULE, INML_MODULE_PRE);
    inm_io_init(INMK_MODULE, INML_MODULE_POST);
    inm_io_init(INMK_GLOBAL, INML_GLOBAL_PRE);
    inm_io_init(INMK_GLOBAL, INML_GLOBAL_POST);
    inm_io_init(INMK_FUNCTION, INML_FUNCTION_PRE);
    inm_io_init(INMK_FUNCTION, INML_FUNCTION_POST);
    inm_io_init(INMK_ALLOCA, INML_INST_PRE);
    inm_io_init(INMK_ALLOCA, INML_INST_POST);
    inm_io_init(INMK_UNREACHABLE, INML_INST_PRE);
    inm_io_init(INMK_LOAD, INML_INST_PRE);
    inm_io_init(INMK_LOAD, INML_INST_POST);
    inm_io_init(INMK_STORE, INML_INST_PRE);
    inm_io_init(INMK_STORE, INML_INST_POST);
    inm_io_init(INMK_CAST, INML_INST_PRE);
    inm_io_init(INMK_CAST, INML_INST_POST);
    inm_io_init(INMK_NUMERIC, INML_INST_PRE);
    inm_io_init(INMK_NUMERIC, INML_INST_POST);
    inm_io_init(INMK_COMPARE, INML_INST_PRE);
    inm_io_init(INMK_COMPARE, INML_INST_POST);
}

// IRTCallDescription(IO): (NumReplaceableArgs, MightRequireIndirection, RequiresIndirection)
fn inm_call_desc(io: i32) -> i64, bool, bool {
    var nrep: i64 = 0;
    var might = false;
    let a0 = inm_ios[io].arg0;
    for k in inm_ios[io].nargs as i64 {
        let a = inm_args[a0 + k];
        if !a.enabled { continue; }
        if (a.flags & INMF_REPLACABLE) != 0 { nrep++; }
        if (a.flags & INMF_POTENTIALLY_INDIRECT) != 0 { might = true; }
    }
    if nrep > 1 { return nrep, true, true; }
    return nrep, might, false;
}
fn inm_is_replacable(a: i32) -> bool { (inm_args[a].flags & (INMF_REPLACABLE | INMF_REPLACABLE_CUSTOM)) != 0 }
fn inm_is_pot_indirect(a: i32, nrep: i64) -> bool {
    let f = inm_args[a].flags;
    return (f & INMF_POTENTIALLY_INDIRECT) != 0 || ((f & INMF_REPLACABLE) != 0 && nrep > 1);
}

// ---------------------------------------------------------------------------------------------
// InstrumentorConfigFile.cpp

// setupMemoryBuffer: (ok, error text)
fn inm_read_file(name: const u8[:], out: u8[>..]&) -> bool, const u8[:] {
    if name == "-" { inm_unsupported("reading an instrumentor configuration from stdin ('-')"); }
    if is_dir(name) { return false, "Is a directory"; }
    if !read_file(name, out) { return false, "No such file or directory"; }
    return true, "";
}
// raw_fd_ostream(Name, EC) + writing: (ok, error text)
fn inm_write_file(name: const u8[:], data: const u8[:]) -> bool, const u8[:] {
    if name == "-" { inm_unsupported("writing instrumentor output to stdout ('-')"); }
    if is_dir(name) { return false, "Is a directory"; }
    if !write_file(name, data) { fatal(str("instrumentor: cannot write '", name, "'")); }
    return true, "";
}

// readConfigFromJSON
fn inm_read_config_from_json(file: const u8[:]) -> bool {
    if file.len == 0 { return true; }
    var text: u8[>..] = [];
    let ok, err = inm_read_file(file, text);
    if !ok { inm_warn(str("failed to open instrumentor configuration file for reading: ", err)); return false; }
    let root = inm_json_parse(text);
    if root < 0 { inm_warn(str("failed to parse instrumentor configuration file: ", jv_err)); return false; }
    if !inm_jv_is_obj(root) { inm_warn("failed to parse instrumentor configuration file, expected an object '{ ... }'"); return false; }
    // StringMap<BaseConfigurationOption *> BCOMap
    var bco_names: i32[>..<] = [];
    for n in INM_BCO_NAMES { bco_names.push(intern(n)); }
    var bco_keys: i32[>..<] = [];
    inm_sm_keys(bco_names, bco_keys);
    var seen: bool[>..<] = [];
    seen.resize(inm_ios.len, false);
    var ck: i32[>..<] = [];
    var cv: i32[>..<] = [];
    inm_jobj_entries(root, ck, cv);
    for ci in ck.len {
        let key = sbytes(ck[ci]);
        let obj = cv[ci];
        if !inm_jv_is_obj(obj) { inm_warn("malformed JSON configuration, expected an object"); continue; }
        var ok2: i32[>..<] = [];
        var ov: i32[>..<] = [];
        inm_jobj_entries(obj, ok2, ov);
        if key == "configuration" {
            for oi in ok2.len {
                let k = sbytes(ok2[oi]);
                var bo: i64 = -1;
                for b in 7 { if INM_BCO_NAMES[b] == k { bo = b; } }
                if bo >= 0 {
                    if !inm_bco_is_bool(bo) {
                        let oks, sv = inm_jv_string(ov[oi]);
                        if oks { inm_bco_s[bo] = sv; }
                        else { inm_warn(str("configuration key '", k, "' expects a string, value ignored")); }
                    } else {
                        let okb, bv = inm_jv_bool(ov[oi]);
                        if okb { inm_bco_b[bo] = bv; }
                        else { inm_warn(str("configuration key '", k, "' expects a boolean, value ignored")); }
                    }
                } else if !ends_with(k, ".description") {
                    var diag: u8[>..] = [];
                    diag.append(str("configuration key '", k, "' not found and ignored"));
                    let cl = inm_closest(bco_keys, k);
                    if cl >= 0 { diag.append(str("; did you mean '", sbytes(cl), "'?")); }
                    inm_warn(diag);
                }
            }
            continue;
        }
        // getKindFromStr: Default(Last) = special_value
        var loc: u8 = INML_SPECIAL;
        for l in INM_LOC_NAMES.len { if INM_LOC_NAMES[l] == key { loc = l as u8; } }
        for oi in ok2.len {
            let k = sbytes(ok2[oi]);
            let inner = ov[oi];
            if !inm_jv_is_obj(inner) { inm_warn("malformed JSON configuration, expected an object"); continue; }
            let io = inm_choice(loc, k);
            if io < 0 {
                var diag: u8[>..] = [];
                diag.append(str("malformed JSON configuration, expected an object matching an instrumentor choice, got '", k, "'"));
                // MapVector keys: insertion order
                var names: i32[>..<] = [];
                for c in inm_choices { if inm_ios[c].loc == loc { names.push(intern(inm_io_name(c))); } }
                let cl = inm_closest(names, k);
                if cl >= 0 { diag.append(str("; did you mean '", sbytes(cl), "'?")); }
                inm_warn(diag);
                continue;
            }
            seen[io] = true;
            inm_apply_io_object(io, inner);
        }
    }
    for c in inm_choices { if !seen[c] { inm_ios[c].enabled = false; } }
    return true;
}
// the per-opportunity part of readConfigFromJSON
fn inm_apply_io_object(io: i32, inner: i32) {
    // StringSet<> IOOpts
    var opts: i32[>..<] = [];
    opts.push(intern("enabled"));
    opts.push(intern("filter"));
    let a0 = inm_ios[io].arg0;
    for k in inm_ios[io].nargs as i64 {
        let n = inm_args[a0 + k].name;
        var dup = false;
        for o in opts { if o == n { dup = true; } }
        if !dup { opts.push(n); }
    }
    var opt_keys: i32[>..<] = [];
    inm_sm_keys(opts, opt_keys);
    var vm_k: i32[>..<] = [];    // StringMap<bool> ValueMap
    var vm_v: bool[>..<] = [];
    var rm_k: i32[>..<] = [];    // ReplaceMap
    var rm_v: bool[>..<] = [];
    var filter: i32 = -1;
    var ik: i32[>..<] = [];
    var iv: i32[>..<] = [];
    inm_jobj_entries(inner, ik, iv);
    for ii in ik.len {
        var name = sbytes(ik[ii]);
        if name == "filter" {
            let oks, sv = inm_jv_string(iv[ii]);
            if oks { filter = sv; }
        } else if ends_with(name, ".replace") {
            name = name[..name.len - 8];
            let okb, bv = inm_jv_bool(iv[ii]);
            let nid = intern(name);
            var at: i64 = -1;
            for x in rm_k.len { if rm_k[x] == nid { at = x; } }
            if at < 0 { rm_k.push(nid); rm_v.push(okb && bv); } else { rm_v[at] = okb && bv; }
        } else {
            let okb, bv = inm_jv_bool(iv[ii]);
            let nid = intern(name);
            var at: i64 = -1;
            for x in vm_k.len { if vm_k[x] == nid { at = x; } }
            if at < 0 { vm_k.push(nid); vm_v.push(okb && bv); } else { vm_v[at] = okb && bv; }
        }
        let nid2 = intern(name);
        var known = false;
        for o in opts { if o == nid2 { known = true; } }
        if !known {
            var diag: u8[>..] = [];
            diag.append(str("unrecognized JSON property '", name, "' in configuration for '", inm_io_name(io), "'"));
            let cl = inm_closest(opt_keys, name);
            if cl >= 0 { diag.append(str("; did you mean '", sbytes(cl), "'?")); }
            inm_warn(diag);
        }
    }
    let en = intern("enabled");
    var e = false;
    for x in vm_k.len { if vm_k[x] == en { e = vm_v[x]; } }
    inm_ios[io].enabled = e;
    inm_ios[io].filter = filter;
    for k in inm_ios[io].nargs as i64 {
        let n = inm_args[a0 + k].name;
        var ae = false;
        for x in vm_k.len { if vm_k[x] == n { ae = vm_v[x]; } }
        inm_args[a0 + k].enabled = ae;
        var r = false;
        for x in rm_k.len { if rm_k[x] == n { r = rm_v[x]; } }
        if !r { inm_args[a0 + k].flags = inm_args[a0 + k].flags & ~(INMF_REPLACABLE | INMF_REPLACABLE_CUSTOM); }
    }
}

// readConfigPathsFile: appends to the configuration file list
fn inm_read_config_paths_file(file: const u8[:], configs: i32[>..<]&) -> bool {
    if file.len == 0 { return true; }
    var text: u8[>..] = [];
    let ok, err = inm_read_file(file, text);
    if !ok { inm_warn(str("failed to open instrumentor configuration paths file for reading: ", err)); return false; }
    let pe = sp_parent_path_end(file, false);
    let dir = if pe > 0 { file[..pe] } else { file[..0] };
    // StringRef::detectEOL
    var eol: u8[>..] = [];
    var cr: i64 = -1;
    for k in text.len { if text[k] == '\r' { cr = k; break; } }
    if cr < 0 { eol.append("\n"); }
    else if cr + 1 < text.len && text[cr + 1] == '\n' { eol.append("\r\n"); }
    else if cr > 0 && text[cr - 1] == '\n' { eol.append("\n\r"); }
    else { eol.append("\r"); }
    var content: const u8[:] = text[..];
    loop {
        var lhs = content;
        var rhs = content[..0];
        var q: i64 = -1;
        var k: i64 = 0;
        while k + eol.len <= content.len { if content[k..k + eol.len] == eol[..] { q = k; break; } k++; }
        if q >= 0 { lhs = content[..q]; rhs = content[q + eol.len..]; }
        let path = trim(lhs);
        if path.len > 0 && path[0] == '/' { configs.push(intern(path)); }
        else { configs.push(intern(sp_append(dir, path, false))); }
        content = trim(rhs);
        if content.len == 0 { break; }
    }
    return true;
}

// writeConfigToJSON
fn inm_write_config_to_json(file: const u8[:]) {
    if file.len == 0 { return; }
    inm_jw_reset();
    inm_jw_object_begin();
    inm_jw_key("configuration");
    inm_jw_object_begin();
    for b in 7 {
        if inm_bco_is_bool(b) { inm_jw_attr_bool(INM_BCO_NAMES[b], inm_bco_b[b]); }
        else { inm_jw_attr_str(INM_BCO_NAMES[b], inm_bco_str(b)); }
        inm_jw_attr_str(str(INM_BCO_NAMES[b], ".description"), INM_BCO_DESCS[b]);
    }
    inm_jw_object_end();
    for l in INM_LOC_NAMES.len {
        var any = false;
        for c in inm_choices { if inm_ios[c].loc as i64 == l { any = true; } }
        if !any { continue; }
        inm_jw_key(INM_LOC_NAMES[l]);
        inm_jw_object_begin();
        for c in inm_choices {
            if inm_ios[c].loc as i64 != l { continue; }
            inm_jw_key(inm_io_name(c));
            inm_jw_object_begin();
            inm_jw_attr_bool("enabled", inm_ios[c].enabled);
            inm_jw_attr_str("filter", if inm_ios[c].filter < 0 { "" } else { sbytes(inm_ios[c].filter) });
            inm_jw_attr_str("filter.description", "Static property filter to exclude instrumentation.");
            let a0 = inm_ios[c].arg0;
            for k in inm_ios[c].nargs as i64 {
                let a = inm_args[a0 + k];
                inm_jw_attr_bool(sbytes(a.name), a.enabled);
                if (a.flags & (INMF_REPLACABLE | INMF_REPLACABLE_CUSTOM)) != 0 { inm_jw_attr_bool(str(sbytes(a.name), ".replace"), true); }
                if strs[a.desc].len > 0 { inm_jw_attr_str(str(sbytes(a.name), ".description"), sbytes(a.desc)); }
            }
            inm_jw_object_end();
        }
        inm_jw_object_end();
    }
    inm_jw_object_end();
    let ok, err = inm_write_file(file, inm_jw_out);
    if !ok { inm_warn(str("failed to open instrumentor configuration file for writing: ", err)); }
}

// ---------------------------------------------------------------------------------------------
// InstrumentorStubPrinter.cpp

// getAsCType: (direct, indirect)
fn inm_c_type(t: i32, flags: u32) -> u8[], u8[] {
    if ty_is_int(t) {
        let bw = ty_bits(t);
        if bw == 1 { return str("bool "), str("bool *"); }
        return str("int", bw, "_t "), str("int", bw, "_t *");
    }
    if ty_kind(t) == TK_PTR { return str(if (flags & INMF_STRING) != 0 { "char *" } else { "void *" }), str("void **"); }
    if ty_kind(t) == TK_FLOAT { return str("float "), str("float *"); }
    if ty_kind(t) == TK_DOUBLE { return str("double "), str("double *"); }
    return str("<>"), str("<>");
}
// getPrintfFormatString
fn inm_printf_format(t: i32, flags: u32) -> const u8[:] {
    if (flags & INMF_TYPEID) != 0 { return "%s"; }
    if ty_is_int(t) { if ty_bits(t) > 32 { return "%\" PRId64 \""; } return "%\" PRId32 \""; }
    if ty_kind(t) == TK_PTR { return if (flags & INMF_STRING) != 0 { "%s" } else { "%p" }; }
    if ty_kind(t) == TK_FLOAT { return "%f"; }
    if ty_kind(t) == TK_DOUBLE { return "%lf"; }
    return "<>";
}
fn inm_eq_insensitive(a: const u8[:], b: const u8[:]) -> bool {
    if a.len != b.len { return false; }
    for k in a.len { if inm_lower(a[k]) != inm_lower(b[k]) { return false; } }
    return true;
}
// createCBodies: appends the direct and the indirect body
fn inm_c_bodies(io: i32, dbody: u8[>..]&, ibody: u8[>..]&) {
    let nrep, might, req = inm_call_desc(io);
    var dfmt: u8[>..] = [];
    dfmt.append(str("printf(\"", inm_io_name(io), if inm_loc_is_pre(inm_ios[io].loc) { " pre" } else { " post" }, " -- "));
    var ifmt: u8[>..] = [];
    ifmt.append(dfmt);
    var darg: u8[>..] = [];
    var iarg: u8[>..] = [];
    var dret: u8[>..] = [];
    var iret: u8[>..] = [];
    var first = true;
    let a0 = inm_ios[io].arg0;
    for k in inm_ios[io].nargs as i64 {
        let ai = a0 + k as i32;
        let a = inm_args[ai];
        if !a.enabled { continue; }
        let nm = sbytes(a.name);
        if !first { dfmt.append(", "); ifmt.append(", "); }
        first = false;
        if (a.flags & INMF_TYPEID) == 0 { darg.append(str(", ", nm)); iarg.append(str(", ", nm)); }
        else { darg.append(str(", getLLVMTypeIDName(", nm, ")")); iarg.append(str(", getLLVMTypeIDName(", nm, ")")); }
        dfmt.append(str(nm, ": ")); ifmt.append(str(nm, ": "));
        if nrep == 1 && (a.flags & INMF_REPLACABLE) != 0 {
            dret.clear(); dret.append(nm);
            if !inm_is_pot_indirect(ai, nrep) { iret.clear(); iret.append(nm); }
        }
        if (a.flags & INMF_VALUE_PACK) != 0 {
            dfmt.append("[value pack at %p]"); ifmt.append("[value pack at %p]");
            continue;
        }
        if !inm_is_pot_indirect(ai, nrep) {
            dfmt.append(inm_printf_format(a.ty, a.flags)); ifmt.append(inm_printf_format(a.ty, a.flags));
        } else {
            dfmt.append(inm_printf_format(a.ty, a.flags));
            ifmt.append("%p");
            iarg.append("_ptr");
            if (a.flags & INMF_INDIRECT_HAS_SIZE) == 0 {
                ifmt.append(str(", ", nm, "_size: %\" PRId32 \""));
                iarg.append(str(", ", nm, "_size"));
            }
        }
    }
    dbody.append(dfmt); dbody.append("\\n\""); dbody.append(darg); dbody.append(");\n");
    ibody.append(ifmt); ibody.append("\\n\""); ibody.append(iarg); ibody.append(");\n");
    for k in inm_ios[io].nargs as i64 {
        let a = inm_args[a0 + k];
        if !a.enabled || (a.flags & INMF_VALUE_PACK) == 0 { continue; }
        let n = sbytes(a.name);
        var count: u8[>..] = [];
        var pk = k - 1;
        while pk >= 0 {
            let pa = inm_args[a0 + pk];
            if pa.enabled && inm_eq_insensitive(sbytes(pa.name), str("num_", n)) { count.append(sbytes(pa.name)); break; }
            pk--;
        }
        if count.len == 0 { count.append("0 /* count not enabled! */"); }
        var t: u8[>..] = [];
        t.append(str("  ValuePackIterator iter_", n, ";\n"));
        t.append(str("  initValuePackIterator(&iter_", n, ", ", n, ", ", count, ");\n"));
        t.append(str("  while (iter_", n, ".index < iter_", n, ".count) {\n"));
        t.append(str("    ValuePackHeader header_", n, " = getValuePackHeader(&iter_", n, ");\n"));
        t.append(str("    const void *data_", n, " = getValuePackData(&iter_", n, ");\n"));
        t.append(str("    printf(\"  [%u] type=%s size=%u data=%p\\n\", iter_", n, ".index, getLLVMTypeIDName(header_", n,
            ".type_id), header_", n, ".size, data_", n, ");\n"));
        t.append(str("    nextValuePack(&iter_", n, ");\n"));
        t.append("  }\n");
        dbody.append(t); ibody.append(t);
    }
    if dret.len > 0 { dbody.append(str("  return ", dret, ";\n")); }
    if iret.len > 0 { ibody.append(str("  return ", iret, ";\n")); }
}
// createCSignature: appends the direct and the indirect signature (either may stay empty)
fn inm_c_signature(io: i32, dsig: u8[>..]&, isig: u8[>..]&) {
    let nrep, might, req = inm_call_desc(io);
    var dargs: u8[>..] = [];
    var iargs: u8[>..] = [];
    var dret: u8[>..] = [];
    dret.append("void ");
    var iret: u8[>..] = [];
    iret.append("void ");
    let a0 = inm_ios[io].arg0;
    for k in inm_ios[io].nargs as i64 {
        let ai = a0 + k as i32;
        let a = inm_args[ai];
        if !a.enabled { continue; }
        let nm = sbytes(a.name);
        let dty, ity = inm_c_type(a.ty, a.flags);
        if dargs.len > 0 { dargs.append(", "); }
        dargs.append(dty); dargs.append(nm);
        if nrep == 1 && (a.flags & INMF_REPLACABLE) != 0 {
            dret.clear(); dret.append(dty);
            if !inm_is_pot_indirect(ai, nrep) { iret.clear(); iret.append(dty); }
        }
        if iargs.len > 0 { iargs.append(", "); }
        if !inm_is_pot_indirect(ai, nrep) { iargs.append(dty); iargs.append(nm); }
        else {
            iargs.append(ity); iargs.append(nm); iargs.append("_ptr");
            if (a.flags & INMF_INDIRECT_HAS_SIZE) == 0 { iargs.append(str(", int32_t ", nm, "_size")); }
        }
    }
    let pp = if inm_loc_is_pre(inm_ios[io].loc) { "pre_" } else { "post_" };
    if req { isig.append(str(iret, inm_rt_prefix(), pp, inm_io_name(io), "_ind(", iargs, ")")); return; }
    dsig.append(str(dret, inm_rt_prefix(), pp, inm_io_name(io), "(", dargs, ")"));
    if might { isig.append(str(iret, inm_rt_prefix(), pp, inm_io_name(io), "_ind(", iargs, ")")); }
}

// printRuntimeStub (+ printRuntimeHeader)
fn inm_print_runtime_stub(name: const u8[:]) {
    if name.len == 0 { return; }
    if name == "-" { inm_unsupported("writing the runtime stubs to stdout ('-')"); }
    if is_dir(name) { inm_error("failed to open instrumentor stub runtime file for writing: Is a directory"); return; }
    let prefix = inm_rt_prefix();
    var header: u8[>..] = [];
    var dot: i64 = -1;
    for k in name.len { if name[k] == '.' { dot = k; } }
    header.append(if dot >= 0 { name[..dot] } else { name });
    header.append(".h");
    var htext: u8[>..] = [];
    htext.append(INSTRUMENTOR_RUNTIME_HELPER);
    htext.append(str("\n// Generated with runtime prefix: ", prefix, "\n"));
    let hok, herr = inm_write_file(header, htext);
    if !hok { inm_error(str("failed to open instrumentor runtime header file for writing: ", herr)); }
    var o: u8[>..] = [];
    o.append("//===-- Instrumentor Runtime Stub -----------------------------------------===//\n");
    o.append("//\n");
    o.append("// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.\n");
    o.append("// See https://llvm.org/LICENSE.txt for license information.\n");
    o.append("// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception\n");
    o.append("//\n");
    o.append("//===----------------------------------------------------------------------===//\n");
    o.append("//\n");
    o.append("// This file is auto-generated by the LLVM Instrumentor pass.\n");
    o.append("// It provides stub implementations of instrumentation runtime functions\n");
    o.append("// that print human-readable information about instrumentation events.\n");
    o.append("//\n");
    o.append(str("// Generated with runtime prefix: ", prefix, "\n"));
    o.append("//\n");
    o.append("//===----------------------------------------------------------------------===//\n\n");
    o.append("#include <inttypes.h>\n");
    o.append("#include <stdint.h>\n");
    o.append("#include <stdio.h>\n");
    o.append(str("#include \"", sp_filename(header, false), "\"\n\n"));
    o.append("#ifdef __cplusplus\n");
    o.append("extern \"C\" {\n");
    o.append("#endif\n\n");
    for l in INM_LOC_NAMES.len {
        for io in inm_choices {
            if inm_ios[io].loc as i64 != l || !inm_ios[io].enabled { continue; }
            var s1: u8[>..] = [];
            var s2: u8[>..] = [];
            inm_c_signature(io, s1, s2);
            var b1: u8[>..] = [];
            var b2: u8[>..] = [];
            inm_c_bodies(io, b1, b2);
            if s1.len > 0 { o.append(s1); o.append(" {\n  "); o.append(b1); o.append("}\n\n"); }
            if s2.len > 0 { o.append(s2); o.append(" {\n  "); o.append(b2); o.append("}\n\n"); }
        }
    }
    o.append("#ifdef __cplusplus\n");
    o.append("}\n");
    o.append("#endif\n");
    inm_write_file(name, o);
}
