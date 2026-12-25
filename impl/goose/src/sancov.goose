// sancov-module: port of llvm/lib/Transforms/Instrumentation/SanitizerCoverage.cpp (SanitizerCoveragePass::run,
// getOptions / OverrideFromCL, ModuleSanitizerCoverage: instrumentModule, instrumentFunction, shouldInstrumentBlock
// with isFullDominator / isFullPostDominator, IsBackEdge / IsInterestingCmp, CreateSecStartEnd,
// CreateInitCallsForSections, CreateFunctionLocalArrayInSection, CreatePCArray, CreateFunctionLocalArrays,
// CreateFunctionLocalGateCmp / CreateGateBranch, InjectCoverage, InjectCoverageAtBlock,
// InjectCoverageForIndirectCalls, InjectTraceForSwitch / Div / Gep / LoadsAndStores / Exits / Cmp,
// createFunctionControlFlow, getSectionName / Start / End) with the helpers it calls:
// llvm/lib/Transforms/Utils/ModuleUtils.cpp (appendToGlobalArray = appendToGlobalCtors / Dtors, appendToUsedList,
// declareSanitizerInitFunction, createSanitizerCtor, createSanitizerCtorAndInitFunctions),
// llvm/lib/Transforms/Utils/Instrumentation.cpp (PrepareToSplitEntryBlock, getOrCreateFunctionComdat),
// InstrumentationIRBuilder::ensureDebugInfo, llvm/lib/Transforms/Utils/EscapeEnumerator.cpp (Next) and
// Function::createWithDefaultAttr (llvm/lib/IR/Function.cpp).
// opt's "sancov-module" passes no allowlist / blocklist files (SanitizerCoveragePass() in PassRegistry.def), so the
// SpecialCaseList checks never apply.
// Not ported (fail loudly): -kcfi module flags on the sanitizer constructors (setKCFIType), a user global named like
// a callback, an existing __sancov_lowest_stack / __sancov_should_track that is not a global variable.
import std;
import ir;
import irutil;
import calls;
import instinfo;
import flags;
import gen_attrs;
import gen_iids;
import datalayout;
import triple;
import gen_triple;
import tli;
import constfold;
import sroa;
import simplifycfg;
import breakcrit;
import domtree;
import cfgutil;
import ipoutil;
import ipo_globals;
import ipo_args;
import build_libcalls;
import wpd;
import cfi;
import profdata;
import mem2reg;
import loop_unroll;
import inline_function;
import instsimplify;
import ic;

// SanitizerCoverageOptions after OverrideFromCL (CoverageType: 0 none, 1 function, 2 bb, 3 edge)
struct ScvOpts {
    cov: i64, indirect: bool, trace_cmp: bool, trace_div: bool, trace_gep: bool, trace_pc: bool,
    trace_pc_entry_exit: bool, trace_pc_guard: bool, inline8: bool, inline_bool: bool, pc_table: bool,
    no_prune: bool, stack_depth: bool, sd_min: i64, trace_loads: bool, trace_stores: bool, gated: bool,
    collect_cf: bool
}
var scv_o: ScvOpts;

// getOptions(ClCoverageLevel) + OverrideFromCL on the default SanitizerCoverageOptions of SanitizerCoveragePass()
fn scv_options() -> ScvOpts {
    let lvl = flag_int("sanitizer-coverage-level", 0);
    var ct: i64 = 0;
    var ind = false;
    if lvl == 1 { ct = 1; } else if lvl == 2 { ct = 2; } else if lvl == 3 { ct = 3; } else if lvl == 4 { ct = 3; ind = true; }
    var o = ScvOpts { cov: ct, indirect: ind, trace_cmp: false, trace_div: false, trace_gep: false, trace_pc: false,
                      trace_pc_entry_exit: false, trace_pc_guard: false, inline8: false, inline_bool: false,
                      pc_table: false, no_prune: false, stack_depth: false, sd_min: 0, trace_loads: false,
                      trace_stores: false, gated: false, collect_cf: false };
    o.trace_cmp = flag_bool("sanitizer-coverage-trace-compares", false);
    o.trace_div = flag_bool("sanitizer-coverage-trace-divs", false);
    o.trace_gep = flag_bool("sanitizer-coverage-trace-geps", false);
    o.trace_pc = flag_bool("sanitizer-coverage-trace-pc", false);
    o.trace_pc_entry_exit = flag_bool("sanitizer-coverage-trace-pc-entry-exit", false);
    o.trace_pc_guard = flag_bool("sanitizer-coverage-trace-pc-guard", false);
    o.inline8 = flag_bool("sanitizer-coverage-inline-8bit-counters", false);
    o.inline_bool = flag_bool("sanitizer-coverage-inline-bool-flag", false);
    o.pc_table = flag_bool("sanitizer-coverage-pc-table", false);
    o.no_prune = !flag_bool("sanitizer-coverage-prune-blocks", true);
    o.stack_depth = flag_bool("sanitizer-coverage-stack-depth", false);
    let m = flag_int("sanitizer-coverage-stack-depth-callback-min", 0);
    o.sd_min = if m > 0 { m } else { 0 };
    o.trace_loads = flag_bool("sanitizer-coverage-trace-loads", false);
    o.trace_stores = flag_bool("sanitizer-coverage-trace-stores", false);
    o.gated = flag_bool("sanitizer-coverage-gated-trace-callbacks", false);
    if !o.trace_pc_guard && !o.trace_pc && !o.trace_pc_entry_exit && !o.inline8 && !o.stack_depth &&
       !o.inline_bool && !o.trace_loads && !o.trace_stores {
        o.trace_pc_guard = true;
    }
    o.collect_cf = flag_bool("sanitizer-coverage-control-flow", false);
    return o;
}

// ---------------------------------------------------------------------------------------------
// Module state

var scv_m: i32 = 0;
var scv_fmt: i32 = 0;
var scv_intptr: i32 = 0;
var scv_lowest_stack: i32 = -1;
var scv_gate: i32 = -1;
var scv_guard_array: i32 = -1;
var scv_counter_array: i32 = -1;
var scv_bool_array: i32 = -1;
var scv_pcs_array: i32 = -1;
var scv_cfs_array: i32 = -1;
var scv_to_used: i32[>..<];
var scv_to_compiler_used: i32[>..<];

// The FunctionCallees (callee, function type)
let SCV_PC_INDIR = 0;
let SCV_CMP = 1;          // 1..4
let SCV_CONST_CMP = 5;    // 5..8
let SCV_LOAD = 9;         // 9..13
let SCV_STORE = 14;       // 14..18
let SCV_DIV = 19;         // 19..20
let SCV_GEP = 21;
let SCV_SWITCH = 22;
let SCV_PC = 23;
let SCV_PC_ENTRY = 24;
let SCV_PC_EXIT = 25;
let SCV_PC_GUARD = 26;
let SCV_STACK_DEPTH = 27;
var scv_fn: i32[28] = [-1; 28];
var scv_fty: i32[28] = [-1; 28];

fn scv_is_coff() -> bool { scv_fmt == TOF_COFF }
fn scv_is_elf() -> bool { scv_fmt == TOF_ELF }
fn scv_is_macho() -> bool { scv_fmt == TOF_MachO }
// Triple::supportsCOMDAT
fn scv_supports_comdat() -> bool { !(scv_fmt == TOF_MachO || scv_fmt == TOF_XCOFF || scv_fmt == TOF_DXContainer) }

fn scv_not_ported(what: const u8[:]) { fatal(str("opt: sancov-module: ", what, " is not implemented yet in the Goose opt")); }

// a substring test (StringRef::contains)
fn scv_contains(s: const u8[:], sub: const u8[:]) -> bool {
    if sub.len > s.len { return false; }
    for k in s.len - sub.len + 1 { if s[k..k + sub.len] == sub { return true; } }
    return false;
}

// ---------------------------------------------------------------------------------------------
// Module helpers shared with sanmd.goose

// new GlobalVariable(M, Ty, isConstant, Linkage, Init, Name): the DataLayout's default globals address space
fn san_new_gvar(m: i32, ty: i32, is_const: bool, linkage: i64, init: i32, name: const u8[:]) -> i32 {
    let gv = ig_new_gvar(m, ty, is_const, linkage, init, 0, dl_globals_as);
    module_append_global(gv);
    if name.len > 0 { set_name(gv, name); }
    return gv;
}

// Module::getOrInsertFunction(Name, Ty, AttributeList)
fn san_get_or_insert_fn(name: const u8[:], ret: i32, ps: const i32[:], al: i32) -> i32, i32 {
    let fty = ty_func_of(ret, ps, false);
    let ex = symtab_lookup(modules[cur_module].symtab, intern(name));
    if ex >= 0 && vals[ex].kind != VK_FUNC {
        fatal(str("opt: sanitizer instrumentation: the callback name ", name, " is used by a non-function (not supported)"));
    }
    let f = module_get_or_insert_function(name, fty, al);
    return f, fty;
}

// a ParamAttr list with zeroext on the first n parameters
fn san_zext_params(n: i64) -> i32 {
    let z = aset_get([attr_enum(AK_ZExt)]);
    var sets: i32[>..<] = [];
    sets.push(0); sets.push(0);
    for k in n { sets.push(z); }
    return alist_get(sets);
}

// appendToUsedList(M, Name, Values)
fn san_append_to_used_list(m: i32, name: const u8[:], values: const i32[:]) {
    let gv = ig_module_gvar(m, name, false);
    var init: i32[>..<] = [];
    if gv >= 0 && ig_has_init(gv) {
        let ia = ig_init(gv);
        for k in nops(ia) { let c = op(ia, k); if position(init, c) < 0 { init.push(c); } }
    }
    if gv >= 0 { ig_erase_global(gv, false); }
    let pt = ty_ptr(0);
    for v in values {
        let c = ce_pointer_bitcast_or_addrspacecast(v, pt);
        if position(init, c) < 0 { init.push(c); }
    }
    if init.len == 0 { return; }
    let aty = ty_array(pt, init.len);
    let ng = san_new_gvar(m, aty, false, LK_APPENDING, c_aggregate(aty, init), name);
    globs[glob_of(ng)].section = intern("llvm.metadata");
}

// appendToGlobalArray(ArrayName, M, F, Priority, Data) (appendToGlobalCtors / appendToGlobalDtors)
fn san_append_to_global_array(m: i32, name: const u8[:], f: i32, prio: i64, data: i32) {
    var cur: i32[>..<] = [];
    var elt: i32 = -1;
    let old = ig_module_gvar(m, name, true);
    let pt = ty_ptr(0);
    if old >= 0 {
        elt = ty_elem(globs[glob_of(old)].vty);
        if ig_has_init(old) { let ia = ig_init(old); for k in nops(ia) { cur.push(op(ia, k)); } }
        ig_erase_global(old, false);
    } else {
        let at = ints.len as i32;
        ints.push(T_I32); ints.push(ty_ptr(globs[glob_of(f)].addrspace as i64)); ints.push(pt);
        elt = ty_struct_run(at, 3, false);
    }
    let d = if data >= 0 { ce_pointer_bitcast_or_addrspacecast(data, pt) } else { c_null(pt) };
    var cs: i32[>..<] = [c_int(T_I32, prio), f, d];
    cs.resize(types[elt].cnt, -1);
    cur.push(c_aggregate(elt, cs));
    let aty = ty_array(elt, cur.len);
    san_new_gvar(m, aty, false, LK_APPENDING, c_aggregate(aty, cur), name);
}

// Function::createWithDefaultAttr(Ty, Linkage, ProgramAddressSpace, Name, M)
fn san_create_with_default_attr(m: i32, fty: i32, linkage: i64, name: const u8[:]) -> i32 {
    let f = ig_new_function(m, fty, linkage, dl_prog_as);
    module_append_global(f);
    set_name(f, name);
    func_update_iid(f);
    var xs: i32[>..<] = [];
    let uw = tli_module_flag_int(m, "uwtable");
    if uw > 0 { xs.push(attr_int(AK_UWTable, uw as u64)); }
    let fp = tli_module_flag_int(m, "frame-pointer");
    if fp == 3 { xs.push(attr_str("frame-pointer", "reserved", true)); }
    else if fp == 1 { xs.push(attr_str("frame-pointer", "non-leaf", true)); }
    else if fp == 4 { xs.push(attr_str("frame-pointer", "non-leaf-no-reserve", true)); }
    else if fp == 2 { xs.push(attr_str("frame-pointer", "all", true)); }
    if lto_module_flag_present(m, "function_return_thunk_extern") { xs.push(attr_enum(AK_FnRetThunkExtern)); }
    var sign: const u8[:] = "none";
    if tli_module_flag_int(m, "sign-return-address") > 0 { sign = "non-leaf"; }
    if tli_module_flag_int(m, "sign-return-address-all") > 0 { sign = "all"; }
    if sign != "none" {
        xs.push(attr_str("sign-return-address", sign, true));
        let bkey = tli_module_flag_int(m, "sign-return-address-with-bkey") > 0;
        xs.push(attr_str("sign-return-address-key", if bkey { "b_key" } else { "a_key" }, true));
    }
    let names: const u8[:][7] = ["branch-target-enforcement", "branch-protection-pauth-lr", "guarded-control-stack",
                                 "ptrauth-returns", "ptrauth-auth-traps", "ptrauth-indirect-gotos",
                                 "aarch64-jump-table-hardening"];
    for n in names { if tli_module_flag_int(m, n) > 0 { xs.push(attr_str(n, "", false)); } }
    if xs.len > 0 { globs[glob_of(f)].attrs = alist_get([aset_get(xs)]); }
    return f;
}

// declareSanitizerInitFunction(M, InitName, InitArgTypes, Weak): (callee, function type)
fn san_declare_init_function(name: const u8[:], ps: const i32[:], weak: bool) -> i32, i32 {
    let f, fty = san_get_or_insert_fn(name, T_VOID, ps, 0);
    if weak && func_is_decl(f) { ig_set_linkage(f, LK_EXTERN_WEAK); }
    return f, fty;
}

// createSanitizerCtor(M, CtorName)
fn san_create_ctor(m: i32, name: const u8[:]) -> i32 {
    let empty: i32[0] = [];
    let f = san_create_with_default_attr(m, ty_func_of(T_VOID, empty[..], false), LK_INTERNAL, name);
    ce_add_fn_attr(f, AK_NoUnwind);
    if lto_module_flag_present(m, "kcfi") { fatal("opt: sanitizer constructors with the kcfi module flag (setKCFIType) are not implemented yet in the Goose opt"); }
    let bb = create_block_after(f, -1, "");
    globs[glob_of(f)].is_decl = 0;
    block_append_inst(bb, create_inst(OP_RET, T_VOID, []));
    san_append_to_used_list(m, "llvm.used", [f]);
    return f;
}

fn san_call(callee: i32, fty: i32, argsv: const i32[:]) -> i32 {
    var opsv: i32[>..<] = [];
    for a in argsv { opsv.push(a); }
    opsv.push(callee);
    let c = create_inst(OP_CALL, ty_fn_ret(fty), opsv);
    insts[inst_of(c)].ty2 = fty;
    return irb_insert(c, "", false);
}

// createSanitizerCtorAndInitFunctions(M, CtorName, InitName, InitArgTypes, InitArgs, VersionCheckName = "", Weak)
fn san_create_ctor_and_init(m: i32, ctor_name: const u8[:], init_name: const u8[:], ps: const i32[:], argsv: const i32[:], weak: bool) -> i32 {
    let initf, initty = san_declare_init_function(init_name, ps, weak);
    let ctor = san_create_ctor(m, ctor_name);
    let ret_bb = func_entry(ctor);
    irb_set_prefix("");
    irb_dl = -1;
    if weak {
        set_name(ret_bb, "ret");
        let entry = create_block_before(ctor, ret_bb, "entry");
        let callbb = create_block_before(ctor, ret_bb, "callfunc");
        irb_set_end(entry);
        let fas = globs[glob_of(initf)].addrspace as i64;
        let fp = ty_ptr(fas);
        // CreateICmpNE(InitFn, null): ConstantFoldCompareInstruction folds a non-extern_weak function in address
        // space 0 to true
        var cmp = c_true();
        if gv_linkage(initf) == LK_EXTERN_WEAK || fas != 0 {
            cmp = create_inst(OP_ICMP, T_I1, [initf, c_null(fp)]);
            insts[inst_of(cmp)].pred = 33;   // ICMP_NE
            irb_insert(cmp, "", false);
        }
        irb_insert(create_inst(OP_CONDBR, T_VOID, [cmp, callbb, ret_bb]), "", false);
        irb_set_end(callbb);
    } else {
        irb_set_before(block_terminator(ret_bb));
    }
    san_call(initf, initty, argsv);
    if weak { irb_insert(create_inst(OP_BR, T_VOID, [ret_bb]), "", false); }
    return ctor;
}

// ---------------------------------------------------------------------------------------------
// Sections, section bounds and the module constructors

// getSectionName(Section)
fn scv_section_name(sec: const u8[:]) -> u8[>..] {
    var r: u8[>..] = [];
    if scv_is_coff() {
        if sec == "sancov_cntrs" { r.append(".SCOV$CM"); }
        else if sec == "sancov_bools" { r.append(".SCOV$BM"); }
        else if sec == "sancov_pcs" { r.append(".SCOVP$M"); }
        else { r.append(".SCOV$GM"); }
        return r;
    }
    if scv_is_macho() { r.append("__DATA,__"); r.append(sec); return r; }
    r.append("__"); r.append(sec);
    return r;
}
// getSectionStart / getSectionEnd
fn scv_section_bound(sec: const u8[:], start: bool) -> u8[>..] {
    var r: u8[>..] = [];
    if scv_is_macho() {
        r.push(1);
        r.append(if start { "section$start$__DATA$__" } else { "section$end$__DATA$__" });
    } else {
        r.append(if start { "__start___" } else { "__stop___" });
    }
    r.append(sec);
    return r;
}

// CreateSecStartEnd(M, Section, Ty)
fn scv_sec_start_end(sec: const u8[:], ty: i32) -> i32, i32 {
    let lk = if scv_is_coff() { LK_EXTERNAL } else { LK_EXTERN_WEAK };
    let sn = scv_section_bound(sec, true);
    let st = san_new_gvar(scv_m, ty, false, lk, -1, sn[..]);
    ig_set_visibility(st, 1);
    let en_n = scv_section_bound(sec, false);
    let en = san_new_gvar(scv_m, ty, false, lk, -1, en_n[..]);
    ig_set_visibility(en, 1);
    if !scv_is_coff() { return st, en; }
    // CreatePtrAdd(SecStart, ConstantInt::get(IntptrTy, sizeof(uint64_t)))
    let g = ce_gep(T_I8, st, [c_int(scv_intptr, 8)], 0, -1);
    return g, en;
}

// CreateInitCallsForSections(M, CtorName, InitFunctionName, Ty, Section)
fn scv_create_init_calls(ctor_name: const u8[:], init_name: const u8[:], ty: i32, sec: const u8[:]) -> i32 {
    if flag_bool("sanitizer-coverage-drop-ctors", false) { return -1; }
    let st, en = scv_sec_start_end(sec, ty);
    let pt = ty_ptr(0);
    let ctor = san_create_ctor_and_init(scv_m, ctor_name, init_name, [pt, pt], [st, en], false);
    if scv_supports_comdat() {
        globs[glob_of(ctor)].comdat = wpd_get_or_insert_comdat(scv_m, ctor_name);
        san_append_to_global_array(scv_m, "llvm.global_ctors", ctor, 2, ctor);
    } else {
        san_append_to_global_array(scv_m, "llvm.global_ctors", ctor, 2, -1);
    }
    if scv_is_coff() { ig_set_linkage(ctor, LK_WEAK_ODR); }
    return ctor;
}

// the init call of the PC / control-flow table in the constructor's entry block
fn scv_ctor_table_init(ctor: i32, sec: const u8[:], init_name: const u8[:]) {
    let st, en = scv_sec_start_end(sec, scv_intptr);
    let pt = ty_ptr(0);
    let f, fty = san_declare_init_function(init_name, [pt, pt], false);
    irb_set_before(block_terminator(func_entry(ctor)));
    irb_set_prefix("");
    san_call(f, fty, [st, en]);
}

// getOrCreateFunctionComdat(F, T)
fn scv_function_comdat(f: i32) -> i32 {
    let c0 = globs[glob_of(f)].comdat;
    if c0 >= 0 { return c0; }
    if vals[f].name < 0 { return -1; }
    let c = wpd_get_or_insert_comdat(scv_m, val_name(f));
    if scv_is_elf() || (scv_is_coff() && !ig_is_weak_for_linker(f)) { comdats[c].kind = 3; }   // NoDeduplicate
    globs[glob_of(f)].comdat = c;
    return c;
}

// CreateFunctionLocalArrayInSection(NumElements, F, Ty, Section)
fn scv_local_array(n: i64, f: i32, ty: i32, sec: const u8[:]) -> i32 {
    let aty = ty_array(ty, n);
    let a = san_new_gvar(scv_m, aty, false, LK_PRIVATE, c_null(aty), "__sancov_gen_");
    if scv_supports_comdat() && (globs[glob_of(f)].comdat >= 0 || scv_is_elf() || !gv_is_interposable(f, true)) {
        let c = scv_function_comdat(f);
        if c >= 0 { globs[glob_of(a)].comdat = c; }
    }
    let sn = scv_section_name(sec);
    globs[glob_of(a)].section = intern(sn[..]);
    // Align(StoreSize): a release build keeps 1 << Log2(n) for a size that is not a power of two
    let sz = dl_store_size(ty);
    var lg: u8 = 0;
    while ((2 as i64) << lg) <= sz { lg++; }
    globs[glob_of(a)].align = lg + 1;
    if globs[glob_of(a)].comdat >= 0 { scv_to_compiler_used.push(a); } else { scv_to_used.push(a); }
    return a;
}

// IRB.CreatePointerCast(C, PtrTy) on a constant
fn scv_ptr_cast(c: i32) -> i32 { ce_pointer_bitcast_or_addrspacecast(c, ty_ptr(0)) }
// BlockAddress::get(BB)
fn scv_block_address(bb: i32) -> i32 {
    let f = block_func(bb);
    return cst_get(VK_BLOCKADDR, ty_ptr(globs[glob_of(f)].addrspace as i64), cst_none(), [f, bb]);
}

// CreatePCArray(F, AllBlocks)
fn scv_create_pc_array(f: i32, blocks: const i32[:]) -> i32 {
    let pt = ty_ptr(0);
    var pcs: i32[>..<] = [];
    let entry = func_entry(f);
    for bb in blocks {
        if bb == entry {
            pcs.push(scv_ptr_cast(f));
            pcs.push(ce_cast(OP_INTTOPTR, c_int(scv_intptr, 1), pt));
        } else {
            pcs.push(scv_ptr_cast(scv_block_address(bb)));
            pcs.push(c_null(pt));
        }
    }
    let n = blocks.len * 2;
    let a = scv_local_array(n, f, pt, "sancov_pcs");
    ig_set_initializer(a, c_aggregate(ty_array(pt, n), pcs));
    globs[glob_of(a)].is_const = 1;
    return a;
}

// CallBase::isIndirectCall
fn scv_is_indirect_call(c: i32) -> bool {
    let v = cb_callee(c);
    if is_constant(v) { return false; }
    return vals[v].kind != VK_INLINEASM;
}

// createFunctionControlFlow(F)
fn scv_create_function_control_flow(f: i32) {
    let pt = ty_ptr(0);
    var cfs: i32[>..<] = [];
    let entry = func_entry(f);
    var bb = func_first_block(f);
    while bb >= 0 {
        if bb == entry { cfs.push(scv_ptr_cast(f)); } else { cfs.push(scv_ptr_cast(scv_block_address(bb))); }
        for k in block_nsucc(bb) { cfs.push(scv_ptr_cast(scv_block_address(block_succ(bb, k)))); }
        cfs.push(c_null(pt));
        var i = block_first(bb);
        while i >= 0 {
            if is_callbase(i) {
                if scv_is_indirect_call(i) {
                    cfs.push(ce_cast(OP_INTTOPTR, c_int(scv_intptr, -1), pt));
                } else {
                    let cf = called_function(i);
                    if cf >= 0 && !starts_with(val_name(cf), "llvm.") { cfs.push(scv_ptr_cast(cf)); }
                }
            }
            i = inst_next(i);
        }
        cfs.push(c_null(pt));
        bb = block_next(bb);
    }
    let n = cfs.len;
    scv_cfs_array = scv_local_array(n, f, pt, "sancov_cfs");
    ig_set_initializer(scv_cfs_array, c_aggregate(ty_array(pt, n), cfs));
    globs[glob_of(scv_cfs_array)].is_const = 1;
}

// PrepareToSplitEntryBlock(BB, IP): static allocas and llvm.localescape calls from IP on move in front of it.
// Returns the new insertion point (instruction, head bit).
fn scv_prepare_to_split_entry_block(bb: i32, ip0: i32, head0: bool) -> i32, bool {
    var ip = ip0;
    var head = head0;
    var i = ip0;
    while i >= 0 {
        var keep = false;
        if iop(i) == OP_ALLOCA { keep = is_static_alloca(i); }
        else if iop(i) == OP_CALL && call_iid(i) == IID_localescape { keep = true; }
        if keep {
            if i == ip { ip = inst_next(ip); head = false; }
            else { inst_move_impl(i, bb, ip, head, false); }
        }
        // ++I (a moved instruction is now right before IP)
        i = inst_next(i);
    }
    return ip, head;
}

// Instruction::setNoSanitizeMetadata
fn scv_nosanitize(i: i32) { inst_set_md(i, MDK_NOSANITIZE, md_get(MK_TUPLE, -1, [], false)); }

// InstrumentationIRBuilder IRB(I): the insertion point's debug location, or line 0 in the subprogram
fn scv_irb_instr(i: i32, f: i32) {
    irb_set_before(i);
    irb_set_prefix("");
    if irb_dl < 0 {
        let sp = func_subprogram(f);
        if sp >= 0 { irb_dl = di_location_get(0, 0, sp, -1, false); }
    }
}

fn scv_call(k: i64, argsv: const i32[:]) -> i32 { san_call(scv_fn[k], scv_fty[k], argsv) }
// CallInst::setCannotMerge
fn scv_set_nomerge(c: i32) { insts[inst_of(c)].attrs = alist_get([aset_get([attr_enum(AK_NoMerge)])]); }

fn scv_icmp(p: i64, a: i32, b: i32, name: const u8[:]) -> i32 {
    let x = create_inst(OP_ICMP, T_I1, [a, b]);
    insts[inst_of(x)].pred = p as u8;
    return irb_insert(x, name, name.len > 0);
}

// CreateIntCast(V, Ty, isSigned)
fn scv_int_cast(v: i32, ty: i32, signed: bool) -> i32 {
    let vb = ty_bits(vals[v].ty);
    let tb = ty_bits(ty);
    if vb == tb { return v; }
    let o = if vb > tb { OP_TRUNC } else if signed { OP_SEXT } else { OP_ZEXT };
    return irb_cast(o, v, ty, "", false);
}

// CreateGateBranch(F, FunctionGateCmp, I): the then-block's terminator
fn scv_gate_branch(f: i32, i: i32) -> i32 {
    if scv_gate_cmp < 0 {
        let bb = func_entry(f);
        let fip = scv_first_insertion_pt(bb);
        let ip, head = scv_prepare_to_split_entry_block(bb, fip, true);
        // IRBuilder<> EntryIRB(&*IP)
        irb_set_before(ip);
        irb_set_prefix("");
        let l = irb_load(T_I64, scv_gate, dl_align(T_I64, true), false, "", false);
        scv_nosanitize(l);
        scv_gate_cmp = scv_icmp(33, l, c_int(T_I64, 0), "sancov gate cmp");
    }
    let w: u64[2] = [1, 100000];
    return split_block_and_insert_if_then(scv_gate_cmp, i, false, pd_create(w, false));
}
var scv_gate_cmp: i32 = -1;

// BasicBlock::getFirstInsertionPt (-1 = end())
fn scv_first_insertion_pt(bb: i32) -> i32 {
    let i = first_non_phi(bb);
    if i >= 0 && inst_is_eh_pad(i) { return inst_next(i); }
    return i;
}

// ---------------------------------------------------------------------------------------------
// Blocks to instrument

// shouldInstrumentBlock with isFullDominator / isFullPostDominator
fn scv_should_instrument_block(f: i32, bb: i32) -> bool {
    // getFirstNonPHIOrDbgOrLifetime(SkipPseudoOp = true)
    var fi = block_first(bb);
    while fi >= 0 && (iop(fi) == OP_PHI || inst_is_lifetime_start_or_end(fi) || (iop(fi) == OP_CALL && call_iid(fi) == IID_pseudoprobe)) { fi = inst_next(fi); }
    if fi >= 0 && iop(fi) == OP_UNREACHABLE { return false; }
    if scv_first_insertion_pt(bb) < 0 { return false; }
    let entry = func_entry(f);
    if scv_o.no_prune || entry == bb { return true; }
    if scv_o.cov == 1 && entry != bb { return false; }
    let ns = block_nsucc(bb);
    var full_dom = ns > 0;
    for k in ns { if !dt_dominates_block(DT_DOM, bb, block_succ(bb, k)) { full_dom = false; } }
    if full_dom { return false; }
    var preds: i32[>..<] = [];
    each_pred(bb) { p => preds.push(p); };
    var full_pdom = preds.len > 0;
    for p in preds { if !dt_dominates_block(DT_POST, bb, p) { full_pdom = false; } }
    return !(full_pdom && single_pred(bb) < 0);
}

// IsBackEdge(From, To, DT)
fn scv_is_back_edge(from: i32, to: i32) -> bool {
    if dt_dominates_block(DT_DOM, to, from) { return true; }
    let nx = cu_unique_succ(to);
    return nx >= 0 && dt_dominates_block(DT_DOM, nx, from);
}
// IsInterestingCmp(CMP, DT, Options)
fn scv_is_interesting_cmp(cmp: i32) -> bool {
    if scv_o.no_prune { return true; }
    let u = vals[cmp].first_use;
    if u < 0 || uses[u].next >= 0 { return true; }
    let br = uses[u].user;
    if vals[br].kind != VK_INST || iop(br) != OP_CONDBR { return true; }
    let from = inst_parent(br);
    for k in 2 { if scv_is_back_edge(from, term_succ(br, k)) { return false; } }
    return true;
}

// AllocaInst::getAllocationSize(DL): (has value, scalable, size)
fn scv_alloca_size(ai: i32) -> bool, bool, i64 {
    let t = insts[inst_of(ai)].ty2;
    let sz = dl_alloc_size(t);
    let n = op(ai, 0);
    let is_array = !(vals[n].kind == VK_CINT && cint_lo(n) == 1 && ty_bits(vals[n].ty) <= 64);
    if is_array {
        if vals[n].kind != VK_CINT || ty_bits(vals[n].ty) > 64 { return false, false, 0; }
        let c = cint_lo(n);
        // checkedMulUnsigned
        if sz != 0 && c > (0xFFFFFFFFFFFFFFFF as u64) / (sz as u64) { return false, false, 0; }
        return true, false, ((sz as u64) * c) as! i64;
    }
    return true, dl_ty_scalable(t), sz;
}

// ---------------------------------------------------------------------------------------------
// InjectCoverageAtBlock(F, BB, Idx, FunctionGateCmp, IsLeafFunc)
fn scv_inject_coverage_at_block(f: i32, bb: i32, idx: i64, is_leaf: bool) {
    var ip = scv_first_insertion_pt(bb);
    let is_entry = bb == func_entry(f);
    var entry_loc: i32 = -1;
    if is_entry {
        let sp = func_subprogram(f);
        if sp >= 0 { entry_loc = di_location_get(di_int(sp, "scopeLine"), 0, sp, -1, false); }
        let nip, nh = scv_prepare_to_split_entry_block(bb, ip, true);
        ip = nip;
    }
    scv_irb_instr(ip, f);
    if entry_loc >= 0 { irb_dl = entry_loc; }
    if scv_o.trace_pc || (is_entry && scv_o.trace_pc_entry_exit) {
        let k = if is_entry && scv_o.trace_pc_entry_exit { SCV_PC_ENTRY } else { SCV_PC };
        let none: i32[0] = [];
        scv_set_nomerge(scv_call(k, none[..]));
    }
    if scv_o.trace_pc_guard {
        let ga = scv_guard_array;
        let gp = ce_gep(globs[glob_of(ga)].vty, ga, [c_int(T_I64, 0), c_int(T_I64, idx)], GEP_INBOUNDS | GEP_NUSW, -1);
        if scv_o.gated {
            let saved_dl = irb_dl;
            let gb = scv_gate_branch(f, ip);
            irb_set_before(gb);
            scv_set_nomerge(scv_call(SCV_PC_GUARD, [gp]));
            // the IRB keeps inserting before IP
            irb_set_before(ip);
            irb_dl = saved_dl;
        } else {
            scv_set_nomerge(scv_call(SCV_PC_GUARD, [gp]));
        }
    }
    if scv_o.inline8 {
        let ca = scv_counter_array;
        let cp = ce_gep(globs[glob_of(ca)].vty, ca, [c_int(scv_intptr, 0), c_int(scv_intptr, idx)], 0, -1);
        let l = irb_load(T_I8, cp, dl_align(T_I8, true), false, "", false);
        let inc = irb_binop(OP_ADD, l, c_int(T_I8, 1), "", false);
        let st = irb_store(inc, cp, dl_align(T_I8, true), false);
        scv_nosanitize(l);
        scv_nosanitize(st);
    }
    if scv_o.inline_bool {
        let ba = scv_bool_array;
        let fp = ce_gep(globs[glob_of(ba)].vty, ba, [c_int(scv_intptr, 0), c_int(scv_intptr, idx)], 0, -1);
        let l = irb_load(T_I1, fp, dl_align(T_I1, true), false, "", false);
        let isnull = scv_icmp(32, l, c_false(), "");
        let saved_dl = irb_dl;
        let w: u64[2] = [1, 1048575];
        let tt = split_block_and_insert_if_then(isnull, ip, false, pd_create(w, false));
        scv_irb_instr(tt, f);
        let st = irb_store(c_true(), fp, dl_align(T_I1, true), false);
        if entry_loc >= 0 { inst_set_md(st, 0, entry_loc); }
        scv_nosanitize(l);
        scv_nosanitize(st);
        irb_set_before(ip);
        irb_dl = saved_dl;
    }
    if scv_o.stack_depth && is_entry && !is_leaf {
        if scv_o.sd_min != 0 {
            var est: i32 = 0;
            var dynamic = false;
            var insert_before: i32 = -1;
            var i = block_first(bb);
            while i >= 0 {
                if iop(i) == OP_ALLOCA {
                    insert_before = inst_next(i);
                    let ok, scal, sz = scv_alloca_size(i);
                    if ok && !scal { est = ((est as i64) + sz) as! i32; } else { dynamic = true; }
                }
                i = inst_next(i);
            }
            if dynamic || (est as i64) >= scv_o.sd_min {
                if insert_before >= 0 { irb_set_before(insert_before); }
                let none: i32[0] = [];
                let c = scv_call(SCV_STACK_DEPTH, none[..]);
                if entry_loc >= 0 { inst_set_md(c, 0, entry_loc); }
                scv_set_nomerge(c);
            }
        } else {
            let fpt = ty_ptr(dl_alloca_addr_space);
            let z0 = c_int(T_I32, 0);
            let fa = irb_intrinsic_call(IID_frameaddress as i64, [fpt], [z0], []);
            let fai = irb_cast(OP_PTRTOINT, fa, scv_intptr, "", false);
            let low = irb_load(scv_intptr, scv_lowest_stack, dl_align(scv_intptr, true), false, "", false);
            let lower = scv_icmp(36, fai, low, "");
            let w: u64[2] = [1, 1048575];
            let tt = split_block_and_insert_if_then(lower, ip, false, pd_create(w, false));
            scv_irb_instr(tt, f);
            let st = irb_store(fai, scv_lowest_stack, dl_align(scv_intptr, true), false);
            if entry_loc >= 0 { inst_set_md(st, 0, entry_loc); }
            scv_nosanitize(low);
            scv_nosanitize(st);
        }
    }
}

// ---------------------------------------------------------------------------------------------
// The tracing callbacks

// getTypeStoreSizeInBits (the known minimum for scalable types, as a release build's implicit conversion)
fn scv_store_bits(t: i32) -> i64 { dl_store_size(t) * 8 }

fn scv_inject_cmp(f: i32, i: i32) {
    scv_irb_instr(i, f);
    var a0 = op(i, 0);
    var a1 = op(i, 1);
    if ty_kind(vals[a0].ty) != TK_INT { return; }
    let ts = scv_store_bits(vals[a0].ty);
    let ci = if ts == 8 { 0 } else if ts == 16 { 1 } else if ts == 32 { 2 } else if ts == 64 { 3 } else { -1 };
    if ci < 0 { return; }
    var k = SCV_CMP + ci;
    let c0 = vals[a0].kind == VK_CINT;
    let c1 = vals[a1].kind == VK_CINT;
    if c0 && c1 { return; }
    if c0 || c1 {
        k = SCV_CONST_CMP + ci;
        if c1 { let t = a0; a0 = a1; a1 = t; }
    }
    let ty = ty_int(ts);
    if scv_o.gated {
        let gb = scv_gate_branch(f, i);
        irb_set_before(gb);
        irb_set_prefix("");
    }
    let x = scv_int_cast(a0, ty, true);
    let y = scv_int_cast(a1, ty, true);
    scv_call(k, [x, y]);
}

fn scv_inject_switch(f: i32, i: i32) {
    scv_irb_instr(i, f);
    var cond = op(i, 0);
    let bits = ty_bits(vals[cond].ty);
    if bits > 64 { return; }
    let nc = nops(i) / 2 - 1;
    var inits: i32[>..<] = [];
    inits.push(c_int(T_I64, nc));
    inits.push(c_int(T_I64, bits));
    if bits < 64 { cond = scv_int_cast(cond, T_I64, false); }
    var cv: u64[>..<] = [];
    for k in nc {
        let c = op(i, 2 + 2 * k);
        var v = cint_lo(c);
        if bits < 64 { v = v & (((1 as u64) << (bits as u64)) - 1); }
        cv.push(v);
    }
    sort(cv[..]);
    for v in cv { inits.push(c_int(T_I64, v as! i64)); }
    let aty = ty_array(T_I64, inits.len);
    let gv = san_new_gvar(scv_m, aty, false, LK_INTERNAL, c_aggregate(aty, inits), "__sancov_gen_cov_switch_values");
    if scv_o.gated {
        let gb = scv_gate_branch(f, i);
        irb_set_before(gb);
        irb_set_prefix("");
    }
    scv_call(SCV_SWITCH, [cond, gv]);
}

fn scv_inject_div(f: i32, i: i32) {
    scv_irb_instr(i, f);
    let a1 = op(i, 1);
    if vals[a1].kind == VK_CINT { return; }
    if ty_kind(vals[a1].ty) != TK_INT { return; }
    let ts = scv_store_bits(vals[a1].ty);
    let ci = if ts == 32 { 0 } else if ts == 64 { 1 } else { -1 };
    if ci < 0 { return; }
    let x = scv_int_cast(a1, ty_int(ts), true);
    scv_call(SCV_DIV + ci, [x]);
}

fn scv_inject_gep(f: i32, i: i32) {
    scv_irb_instr(i, f);
    for k in 1..nops(i) {
        let x = op(i, k);
        if vals[x].kind != VK_CINT && ty_kind(vals[x].ty) == TK_INT {
            let c = scv_int_cast(x, scv_intptr, true);
            scv_call(SCV_GEP, [c]);
        }
    }
}

fn scv_ldst_idx(t: i32) -> i64 {
    let ts = scv_store_bits(t);
    return if ts == 8 { 0 } else if ts == 16 { 1 } else if ts == 32 { 2 } else if ts == 64 { 3 } else if ts == 128 { 4 } else { -1 };
}

// InjectTraceForExits(F): EscapeEnumerator(F, "sancov_exit") (HandleExceptions = true)
fn scv_inject_exits(f: i32) {
    var pts: i32[>..<] = [];
    var bb = func_first_block(f);
    while bb >= 0 {
        let t = block_terminator(bb);
        if t >= 0 && (iop(t) == OP_RET || iop(t) == OP_RESUME) {
            let mt = block_terminating_musttail(bb);
            pts.push(if mt >= 0 { mt } else { t });
        }
        bb = block_next(bb);
    }
    let none: i32[0] = [];
    for p in pts {
        scv_irb_instr(p, f);
        let c = scv_call(SCV_PC_EXIT, none[..]);
        insts[inst_of(c)].pred = 3;   // TCK_NoTail
    }
    if func_has_fn_attr(f, AK_NoUnwind) { return; }
    var cs: i32[>..<] = [];
    bb = func_first_block(f);
    while bb >= 0 {
        var i = block_first(bb);
        while i >= 0 {
            if iop(i) == OP_CALL && !call_has_fn_attr(i, AK_NoUnwind) && insts[inst_of(i)].pred != 2 { cs.push(i); }
            i = inst_next(i);
        }
        bb = block_next(bb);
    }
    if cs.len == 0 { return; }
    let cb = create_block_after(f, -1, "sancov_exit");
    let at = ints.len as i32;
    ints.push(ty_ptr(0)); ints.push(T_I32);
    let exn_ty = ty_struct_run(at, 2, false);
    if globs[glob_of(f)].has_personality == 0 {
        // getDefaultPersonalityFn: GNU_C ("__gcc_personality_v0"; GNU_CXX on PS5)
        let t = triple_parse(tli_triple_str(scv_m));
        let pname = if t.os == TOS_PS5 { "__gxx_personality_v0" } else { "__gcc_personality_v0" };
        let pf, pty = san_get_or_insert_fn_va(pname, T_I32);
        if_set_personality(f, pf);
    }
    let ep = ic::classify_eh_personality(f);
    if ep == ic::EHP_MSVC_X86SEH || ep == ic::EHP_MSVC_TABLESEH || ep == ic::EHP_MSVC_CXX || ep == ic::EHP_CORECLR || ep >= ic::EHP_WASM_CXX {
        write_stderr("LLVM ERROR: Scoped EH not supported\n");
        exit(1);
    }
    let lp = new_inst(OP_LANDINGPAD, exn_ty, 0);
    insts[inst_of(lp)].bits = 1;
    block_append_inst(cb, lp);
    set_name(lp, "cleanup.lpad");
    let ri = create_inst(OP_RESUME, T_VOID, [lp]);
    block_append_inst(cb, ri);
    var k = cs.len;
    while k > 0 { k--; change_to_invoke_and_split(cs[k], cb); }
    scv_irb_instr(ri, f);
    let c = scv_call(SCV_PC_EXIT, none[..]);
    insts[inst_of(c)].pred = 3;
}
// getOrInsertFunction(Name, FunctionType::get(Ret, true))
fn san_get_or_insert_fn_va(name: const u8[:], ret: i32) -> i32, i32 {
    let none: i32[0] = [];
    let fty = ty_func_of(ret, none[..], true);
    let ex = symtab_lookup(modules[cur_module].symtab, intern(name));
    if ex >= 0 && vals[ex].kind != VK_FUNC { fatal(str("opt: sanitizer instrumentation: ", name, " is used by a non-function (not supported)")); }
    return module_get_or_insert_function(name, fty, 0), fty;
}

// ---------------------------------------------------------------------------------------------
// instrumentFunction(F)
fn scv_instrument_function(f: i32) {
    if func_is_decl(f) { return; }
    let n = val_name(f);
    if scv_contains(n, ".module_ctor") { return; }
    if starts_with(n, "__sanitizer_") { return; }
    if gv_linkage(f) == LK_AVAILABLE_EXTERNALLY { return; }
    if n == "__local_stdio_printf_options" || n == "__local_stdio_scanf_options" { return; }
    let et = block_terminator(func_entry(f));
    if et >= 0 && iop(et) == OP_UNREACHABLE { return; }
    if globs[glob_of(f)].has_personality != 0 {
        let p = ic::classify_eh_personality(f);
        if p == ic::EHP_MSVC_X86SEH || p == ic::EHP_MSVC_TABLESEH { return; }
    }
    if func_has_fn_attr(f, AK_Naked) || func_has_fn_attr(f, AK_NoSanitizeCoverage) ||
       func_has_fn_attr(f, AK_DisableSanitizerInstrumentation) { return; }
    if scv_o.cov >= 3 {
        var ceo = ces_opts(false, false, false);
        ceo.ignore_unreachable_dests = true;
        split_all_critical_edges(f, ceo);
    }
    var indir: i32[>..<] = [];
    var blocks: i32[>..<] = [];
    var cmps: i32[>..<] = [];
    var switches: i32[>..<] = [];
    var divs: i32[>..<] = [];
    var geps: i32[>..<] = [];
    var loads: i32[>..<] = [];
    var stores: i32[>..<] = [];
    // DTCallback(F) / PDTCallback(F): computed after the critical edges are split
    dt_recalculate(f, DT_DOM);
    dt_recalculate(f, DT_POST);
    var is_leaf = true;
    var bb = func_first_block(f);
    while bb >= 0 {
        if scv_should_instrument_block(f, bb) { blocks.push(bb); }
        var i = block_first(bb);
        while i >= 0 {
            let o = iop(i);
            if scv_o.indirect && is_callbase(i) && scv_is_indirect_call(i) { indir.push(i); }
            if scv_o.trace_cmp {
                if o == OP_ICMP && scv_is_interesting_cmp(i) { cmps.push(i); }
                if o == OP_SWITCH { switches.push(i); }
            }
            if scv_o.trace_div && (o == OP_SDIV || o == OP_UDIV) { divs.push(i); }
            if scv_o.trace_gep && o == OP_GEP { geps.push(i); }
            if scv_o.trace_loads && o == OP_LOAD { loads.push(i); }
            if scv_o.trace_stores && o == OP_STORE { stores.push(i); }
            if scv_o.stack_depth && (o == OP_INVOKE || (o == OP_CALL && !starts_with(scv_callee_name(i), "llvm."))) { is_leaf = false; }
            i = inst_next(i);
        }
        bb = block_next(bb);
    }
    if scv_o.collect_cf { scv_create_function_control_flow(f); }
    scv_gate_cmp = -1;
    // InjectCoverage
    if blocks.len > 0 {
        let nb = blocks.len;
        if scv_o.trace_pc_guard { scv_guard_array = scv_local_array(nb, f, T_I32, "sancov_guards"); }
        if scv_o.inline8 { scv_counter_array = scv_local_array(nb, f, T_I8, "sancov_cntrs"); }
        if scv_o.inline_bool { scv_bool_array = scv_local_array(nb, f, T_I1, "sancov_bools"); }
        if scv_o.pc_table { scv_pcs_array = scv_create_pc_array(f, blocks[..]); }
        for k in nb { scv_inject_coverage_at_block(f, blocks[k], k, is_leaf); }
    }
    // InjectCoverageForIndirectCalls
    for i in indir {
        scv_irb_instr(i, f);
        let c = cb_callee(i);
        if vals[c].kind == VK_INLINEASM { continue; }
        let pc = irb_cast(OP_PTRTOINT, c, scv_intptr, "", false);
        scv_call(SCV_PC_INDIR, [pc]);
    }
    for i in cmps { scv_inject_cmp(f, i); }
    for i in switches { scv_inject_switch(f, i); }
    for i in divs { scv_inject_div(f, i); }
    for i in geps { scv_inject_gep(f, i); }
    for i in loads {
        scv_irb_instr(i, f);
        let k = scv_ldst_idx(vals[i].ty);
        if k < 0 { continue; }
        scv_call(SCV_LOAD + k, [op(i, 0)]);
    }
    for i in stores {
        scv_irb_instr(i, f);
        let k = scv_ldst_idx(vals[op(i, 0)].ty);
        if k < 0 { continue; }
        scv_call(SCV_STORE + k, [op(i, 1)]);
    }
    if scv_o.trace_pc_entry_exit { scv_inject_exits(f); }
}
// isa<IntrinsicInst>: the callee is a Function whose name starts with "llvm."
fn scv_callee_name(i: i32) -> const u8[:] {
    let c = cb_callee(i);
    if c >= 0 && vals[c].kind == VK_FUNC && vals[c].name >= 0 { return sbytes(vals[c].name); }
    return "";
}

fn scv_def(k: i64, name: const u8[:], ret: i32, ps: const i32[:], al: i32) {
    let f, fty = san_get_or_insert_fn(name, ret, ps, al);
    scv_fn[k] = f;
    scv_fty[k] = fty;
}

// SanitizerCoveragePass::run / ModuleSanitizerCoverage::instrumentModule
fn sancov_run(m: i32) -> u32 {
    scv_o = scv_options();
    if scv_o.cov == 0 { return PA_ALL; }
    scv_m = m;
    let t = triple_parse(tli_triple_str(m));
    scv_fmt = t.fmt;
    scv_guard_array = -1; scv_counter_array = -1; scv_bool_array = -1; scv_pcs_array = -1; scv_cfs_array = -1;
    scv_to_used.clear(); scv_to_compiler_used.clear();
    scv_intptr = ty_int(dl_ptr(0).bits);
    let pt = ty_ptr(0);
    let ip = scv_intptr;
    let v = T_VOID;
    let none: i32[0] = [];
    scv_def(SCV_PC_INDIR, "__sanitizer_cov_trace_pc_indir", v, [ip], 0);
    let z2 = san_zext_params(2);
    scv_def(SCV_CMP, "__sanitizer_cov_trace_cmp1", v, [T_I8, T_I8], z2);
    scv_def(SCV_CMP + 1, "__sanitizer_cov_trace_cmp2", v, [ty_int(16), ty_int(16)], z2);
    scv_def(SCV_CMP + 2, "__sanitizer_cov_trace_cmp4", v, [T_I32, T_I32], z2);
    scv_def(SCV_CMP + 3, "__sanitizer_cov_trace_cmp8", v, [T_I64, T_I64], 0);
    scv_def(SCV_CONST_CMP, "__sanitizer_cov_trace_const_cmp1", v, [T_I8, T_I8], z2);
    scv_def(SCV_CONST_CMP + 1, "__sanitizer_cov_trace_const_cmp2", v, [ty_int(16), ty_int(16)], z2);
    scv_def(SCV_CONST_CMP + 2, "__sanitizer_cov_trace_const_cmp4", v, [T_I32, T_I32], z2);
    scv_def(SCV_CONST_CMP + 3, "__sanitizer_cov_trace_const_cmp8", v, [T_I64, T_I64], 0);
    scv_def(SCV_LOAD, "__sanitizer_cov_load1", v, [pt], 0);
    scv_def(SCV_LOAD + 1, "__sanitizer_cov_load2", v, [pt], 0);
    scv_def(SCV_LOAD + 2, "__sanitizer_cov_load4", v, [pt], 0);
    scv_def(SCV_LOAD + 3, "__sanitizer_cov_load8", v, [pt], 0);
    scv_def(SCV_LOAD + 4, "__sanitizer_cov_load16", v, [pt], 0);
    scv_def(SCV_STORE, "__sanitizer_cov_store1", v, [pt], 0);
    scv_def(SCV_STORE + 1, "__sanitizer_cov_store2", v, [pt], 0);
    scv_def(SCV_STORE + 2, "__sanitizer_cov_store4", v, [pt], 0);
    scv_def(SCV_STORE + 3, "__sanitizer_cov_store8", v, [pt], 0);
    scv_def(SCV_STORE + 4, "__sanitizer_cov_store16", v, [pt], 0);
    let z1 = san_zext_params(1);
    scv_def(SCV_DIV, "__sanitizer_cov_trace_div4", v, [T_I32], z1);
    scv_def(SCV_DIV + 1, "__sanitizer_cov_trace_div8", v, [T_I64], 0);
    scv_def(SCV_GEP, "__sanitizer_cov_trace_gep", v, [ip], 0);
    scv_def(SCV_SWITCH, "__sanitizer_cov_trace_switch", v, [T_I64, pt], 0);
    // M.getOrInsertGlobal(SanCovLowestStackName, IntptrTy)
    scv_lowest_stack = symtab_lookup(modules[m].symtab, intern("__sancov_lowest_stack"));
    if scv_lowest_stack >= 0 && vals[scv_lowest_stack].kind != VK_GVAR { scv_not_ported("a non-variable named __sancov_lowest_stack"); }
    if scv_lowest_stack < 0 { scv_lowest_stack = san_new_gvar(m, ip, false, LK_EXTERNAL, -1, "__sancov_lowest_stack"); }
    if globs[glob_of(scv_lowest_stack)].vty != ip {
        write_stderr("error: '__sancov_lowest_stack' should not be declared by the user\n");
        exit(1);
    }
    globs[glob_of(scv_lowest_stack)].tls = 3;   // InitialExecTLSModel
    if scv_o.stack_depth && !ig_is_declaration(scv_lowest_stack) { ig_set_initializer(scv_lowest_stack, c_int(ip, -1)); }
    if scv_o.gated {
        if !scv_o.trace_pc_guard && !scv_o.trace_cmp {
            write_stderr("error: 'sanitizer-coverage-gated-trace-callbacks' is only supported with trace-pc-guard or trace-cmp\n");
            exit(1);
        }
        scv_gate = symtab_lookup(modules[m].symtab, intern("__sancov_should_track"));
        if scv_gate >= 0 && vals[scv_gate].kind != VK_GVAR { scv_not_ported("a non-variable named __sancov_should_track"); }
        if scv_gate < 0 { scv_gate = san_new_gvar(m, T_I64, false, LK_EXTERNAL, -1, "__sancov_should_track"); }
        let sn = scv_section_name("sancov_gate");
        globs[glob_of(scv_gate)].section = intern(sn[..]);
        ig_set_initializer(scv_gate, c_int(T_I64, 0));
        ig_set_linkage(scv_gate, LK_LINKONCE_ANY);
        ig_set_visibility(scv_gate, 1);
        san_append_to_used_list(m, "llvm.compiler.used", [scv_gate]);
    }
    scv_def(SCV_PC, "__sanitizer_cov_trace_pc", v, none[..], 0);
    scv_def(SCV_PC_ENTRY, "__sanitizer_cov_trace_pc_entry", v, none[..], 0);
    scv_def(SCV_PC_EXIT, "__sanitizer_cov_trace_pc_exit", v, none[..], 0);
    scv_def(SCV_PC_GUARD, "__sanitizer_cov_trace_pc_guard", v, [pt], 0);
    scv_def(SCV_STACK_DEPTH, "__sanitizer_cov_stack_depth", v, none[..], 0);
    let saved_dtu = cu_dtu;
    cu_dtu = false;
    let saved_prefixed = irb_prefixed;
    irb_prefixed = false;
    var f = modules[m].first_func;
    while f >= 0 {
        scv_instrument_function(f);
        f = globs[glob_of(f)].next;
    }
    var ctor: i32 = -1;
    if scv_guard_array >= 0 { ctor = scv_create_init_calls("sancov.module_ctor_trace_pc_guard", "__sanitizer_cov_trace_pc_guard_init", T_I32, "sancov_guards"); }
    if scv_counter_array >= 0 { ctor = scv_create_init_calls("sancov.module_ctor_8bit_counters", "__sanitizer_cov_8bit_counters_init", T_I8, "sancov_cntrs"); }
    if scv_bool_array >= 0 { ctor = scv_create_init_calls("sancov.module_ctor_bool_flag", "__sanitizer_cov_bool_flag_init", T_I1, "sancov_bools"); }
    if ctor >= 0 && scv_o.pc_table { scv_ctor_table_init(ctor, "sancov_pcs", "__sanitizer_cov_pcs_init"); }
    if ctor >= 0 && scv_o.collect_cf { scv_ctor_table_init(ctor, "sancov_cfs", "__sanitizer_cov_cfs_init"); }
    san_append_to_used_list(m, "llvm.used", scv_to_used[..]);
    san_append_to_used_list(m, "llvm.compiler.used", scv_to_compiler_used[..]);
    cu_dtu = saved_dtu;
    irb_prefixed = saved_prefixed;
    return PA_NONE;
}
